function dbase = belief_core_dbase(dbase, pprod)
% belief_core_dbase — build a HISTORY on the database for every SHARED BELIEF CORE state
% that does not already have one. Called by every block that includes the core.
%
% WHY IT EXISTS. Dynare's PAC estimator reads a data series for EVERY `var_model` member
% (`pac.estimate.init` -> `dynamic_set_auxiliary_series`), so a companion state with no
% history kills the block with a bare `dseries::subsref: Unknown public method` and no clue
% which variable. It cost two debugging cycles on 2026-08-25 before the pattern was named.
% ⭑ Solved ONCE here rather than six times, for the same reason the core itself is.
%
% ⛔ A ZERO SERIES IS NOT AN ACCEPTABLE HISTORY. A state that never moves cannot predict its
% target, so the mint returns a coefficient of exactly zero and the channel is dead while
% every wall stays green — Check J's class, and precisely the defect Check B found in mining.
% Every construction below therefore runs the state's OWN LAW on observed forcing, and the
% function ASSERTS that the result actually varies.

    need = @(n) ~ismember(n, dbase.name);

    % AU_S_GAP_LAG — production's b_s_gap_lag (au_pac.mod:2084) is a pure lag copy.
    if need('AU_S_GAP_LAG')
        s = dbase.AU_S_GAP.data;
        dbase.AU_S_GAP_LAG = dseries([NaN; s(1:end-1)], dbase.dates(1), 'AU_S_GAP_LAG');
    end

    % AU_G_GAP — production's belief b_g_gap (:2078) is an AR(1) on the fiscal gap, and its
    % LIVE counterpart is g_dem_gap (:2645) = g_dem_gap(-1) + (dln_g - g_g): a CUMULATED
    % government-demand gap, SS = 0. Built from the twin's own AU_G at the ported trend
    % growth au_g_g, so the belief state has real forcing rather than a dead AR from zero.
    if need('AU_G_GAP')
        g   = log(dbase.AU_G.data);
        gg  = pprod('g_g') / 100;                 % %/q -> log-growth: the VISIBLE bridge
        dev = [NaN; diff(g)] - gg;
        c   = zeros(size(dev));
        i0  = find(isfinite(dev), 1);
        for t = i0:numel(dev)
            c(t) = c(max(t-1, 1)) + dev(t);
        end
        c(1:i0-1) = NaN;
        c = c - mean(c(isfinite(c)));             % SS = 0, as production's is
        dbase.AU_G_GAP = dseries(c, dbase.dates(1), 'AU_G_GAP');
    end

    % The guard the comment above promises. A constant series here would be a silent
    % wired-but-weightless channel, so it is an ERROR, not a warning.
    for nm = {'AU_S_GAP_LAG', 'AU_G_GAP'}
        d = dbase.(nm{1}).data; d = d(isfinite(d));
        assert(~isempty(d) && std(d) > 0, ...
            'belief_core_dbase: %s has no variation — it would mint a loading of exactly zero', nm{1});
    end
end
