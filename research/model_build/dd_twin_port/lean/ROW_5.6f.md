<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 8372187 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-07 -->
# ROW 12 (ledger 5.6f) — pf_termpe.m's FALSE HALF-LIFE PROSE, CORRECTED AND MADE SELF-ASSERTING
Tag: L49A (the battery of record — this row makes NO computational change; no battery is owed)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/model/pf_termpe.m, dd_twin/aux/check_mce_form.py, research/model_build/dd_twin_port/lean/ROW_5.6f.md
Snapshot: research/model_build/dd_twin_port/lean/snap_5.6f/

## Object
`pf_termpe.m:21-27` asserts, as a LIVE property of the model, that a wrong terminal value decays at
`(1-ec)*beta` with **"half-lives of 4 to 14 quarters, so at the slow end a terminal error is still
13% of itself 40 quarters earlier."** §1.-350's terminal-window probe derived the band from the
compiled model as **[0.871, 5.722] q**. The row corrects the sentence and — because Phase 6
RE-ESTIMATES exactly the `ec` speeds this band is made of — does not leave a second typed number to
go stale: the band becomes **CHECKED** by Check MF, the guard that already parses the generated
`consumption_joint_mce.mod`.
⛔ COMMENT-ONLY in `pf_termpe.m`. `pf_termpe` is called inside every wall-bearing PF exhibit and 7 of
the 11 SEALED reports (§1.-353) come off those runs, so **one added `fprintf` would drift the record
re-frozen one commit ago**. No runtime change, no printed output, no new field.

## Controls measured AT SPEC TIME (stated as such — not pre-registered blind)
| # | control | measured |
|---|---|---|
| C1 | INDEPENDENT re-derivation, from the three sources `build_joint_mce.m:106/171` itself uses — the `PE_MCE_<H> = (1-<ec>)*<beta>*PE_MCE_<H>(+1)` lines of the GENERATED `consumption_joint_mce.mod`, `ec` from `dd_twin/aux/twin_model_object.json`, `beta_pac` SUBSTITUTED in that text — must reproduce the probe's band, or the probe's number is a probe artefact | 6 hosts parsed; **[0.871, 5.722] q** — reproduces `pf_terminal_window_report.txt:127-134` to 3 dp |
| C2 | the withdrawn pair's INTERNAL consistency: does "14 q" imply "13 % at 40 q"? | `aa` with `aa^40 = 0.13` is 0.950273 ⇒ **13.59 q**. **Self-consistent** — so this is ONE wrong band, not two independent slips |

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | ⛔ **KILL** — **no host in the compiled model COULD produce the withdrawn claim**: a 14-q half-life needs `ec = 0.028882`, and the slowest of the six live hosts is `au_ecm_pac_binv = 0.096`. Even over ALL TEN `au_ecm_pac_*` (four are not MCE hosts) the band tops out at **9.989 q** (`au_ecm_pac_m`) | if ANY live `ec <= 0.0289` existed the claim would be defensible for some host and **the correction itself would be wrong** — this must be able to fail |
| P2 | ⛔ **KILL / SCOPE** — the `pf_termpe.m` diff is **comment-only**: every changed line starts with `%`, and `dd_twin/model/consumption_joint*.mod` is byte-identical (`mod_sha1 737d70bf9331`) | a changed code line makes this a code row that owes a battery — **STOP and re-file** |
| P3 | Check MF gains **S5**, which RE-DERIVES the band by C1's route and compares it against the band **PARSED out of `pf_termpe.m`'s prose**, at the prose's OWN precision (3 dp) — never typed in the guard, never typed twice | a typed constant in the guard is trap 3 (the "derive walls from the source's precision" trap): it would pass by construction |
| P4 | ⭐ **S5 MUST BE ABLE TO FAIL** — a scratch copy with one digit of the quoted band changed makes S5 **FAIL** and name both numbers; the unmodified file **PASSES** | a control that cannot be seen to fail proves nothing (§1.-56) |
| P5 | S5 **SKIPS, never FAILS, when the recursion lines are absent** (a clean checkout, or the hyb/Form-A .mod on disk) — S4's own idiom | a guard that fails on a clean clone breaks the T1 clean-clone leg |
| P6 | Check MF's S1-S4 verdicts are **unchanged**, and the guard sweep's other 22 checks are untouched | S5 is additive; a moved verdict elsewhere means I edited more than I declared |

## VERDICT — 2026-09-07 (NO battery owed: comment + MATLAB-free guard, `mod_sha1` untouched)
| # | MET? | evidence |
|---|---|---|
| P1 | ⛔ **REFUTED — my premise was wrong, and the verifier's read is what found it** | P1 claimed no host **could** produce the withdrawn band. **It was the model.** At `cdcb0908` (2026-08-21, §1.-81) the twin carried **TEN** PE hosts on its own ESTIMATED speeds, slowest `au_ecm_pac_g = 0.0283618` ⇒ band **[4.26, 14.15] q** and **14.1 %** at 40 quarters — *"4 to 14 quarters ... 13 %"*, correct as written. It stopped being true at **`764c55ae` (2026-08-24, §1.-157)**, which re-pinned the ec speeds to production's AND cut the hosts ten→six **in one commit**. ⇒ the label is **`[SUPERSEDED]`, not "FALSE"**, exactly as CLAUDE.md's Check G doctrine requires; P1's kill clause fired **on the vintage the sentence describes** |
| P2 | ⛔→✅ **MET** | `git diff -U0 dd_twin/model/pf_termpe.m`: **0 changed lines that are not `%` comments**; `consumption_joint*.mod` untouched, `mod_sha1 737d70bf9331`; `checkcode` reports only the two pre-existing warnings (globals L123, unused L179) |
| P3 | **MET, and widened to 9** | Check MF **S5**: band, host count + beta, the extreme hosts and their `ec`, the 20- and 40-q survivals, the count under 1 % at 20 q, the all-ten band **and its non-host count** (S5i, added on the verifier's read), and the `ec` a 14-q half-life needs. Sources are the three `build_joint_mce.m:106/171` itself uses — the GENERATED `.mod`'s `PE_MCE_` lines (which carry the ec NAME and the beta VALUE) and `twin_model_object.json`. Compared **at the prose's own precision**; the guard holds no constant of its own |
| P4 | ⭐ **MET, both directions** | one digit (5.722→5.723) ⇒ `S5a: prose says 5.723, model gives 5.722`, **FAIL, exit 1**; **deleting** the phrase ⇒ `S5a: the guarded phrase is GONE`, also FAIL. Both fired again for real mid-row: reframing the paragraph dropped the S5g/S5h sentences and **the guard failed the row**, which is how a ratchet is supposed to behave |
| P5 | **MET** | pointed at a `.mod` with no `PE_MCE_` recursion (the hyb file), S5 prints **SKIPPED** and is not the cause of the exit code |
| P6 | **MET** | sweep: **B/F/C/V/R/T/S/L/X/Y/D/U/W/A/H/O/MJ/MF/Q PASS, Z FAIL(41), BR FAIL(1)** — identical to §1.-353's exit state, both adjudicated OPEN. Check MF S1–S4 verdicts unchanged |

**Clause line:** clauses 1–5 not engaged — no model change, no leg, no pin, no threshold. ⚖ **LAND.** **Settles:**
1. ✅ **THE STALE BAND IS SUPERSEDED IN PLACE AND THE REPLACEMENT IS CHECKED, NOT TYPED:** `[0.871, 5.722] q`, 0.787 % at 40 quarters where the file said 13 %.
2. ⛔⭐⭐⭐ **THE ELEVENTH FRAMING OVER-CLAIM, AND IT WAS THE ROW'S OWN THESIS.** I called the sentence FALSE and built the row on "the model could never have produced it". The model **did** produce it, three weeks earlier. The mechanism I failed to rule out is the one this repo warns about most loudly — **the numbers moved under a sentence nobody re-read**. Deciding a claim is false without checking *the vintage it was written against* is the same error as quoting a stale value, run backwards. ⚠ The pre-tasked verifier hunt caught it, for the second row running.
3. ⭐⭐ **AND THE CORRECTED READING IS THE STRONGER FINDING.** "An author slipped" indicts nobody who is still here. "**A correct sentence went on standing for three weeks after a re-pin moved its inputs by a factor of three**" is a live property of the repo, and it is exactly why the replacement had to be a **guard** and not a better number: Phase 6 re-estimates these same `ec` speeds.
4. ⚠ **WHAT THE RE-PIN COSTS §1.-81 IS OPEN, AND ASSERTED IN NEITHER DIRECTION.** Its measured claim (PE dragged to ~zero by T, ratios 0.89–1.18) is sound at its vintage and untouched. The *other* half — that the error is visible deep inside the window — rested on the slow decay: at [4.26, 14.15] q an error at T reached the middle of the window; at [0.871, 5.722] q it does not. ⛔ But "reach" here is **only the recursion's own eigenvalue**; a PE error also reaches the window through the LEVEL equations the host feeds, which this arithmetic cannot see. **Filed as 5.6g.**
5. ⛔⭐⭐ **F1 (FOUND WHILE EDITING): `check_mce_form.py`'s S4 CARRIED A FALSE CLAIM ABOUT ITS OWN CODE** — comment and printed line both said "ADDITIVE ONLY (does not affect Check MF's verdict)" while the code sets `fail = True`, so an S4 failure **does** carry Check MF to FAIL and exit 1. False only on the branch where it means anything, and **that branch has never fired**. Advisory-vs-blocking is a DESIGN question ⇒ the sentence is corrected, behaviour is untouched, and the choice is filed as **5.6h**.
6. ⭐ **"TEN PE STATES" IS MARKED `[VINTAGE]`, NOT REWRITTEN** — §1.-81's host count; the live build rewrites six (derived). The 0.89–1.18 ratio has not been re-measured on them.

**Next:** Phase **6** (estimation + cutover memo) is the last acceptance item; also `5.6e`, `5.6g` (NEW), `5.6h` (NEW), `4b-M1`, `3.8C`, `M10`, and 5.3's owed ticket mappings.
