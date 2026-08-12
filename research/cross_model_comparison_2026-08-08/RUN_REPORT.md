<!-- regenerate the stamp after the final battery: python3 dynare/aux/model_facts.py --stamp | written: 2026-08-09 -->

# Cross-model implementation run — FINAL REPORT

Autonomous run through `IMPLEMENTATION_WORKFLOW.md` phases P0–P7, implementing the
`SYNTHESIS.md` shortlist. Started 2026-08-08, completed 2026-08-09.
**The tree is dirty. Nothing was committed — the human commits.**

## Headline

Everything the synthesis ranked as structural landed and passes the full standing gate
battery in all three expectation regimes — **except** where a single pre-existing
constraint stopped it: the FULL-MCE nominal-plausibility bound. That bound is now the
binding constraint on the whole channel-enrichment program and is the one thing that
genuinely needs a ruling.

## Phase outcomes

| Phase | Outcome |
|---|---|
| **P0** diagnostics | 6 parallel read-only agents. `rho_lh` ESTIMATE-STANDS (artefact found; RBA F5 SVR, t=20.65; a stale provenance question closed). CES-FOC intercept audit: intercepts degenerate by construction, but the **slope** audit is 5 PASS / 3 FAIL — three genuine cross-restriction wedges found. Saving-ratio weights validated (corr 0.87) with two seams flagged. AU fiscal SS vector derived from in-repo ABS (F3's "not in repo" premise was stale). World-demand series **built** 1991Q1–2026Q1. Adding-up derivation delivered (and later partly overturned — see P1). |
| **P1** household income | The synthesis headline. Wage-bill leg into consumption; `tau_G` transfer-rule bite reaching household income for the first time; recomposition-form `c_hat` tilts; reporting disposable-income bridge. Full battery PASS. |
| **P2** fiscal arithmetic | Debt identity with nominal-growth erosion replacing an invisible off-model pull-back; FR-BDF eq.125 **flow-form** transfer rule; service on the actual stock; instrument revenue legs; AU steady-state vector replacing France's. Full battery PASS. |
| **P3** world demand | Series landed in `data/` with builder + provenance header; `eps_wdr` stderr 0.005 → 0.0268 (the old guess under-scaled world-demand shocks **5×**). BGP tie preserved. |
| **P4** stock-flow wealth | **Implemented, gate-rejected, reverted byte-clean.** Design preserved in `P4_SPEC.md`. |
| **P5** estimation | 7 agents. **One adopt** (`alpha_c_wb` 0.10 → 0.18, estimated). Owed §1.-21 rider **discharged**. Three incumbents confirmed by direct estimation for the first time. Six candidates tested negative and recorded. `P5_ADJUDICATION.md`. |
| **P6** Tier-3 | 3 adopted (`alpha_CIT` structural, `cg_k` smoother, `pcm_f` drift), 1 data-blocked with a pull recipe, 2 parked with reasons. `P6_LEDGER.md`. |
| **P7** paper | All 7 Tier-4 items + the §3 "ahead of the family" claims; P1/P2 ground-truth repair; Appendix B formulas updated for every changed equation; dims resynced; Check F paper↔pin sync. |

## What the gates taught us (the part worth reading)

Four times a change failed a gate, and each failure was diagnosed to a cause rather than
tuned away:

1. **`a_c_y = 1` is load-bearing for trend absorption.** The P0 adding-up derivation was
   mathematically correct and *architecturally wrong*: ECB-BASE's Ση=1 legs are
   PV/permanent objects, AUSPAC's are stationary AR gaps, so residualising the aggregate
   propensity leaves a permanent demand shortfall under permanent shocks. Caught by the
   non-monetary reversion gate. Fixed by moving to recomposition form, which achieves the
   homogeneity discipline on the transient budget without touching trend absorption.
2. **The compiled `tau_G` rule was an unfaithful FR-BDF transplant.** It fed back on the
   debt *stock* with the gain outside the smoothing (LR gain 0.5); wp736 eq. 125 is a
   *flow* rule. Harmless while the block was report-only, explosive the moment P1 made it
   live. Re-derived to the published form.
3. **Australia's transfer share is the loop gain.** France runs the same rule at
   `tau_G_ss = 0.16`; at Australia's 0.065 the same unit elasticity doubles the loop gain
   and the model explodes. Bisected to that single parameter, then reframed: the loading
   is the *transfer share of the consolidation mix*, not a damping fudge.
4. **Commodity windfalls must not recycle.** A permanent resource surplus drove a
   permanent transfer stream through the new channel, violating the closed non-recycling
   ruling. Fixed with exact linear-superposition twins (`w_G_res`/`tau_G_res`) rather than
   an approximate netting — the first attempt over-netted and was rejected too.

## ⚠⚠ The one blocking ruling

**The FULL-MCE nominal-plausibility bound (CPI 0.15 %/q) is exhausted.** At the
theta-closure baseline the model already sat at −0.148 — 99% of the bound. Every
channel-enrichment change since then pushes past it:

- `alpha_tr_tauG` (fiscal transfer channel): breaches at 0.40 and at 0.30; a principled
  Ricardian-netting device (`tr_H_fisc`, family-aligned) was built and did not close the
  gap. **Parked at a 0.05 placeholder** — the channel exists but is not doing work.
- **P4 stock-flow wealth: breaches at every persistence tested** (0.05, 0.10, 0.20 + a
  halved dwelling leg). Fully reverted.

The amplifier is generic — `kappa_w·pv_u_gap` turns any deeper real path into a deeper
nominal one under model-consistent expectations — so this is a **design tension, not a
calibration**: the bound's level, the channel depth, and how MCE prices slack cannot all
three stand as they are. One ruling unlocks both items. Restore `alpha_tr_tauG = 0.40`
and re-apply `P4_SPEC.md` if it goes the channels' way.

## Also owed (from `P5_ADJUDICATION.md`)

- ⚠⚠ **`l2_data_layer_v2.mat` `u_hat` is two quarters out of step** with `supply_data`,
  and every `data/pac_blocks` wage estimator mixes the two. Any level-slack estimate
  produced since 2026-07-28 is suspect at first-difference frequency. Highest-priority
  data item.
- ⚠ **`lambda_i` = 0.9576 exceeds every estimate** (0.68–0.88) — real, but entangled with
  the belief/PV layer; needs a scoped item with full regen, not a writeback.
- ⚠ **`omega_lh` rests on a wrong rate vintage**; neither leg is identified on corrected
  data. Recommend imposing ω = 1 on institutional grounds and disclosing.
- **WACC weights** still France's — the NFC liability split is not in the repo; exact pull
  recipe in `P6_LEDGER.md`.

## Verification status

Full standing battery PASS at each phase: `check_bk_var` (REGIME=0), `check_bk` (HYBRID),
`DYN_FLAGS=-DREGIME=1 check_bk` (full-MCE), `check_gn_residuals`, C21 fragility register,
`repin_irf` + `derive_nominal_pins` + `derive_supply_pins`, `irf_uncertainty_bands`,
`check_appendix_tables`, `check_appendix_b`, `check_paper_dims`, `check_structural_claims`,
`check_paper_pins`.

`EIG_PIN.R2` was re-pinned three times following the documented procedure, each with a
dated attribution comment: 1.091724 → 1.092277 (P1) → 1.091788 (P2) → 1.091634 (P5/P6).
`bk_ok` (`n_exp == nsfwrd`) held throughout — determinacy never in question.

**Paper builds**: `build.sh` runs clean, `main.pdf` regenerated (tectonic — not pdflatex).
Fixed a build break introduced by this run: raw underscores in glossary description columns
abort the LaTeX build and no checker catches it. Two new debts recorded in register §1.-22:
the published eigenvalue tables disagree with each other and with the gate reports (Check F
does not judge them), and a `dynare/au_pac/` regime-hygiene trap.

**Owed to the human after the first commit:** `bash dynare/aux/check_tier3_sync.sh` — it
requires a clean tree, so it could not run in this session. It is the one battery leg with
no evidence from this run. The `h_pac` regeneration chain *was* run twice manually during
P1 (`regen_hpac` → `patch_hpac --write`), so the expectation is a pass, but it is unverified.
