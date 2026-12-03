<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a | repo-head: 947d917 | flags:  | written: 2026-12-03 -->
# The RDP review, text side: report (2026-12-03, register §1.-1237)

## Mandate

The principal, 2026-12-03, ran the workflow in `DESIGN.md` with model sync on, all units at once. That workflow answers the paper-side
comments of the 2026-12-02 review, the ones that the model batch committed as 947d9170b did not take up.

## The runs

| run | agents | what it did |
|---|---|---|
| `wf_21652d9f-8b1` (`workflow.js`, `{model_sync: true, copyedit: true}`) | 46 | Fourteen units, each edited, independently verified and fixed. The verifier asked for fixes in every unit: 55 findings, 54 applied. One agent routed the generated-appendix comments. A consistency pass applied 106 cross-file requests and standardisations, then was verified and had 8 fixes. |
| `wf_8e3daf42-1c7` (number adjudication) | 8 | `tools/number_guard.py` listed 579 numbers the pass added that no removed line carried. 196 were trivial (integers up to 12, years). The other 383 were each sourced or corrected: 258 verdicts SOURCED, 3 CORRECTED, none reverted. Evidence: `evidence/number_adjudication.json`. |

The three corrections:
- **S10:** the extremum window of the responses table is quarters 1 to 160 in every regime, after D17.
- **S05:** the 10-year and equity rates are calibrated levels, not launch levels.
- **S02:** the in-band count now matches the redrawn bands.

## Dispositions (`RESPONSE_TO_REVIEW.md`, all 358 comments)

| disposition | comments |
|---|---|
| EDITED | 248 |
| NARROWED | 40 |
| DISCLOSED | 35 |
| ROUTED | 27 |
| DECLINED | 6 |
| DEFERRED | 2 |

- **Declined** (the source showed the text was right): 41 (fixed by the model batch), 182, 223, 244, 259, 299.
- **Model sync:** the 15 model-sync comments describe the forms the model batch landed. The response numbers near them are still on
  547db798bba7, and %% comments say so.
- **Not applied:** ten proposed corrections to the synopses behind the generated Appendix B (the model description's synopsis file used
  by `make_dd_appendices.py`: comments 51, 82, 125, 129, 147, 152, 184, 194, 290, 297). They are listed at the end of
  `RESPONSE_TO_REVIEW.md`.

## Applied after the runs (the principal: "apply the 10 synopsis corrections too")

- **The ten synopsis corrections:** comments 51, 82, 125, 129, 147, 152, 184, 194, 290 and 297, applied to
  `research/model_build/programmes/deployment_blockers_workflow_2026-10-07/MODEL_DESCRIPTION_body.md` (mining, employment, wages,
  prices, exports, fiscal, financial and generated synopses) and to the residual sentence of `tools/make_dd_appendices.py`. Each was
  checked against the compiled model first: `au_w_rw_gap` and `au_ecm_pac_w` are 0, `au_pq_ulc_sr` is 0, `au_n_rw` is 0,
  `AU_PI_W_M` and `AU_GOV_DEBT_RES` are read by no equation, `AU_XNR_TR` is an exogenous share trend, and `AU_YER`, `AU_ABS`,
  `AU_Y_GAP` and `AU_COE` carry `res_` terms. The consumption synopsis's "excluding rent" is also corrected (comment 38).
- **Three routed main-text sentences:** F_solution (the exchange-rate present value is `AU_PV_FRB`), the S02 dimensions table (what the
  generated block holds) and S03 (the mining loading reads a narrower expression than its target).
- **Regeneration:** `documentation/AUSPAC_MODEL_DESCRIPTION.md` and `appendix/gen/ddB_equations.tex` regenerated; Checks DD-DESC and
  DD-APP PASS.
- **Bibliography:** the pass had added seven citation keys with no `refs.bib` entry. The first post-check missed them, because tectonic's
  console output does not carry natbib's warnings. `post_checks.sh` now reads LaTeX's own log. Each entry was checked online:
  ballantyne2019martin (RBA RDP 2019-07), hebden2020makeup (FEDS 2020-069), imf2017australia (IMF CR 17/43), rees2016multisector
  (Economic Record 92(298)), ringo_inframarginal (FEDS 2024-069), svensson1999freelunch (JMCB 31(3); the S02 citation restored) and
  gali2020uip (JMCB 52(S2)).
- **Two existing defects (comments 314 and 353):**
  - `mckibbin2015dsge` named the wrong authors and title for RBA RDP 2015-07, which is Rees, Smith and Hall. The entry is corrected
    under the same key, which the frozen reference appendix uses. S01 now cites rees2016multisector.
  - The uncited-entries header no longer lists gali2011unemployment, which S01 cites.
- **Undefined references:** none in the full paper. One in the abridged paper, `tab:belief_var_A` in the frozen reference appendix,
  predates this pass.

Still routed and not done: data-table locators and notes in `tables/tab_data_series.tex` (comments 149, 193, 298, 341, which belong to
its generator); the generated `tab_pac_blocks`, `tab_hvectors` and R89 estimates tables (36, 44, 69); the B257 note (16); the
`D_dd_parameters` class list (10); and the five-launch trace in S07 (237).

## Checks (after both runs; `tools/post_checks.sh`, `evidence/`)

- **Builds:** both papers build with no undefined reference or citation. The full paper is 438 pages (407 before). The abridged paper is
  211 pages (180 before) and about 124,000 words in markdown (98,842 before).
- **Paper checks:** Check I PASS (22 claims), Check P PASS, Check F PASS. Check G finds that the added prose agrees with the live model.
  The guard sweep is 44 PASS / 1 allowed.
- **Labels:** none lost. Three equations in S08 changed one symbol (`\pi^{dev}` to `\pi^{tar}`), with their labels kept.
- **Audit-trail voice:** a grep of the added lines for row names, battery tags and register numbers finds none.
- `documentation/rdp/main_slim.md` re-generated by pandoc, with the title and abstract re-added.

## Limits

- **Length:** the paper grew by about a quarter (19 files, +2,906 / -1,246 lines). Most of the growth is NARROW and DISCLOSE answers and
  definitions the referee asked for. Some hunks are re-wrapped lines, against the design's instruction. The abridged version is no longer
  near 100,000 words.
- **Response numbers:** the main text's numbers are on 547db798bba7. The generated tables and the model-sync sentences are on
  b7e77fdc54fb. Bringing all numbers to one record is the phase close, after the full battery (RULINGS_MEMO §5.1).
- **Coverage of the guards:** each of the 383 numbers was judged by one agent. The workflow's verifiers read the edits once. Nobody has
  read the whole diff end to end.
