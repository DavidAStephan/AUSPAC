# NEXT SESSION PROMPT — row 2.6 (the UNADJUDICATED rows and the cheap PORTs) under the refined clause 3(b), then the lowest OPEN row (written 2026-09-03 night after L26R, head f9207833)
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-03 -->
<!-- twin: endo 366 (aux 66) | exo 122 | param 732 | mod_sha1 71cf3a4c19ca | COVERAGE 151/377 = 40.1 % | register §1.-299 | head f9207833 -->

Paste the block below as the first message of a new session. It points at the one driver
(`research/sessions_archive/workflow_sep2.md`) and the one living audit ledger; it is not a driver itself.

---

Read `research/sessions_archive/workflow_sep2.md` §1, §1.1, §2A and §6 (the clause-3 sentences, including the §1.-299 refinement of 3(b)), then
`research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/SYNTHESIS_AND_WORKFLOW.md` §7.3 row 2.6, §3 rows T15/T19/T20, and its ADDENDUM A1 in full
(A1.2 the T-status table, A1.4 the per-phase distances, A1.5–A1.7 the rows added and the T15 finding), then `WORKFLOW_STATUS.md`
(every row and §8), then register entries §1.-297 to §1.-299 in `research/open project issues.md`.
Verify §1's table before touching anything: `git status && git log --oneline -6` (head `f9207833`, tree CLEAN and PUSHED),
`python3 dd_twin/aux/check_repoint_readiness.py` (`endo 366 (aux 66) | exo 122 | param 732 | mod_sha1 71cf3a4c19ca`),
`dd_twin/L26R.done` (the row 2.5 RESTORE, 0 aborts, token-identical to `L25D` bar the tag lines; C, T, U, Q, H, O PASS; Z 43 all
pinned; W and BR FAIL by design), `grep 'pf_termpe: AU_PQ_NM\|pf_termpe: AU_IH \|pf_termpe: AU_IB_NM' dd_twin/L26R_pf.log`
(`AU_PQ_NM … own +1.5769e-02 [AU_PQ_O] -> OWN, gap-drift 0.000, spread 0.031`; `AU_IH … -> OWN, gap-drift 0.174 of the wall`;
`AU_IB_NM … -> OWN, gap-drift 0.009` — THREE lines now, all clause 1 for any user-cost or CPI-chain stage),
`python3 dd_twin/aux/check_coverage.py` (151/377 = 40.1 %; UNADJUDICATED 96; the `PORTABLE NOW` count is a TEXT column, do not scope
from it), `python3 dd_twin/aux/check_equivalence.py` (TOTALGAP 109 / INSIDE 16, both at pin).

**WHAT THE LAST SESSION LEFT (§1.-297..-299).** The audit was re-read against L24B and a dated ADDENDUM A1 appended (the SYNTHESIS body
is never rewritten; a review is an addendum). Row 2.4b LANDED on its third build (T14: `AU_RP_K`, the `rp_k` and CIT legs on
`AU_RKB_GAP` at their long-run gains, the financial block at PILOT 7c-ii on two hoists; `L25A`/`L25B` aborted in the stage's OWN
controls before any model ran — the price levels sit on DIFFERENT bases (§8.3 has THREE conventions), and the regressors END at 2025Q4
— both prereg addenda). Row 2.5 was BUILT as the disclosed rescale and REVERTED on clause 3(b) as written (`L26A` measurement, `L26R`
restore): the rescale is NOT T15's fix (`eps_i`/IB −3.84 → −4.50 against −2.16 certified; `eps_c`/IB left the certificate band on a
lobe-order switch), and the kill came from the `eps_tot_perm` unemployment pair's argmax crossing back onto a 0.996-ratio razor edge
that the instrument labels `T1:INVERTED` although `t1b_sign_ok` was 0 before the stage too. ⇒ **T15 is a closure question the
principal holds (§1.-77(4), the I/K stock-flow closure), not a coefficient; option (a) is a measured half-port; do not re-land either.**
⇒ **Clause 3(b) is REFINED (driver §6, carried FORWARD from §1.-299): a `T1:INVERTED` label kills only when `t1b_sign_ok` CHANGES
1 → 0 on the stage; an `INVERTED` label whose `t1b_sign_ok` was already 0, on a FRAGILE path (lobe ratio ≥ 0.95), is row 0.7's
knife-edge class, pinned OPEN with both lobes' numbers. Every prereg from row 2.6 carries that sentence in its clause 3(b), beside the
R8 sentence verbatim.**

**THEN the ladder, under the standing discipline.** The ledger is the spine: every stage you land, revert or rule updates its row
(status, battery tag, register §, date, note) in the same commit as the register entry and the battery token; cite the SYNTHESIS §7 and
ADDENDUM A1 for what each row means; a stage that changes the plan names its new row id in a NEW dated addendum (A2…) first, or Check O
S1 fails. Every stage gets a prereg under driver §6 in `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/`; snapshot the pre-stage files and
`equivalence_legs.csv` + `biphasic_legs.csv` (BEFORE_<row>) before the first edit; every edit through an `apply_<row>.py` whose anchors are
asserted exactly once and which DRY-RUNS before `--apply`; one battery per stage (`zsh <abs path>/dd_twin/run_step.sh <TAG>` from a shell
whose cwd is the repo root, after `git ls-files dd_twin/<TAG>.done` shows the tag FREE — `L27*` onward is free; `L25A`, `L25B`, `L26A`
are ABORTED/REVERTED records and stay); `zsh research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/refresh_before.sh <TAG> "<note>"` after a green landing
and a closing pass before the commit; write the register entry BEFORE the closing pass so Check O sees it; commit and push each LANDED
stage on its green state, and each REVERTED stage with its finding, register entry and ledger row in the same commit.

1. **Row 2.6 — the UNADJUDICATED rows, and the cheap PORTs.** 96 rows report UNADJUDICATED (`coverage_inventory.csv`, column
   `relation`): 47 in the NOMINAL P·Q OVERLAY (mostly reporting identities: `ln_XN`, `ln_CN`, `ln_IHN`, `ln_P`, `pi_au_trad`, `sup_rec_E`,
   `dln_wdr`/`ln_wdr` — read `liveness` and Check C's REPORTING-ONLY count of 53 before calling any of them a defect), 17 in the DWELLINGS
   rent-capacity report block, 9 NON-FARM measures, 6 AGRICULTURE, 1 NON-MARKET. Judge by DEFECTS CLOSED, never by the count: an
   adjudication that assigns SUBST/DDFORM/PARTIAL is a pin edit (no battery; Check C regenerates once and the inventory is a tracked
   file — `git diff dd_twin/aux/coverage_inventory.csv` before staging); a new PORT equation is a stage with a battery. The prereg's first
   section is the RULE you apply row by row (`coverage_map_pin.txt:102`: a DIRECT read of a ruled substitute demotes, an INDIRECT one does
   not) and the hard ceiling [38.7 %, 91.2 %] (`research/model_build/dd_twin_port/coverage_ceiling_2026-09-01/FINDINGS_D3_THE_HONEST_CEILING.md`). The capital chain
   named in §7.3 — `dln_k_nm` (:2423), `ln_K_nm` (:2466), `dln_y_star_nm` (:2425), `ln_QN_nm_cyc` (:2486) — is NOT a cheap PORT: the twin
   carries `AU_KB_NM = (1−δ)·K(−1) + IB` and `AU_QN_NM_L` (production's CES on `AU_KB_NM`, `supply.mod:558`, PARTIAL on a normalisation), a
   different FORM from production's BGP loading `dln_k = (1−δ−g)·dln_k(−1) + (δ+g)·(dln_ib − g_ib)`; adjudicate them (DDFORM/SUBST with the
   §1.-77(4) closure debt named) rather than build them, and say in the pin that the FORM difference IS the T15 object. `cg_k` (:2780,
   blocker NONE since `AU_RP_K`) is row 2.4c, LIVE, not this row. Kill clauses: an adjudication-only stage has clause 2 (Z/C ratchets) and
   clause 4; any PORT equation carries all five with both clause-3 sentences.
2. **Then the lowest-numbered OPEN row whose dependencies are LANDED or RULED, one stage per prereg:** 1.9 (T20's lag on
   `AU_IB_NM_TARGET`/`AU_IH_TARGET` — one quarter, both PF margin lines `AU_IB_NM`/`AU_IH` as clause 1), 2.4c (`cg_k`, a LIVE user-cost term:
   `cg_k = rho_cg·cg_k(−1) + (1−rho_cg)·ΔAU_RP_K`, `−(1−delta_k)` on `AU_RKB_GAP` at its long-run gain under P67D, all three PF lines as clause
   1, `rho_cg` CALIBRATED-DISCLOSED in production), 2.7 (T19's zeroed-weight probe, no model change), 4b-M8 and 4b-M9 (probes for R9's
   class). Rows BLOCKED on R1/R3/M1–M3/4c/5 stay blocked; do not rule for the principal. Phase 3 (3.1/3.2, the 10-y PV and the UIP object)
   is where the twin's OWN class miss lives (ADDENDUM A1.4: the 10-y 2.8× the band, the RER 7.6×) — it is the next phase once Phase 2's
   open rows are landed or filed, and its acceptance set (the R8 leg + row 1.3's five) is pre-registered.

Standing rules that bit on 2026-09-03 (driver §1.1, §8): read a level's BASE convention off its seed line, not off a control's name (three
conventions, §8.3 — launch-zero, `au_pcom_norm`, ECM-zero-at-launch); check a new regressor's END date against the block's OLS range before
the battery (a fabricated quarter is forbidden, §8.4; a shortened range is measured against the previous twin export, never assumed);
`dyn_ols` refuses a product of two parameters in a fixed term — fold constants into one DERIVED coefficient and keep the `/100` visible on the
variable; a control that fails on data before `dynare()` costs a battery each time — put the base and range facts in the prereg's §0; Check
Q's rows print as `⛔ STALE <leg>` blocks (grep `STALE`); the Zimic wedge on a live target is a Check H row this stage OWNS when it moves it;
an INSIDE loss that is attributable is re-pinned with the reason and said plainly (two happened in two rows — both on argmax knife-edges,
row 0.7's class); never edit a source while a battery runs; a `.done` token from an aborted pilot is a RECORD, not a measurement (read the
`[mm-dd HH:MM]` stamps); Check C prints FAIL once after any pin change; Check T fires on ordering sentences a moved block falsifies —
restate `[superseded]`; the coverage pin key is production's TAG; a prereg's leg-count prediction is not a substance prediction; `dynare/`
is read-only; Check W fails by design, do not unseal. At budget end rewrite `research/sessions_archive/workflow_sep2.md` §1 from the state you actually
leave, update the ledger and MEMORY, and leave the tree committed and pushed.
