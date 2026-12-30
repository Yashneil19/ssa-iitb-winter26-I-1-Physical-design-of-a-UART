# I-1: Physical design of a UART (SKY130hd)

**Project ID:** I-1  
**Authors:** Yashneil Rawat (24b3907)  

## Summary
Physical design of the fixed ORFS AXI-Stream UART (`uart`, `uart_tx`, `uart_rx`) from RTL to layout on SKY130hd. The work covers the RTL regression (F1-F6), a generous-period run, a 15-run sweep of clock period against core utilization, a held-out run and a scorecard for predictions P1-P4. Crucible could not run the example flow (see `report/day0.log`), so all runs use OpenROAD-flow-scripts (ORFS), the permitted fallback.

## Requirements and tool versions
- Linux or WSL2
- Icarus Verilog (`iverilog`)
- OpenROAD-flow-scripts, with Yosys 0.68+ (`a5af9d690`) and OpenROAD `26Q4-2853-g93e80ffb10`
- KLayout, plus the `klayout` Python module for the GDS merge step
- Crucible `igny` was installed but did not complete the example flow

## Results

### Generous-period run (10 ns, 30% utilization)
| Metric | Value |
|---|---|
| Cell area after synthesis | 4562 µm² |
| Design area after routing | 5160 µm² (35% utilization) |
| Setup / hold violations after CTS and after routing | none found |
| Setup WNS / TNS (final) | 0 |
| Worst slack (timing-driven placement) | about +5.9 ns |
| Total power | 0.785 mW |
| Global-route wirelength estimate | 18140 µm |
| Detailed-routing violations | 0 (iterations: 257, 99, 142, 19, 0) |
| Antenna violations | 0 |
| GDS check | all LEF cells have matching GDS cells; no orphan cells |

### Sweep: worst setup slack (ns)
| Period (ns) | 30% | 45% | 60% |
|---|---|---|---|
| 10 | +6.18 | +6.22 | +6.22 |
| 8 | +4.59 | +4.62 | +4.62 |
| 6 | +2.65 | +2.94 | +2.83 |
| 4 | +1.01 | +0.99 | +1.01 |
| 2 | -0.11 (fail) | -0.08 (fail) | -0.06 (fail) |

12 runs pass setup timing and the three 2 ns runs fail. The smallest passing period in the sweep is 4 ns at all three utilizations. All 15 runs finish with 0 DRC violations. The worst path runs from `uart_rx_inst.prescale_reg[9]` to `uart_rx_inst.data_reg[0]`.

- Final area is nearly independent of period from 10 ns to 4 ns (spread about 1% at each utilization), and 15-18% larger at 2 ns than at 4 ns.
- At 4 ns, raising utilization from 30% to 60% reduces final area by 4.2% and wirelength by 7.6%.
- Power rises 1.9-2.1x from 8 ns to 4 ns, and 1.9-2.3x from 4 ns to 2 ns.

### Held-out run (2.5 ns, 60% utilization)
| Quantity | Predicted | Measured |
|---|---|---|
| Setup timing | Pass, WNS = TNS = 0 | Pass, WNS = TNS = 0 |
| Worst setup slack | +0.19 ns | +0.19 ns |
| Hold | no violations | no violations |
| Final DRC | 0 | 0 |

The final GDS merge of this run failed because the `klayout` Python module was not installed. Timing and routing had already completed.

### Predictions P1-P4
| ID | Predicted | Measured | Verdict |
|---|---|---|---|
| P1: minimum period at 45% | 3.3 ns | 4 ns smallest passing run (about 2.15 ns by interpolation) | Wrong |
| P2: area vs period | rises about 10% near the limit | synthesis area 4562 µm² in all runs; final area flat to 4 ns, larger at 2 ns | Wrong |
| P2: area vs utilization | final area falls 2-5% | falls 3.6-4.2% (4-10 ns) | Right |
| P3: module with worst path | `uart_rx` | `uart_rx` (endpoint differed) | Right |
| P4: hold-fix cells | none, or under 1% | no hold violations in the 2.5 ns run | Right |

## Status against the Week 1 criteria
| Criterion | Result | Evidence |
|---|---|---|
| F1-F6 pass, loopback of 256 random bytes with 0 mismatches | PASS | `results/Regression_log.txt` |
| Flow configuration and SDC in the repo, relative paths | done | `flow/config.mk`, `flow/constraint.sdc` |
| One generous-period run to a layout | done | `results/generous_run.log`, `report/Generous_Run_Report (1).pdf` |
| Day-0 check | done (Crucible failed, ORFS fallback used) | `report/day0.log` |
| Predictions P1-P4 written before the sweep | committed December 21 | `predictions/predictions.md` |

## Repository map
| Path | Contents |
|---|---|
| `rtl/` | the three ORFS UART files, unmodified (MIT headers kept) |
| `tb/` | `tb_uart.v` (F1-F6), `tb_one_byte.v` (waveform demo) |
| `flow/` | `config.mk`, `constraint.sdc` |
| `predictions/` | P1-P4 and the held-out prediction |
| `results/` | regression and run logs, layout image, sweep and final reports |
| `report/` | generous-run report, Day-0 log |

## Licence
Code, scripts and testbenches: Apache-2.0 (see `LICENSE`). Report, specification and figures: CC BY 4.0. Third-party files (the three UART sources, MIT): see `THIRD_PARTY.md`.

## AI-use disclosure
- Testbench (`tb/`): the first draft of F1-F6 and the one-byte demo was written with AI assistance. I ran it on the RTL.
- Tool set-up and debugging help (Crucible, Quartus/ModelSim): accelerated using AI, checked by running the commands myself.
- Used to gain better reasons for P1 and P4 for the predictions and basic documentation template creation.
