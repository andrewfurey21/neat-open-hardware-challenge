# Evaluation: Hyper Grey

| | |
|---|---|
| team | Hyper Grey |
| design | Shared-row hybrid |
| source | https://github.com/Pulkit-10-0/hyper-grey-neat, commit `d56e65dee2a3ab99b20990afcbfbac55af15db15` |
| evaluated on | 2026-12-13 with challenge repository `v1.0-40-gca663c5` |
| score (mean test R²) | 0.7629 |
| average power | 5.04 µW |
| cells | 229 889 |
| area of the die | 7.60 mm² at 20 % utilisation |
| eligible | yes |

The files of this folder are the evaluated submission. `evaluation/` holds the full report (`report.md`), the results per session (`results.json`) and the result of our retraining on the sandbox data (`regenerate.json`).

## The design in brief

Hyper Grey's first entry, submitted on 11 December 2026, takes MASIHA's third entry, the record, and makes its
circuit leaner. The networks and their training are MASIHA's, and the read-out is fitted anew. The entry scores
0.0004 above the record and draws 2.9 % less power. A power record needs 10 % less, so the entry sets no record.

| | Hyper Grey, Shared-row hybrid | MASIHA, third entry, the record |
|---|---|---|
| score R² | 0.7629 | 0.7625 |
| average power | 5.04 µW | 5.20 µW |
| standard cells | 229 889 | 243 892 |
| area of the die | 7.60 mm² at 20 % utilisation | 7.88 mm² at 20 % utilisation |
| clock cycles per bin in the power window, mean of the sessions | 53 | 53 |
| clock gates | 737 | 666 |
| loaded for each session | 2.6 kB: input weights, bias row, read-outs | 2.6 kB, the same parts |

### The network

A filter-bank network after J.d'Arc's GamAM-MLP and two networks of 96 recurrent spiking neurons see the same
events. The team's pipeline trains them from the data with MASIHA's code and seeds, and the weights come out bit for
bit as in MASIHA's entry. Only the read-out that adds both parts is new. Its slower trace behind the spiking neurons
has a leak shift of 6 instead of 8, and in two sessions later bins of the training and validation blocks count more.
Against the record, the score is 0.0012 higher in the first session, 0.0009 higher in the second and 0.0009 lower
in the third.

### The circuit

The circuit is MASIHA's, with four changes.

- **Shared row decoders.** The weights of each spiking neuron are a small table of logic. In MASIHA's circuit every
  neuron decodes its own rows. Here 24 neurons share one decoder. The tables shrink from 20 864 to 11 611 cells, and
  the shared decoders add 1 515 gates.
- **No upper limit on the membranes.** From the weights, the pipeline shows that no membrane can pass 4 508. Its 14
  bits hold up to 8 191, so the neurons keep only the lower limit. The layout builds them from the code, where MASIHA
  placed netlists of library cells.
- **Clock gates on stored values.** The filter-bank part stores the values that each layer last received. These
  registers are now clocked in groups of four, only when a value in the group changed.
- **Clock gates on the upper bits of the sums.** An update changes a sum of the filter-bank network by at most 1 020,
  so its upper six bits change only together with bit 10. They are clocked in groups of eight neurons, only when bit
  10 of one of them changes.

### What helped and what it costs

The layout has 14 003 fewer cells than MASIHA's. It draws 0.13 µW less dynamic power and 0.02 µW less leakage. We
did not split the power by part. By the team's count, the gates on the upper bits remove a third of the clock pulses
of the sums. The shared decoders drive long lines across 24 neurons, and the layout added 4 617 buffers inside them.
The leakage is 0.88 µW, 17 % of the power.

### What the committee checked

Beyond the evaluation itself, we checked that:

- the training and the read-out use the training and validation blocks only. Our retraining gave the same files, bit
  for bit;
- the trained numbers are in `rtl/gen/` only, and one circuit serves the three sessions. With an image of zeros the
  circuit gives no useful output;
- no code runs only in simulation: the synthesis view and the routed circuit gave the outputs of the Verilog, and the
  adder netlist of the filter-bank neurons computes its code for every possible input;
- the new clock gates change no result. For every input of the adder, the upper six bits change only with bit 10;
- without the upper limit the neurons compute as before for every input that follows the interface. The two forms
  of the neuron differ only above 8 064;
- the power window is not quieter than the rest of the test block. It is slightly busier;
- the layout kept 16 989 of the 16 992 cells of the adder netlists, 3 resized, and all 2 688 delay cells of the team
  at the membranes;
- the 737 clock gates are real gate cells, their enables are timed at all nine corners, and the power measurement
  recognises them.

### Where the parts come from

From MASIHA's third entry the entry takes `rtl/neat_clkgate.v`, `rtl/neat_hold.v` and `pipeline/` without change,
except `gen_rtl.py` and `run_pipeline.sh`. The team changed these two, `rtl/neat_fb.v`, `rtl/neat_neuron.v`,
`rtl/neat_snn.v` and `rtl/neat_decoder.v`, and added `pipeline/forward_refit.py` and `pipeline/membrane_bound.py`.
Through MASIHA it uses smallwave's filter-bank circuit and the functions of its integer model in
`pipeline/fbs_int.py`, Akshobhya's adder netlist and J.d'Arc's GamAM-MLP training in `pipeline/fb_train.py`.
GamAM-MLP is Copyright 2026 Bo Chen, under the Apache-2.0 licence in [submissions/jdarc_1/LICENSE](../jdarc_1/LICENSE).
The spiking part comes from our baseline through MASIHA's first entry. The team's own text in the README stands before
the heading "Upstream design description". What follows it is MASIHA's description of its third entry.

The full report of the evaluation is in [evaluation/report.md](evaluation/report.md). The team describes its design in
[README.md](README.md).
