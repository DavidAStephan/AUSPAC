<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 737d70bf9331 | repo-head: e3ae3572 | written: 2026-09-08 -->
# EMPLOYMENT FIRST — the driver for the next few rows

⛔⛔ **THIS DRIVER IS SPENT AND SUPERSEDED IN FULL by `WORKFLOW_UNBLOCK_2026-09-08.md`.** Its queue ran
(§1.-369/-370), its §2 state is STALE, and its §3 terminal step was falsified by the row it ordered
first. **Only its §5 STANDING AUTHORISATIONS are still live**, and the successor cites them by number.
Read the successor instead.

**Supersedes `NEXT_SESSION_PROMPT_CLOSE_THE_AUDIT.md` for the QUEUE only. Its §1 row cycle, §3
budgets, §5 authorisations and §6 traps still bind and are re-stated below rather than cited.**

⚖ **The principal's standing instruction holds: finish it yourself, do not pause for review.** Every
ruling below carries a reversal path; none re-opens a CLAUDE.md closed item.

---

## §0 THE RULE
**THE MACHINE WRITES THE EVIDENCE, YOU WRITE ONLY THE VERDICT.** Never `cat` a report into the
conversation — `grep` the lines you need. A number in prose and in no artefact is not a measurement.
**Quote the battery you are sealing, never a digest.**

## §1 THE ROW CYCLE — seven steps, at most TWO subagent calls per row
1. **PREREG** — `research/model_build/dd_twin_port/lean/ROW_<id>.md`: `Tag:` / `Clauses:` / `Files:` / `Snapshot:`, the OBJECT,
   then predictions **with bands** and at least one control **that can be seen to fail**.
2. **BUILD** — one `ladder-coder` call, brief ≤ 15 lines, return ≤ 25 lines.
3. **PRE-BATTERY CHECK** — `python3 dd_twin/aux/check_stage.py <id>` must PASS.
4. **RUN** — `zsh dd_twin/run_step.sh <TAG>` (~14 min), or the probe's runner. MATLAB at
   `/Applications/MATLAB_R2026a.app/bin/matlab`, **one at a time**, background, poll.
5. **VERDICT** — into the same row file: prediction by prediction, then one clause line, then LAND /
   REVERT / PARK / RULED.
6. **VERIFY** — one `ladder-verifier` call, pre-tasked to hunt the next framing over-claim.
   ⛔ **It stopped a row TEN times on 2026-09-07/08 and was right every time.** A second call is
   justified whenever a STOP changes a conclusion — say so in the row.
7. **FILE + COMMIT** — register entry, ledger row, SYNTHESIS sentence, `git commit` + `git push`.

**Budgets, walls not guidance:** `ROW_<id>.md` ≤ **60 lines**; register entry ≤ 8 lines of substance;
SYNTHESIS **one sentence per row**; session report only if a phase closes.
⭐ **`ladder-verifier` runs on `opus`** — the Fable default hit a model rate limit on 2026-09-07.

## §2 STATE AT HANDOVER — ⛔ **STALE, DO NOT USE** (superseded 2026-09-08 by
`WORKFLOW_UNBLOCK_2026-09-08.md` §C). Three lines below are now FALSE: Check O is **0 OPEN / 7
BLOCKED** (not 1/6), **Check W PASSES** (not FAIL), and the Tier-E versioned re-freeze is **SPENT**
(not unused) — §1.-369/-371. Kept as the record of what was true on the morning of 2026-09-08.
### [superseded] §2 STATE AT HANDOVER (verified 2026-09-08, repo-head `e3ae3572`, tree CLEAN)
- twin `mod_sha1 737d70bf9331` · endo 373 (aux 66) / orig 307 | exo 122 | param 738. Clauses
  `10cca76ef3d2`. Coverage **157/377 = 41.6 %** (ratchet holds, UNADJUDICATED 0).
- Guards: **A GREEN · B C D F H L MF MJ O Q R S T U V X PASS · Z FAIL(41) · BR FAIL(1) · W FAIL(1)**.
  Z and BR are adjudicated OPEN (row 5.3c: **0 of 41 and 0 of 1 closable**). ⭐ **Check W's FAIL is now
  ONE benign line** — `rb3a_probe_report.txt`'s `before/` vintage, `bdd831ad → 6d567476`, which is
  4b-M1's authorised refresh. **The Tier-E versioned re-freeze (§5(3)) is its remedy and is unused.**
- Check O: **85/100 LANDED/RULED, 1 OPEN (`3.8C`), 6 BLOCKED**. Acceptance items **3, 4, 5, 6 met**;
  **1 and 2 are the only ones open.**
- Phase 3 is **un-parked for BUILDS**; **revert #1 is spent (row 3.1)**. **Two more consecutive
  Phase-3 build reverts re-park it.** Do not spend one on a row you can predict will fail.

## §3 THE QUEUE — RE-ORDERED ON EVIDENCE, and the re-ordering is the point
⛔ **THIS §3 IS SPENT AND ITS TERMINAL STEP IS REFUTED — READ THE BULLETS BELOW WITH §1.-369/§1.-370 BESIDE THEM.** `3.8C` was run first as instructed: it **BUILT, MEASURED and REVERTED** (§1.-369, clause 3 KILL ×5), and `3.6`'s re-check then **falsified the "once 3.8C has moved the employment block" step** (§1.-370). Check O now reads **0 OPEN, 7 BLOCKED**, so this queue has no actionable row left.

⭐⭐⭐ **`3.8C` GOES FIRST, NOT `3.2`.** The old queue put `3.6` near-last, but row 3.1 measured its
object as the thing the whole FX chain waits on. Four grounds, all from artefacts:
1. `3.8C` is the **only OPEN row**; the six FX rows are BLOCKED.
2. Row 3.1's `eps_g/RER` clause-3(b) kill is **deterministic** — `+0.00504448` against §1.-306's
   `+0.00504458`, twelve landed rows apart — and its named blocker is **3.6's object**, the Taylor
   input `unemployment_gap_pp ← employment`. That is the employment block, which is `3.8C`.
3. The class-band table says it directly: `eps_g/policy_rate_ann_pp` is twin **−0.0694 WRONG-SIGNED**
   against production **+0.2495 INSIDE** the 0.22..0.28 band, and `eps_g/unemployment_rate_pp` twin
   −0.1234 against production −0.3147 INSIDE. **Twin-own misses on legs where production is fine.**
4. `employment` is the **largest unported block: 16 of 62** ATTRIBUTED(unported:*) legs.

**IN THIS ORDER. One row at a time — never a joint stage (§1.-324's lesson).**
- **`3.8C`** — R22(β): `log(AU_N) = AU_NSTAR_L + AU_N_LEVEL` as a definition, the PAC host moved onto
  `AU_N_LEVEL` with a stationary target. Large: its own prereg, its own battery. Retires
  `AU_N_O`/`au_emp_scale`/`au_e…`. **Acceptance item 2's last Phase-4 row is `4b-M6`; this is Tier D's.**
- ⛔ **`3.6` — DONE, AND THIS BULLET'S OWN PREMISE IS REFUTED (§1.-370, 2026-09-08).** It read: *"the `eps_g`
  policy-rate sign object, once 3.8C has moved the employment block. Re-check whether it is still BLOCKED
  behind 3.3 **on evidence**, not on the ledger's old note."* [superseded] **The re-check was run and it
  falsified the "once 3.8C has moved the employment block" step:** R22(β) moves **every leg in 3.6's named
  chain by ≤ 0.393 %** and leaves `eps_g/policy_rate_ann_pp` wrong-signed at −0.06967 against cert +0.249476,
  because `eps_g` never moves `AU_NSTAR_L`. **3.6 STAYS BLOCKED on 3.3.** ⚠ Grounds (2)'s antecedent and (3)
  above are **re-confirmed, not falsified** — what fails is only their terminal identification of "the
  employment block" with R22(β)'s **basing**. See `research/model_build/dd_twin_port/lean/ROW_3.6.md`.
- **then the FX chain** `3.2` → `3.3` → `1.3` → `3.7` → `3.5` → `3.4` — ⛔ **but this bullet's stated
  reason is VOID (§1.-369/§1.-370):** *"re-testing whether 3.1's deterministic kill survives an employment
  block that no longer eases the policy rate on `eps_g`"* [superseded]. **There is no such employment
  block:** R22(β) was built, measured and REVERTED, and it was **inert on `eps_g` anyway** (≤ 0.393 % on
  every leg of that chain), so `eps_g/policy_rate_ann_pp` is unchanged at −0.0694. ⚠ **And 3.8C measured a
  NEW obstacle for this chain:** three of the §1.-324 killers (`eps_pop_bar/RER`, `eps_ustar/RER`,
  `eps_ustar/exports_pct`) flip under an **employment** change too, so they are sensitive to at least two
  blocks — read §1.-369 settle 2 before spending a Phase-3 revert here.
- **Tier D tail:** `5.5` (the `+ tp` term into `AU_I10Y_GAP`), `1.2b`, `1.4`, `2.5`, `4b-M6`.
- **Tier E — THE CLOSE:** full battery; every §4 item-5 wall; the Check W **versioned re-freeze**
  (§5(3)); a session report, because phases close.

⭐ **`3.2` IS ALREADY BUILT AND VERIFIED** — `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_3_2.py`, 14 anchors
all resolving on the unmodified tree, its 15-term `AU_PV_I_UIP` literal **byte-equal** to the joint
script's, and it **never routes through `AU_I10Y_GAP`**, so row 3.2 is genuinely solo-buildable. It
costs nothing to hold. ⛔ **Do not run it yet:** it replaces `au_s_uip × AU_I10Y_GAP`, which row 3.1b
established is the twin's **entire** Q1 FX response, so it will breach `FX_Q1_POS_PIN` — and there is
**no licence to score that as anything but a clause-1 wall failure** (see §4).

## §4 THE FX-Q1 SITUATION — READ THIS BEFORE ANY FX ROW
Row 3.1b asked what `FX_Q1_POS_PIN` is a number **of** and **closed PREMISE FALSE** (§1.-368).
- ✅ **What stands, and it is twin-internal:** the twin's entire Q1 FX response is **one** term,
  `−au_s_uip*AU_I10Y_GAP(1)` = −0.3400358480 × 0.121351 = **−4.126369e-02** against a measured
  −0.041246, and `financial.mod:289` calls that coefficient **"ESTIMATED (not ported)"**. **The pin is
  set on an un-ported approximation.**
- ⛔ **What does NOT stand:** any comparison of that with production's `s_gap(Q1)`. **Two mismatches.**
  (i) `financial.mod:284-286` — production's `s_gap` is **FRACTION**, the twin's `AU_S_GAP` is
  **PERCENT (100·log)**; subtracting them raw was out by **≈ 92×**. (ii)
  `monetary_irf_report.txt:115-117` — the twin's is a **NOMINAL TWI gap**, production's a **REAL
  exchange rate gap**, and its **magnitude leg "is not strictly comparable and is reported rather than
  leaned on."**
- ⚖ **CONSEQUENCE: no scoring rule exists. §5(2)/R17 stands exactly as written**, on its arithmetic
  ground. An `FX_Q1_POS_PIN` breach is a **clause-1 wall failure** until a row establishes otherwise
  **on commensurable objects**. ⛔ **Do not re-invent the rule I withdrew.**

## §5 STANDING AUTHORISATIONS — carried forward, each reversible by a register entry
1. ⚖ **PHASE 3 IS UN-PARKED FOR BUILDS**, the three-revert rule **re-armed**: **#1 is spent**; two
   more consecutive build reverts re-park it, the finding is written, and the session moves to Tier D.
2. ⚖ **R17: the first `fx_q1_pos` re-pin after a lagged-10y stage is an ADJUDICATED RE-PIN**, its
   reason written into the pin row; the ratchet is not widened and no other pin moves. **Unused.**
3. ⚖ **ONE VERSIONED CHECK-W RE-FREEZE, AT TIER E ONLY**, on R6's conditions — **walls first, seal
   second**. `freeze_parity_record.py --refreeze --register="<entry> <date>"`. **Unused.**
4. ⚖ **Provisional rulings on any BLOCKED row** where the evidence is filed — memo with options, the
   option taken, its falsifier, its reversal (§1.-320's shape).
5. ⛔ **NOT AUTHORISED:** re-opening a CLAUDE.md closed item; editing `dynare/` (a production defect
   is a **ticket**); widening any wall, tolerance or ratchet to make a stage pass; changing the HY
   exhibit's solver path; re-opening R-CUT-1.

## §6 THE TRAPS — 2026-09-07/08 cost these, do not re-pay them
1. ⛔⭐⭐⭐ **TWO TAUTOLOGICAL CONTROLS IN ONE SESSION, BOTH MINE.** 5.3b's C4 re-ran the predicate that
   *defines* its own verdict; 4b-M1's K8 "isolated arm" could not move because **no backward script
   reads the switch it varied**. **Before quoting a control's zero, ask what would have made it non-zero.**
2. ⛔⭐⭐⭐ **THE 100× SEAM, IN A SCRIPT WHOSE ONLY JOB WAS TO SIZE A NUMBER** (3.1b). Two unit classes:
   *percent* and *fraction*. **Any cross-class arithmetic needs a visible `/100` or `*100`.**
3. ⭐⭐⭐ **A MAGNITUDE COMPARISON WEARING A MEASUREMENT'S CLOTHES — THREE TIMES.** 5.6g compared reach
   at a **fixed absolute** tolerance across objects three orders apart (40–90 quarters became **1–2**
   scale-free); 3.1b compared across unit classes *and* objects. **Normalise, then compare.**
4. ⭐⭐ **A CONTROL'S REFERENCE IS ITSELF A CLAIM — five defects in two new scripts.** A verdict-string
   equality that missed `DEFECT · NEAR(chain)`; a `+` in a block name; a case class; a leading-label
   parse that reported **the parser's silence as the world's**; and an R8 reader that took membership
   from a pin note and returned ONE where the register says ZERO — **it would have exempted a kill.**
5. ⭐⭐ **WHICH SCRIPT PRODUCES THE EVIDENCE?** K8's "0 differing lines" was **a file compared with a
   copy of itself** (`run_pf_battery` writes none of those five); then `run_parity` died for want of
   `run_pilot` and wrote a **truncated** report; then `run_parity` turned out **not to be the runner**.
6. ⭐⭐ **A GUARD LYING ABOUT ITS OWN PROVENANCE**, twice: `clause3_scan` printed the wrong source
   file, and 3.1b claimed a "live report" that **regexes the number out of the failing probe itself**.
7. ⭐⭐ **A CONJUNCTION IS NOT A PROPERTY OF EITHER CONJUNCT.** Row 3.1 licenses only *3.1 alone is not
   SUFFICIENT*; it **suppresses** the channel its non-flipping legs ride on, so their non-flip is what
   a **necessary conjunct** would also produce.
8. ⭐⭐ **THE TOOL HAS NO VERB FOR THE RULED OPERATION — ADD THE VERB.** `DD_TWIN_FIN` was added in
   `build_joint_mce.m`'s own `DD_TWIN_ANCHOR0` idiom so R1's read-only K7/K8 could run at all.
9. ⭐⭐ **`run_pilot` RUNS BEFORE `run_pf_battery`, AND `cutover_package.m:271-279` QUOTES THE PF
   REPORT BY `fileread`.** So on **every** battery that line is **one run stale**; it only became
   visible because row 3.1 moved the verdict, and Check W caught it. **Re-run the pilot alone after a
   revert battery**, or read that line as belonging to the previous run.
10. ⭐ **BEFORE CALLING PROSE FALSE, DATE IT** (`git log -S`), then test it — 4c-H7's own shape.
11. ⭐ **A CORRECTION IS A NEW CLAIM AND NEEDS ITS OWN CHECK.** Two landed register entries were
    corrected in place this session, the withdrawn text quoted, and **no verdict moved** either time.
12. ⛔ Never `git checkout`/`restore`/`stash`. On a REVERT, restore from `snap_<id>/` **by file copy**.
13. ⛔ Never commit an aborted or reverted battery token (`L54A.done` was deliberately not minted).
14. ⭐ **Two Dynare compiles in one MATLAB session contaminate the second model** — one horizon or one
    regime **per process**, with a stamped gitignored `.mat` handoff.

## §7 INSTRUMENTS BUILT THIS SESSION — reuse them, do not rebuild them
| tool | what it answers |
|---|---|
| `dd_twin/aux/clause3_scan.py` | clause 3, **mechanically**: `t1b_sign_ok` moves pre-vs-post, the §1.-299 refinement, the R8 block read from `STANDING_CLAUSES.md`, and pre-registered kill risks printed whether or not they moved |
| `dd_twin/aux/sweep_ratchets.py` | *is any Check Z / Check BR row closable today?* — re-runnable after every landing |
| `dd_twin/aux/miss_adjudicate.py` | the P-table **direction test**: a naming match is not an attribution |
| `dd_twin/aux/fx_q1_object.py` | the FX-Q1 disclosure, **with no distance computed** (§4) |
| `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_3_2.py` | row 3.2, solo, verified, unrun |
| `research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/run_k7k8_fin_on.sh` + `k7k8_adjudicate.py` | K7/K8 read-only with FIN on, restore-enforced |
| `dd_twin/probes/pf_termreach_probe.m` + `_join.m` | terminal-PE reach, scale-free, two horizons |

## §8 STILL OWED
- **Six new P-entries** (row 5.3b): aggregate export RER entry terms; monetary→consumption;
  permanent-ToT→GDP and →RER; world-demand→imports; FX→unemployment (R0/HY).
- The **PF cell** of `eps_s/unemployment_rate_pp` routes to **`3.8C`** — measure it there.
- **Acceptance items 1 and 2** are the only ones open.

## §9 WHEN YOU FINISH
Session report (phases close), `MEMORY.md` updated, tree clean, everything pushed. **If a row's
premise turns out to be false, say so and stop the row — that is a result** (3.1b is this session's
worked example). If Phase 3 re-parks under §5(1), that is also a result: write it, and close the
acceptance list with the finding rather than with a build.
