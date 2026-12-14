# Evaluation: Bandpass-16

| | |
|---|---|
| team | Bandpass-16 |
| design | Bandpass-16 Deep |
| source | https://github.com/Pulkit-10-0/bandpass-16-deep, commit `0ae593495123c6e1ab0f131c363801521d6f7593` |
| evaluated on | 2026-12-10 with challenge repository `v1.0-37-gafc6d0d` |
| score (mean test R²) | 0.6778 |
| average power | 27.54 µW |
| cells | 91 931 |
| area of the die | 1.78 mm² at 35 % utilisation |
| eligible | no: average power 27.543 µW above the limit of 10 µW |

The files of this folder are the evaluated submission. `evaluation/` holds the full report (`report.md`), the results per session (`results.json`) and the result of our retraining on the sandbox data (`regenerate.json`).

## The design in brief

Bandpass-16 Deep is a small network of integers, and its circuit has the smallest die of the challenge so far. It
scores 0.6778, which is below the baseline. The entry is not eligible: it draws 27.54 µW on average, and the limit is
10 µW. Every other check passed. An entry that is not eligible is not listed in the tables, so it sets no record.

| | Bandpass-16 Deep | baseline | hybrid of MASIHA, the record |
|---|---|---|---|
| score R² | 0.6778 | 0.7259 | 0.7625 |
| average power | 27.54 µW | 5.99 µW | 5.20 µW |
| standard cells | 91 931 | 260 250 | 243 892 |
| area of the die | 1.78 mm² at 35 % utilisation | 7.13 mm² at 20 % utilisation | 7.88 mm² at 20 % utilisation |
| clock period | 4000 ns | 200 ns | 200 ns |
| clock cycles per bin in the power window, mean of the sessions | 146 | 35 | 53 |
| loaded for each session | 1.0 kB, mostly the input projection | 1.8 kB, the bias row and the read-out | 2.6 kB: input weights, bias row, read-outs |
| network | integers, two hidden layers, no recurrent weights | spikes, recurrent weights | spikes and integers, recurrent weights |

### The network

As its README says, the design builds on the projection and the filter bank of J.d'Arc's GamAM-MLP. It takes no
files from other entries. The decoder has five stages, and only the first and the last belong to a session.

1. **Input projection, per session.** Each event adds 16 weights of 4 bits to 16 sums. The 96 × 16 weights come with
   the image.
2. **Filters, fixed.** Each sum feeds five leaky integrators, each a shift and an add, with time constants from
   16 ms to 4 s.
3. **Band-pass features.** Four differences between pairs of integrators give 64 features of 8 bits.
4. **Shared network, hardwired.** Two layers with ReLU, 64 → 40 → 24. Their 3520 weights of 4 bits sit in tables
   built from logic cells.
5. **Read-out, per session.** 8 bits per axis for each of the 128 features and units.

The training uses PyTorch, with the rounded weights in the loop. It hides about 4.5 % of the electrodes at random.
Later bins of the training block count up to 3 times as much as the earliest. A running average of the weights is
kept, and the best one on the validation block is chosen. The read-out is fitted by ridge regression to the exact
integer model of the circuit. Our retraining took under a minute on one CPU thread and gave the same files, bit for
bit.

### The circuit

- **One scan per bin.** After the tick, the circuit goes through the 64 features, the 40 units of the first layer and
  the 24 of the second, one value per cycle. Each unit has its own multiplier and adder. The read-out has two.
- **A slow clock.** The period is 4000 ns, 20 times that of every other entry. The result comes 129 cycles, or
  516 µs, after the tick, and the clock runs about 0.6 ms in each bin.
- **Clock gates.** 68 clock gates give each part a clock only while it works. The accumulator of a unit gets a clock
  only for a term that is not zero.
- **The words of a session in flip-flops.** The projection and the read-out of a session sit in 8192 flip-flops,
  loaded as 320 words. There is no memory block.

### What helped and what it costs

The circuit is small. Its die of 1.78 mm² is the smallest of all entries so far, and its leakage of 0.34 µW is the
lowest. The team reports that the second layer and faster filters raised its score from 0.6365 to 0.6778, both on the
test block.

The price is power. The circuit works about 146 clock cycles per bin, four times as many as the baseline, and each
cycle costs about 0.75 nJ. In the first session, logic cells draw 16.9 µW of the 27.5 µW, and buffers on data wires
6.3 µW. The clock trees, the clock gates and the flip-flops together draw 3.5 µW.

In our own analysis of the routed circuit, 55 % of the power of the first session goes to the logic in front of the
40 accumulators of the first layer. Their multipliers and adders get new operands in every cycle of the scan, 128
cycles in all. The accumulators take a term only in the first 64 cycles, and only when it is not zero. The clock gates
stop the registers, not the logic in front of them.

The power hardly depends on the input. The third session has less than half the events per bin of the first, but the
three sessions draw between 27.46 and 27.66 µW.

### What the committee checked

Beyond the evaluation itself, we checked that:

- the training uses the training and validation blocks only: our retraining on data without the test block gave the
  same files. The weighting of later bins uses only the position of a bin within the training block;
- the trained numbers are in `rtl/gen/` only, and one circuit serves the three sessions: the image of a session holds
  only its input projection and its read-out weights;
- no code runs only in simulation: the synthesis view and the routed circuit gave the outputs of the Verilog;
- the power window is not quieter than the rest of the test block. It is slightly busier;
- the 68 clock gates are real gate cells, and their enables are timed at all nine corners. The power measurement
  takes the long clock period into account through the share of time in which the clock runs.

The full report of the evaluation is in [evaluation/report.md](evaluation/report.md). The team describes its design in
[README.md](README.md).
