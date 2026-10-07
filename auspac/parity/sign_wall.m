function [ok, scored] = sign_wall(auspac_peak, cert_peak)
% sign_wall -- a SIGN wall that knows what it cannot test (row KE2, 2026-09-08, §1.-378).
%
% ⭐ WHY. The harness carries THIRTEEN raw `sign(AUSPAC) == sign(cert)` tests and exactly ONE had a
% magnitude floor. SEVEN of the unguarded ones GATE. Row KE1 (§1.-377) fixed the one that was live;
% this is the same repair applied to the walls BEFORE one of them drifts, on the principal's ruling.
% A certified peak below the floor means PRODUCTION SAYS NOTHING HAPPENS -- there is no response to
% reproduce, so a sign test against it is not a measurement, it is a coin toss that can revert a
% stage. Measured on row 3.1: a stage reverted on a flip between -0.00075 and +0.005.
%
% ⛔ AND A FLOOR ON A WALL IS A GUARD THAT CAN GO DARK -- this session's own dominant failure mode.
% So `scored` is returned SEPARATELY and every caller PRINTS when it is false. A disarmed wall is
% never silent. Today NO wall disarms (certified peaks run 0.075 .. 2.32), so this is prophylactic
% and must change nothing; the print exists for the day that stops being true.
%
% ok      -- does the wall PASS (true when not scored: an untestable wall cannot fail)
% scored  -- was the sign actually TESTED
    if isnan(cert_peak) || abs(cert_peak) < negl_floor()
        ok = true; scored = false;
    else
        ok = (auspac_peak ~= 0) && (sign(auspac_peak) == sign(cert_peak));
        scored = true;
    end
end
