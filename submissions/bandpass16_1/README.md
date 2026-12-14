# Bandpass-16 Deep

Bandpass-16 Deep estimates planar finger velocity from 96 electrode channels every 4 ms. It builds on Bandpass-16 with a second quantized hidden layer and faster temporal filters. All three recordings use one circuit and load their own input projection and readout tables before decoding. [Challenge interface](https://github.com/neat-symposium/neat-open-hardware-challenge/blob/main/INTERFACE.md)

## Circuit

```mermaid
flowchart LR
    A["96 electrode channels"] --> B["16 weighted spike sums"]
    B --> C["Five traces per sum"]
    C --> D["64 band-pass features"]
    D --> E["40 ReLU units"]
    E --> F["24 ReLU units"]
    D --> G["Two-axis readout"]
    E --> G
    F --> G
```

Each spike adds 16 signed four-bit weights to the current bin. Five leaky traces per sum use shift sizes 2, 3, 5, 7 and 10. Differences between the traces capture changes on several time scales. The first nonlinear layer combines the resulting 64 features. The second layer learns combinations of the first layer's 40 activations. The readout uses all 128 features and activations.

The circuit scans one value per cycle. One multiplier per hidden unit handles successive terms. The readout reuses two multipliers, one per axis. Hidden accumulators skip clock pulses for zero terms, and the circuit can stop its clock between bins. At 250 kHz the output arrives 129 cycles, or 516 µs, after the bin tick.

## Training

The model trains on the supplied training blocks with fixed seeds and quantization-aware PyTorch. Electrode dropout applies the same mask at every time scale, and the loss gives later training examples more weight. Validation selects an averaged network checkpoint and each session's ridge readout settings. The holdout test block is blanked during training.

The export writes identical hidden-layer ROMs for all three sessions. Each session's configuration image holds its 96-channel projection and its 128 two-axis readout weights. The checked-in parameters were generated with Python 3.12, NumPy 1.26.4 and PyTorch 2.2.2 CPU in an x86-64 Linux container on Apple Silicon. [Organizer tool versions](https://github.com/neat-symposium/neat-open-hardware-challenge/blob/main/env/SETUP.md)

## Local verification

| Recording | Test bins | Bandpass-16 R² | Bandpass-16 Deep R² | Latest output |
| --- | ---: | ---: | ---: | ---: |
| `indy_20160622_01` | 132,745 | 0.7258 | 0.7553 | 0.986 ms |
| `indy_20160630_01` | 107,444 | 0.5247 | 0.5840 | 0.754 ms |
| `indy_20170131_02` | 52,116 | 0.6590 | 0.6941 | 1.258 ms |
| **Mean score** | **292,305 total** | **0.6365** | **0.6778** | |

The challenge testbench ran the full test blocks using Verilator for both RTL and the pinned Yosys synthesis view. Both matched the Python integer model and met the 4 ms deadline on every bin. Icarus independently matched all 52,116 bins in the January recording and 1,000 bins from each June recording. The latest output in an all-96-electrode stress test arrived 1.290 ms after bin start.

A fresh offline x86-64 training run reproduced every exported weight image, both shared hidden-layer ROMs and all readout calibration values. Post-route power verification remains pending for competition submission.

## Reproduce

From the official challenge checkout with its data and tools prepared, set `SUB` to this entry's directory.

```bash
source env/env.sh
SUB=bandpass-16-deep
"$NEAT_PYTHON" evaluate/subm.py --check "$SUB"
evaluate/regenerate.sh "$SUB" work/bandpass_v2_regeneration
evaluate/evaluate.sh "$SUB" work/bandpass_v2_evaluation
```

Use a scratch copy when trying another training environment so each simulation uses its matching model and exported weights.

## Credits

Bandpass-16 Deep extends the original Bandpass-16 implementation. The temporal projection and filter-bank approach draws on J.d'Arc's GamAM-MLP. The project uses the challenge recordings, interface and evaluation tools. [GamAM-MLP](https://github.com/neat-symposium/neat-open-hardware-challenge/tree/main/submissions/jdarc_1) · [Recording dataset](https://doi.org/10.5281/zenodo.583331)
