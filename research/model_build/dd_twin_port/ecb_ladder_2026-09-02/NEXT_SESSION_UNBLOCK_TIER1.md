<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: f0d889d0778b (DIRTY, row 1.2b on the tree) | repo-head: a12c70e2 | written: 2026-09-08 -->
# CONTINUE THE UNBLOCK WORKFLOW — finish `1.2b`, then TIER 1

**The driver is `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/WORKFLOW_UNBLOCK_2026-09-08.md`. Read it.** This file
is the handover for a session that got through **Tier 0** and stopped mid-row. It does not supersede
the driver; it says where the queue is and what is on the tree.

⚖ **The principal's standing instruction holds: finish it yourself, do not pause for review.**

---


⛔⛔ **CONSUMED 2026-09-08 — §A AND §B ARE DONE. DO NOT RE-EXECUTE THEM.** `L56B` finished, `1.2b` was
re-read against it end to end, and **re-verdicted `PARK`, NOT `LAND`** (see below); the three documents §B(3) names are
corrected and no longer quote `L56A` or its false mechanism. The re-read found three things §B could not
know: **P2's pre-registered `BK determinacy` is an object the twin never computes** (no `stoch_simul`, no
`check;`, `perfect_foresight_solver` only), **Check T fired on the repair itself** and was adjudicated
SCOPED on row 1.2a's own pin row (`twin_claims_pin.txt:373`, same claim hash), and **Check O caught the
dangling `L56A` citation mechanically**. ⛔⛔ **AND TIER 1 IS BLOCKED — DO NOT START IT.** The re-read ended in **PARK**, not LAND: clause 4 is TRIPPED
and UNDISCHARGED (the HY exhibit's `C-H2` ×2 and `C-H9` went false, all three true at HEAD, and *"nothing is
adjudicated from this run"* is clause 4's own *"reports an empty section"*). Worse, it is **permanent**:
`hyb_monetary_irf.m:533-535/584-586` appends an HY pin row **only when none exists**, so **no run can pay the
re-pin its own `:528` assert demands** and the exhibit VOIDs on **every future battery**. §5(5) forbids Tier 1
with a stage on the tree, and the stage is parked there. ⇒ **The workflow stops pending TWO PRINCIPAL RULINGS:**
**(1)** `STANDING_CLAUSES.md:35` lists `BK determinacy` as a clause-1 wall no twin artefact can evaluate;
**(2)** the HY exhibit is permanently VOID — **authorise the instrument change, accept a dark exhibit, or take
the revert** (reversal: restore the seven files from `research/model_build/dd_twin_port/lean/snap_1.2b/` by file copy). If the principal
rules the clause-4 stop landable by disclosure, **LAND follows immediately and nothing else changes.**

## §A ⛔ [CONSUMED — HISTORY] THE TREE IS DIRTY AND CARRIES A WITHDRAWN VERDICT
`git status` is **not clean**. Row **`1.2b`** is built and on the tree, and three documents still carry
a **LAND verdict that has been WITHDRAWN**. Do not commit anything until §B is finished.

1. **Battery `L56B` was launched at 11:02 and may still be running.** Check `dd_twin/L56B.done`.
   `zsh dd_twin/run_step.sh L56B` was the command; ~35–45 min end to end.
2. **`L56A` ABORTED and its token is deleted.** Its pilot threw at `tot_parking` T5b —
   *"AU_YER's identity gained component(s) {AU_IV_L} that this reference does not carry"* — because the
   row's prereg named **three** consumers of the `AU_YER` identity when there are **four**. Repaired by
   adding `AU_IV_L` to `tot_parking.m:568`'s `REF_USES` (the guard's own stated remedy, not a
   widening). **`L56B`'s pilot has already cleared it**: `PILOT GATE: ALL PASS` and `tot_parking` /
   `govt_shock` / `cutover_package` / `pac_host_probe` all re-stamped 11:03.
3. ⛔ **EVERY NUMBER IN `1.2b`'s VERDICT WAS READ OFF `L56A` AND MUST BE RE-READ AGAINST `L56B`.**
   The L56A block is kept in `research/model_build/dd_twin_port/lean/ROW_1.2b.md` as the record and is marked withdrawn.

## §B [CONSUMED — HISTORY] WHAT TO DO FIRST — FINISH `1.2b`
1. Wait for `dd_twin/L56B.done`. **Read `L56B.done`'s token block top to bottom, including the lines
   BELOW the `⚠ READ THE STAMPS` warning** — that is where `PILOT: ABORTED` sat and where I did not look.
2. Re-run and re-read: `python3 dd_twin/aux/clause3_scan.py` · `python3 dd_twin/aux/diff_legs.py` ·
   `python3 dd_twin/aux/check_equivalence.py` (TOTALGAP / INSIDE / FRAGILE against their pins) ·
   `fx_ok` and `fx_phase` in all three `*_monetary_irf_report.txt` · `pf_termpe` refusals against
   `dd_twin/L55R_pf.log` · Check H · the `AU_YER` node in `phase_attribution_report.txt`.
3. Re-write `ROW_1.2b.md`'s verdict against `L56B`, then **correct §1.-374 in `research/open project
   issues.md`, the `1.2` cell in `WORKFLOW_STATUS.md`, and `A2.3` in `SYNTHESIS_AND_WORKFLOW.md`** —
   all three currently quote L56A and its false "run_step.sh does not call run_parity" mechanism.
4. `python3 dd_twin/aux/check_stage.py 1.2b` must PASS, then **one `ladder-verifier` call on `opus`**,
   then commit + push.

⚠ **Two guard states this row leaves red, both recorded, neither worked around:**
- **Check Q FAIL(6 hard-stale).** Its rows live in `dd_twin/aux/equivalence_pin.txt`, and
  `check_stage`'s **S4** demands a changed row be *"written BY A RUN"* — but **no script writes that
  file** (all ten referencing scripts only read it). S4 was built 2026-09-07 and `1.2b` is the first
  landing since that moves a scored number; `S1` got battery relief and S4 did not. The six re-pins
  were applied and **reverted by file copy**. ⛔ **Do not widen S4 to make the row pass** — file it as
  a ruling question. It is the row's finding, not an obstacle to route around.
- **Check W FAIL, with NO AUTHORISED REMEDY.** §5(3)'s versioned re-freeze was **SPENT at §1.-371**,
  and the driver's §4 lists *"a second Check-W re-freeze"* as **NOT AUTHORISED**. It stays red and the
  re-freeze is **owed, needing a new authorisation the driver does not grant.**

## §C WHAT LANDED THIS SESSION (pushed; do not redo)
| row | register | result |
|---|---|---|
| `5.3d` | §1.-372 | The six P-entries §1.-361 left owed: **4 FILED (P16–P19), 2 NO TICKET.** New instrument `dd_twin/aux/p_entries.py`. ⭐ Its own **horizon test** killed one deliverable: `eps_tot_perm/gdp_pct` is **+0.7534 @Q200 but −0.1136 at the peers' 5-y horizon**, opposite in sign to their +0.33…+0.35 ⇒ a permanent-vs-temporary READING ARTEFACT, the P40 C4 category, not a production defect. **A direction test inherits the horizon of the number it is handed.** W0.3: the PF cell of `eps_s/unemployment_rate_pp` stays on `3.8C` and gains a measured precondition — 3.8C's own run never reached the PF leg (`L55A` ABORTED at `pf_termpe`). |
| `0.8` | §1.-373 | The stationary-host assumption is at **four** sites, not the one W0.4 names; **all four abort**, and `:363` aborts with the **wrong diagnosis**. New `pf_gn_parse_hosts.m` + a demonstrated stationary-host control. ⭐ *"In no automated path"* costs **staleness, not an abort**: the committed report was 3 model changes old; price-host drift ×2.37, §1.-310's headline 7.4 % → 8.2 %, **every conclusion of §1.-310/§1.-314 intact**. ⚠ Still owed: `pf_termpe`'s stationary handling (§1.-369(ii)) and **`build_joint_mce.m:144`, the same premise on the battery's MAIN path** — both belong to `3.8C`'s owed set. |

## §D THEN TIER 1 — AND IT IS THE DRIVER'S SPINE
**`W1.1` ARM C is BUILT AND DRY-RUNS CLEAN** but is **NOT applied**:
`research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_W1_1_armC.py` (2 anchors, `shock_defs.m` + `shock_base_of.m`) and
a drafted row at `research/model_build/dd_twin_port/lean/ROW_W1.1.md`'s scratch equivalent — re-derive the row file if absent.

⭐ **ROOT A IS DEMONSTRABLE FROM PRODUCTION'S OWN CODE, not from the twin's report prose, and the
driver's §0 does not say this.** `research/comparators/standard_shocks_2026-08-19/make_shock_csvs.m:104` —
`case 'ustar_q1', base = Y(gi('u_star_gap'),1);`, target **−1.00** (`shock_index.csv`) — so the
certified `eps_ustar` normalises on **`u_star_gap`**, the AR(0.97) gap (`au_pac.mod:2714`). The twin's
PRIMARY **ARM A** steps the exogenous **level** `AU_UBAR` and normalises on `AU_U − AU_U_GAP`
(`shock_base_of.m`'s `q1_AU_UBAR`) — **a different variable.** The twin has carried production's law
since M6 STAGE 7 STEP K (`supply.mod:454`, `au_rho_ustar = 0.97`) and `supply.mod:482` records that
**no certified shock fires `res_AU_USTAR`**. ARM C fires it.

⛔ **NON-PRIMARY BY CONSTRUCTION, and `supply.mod:448-452` is the reason in its own words:**
*"changing the arms changes WHAT THE TWIN IS SCORED ON for 13 eps_ustar legs, and improving a score by
changing the test is the thing ruled against at P67D … any change to the arms is a separate step."*
So ARM C is printed and scored and enters **no token** (`shock_battery.m`'s P40 C5); ARM A stays the
wall; **which arm SHOULD be the wall is ruling `W2.2`**, and §5(5) requires that be taken with **no
stage on the tree, or not at all**. ⇒ **`1.2b` must be committed and the tree clean before Tier 1 runs.**

Pre-register **both** outcomes (the driver's §1 W1.1 does): (i) the three `eps_ustar` kills are not
fragile under a commensurable instrument ⇒ ROOT A is a scoring artefact and `W2.2` can retire it;
(ii) **the more likely** — they are still fragile ⇒ **ROOT A is REFUTED**, the kills stand on their
merits, `3.8C` closes negative on measured ground, and **GATE 1 sends the workflow to §2 THE EXIT.**
Controls that can be seen to fail: ARM C must move `AU_UBAR_EFF` and `AU_NSTAR_L`; ARM C and ARM B must
**differ** (§1.-347 saw A and B come out byte-identical); ARM C at `rho → 1` must reproduce ARM A.

**Then `W1.2` and `W1.3`,** and note a correction to the driver: it says the Q1 FX response is
`−au_s_uip*AU_I10Y_GAP(1)`. **The live equation (`financial.mod:377`) has no lead** — it reads
`AU_I10Y_GAP` contemporaneously. `au_s_uip` is `dyn_ols`-estimated (`financial.m:619,680`) and
`au_i10y_i0/i1` come from `w(1)/w(2)`, so the twin has **no ported UIP structure** to compare against —
which is T10's own finding. The measurable W1.2 question is whether `fx_q1_pos_pin`'s R0 row is
**entirely** that one term; decompose the twin's Q1 `AU_S_GAP` into its five drivers. **No production
comparison anywhere in that row — §1.-368 is CLOSED PREMISE FALSE and stays closed.**

## §E THE TRAPS THIS SESSION PAID — the verifier stopped me **seven** times and was right every time
1. ⛔⭐⭐⭐ **I TURNED A CLAUSE-1 ABORT CAUSED BY MY OWN EDIT INTO A BENIGN DISCLOSURE.** Three reports
   had old stamps; I reached for the token block's staleness warning and wrote a mechanism
   (*"run_step.sh does not call run_parity"*) that is **false** — they are inside `run_pilot`, which
   **threw**. **`PILOT: ABORTED` sat two lines below the warning I was quoting.** ⇒ **read the whole
   token block, and when reports are missing ask what FAILED before asking what did not run.**
2. ⛔⭐⭐⭐ **THE FOURTH CONSUMER WAS NAMED IN THE FILE I DID NOT OPEN.** `tot_parking.m:568` records
   *"+ AU_IG at ladder row 1.2a … the T5b wall fired on it, as designed, and L12B's pilot ABORTED
   here"*. ⇒ **before adding a term to an identity, grep for every list that names that identity's
   components** — there were four, and the fourth's own comment carried its precedent.
3. ⛔⭐⭐⭐ **A CITATION THAT WAS A HARD-CODED STRING.** I quoted `PF actual = 0 (absent)` as proof a
   channel is dead; it is a **string literal** in the probe's print, identical in both branches,
   computed from nothing. Before a number becomes load-bearing, **find the line that computes it.**
4. ⛔⭐⭐ **A CORRECTION IS A NEW CLAIM THAT NEEDS ITS OWN CHECK.** 5.3d's horizon test was applied to
   the row's verdict and **not** to the row's single attribution, which sat at the very horizon the
   test had just disqualified.
5. ⛔⭐⭐ **A CONTROL WRITTEN FOR THE ACCEPT CASE IS NOT A CONTROL FOR THE REJECT CASE** — my anti-arm
   flagged a correct rejection as a failure; and **a control that demonstrates its premise and asserts
   its conclusion about a file it never executed** is the p38 C5 class, paid again.
6. ⚠ **TWO RATCHETS CANNOT BE RE-PINNED FROM THEIR OWN ARTEFACTS**: `fx_q1_pos_pin`'s reports print
   7 s.f. (~1e-8) against a **1.594e-09** tolerance; `equivalence_pin.txt` has **no writer at all**.
7. ⚠ **`pf_gn_wedge_probe` writes ONE fixed path and TRUNCATES it**, so re-runs destroy their
   predecessors — §1.-369 trap 5's family. **Archive a report before re-running anything.**

## §F THE GATES, RESTATED (the driver's §1 is authoritative)
**GATE 1 → 2:** `W1.1` must have a verdict with its controls fired, **and no stage on the tree**. If
outcome (ii), skip `W2.2` and go to **§2 THE EXIT**. **GATE 2 → 3:** Tier 3 opens **only** if `W2.3`
licenses a route past `FX_Q1_POS_PIN` **or** `W1.2` shows the pin is set on the shortcut. If neither,
**Tier 3 DOES NOT OPEN.** ⛔ **The Exit is a real outcome, not a failure** — write the close-out memo
with each blocked row's measured reason and stop. **Do not soften a clause, widen a pin, or re-run a
killed stage hoping for a different number.**
