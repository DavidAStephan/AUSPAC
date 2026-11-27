<!-- model-sha1: 662c5b76bc38205a37187ff101d0d02d4f2f1196 | repo-head: ba23de4 | flags:  | written: 2026-11-27 -->
# pyFRB/US read against AUSPAC: what it offers (2026-11-27)

The principal asked: read the Python FRB/US (`references/pyfrbus`, pyFRB/US 1.1.1) and say whether anything in it fixes, improves or
debugs AUSPAC. Read in full: the solver (`pyfrbus/newton.py`, `solver.py`, `solver_opts.py`), the MCE set-up and terminal values
(`frbus.py`, `equations.py`), `mcontrol.py`, `stochsim.py`, the user guide (`docs/user_guide.html`) and the five demos. In
`models/model.xml`: the foreign sector, the policy rule and r*, the fiscal rule, and the expectations equations (VAR and MCE).
Tags as CLAUDE.md: [stated] read in code, data or the register; [inferred] reasoning not run.

## 1. Used today: the forward solves' cost (register §1.-1210, ROW UF COST)

- FRB/US takes its MCE terminal values from the input data, as exogenous series (`pyfrbus/equations.py:53-57`; the user guide's "MCE
  Solver Algorithm"). It has no terminal fixed-point loop. Its Newton stops when the step's 2-norm is under 1e-4 and the residual's
  under 5e-4 (`solver_opts.py`; `newton.py:125-132`), well above round-off [stated].
- AUSPAC's new AU_PV_FRB terminal had two faults. Its 1e-14 test sat at round-off, on a quantity carrying the flow's round-off times
  1/(1 - 0.92) = 12.5. It also read the inflation terminal one pass late. So the test was met by chance, and forward solves ran to the
  41-pass cap: the light battery's class table made 77,142 Dynare calls against EUL1's 9,580. The fix assigns it after the flat set and
  judges its move in flow units. On HY at T = 200: setup 1,054 -> 328 s, ramp 514 -> 88 s, direct 18.7 -> 5.2 s; the paths agree to
  3.8e-12 [stated: `research/model_build/programmes/exchange_rate_closure_2026-11-24/evidence/UF_fp_probe.log`]. That is not FRB/US's
  method, but the lesson is the same: a stopping test set at round-off ends by chance.

## 2. Recommended: conditioned forward scenarios by an exogenous/endogenous swap

- `mcontrol` (`pyfrbus/mcontrol.py:39-57`) appends, for each instrument, `(inst - old_inst)*(1 - switch) = (traj - targ)*switch` and
  solves the whole stacked system ONCE [stated].
- Dynare 7.0 does the same natively: `perfect_foresight_controlled_paths` (`<dynare>/matlab/perfect-foresight-models/
  controlled_paths_by_period.m`, `controlled_paths_substitute_stacked_jacobian.m`). It is allowed with `stack_solve_algo` 0-3 or 6-10, and
  not with `block`, `bytecode` or a purely backward model (`perfect_foresight_solver_core.m:105-122`) [stated]. AUSPAC has never used it:
  no hit in `auspac/`, `research/model_build/` or the register [stated].
- AUSPAC's `auspac/scenario/condition_path_fwd.m` measures the Jacobian by one full solve per (leg, quarter), then re-solves by chord
  Newton (up to 8 passes). The stopped HY policy-rate report had started 10 ramp solves in 78 minutes
  [stated: `evidence/UFL1_tail_try1_stopped.txt`]. With the swap, one stacked solve would replace most of those [inferred].
- What integration needs [inferred]: `pf_solve_auspac.m`'s R1 and polish steps build the stacked Jacobian themselves
  (`perfect_foresight_problem`), so they would need the same column swap. The terminal fixed point is unchanged. The test: the HY and
  MCE policy-rate EXAMPLE reports must match the current route within the scenario walls (C-EQ 1e-9, relres 1e-10). The R0 loop
  (`condition_path.m`, quarter by quarter) stays, because controlled paths refuse a purely backward model.

## 3. For the principal: the external balance through the exchange rate (FRB/US's country-risk term)

- FRB/US's real exchange rate is a LEVEL equation (`model.xml`, `fpxr`):
  `log(fpxr) - log(fpxrr) = 0.048*(rg10 - zpi10f - frl10 + fpi10t) + 0.5*(fnin/xgdpn)`. Its residual `fpxrr` error-corrects at 0.027 a
  quarter toward an exogenous trend, and the NFA identity `fnin` carries valuation effects on the gross positions [stated]. Net
  foreign assets move the real exchange rate's level, and that is what closes FRB/US's external balance [inferred].
- AUSPAC's history of this term:
  - It had a smaller version, `au_s_nfa`, in the gap law through the AR(0.775) filter. Its long-run loading was 0.050 % of the real
    exchange rate per point of NFA (in % of quarterly GDP), set at the reference comparator's point estimate (§1.-801). It was
    unidentified on AUSPAC's data, because the NFA gap is zero on history by construction (§1.-790) [stated].
  - Row AB2 set it to zero (R470, 2026-11-24). That was the principal's choice, after dev loops RVAB4 and RVAB5 showed the leg mattered
    little and NFA settled without it (`research/model_build/programmes/close_out_2026-11-13/LOG.md`, 11-24 09:36 to 10:36) [stated].
  - FRB/US's loading is about 0.125 % per point, roughly 2.5 times AUSPAC's old one, and it sits in the level equation [inferred: this
    assumes `xgdpn` is at an annual rate, the NIPA convention].
- Why it matters now: R482 re-specified programme SW's scorecard item S2 as "settled by Q800", because no wealth channel could reach the
  original target (§1.-1209, stage S10). FRB/US is a comparator that closes NFA through the exchange rate instead, a form stage S9 did
  not test.
- Cautions from AUSPAC's own record: the old leg carried 94-100 % of R0's late exchange-rate tail, through the NFA stock's slow root
  0.982 (§1.-790, R205's domain), and W3e killed CN1 (§1.-795, §1.-800). Any test must read W3e.
- The option: a Tier D test of an NFA term in `AU_S_BAR` (the equilibrium rate), calibrated at FRB/US's loading and disclosed, reading
  how long NFA takes to settle and W3e. It partly reverses R470, so it is the principal's call.

## 4. For the principal: a learning r* beside, or instead of, the integral

- FRB/US's `rstar = rstar(-1) + 0.05*(rrff - rstar(-1))*drstar` (`model.xml`) lets the rule's neutral rate learn the realised real rate.
  Its MCE demo switches it on from the 40th quarter of a 60-year horizon (`demos/example2.py`), so a permanent shock does not leave a
  rate gap at the data terminal [stated].
- AUSPAC's stage S7 found that with the integral off, permanent demand arms settle with the policy rate 0.10-0.18 pp a year over neutral.
  The integral closes that gap by forcing the cumulated spread to zero, which implies a price-level target nobody chose (stage S6).
  FRB/US's device closes the same gap by moving neutral instead [stated for the S6 and S7 readings; the comparison is inferred].
- It changes the policy rule, so it is the principal's call. (The scenario tool's C-RULE refuses an r* path in a spec; a rule in the model
  is a different thing.)

## 5. Read and not recommended

- **The 10-year yield.** FRB/US's MCE form is `zrff10 = y1*rff + y2*zrff10(+1)`, one lead. AUSPAC's Form A is the flat 40-quarter average
  (`auspac/model/build_joint_mce.m:52`), whose leads add auxiliaries: 646 endogenous in HY and 654 in MCE, against R0's 569 [stated].
  A recursion would shrink the stacked system, but it would change the yield's weights and the published IRFs.
- **Tolerances.** FRB/US's 1e-4 and 5e-4 are far looser than AUSPAC's 1e-10 walls, and AUSPAC's own record (§1.-112, §1.-117) shows
  loose inner stopping rules failing. Keep the walls; fix any test that sits at round-off, one at a time, as ROW UF COST did.
- **Stochastic simulation.** FRB/US draws single historical quarters i.i.d. (`pyfrbus/stochsim.py:54-58`). AUSPAC's residual bootstrap
  draws 4-quarter blocks jointly (`auspac/scenario/scenario_bands.m:3-6`), which is already the more careful design.
- **Newton refinements.** Row preconditioning (`newton.py:329-335`), Jacobian reuse (`:70-116`) and damping on domain errors
  (`:142-182`) are not exposed by Dynare's `sim1`, and after ROW UF COST the main cost is gone.
- **The fiscal closure.** FRB/US's trend personal tax rate stabilises either the debt ratio or the surplus ratio, by switch (`trpt`;
  `dfpdbt` / `dfpsrp`). It was not compared in detail with AUSPAC's stabiliser.
- **The regime map.** FRB/US has VAR / mcap / wp / mcap+wp / all; AUSPAC's R0, HY (financial markets forward, = mcap) and MCE (all).
  A wage-price-only forward regime has no AUSPAC counterpart; not proposed.
