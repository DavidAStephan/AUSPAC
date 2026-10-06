<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | record battery: L169A (§1.-711) | written: 2026-10-01 -->
# WORKFLOW: investigate the IRF and forecast issues of the dd-form model (phases IR0–IR10)

**What this is.** The implementable workflow for every issue found on 2026-10-01 in two places:
- a read of all 47 comparator overlays (the twin's IRFs against ECB-BASE, ECB-(RE)BASE, ECB-MC and FR-BDF 2019/2026);
- the pseudo-out-of-sample forecast evaluation.

The issue inventory, with evidence and a verification tag per item, is **`FINDINGS.md` in this folder: read it in full first.** This
file says how to investigate each issue, in what order, with which tools, under which rules, and how each one ends: a landing, a
revert, a ruling or a disclosure.

**Invocation for a new session:** *"read and implement research/model_build/programmes/irf_issues_workflow_2026-10-01/WORKFLOW_IRF_ISSUES.md, starting at the
first ledger row (Phase IR) not LANDED/RULED."* `PROMPT_NEXT_SESSION.md` in this folder is the short form.

**The governing question, per issue:** is the twin's response (i) an artefact of the comparison instrument, (ii) a defect in the
model's specification, code or data, (iii) a legitimate model property that differs from the euro-area class for a stated reason
(Australia is a commodity exporter, an inflation targeter with a floating rate, and has a different labour market), or (iv) an
estimated or calibrated outcome that the coefficient policy forbids tuning?

Only (ii) is fixed without a ruling. (i) is fixed in the instrument. (iii) is disclosed. (iv) is disclosed, or goes to the principal
as a specification question. **No issue is "fixed" by moving a magnitude toward a paper's band** (bands are warnings, CLAUDE.md;
"Never impose a stylised fact against a significant estimate").

---

## §0 Ground rules (read every one; they override defaults)

0.1 **Model of record.**
- The model is `dd_twin/` on `3ccc44b8f675` (record L169A, §1.-711; joint `dd_twin/model/consumption_joint.mod`).
- Read values with `python3 dd_twin/aux/model_facts.py <name>`, never by grepping.
- IRFs of record: `dd_twin/probes/class_table_report.txt`.
- The ll reference `archive/au_pac.mod` is FROZEN (Check FZ). Nothing here edits `archive/`.
- Read register entries for rulings only, never for values.

0.2 **Batteries (R97).**
- A mini per LIVE row: `zsh dd_twin/run_mini.sh <label>`, ~10–12 min. It writes no `.done`, and its "healed" list is arms it did not run
  (memory `feedback_mini_heals_are_absent_arms`).
- A phase battery per phase: `zsh dd_twin/run_step_fast.sh <TAG>`, ~60 min.
- The guard sweep: `zsh dd_twin/aux/run_guard_sweep.sh`, must read **27/27** at writing; re-count at IR0.
- A row that changes no compiled number owes no battery.
- Judge a pilot by its log (`PILOT: ABORTED`) and every run by its report token, never by the exit code.
- Prove a re-run by the mtime of the file it wrote or by a stamp only the new code writes (memory `feedback_stale_report_reads_as_pass`).
- Long runs go under `caffeinate -i`. The Mac has 8 GB, so never run two MATLAB batteries at once.

0.3 **Pre-registration and verifier reads.**
- Every LIVE row (one that changes a compiled number) gets `PREREG_<row>.md` before the build.
- `ladder-verifier` read (a) on the prereg plus the git diff before any battery.
- `ladder-verifier` read (b) on the adjudication plus the digest before LAND/REVERT.
- Only NAMED STOPs stop (R129).
- Kill clauses come by reference to `dd_twin/aux/STANDING_CLAUSES.md`: sha `0955470c980d` at writing; re-read the sha at each prereg.

0.4 **Pre-register every shock a change can reach** (memory `feedback_pre_register_every_reachable_shock`):
- the 16 LR arms of the mini;
- the class-table arms;
- the comparator arms the row targets, and every comparator arm in the same family.

A wage or price change reaches every arm; a labour change reaches every arm through the u-gap.

0.5 **Kill clauses D0–D5 unchanged.**
- D2 is a disclosure ratchet.
- Comparator bands are warnings. A result outside a band is re-verified and disclosed, never tuned back into it.
- Gate WALLS block (`check_bk*` SANE magnitudes, BK determinacy, identity residuals, every ratchet pin).

0.6 **Coefficient policy.**
- Impose theory targets, estimate speeds, calibrate only what is unidentified, and say so.
- Never impose against a significant estimate.
- A specification fix (a definition that is wrong) is not a calibration and needs no estimate. It needs an algebraic argument plus a
  reference convention (ECB-MC code appendix, FR-BDF wp736/WP1044; memory `reference_*`).

0.7 **Results are never re-judged.**
- Every purpose test and bar is fixed by a ruling BEFORE the measurement it governs, and calibrated on its control arm (memory
  `feedback_calibrate_a_bar_on_its_control`).
- **Predict nothing from one equation**: algebra chooses WHAT to measure, never the outcome (memory
  `feedback_predict_nothing_from_one_equation`).
- Read every D-row before adjudicating (`feedback_read_every_d_row`).
- Two horizons read at the same calendar quarter are the only test of a terminal effect (`feedback_monotone_decay_does_not_rule_out_terminal`).

0.8 **Closed items: never re-litigated** (CLAUDE.md, register §5):
- `theta_cost = 0`, `lambda_hyst = 0`, `kappa_nfa = 0`, `beta_s_tot = 0.0003`, `lambda_rw_lvl = 0.055`, `b_fill_n = 0`,
  `a_to_stamp = 1.50`;
- the imposed +1 PV restriction;
- **the insulated belief VAR** (relevant to M11);
- the hand-rolled m=1 MCE recursion;
- **`alpha_c_r = 0` is load-bearing** (relevant to M5, M6).

Also closed by ruling (cite, never re-argue):
- world demand at about half the class: §1.-544, §1.-495, DISCLOSURES line 12 (M8 investigates only the IMPACT TIMING);
- the launch u-gap swing: R145 outcome (a), §1.-690 (F1 investigates the HISTORICAL launch dive, which is a new measurement — say so);
- the Baumol drift: R110;
- beliefs partnered on the rate and the exchange rate only: §1.-671;
- the ~30 q half-life: §1.-613;
- CS1 not built: R155;
- LB1 landed: R153.

A diagnosis may MEASURE a closed item's consequence. A fix that would reopen one goes to the principal with an explicit
"this reopens X" line, never silently.

0.9 **Diagnose in R0 first.** R0 runs in seconds: dump every variable. Take MCE/HY only for the arms and rows the R0 diagnosis names
(memory `feedback_diagnose_in_the_fast_regime_first`). Several findings are forward-regime-only (M3, M10): those start in MCE, at the
smallest horizon that shows the effect.

0.10 **Scratch discipline.**
- Diagnosis never edits the tree. Parameter switches are set post-compile on `M_.params`: the `R0D_SET` / `TWIN_G_TYPED` idiom of
  `dd_twin/probes/r0_supply_diag.m` and `n22a_channel_switches.m`.
- Equation edits go in a scratch clone; the forecast evaluation's `tools/run_origin.sh` shows the clone pattern.
- ⚠ Editing a target's FORM in the generated joint `.mod` keeps the block's estimated constant. Such tests are invalid. Form changes go
  through the block `.mod`/`.m` and the pilot (memory `feedback_dynare_aggregate_brackets_and_masked_newton` item 3).
- Apply scripts resolved from `__file__` write where their path points. In a clone, run the clone's copy
  (`feedback_apply_script_clone_path`).

0.11 **Ledger, register, commits.**
- New ledger block **"Phase IR"** in `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md`, row ids `IR<phase>.<n>`.
- Check O S1 requires every row id to be mentioned in `SYNTHESIS_AND_WORKFLOW.md` §7 onward. Add **ADDENDUM A54** there at IR0.1, listing
  every row id below. Supersede the addendum's list if a row is added later.
- Register entries continue from **§1.-718**.
- Never commit, push, branch or stash unless the principal asks; then commit on the current branch.
- New tracked `*.txt` outside `research/` need `git add -f`. `research/**` is tracked by `.gitignore` `!research/**`, including logs.

0.12 **Evidence discipline.**
- Mark every claim `[stated]` / `[inferred]` / `[assumed-absent]`.
- Describe what a run printed, not what it should have printed (`feedback_describe_what_the_run_printed`).
- Every number in a memo is a pointer to the artefact that produced it.
- New documents open with `python3 dd_twin/aux/model_facts.py --stamp`.

---

## §1 Phase map and order

| phase | content | model change? | battery |
|---|---|---|---|
| **IR0** | setup, ledger, tools, independent re-verification of every R/I finding, triage | no | none (guard sweep) |
| **IR1** | comparison-instrument fixes C1–C6 and the comparator re-run; re-score which M findings survive | no (probe, README, map) | none |
| **IR2** | Tier-0 diagnosis, scratch only, per cluster (A nominal, B labour, C real persistence, D open economy/energy, E accounting/data, F numerics/tools) | no | none |
| **IR3** | rulings on IR2's candidate menus; every decision rule fixed before the build it governs | no | none |
| **IR4** | data and tool defects (F4 AU_IG timing, F5 conditioning loop, F2 solver fallback, F3 REST_DEM launch, F7 gate) | yes (F4, F3); tools | mini/phase as owed |
| **IR5** | cluster A fixes: the nominal block (M1, M2, M3, M16, M11) | if ruled | mini per row, phase battery |
| **IR6** | cluster B fixes: labour (M7, F1) | if ruled | mini per row, phase battery |
| **IR7** | cluster C fixes: real-side persistence (M6, M10, M15) | if ruled | mini per row, phase battery |
| **IR8** | cluster D fixes: open economy and energy (M4, M5, M8, M9, M14) | if ruled | mini per row, phase battery |
| **IR9** | cluster E: accounting (M12, M13, F8, F9) | if ruled | as owed |
| **IR10** | close-out: record battery, class table, comparator re-run, forecast-evaluation re-check, DISCLOSURES, README, register, memory | — | record battery |

**Why this order.**
- IR1 comes before any model diagnosis. C1 (the nominal pin) and C2 (the fiscal rule) contaminate M17 and M18 and part of M6/M7, and
  C3 changes the size of every markup and productivity comparison. Diagnosing a model defect through a broken instrument is how the
  2026-09-29 cost-push "sign split" was mis-filed (F1 of the MW programme).
- IR4's data fix F4 comes before the behavioural fixes. It changes the record's history, so every later row is measured on the
  corrected data.
- Cluster A comes first among the behavioural clusters. Its two HIGH findings (M1, M2) bias every scenario that involves wages, prices
  or rates, and its mechanisms (the wage-gap netting, the PPP anchor) are upstream of M7 and F1.

**Stop and report** to the principal at the end of each phase, with a register entry for that phase. Under the principal's standing
instruction (memory `feedback_run_scripts_myself`, `feedback_autonomous_ladder_provisional_rulings`), proceed without waiting EXCEPT
where a row needs a ruling (IR3). Take rulings with `AskUserQuestion`, a recommended option first, and record each answer verbatim.

---

## §2 Phase IR0 — setup, tools, re-verification (no model change)

**IR0.1 Folder, ledger, register opening.**
- Create `evidence/` here.
- Add the "Phase IR" block to `WORKFLOW_STATUS.md` with every row id of this file, all OPEN.
- Add ADDENDUM A54 to `SYNTHESIS_AND_WORKFLOW.md`.
- Open register §1.-718: "IR programme opened", pointing at FINDINGS.md and this file.
- Run the guard sweep and record the count; Check O must PASS after the ledger edit.

**IR0.2 Baseline read on the record.**
- `python3 dd_twin/aux/model_facts.py --check` must print FRESH on `3ccc44b8f675`. If the model has moved since this file was written, stop
  and re-stamp: every R number in FINDINGS is then a pointer only.
- Confirm `research/comparators/comparator_overlays_2026-09-29/auspac_ddform.csv` exists and was written on the record (its arm reports
  `comparator_arms_report_rec169_*.txt` carry mod sha1 `3ccc44b8…`). It is git-ignored. If absent, regenerate with `run_rerun_record.sh`
  (~2–3 h, sequential).

**IR0.3 Tools to build** (research-side, under `tools/` here; no dd_twin edit):

1. **`ir_paths.py`**: a MATLAB-free reader of `auspac_ddform.csv` returning one arm × regime × variable × unit path. It REFUSES an
   ambiguous lookup (two units at one horizon, the `inflation_cpi` trap).
   - `ir_paths.py lobes` prints lead lobe, trough, peak, sign changes and the h = 40/99 value per variable.
   - Use it for every re-verification.

2. **`ir_probe.m`**: the channel-attribution probe. It runs ONE comparator arm (reuse `comparator_arms_probe.m`'s `mk(...)` definitions
   by calling it with `COMPARM_ONLY` / `COMPARM_REGIMES`), or a class-table arm (`dd_twin/parity/shock_defs.m`).
   - It takes post-compile parameter switches from an env var `IRP_SET='name=value,...'`, reset before every variant.
   - It dumps EVERY endogenous variable's deviation path (shocked minus no-shock under the same switches) to CSV, 100 quarters, R0 by
     default.
   - It writes a stamp line with the mod sha1 and the switch set.
   - Model it on `dd_twin/probes/r0_supply_diag.m` (R0D_SET) and `n22a_channel_switches.m`.
   - Add a `COMPARM_SET` hook to `comparator_arms_probe.m` only if that is simpler. That is a probe edit (research-side), allowed.

3. **`ir_terms.py`**: the equation-term decomposition. For a named equation (the `[name='…']` tags in `consumption_joint.mod`), split the
   right-hand side into its top-level additive terms and evaluate each term on the shocked and on the no-shock paths from `ir_probe`'s
   dump (lags by shifting). It prints each term's deviation contribution by quarter, plus the residual (LHS − Σ terms; must be ~0).
   - This is the main attribution instrument for every M finding.
   - Read the equations from `dd_twin/model/consumption_joint/model/json/modfile.json` if present; else parse the `.mod`.
   - CONTROL: on the class-table eps_i arm, the AU_I_GAP equation's terms must sum to the simulated path to 1e-9.

4. **The Newton-unmasking shim** for diagnosis only: `dynamic_backward_model_for_simulation.m` forwarding to
   `backward_model.dynamic_model(z, dynamic_resid, dynamic_g1, ylag, x, params, steady_state, rv, cv, cp)`. It lives in a scratch path
   and never on the production path.

**IR0.4 Re-verify every R and I item of FINDINGS.md**, one line each, into `evidence/ir0/reverify.md`:
- the number re-derived with `ir_paths.py` (arm, regime, variable, unit, horizon);
- the reviewer's number;
- MATCH or DIFFERS;
- for I items: the code lines cited, read and quoted.

A finding whose number does not reproduce is struck from FINDINGS.md with a dated line, not deleted. Specific checks:
- M11: is the R0 10-year really +1.41 @16 on `mon_100bp_16q_ruleoff`, and on the real-held or the nominal-held arm?
- C3: re-derive ECB-BASE D.9's paper GDP-deflator impact (+1.05) from `research/comparators/comparator_irfs_2026-09-26/ecb_base.csv`, and the
  FR-BDF 2019 long-rate decay (0.33 at h = 5) from `frbdf_2019.csv`.
- C7: re-derive DISCLOSURES line 1's fiscal unemployment numbers from the class table (its conditioning) and say which is current.
- M5: grep every reader of `AU_P_FUEL_*` and `AU_P_OIL_*` and confirm the fuel shock reaches no export-price equation.

**IR0.5 Triage table** `evidence/ir0/triage.md`. Per finding: cluster, kind (instrument / model / data / tool / disclosure), severity
after re-verification, dependency (e.g. "re-measure after C1"), and the IR2 protocol it gets.

**IR0.6 Rulings taken up front** (AskUserQuestion, before IR1; record each verbatim in `DECISIONS_IR_<date>.md` and the register):
- **R-IR1, instrument scope:** may the comparator probe's conditioning change (C1 pin release, C2 fiscal-rule hold, C3 re-sizing) and
  the overlays be regenerated? This changes no model number. Recommended: yes.
- **R-IR2, the reference convention for "held" exchange rates:** hold the nominal rate only over the paper's shock window and release it
  afterwards (C1 option a); or hold it for the whole horizon and report the real gap's build-up as a disclosed limit (option b); or
  both, drawn side by side (option c). Recommended: (c) for one cycle, then pick.
- **R-IR3, priorities:** confirm the cluster order A → B → C → D → E, or reorder.
- **R-IR4, the purpose bar for "wrong sign" findings** (M1, M5): a fix lands only if the sign is restored on the target arm in every
  regime AND no class-table D3 cell flips (D3 unchanged). Magnitudes are not a landing criterion. Recommended: yes.

**IR0 deliverables:**
- the ledger block and A54 (Check O PASS);
- the tools with their controls passing;
- `evidence/ir0/reverify.md` and `triage.md`;
- the rulings file;
- register §1.-718.

---

## §3 Phase IR1 — comparison-instrument fixes (no model change; the overlays are research artefacts)

Every IR1 row ends RULED (instrument). It changes `comparator_arms_probe.m`, `twin_arm_map.csv`, `overlay_irfs.py`,
`summarise_overlays.py` and the README in `research/comparators/comparator_overlays_2026-09-29/`, never `dd_twin/`. Keep the as-is outputs (rename
`auspac_ddform.csv` → `auspac_ddform_L169A_asis.csv`, and `overlays/` → `overlays_L169A_asis/`) so every change is diffable.

**IR1.1 C1, release the nominal pin.**
- Implement R-IR2's choice. For option (a) the pin path is iterated over the paper's stated hold window only (from `twin_arm_map.csv`
  `fx_held`; FR-BDF non-monetary figures "unchanged NEER" over their 0–20 q display); afterwards the residual follows its own law.
- Control 1: inside the window the nominal rate is still pinned to ≤ 1e-6 (the `NEERTOL` of today).
- Control 2: on `fx_10pct_8q_ruleoff_neer` the real gap at h = 99 must fall from +11.04 toward the real-held arm's value. Print both.
- Re-derive M18 and the C1 cases (world demand −4.4, cost-push +0.25) under the new pin, and record which survive.

**IR1.2 C2, hold the fiscal rule where the paper does.**
- Add a variant `rulefix_fiscfix_fxfix` (and `_neerfix`) that also zeroes the tax and transfer stabilisers' feedback coefficients.
  Find each in `consumption_joint.mod`: `AU_TAU_G_GAP`'s `au_tauG_ygap`, `au_rho_stab_*`, `au_kappa_wG_stab`; `AU_TR_H_*`'s
  `au_alpha_tr_tauG`, `au_alpha_tr_u`; the CIT and other `fisc_*` rules.
- List every coefficient zeroed, with file:line, in the README.
- Control: with all of them zeroed, the government-revenue gap and transfers must not respond to the output gap. Print max |Δ| over
  h ≤ 40.
- Re-run ECB-MC Fig 13 (and every ECB-MC elasticity arm), then re-measure M17. Is consumption still negative? Prices still falling with a
  positive gap?
- Fix the README variants table: say exactly what each variant holds.

**IR1.3 C3, re-size the shocks to the papers' own normalisation.**
- ECB-BASE D.9: scale the markup arm so GDP-deflator inflation at h0 equals the paper's (+1.05 pp ann.), or so the VA price moves by the
  paper's stated amount. State which and why, from the paper text, and the realised size read back off the path. M12 explains why the
  two differ.
- ECB-(RE)BASE Figs 8–9: scale `AU_EFF_L` so potential rises 1 % on impact, as the paper does. Read the paper's sentence and cite the
  page. Fix `twin_arm_map.csv`'s "potential +1 %" claim.
- FR-BDF 2019 term premium: set the decay to the paper's measured long-rate decay (re-derived in IR0.4), and record the before/after
  GDP ratio.
- Every arm prints its realised shock size (it already does for most). The report lists realised against target per arm.

**IR1.4 C4, variable definitions.**
- Rename the CSV variables to what they are: `real_wage` → `wage_to_productivity`; `real_exchange_rate` → `rer_gap_plus_bar`.
- ADD true objects:
  - a price-deflated real exchange rate (nominal `AU_E_L` adjusted by relative prices, defined from the model's own
    `AU_PCM_AUD_L` / `AU_PQ_NM_CYC` or the CPI; state the definition);
  - a real consumption wage (`AU_W` / CPI);
  - a NOMINAL trade balance / GDP from the model's nominal export/import values if it carries them (`AU_TBN_GDP` in the sector layer).
- `overlay_irfs.py` draws the like-for-like object against the paper. The old one is drawn only where no like-for-like exists, labelled
  "different object".

**IR1.5 C5, display.**
- Extend the ECB-MC panels to h = 40, marking the paper's window, so post-shock dynamics are visible.
- Draw R0 on top, or offset its marker, when it equals HY.
- Redraw FR-BDF 6.3.1 with the GDP responses and the R0/HY/MCE colour key.
- Stop truncating subtitles.
- Mark nominal-held panels "held by construction".
- For ECB-BASE D.8, add an FX-exogenous variant (`fxfix_neer`), since the paper holds its external block exogenous. Re-derive
  DISCLOSURES line 12's "half" on it and report both.
- Fix the "sustained" G drift: define the path so G is held at its target share in every regime.

**IR1.6 C6, README.**
- Rewrite the oil paragraph: no export-price channel exists; M5 is open.
- Fix the ECB-MC Fig 11 numbers; correct the "fiscal rule held" claim, now implemented (IR1.2).
- Attribute the world-demand nominal-held GDP correctly (after IR1.1).
- Add the FX-shock non-reversion statement (or its disappearance after IR1.1).
- Mark every superseded sentence `[superseded]`; do not delete history.

**IR1.7 Re-run and re-score.**
- Run `run_rerun_record.sh` (all arms, R0 then MCE then HY, sequential, `caffeinate`, ~2–3 h; `PF_SETUP_CACHE=1`), then `merge_batches.py`,
  `summarise_overlays.py`, `overlay_irfs.py`.
- Every arm × regime cell must print a solver residual ≤ 1e-10 and its route.
- Then re-derive EVERY M finding with `ir_paths.py` on the new CSV and mark each one SURVIVES / GONE (instrument) / CHANGED (new numbers)
  in `evidence/ir1/rescore.md`.
- Only SURVIVES and CHANGED findings go to IR2.

**IR1 deliverables:** the as-is archive; the probe and drawing diffs; the re-run reports; `rescore.md`; register §1.-719.

---

## §4 Phase IR2 — Tier-0 diagnosis (scratch only; measures and fixes nothing)

**General protocol for every M row** (`evidence/ir2/<row>/`):

1. **Re-state the finding** on the IR1 instrument: arm, regime, variable, the number, `ir_paths.py` output.
2. **Read the equations** on the path. Quote file:line for each equation the response passes through. Write the algebra that says which
   terms CAN produce the effect: this chooses what to measure, never the outcome.
3. **Term decomposition** with `ir_terms.py` on the arm in R0 (then the named forward regime). Record which terms carry the effect, by
   quarter.
4. **Channel switches** with `ir_probe.m` and `IRP_SET` (post-compile parameter zeroing, reset per variant):
   - one switch per hypothesis;
   - every switch also run on a CONTROL arm whose response is not in question (named per row), so an effect on the control is visible;
   - report the target statistic under each switch, side by side.
5. **Scratch equation edits** only where a hypothesis is a definition (e.g. M1's productivity netting).
   - Edit the BLOCK `.mod` in a scratch clone and run the pilot there, not the generated joint (§0.10).
   - Report the target statistic and the class-table D3 cells on the scratch model (a scratch class-table run is ~15 min in R0 with
     `TWIN_SCRATCH` conventions, if one exists; otherwise the comparator arm plus the class-table R0 arms via `ir_probe.m`).
6. **Reference convention.** How do ECB-MC and FR-BDF write the equivalent equation?
   - Sources: memory `reference_ecbmc_code_appendix`, `reference_wp736`; `research/` notes on ECB-MC; the archived ll model's equation
     `archive/au_pac.mod` (read-only).
   - Did the ll model (frozen reference) show the same response? Use `dd_twin/ported/CURRENT_IRF_PINS.txt` and its archived arms. If the
     reference had it too, it is INHERITED.
7. **Candidate menu** for IR3. For each candidate: what changes, the theory basis, whether it is a specification fix / estimate /
   calibration, the closed items it touches, the arms it reaches (§0.4), and the measured effect on the target and control arms from
   steps 4–5.
8. **Memo** `ROW_<id>.md`: finding, equations, decomposition, switches, scratch results, reference convention, menu, recommendation.
   Mark every claim. No register value claims.

### Cluster A — the nominal block (do first)

**IR2.A1 M1, productivity raises inflation.**
- Arms:
  - `prod_1pct_sustained_fxfix` (and `_neer`, `prod_1pct_phased_ruleoff`, `prod_1pct_ant20_fxfix`);
  - the class-table permanent productivity arm (`eps_eff_bar`, `dd_twin/parity/shock_defs.m`).
- Control arm: `costpush_025_endo`, or the class-table eps_i arm. Its CPI path must not move under the M1 switches beyond the switch's
  direct effect.
- Equations: `AU_PIW_GAP` (`:2570`), `AU_PROD_LAB` (`:3017`), the price host `AU_PQ_NM` (`:2560`: ECM to `AU_PQ_TARGET(-1)`, `pe_pq_o`,
  `pe_pq_hat`, `AU_PIW_GAP·au_pq_ulc_sr/100`, `au_pq_rer`, `au_pq_ygap_sr`, `au_pq_uck_sr`), the wage host(s) `AU_W` / `AU_PI_W_*`, the
  CPI aggregation, `AU_PQ_TARGET`.
- Decompose `AU_PQ_NM`'s growth into its terms over h = 0..20 on the prod arm.
- Switches:
  - (s1) `au_pq_ulc_sr = 0`;
  - (s2) the wage equation's productivity pass-through speed (find its name);
  - (s3) `au_pq_rer = 0`;
  - (s4) the target's ULC component, where a parameter exists.
- Scratch definition test (s5): `AU_PIW_GAP` with TREND productivity growth in place of ΔAU_PROD_LAB, i.e. the trend drift
  `au_g_*`-consistent constant. Equivalently, add `+ 100·(ΔAU_PROD_LAB − trend)` back so a level step in productivity does not enter
  as a one-quarter wage-growth gap. Report the CPI path, the price LEVEL at h = 40/99, and the class-table D3 cells.
- Question to answer explicitly: after a +1 % productivity level step, should the twin's price LEVEL return to baseline (ULC returns),
  stay lower, or drift? What do the papers' price LEVEL panels show? (FR-BDF 5.2.7 carries one.)
- Reference: how ECB-MC's wage/price block nets productivity. Is the ULC gap measured against trend productivity?

**IR2.A2 M2, monetary inflation boom-bust and price-level round trip.**
- Arms: `mon_100bp`, `mon_m100bp`, `mon_100bp_fxfix(_neer)`, the class-table eps_i.
- Control: a non-monetary arm, e.g. `cons_1pctgdp_fxfix`.
- Equations:
  - `AU_E_L`'s PPP correction (λ_ppp ≈ 0.094/q, see DISCLOSURES 14);
  - `AU_PCM_AUD_L`, `AU_PQ_NM_CYC`;
  - the price host (as A1);
  - the Taylor rule `AU_I_GAP` (persistence `au_taylor_rho`, inflation and u-gap terms);
  - the wage host;
  - `AU_PI_AU` (CPI) aggregation.
- Decompose CPI and `AU_PQ_NM` over h = 0..40, and the policy rate's terms over h = 15..30 (why it re-tightens).
- Switches:
  - (s1) λ_ppp = 0 (does the price-level round trip vanish?);
  - (s2) the rule's inflation term;
  - (s3) the LB1 employment lag via `au_n_pac_L1` at its pre-LB1 value 0.557 (§1.-710) — a MEASUREMENT of the lag's role, not a proposal
    to revert LB1;
  - (s4) `au_pq_rer`.
- Compare with the archived reference (`CURRENT_IRF_PINS.txt` eps_i CPI path) and with R77 (§1.-513: the cost-push overshoot's
  attribution).
- State whether the round trip is a price-LEVEL target property of the PPP law. If so, is a full return of the price level to baseline
  what an inflation-targeting model should produce? FR-BDF's does not: hybrid +0.57 @25.

**IR2.A3 M3, the forward-regime exchange rate: no impact jump, and depreciation with a positive rate gap.**
- Arms: `mon_100bp` in MCE and HY; FR-BDF 6.2.5 easing.
- Equations: the `AU_S_GAP` law (`au_s_rho`, `au_s_uip`, `au_s_tot`, `au_s_pi`, `au_s_nfa`), its belief partner (`res_bs_s_gap`), how the
  MCE variant writes UIP (`dd_twin/model/build_joint_mce.m`), and the NFA leg.
- Decompose `AU_S_GAP` in MCE over h = 0..40.
- Switches:
  - (s1) `au_s_rho` → 0 (counterfactual switch);
  - (s2) `au_s_nfa` → 0 (counterfactual switch);
  - (s3) `au_s_tot` → 0 (counterfactual switch).
- Question: does an undamped UIP (ρ = 0) produce the papers' impact jump, and what holds it back in the record?
- Note the MW programme's R149 work on the nominal pin, and DISCLOSURES 14.

**IR2.A4 M16, the rule reacts a quarter late.**
- Read the Taylor rule's timing (lagged vs contemporaneous inflation and u-gap terms). Compare with FR-BDF's and ECB-BASE's rule timing.
- Measure on the investment and consumption demand arms. One equation read plus one switch (contemporaneous terms on a scratch clone)
  is enough to classify it as a design choice or a defect.

**IR2.A5 M11, R0 long-rate anomalies.**
- Arm: `mon_100bp_16q_ruleoff` R0. Equations: the R0 term structure `AU_I10Y_GAP` and its belief-VAR expectation.
- ⚠ The insulated belief VAR is a CLOSED item: this row MEASURES why the 10-year exceeds a held short rate. Is it the VAR's persistence
  under an exogenous hold, or the expectations-hypothesis weights `au_taylor_rho`-based (financial.m)?
- Any fix that reopens the closed item goes to the principal with "this reopens the insulated belief VAR".
- Also measure the one-quarter impact lag and the Q30 sign flip on eps_i R0.

### Cluster B — labour

**IR2.B1 M7, two-lobed labour paths across shocks.**
- Arms:
  - cost-push 5.2.6;
  - productivity Fig 8;
  - `inv_1pctgdp_fxfix`;
  - `fisc_1pct_rho09_ruleoff`;
  - `tp_100bp_rho091_ruleoff`;
  - `mon_100bp`;
  - the class-table eps_s arm (DISCLOSURES 16's reference case).
- Equations:
  - the market employment host `AU_N_MKT` (`:2531`: ECM `au_ecm_pac_n`, `au_n_pac_L1` 0.793, `AU_DLN_N2` lags, `pe_n_o`, `pe_n_hat`,
    `au_n_ygap_sr`, `au_n_dy·Δlog AU_Q_NM`);
  - the government employment link;
  - the u-gap identity.
- Decompose `AU_N_MKT` growth by term on every arm.
- Switches:
  - (s1) `au_n_pac_L1` at 0.557 (pre-LB1 measurement);
  - (s2) `au_n_dy` at its full-sample estimate 0.482;
  - (s3) `au_ecm_pac_n` ±.
- Question: is the second lobe a property of the estimated employment dynamics on every shock, i.e. one disclosure line rather than six?
  Or is it shock-specific?
- If it is the LB1 lag on every shock, the ruling (IR3) is a disclosure widening plus, optionally, an estimation question for the
  principal (R153 landed LB1 knowing the trade-off).

**IR2.B2 F1, the historical unemployment launch dive.**
- Material: `research/forecasting/forecast_evaluation_2026-10-01/runs/exante/T0/<origin>/paths.csv` (T0 = record model; fastest) and `T2/`.
- Pick 6 origins:
  - 2010Q1 (dive −1.3 pp @1);
  - 2013Q2;
  - 2015Q4;
  - 2017Q4;
  - 2023Q1, a T0 solver failure; use 2023Q2;
  - 2026Q2 (the record, a RISE).

Run `twin_baseline` with `TWIN_LAUNCH=<origin>` (the evaluation's inert switch) in a scratch clone and decompose the first 4 quarters of
`AU_U_GAP` and `AU_N_MKT`:
- (i) launch state shifts: `nadd`, `tgtshift`, `rwshift`, `pqshift`, `nmshift` — print each, and switch each off with its env var:
  `TWIN_REBASE_TGTSHIFT=0`, `TWIN_REBASE_RWSHIFT=0`, `TWIN_REBASE_NADD=0` (via `TWIN_REBASE_NADD` env), `TWIN_REBASE_YGAP=0`;
- (ii) the employment host's launch distance D_n and its ECM pull;
- (iii) `res_carry='none'` as the pure-model control;
- (iv) the reconstituted-AU_U construction: compare `AU_U` and `AU_U_OBS` at the launch.

Then answer:
- Which component produces the dive at historical launches and the rise at 2026Q2?
- Is it the same mechanism with a different sign of the launch distance? (Test: regress the h = 2 change on D_n across the 58 T0 origins
  with `tools/hump.py`'s data. The PREREG §11 test 2 used h = 8.)
- Read with DISCLOSURES 6 and R145 (§1.-690): the launch swing was ruled acceptable at the 2026 launch. This row adds the historical
  evidence that it is a systematic forecast error. Present it as new evidence, not as a re-argument of R145.

### Cluster C — real-side persistence

**IR2.C1 M6, consumption plateau after a monetary shock; permanent gap under sustained G.**
- Arms: `mon_100bp` (h = 40/99) and `fisc_1pct_sustained_fxfix` (h = 99).
- Equations:
  - the consumption host and target `AU_HH_OCOR_TARGET`;
  - `AU_HH_YPOT` (potential income);
  - the NFA and wealth legs;
  - business capital `AU_KB_NM` and potential `AU_YSTAR_L` (CES);
  - the rule.
- Decompose consumption's target by term at h = 20/40/99.
- Switches:
  - (s1) the wealth/NFA legs of the target;
  - (s2) `au_rho_cg` / user-cost terms (row UC1's object);
  - (s3) for G, the rule's u-gap/output-gap weights.
- Two-horizon test: read h = 40 and h = 99 at the same calendar quarter (memory `feedback_monotone_decay_does_not_rule_out_terminal`).
- For sustained G: why is the output gap permanently positive with π ≈ 0? Is potential falling (capital crowded out by a permanently
  higher rate), so the gap cannot close? Report the steady state the twin converges to (`lr_probe`-style, T = 200–400). Is there a
  balanced-growth inconsistency (row N4.1's class, R108, DISCLOSURES 7)?
- HY vs MCE vs the paper's regime ordering on G: decompose HY's weakness.

**IR2.C2 M10, anticipated rate shock.**
- Arm: `mon_100bp_ant20(_neer)` MCE.
- Decompose business investment (user cost, PAC expectation `pe_*` of the investment host, Tobin-Q/financial legs) over h = 0..25.
- Switches: the user cost's 10-year leg; the investment host's PAC expectation weights.
- Is the pre-move a property of a forward-looking user cost reading the announced long rate (legitimate under MCE), and is 3.5–5× the
  papers a magnitude issue (disclose) or a sign of double counting (the MW2.2 finding for consumption: a target term counted directly
  AND through the PAC expectation, `ROW_MW22.md`)?

**IR2.C3 M15, a consumption shock lowers potential.**
- One decomposition of `AU_YSTAR_L` on `cons_1pctgdp_fxfix`. Is it capital via the rate (crowding out), or the labour-supply/hysteresis
  legs? Classify.

### Cluster D — open economy and energy

**IR2.D1 M5, the expansionary fuel shock.**
- Arms: `oil_10pct_8q_ruleoff(_neer)`, `oil_10pct_sustained_fxfix(_neer)`, `oil_10pct_ant20_fxfix`.
- Control: a commodity EXPORT price arm (the class-table eps_pcom or tot arm). There a rise SHOULD raise income; the M5 fix must not
  touch that arm's sign.
- Equations:
  - consumption (real-rate leg, income, the trading-gain term, DISCLOSURES 4);
  - imports `AU_M` (relative price leg);
  - `AU_PI_M_E`, CPI energy;
  - household real income (does an import-price rise lower real disposable income through the CPI deflator?);
  - the rule (off in the 8q arm, so the real rate falls when CPI rises).
- Decompose consumption and imports by term, h = 0..12.
- Switches:
  - (s1) consumption's real-rate leg (`alpha_c_r` is CLOSED at 0 and load-bearing; find which real-rate term exists — MW2.2's ROW_MW22
    names it);
  - (s2) the import relative-price coefficient.
- Question: does the twin have ANY channel by which an import-price rise lowers real income and consumption? Paper: −0.17..−0.26 in the
  long run; twin ≈ 0.
- If not, that is a specification gap: the household income deflator and the terms-of-trade trading gain must count an import-price
  LOSS symmetrically with DISCLOSURES 4's export gain.

**IR2.D2 M4, no FX channel for a term-premium shock.**
- Arm: `tp_100bp_rho06` (ECB-BASE D.7) all regimes. Read the `AU_S_GAP` law: does UIP read the short rate only?
- Is a term-premium shock's FX response in ECB-BASE driven by its long-rate UIP or by a risk premium? Cite the paper.
- Classify: legitimate design (Australia's FX reads the cash rate) with a disclosure; or a missing channel. Check register X4b (open) for
  overlap. Do not duplicate X4b's work: read it first.

**IR2.D3 M8, world-demand impact timing.**
- Read the export host: is world demand lagged, and is it in the ECM target only? Compare ECB-BASE's and FR-BDF's export equations
  (contemporaneous foreign demand elasticity).
- One switch or scratch edit adding a contemporaneous term at the estimated elasticity. That is an estimation question: can the AU data
  identify a contemporaneous elasticity? Use the exports block's own estimator.
- ⚠ The half-delivery is ruled (DISCLOSURES 12). This row is the TIMING only.

**IR2.D4 M9 and M14, dwelling and investment swings on price shocks.**
- Arms: `oil_10pct_8q_ruleoff`; `costpush_1pct_ruleoff(_neer)`.
- Decompose `AU_IH` and `AU_IB_NM`:
  - the dwelling deflator's import-price leg `AU_PI_IH`;
  - the real rate with the rule off;
  - the user cost's capital-gains term (row UC1 smoothed it at 0.975; is this its remaining trace?).

### Cluster E — accounting and data

**IR2.E1 M12, VA price → GDP deflator pass-through; nominal discrepancy.**
- Arm: `costpush_1pct_ruleoff`, one quarter, R0.
- Dump `AU_YEN`, `AU_GDPI_N`, `AU_SD_N`, `AU_TLS_N`, sector `AU_VN_*`, and every price level.
- Test the identity: nominal GDP(E) = Σ nominal expenditure = Σ sector VA + TLS + SD. Where does a +1 % VA price go if the expenditure
  deflators do not move one-for-one? Into `AU_SD_N`?
- Classify:
  - (a) correct by design (expenditure-side deflators follow their own laws, and SD absorbs the gap) — disclose the size;
  - (b) a missing link from the VA price to the expenditure deflators (an IO pass-through that should exist);
  - (c) an accounting bug.
- Also explain the −60..−73 $bn `AU_SD_N` in early truncated builds (forecast evaluation as-built T2 logs), using F8's reference-year
  mechanism. Is `AU_SD_N` an ex-post wedge or a modelled object?

**IR2.E2 M13, fiscal h0/h1 jumps.**
- Decompose the GDP-deflator inflation and consumption at h = 0..2 on `fisc_1pct_rho09_ruleoff`. Likely timing of the G deflator vs
  volume, or a lag mismatch in the consumption host's income leg. Classify.

**IR2.E3 F4, AU_IG timing.**
- Confirm on the raw ABS file (column 115 of `data/abs_rba/abs_5206_vol.csv`, A2304108K) and on the record dbase, for 4 quarters.
- grep EVERY `load_abs_csv_col` call in the repo (`dd_twin/`, `data/`, but not `archive/`, which is frozen) for the same 1-based/0-based
  key mix.
- Design the fix:
  - in `build_dbase.m`, convert the key (`igk − 1`);
  - or fix `load_abs_csv_col` to return the bridge's convention. That changes other callers. Check them all, including `data/` builders
    whose outputs are committed CSVs.
- The fix changes the record's history and every estimate that reads `AU_IG` (the public investment host, the GDP identity's `REST`
  remainder): it is a LIVE row (IR4).

**IR2.E4 F3, `AU_REST_DEM` ≤ 0.**
- What is `AU_REST_DEM` (the remainder after the modelled expenditure components; `build_dbase.m`)? Why is it negative in 2019Q2–2020Q2?
  (Inventories and the statistical discrepancy? Check its definition and data.)
- `twin_baseline.m`'s `restg = 'bgp'` grows it geometrically from its launch level. Options:
  - (a) additive growth (level + trend·GDP);
  - (b) grow its share of GDP;
  - (c) hold it at a window mean when the launch value is ≤ 0.

  Each changes the forecast of record only if the 2026Q2 launch value is affected: it is positive there (+5.256). Design so the
  record is bit-identical (C1-style control).
- Also check the class-table and scenario tools for the same assert.

**IR2.E5 F8 and F9, nominal reference year; residual wedges.**
- F8: production keeps the minimum-gap rule (it is right for the current vintage). Decide whether `build_sector_layer.m` should also
  re-base at the latest complete year in production. It is identical today, so it would be a robustness change.
  - Also: the bridge's "model-law mining and export price LEVELS run far ahead of any plausible data history" line is a model property
    to put in DISCLOSURES, with its numbers.
- F9: from `research/forecasting/forecast_evaluation_2026-10-01/results/decomp*/decomp_contributions.csv` and `twin_baseline`'s `desc.residuals`,
  list the residuals with the largest MEAN over 1997–2018 (in their equation's units).
  - Which are wedges the model does not represent (e.g. §1.-245(7)'s CPI-vs-DFD wedge, carried as `res_AU_PQ_C`), and which are biases
    a spec change could remove?
  - The output is a table, not a fix. It feeds the principal's view of which equations are systematically mis-specified (the CPI
    no-residual path at 6–8 % says the price block's residuals carry a large standing wedge).

### Cluster F — numerics and tools

**IR2.F1 F2, backward-solver fragility in production.**
- Reproduce on the record model at T0 launches 2010Q3, 2011Q1, 2020Q3, 2020Q4 and 2023Q1, with the shim (§2 IR0.3 item 4). Record the
  errorcode and the period.
- Test `solve_algo` 0, 2, 3, 9 and 14 on each. Measure agreement with the default where both converge (C5 of the forecast evaluation:
  4.4e-07).
- Candidates:
  - (a) a production fallback in a wrapper around `simul_backward_model` (default first; on failure retry with 9, then 2), printing
    which solver ran;
  - (b) tighter or looser `dynatol`;
  - (c) a better initial guess (the previous quarter's solution is the default; try the no-shock path's value).

  The fallback must leave every currently-converging simulation bit-identical (it only acts on failure).
- Check every production caller of `simul_backward_model`: `twin_baseline` users, `condition_path.m`, `scenario_run.m`, `optcontrol_run.m`,
  `unconditional_close.m`, `pilot_gate.m`, the class-table probe.

**IR2.F2 F5, the conditioning loop's level step.**
- `dd_twin/scenario/condition_path.m` updates `X(q, j) += e`, which is exact only if the residual enters the conditioned variable
  additively in its units. Design a unit-aware step:
  - (a) a one-step numerical derivative d = ∂var/∂res per (leg, quarter), then step e/d (a secant/Newton). For additive legs d = 1, so
    the existing examples stay to tolerance; prove it on the six example specs and Check SCN;
  - (b) a `log` flag per leg.

  `condition_path_fwd.m` uses a measured Jacobian already (check). Check SCN S1/S5 keep one loop per regime class: the fix goes IN the
  one loop.
- Control: the forecast evaluation's 2010Q1 conditional run (`runs/cond/T2/2010Q1`) must be reproduced by the fixed tool without the
  harness's `log_legs`.

**IR2.F3 F6, the masked Newton error in tooling.**
- Decide whether to ship the shim as a diagnostic helper in `dd_twin/aux/` (OFF the default path; added to the path only by an explicit
  `TWIN_NEWTON_DIAG=1`), so every future failure prints its real message.
- Update memory `feedback_dynare_aggregate_brackets_and_masked_newton`.

**IR2.F4 F7, gate WALL 1 replication 1.0–1.5e-06 on `AU_S_GAP` in post-COVID builds.**
- On the forecast evaluation's kept clones (if still present in the scratchpad; otherwise rebuild one T2 build at 2021Q4 with
  `tools/run_origin.sh`), measure:
  - the replication error of `AU_S_GAP` against its scale;
  - the solver's achieved residual;
  - whether `dynatol.f` (1e-9 absolute) is reachable given `AU_S_GAP`'s magnitude and its equation's terms (the scale-hygiene rule,
    `build_dbase.m` §1.-94 note).
- Classify: tolerance vs scale (a wall definition issue for the principal: never widen a wall without a ruling) or a near-singular law on
  those builds.

**IR2 deliverables:** one `ROW_<id>.md` per row with its evidence folder; `evidence/ir2/SUMMARY.md` (finding → class (i)–(iv) → candidate
menu → recommendation); register §1.-720.

---

## §5 Phase IR3 — rulings (AskUserQuestion, one cluster at a time)

For each cluster, put to the principal:
- the classification of each finding;
- the candidate menu with measured effects (from IR2);
- the recommendation;
- **the decision rule for the build, fixed now**: the target statistic, its bar calibrated on the control arm, the regimes, and the
  kill clauses. E.g. "M1 lands if the CPI y/y on `prod_1pct_sustained_fxfix` has no positive value for h ≤ 12 in R0, HY and MCE, D3
  unchanged, every LR arm passes D0".

Record each answer verbatim in `DECISIONS_IR_<date>.md`, the register (§1.-721…) and the ledger (RULED rows).

Rulings that must explicitly name what they reopen:
- anything touching the insulated belief VAR (M11), `alpha_c_r` (M5/M6), LB1's estimate (M7: R153), CS1 (R155) or world demand's
  half-delivery (M8, DISCLOSURES 12);
- any wall-definition change (F7).

---

## §6 Phases IR4–IR9 — the fix rows (only what IR3 rules)

Every LIVE row follows the same steps:
1. A spec in `rows/ROW_<id>.md`: object read leg by leg, algebra with visible unit bridges, the reachable shocks.
2. `PREREG_<id>.md`: predictions with bands taken from IR2's scratch measurements (not from one equation), controls, kill clauses by
   reference.
3. An apply script `apply_<id>.py`: anchors asserted exactly once, dry-run on a scratch copy with `--root`.
4. Verifier read (a).
5. The pilot, and the C1-style record check if the row claims "inert on the record".
6. A mini.
7. A digest of numbers only.
8. The adjudication, clause by clause, every D-row read.
9. Verifier read (b).
10. LAND or REVERT.
11. Hand acts (§8).
12. A register entry and a ledger row.

The phase battery runs at the end of each phase (`run_step_fast.sh IR<n>`).

**IR4 — data and tools (first; their effects are not behavioural choices):**
- **IR4.1 F4, AU_IG timing fix.** LIVE: history changes. Re-estimate everything that reads it (the pilot does). Pre-register the
  public-investment host's estimates and the D-cells of the fiscal arms.
- **IR4.2 F2, production solver fallback.** Tool row. Prove every currently-converging run bit-identical: the class table, the six
  scenario examples, the forecast of record (C1 harness) and the T0 launches that converge. Prove the five failing T0 launches now
  converge, and that their paths agree with `solve_algo` 9 to ≤ 1e-6.
- **IR4.3 F5, the unit-aware conditioning loop.** Tool row. Check SCN; the six examples to tolerance; the OC examples (optcontrol uses
  the loop).
- **IR4.4 F3, `AU_REST_DEM` launch rule.** LIVE only if it changes the record launch; design it not to (C1 control).
- **IR4.5 F6 shim helper; F7 if ruled.**

**IR5 — cluster A (nominal block)**, rows as ruled: M1 (likely a specification fix to the productivity netting, if IR2.A1 confirms
H1-a), M2, M3, M16, M11.

**IR6 — cluster B (labour)**: M7 (likely a disclosure widening plus an optional estimation question), F1 (depends on IR2.B2: a
launch-convention change in `twin_baseline` is a forecasting-mode ruling, R74/R145's territory).

**IR7 — cluster C**: M6, M10, M15. **IR8 — cluster D**: M5 (likely the import-price income channel), M4, M8, M9, M14. **IR9 — cluster
E**: M12, M13, F8, F9.

Order inside a phase: specification fixes before estimates, and estimates before calibrations. One LIVE row at a time on the record:
never stack two unadjudicated rows.

---

## §7 Phase IR10 — close-out

1. **Record battery** on the final state (`run_step_fast.sh IR-REC`); every D-row read; the class table re-run; the hand acts of the
   §1.-685 recipe for any landing:
   - `check_three_regime.py --repin` and `check_lr_neutrality.py --repin` when owed;
   - README §6.2, RDP dimensions (Check I), the parity record (Check W), the regime table (TT) and the estimates table (RDP-H);
   - the sector probe (SEC);
   - the twin model object export (`export_twin_model_object`);
   - the six DH6 example scenarios plus the seven OC examples (Check SCN);
   - `DISCLOSURES.txt` lines rewritten from the record.
2. **Comparator re-run** on the final record (`run_rerun_record.sh`, the IR1 instrument), overlays redrawn, `SUMMARY_peaks.md` and the
   README regenerated. Then re-derive every FINDINGS.md item: FIXED / DISCLOSED / RULED-AS-PROPERTY / OPEN, in `evidence/ir10/final.md`.
3. **Forecast re-check (reporting only; never a landing criterion, coefficient policy):**
   - re-run the evaluation's T0 tier (`research/forecasting/forecast_evaluation_2026-10-01/tools/run_batch.sh T0`, ~15 min) and score it
     (`tools/score.py --runset <new> --tiers T0`) against the frozen PREREG. Report the change in the unemployment cells and the
     launch-dive means;
   - the full T2 re-run (~5 h) only if the principal asks.
4. **DISCLOSURES.txt.** Every finding classed as a property gets a line, owned by its register entry (Check SCN S2). Each line removed by
   a landing is removed in the same commit as its register entry.
5. **Register entry** for the close-out; **memory** notes (project note and any new feedback lessons); guard sweep PASS.

---

## §8 Ledger rows (Phase IR) — add all at IR0.1, status OPEN

| id | stage |
|---|---|
| IR0.1 | folder, ledger block, A54, register opening |
| IR0.2 | baseline read on the record |
| IR0.3 | tools: ir_paths.py, ir_probe.m, ir_terms.py, Newton shim (controls pass) |
| IR0.4 | re-verification of every R/I finding |
| IR0.5 | triage table |
| IR0.6 | rulings R-IR1..R-IR4 |
| IR1.1 | C1 nominal-pin release |
| IR1.2 | C2 fiscal-rule hold variant |
| IR1.3 | C3 shock re-sizing |
| IR1.4 | C4 variable definitions |
| IR1.5 | C5 display |
| IR1.6 | C6 README |
| IR1.7 | comparator re-run and re-score |
| IR2.A1 | M1 productivity → inflation |
| IR2.A2 | M2 monetary boom-bust |
| IR2.A3 | M3 forward-regime FX |
| IR2.A4 | M16 rule timing |
| IR2.A5 | M11 R0 long rate |
| IR2.B1 | M7 labour lobes |
| IR2.B2 | F1 launch dive |
| IR2.C1 | M6 persistence and the sustained-G gap |
| IR2.C2 | M10 anticipated investment |
| IR2.C3 | M15 potential after a consumption shock |
| IR2.D1 | M5 fuel shock |
| IR2.D2 | M4 term premium and FX |
| IR2.D3 | M8 world-demand timing |
| IR2.D4 | M9 and M14 investment swings |
| IR2.E1 | M12 deflator pass-through and SD |
| IR2.E2 | M13 fiscal jumps |
| IR2.E3 | F4 AU_IG timing |
| IR2.E4 | F3 REST_DEM |
| IR2.E5 | F8 and F9 |
| IR2.F1 | F2 solver |
| IR2.F2 | F5 conditioning loop |
| IR2.F3 | F6 shim |
| IR2.F4 | F7 gate wall |
| IR3.A, IR3.B, IR3.C, IR3.D, IR3.E, IR3.F | rulings per cluster |
| IR4.1–IR4.5 | data and tool rows |
| IR5.n, IR6.n, IR7.n, IR8.n, IR9.n | fix rows as ruled (add when ruled; supersede A54's list) |
| IR10.1 | record battery and hand acts |
| IR10.2 | comparator re-run and final classification |
| IR10.3 | forecast T0 re-check |
| IR10.4 | DISCLOSURES, register, memory |

---

## §9 Traps checklist (each has bitten this project; read before every phase)

- **A crashed run reads as the last run's pass.** Prove freshness by mtime or stamp (`feedback_stale_report_reads_as_pass`).
- **A mini's "healed" list is arms it did not run** (`feedback_mini_heals_are_absent_arms`).
- **Test an estimate against the anchor it replaces**, not only against 0 (`feedback_test_against_the_anchor`).
- **Level vs drift: read the change since Q1**, not the terminal value (`feedback_level_vs_drift_read_the_change`).
- **A guard's file set and graph direction are part of its coverage** (`feedback_guard_file_set_and_graph_direction`). A new probe that
  reads one unit of a two-unit series is the same class of trap (FINDINGS "Units").
- **Dynare masks backward Newton failures**; `[..]` on an `.inc` equation line is read as a tag; generated-`.mod` form edits keep stale
  constants (`feedback_dynare_aggregate_brackets_and_masked_newton`).
- **Apply scripts write where their path points** (`feedback_apply_script_clone_path`).
- **Parallel agents can wipe each other's edits with a checkout** (`feedback_parallel_agents_checkout_and_dbase`). One editing agent per
  file; read-only reviewers in parallel are fine.
- **Delegation licenses nothing closed, landed or already granted** (`feedback_delegation_not_licence_to_reopen`). Grep the OBJECT in the
  register before proposing a fix.
- **The class-table probe's read-only guard runs `git status -- archive`**: never run it with uncommitted changes under `archive/`.
- **`numel` of a Dynare `dates` range is 1**; use `length` (forecast evaluation, 2026-10-01).
- **The comparator CSV's `inflation_cpi` has two units per horizon**; filter on `unit`.

---

## §10 Effort and dependencies

| phase | effort | waits on |
|---|---|---|
| IR0 | ~1 session (tools ~half) | — |
| IR1 | ~1 session + a 2–3 h comparator re-run | IR0.6 rulings |
| IR2 | ~2–3 sessions (A and B first; R0 runs in seconds) | IR1.7 rescore |
| IR3 | short, per cluster | IR2 per cluster |
| IR4 | ~1 session + batteries | IR3.E/F |
| IR5–IR9 | ~1 session per ruled row + a mini each; a ~60 min battery per phase | IR3 per cluster, IR4 landed |
| IR10 | ~1 session + record battery (~60 min) + comparator re-run (2–3 h) + T0 re-check (15 min) | all |

Start: IR0.1. Stop and report at the end of each phase.
