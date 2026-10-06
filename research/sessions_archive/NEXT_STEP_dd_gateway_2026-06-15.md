# NEXT STEP — the `dd` gateway test: is genuine trending-target conversion BK-feasible under the PRODUCTION REGIME=0?

**Self-contained handoff for a fresh session.** Read this + the listed files and you can run the next step end to
end. Branch: `feat-agriculture-sector` (HEAD `183c642`; 6 ahead-of-the-agriculture-work commits this session, not
merged to main — user's call). Ultimate goal (memory `project_overview`): ALIGN WITH ECB-BASE (`kind='dl'`, trending
theory targets the ECB-BASE authors would recognise).

---

## 0. WHERE THE PROJECT IS (what this session established)

This session ran the ECB-MC-alignment frontier to its honest edges. Done + committed on `feat-agriculture-sector`:
- **Agriculture sector** (`9f6c834`): farm carved out of non-mining-market (PEER-A GAG=GAGU+GRAIN); non-farm GVA/gap/
  productivity; employment carve + the `yhat_nonfarm` contamination fix. Monetary −0.3492% VAR / −0.2983% hybrid.
- **Levels-vs-gaps audit** (`AUDIT_LEVELS_VS_GAPS_2026-06-15.md`): ~62% levels / 38% gaps, with a prioritised path.
- **Government fiscal**: Stage 2 (consumption/investment split, ECB-MC DE_GO_COR/DE_GO_ITR — `2f3e637`) was the **one
  real structural win** (IRF-moving, data-supported, ratified). Stage 1 (level-EC, `e583dfb`) + Stage 3.1 (debt rule,
  `5985050`) are **bit-identical / data-rejected** — the behavioural EC is rejected (G/Y trends), the financing block
  is report-only.
- **SFC channels** (`bc8efd3`/`f382678`/`aadf1c0`): downloaded ABS 5232/5302/5512 + RBA F2; tested (A)
  financial-wealth→consumption = **rejected** (super-dominated) and (D) sovereign premium = **negligible** (AAA).
- **Levels Layer 1** (`183c642`, `dynare/report_all_levels.m`): offline balanced-growth reconstruction of all 80
  level vars (verified drift table) — AUSPAC **presents as a levels model**, bit-identical. The de-drift "flip" the
  audit imagined is a non-issue (de-drift = standard Dynare stationarisation; trends restored offline).

### ★ THE META-FINDING (read before choosing what to do next)
Every cheap ECB-MC-alignment lever this session was **already done, data-rejected, or BK-blocked**. The AU
fiscal/wealth/debt channels beyond housing are genuinely THIN in the data (4 consecutive rejections) — the model's
treatment is empirically justified, NOT incomplete. The ONE honest remaining seam, surfaced by the Layer-1 FIT CHECK:
the model uses a **UNIFORM `g_y`=0.75%/q BGP drift**, but the data show **component-specific trends** (1990-2025 SA CVM
avg growth %/q): GDP 0.70, consumption 0.73 (track g_y), but **govt 0.86, business-inv 1.05, exports 1.06, imports
1.35, dwellings 0.55** — the expenditure/sector shares SHIFTED. That is the genuine gap vs the data AND vs ECB-MC
(which carries trending, non-balanced targets). Making the model carry non-uniform trends = genuine `dd` conversion,
which prior work (`archive/LEVELS_CONVERSION_RESUME.md` §0, `archive/BELIEF_REGEN_FINDINGS_2026-06-07.md`) proved
breaks Blanchard-Kahn — **BUT that was tested under the FORWARD/HYBRID regimes** (the `n_exp==nfwd` saddle conditions:
trade `nfa_gdp` I(2)→`n_exp=6`, VA-price `n_exp=6`, consumption edim 5→7). **The production default is now REGIME=0
(backward VAR), where there are NO forward-looking vars and the BK gate is just `max|eig(T)|≤1` + monetary reversion.**
So the prior infeasibility **may not bind for the production model.** That is the open, high-value question this next
step settles.

---

## THE NEXT STEP — gateway test: convert EXPORTS to a genuine trending `dd` target under REGIME=0

**Goal:** determine whether genuine trending-target (`dd`) conversion is Blanchard-Kahn-feasible for the PRODUCTION
model (REGIME=0). Exports is the ideal probe: (i) it uses a **DIRECT ECM (`dln_x`), not `pac_expectation`** → no
belief regen needed (the resume doc's recommended Phase-5 block); (ii) the fit check shows the **largest trend gap**
(exports grew 1.06 vs g_y 0.75 — a clear distinct trend to capture); (iii) it is the block that previously broke BK
via `nfa_gdp`/`tb_gap` going I(2) — so it directly tests whether that showstopper binds under REGIME=0 (where
`nfa_gdp` is report-only, `kappa_nfa=0`, so its I(2)-ness may NOT break `yhat_au` reversion).

**Clean FORK (the point of the test):**
- **If it PASSES REGIME=0** (`check_bk_var`: max|eig|≤1, monetary `yhat_au` reverts, nfa_gdp tail not explosive) →
  genuine `dd` is reachable block-by-block for the production model. This **reopens the entire ECB-MC `dl` goal** for
  REGIME=0 (with the documented caveat that the forward regimes stay `ll`). Proceed to the other direct-ECM blocks
  (imports, deflators), then the belief-regen hosts.
- **If it FAILS REGIME=0** (nfa_gdp I(2) breaks monetary reversion / max|eig|>1) → the `nfa_gdp`/`tb_gap` external
  accumulator is the binding constraint EVEN backward. That confirms the **path-B re-architecture** (rework `nfa_gdp`
  so the external block isn't I(2)) is the *only* route to genuine `dd` — a clean, decisive negative result. Fall back
  to keeping exports `ll` + the bit-identical deterministic `g_x` scaffold.

### ★ KEY: the exports block is ALREADY in dl-form (verified in the live code)
`dln_x = g_x + b0_x*x_gap(-1) + b1_x*(dln_x(-1)-g_x) + b2_x*yhat_us + b3_x*s_gap + eps_x` (drift g_x + deviation-AR,
error-correcting `x_gap = ln_x_eq - ln_x_level` to the target `ln_x_eq = (1-w_x_res)*beta_x*ln_wdr + w_x_res*ln_QN_m +
gamma_x*s_gap`); `ln_x_level = ln_x_level(-1) + (dln_x - g_x)` (Fix-C de-drift). So exports ALREADY error-correct to a
trending target (`ln_wdr`). The only thing making it `ll`/uniform vs genuine-dd-vs-data is that **all the drifts are
g_y** (g_x=g_world=g_y=0.75), so the export target trends at the SAME rate as everything else (balanced growth). The
gateway test is therefore NOT a conversion — it is a **NON-UNIFORM-TREND re-calibration + BK re-test**: make world
demand / exports trend FASTER than g_y (the data: 1.06) and see whether the resulting external-balance drift
(`nfa_gdp`/`tb_gap`) breaks REGIME=0. (No `scratch_levels` prototypes exist anymore — the live block IS the
implementation; follow RESUME §2/§4 for the F3 arithmetic.)

### Procedure (gate after EVERY edit with `check_bk_var.m`, REGIME=0)
1. **Baseline.** Run `check_bk_var` (REGIME=0) + record the monetary IRF (`yhat_au −0.3492%@Q10`, the ratified Stage-2
   headline), `max|eig(T)|`, and the `nfa_gdp`/`tb_gap` tail behaviour (long-horizon probe). This is the reference.
2. **MINIMAL PROBE FIRST (1-param, decisive).** Bump `g_world` (au_pac.mod :1062, currently `=g_y`) to the data
   world-demand rate (~1.06%/q; proxy = AU export-volume avg growth, or FRED GDPC1 trading-partner-weighted). Since
   `g_x=g_world` and the export target loads `beta_x*ln_wdr`, this makes exports trend faster than GDP (rising export
   share, as in the data). Re-pin `g_x` to stay consistent with the export-target trend if needed (F3:
   `g_x = (1-w_x_res)*beta_x*g_world + w_x_res*g_y`, since `ln_x_eq` is a weighted sum of `ln_wdr` and mining `ln_QN_m`).
   Run `check_bk_var`. **This single change tests whether a non-balanced export trend breaks REGIME=0.**
3. **If the minimal probe drifts** (`nfa_gdp`/`tb_gap` non-revert), that is the external-balance constraint: a faster
   export trend with imports/GDP at g_y makes the trade balance drift. To make it COHERENT you must also set the
   import trend `g_m` (data 1.35) and reconcile the external balance — the "atomic exports+imports+nfa refactor"
   (memory `project_levels_phase5_trade`). That coherent non-balanced trade is exactly the path-B test.
4. **Gate under REGIME=0** (`check_bk_var.m`): PASS = max|eig(T)|≤1 + monetary `yhat_au` reverts (|end|<0.10×peak).
   **Crucially inspect `nfa_gdp`/`tb_gap`**: do they revert or drift/explode? (The I(2) question.) Use a long-horizon
   probe (the pattern in this session's `probe_*.m` files: build T,R from `au_pac.dynamic_g1`, simulate 600q, check the
   end value). nfa_gdp is report-only (`kappa_nfa=0`), so I(2) there may be tolerable IF it doesn't feed `yhat_au`.
5. **Also gate `check_bk.m` (REGIME=2 hybrid)** — it will likely BK-FAIL (the prior `n_exp=6` result). That is
   EXPECTED and OK: the conclusion is "genuine `dd` exports works for the production REGIME=0 but not the forward
   regimes" (a hybrid-dd/ll model — the blessed terminal state). Record both regimes' verdicts.
6. **Fit check.** Re-run `report_all_levels.m`: the reconstructed `ln_x_level` should now trend at the export data
   rate (1.06), closing the fit-check gap for exports (the deliverable proof it worked).
7. **Commit-on-PASS** (REGIME=0). If REGIME=0 also fails, commit the negative finding + the `g_x` scaffold fallback,
   and update the handoff to point at path-B (nfa_gdp rework) as the confirmed only route.

### Risks / guardrails (from the prior conversion's hard-won lessons, RESUME §5)
- **Never put the drift in a level law** (`ln_X=ln_X(-1)+dln_X+g_X` → singular Jacobian/FAIL). Use the Fix-C form
  `ln_X=ln_X(-1)+(dln_X−g_X)` and restore the trend offline.
- **An h-loading on a trending target must enter as the coint gap** `(target(-1)−host(-1))`, never raw (raw → explosive).
- **F3 arithmetic:** the host's increment SS is `GN·g/(1−ΣAR)`, not g — set `g_x` to THAT, not `g_y`.
- Run the **completeness re-grep** of every `g_x`/`ln_x_level`/`ln_wdr` consumer before editing (a missed consumer is a
  latent break).
- This is **IRF-moving** if it passes (exports now forward-respond to a world-demand trend shift) — ratify the new
  monetary/trade IRFs with the user.

---

## 1. WHY THIS IS THE RIGHT NEXT STEP
Everything else is settled: the fiscal/wealth channels are data-rejected (don't pursue), Layer-1 levels reporting is
done, and the de-drift is a non-issue. The only open, high-value, decision-relevant question left is whether the BK
ceiling that blocked genuine `dd` (established under the forward regimes) actually binds for the **production REGIME=0**.
Exports is the cheapest, highest-information probe (direct ECM, biggest data-trend gap, the prior showstopper block).
The result FORKS the whole project cleanly: reopen `dl` block-by-block, or confirm the path-B `nfa_gdp` re-architecture
is the sole route. Either outcome is a decisive, committable conclusion.

## 2. RESUME POINTERS
- **This session's audit + scopes:** `AUDIT_LEVELS_VS_GAPS_2026-06-15.md`, `DEDRIFT_LEVELS_REPRESENTATION_SCOPE_2026-06-15.md`,
  `GOVERNMENT_STAGE3_DEBT_RULE_SCOPE_2026-06-15.md`, `GOVERNMENT_LEVEL_EC_WORKPLAN_2026-06-15.md`.
- **The conversion bible:** `archive/LEVELS_CONVERSION_RESUME.md` (§2 Fix-C model, §4 per-block incl. Phase 5 exports
  recipe, §5 lessons), `archive/NEXT_PROJECT_levels_conversion_workplan.md`, `archive/NEXT_PROJECT_dl_remaining_blocks.md`,
  `archive/BELIEF_REGEN_FINDINGS_2026-06-07.md` (the BK-infeasibility findings — note they are forward-regime).
- **Code:** `dynare/au_pac.mod` — exports block ALREADY dl-form: `dln_x` (:3146), `ln_x_eq` (:3119, loads `ln_wdr`),
  `x_gap` (:3122), `ln_x_level` (:3052); drifts `g_x`/`g_world` (:1062-1063, both =g_y now); `beta_x`/`w_x_res`/
  `gamma_x` (the export-target loadings); the Phase-3 de-drift infra (:389); `nfa_gdp` (:3099), `tb_gap`, imports
  `dln_m`/`ln_m_level`/`g_m`. (NB the `scratch_levels/` prototypes referenced in the archive RESUME doc are GONE — the
  live dl-form block is the implementation.) Levels reporting: `dynare/report_all_levels.m` + `report_levels.m` +
  `levels_drift_table.mat`.
- **Gates (toolchain `reference_bk_verify_toolchain`):** `/Applications/MATLAB_R2026a.app/bin/matlab -batch
  "cd dynare; run('check_bk_var.m')"` (REGIME=0, the PRIMARY gate here) + `check_bk.m` (REGIME=2, expected-to-fail) +
  `check_identities.m`. Monetary baseline: yhat_au −0.3492%@Q10 (VAR) / −0.2983% (hybrid).
- **Memories:** `project_levels_vs_gaps_audit` (this session's full thread), `project_levels_conversion`,
  `project_belief_regen_ecbmc_dl`, `project_var_fix_implementation` (REGIME=0 stability), `project_overview` (policy:
  impose theory targets, estimate speeds, calibrate-with-disclosure where unidentified).
- **Order:** baseline gate → refine g_world → flip exports to dd → REGIME=0 gate + nfa_gdp reversion probe → REGIME=2
  gate (record) → fit check → commit. **Pause for the user on the FORK** (reopen-dl vs confirm-path-B) and on any
  IRF-moving ratification.
