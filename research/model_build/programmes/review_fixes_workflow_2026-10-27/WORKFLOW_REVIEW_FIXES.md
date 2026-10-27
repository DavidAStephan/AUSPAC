<!-- model-sha1: 1f2de835049319e683d21eade28b7355e56961e7 | repo-head: 43ad259 | flags:  | written: 2026-10-27 -->
# Programme RV — working through the 2026-10-27 review (codebase defects + IRFs out of sync with the class)

Source: `research/audits_reviews/codebase_irf_review_2026-10-27/REVIEW.md` (item numbers E1–E8, I1–I15, S1–S6, D1–D9, §3.1 #1–#9 are
its numbering and are not repeated here). Prefix **RV**; ledger Phase RV; register entries `§1.-NNNN [dd-form production] RV.x`.
The record at opening: joint blob 1f2de835 (SPNKL1, Amendment 48). Nothing in this document changes the model; every model change
below is a ROW with its own prereg, Tier 0, control and kill clauses, and lands only through the chain in §1.

**The principle of the programme.** Separate the four kinds of item the review mixes, because they owe different things:
(a) text and guards — no battery (R97: an identical model owes nothing); (b) process and instrument fixes — a re-run of the instrument
they change, no model battery; (c) equation and solver defects — a prereg, a Tier 0 in R0, a clone, the row screen, ONE landing
battery per batch of ≤ 3 rows (R284); (d) model-property gaps against the class — a diagnosis first, then a RULING on build vs disclose,
because most of them are class choices the data dispute (R89) or closed items that a ruling question must carry the old test for.

## 0. Standing rules (carried from programmes RI and SP; CLAUDE.md "Hard rules")

- One MATLAB at a time, `caffeinate -dims`, lid open; judge by report tokens and mtimes, never exit codes; a crashed run reads as the
  last run's walls — prove a re-run by stamp.
- Prereg before any run, with its CONTROL measured on the record (a bar the control fails or already passes measures nothing); predict
  nothing from one equation; pre-register every shock a new read can reach; Tier 0 in the block's own frame and in R0 first.
- Clone chain first (register + `.gitignore` + the whole archive, one commit after apply), then the live chain; on a KILL revert and run
  the record pilot. A battery tag must be UNUSED (`git ls-files auspac/ledger` first).
- Comparator bands warn, walls block. Never impose a stylised fact against a significant estimate; disclose every calibration.
- Closed items are not re-litigated: `theta_cost`, `lambda_hyst`, `kappa_nfa`, `beta_s_tot`, `lambda_rw_lvl`, `b_fill_n`, `a_to_stamp`,
  the +1 PV restriction, the insulated belief VAR, the m=1 MCE recursion, `alpha_c_r=0`; CN1 is PARKED (R207/R209) and stays parked.
  Where a row below touches a closed or reverted object it says so and carries the test that closed it.
- The human commits. Every landing: register entry, ledger row, Amendment N+1 of the declaration, `DISCLOSURES.txt` line if a number
  it prints moved, then the commit.
- Rulings are the principal's; under the standing delegation ("implement any recommendation as you go") a row may land PROVISIONAL
  on a recommended ruling, recorded as such and reversible by a register entry. The §6 table names every ruling this programme needs,
  with the recommendation.

## 1. What a row owes — the lean tiers, and nothing above them (BATTERY_TIERS.md §3/§6/§7, measured minutes)

The batteries that ran 4+ hours were rows that triggered the landing battery, the examples and the comparator per ROW, or a PF leg
run twice on an identical model, or a machine that paged or slept. None of that is allowed here. The rule set, in order:

1. **Key first, always.** `BATTERY_CHECK_ONLY=1 zsh auspac/run_step_fast.sh X` before any tier above T0. An unchanged identity key
   owes NOTHING (R97) — the whole of phase RV0 and the shell-only rows of RV1 run no MATLAB battery at all.
2. **T0 and T1a while building** (R0 only, 20–60 s per arm; `MINI_REGIMES=R0 zsh auspac/run_mini.sh` ≈ 1 min). Every diagnosis in this
   programme is an R0 Tier 0 first; MCE/HY are solved only where the question IS the regime (RV1.3, RV1.4, RV2.5, RV3.1, RV3.6), one
   arm each, in the clone, never a battery.
3. **Tier S row screen once per row, in the clone** (`zsh auspac/run_screen.sh RV<row>S1`, ≈ 30 min with the pilot: pilot + gate,
   recalibration + Check RC, the R0 critical-response panel against the record, the R0 LR mini, the PF gates ALONE + Check MF). It does
   NOT run the MCE/HY class table, the MCE/HY exhibits, phase0/phase2, LR in MCE/HY, or any example — its token says so. **No clone PF
   leg and no clone mini on top of it** (the two duplications DESIGN_LEAN_ROW_SCREEN.md measured, 30 + 5 min per row, gone).
4. **A reduced screen for rows that cannot move dynamics** (RV2.4's reporting forms, RV2.6's deletions, RV1.2's assert): S1 pilot + S3
   recalibration + S4 R0 panel only (≈ 15 min); the token names the two legs not run. The R0 panel's null (every cell byte-identical)
   is the row's whole evidence, and the batch landing runs every wall anyway.
5. **ONE landing battery per BATCH of ≤ 3 screened rows** (R284): `zsh auspac/run_step_fast.sh RV<batch>L1`, 42–53 min, overnight or
   at lunch, with the landing example set (≈ 14 min, bands none) and the comparator SENTINEL (8 arms × 3 regimes, ≈ 25 min) — never the
   PHASE examples (140 min) or the full comparator (120–180 min), which run once, at the RV4 close. A batch is landed in the evening and
   read in the morning; nobody waits on it.
6. **Live chain = apply + pilot + export + recalibration (≈ 9 min) and the live blob must equal the clone's**; the live chain never
   re-runs the screen.
7. **T3 exactly once**, at the RV4 close (T2 + the 13 examples + the full comparator re-run + the record tier), 5–6 h overnight. If a
   RV3 build lands later it gets its own batch landing (T2 + sentinel), not another T3, until the programme's single close.
8. **The machine.** 8 GB, pages at 2T = 400. Before any T2: quit everything else, `sysctl vm.swapusage` in the log, `caffeinate -dims`, lid
   open. A tier running past 2× its measured budget is paging or asleep, not solving: read `pmset -g log` and the swap line, kill it,
   restart it alone. Never two MATLABs. The mini's "healed" list is the arms it did NOT run.
9. **No `.done` below T2; a tag is unused (`git ls-files auspac/ledger`) before it is typed.**

| tier | command | measured | used in this programme for |
|---|---|---|---|
| T0 | `zsh auspac/run_r0_diag.sh`, scratch probes on `M_.params` | 20–60 s per arm | every diagnosis (RV1.6, RV2.x prereg controls, RV3.1–3.7) |
| T1a | `MINI_REGIMES=R0 zsh auspac/run_mini.sh <label>` | ≈ 1 min | each build iteration of a RV2 row |
| one forward solve | `pf_exhibit_setup` + one arm, or `hyb_*` one arm, in the clone | 3–6 min | RV1.3 wedge, RV2.5 Tier 0s, RV3.1 kill clauses, RV3.6 |
| Tier S | `zsh auspac/run_screen.sh <label>` (full or reduced) | 30 / 15 min | once per RV2 row and per RV1 code row |
| T2 | `zsh auspac/run_step_fast.sh <TAG>` + landing examples + sentinel | 42–53 + 14 + 25 min | once per batch (RV1L1, RV2AL1, RV2BL1, RV2CL1, a RV3 build batch) |
| T3 | T2 + all examples + full comparator + record tier | 5–6 h overnight | once, RV4 |

## 2. Phase RV0 — text, guards and instruments (no model change; one commit; day 1)

> **Execution notes (2026-10-27 night, §1.-1049).** (1) RV0 was split by the battery identity key: every edit to a file OUTSIDE the key
> (docs, guards, register, disclosures, shell runners, generated `blocks/*.inc` comments) landed in the RV0 commit with no battery; the
> text edits INSIDE keyed files (block labels and provenance tags, `fiscal.mod` duplicates, builder/baseline comments, the class-table
> probe's P3 text) moved to row RV1.7. (2) The new disclosure facts were folded into existing lines 3, 11, 12, 18 so the count stays 45
> (Check SCN S8 counts lines); S8b now notes reports that carry superseded text. (3) RV1.1 (tag guard) landed with RV0 (runners are outside
> the key). (4) RV1 owes no landing battery: none of its rows can move the joint model, so its proof is the pilot reproducing the joint blob
> byte for byte (R97) plus, for an instrument edit, a re-run of that instrument alone. (5) RV2.1 touches the LANDED SP.H5R design (R288/R289
> kept the mining cash flow on the gap conversion deliberately), so RVQ1 is measured and put to the principal; it does not land provisionally (§9).

Run as one batch by a coder from this list; a verifier reads the diff against the list before the commit. Nothing here moves a number.

**RV0.1 Unit-class sentences (I1).** `auspac/README.md:61`: move `AU_U_GAP` and `AU_S_GAP` to the PERCENT class (keep `AU_Y_GAP` as the
fraction), citing `consumption_joint.mod:3055` and `:2419`; CLAUDE.md "Conventions": state that `u_gap`/`s_gap` are the ARCHIVED
reference's names and give the dd names per class. Add a line to `auspac/aux/STANDING_CLAUSES.md` if it carries unit doctrine.

**RV0.2 Register and disclosures (D1, D2, D4).** (a) Rewrite the register's "CURRENT STATE" block (`research/open project issues.md:381`)
for the SPNKL1 record and the SP programme's close, keeping the old block verbatim under a `[superseded]` marker as §1.-699 did.
(b) Refresh `auspac/scenario/DISCLOSURES.txt` lines 3, 11, 12, 29 from the live class table and Check PV-TAB — and ADD the four
undisclosed facts the review found: the forward 10-year impact per +100 bp (outside both bands), the world-demand inflation sign and
permanent appreciation and the negative long-run R0 consumption, the oil arm's consumption gap against FR-BDF, and the consumption
trough's timing (Q29–31 R0/HY against the class's Q4–6). Each line carries its pointer (`class_table_report.txt`, run stamp).
(c) `research/comparators/comparator_overlays_2026-09-29/comparator_arms_probe.m:474`: replace the literal "rho 0.953" by the live
`au_taylor_rho` read at run time (`M_.params`), so the string cannot go stale again. (d) `README.md` of the overlays: a `[superseded
2026-10-27]` note on the term-premium paragraph pointing to the SP.DY2 result and the live sentinel numbers (D3).

**RV0.3 Doc/doc disagreements (D5–D7).** Landing-example count: make every document read the tree (`ls auspac/scenario/specs/EXAMPLE_*.json`)
or say "the `EXAMPLE_*` specs" without a count — CLAUDE.md:38, `scenario/README.md:58`, `QUARTERLY_UPDATE_PROCEDURE.md:17`,
`OPERATOR_GUIDE.md` §3/§7/§10, `BATTERY_TIERS.md` §4, `KNOWN_LIMITATIONS_body.md` §0, `check_scenario_tool.py:16`. Bare `matlab` →
`$AUSPAC_MATLAB` (after `source auspac/aux/auspac_env.sh`) in CLAUDE.md:97,375-376, `FORECASTING_MODE.md:47`, QUARTERLY steps 2 and 5.
`BOOTSTRAP.md:11,19-21`: tokens live in `auspac/ledger/`, paths live in `auspac_env.sh`. `data/FORECASTING_DATA_UPDATE_GUIDE.md`: a banner
"archived model's workflow; production forecasting is `auspac/FORECASTING_MODE.md`" and remove the dead
`archive/forecast/forecast_currentvintage.txt` quote. Launch file 4, the three timings, the key file count (read `battery_key.py --count`),
the guard count (read the sweep), `OPERATOR_GUIDE.md:244` and `run_vintage_smoke.sh:4` step numbers, `FORECASTING_MODE.md:110` (optimal
control exists; `:24` line pointer), the two "began as a "AUSPAC"" rename artefacts, the `auspac/README.md` §1 table header, the
scenario README's spec-key table (`credibility`, `tool`, `description`).

**RV0.4 Guard and script text (D8, D9).** `check_paper_irf.py:27`, `run_guard_sweep.sh:44-50,97`, `run_step.sh:5-6`/`run_step_fast.sh`
header, `check_readme_names.py:33`; print the model SHA-1 beside the MD5 in Check RC and Check SEC so the two hashes can be matched;
the two "normaliz-" spellings and the `Fig.~`/`Figure~` style in the paper; `supply.m:445` `%%%%/q`; the block prose labels
(`imports.m:331`, `exports.m:3,170`, `mining.m:455,502`, `dwelling.mod:28`, `supply.m:2,299`, `wages.mod:44`); the stale-comment
set in I12 (`build_joint_mce.m:24,233-239`, `auspac_baseline.m:292-293,302-306,468`); the generated-include headers (I14: regenerate
with `make_belief_core.py`, diff must be comment-and-stamp only, as the sandbox showed); the block-report provenance tags of I13
(`PORTED <- production g_*` → `BGP rate, auspac_bgp_rate()`; `business_inv.m:253-259` label "literal, not estimated";
`dwelling.m:431-433` header "calibrated (R262), NLS below not applied"; `fiscal.m:749` and `:1090-1097` one-line disclosures).
`fiscal.mod:150/180` and `:241/254` duplicate declarations (I15): remove the duplicates; the block re-runs in the next pilot and the
preprocessor warning count must fall to 0.

**RV0.5 Three new guards (so the classes found here cannot recur).**
- **Check UP (unread parameters):** every dd parameter with a non-zero value that no equation reads, ratcheted like Check J's zero set
  (`auspac/aux/unread_params_pin.txt`); seeds with `au_w_o_drift`, `au_w_o_ar_L1` and whatever RV2.6 leaves; fails on a NEW member.
- **Check DN (disclosure numbers):** a machine-readable pointer on each `DISCLOSURES.txt` line that quotes a class-table cell
  (`{eps_i/cpi_inflation_yy_pp/R0}`); the guard reads the live table and fails when the quoted number is more than a stated tolerance
  from the live one or when the band verdict changed. Seeds with lines 1, 3, 4, 6, 11, 12, 18, 43–45.
- **Check RH (register header):** the "CURRENT STATE" block must name the record blob that `SPNKL1.done`'s successor names (the newest
  `*.done` with a record key); fails when they differ by more than one landing.
Each guard joins `run_guard_sweep.sh` with a selftest case, and `BATTERY_TIERS.md` §1's guard count is read from the sweep.

**RV0.6 Instrument fixes (I10, D8-hash).** `class_table_probe.m:260`: use the same window as the CSV legs for the four non-CSV legs and say
so in P3; re-run `class_table_probe` alone (≈ 10 min) and confirm every CSV leg is byte-identical and only the four legs' R0 peak
quarter can move (Check U's pin may need `--repin`, with the probe's token in the commit).

Exit of RV0: guard sweep PASS with 42 guards, `BATTERY_CHECK_ONLY=1` reports no battery owed, Check G on the diff, one commit.

## 3. Phase RV1 — process, controls and solver plumbing (no equation change; batch RV1, days 2–3)

| row | item | build | owes |
|---|---|---|---|
| RV1.1 | E5 tag guard | `run_step_fast.sh`, `run_step.sh`, `run_mini.sh`, `run_screen.sh`: `set -u`; refuse an empty tag; refuse a tag that already has a tracked `.done` (`git ls-files auspac/ledger/$S.done`) unless `BATTERY_FORCE=1`; print the refusal token | no battery (key unchanged); a dry run with a used tag (must refuse) and an unused one with `BATTERY_CHECK_ONLY=1`, 1 min |
| RV1.2 | E4 vacuous assert | `financial.m:1232-1243`: keep the loop's last accepted value in its own variable, test convergence against the PREVIOUS pass, and on exhaustion print `NOT CONVERGED after 50 passes` and set a block-report flag instead of asserting (the live values are the SP.H2aR4 calibration, so the pilot must not die); `:1528` print the loop's value and the calibrated value on separate lines | the REDUCED screen (pilot + recalibration + R0 panel, ≈ 15 min; the panel must be null); batched into RV1L1 |
| RV1.3 | E6 forward UIP terminal | `pf_solve_auspac.m:216`: give `AU_PV_I_UIP` the fixed-point terminal `AU_PV_YH` and `AU_PV_U` get (`:310-318`), i.e. the terminal differential, keeping the 0 pin for the anchored PVs; **Tier 0 first:** measure the T+1 wedge on the record for the transitory arms (W2 +100 bp, eps_s, eps_pibar_au) and at T = 300 — if the wedge is below 1e-4 in every published leg the row is CLOSED BY MEASUREMENT and only the comment changes | Tier 0 from the cached no-shock solves (≈ 10 min); if built, the full screen (30 min) and RV1L1 |
| RV1.4 | I9 reference path slack | **Tier 0 only, then a ruling:** solve the MCE reference path with `au_pvu_live` kept and compare `X_AU_YGAPREF/X_AU_RWREF` and the MCE monetary/fiscal exhibits; bar: the N4.3 claim "reference ≈ 0 on a rebased baseline" measured. If it holds, document at `pf_uref_auspac.m:10`; if not, RULING RVQ4 (keep the drive-off reference by design, or zero only the retired PV drive) | Tier 0 (≈ 15 min PF) |
| RV1.5 | I11 cache key, solver pairing | `pf_exhibit_setup.m:148-159`: add `a.auxIdx/auxVal`, `AUSPAC_UREF_MULT`, `PF_SEED_ACCEPT_RELRES`, `PF_R1_LAST` to the hash (the FB.1 equality run proves the cache still hits on an unchanged model); `equivalence_battery.m:62` baseline via `auspac_simul_bw` like the arms (retired battery; one hand run of the eight legs) | the FB.1 equality control only (one cached vs one fresh PF setup, byte-equal, ≈ 10 min); the retired battery's eight legs by hand once |
| RV1.6 | I12 decay convention | `auspac_baseline.m:469/:557` vs `:536`: one exponent convention; **Tier 0:** the launch-state shift and the Q1 add-factor must agree to 1e-12 under `res_decay < 1`; if IR6.1 meant the asymmetry, say so at the line and close | T0 only (`run_r0_diag.sh`, 1 min: no-shock path byte-identical at the default decay) |

Landing RV1L1 after RV1.2 + RV1.3 (+ RV1.6 if it moves the no-shock path): the class table must be byte-identical for every leg the
rows cannot reach (prereg lists them), Check PP tokens in the commit.

## 4. Phase RV2 — equation defects (clone chain per row; ≤ 3 rows per landing; weeks 1–2)

Order by reach and by what the next row needs. Every row's prereg carries: the compiled read (`model_facts`, `.mod:line`), the
reachable-shock list, the R0 Tier 0 with the control's measured value, the C-Q1 (launch level) prediction, and the kill clauses
(the walls: SANE magnitudes, reversion, FX sign legs, BK, identities, every ratchet pin; plus LR1–LR4 where a permanent arm is reached).

**RV2.1 — E1, the A$ commodity price and `AU_S_BAR`** (ruling RVQ1 first; touches the SP.H5 landing and the parked CN1 scope, so the
prereg states the CN1 boundary: this row changes the CONVERSION of a price index, not the A$ INCOME objects CN1 would build).
- Tier 0 (R0, clone): (i) read: every reader of `AU_PCOM_AUD_L`, `_EQ`, `_BAR`; `AU_XUSD_W`'s construction (`build_dbase.m:1611`); (ii) on
  `eps_tot_perm` and `eps_s`, the path of `AU_PCOM_AUD_L − AU_PCOM_AUD_EQ` against `AU_S_GAP − AU_S_BAR`, and the mining cash flow, mining
  investment, NFA revaluation and GDP with the conversion carrying `(AU_S_GAP + AU_S_BAR)/100` (a parameter-free switch in the clone);
  (iii) the history control: with `AU_XUSD_W` rebuilt net of `AU_S_BAR` the historical `AU_PCOM_AUD_L` must be byte-identical (it is the
  data; only the residual's split moves) — C-H1.
- Options for RVQ1: (a) the conversion carries both components and `AU_XUSD_W` is rebuilt (recommended; `AU_E_L` already does this);
  (b) disclose the asymmetry as intended (SP.H5's "GAP" reading) with the Tier 0 size in the disclosure.
- Kill clauses: LR1/LR2/LR4 on `eps_tot_perm`; the mining long-run count; the FX sign legs; `eps_tot_perm` GDP must not leave the
  direction of the RI.E disclosure (it may move inside it); C-Q1 within the SP.H5 landing's launch tolerance.
- Reaches: `eps_tot_perm`, `eps_s`, `eps_i` (through the FX), the ToT scenario examples. Lands PROVISIONAL on the screen; batch A.

**RV2.2 — E2 and E3, the inherited `/100` bridges on US objects** (one row, ruling RVQ2; the frozen reference is NOT touched — the dd
model may differ from it, as §1.-695 allows, with the difference disclosed).
- Tier 0 (R0): (i) a `res_AU_PIBAR_US` +1 pp/q path and a `res_AU_YHAT_US` +1 % path on the record, every reader printed (`AU_PCM_F_L`,
  `AU_E_L` PPP leg, `AU_RER_PQ_GAP`, `AU_PQ_NM`, `AU_X_NR_O`, `AU_I_US`, `AU_PI_US_GAP`, the UIP PV in all three regimes); (ii) the same with the
  bridges removed (`AU_PCM_F_L` leg without `/100`; US gap as percent in the rule and the Phillips curve) — predictions stated as the
  algebra says (100×), no outcome from one equation; (iii) the reference's intent: `archive/au_pac.mod:2620` and the US block's units
  read read-only, quoted in the prereg.
- Options: (a) fix both to percent-class (recommended if the reference's US gap is a fraction object nowhere else); (b) rescale the
  coefficients and keep the bridge; (c) disclose as inherited damping. Never (c) for E3 if the Tier 0 shows the US gap is a dead input.
- Kill clauses: `eps_i` FX sign and magnitude legs in all three regimes (the UIP PV reads `AU_I_US`); HY baseline solvable (the row
  8.3 lesson); LR4 price neutrality. Reaches: `eps_i`, `eps_s`, any US scenario. Batch A.

**RV2.3 — E7 and E8, the supply constants** (one row; no ruling needed beyond the recommendation, both are port omissions).
- Build: `AU_YHAT_NM` subtracts `(diff(log(AU_IB_M)) − au_g_km/100)*au_ldsh_ibm`; `AU_KB` accumulates `AU_IB_M` at `au_delta_k_m`
  (either a two-stock form `AU_KB = AU_KB_NM + AU_KB_M` with `AU_KB_M` the existing mining PIM, or a blended rate stated once).
- Tier 0 (R0): the belief-seam constant (predicted ≈ −2e-4) and the potential-output level change; C-Q1 predicted from them; the
  record's R0 levels at Q1 and Q200 with and without. Kill: WALL 1 history replication (the pilot), C-Q1 beyond the pilot's tolerance,
  any sign change in a published leg. Reaches: everything (a constant in every h-vector's first slot) — so the row screen's full LR
  set runs. Batch A (third row) — or alone if batch A's screen shows interaction.

**RV2.4 — S1, S3, S5, I8 small forms** (one row; cheap; batch B). `AU_PI_W_M` de-drift as the wage Phillips curve (S1); `AU_PI_IB`
gets the `au_alpha_pib` leg its weight assumes (S3; inert at 0, homogeneity restored); the `prices.mod:598` placeholder set to the
compiled value (S5); `AU_PI_Q_M`'s lagged bracket carries `ΔAU_PCOM_BAR(-1)` (I8); `AU_PI_AU_TRAD`'s level term and `AU_NAIRU_REP`'s
constant (S2) either corrected or marked `REPORTING-ONLY` in the equation tag. Tier 0: every published leg byte-identical except the
reporting objects named. Kill: any non-reporting leg moving.

**RV2.5 — I2, I3, I4, the regime asymmetries** (three rulings RVQ5–RVQ7; one Tier 0 each; build only on ruling; batch B or C).
- I2: Tier 0 = `res_AU_IBAR` +25 bp in R0 and MCE, the 10-year printed; options: add the neutral-rate leg to the forward form (so
  `AU_I10Y_GAP = (1/40)Σ(AU_I_GAP(+k)) + (AU_IBAR − au_iss_dom) + AU_TP_GAP`, consistent with R312's history), or remove it from `AU_PV_I`'s
  R0 literal (touches a minted vector: a re-mint, Check MJ), or disclose. Recommended: the forward form gains the leg (cheapest, no mint).
- I3: Tier 0 = the dwelling exhibits (eps_i, eps_pibar_au) in MCE with `AU_UC_TREND`/`AU_DLN_PH`/`AU_UC_H_GAP` on `PE_MCE`-style expected
  inflation vs the belief `AU_BS_PI_GAP`; options: substitute in `build_joint_mce.m` (full MCE means full), or rule DW1's belief
  inflation as the dwelling block's object in every regime. Recommended: substitute in MCE only (HY keeps beliefs, as the HY doctrine says).
- I4: Tier 0 = the mining h-vector slot on `AU_PCOM_AUD_L(-1)` (plus the `au_ibm_leff*AU_ELS_L` term) vs the shipped `AU_PCOM_L(-1)`
  under `eps_s` and `eps_tot_perm`; a re-mint of the mining companion is the SP.H5 D2′ question — options: re-mint (Check MJ, B), or
  disclose at §1.-920. Recommended: re-mint, since the target moved and the expectation did not.

**RV2.6 — I5, I6, S4: dead laws, dead parameters and dead-end states** (ruling RVQ8 on the policy, then one row; batch C).
- Policy options: (a) delete every reporting-only object no equation, probe, scenario output or paper table reads (the review's list:
  `AU_UC_H_GAP`, `AU_DLN_IH_L1`, `AU_PI_AU_NONTRAD`, `AU_ABS`, `AU_B_H`, `AU_W_H_GAP`, `AU_W_F_GAP`, `AU_W_N_GAP`, `AU_YF_*`, `AU_B_ROW`,
  `AU_CP_GAP`, `AU_GOV_DEBT_RES`, `AU_MAPI_HAT`, `AU_MAPU_HAT`, `AU_BLR_HAT`, `AU_DY_BAR_GAP`, `AU_YH_DIS_REP`, `AU_PI_W_M`, `AU_NAIRU_REP`,
  `AU_I_COE_GAP`, `au_w_o_drift`, `au_w_o_ar_L1`, the dwelling block's four uncompiled loadings) — the paper's dimension claims, Appendices B–D
  and the model description regenerate (Checks I, DD-APP, DD-DESC); (b) keep them, tag each `[REPORTING-ONLY]` in its equation name, and
  let Check UP/Check T own the claim. Recommended: (b) for the financial-account layer (a later programme may read it) and (a) for the
  two dead wage parameters, the dropped `AU_W_O` difference law (`wages.m:524-525`, `wages/model.inc:11`), and `AU_UC_H_GAP`/`AU_DLN_IH_L1`
  together with the stale `dwelling.mod:94-96` text and the four uncompiled loadings. Block/joint doctrine for S4: `wages.mod` gains the
  ruled `AU_PV_U` form with the h-vector kept under `[superseded]`.
- Tier 0: the model's dynamics are unchanged by construction — the screen's class table must be byte-identical; the dimension counts
  change by the deleted set exactly.

**RV2.7 — I7, the consumption target's timing seam (G23)** (ruling RVQ9). Tier 0: the live target with PAYG and wealth at t vs t−1 and
the belief target at the same timing; the eps_i and eps_g consumption legs; the pilot's WALL 1. Options: align both at t−1 (the
reference's all-lagged `c_hat`), align both at t, or disclose. Recommended: align the belief target to the live timing (no re-estimation;
a re-mint of the consumption companion, Check MJ). Batch C.

Batches: A = RV2.1 + RV2.2 + RV2.3 (landing RV2AL1); B = RV2.4 + the two cheapest of RV2.5 (RV2BL1); C = the rest (RV2CL1). A batch
with a KILL reverts the killed row only and re-screens the survivors before its landing.

## 5. Phase RV3 — the IRFs out of sync with the class (diagnose, then rule; weeks 2–4)

The review's §3.1 ranking is the order. Each item below is a DIAGNOSIS row (Tier 0, R0 first, then the regime that differs) that ends
in a ruling question with the three standard options — build, disclose with the measured size, or add the band row and leave it —
and the recommendation. No build starts before its ruling; a build is a RV2-style row.

**RV3.1 — the term premium's exchange-rate leg (§3.1 #1).** Touches a REVERTED object (`alpha_s_rlong`, row 8.3, §1.-417), so the
question carries row 8.3's test: HY baseline solvable and the MCE `eps_s` sign, plus RI.B's RER late/peak bar (≤ 1e-2) — the slow UIP
anchor is gone, so the reversion's cause may be gone with it. Tier 0 (R0, clone): a long-rate differential leg in the `AU_S_GAP` law
(the 10-year minus the US 10-year, or `AU_TP_GAP` alone) at the reference's ported value and at an AU estimate (the exchange-rate block's
own OLS on the real TWI, the SP.P6 frame); the `tp_100bp_rho06` and `mon_100bp` arms in R0; then HY/MCE on the clone (the 8.3 kill
clauses). Ruling RVQ10: build the leg (recommended if the AU estimate is significant and the 8.3 walls hold), or disclose line 24 with the
ECB-BASE +4 % beside it. Also in this row: the household channel's absence (disclosure 43) stands on SP.DY2's F6 estimate — no re-ask.

**RV3.2 — the monetary real side against the AU peers; the forward 10-year (§3.1 #4).** Two Tier 0s, no build by default:
(i) add the AU-peer rows to `class_bands.txt` as a second band family (`@AU-PEERS`: MARTIN, DINGO, RSH on GDP, unemployment where
published, CPI) so the table prints the peer verdict beside the class one; (ii) the forward 10-year: decompose the impact +0.44..+0.47
into the expected rate path's average (the rule's persistence `au_taylor_rho` makes the 40-quarter mean of the +100 bp path ≈ 0.4 —
state the algebra, measure it) and `AU_TP_GAP`; compare with the papers' long-rate equations (ECB-(RE)BASE's term structure carries
a term-premium response to the policy rate; FR-BDF's a partial pass-through). Ruling RVQ11: disclose (recommended: the forward
10-year is the rule's persistence, which R89/SP.M9 estimated), or add a pass-through parameter to the forward term structure (a class
form, calibrated, disclosed). The consumption trough timing (Q29–31) is SP.D4's calibration (R223/R224): disclose the timing in line 11; no re-ask.
The CPI R0 trough outside the RBA band (−0.09 vs −0.10): disclose in line 3 with the calibrated-leg sensitivity (line 32 already brackets it).

**RV3.3 — world demand: the inflation sign, the permanent appreciation, the negative long-run R0 consumption (§3.1 #3).** Tier 0 (R0):
the GDP(E) decomposition at Q5, Q40 and Q200 (the class table's own at Q200 is the start: consumption −0.108, G −0.047, exports −0.040);
the RER path and its NFA leg (the R0 RER tail IS the NFA leg); the CPI's import-price leg under the appreciation. This is the N4.1
class (R108): permanent demand-composition shocks leave permanent gaps through the NFA stock's slow mode. Ruling RVQ12: disclose the
three facts (recommended; they follow from a closed design), or scope the NFA closure (a long-horizon item for §4, not this programme).

**RV3.4 — the oil arm's real side (§3.1 #2).** The fuel real-income channel is PARKED (§4 4.12). Tier 0 (R0): the DB5.3 import-price
real-income channel's contribution on the oil arm (it exists in gap form) vs the fuel-specific one that 4.12 would add; the MCE
no-response (−0.01 vs R0 −0.19 on the sustained arm) decomposed — which expectation removes it. Ruling RVQ13: un-park 4.12 with its
scope note (recommended if the MCE decomposition shows a mechanism, not a solver artefact), or disclose with the FR-BDF numbers beside.

**RV3.5 — FX pass-through to the CPI, 2× the class per unit (§3.1 #5).** PARKED (§4 4.8, `omega_pc` as an impact elasticity; the
localisation overturned 2026-07-29). Tier 0: the pass-through profile (import prices → `AU_PI_M` → CPI) at Q1–Q12 against the RBA's
published estimates (`references/RBA_mon_transmission.pdf`) and FR-BDF's per unit of NEER; the block's own estimate of the CPI import
leg with its t. Ruling RVQ14: un-park 4.8 (recommended only if the AU estimate rejects the ported impact elasticity), else disclose.

**RV3.6 — MCE consumption on sustained G, 5× the class (§3.1 #6).** Tier 0 (MCE, clone): the consumption host's PV of after-tax income
under the sustained G path (the fiscal rule's tax response, R229–R231's PAYG PV weight) vs the belief version in R0; the ECB-(RE)BASE
Fig 12 variant's fiscal closure. Likely the forward PV of the tax path (the fiscal rule is slow) — a disclosure with the mechanism
named, or a fiscal-closure variant in the comparator arm. Ruling RVQ15.

**RV3.7 — cost-push unemployment sign, fiscal exports, ToT CPI (§3.1 #7, #6, #9).** Disclosed already (lines 15–16, 45; inherited
cells). One Tier 0 each only if a RV2 row reaches them (RV2.1 reaches the ToT CPI). Otherwise: refresh the numbers (RV0.2) and leave.

## 6. The rulings this programme needs (for the principal; recommendation first)

| id | question | options | recommended | carries the test of |
|---|---|---|---|---|
| RVQ1 | E1: A$ commodity price carries `AU_S_BAR`? | fix + rebuild `AU_XUSD_W` / disclose | fix | SP.H5 C-Q1, CN1's parked scope (R207/R209) — not reopened |
| RVQ2 | E2/E3: inherited `/100` on US objects | fix to percent / rescale / disclose | fix (E3 at least) | row 8.3 HY-solvable, `eps_i` FX legs |
| RVQ3 | RV1.3: UIP PV terminal | fixed-point terminal / close by measurement | measure first | RI.B's RER late/peak bar |
| RVQ4 | RV1.4: reference path with slack | keep drive-off / zero only the PV drive | measure first | N4.3 |
| RVQ5 | I2: neutral-rate leg in the forward 10-year | add to forward / remove from R0 literal / disclose | add to forward | R312 history; +1 PV restriction untouched |
| RVQ6 | I3: dwelling real rates inside MCE | substitute / rule belief inflation for all regimes | substitute in MCE | DW1 landing (DW1L1) walls |
| RVQ7 | I4: mining h-vector slot in A$ | re-mint / disclose at §1.-920 | re-mint | Check MJ/B; SP.H5 D2′ |
| RVQ8 | RV2.6: dead-end policy | delete / tag + guard | tag the financial-account layer, delete the rest | Checks I, DD-APP, DD-DESC regen |
| RVQ9 | I7: consumption target timing | both t−1 / both t / disclose | belief target to the live timing | G23 note; WALL 1 |
| RVQ10 | RV3.1: term-premium FX leg | build / disclose | build if AU-significant | row 8.3 (§1.-417) kill clauses; RI.B bar |
| RVQ11 | RV3.2: forward 10-year impact | disclose / pass-through parameter | disclose | SP.M9 (R89) rule estimate |
| RVQ12 | RV3.3: world-demand long run | disclose / scope NFA closure (§4) | disclose | R108 (N4.1) |
| RVQ13 | RV3.4: oil real-income channel | un-park 4.12 / disclose | measure first | §4 4.12 scope note |
| RVQ14 | RV3.5: FX pass-through | un-park 4.8 / disclose | disclose unless AU rejects | §4 4.8 (2026-07-29 re-scope) |
| RVQ15 | RV3.6: MCE fiscal consumption | disclose / comparator closure variant | disclose + variant | ECB-(RE)BASE Fig 12 closure |

A question is asked with its Tier 0 evidence attached and never on one equation's algebra; a PROVISIONAL landing under the delegation
states the recommended option it took.

## 7. Phase RV4 — close (overnight, once)

1. The last batch's landing battery and sweep; `--repin` with tokens; Amendment N.
2. PHASE examples (bands + optimal control), the full comparator re-run (`run_rerun_ir10.sh`, 38 batches) and `SUMMARY_peaks.md` /
   overlays regenerated; the overlay README gains a dated "Record re-run on RV" section with the headline cells (and the term-premium
   paragraph's supersession already placed at RV0.2).
3. Paper: Checks TT, S10T, SB, RDP-H regenerate; §11's "term premium" and "world demand" sentences re-read against the new table.
4. `KNOWN_LIMITATIONS.md` regenerates (Check KL); the readiness matrix (§2 there) re-scored with one line per row changed.
5. The register's CURRENT STATE block (Check RH now guards it) and `research/OPEN_ITEMS.md` / `RULINGS_INDEX.tsv` regenerated.
6. Memory note for the next session: what landed, what was ruled disclose, what RV3 left for a programme of its own.

## 8. Order, dependencies and the MATLAB budget (nothing over an hour in one piece by day; batches overnight)

```
RV0 (day 1)            no battery: key unchanged. Only RV0.6 runs MATLAB: CT_REGIMES=R0 class-table panel, ≈ 4 min.
 RV1.1 (shell)         no battery (key unchanged).
 RV1.2 (financial.m)   reduced screen 15 min (R0 panel must be null).
 RV1.3 (solver)        Tier 0: the T+1 wedge from the CACHED no-shock PF solves + one transitory arm at T = 300, ≈ 10 min;
                       if closed by measurement: comment only, no battery. If built: full screen 30 min.
 RV1.4, RV1.5, RV1.6   Tier 0s: one PF reference solve ≈ 5 min; the FB.1 equality control ≈ 10 min; R0 diag 1 min.
 RV1L1 (overnight)     T2 53 + examples 14 + sentinel 25 ≈ 1.5 h — ONLY if RV1.2/RV1.3/RV1.5 changed the key; else nothing.
 RV2.1, RV2.2, RV2.3   Tier 0 ≈ 5 min each (R0; RV2.2's US paths 2 arms) → screen 30 min each → live chain 9 min each.
 RV2AL1 (overnight)    ≈ 1.5 h.
 RV2.4 (reduced 15) + RV2.5 (three Tier 0s: one forward solve each ≈ 5 min; a build row 30) → RV2BL1 overnight ≈ 1.5 h.
 RV2.6 (reduced 15) + RV2.7 (Tier 0 2 min; build 30) → RV2CL1 overnight ≈ 1.5 h.
 RV3.1 Tier 0          R0 2 arms 2 min; then ONE HY and ONE MCE eps_s solve in the clone for the 8.3 clauses ≈ 10 min.
 RV3.2–3.5, 3.7        R0 Tier 0s, ≈ 2–5 min each (decompositions read the existing class-table CSVs where they can).
 RV3.6                 one MCE sustained-G solve in the clone ≈ 6 min.
 any RV3 BUILD         its own RV2-style row: Tier 0 + screen 30 + a batch landing 1.5 h overnight.
 RV4 close             T3 once, 5–6 h overnight (the only run over two hours in the programme).
```
Totals: daytime MATLAB ≈ 4 h across the programme (no single piece over 30 min except a screen); four or five overnight batch landings
of ≈ 1.5 h; one T3 night. Against the SP programme's measured ≈ 130 min per row, a RV2 row costs ≈ 45 min of machine time plus its
share of one 1.5 h overnight landing.

**What is deliberately NOT run, and where it would have come from before:** the landing battery per row (R284 forbids it); the
examples per row (Check SCN's landing class runs with T2 only); the PHASE examples and the full comparator before RV4 (120–320 min each
time); the clone PF leg and clone mini after a screen (duplicates of the screen's S6 and S5); the recursive forecast evaluation T2
(≈ 300 min; the principal's standing priority is dynamics, not forecasting); any MCE/HY LR arm outside a landing; a second MATLAB.

## 9. Stop rules

- A screen or landing KILL on a RV2 row: revert that row, run the record pilot, re-screen the batch's survivors; the row returns only with a
  new prereg that names what the kill measured.
- A RV3 Tier 0 that cannot reproduce the review's number on the record (C0 fails) stops the row until the instrument is reconciled;
  the review's numbers are pointers to the 2026-10-27 16:29 table and the 17:50–18:13 sentinel CSVs.
- Any row that would move a closed item's object (the §0 list) stops at the ruling question; it does not land provisional.
- Any change to a frozen file (Check FZ) is out of scope; the dd model may differ from the reference, disclosed.
