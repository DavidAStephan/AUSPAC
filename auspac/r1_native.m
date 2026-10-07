function on = r1_native(host, natmap)
% r1_native — ⭐ THE S9 STAGE R1 PROBE SWITCH (documented, DEFAULT-OFF, ASSERTED INERT).
%
% WHY IT EXISTS. Every Class-A host in this AUSPAC runs its OWN native fit first and is then
% overwritten by production's literal one line later (the §1.-136 FULL FIDELITY FIRST
% ruling). The native answer therefore already exists inside every pilot run and is thrown
% away. S9 stage R1 has to put a number on what re-estimating a host would DO — the
% decision table the principal picks from — and the honest way to get it is to decline the
% overwrite for ONE named host and let the rest of the pilot run on top of the native fit.
%
% It is the AUSPAC_S7G_OFF machinery (§1.-201, the G24 entry) generalised from one block's
% four tilts to seven blocks' speed vectors, and it keeps that switch's two rules:
%   * the probe prints a banner into the block report, so a probe run can never be
%     mistaken for a landed one;
%   * the block's own PORT LANDED assertion is left to go FALSE rather than being
%     suppressed — that flip is control C-R1b and it is what proves the switch reached the
%     executed code (the T4 constant-form-control pattern, §1.-235).
%
% CONTRACT.
%   on = r1_native('<host>', {'<param>', <native value>; ...})
%   Called IMMEDIATELY AFTER the block's port overwrite and BEFORE its
%   pac.update.expectation / port_ok computation, so that:
%     - h and the growth-neutrality term RE-MINT at the native speeds (§1.-143(5)) with no
%       extra call — the existing one does it;
%     - port_ok is computed on the LIVE (native) values and correctly reads false.
%
%   Environment variable AUSPAC_R1_NATIVE selects the host(s):
%     unset / empty  -> DOES NOTHING, returns false. This is the shipped path.
%     'all'          -> every host takes its native set (a joint probe; not used by R1's
%                       per-host table, provided so the switch has no special case).
%     'dwelling,mining' -> a comma-separated list of host names.
%
% ⛔ IT IS A PROBE, NOT A CONFIGURATION. Nothing is ever COMMITTED with this variable set;
% the stage's own acceptance re-runs the battery on the default path afterwards.
%
% ⚠ MEMBERSHIP IS THE CALLER'S, AND THE RULE IS MECHANICAL (PREREG §2): a parameter enters
% a host's native map iff the block ESTIMATED it natively in the same run AND the block's
% port section OVERWRITES it. Ported constants that were never natively fitted stay
% ported in every probe.
%
% See research/model_build/dd_twin_port/s9_2026-08-31/PREREG_S9_R1_SPEED_ADJUDICATION.md.

    env = getenv('AUSPAC_R1_NATIVE');
    on  = false;
    if isempty(strtrim(env))
        return
    end
    sel = strtrim(strsplit(env, ','));
    on  = any(strcmpi(sel, 'all')) || any(strcmpi(sel, host));
    if ~on
        return
    end

    assert(iscell(natmap) && size(natmap, 2) == 2, ...
           'r1_native: natmap must be an N-by-2 cell {name, native value}');
    for k = 1:size(natmap, 1)
        v = natmap{k, 2};
        assert(isnumeric(v) && isscalar(v) && isfinite(v), ...
               'r1_native: %s has no finite native value captured — the block''s nat_* capture moved', ...
               natmap{k, 1});
        set_param_value(natmap{k, 1}, v);
    end
    fprintf(['\n**  S9 R1 PROBE ACTIVE (AUSPAC_R1_NATIVE=%s): host %s runs at its NATIVE fit.\n' ...
             '    Port overwrite DECLINED for: %s\n' ...
             '    PROBE RUN — not a landed configuration. PORT LANDED is EXPECTED to read false.\n\n'], ...
            env, host, strjoin(natmap(:, 1)', ' '));
end
