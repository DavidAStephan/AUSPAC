# SESSION PROMPT — the dd-form model to production: phases P0–P7
<!-- twin mod_sha1: 12468d041339 (dd_twin/model/consumption_joint.mod, battery L135A) | repo-head after §1.-579 | written 2026-09-25.
     ⚠ dynare/au_pac.mod is the ll PRODUCTION model and is READ-ONLY until Phase P7's cutover (D.2). Every claim here is about dd_twin/. -->

**Written for:** the session that picks this up cold. Read §1–§3 before proposing anything; §4 is the work; §5 is how a row runs.

## 1. Read first, in this order
1. `CLAUDE.md` (hard rules, unit classes, evidence markers, "never commit unless asked" — ⚠ in THIS programme the principal has
   standing-instructed: commit and push each landed or reverted row with the attribution line the session reminder gives).
2. `research/model_build/programmes/dd_form_production_workflow_2026-09-25/WORKFLOW_TO_PRODUCTION_2026-09-25.md` — the state read, the gap map, the phases,
   the rulings R88–R95 (§5).
3. Register `research/open project issues.md` §1.-578 (state) and §1.-579 (rulings); then §1.-571..-577 for the IG7 phase just closed.
4. `dd_twin/aux/STANDING_CLAUSES.md` v21 (R88/R93/R94) and v6–v10 (the charter clauses, R70 horizon, R71 mini).
5. Ledger `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md`, the section "PHASES P0–P7".
6. The charter `research/model_build/programmes/dd_form_production_2026-09-16/prompt.md` §9 (how to work) and §13 (done means).

## 2. V0 — verify every line before relying on it
| item | value at writing | verify with |
|---|---|---|
| model of record | `consumption_joint.mod` **12468d041339** | `shasum dd_twin/model/consumption_joint.mod` |
| last scored battery | **L135A** (NO KILL; §1.-575). Next tag **L136A** | `ls dd_twin/*.done` |
| D0 | OPEN — 21 standing, none new; LR1/LR2/LR4 PASS all regimes | `python3 dd_twin/aux/check_lr_neutrality.py` |
| D2 | 16 / 21 / 15 of 40 inside (R0 / MCE / HY); D3 13 disagree; D2′ 0; D4/D5 PASS | `python3 dd_twin/aux/check_three_regime.py` |
| guards | 25 PASS; Z (48) and Q (41) FAIL, PHASE ATTRIBUTION ABORTED — the retired parity object, P0.1 removes them | `zsh dd_twin/aux/run_guard_sweep.sh` |
| calibration | fresh (Check RC): YUP −0.00814, NADD −0.00183 | `python3 dd_twin/aux/check_rebase_calibration.py` |
| tree | clean at the last commit | `git status --short` |
| `dynare/` | untouched | `git status --short dynare/` |

⚠ `run_mini.sh` overwrites `dd_twin/probes/lr_neutrality_report.txt` with its 4-arm report: after a mini-only run, `git checkout` the
landed report before any scoreboard read. ⚠ A gate report is not proof the gate ran — read the `[mm-dd HH:MM]` stamps in the `.done`.
⚠ The Mac sleeps after a minute: wrap every long run in `caffeinate -i`. ⚠ One MATLAB at a time.

## 3. Standing rules (each was paid for)
- One build, one adjudicated fix, land or revert. Pre-register bars AND every shock the change can reach, before measuring; never widen a
  tolerance after a result — only the principal re-sets a bar. Predict nothing from one equation: use algebra to choose WHAT to measure.
- Scored on D0 first. Kill on: a NEW D0 failure, a LOST D3 sign, any D5 wall, a shrinking row set, an unadjudicated D2′ implausible cell.
  Bands are warnings; walls block. Read EVERY D-row and EVERY guard before adjudicating.
- Cadence (R71/R73): Tier 0 diagnostic in R0 (22 s, dump every variable) → `zsh dd_twin/run_mini.sh <TAG>` (~10 min) per iteration →
  `zsh dd_twin/run_step_fast.sh L<nnn>A` (~65 min) only before a landing or re-pin. `zsh dd_twin/run_unconditional.sh` before the mini
  when the baseline changed.
- Landing hand acts (all of them, every landing): `check_lr_neutrality.py --repin`, `check_three_regime.py --repin`, README §6.2 /
  parity-1 pins and RDP §2.7 counts (Check U; keep update comments BELOW the claim line — Check I scopes by the word "twin" within two
  lines above), `make_twin_regime_table.py` (TT), `freeze_parity_record.py --refreeze --register="§1.-nnn"` (W), `run_sector_probe.sh`
  (SEC), `export_twin_model_object` (MATLAB, from repo root), provenance tags for any new parameter (Check V), register entry, ledger
  row, SYNTHESIS addendum, memory; commit and push.
- Revert on a kill: archive the patch under the row's `evidence/`, `git checkout -- dd_twin`, re-run the pilot, record the kill with its
  measured cause. A killed row is never re-tried without a new ruling or a new measured cause.
- Evidence markers `[stated]` / `[inferred]` / `[unverified]` on every claim in a spec or register entry. Describe what the run printed.
- Never re-open a closed item (CLAUDE.md §Hard rules; R87 IG7b; R60 θ_dem until TD1).

## 4. The work — start at P0.1, in ledger order
**P0 (no model change):** P0.1 retire the parity instruments (one measured last run, then the ruling) · P0.2 close IG1 / CPI1 / 8.1 /
N1.14 by measurement · P0.3 land N1.6e (mini → L136A) · P0.4 class bands v3 under R93 · P0.5 implement R88 in
`check_three_regime.py` · P0.6 the eps_g decomposition probe.
**P1 fiscal:** F1 → F2 → F3 (after L1) → F4. **P2 external:** X1, X2, X3, X4, X5. **P3 labour:** L1 (estimate under R89), L3.
**P4 LR3:** N2.2k, N2.2l, N2.2m — exit = D0 PASS in all regimes. **P5:** MI7b (R90), TD1 (R91), R86p. **P6:** E1.0 then one row per
block. **P7:** D.1, D.2, FC1, FC2, RDP1.
Each row's object, bars and kill clauses are in the workflow's §3; write `rows/ROW_<id>.md` from them before building.

## 5. How a row runs
1. Write `rows/ROW_<id>.md`: object, the equations read (`file:line`), the algebra with visible unit bridges, the bars, every reachable
   shock, the control (the record's value on each bar — a bar the control already passes or fails measures nothing), the kill clauses.
2. Tier 0 in R0 against the record; then the build (`apply_<id>.py` with anchors asserted once, a sentinel against re-application);
   pilot → Tier 0 on the built model → calibration → mini → (landing) full battery.
3. Adjudicate every D-row and guard; land (hand acts, commit, push) or revert (archive, record). One register entry per row.
4. Report what the run printed. Flag any provisional decision you took for the principal.

## 6. Stop rule
Stop and report — do not proceed under a provisional ruling — when: a row needs a bar re-set; a kill has no measured cause after one
diagnostic pass; a change would touch `dynare/`; a row would re-open a closed item; or two consecutive rows in a phase revert.
