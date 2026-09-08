function v = negl_floor()
% negl_floor -- THE SINGLE SOURCE of the harness's negligibility floor.
%
% ⭐⭐⭐ WHY THIS EXISTS (row KE2, 2026-09-08, register §1.-378). `NEGL = 1e-2` was TYPED in three
% separate files, and row KE2 was about to add FOUR MORE copies to the gating sign walls. A typed
% constant duplicated across the harness is the defect this session has paid for repeatedly:
%   * C-H9 carried a typed MODEL VINTAGE (`strncmp(srcShaEntry,'737d70bf9331',12)`) that failed on
%     the correct state after any landing and was never printed (§1.-375);
%   * `pf_termpe` was given a typed absolute 1e-6 where every other host is judged by a pinned,
%     derived scale, and it refused at 0.0007 of that wall and ABORTED TWO BATTERY LEGS (§3b.2);
%   * M10's own instrument constants produced two conclusions that were artefacts.
% Seven copies of a number is six chances for them to drift apart silently.
%
% WHAT THE NUMBER MEANS. A CERTIFIED peak whose magnitude is below this is one where PRODUCTION
% SAYS NOTHING HAPPENS: there is no response to reproduce, so a SIGN test against it is not a
% measurement. `shock_battery.m` said it first, in its own words -- "certified peaks below this are
% CERT-NEGLIGIBLE (no sign flag)".
%
% ⛔ IT IS NOT A TOLERANCE AND MUST NOT BE USED AS ONE. It does not say "close enough"; it says
% "there is nothing here to be right or wrong about". Widening it would silence real responses.
%
% ⚠ ONE COPY SURVIVES, DISCLOSED: `dd_twin/probes/t19_prod_loop_probe.m:103` keeps its own literal.
% It is a historical probe outside the battery, and churning it in this row would be scope it does
% not need. Named here so the next reader finds it rather than discovering it.

    v = 1e-2;
end
