# Working-Paper Revision Plan — targeted addition (per-equation reference + VAR-expectation IRFs + 3-regime monetary IRF)

**Created 2026-06-06.** **Target:** [`dynare/AUSPAC_WORKING_PAPER.md`](dynare/AUSPAC_WORKING_PAPER.md).
**Scope decisions (user, 2026-06-06):**
1. **Per-equation section: curated core (~25 equations)** get full treatment (rendered math + coefficients table + RHS-contribution decomposition). The rest get coefficients-only tables.
2. **Revision width: targeted addition** — *not* a full redraft. Add the new section, refresh the IRFs to the current model, add the 3-regime IRF. The rest of the paper's known staleness is left for the (deferred) full redraft.
3. **MCE regime: attempt and flag** — implement VAR + hybrid solidly first; attempt full MCE; if it breaks Blanchard-Kahn or comes out near-identical to hybrid, document that as the finding/exploration item rather than forcing it.

**Relationship to [`PAPER_REDRAFT_PLAN.md`](PAPER_REDRAFT_PLAN.md):** that doc is the *full two-generation redraft* (industry split + FR-BDF pricing), created 2026-06-03, never executed, and itself now predates dwellings + non-market employment + NEMIN. This plan is the **narrower, do-now** alternative chosen by the user; it deliberately does *not* supersede the full redraft, which remains the eventual end-state.

---

## 0. Current state and the expectations-regime decision (RESOLVED)

- **The model is three generations ahead of the paper.** The paper documents `220 endo / 61 shocks / 447 params` (FR-BDF pricing snapshot, 2026-06-03). Since then `main` added the **dwellings quasi-industry**, the **non-market employment leg** (`ln_N_nmk` + 3 leaves + carve-out), and the **NEMIN accelerator** — all merged, all BK-verified. Exact current dims are pinned in Phase 0 (do not hardcode).
- **Expectations-regime decision (user, 2026-06-06): the paper's STANDARD IRFs are VAR-based; the monetary shock is the one analysis shown under all three regimes (VAR / hybrid / MCE).** This mirrors the reference convention exactly: FR-BDF reports its general model properties/IRFs under VAR-based expectations (wp736 §5, *"Main model properties under VAR-based expectations… the baseline version of the model, where expectations are assumed to be VAR-based"*, p. 101) and shows the *monetary* shock under VAR / Hybrid / MCE (§6.2, p. 118); ECB-BASE's baseline IRFs are likewise VAR-based (WP 2315, p. 2), technically a hybrid in that only the WAPRO wage–price block is model-consistent. So AUSPAC's prior **hybrid** default (frozen-h VAR belief on PAC + 5 MCE present-value jumpers) is demoted from "headline" to "one of the three regimes in the monetary panel."
- **Consequence to expect (and document, not fight): the headline numbers change and likely WEAKEN.** Under a pure VAR-based baseline the forward jumpers that carry AU monetary transmission (UIP→exchange rate, permanent income, term structure) go quiet — FR-BDF itself notes the *"absence of any feedback from monetary policy"* under pure VAR-based (wp736 §5). So the VAR-based headline monetary response will be materially smaller than the current hybrid (`yhat_au` trough −0.064%); *all* standard shock IRFs (commodity/foreign/govt) shift too. This is the point of the three-regime panel — it restores the fuller transmission picture for the one shock where the regime matters most.
- **OPEN sub-decision — fidelity of "VAR-based" for the 5 PV objects.** Because these IRFs are now the *headline* baseline, the `(+1)→(-1)` jumper flip (a backward-AR(1) proxy) is arguably too crude. Two options: **(a)** build genuine VAR-based expectations for the long rate / exchange rate / permanent income / real-rate / unemployment objects (forecast them from the E-SAT VAR's projected short-rate path, the way the PAC blocks form target expectations — *more work, publication-faithful*); **(b)** use the backward-AR(1) flip and document it as the VAR-based stand-in (*quick; fine for the comparison panel, weaker for a headline baseline*). **Recommendation: (a) for the baseline, (b) acceptable for the panel.** Plus a clean-vs-ECB-BASE choice: **pure-VAR** (flip all 5; matches FR-BDF) vs **keep `pv_u_gap`→wage-PC MCE** (matches ECB-BASE's WAPRO). Recommend **pure-VAR**, footnoting the ECB-BASE WAPRO exception.

---

## Part A — The detailed per-equation reference section

**Placement.** A new section, **"§4.0 / Appendix — Equation-by-equation reference"** (recommend a dedicated section right before §4's block narrative, or a new Appendix referenced from §4). Each entry is self-contained so it can be generated independently.

**Per-equation format (the three blocks you asked for):**
1. **Rendered math.** The equation in MathJax/LaTeX (the paper already builds via `pandoc --mathjax`, so this works as-is). Transcribed verbatim from `au_pac.mod`, with each symbol mapped to its variable/parameter name.
2. **Coefficients table.** One row per RHS coefficient: value, t-stat, sample N, R²/DW where applicable, producing script (`data/pac_blocks/results_*.txt`), and a calibrated-vs-estimated flag. Reuse/extend [`data/make_paper_tables.m`](data/make_paper_tables.m) (already emits 9 `.tex`/`.txt` tables from the committed `results_*.txt`).
3. **RHS-contribution decomposition.** A stacked-contribution chart under the **monetary (`eps_i`, 100 bp) shock**: each RHS term's contribution `coeff_i × regressor_i(t)` plotted over the IRF horizon, the stack summing to the LHS path. (Levels equations: `cumsum`; growth equations: direct.) This is the novel build — see *Tooling* below.

**The ~25 curated equations (full treatment), grouped:**

| Group | Equations | `au_pac.mod` anchors |
|---|---|---|
| PAC hosts (5) | consumption `ln_c_level`, housing inv `ln_ih_level`, non-mining business inv `ln_ib_level_nm`, non-mining employment `ln_n_level_nm`, non-market VA price `pQ_level_nm` | ~1517 / 1550 / 1599 / 1605 / 1581 |
| PAC machinery (1) | the belief-VAR expectation term `pac_expectation_pac_c` (one worked example, with the h-vector explained) | ~1501 |
| Sector supply legs (6) | mining potential `dln_y_star_m` + VA `ln_Q_m` + employment `ln_N_m` (with NEMIN accelerator); non-market `ln_Q_nmk`/`ln_N_nmk`; dwellings `ln_Q_dw` | mining ~1757/1784/1804; nmk ~1849/1853; dw ~1822 |
| Trade ECMs (4) | exports `dln_x`, non-energy imports `dln_m_ne`, the resource-export split `dln_x_res`, mining-capex import nexus | ~2112/2115 etc. |
| Deflator ECMs (4) | the FR-BDF two-step price ECMs: import `pi_m_ne`, export `pi_x`, consumption `pi_c`, mining VA `pi_Q_m` | §4.9 block |
| Financial / policy (4) | 10y yield `i_10y` (`pv_i`), exchange rate `s_gap` (`pv_i_uip`), user cost `uc_k`, Taylor rule `i_au` | ~2087/2122/uc_k/policy |
| GDP/identity (1) | `yhat_au` weighted sector-gap identity (already has a decomposition template in `investigate.m`) | ~1610 |

The remaining ~60 behavioral/accounting equations get a **coefficients-only appendix table** (no math block, no chart).

**Tooling to build (new): `dynare/build_contribution_decomp.m` (~500–700 lines).**
- Input: the solved model (`oo_.irfs`, `M_.params`), a shock, and a per-equation spec (LHS var + list of `{coeff_name, regressor_var, lag}`).
- For each equation: `contrib_i(t) = param(coeff_i) × irf(regressor_i, shock)(t − lag)`; assemble the stack; compute the **residual = LHS − Σ contrib** and assert it is ≈ 0 (machine precision) — this is the correctness gate. (Template: the `yhat_au` demand decomposition in [`dynare/investigate.m`](dynare/investigate.m) lines ~36–51.)
- Output: per-equation stacked-area/bar PNG (`paper_artifacts/decomp_<eqname>.png`) + a `.txt` table of contributions at key horizons.
- The per-equation specs are a hand-curated list (the ~25 above), each mapping the `au_pac.mod` RHS to `{coeff, regressor, lag}` triples — this is the bulk of the careful work and must match the live equation exactly (verified by the residual≈0 gate).

**Effort:** ~15–20 pages of paper content; the decomposition tool + the 25 specs are the long pole. The math/coeff blocks are largely mechanical once the tool and the refreshed coeff tables exist.

---

## Part B — Standard IRFs under the VAR-based baseline (refreshed)

Per the §0 decision, **all standard shock IRFs in the paper are now generated under the VAR-based regime** (FR-BDF §5 convention), not the hybrid. The hybrid and MCE appear only in the Part C monetary panel.

**B1 — Regenerate and verify the belief VAR first (prerequisite).** Per project memory, `h_pac` may not be self-consistent after the seasonal-adjustment fix. Re-run the offline PAC pipeline on the `aux/aux_*.mod` companions (`pac.initialize` / `pac.update.expectation` / `pac.print`), paste the refreshed h-vectors back into `au_pac.mod`, and confirm self-consistency. The PAC blocks already run on these VAR beliefs in every regime; this guarantees they are *live*, not stale.

**B1b — Stand up the VAR-based baseline regime** (depends on the §0 fidelity sub-decision). Either (a) build genuine VAR-based expectations for the 5 PV objects (long rate, exchange rate, permanent income, real-rate, unemployment) off the E-SAT VAR's short-rate projection, or (b) use the backward-AR(1) `(+1)→(-1)` flip as the documented stand-in. BK-check (the VAR regime is fully backward, `n_exp→0`, BK-trivial).

**B2 — Regenerate all standard IRFs under the VAR-based baseline.** Run [`dynare/regen_all_artifacts.m`](dynare/regen_all_artifacts.m) **with `REGIME=VAR`** (the master driver: compiles once, writes `saved_irfs_*.mat` + `paper_irf_peaks.txt` + the 12-panel charts + turning-point checks). Shocks: `eps_i`, `eps_q_us`, `eps_pcom`, `eps_pQ_nm`, `eps_g`, `eps_tp` (+ permanent-FX, `eps_tfp_LR`). These VAR-based numbers supersede every number in §7 and the abstract — and will be **smaller than the current hybrid figures** (expect the monetary `yhat_au` trough well inside −0.064%; document the weakening as FR-BDF-consistent, see §0).

**B3 — Re-pin the manifest.** Update [`dynare/paper_redraft_manifest.md`](dynare/paper_redraft_manifest.md) §1–§2 with the current dims and the refreshed IRF peaks (now including the dwelling / non-market / NEMIN effects — e.g. the monetary `yhat_au` trough is now ≈ −0.064% after the non-market acyclical-employment dampening, vs the manifest's older −0.115%). Every number the paper cites must trace to this manifest.

**BK re-confirm.** `/Applications/MATLAB_R2026a.app/bin/matlab -batch "cd dynare; run('check_bk.m')"` — expect BK SATISFIED, `edim=5`, `max|eig|≈1.087`.

---

## Part C — The three-regime monetary IRF (VAR / hybrid / MCE)

This panel is the **direct analogue of FR-BDF §6.2** (wp736 p. 118), which shows the identical monetary shock under VAR-based, Hybrid, and MCE. AUSPAC's prior default (hybrid) is *one of the three lines here*; the VAR-based line is the paper's baseline (Part B). FR-BDF found the three differ materially (GDP peak ≈ 0.2% VAR / 0.3% Hybrid / 0.1% MCE — forward financials amplify, forward non-financial demand dampens); whether AUSPAC reproduces that ordering, or collapses it (esp. MCE≈hybrid, given AU's weak PAC demand blocks), *is the finding* — and a direct, citable contrast with FR-BDF either way.

**Implementation: a Dynare macro `@#define REGIME`** (idiomatic — the file already uses `@#ifdef InvertModel` at ~1474–1478). One driver sets it per run (`dynare au_pac.mod -DREGIME=...`). *Do not* maintain three hand-edited `.mod` copies (they would drift; the file is 3100 lines of frozen h-vectors). The `REGIME=VAR` build is shared with Part B (the standard-IRF baseline), so build it once.

**C1 — VAR-only regime (the robust differentiator; do first).** Guard the **5 jumper definitions** to flip the lead to a lag:
- `pv_u_gap` ~1999, `pv_yh` ~2027, `pv_r_lh_gap` ~2030, `pv_i` ~2084, `pv_i_uip` ~2119: `(+1) → (-1)`.
- The host equations (1517 / 2002 / 2037 / 2072 / 2087 / 2122) need **no edits** — they already consume `pv_*`. The steady-state block already pins these to fixed points, so **no SS edits**. Result: `maximum_lead=0`, `n_exp → 0`, BK-trivial. *(Note: this is a backward AR(1) reading of the PV, the pragmatic "VAR-expectations-everywhere" baseline; the `pv_*_aux` stubs are not reusable — wrong objects, unconsumed.)*

**C2 — Hybrid regime.** The current model, unchanged (`REGIME` default).

**C3 — MCE regime (attempt, then flag per your decision).** Add, per PAC block, a forward jumper `pe_X = (1−χ_X)·Δtarget_X + χ_X·pe_X(+1)` and swap `pac_expectation_pac_X → pe_X` in the host. Targets are the AR(1) `*_hat` beliefs (`c_hat`, `ih_hat`, `ib_hat`, `n_hat`, `piQ_hat`). This adds ~5 jumpers (`n_exp` 5→~10) and needs a χ per block + a BK re-verify on the thin `max|eig|≈1.087` margin. **Contingency (your instruction):** if it breaks BK or the headline IRF is near-identical to hybrid, *stop and document it* — do not force it.

**C4 — The comparison figure + differentiation check.** Extend [`dynare/gen_paper_irfs.m`](dynare/gen_paper_irfs.m) into a driver that runs all three regimes, extracts the `eps_i` (100 bp) IRF for the headline variables (`yhat_au`, `pi_au`, `i_au`, `s_gap`, `dln_c`, `i_10y`), and overlays them. **Quantify the differentiation:** report the max absolute gap between each regime pair over the horizon.
- **A-priori expectation (from the feasibility analysis):** VAR-vs-hybrid differs *materially* (the jumpers carry AU monetary transmission — UIP/exchange-rate dominant); **MCE-vs-hybrid may be near-identical** (it only upgrades the already-weak PAC leg while the dominant jumper channels are MCE in both).
- **If MCE ≈ hybrid (the likely case):** record it as the **exploration item** — *"the PAC-block expectation mode is second-order for AU monetary transmission because the present-value jumpers (UIP, permanent income, term structure) dominate; candidate follow-ups: a lag-2 belief VAR (D2), a stronger consumption-PAC channel, or revisiting why the AU PAC blocks are weak (flat Phillips)."* This is itself a defensible finding, consistent with the ECB-MC mechanics note.

---

## Part D — Assembly and build

1. Insert the new per-equation section (Part A), the refreshed §7 IRFs (Part B), and the 3-regime figure + narrative (Part C). Update the abstract's headline numbers to match the refreshed manifest.
2. Build: `pandoc AUSPAC_WORKING_PAPER.md -o …tex --standalone --mathjax --include-in-header=paper_header.tex` then `tectonic`.
3. Numeric-consistency pass: every cited IRF/coefficient/dim must trace to the refreshed `paper_redraft_manifest.md`; the decomposition charts must each pass residual≈0.

---

## Execution sequencing

This is **mostly careful sequential code work**, not a big fan-out (the model edits must stay BK-safe and the decomposition specs must match the live equations exactly):

| Phase | Work | Parallelizable? |
|---|---|---|
| **0** | Pin current dims; **regen + verify the `h_pac` belief VAR (B1)**; BK-confirm | no (load-bearing, sequential) |
| **1** | Build `build_contribution_decomp.m`; write the ~25 per-equation specs; verify residual≈0 each | specs can fan out once the tool exists |
| **2** | Refresh all IRFs + manifest (B2/B3); generate the 25 decomposition charts + coeff tables | scripted |
| **3** | Implement the `@#define REGIME` macro; **VAR regime first (BK-check)**, then **MCE attempt (BK-check, flag)**; build the 3-regime figure + differentiation numbers (C) | no (BK-gated) |
| **4** | Write the per-equation section prose + refreshed §7 + the 3-regime narrative | **fan out** — one agent per equation group, against the generated charts/tables |
| **5** | Assemble, build (pandoc+tectonic), numeric-consistency verify | no |

Phases 1 and 3 are the long poles. Phase 4 (the prose) is the natural place to use a parallel-agent workflow once Phases 1–3 have produced the authoritative charts/tables/numbers.

---

## Risks and mitigations

| Risk | Mitigation |
|---|---|
| **MCE breaks BK** (thin `max|eig|≈1.087` margin; `n_exp` 5→~10) | VAR + hybrid shipped first (robust); MCE is attempt-and-flag per your decision; BK-check before keeping |
| **MCE ≈ hybrid** (the a-priori likely outcome) | Pre-planned as the exploration finding, not a failure; the differentiation numbers make it explicit |
| **Belief VAR stale (SA fix)** → IRFs not genuinely "VAR-expectation" | B1 regenerates + verifies self-consistency *before* any IRF is quoted |
| **Decomposition tool mis-attributes contributions** | Hard residual≈0 gate per equation (LHS − Σ contrib ≈ machine zero) |
| **Per-equation specs drift from live equations** | Specs transcribed from `au_pac.mod` and validated by the residual gate; line anchors re-checked at build time |
| **Targeted addition leaves visible staleness elsewhere** | Accepted per decision #2; the full redraft (`PAPER_REDRAFT_PLAN.md`) remains the eventual end-state |
| **"VAR expectations" interpreted wrongly** | Flagged in §0 — confirm whether the paper's *baseline* IRFs should stay hybrid or switch to pure-VAR |

---

## Authoritative number sources (no section invents numbers)
- **Dims/params:** compiled `au_pac.mod` (Phase 0).
- **IRFs:** `regen_all_artifacts.m` → `paper_irf_peaks.txt` / `saved_irfs_*.mat`; the 3-regime driver.
- **Coefficients:** `data/pac_blocks/results_*.txt` via `make_paper_tables.m`.
- **Decomposition:** `build_contribution_decomp.m` outputs (residual-verified).
- **BK:** `check_bk.m` (Dynare 7.0 / MATLAB R2026a).

## Resolved decisions / remaining sub-decision
- **RESOLVED (2026-06-06):** the paper's standard IRFs are **VAR-based** (FR-BDF §5 / ECB-BASE convention); the monetary shock is shown under all three regimes (FR-BDF §6.2). Accept and document the resulting weaker headline transmission.
- **REMAINING sub-decision (can settle at Phase B1b):** fidelity of the VAR-based baseline for the 5 PV objects — genuine VAR-based expectations *(faithful, more work)* vs the backward-AR(1) flip *(quick stand-in)*; and pure-VAR *(matches FR-BDF, recommended)* vs keep `pv_u_gap`→wage-PC MCE *(matches ECB-BASE's WAPRO)*.

## Reference precedent (for the paper's expectations-regime framing)
- **FR-BDF (wp736):** standard properties/IRFs VAR-based (§5 header, p. 101; "we rely on VAR-based expectations… as in a forecasting context", p. 5); monetary shock under VAR / Hybrid / MCE (§6.2, p. 118; GDP peak ≈ 0.2 / 0.3 / 0.1%). Model estimated under VAR-based; switching to MCE "changes only the expectations, not the coefficients" (p. 29) — same property holds for AUSPAC (regime is a simulation closure, not a re-estimation).
- **ECB-BASE (WP 2315):** baseline IRFs VAR-based (p. 2); technically hybrid — only the WAPRO wage–price block is model-consistent in baseline (p. 11); no VAR-vs-MCE IRF comparison shown (full MCE was "under construction"). AUSPAC's hybrid ≈ FR-BDF's "Hyb.E" (forward-looking financial PV objects) and additionally makes permanent income + wage-PC forward-looking.
