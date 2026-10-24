<!-- model-sha1: dd9b5b935bc1ad8afe50a12f6d9d61b78edf1680 | repo-head: 1278b53b | written: 2026-10-25 -->
# PREREG SP.DY1 — Tier 0: where the monetary unemployment response is lost (RULING R333, register §1.-1000)

Written before any run. DIAGNOSTIC: no model change. The class band for +100 bp is +0.11..+0.22 pp; the record gives +0.05 (R0) / +0.10 (MCE) /
+0.06 (HY) with GDP −0.28 / −0.34 / −0.36 (SPH2AR5L1 class table). R211's test (SP.A) is carried (PREREG of R333).

## Method (`tools/sp_dy1_u.m`, R0, the class table's eps_i arm: res_AU_I_GAP and its belief partner +0.25 at Q1; T = 60)
The labour accounting, exactly: AU_U_GAP = 100(1−ū)(1 − exp(N_LEVEL − 0.5·LFP_GAP)), N_LEVEL = log AU_N − AU_NSTAR_L; AU_N = AU_N_MKT + AU_N_NMK +
AU_N_M + AU_N_AG (checked); AU_N_MKT = AU_L_MKT / exp(AU_HRS_TR_L + AU_H_GAP + AU_HMKT_REL_L). Deviations from the no-shock path at Q1..Q20 for each
object; at the u peak, the linearised split of Δu into (a) market hours, (b) hours per worker (H_GAP), (c) the other sectors' heads, (d)
participation (−0.5·ΔLFP), and the residual of the linearisation; the Okun ratio Δu / ΔY_GAP at the u peak and at the GDP trough; the market-hours host's
own terms (EC, momentum, the output-gap and its-change legs, the PAC expectation) cumulated to the hours trough.
## Bars
C0: the probe's u peak reproduces the class table's R0 cell +0.0458 @Q10..12 to 1e-3. C1: the split closes to 5 % of Δu at the peak. No outcome predicted.

## Result, part 1 (2026-10-25; evidence/sp_dy1/sp_dy1_u.txt) — C0 PASS (+0.0465 @Q12 vs the class table's +0.0458), C1 PASS (split residual 0.3 %)
Split of the u peak (+0.0465 pp @Q12): market hours **+0.092**, hours per worker **−0.044** (absorbs about half), non-market heads +0.009, mining
+0.001, participation −0.011 (discouraged workers); Okun 0.18–0.21. Market hours RISE in Q2–Q3 (+0.006..+0.008 %) and trough only at Q13 (−0.148 %)
against the output-gap trough at Q8 (−0.26 pp). The market-hours host, cumulated to its trough: EC −0.329, momentum −0.118, change-of-gap leg
−0.047, **demand-gap leg +0.081** (au_l_ygap_sr −0.040, ported reference b5_n, WRONG-SIGNED), **PAC expectation of the target's cyclical component
PE_HAT +0.268** (cancels most of the EC pull: the cyclical target falls and is expected to recover, so the host waits), other legs −0.003.
## Addendum A (before the run): `tools/sp_dy1_knock.m` — post-compile switches, each alone then together: au_l_ygap_sr = 0; au_alpha_h_y = 0;
every h_pac_l_component2_* = 0 (PE_HAT off). Read-out: the u peak per variant against the band 0.11..0.22. Diagnostic; nothing lands.

## Result, part 2 (Addendum A, evidence/sp_dy1/sp_dy1_knock.txt) — u peak per switch, GDP trough unchanged (−0.280..−0.281 %) in every variant
control +0.0465 @Q12 | au_l_ygap_sr = 0 +0.0492 | au_alpha_h_y = 0 +0.0797 | the 19 h_pac_l_component2_* = 0 (PE_HAT off) **+0.1011** | all three
+0.1383 @Q11 (inside 0.11..0.22). The weak response is the labour block's distribution of an unchanged output fall, not demand.
**Admissibility, read before any proposal:** au_alpha_h_y 0.0891 is the AU ex-COVID estimate (t 1.93, SP.A's `sp_a_hours_law.txt`; live since SP.C1),
so zeroing it imposes against an estimate — attribution only. PE_HAT off removes a PAC expectation component (the ECB-BASE structure SP.K4b landed
for business investment, DB1.4's `kind dl`) — attribution only. The demand-gap leg is worth +0.003. MCE's u peak on the record (+0.10, class
table) ≈ R0 with PE_HAT off: the R0–MCE gap in this cell is the belief companion's expectation of the hat target.
## Addendum B (before the run): `tools/sp_dy1_knock2.m` — R211's arm set (SP.A `sp_a_speeds_knob.m`'s statistics, T = 200, class-table impulses):
eps_i u@Q10, peak, GDP trough, Okun, CPI y/y trough; eps_g u peak and Okun; eps_s lobe ratio (R198a bar 0.50) — for: control; au_l_ygap_sr = 0;
h_pac_l_component2_var_AU_L_HAT_lag_1 = 0 only (the expected-recovery loading); PE_HAT off; all three. Plus the fidelity read on eps_i: the live hat
state AU_L_HAT and pe_l_hat paths Q1..Q24 (does the companion expect the recovery sooner than the live law delivers?). Diagnostic; nothing lands.

## Result, part 3 (Addendum B, evidence/sp_dy1/sp_dy1_knock2.txt) — R211's arm set; GDP (−0.28) and CPI (−0.09) unchanged in every variant
| variant | eps_i u@Q10 / peak / Q20 | Okun | eps_g u | eps_s lobe ratio (bar 0.50) |
|---|---|---|---|---|
| control | +0.044 / +0.047 @Q12 / +0.016 | 0.166 | −0.312 | 0.883 |
| au_l_ygap_sr = 0 | +0.049 / +0.049 / +0.016 | 0.176 | −0.344 | 0.649 |
| expected-recovery loading (AU_L_HAT lag) = 0 | +0.078 / +0.081 / +0.025 | 0.286 | −0.381 | 0.698 |
| PE_HAT off | +0.090 / +0.101 / +0.033 | 0.361 | −0.434 | 0.479 |
| ygap_sr = 0 + PE_HAT off | +0.096 / +0.105 / +0.032 | 0.374 | −0.417 | 0.533 |
No variant flips the sign (R211's SP.A failure mode); every side arm moves toward the class (eps_g band −0.44..−0.19; AU raw Okun 0.24–0.31).
**Fidelity:** on eps_i the live hat state AU_L_HAT falls to −0.258 (×100) at Q12, while pe_l_hat is POSITIVE from Q2 (+0.014, +0.023 @Q8, +0.041 @Q12):
the companion expects the hat target to rise for the ten quarters in which it falls.
## Addendum C (before the run): `tools/sp_dy1_pe.m` — pe_l_hat on eps_i split by loading (h_k × the state's deviation), Q1..Q24, and the live
L_HAT law's drivers (AU_Y_GAP leg, real-wage leg) beside the companion's (AU_YHAT_NM) on the same arm. Diagnostic.

## Result, part 4 (Addendum C, evidence/sp_dy1/sp_dy1_pe.txt) — C-PE closes (sum of loadings = pe_l_hat to 4.9e-17)
pe_l_hat on eps_i (×100) = the own-lag loading (h −0.116 on AU_L_HAT: +0.018 @Q8, +0.030 @Q12 — expected mean reversion) + the policy-rate loading
(h +6.2e-4 on AU_I_GAP: **+0.015 from Q2**, decaying) + the companion forcing (h +0.164 on AU_YHAT_NM: −0.012 @Q6, positive from Q12); the rest < 5e-4.
**The forcing mismatch:** the live hat law is driven by a_y·AU_Y_GAP(−1) (−0.024 @Q4, −0.066 @Q10, −0.060 @Q12) plus the real-wage leg (−0.013 @Q8);
the companion's law (employment.m M5 step E) is driven by a_y·AU_YHAT_NM(−1) (−0.019 @Q6, **+0.003 @Q12**) — a third the size and reverting by Q10.
The companion cannot carry AU_Y_GAP (a belief-VAR equation reads only its members; apply_live_n_target.m's header), so it forecasts a shallow,
fast-reverting hat target and the host waits for a recovery the live law delivers ten quarters later. Check N's class (a live PAC target's driver
the companion does not carry; "set membership is not specification equivalence"), on the dd model, where no satellite-fidelity guard runs.
**Tier 0 verdict:** the R0 monetary unemployment under-response is the hat companion's forcing (expectation) plus hours per worker (estimated,
admissible as is); not the host's speeds (R211). Nothing lands; the row question goes to the principal.

## RULING R334 (principal, 2026-10-25; options: build the companion on the live law / disclose and go to DY2 / Tier 0 more first): TIER 0 MORE FIRST
Measure, before any build, a hat companion forced by EXISTING belief members closer to the live gap, its h-vector re-minted offline.
## Addendum D (before the run): `tools/sp_dy1_remint.m`
**Frame:** a scratch copy of `blocks/employment.mod` (+ belief_core_*.inc), every parameter it shares with the compiled joint model set to the joint value
by name, then Dynare's own `pac.initialize('pac_l')` / `pac.update.expectation('pac_l')` (employment.m:189–190). **C0:** the unchanged companion
re-minted in this frame reproduces the joint model's 19 h_pac_l_component2_* to 1e-8 (relative to max |h|); otherwise the frame is wrong and nothing
below is read. **Forcing candidates** (the companion's AU_L_HAT law keeps rho 0.743 and a_y 0.257; only the object a_y multiplies changes), each an OLS
projection of the live forcing AU_Y_GAP(t) on belief members at t over the block's window from 1995Q1, ex 2020Q1–2021Q4, constant dropped from the law:
(a) AU_U_GAP alone (an estimated Okun map); (b) the output-side members AU_YHAT_NM, AU_QM_GAP, AU_YHAT_NMK_GAP, AU_YHAT_DW_GAP, AU_U_GAP. The dbase's
end date is printed (if it is a forecast-cut dbase, that is disclosed beside the coefficients). **Read-out** per candidate, in the joint model with the
re-minted h-vectors (both components and the GN correction) set post-compile: R211's arm set exactly as Addendum B, and the fidelity paths (AU_L_HAT,
pe_l_hat, the companion's forcing vs the live a_y·AU_Y_GAP leg). No outcome predicted; nothing lands.
**Addendum D′ (after a first run, before reading any candidate):** run 1 passed C0 on the hat loadings (8.3e-17) but the frame's component-1/GN values
differ from the joint's (all-PAC miss 0.29), and part 4 had set ALL minted PAC params, so its control row was not the record (eps_g −0.331 vs −0.312).
Fixed: only the h_pac_l_component2_* are set (every candidate leaves component 1 and GN unchanged, measured 0.0); the largest non-hat miss is printed.
Run 1's output is overwritten; its candidate rows are not read.

## Result, part 5 (Addendum D/D′, evidence/sp_dy1/sp_dy1_remint.txt) — C0 PASS (hat loadings 8.3e-17); control row = the record (+0.0465, −0.3118, 0.883)
dbase ends 2026Q2 (the record's vintage, not a forecast cut). **On history the record's companion forcing barely predicts the live one:** AU_Y_GAP on
AU_YHAT_NM R² 0.053 (coefficient +0.25), on AU_U_GAP alone R² 0.289 (−0.0087, t −6.87), on five output-side members R² 0.594 (AU_YHAT_NMK_GAP +2.82,
AU_YHAT_DW_GAP −0.97, AU_QM_GAP −0.63, AU_YHAT_NM +0.39, AU_U_GAP −0.015: collinear, implausible signs).
| forcing | eps_i u@Q10 / peak / Q20 | Okun | eps_g u | eps_s lobe | GDP / CPI |
|---|---|---|---|---|---|
| record (AU_YHAT_NM) | +0.044 / +0.047 @Q12 / +0.016 | 0.166 | −0.312 | 0.883 | −0.281 / −0.091 |
| (a) AU_U_GAP alone | +0.063 / **+0.081** @Q12 / +0.023 | **0.290** | **−0.361** | **0.649** | −0.279 / −0.091 |
| (b) five members | +0.084 / +0.091 @Q11 / +0.010 | 0.321 | −0.326 | 0.874 | −0.284 / −0.090 |
(a) moves every R211 arm toward the class with no sign flip; Okun enters AU data's raw 0.24–0.31; eps_g stays inside its band; the u peak stays below
the class band (+0.11). (b) adds +0.010 on the peak but nothing on eps_g or the lobe and halves u@Q20; its coefficients are not admissible as a law.
In both, pe_l_hat stays positive (the own-lag mean reversion −0.116 dominates); under (a) it is about half the record's from Q2 to Q12.
Component 1: the frame mints h_pac_l_component1_var_AUX_DIFF_10_lag_1 +0.169 against the joint's −0.024 (the L_O law's estimated coefficient is set in
employment.m, not in this frame); no candidate changes component 1, and the joint's values are kept.
