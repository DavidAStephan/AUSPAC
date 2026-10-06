<!-- model-sha1: 97c796fbd5f2c71402505eb9e8b2c064931eac97 | repo-head: 3c28165 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 -->
<!-- NOTE: the stamp's repo-head field records the head at model-object export time; the working
     tree HEAD at spec time is 98e6558d. model_facts --check reports FRESH (mod_sha1 matches the
     current au_pac.mod), so the object answers for the current tree. [stated] -->

# SD_GAP_SPEC — sd_gap diagnosis + import-deflator identity + share_iv_nom (2026-08-03)

**Role contract.** This spec is followed verbatim by implementers and attacked by reviewers.
Implementers may create/edit any `.m`/`.py` file named here. **No implementer touches
`dynare/au_pac.mod`** — every `.mod` change is a MAIN-SESSION-ONLY literal old→new block
(house style: `research/model_build/accounting_identities/nominal_pq_golive_2026-08-03/DESIGN_SPEC_v2.md` §"Main-session .mod
edits"; leading whitespace is a single TAB on every line). No MATLAB runs except serially in
the main session (W4 order). No commits.

---

## 0. Findings that shape the design

- **F0 [stated]** `sd_gap = yhat_E − yhat_au` (au_pac.mod:3486); both gaps subtract the same
  `ln_QN`, so `sd_gap ≡ ln_Q_E − ln_Q` identically. Measured (E14 post-rescale,
  `research/model_build/accounting_identities/weight_closure_2026-08-02/E14_measurement_pair.md`): std(sd_gap)=2.0692,
  std(yhat_au)=2.4668, ratio 0.839, max|sd_gap|=7.4744%, corr(yhat_au,yhat_E)=0.897.
  Harness: `gates/check_identities.m`, rng(12345), H=6000, burn=1000, REGIME=0.

- **F1 [stated]** The whole GDP-E block is **report-only by reference graph**: `ln_Q_E`,
  `yhat_E`, `sd_gap`, `ln_Q_div`, `yhat_div` appear ONLY in their own equations
  (:3470–3486), declarations (:198–201), the LT_Y trend group (:2048), the
  steady_state_model block (:4102–4106), the stoch_simul list (:4674), and comments.
  `theta_E` is referenced at :1547 (assignment) and :3472 (`ln_Q_E`) only
  (`model_facts.py theta_E`: value 0.1 compiled, 2 further live-code lines = the equation +
  its comment neighbourhood). Consequence: a `theta_E=0` counterfactual re-solve changes
  NOTHING outside these five variables.

- **F2 [derived; verify mechanically in W1]** Inventories contribute **zero** to sd_gap.
  `ln_Q` carries the `iv_gap` LEVEL (:2778); `ln_Q_E`/`ln_Q_div` accumulate
  `(iv_gap − iv_gap(−1))` (:3472/:3480), which integrates back to the same level. In
  ΔD ≡ Δln_Q_div − Δln_Q the `Δiv_gap` terms cancel term-for-term. The prompt's
  "level-vs-change asymmetry" candidate is a **non-driver**.

- **F3 [derived; assert in W1]** Exact one-line dynamics of the discrepancy:
  `ln_Q_E(t) − ln_Q_div(t)` evolves as `(prev) − theta_E·sd_gap(t−1)`, whence with
  `D ≡ ln_Q_div − ln_Q = yhat_div − yhat_au`:

      sd_gap(t) = (1 − theta_E)·sd_gap(t−1) + ΔD(t)

  sd_gap is an AR(1−theta_E)=AR(0.90) filter of the per-quarter growth wedge ΔD between
  the free expenditure Divisia and the VA identity. Stationary-AR amplification factor
  `1/sqrt(1−0.9²) ≈ 2.294`: a ~0.90 pp/q growth wedge suffices to produce std(sd_gap)≈2.07.
  **The "84% of the output gap" headline is mechanically a persistence-amplified quarterly
  growth-accounting wedge**; W1 measures std(ΔD) and closes this loop. EC half-life
  ln(0.5)/ln(0.9) ≈ 6.6 quarters.

- **F4 [derived from compiled weights + Check H]** The structural pass-through wedge:
  Σ w_e·m_e = w_qn_nm and Σ w_e·n_e = w_qn_nmk hold EXACTLY (weight closure, Check H). A
  uniform 1% demand impulse (all expenditure components +1%) moves `ln_Q_E` by 1% but
  `ln_Q` by only w_qn_nm + w_qn_nmk = 0.7679% — mining, dwellings and agriculture VA have
  **no demand feed** (q_m_gap reads pcom/yhat_us, :2402; dwellings is capital-supply-side,
  :2762; ag is weather, :2740). The residual coefficient w_qn_m+w_qn_dw+w_qn_ag = 0.2321
  is the per-unit broad-demand wedge. This is a **design property** (deliberately
  supply-driven sectors), not an accounting bug; whether the resulting sd_gap volatility
  is acceptable is what W1 adjudicates against F6.

- **F5 [stated]** Per-shock wedge peaks already on record (E14 run, 1-std, ×100):
  eps_q → sd_gap −0.3313 (vs yhat_au +0.2733); eps_pcom −0.1849; eps_i −0.0932;
  eps_g +0.0417; eps_iv −0.0263. The largest single driver is the market demand/supply
  reallocation shock eps_q, which enters `yhat_nm_dem` directly (+w_qn_nm·eps_q, :3524)
  with no expenditure counterpart.

- **F6 [stated; computed 2026-08-03 from repo raw ABS files]** The data counterpart is
  **reachable** (item D): ABS 5206 publishes Statistical discrepancy (E) and (P), both in
  the repo. SA chain-volume series: SD(E) = A2304116K (`data/abs_rba/abs_5206_vol.xlsx`
  Data1), SD(P) = A2303471K (`data/abs_rba/abs_5206_industry_gva.xlsx` Data1), GDP =
  A2304402X. Over 1993Q2–2026Q1 (n=132): **std(100·(SD(E)−SD(P))/GDP) = 0.5151**, mean
  −0.0207, **max|·| = 1.6205**. (SD(E)/GDP std 0.3168; SD(P)/GDP std 0.2859.) Reproduce:
  `python3 research/model_build/accounting_identities/sd_gap_2026-08-03/sd_gap_data_benchmark.py`. The model's sd_gap std is
  **4.0×** the data counterpart and its max excursion **4.6×**. Comparability caveat
  [inferred]: SD(E)−SD(P) = GDP(E)−GDP(P) in the data (deviations from averaged GDP
  cancel), which is the correct conceptual counterpart of ln_Q_E − ln_Q; but the data
  discrepancy reflects *measurement* error between two observations of one economy,
  while the model's reflects *specification* distance between two aggregators — treat
  0.5 pp as an order-of-magnitude target, not a calibration pin.

- **F7 [stated]** Import-deflator identity (item C): `w_m_ne + w_m_e = 0.95 + 0.05 == 1.0`
  exactly in binary64 (`(0.95+0.05).hex() = 0x1.0p+0`); the three level accumulators and
  `pi_m` are all in unconditional code (no @#if touches :2423/:3385/:3392/:3396); all three
  levels are in the same LT_P trend group (:2061) with SS = 0 (:4030/:4050/:4052). Full
  proof at W2 — the "two different import deflators" parked item is a **non-issue**.

- **F8 [stated]** `dynare/pins/CURRENT_IRF_PINS.txt` contains **0** lines matching
  `sd_gap|yhat_E|ln_Q_E|yhat_div|share_` (`grep -c` = 0 over a 110-line file). No pinned
  IRF reads anything this spec touches.

- **F9 [stated]** Check H hashes comment-stripped equation text
  (`check_weight_closure.py:126-127`): comment-only `.mod` edits do NOT trip check (j).
  Equation-text edits do, and require a deliberate `--print-eq-hashes` re-pin.

**Verdict shape (pre-registered, falsifiable by W1's numbers).** The ".mod comment claims":
"small" — expected **FALSE** (0.839 of the gap's own std; 4× the ABS counterpart);
"bounded/stationary" — expected **TRUE but only by theta_E** (the free wedge D is what
theta_E disciplines; W1's sub-window diagnostic tests whether D itself is I(1));
"intrinsic gross-vs-VA" — expected **PARTLY TRUE** (F4's 0.2321 pass-through wedge and the
supply-shock legs are intrinsic to the deliberate sector design; the magnitude claim was
never measured until E14). Nothing here pre-judges W1: if the decomposition says otherwise,
the numbers win.

---

## W1 — sd_gap decomposition diagnostic

**File:** `dynare/diagnostics/sd_gap_decomp.m` (new). A script (repo style), run as
`/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "sd_gap_decomp"` with
CWD = `dynare/` (startup.m puts diagnostics/ on the path — do not prefix the invocation).
Report: `sd_gap_decomp_report.txt` written **self-locating** next to the script
(`fullfile(fileparts(mfilename('fullpath')),'sd_gap_decomp_report.txt')`).
Concurrency: owns `dynare/au_pac/` — NEVER run concurrently with any other gate/pin script.

**Harness (M0).** Copy `gates/check_identities.m`'s solved-decision-rule harness verbatim:
`dynare au_pac.mod -DREGIME=0 nograph`; `assert_ss_resid` (tol 1e-6, fatal); T,R scattered
from `oo_.dr.ghx/ghu` via `dr.order_var`/`klag` (check_identities.m:21-28 — do NOT hand-roll
a backward solve; the model has 11 always-on leads); `rng(12345); H=6000; burn=1000`;
**store the drawn shock matrix** `E (ne×H)` — the G5 legs below need eps_q/eps_nmk paths.
Header stamp: timestamp, compiled dims, mod sha1 (`shasum -a 1 au_pac.mod`), live
`theta_E`/`theta_dem`/`theta_dem_nmk` read from `M_.params` at run time ("a gate report is
not proof the gate ran").

**M1 — control reproduction (ASSERT).** Print std(yhat_au), std(yhat_E), std(sd_gap),
ratio, corr, max|sd_gap| exactly as check_identities does.
`assert(abs(100*std(sd)-2.0692) < 5e-3, 'sd_gap control does not reproduce E14: the DIAGNOSTIC or the vintage is wrong, not the pin — diff this harness against gates/check_identities.m and check mod_sha1 before touching anything else')`.

**M2 — recursion + iv-cancellation (ASSERT).** Verify F3 on the simulated path:
`max_t |sd(t) − (1−theta_E)·sd(t−1) − ΔD(t)| < 1e-10` with `D = yhat_div − yhat_au` from
the sim. Verify F2: recompute ΔD from the 12 Level-A legs below (which contain no iv term)
and assert it equals `Δ(yhat_div − yhat_au)` to 1e-10 — this is simultaneously the
iv-cancellation proof and the Level-A transcription check.

**M3 — Level-A leg decomposition (ASSERT reconstruction; REPORT shares).**
Chosen decomposition: **algebraic term-by-term wedge accounting, filtered** — stronger than
a shock-only variance decomposition because it names the *equation legs*, not just the
impulses (both are produced; shocks are M5). Justification: sd_gap is linear in ΔD (F3),
and ΔD is by construction the signed sum of the 12 aggregator legs, so filtering each leg
with the SAME AR(1−theta_E) recursion gives an **exact additive** decomposition of the
sd_gap PATH, hence (by covariance) of its variance.

Legs of ΔD (deviation paths; `d̃x ≡` the simulated deviation of the growth variable;
`Δv ≡ v(t)−v(t−1)` on simulated deviation levels):

    E-side  (from :3480):  L1=+w_c·d̃ln_c   L2=+w_ib·d̃ln_ib   L3=+w_ih·d̃ln_ih
                           L4=+w_gc·d̃ln_g  L5=+w_gi·d̃ln_ig   L6=+w_x·d̃ln_x   L7=−w_m·d̃ln_m
    VA-side (from :2778):  V1=−w_qn_m·Δln_Q_m
                           V2=−(w_qn_nm·Δln_QN_nm + Δyhat_nm_dem)
                           V3=−w_qn_nmk·Δln_Q_nmk
                           V4=−w_qn_dw·Δln_Q_dw
                           V5=−w_qn_ag·Δln_Q_ag

For each leg k: `F_k(t) = (1−theta_E)·F_k(t−1) + leg_k(t)`, F_k(1)=0.
ASSERT `max_t |Σ_k F_k − sd_gap| < 1e-8`. REPORT the signed variance shares
`β_k = cov(sd, F_k)/var(sd)` (ASSERT Σβ_k within 1e-6 of 1), std(F_k), and the seven
E-vs-VA net pairs where they exist (e.g. L1+V2-share attributable to consumption is NOT
well-defined at Level A — say so in the report and point to Level B).

**M4 — Level-B structural regrouping (ASSERT reconstruction; REPORT shares).** Substitute
`yhat_nm_dem` (:3524, :3512) and `yhat_nmk_dem` (:3575, :3569) into V2/V3. The potential
terms cancel inside the brackets (`w_qn_nm·Δln_QN_nm + Δyhat_nm_dem =
dln_Q_nm_dem − kappa_mqc·Δqn_m_abs + w_qn_nm·Δeps_q`; the nmk analogue =
`dln_Q_nmk_dem + w_qn_nmk·Δeps_nmk`). ΔD regroups EXACTLY into:

    G1 uncovered demand content:  +w_c (1−m_c −n_c )·d̃ln_c
                                  +w_ib(1−m_ib−n_ib)·d̃ln_ib
                                  +w_ih(1−m_ih−n_ih)·d̃ln_ih
                                  +w_gc(1−m_g −w_nm_g)·d̃ln_g
                                  +w_gi(1−m_ib−n_ib)·d̃ln_ig
                                  +w_x (1−m_x −n_x )·d̃ln_x
    G2 imports:                   −w_m·d̃ln_m
    G3 supply-driven sector VA:   −w_qn_m·Δln_Q_m − w_qn_dw·Δln_Q_dw − w_qn_ag·Δln_Q_ag
    G4 reconciliation ECs:        +theta_dem·yhat_nm_dem(−1) + theta_dem_nmk·yhat_nmk_dem(−1)
                                  +kappa_mqc·Δqn_m_abs
    G5 sector shock wedges:       −w_qn_nm·Δeps_q − w_qn_nmk·Δeps_nmk     (from stored E)
    G6 mining-capex netting:      +( w_ib·m_ib + w_ib·n_ib − w_ib·phi_mcapex_dom )·w_ib_m·dln_ib_m

All parameters read from `M_.params` at run time (never hardcode — pin doctrine). Filter
each G-leg as in M3; ASSERT reconstruction < 1e-8 (this assert is the proof that the
hand-algebra above was transcribed correctly — if it fires, the SPEC's derivation or the
transcription is wrong; report the residual path's argmax variable neighbourhood).
REPORT: signed variance shares by group and by component within G1; the static
coefficient sums `Σ_G1 coeffs`, `w_qn_m+w_qn_dw+w_qn_ag` (F4's 0.2321), and G1+G2 net.

**M5 — per-shock variance decomposition + peaks (REPORT-ONLY).** Exact per-shock
unconditional variance of sd_gap by impulse summation: for each shock j,
`Var_j = Σ_{k=0..K} (e'·T^k·R(:,j)·σ_j)²` with e = sd_gap's row selector, K=4096; report
the K-truncation tail (last-term magnitude) — sd_gap must load ~zero on the model's 45
near-unit roots for this to converge; if the tail is not < 1e-12·Var_j, REPORT loudly (that
would itself be a finding: sd_gap inherits a unit root). Table: top 15 shocks by share of
Σ_j Var_j, plus Σ_j Var_j vs the M1 sim variance (ratio expected in [0.95,1.05]; MC noise —
REPORT, don't assert). Per-shock IRF peak table (H=400, ×100) for the union of {E14's
seven} ∪ {top 10 by variance share}: yhat_au / yhat_E / sd_gap / yhat_div−yhat_au peaks.

**M6 — theta_E separation: ln_Q_E vs ln_Q_div (REPORT-ONLY + one ASSERT).**
Report std(D) where D = yhat_div − yhat_au (the FREE wedge), std(sd_gap), the ratio, and
std(ΔD); compare the measured amplification std(sd_gap)/std(ΔD) with the white-noise AR
prediction 2.294 (deviations = ΔD autocorrelation, report its lag-1..4 ACF). Report the
EC half-life implied by the live theta_E (read from M_.params). **I(1) detector:** split
the post-burn sample into 5 equal blocks and print std(D) and std(sd_gap) per block —
growing block-std of D flags the free wedge as I(1) (then "bounded" is true ONLY via
theta_E and `ln_Q_div`'s unit root should be listed in the M5 tail report too).

**M7 — theta_E=0 stress arm: RULED NOT RUN (decision).** A
check_trend_consistency-style re-solve with `theta_E=0` is **not informative here**: by F1
the GDP-E block has no readers, so a theta_E=0 re-solve reproduces every other variable's
path bit-for-bit and the theta_E=0 path of the E-block is ALREADY carried inside the
production solve as `ln_Q_div`/`yhat_div` (the free accumulator is definitionally the
theta_E=0 arm). M6 therefore IS the stress arm, at zero re-solve cost and with both arms on
the identical shock draw. The script prints this ruling and the F1 reference-graph
evidence (the grep-verified reader list) so the report is self-justifying. (Contrast:
theta_dem stress in check_trend_consistency IS a re-solve because theta_dem feeds live
dynamics. theta_E does not.)

**Acceptance criteria (W1).**
1. Asserts M1, M2, M3, M4 all pass (any failure = the diagnostic or vintage is wrong; do
   not adjust the E14 numbers).
2. Report contains: the two variance-share tables, the shock table, M6's block table, the
   M7 ruling, and the header stamp.
3. REPORT-ONLY numbers are never asserted — no fake bounds on quantities without an a
   priori bound (variance shares may legitimately be negative or >1 for signed legs).

---

## W2 — the import-deflator identity (item C): PROVEN, close the parked item

**Claim.** `p_M_level ≡ w_m_ne·p_M_ne_level + w_m_e·p_M_e_level`, identically, on every
path, in every regime. The register's "two different import deflators … contributes to the
share_E_sum_nom price wedge" is **false**; the scouted hypothesis is **confirmed**.

**Proof.** Premises, each verified [stated]:
(P1) `p_M_level = p_M_level(−1) + (pi_m − pibar_au) + pi_ss_au` (:2423);
`p_M_ne_level`/`p_M_e_level` obey the same form with `pi_m_ne`/`pi_m_e` (:3396/:3385);
`pi_m = w_m_ne·pi_m_ne + w_m_e·pi_m_e` (:3392). All four equations sit in unconditional
code — the @#if census between :2357–:2441 and :3163–:3400 shows every conditional block
closed around them, and none of the five symbols appears inside any @#if branch.
(P2) `w_m_ne + w_m_e = 0.95 + 0.05 == 1.0` exactly in IEEE-754 binary64.
(P3) All three levels are declared in the same `log_deflator = LT_P` group (:2061) — the
same `pi_ss_au` trend is netted from each, so the detrended recursions are identical — and
all three have steady state 0 (:4030, :4050, :4052).
(P4) No other equation assigns any of the three levels (full-file grep).

Let `d(t) = p_M_level − (w_m_ne·p_M_ne_level + w_m_e·p_M_e_level)`. Subtracting w_m_ne×(ne
recursion) + w_m_e×(e recursion) from (P1)'s recursion:

    d(t) = d(t−1) + [pi_m − (w_m_ne·pi_m_ne + w_m_e·pi_m_e)] − (1−(w_m_ne+w_m_e))·(pibar_au − pi_ss_au)
         = d(t−1) + 0 − 0        (by :3392 and P2)

with d(0) = 0 (P3). Hence d ≡ 0: the "two deflators" are one random variable written two
ways. `share_m_nom`'s composite and `ln_MN`'s `p_M_level` are interchangeable, and this
item contributes **zero** to the `share_E_sum_nom` price wedge. (COMFX/regime branches
cannot break this: none touches the chain — P1. Numerically, the solved decision rule
reproduces the identity up to QZ round-off, ~1e-12 over H=6000.)

**Do NOT re-point `share_m_nom` to `p_M_level`:** zero dynamic benefit, and it would trip
Check H (j) for nothing. The composite form stays (it keeps the ne/e split visible).

**Mechanical guard (decision): a new identity row in `gates/check_identities.m`,** not in
the new diagnostic and not in check_nl. Why: (i) staleness doctrine — a one-off proof in a
diagnostic goes stale, a standing gate row keeps asserting the premise the register closure
leans on (if someone later gives `w_m_ne`/`w_m_e` values that don't sum to 1, or adds a
conditional branch, the gate fires); (ii) check_identities is exactly the identities gate
and already simulates the needed path at zero marginal cost; (iii) check_nl's contract is
the nonlinearity census — wrong home. Implementer edit (gates are implementer-editable;
only the monolith is not):

After line 60 (`fprintf('(3) ...`)), add identity (6):

```matlab
% (6) import-deflator composite identity (register close 2026-08-03, research/model_build/accounting_identities/sd_gap_2026-08-03):
%     p_M_level == w_m_ne*p_M_ne_level + w_m_e*p_M_e_level identically (weights sum to 1 exactly;
%     identical LT_P recursions from the same zero SS). Drift-row style: zero in exact arithmetic.
id6 = gv('p_M_level') - (P('w_m_ne')*gv('p_M_ne_level') + P('w_m_e')*gv('p_M_e_level'));
fprintf('(6) max|p_M_level - (w_ne*p_M_ne + w_e*p_M_e)| = %.3e   (import-deflator composite identity)\n', max(abs(id6)));
```

and fold `max(abs(id6))` into the line-69 PASS gate (`chk = max(abs([id1 id2 id3 id6]),[],'all') < 1e-8;`
— update the printed label to "(1)-(3),(6)"). Assertable because exact in the solution
space; expected magnitude ~1e-12.

**MAIN-SESSION-ONLY .mod comment (M3 edit)** — comment-only, hash-safe (F9), Check G-safe
(no numeric parameter values), Check E-safe (no reference-graph claim):

**OLD** (au_pac.mod:2803, single TAB indent):
```
	share_m_nom = 100*w_m*(ln_m_level - ln_Q) + w_m*((w_m_ne*p_M_ne_level + w_m_e*p_M_e_level) - pQ_level);
```
**NEW**:
```
	share_m_nom = 100*w_m*(ln_m_level - ln_Q) + w_m*((w_m_ne*p_M_ne_level + w_m_e*p_M_e_level) - pQ_level);   // the ne/e composite here IS p_M_level identically (the import weights sum to one exactly, so the composite obeys def_p_M_level's own LT_P recursion from the same zero SS) -- proven research/model_build/accounting_identities/sd_gap_2026-08-03/SD_GAP_SPEC.md W2, drift-row-guarded as gates/check_identities.m identity (6); this leg contributes NOTHING to the share_E_sum_nom price wedge
```

**Register correction**: exact replacement text in `register_entry_draft.md` (this folder) —
the parked item moves to §5 as CLOSED (algebra + standing gate row), keeping its
back-reference per register convention.

**Acceptance criteria (W2).** Identity (6) prints ≤ 1e-9 on the first post-edit
check_identities run; the M3 comment applies as a literal replacement; register draft used
verbatim or edited by the user only.

---

## W3 — `share_iv_nom` (item B): DECISION = YES, ride with this session's .mod pass

**Decision.** Build it, folded into `share_VA_sum_nom`, in the same main-session .mod pass
as W2's/W5's comment edits. Rationale (one line each):
- The register's own verdict was "bundle with the next .mod-touching change to this block";
  that change is now (the sd_gap comment corrections M4 land regardless of W1's verdict).
- Value: `share_VA_sum_nom` becomes a genuine trap variable (residual = the ±0.0014-pp
  cross-basis price wedge alone) instead of being dominated by a ~100× larger iv term; and
  piQ's disclosed omission (i) reduces cleanly to "sector sum = share_VA_sum_nom −
  share_iv_nom".
- Cost is one static reporting equation: no new lag/lead ⇒ **no new predetermined state**
  ⇒ nspred unchanged ⇒ irf_prepost's QZ-reorder noise mode is not triggered (contrast the
  E1 lesson); dims 411 → **412** endo (nstatic +1), 93 exo / 642 params unchanged.

**The deflator question, answered.** The model has **no inventories deflator** — and none
is needed: `iv_gap` enters `ln_Q` at weight 1 with a ZERO steady-state nominal share, so
at first order its nominal share deviation is the volume flow valued at base prices,
`100·iv_gap` (fraction→pp bridge, visible per units doctrine). Any deflator's price
deviation would multiply the zero SS share — second order by construction. The absence of
a defensible deflator is thus not a blocker; it is the justification for the
zero-price-leg form. (If a genuine inventories deflator is ever built, it changes this
equation only at order ≥ 2.)

### MAIN-SESSION-ONLY .mod edits (M1a/M1b/M1c) — apply in one pass with M2/M3/M4

**M1a — declaration** (au_pac.mod:217–218, single TAB indent):

OLD:
```
	share_Qag_nom
	share_VA_sum_nom
```
NEW:
```
	share_Qag_nom
	share_iv_nom
	share_VA_sum_nom
```

**M1b — equation + fold-in** (au_pac.mod:2796–2799; verbatim incl. the :2799 comment):

OLD:
```
	[blockname='',name='share_Qag_nom']
	share_Qag_nom  = 100*w_qn_ag *(ln_Q_ag  - ln_Q) + w_qn_ag *(pQ_level_nm - pQ_level);
	[blockname='',name='share_VA_sum_nom']
	share_VA_sum_nom = share_Qm_nom + share_Qnm_nom + share_Qnmk_nom + share_Qdw_nom + share_Qag_nom;   // closure check: residual = -100*iv_gap (inventories carry no nominal share) + the w_pq-vs-w_qn price wedge (equal-and-opposite (w_qn_nm+w_qn_ag-w_pq_nm) and (w_qn_m-w_pq_m) legs; nmk/dw wedges zero); NOT ~0 while iv_gap is open
```
NEW:
```
	[blockname='',name='share_Qag_nom']
	share_Qag_nom  = 100*w_qn_ag *(ln_Q_ag  - ln_Q) + w_qn_ag *(pQ_level_nm - pQ_level);
	[blockname='',name='share_iv_nom']
	// Inventories nominal-share leg (parked register item closed 2026-08-03, research/model_build/accounting_identities/sd_gap_2026-08-03):
	// the iv flow enters ln_Q at weight one with a ZERO steady-state nominal share, so its first-order
	// share deviation is the volume flow alone valued at base prices -- 100*iv_gap (fraction -> pp
	// bridge). Deliberately NO price leg: the model carries no inventories deflator, and any deflator's
	// price deviation would multiply the zero SS share, i.e. enter only at second order. SS=0.
	share_iv_nom = 100*iv_gap;
	[blockname='',name='share_VA_sum_nom']
	share_VA_sum_nom = share_Qm_nom + share_Qnm_nom + share_Qnmk_nom + share_Qdw_nom + share_Qag_nom + share_iv_nom;   // closure check: with the inventories leg folded in, the residual is the w_pq-vs-w_qn cross-basis price wedge alone (equal-and-opposite (w_qn_nm+w_qn_ag-w_pq_nm) and (w_qn_m-w_pq_m) legs; nmk/dw wedges zero)
```

**M1c — stoch_simul list** (au_pac.mod:4674; the three-name substring is unique):

OLD:
```
share_Qag_nom share_VA_sum_nom share_x_nom
```
NEW:
```
share_Qag_nom share_iv_nom share_VA_sum_nom share_x_nom
```

**M2 — piQ disclosed-omission comment, comment-only** (au_pac.mod:2470–2472; hash-safe):

OLD:
```
	// DISCLOSED OMISSION (adjudicated 2026-08-03): relative to the exact five-sector Divisia
	// Sum_i S_i(-1)*pi_i, piQ omits (i) the FIRST-ORDER composition term (pi_ss_au/100)*share_VA_sum_nom(-1)
	// (post-overlay-fix this reduces to the inventories slice: iv_gap carries no nominal share) and (ii) the
```
NEW:
```
	// DISCLOSED OMISSION (adjudicated 2026-08-03): relative to the exact five-sector Divisia
	// Sum_i S_i(-1)*pi_i, piQ omits (i) the FIRST-ORDER composition term
	// (pi_ss_au/100)*(share_VA_sum_nom(-1) - share_iv_nom(-1)) -- the five-SECTOR share sum; the
	// inventories leg was folded into share_VA_sum_nom 2026-08-03, so the sector sum nets it back out --
	// and (ii) the
```

### Ripple consequences (implementer work, before the battery)

1. **`gates/check_nl.m`**: `payload_decomp` reads `s_va = share_VA_sum_nom` for the (B)
   and (C) legs (check_nl.m:414, 429–431). Post-fold the five-sector sum is
   `share_VA_sum_nom − share_iv_nom`. Edit: add `'siv',vidx('share_iv_nom')` to the idx
   struct (:84 area), pass it into `payload_decomp`, and replace `s_va(t-1)` with
   `(s_va(t-1) - s_iv(t-1))` in `Bvec(t)` and `Cvec(t)`. **Acceptance: the post-edit
   check_nl report's (A)/(B)/(C) cumulants equal the pre-edit report's at printed
   precision** (the redefinition + netting is a no-op by construction), census stays
   {piQ, ln_QN_nm, u_meas_bev} = 3.
2. **`diagnostics/irf_prepost.m`**: compare mode currently requires identical field sets.
   Add an env-driven allowance: `IRF_PREPOST_EXPECT_NEW` = comma-separated variable-name
   prefixes; fields matching `^<name>_` may appear only in the POST set (each named prefix
   must contribute ≥1 new field, else FAIL). Everything else keeps the existing
   bitwise/NOISE_TOL/FAIL tiering. Expected outcome for this edit: new family
   `share_iv_nom_*`; changed family `share_VA_sum_nom_*` (definition change — expected-diff,
   handle via the same env or report-and-adjudicate); **all other fields BITWISE identical**
   (no state resize). Any non-bitwise field outside those two families = FAIL.
3. **Check H** (`dynare/aux/check_weight_closure.py`): check (i) is parameter-level — no
   change. Check (j): `share_VA_sum_nom`'s hash moves and `share_iv_nom` needs a new dict
   entry — after the .mod pass run `--print-eq-hashes` and re-pin `OVERLAY_EQ_HASHES`
   (update the pin-time mod_sha1 comment per the file's own convention). This is the
   deliberate re-pin the prompt requires be called out: **yes, check (j) trips; re-pin it.**
4. **`export_model_object`** after the final compile of the edited tree (memory hazard:
   it stamps the CURRENT sha over LAST-compile values — the battery's last gate run must
   be the edited tree). Dims become **412/93/642**; docs quoting 411 are historical records,
   not to be chased (note in memo; CLAUDE.md's 410-original-endo convention is unaffected).
5. **Pins**: F8 — zero pinned names touched. repin_irf is still run (register §3 battery
   doctrine after any model change) with `AUSPAC_PIN_VINTAGE` SET (unset ⇒ silent
   back-dating, 2026-07-30 lesson); acceptance = **pin file unchanged** (`git diff --stat
   dynare/pins/CURRENT_IRF_PINS.txt` empty). Any movement = order-1 inertness violated = FAIL.

---

## W4 — verification protocol (main session, strictly serial)

Battery ruling: M1a–c is an **equation change** ⇒ full register §3 battery + irf_prepost
pre/post pair + Check H (j) re-pin. M2/M3/M4 are comment-only ⇒ would alone need only
recompile + Check G; they ride the same pass. Pins: 0 affected names (F8) ⇒ pins must NOT
move.

```
# 0  preflight (no MATLAB)
python3 dynare/aux/model_facts.py --check                      # FRESH required
python3 research/model_build/accounting_identities/sd_gap_2026-08-03/sd_gap_data_benchmark.py    # reproduces F6 numbers

# 1  implementers land: diagnostics/sd_gap_decomp.m (W1); gates/check_identities.m id(6) (W2);
#    gates/check_nl.m payload patch (W3.1; compare-logic only becomes valid post-edit);
#    diagnostics/irf_prepost.m EXPECT_NEW support (W3.2). No .mod edits yet.

# 2  W1 diagnostic on the PRE-edit tree (the measured diagnosis; serial MATLAB run 1)
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "sd_gap_decomp"
#    -> diagnostics/sd_gap_decomp_report.txt; asserts M1-M4 pass; fill memo §2-§5

# 3  pre-edit IRF baseline (run 2)
IRF_PREPOST_MODE=save /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "irf_prepost"

# 4  MAIN SESSION applies the .mod pass: M1a, M1b, M1c, M2, M3 (verbatim above) and M4
#    (sd_gap block comment corrections — wording finalised from step-2 numbers; drafts in
#    SD_GAP_MEMO.md §7, both claims replaced: ":3468-69 'small'" and ":3477-78 'intrinsic,
#    bounded'"). Any old-block mismatch = STOP, re-read the file, never force.

# 5  post-edit compare (run 3)
IRF_PREPOST_MODE=compare IRF_PREPOST_EXPECT_NEW=share_iv_nom,share_VA_sum_nom \
  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "irf_prepost"
#    PASS: new family share_iv_nom_* present; share_VA_sum_nom_* changed as expected;
#    ALL other fields bitwise identical (no state resize — stricter than the E1 episode)

# 6  identities gate incl. NEW id(6) (run 4)
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_identities"
#    PASS: (1)-(3),(6) < 1e-8; sd_gap control block re-prints (numbers must match step 2)

# 7  nonlinear gate with the patched (B)/(C) netting (run 5)
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_nl"
#    PASS: census 3; (A)/(B)/(C) cumulants == pre-edit report at printed precision

# 8  stability gates — ALL THREE, serial (runs 6-8)
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk_var"
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk"
DYN_FLAGS="-DREGIME=1" /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk"

# 9  GN + fragility (runs 9-10; check_gn_residuals from repo root per register §3)
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath('dynare');addpath('dynare/gates');check_gn_residuals"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_run.m')"

# 10 repin with the vintage var SET; expect a no-op diff (run 11)
AUSPAC_PIN_VINTAGE=2026-08-03 /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "repin_irf"
git diff --stat dynare/pins/CURRENT_IRF_PINS.txt        # MUST be empty; any diff = FAIL
#    (if empty, derive_nominal_pins/derive_supply_pins may be skipped this cycle — nothing re-derived)

# 11 Check H re-pin + rerun (no MATLAB)
python3 dynare/aux/check_weight_closure.py --print-eq-hashes   # -> update OVERLAY_EQ_HASHES
python3 dynare/aux/check_weight_closure.py                     # all checks PASS

# 12 model object AFTER the last compile of the edited tree
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath('dynare/paper'); export_model_object"
python3 dynare/aux/model_facts.py --check                      # FRESH, dims 412/93/642

# 13 prose guards (advisory now; Check E/G fire at commit)
python3 dynare/aux/check_structural_claims.py
python3 dynare/aux/check_prose_staleness.py --all

# 14 fill SD_GAP_MEMO.md; finalise register_entry_draft.md
# 15 (post-commit, user-initiated) bash dynare/aux/check_tier3_sync.sh  -- needs a CLEAN tree
```

**Adjudication.** Steps 2, 5, 6, 7, 10, 11 are hard gates (criteria inline). Step 8–9
PASS = unchanged verdicts vs current committed reports (share_iv_nom is order-1 inert for
everything but itself and the redefined trap var). The memo's diagnosis verdict (W1) is a
measurement, adjudicated by the user against the pre-registered verdict shape in §0, with
the data benchmark F6 as the yardstick. Expected artifacts: sd_gap_decomp_report.txt,
irf_prepost_report.txt (+ new baseline), refreshed gate reports, unchanged
CURRENT_IRF_PINS.txt, updated model_object.json, updated check_weight_closure.py hashes.

---

## W5 — docs

- **Memo skeleton:** `research/model_build/accounting_identities/sd_gap_2026-08-03/SD_GAP_MEMO.md` — created alongside this
  spec with `{{TO-FILL}}` placeholders for every number the runs will produce (only F6 data
  numbers and E14 controls are pre-filled, with provenance). Implementers/main session fill
  it from run artifacts only; nothing invented.
- **Register entry draft:** `research/model_build/accounting_identities/sd_gap_2026-08-03/register_entry_draft.md` — new §1
  entry for the sd_gap diagnosis (verdict placeholders), closure text moving BOTH parked
  items (share_iv_nom — closed by adoption; import-deflator alignment — closed by proof) to
  §5 with back-references, house style.
- The comment corrections M4 (":3468-69 small" and ":3477-78 intrinsic/bounded") are
  DRAFTED in the memo §7 as old→new blocks with the expected-outcome wording; the main
  session finalises the wording against step-2 numbers before applying (they are the one
  deliberately measurement-conditional edit in this spec).

---

## Genuinely open questions (not decided by this spec)

1. **Remedy question** (out of scope by design): if the user judges 4× the data benchmark
   too large, candidate remedies differ in kind — raise theta_E (shrinks sd_gap
   mechanically, but weakens the "free wedge" diagnostic value and papers over F4's
   pass-through wedge); give mining/dwellings/ag VA a demand feed (a real model change,
   collides with the deliberate supply-driven sector design and closed rulings); or accept
   and re-document (zero-risk). W1's G-group shares are exactly the evidence that
   adjudicates which — do not choose before the numbers exist.
2. **Is the free wedge D itself I(1)?** M6's block diagnostic answers empirically and M5's
   tail report answers spectrally; if yes, `ln_Q_div` belongs on the known
   near-unit-root list (45 at last count) and the :3477 comment's "bounded" needs the
   sharper "bounded by theta_E only" wording.
3. **Tier-3 timing**: requires a clean tree; runs only after the user commits (protocol
   step 15). Owed, not skipped.
4. **Benchmark semantics**: F6 compares a model specification distance to an ABS
   measurement residual; if the user wants a tighter conceptual match (e.g. model sd_gap
   vs data GDP(E)−GDP(P) cycle-frequency std after HP-filtering both), that is a small
   extension of `sd_gap_data_benchmark.py`, not of the model.
5. **share_E_sum_nom ≈ sd_gap**: the :2817 comment's "~sd_gap" is a separate falsifiable
   claim (the share sum is a first-order nominal object; sd_gap is real). W1's report
   prints corr/std of the two so the comment can be tightened later — deliberately NOT
   bundled into M4 to keep this pass's claim surface small.
