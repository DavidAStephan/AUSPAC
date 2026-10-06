# NEXT-SESSION PROMPT — a fully functional MCE regime for the dd-twin

Paste everything below the line into a new Claude Code session opened at `/Users/davidstephan/Documents/AUSPAC`.

---

## Your task

Implement a **fully functional full-MCE (model-consistent expectations) regime** for the dd-form twin (`dd_twin/`). "Fully functional" means
the MCE build runs **every expectation object production's REGIME=1 runs forward**, solves the full 12-arm standard shock set, and passes the
three-regime scoreboard's exit test **in the MCE column**. Work autonomously: make decisions as provisional rulings recorded in the register,
do not pause for review, and finish the rows below or disclose, with measured causes, why one cannot be done. **Do not commit or push unless I ask.**

## Read first (in this order)

1. `CLAUDE.md`: toolchain, unit-class doctrine (percent vs fraction; every cross-class coupling needs a visible `/100` or `*100`), closed items,
   and the rule that gate walls block but comparator bands do not.
2. `research/model_build/dd_twin_port/dd_twin_three_regime_2026-09-14/PRODUCTION_READY_DECLARATION_v2.md`, especially **Amendment 2** (the declared state and its
   disclosed MCE deviations).
3. `research/open project issues.md` §1.-420 to §1.-436 (the last session's work and rulings; newest first).
4. `research/model_build/dd_twin_port/WORKFLOW_dd_twin_THREE_REGIME_PRODUCTION_2026-09-12.md` §3 (regime architecture and the three bounding devices) and §4 Phase 10.
5. `dd_twin/aux/STANDING_CLAUSES.md` **v5** (R58–R61: the exit standard is economic plausibility, not resemblance).
6. The ledger: `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md` rows 7.5, 9.2, 10.0–10.4, 11.18, 11.23.

## Where the MCE regime stands (verify every item against the tree before relying on it)

The last commit is `98566cb2` on branch `dd-twin/three-regime-declared-2026-09-15` (pushed, **not merged** to `main`). Start from that branch.
The battery of record is `dd_twin/L91A.done`: `EXIT CONDITION MET (R58) -- D1-D5 PASS` in all three regimes.

The MCE model is **generated** by `dd_twin/model/build_joint_mce.m` (mode `'mce'`) into `consumption_joint_mce.mod` and solved by the
perfect-foresight harness (`pf_exhibit_setup.m`, `pf_solve_twin.m`, `pf_solve_ramp.m`, `pf_solve_pereq.m`, `pf_termpe.m`).

| production REGIME=1 object | forward in production | twin MCE today |
|---|---|---|
| six PAC hosts (m=1 recursion, `PE_MCE_*`) | yes | ✅ forward (own-rate terminal PE*) |
| `pv_yh`, permanent income (`au_pac.mod:2755`) | yes | ✅ forward, row 10.1; terminal = its own fixed point, row 10.0b |
| `pv_u_gap_mce`, wage slack (`au_pac.mod:2701-2703`) | yes | ⛔ VAR literal `AU_PV_U`: row 10.2 closed as not required (R60) |
| `pv_i`, the 10-year rate (Form A, 40q EH average) | yes | ⛔ fin-OFF (`FIN_DEFAULT = false`): row 10.4 reverted |
| `pv_i_uip`, forward UIP (`au_pac.mod:2866-2868`) | yes | ⛔ only in FIN-ON builds (row 9.2 ties it to `fin`), so the HY regime has it and MCE does not |
| `pv_r_lh_gap` | yes, but read at `alpha_c_r = 0` (closed, load-bearing) | not needed |
| term premium, foreign block | VAR/exogenous (bounding device C) | ✅ same |

## What is known to break, with measured causes (do not re-derive these; build on them)

1. **Row 10.4 — FIN inside MCE** (battery L86A, §1.-429). With `FIN_DEFAULT = true` the MCE regime **anticipates** correctly (the 10-year impact
   declines with the announcement horizon) and MCE's class count rose to 16/40. Two walls fail:
   - **PF W3e:** `PE_MCE_AU_IB_NM`'s terminal/peak ratio is 0.387 against a 0.05 wall under a permanent shock.
   - **W1 guess-independence:** A-vs-B deviation 8.867e-05 against a 1e-8 wall.

   Cause [inferred from which host fails]: the 38 lead auxiliaries (`AUX_ENDO_LEAD_*`) use the pre-registered **flat** terminal rule in
   `pf_solve_twin.m` (the policy gap held flat beyond T), so under a permanent shock the forward 10-year rate never settles, and business
   investment reads it. **The candidate fix is row 7.5(i)**: an explicit one-step fixed-point terminal pin for lead auxiliaries. It was
   REPORTED at Phase 7 and never landed. The instrument edits for the FIN flip already exist and are proven: `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_10_4.py`.
2. **Forward UIP in MCE** comes for free once FIN is on in MCE: `apply_9_2.py`'s rewrite runs in every FIN-ON build.
3. **Row 10.2 — forward wage slack** (§1.-427). Script `apply_10_2.py`, already unit-corrected: `AU_PV_U` is FRACTION, and the literal reads
   `AU_U_GAP(-1)/100`. It solves at T = 40 at every κ, but the **2T seed is a nominal spiral** (CPI 7.8 %/q, wage level ×1e7 by Q275). The
   no-shock baseline parks the unemployment gap at about −0.8 pp for hundreds of quarters (§1.-428): `AU_YHAT_NM_DEM` is a pure integrator
   (`theta_dem = 0`, LOCKED), and `res_carry = 'hosts'` holds its level. Under a model-consistent wage PV that parked gap drives inflation
   permanently.
   ⚖ **Decision point for you:** the PF exhibits are *differenced* impulse responses (R9-P), so find a baseline or anchor treatment that removes
   the parked gap's permanent inflation drive **without** reopening the `theta_dem` lock or changing R0's `res_carry` convention.
   Candidates to *measure*, not assume:
   - (a) production's own slow anchor (`pv_anchor_ugap`, `rho_pv_anchor` 0.995) is already in the script, but is it too slow at T = 400?
   - (b) an MCE-only no-shock reference whose u-gap is referenced to its own baseline path, so the PV reads the deviation from the baseline;
   - (c) the ECB-(RE)BASE choice of adaptive expectations for the anchor.

   Record whatever you choose as a ruling with its ground.

## Rows to do, in this order

1. **7.5(i) — lead-auxiliary terminal pin.** Implement a stated one-step fixed-point terminal condition for `AUX_ENDO_LEAD_*` in
   `pf_solve_twin.m`, following the 10.0b pattern: iterate inside the call, take one Newton step per boundary update, and exempt negative
   controls through `polish`, since L83A showed an unconditional step silences them. Measure it first on a scratch clone. It must leave today's
   HY exhibits passing: HY carries the same leads.
2. **10.4 — FIN inside the MCE-of-record** on top of 7.5(i): re-apply `apply_10_4.py`. That brings in the forward 10-year rate and forward UIP.
   Exit: D1–D5 PASS with W3e True and W1 PASS; E2/E3 anticipation (both the 10-year and FX impacts decline with k).
3. **10.2 — forward wage-slack PV** under the decision above. Exit: the 2T seed bounded, the nominal gate walls hold, W3e True, D2′ plausible.
4. **The MCE scoreboard.** Re-score D1–D5 and D2′ with MCE carrying every forward object; update the declaration (Amendment 3) and the RDP table.
5. **Optional, only if 1–4 land:** a uniqueness or determinacy check of the MCE linearisation, because R6 says a PF path certifies existence only.

## How to work (non-negotiable; each line was paid for)

- **One `.mod`/harness change per row, through an `apply_<row>.py`** with every anchor asserted exactly once and a NOOP when re-run. Snapshot
  the touched files to `research/model_build/dd_twin_port/lean/snap_<row>/` before applying. Note that `apply_8_5.py` applies by default, with no dry-run mode.
- **Battery:** `zsh dd_twin/run_step.sh <TAG>` takes about 100 minutes now; the PF leg alone is 40–70. Run it in the background and wait on the
  token with an `until [ -s dd_twin/<TAG>.done ]` loop. Tags continue from `L92`. Kill a stuck battery with `pkill -f "run_step.sh <TAG>"`
  plus the `dd_twin` MATLAB pid **only**: other MATLAB processes on this machine (for example `MCT-PCE`) are not yours.
- **Smoke-test on a scratch clone first:** copy `dd_twin/` and symlink `dynare`, `research`, `data` and `documentation` into your scratchpad.
  Row 10.1 was found exploding at 2T this way before any battery was spent.
- **Verify that a landed change reached the COMPILED model**, by grepping `dd_twin/model/consumption_joint*.mod`, never trusting a green PILOT.
  L88A was void because a block control aborted and the build silently kept the old parameter.
- **Read tokens, not exit codes.** A report's mtime older than the battery means that leg did not run.
- **Walls block and bands do not** (R58). Exit = D1, D2′, D3, D4 anticipation, D5 PASS in the scoreboard
  (`python3 dd_twin/aux/check_three_regime.py`, selftest 19/19).
- **After a landing, pay the re-pins:**
  - `python3 research/model_build/dd_twin_port/ecb_ladder_2026-09-02/repin_check_u.py --apply`, with the README §6.2 line by hand;
  - `check_three_regime.py --repin`;
  - `make_twin_regime_table.py`, then check `check_twin_regime_table.py`;
  - any Check MJ/X zero-set moves, adjudicated before ratcheting.

  Then run `zsh dd_twin/aux/run_guard_sweep.sh`. Checks Z, Q and W are by-design disclosures; Check W is SEALED at L91A, so a W FAIL after a
  landing is expected until a versioned `freeze_parity_record.py --refreeze --register=...`.
- **Records per row:** `research/model_build/dd_twin_port/lean/ROW_<id>.md` (predictions **before** the battery, adjudication after), one register entry in
  `research/open project issues.md`, the ledger row in `WORKFLOW_STATUS.md` (`python3 dd_twin/aux/check_workflow_status.py` must PASS; new
  rows are also listed in `SYNTHESIS_AND_WORKFLOW.md`), and evidence under `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_<id>/`.
- **Stop rule:** one build plus one adjudicated fix per row, then REVERT from the snapshot (verify the bytes against the snapshot) and disclose
  the measured cause.
- **Closed items stay closed:** `alpha_c_r = 0`, the imposed +1 PV restriction, the insulated belief VAR, the hand-rolled m=1 recursion,
  `theta_dem = 0` (lock), `res_carry = 'hosts'` for R0. `dynare/` is read-only, except for a REGIME=0 compile that a probe restores.
- Before any structural port, **decompose production's own equation beside the twin's**. Row 11.23 looked structural and was a missing `/100`.

## Done means

The declaration's Amendment 3 states, from a battery token, that the MCE column carries every forward object production's REGIME=1 runs
(or discloses with a measured cause which one cannot be carried and why), that D1–D5 PASS with D2′ plausible in all three regimes, and that
W3e, W1 and E2/E3 anticipation hold in MCE. Report what landed, what reverted, and anything that needs my decision.
