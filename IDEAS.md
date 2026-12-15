Here is the list for the ML side. I read your starter's `train.py` (73 lines), and the ideas also draw on what the other entries describe. The "expected effect" notes are my guesses and are **not measured**. Every idea can be tried in Python in seconds, without Verilog.

**What the starter does now:** one ridge regression per session on a single leaky-integrated copy of each channel's spikes. There's one time constant `K` for all sessions, and the weights are rounded to 8 bits.

**Cheap, in the same linear family (try these first)**

| # | Idea | Why it might help | Hardware cost |
|---|---|---|---|
| 1 | **Several leak constants per channel**, for example K = 3, 5, 7, instead of one | The top entries all use multi-timescale features, and one time constant is a clear limit | 2 to 3 times the accumulators |
| 2 | **Per-session K** instead of one shared K | Sessions differ, and your weakest session scores 0.316 | `K` would have to be loadable, or a few fixed options |
| 3 | **Add a high-pass stage after the output** | Several entries end with a slow high-pass (k = 11), probably to remove drift | One extra register per axis |
| 4 | **Different loss or targets**, such as predicting smoothed velocity | Raw velocity is noisy | None |
| 5 | **Better regularisation,** with a finer ridge grid or per-axis alpha | Cheap, with a small gain | None |
| 6 | **Quantisation-aware fitting,** choosing the 8-bit weights by validation score instead of rounding the float solution | The smallest weights lose information when rounded | None |

**Medium, adds a nonlinearity (where most of the big gain probably is)**

| # | Idea | Source of the idea |
|---|---|---|
| 7 | **A small hidden layer with a ReLU or threshold,** shared across sessions, plus a per-session read-out | The filter-bank entries (`jdarc_1`) and the SNNs |
| 8 | **Spiking neurons** (leaky integrate-and-fire) in place of the plain integrator | The baseline family |
| 9 | **Power-of-two weights** (±1, 2, 4) so multiplies become shifts | `jdarc_1` |
| 10 | **Per-session input projection** from 96 channels down to about 20, then a shared fixed network | `jdarc_1` |
| 11 | **Sparsity or spike-rate penalties** during training | `ks2_1` and `masiha_1` |

**Bigger and riskier**

| # | Idea | Note |
|---|---|---|
| 12 | **Logic-gate network** with a per-session linear read-out | Your own proposal |
| 13 | **Hybrid of two model types under one read-out** | What the top entries do, but it's more work |
| 14 | **Surrogate-gradient training, or quantisation-aware training** | They need PyTorch, which you have in `.venv` |

**Rules to keep in mind:**
- Train on the training and validation blocks only.
- No pretraining on other recordings, and no downloads.
- The training must reproduce on the organizers' computer, and must finish in 48 hours.
- Weights shared across sessions must be identical in the circuit. Only the per-session parts go through the configuration port.

**How I'd order it:**
1. **Ideas 1 to 3.** They stay in the linear family, take an hour or so, and show you how much one more time constant gives.
2. **Then idea 7**, the first hidden layer, because that's where the top entries differ from the starter.
3. **Take idea 12 to the professor** as a question: does a fixed network generalise across sessions?

Want me to try idea 1 in Python now? I'd change only `mysub/pipeline`, score on the **validation** block, and show you the before and after numbers.
