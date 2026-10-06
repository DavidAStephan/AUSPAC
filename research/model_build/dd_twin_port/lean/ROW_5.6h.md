<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 737d70bf9331 | repo-head: b141e2b8 | written: 2026-09-07 -->
# ROW 18 (ledger 5.6h) — CHECK MF's S4: ADVISORY OR BLOCKING? RULED **BLOCKING**
Tag: L49A (battery of record — a RULING plus a demonstrated control; no `.mod`, no battery owed)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/aux/check_mce_form.py, research/model_build/dd_twin_port/lean/ROW_5.6h.md
Snapshot: research/model_build/dd_twin_port/lean/snap_5.6h/

## Object
§1.-354 (row 5.6f) found `check_mce_form.py`'s S4 **lying about its own code**: comment and printed
line both said *"ADDITIVE ONLY (does not affect Check MF's verdict)"* while the code sets
`fail = True`. 5.6f corrected the **sentence** and changed **no behaviour**, because which of the two
is right is a **design question, not a fact** — filed here. Taken under the principal's standing
authorisation (`NEXT_SESSION_PROMPT_CLOSE_THE_AUDIT.md` §5(4)).

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | ⭐ **CONTROL, MUST BE SEEN TO FAIL** — with `HYB` pointed at a file carrying `PE_MCE_` tokens, S4a/S4b FAIL, **`CHECK MF (MCE form): FAIL`** is printed and the **exit code is 1**; unmodified, exit 0 | ⛔ **THE RULING IS ABOUT A BEHAVIOUR, SO THE BEHAVIOUR MUST BE DEMONSTRATED, NOT READ OFF THE SOURCE.** §1.-359 was the cost of trusting a control that could not fire: if the exit code were 0, the code would be *advisory* and the ruling would be describing something the file does not do |
| P2 | **no live text anywhere still claims S4 is advisory** — the withdrawn wording survives only in the register, the 5.6f row file and its snapshot, which are **history and are not touched** | a live source or doc still saying "additive only" would make the ruling false on arrival |
| P3 | ⛔ **KILL / SCOPE**: **no behaviour changes.** The ruling ratifies what the code does; a row that also *changed* the code would be ruling and implementing in one step with nothing to compare against | any change to S1–S5's logic |

## VERDICT — 2026-09-07
| # | MET? | evidence |
|---|---|---|
| P1 | ⭐ **MET** | `S4 (hybrid form guard): FAIL — S4a FAIL … S4b FAIL: a PE_MCE_ token is present`, `CHECK MF (MCE form): FAIL`, **exit 1**; unmodified **exit 0**. The blocking behaviour is **demonstrated** |
| P2 | **MET** | live grep finds the withdrawn wording only in `research/open project issues.md` (§1.-354), `research/model_build/dd_twin_port/lean/ROW_5.6f.md` and `research/model_build/dd_twin_port/lean/snap_5.6f/` — all history. The live line already reads *"an S4 FAILURE DOES carry Check MF to FAIL"* |
| P3 | ⛔→✅ **MET** | the diff is the ruling note only; S1–S5 logic byte-unchanged; no `.mod`, no pin, no wall |

**Clause line:** clauses 1–5 not engaged. ⚖ **RULED — BLOCKING.** **Settles:**
1. ⚖ **S4 IS BLOCKING, AND THE REASON IS THIS FILE'S OWN SUBJECT.** A guard that detects a **wrong hybrid form on disk** and then lets its verdict pass would **document itself wrongly** — the exact defect 5.6f closed one sentence above. Advisory would have made Check MF a guard that reports the hazard it exists to stop and then says PASS.
2. ⭐ **THE HAZARD IS LIVE, NOT HYPOTHETICAL.** `consumption_joint_hyb.mod` is a **generated, gitignored** artefact and **two producers can overwrite it** (`rb3a_probe.m:52`, `rb3a_termcond_probe.m:16`) — which is why Check MF exists at all (its own header: *"nothing was watching which form sat on disk"*).
3. ⭐⭐ **A RULING ABOUT A BEHAVIOUR IS DEMONSTRATED, NOT READ OFF THE SOURCE.** §1.-359 was the cost of trusting a control that could not fire. The exit code is checked in both directions, in the row.
4. **Reversal:** a register entry re-opening 5.6h. Nothing depends on the choice but Check MF's own exit code.

**Next:** Tier A continues — 5.3's owed ticket mappings, then Check Z's 41 and Check BR's 1.
