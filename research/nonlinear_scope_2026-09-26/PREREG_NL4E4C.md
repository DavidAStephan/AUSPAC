<!-- model-sha1: 491d626c3d1793957fd89de87336d2afd63d48fe | repo-head: a321f05d | written: 2026-09-27, BEFORE any E4c build | R121, R129, register §1.-664 -->
# Pre-registration: NL4-E4c (the inventory-flow identity, exact stock difference) on the record a321f05d

**Governing documents.**
- `specs/SPEC_NL4-E4c_AMENDMENT.md` (for appending to `specs/SPEC_NL4-E3_E4.md`), read fully (§0-§4);
- R121 (the stock-difference re-spec after the earlier `AU_IAD_L`/`AU_IV_L` T0 K-REP miss);
- R129 (only NAMED STOPs stop a prediction row; every other §2 row is a disclosure).

## §0 The object, restated
`AU_IV_L = AU_IV_GAP*exp(AU_YSTAR_L) + AU_BUF_M` (supply.mod:1327 = joint:3081), with
`AU_IV_GAP = AU_IV_STOCK - AU_IV_STOCK(-1)` (supply.mod:1294), moves to the EXACT stock
difference `AU_IV_STOCK*exp(AU_YSTAR_L) - AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1)) + AU_BUF_M`. The
missing cross term is `IV_STOCK(-1)*(e^{Y*}-e^{Y*(-1)})` (T0's `wedge_c`, nl4_e4_t0.m:318). No
parameter, no variable, no new equation. `AU_IV_STOCK`/`AU_IV_GAP`'s own laws, λ/ψ, `AU_BUF_M`,
`AU_YHAT_DOM`'s and `AU_Q_DIV_L`'s linear inventory legs, the `AU_REST_DEM` projection rule, the
belief layer and production are all UNCHANGED.

**Finding 1 (the amendment): nothing is re-estimated.** No block's ESTIMATOR reads `AU_IV_L`,
`AU_REST_DEM`, `AU_XR_TLS`, `AU_TLS`, `AU_TLS_N`, `AU_SD`, `AU_SD_N` or `AU_GDPI_N` (the amendment's
own grep of `blocks/*.m`; the only hit, `fiscal.m:1021`, prints a report line and estimates
nothing). **C-PV is therefore STRICT**: no widening, and any parameter move is a STOP.

**Finding 2: the launch seam.** At the launch quarter k, `AU_REST_DEM(k)` moves by
`-S = -IV_STOCK(k-1)*(e^{YSTAR_L(k)}-e^{YSTAR_L(k-1)})`, and `twin_baseline.m`'s geometric launch
growth carries `-S*e^{gt}` forward permanently. E0 sizes S before any edit; a first-order seam
(`|S|/YER(k) >= 1e-4`) is a REFUSAL needing a ruling, not a build decision.

**Finding 3: the loop stays non-simultaneous**, one quarter lag
(`AU_Y_GAP(-1) -> AU_IV_STOCK -> AU_IV_L -> AU_YER`); the one contemporaneous path
(`AU_YER <-> AU_KB <-> AU_YSTAR_L <-> AU_IV_L`) changes coefficient from `IV_GAP*e^{Y*}` to
`IV_STOCK*e^{Y*}` but adds no new simultaneity class (HY-S/C-HY/pf_phase2 decide whether the
solvers mind).

## Build
`apply_NL4E4c.py [--root <dd_twin dir>]`. Dry-run on a scratch copy: every anchor applies exactly
once (verified on both the current tree and `git show HEAD:...`, since the tree carries E3r's
uncommitted `au_ldsh_*`/`AU_YHAT_DOM`/`AU_YHAT_NM` edits, which share no anchor with this row).
- **A0 (E0), before any write:** MATLAB-free scipy read of `dd_twin/data/dbase_updated.mat`.
  Computed on this tree (2026-09-27): K-REP0 max\|diff\| = 4.441e-16 (bar 4.508e-12, relative to
  `max|AU_IV_L|`=4.508) : PASS. NaN mask `AU_IV_L`==`AU_YSTAR_L` : PASS. **H** = 2.180002e-01 $bn
  (n=131 both-finite quarters). **BAR_L** = 0.5·H = 1.090001e-01 $bn. **Launch seam**: k=131
  (2025Q4), **S** = -2.063663e-02 $bn, **S/YER(k)** = -2.973402e-05, \|S\|/YER(k) = 2.973402e-05
  (refusal bar 1e-4 -- NOT refused). Check T phrase scan of every new text line: clean.
- **A1/A2 (supply.mod):** the exact equation (A1) and the superseded loop-direction comment (A2).
- **A3 (build_dbase.m):** the two-line `IVP_L`/`AU_IV_L` stock-difference history reconstruction.
- **A4 (supply.m):** CONTROL C-E4c ((i)-(iv), arm L >= BAR_L=1.090001e-01, NEG-A/B/C), inserted
  before CONTROL 8b-C3, BAR_L substituted as the E0 literal (%.6e).
- **A5, post-edit, MATLAB-free:** CHECK C-LIVE-SRC on the edited supply.mod line -- PASSED:
  `AU_IV_GAP` 0x; `AU_IV_STOCK(-1)` 1x; `AU_YSTAR_L(-1)` 1x; `AU_IV_STOCK` 2x; `exp(` 2x;
  `AU_BUF_M` 1x.

**C-PV** (`cpv_e4c.py`, strict): every block's `simulation/estimation/<block>/parameter-values.inc`
byte-identical, `simulation/identities/parameter-values.inc` byte-identical, and every
`h_pac_*`/`pac_*` literal compiled into `model/consumption_joint*.mod` (all four regime variants
present on this tree) value-identical -- no allowed set. Self-test negatives (perturbed inc, extra
parameter, deleted block) all fire.

**NEG-LOCK + C-LIVE** (`nl4_e4c_controls.py`, MATLAB-free once the joint is rebuilt): imports
`dd_twin/aux/check_identity_histories.py`'s own `parse_mod`/`translate`/`make_env`/`load_dbase` and
evaluates the NEW joint `AU_IV_L` equation on `evidence_E4c/pre/dbase_updated.mat` -- must breach
Check H's wall, with max residual == an independently recomputed H to 1e-9 relative. C-LIVE reads
A5's token counts off the compiled joint's own `AU_IV_L` line (order-independent, Dynare's
aggregation reorders operands) plus asserts `AU_IV_GAP` is still read on >= 2 other model lines.
Both directions verified against a hand-edited synthetic joint on the scratch dbase: PASS when the
joint carries the new law (residual 2.180002e-01 == H to 2.9e-15 relative); correctly STOPs (no
breach, wrong token counts) when the joint still carries the old law.

**C-NS arm L** (`nl4_e4c_controls.m`, R0, CWD `dd_twin/model`, the `nl4_e4_t0.m` idiom): bar
1.386346e-02 $bn (half of T0's own no-shock reading 2.772691e-02, `nl4_e4_t0.txt:49`). Not run here
(no MATLAB in this session); reviewed by eye against the `nl4_e4_t0.m`/`nl4_e4a_controls.m`
precedents line-for-line.

## Per-row gates (a failed gate STOPS the row and reverts it)
1. Apply (E0 does not refuse), then the pilot, judged by its log (0 `PILOT: ABORTED`, PILOT GATE
   ALL PASS). WALL 1 on `AU_IV_L`, WALL 2 exact.
2. Check H PASS on the owned rows (`AU_IV_L`, `AU_TLS`, `AU_TLS_N`, `AU_SD_N`, `AU_GDPI_N`); H3
   unchanged; `--negative` fires. NEG-LOCK breaches (its own construction, see above). C-E4c
   (i)-(iv) PASS, arm L >= BAR_L, NEG-A/B/C all fire. C-NS arm L >= 1.386346e-02. Check T PASS.
3. **C-PV (strict) PASS.**
4. **HY-S** (`LR_REGIMES=HY LR_ARMS=eps_pop_bar_B`) and **C-HY**
   (`LR_REGIMES=MCE,HY LR_ARMS=eps_c`), each calibrated first on the pre-tree.
5. **C-Q1** (`nl_baseline_snap`, `NL_TAG=E4c`, `NL_REF=E4cpre`): **Q1 \|ΔYER\| <= 0.005 % is a
   STOP.** Predictions (not STOPs unless named): \|ΔYER\| <= 0.01 % at Q4/8/20/40/100/200; u-gap
   <= 0.005 pp; rate <= 1 bp; terminal \|ΔY_GAP\| <= \|S\|/YER(k) + 1e-5.
6. The 16-arm mini: 0 new kill-class rows under R75/R96/R99; every arm solves; LR1/LR2 exact.
7. **pf_phase2 PASS**, then **gates-only: ALL WALLS PASS, W3E-R every host PASS** (±4e-4 of
   0.98825 on HH_COR; ±1e-3 other hosts).

## Predictions vs STOPs (R129: only NAMED STOPs stop)
Restated exactly as the amendment §2 marks them:
- **P0** (E0/anchors): STOP is the refusal at \|S\|/YER(k) >= 1e-4 (K-REP0 false is also a STOP,
  before any build). Measured: PASS, not refused (2.973e-5 < 1e-4).
- **P1** (Pilot): STOP under clauses 1/4.
- **P2** (Check H): owned-row FAIL is a STOP.
- **P3** (C-PV): any move is a STOP.
- **P4/P4b**: not STOPs (disclosure; the D3 knife-edge cells listed in the amendment §2 are
  disclosed, none pre-exempted).
- **P5** (HY-S/C-HY): false is a STOP (the §1.-648 class).
- **P6** (C-Q1): **Q1 is the named STOP** (\|ΔYER\| <= 0.005 %); every other P6 row is a prediction.
- **P7** (mini): clause-2 STOP conditions only (new kill-class row, or an arm NOT SOLVED/ABSENT).
- **P8** (pf_phase2/W3E-R): a REFUSAL is clause 1; the W3E-R wall is clause 3; the numeric margins
  quoted are predictions.
- **P9** (C-NS): below-bar is a STOP (means the old law is still compiled).

## Kill clauses (the amendment §4; clause 3 carried VERBATIM, per verifier (a))
1. PILOT ABORTED, HY-S/C-HY false, a PF own-rate REFUSAL, or Check H FAIL on an owned row → STOP.
2. Mini: a new unpinned LR FAIL/MOVING, or an arm NOT SOLVED/ABSENT → REVERT. Check Z growing
   unadjudicated falls here too.
3. NL4 wave-2 phase battery: a new D0 outside R96/R99; a lost D3 sign; any D5 wall (W3E-R FAIL or VOID); a D2′ implausible cell; LR1/LR2 not exact → REVERT.
   The R8 block holds 0 members (emptied by §1.-323, standing per §1.-324) and exempts nothing at this row; its instrument (the D6 parity battery) is retired (§1.-580). [Corrected 2026-09-27 per verifier (a) on E4b: earlier text said the block was "in force but inert" with "no register entry" emptying it, which misstated §1.-323/-324; no kill changes.]
   - **R8 (§1.-288):** "a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit."
   - **§1.-299 clause 3(b):** "from the next prereg, clause 3(b) reads `T1:INVERTED` as a kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class, pinned OPEN with both lobes' numbers."
   **Fragile pairs (lobe ratio ≥ 0.95, generated from `dd_twin/parity/biphasic_legs.csv` at pre-registration; the class table carries no lobe column, so this CSV is the only lobe source):**
  - `eps_s,business_investment_pct`: twin ratio 0.843116891039692, cert ratio 0.971497610061232, `t1b_sign_ok` 1, label LOBE-ORDER
  - `eps_ustar,cpi_inflation_qtr_pp`: twin ratio 0.999408453361844, cert ratio NaN, `t1b_sign_ok` 0, label T1b-NEGL
  - `eps_g,business_investment_pct`: twin ratio 0.465701091807692, cert ratio 0.98782663537861, `t1b_sign_ok` 1, label -
  - `eps_g,govt_investment_pct`: twin ratio NaN, cert ratio 0.97845309482671, `t1b_sign_ok` 1, label -
   The file belongs to the parity battery retired at §1.-580; no T1 label is scored this phase. Under the refined 3(b), an `INVERTED` label kills only on a NEW 1 → 0 `t1b_sign_ok` flip; an already-0 `INVERTED` on a fragile path is the row 0.7 knife-edge class, pinned OPEN with both lobes' numbers.
4. Any §3 control fails → STOP: any C-PV move, the Q1 C-Q1 bound, C-NS, NEG-LOCK, the E0 refusal
   (which means no build at all).
5. Check H breaks an identity this row does not own → fix the construction, never the pin.

A T0 CLOSE-LOW does not apply (T0 read BUILD). Comparator bands are warnings, not walls.

## Hand acts (before apply; battery-time, not built by the apply script)
- `evidence_E4c/pre/`: every `simulation/estimation/*/parameter-values.inc`;
  `simulation/identities/parameter-values.inc`; the block reports and mint files; the joint
  `.mod`s (`consumption_joint.mod`, `_hyb`, `_mce`, `_pf`) and `dbase_updated.mat`; the pilot_gate,
  tot_parking and fiscal reports.
- `nl_baseline_snap` (`NL_TAG=E4cpre`); calibrate HY-S and C-HY on the pre-tree (both read true);
  record the pre-row W3E-R reading.
- At landing: regenerate `twin_model_object.json` (the usual hand act; no pin edit is expected).

## Risks (R1-R9, per the amendment; unchanged, not reproduced here in full)
R1 the seam (bounded by E0); R2 `fin()`/mask handling (C-E4c (i)/(iii)); R3 Dynare operand
reordering (C-LIVE counts tokens, not strings); R4 the Jacobian change on the contemporaneous
Y*-K path (HY-S/C-HY/pf_phase2); R5 HH_COR's W3E-R margin after E3r/E4b (unknown until the
pre-row reading); R6 the D3 knife edges (§2); R7 the unexplained run-1 K-REP miss (a STOP+
diagnosis if C-E4c (ii) reads 1e-7-class, never a bar change); R8 the new BGP term
`IVS*·g·e^{Y*}` (~3e-6 of GDP); R9 the tot_parking T5 SELF-CHECK assert (component set unchanged).
