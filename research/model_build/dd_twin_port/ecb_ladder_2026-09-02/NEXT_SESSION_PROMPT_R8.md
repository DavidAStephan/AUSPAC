# NEXT SESSION PROMPT — rule R8, land the archived builds, continue the ladder (written 2026-09-03 after L22R)

Paste the block below as the first message of a new session. It points at the one driver
(`research/sessions_archive/workflow_sep2.md`) and the one living audit ledger; it is not a driver itself.

---

Read `research/sessions_archive/workflow_sep2.md` §1, §1.1 and §2A, then the audit ledger
`research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md` (rows 2.1, 2.2, 3.2 and §8 ruling R8), then
register entries §1.-285, §1.-286 and §1.-287 in `research/open project issues.md`. Verify §1's table before
touching anything (`git status`, `python3 dd_twin/aux/check_repoint_readiness.py`, `dd_twin/L22R.done`).

**The audit ledger is the spine of this session.** Every stage you land, revert or rule updates its row
(status, battery tag, register §, date, note) in the same commit as the register entry and the battery token.
Cite `SYNTHESIS_AND_WORKFLOW.md` §7 for what each row means; never rewrite the SYNTHESIS, only the ledger.
Run `python3 dd_twin/aux/check_workflow_status.py` (Check O) after every ledger edit.

**1. Rule R8 by implementing the recommendation.** R8 asks whether a ~1 %-of-certified sign flip on
`eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 through `alpha_s_uip·pv_i_uip`, which the twin does not
carry; twin ±0.01 in every state ever measured; verdict ATTRIBUTED(unported:financial), "SIGN NOT LICENSED")
is a clause-3 kill. The recommendation on record (§1.-287(4), driver §1.1) is **R8(a)**: score that flip
SIGN-NOT-LICENSED until the financial block lands, with the leg carried as Phase 3's acceptance test beside
row 1.3's five legs (§1.-280(3)). Implement it as a ruling, not a pin edit: add the ruling to the register
(§1.-288, citing the three reverted builds), set R8 to RULED in the ledger §8 with that entry, and write the
scope of the exemption into `dd_twin/aux/equivalence_pin.txt` on that leg's row (the leg stays a DEFECT in
Check Z, OPEN, with the ruling named — the exemption is from clause 3 of a prereg, not from the ratchet). Then
make every later prereg's clause 3 carry the sentence verbatim. Commit and push that ruling on its own.

**2. Land the two archived builds, in this order, each under a fresh prereg that lifts the archived one:**
- Row 2.1 JOINT (composite `AU_PI_M` in imports.mod + `theta_rer` fold): the exact build is
  `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/archive_row21_joint_L21B/` (four sources, four pins, reports, token) and
  `PREREG_2_1_PI_M_THETA_RER_JOINT.md` §1 describes every edit. Expect `endo 358 (aux 66) | exo 120 | param 718`,
  PILOT ALL PASS, frozen set EMPTY, coverage 147, TOTALGAP 112, INSIDE 13, the `eps_pibar_au` policy-rate sign
  miss closed, and exactly one clause-3 candidate — the R8 leg. Adjudicate every new DEFECT in the pin with a
  true note (§1.-283's practice). Then `zsh research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/refresh_before.sh <TAG> "<note>"`
  and a closing pass battery (the L17A/L17B pattern). Update ledger row 2.1 to LANDED, row 3.2's note, register
  entry, Check U/Q/T/BR/F/C adjudications in their pins. **Commit and push the landed state.**
- Row 2.2 STAGE 3b (`diff(log(AU_PQ)) = AU_PI_AU/100 + res_AU_PQ_C`): the exact edit script is
  `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_2_2.py` (written against the row 1.7 layout; re-check its anchors
  against the post-2.1 files before running) and the archive is `archive_row22_3b_L22A/`. Expect
  `eps_tot_perm/cpi_inflation_qtr_pp` ≈ +0.23 @Q1 (cert +0.1965 @Q1), `eps_s/cpi` ≈ −0.30 @Q1 (cert −0.58 @Q1),
  and the R8 leg as the only clause-3 candidate. Refresh the archive, closing pass, ledger row 2.2 LANDED,
  register entry. **Commit and push.**

**3. Then continue down the ladder** at the lowest-numbered OPEN row whose dependencies are LANDED or RULED
(2.3 PHASE E `pi_ih` + the dwelling price legs; 2.4; 2.5; 2.6), one stage per prereg under driver §6, with
clause 3 carrying the R8 sentence and clause 3(b) tied to `biphasic_legs.csv`'s `T1:LOBE-ORDER` /
`T1:INVERTED` label (the §1.-286 lesson). Commit and push after each LANDED stage, on the green state, with
the register entry and the ledger row in the same commit. A stage that trips a clause is REVERTED with a full
restore battery, never a checkout, and its finding recorded; the ladder continues.

**Standing rules that bit on 2026-09-03 (driver §1.1):** snapshot the exact pre-stage files before the first
edit; never launch a battery in the same command as a guarded edit; a control may not `pval()` a parameter
another block compiles; a K0 KILL from R-B3(a) right after a model change is the per-vintage archive, not the
extension; the `AU_PI_C` shadow beside the CPI legs is REPORTED, never scored. `dynare/` is read-only.
Check W fails by design — do not unseal. At budget end rewrite `research/sessions_archive/workflow_sep2.md` §1 from the state
you actually leave, update the ledger and MEMORY, and leave the tree committed and pushed.
