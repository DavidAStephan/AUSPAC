<!-- model-sha1: a06d580c567d9ff00ea3f99cecd8254848ac59f2 | written 2026-09-30 BEFORE apply_UC1.py ran on the tree | R151 + R152 | STANDING_CLAUSES cited by file -->
# Pre-registration: UC1 (row MW4.1) — the user cost's capital-gains smoothing speed, au_rho_cg 0.85 → 0.975

## §0 The object
- `AU_CG_K = au_rho_cg*AU_CG_K(-1) + (1-au_rho_cg)*(AU_RP_K - AU_RP_K(-1))` (`blocks/financial.mod:802`) enters
  `AU_RKB_GAP = … - au_rkb_cgk*AU_CG_K …` (`financial.mod:776`). Its long-run weight `au_rkb_cgk = (1 - au_rkb_ar_L1)(1 - δ_k)` is a theory
  target and stays.
- Today `au_rho_cg` is production's calibrated 0.85 (`financial.m:64`, asserted equal to production's at `:242`).
- **This row sets it to 0.975**: ECB-MC's coded smoother (WP3119 code appendix, `DE_HGPDR`, PDF p.70), a CLASS CALIBRATION under R152(a).
  The choice follows R151 applied mechanically at MW3.1 (register §1.-704, `rows/ROW_MW21.md`).
- Grounds: AU data do not identify ρ_cg (`evidence/mw2/mw21_rho_cg_profile.txt`: the capital-gains coefficient is insignificant and
  wrong-signed at every ρ, with sup-LR 3.22 < 3.84), and the pre-fixed purpose test passes at Tier 0 (lobe ratio 0.000 against a bar
  of 0.294).

**Knock-on effect inside the block, disclosed before the build.** `financial.m` builds the `AU_CG_K` HISTORY with the same ρ (`:68-75`).
The user-cost OLS moves the imposed terms, including `-au_rkb_cgk*AU_CG_K`, to the left-hand side and runs to a fixed point on
`au_rkb_ar_L1` (`:1105-1114`). So **`au_rkb_i10y`, `au_rkb_ar_L1` and every `(1 - ar)`-scaled coefficient (`au_rkb_fisher`, `au_rkb_rpk`,
`au_rkb_cit`, `au_rkb_cgk`) are re-estimated** on a smaller-variance `AU_CG_K` history. Tier 0 (MW2.1) moved ρ_cg post-compile and did
NOT include this. Its size is not predicted (memory `feedback_predict_nothing_from_one_equation`); it is printed at step 1 and scored
by the mini and the phase battery.

## Build
`apply_UC1.py [--root <dd_twin dir>] [--dry]`, three anchors, each asserted exactly once; a sentinel `ROW UC1` refuses a second run;
the E0 block and the Check T phrase scan run before any write.
- **A** `blocks/financial.m:64`: `r24c_rho` → `r24c_rho_prod` (production's 0.85, kept for the C7 provenance assert). A new line sets
  `r24c_rho = 0.975` with its source and register entry.
- **B** `blocks/financial.m:242`: the C7 assert reads `r24c_rho_prod == pprod('rho_cg')`. A new assert: `r24c_rho == 0.975`.
- **C** `blocks/financial.mod:366`: the placeholder comment is corrected (the value is SET by financial.m to the R152 class value).

## Per-row gates (the row chain `dh_row_chain.sh UC1`, EV_ROOT = this folder's evidence/; a failed NAMED STOP reverts the row)
1. **STOP P1:** pilot aborts (`grep "PILOT: ABORTED"`), or PILOT GATE not ALL PASS.
2. **STOP P2:** Check H FAIL.
3. **STOP P3 (C-PV strict, NO allowance):** any `dd_twin/simulation/**/*.inc` outside `simulation/estimation/financial/` differs, or any
   `h_pac_*`/`pac_*` literal in any compiled `consumption_joint*.mod` differs, from the pre snapshot. Predicted: none moves.
   `business_inv`'s perceived user-cost AR is PORTED at `rho_rKB_aux` (`business_inv.m:343-349`), not read from financial's estimate.
   ⚠ `simulation/estimation/financial/*.inc` are expected to change (they carry ρ_cg and the re-estimated user-cost coefficients); the
   tool's compare scope decides. If it flags them, that is NOT a new decision: they are this row's own block.
4. **STOP P5 (C-Q1, calibration held):** the row's own no-shock effect at Q1, |100·Δlog AU_YER| ≤ 0.005 %.
5. **STOP P4:** recalibration (`run_unconditional.sh 200`), then Check RC must read PASS.
6. **STOP P6 (mini):** a NEW kill-class LR row (`mini_score.py` under R75/R96/R99), or any arm not SOLVED; LR1/LR2 exact.
7. **STOP P7:** `pf_phase2` not PASS, or gates-only not ALL WALLS PASS (W3E-R on every host).
8. **STOP P-PUR (R151's purpose test re-read on the BUILT row):** the comparator probe on the built tree
   (`COMPARM_ONLY=costpush_1pct_ruleoff_neer,mon_100bp COMPARM_REGIMES=R0`).
   - STOP if the GDP lobe ratio |max⁺|/|max⁻| over Q1–Q40 on `costpush_1pct_ruleoff_neer` exceeds **0.294** (R151's bar, fixed
     before any build).
   - STOP if `mon_100bp`'s lobe ratio exceeds the record's (0.000) by more than 0.05.
   - Reason: the knock-on re-estimation (§0) is not in Tier 0, so the row must be shown to achieve its purpose as built.

## Predictions (Tier 0, R0, `evidence/mw2/mw21_tier0.txt`; NOT STOPs; the knock-on re-estimation may move them)

| arm (R0) | record | predicted | band / note |
|---|---|---|---|
| cost-push 1 %, rule off, nominal held: GDP trough | −0.211 | −0.080 ± 0.03 | FR-BDF −0.47 (warning) |
| same: GDP overshoot | +0.124 | +0.000 … +0.03 | — |
| same: IB_NM min / max | −1.46 / +1.74 | −0.09 / +0.26 (± 0.15) | — |
| eps_i GDP trough | −0.536 | −0.539 ± 0.02 | −0.68..−0.147 |

LR1/LR2/LR4: `AU_CG_K` is a smoothed first difference and vanishes in the long run, so no LR level moves by construction. LR3 (the slow
capital/NFA family): the half-life of `AU_CG_K` rises from ≈ 4 q to ≈ 27 q, so a capital row may converge more slowly. That is NOT
predicted either way; the mini scores it under R96 (a NEW failure outside the family, or beyond 3× tol inside it, kills).

## Every reachable shock (memory `feedback_pre_register_every_reachable_shock`)
The user cost reaches every arm through non-mining investment → capital → potential and demand. The mini's 16 LR arms, and at the phase
battery the class table's arms in all three regimes, are all in scope. Disclosed in advance as the arms most exposed:
- price-level shocks (VA price, commodity terms of trade, oil), through `AU_RP_K`;
- the monetary and term-premium arms, through the re-estimated `au_rkb_i10y`/`au_rkb_ar_L1`.

## Kill clauses at the phase battery (MW4.2)
`dd_twin/aux/STANDING_CLAUSES.md` (sha `0955470c980d` at writing; re-read at the battery): D0–D5 as WORKFLOW_DEPLOYMENT_HARDENING §0.5.
A D3 class sign NEWLY lost kills unless R59/R77 exempts it. D2 is a disclosure ratchet.

## Hand acts at landing (MW4.2, after NO KILL)
- Re-pins: lr, three-regime, minted loadings if they moved.
- Check U/W re-freeze citing the register entry; Check TT; README §6.2; Check SEC; twin model object export; DH6 example scenarios.
- Check X/T adjudication: the ground for `au_rho_cg` is "R152(a): class calibration of an unidentified speed, ECB-MC WP3119 p.70".
- **DISCLOSURES:** line 10 (the investment swing) REMOVED in the landing commit (R150). A new line records ρ_cg as a class calibration,
  with the cost-push GDP trough now smaller than FR-BDF's.
- Register entry, ledger MW4.1/MW4.2, sweep 26/26.

## Risks
- **The knock-on re-estimation moves `au_rkb_i10y`** (the investment leg's long-rate loading). The monetary arm's investment response
  could move beyond Tier 0's. STOP P-PUR's side condition and the class table catch it.
- **LR3 slow-mode family:** a slower `AU_CG_K` could add capital rows to the family. R96's cap kills a new one.
- **C-Q1:** the `AU_CG_K` launch state changes (the history is re-generated at 0.975). Its first effect on `AU_YER` is through lagged
  states, so Q1 is predicted inside 0.005 %. Not certain; a C-Q1 failure reverts.

---

## AMENDMENT 1 (2026-09-30, after verifier read (a) returned STOP; written BEFORE the apply ran on the tree and before any gate)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 0955470c980d.

1. **STOP P3 was mis-posed (verifier finding 1).** `dh_cpv.py` snapshots every `dd_twin/simulation/**/*.inc` with no scope exclusion, and
   the chain stops on any diff. The pilot rewrites `simulation/estimation/financial/parameter-values.inc` with this row's own
   parameters. So P3 is re-posed with a NAME-BASED allowance (the tool cannot scope by file):
   `CPV_ALLOW="--allow au_rho_cg au_rkb_i10y au_rkb_ar_L1 au_rkb_fisher au_rkb_rpk au_rkb_cit au_rkb_cgk"`. These are the row's
   parameter and the six the OLS fixed point re-estimates (`financial.m:1105-1116`); grep confirms none occurs in any other block's
   `.inc`. Every other `.inc` line and **every `h_pac_*`/`pac_*` literal stays STRICT**. A moved literal is still STOP P3 (predicted: none).
2. **A missed site (verifier finding 2).** `financial.m:1406` printed `au_rho_cg … <- READ (CALIBRATED-DISCLOSED in production)` into the
   tracked block report. The apply script gains that anchor (label → "CALIBRATED (ROW UC1, R152 …)") and the `financial.mod:259`
   declaration comment. `evidence/uc1/UC1_patch.diff` is regenerated: 4 anchors in `financial.m`, 2 in `financial.mod`, each found
   exactly once. **Hand act added at landing:** `dd_twin/aux/coverage_map_pin.txt:98` (quoting the pre-UC1 pin text "au_rho_cg = 0.85 READ" [superseded]) is re-pinned or
   annotated with the landing's register entry.
3. **STOP P-PUR's reader, named.** From `research/comparators/comparator_overlays_2026-09-29/auspac_ddform_uc1pur.csv`, written by
   `COMPARM_ONLY=costpush_1pct_ruleoff_neer,mon_100bp COMPARM_REGIMES=R0 COMPARM_SUFFIX=uc1pur` run on the built tree: variable `gdp`,
   variant `R0`, CSV `h` 0..39 (= Q1..Q40).
   - lobe = max(max_h gdp, 0) / |min(min_h gdp, 0)| (the MW2.1 tool's definition, `mw21_tier0.m`).
   - STOP if costpush_1pct_ruleoff_neer's lobe > 0.294.
   - STOP if mon_100bp's lobe > 0.050.
