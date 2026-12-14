"""The training feature basis and the bit-exact fixed-point decoder."""
from pathlib import Path

import numpy as np
import torch


SESSIONS = ("indy_20160622_01", "indy_20160630_01", "indy_20170131_02")
CHANNELS = 96
LATENTS = 16
HIDDEN = 40
DEEP = 24
LEAKS = (2, 3, 5, 7, 10)
BANDS = ((0, 2, 0), (1, 3, 1), (2, 4, 2), (3, 4, 3))
FRACTION_BITS = 3
FEATURES = LATENTS * len(BANDS)
READOUTS = FEATURES + HIDDEN + DEEP


def read_block(data_dir: Path, session: str, block: str):
    with np.load(data_dir / f"{session}.npz") as data:
        bins = data[f"ind_{block}"]
        return data["spikes"][bins].astype(np.uint8), data["vel"][bins].astype(np.float64)


def lowpass(spikes, leak):
    """Evaluate the exponential recurrence in numerically safe blocks."""
    alpha = 2.0 ** -leak
    beta = 1.0 - alpha
    block_size = 128
    powers = beta ** np.arange(block_size, dtype=np.float64)
    result = np.empty(spikes.shape, dtype=np.float32)
    tail = np.zeros(spikes.shape[1], dtype=np.float64)
    for start in range(0, len(spikes), block_size):
        chunk = spikes[start:start + block_size]
        decay = powers[:len(chunk), None]
        values = decay * (beta * tail + alpha * np.cumsum(chunk / decay, axis=0))
        result[start:start + len(chunk)] = values
        tail = values[-1]
    return result


def floating_basis(spikes):
    traces = [lowpass(spikes, leak) for leak in LEAKS]
    return torch.from_numpy(np.stack([
        ((traces[fast] - traces[slow]) * (1 << gain)).astype(np.float16)
        for fast, slow, gain in BANDS
    ], axis=1))


@torch.jit.script
def fixed_traces(drive: torch.Tensor, leaks: list[int], frac_bits: int):
    state = torch.zeros((len(leaks), drive.shape[1]), dtype=torch.int32)
    steps = torch.tensor(leaks, dtype=torch.int32).unsqueeze(1)
    output = torch.empty((drive.shape[0], len(leaks), drive.shape[1]), dtype=torch.int32)
    for index in range(drive.shape[0]):
        state = state - (state >> steps) + (drive[index] << frac_bits)
        output[index] = state >> steps
    return output


def integer_product(signal, weights):
    # These dot products use fewer than 32 signed bits. Their products and
    # sums therefore fit exactly into float64, which enables fast BLAS.
    return (signal.astype(np.float64) @ weights.astype(np.float64)).astype(np.int32)


def integer_features(spikes, input_weights, hidden_weights, deep_weights):
    drive = integer_product(spikes, input_weights)
    traces = fixed_traces(torch.from_numpy(drive), list(LEAKS), FRACTION_BITS).numpy()
    features = np.concatenate([
        np.clip((((traces[:, fast] - traces[:, slow]) << gain) + (1 << (FRACTION_BITS - 1))) >> FRACTION_BITS, -128, 127)
        for fast, slow, gain in BANDS
    ], axis=1)
    hidden = np.clip((integer_product(features, hidden_weights) + 8) >> 4, 0, 127)
    deep = np.clip((integer_product(hidden, deep_weights) + 8) >> 4, 0, 127)
    return np.concatenate((features, hidden, deep), axis=1)


def affine_fit(output, velocity):
    output = output.astype(np.float64)
    return np.sum(output * velocity, axis=0) / np.maximum(np.sum(output ** 2, axis=0), 1)


def score(pred, true):
    pred = np.asarray(pred, dtype=np.float64)
    true = np.asarray(true, dtype=np.float64)
    return np.mean(1.0 - np.mean((pred - true) ** 2, axis=0) / true.var(axis=0))
