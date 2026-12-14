# Evaluation: Hyper Grey: Shared-row hybrid

Score (mean test R²): **0.7629**. Average power (mean of the sessions): **5.045 µW** (limit 10 µW). Eligible: **yes**.

Layout: 229 889 standard cells with 2.179 mm² of area, on a die of 7.60 mm² at 20 % utilisation. Hold margin of the timing repair: 0.3 ns. Worst slack at the typical corner (tt, 1.8 V, 25 °C): setup 117.45 ns, hold 0.53 ns. Over all nine corners: setup 114.94 ns (max_ss_100C_1v60), hold 0.22 ns (max_ff_n40C_1v95).

Place and route: run u20 accepted after 102 min.

Slow signal edges (slew violations) on clock pins and on pins of memory blocks, at the nine corners. They are reported and do not reject a layout. Found: 1 clock pin and 0 pins of memory blocks with a violation at one corner or more. At the typical corner with nominal parasitics: 1 clock pin and 0 pins of memory blocks, of 9574 pins with a violation in the whole design. The worst, each at its worst corner:

| pin | cell | corner | slew ns | limit ns |
|---|---|---|---|---|
| clk | port | max_ss_100C_1v60 | 1.407 | 0.750 |

Accuracy and checks, on the whole test block (the empty-stream check and the zero-image run on 5000 bins; the zero-image R² is information for the committee):

| session | R² | R² x | R² y | synthesis view = RTL | real time | empty R² | zero-image R² |
|---|---|---|---|---|---|---|---|
| indy_20160622_01 | 0.8192 | 0.826 | 0.812 | yes | yes | -0.002 | -0.002 |
| indy_20160630_01 | 0.6871 | 0.603 | 0.772 | yes | yes | -0.018 | 0.000 |
| indy_20170131_02 | 0.7824 | 0.786 | 0.779 | yes | yes | 0.009 | 0.000 |

Power, on the first 5000 test bins of the routed circuit:

| session | power µW | leakage µW | energy/bin nJ | cycles/bin | latency max µs | routed circuit = RTL |
|---|---|---|---|---|---|---|
| indy_20160622_01 | 5.777 | 0.879 | 23.109 | 62.1 | 18.6 | yes |
| indy_20160630_01 | 4.627 | 0.876 | 18.506 | 48.5 | 17.4 | yes |
| indy_20170131_02 | 4.730 | 0.876 | 18.922 | 48.7 | 18.0 | yes |

Activity per bin: the power window (the routed circuit, first 5000 bins) and the whole test block (the synthesis view).

| session | cycles/bin window | cycles/bin block | active µs/bin window | active µs/bin block |
|---|---|---|---|---|
| indy_20160622_01 | 62.1 | 59.0 | 12.41 | 11.79 |
| indy_20160630_01 | 48.5 | 46.7 | 9.69 | 9.34 |
| indy_20170131_02 | 48.7 | 47.4 | 9.73 | 9.48 |

Lint of the Verilog files outside rtl/gen/: nothing to inspect.
Files over 1 MB or binary in pipeline/ and in rtl/ outside rtl/gen/, for the committee: none.
Our retraining on the sandbox data: indy_20160622_01 identical, indy_20160630_01 identical, indy_20170131_02 identical.
