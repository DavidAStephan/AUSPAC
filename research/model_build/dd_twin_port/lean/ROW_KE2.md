<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: f0d889d0778b (UNCHANGED — no model edit) | repo-head: fd538b94 | written: 2026-09-08 -->
# ROW KE2 — THE TWIN-SIDE KNIFE-EDGE, AND THE SEVEN GATING SIGN WALLS
Tag: L62A
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: dd_twin/parity/negl_floor.m, dd_twin/aux/clause3_scan.py, dd_twin/parity/monetary_irf.m, dd_twin/parity/pf_monetary_irf.m, dd_twin/parity/hyb_monetary_irf.m, dd_twin/parity/govt_shock.m, dd_twin/parity/equivalence_battery.m, dd_twin/parity/shock_battery.m
Snapshot: research/model_build/dd_twin_port/lean/snap_KE2/
## Object — the two items §1.-377 left with the principal, ruled
⛔ **BOTH CHANGE WHAT THE TWIN IS SCORED ON.** Pre-registered in full; neither invents a number.
**PART A — THE TWIN-SIDE KNIFE-EDGE, AND WHY IT IS NOW SAFE TO BUILD.** §1.-377 refused a twin-side
floor because *"drive a leg to zero and it can never be killed"*. That loophole is real for a floor on
the **after** value alone. It is **closed by requiring BOTH sides**: a `1 → 0` flip is not a kill only
when `|twin@certQ|` is below the floor **before AND after**. ⭐ **A stage cannot manufacture its own
exemption, because the BEFORE value is HEAD's and no stage can change it.** A collapse from material to
negligible leaves BEFORE material, so a flip on the next stage is still killable. ⚠ **RESIDUAL, STATED:**
a **two-step** evasion survives — collapse a leg in one stage (no flip, so no kill), flip it in the next
(both sides now negligible). It is not free: step 1 degrades the magnitude verdict and moves the
TOTALGAP / INSIDE ratchets, which are separately guarded. Recorded, not claimed away.
⭐ **This is row 3.1's case:** `eps_g/real_exchange_rate_pct` −0.000752 → +0.00504 against cert
−0.1276 — **both sides below the floor**, a stage reverted on a flip between two rounding errors.
**PART B — THE SEVEN GATING SIGN WALLS GET THE CERT-SIDE FLOOR.** `monetary_irf` P1/P4/P6/P8,
`pf_monetary_irf:253`, `hyb_monetary_irf:434`, `govt_shock` WALL G1 are raw `sign(twin)==sign(cert)`
tests that BLOCK. None is below the floor today (certified 0.0748 … 2.32), so this is **prophylactic and
must change nothing**. ⛔ **A FLOOR ON A WALL IS A GUARD THAT CAN GO DARK** — this session's own dominant
failure mode — so each disarm **PRINTS LOUDLY**; it is never silent.
**AND THE FLOOR STOPS BEING A TYPED CONSTANT.** `NEGL = 1e-2` is typed in **three** places today. Four
more copies would be the typed-constant defect this session has paid for repeatedly (C-H9's vintage
literal, `pf_termpe`'s 1e-6). ⇒ new `dd_twin/parity/negl_floor.m` is the single source; `equivalence_battery`
and `shock_battery` are pointed at it and the four wall sites read it. ⚠ `t19_prod_loop_probe.m:103`
keeps its own copy — a historical probe outside the battery — **disclosed, not churned**.
## Predictions
| # | prediction; ⇒ = what else would produce it |
|---|---|
| E1 | **NOTHING MOVES.** `mod_sha1 f0d889d0778b`, `diff_legs` IDENTICAL, every ratchet at pin, all seven walls still **SCORED and passing** ⇒ any wall disarming today means a certified peak is below the floor and Part B is not prophylactic |
| E2 | `negl_floor()` returns **1.000000e-02** and the two battery files agree with it to machine zero ⇒ a mismatch means the de-duplication changed a value |
| E3 | Part A alone changes **no current verdict**: `clause3_scan` still reports **PASS — no kill** and the ALREADY-0 knife-edge list is unchanged ⇒ Part A is a rule for future transitions, not a re-adjudication of today |
| E4 | **replayed on row 3.1's own numbers** (−0.000752 → +0.00504, cert −0.1276), the amended rule returns **NOT A KILL**; replayed on §1.-324's (`+0.0269 → −0.5079`, cert +0.0329) it returns **KILL** ⇒ if 3.1 still kills the rule is inert; if §1.-324 stops killing the rule is too wide and Phase 3's revert would have been wrongly excused |
| E5 | the loophole is **closed**: a synthetic material→negligible flip (`+0.5 → −0.001`) returns **KILL** ⇒ if it returns NOT-A-KILL a stage can escape by collapsing a leg |
## Controls
**C1** E4/E5 are run as a **replay harness against the real function**, not by reading code. **C2** ⛔
**NEGATIVE, MUST BE SEEN TO FAIL:** the §1.-324 case and the material→negligible case must come back
**KILL**; a rule that never kills is not a rule. **C3** all seven walls print their scored/disarmed state
in their reports, so a future disarm is visible without reading code. **C4** `diff_legs` no value moved.
## VERDICT — read against **`L62A`**
| # | MET? + evidence |
|---|---|
| E1 | ⚠ **SUBSTANCE MET, LETTER MISSED — AND THE MISS IS THE ROW'S BEST RESULT.** Nothing moved: `diff_legs` **IDENTICAL**, `mod_sha1 f0d889d0778b`, `endo 374 / exo 122 / param 738`, `CLAUSE 3: PASS`, TOTALGAP 103/103, INSIDE 22/22, FRAGILE 0 crossed; the four `monetary_irf` walls and `WALL G1` all **scored and true**. ⛔ **But I predicted ZERO disarms and got ONE:** `govt_shock`'s `pi_au` leg, certified **−0.0039** — *below the floor*. It is **not a wall** (only `gdp_sgn` feeds WALL G1, `:110/:117`), its table row is **byte-identical to HEAD**, and it gates nothing. ⭐ **My own sweep had already named this leg; the prediction line did not carry it across.** The disarm printed loudly, which is exactly what `scored` exists for |
| E2 | **MET** ⇒ `negl_floor() = 1.000000e-02`, and `equivalence_battery` / `shock_battery` now read it rather than typing it |
| E3 | **MET** ⇒ `CLAUSE 3: PASS — no kill`; Part A re-adjudicates nothing today, it is a rule for future transitions |
| E4 | **MET, both directions** ⇒ replayed against the **real function**: row 3.1 (−0.000752 → +0.00504, cert −0.1276) **NOT A KILL**; §1.-324's `eps_pop_bar/RER` (+0.0269 → −0.5079) **KILL**, its `eps_ustar/exports_pct` (+0.2649 → −0.2961) **KILL**, row 1.4 (−0.237 → +0.226) **KILL**. ⇒ the rule bites where it should and **does not excuse the Phase-3 revert** |
| E5 | **MET** ⇒ the loophole is closed in **both** directions: material → negligible (+0.5 → −0.001) **KILL**, negligible → material (−0.001 → +0.5) **KILL** |
**Controls.** **C1** E4/E5 replay the real `_both_negligible` against real historical numbers, not a
re-implementation. ⛔ **C2 FIRED — four cases came back KILL**, so the rule is not vacuous. **C3** every
wall now prints its scored state; the one disarm is visible without reading code, which is how E1's miss
was found. **C4** no value moved. ⚖ **LAND.**
**Settles:**
1. ⭐⭐⭐ **THE LOOPHOLE THAT BLOCKED THIS FIX IN §1.-377 IS CLOSED BY REQUIRING BOTH SIDES, AND THE REASON IS STRUCTURAL, NOT A TOLERANCE CHOICE.** A floor on the **after** value alone lets a stage escape by collapsing a leg to zero. Requiring `|twin@certQ| < floor` **before AND after** makes that impossible: **the BEFORE value is HEAD's and no stage can change it.** A collapse from material to negligible leaves BEFORE material, so the next flip is still killable — demonstrated, not argued (E5, both directions). ⚠ **RESIDUAL, STATED:** a **two-step** evasion survives — collapse in one stage, flip in the next. Not free: step 1 degrades the magnitude verdict and moves the TOTALGAP / INSIDE ratchets, which are separately guarded.
2. ⭐⭐ **AND THE PROPHYLACTIC HALF WAS NOT PROPHYLACTIC.** I predicted the seven gating walls would all stay scored, *because* the sweep measured certified peaks of 0.075…2.32 — and then one leg disarmed at **−0.0039**. The sweep had **already flagged that leg**; the prediction simply did not carry it. ⛔ **A prediction derived from a summary of my own measurement, rather than from the measurement.** It is harmless here — the leg gates nothing and the table is byte-identical — but the lesson is the session's own: **re-derive the prediction from the artefact, never from the sentence you wrote about the artefact.**
3. ⭐⭐ **THE FLOOR STOPPED BEING A TYPED CONSTANT.** It was typed in **three** files and this row was about to add **four more** — the defect that produced C-H9's unprinted vintage literal and `pf_termpe`'s 1e-6 that aborted two battery legs. `dd_twin/parity/negl_floor.m` is now the single source; `equivalence_battery`, `shock_battery` and all seven wall sites read it, and `clause3_scan.py` **parses that file** rather than typing the number, so the Python and MATLAB halves cannot drift. ⚠ `t19_prod_loop_probe.m:103` keeps a copy — a historical probe outside the battery — **named, not churned**. ⚠ And `dd_twin/aux` is **not on the MATLAB path**, which is why the helper lives in `parity/`; a version in `aux/` would have been silently unreachable.
