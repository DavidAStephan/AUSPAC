# Working-Paper Redraft Plan — parallel-agent workflow

**Status:** plan only (not yet executed). **Target:** [`dynare/AUSPAC_WORKING_PAPER.md`](dynare/AUSPAC_WORKING_PAPER.md)
(2859 lines, 9 sections + Appendices A–G, ~40 tables). **Created 2026-06-03.**

## Context — why

The paper documents the **single-sector Phase-L2 model (180 endo / 53 shocks / 351 params)**. `main` has since
moved two major generations ahead and the paper reflects **neither**:

1. **Industry split (mining vs non-mining)** — Phases 0–3 + P3.6, merged. Two-sector supply (mining capacity
   ratchet + utilisation gap, per-sector CES, I-O VA bridge, additive narrowing), `yhat_au` redefined as a
   weighted sector-gap identity, GDP-vs-GDI, ~226 endo. Documented in `INDUSTRY_SPLIT_AUDIT_2026-06-02.md` +
   next_session.md §0.P3.7/§0 (P3.6).
2. **FR-BDF pricing port (P-A…P-F + b_ECM_pc)** — merged 2026-06-03. All 8 deflators recast as FR-BDF two-step
   ECMs with **permanent exchange-rate pass-through** (FX-bearing price levels off the gap manifold). The
   paper's entire §4.9 "Demand deflators (AU reduced-form simplification)" is now obsolete. Documented in
   next_session.md §0.FRBDF.

So the redraft is not a touch-up: dimensions, ~half the §4 specification, the entire deflator section, the
cross-block findings, every IRF number in §7, the abstract/intro/conclusion, and Appendices A–E (variable /
shock / parameter lists, neutrality proofs) are all stale. **The paper also carries a thick chronological
patch log** (Round 1–8, §6.6–§6.14, multiple "superseded" subsections) that should be **consolidated into a
clean current-state narrative** as part of the redraft (see Editorial decision E1).

## Why a parallel-agent workflow

The paper decomposes into ~18 largely-independent units (sections + appendices), each of which must be
re-reconciled against the **same** authoritative sources (the compiled `au_pac.mod`, the committed estimation
results, the IRF artifacts, and the two status docs). That is a textbook fan-out: build a shared "change
manifest" once, then rewrite every unit in parallel against it, then verify numerically and assemble. Doing it
sequentially would be slow and error-prone (numbers drift between sections); doing it in one agent's context
won't fit (2859 lines + the model + results). **Scale: ~30–45 agent calls; opt-in required (run via the
`Workflow` tool).**

## The workflow (4 phases)

### Phase 0 — Change manifest (scout, sequential; ~3–5 agents + script runs)
Produce the single shared artifact every section-agent consumes. **This is the load-bearing phase** — get the
numbers right once, centrally, so no section invents them.
- **Authoritative dimensions & parameters:** compile `au_pac.mod`, extract exact endo/shock/param counts and
  the full parameter table (reuse `data/make_paper_tables.m` / `extract_irf_numbers.m`).
- **Authoritative IRF numbers:** run `regen_all_artifacts.m` → `paper_irf_peaks.txt` (monetary, foreign,
  commodity, cost-push, govt, term-premium) + the **new permanent-FX IRF** (eps_e_perm / eps_pcm_f) and the
  commodity IRF. These supersede every number in §7 and the abstract.
- **Estimation manifest:** harvest the committed `data/pac_blocks/results_*.txt` (incl. the 4 new ECM
  estimations: import, export, VA-RER, consumption-deflator) into one coefficient table with t-stats/samples.
- **Structural delta map:** a per-section list of "what changed vs the current paper text" — new blocks
  (two-sector supply, FR-BDF deflators, FX levels), changed equations, retired equations, renamed/added
  variables. Sourced from `INDUSTRY_SPLIT_AUDIT_2026-06-02.md` + next_session.md §0.FRBDF/§0.P3.7 + the commit
  log (`git log --oneline` for the relevant ranges).
Output: `dynare/paper_redraft_manifest.md` (numbers + delta map), committed before Phase 1.

### Phase 1 — Section rewrite (parallel fan-out; one agent per unit)
Each agent: read its current paper section → read the manifest + the cited model code/results → rewrite the
section to match `main`. `pipeline()` each unit through (rewrite → self-verify). Unit map:

| Unit | Agent task | Weight |
|---|---|---|
| §1 Introduction / Abstract | Rewrite for two-sector + FR-BDF pricing; new dims & headline numbers | heavy (do near assembly for consistency) |
| §2 Bird's-Eye View | Update structure diagram, transmission channels (add FX→price), expectation regimes | med |
| §3 Expectation/PAC/L2 method | Mostly stable; update belief-VAR states (yhat_nm + q_m_gap), note FR-BDF pricing left beliefs untouched | light |
| §4.2 Supply | **NEW two-sector**: mining capacity ratchet + utilisation, per-sector CES, kappa_qk_m, additive narrowing | **heaviest** |
| §4.3 VA price | Add P-F RER closure (theta_rer); pQ_level composite (nm + mining) | med |
| §4.4 Wages/employment | Refresh; sector employment composite | light |
| §4.5 Consumption | P-A ECM activation (b_ECM_pc=0.089); ToT-income channel lambda_toti=0 | med |
| §4.6 Business inv | Mining vs non-mining inv split; ex-mining series; wp1044 retained | med |
| §4.7 Housing inv | Refresh; FX inheritance via p_M_level | light |
| §4.8 External trade | Resource/non-resource export split; mining-capex import nexus | med |
| **§4.9 Deflators** | **REWRITE as FR-BDF two-step ECM system**: import/energy/export/consumption ECMs, FX-bearing levels, permanent pass-through, govt mechanical | **heaviest** |
| §4.10 Financial | Refresh (NFC accelerator on leverage gap) | light |
| §4.11 Govt/GDP + Rounds 4–8 | GDP identity with sector VA; commodity-currency s_gap term | med |
| §4.12–4.13 Choices/deviations | Add FX-level-off-gap-manifold design; permanent-pass-through⟂neutrality | med |
| §5 Cross-block findings | Add ERPT finding (fast border / low consumer); commodity transmission | med |
| §6 Estimation | Add the 4 new ECM estimations; **consolidate the §6.6–§6.14 patch log (E1)** | heavy |
| §7 Model Properties | **Refresh ALL IRF numbers** from the manifest; add permanent-FX IRFs; RBA-suite comparison | heavy |
| §8 Conclusion | Update headline story (low pass-through fixed) | light |
| §9 Australia-Specific | Add ERPT + commodity-currency; keep VRM/foreign-bloc | light |
| Appendices A–E | Regenerate variable/shock/param lists & neutrality proofs (add FX levels, sector vars) from the compiled model | med (mechanical) |
| Appendices F–G | Identification + BI-rejection — mostly stable; light refresh | light |

### Phase 2 — Verify (parallel; adversarial)
- **Numeric-consistency agents:** every IRF / dimension / coefficient cited in the rewritten body must match
  `paper_redraft_manifest.md` and the committed model/results. Flag any number not traceable to a source.
- **Cross-reference agent:** section/table/equation numbers, notation, internal `§`/`Table` refs resolve.
- **Narrative-consistency agent:** abstract ↔ intro ↔ §7 ↔ conclusion tell the same story with the same
  headline numbers.
Findings → a fix pass (re-run the affected Phase-1 units).

### Phase 3 — Assembly & build (sequential)
Stitch units in order, renumber tables/sections, write §1 abstract/intro last (now that all numbers are
fixed), then build: `pandoc AUSPAC_WORKING_PAPER.md -o ...tex --standalone --mathjax
--include-in-header=paper_header.tex` then `tectonic AUSPAC_WORKING_PAPER.tex` (per next_session.md). Final
human-readable diff + one full read-through agent.

## Authoritative number sources (no section may invent numbers)
- Dimensions/params: compiled `au_pac.mod` + `data/make_paper_tables.m`.
- IRFs: `dynare/regen_all_artifacts.m` → `paper_irf_peaks.txt`; `validate_wave1.m` (Q200 neutrality);
  `verify_p37.m` (commodity/monetary verdicts); the permanent-FX IRF check.
- Estimates: `data/pac_blocks/results_*.txt` (incl. import/export/VA-RER/consumption ECMs).
- Narrative deltas: next_session.md §0.FRBDF + §0.P3.7, `INDUSTRY_SPLIT_AUDIT_2026-06-02.md`, the commit log.

## Editorial decisions (resolve before Phase 1)
- **E1 — patch-log consolidation.** The paper accretes a chronological patch history (Round 1–8, §6.6–§6.14,
  several "superseded" subsections). **Recommendation:** restructure into a clean current-state description
  with a short "Methodology evolution" appendix that preserves the audit trail, rather than appending yet more
  dated subsections. (Needs user sign-off — it changes the paper's character.)
- **E2 — scope of the rewrite.** Full two-generation update (industry split + FR-BDF pricing) in one redraft,
  vs. a staged redraft (industry split first, pricing second). Recommendation: one redraft — they're entangled
  in the deflator/IRF numbers.
- **E3 — model dims.** Paper says 180/53; manifest will pin the true current counts (~226 endo + FR-BDF
  additions, ~61 shocks) — confirm in Phase 0, do not hardcode here.

## Risks
| Risk | Mitigation |
|---|---|
| Numbers drift between sections | Phase 0 manifest is the single source; Phase 2 numeric-consistency agents reject untraceable numbers |
| Stale cross-references after restructure | Phase 2 cross-reference agent; renumber in Phase 3 assembly |
| Two-sector / FR-BDF-pricing sections under-specified | The two heaviest units (§4.2, §4.9) get dedicated heavy agents with the full code + audit docs |
| Token cost of a ~40-agent run | Opt-in; can stage (run §4 + §7 first, the highest-value updates) |
| The paper build (pandoc+tectonic) breaks on new math | Phase 3 builds incrementally; `paper_header.tex` already set up |

## How to execute
Run via the `Workflow` tool (explicit opt-in — this is the "massive parallel agent process"). Suggested
staging: **Phase 0 first as its own workflow** (cheap, produces the manifest you can eyeball), then approve the
Phase 1–3 fan-out. Or start with just the two highest-value heavy units (§4.9 FR-BDF deflators, §7 IRFs +
abstract) to derisk the pipeline before the full sweep.
