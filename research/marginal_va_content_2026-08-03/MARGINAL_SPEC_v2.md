<!-- model-sha1: 83f4a59f8ce966a61bf98355cb849151986c2eca | repo-head: 98e6558 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 -->

# MARGINAL_SPEC v2 — marginal-VA-content routing: **REJECTION MEMO**

**Role:** designer, revision pass after three adversarial reviews
(`REVIEW_closure-bgp.md` REVISE, `REVIEW_stability-loopgain.md` REVISE,
`REVIEW_accounting-doublecount.md` REJECT). This document supersedes `MARGINAL_SPEC.md`
(v1, verdict ADOPT-WITH-CONDITIONS). **v1 must not be executed.** No MATLAB was run, no
`.mod` file was edited, nothing was committed. Every parameter value below was re-read from
the compiled model via `model_facts.py` at the stamp above (`--check` = FRESH), and every
decisive arithmetic claim was reproduced independently this session before being adopted
[stated].

## VERDICT: **REJECT.**

The accounting reviewer's disproof holds. I attempted to break each leg of it and could
not; two legs I reproduced to the digit from compiled values, and the stability reviewer's
operational blocker is independently fatal. Per the review protocol, a sound REJECT is not
to be softened into a conditional adopt: the design is rejected, the ruling recorded, and
the productive residue redirected (§5).

**No MAIN-SESSION-ONLY .mod block survives this revision.** v1's E1–E9 are all withdrawn;
there is nothing to re-verify against `au_pac.mod` and no substring counts to report.

---

## 1. The disproof, stated cleanly

Five independent legs. Any one of the first three kills the calibration; leg 4 kills the
execution path; leg 5 kills the objective. All compiled values re-verified this session
[stated] unless marked otherwise.

### Leg 1 — the inelasticity premise is false for 40% of the slice the design reroutes

The design's premise: mining, agriculture and dwelling services cannot expand with demand,
so marginal demand concentrates in the elastic remainder and marginal VA content exceeds
average. True for mining (`psi_qm = 0` compiled) and agriculture (`yhat_ag_gap` reads
nothing). **False for dwellings, and the model says so in writing:**

- `au_pac.mod:2408`: `yhat_dw_gap = rho_dw*yhat_dw_gap(-1) + psi_dw*ph_gap(-1) + beta_dw_c*yhat_nm_dem(-1) + eps_q_dw`
  with compiled `beta_dw_c = 0.053`, `rho_dw = 0.945`, `psi_dw = 0`
  ⇒ long-run gain `0.053/0.055 = 0.9636` per unit of sustained market demand gap —
  near-unit demand elasticity; GDP loading `w_qn_dw·0.9636 = 0.089425`.
- `au_pac.mod:3484` (verbatim): *"dwellings DOES carry a lagged beta_dw_c demand feed, so
  'demand-blind' is true of mining and ag, not of dwellings."*

Dwellings is `0.0928/0.2321 = 40.0%` of the unrouted VA slice. The string `beta_dw_c` did
not appear anywhere in v1 — the spec mis-classified a demand-responsive sector as
supply-only, against the model's own comment and against both cited diagnostic artefacts
(the adding-up report's dwellings row; `sd_gap_decomp`'s G3b group, defined as "dwellings
VA, carries beta_dw_c demand feed").

### Leg 2 — the denominator D_c has no accounting referent

`D_c = m_c + n_c + omega_pc = 0.845996` splices the quantity-frame VA contents
(`m_c = 0.527914`, `n_c = 0.101882`) with a price-frame import weight (`omega_pc = 0.2162`,
whose only two live use sites, `:2427` and `:3404`, allocate its complement entirely to
market+non-market **prices** with no dwellings/mining/ag/tax leg). Two infeasibility
proofs, both reproduced this session from compiled values [stated]:

    (a)  s_c = 1 − m_c − n_c − omega_pc = 0.154004
         dwellings content of a consumption dollar = w_qn_dw/w_c = 0.0928/0.55 = 0.168727
         0.168727 > 0.154004  — the residual is smaller than dwellings alone, before one
         cent of food/fuel mining-ag content or net product taxes is counted.

    (b)  m_c + n_c + dw_c + omega_pc = 1.014723 > 1  — the frames are ~1.5% inconsistent
         and the leftover is NEGATIVE.

Independent cross-check: `data/io_bridge_coefficients.csv:7` carries the builder's own
leakage row `w_nm_m = 0.171851` ("import+tax leakage per $ of consumption"), putting the
raw-basis rigid VA content near 0.21, not 0.154 [stated: file read]. `s_c` is a
mixed-basis residual, ~80–110% of which is the one sector that is *not* rigid (Leg 1),
plus net product taxes — which are perfectly elastic at the margin and push the uplift the
**wrong** way (v1 open question 5 had the direction of its own uncertainty backwards).

### Leg 3 — no coherent calibration yields the proposed uplift, and no constant vector can close the identity

- **(A) Premise-honest renormalisation** (reroute only what cannot expand): with dwellings
  correctly classed elastic, the inelastic slice of a consumption dollar is
  `1 − 0.629796 − 0.168727 − 0.2162 = −0.014723 ≤ 0` ⇒ **uplift 1.00** (mining+ag alone
  support at most ~1.05). Reproduced this session [stated].
- **(B) Content-as-residual** (set routing so the identity holds given the other blocks'
  realized responses): `m_marg + n_marg = 1 − 0.077238 (imports, Leg 5a) − 0.055803
  (dwellings) = 0.866959` ⇒ uplift 1.377 — but that sits **exactly on the absorption = 1
  boundary**, so any lag mismatch (imports at `b0_m_ne = 0.048`, dwellings at
  `rho_dw = 0.945`) tips absorption over 1 at some horizons and **flips the sign of
  sd_gap**. Unsafe as a constant; it also hard-codes the Leg-5a import error.
- v1's 1.182 sits between the two constructions and follows from neither.
- **Deeper**: no constant content vector can restore GDP(E) = GDP(P) at all horizons:
  (i) `dln_Q_nm_dem` carries `−theta_dem·yhat_nm_dem(−1)` with no `ln_Q_div` counterpart
  (G4, the largest Level-B group, −23.9% shutoff); (ii) `eps_q` (sd_gap peak −0.3305, the
  largest of any shock), `eps_q_m`, `eps_ag` move `ln_Q` with no expenditure counterpart;
  (iii) the residual is `w_c·[1 − m_marg − n_marg − ι(h) − δ(h)]·Δln_c` with
  horizon-varying import/dwellings absorption paths — a scalar cannot zero a function of h.
  The honest description of any content uplift is a partial, horizon-specific reduction of
  one symptom, never a fix to the E-vs-P identity.

### Leg 4 — the execution path is blocked regardless of the calibration

`dynare/gates/check_bk_report_regime2.txt`: HYBRID `max|eig| = 1.088581` against band
`1.089022` — remaining slack **0.000441 = 0.0405% of level** [stated: file read].
`check_bk.m:89–118` records that the two most recent demand-side reader changes
(2026-08-02) each displaced this jumper root by +0.049% and +0.042% of level — **each more
than the entire remaining slack** — states verbatim *"A further +0.04%-of-level
displacement still FAILS this gate"*, and carries a standing prohibition on a third band
widening without the owed root-displacement analysis (register §1.-4). The proposal is
the same change class and structurally larger (it rescales the consumption→VA transmission
and adds a new term to the demand accumulator). v1's own rollback trigger #1 then mandates
revert, so the expected outcome of executing v1's W4 was: burn a three-regime battery, a
repin cycle, a Check H re-pin and a paper Check F fire — then revert.

Additionally (stability review F1/B4, algebra verified): substituting `yhat_nm_dem`
(`:3534`, `kappa_mqc = 0`) and the nmk mirror into `ln_Q` (`:2778`) shows market and
non-market **potential cancel exactly out of measured GDP** — GDP(P) is purely
demand-determined up to the theta drains. v1's add-on injects
`−a·(dln_y_star_nm − g_qnm)` which does not cancel: a positive supply shock with demand
unchanged would *lower* measured GDP by up to `0.0529·δP` and *create* sd_gap where none
existed, while re-opening the capital-deepening loop that `au_pac.mod:2703` explicitly
broke ("capital can't chase its own output contribution"). An exact structural property
would have been destroyed for a wrong-signed channel.

### Leg 5 — the delivered benefit does not clear the cost at any defensible calibration

**(a)** ~38% of the consumption content leak is not a content problem at all.
`au_pac.mod:1821` declares `w_iad_*` to be "import-CONTENT coefficients, NOT shares", but
`iad` is used as the **growth rate of imports** (`:3350`), where the correct coefficient is
the import *share* `imp_j·w_j/w_m`. Reproduced this session [stated]: the implemented
coefficient on `dln_c` inside `w_m·dln_m` is `w_m·(0.95·0.193 + 0.05·0.027) = 0.042481`
against the content-consistent `w_c·omega_pc = 0.118910` — ratio 0.357. The aggregate is
right (composite ≈ 1.002 ⇒ total imports unit-elastic) but the per-component distribution
is not; decomposing `G1c = w_c(1−m_c−n_c) = 0.203612`: genuine supply-only leak 0.0847
(41.6%), import offset mis-attributed away from consumption 0.0764 (37.5%). Adopting the
uplift would hard-code another block's error into the VA routing and would have to be
unwound if `w_iad_*` is ever corrected.

**(b)** The headline shock is unrepresentative and the delivered reduction is marginal.
From the committed `sd_gap_decomp_report.txt` [stated: file read]: eps_i is **3.63%** of
sd_gap variance; the dominant drivers are eps_pcom **23.46%** and eps_m_ne **16.85%** (the
import shock — untouchable by consumption content); G4 shutoff −23.9% dominates Level-B.
Reproduced extrapolation on the reported moments (Var(sd)=4.2816, Var(G1c)=1.1094,
Var(sd−G1c)=3.0085 ⇒ Cov=1.19125), std(sd_gap) 2.0692 →:

| uplift | G1c coefficient cut | std after | reduction |
|---|---|---|---|
| 1.182 (v1, indefensible) | −30.97% | 1.9105 | 7.7% [inferred, partial-eq] |
| 1.05 (mining+ag ceiling) | −8.51% | 2.0216 | 2.3% [inferred] |
| 1.00 (premise-honest) | 0% | 2.0692 | 0% |

Against: 3 new parameters, 5 equation edits, a Check H sub-check, a mandatory full repin
(all real-side pins move), Check F firing on the paper, nine rollback triggers, and Leg 4's
likely gate-fail-and-revert. **The cost/benefit does not clear at any calibration the
premise supports.**

---

## 2. Adjudication of reviewer disagreements

The three reviews disagree in four places. Rulings, with the algebra:

**A1 — the "corrected uplift": closure review says 1.146–1.158 (design survives at ~85%
strength); accounting/stability say ~1.00–1.05 (design dies). RULING: accounting/stability
are right.** The closure reviewer's `u*` solves `u·(m_c(1+g_dw)+n_c) + ω = 1`, i.e. it
places absorption **exactly on the =1 boundary** — which is construction (B) of Leg 3,
proven unsafe for a constant against horizon-varying absorption paths. Moreover its ω
inputs (0.2162 / 0.224) are the wrong object (see A2); with the model's actual import
response ω = 0.0772 the same equation gives u ≈ 1.363–1.377, demonstrating that
"solve absorption = 1" is not a calibration principle at all — the slack it fills is
manufactured by the Leg-5a import under-response, i.e. it calibrates to a bug. The
premise-honest calibration (reroute only what cannot expand, dwellings elastic per Leg 1)
gives 1.00–1.05, at which delivery is 0–2.3% (Leg 5b). The closure reviewer's own F2
concedes exactly this ("the reroutable slice is mining + agriculture ≈ 0.045 …an uplift
near 1.05") — its 1.146–1.158 headline rests on the *reverse* reading of dwellings
rigidity, which `beta_dw_c`'s near-unit LR elasticity (0.9636) forecloses.

**A2 — marginal import absorption per consumption dollar: 0.2556 (v1), 0.224 (v1,
"measured"), 0.2162 (stability), 0.077238 (accounting). RULING: 0.077238.** The
implemented elasticity is `∂ln_m/∂ln_c = w_m_ne·w_iad_ne_c + w_m_e·w_iad_e_c = 0.18470`
(reproduced from compiled values [stated]); absorption per C dollar =
`w_m·0.18470/w_c = 0.077238`. Independently confirmed by the accounting reviewer against
the committed IRF (predicted −M leg +0.14372 vs reported +0.1420, 1.2%). v1's 0.224 was
wrong-basis twice (net denominator; all-component aggregate); the stability reviewer's
0.2162 confuses the iad design *intent* (content weights) with the implemented coefficient.

**A3 — does v1 over-absorb (>1)? Closure review: yes, 1.0164–1.0242. Accounting: no, peak
≈0.877. RULING: no strict over-absorption — but this rescues nothing.** The closure
reviewer's ledger used the wrong-basis import number (A2); with the implemented import
response, total absorption per marginal C dollar is
`0.744443 + 0.077238 + 0.055803 = 0.877484 < 1` (reproduced [stated]). The margin,
however, exists *because* the import block under-responds to consumption (Leg 5a) — the
design is "safe" by the grace of a different block's mis-specification, and K3 remains a
false certificate: it certifies a three-term partition (`+omega_pc/D_c = 0.2556` for
imports) that the model does not implement (0.0772), with `beta_dw_c` outside the
partition entirely. The conceptual finding stands; the numeric over-absorption claim does
not.

**A4 — chi=0 bitwise inertness: closure review defends it (no new state, no new
contemporaneous cycle); accounting N2 and stability D4 doubt it (Jacobian incidence
pattern changes can reorder QZ arithmetic). RULING: moot under REJECT; for the record, the
doubters' position is operationally correct** — a landing whose inertness matters should be
gated with `@#if` so the pre-flip model text is bit-identical, rather than betting a full
battery cycle on Dynare's ordering being incidence-insensitive.

**A5 — successor form: closure review's recalibrated uplift vs stability review's R-A
(reference the realised supply-only sector aggregate) vs accounting review's redirect
(fix `w_iad_*` first). RULING: redirect first; R-A is the only admissible successor form
if the topic is ever reopened** (it preserves the exact potential-cancellation, auto-nets
the dwellings response, adds no new parameter and no new simultaneity); the recalibrated
uplift is ruled out by A1. See §5 and the reopen conditions in §4.

---

## 3. Review resolutions

One row per item. "ADOPT" = the finding is accepted and absorbed into this memo;
"ADOPT-DISPROOF" = accepted as a leg of the rejection; "REBUT-PART" = accepted in part,
with the rebutted part shown. Items 1–17 are the merged blocking list; A–N rows are the
remaining non-blocking findings.

| # | source | finding | disposition |
|---|---|---|---|
| 1 | closure F1 | `beta_dw_c` double-count; K3 "never-double-counting" and "exact ceiling" false; fix u* = 1.146–1.158 | **REBUT-PART / ADOPT-DISPROOF.** The conceptual finding (dwellings outside the K3 partition; premise false; Q8-only adjudication blind to a Q20–Q100 channel) is adopted — it is Leg 1. The quantified over-absorption (1.0164–1.0242 > 1) is rebutted: it uses a wrong-basis import number; correct total absorption is 0.877 < 1 (A2/A3). The proposed u* fix is rejected: it sits on the absorption=1 boundary and calibrates to the import bug (A1). Result: not a fixable calibration error but a disproof. |
| 2 | closure F2 | `s_c` is an unmeasured mixed-basis residual, ~80% dwellings; cite `w_nm_m = 0.171851` | **ADOPT-DISPROOF** (Leg 2). `w_nm_m` verified at `data/io_bridge_coefficients.csv:7` [stated]. v1's §2.1 table presented `s_j` as measured content; it is not. |
| 3 | closure F3 | reader census incomplete: 7 live behavioural readers of `yhat_nm_dem` (missed `yhat_nmk_gap` `beta_nmk_c = 0.12` :2405, `yhat_dw_gap` `beta_dw_c = 0.053` :2408, both feeding frozen `h_pac_*` h-vectors), plus the `psi_iv = 0.1978` inventory accelerator outside the census; 8× wall doesn't cover these | **ADOPT.** Both coefficients re-verified compiled [stated]. Moot for execution under REJECT; recorded as a mandatory census template for any future change to `yhat_nm_dem`'s inflow. |
| 4 | closure F4 | Check H (a) keeps passing while the :1598–1607 comment's meaning becomes false (demand-only uniform coefficient 0.6359 ≠ 0.583 after E4); falsifiable-comment class | **ADOPT.** Moot under REJECT (E4 withdrawn, the comment stays true). The general lesson — a parameter-sum guard silently diverging from the equation property it documents — is recorded in §4 for any successor. |
| 5 | closure F5 | W3(ii) threshold 0.15 is 7–125× the predicted effect; sharp test `|Δwedge − χ·c·(δ_c−ΔP)| ≤ 1e-3` available via the KX block; eps_tot_perm already DRIFTING so the class flag can't fire; per-+1% normalisation undefined for a +10 percent-class impulse | **ADOPT.** The (★★) sharp-prediction design, drift-slope flag, and per-row normalisation rule are archived in §4 as the harness template. v1's "decisive test" could not fail — a design-invalidating defect on its own. |
| 6 | closure cond-6 / N3 | delivery adjudication must extend to Q4/8/12/20/40/100 + cumulative sum, no sign flip; −0.165 is an upper bound (pgd < 0 under eps_i via `alpha_nm·dln_k_nm`), so "≥60% of predicted" was adjudicated against an unattainable number | **ADOPT.** Archived in the §4 template. |
| 7 | stability F3/B1 | HYBRID slack 0.0405% of level; both 2026-08-02 same-class precedents exceeded it; `check_bk.m:100` prohibits a third widening without the owed root-displacement analysis; band-tripwire vs determinacy (`bk_ok = n_exp==nfwd`) must be adjudicated separately | **ADOPT-DISPROOF** (Leg 4). Figures re-verified from the committed report and `check_bk.m` [stated]. The root-displacement analysis (register §1.-4) is a precondition to ANY future demand-side reader change, this design or otherwise. |
| 8 | stability B2 | stability margins must be measured in all three regimes; REGIME=1's `pac_expectation_pac_ib_nm` forward jumper gains a second contemporaneous route into `ln_Q` (path gain ×1.0907); v1's harness ran REGIME=0 only | **ADOPT.** Archived in the §4 template: any successor harness reports margins in REGIME=0/1/2, with REGIME=2 treated as binding. |
| 9 | stability B3 / R-C | decompose `s_c` into {dwellings, mining, ag, net product taxes, basis residual} in `build_io_bridge` before calibrating any denominator; taxes push the uplift anti-conservatively | **ADOPT.** Reopen precondition #2 in §4. Confirms v1 open question 5 had the conservatism direction backwards (= accounting N5). |
| 10 | stability F1/B4 | the add-on breaks the exact potential-cancellation identity (ln_Q = w_qn_m·ln_Q_m + ln_Q_nm_dem + ln_Q_nmk_dem + … — potential cancels exactly); supply shocks would lower measured GDP by up to a·δP and create sd_gap; re-opens the :2703 capital-deepening loop; adopt R-A or R-B or disclose+bound | **ADOPT-DISPROOF** (Leg 4, structural half). The cancellation algebra was verified by substitution [stated]. R-A recorded as the only admissible successor form (A5); R-B (exogenous `ln_Leff_cyc` reference per the :2703 precedent) recorded as second-best. |
| 11 | stability B5/D1'/D2'/D3 | harness cannot fail as written: replace W3.ii with the in-run prediction test (fail >0.02), add drift-slope-growth flag (>25%), spectrum reporting of every \|λ\|≥0.90 with period/damping, complex-pair-count and damping-growth FAILs, HYBRID hard-stop at +0.0405%, thresholds from measured baseline only (0.999 may already be under baseline), H=200 production-config paths, D3 pure-supply-shock sd_gap non-worsening test | **ADOPT.** Entire battery archived verbatim in §4 as the mandatory harness template for any successor; the D3 test (objective must not worsen on eps_lambdaN_LR/eps_wdr/eps_ib) is the missing "did the objective get worse elsewhere" check v1 lacked. |
| 12 | accounting §2 | `D_c` splices price-frame `omega_pc` into a quantity-frame partition; `s_c = 0.154 < dw_c = 0.1687`; `m_c+n_c+dw_c+omega_pc = 1.0147 > 1`; no accounting referent | **ADOPT-DISPROOF** (Leg 2). Both infeasibility proofs reproduced to the digit this session [stated]. |
| 13 | accounting §3 | inelasticity premise false for dwellings (40% of the unrouted slice); correcting it collapses the justified uplift to ~1.00 | **ADOPT-DISPROOF** (Legs 1, 3A). The central disproof. |
| 14 | accounting §4.2/4.3 | K3 certifies a partition the model doesn't implement (implemented import absorption 0.0772 vs assigned 0.2556, 3.3×; partition sums to 0.8217 not 1); v1's 0.224 was wrong-basis twice; Check (k) is vacuous (K1/K2 are the E3 definitions) | **ADOPT** (feeds Legs 3B/5a; A2/A3). Check (k) reclassified: a literal-drift guard only, never a no-double-count certificate. The *real* certificate — `m_marg + n_marg + (model import elasticity) + (model dwellings elasticity) ≤ 1` from `model_object.json` — is archived in §4. |
| 15 | accounting §5 | ~38% of the consumption leak is the `w_iad_*` content-vs-share mis-specification (`:1821` says "NOT shares" but iad is used as a growth rate where shares belong); implemented dln_c coefficient 0.0425 vs content-consistent 0.1189 (ratio 0.36), business inv 1.64× too large; Σ w_j·imp_j = 0.283 vs w_m = 0.23; adopting the uplift hard-codes this error | **ADOPT-DISPROOF** (Leg 5a) and **redirect #1** in §5. Ratio 0.357 reproduced from compiled values [stated]. |
| 16 | accounting §6 | eps_i is 3.6% of sd_gap variance; dominant drivers eps_pcom 23.5% / eps_m_ne 16.9% untouched; G4 shutoff −23.9% dominates; delivered reduction 7.7% at 1.182, 0–2% at defensible uplift; cost/benefit fails | **ADOPT-DISPROOF** (Leg 5b). Variance shares re-read from the committed report (0.2346/0.1685/0.0363) and the extrapolation reproduced (7.7%/2.3%/0%) [stated]. |
| 17 | accounting §7/§7.1 | 1.182 derivable from neither coherent calibration (A→1.00, B→1.377-on-boundary); no constant content vector can restore GDP(E)=GDP(P) (G4 EC; eps_q/eps_q_m/eps_ag; horizon-varying absorption) | **ADOPT-DISPROOF** (Leg 3). This is the item that forces REJECT rather than REVISE: there is no value of the proposed parameters at which the design is simultaneously premise-consistent, boundary-safe, and worth its cost. |
| A | closure N1 | market-potential reference is a normalisation, not the natural reference; supply-only composite equally closure-safe | **ADOPT** — superseded by R-A, which resolves it (realised, not potential, supply-only reference). |
| B | closure N2 | GDP(P) responds negatively to potential at fixed demand | **ADOPT** — merged into item 10 (same defect, gap-space statement). |
| C | closure N4 / accounting N4 | nmk add-on bracket fires on `eps_nt`/`eps_y_nmk` care-economy trend shocks (+0.0102/unit THETA0 term); belongs in the owed gate-v2 `eps_y_nmk` row | **ADOPT** — moot under REJECT; the gate-v2 row (register-owed) should still gain `eps_y_nmk` independent of this design. |
| D | closure N5 | mining reroute is a reduced-form patch for the `psi_qm = 0` omission; the structural alternative (domestic-demand leg in `q_m_gap`) was never named | **ADOPT** — named in §5 as candidate follow-up, estimation-gated per coefficient policy (estimate, don't impose; never impose a stylised fact against a significant estimate). |
| E | closure N6 | `w_nm_m = 0.171851` must be cited in any content discussion | **ADOPT** — cited (Leg 2, verified [stated]). |
| F | accounting N1 | `1 − omega_pib` vs `m_ib + n_ib` are two measurements of the same quantity; their ≈0 difference is construction, not measurement — v1's "measured marginal≈average, factor 1.00066" basis for excluding ib/gi rested on nothing | **ADOPT.** v1's exclusion table is withdrawn with the spec; the conclusion (no ib/gi treatment) survives trivially under REJECT, now for the right reason. Register draft corrected (see §6). |
| G | accounting N2 / stability D4a | chi=0 bitwise inertness is optimistic (incidence-pattern reordering); trigger #3 could fire spuriously; tier inconsistency (1e-12 vs 1e-9) | **ADOPT** — A4 ruling; `@#if` gating is the template pattern for any future staged landing. |
| H | accounting N3 | the loop that has actually bitten is the `b3_ib` multiplier-accelerator (`theta_dem` was raised to 0.15 once to damp its level form); the 8× wall was measured on a different loop | **ADOPT** — merged with item 3's census; any successor must sweep the accelerator loop explicitly. |
| I | accounting N5 | net product taxes inside `s_c` are elastic at the margin; "absorbed conservatively" is backwards | **ADOPT** — merged into item 9 (Leg 2). |
| J | stability D4b | rollback trigger #9 hardcoded −0.377% against pin doctrine | **ADOPT** — template rule: harnesses read `CURRENT_IRF_PINS.txt`, never carry pin literals. |
| K | stability D4c | THETA0 re-solve feasibility (`expl_theta0 == 0`, `n_unit` delta) must be asserted before trusting H=200 numbers | **ADOPT** — template rule (§4). |
| L | stability D4d | Check H (b) uses the `n_ib·(1−w_ib_m)` C4 form; any future ib-leg add-on requires re-deriving (b), not re-hashing | **ADOPT** — recorded as a maintenance note for `check_weight_closure.py` (no change needed now). |
| M | stability §1.3–1.4 (survived) | contemporaneous loop is negative feedback and the change would have *damped* it (multiplier 0.8734→0.8548); pQ/n uplift ~1.16× vs 8× wall, with the caveat that the wall was measured on reader coefficients, equivalent only for consumption-dominated gaps | **ADOPT as record** — v1's best stability arguments, preserved so a future proposal doesn't re-derive them; they were necessary but not sufficient (Leg 4 bound elsewhere). |
| N | all three (survived) | the blanket ×1.3023 rescale is correctly rejected (permanent `0.3023·w_qn_nm·δ` wedge, the 3c28165b defect); BGP preservation, uniform-shift self-closing (`Σa_t = χc(δ_c−ΔP)`), order-1 exactness of both potential references, unit-class consistency (no /100 bridge), satellite telescoping (`Σ_d o_d_c = m_c` to 5e-17), E-block exactly-once hygiene | **ADOPT as record** — the machinery that survived three adversarial passes is archived in §4 so it is not lost with the rejection. The blanket-rescale rejection is elevated to a standing ruling (§4). |

---

## 4. The ruling (for the register — do not re-propose)

**REJECTED 2026-08-03: marginal-VA-content routing of the demand cycle (average-content
legs + cyclical-excess add-on at marginal content), v1 = consumption, uplift ×1.182.**
Grounds (each independently sufficient, all measured against the compiled model at
`83f4a59f`): (1) the inelasticity premise is false for dwellings — `beta_dw_c = 0.053`,
`rho_dw = 0.945`, LR gain 0.9636, 40% of the unrouted slice, `au_pac.mod:3484` in writing;
(2) the denominator `D_c = m_c+n_c+omega_pc` splices price- and quantity-frame contents
and has no accounting referent (`s_c = 0.154 <` dwellings content 0.1687;
`m_c+n_c+dw_c+omega_pc = 1.0147 > 1`); (3) no coherent calibration yields an uplift both
premise-consistent and boundary-safe (honest: 1.00–1.05; identity-closing: 1.377 on the
absorption=1 boundary), and no constant content vector can close GDP(E)=GDP(P) at all
horizons; (4) the HYBRID band has 0.0405%-of-level slack against two same-class precedents
of +0.049%/+0.042% each, with a standing prohibition on a third widening
(`check_bk.m:100`); (5) delivery 0–2.3% of std(sd_gap) at a defensible calibration, on a
symptom whose dominant drivers (eps_pcom 23.5%, eps_m_ne 16.9%, G4 −23.9% shutoff) the
design cannot touch.

**Also standing, from the same investigation:** the blanket ×1.3023 content rescale is
rejected with prejudice (reopens the 3c28165b permanent phantom wedge — confirmed
independently by all three reviewers); and exports are excluded from any content-uplift
scheme on economics (price-rationed resource supply, `b_xres = 0`), not merely prudence.

**Reopen conditions (all four, cumulative — anything less is re-litigation):**
1. `w_iad_*` content-vs-share resolved (§5.1) and the residual consumption leak re-measured;
2. `s_c` decomposed in `build_io_bridge` into {dwellings, mining, ag, net product taxes,
   basis residual} with the elastic denominator re-derived from **realized elasticities**
   (`ι` = implemented import elasticity, `δ` = `beta_dw_c/(1−rho_dw)` dwellings response,
   mining/ag = 0) at a stated target horizon;
3. the register §1.-4 root-displacement analysis done, with a predicted HYBRID displacement;
4. the successor uses the **R-A form** — reference the realised supply-only sector
   aggregate `sog_t = [w_qn_m·Δln_Q_m + w_qn_dw·Δln_Q_dw + w_qn_ag·Δln_Q_ag − Σw·g]/Σw` —
   which preserves the exact potential-cancellation of `ln_Q`, self-limits when dwellings
   responds, keeps all references predetermined at t (no new simultaneity, no forward-jumper
   coupling), and is additive in the sense the additive-vs-renorm ruling intends.

**Archived machinery for any successor** (survived three adversarial passes; do not
re-derive): the reduced form `yhat_t = (1−θ)yhat_{t−1} + F_t − w_qn_nm(ΔlnQN_nm,t − g_qnm)`;
the proof that a de-drifted excess bracket cumulates path-independently to
`χ·c·(δ_c − ΔP)` and self-closes on uniform shifts for any marginal content; the order-1
exactness of `dln_y_star_nm`/`dln_y_star_nmk` as potential references; the satellite
telescoping under `o_d_c/m_c` allocation; the harness template — in-run sharp-prediction
test (fail if |realised − χ·c·(δ_c−ΔP)| > 0.02), drift-slope-growth flag (>25%), full
spectrum reporting (every |λ|≥0.90 with period `T = 2π/|arg λ|` and damping `|λ|^T`,
complex-pair-count FAIL, HYBRID hard-stop at the measured slack, thresholds set from
measured baselines only), H=200 production-config paths, THETA0 feasibility asserts,
pure-supply-shock sd_gap non-worsening (D3), delivery adjudication at
Q4/8/12/20/40/100 + cumulative with sign-flip veto, absorption(h) ≤ 1 computed from the
implemented elasticities, three-regime margins, pins read from `CURRENT_IRF_PINS.txt`.

---

## 5. What should be done instead (ranked)

1. **Open a register item: `w_iad_*` content-vs-share audit** (from item 15). Either the
   `:1821` "import-CONTENT coefficients, NOT shares" convention is deliberate — in which
   case document *why* the per-component import distribution is intended to be
   non-content-consistent (the consumption coefficient is 0.36× content-consistent,
   business investment 1.64×, and `Σ_j w_j·imp_j = 0.283` vs `w_m = 0.23`) — or it is the
   FR-BDF/wp1044 Eq-107 recipe mis-transcribed, in which case re-estimate the import block
   on shares `imp_j·w_j/w_m` (estimation change ⇒ full §3 battery + repin). This is the
   largest identified contributor to the consumption wedge (~38%) and eps_m_ne alone is
   16.9% of sd_gap variance. **Highest value-per-risk of anything found in this
   investigation.**
2. **Run the owed root-displacement analysis** (register §1.-4) — it gates *every* future
   demand-side reader change, not just this one, and the HYBRID band is currently
   un-spendable without it.
3. **Decompose `s_c` in `build_io_bridge`** (measurement only, no model change): the
   {dwellings, mining, ag, taxes, basis} split plus a documented reconciliation of
   `omega_pc` (price frame) vs `1 − m_c − n_c` (quantity frame) vs `w_nm_m` (raw basis).
   Cheap, MATLAB-free, and a precondition to ever discussing content calibration again.
4. **If sd_gap is the objective, target its actual drivers**: G4 (the
   `theta_dem`/`theta_dem_nmk` reconciliation drains, −23.9% shutoff — architectural, so
   any proposal must confront the gap-identity ruling of 2026-08-02), and the
   eps_pcom/eps_m_ne channels (40.3% of variance combined). Consumption content routing
   was never where the variance is.
5. **Optional, estimation-gated**: a domestic-demand leg in `q_m_gap` (`psi_qm > 0` on
   domestic activity) is the structural fix for mining demand-blindness (closure N5).
   Estimate it; if the data say zero (as the compiled `psi_qm = 0` suggests they did),
   it stays zero — never impose a stylised fact against a significant estimate.

## 6. Companion-document disposition

- `MARGINAL_SPEC.md` (v1) — superseded by this memo; retained as the record of the
  proposed design. Do not execute any E-block from it.
- `MARGINAL_MEMO.md` — obsolete (results memo for an adoption that will not happen);
  retained, header-marked by this memo's existence in the same folder.
- `register_entry_draft.md` — rewritten this session to the rejection form (was
  adoption-flavoured and carried v1's withdrawn "measured 1.00066" claim, per item F).

## Open questions

1. Is the `w_iad_*` content-vs-share usage deliberate (FR-BDF wp1044 Eq 107 transcription)
   or a bug? (§5.1 — needs the wp1044 recipe checked against `:3316/:3342/:3350`.)
2. What is the true composition of `s_c` (dwellings / mining / ag / net product taxes /
   basis residual)? (§5.3 — `build_io_bridge` work.)
3. Why do demand-side reader changes displace the HYBRID `beta_uip` jumper root?
   (register §1.-4, owed before any successor.)
4. Would the R-A form (realised supply-only aggregate reference) deliver a measurable
   sd_gap reduction at a premise-honest calibration, given mining+ag ≈ 0.045 of a
   consumption dollar? A priori ≤ 2.3%; likely not worth it — measure only if reopen
   conditions 1–3 are met for other reasons.
