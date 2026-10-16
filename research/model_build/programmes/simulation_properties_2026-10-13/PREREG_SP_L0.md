<!-- model-sha1: 2447fc9171acd8bedf5c6e5bbc9b8c84cf0d0702 | repo-head: c18cc1c | flags:  | written: 2026-10-16 -->
# PREREG SP.L0 Tier 0 — the dwelling-investment host on Australian data, against FR-BDF 2026 and ECB-BASE (principal: "Dwelling investment vs ECB-BASE/FR-BDF")

Written 2026-10-16 before the run. Record 2447fc9171ac (SPK4BL1). Tool `tools/sp_l0_pacnls.m`, output `evidence/sp_l/sp_l0_pacnls.txt`, token
`SP_L0 PACNLS: DONE`, scratch copy (`tools/sp_l0_t0.sh`). No model change.

**The record's host** (AU_IH): Δln IH = EC·(TARGET(−1) − ln IH(−1)) + L1·Δln IH(−1) + pe_ih_o + GN·ΔO(−1) + pe_ih_hat + a_y·ΔAU_Y_GAP + 1·Δln POP
+ a_c·AU_DLN_PH(−1) + res; TARGET = O (trend labour supply) − 0.497·UC_H gap + 0.301·HD gap + 0.043·PH gap − 0.174·(p_IH − p_C)/100. EC 0.5397 is the
archived reference's (ported; the block's native fit 0.064, 8.4× slower), L1 0.567 estimated conditional on it (R89, E1-ih), a_y 0.218, a_c 0.548.
**FR-BDF 2026** (WP 1044 eq. 36–37): β0 0.11, β1 0.19, β2 0.49 on (Δy − trend), β3 0.05 on the existing/new price change, COVID dummies; target on
the PV of household disposable income, relative new (−1.43) and existing (+0.38) house prices, the centred real user cost. **ECB-BASE** (WP 2315
eq. 17 and the PAC equation, Table D.4): a0 0.096, a1 0.049, a2 0.227, θ 1.05 on (Δy − Δȳ); target on output, the user cost (−0.16), the relative
house price (+1.06), a trend.

**Measures (as K0).** PAC-consistent concentrated NLS: (EC, L1) grid (EC 0.002, 0.005, 0.01..0.30, 0.35..0.60 by 0.05 and 0.5397; L1 −0.30..0.80 by
0.05 and the record's), h re-minted per point in the block (`pac.update.expectation('pac_ih')`), the joint's pe histories rebuilt; legs a_y (ΔAU_Y_GAP)
and a_c (DLN_PH(−1)) linear, population growth imposed at 1 as in the record; ex-2020Q1–2021Q4 dummies primary, full sample beside it. **Alternative
accelerator (FR-BDF 2026 / ECB-BASE):** (Δln GDP − its ex-2020/21 mean) contemporaneous, in place of ΔAU_Y_GAP, at the optimum and at the record's speeds.
Controls C-H (block h = joint h at the record point), C-V.

**Reading rules (fixed now).** EC: the 95 % LR interval; 0.5397 REJECTED iff outside it; an interior interval excluding zero gives an identified
candidate (the optimum); reaching the grid's lower edge → unidentified, a calibration inside the interval goes to the principal. L1 the same. Legs: adopted
iff |t vs 0| ≥ 1.96; insignificant with the anchor rejected → the principal. The alternative accelerator: reported against the record's (t, BIC). Any
candidate → the principal with an R0 knock-out (h from the grid) BEFORE any clone; a clone runs Check MF and the PF leg FIRST (W3e covers AU_IH).

## Addendum A (2026-10-16, after the Tier 0, BEFORE the knock-out)
Tier 0 (`evidence/sp_l/sp_l0_pacnls.txt`; C-H 5.6e-17; T 115): EC interval 0.020..0.080 (optimum 0.05; the record's 0.5397 REJECTED, LR 236), L1 set
0.05..0.30 (optimum 0.20; 0.5665 rejected) — IDENTIFIED (FR-BDF 2026: 0.11 / 0.19; ECB-BASE 0.096); at the optimum a_y 2.24 on ΔAU_Y_GAP (t 2.52; the
anchor 0.218 rejected, t +2.28) — ΔAU_Y_GAP = Δy − Δpotential IS ECB-BASE's (Δy − Δȳ) object; a_c 0.49 (t 2.60; anchor 0.548 not rejected — kept). The
GDP-growth-less-mean proxy (FR-BDF's HP-trend object) fits 4 BIC better ex-2020/21 (2.76, t 3.20) but needs the SP.K4 trend convention; the gap form needs
none. Full sample: a_y 1.15 (t 2.31). R0 knock-out `tools/sp_l0_knockout.m` (h from the L0 grid): control; EC 0.05 + L1 0.20; a_y 2.24; all three. Measured:
dwelling investment AU_IH peak on eps_i, eps_g, eps_c, eps_s, eps_tot_perm; GDP on eps_i / eps_g; R0 solves. A diagnostic for the principal.

## Addendum B (2026-10-16, after the knock-out, BEFORE any ruling)
`evidence/sp_l/sp_l0_knockout.txt` (record 2447fc9171ac; grid check 5.6e-17; R0 solves on every variant). Dwelling investment AU_IH peak % (quarter):
| variant | eps_i | eps_g | eps_c | eps_s | eps_tot_perm | GDP eps_i / eps_g |
|---|---|---|---|---|---|---|
| control | −0.931 (Q6) | +0.324 (Q2) | +0.310 (Q2) | −0.729 (Q4) | −0.074 (Q200) | −0.266 / +1.197 |
| EC 0.05 + L1 0.20 | −0.809 (Q8) | +0.291 | +0.224 | −0.290 | −0.079 | −0.275 / +1.194 |
| a_y 2.24 | −1.164 (Q5) | +3.096 | +2.408 | −2.419 (Q3) | +0.081 (Q6) | −0.265 / +1.335 |
| all three | −1.352 (Q8) | +3.355 | +2.553 | −2.651 | +0.172 (Q8) | −0.304 / +1.349 |
The speeds alone are mild (a slower, later monetary peak). The accelerator at 2.24 multiplies the dwelling response to demand shocks about tenfold
(on G, 2.6× the GDP response) and is 4.6× FR-BDF's β2 0.49 and 10× ECB-BASE's 0.227. [inferred] The contemporaneous ΔAU_Y_GAP contains dwelling
investment itself (about 5 % of GDP), so OLS is biased upward by roughly s·var(e)/var(Δy); with dwelling-growth residuals several times GDP growth's
volatility that bias can be of order 1 — not measured here. The bar for the accelerator is the principal's.

## Addendum C (2026-10-16, BEFORE the run) — R259, R260
The principal ruled **R259**: clone-test EC 0.05 + L1 0.20 (lean; Check MF and the PF leg first). **R260**: the accelerator's simultaneity test
first. Tool `tools/sp_l1_simul.m` (output `evidence/sp_l/sp_l1_simul.txt`, token `SP_L1 SIMUL: DONE`; the live record, the L0 h grid, no model change).
AU_YER is the additive sum of its components (`consumption_joint.mod` AU_YER identity), so the dwelling-free output gap change is
ΔYX = ΔAU_Y_GAP − (Δln YER − Δln(YER − IH)). At EC 0.05 / L1 0.20 (the R259 candidate) and with (EC, L1) re-profiled per form, ex-2020/21 primary,
full sample beside it, a_c and the dummies as in L0:
(A) OLS on ΔAU_Y_GAP (the L0 row, reproduced); (B) OLS on ΔAU_Y_GAP(−1); (C) OLS on ΔYX; (D1) 2SLS of ΔAU_Y_GAP on ΔYX (instrument);
(D2) 2SLS of ΔAU_Y_GAP on lags 1–2 of ΔAU_Y_GAP; first-stage F printed for each. Also the predicted mechanical bias s·var(e)/var(ΔAU_Y_GAP)
(s the history-mean IH/YER) and FR-BDF's form without dwellings (Δln(YER − IH) less its mean).
**Reading rule (fixed now).** D1 is the candidate for a_y in the model's ΔAU_Y_GAP term when its first-stage F ≥ 10 (ΔYX strips the mechanical
part; common shocks such as interest rates are NOT removed, so D1 remains an upper-leaning estimate) [stated limit]; D2 beside it as the
lag-instrument check. Adopted iff |t vs 0| ≥ 1.96 (R89); when D1 lies outside D2's 95 % interval, or either is weak (F < 10),
the result goes to the principal with no candidate. Tested against the anchor 0.218 and against FR-BDF's 0.49. A candidate goes to the principal
with the knock-out row at that value before any clone.

## Addendum D (2026-10-16, after the simultaneity test, BEFORE any ruling)
`evidence/sp_l/sp_l1_simul.txt` (record 2447fc9171ac; grid check 5.6e-17; T 114; dwelling share s 0.0615). Ex-2020/21 at the R259 point (EC 0.05, L1 0.20):
A OLS ΔY_GAP +2.16 (t 2.43) — the predicted mechanical bias s·var(e)/var(ΔY_GAP) is +1.52, most of it; B ΔY_GAP(−1) −0.46 (t −0.63); C OLS ΔYX
(dwelling-free) −3.14 (t −4.20); **D1 2SLS ΔY_GAP | ΔYX −4.45 (t −3.23; 95 % −7.15..−1.75; first-stage F 181)**; D2 2SLS on lags −1.83 (95 % −12.6..+8.9;
F 1.7, WEAK); E FR-BDF form without dwellings −2.82 (t −3.66). Full sample: D1 −0.82 (t −1.44), C −0.72, E +0.10, D2 +0.39 (F 5.6). The speeds hold in every
form (EC intervals 0.002–0.03 .. 0.07–0.10). **Reading (rule above):** D2 is weak (F 1.7 < 10), so NO candidate; to the principal. Once the mechanical
part is removed the positive accelerator disappears: the primary sample gives a significant WRONG-signed estimate, and the full sample one insignificant
and negative. [inferred, untested] The negative sign may be composition (the 2000s mining boom raised non-dwelling output while dwellings fell) or
crowding out; ΔYX does not remove common shocks. Knock-out `evidence/sp_l/sp_l1_knockout.txt`: a_y 0 alone → dwellings on G +0.32 → +0.18, on +100 bp
−0.93 → −0.91; with EC 0.05 / L1 0.20 → on G −0.13 (Q17), on +100 bp −0.76 (Q8), on consumption −0.08, on FX +0.15 (Q11).

## Addendum E (2026-10-16, BEFORE the clone) — R261
The principal ruled **R261**: the accelerator stays at 0.218, labelled CALIBRATED and disclosed. Clone `tools/sp_l1_clone.sh` (`apply_SP_L1.py`:
dwelling EC 0.05, L1 0.20, the a_y label, pf_termpe prose for the new band [0.962, 9.695] q with AU_IH the slowest host). Bars, in order (stop at the
first failure → the principal): pilot ALL PASS; C1 no declaration change; P1 EC 0.05 / L1 0.20 in the joint (numeric); **H1: the clone's minted
h_pac_ih_* equal the L0 grid's at (0.05, 0.20) to 1e-9** (the knock-out measured the same model); Check RC PASS; export, then the PF leg (landing tier)
with `PF GATES ... ALL WALLS PASS` (W3e true; AU_IH's host root ≤ 0.99288 and the witness < 1e-2), `HYB PARITY ... TIER 1 STRUCTURAL WALLS PASS` and
Check MF exit 0; the mini (default LR arms + eps_pibar_au, eps_tot_perm, eps_g, eps_i) — every FAIL or MOVING row listed, none new outside the R96
family and the pinned-open set. Then the principal before any live chain.

## Addendum F (2026-10-16, after the clone) — every bar passes
Pilot ALL PASS; C1; P1; H1 2.8e-17; Check RC PASS; W3e TRUE (witness 8.54e-3), PF GATES ALL WALLS PASS, HY TIER 1 PASS, Check MF PASS; mini: no new row
outside the pinned-open set and the R96 family (two R96 rows inside the cap: MCE eps_pibar_au K_over_YSTAR −0.0133, AU_G MOVING −0.0004). §1.-878.
