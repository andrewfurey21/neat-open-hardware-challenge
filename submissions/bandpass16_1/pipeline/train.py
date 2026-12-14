#!/usr/bin/env python3
"""Train the small causal decoder on the training blocks and select on validation."""
import argparse
import json
from pathlib import Path

import numpy as np
import torch
from torch import nn
from torch.nn import functional as F

from model import (
    CHANNELS, DEEP, FEATURES, HIDDEN, LATENTS, READOUTS, SESSIONS,
    floating_basis, integer_features, integer_product, read_block, score,
)


TRAIN_STEPS = 4200
CHANNEL_DROP = 0.045
RECENCY = 1.1
EMA = 0.994
BATCH_SIZE = 512
SEED = 7


def grid(weight, scale, lo, hi):
    fixed = torch.round(weight * scale).clamp(lo, hi) / scale
    return weight + (fixed - weight).detach()


class CompactBank(nn.Module):
    def __init__(self, sessions, channel_drop):
        super().__init__()
        self.channel_drop = channel_drop
        self.inputs = nn.Parameter(torch.randn(sessions, CHANNELS, LATENTS) * 0.1)
        self.hidden = nn.Parameter(torch.randn(FEATURES, HIDDEN) * 0.12)
        self.deep = nn.Parameter(torch.randn(HIDDEN, DEEP) * 0.14)
        self.readout = nn.Parameter(torch.randn(sessions, READOUTS, 2) * 0.13)

    def forward(self, basis, session):
        inputs = grid(self.inputs[session], 16, -7, 7)
        if self.training and self.channel_drop:
            mask = F.dropout(torch.ones_like(basis[:, :1, :]), self.channel_drop, True)
            basis = basis * mask
        features = grid((basis @ inputs).flatten(1), 16, -128, 127)
        hidden = F.relu(F.dropout(features, 0.05, self.training) @ grid(self.hidden, 16, -7, 7))
        hidden = grid(hidden, 16, 0, 127)
        hidden = F.dropout(hidden, 0.10, self.training)
        deep = grid(F.relu(hidden @ grid(self.deep, 16, -7, 7)), 16, 0, 127)
        deep = F.dropout(deep, 0.08, self.training)
        outputs = torch.cat((features, hidden, deep), dim=1)
        return outputs @ grid(self.readout[session], 32, -127, 127)


def assess(net, validation):
    net.eval()
    with torch.no_grad():
        return [
            float(score(net(basis, session).numpy(), expected.numpy()))
            for session, (basis, expected) in enumerate(validation)
        ]


def train(data_dir, steps, output, sessions, channel_drop, recency, ema_decay):
    torch.manual_seed(SEED)
    torch.set_num_threads(1)
    torch.use_deterministic_algorithms(True)
    batches = torch.Generator().manual_seed(SEED + 1)
    net = CompactBank(len(sessions), channel_drop)
    training = []
    validation = []
    for session in sessions:
        spikes, velocity = read_block(data_dir, session, "train")
        scale = np.maximum(velocity.std(axis=0), 1e-9)
        targets = torch.from_numpy((velocity / scale).astype(np.float32))
        training.append((floating_basis(spikes), targets))
        valid_spikes, valid_velocity = read_block(data_dir, session, "val")
        valid_basis = floating_basis(valid_spikes)
        validation.append((
            valid_basis[::8].float(),
            torch.from_numpy((valid_velocity[::8] / scale).astype(np.float32)),
        ))
        print(f"Prepared {session}: {len(spikes):,} train, {len(valid_spikes):,} validation.", flush=True)

    # Stochastic batches sample bins independently, avoiding redundant gradient
    # contributions from adjacent bins within the same reach.
    optimiser = torch.optim.AdamW(net.parameters(), lr=0.003, weight_decay=0.002)
    scheduler = torch.optim.lr_scheduler.CosineAnnealingLR(optimiser, T_max=steps, eta_min=0.0004)
    ema = CompactBank(len(sessions), 0.0)
    ema.load_state_dict(net.state_dict())
    ema.requires_grad_(False)
    highest = -float("inf")
    selected = None
    for step in range(1, steps + 1):
        net.train()
        optimiser.zero_grad()
        for session, (basis, expected) in enumerate(training):
            indices = torch.randint(len(expected), (BATCH_SIZE,), generator=batches)
            progress = indices.float() / len(expected)
            weights = torch.exp(recency * (progress - 0.5))
            error = (net(basis[indices].float(), session) - expected[indices]).square()
            (error.mean(1) * weights).mean().backward()
        optimiser.step()
        scheduler.step()
        with torch.no_grad():
            for averaged, trained in zip(ema.parameters(), net.parameters()):
                averaged.lerp_(trained, 1 - ema_decay)
        if step % 200 == 0 or step == steps:
            scores = assess(ema, validation)
            mean_score = sum(scores) / len(scores)
            if mean_score > highest:
                highest = mean_score
                selected = {name: value.detach().clone() for name, value in ema.state_dict().items()}
            print(f"Step {step}: approximate validation R² {mean_score:.4f} ({scores})", flush=True)

    net.load_state_dict(selected)
    del training, validation
    with torch.no_grad():
        inputs = torch.round(net.inputs * 16).clamp(-7, 7).numpy().astype(np.int32)
        hidden = torch.round(net.hidden * 16).clamp(-7, 7).numpy().astype(np.int32)

        deep = torch.round(net.deep * 16).clamp(-7, 7).numpy().astype(np.int32)

    weights = {"hidden": hidden, "deep": deep}
    results = {}
    for index, session in enumerate(sessions):
        spikes, velocity = read_block(data_dir, session, "train")
        val_spikes, val_velocity = read_block(data_dir, session, "val")
        train_features = integer_features(spikes, inputs[index], hidden, deep)
        val_features = integer_features(val_spikes, inputs[index], hidden, deep)
        readout, gain, val_score, ridge, age_weight = calibrate(
            train_features, velocity, val_features, val_velocity
        )
        weights[f"{session}_inputs"] = inputs[index]
        weights[f"{session}_readout"] = readout
        weights[f"{session}_gain"] = gain
        results[session] = {"validation_r2": val_score, "ridge": ridge, "age_weight": age_weight}
        print(
            f"{session}: exact integer validation R² {val_score:.4f}, ridge {ridge}, age weight {age_weight}",
            flush=True,
        )

    output.mkdir(parents=True, exist_ok=True)
    np.savez(output / "compact_bank.npz", **weights)
    (output / "validation.json").write_text(json.dumps(results, indent=2) + "\n")


def calibrate(training, velocity, validation, val_velocity):
    train = training.astype(np.float64)
    normalisation = np.sqrt(np.mean(train ** 2, axis=0)).clip(min=0.1)
    train /= normalisation
    identity = np.eye(training.shape[1])
    highest = -float("inf")
    best = None
    progress = np.linspace(-0.5, 0.5, len(train))
    for age_weight in (0.0, 0.7, 1.4, 2.1):
        weights = np.exp(age_weight * progress)
        weighted_features = train * weights[:, None]
        correlation = (weighted_features.T @ train) / weights.sum()
        target = (weighted_features.T @ velocity) / weights.sum()
        for ridge in (0.001, 0.005, 0.02, 0.08, 0.18):
            readout = np.linalg.solve(correlation + ridge * identity, target) / normalisation[:, None]
            peak = np.maximum(np.abs(readout).max(axis=0), 1e-12)
            quantised = np.rint(readout * (127.0 / peak)).clip(-127, 127).astype(np.int32)
            # The exact integer projection is linear in its quantized
            # coefficients. Reuse the train-set moments to fit its scale.
            scaled = quantised * normalisation[:, None]
            numerator = np.sum(scaled * target, axis=0)
            denominator = np.sum(scaled * (correlation @ scaled), axis=0)
            gain = numerator / np.maximum(denominator, 1.0 / weights.sum())
            accuracy = score(integer_product(validation, quantised) * gain, val_velocity)
            if accuracy > highest:
                highest = accuracy
                best = quantised, gain, float(accuracy), ridge, age_weight
    return best


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("data_dir", type=Path)
    parser.add_argument("--steps", type=int, default=TRAIN_STEPS)
    parser.add_argument("--output", type=Path, default=Path(__file__).resolve().parents[1] / "models")
    parser.add_argument("--session", choices=SESSIONS, action="append", help="Limit sessions for local experiments")
    parser.add_argument("--channel-drop", type=float, default=CHANNEL_DROP)
    parser.add_argument("--recency", type=float, default=RECENCY)
    parser.add_argument("--ema", type=float, default=EMA)
    args = parser.parse_args()
    if args.steps < 1:
        parser.error("--steps must be positive")
    if not 0 <= args.channel_drop < 1 or not 0 <= args.ema < 1:
        parser.error("channel drop and EMA values must be in [0, 1)")
    train(args.data_dir, args.steps, args.output, args.session or SESSIONS, args.channel_drop, args.recency, args.ema)


if __name__ == "__main__":
    main()
