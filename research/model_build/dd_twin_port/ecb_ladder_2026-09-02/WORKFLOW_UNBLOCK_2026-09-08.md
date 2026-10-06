<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 737d70bf9331 | repo-head: 29a74fa9 | written: 2026-09-08 -->
# THE UNBLOCK WORKFLOW — a route through the 7 BLOCKED rows and the 1 unbuilt one

**Supersedes `NEXT_SESSION_PROMPT_EMPLOYMENT_FIRST.md` ENTIRELY.** ⛔ **Do not read that file's §2 —
it is STALE** (it says `1 OPEN / 6 BLOCKED`, `W FAIL`, and the Tier-E re-freeze "unused"; all three are
now false). Its **§5 STANDING AUTHORISATIONS** are the one part still live and are cited by number below.
Everything else a session needs is **in this file**: read it and start at Tier 0.

⚖ **The principal's standing instruction holds: finish it yourself, do not pause for review.** Every
ruling below carries a reversal path; none re-opens a CLAUDE.md closed item.

---

## §A THE RULE
**THE MACHINE WRITES THE EVIDENCE, YOU WRITE ONLY THE VERDICT.** Never `cat` a report into the
conversation — `grep` the lines you need. A number in prose and in no artefact is not a measurement.
**Quote the battery you are sealing, never a digest.**

## §B THE ROW CYCLE — seven steps, at most TWO subagent calls per row
1. **PREREG** — `research/model_build/dd_twin_port/lean/ROW_<id>.md`: `Tag:` / `Clauses:` / `Files:` / `Snapshot:`, the OBJECT,
   then predictions **with bands** and at least one control **that can be seen to fail**.
2. **BUILD** — one `ladder-coder` call, brief ≤ 15 lines, return ≤ 25 lines.
3. **PRE-BATTERY CHECK** — `python3 dd_twin/aux/check_stage.py <id>` must PASS.
4. **RUN** — `zsh dd_twin/run_step.sh <TAG>` (~15 min), or the probe's own runner. MATLAB at
   `/Applications/MATLAB_R2026a.app/bin/matlab`, **one process at a time**, background, poll.
5. **VERDICT** — into the same row file: prediction by prediction, one clause line, then LAND /
   REVERT / PARK / RULED.
6. **VERIFY** — one `ladder-verifier` call **on `opus`**, pre-tasked to hunt the next framing
   over-claim. ⛔ **It stopped a row FOUR times on 2026-09-08 and was right every time.** A second call
   is justified whenever a STOP changes a conclusion — say so in the row.
7. **FILE + COMMIT** — register entry, ledger row, SYNTHESIS sentence, `git commit` + `git push`.

**Budgets, walls not guidance:** `ROW_<id>.md` ≤ **60 lines** · register entry ≤ 8 lines of substance ·
SYNTHESIS **one sentence per row** · session report only at Tier 5 or the Exit.

## §C STATE AT HANDOVER (verified 2026-09-08, repo-head `dfe94b57`, tree CLEAN)
- Twin `mod_sha1 737d70bf9331` · clauses `10cca76ef3d2` · **coverage 157/377 = 41.6 %** (ratchet holds).
- Ledger **100 rows: 61 LANDED · 24 RULED · 7 REVERTED · 7 BLOCKED · 1 IN-PROGRESS**.
  Check O: **85/100 LANDED/RULED, 0 OPEN, 7 BLOCKED, 0 PARKED.**
- Guards: **A GREEN · B C D F H L MF MJ O Q R S T U V W X Y PASS · Z FAIL(41) · BR FAIL(1)**.
  ⭐ **Check W PASSES** — §5(3)'s one versioned re-freeze was **SPENT** at §1.-371 and a further one
  needs a **new authorisation**. Z and BR are adjudicated OPEN (row 5.3c: **0 of 41 and 0 of 1
  closable**). ⛔ **`0 OPEN` is NOT "nothing to do"** — Check O counts only the `OPEN` status; the
  IN-PROGRESS row `1.2b` is buildable today and is Tier 0's first item.
- Battery of record **`L55R`**. Phase 3 is **un-parked for BUILDS** with the three-revert rule re-armed,
  **#1 spent (row 3.1)**; `3.8C` was Tier D and did **not** spend one. **Two more consecutive Phase-3
  build reverts re-park it.**

---

## §0 THE DIAGNOSIS THIS WORKFLOW IS BUILT ON
⭐⭐⭐ **THE BLOCKAGE IS NOT SEVEN PROBLEMS. IT IS TWO, AND NEITHER IS A MODELLING DEFECT.**
All 7 BLOCKED rows (`3.4 3.5 3.6 3.7 3.8C 4b-M3 5.5`) wait on the Phase-3 FX chain (`3.1 3.2 3.3`,
all REVERTED). Those die on **clause 1** (`FX_Q1_POS_PIN`) and **clause 3** (sign flips). Read the two
kill sets against the legs' **own `why` fields** and they partition cleanly:

| root | legs it owns | the leg's own attribution | is it a model defect? |
|---|---|---|---|
| **ROOT A — the `eps_ustar` INSTRUMENT** | `eps_ustar/exports_pct`, `/policy_rate_ann_pp`, `/policy_rate_qtr_pp` (3 of 3.8C's 5 kills) | `ATTRIBUTED(unported:supply)` — *"shock-scoped: **the instrument object differs** — AU_UBAR exogenous LEVEL vs AR(0.97) u_star_gap (**C-4**)"* | ⛔ **NO — a SCORING object mismatch** |
| **ROOT B — the FX-Q1 PIN** | `eps_pop_bar/RER`, `eps_ustar/RER` (the other 2), and every clause-1 death in `3.1/3.2/3.3` | `ATTRIBUTED(unported:financial)` — the FX block the chain ports | ⛔ **NO — a pin with no measured ground** (§1.-368) |

**ROOT A, and this is the workflow's spine.** `shock_defs.m:38-43` scores `eps_ustar` on **ARM A, a
PERMANENT LEVEL SHIFT of `AU_UBAR`** — marked PRIMARY and a **wall** — while production fires
`u_star_gap = 0.97*u_star_gap(-1) + eps_ustar` (`au_pac.mod:2714`), a **decaying gap**. `shock_battery_
report.txt` says it in its own words: *"the twin's `AU_UBAR` is an exogenous LEVEL with no law at all."*
ARM B decays an exogenous path at production's `rho_ustar` from the **outside** and is explicitly
**"NOT a wall"**. ⭐ **And the twin already carries production's exact law** — `supply.mod:454`
`AU_USTAR_GAP = au_rho_ustar*AU_USTAR_GAP(-1) + res_AU_USTAR`, `au_rho_ustar = 0.97` — reaching the
labour block through `AU_UBAR_EFF → AU_NSTAR_L`. **`supply.mod:482`: "no CERTIFIED shock fires
`res_AU_USTAR`."** ⇒ **The twin can be given production's own object and never has been.**

⛔ **WHAT THIS IS NOT.** It is **not** an argument to weaken clause 3 — **R14(iii) refused exactly that
at §1.-343 and this workflow does not re-open it.** Object commensurability is a *separate, already-used*
category in this repo: `eps_ustar/unemployment_rate_pp` is scored `OBJECT-MISMATCH/UNAVAILABLE` on
precisely this ground (P40 C4). ⛔ **AND THE GOVERNANCE CONSTRAINT IS ABSOLUTE:** Tier 1 runs with **NO
STAGE ON THE TREE**, so no instrument decision can be motivated by making a stage pass (§5(5)).

---

## §1 THE TIERS. Each row runs **§B's row cycle** (prereg → build → `check_stage` → battery
→ verdict → `ladder-verifier` on `opus` → file + commit). **Gates between tiers are hard.**

### TIER 0 — CLEAR WHAT WAS NEVER BLOCKED (no dependencies, no rulings, no gate)
Four items, none waiting on anything. Do these first: they are cheap, and Tier 0 is the only tier
guaranteed to produce results.
- **W0.1 `1.2b`** — ⭐ **the ONLY buildable ledger row.** `1.2a` landed (WALL 2 residual 1.1e-13);
  `1.2b` (inventory terms) is *"DESIGN FILED in `PREREG_1_2A_GDP_IDENTITY_IG.md` §0 — a level bridge +
  a WALL 2 decision, not built"*. Clears the ledger's last IN-PROGRESS.
- **W0.2 the six P-entries** owed by row 5.3b (§1.-361): aggregate export RER entry terms;
  monetary→consumption; permanent-ToT→GDP and →RER; world-demand→imports; FX→unemployment (R0/HY).
  Documentary; each needs 5.3b's **direction test**, not a naming match.
- **W0.3 RE-ROUTE THE HOMELESS OWED ITEM.** Driver §8 routes the **PF cell of
  `eps_s/unemployment_rate_pp`** to `3.8C` — which §1.-369 put **BLOCKED**. It now has no home. Re-route
  it or record that it waits on 3.8C's re-land.
- **W0.4 `pf_gn_wedge_probe.m` G1** — its host loop assumes every host carries a growth-neutrality term
  and would fail on a stationary host. In **no automated path**, so it blocks nothing; named at §1.-369
  and not repaired. Fix it **before** any (β) re-land makes it live.

### TIER 1 — ATTACK THE TWO ROOTS. **MEASUREMENTS ONLY: no model change, no build, no stage on the tree.**
- **W1.1 ⭐⭐⭐ ARM C — GIVE THE TWIN PRODUCTION'S OWN `eps_ustar`.** Add a third certified arm that fires
  **`res_AU_USTAR`** (the twin's ported AR(0.97) law) instead of stepping `AU_UBAR`, so the two models
  are shocked **object for object**. Re-score all `eps_ustar` legs under it beside ARM A and ARM B.
  ⛔ **PRE-REGISTER BOTH OUTCOMES, and the second is the more likely:**
  (i) if the three `eps_ustar` kills are **not fragile** under a commensurable instrument, ROOT A is a
  scoring artefact and a **ruling** (W2.2) can retire it — 3 of 3.8C's 5 kills go with it;
  (ii) if they are **still fragile**, ROOT A is **refuted**, the kills stand on their merits, and that
  is the result — 3.8C then closes negative on measured ground rather than staying blocked.
  ⚠ **Controls that can be seen to fail:** ARM C must move `AU_UBAR_EFF` and `AU_NSTAR_L` (else the
  channel is not the one the legs ride); ARM C at `rho → 1` must reproduce ARM A; ARM B and ARM C must
  **differ**, or the new arm adds nothing.
- **W1.2 THE FX-Q1 OBJECT, TWIN-INTERNAL ONLY.** §1.-368 closed the *cross-model* question PREMISE FALSE
  and **that stays closed — do not re-open it.** What it left standing is twin-internal and untested:
  the entire Q1 FX response is one term, `−au_s_uip*AU_I10Y_GAP(1)`, and `financial.mod:289` calls that
  coefficient **"ESTIMATED (not ported)"**. Ask only: **what does the twin's own ported UIP structure
  imply for Q1, and is the pin set on it or on the shortcut?** No production comparison anywhere in the row.
- **W1.3 THE `eps_ustar` POLICY-RULE DECOMPOSITION** (owed, §1.-369 settle 3). The twin's
  `eps_ustar/policy_rate_ann_pp` was sign-correct at **110 %** of certified and R22(β) reversed it while
  making the `unemployment_gap_pp` the Taylor rule reads sign-**correct**. Decompose the rule's legs.
  ⭐ Runs here because it is an `eps_ustar` object: **W1.1's arms are its natural second axis.**

**⛔ GATE 1 → 2:** W1.1 must have a verdict, with its controls fired, and **no stage may be on the tree
when it is taken.** If W1.1 outcome (ii), skip Tier 2's W2.2 and go to §2 THE EXIT.

### TIER 2 — THE RULINGS THE MEASUREMENTS ENABLE (no builds; §5(4) provisional, each with a reversal)
- **W2.1 `4b-M3` — CLOSE IT, IT IS NOT A ROW.** Its whole note is *"on 3.2"* and its description is
  *"UIP object under PF (**= 3.2**)"*. It is **not separable** from the row it waits on, so it can never
  be measured independently. Rule it a **measured omission carrying 3.2's own verdict**. ⭐ **This alone
  closes acceptance item 2**, whose entire residue is `4b-M3`.
- **W2.2 THE `eps_ustar` SCORING CONVENTION** — on W1.1's evidence only, and **only if outcome (i)**:
  which arm is the wall, and does `OBJECT-MISMATCH/UNAVAILABLE` extend from `unemployment_rate_pp` to
  the other `eps_ustar` legs? ⛔ **Taken with no stage on the tree, or not at all.**
- **W2.3 DOES R17 REACH `3.2`?** §5(2)/R17's adjudicated `fx_q1_pos` re-pin is **UNUSED**. It is written
  for *"the first re-pin after a lagged-10y stage"*. Decide on W1.2's evidence whether 3.2 is that stage
  — ⛔ **and if it is not, say so and leave R17 unspent.** Do not stretch it.

**⛔ GATE 2 → 3:** Tier 3 opens **only** if W2.3 licenses a route past `FX_Q1_POS_PIN` **or** W1.2 shows
the pin is set on the shortcut rather than the ported structure. **If neither, Tier 3 DOES NOT OPEN** —
go to §2 THE EXIT. ⛔ **No FX row may be run "to see": §4's rule stands, a breach is a clause-1 failure.**

### TIER 3 — THE FX CHAIN, one row at a time, never a joint stage (§1.-324's lesson)
`3.2` (⭐ **already built and verified** — `apply_3_2.py`, 14 anchors resolving, unrun) → `3.3` → `1.3`
→ `3.1` re-land. **Phase 3's three-revert rule is re-armed with #1 spent (§5(1)): two more consecutive
build reverts re-park it, the finding is written, and the workflow jumps to §2 THE EXIT.**

### TIER 4 — THE DEPENDENTS, in the order their blockers clear
`3.6` (its object is now measured **not** to be the employment basing, §1.-370 — re-spec it before
building) → **`3.8C` re-land** (the port is sound; it needs the 5 legs not to flip, and W1.1 may have
removed 3 of them) → `5.5` → `3.7` → `3.5` → `3.4`.

### TIER 5 — CLOSE
Full battery; every §4 item-5 wall; session report. ⛔ **§5(3)'s versioned Check-W re-freeze is SPENT
(§1.-371)** — a further one takes a **new authorisation**, not this document's.

---

## §2 THE EXIT — and it is a real outcome, not a failure
⚖ **If GATE 1 or GATE 2 does not open, the workflow terminates at Tier 2 and the audit closes with a
FINDING.** That finding is already half-written by §1.-369/-370: *acceptance items 1 and 2 close with a
finding, not a build — the employment repair and the FX port flip the same legs, so neither lands alone
under clause 3 as written, and the twin's `eps_ustar` is not production's `eps_ustar`.* **Write it as a
close-out memo with each blocked row's measured reason, and stop.** ⛔ **Do not soften a clause, widen a
pin, or re-run a killed stage hoping for a different number.**

## §3 BUDGETS AND WALLS
`ROW_<id>.md` ≤ **60 lines** · register entry ≤ 8 lines of substance · SYNTHESIS **one sentence per row**
· session report only at Tier 5 or the Exit · `ladder-verifier` on **`opus`**, one call per row and a
second whenever a STOP changes a conclusion (**four reads on 2026-09-08, four STOPs, four correct**).

## §3b THE TRAPS — 2026-09-08 paid these five, all in the row's OWN instruments. Do not re-pay them.
1. ⛔⭐⭐⭐ **A CONTROL THAT READS NOTHING FROM THE MODEL IS NOT A CONTROL.** A WALL 6 negative control
   printed `~(0 > 1e-3)` — a literal that can never be false. **Before quoting a control's zero, ask what
   would have made it non-zero.** Third tautological control in two sessions.
2. ⛔⭐⭐⭐ **A TYPED ABSOLUTE TOLERANCE INSIDE A SCALE-FREE FUNCTION.** A new `pf_termpe` wall was typed
   as `1e-6` where every other host is judged by the pinned `GAPW = 0.45*au_pi_ss/100 = 2.8125e-3`, and
   the level hosts' own `gObs` runs 5.4e-3…7.0e-3. It refused at **0.0007 of that wall** and **aborted
   two battery legs**. ⇒ **normalise, then compare** — and when a wall is wrong, **re-derive it from a
   scale the file already pins, never choose a new number.**
3. ⛔⭐⭐ **A PROBE BUILT AROUND A DEFECT ENCODES THAT DEFECT IN ITS CONTROLS.** `p38`'s C5 asserted
   `twin_q == 1` — the very defect the probe existed to measure — and aborted on the repair.
4. ⛔⭐⭐ **AN ARTEFACT'S LAST LINE IS PART OF THE EVIDENCE.** A fourth control **FAILED in the run of
   record** while the row's prose said "three were defective". *"I know why that failed"* is not a record.
5. ⛔⭐⭐ **A PROBE'S DEFAULT OUTPUT PATH DESTROYED CITED EVIDENCE** — it overwrote the dated report the
   R22 memo cites, and **the citation would still have resolved, to different numbers.** Fixed by making
   the tag name the run (`P38_TWIN_TAG`, default `LIVE`). **Never write a dated evidence file by default.**
⭐ **And the framing rule that stopped four headlines this session:** an **ordering that did not help is
not a refutation of the evidence that motivated it**; a **documentary register entry is not a
measurement**; **one inert arm excludes one remedy and attributes nothing**; and **a correction is a new
claim that needs its own check** (§6.11) — re-derive every fix from the artefact before applying it.
⛔ Never `git checkout` / `restore` / `stash`; on a REVERT restore from `snap_<id>/` **by file copy**.
⛔ Never commit an aborted or reverted battery token. ⛔ Two Dynare compiles in one MATLAB session
contaminate the second model — one regime or horizon **per process**.

## §4 NOT AUTHORISED BY THIS DOCUMENT
Weakening clause 3 or any kill clause (**R14(iii), refused §1.-343**) · re-opening §1.-368's cross-model
FX-Q1 comparison · editing `dynare/` (a production defect is a **ticket**) · widening any wall, tolerance
or ratchet to make a stage pass · a second Check-W re-freeze · re-opening a CLAUDE.md closed item ·
taking an instrument or scoring decision **while a stage is on the tree**.
