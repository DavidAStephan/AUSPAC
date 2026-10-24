<!-- model-sha1: 0b94a2132b132c7b086a3a21e0db281b89e0f399 | repo-head: 5ea842c6 | written: 2026-10-25 -->
# SCOPE SP.DY2b — a long-rate valuation channel through household financial wealth (RULING R337, register §1.-1009)

Scoping only: nothing is built or run here. Written after the SP.DY2 Tier 0 (§1.-1007: the term premium reaches GDP only through the business user
cost) and R336's estimate (§1.-1008: the rate households pay does not load the long rate on AU data).

## 1. What the model already carries (read from `auspac/model/consumption_joint.mod`; values from `model_facts.py`)
| object | law | provenance |
|---|---|---|
| AU_FWSTOCK_GAP (household financial-wealth stock gap) | `(1−θ_fw)·FW(−1) + s_fw·AU_S_H_GAP(−1) + α_fw_y·AU_Y_GAP(−1) + α_fw_i·AU_I_GAP(−1)/100 + res` (:2990) | θ_fw 0.05, s_fw 0.0625 structural (the reference's XM-P4, ECB-MC eq. 52 stock-flow template); α_fw_y 0.10, **α_fw_i −0.675 calibrated in the reference** ("financial wealth falls with rates"); history on ABS 5232 data (SP.M1a, `fiscal.m:697`, residual = data − law) |
| AU_WEALTH_GAP | `ρ_w·W(−1) + (1−ρ_w)·(κ_ph·PH_GAP + κ_ihq·IH level gap − κ_debt·D2Y_GAP + **κ_fw·FW** )(−1)` (:2993) | ρ_w 0.9, κ_fw 0.5 ("calibrated conservative"), κ_ph 1 |
| consumption target AU_HH_TARGET | `… + a_c_w·AU_WEALTH_GAP(−1)` (:2216) | a_c_w 0.119 (consumption.m's G7 map, β_cp + a_c_w = 1) |
| AU_I_COE_GAP (cost of equity) | `AU_S_COE_GAP + ω_coe·(cash − i_ss − π*) + (1−ω_coe)·AU_I10Y_GAP` (:2462) | ω_coe 0.15 (the reference: "equity duration-long"); **read by NO equation in the dd model** (the reference's WACC user cost read it; SP.H2aR4 replaced the user cost's rate leg by a calibrated 10-year loading); history = the cash/10-year blend with the spread at 0 (`financial.m:890`) |

**The gap:** the valuation leg of household financial wealth reads the SHORT-rate gap, so a term-premium shock never reaches it; the one long-rate object
built for valuation (the cost of equity) is read by nothing. The household financial-wealth MPC itself is weakly identified on AU data
(`data/pac_blocks/results_fin_wealth_consumption.txt`: α_c_fw −0.017, t −0.2; the wiring note there says calibrate to the RBA's ~0.03–0.06 if insignificant).

## 2. The candidate row SP.DY2b (one equation, one estimate)
- **Specification:** AU_FWSTOCK_GAP's valuation leg reads the cost of equity, `α_fw_coe·AU_I_COE_GAP(−1)/100`, in place of `α_fw_i·AU_I_GAP(−1)/100` — the
  ECB-BASE / FR-BDF form (financial wealth revalues with the discount rate on long-duration assets). The cost of equity keeps ω_coe 0.15 (cash) and
  0.85 (10-year, = the expected short-rate path PV_I plus the term premium), so the MONETARY shock still moves it (through PV_I) and the term premium now does.
- **The coefficient, estimated (coefficient policy):** on the SP.M1a data history, the valuation regression of the FW stock's change net of the
  accounting flow (`ΔFW − s_fw·S_H(−1) + θ_fw·FW(−1)`) on the lagged cost-of-equity gap and the output gap; reported against the anchor it replaces
  (−0.675, the t vs the anchor as well as vs 0) and against the record's short-rate form on the same sample (which fits better is a measured fact).
  If unidentified: calibrate, disclose, and say so.
- **Data:** all in the repo — ABS 5232 household financial assets (A83722657A, SP.M1a's history), RBA F2 10-year (`au_10y`), the cash rate. No equity
  index is needed for the cost of equity as the model defines it (the equity spread's history is 0 by construction; disclosed).

## 3. What a Tier 0 would measure (no outcome predicted; the arithmetic below chooses WHAT to read, not the result)
- The estimate above, in the fiscal block's own frame (the history `fiscal.m` builds), reproducing a printed block statistic first.
- A scratch-clone knob (the FWSTOCK equation edited in the clone's joint .mod, the estimate set): R0 on the comparator's term-premium arm (GDP and
  consumption against FR-BDF 2026 −0.19 / −0.22) AND the class monetary arm (the cash-rate share of the valuation leg falls from 1 to 0.15, so the
  monetary consumption cell can move either way — PV_I carries the expected rate path); eps_g and eps_s as the R211-style side reads; S8 on the
  consumption host is not applicable (the channel enters the target, not the expectation).
- Scale to read, not predicted: the chain is FW (accumulates at 0.95) → W (smoothed at 0.9, weight 0.5) → the target (0.119) → the host (consumption's
  EC 0.07-class speed); a partial-equilibrium pass gives effects of the order of hundredths of a per cent per 100 bp, which is why the GE read, not
  this arithmetic, decides.
## 4. Risks and what it does not do
- It cannot reach FR-BDF's −0.22 consumption through this channel at the record's κ_fw and a_c_w unless the estimate is large; raising κ_fw or a_c_w
  against their own provenance is NOT in scope (it would be tuning toward a band; bands are warnings).
- W3e and the LR rows are the standing walls (a new long-rate leg in a stock that accumulates at 0.95 is a slow-mode candidate: read the LR mini at
  the screen and diff its FAIL rows against lr_pin).
- MCE/HY: the forward regimes carry the same law (HY keeps belief expectations; the stock is backward in all three), so all three move.
- Not in scope: an equity-price block, superannuation, housing-wealth changes (housing wealth already reads the short rate through AU_DLN_PH).
