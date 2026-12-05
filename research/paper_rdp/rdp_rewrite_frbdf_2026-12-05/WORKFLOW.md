<!-- model-sha1: f6c35d675e6fd0d808635965351f474a02b0323e | repo-head: f5ca2c6 | flags:  | written: 2026-12-05 -->
# RDP rewrite in the FR-BDF order: draft workflow

**Status:** RULED and RUNNING as programme RW: ruling R507 (register §1.-1244, 2026-12-05) took all six recommendations of section 8. It changes no model file. ⛔ No model landings during Stages 4 and 5.
**Model it would be written against:** the light record OBOEL1, joint `f6c35d675e6f` (register §1.-1241).
**The request (the principal, 2026-12-05):** "I want the flow/structure to follow FR-BDF paper (original one). We can keep the appendix
details but I like FRB way of outlining the VAR. Then the production function (which is super important for us with multi industry),
then the main PAC equations. Then the other equations, then IRFs, then appendices."
**Reference:** Lemoine et al. (2019), Banque de France WP 736, `references/wp736.pdf`. Its layout is already digested in
`documentation/rdp/_design/style_frbdf.md`, which covers the per-equation template, the E-SAT presentation and the IRF grids.
`documentation/rdp/_design/DESIGN.md` is the July design. It was written for the archived levels model, and this workflow supersedes its §3 skeleton.

---

## 1. Why a rewrite, not an edit

- The current paper puts the blocks in the order supply, households, investment, labour, prices, trade, policy (S04 to S10). Each
  block mixes PAC hosts and other equations. FR-BDF's order is different: beliefs, then supply, then the behavioural equations, then
  properties. Re-sorting the content into that order moves most paragraphs, so it is a restructure.
- §3's belief core is stale [stated]. `sections/S03_expectations.tex:94-160` prints the shared core as "ported from the feature
  reference" with the reference's coefficients. Batch BV (§1.-1240, R502) re-estimated ten of them (set A). FR-BDF's way of presenting
  the VAR needs an estimation table and VAR impulse responses, and neither exists for the model of record.
- The main text's estimate tables are hand-typed inside the sections. The generated `tables/tab_est_*`, `tab_belief_*`, `tab_ces_params`
  and `figures/decomp_*.pdf` all belong to the archived levels model (August, read only by Appendix R) [stated: table usage map,
  2026-12-05]. The FR-BDF per-equation template (variables, target, short-run equation with estimates, expectations, dynamic
  contributions) therefore needs new generators for the model of record.

## 2. Target structure (FR-BDF mapping in brackets)

1. **Introduction** [FR-BDF §1]. Lineage, the Australian literature, contributions, roadmap. Shortened from S01.
2. **The model at a glance** [§2, "bird's-eye view"]. 2.1 expectations under PAC; 2.2 the belief layer and the three regimes;
   2.3 supply and the industry structure; 2.4 demand and deflators; 2.5 financial and external block; 2.6 accounting and fiscal;
   2.7 the long run (gaps on a common balanced-growth path); 2.8 the estimation approach (impose targets, estimate speeds, calibrate
   only where unidentified). From S02, with almost no equations.
3. **Expectations: the belief VAR and the PAC framework** [§3]. This is the "FR-BDF way of outlining the VAR".
   - 3.1 *Specification.* The shared core written as one displayed system in lag-operator form, then its VAR form with the matrices
     shown explicitly [FR-BDF §3.1.1]. The host-specific rows (each host's own target components). The smaller mining companion.
     What "insulated" means and the three realised series the inflation law reads.
   - 3.2 *Estimation.* Set A from batch BV: estimates and standard errors, sample, which rows are estimated and which calibrated
     [§3.1.2, Table 3.1.1 analogue].
   - 3.3 *Results and impulse responses.* The core's responses to a cash-rate shock and a world-demand shock [§3.1.3, Figures 3.1.2
     and 3.1.3]. Optionally the core's states over history [Figure 3.1.1].
   - 3.4 *From beliefs to PAC expectations* [§3.2 and §3.3]. Cost function and decision rule, growth neutrality, present values, minted
     h-vectors. Short, with the algebra left in Appendix A.
   - 3.5 *The three regimes.* R0, MCE (the m = 1 recursion), HY. Definitions only; the solution goes to Appendix F and the comparison to §7.3.
4. **Supply: production and the industry structure** [§4.3, expanded because it carries the multi-industry contribution].
   - 4.1 Notation and the five-way value-added partition, with market value added as the demand residual.
   - 4.2 Technology: the CES core, factor demands and capital stocks, industry by industry.
   - 4.3 Trend labour input: population, participation, the NAIRU and trend hours [labour supply, FR-BDF §4.5.1].
   - 4.4 Potential output, the gaps, and the identities that aggregate value added.
   - 4.5 Long-run output and the balanced-growth path [§4.3.3].
   - 4.6 Provenance of the supply coefficients (estimated, calibrated, ported).
5. **The PAC equations** [§4.4, §4.5.2, §4.6.1 to §4.6.3]. The six Dynare PAC hosts, in FR-BDF's order, each on the uniform template
   below:
   5.1 the non-mining value-added price; 5.2 market hours (labour demand); 5.3 household consumption; 5.4 non-mining business
   investment, with the user cost; 5.5 mining investment; 5.6 dwelling investment, with house prices and the housing user cost.
   **The template, for each host:** (i) a variables table; (ii) **Target**: rationale, then the displayed long-run equation; (iii)
   **Short-run equation**: the displayed PAC equation and a generated two-panel estimates table (target / dynamic equation;
   estimate, s.e.; R² and sample under the rule); (iv) **Expectations**: which present values enter, with a generated policy-function
   table (belief state rows, h-loadings); (v) **Dynamic contributions**: one generated stacked-bar chart of the fitted change by term
   over history, with the outturn as a line.
6. **The other equations** [§4.5.1, §4.6.4, §4.7 to §4.10].
   - 6.1 Wages (the Phillips curve) and the rest of the labour market: other employment, unemployment, participation.
   - 6.2 External trade: exports; imports (the ECM in form (c) rule A, R503); commodity prices.
   - 6.3 The deflator chain and consumer prices.
   - 6.4 The financial block: policy rule, term structure and the 10-year yield, the exchange rate, financial conditions.
   - 6.5 Fiscal policy and public finances.
   - 6.6 The accounting framework, income accounts and the external position.
   - 6.7 Trends and exogenous processes.
   Principal equations here (wages, exports, imports) get the full template; the rest get target plus short-run equation, or an
   inline identity with a pointer to Appendix B.
7. **Model properties and impulse responses** [§5 and §6].
   - 7.1 Long-run convergence of the unconditional baseline, and long-run neutrality.
   - 7.2 Impulse responses in FR-BDF's shock order: policy rate, term premium, world demand, government spending, commodity prices
     (Australia's analogue of their oil shock), cost-push, labour efficiency, plus the exchange rate. The `dd_irf_*` figures built at
     §1.-1243 already exist.
   - 7.3 Monetary transmission across the expectation regimes [§6.2], with the class bands and the scoreboard.
   - 7.4 Comparison with peer models.
   - 7.5 Announced paths, scenarios and optimal control (the analogue of FR-BDF's forward-guidance experiment, §6.3).
8. **Conclusion.** What the model is fit for, the disclosed limitations, development directions.

**Appendices (content kept, as asked):** A the PAC framework; B equations; C variables; D parameters (all three generated); E data;
F solution and diagnostics; G forecast validation; H the record and the R89 estimates; R the feature reference (verbatim, unchanged).
An appendix for the full belief-VAR matrices and its stability conditions [FR-BDF A.1] is added only if §3.1's matrices are too
large for the main text.

## 3. Crosswalk (current to new; Stage 1 completes it paragraph by paragraph)

| current | goes to |
|---|---|
| S01 intro | 1 |
| S02 at a glance | 2 (the headline-properties and dimensions parts move to 7 and 2.7) |
| S03 belief layer | 3.1 to 3.3 (redrawn on set A) |
| S03 PAC hosts, minting, growth neutrality | 3.4, with host detail into 5.x (iv) |
| S03 regimes, regimes compared | 3.5 and 7.3 |
| S04 supply | 4 (all of it), its responses to 7.2, its limitations to 8 |
| S05 consumption, dwellings, house prices | 5.3, 5.6 |
| S06 business and mining investment, user cost | 5.4, 5.5 |
| S07 market employment | 5.2; wages, unemployment and participation to 6.1 |
| S08 value-added price host | 5.1; deflator chain and CPI to 6.3; nominal exchange rate to 6.4 |
| S09 trade, external position, exchange rate, commodities | 6.2, 6.6, 6.4 |
| S10 fiscal, monetary, financial conditions | 6.5, 6.4; its responses table to 7.3 |
| S11 properties | 7 |
| S12 conclusion | 8 |
| every "Key responses" subsection | 7.2 (one place for responses, as in FR-BDF) |
| every "Disclosed limitations" subsection | the equation's own section in one sentence, collected in 8 |
| every "Relation to the feature reference" subsection | one paragraph in 2 plus Appendix R; per-block notes become footnotes |

## 4. New generated material (Stage 2)

Each generator writes a `tables/` or `figures/` fragment, carries a `--check` mode, and joins the guard sweep, as
`make_dd_irf_figs.py` did (Check DD-IRF). A later landing then refreshes the numbers without a prose edit.

| id | what | source | MATLAB? |
|---|---|---|---|
| G1 | the belief core as a displayed system and its VAR matrices | `auspac/aux/auspac_model_object.json` (compiled values), `auspac/blocks/belief_core_eqns.inc` | no |
| G2 | the core's estimates table (set A: estimate, s.e., sample, estimated or calibrated) | batch BV's estimator artefacts (`research/model_build/programmes/open_economy_beliefs_2026-12-03/adjudication/BV_ADJUDICATION.md`, `BV3_ADJUDICATION.md` and the artefacts they cite) | no if s.e. are saved, else one run |
| G3 | the core's impulse responses (cash rate, world demand), 100 quarters | the companion from G1 | no |
| G4 | per-host variables tables | `documentation/rdp/_inventory/var_glossary.tsv`, `documentation/AUSPAC_MODEL_DESCRIPTION.md` | no |
| G5 | per-host two-panel estimates tables | block reports (`auspac/blocks/<block>.m` output) and `research/.../evidence/db2/provenance.tsv` | check per block |
| G6 | per-host policy-function tables (h-loadings by belief state) | `h_pac_*` in the model object | no |
| G7 | dynamic-contribution charts (6 hosts, plus wages, exports, imports) | each block's fitted equation over the estimation sample | **yes**: the largest new build |
| G8 | supply tables: partition shares, CES parameters, potential-output decomposition | model object, supply block | perhaps |
| G9 | long-run convergence figure (unconditional baseline to the balanced path) | the R0 baseline launch | yes (one R0 run, about a minute) |
| G10 | optional: extra IRF panels to FR-BDF's 15 (wage and value-added-price inflation, trade balance, nominal exchange rate) | a second path dump. Do not add scored legs to `shock_legs.m`, which would change the class table | yes (one class-table run, about 48 min) |

## 5. Stages

**Stage 0: preconditions (inline, no agents).**
- Record the ruling of section 8 in the register.
- Fix the model the paper is written against: OBOEL1, or the record current when Stage 4 starts. Agree that a landing during the
  rewrite only re-runs the generators and the Stage 5 fact pass.
- Check `pmset -g batt` before any MATLAB stage.

**Stage 1: inventory and crosswalk (one workflow, ≤ 10 agents, Sonnet or Haiku).**
- One reader per current section groups (S01-02, S03, S04, S05-06, S07-08, S09-10, S11-12, appendices).
- Each reader lists every paragraph, table, figure, equation label and `\ref` target with its slot in section 2.
- A completeness critic checks that every current label lands somewhere or is listed as DROPPED with a reason.
- Output: `CROSSWALK.tsv` in this folder. Nothing is drafted.

**Stage 2: generators (inline, plus one coder agent at most; one MATLAB at a time).**
- Build G1 to G9 in dependency order: G1, then G3; G4, G6, G2, G5, G8; G7 and G9 last, because they need MATLAB.
- Each generator ships with its `--check`, and is checkcoded (`.m`) or run (`.py`) before its first use.

**Stage 3: skeleton and guard re-pointing (inline).**
- New `main.tex` order and new section files `S01_intro.tex` to `S08_conclusion.tex`, with headings, labels and `\input`s of the
  generated fragments, and `% PENDING` markers for prose.
- Re-point the guards that read section files by name, **in the same commit as the move**:
  - `check_auspac_irf.py` (S02, S11);
  - `check_paper_dims.py` (S02);
  - `check_paper_scoreboard.py` (S11);
  - `check_paper_irf.py` (S11; Check P);
  - `check_paper_response_tables.py` (S10, S11; Check S10T);
  - the pre-commit Check PD set.
- Gate: the paper builds with no undefined references, and the guard sweep shows no new non-PASS.

**Stage 4: drafting (one workflow, 8 section agents).**
- Opus for sections 3, 4 and 5 (the maths); Sonnet for 1, 2, 6, 7 and 8.
- Each agent gets: its crosswalk rows, the old text, the generated fragments, the style briefs (`style_frbdf.md` for structure,
  `style_rba_rdp.md` for voice), and the notation table from section 2, which is drafted first and frozen.
- Rules in every brief:
  - Values come from `model_facts.py` or a generated fragment, never typed from memory.
  - Every hand-typed number carries a `%` source comment with `file:line`.
  - Equations are checked against `auspac/model/consumption_joint.mod` and the model description, and match it term by term.
  - No audit-trail voice; bands are comparisons, not targets.
  - Mark `[inferred]` anything not read from a source.

**Stage 5: verification (one workflow, ≤ 10 agents, fresh contexts).**
- One verifier per section: it re-derives every number and equation from the model and the reports, and returns PASS, or STOP with the line.
- One completeness critic against `CROSSWALK.tsv`: nothing the old paper said is lost without a DROPPED row.
- Then run inline: Checks G (`--all` on the paper files), I, TT, U, P, SB, S10T, DD-IRF and the new generator checks, the full
  build of `main.pdf` and `main_slim.pdf`, and the guard sweep.

**Stage 6: the principal's read, then land.**
- Before committing, the principal reads the built PDF, and the read-through comments are dispositioned.
- Then one commit per stage and a register entry.

## 6. Size and cost (estimates)

- Agents: about 9 in Stage 1, 1 to 2 in Stage 2, 8 in Stage 4 and about 10 in Stage 5, about 30 in all over three or four workflows.
  Stage 4's Opus agents are the main token cost.
- MATLAB: G7 (one estimation-sample replay per block, minutes each), G9 (about a minute) and optionally G10 (about 48 minutes).
- No battery is owed: no model file changes.
- Length: FR-BDF runs to about 140 pages. The per-host template (a variables table, two estimate panels, a policy-function table
  and a chart per equation) will lengthen sections 5 and 6, and moving the responses into 7.2 offsets part of that.

## 7. Risks

- **The model moves during the rewrite.** Generated fragments follow it; hand prose does not. Mitigation: freeze the record for
  Stages 4 and 5, or accept a re-run of the Stage 5 fact pass after each landing.
- **Guards keyed to file names fail at the move.** Mitigation: re-point them in the same commit (Stage 3).
- **Content lost in the move** (the "Disclosed limitations" and "Relation to the feature reference" paragraphs especially).
  Mitigation: the crosswalk and the Stage 5 critic.
- **G7 cost.** The contribution charts need each block's fitted terms over history. Rebased hosts and dummies make some charts
  awkward. They can land after the rest (decision 4).

## 8. Decisions for the principal

1. **When:** now against OBOEL1, which lifts the 2026-11-13 "no paper prose during model development" ruling for this programme;
   or after the next settled point. Recommendation: now, with a freeze on landings during Stages 4 and 5.
2. **Where the PAC theory sits:** in section 3 straight after the VAR, as FR-BDF does (recommended), or at the head of section 5.
3. **Keep a bird's-eye section 2** (FR-BDF has one; recommended), or go straight from the introduction to the VAR as your list reads.
4. **Dynamic-contribution charts (G7):** build them for all nine principal equations (FR-BDF does), or land the rewrite first and
   add them after. Recommendation: after, so the restructure is not held up by the largest build.
5. **IRF figures:** keep the three regimes overlaid in every figure (the current `dd_irf_*`, recommended, since three regimes are a
   contribution); or follow FR-BDF strictly, with R0-only figures in 7.2 and the regime comparison only for the monetary shock in 7.3.
   And whether to extend the panels to FR-BDF's 15 (G10).
6. **Appendix R** stays verbatim (recommended), or shrinks to a short lineage note now that the main text is rewritten.
