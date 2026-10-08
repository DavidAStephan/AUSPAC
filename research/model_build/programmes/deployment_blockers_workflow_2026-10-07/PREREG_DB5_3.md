<!-- model-sha1: 8234b53d3a9392df8ef3697b71ffbb3510f90bbf | repo-head: cbf19dae | written 2026-10-09 BEFORE apply_DB5_3.py ran anywhere | R202 (§1.-772); SCOPE_DB5_3.md; parent PREREG_IR8_2.md (irf_issues_workflow_2026-10-01) -->
# Pre-registration: DB5.3 — the import-price real-income channel in GAP form (LIVE row)

## §0 The object
`auspac/model/apply_import_income_gap.m` (new; `staged/`), called by `build_joint.m` and `build_joint_pf.m` right after `apply_tg_income`.
LIVE-ONLY at the joint level (DH5.2's idiom): no block, block estimate or belief companion touched. One term on the income anchor:

    AU_HH_OCOR_L  +=  - au_tgm_on*au_c_tg*log(1 + au_tgm_res*AU_M(-1)*(exp((AU_P_M_L(-1)-AU_P_C_L(-1))/100) - exp(X_AU_RPREF))/AU_HH_YPOT(-1))

- `au_c_tg` = 1 (DH5.2's, IMPOSED, not re-typed); `au_tgm_res` = `w_iad_c` (IR8.2/R187, CALIBRATED); `au_tgm_on` = 1 (a gate).
- `X_AU_RPREF` (new exogenous) = the reference log relative price of the previous quarter. History: the realised value, written into
  `data/dbase_updated.mat` by the installer, so the term is zero on history and `res_AU_HH_OCOR`'s inversion is unchanged. Projection:
  `auspac_baseline.m` fills it from ONE backward simulation of its own no-shock path with `au_tgm_on = 0`; with the reference equal to that
  path the term is zero along it, so the term-ON no-shock path IS that path. A forward model in M_ keeps the launch value (diagnostic probes).
- Unlike IR8.2 this row carries ONLY term (c): the core-inflation real-rate half (IR8.1 (b)) is not touched (workflow §7).

**Disclosed limits.** R0's minted consumption expectation is the block's (as DH5.2's). In MCE/HY the reference is the R0 no-shock path,
so the term is not exactly zero on the forward no-shock paths (published as deviations, R9-P); its size there is REPORTED at Tier 0.
Each baseline call costs one extra backward simulation (measured and reported).

## §1 Tier 0 in a scratch clone (`tools/db5_3_clone.sh`), before anything touches the live tree
- **STOP C-Q1 (construction):** the clone's no-shock R0 path (after the pilot, BEFORE recalibration) against the live record's at Q1–Q12:
  max |Δ GDP %| and |Δ u-gap| must be ≤ 1e-6 (solver tolerance). A larger value means the reference is not the baseline the scenario
  runs against: a construction error, the row stops, nothing is landed.
- **STOP P1:** `PILOT: ABORTED` or the pilot gate not ALL PASS (WALL 1 history replication must hold: the term is zero on history).
- **PURPOSE TEST (the bar on its control):** comparator arm `oil_10pct_8q_ruleoff` (imported fuel +10 % held 8 q, rule off), R0: the MEAN
  consumption response over Q1–Q12 (% from the no-shock path) must be NEGATIVE. CONTROL: the live record's same statistic, measured in the
  same run; the bar is meaningful only if the control is POSITIVE (disclosure 11: +0.048 %), and the row stops undecided if it is not.
- **Export control (from the parent):** `eps_tot_perm` consumption at h8, R0, must stay > 0.
- **Named arms, REPORTED (not STOPs):** the fuel arm in HY and MCE (consumption Q1–Q12 path and mean), `eps_s`, `eps_pQ_nm` consumption
  (R0, deviations from the control), the term's value on the MCE/HY no-shock paths, the reference-fill cost per baseline call.
- Predictions: none on magnitudes (memory: predict nothing from one equation); the sign of the purpose statistic is the question.

## §2 If Tier 0 passes: live apply → pilot → recalibration (Check RC) → mini (`run_mini.sh DB5L`) → landing battery
`run_step_fast.sh DB5L1`: KILL clauses D1, D3, D5 by reference; D2′ every banded cell named in the scoreboard, no new implausible cell
beyond the standing set (a new one is a STOP returned to the principal). Hand acts as DB1.4b: the two re-pins, parity re-freeze (W),
README §6.2 (U), the regime table (TT), the seven landing examples (SCN), DISCLOSURES line 11 rewritten (the import channel now
exists; the fuel-arm consumption sign as measured), KNOWN_LIMITATIONS regenerated, register entry, ledger DB5.3, declaration amendment.

## §3 What this cannot say
It adds a demand channel the class has (FR-BDF's trading-gain income); it does not make the real rate read core inflation, so the
headline real-rate channel that pushed consumption up on a fuel shock is still there and the purpose test measures their sum.

## §5 Tier 0 adjudication (written 2026-10-09 ~08:40, after `evidence/db5/clone_chain_db53.log`; clone joint blob 77c2f1ad9268)
- **STOP P1: NOT TRIPPED.** PILOT GATE ALL PASS (WALL 1 history replication holds: the term is zero on history).
- **STOP C-Q1: NOT TRIPPED, EXACT.** max |clone − record| on the no-shock path = 0 on GDP, consumption, business investment, employment,
  the VA price and the u-gap, Q1–Q12 and Q1–Q200 (`t0_db5_3.txt`).
- **PURPOSE TEST: PASS.** Fuel arm (`oil_10pct_8q_ruleoff`), R0 mean consumption h1–h12: clone −0.0297 % (trough −0.0386 @h7) against the
  record's +0.00047 % measured in the same run. **The control is positive but only marginally** (the record path is negative h1–h7 and
  positive from h8, peaking +0.0104 at h12): the bar measures the sign of a small number on the control side, and the clone's move is
  60× the control's mean, so the reading is not marginal on the clone's side. HY identical to R0 (−0.0297); MCE −0.0353 (record −0.0030).
- **Export control: PASS** (eps_tot_perm consumption h8 +0.539, record +0.481).
- **Reported:** eps_s consumption (10 % appreciation) changes sign over h3–h8 (clone mean h1–h12 +0.0075, peak +0.081 @h3; record −0.104):
  cheaper imports raise real income. Inside the class band (−0.90..+0.30), where the class is split on the sign (RSH rises). eps_pQ_nm
  consumption mean −0.005 → +0.005. The reference-fill cost: one baseline call 8.6 s → 28.5 s (measured while another project's MATLAB
  held four cores and the machine paged; an unloaded figure is owed by the battery's own timing).
- **Not anticipated, diagnosed, DISCLOSED (not a STOP):** on the fuel arm's OWN no-shock path the term is not zero (max 3.8e-3 log points of
  the income anchor, R0/HY; 3.7e-3 MCE). Cause: the comparator switches the policy rule OFF after `auspac_baseline` built the reference,
  and the rule-off no-shock path differs from the default-rule one (the relative price 2.5 points higher at Q1). Every default-parameter
  run (class table, scenarios, forecasts, the LR probe's arms) has the term exactly zero on its no-shock path (C-Q1 above); a
  parameter-switching variant reads the default path as its reference, and its published object (the deviation) moves only through the
  term's curvature (log(1+x) with x ~ 0.004). Disclosed in line 11; the comparator is not changed.
**Verdict: Tier 0 PASS → the live chain `tools/db5_3_live.sh 77c2f1ad926877221eadcebe3f44e65c5fc63d2f`.**

## §6 Live chain and battery adjudication (written 2026-10-09 ~10:25; `evidence/db5/live_chain_db53.log`, `killed_DB5L1/`)
- Live: PILOT GATE ALL PASS; live joint blob = the clone's (77c2f1ad9268); recalibration Check RC PASS (YUP −0.0293071129, the record's to 1e-11);
  T0 after recalibration C-Q1 max 5.5e-7 (u-gap pp) ≤ 1e-6; mini 287 PASS / 1 FAIL (diagnostic).
- **Battery DB5L1 (landing tier, key 90ffc7ec…): KILL on D0 — one NEW failure, LR4/eps_pibar_perm/MCE/AU_KB_NM**: dev@T +0.0877 (tol 0.05),
  MOVING (|dev@T − dev@T−40| 0.063 > 0.05), not R75-CONVERGING (|d200|/|d100| = 0.0877/0.1540 = 0.57 > 0.5). D1 PASS, D2 0 cells beyond 2×,
  D2′ one flag (MCE eps_tot_perm/consumption +0.759 = 3.16× the far edge 0.24; a disclosure, not a kill), D3 PASS (9 standing, 0 lost),
  D4 disclosed, D5 PASS; five pinned OPEN rows HEALED, among them the R143 member LR4/eps_pibar_perm/HY/AU_KB_NM (0.053 → 0.045).
- **The row on the record** (the committed report): +0.2158 → +0.1746 → +0.0993, CONVERGING by R75 at ratio 0.46. DB5.3 makes it SMALLER at
  every horizon (Q100 0.154, Q200 0.088) and the ratio test, which divides by the Q100 value, flips it to FAIL.
- **Diagnostic after the kill (not D0; `lr300.log`, `lr300_record.log`):** the same row at T = 300 — DB5.3 0.1675 → 0.0235 → **0.0104 PASS**,
  record 0.1963 → 0.0269 → **0.0121 PASS**. The row converges on both models; at T = 200 the terminal truncates it (HDEP).
- **Verdict: REVERTED (a KILL reverts the row; the tree is back on 8234b53d3a93, pilot re-run, Check RC PASS, sweep 36/36).** The question
  goes to the principal with this test attached (R-DB5.3 in DECISIONS): re-land with the row added to the R143 slow-capital family as
  OPEN-KNOWN, or leave DB5.3 disclosed.
