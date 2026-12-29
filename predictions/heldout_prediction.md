# Held-out prediction

Held-out point (not in the sweep): **period 2.5 ns, core utilization 60%** (SKY130hd, ns).
The sweep used periods 10, 8, 6, 4, 2 ns and utilizations 30, 45, 60%.
Same `config.mk` and `constraint.sdc` as every sweep run; only the SDC period (`set clk_period 2.5`).

## Prediction
| Quantity | Prediction |
|---|---|
| Setup timing | **PASS** (WNS = 0.00, TNS = 0.00)|
| Worst setup slack (`worst slack max`) | **+0.19 ns** |
| Hold | no violations, no hold-repair cells |
| DRC (final detailed-routing iteration) | 0 |

## Evidence from the sweep
- At 2 ns the slack is -0.11, -0.08, -0.06 ns for 30, 45, 60%, and at 4 ns it is 1.01, 0.99, 1.01 ns. So at 2.5 ns (assuming a linear change), the best fit value is close to 0.19 ns.