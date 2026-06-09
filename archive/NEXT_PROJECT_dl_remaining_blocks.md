# Plan — finish the remaining `dl` candidates

**Created 2026-06-06**, end of the dl-migration session. Companion to
[`NEXT_PROJECT_dl_migration_workplan.md`](NEXT_PROJECT_dl_migration_workplan.md) (strategy + the per-block
table + the execution log of what's done). This doc is the **do-the-rest** checklist: ordered, self-contained,
executable block-by-block without further input. Each block follows the recipe the session proved 4× (imports,
exports, housing, + D1 investment).

---

## 0. State at the start of this plan

**Done & merged to `main`** (all BK-verified `edim=5`, `max|eig|=1.08701`, SS=0):
- Phase-0 falsification pilot (insulated belief VAR does NOT cure the pure-VAR blow-up → instability-cure
  motivation killed; `dl` proceeds on fidelity grounds).
- **Imports** full `dl` (`beta_m_ne 1.5→1.0` unit elasticity, speed re-estimated `b0=0.062`).
- **Exports** full `dl` (unit elasticity confirmed via FRED GDPC1; genuine LR speed too slow → kept SA speed 0.363).
- **Housing** D1-style structural `ih_hat` (FR-BDF flexible accelerator, unit income − real user cost; `h_pac_ih` regen).
- **Investment** target already D1 (CES user-cost FOC `ib_hat`, `h_pac_ib_nm` regen) — pre-session.
- **Non-market VA price** already CES factor-price dual (`gamma_ulc=(1−α)σ`, `gamma_uck=α·σ`, `au_pac.mod:762-763`).

**THE CROSS-BLOCK LESSON (apply everywhere below):** the theory **target** is the durable, often
data-confirmable `dl` win; on AU data the cointegration **speed** is frequently too slow (residual AR≈0.9) to use
in the cyclical model and must be **calibrated** (keep the strong SA/identified speed, or a sensible value). Don't
write back a genuine-but-slow speed that creates a near-unit-root — it flips IRFs wrong-signed (the exports
`b0=0.051` lesson). And: structural AU estimations are usually wrong-signed/insig → **calibrate the target from
theory**, per the project rule.

---

## 1. THE PROVEN PROCEDURES (use verbatim; gotchas baked in)

**Toolchain.** Dynare 7.0-arm64 + MATLAB R2026a. Always run with an explicit start-dir to avoid `cd` drift:
```
/Applications/MATLAB_R2026a.app/bin/matlab -sd /Users/davidstephan/Documents/AUSPAC/dynare -batch "run('check_bk.m')"
```
GOTCHAS (cost time this session): `dynare au_pac.mod noprint` is **invalid** (use `nograph`); `hp_filter.m` is
**gone** from the repo; `fred_*.csv` and `results_*.txt` are **gitignored** (regenerable — provenance lives in the
tracked `estimate_*` script + the writeback comment); the Bash tool's cwd **persists** across `cd` calls.

**BK gate (after EVERY model edit; the iron rule).**
```
matlab -sd <repo>/dynare -batch "run('check_bk.m')"   # expect: BK SATISFIED, edim=5, max|eig|≈1.08701, max|SS|=0
```
Then sanity-check IRFs with a throwaway script (`dynare au_pac.mod nograph`; read `oo_.irfs`). **Scale convention
(critical — a `*100` bug wasted time):** the IRF is ALREADY in %-points. Print `irf*scale` **directly, NO `*100`**.
`scale = target / sqrt(M_.Sigma_e(strcmp(M_.exo_names,sh),strcmp(M_.exo_names,sh)))`; for a 100 bp monetary shock
`scale = 0.25/σ(eps_i) = 2.262`. Baseline monetary `yhat_au` is now ≈ **−0.039%** (post imports/housing).
Cross-check vs `dynare/irf_numbers_for_paper.txt` (note: that file is the pre-session −0.064% baseline).

**h_pac regen pipeline (for PAC blocks only — consumption, employment; proven on D1 + housing).** A PAC block's
target lives in BOTH the live `au_pac.mod` law AND the offline belief `aux/aux_<block>.mod`. To change it:
1. Edit the belief law in `aux/aux_<block>.mod` (the `var_<x>` equation + its param values).
2. Regenerate:
```
matlab -sd <repo>/dynare/aux -batch "dynare aux_<block>.mod nograph; \
  nm=M_.param_names; h=find(contains(nm,'h_pac_<tag>')); \
  for i=h.', fprintf('%s = %.13g;\n', nm{i}, M_.params(i)); end"
```
   The generated names match `au_pac.mod`'s `h_pac_<tag>_*` **exactly** (verified for ih). Capture the printout.
3. Paste the regenerated `h_pac_<tag>_*` literals into `au_pac.mod` (replace the existing assignments).
4. Set the **live** target-law params in `au_pac.mod` to the SAME values as the belief (keep them consistent —
   this session confirmed belief↔live were in sync via the writeback block; preserve that).
5. BK gate + IRF sanity. Each block on its own branch `dl-<phase>-<block>`, `--no-ff` merge to main with a
   descriptive message (the established convention).

NB blocks that are **plain ECMs, not PAC** (trade, deflators) have **no h-vector** — just change the target
params + speed, BK-gate. No regen.

---

## 2. TIER 1 — low-risk gap-form `dl` (do these first; each ½–1 session)

### 2.1 Deflator ECMs — VERIFY/tidy (lowest risk; likely little/no model change)
**Status:** already `dl`-style. Each is a two-step ECM error-correcting to a cointegrating `*_star_level` target
with calibrated cost-share weights + an estimated speed:
- `pi_m_ne` (`au_pac.mod:2382`) → `p_M_ne_star_level = beta0_pm*pQ_level_nm + (1−beta0_pm)*pcm_aud_level` (:2379) — AU-estimated (C3).
- `pi_c` (:2410) → `p_C_star_level`; `pi_ib` (:2414) → `p_IB_star_level`; `pi_ih` (:2418) → `p_IH_star_level` (C3 done);
  `pi_x` (:2430) → `p_X_star_level`; `pi_Q_m` (:1942) mining VA deflator (`rho_pQm=0` ⇒ = `dln_pcom`).
**Task:** confirm (a) each `*_star_level` weight set is theory/cost-share calibrated (not a reduced-form fit), and
(b) each `b_ECM_p*` speed is right-signed. Per the per-block table 3/6 are AU-estimated & identify; the rest are
calibrated. **Likely outcome: no model change**, just a documentation pass confirming these are already `dl`. If any
`b_ECM` is wrong-signed, calibrate it small-but-right-signed (the lesson). **No h regen** (plain ECMs). BK-gate if
anything changes. **Deliverable:** a short note in the workplan execution log: "deflators already `dl`; verified."

### 2.2 Investment user-cost reconciliation (structural cleanup; no new estimation)
**Status:** TWO user-cost objects coexist — the **live D1** `rKB_hat` (`au_pac.mod:1649`, AR(1) on `i_gap`,
`tau_CIT_gap`; feeds the CES `ib_hat` target) and a **dead** chain `uc_k`/`sigma_ces`(=0.5366,:1202)/`dln_ib_star_bar`
(:2119) gated off by `lambda_hyst=0` (:1353), reporting-only. This is the workplan Phase-4 "reconcile investment"
item — the model carries two inconsistent capital-FOC representations.
**Task:** make `rKB_hat` (the live D1 user cost) the single source of truth. Either (a) retire/clearly-mark the dead
`uc_k`/`dln_ib_star_bar` reporting chain, or (b) re-point it at `rKB_hat` so the reported `ln_IB_star` trend is
consistent with the live target. **No new estimation** (D1 already set the CES target). **h_pac_ib_nm:** unchanged
if `rKB_hat`'s law is untouched (only the dead chain is reconciled) → likely **no regen**. BK-gate (must stay
`edim=5`); IRF must be bit-identical if the dead chain is truly reporting-only (verify with the eps→live≈1e-15 test,
the project's proven "reporting-only" check). **Risk:** low (reporting-only cleanup). **Decision point:** retire vs
re-point — recommend re-point (keeps the reported trend honest) but retire is safe.

### 2.3 Consumption → structural Ando-Modigliani / PIH target (PAC; h_pac_c regen)
**Status:** `c_hat` (`au_pac.mod:1629`) is a reduced-form AR(1) on `yhat_au, i_gap, pi_au_gap, u_gap,
yh_ratio_hat, tau_PAYG_gap`. The block already estimates well (R²=0.82) and the PIH content is half-built via
`pv_yh` (permanent income, a jumper) + `yh_ratio_hat`. LOW priority.
**dl target (FR-BDF/ECB-MC `DE_HH_OCOR`, eq 35):** consumption tracks permanent income + (real) wealth − user cost.
Restructure `c_hat` to the structural form, e.g.
`c_hat = ρ·c_hat(-1) + (1−ρ)·(c_y·yh_ratio_hat − c_r·(i_gap − pi_au_gap))` (permanent-income ratio + real rate),
unit-ish income elasticity (theory), real-rate user cost (`a_c_i = −a_c_pi`, as housing). Drop the reduced-form
`u_gap`/`tau_PAYG` from the *target* (keep tax/HtM channels in the host where they belong).
**Procedure:** D1/housing recipe — edit `aux/aux_consumption.mod` `var_c` (line ~169) + its `a_c_*` values; regen
`h_pac_c` (tag `pac_c`); paste; set live `a_c_*` to match; BK-gate. **Speed:** keep the identified `b0_c=0.231`
(do NOT re-estimate to a slow LR speed — the lesson). **AU caveat:** the structural consumption coefs may be
wrong-signed → theory-calibrate; since the block already fits well, expect a **small** IRF change (fidelity, like
housing). **Risk:** medium (h_pac_c regen + consumption is ~55% of GDP, so watch the demand multiplier in the BK/IRF
gate). **Decision point:** is the marginal fidelity gain worth the regen risk on the largest block? If the AU
structural form is badly wrong-signed, consider leaving consumption as-is (it's the best-identified block) and
documenting that its reduced-form target already encodes the PIH via `pv_yh`.

### 2.4 Employment → trend-labour FOC target (PAC; h_pac_n regen)
**Status:** `n_hat` (`au_pac.mod:1671`) reduced-form AR(1) on `yhat_nm, i_gap, pi_au_gap, u_gap, dln_pop_bar`.
Strong speed `b0_n=0.480` (t=12.8). Labour-FOC level **DW=0.32** (no cointegration) → must impose, not estimate.
**dl target (FR-BDF `DE_OLNN`, trend-labour FOC):** desired employment from the production function FOC
(MPL = w/p) — employment tracks output with the labour share / productivity trend. The MPL=w/p relation is already
double-pinned via the wage Phillips, so the target is mostly an **imposed** unit-ish output elasticity +
demographic trend (`dln_pop_bar`). Restructure `n_hat` to `ρ·n_hat(-1) + (1−ρ)·(n_y·yhat_nm + n_pop·pop_trend)`
with theory-signed coefs.
**Procedure:** edit `aux/aux_employment_nm.mod` `var_n` + `a_n_*`; regen `h_pac_n` (tag `pac_n`); paste; set live;
keep the strong `b0_n=0.480`; BK-gate. **AU caveat:** impose (DW=0.32). **Risk:** medium (h regen; AR depth 4).
**Expected:** small IRF change (fidelity).

---

## 3. TIER 2 — the genuine housing departure (deferred; ~1–2 sessions, native machinery)

### 3.1 Housing TRENDING desired-dwelling-stock target (`trend_component_model` + `growth=`)
This is the **real** housing `dl` the project deliberately deferred (PAC_GAP_VS_GROWTH §5), beyond the D1-style
stationary target already shipped. Housing investment forward-anticipates a **changing desired dwelling stock**
(population/migration-driven) — which a stationary gap target mutes.
**Why it's hard:** the PAC belief companion must be **stationary** (PV operator needs `max|eig(Φ)|<1`), so a
trending target can't be a stationary belief state. It requires Dynare's native `trend_component_model` +
`pac_model(..., growth=...)` (kind='dd'; NB Dynare auto-infers **'dd'** not 'dl' — literal 'dl' needs explicit
`kind=dl`), which activates the `lrcp` growth-neutrality term (`hVectors.m:54-72`) and interacts with the gated
`lambda_hyst` hysteresis.
**Plan (synthetic-first, per the mandate):**
1. **Synthetic pilot:** a throwaway `.mod` with `trend_component_model` + `pac_model(growth=)` on a trending
   target; verify the `lrcp` growth-neutrality term generates and the h-vector is sane (the 7.0 `hVectors.m` Brayton
   fix is in, so the tooling is safe — the AU data is the constraint). Confirm BK-trivial backward solve.
2. **Build the target:** desired dwelling stock `K* ~ population/permanent-income + user cost`; housing investment
   = δK* + ΔK* (the trending level target), reusing `ln_K_dw` (:1970) and `pv_yh`.
3. **Live wire + regen + resolve `lambda_hyst`** (un-gating the housing trend caused the documented Q200 hysteresis
   bug — the `growth=` term is the principled fix that lets the trend live without a permanent-level shift).
4. BK-gate; verify housing now forward-responds to a trend-growth shift (the capability the gap form lacks).
**Risk:** high (first live use of native trend machinery + the hysteresis interaction). **This is the one block
where the IRF/economics genuinely change** (forward dwelling-stock anticipation), so it's the highest-value
remaining `dl` item — but also the most involved. Do it on a dedicated branch, synthetic-first.

---

## 4. TIER 3 — consolidation (after the behavioral blocks)

### 4.1 Phase-5 steady state — balanced-growth levels SS
**Status:** `au_pac.mod` has an analytic zero-gap `steady_state_model` (gaps=0, trends=0, nominal anchors at
constants). The `dl` deterministic trends discovered this session — **import-penetration** (δ≈1.04%/q),
**export-capacity** (δ≈0.61%/q), and the housing trend — are currently estimation devices kept OUT of the
deviation-form cyclical model (IRF-neutral). A faithful `dl`/levels model carries them in a balanced-growth SS.
**Task:** replace the zero-gap SS with a levels balanced-growth SS where trend levels grow at the calibrated drivers
(TFP, population, inflation, the trade-penetration trends). **Note (from the Phase-0 eigenvalue work):** the I(1)
accumulators (NFA, capital, price levels) pin `max|eig|=1.0` in *any* levels model, so this rewrite does NOT by
itself change stability — it's a correctness/fidelity step for levels & forecasting, not IRFs. **Big, careful,
optional** — only needed if the project wants genuine levels output (vs the current cyclical IRFs). Decision-gated.

### 4.2 Paper / manifest re-pin
After the behavioral blocks land, refresh the IRFs + manifest: the monetary `yhat_au` trough moved
**−0.064% → −0.039%** (imports + housing); `dln_x` foreign-demand response −16% (exports unit elasticity); the
deflator/consumption/employment shifts. Run `dynare/regen_all_artifacts.m`, update
`dynare/paper_redraft_manifest.md` and `dynare/irf_numbers_for_paper.txt`, and propagate to the paper's headline
numbers. This is the existing `PAPER_REVISION_PLAN.md` consolidation — do it once, at the end.

---

## 5. Recommended order & "definition of done"

**Order (easiest → hardest, momentum-building):**
1. 2.1 deflators (verify; likely zero model change) — ½ session.
2. 2.2 investment reconciliation (reporting-only cleanup) — ½ session.
3. 2.4 employment (impose, regen `h_pac_n`) — ~1 session.
4. 2.3 consumption (regen `h_pac_c`; **decision-gated** — may leave as-is) — ~1 session.
5. 3.1 housing trending pilot (synthetic-first, native machinery) — 1–2 sessions, the real remaining win.
6. 4.1 SS (decision-gated) + 4.2 paper re-pin — consolidation.

**Each block:** own branch `dl-<phase>-<block>` → structural target (calibrate where AU fails) → h_pac regen if PAC
→ **keep the strong/identified speed** (don't write back a slow LR speed) → BK-gate (`edim=5`, `max|eig|≈1.087`,
SS=0) → IRF sanity (no `*100`!) → `--no-ff` merge to main → update the workplan execution log + the
`project_dl_migration_and_var_instability` memory.

**Definition of done for the whole migration:** every behavioral target is theory/structural (FR-BDF/ECB-MC form),
speeds estimated-or-calibrated with the right sign, all BK-verified on main, the paper re-pinned. The pure-VAR
regime stays the documented broken diagnostic (Phase-0 finding); the model is a **stable hybrid** with `dl`-style
structural targets — the achievable end-state, as the Phase-2 panel concluded.

**Honest expectation to set:** Tier-1 blocks (deflators/investment/consumption/employment) are mostly **fidelity**
gains with small IRF impact (like housing) — the targets become theory-consistent but AU data rarely changes the
magnitudes. The genuine economic change is **housing trending (3.1)** and, if pursued, the **levels SS (4.1)**.
Several blocks may end "verified already-`dl`" or "left as-is (best-identified)" — that's a legitimate outcome, not
a gap.
