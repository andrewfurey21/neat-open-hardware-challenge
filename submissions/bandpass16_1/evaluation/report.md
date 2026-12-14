# Evaluation: Bandpass-16: Bandpass-16 Deep

Score (mean test R²): **0.6778**. Average power (mean of the sessions): **27.543 µW** (limit 10 µW). Eligible: **no**.

Problems:

- average power 27.543 µW above the limit of 10 µW

Layout: 91 931 standard cells with 0.855 mm² of area, on a die of 1.78 mm² at 35 % utilisation. Hold margin of the timing repair: 0.3 ns. Worst slack at the typical corner (tt, 1.8 V, 25 °C): setup 2399.04 ns, hold 0.55 ns. Over all nine corners: setup 2398.34 ns (max_ss_100C_1v60), hold 0.25 ns (max_ff_n40C_1v95).

Place and route: run u35 accepted after 36 min.

Slow signal edges (slew violations) on clock pins and on pins of memory blocks, at the nine corners. They are reported and do not reject a layout. Found: 1 clock pin and 0 pins of memory blocks with a violation at one corner or more. At the typical corner with nominal parasitics: 0 clock pins and 0 pins of memory blocks, of 590 pins with a violation in the whole design. The worst, each at its worst corner:

| pin | cell | corner | slew ns | limit ns |
|---|---|---|---|---|
| clk | port | max_ss_100C_1v60 | 1.157 | 0.750 |

Accuracy and checks, on the whole test block (the empty-stream check and the zero-image run on 5000 bins; the zero-image R² is information for the committee):

| session | R² | R² x | R² y | synthesis view = RTL | real time | empty R² | zero-image R² |
|---|---|---|---|---|---|---|---|
| indy_20160622_01 | 0.7553 | 0.761 | 0.750 | yes | yes | -0.002 | -0.002 |
| indy_20160630_01 | 0.5840 | 0.511 | 0.657 | yes | yes | 0.000 | 0.000 |
| indy_20170131_02 | 0.6941 | 0.691 | 0.697 | yes | yes | 0.000 | 0.000 |

Power, on the first 5000 test bins of the routed circuit:

| session | power µW | leakage µW | energy/bin nJ | cycles/bin | latency max µs | routed circuit = RTL |
|---|---|---|---|---|---|---|
| indy_20160622_01 | 27.508 | 0.342 | 110.034 | 150.8 | 516.0 | yes |
| indy_20160630_01 | 27.464 | 0.341 | 109.857 | 144.5 | 516.0 | yes |
| indy_20170131_02 | 27.656 | 0.341 | 110.625 | 141.9 | 516.0 | yes |

Activity per bin: the power window (the routed circuit, first 5000 bins) and the whole test block (the synthesis view).

| session | cycles/bin window | cycles/bin block | active µs/bin window | active µs/bin block |
|---|---|---|---|---|
| indy_20160622_01 | 150.8 | 149.9 | 603.03 | 599.45 |
| indy_20160630_01 | 144.5 | 143.8 | 578.11 | 575.03 |
| indy_20170131_02 | 141.9 | 141.4 | 567.40 | 565.67 |

Lint of the Verilog files outside rtl/gen/: nothing to inspect.
Files over 1 MB or binary in pipeline/ and in rtl/ outside rtl/gen/, for the committee: none.
Our retraining on the sandbox data: indy_20160622_01 identical, indy_20160630_01 identical, indy_20170131_02 identical.
