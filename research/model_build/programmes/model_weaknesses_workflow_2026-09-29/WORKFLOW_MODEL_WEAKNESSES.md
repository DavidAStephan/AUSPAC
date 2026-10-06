<!-- model-sha1: a06d580c567d9ff00ea3f99cecd8254848ac59f2 | repo-head: d2ba623 | record battery: L167A (§1.-700) | written: 2026-09-29 -->
# WORKFLOW: the scenario-facing model weaknesses (phases MW0–MW7)

**What this is.** The implementable workflow for the weaknesses a scenario user meets in the dd-form model of record, as checked on
2026-09-29 against the model, the class table and the comparator overlays. It follows the conventions of
`research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/WORKFLOW_DEPLOYMENT_HARDENING.md` §0: a spec, a pre-registration, an apply script, a
mini per row, a battery per phase, hand acts, a register entry and a ledger row, and the human commits.

**Invocation for a new session:** *"read and implement research/model_build/programmes/model_weaknesses_workflow_2026-09-29/WORKFLOW_MODEL_WEAKNESSES.md,
starting at the first ledger row not LANDED/RULED."*

**Where it starts from (evidence, `evidence/origin/`; every number a pointer, re-derive before quoting):**

| # | finding (2026-09-29) | status in the register | kind |
|---|---|---|---|
| F1 | The comparator cost-push "sign split" (R0/HY up, MCE down) is a summary artefact: `summarise_overlays.py:15` reports the larger-\|v\| lobe of a two-lobed path. All three regimes fall first (−0.16/−0.16/−0.14) and overshoot at Q12 (+0.16/+0.16/+0.11). | §1.-699 lists it as "not adjudicated". **It was attributed at §1.-513 (R77, 2026-09-22)**, which the overlay README and §1.-699 missed. | instrument |
| F2 | The probe's `fxfix` holds the **real** rate (`AU_S_GAP`); FR-BDF (and, to verify, the ECB papers) hold the **nominal** rate. With `AU_E_L` pinned: R0 trough −0.21 @Q6, overshoot +0.13 @Q14, Q1–20 sum −0.48 (published arm: −0.16 / +0.18 / +0.45). `mon_100bp_fxfix`'s definition string says "nominal" while the code holds the real rate. | new | instrument |
| F3 | Both GDP lobes of a one-quarter VA-price shock are non-mining business investment (−1.4 % then +1.7 %), carried by the user cost's capital-gains term `−au_rkb_cgk·AU_CG_K`. With the capital-gains coefficient zeroed on a scratch copy (knock-out F) both lobes vanish (−0.035 / +0.008). The term is a ported production equation. `au_rkb_cgk` is DERIVED (`(1 − ar)(1 − δ_k)`, LR gain −(1 − δ_k)), and `au_rho_cg = 0.85` is calibrated-disclosed and inherited [superseded] (2026-09-30, row UC1, §1.-706: the record carries 0.975). | §1.-513: "NOT DONE: whether a one-quarter markup shock should swing investment ±1 % … not reopened" | **model (open question)** |
| F4 | The same term does **not** explain business investment turning negative on fiscal shocks: without it, IB_NM still turns negative (−0.6 %, or −1.0 % with the rule on); only the timing moves. | new (negative result) | closes a hypothesis |
| F5 | Consumption rises (+0.05 %) under a cost-push shock that cuts the real wage 1 %; FR-BDF's falls −0.25 %. Consumption's inflation (real-rate) leg carries about +0.11 % of it; the income channel does not offset it. | new | model (diagnose first) |
| F6 | Consumption per +100 bp: R0 −0.63, MCE −0.41, HY −0.68 against −0.30..−0.12, INHERITED (frozen reference −0.73). | P16 (every direct rate channel is zero; `alpha_c_r = 0` is load-bearing, CLOSED) | model (diagnose first) |
| F7 | Unemployment per 1 % of GDP of G: R0 −0.553, MCE −0.455, HY −0.548 against −0.44..−0.19; carried by the employment host's estimated short-run leg on market GVA growth (0.48, t 4.6, R142). | L1b DEFERRED (R98(e), §1.-608): "no data-identified lever exists" (§1.-594) | model (diagnose first) |
| F8 | DISCLOSURES.txt, the list every report prints, lacks the consumption-rate over-response, the world-demand half-delivery, the ~30 q capital/NFA half-life and the investment swing on price shocks; the example reports predate the §1.-700 rewrite. | §1.-700 notes the stale examples | disclosure |
| F9 | Farm supply gaps deliver ~37 % to GDP (§1.-598, older model); non-market ≈ 0. A circulating summary says farm "barely reaches GDP". | MI7b CLOSED AS DISCLOSED (R98(d)) | disclosure only |

**Out of scope, each closed by a ruling (cite, never re-argue):** world demand at about half the class (the principal's "exports absorb
capacity" ruling, §1.-544, and R74's disclosed departure, §1.-495); the launch u-gap swing (R145 outcome (a), §1.-690); MI7b (R98(d));
the Baumol drift (R110); beliefs partnered on the rate and the exchange rate only (§1.-671); the ~30 q half-life (in the class range,
§1.-613); `alpha_c_r = 0` and every other item on the CLAUDE.md closed list. These enter this workflow only as disclosure text (MW1.5).

---

## §0 Ground rules (carried from WORKFLOW_DEPLOYMENT_HARDENING.md §0, not restated in full)

0.1 **Model of record** `dd_twin/` on `a06d580c567d` (L167A, `dd_twin/L167A.done`, §1.-700). `dynare/au_pac.mod` is FROZEN (§1.-695):
nothing here edits it. Values come from `python3 dynare/aux/model_facts.py`, IRFs from `dd_twin/probes/class_table_report.txt`.

0.2 **Batteries (R97).** A mini per LIVE row (`zsh dd_twin/run_mini.sh <label>`, ~10–12 min); a phase battery per phase
(`zsh dd_twin/run_step_fast.sh <TAG>`, ~60 min); the guard sweep (`zsh dd_twin/aux/run_guard_sweep.sh`, must read 26/26). A row that
changes no compiled number owes no battery. Judge a pilot by its log (`PILOT: ABORTED`) and every run by its report token, never by
the exit code. Long runs go under `caffeinate -i`.

0.3 **Pre-registration and verifier reads** as DH §0.3: `PREREG_<row>.md` before the build; `ladder-verifier` read (a) on prereg + diff
before any battery, read (b) on adjudication + digest before LAND/REVERT. Only NAMED STOPs stop (R129). Kill clauses by reference to
`dd_twin/aux/STANDING_CLAUSES.md` (sha `0955470c980d` at writing; re-read the sha at each prereg).

0.4 **Pre-register every shock a change can reach:** the 16 LR arms of the mini, the class-table arms, and the comparator arms of MW1.2.
The user cost reaches every arm through capital and potential. Consumption and labour changes reach every arm through income and the
u-gap.

0.5 **Kill clauses D0–D5 unchanged** (DH §0.5). D2 is a disclosure ratchet. **Comparator bands are warnings**: a result outside a band is
re-verified and disclosed, never tuned back into it.

0.6 **Coefficient policy.** Impose theory targets, estimate speeds, calibrate only what is unidentified and say so. Never impose against
a significant estimate. `au_rho_cg` is a speed (an expectation-smoothing rate). `au_rkb_cgk`'s long-run gain −(1 − δ_k) is a theory
target and stays imposed.

0.7 **Results are never re-judged.** Every purpose test and bar is fixed by a ruling BEFORE the measurement it governs, and is calibrated
on its control arm (memory `feedback_calibrate_a_bar_on_its_control`). Predict nothing from one equation: algebra chooses WHAT to
measure, never the outcome.

0.8 **Apply scripts, reverts, ledger, register, commits** as DH §0.8–§0.12. New ledger block **"Phase MW"** in
`research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md`. Register entries continue from §1.-701. Never commit, push, branch or stash.

0.9 **Diagnose in R0 first** (22 s per run, dump every variable). Take MCE/HY only for the arms and rows the R0 diagnosis names.

---

## §1 Phase map and order

| phase | what | model change? | battery |
|---|---|---|---|
| **MW0** | setup, ledger, rulings taken up front | no | none |
| **MW1** | instrument and disclosure hygiene: F1, F2, F8, F9 | no | guards only (+ the comparator probe re-run) |
| **MW2** | Tier-0 diagnosis on scratch copies: F3 candidates, F5/F6 attribution, F7 identification | no (scratch only) | none |
| **MW3** | rulings on MW2's candidate menus, each with its decision rule fixed before the build | no | none |
| **MW4** | UC1: the user cost's expected capital gain (F3) | yes, if ruled | mini per row, phase battery |
| **MW5** | LB1: labour, as MW2.3 and MW3 name it (F7) | yes, if ruled | mini per row, phase battery |
| **MW6** | CS1: consumption, as MW2.2 and MW3 name it (F5, F6) | yes, if ruled | mini per row, phase battery |
| **MW7** | close-out: record battery, comparator re-run, hand acts, DISCLOSURES, declaration amendment | — | record battery |

**Why this order.**
- MW1 first: F1/F2 change what the comparator evidence *says*, and every later purpose test reads that evidence.
- MW4 before MW5/MW6: the user-cost swing moves investment, and through it income and the u-gap, on every price-moving arm. Measuring
  labour or consumption first would attribute part of the investment swing to them.
- MW5 before MW6: the u-gap path drives the policy-rate path and household labour income. Consumption's monetary response
  (F6) is measured with the rule on, so it is downstream of labour. The DH3-before-DH4 precedent (DH §1.2) is the same argument.
- MW5 and MW6 may each end as "disclose, nothing built". That is an acceptable outcome, not a failure of the workflow.

**Time budget (measured precedents):** MW0–MW1 one session (the comparator probe re-run is the long pole: R0 minutes, MCE/HY 3–9 min
per arm-variant, with iteration for the nominal-rate pin; see MW1.2). MW2 one session. MW4 one to two sessions. MW5 and MW6 one to two
sessions each if built. MW7 half a session.

---

## §2 MW0 — setup and up-front rulings

**MW0.1** Folder exists (`specs/ evidence/ rows/ tools/`). Append the "Phase MW" ledger block with rows MW0.1–MW7.3 (§9), all OPEN.
Register §1.-701: this workflow opened, citing `evidence/origin/costpush_cf_report.txt` and `fiscal_cgk_cf_report.txt`. The origin
probes are `tools/costpush_cf.m` and `tools/fiscal_cgk_cf.m`. They run with CWD `dd_twin/model` and write to `$SCR`.

**MW0.2** Baseline read (evidence only, to `evidence/mw0/`): guard sweep 26/26; `python3 dd_twin/aux/check_three_regime.py`;
`python3 dynare/aux/model_facts.py --check`; confirm `git hash-object dd_twin/model/consumption_joint.mod` = the stamp above. If it
differs, stop and re-read every pointer in the findings table before continuing.

**MW0.3 Rulings before any build** (one `AskUserQuestion` block, recommended option first):

| # | question | options | recommended, and why |
|---|---|---|---|
| R-MW1 | Scope of this programme | (a) all phases, MW5/MW6 allowed to end as "disclose"; (b) MW1 + MW4 only; (c) MW1 only | **(a)**. MW1 and MW4 are well posed now; MW5/MW6 are cheap to diagnose and the diagnosis is worth having even if nothing is built. |
| R-MW2 | Exchange-rate conditioning in the comparator probe | (a) add nominal-rate-held variants (`neerfix`, `rulefix_neerfix`) and draw each paper's arm under the convention the paper states, recorded per arm in `twin_arm_map.csv`; (b) keep real-rate holding and disclose it on every overlay | **(a)**. F2 moves the cost-push arm's Q1–20 GDP sum from +0.45 to −0.48; the comparison is not like-for-like without it. |
| R-MW3 | DISCLOSURES additions (MW1.5) | (a) add the five lines drafted there, each owned by a register entry; (b) add only the investment-swing line | **(a)**. Check SCN S2 requires an owner per line, and each has one. |
| R-MW4 | UC1 candidate set and decision rule (fixed now, applied at MW3 to MW2's numbers) | see MW2.1 / MW3.1 | **Tier-0 all candidates, choose by the rule in MW3.1**; (a) keep-and-disclose is the fallback. |

**TAKEN 2026-09-29 by the principal, all four as recommended: R148 = R-MW1 (a), R149 = R-MW2 (a), R150 = R-MW3 (a), R151 = R-MW4 with
its rule fixed in `DECISIONS_MW_2026-09-29.md` (register §1.-701).**

MW5 and MW6 rulings are deliberately NOT taken here: their candidate menus depend on the MW2 attribution.

---

## §3 MW1 — instrument and disclosure hygiene (no model change)

**MW1.1 Summariser (F1).** `research/comparators/comparator_overlays_2026-09-29/summarise_overlays.py`: replace the max-|v| `peak()` with two
columns, the **trough** and the **peak** within the window, and add the **lead lobe** (the first lobe above 10 % of the larger
extreme, the R58b/R77 convention the class table already uses). Regenerate `SUMMARY_peaks.md`. Control: on
`costpush_1pct_ruleoff` R0 the tool must print both −0.16 and +0.16 and name the negative lobe as the lead.

**MW1.2 Nominal-rate conditioning (F2).**
1. **Read first:** for each paper arm, the paper's own statement of what is held (FR-BDF 2019 p.113–116: "NEER unchanged"; ECB-BASE,
   ECB-(RE)BASE, ECB-MC: read `references/ecb-base.pdf`, `ecb-re-base.pdf`, `ecb-mc.pdf` for their exogenised-FX definition). Add a
   column `fx_held = nominal | real | none` with a page cite to `twin_arm_map.csv`. Anything not found in the text is
   `[assumed-absent]`, never filled by convention.
2. **Build** `neerfix` and `rulefix_neerfix` in `comparator_arms_probe.m`: the `fxfix` overrides plus a `res_AU_S_GAP` path found by
   fixed-point iteration so that `AU_E_L` equals its no-shock path. R0 uses the update in `tools/costpush_cf.m` (`pinS ← pinS − 0.8·dE`,
   converged in 47 R0 solves to 8.9e-08). MCE/HY solve the same iteration with `pf_solve_twin` / `pf_solve_ramp`, warm-started from the
   previous iterate, with a cap of 8 iterations and max|dE_L| ≤ 1e-6 as the pass token. An arm that does not converge prints ABSENT;
   it is never drawn.
3. **Fix** `mon_100bp_fxfix`'s definition string ("real exchange-rate gap exogenised").
4. **Re-run** every arm whose paper holds the nominal rate, in the regimes the map names, to `auspac_ddform_neer.csv` (suffix mechanism,
   `COMPARM_SUFFIX`). Keep the real-held rows; they are the twin's own convention and remain useful.
5. **Controls:** the monetary arm under `neerfix` must reproduce a nominal rate flat to ≤ 1e-6 while the real rate moves; the cost-push
   R0 arm must reproduce `evidence/origin` case C (trough −0.211 @Q6, peak +0.125 @Q14) to 1e-3.

**MW1.3 Overlays and README.** Regenerate `overlays/` with the nominal-held twin line where the paper holds the nominal rate, and the
real-held line dashed. Rewrite the README's cost-push paragraph from the regenerated numbers: both lobes in every regime; the
mechanism per §1.-513 and F3; the consumption leg per F5; FR-BDF's gap as what remains after F2. Correct the "Overall" paragraph's
list of disagreements. Mark superseded sentences `[superseded 2026-09-29]`; delete nothing.

**MW1.4 Register.** One entry (§1.-70x) that: (i) corrects §1.-699's "Not adjudicated" line by pointing to §1.-513/R77 and to this
workflow (edit the header line with a `[superseded]` marker; keep the original text); (ii) records F2 and the `fxfix` mislabel; (iii)
records F4's negative result, so the fiscal investment sign is not re-attributed to the user cost later.

**MW1.5 DISCLOSURES (R-MW3).** Draft lines, each owned by the entry named. Re-derive every number at the time of writing from the
class table or the MW1.2 probe, never from this file.
- *Price-level shocks swing business investment:* a transitory VA-price rise lowers, then raises, non-mining business investment by
  about ±1.5 % through the user cost's smoothed capital-gains term; GDP inherits two lobes of similar size (§1.-513, §1.-70x). Removed by
  MW4 if UC1 lands.
- *Consumption's rate response:* per +100 bp about 2× the class band's edge in R0/HY, inherited from the frozen reference (P16, class
  table INHERITED). Removed by MW6 only if CS1 lands and moves it inside.
- *World demand:* about half the class on every comparator figure, because resource exports are capacity-set (§1.-544, R74).
- *Slow real-side traces:* transitory shocks leave capital and NFA traces with a half-life of about 30 quarters (§1.-613).
- *Scenario exchange-rate paths condition the real gap* `AU_S_GAP`; the nominal rate follows through its PPP correction (§1.-70x).
  Only if `dd_twin/scenario/README.md` confirms that `AU_S_GAP` is the conditioned object.
Then re-run the DH6 example scenarios so the example reports carry the current DISCLOSURES (the §1.-700 note). Run
`python3 dd_twin/aux/check_scenario_tool.py` (Check SCN) and the guard sweep.

**MW1.6 The F9 text.** Re-measure the farm / dwelling / non-market supply-gap delivery to GDP on the record with the §1.-598 tool
(`research/model_build/programmes/dd_form_production_workflow_2026-09-25/tools/mi7_remeasure.m`). Put the numbers in the MW1.4 entry. No DISCLOSURES line
unless the principal asks; MI7b is closed as disclosed.

**Exit:** sweep 26/26, Check SCN PASS, Check PD if the paper or class table is staged. Ledger MW1.x LANDED with no battery (no
compiled number moved).

---

## §4 MW2 — Tier-0 diagnosis (scratch copies only; nothing lands)

Every MW2 run goes on a scratch rsync of `dd_twin/` (`--root`), never on the tree. Evidence goes to `evidence/mw2/`, and each sub-row
ends with a `rows/ROW_MW2x.md` memo that lists what was measured, what was not, and the candidate menu for MW3.

### MW2.1 The user cost's expected capital gain (F3)
1. **Read the class's specification first** (`references/wp736.pdf`, `ecb-mc.pdf`, `ecb-base.pdf`; memory `reference_wp736`,
   `reference_ecbmc_code_appendix`): how does each form the expected capital-goods price change in its user cost (VAR expectation,
   model-consistent, realised, or absent)? Record page cites. `[assumed-absent]` where the text is silent.
   **DONE 2026-09-29** (`evidence/mw2/user_cost_class_spec.md`, register §1.-702): ECB-MC's code carries the twin's device with a
   0.975 smoother; FR-BDF has no relative capital-gain term; no reference estimates the speed or uses a mean-reverting law. **R152**
   (the principal): (b) may fall back to ECB-MC's 0.975 if ρ_cg is not identified; the FR-BDF form stays excluded.
2. **Candidates**, each built on a scratch copy with LR gain −(1 − δ_k) kept imposed:
   - **(a) status quo**: smoothed realised change, ρ_cg 0.85 calibrated. The control.
   - **(b) ρ_cg estimated**: estimate the smoothing speed in the financial/business-investment block on AU data (`financial.m` reads
     it today). Adopt iff significant; an insignificant estimate keeps 0.85 (coefficient policy).
     ⚠ **Identification note (2026-09-29, read before building (b)):** the user-cost equation's dependent history `AU_RKB_GAP` is the
     demeaned REAL 10-YEAR RATE (`prices.m:2133`, `build_dbase.m:145`), and `financial.m:1095-1114` fits it by OLS with the
     capital-gains term IMPOSED and moved to the left-hand side. An estimate of ρ_cg in that equation would identify it off how a bond
     rate co-moves with capital-goods relative prices, which is not the economic content. (b) must therefore be identified through the
     non-mining investment response (NLS on the `AU_IB_NM` host with the user-cost path regenerated at each trial ρ_cg, in
     `business_inv.m`), or it is declared unidentified and takes R152's class value 0.975 (ECB-MC). Record which in the MW2.1 memo.
   - **(c) AR-expected gain**: replace the realised change by the change an estimated univariate law for the relative price's gap
     implies, `CG_K^e = (ρ_rp − 1)·(RP_K − RP_K*)`, with ρ_rp estimated on AU data. This is a satellite expectation in the ECB-MC
     sense, with no new belief-VAR state, so no minted literal moves. It gives model-consistent-signed expectations for transitory
     relative-price shocks.
   - **(d) belief-VAR expectation**: add the relative price of capital as a belief-companion state. Listed for completeness only:
     it re-mints every `h_pac_*` literal (C-PV STOP P3, `pv_literal_hashes`), which is a phase of its own. Recommended to go to the
     feature ledger unless (b) and (c) both fail.
   - In MCE/HY, for whichever of (a)–(c) survives R0, also measure the variant that reads `RP_K(+1)` model-consistently (built by
     `build_joint_mce.m`). R0 keeps its backward form.
3. **Measure, per candidate, in R0**: the cost-push arm under `rulefix_neerfix` and `endo`; the 16 mini LR arms (LR1/LR2/LR4 exact,
   LR3 slow-mode family); the class-table arms `eps_i`, `eps_g`, `eps_s`, `eps_tot_perm`, productivity. Statistics fixed now:
   IB_NM trough and peak with their quarters, the **second-to-first lobe ratio** of GDP and IB_NM, the Q1–20 GDP sum, and every
   class-table cell's verdict and D3 sign.
4. **Controls:** (a) must reproduce `evidence/origin` case C to 1e-3; zeroing the capital-gains coefficient (case F) is the "no capital-gains channel"
   bound and is never a candidate, since it drops a theory term.

### MW2.2 Consumption attribution (F5, F6)
1. R0, term by term on the consumption equation (`consumption_joint.mod`, `AU_HH_COR` and `AU_HH_TARGET`): the ECM to the target and
   each target component (`AU_PV_YH`, `AU_HH_OCOR_L`, the `i`/`pi` legs, `beta_cl`/`beta_ct`/`beta_cp`, wealth), the short-run legs
   (`b3_c`, `alpha_c_wb`, DSR, deposit income, transfers) and the `pe_*` expectation terms. Knock each out on a scratch copy, one at a
   time, with the no-shock path solved under the same override (as `tools/costpush_cf.m` does).
2. Two arms: cost-push under `rulefix_neerfix` (F5) and `eps_i` rule on (F6). Output: a contribution table per arm at the trough, peak
   and Q1–20 sum.
3. Name the **income object** the household sees when the VA price jumps: which deflator turns nominal labour income into the real
   income the target reads, and does a 1 % real-wage cut reach the target at all? (DH5 found `AU_HH_YPOT` cannot see a ToT gain by
   construction. Test whether the same holds for a real-wage cut; do not assume it.)
4. **Must not touch** `alpha_c_r` or `b2_c` (closed; `alpha_c_r = 0` is load-bearing). If the attribution lands on the `i`/`pi` target
   legs (`au_c_tw_i_live`, `au_c_tw_pi_live`), record their provenance (estimated, derived or ported) before proposing anything.

### MW2.3 Labour identification (F7) — the L1b row as §1.-594 defined it
1. Decompose the employment → u-gap mapping (`AU_U_GAP = 100·(au_phi_lfp·AU_LFP_GAP − AU_N_LEVEL)`): on `eps_g`, how much of the
   −0.55 pp is heads, how much participation, how much the market share of employment? Compare with the AU history's gap-form ratio
   (−0.49, §1.-608(e)).
2. **Identification audit of the short-run leg** (0.48, t 4.6, R142): regress market employment growth on *contemporaneous* market GVA
   growth. First check the R142 entry and `employment_block_report.txt` for whether an IV estimate was ever tried. If not, estimate it
   with instruments that are external to the labour market (lagged GVA growth, world demand, the G residual) in the employment block's
   own estimator, and report the OLS–IV gap with a first-stage F. This is an estimate, not a stylised fact: under the coefficient policy
   an IV estimate that is significant and different is a legitimate replacement.
3. **Participation:** is `au_phi_lfp`/`au_alpha_lfp_u` estimated, and does the twin's participation response to demand match the ABS
   Labour Force history? Estimate if it is not identified today.
4. Output: the candidate menu for LB1 (an IV-estimated short-run leg; an estimated participation response; closing the hours identity
   with the ported `AU_H_GAP` law; or nothing identified, so it stays disclosed).

**MW2 exit:** three memos with candidate menus. No ledger row lands. Register one entry recording the measurements.

---

## §5 MW3 — rulings on the menus (before any build)

**MW3.1 UC1 decision rule (R-MW4, fixed at MW0.3, applied here to MW2.1's numbers).** Proposed wording for the principal to fix:
- **Purpose test:** on the cost-push arm under `rulefix_neerfix` in R0, the GDP second-to-first lobe ratio falls below a bar, where the
  **bar is set from the control**: 0.5 × the status quo's measured ratio (case C: 0.125/0.211 = 0.59, so the bar would be 0.30). Also
  fixed now: the same statistic on `eps_i` must not rise by more than 0.05, so a candidate cannot buy the cost-push arm with a new
  monetary overshoot.
- **Eligibility:** the candidate's parameters are estimated and significant, or imposed from theory (c's LR form). No candidate whose
  only support is the comparator band.
- **Choice:** among eligible candidates passing the purpose test, the one with the fewest D3 signs newly lost on the class table, then
  the fewest new D2 OUTSIDE cells. If none passes, outcome (a): keep and disclose (MW1.5's line stays), and (d) goes to the feature
  ledger.
- If R-MW4 is not taken before MW2.1's numbers exist, the choice among candidates becomes the principal's own act and the agent only
  recommends (memory `feedback_delegation_cannot_rejudge_results`).

**MW3.2 LB1 and CS1.** One `AskUserQuestion` block per phase. Each offers MW2's candidate menu, a decision rule of the MW3.1 form (a
purpose test with its bar computed from the control, fixed before the build) and "disclose, nothing built" as a first-class option.
Recommendations come from the memos. Nothing here overrides a significant estimate or reopens a closed item.

---

## §6 MW4 — UC1, the user cost's expected capital gain (LIVE if MW3.1 names a candidate)

**LANDED 2026-09-30 on L168A (register §1.-704..-706):** au_rho_cg 0.85 → 0.975 (R152 class value). NO KILL; the principal chose "Land"
after the costs were put (launch u-gap peak +0.2 pp; eps_pibar_au long-run rows re-pinned worse; D2 R0 −2). **Order change (from §1's own
argument):** MW2.2 and MW2.3 run next, on the L168A record.

- **Spec** `specs/SPEC_UC1.md` from the MW2.1 memo: the equation before and after (`AU_CG_K`, `AU_RKB_GAP`, visible unit bridges; CG_K
  is %/q), where it is written (`dd_twin/blocks/financial.mod` + `financial.m` for the estimate; `build_joint.m` if the joint model's
  form changes; `build_joint_mce.m` for the MCE/HY variant), and the pilot's WALL expectations.
- **PREREG_UC1.md** as DH §0.3. Per-row STOPs: pilot, Check H, C-PV strict (form (c) moves no minted literal, so any `h_pac_*`/`pac_*`
  change is a STOP), recalibration with Check RC PASS, C-Q1 (|Δ YER@Q1| ≤ 0.005 %), mini, pf_phase2 + gates-only ALL WALLS PASS.
  Predictions are the MW2.1 Tier-0 numbers with their tolerances; they are not STOPs. Pre-register every reachable arm (§0.4).
- **apply_UC1.py** with anchors asserted once, sentinel, E0 block, a dry run on a scratch rsync and a saved patch.
- **Mini** → verifier read (b) → LAND/REVERT. The phase battery `run_step_fast.sh MW4A` → adjudication of D0–D5 read row by row
  (memory `feedback_read_every_d_row`).
- **On landing:** the MW1.5 investment-swing DISCLOSURES line is removed in the same commit as the register entry; Check X/T
  adjudication for any new or re-valued parameter with its ground; README §6.2 numbers.

---

## §7 MW5 (LB1) and MW6 (CS1) — labour, then consumption (LIVE only if MW3.2 names a candidate)

The same row chain as MW4: spec, prereg, apply script, mini, verifier reads, phase battery (`MW5A`, `MW6A`). What these rows must not
do, fixed now:
- **LB1** must not re-land θ_h (DP1b, §1.-688) or the employment ECM speed (R89) under another name. An IV estimate replaces OLS only if
  the first stage is strong (F ≥ 10, fixed now) and the IV coefficient is significant. The fiscal-impact target is the purpose test's
  statistic; the class band is not the bar.
- **CS1** must not touch `alpha_c_r`/`b2_c`, and must not impose a consumption elasticity against an estimate. If MW2.2 attributes F6
  to a ported coefficient that the AU data do not identify, the outcome is disclosure: the cell is already tagged INHERITED.
- Both: the F-DH5a / R139 lesson (§1.-694). A change that moves the launch point by recalibration is judged on C-Q1 **after**
  recalibration only if the principal has ruled that before the run (R147 was withdrawn).

---

## §8 MW7 — close-out

1. **Record battery** on the final tree (`run_step_fast.sh MW7A`) if any of MW4–MW6 landed; otherwise none.
2. **Re-run the comparator probe** (both conventions) and `summarise_overlays.py`. Regenerate overlays and README numbers.
3. **Hand acts** (DH §0.12 list): lr / three-regime re-pins, Check U/W re-freeze citing the register entry, Check TT
   (`make_twin_regime_table.py`), README §6.2, `run_sector_probe.sh` (Check SEC), twin model object export
   (`matlab -batch "addpath('dd_twin/aux'); export_twin_model_object"`), DH6 example scenarios, Check PD if the paper is staged. Then the
   sweep must read 26/26.
4. **DISCLOSURES:** remove only the lines a landing closed, each in its landing's commit, and re-derive every surviving number.
5. **Amendment 7** to `PRODUCTION_READY_DECLARATION_v3.md`: what landed, what was ruled "disclose", with pointers.
6. **Register** close-out entry, and the §1 "Open now" header updated: remove "Not adjudicated: cost-push" (now attributed and ruled).
   Keep labour hoarding open unless LB1 landed.

---

## §9 Ledger rows (append to WORKFLOW_STATUS.md under "Phase MW")

| row | what | battery |
|---|---|---|
| MW0.1 | folder, ledger, register §1.-701 | — |
| MW0.2 | baseline read | — |
| MW0.3 | rulings R-MW1..R-MW4 | — |
| MW1.1 | summariser trough/peak/lead lobe | — |
| MW1.2 | `neerfix` variants + probe re-run + map column | — |
| MW1.3 | overlays + README rewrite | — |
| MW1.4 | register correction of §1.-699 | — |
| MW1.5 | DISCLOSURES + example reports | guards |
| MW1.6 | F9 re-measure (text only) | — |
| MW2.1 | UC Tier 0 (a)–(d) + class read | — |
| MW2.2 | consumption attribution | — |
| MW2.3 | labour decomposition + IV audit | — |
| MW3.1 | UC1 decision applied | — |
| MW3.2 | LB1 / CS1 rulings | — |
| MW4.1 | UC1 build + mini | mini |
| MW4.2 | phase battery MW4A + adjudication | fast |
| MW5.1–2 | LB1 build / battery (or RULED: disclose) | mini, fast |
| MW6.1–2 | CS1 build / battery (or RULED: disclose) | mini, fast |
| MW7.1 | record battery + comparator re-run | fast |
| MW7.2 | hand acts, DISCLOSURES, sweep 26/26 | guards |
| MW7.3 | declaration Amendment 7 + register close-out | — |

---

## §10 Risks, named in advance

- **The nominal-rate pin may not converge in the forward regimes** (MW1.2). R0 needed 47 iterations at a 0.8 step. Fallback: draw the
  forward regimes real-held only, labelled, and say so in the README; never draw a non-converged path.
- **UC1 (c) may improve the cost-push arm and worsen the monetary or productivity arms**, because the user cost also carries their
  investment response. That is why the purpose test has an `eps_i` side condition and D3 decides between candidates.
- **LR3 slow-mode family:** any user-cost change moves the capital path. A NEW LR3 failure outside the family, or beyond 3× tol inside
  it, kills (R96).
- **MW5/MW6 may find no identified lever**, as §1.-594 did. The workflow treats "disclose" as a valid ruled outcome, recorded with the
  measurement that justified it.
- **Staleness:** every number in this file is a pointer to `evidence/origin` or the class table at `a06d580c567d`. The next vintage
  (September quarter, early December) moves them; re-derive before any prereg.
