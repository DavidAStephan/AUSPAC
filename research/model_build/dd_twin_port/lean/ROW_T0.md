<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: f0d889d0778b (UNCHANGED — no model edit) | repo-head: dca38d76 | written: 2026-09-11 -->
# ROW T0 — THE COMPLETION WORKFLOW'S TIER 0: the dry run, the port-order map, the pre-registered revert rate
Tag: T0P (probe-only: no `.done` is minted, no battery owed — the 4c-H1/L36P precedent; `L62A` stays the battery of record)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: dd_twin/probes/clause3_dryrun.sh, dd_twin/probes/clause3_dryrun_selftest.sh, dd_twin/aux/port_order_map.py, dd_twin/aux/port_order_map_report.txt
Snapshot: research/model_build/dd_twin_port/lean/snap_T0/
## Object
**T0.1 — and §F's recipe is WRONG AS WRITTEN.** `run_equivalence_battery.m` recompiles the **tracked**
`model/consumption_joint.mod`; a stage edits `blocks/*.mod`/`*.m`/`data/`, and the joint `.mod` is
re-aggregated from them only by `run_pilot.m:199` (`build_joint`). `twin_baseline.m:74` reads
`data/dbase_updated.mat`, also a pilot output. ⇒ an equivalence-only dry run on a block-editing stage
**scores HEAD's model and reports "no kill"**. The probe runs **pilot → equivalence → `clause3_scan` →
`check_equivalence`**, prints the scored model's hash beside HEAD's, keeps `--equiv-only` **only as the
negative control**, and restores every TRACKED file under `dd_twin/` it changed (plus the gitignored
pilot outputs named in its header) by copy from its own pre-run tar; logs and Dynare build dirs are left rebuilt.
**T0.2** — for the 71 PARTIAL, 60 SUBST and 39 ABSENT/DEFERRED rows: the scored legs its block owns,
the rows that read it, the not-yet-faithful rows it reads, and a topological order.
**T0.3** — `clause3_knife_edge_control.py` re-run **2026-09-11: 7/7 TRUE** (R1 NOT A KILL; R2–R6 KILL;
R7). The prediction below is derived from the **ledger's recorded clause lines**; T2.1 tests it on CSVs.
## Predictions
| # | prediction (band); ⇒ what else would produce it |
|---|---|
| D1 | at HEAD: `PILOT GATE: ALL PASS`, `CLAUSE 3: PASS`, **0** legs move, and both scored CSVs are **byte-identical** to HEAD's (`L62A`'s) ⇒ not identical means the pipeline is not deterministic, or the dry run ≠ the battery's equivalence leg |
| D2 | after D1 the tree is **clean** (`git status` empty) and `dbase_updated.mat` md5 is unchanged (`e6fbb2b2…`) ⇒ otherwise the restore leaks |
| D3 | **FIXTURE** (a deliberately wrong edit, never a candidate): `imports.mod:227` `+gamma_m_w*AU_S_GAP` → `−gamma_m_w*AU_S_GAP`. Full dry run ⇒ **CLAUSE-3 KILL** on `eps_s/imports_pct` (`+0.4759` → **< −0.01**). Arithmetic: the twin's +0.476 is FX leg minus absorption leg, so the flip gives **−0.476 − 2·|absorption|**. `--equiv-only` ⇒ **0 moves** and prints `STALE` ⇒ if equiv-only catches it, T0.1's diagnosis is wrong |
| D4 | wall time < 6 min (pilot ≈ 2 + equivalence ≈ 1.3, from `L62A` log mtimes) |
| M1 | the map carries **71 / 60 / 39**, equal to `coverage_map_pin.txt` ⇒ a mismatch means the parser drops rows |
| M2 | ⚠ **CAN FAIL:** each row's not-yet-faithful inputs, recomputed from `reads`, contain every variable the inventory's own `blocker` names (`ln_Q_ag` ⇒ `ln_QN_ag`, §D's example) |
| M3 | every block that licenses an UNPORTED leg owns ≥ 1 work-set row ⇒ an orphan is a **finding** (stale attribution), printed |
| R | ⭐ **T0.3, THE PRE-REGISTERED NUMBER:** KE1+KE2 re-class **exactly one** historical clause-3 kill (row 3.1's `eps_g/RER`) and exonerate **0 of 7** REVERTED rows (0 of 8 counting 3.8C). **Revert rate 7/7 → 7/7.** 3.1 still reverts on **clause 1** (`fx_ok` FALSE R0 **and** PF, `ROW_3.1.md:36`) and **clause 2** (TOTALGAP +3, INSIDE −3, `:37`). ⇒ **§E's "row 3.1 would not have been a kill" is true of clause 3 only** |
## Controls — each with what would make it fire
**C1** = D3's equiv-only arm: the **negative** control, and it must be seen to miss. **C2** = D2, a restore
that leaks is visible in `git status`. **C3** = M2, a parser/graph error shows up as a disagreement with
the inventory's independently generated `blocker` column.
## Kill clauses
None apply as kills: the row edits no model file. Clause 4 (any control fails ⇒ STOP) applies in full.
## VERDICT — probe-only (`T0P`); every number below is the probe's own printed line
| # | MET? + evidence |
|---|---|
| D1 | **MET** — pilot `ALL PASS` 71 s; scored model `f0d889d0778b` = HEAD's; **both CSVs BYTE-IDENTICAL to `L62A`'s**; the **scanner's own** `CLAUSE 3: PASS`, 0 moves; TOTALGAP 103/103, INSIDE 22/22. ⚠ run on build 2, whose OWN verdict could only say PASS (D3) — the evidence is the scanner's line and the CSV identity, not the probe's verdict |
| D2 | **MET** — 28 tracked files + `dbase_updated.mat` restored, `git status` identical, md5 `e6fbb2b2…` unchanged. ⚠ the pilot's `dbase_updated.mat` is **not byte-reproducible** — the restore fired on every full run |
| D3 | **MET, BOTH ARMS — ON DIFFERENT BUILDS, STATED** (build 1 died at `WATCH`, a zsh special parameter, before its snapshot). `--equiv-only` on the fixture ran on **build 2 only** (D3a): `STALE` printed, 0 moves, `PASS` — **§F's recipe cannot see a stage that edits blocks/data** (no historical apply script writes `consumption_joint.mod`). Full, fixture, on builds 2, 3 and 4: `eps_s/imports_pct` +0.4759 → **−1.2676** (cert +0.7039), TOTALGAP 103→106, INSIDE 22→19. ⛔ **Builds 2 and 3 printed `DRY RUN: PASS` and exit 0 directly under the scanner's own `KILL (1)`**: `C3=${pipestatus[1]}` was read after an `if…fi`, by which zsh had reset it. For build 3 I blamed an EXIT trap — **never shown, WITHDRAWN** — and I missed build 2's because my own `grep -v "NOT MEASURED"` hid the verdict line. Build 4: fixture `KILL`, exit **1**; HEAD `PASS`, exit **0**; a verdict now needs the exit code **and** the scanner's line to agree |
| D4 | **MET** — 142 / 140 / 74 s (full / full / equiv-only), against ~17 min |
| D5 | **THE 21 LISTED EXIT PATHS, FORCED — build 8** ("every" was claimed twice and falsified twice; the claim is this list). `clause3_dryrun_selftest.sh` (fake MATLAB, no model run) **21/21, each judged on its exit code AND the reason it prints**: bad arg · MATLAB already running · snapshot unwritable · PASS · KILL · pilot exit≠0 · pilot report **not regenerated** · pilot `ABORTED` at exit 0 · **gate writes `PILOT GATE: FAIL` at exit 0, fresh** (the likeliest real failure — `pilot_gate.m` does not error) · equivalence exit≠0 while fresh · equivalence **not regenerated** · equivalence `ABORTED` at exit 0 · scored .mod≠disk · a leg dropped · no `legs:` line · a shock with **no legs** · scanner exit vs its own line · the run **DELETES** a tracked file and a gitignored `.mat` · TERM mid-run · `--equiv-only` STALE · a stage's own untracked file rewritten — `git status`, `dbase_updated.mat` and a `_mint.mat` identical **after each case**. Build 8 changed only the self-test and the probe's EXIT comment. Real, build 7: HEAD full **0**, CSVs byte-identical, legs 135/135, Check Z 41→41, and the md5 of **every** gitignored `.mat` under `dd_twin/` identical before/after (`8a463b6a…`) although the pilot rmdirs and rebuilds the block dirs. Real fixture **KILL** ran on build 6 (legs 135/135, `✗ S5: INSIDE FELL 22 -> 19`, Check Z 41→**53**); build 7 changed only the restore, whose new path S14 forces |
| M1 | **MET** — 71 / 60 / 39 |
| M2 | **MET on run 2; FIRED on run 1, on MY map**: it counted MINT states as available inputs, and the inventory (`make_coverage_inventory.py:602-604`, PORT/DDFORM only) disagreed on `pv_r_lh_gap`'s five `b_*` reads. 33/33 after. ⚠ **A CONTAINMENT test: it catches a missing dependency and cannot see a false extra one.** The column is now named for what it is — inputs *not faithfully available to a live equation* — because a MINT row is DONE as a row (§D) yet absent from the simulated model |
| M3 | **MET** (0 orphans). ⚠ **19 rows were `(unlocated)` with 0/0 legs** (e.g. `pi_w`, `dln_m`, `pac_expectation_pac_c`) — the locator read only `[name=]` tags in `blocks/*.mod`; it now also reads block-equation LHS identifiers and the pipelines' `simulation/**/model.inc` ⇒ **0 unlocated**; lagged self-reads no longer count as inputs. ⭐ `employment` licenses **16** UNPORTED legs and holds **two** work-set rows (it read "one" until the locator fix; that fix moved 19 rows into their blocks, and this sentence was re-derived after it, not carried across); the 170 rows form 121 SCCs, one of **49** (the simultaneous core) and one of 2 (`dln_ph`, `ph_gap`) |
| R | ⛔ **MISSED — AND IT IS THE TIER'S HEADLINE.** The **unmodified** `clause3_scan.main()`, fed row 3.1's own CSVs, still **KILLS** its flip at **both** attempts (L31C −0.000651→+0.005045, L54A −0.000752→+0.005044, label INVERTED): `:130`'s INVERTED kill precedes `:135`'s knife-edge test, so **KE2 cannot reach an INVERTED flip**. `clause3_knife_edge_control.py` drove the helper, not the path (§H trap 1). ⇒ **KE1+KE2 re-class ZERO historical kills as shipped**; §C1/§E's premise is false against the code. I derived R from KE2's prose, not its path → **T2.1** |
**VERIFIER READS 1–3 (opus) — STOP ×3, each correct; R confirmed every time.** (1) The probe could PASS
having scored nothing (grepped only `ABORTED`; HEAD's committed `ALL PASS` was read; STALE/hash only printed).
(2) It could PASS on **fewer legs**; D5 claimed paths never run; the restore header over-claimed. (3) D5 still
claimed branches the fake could not reach (it always touched both reports), and the restore **could not put
back a file the run deleted** (it read only diff's `>` lines). ⇒ exit status + freshness gate both legs;
mismatch / STALE / leg gap ⇒ **NO VERDICT**; restore = changed **or gone**; each self-test case must show its reason.
**Also found (→ T2.1):** the scanner never examines an argmax flip whose `t1b` stays 0→0 — the class §1.-321
reverted L34A on (R14(iii) refused, §1.-343) — and the dry run inherits that. **Clause line:** no model file
edited · clause 4 fired twice on the row's own code (M2, D3), each repaired, re-run and disclosed. ⚖ **LAND.**
