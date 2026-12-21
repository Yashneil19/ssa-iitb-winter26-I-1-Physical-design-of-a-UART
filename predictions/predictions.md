# Predictions P1-P4 (commit BEFORE the first sweep run)

Platform: SKY130hd, time unit: ns, I/O delays 20% of the period, clock latency 0.290 ns on the real and virtual clocks.

**Basis (generous run, period 10 ns, utilization 30%):** worst slack about +5.9 ns at timing-driven placement; no setup or hold violations after CTS or routing; cell area 4562 um^2 after synthesis, 5160 um^2 after routing (35% utilization); global-route wirelength 18140 um.
The 10 ns run was synthesized and repaired for a relaxed target, so the numbers below are extrapolations from one data point and carry wide uncertainty.

## P1. Smallest passing clock period at 45% utilization
**Prediction: 3.3 ns** (plausible range 2.8 to 4.2 ns).

Reasoning:
- A worst slack of +5.9 ns at T = 10 ns implies a worst path of about 4.1 ns, including clock-to-Q and setup. That path was built for area, because the tools had 5.9 ns to spare.
- Tightening the target makes ABC map for speed and lets repair_timing upsize and buffer cells. On a small counter-and-FSM design I expect this to remove roughly 20% of the delay, giving about 3.2 ns.
- Detailed routing parasitics and CTS skew add roughly 0.1 to 0.3 ns that the placement-stage number does not include, which brings the estimate to about 3.3 ns.
- The I/O paths have only 0.8 T of budget because of the 20% input and output delays. Even if the I/O path delay is about 2.1 ns, T >= 2.1 / 0.8 = 2.6 ns, so I expect the internal register-to-register path, not the I/O constraint, to limit the period.

## P2. Area versus clock period; effect of utilization
**Prediction:**
- Cell area after synthesis stays nearly flat (within about 2%) from 10 ns down to about 5 ns, then rises as the period approaches the limit: about +10% (4562 -> about 5000 um^2) at the tightest passing period. Final design area after routing rises by a similar amount (5160 -> about 5700 um^2).
- Utilization does not change the synthesized cell area, because synthesis does not see utilization. It sets the die and core size, which scale as about 1 / utilization (the 30% run has a core of about 14,700 um^2; 60% is about half of that).
- Final design area after routing falls slightly as utilization rises (a few percent, about 2 to 5%), because tap cells scale with core area and shorter wires need fewer repair buffers.

Reasoning:
- ABC and repair_timing trade area for speed only when the constraint is tight. At 10 ns the area is already near the minimum, so the curve is flat at first and bends upward near the limit.
- The growth from 4562 to 5160 um^2 in the generous run (+13%) is taps, clock buffers and repair cells, none of which depend on the period except repair cells.

## P3. Which half holds the worst setup path at the tightest period
**Prediction: uart_rx.**
Logic it passes through: the 19-bit prescale counter, meaning the `prescale_reg > 0` zero detect and the decrement chain, then the load mux into `prescale_reg` that selects between decrement and the load values `(prescale << 3) - 1`, `(prescale << 2) - 2` and 0. The endpoint is a high bit of `prescale_reg`, and the path starts at a `prescale_reg` bit or at a `prescale` input.

Reasoning:
- TX and RX both have a 19-bit prescale counter with the same decrement and the same `(prescale << 3) - 1` reload.
- RX has more select logic in front of that counter. It chooses among three load values and a decrement, and the choice depends on several `bit_cnt` comparisons (`> DATA_WIDTH + 1`, `> 1`, `== 1`) and on `rxd_reg`. TX has only two load values (`(prescale << 3) - 1` and `(prescale << 3)`) and simpler `bit_cnt` decisions.
- More mux depth in front of the same arithmetic should make RX the slower half.

## P4. Does hold fixing add cells at the tightest period?
**Prediction: No.** Hold repair adds zero cells, or at most a handful (under 1% of the cell count).

Reasoning:
- Register-to-register hold slack does not depend on the clock period, only on clock-to-Q (about 0.3 ns or more) against hold time and skew. The design is small, so skew is small, and the generous run already shows no hold violations.
- Input hold slack improves with the 20% input delay (0.2 T = 0.66 ns at 3.3 ns) plus the 0.290 ns virtual-clock latency, which together exceed the clock insertion delay to the flops. Output hold requirements are relaxed by the output delay.
- Tightening the period therefore does not move any hold path toward violation.
