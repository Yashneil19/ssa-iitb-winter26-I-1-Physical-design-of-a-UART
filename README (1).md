# I-1: Physical design of a UART (SKY130hd)

**Project ID:** I-1  
**Authors:** Yashneil Rawat (24b3907)  

## Summary
Physical design of the fixed ORFS AXI-Stream UART (`uart`, `uart_tx`, `uart_rx`) from RTL to GDS on SKY130hd. The repository holds the RTL regression (F1-F6), the flow configuration and constraint file, and a generous-period run (10 ns, 30% utilization) that completed from synthesis to final GDS with no errors. Crucible could not run the example flow (see `results/day0.log`), so the run uses OpenROAD-flow-scripts, the permitted fallback. The 12-run sweep and the prediction scorecard follow in later weeks.

## Requirements and tool versions
- Icarus Verilog (iverilog) 
- Crucible `igny` was installed but did not complete the example flow (details in `results/day0`)
- Linux or WSL2

## Results against the Week 1 criteria
| Criterion | Result | Evidence |
|---|---|---|
| F1-F6 pass, loopback of 256 random bytes with 0 mismatches | PASS | `results/Regression_log.txt` |
| Flow configuration and SDC in the repo, relative paths | done | `flow/config.mk`, `flow/constraint.sdc` |
| One generous-period run to a layout | done: 10 ns, 45% utilization, flow completed with no errors | `results/generous_run.log`, `report/Generous_Run_Report.pdf` |
| Day-0 check | done (Crucible failed, ORFS fallback used) | `results/day0.log` |
| Predictions P1-P4 written before the sweep | `<fill: commit hash and date>` | `predictions/predictions.md` |

### Generous-period run (10 ns, 45% utilization)
| Metric | Value |
|---|---|
| Cell area after synthesis | 4562 µm² |
| Design area after routing | 5160 µm² (35% utilization) |
| Setup / hold violations after CTS and after routing | none found |
| Worst slack (timing-driven placement) | about +5.9 ns |
| Setup WNS / TNS (final) | 0 |
| Hold worst slack | 5.9 ns |
| Total power | 0.785 mW |
| Global-route wirelength estimate | 18140 µm |
| Detailed-routing violations (final iteration) | 0 (iterations: 257, 99, 142, 19, 0) |
| Antenna violations | 0 |
| GDS check | all LEF cells have matching GDS cells; no orphan cells |

## Repository map
| Path | Contents |
|---|---|
| `rtl/` | the three ORFS UART files, unmodified (MIT headers kept) |
| `tb/` | `tb_uart.v` (F1-F6), `tb_one_byte.v` (waveform demo) |
| `flow/` | `config.mk`, `constraint.sdc` |
| `predictions/` | P1-P4, committed before the sweep |
| `results/` | logs, reports, tables |
| `report/` | PDF report, layout image |

## Licence
Code, scripts and testbenches: Apache-2.0 (see `LICENSE`). Report, specification and figures: CC BY 4.0. Third-party files (the three UART sources, MIT): see `THIRD_PARTY.md`.

## Demo
`<link to a recording of five minutes or less, or: live demo>`

## AI-use disclosure
Edit this so it is accurate for your work.
- Testbench (`tb/`): the first draft of F1-F6 and the one-byte demo was written with AI assistance. I ran it on the RTL.
- Tool set-up and debugging help (Crucible, Quartus/ModelSim): accelarated using AI, checked by running the commands myself.
