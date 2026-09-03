# PREREG — **LADDER ROW 2.4b: T14, THE NON-CREDIT `uc_k` TERMS ON `AU_RKB_GAP` — production's relative-price-of-capital leg `chi_rpk·(uc_k_ss/100)·rp_k` and its company-tax leg `alpha_CIT·tau_CIT_gap`, as LONG-RUN gains on the twin's user-cost gap (the P67D doctrine), with `AU_RP_K` minted as a named identity and the FINANCIAL BLOCK MOVED AFTER PRICES on two hoisted histories. A LIVE change to business investment; BOTH PF margin lines plus the `AU_IB_NM` line are clause 1.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 1e40c162 (the audit review §1.-297, tree CLEAN and PUSHED) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-03 -->
<!-- twin BEFORE (battery L24B): endo 365 (aux 66) | exo 122 | param 729 | mod_sha1 db059db95f06 | coverage 150/377 | TOTALGAP 108 / INSIDE 17 -->
<!-- BEFORE snapshot: equivalence_legs_BEFORE_2_4B.csv + biphasic_legs_BEFORE_2_4B.csv (copied after L24B, before any edit; md5 of the legs file identical to dd_twin/parity/equivalence_legs.csv at copy time) -->
<!-- PRE-STAGE FILES: snapshot_pre_2_4B/ (financial.m, financial.mod, run_pilot.m, fiscal.m, mining.m at HEAD 1e40c162); prices.m and dwelling.mod receive COMMENT restatements only (restored by git on a revert); financial_anchors.m and fiscal_cit_history.m are NEW and are deleted on a revert -->

## §0 THE OBJECT — a GAP with its own AR receiving terms from a static LEVEL identity
Production (`au_pac.mod:2774`, READ 2026-09-03):
`uc_k = (wacc − pibar_au) + 100·delta_k − (1 − delta_k)·cg_k + chi_rpk·(uc_k_ss/100)·rp_k + alpha_CIT·tau_CIT_gap`, a STATIC identity in %/q;
`rp_k = p_IB_level − pQ_level_nm` (:2777, PERCENT, SS 0); `uc_k_gap = uc_k − uc_k_ss` (:2783); `rKB_hat = rho_rKB_aux·rKB_hat(−1) + a_rKB_uc·(uc_k_gap(−1)/100)` with
`a_rKB_uc` derived as `100·(1 − rho_rKB_aux)/uc_k_ss` (compiled 33.8735), so the long-run object is `rKB_hat = uc_k_gap/uc_k_ss`. `model_facts` (fresh): `chi_rpk 1`, `uc_k_ss 2.4739`,
`alpha_CIT 3.5342 (= uc_k_ss/(1 − tau_CIT_ss))`, `delta_k 0.0134`, `rho_cg 0.85`, `rho_rKB_aux 0.162`.

The twin (`financial.mod:502`): `AU_RKB_GAP = au_rkb_i10y·AU_I10Y_GAP + au_rkb_ar_L1·AU_RKB_GAP(−1) − au_rkb_fisher·(AU_PIBAR − au_pi_ss) + res`, the analogue of
`uc_k_gap` (PERCENT/q, the demeaned real 10-y as the WACC proxy — `build_dbase.m:158`; the P67C bridge `AU_RKB_GAP = uc_k_ss·rKB_hat` in `business_inv.mod`),
with an OWN AR that P67D records as "the twin's reduced form for wacc's persistence". **Each new term is production's term in DEVIATION from its own steady
state** — `rp_k − 0` and `tau_CIT_gap − 0` (both SS 0 in production; `100·delta_k` is a constant and DROPS in gap form; `cg_k` is NOT carried — it becomes
constructible once `AU_RP_K` exists and is filed, not built, §6) — **entering as LONG-RUN gains under the P67D doctrine this equation already carries for the
Fisher term**: a static production coefficient `c` on a regressor `x` enters the twin's AR law as `(1 − au_rkb_ar_L1)·c·x`, so the long-run gain is `c` exactly and
the impact is deliberately `(1 − ar)` of production's (disclosed in `financial.m` since P67D).
- `rp_k`: the twin has `AU_P_IB_L` (prices.mod:1183, production's `p_IB_level` law exactly, ECM-zero-at-launch base) and `AU_P_QNM_L` (prices.mod:1329, the RULED
  DFD-IPD substitute for `pQ_level_nm` on the same launch base, `[A2a]`). ⭐ **THE BASE, NOT JUST THE NAMES (§8.2/§8.3):** both are 0 at the launch date by
  construction (prices CONTROL A-C2 asserts the `[A2b]` ECM gap is exactly 0 there), so `AU_RP_K = AU_P_IB_L − AU_P_QNM_L` is 0 at launch = production's SS 0;
  and both carry `+pi_ss_au`-class drift in production while the twin's `AU_P_QNM_L` carries the DATA's non-mining VA inflation — on HISTORY that is the
  substitute's own verdict (SUBST), and on the PF no-shock path it is R9's class (§2 P6). `AU_RP_K` is minted as a residual-free identity in `financial.mod`
  (production's `rp_k` :2777, PORT), so `cg_k` can read it later and Check H can see it.
- unit bridge: `rp_k` PERCENT → `(AU_RP_K/100)` FRACTION → × `chi_rpk·uc_k_ss` (%/q) → %/q. Production's own `(uc_k_ss/100)` is the bridge; `dyn_ols` refuses a
  product of two parameters in a fixed term (`parse_ols_style_equation.m:267`, "expecting (param expr)*(var expr)") so the twin writes `au_rkb_rpk*(AU_RP_K/100)`
  with the `/100` VISIBLE in the equation and `au_rkb_rpk = (1 − ar)·chi_rpk·uc_k_ss` DERIVED in `.m` from three READ values, asserted to 1e-12.
- `tau_CIT_gap`: `AU_TAU_CIT_GAP` (fiscal.mod:639, PORT of :3371, FRACTION both sides — `coverage_map_pin:394`); `au_rkb_cit = (1 − ar)·alpha_CIT`, no bridge.
- **The OLS is CONDITIONAL on the imposed terms** (the `au_s_uip` precedent, `financial.m:543`: "fixing every ported coefficient first and fitting the free ones
  against them makes the shipped equation internally coherent"; a split-estimated pair is the R1 §3 refusal). Because the imposed coefficients carry `(1 − ar)`
  and `ar` is estimated in the same equation, the OLS is run to a FIXED POINT on `ar` (set the three scaled coefficients → `dyn_ols` → re-read `ar` → repeat until
  |Δar| < 1e-12). ⚠ This also puts the FISHER coefficient inside the fixed point, where P67D set it once AFTER a single OLS run against a `.mod` placeholder
  (0.7722 vs the shipped 0.7672): the one-pass and fixed-point values are BOTH printed so that confound is a number, not a guess (P5).

## §0.1 THE ORDERING DECISION — measured, then chosen (the row 2.3b method)
The financial block estimates `AU_RKB_GAP` at PILOT step 4b; `AU_P_IB_L`/`AU_P_QNM_L` are prices' (7c) products and `AU_TAU_CIT_GAP`'s history is fiscal's (7g).
`dyn_ols` PARSES the `.mod` (trap 17), so the regressors must be on the dbase when financial runs. Facts read from the source (2026-09-03, after L24B):
1. **`financial.m` writes 23 series to the dbase; of those, blocks that run between 4b and 7c read exactly TWO** (`dd_twin/aux`-style sweep over every `.mod`
   declaration and every `dbase.<name>` read): `AU_PIBAR_US` (mining, step 5: `mining.m:236`, a CONSTANT `pi_ss_us` series, `financial.m:162`) and `AU_S_BAR`
   (prices, 7c: `prices.m:408`, `= −theta_rer_com·100·(AU_PCOM_BAR − mean)`, `financial.m:228`). `AU_S_GAP_LAG` (`financial.m:15`) is also built by
   `belief_core_dbase.m:29` when absent (`need()`), so the belief core is unaffected. Every OTHER financial product (`AU_I_AU`, `AU_I_LH`, the credit spreads …) is
   read only by dwelling (7d) and fiscal (7g).
2. **`financial.m` reads NOTHING that is not step-1 data** (the same sweep against `build_dbase.m`), so moving it later loses no input and gains the three it needs.
3. **Both hoisted histories need no model** (data + one ported parameter each), the `dwelling_deflator.m` shape exactly. **The CIT history needs prices**: fiscal's
   window `e7ok` (`fiscal.m:84-90`) requires ten series finite, one of which (`AU_TAU_GST_GAP`) is prices' (7c) — so the CIT hoist must sit AFTER prices, and its
   window rule is copied VERBATIM (the seed date fixes every later value; STEP E's history window is 1993Q3..2026Q1, before the 1995Q1 OLS start, so the OLS
   sample is UNCHANGED — asserted in `financial.m`).
⇒ **ROUTE:** `blocks/financial_anchors.m` (NEW, PILOT 4b: `AU_PIBAR_US`, `AU_S_BAR`) → 4c supply → 5 mining → 6 business_inv → 7a dwelling_deflator → 7b employment →
7c prices → **7c-i `blocks/fiscal_cit_history.m`** (NEW: `AU_TAU_CIT_GAP`) → **7c-ii `financial`** → 7d dwelling → 7e wages → 7f trade → 7g fiscal. The EQUATIONS
stay where they are (ownership and cherrypick unchanged); `financial.m` rebuilds the two anchors and `fiscal.m` rebuilds the CIT series, each ASSERTED identical to
1e-12 with NaN patterns agreeing (control C2, can be seen to fail). The rejected routes: (i) hoisting the `rp_k` inputs ahead of 4b would transcribe the whole
import-price/composite recursion (≈400 lines of `prices.m`) into a second file; (ii) moving the `AU_RKB_GAP` equation into `fiscal.mod` (7g, where every input
exists) would take the user cost out of the block that owns it and the report Check V/T read. Ordering claims in the sources that the move falsifies
(`mining.m:220/238`, `financial.m:1/9-15`, `prices.m:398-400`, `dwelling.mod:138`, `run_pilot.m:131`) are RESTATED with the old sentence kept `[superseded]`.

## §1 WHAT IS BUILT — `apply_2_4b.py` (every anchor asserted exactly once, dry-run first)
- **`financial.mod`**: `var` + `AU_RP_K`; `varexo` + `AU_P_IB_L`, `AU_P_QNM_L`, `AU_TAU_CIT_GAP` (foreign reads, trap 35/41); `parameters` + `au_rkb_rpk`, `au_rkb_cit`
  (placeholders, SET in `.m`); the `AU_RKB_GAP` law gains `+ au_rkb_rpk*(AU_RP_K/100) + au_rkb_cit*AU_TAU_CIT_GAP`; `[name='AU_RP_K'] AU_RP_K = AU_P_IB_L − AU_P_QNM_L;`
  (residual-free); the P67 comment block extended.
- **`financial.m`**: header/order comments restated; the two hoisted anchors captured before the block's own rebuild and asserted (C2a/C2b); `AU_RP_K`'s history
  built as the identity (NaN where either level is) BEFORE `dynare('financial')`, with the three foreign series asserted present (a message naming the order); the OLS
  range asserted unchanged (C4); the unit-class controls (C3); the fixed-point OLS replacing the single call at `:576` and P67D's post-OLS set at `:606`; the derived
  coefficients asserted (C1); a report section `(derived)` with the two DERIVED value lines and the one-pass vs fixed-point Fisher diagnostic; `'AU_RP_K'` in the
  cherrypick list (RULE 15).
- **`blocks/financial_anchors.m`** (NEW, 4b) and **`blocks/fiscal_cit_history.m`** (NEW, 7c-i): the hoists, `pprod` only, no model.
- **`fiscal.m`**: control C2c after the STEP E loop (the hoisted `AU_TAU_CIT_GAP` equals the rebuild to 1e-12); the STEP E write then overwrites identically.
- **`mining.m`**, **`prices.m`**, **`dwelling.mod`**: ordering comments restated `[superseded]`; the mining assert message names the hoist.
- **`run_pilot.m`**: the order above.
- **pins on green**: `coverage_map_pin` (`rp_k` PORT; `uc_k` adjudicated PARTIAL with the ledger: wacc → real-10y SUBST, `cg_k` absent-constructible, the two legs
  carried); `unit_bridges_pin` (no new PORTED tag — the two coefficients are DERIVED — backlog stays 317; the `/100` bridge recorded in the note of the `uc_k` row);
  `equivalence_pin` / Check Q / Check Z as the legs move; `twin_claims_pin` for the restated sentences; RDP triple/tallies (Check U).

## §2 PREDICTIONS
| # | prediction | kill / action |
|---|---|---|
| **P1** | `endo 365 → 366 (aux 66) \| exo 122 \| param 729 → 731`; `mod_sha1` changes | a different triple ⇒ Check S first |
| **P2** | the compiled joint `AU_RKB_GAP` line carries `au_rkb_rpk*(AU_RP_K/100)` and `au_rkb_cit*AU_TAU_CIT_GAP`; `AU_RP_K` compiled as `AU_P_IB_L-AU_P_QNM_L` (grep, C7) | absent ⇒ STOP |
| **P3** | PILOT ALL PASS under the new order; C2a/C2b/C2c to 1e-12; Check H PASS on `AU_RP_K` (identity, history = law); the OLS range unchanged (1995Q1..2026Q1) | a C2 failure ⇒ the hoist differs from the block ⇒ STOP; a changed OLS range ⇒ STOP (a sample change is not this stage) |
| **P4** | **LIVE**: ≥ 100 of 145 legs move; `business_investment_pct` moves by > 0.01 at peak on every one of the ten shocks; **read first** `eps_i/business_investment_pct` (−3.810 @Q10 vs cert −2.157 @Q11) and `eps_tot_perm/business_investment_pct` (+2.634 @Q200 vs +2.670 @Q55), with T15's comparator disclosed beside them (the twin's LR user-cost elasticity ≈ 77 % of production's — a disclosure, not a target). DIRECTION on `eps_i` is NOT predicted (the sign of `p_IB − pQ_nm` on a tightening is the measurement); on `eps_g/business_investment_pct` (cert −0.704 @Q14, twin +0.347 @Q31, DEFECT) the CIT stabiliser leg (a positive gap raises the CIT gap, the user cost, and lowers investment) is predicted to move the leg TOWARD the certificate | < 60 legs or no business-investment leg moving ⇒ the terms are not where they were put; STOP. `eps_g`/IB moving AWAY ⇒ recorded, not a kill (no flip) |
| **P5** | the OLS fixed point converges in ≤ 10 iterations (|Δar| < 1e-12); `au_rkb_ar_L1` moves from +0.2328 by < 0.05 and `au_rkb_i10y` from +0.7209 by < 0.10 (two new fixed regressors + the coherent Fisher term); the one-pass vs fixed-point Fisher difference < 1e-3 | non-convergence ⇒ C4 fails ⇒ STOP; a larger move is RECORDED (it is what conditioning on production's terms costs) |
| **P6** ⭐ (clause 1) | PF: every host `-> OWN`. **`AU_IB_NM`'s gap-drift RISES from 0.002 of the wall** — the `rp_k` regressor drifts on the no-shock PF path (`AU_P_QNM_L` at the price host's 1.52 %/q against `AU_P_IB_L` error-correcting to 0.678 of it + 0.322 of `AU_P_M_L`), the R9 class; predicted band **[0.05, 0.9] of the wall**; `AU_PQ_NM` own 1.5219e-2 ± 3e-4 (the price host reads `diff(AU_RKB_GAP)` at 0.0019); `AU_IH` gap-drift 0.165 ± 0.02 (the dwelling target does not read `AU_RKB_GAP`); phase-0/2 PASS, `pf_e2_e3` walls PASS | **any own-rate REFUSAL on any host ⇒ clause 1 REVERT**, and the finding is row 4b-M8's class (the drift of a relative-price regressor on the PF baseline), recorded with the printed margin — not argued past |
| **P7** | coverage 150 → **151** (`rp_k` PORT); `uc_k` stays not-PORT (adjudicated in the pin); Check C regenerates once | 150 or 152 ⇒ re-read the pin rows |
| **P8** | Check BR backlog unchanged at 317 (DERIVED tags); Check V two DERIVED lines; Check T fires on the restated ordering sentences (SUPERSEDED verdicts); Check Q on moved pin notes; Check U on the RDP triple/tallies; Check Z: new DEFECTs adjudicated OPEN with true notes; R-B3(a) `KILL at K0` = the per-vintage archive (`refresh_before.sh`) | Z grows unadjudicated ⇒ clause 2 |

## §3 CONTROLS
**C1** `chi_rpk`, `uc_k_ss`, `alpha_CIT` READ via `pprod`; after the fixed point `au_rkb_rpk/(1 − ar) = chi_rpk·uc_k_ss`, `au_rkb_cit/(1 − ar) = alpha_CIT`,
`au_rkb_fisher/(1 − ar) = 1`, each to 1e-12. **C2** (a) `AU_PIBAR_US` and (b) `AU_S_BAR` hoisted at 4b equal the block's rebuild to 1e-12 with NaN patterns agreeing;
(c) `AU_TAU_CIT_GAP` hoisted at 7c-i equals fiscal's STEP E rebuild to 1e-12 (asserted in `fiscal.m`). Each can fail: change a coefficient in one place. **C3** units:
`AU_RP_K` is 0 at the launch date (both levels launch-zero — production's SS); sd(`AU_RP_K/100`) < 0.25 (FRACTION-scaled) while sd(`AU_RP_K`) > 10× that (PERCENT);
sd(`AU_TAU_CIT_GAP`) < 0.05 (a fraction tax-rate gap). **C4** the three regressors finite over `rangeOLS`; `rangeOLS` byte-equal to the pre-stage range
(1995Q1..2026Q1); the fixed point converged. **C5** Check D substring sweep in both directions on `au_rkb_rpk`, `au_rkb_cit`, `AU_RP_K`. **C6** RULE 15: `AU_RP_K` in
the `.mod` AND the cherrypick list. **C7** post-build grep of the compiled joint lines (P2). **C8** `diff_legs.py` vs BEFORE_2_4B with `biphasic_legs.csv` labels.
**C9** all three `pf_termpe` lines (`AU_PQ_NM`, `AU_IH`, `AU_IB_NM`) read from `<TAG>_pf.log` and quoted.

## §4 KILL CLAUSES — WRITTEN BEFORE THE BATTERY
1. `PILOT GATE` not ALL PASS / any BGP wall / a PF wall set regresses or any PF exhibit ABORTS (an own-rate REFUSAL on ANY host, `AU_IB_NM` included) ⇒ **REVERT**
   (restore the five files from `snapshot_pre_2_4B/`, `git checkout` the two comment-only files, delete the two hoist scripts, full restore battery). A K0 kill from
   R-B3(a) is the per-vintage archive, not a kill. ⚠ An abort in the stage's OWN instrument code on a non-pinning call is diagnosed and re-run under this prereg with
   an addendum (the M5B → M5C precedent); an abort in `pf_termpe`'s classification is clause 1.
2. Check **Z** grows **unadjudicated**, or TOTALGAP/INSIDE worsens **and** is unattributable ⇒ **REVERT**.
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT**, with these pre-registered qualifications:
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill; `T1:INVERTED` kills.
4. Any control fails ⇒ **STOP**.
5. Check **H** disagrees with any residual-free identity this touches (`AU_RP_K`, the hoisted anchors) ⇒ fix the construction.

## §5 NOT PROPOSED, SAID PLAINLY
The credit-spread chain (`wacc`, `i_LB_firms`, `i_BBB`) is a CLOSED ruling (R-B3 §1.-89/§1.-195(9)) — the real 10-y stays the WACC proxy. `cg_k` (the smoothed
capital gain, `−(1 − delta_k)·cg_k`) is not built here: it is constructible once `AU_RP_K` exists (`cg_k = rho_cg·cg_k(−1) + (1 − rho_cg)·ΔAU_RP_K`) and is filed as
row 2.4c so that this stage's attribution stays on the two terms T14 named. No coefficient is tuned; T15's number is disclosed beside the legs, never targeted.

Battery **`L25A`** (`git ls-files dd_twin/L25A.done` empty — FREE); on green: `refresh_before.sh L25A`, pins/RDP, closing pass **`L25B`**. Ledger row 2.4 → LANDED
(2.4a + 2.4b) with the register entry in the same commit; row 2.4c (cg_k) named in the SYNTHESIS addendum before it is added to the ledger.

## §A1 ADDENDUM (2026-09-03, after battery `L25A`) — the build ABORTED in its OWN control C3, before any model ran
`L25A_pilot.log:4086`: `ROW 2.4b (C3): AU_RP_K is not 0 at its launch quarter -- the two levels are on different bases (§8.2)`, at the first
line of the financial block (7c-ii); every later leg of the battery aborted on the truncated database (trap 63) and `L25A.done` is the record of
that, not a measurement. **The prereg's §0 premise was FALSE**: it said both levels are 0 at the launch date "by construction (prices CONTROL A-C2)".
A-C2 asserts the `[A2b]` ECM GAP is 0 at launch, i.e. `AU_P_IB_L(i0n) = AU_P_IB_STAR_L(i0n) = omega_pib·AU_P_QNM_L(i0n) + (1 − omega_pib)·AU_P_M_L(i0n)`
— the ECM-ZERO-AT-LAUNCH base, §8.3's THIRD convention, which §0 itself cited and then misread — while `AU_P_QNM_L` is launch-zero one quarter earlier
(`i0c = 1`, `i0n = 2`). The raw difference therefore carries a BASE OFFSET `−(1 − omega_pib)·(AU_P_QNM_L − AU_P_M_L)(i0n)` that production's `rp_k`
(SS 0 with both levels 0) does not. C3 was written to fail on exactly this and did, on data, before `dynare()`.
**Fix (the M5B → M5C precedent: an abort in the stage's own instrument code on a non-pinning call, diagnosed, re-run under this prereg):** the object
production's leg reads is the deviation from its steady state, so `AU_RP_K = AU_P_IB_L − AU_P_QNM_L − au_rpk_launch`, the raw difference minus its
value at the family's launch quarter, carried as a NAMED parameter SET from the data (the `AU_Q_GAP`/`au_q_gap_launch` idiom, P57 class: a constant, no
economics; `cg_k` reads the CHANGE and is untouched). C3 is restated as the stronger control: the offset must equal the base algebra
`−(1 − omega_pib)·(AU_P_QNM_L − AU_P_M_L)(i0n)` to 1e-10 with `omega_pib` READ, and the re-centred series is 0 there. `apply_2_4b_fix.py` (on top of
`apply_2_4b.py`; every anchor once). P1 becomes `param 729 → 732` (`au_rpk_launch` added). No other prediction changes; the relaunch is **`L25B`**
(landing) / **`L25C`** (closing); `L25A` stays as the aborted record.

## §A2 ADDENDUM (2026-09-03, after battery `L25B`) — the build ABORTED in its OWN control C4, again before any model ran
C3 now PASSES with the offset equal to its algebra (`AU_RP_K` launch offset −1.293174e-01 = −(1 − omega_pib)·(pqnml − pml)(i0n), re-centred to 0 at
1993Q2). The next control fired: `ROW 2.4b (C4): AU_RP_K is not finite over the whole OLS range`. Measured on the aborted run's database: `AU_P_IB_L`,
`AU_P_QNM_L`, `AU_P_M_L` are finite 1993Q2/Q1..**2025Q4** (the composite's inputs end there) and `AU_TAU_CIT_GAP`'s window is 1993Q1..**2025Q4**, while the
block's `ok` range (`AU_I10Y_GAP`, `AU_I_GAP`, `AU_S_GAP`, `AU_RKB_GAP`) reaches **2026Q1**. The user-cost equation cannot be estimated at a quarter where its
regressors do not exist, and a fabricated quarter is forbidden (§8.4). P3's "a changed OLS range ⇒ STOP" was written to force exactly this pause; the
resolution is the narrowest one: **`rangeRKB` = the OLS range cut to the last quarter every regressor exists (2025Q4), ONE quarter shorter, used for the
`AU_RKB_GAP` OLS only** (`rangeOLS` unchanged for `AU_S_GAP` and the 10-y comparator), with the SAMPLE EFFECT measured — pass 0 (new terms at 0) on `rangeRKB`
against the previous twin export's `au_rkb_i10y +0.7209358307` / `au_rkb_ar_L1 +0.2328211852` (READ from `twin_model_object.json`, L24B's export, stamp
2026-09-03T15:59:12) — and printed in the block report, so the conditioning effect and the sample effect are two numbers, not one. P5 gains: the sample
effect on both estimates is expected < 0.01. `apply_2_4b_fix2.py` (on top of A1). Relaunch **`L25C`** (landing) / **`L25D`** (closing); `L25A`/`L25B` stay as
the two aborted records (the M5B class: the stage's own instrument code, non-pinning calls, diagnosed and re-run under this prereg).

## §5 OUTCOME (2026-09-03, battery `L25C`; register §1.-298) — LANDED on the third build
| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | `endo 366 \| exo 122 \| param 731` (732 after A1) | `endo 366 (aux 66) \| exo 122 \| param 732 \| mod_sha1 71cf3a4c19ca` | EXACT |
| P2 | the two compiled lines | `au_rkb_rpk*AU_RP_K/100+au_rkb_cit*AU_TAU_CIT_GAP`; `AU_RP_K = AU_P_IB_L-AU_P_QNM_L-au_rpk_launch` (consumption_joint.mod:2098/2152) | EXACT |
| P3 | PILOT ALL PASS; C2 to 1e-12; Check H PASS; OLS range unchanged | ALL PASS; C2a/C2b/C2c reproduced (C2c 0.00e+00); Check H PASS; **the user-cost range is 1995Q1..2025Q4, one quarter short (A2)**, sample effect −9.4e-5 / −8.8e-5 | MET except the range, resolved by A2 |
| P4 | ≥ 100 legs; IB > 0.01 on all ten shocks; `eps_g`/IB TOWARD | 133 legs; IB moved on nine of ten (`eps_c` 0.002 — REFUTED on that shock); `eps_g`/IB +0.3467 → −0.5753 vs −0.7040, TOWARD, DEFECT → ATTRIBUTED | MET on substance, refuted on `eps_c` |
| P5 | ≤ 10 passes; Δar < 0.05; Δi10y < 0.10; Fisher confound < 1e-3 | 10 passes; ar −0.0244; i10y +0.0229; confound 1.3e-3 | MET, MET, MET, refuted by 3e-4 |
| P6 | all OWN; `AU_IB_NM` in [0.05, 0.9]; `AU_PQ_NM` ±3e-4; `AU_IH` ±0.02 | all OWN; **0.009 (below the band)**; **+5.5e-4 (outside)**; +0.009 (inside) | clause 1 HELD; two size predictions refuted in opposite directions |
| P7 | coverage 151 | 151/377 after the `rp_k` pin row; `uc_k` PARTIAL | EXACT |
| P8 | BR backlog 317; DERIVED tags; T fires; Q/U/Z adjudicated | 317; V PASS; T's two candidates TRUE; Q 0 hard-stale; U PASS; Z 42 DEFECT all pinned (S4/S5 re-pinned with reasons) | MET |
Clause 3: five flips, four TOWARD, one `T1:LOBE-ORDER` with `t1b_sign_ok 1` (`eps_s/business_investment_pct`) pinned OPEN — not a kill as pre-registered. Clause 2: INSIDE 17 → 16 / TOTALGAP 108 → 109 attributed to that lobe's GDP effect on the appreciation shock — not a kill; re-pinned. Landed; closing pass `L25D`.
