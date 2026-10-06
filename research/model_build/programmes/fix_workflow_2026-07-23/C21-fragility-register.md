# C21 Fragility Register

**Date:** 2026-07-23 (repair: 2026-07-24, repair-2: 2026-07-24)
**Item:** C21-fragility-register
**Worktree:** `.claude/worktrees/wf_9bc5e37e-5f4-24` (original); `.claude/worktrees/wf_9bc5e37e-5f4-60` (repair); `.claude/worktrees/wf_9bc5e37e-5f4-26` (repair-2: spec-attribution fix)
**Runner script (main tree):** `research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_run.m`
**Raw results:** `research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_results.txt`

---

## Repair summary (2026-07-24, repair-2 addendum)

Four issues total across two adversarial review rounds:

1. **MUST FIX (runner blind to documented hazard) — RESOLVED:** The original runner used H=200 and measured only trough/eig/BK. For beta_cl and psi_dw the documented hazard is a long-horizon sign-flip or non-reversion, not a trough event. The runner could not see either hazard by construction. Fix: H raised to 400; two reversion metrics added to every channel — `|end|/|peak|` and `max_pos_after20` (the largest positive overshoot of yhat_au after Q20). See Section 3 for calibration of the overshoot threshold.

2. **HONESTY (off-script evidence in report) — RESOLVED:** The original report §C2 cited H=400 beta_cl numbers (Q100=+0.017%, Q200=+0.002%) that appeared in the report but were absent from the delivered runner and results.txt. Fix: those numbers are now produced by the updated runner and appear in results.txt. The report text below references numbers from the live battery output only.

3. **CAUSAL STORY (speculative mechanism) — RESOLVED in repair-1, re-diagnosed in repair-2:** The original §C2 attributed the sign-flip's disappearance to "model changes attenuating the amplification loop." Repair-1 noted the loop is still live. Repair-2 (ADVREVIEW2) identified the correct explanation: the documented +0.59%@Q31 sign-flip arose from a **different loading form** (netted candidate spec), not the current production/additive spec. See §C2 below.

4. **SPEC-ATTRIBUTION DEFECT — RESOLVED in repair-2:** The register monitored the *additive* production spec but framed its hazard threshold using evidence from the *netted* rejected candidate, and the runner's channel note did not distinguish the two. Fix: §C2 and §7.2 now state the loading form difference explicitly; the 0.25% threshold is documented as a heuristic (2.3× baseline rebound), not a cross-spec comparison; runner channel note updated. No rerun needed (results.txt unchanged).

---

## 1. Baseline (production model)

| Regime | max\|eig\| | yhat_au trough | Natural rebound | Source |
|--------|-----------|----------------|-----------------|--------|
| REGIME=0 (VAR) | 1.000000 | -0.3388%@Q7 | +0.108%@Q68 | battery run 2026-07-24 |
| REGIME=2 (HYBRID) | 1.087546 | -0.3861%@Q7 | +0.135%@Q~65 | battery run 2026-07-24 |

The "natural rebound" is the expected post-trough recovery where yhat_au returns through zero and briefly overshoots. This is a structural property of the current production model baseline — both regimes exhibit it. It is **not** a sign-flip hazard; it is normal monetary-policy normalization dynamics.

Gate bands: REGIME=0 max\|eig\|<=1+1e-6; REGIME=2 max\|eig\|<=1.088043 (n_exp==nfwd=3).

---

## 2. Channel Inventory

| ID | Parameter | Current value | Free-estimate value | Documented reason for zeroing/clamping |
|----|-----------|--------------|--------------------|-----------------------------------------|
| C1 | alpha_c_r | 0.0 | -0.95 [stated: FR-BDF wp1044] / -1.10 [item spec] | ECB demotion: "not an Euler equation where the real rate directly steers consumption" (wp2965); forward-summed PV amplifier causes MCE blow-up |
| C2 | beta_cl | 0.03 | 0.80 (ECB labour-dominant) | Large loading reconstructs wt_H_real_gap->c_hat->yhat_au->wt_H_real_gap amplifier; historically triggered sign-flip in HYBRID |
| C3 | beta_ct | 0.02 | 0.10 (modest boost) | Countercyclical amplifier risk |
| C4 | psi_dw | 0.0 | 0.0119 (AU OLS) | Near-unit-root chain: rho_dw=0.945 * ph_gap (I(1) accumulator); Q200 non-reversion hazard |
| C5 | psi_qm | 0.0 | 0.0199 (AU OLS) | Supply/capacity-constrained mining: commodity price cannot raise output above capacity; spurious commodity->mining->GDP chain |
| C6 | b3_ih | 0.2179 | 0.6066 (free OLS, t=1.21 insig) | IRF-stability: large yhat_au contemporaneous accelerator in housing PAC |

---

## 3. Reversion Gate Calibration

The adversarial review correctly identified that for C2 (beta_cl) and C4 (psi_dw), the documented hazard is **long-horizon reversion/sign-flip**, not a short-horizon trough or eigenvalue event:

- **beta_cl=0.80:** [stated] The scoping note (WEALTH_INCOME_...2026-06-19.md:53) documented "+0.59%@Q31 that never settles" with "BK/eig band satisfied throughout." Note: that evidence was from the **netted candidate spec** `beta_cl*(wt_H_real_gap − wealth_gap)`, not the shipping additive spec. The production spec is additive (see §5/C2). The hazard monitored here is EXCESS positive overshoot in the additive spec.
- **psi_dw=0.0119:** "Q200 non-reversion hazard" — MODEL_HISTORY_AND_FINDINGS.md:399. The hazard is failure to revert to zero by long horizons.

Two metrics are added to the runner (both computed at H=400):

**Metric 1: `|end|/|peak|`** — ratio of `|yhat_au(H=400)|` to `max|yhat_au|`. Baseline is ~0.0000 (yhat_au cleans to machine zero by Q400). Gate: FAIL if > 0.10. Tests that the IRF returns to near-zero regardless of sign.

**Metric 2: `max_pos_after20`** — the largest positive value of yhat_au at any Q >= 21, clamped at zero (negative is not flagged). Baseline = +0.108% (REGIME=0), +0.135% (REGIME=2). Gate: FAIL if > 0.25%.

The threshold 0.25% is calibrated as approximately 2.3x the production baseline rebound (~0.108% in R0). It is a heuristic for the **additive** production spec — it is NOT anchored to the +0.59%@Q31 value from the netted candidate spec (which is a different loading form). The additive spec's own pathological sign-flip boundary (if any) is undocumented; the 0.25% threshold sits ~4% above the highest observed additive-spec R2 value (+0.240% at beta_cl=0.80). A binary "post_hump = any(yhat>0 after Q20)" flag is NOT used because the production baseline itself triggers it (yhat_au goes briefly positive at Q38 as interest-rate normalization feeds through) — making it uninformative.

---

## 4. Register Table (re-run 2026-07-24, H=400, reversion gates live)

The runner produces the full table in `C21_fragility_register_results.txt`. Condensed:

| Channel | free\_val | base\_val | R0 max\|eig\| | R0 GATE | R0 trough% | R0 hump% | R2 max\|eig\| | R2 BK | R2 GATE | R2 trough% | R2 hump% | delta\_R0 | delta\_R2 |
|---------|----------|---------|-------------|--------|-----------|---------|------------|-------|--------|-----------|---------|----------|----------|
| alpha\_c\_r=-0.95 | -0.95 | 0.0 | 1.000000 | **FAIL** | -2.16%@Q4 | +0.618% | 1.124441 | 1 | **FAIL** | -4.14%@Q4 | +0.239% | -1.82% | -3.76% |
| alpha\_c\_r=-1.10 | -1.10 | 0.0 | 1.000000 | **FAIL** | -2.47%@Q4 | +0.738% | 1.132669 | 1 | **FAIL** | -4.47%@Q4 | +0.224% | -2.13% | -4.08% |
| beta\_cl=0.80 | +0.80 | 0.03 | 1.000000 | PASS | -0.37%@Q8 | +0.179% | 1.087590 | 1 | PASS | -0.42%@Q9 | +0.240% | -0.03% | -0.03% |
| beta\_cl=0.10 | +0.10 | 0.03 | 1.000000 | PASS | -0.34%@Q7 | +0.112% | 1.087550 | 1 | PASS | -0.39%@Q7 | +0.141% | -0.002% | -0.002% |
| beta\_ct=0.10 | +0.10 | 0.02 | 1.000000 | PASS | -0.34%@Q7 | +0.105% | 1.087544 | 1 | PASS | -0.39%@Q7 | +0.131% | +0.00% | +0.00% |
| psi\_dw=0.0119 | +0.0119 | 0.0 | 1.000000 | PASS | -0.34%@Q7 | +0.097% | 1.087546 | 1 | PASS | -0.39%@Q7 | +0.123% | -0.004% | -0.004% |
| psi\_qm=0.0199 | +0.0199 | 0.0 | 1.000000 | PASS | -0.34%@Q7 | +0.108% | 1.087546 | 1 | PASS | -0.39%@Q7 | +0.135% | 0.0% | 0.0% |
| b3\_ih=0.6066 | +0.6066 | 0.2179 | 1.000000 | PASS | -0.35%@Q7 | +0.111% | 1.087548 | 1 | PASS | -0.40%@Q7 | +0.139% | -0.011% | -0.013% |

Gate criteria: R0 FAIL if |trough|>=2%, |s_gap|>=5%, max|eig|>1+1e-6, `|end|/|peak|`>0.10, OR max_pos_after20>=0.25%. R2 additionally requires n_exp==nfwd AND max|eig|<=1.088043. All `|end|/|peak|` values are ~0.0000-0.0001 for all channels (all pass), so the reversion gate is not the binding constraint for any row.

---

## 5. Channel-by-Channel Analysis

### C1: alpha_c_r (direct real-rate Euler channel)

**Status: FRAGILE. FAILS BOTH REGIMES at either free-estimate value.**

[stated] Current value 0.0. Free-estimate from FR-BDF wp1044 PV(r_LH) loading: -0.95.

**REGIME=0:** max|eig| stays 1.000000 (bounded), but yhat_au trough deepens to -2.16%@Q4 at -0.95 and -2.47%@Q4 at -1.10, both exceeding the 2% IRF sanity band. The rebound overshoot also exceeds the threshold: +0.618% (at -0.95) and +0.738% (at -1.10), compared to baseline +0.108%. The FAIL is an IRF magnitude failure AND an overshoot failure — both gates fire. In REGIME=0 (pure backward), there is no MCE amplifier; the failure comes from the direct pv_r_lh_gap level effect.

**REGIME=2 (HYBRID):** max|eig| breaks through the band (1.124 at -0.95, 1.133 at -1.10, versus band 1.088). The IRF also fails independently: -4.14%@Q4 at -0.95. The forward-summed real-rate PV creates an additional explosive eigenvalue beyond the 3 expected UIP/discount jumpers (BK=1 still holds, n_exp==nfwd=3, but the magnitude exceeds the discount-derived band).

**Conclusion:** alpha_c_r=0 is load-bearing for both REGIME=0 IRF plausibility and REGIME=2 eigenvalue safety. The ECB demotion is correctly motivated. Any future real-rate sensitivity test must be done at values much smaller than -0.95 (e.g., sweep -0.05 to -0.30).

---

### C2: beta_cl (labour permanent-income leg)

**Status: PASSES at both tested values in both regimes in the current model. Historical sign-flip does NOT reproduce — because the runner tests a different loading form than the one that produced the documented hazard.**

[stated] Current value 0.03. ECB-faithful value: 0.80.

[stated] The documented +0.59%@Q31 sign-flip (scoping 2026-06-19.md:53) arose from a **netted candidate loading form**: `beta_cl*(wt_H_real_gap(-1) − wealth_gap(-1))` routed into the LR target. The scoping note's NET VERDICT explicitly **rejected** the ECB-dominant weighting. The production model ships an **additive** form: `c_hat = ... + a_c_w*wealth_gap(-1) + beta_cl*wt_H_real_gap(-1) + ...` (au_pac.mod:1951), with wealth entering separately from the beta_cl leg. There is no `wt_H_real_gap − wealth_gap` netting anywhere in the current model (grep-confirmed).

[stated] This runner perturbs the scalar `beta_cl` in the **additive** production spec only. It does not reconstruct the netted candidate form. Setting `beta_cl=0.80` here exercises a specification distinct from the one whose +0.59%@Q31 hazard is documented.

**REGIME=0 live results (H=400):** beta_cl=0.80 passes all gates. Trough -0.37%@Q8, max_pos_after20 = +0.179% (below 0.25% threshold), |end|/|peak| = 0.0001 (machine zero). No sign-flip in the additive spec.

**REGIME=2 live results (H=400):** beta_cl=0.80 passes all gates. max|eig| = 1.087590 (within band 1.088043). Trough -0.42%@Q9, max_pos_after20 = +0.240% (below 0.25% threshold), |end|/|peak| = 0.0001.

**The additive-spec loop is live and measurable.** [stated] The state equation `wt_H_real_gap = rho_wtH*wt_H_real_gap(-1) + alpha_wtH_y*yhat_au(-1)` (au_pac.mod:3392; `alpha_wtH_y=0.50` at au_pac.mod:4068) feeds `c_hat` via `beta_cl*wt_H_real_gap(-1)` (au_pac.mod:1951). This is an amplifying loop: yhat_au → wt_H_real_gap → c_hat → yhat_au. In the additive spec at beta_cl=0.80 the loop gain is insufficient to produce a sign-flip at H=400; the hump reaches +0.240%@R2 without exceeding the gate.

**The sign-flip hazard is form-specific, not eliminated.** A future reintroduction of the netted loading form (e.g. routing `beta_cl*(wt_H_real_gap − wealth_gap)` into the LR target as was done in the rejected candidate) would NOT be detected by this battery, which only perturbs the scalar in the additive spec. If the netted form is ever re-introduced, a separate test is required.

**Threshold calibration note:** The 0.25% gate is calibrated as 2.3× the baseline natural rebound (~0.108%@R0) — see §3. It is NOT justified as "below the scoping +0.59%" because that +0.59% figure is from the netted spec; the additive spec's own large-beta_cl behaviour has no documented pathological boundary. The threshold is a heuristic providing ~4% headroom above the observed additive-spec R2 hump (+0.240%). If future vintage changes push the R2 hump toward 0.25%, reassess.

**Current stability risk from beta_cl:** LOW in the current vintage, MONITORED going forward. The small production value (0.03) is still justified on economic grounds (AU data doesn't support ECB-magnitude labour-income elasticities).

---

### C3: beta_ct (transfer permanent-income leg)

**Status: PASSES. Negligible IRF effect even at 5x current value.**

[stated] Current value 0.02. Test value 0.10.

No gate failure in either regime. max_pos_after20 = +0.105% (R0), +0.131% (R2), barely above baseline and well below 0.25% threshold. No fragility concern at this level.

---

### C4: psi_dw (dwelling gap -> house-price feedback)

**Status: PASSES. Non-reversion hazard does not materialize at AU OLS value.**

[stated] Current value 0.0. AU OLS value 0.0119, documented as "Q200 non-reversion hazard" (MODEL_HISTORY_AND_FINDINGS.md:399) via ph_gap I(1) accumulator.

At psi_dw=0.0119, H=400 results: max|eig| remains exactly 1.000000 (R0) and 1.087546 (R2, no change at 6dp). |end|/|peak| = 0.0000 (R0), 0.0001 (R2). max_pos_after20 = +0.097% (R0), +0.123% (R2) — both BELOW the baseline values of +0.108% and +0.135%. The IRF is slightly more muted than baseline due to the psi_dw channel creating a mild countercyclical feedback through dwelling activity.

[inferred] The Q200 non-reversion concern in the original documentation was likely based on a theoretical analysis of the near-unit ph_gap chain (rho_dw=0.945 driving dwelling gap with psi_dw feeding back through ph_gap). In practice the house-price EC speed (lambda_ph=0.184, t=-4.29) prevents ph_gap from being a pure random walk in the model — it reverts around the house-price error-correction equilibrium. At the small OLS magnitude (psi_dw=0.0119) the chain gain is too small to challenge reversion.

**Current stability risk from psi_dw:** LOW at AU OLS value. The zero-constraint is conservative but has minimal economic cost (AU OLS t=1.8, borderline significant).

---

### C5: psi_qm (mining utilisation price channel)

**Status: PASSES. IRF delta effectively zero.**

[stated] Current value 0.0. AU OLS value 0.0199 (t=0.94, insignificant). The psi_qm=0 rationale is economic (supply-constrained mining), not stability-driven.

At psi_qm=0.0199, max|eig| unchanged, yhat_au trough unchanged to 4 decimal places, max_pos_after20 = +0.108% (R0) = baseline exactly. Zero monetary-IRF effect, as expected (the relevant shock for psi_qm is eps_pcom, not eps_i).

---

### C6: b3_ih (housing investment gap accelerator)

**Status: PASSES. Small IRF effect even at free-estimate value.**

[stated] Current value 0.2179. Free OLS estimate 0.6066 (t=1.21, insignificant, N=70).

At b3_ih=0.6066, max|eig| unchanged, yhat_au trough -0.35%@Q7 (delta -0.011% R0, -0.013% R2). max_pos_after20 = +0.111% (R0), +0.139% (R2) — just above baseline, well within gate.

---

## 6. Fragility Summary (updated)

| Priority | Channel | R0 GATE | R2 GATE | Risk type | Action |
|----------|---------|---------|---------|-----------|--------|
| CRITICAL | alpha_c_r | FAIL (trough>2%, hump>0.25%) | FAIL (eig>band, trough>2%) | IRF amplitude + eig explosion | Keep at 0; any non-zero value needs testing at small values first |
| MONITORED | beta_cl | PASS (hump +0.179%) | PASS (hump +0.240%) | Additive-spec overshoot monitored; documented sign-flip was from rejected netted spec (different loading form — not directly comparable). R2 hump +0.240% is close to 0.25% gate. | Keep small on economic+stability grounds; rerun battery each vintage; re-introduce of netted form would need a separate test |
| LOW | beta_ct | PASS | PASS | Negligible | No constraint needed |
| LOW | psi_dw | PASS (hump +0.097%) | PASS (hump +0.123%) | Non-reversion does not materialize at OLS value | Zero is conservative; OLS value is safe |
| NONE | psi_qm | PASS | PASS | No monetary-IRF effect | Economic rationale only; check commodity IRF separately |
| NONE | b3_ih | PASS | PASS | No gate failure at free OLS | Shrinkage is not stability-required in current vintage |

---

## 7. What Changed vs. Prior Documentation (updated repair-2)

1. **alpha_c_r is genuinely load-bearing**: FAILS BOTH REGIMES. No change from v1.
2. **beta_cl sign-flip does NOT reproduce in the additive production spec — and this is a spec-form difference, not loop-gain attenuation:** [stated] The documented +0.59%@Q31 sign-flip (2026-06-19.md:53) was measured under the **netted candidate** `beta_cl*(wt_H_real_gap − wealth_gap)` routed into the LR target, which was explicitly rejected. The production spec is **additive**: `beta_cl*wt_H_real_gap(-1)` with wealth entering via a separate `a_c_w` leg (au_pac.mod:1951). No netting exists in the current model (grep-confirmed). When the runner sets `beta_cl=0.80` it exercises the additive spec only, which peaks at +0.179%@R0 and +0.240%@R2. Prior reports (repair-1) attributed the non-reproduction to "composite loop-gain attenuation" — this was speculative and [inferred] without identifying the true cause. The correct explanation is the loading form difference: [stated]. The amplifying loop (au_pac.mod:3392, alpha_wtH_y=0.50 at au_pac.mod:4068) is still live; its gain in the additive spec is below the overshoot threshold at beta_cl=0.80. The battery monitors the additive-spec hump at H=400; a re-introduction of the netted form would NOT be caught.
3. **psi_dw non-reversion does not materialize:** Confirmed live at H=400. |end|/|peak| = 0.0000, max_pos_after20 = +0.097% (below baseline).
4. **All H=400 numbers come from the delivered runner.** No off-script evidence appears in this report.
5. **0.25% threshold is a heuristic, not cross-spec calibrated:** The threshold is 2.3× baseline natural rebound. It is NOT justified by the netted-spec +0.59% figure (different loading form). Documented in §3.

---

## 8. Runner Script for Future Vintages

The runner at `research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_run.m` is self-contained and re-runnable after any parameter or equation change. Key properties:
- H=400 (was H=200 in original; 400 required to catch long-horizon reversion/sign-flip hazards)
- Computes `|end|/|peak|` (reversion) and `max_pos_after20` (overshoot) for each channel/regime
- Gate: FAIL if `|end|/|peak| > 0.10` OR `max_pos_after20 >= 0.25%` OR existing trough/eig criteria
- Threshold rationale documented in runner comments (2.3x baseline rebound; NOT a cross-spec comparison to the rejected netted-spec +0.59% figure)
- Does NOT modify au_pac.mod

Usage:
```
cd /Users/davidstephan/Documents/AUSPAC/dynare
/Applications/MATLAB_R2026a.app/bin/matlab -sd /Users/davidstephan/Documents/AUSPAC/dynare \
    -batch "run('/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_run.m')"
```

Results land in `C21_fragility_register_results.txt` in the same directory.

---

## 9. Promotion Recommendation

**None.** This item is diagnostic only. No parameter values were changed. The register confirms:
- alpha_c_r should stay at 0 (CRITICAL constraint).
- beta_cl=0.03 is maintained on combined economic + stability (monitoring) grounds; the overshoot at 0.80 is within gate but approaching the threshold in REGIME=2.
- Other channels are safe at free-estimate values; economic/identification grounds (not stability) justify keeping them small/zero.

---

## Evidence Classification

- [stated] alpha_c_r was -0.95 (FR-BDF), zeroed for MCE stability: MODEL_HISTORY_AND_FINDINGS.md line 185.
- [stated] beta_cl=0.80 sign-flip (+0.59%@Q31, BK ok throughout): WEALTH_INCOME_CONSUMPTION_LAYERS_CD_SCOPING_2026-06-19.md:53. That evidence was from a NETTED candidate spec `beta_cl*(wt_H_real_gap−wealth_gap)` routed into the LR target, which the scoping note's NET VERDICT explicitly rejected.
- [stated] Production c_hat loads `beta_cl*wt_H_real_gap(-1)` ADDITIVELY, with wealth entering separately via `a_c_w*wealth_gap(-1)` (au_pac.mod:1951). No `wt_H_real_gap − wealth_gap` netting in current model (grep-confirmed). The runner's beta_cl=0.80 test exercises the additive spec only.
- [stated] Loop `wt_H_real_gap=rho_wtH*wt_H_real_gap(-1)+alpha_wtH_y*yhat_au(-1)` at au_pac.mod:3392; alpha_wtH_y=0.50 at au_pac.mod:4068 — STILL LIVE. `c_hat` loads `beta_cl*wt_H_real_gap(-1)` at au_pac.mod:1951 — STILL LIVE.
- [stated] The additive-spec hump at beta_cl=0.80: +0.179%@R0, +0.240%@R2 (H=400 battery). Does not exceed 0.25% gate. The scoping's +0.59% is from a different (rejected) spec; the two figures are not directly comparable.
- [stated] psi_dw=0 to break near-unit-root chain / Q200 non-reversion hazard: MODEL_HISTORY_AND_FINDINGS.md:399.
- [stated] psi_qm=0 because supply-constrained: au_pac.mod line 1401 comment + MODEL_HISTORY line 338.
- [stated] b3_ih=0.2179, free OLS 0.6066: AUSPAC_WORKING_PAPER.md Table line 2840.
- [inferred] Additive-spec loop gain at beta_cl=0.80 is insufficient for sign-flip at H=400 in the current model. The mechanism for this (relative to the rejected netted spec) is the absence of the wealth_gap netting term which removed cross-amplification; this is [inferred] as the spec-form difference rather than loop coefficient changes.
- [inferred] psi_dw safety at OLS value: ph_gap EC speed prevents pure random walk accumulation at psi_dw=0.0119.
- [inferred] alpha_c_r failure mechanism: PV amplifier pushes eigenvalue beyond discount band in R2; large level effect causes trough overshoot even in R0.
- [assumed-absent] The original scoping's specific regime configuration when the +0.59%@Q31 was observed is not recorded. The netted spec's additive-spec-equivalent sign-flip boundary is unquantified.
- [assumed-absent] alpha_c_r R2 rows show |end|/|peak| = 0.0123/0.0127 (vs ~0.0001 elsewhere), consistent with mildly non-reverting IRF under the eigenvalue breach; those rows already FAIL on eig_ok, not on the reversion gate.
