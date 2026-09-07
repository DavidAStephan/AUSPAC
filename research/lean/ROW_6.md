<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: c6acd46 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-07 -->
# ROW 14 (ledger 6) — PHASE 6, THE LAST ACCEPTANCE ITEM: PARKED WITH THE FINDING
Tag: L49A (the battery of record — this row changes NO coefficient, pin or wall; no battery owed)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/aux/phase6_estimation_table.py, dd_twin/aux/phase6_estimation_report.txt, dd_twin/aux/phase6_s6_control.txt, dd_twin/aux/check_workflow_status.py, research/ecb_ladder_2026-09-02/CUTOVER_MEMO_PHASE6.md, research/lean/ROW_6.md
Snapshot: research/lean/snap_6/

## Object
§4 item 4: **"Phase 6 estimation landed under its cutover memo, OR the phase PARKED with the finding."**
Phase 6 is *"re-estimate speeds/short-run by `pac.estimate.nls`; companion VAR on AU data; re-mint"*.
⛔ **The premise is checked before the work, not after.** The ledger heading is *"Phase 6 — dd
estimation (**post-cutover**)"* and row 6's own blocker line reads *"on 5.4 **and the cutover
decision (a principal ruling, not a row)**"*. §1.-353 discharged the 5.4 half only.

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | ⭐ **CONTROL, MUST BE ABLE TO FAIL — THE STALENESS WALL.** T17's `ported` column (2026-09-01) must still equal the LIVE compiled value on **every** row, or every `t` and `z` in the packet is about a value the model no longer holds and the phase's whole evidence base is stale | this is exactly what row 5.6f measured happening to a comment three weeks after a re-pin; a Phase 6 memo quoting a month-old table without this wall would repeat it |
| P2 | the evidence is **generated, never typed**: live values from the compiled twin, `t`/`se`/`z` from T17's artefact, verdicts READ from S9/R1's own tables (**both** of them, the 2026-09-01 appendix winning where it supersedes) | a typed table is the defect this row exists to avoid |
| P3 | ⭐ **CONTROL, MUST DISCRIMINATE**: the "block runs a native NLS today" rule must **reject** `consumption.m`'s `pac.estimate.nls` **inside an `fprintf`** while accepting the five real calls — both sets printed | a rule that counts the string reports 6 callers where there are 5, and the consumption gap disappears |
| P4 | ⛔ **KILL / SCOPE**: this row moves **no coefficient, no pin, no wall, no `.mod`**. Every re-estimation candidate is a **ported** value, so moving one overrides the standing **§1.-136 FULL FIDELITY FIRST** ruling — which §1.-237(7) already reserved to the principal | a row that re-estimates a speed here would be taking a ruling that is not a row's to take |
| P5 | Check O gains a **PARKED** status: the acceptance list offers two endings and the vocabulary could express one. **The verb is added, not an existing one bent** — writing RULED would be false (no principal has ruled) and BLOCKED false (S4 wants a **row**; a phase waiting on a **ruling** waits on no row) | §1.-353's shape exactly: the freeze tool had no verb for the ruled operation |

## VERDICT — 2026-09-07 (no battery owed; `mod_sha1 737d70bf9331` untouched)
| # | MET? | evidence |
|---|---|---|
| P1 | ⭐ **MET, and the wall gained a second arm on the verifier's read** | **S1(i)** the export is asserted FRESH against the `.mod` it describes (`stamp.mod_sha1` == `git hash-object consumption_joint.mod` == `737d70bf9331`) — without it a re-pin that had not been re-exported would pass part (ii) silently; **S1(ii)** **all 10 T17 rows still match the live model** (`au_ecm_pac_binv/ih/mining/n/pq` and the five `*_pac_L1` lags), so the packet's `t` and `z` are about the values the model holds today |
| P2 | **MET** | `dd_twin/aux/phase6_estimation_table.py` → `phase6_estimation_report.txt`; verdicts parsed from **both** R1 tables with the source printed per row (`[R1-table]` / `[T17-appendix]`), so a verdict superseded by a later measurement cannot be quoted as if it still stood |
| P3 | ⭐ **MET** | **5 real callers** (`business_inv`, `dwelling`, `employment`, `mining`, `prices`) vs **2 mention-only files** (`consumption`, `consumption_design2`) — the rule is seen to discriminate, and the guard FAILS if it ever rejects nothing |
| P4 | ⛔→✅ **MET** | no `.mod`, no coefficient, no pin, no wall; `dynare/` clean |
| P5 | **MET** | `OK` gains `PARKED`; new **S6** requires a PARKED row to cite a register entry **and name the ruling it waits on** — a park that names no ruling is indistinguishable from an abandoned row. ⭐ **BOTH ARMS RECORDED, not asserted** — `dd_twin/aux/phase6_s6_control.txt`: note-names-no-ruling ⇒ `S6 6: PARKED but its note names no ruling it waits on`; register-does-not-exist ⇒ `S6 6: PARKED cites register '§1.-999' which does not exist`. ⛔ **The first form of the test was too loose** (`\bR-?[A-Z0-9]+\b` matches `RULINGS`, `REVERTED`, any all-caps R-word) and is tightened to a real ruling token; arm 1 is run against a note containing exactly those words |

**Clause line:** clauses 1–5 not engaged — nothing measured against a wall, nothing tuned. ⚖ **PARK.** **Settles:**
1. ✅ **ACCEPTANCE ITEM 4 IS MET IN ITS SECOND FORM, AND THE FINDING IS THE DELIVERABLE:** `research/ecb_ladder_2026-09-02/CUTOVER_MEMO_PHASE6.md`. **Phase 6's MEASUREMENT work is complete; its EXECUTION work is entirely gated on rulings**, plus one leg blocked by an earned data absence no ruling can lift.
2. ⭐⭐ **LEG (a) IS A DECISION, NOT A MEASUREMENT.** Ten speeds: **3 KEEP-PORTED decided on measured insignificance** (t 1.07/1.46/1.50 — the twin's data cannot bind), **1 KEEP-PORTED with data** (fiscal, R² 0.0034), ⚖ **2 ESCALATED** (`mining` t **3.465** / z +29.03; `prices` t 2.711 / z +10.01), **5 with no native estimate at all**. Plus `policy`'s π-leg (t +3.03) and `financial`'s ρ_s (no s.e.), which are not `au_ecm_pac_*` and appear in no such row.
3. ⛔⭐⭐ **"RULE IT IN" IS NOT A ONE-LINE CHANGE, AND THE COST IS MEASURED, NOT FEARED.** `mining`'s native speed is 9.4× slower and takes the parking horizon **Q217 → Q866**, past the solver's `T_valid` **520**, so **WALLS T2/T3 GO UNAVAILABLE** — the twin's own long-run ToT test stops being evaluable. `employment` flips a PARITY-3 sign the ported speed gets right; `business_inv`'s magnitude "match" is bought by cutting the channel that carries ≈ 87 % of its response.
4. ⛔⭐⭐ **NEW, MEASURED HERE: ONE MCE HOST CANNOT BE RE-ESTIMATED AT ALL.** `consumption.m` has **no `pac.estimate.nls` call any more** — so the literal instruction cannot be carried out on `AU_HH_COR` without **restoring an estimator**, a behaviour change rather than a park. Its "archived native" is the **ported** value, and the block's own comment says so.
5. ⛔⭐⭐ **LEG (b) IS BLOCKED BY A RULING ON EITHER READING, AND MY FIRST HEADLINE SAID OTHERWISE.** The companion is **GENERATED** from production's compiled model (`make_belief_core.py`, **15 of production's 19** shared states, "DO NOT EDIT BY HAND"), so replacing it with AU estimates is a **§1.-136 override** and a *generator* change. A first draft of this line read *"blocked by an earned data absence, NOT by a ruling"* — **wrong, and the verifier struck it**: `piQ` is one of the **four states the companion does not carry**, so on the *re-estimate the carried 15* reading it is irrelevant and the blocker is §1.-136; on the *expand to 19* reading §1.-191 closes it. **On both readings the operative blocker is a RULING.** What the earned `DATA:` blocker (§1.-191 — the non-mining VA deflator is not constructible from this repo) actually does is **bound what any ruling could buy**: the companion cannot reach production's 19 states here, whatever is ruled. ⚠ Which of the two readings leg (b) meant is **R-CUT-3**, not this row's.
6. ⭐ **THE STATUS VOCABULARY HAD NO WORD FOR THE SANCTIONED OUTCOME**, so Check O gained one rather than a false status being written. Third instance this session of *the tool has no verb for the ruled operation* (§1.-353's freeze, 5.6f's guard, this).

**Next:** Phase 6 waits on **R-CUT-1/2/3** (memo §3). Open and independent of them: `5.6g`, `5.6h`, `5.6i`, `4b-M1`, `3.8C`, `M10`, and 5.3's owed ticket mappings.
