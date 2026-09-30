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

    % ⭑ M4 STEP B. `pcore` reads a bc_* value out of the GENERATED belief_core_vals.inc.
    % ⛔ WHY NOT `pprod`: rho_pm and b_pm_s_belief are ABSENT from the compiled production model
    % -- they live only in the satellite archive/aux/aux_consumption.mod, which is the whole of
    % FINDINGS_M4_STEP_A.md §6.2 and the reason DECISION_RULE_M4B.md §0 had to be ruled. Reading
    % them from the generated .inc means the history and the EQUATION use ONE source; a second
    % hand-copy here is exactly this repo's dominant failure mode.
    corevals = fileread(fullfile(fileparts(mfilename('fullpath')), 'belief_core_vals.inc'));
    pcore = @(nm) local_pcore(corevals, nm);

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

    % ---- M3 STAGE B (register §1.-177). AU_YHAT_NMK_GAP and AU_YHAT_DW_GAP are CONSTRUCTED
    % states: nothing in the twin's dbase measures a non-market or dwellings VA gap, and
    % production's own BELIEF laws do not read one either (b_yhat_nmk_gap :2090 reads only
    % b_yhat_us and b_yhat_nm; b_yhat_dw_gap :2093 is a PURE AR(1)). So each history is its
    % OWN PORTED LAW run on observed forcing — the AU_IH_HAT / AU_N_HAT idiom — and NOT a
    % proxy for an unbuilt series. ⚠ This is why the stage needs no new data and claims no
    % industry disaggregation: the LIVE yhat_nmk_gap/yhat_dw_gap (:2285/:2288) DO read
    % yhat_nm_dem and ph_gap, and those remain unbuilt and unclaimed.
    if need('AU_YHAT_NMK_GAP')
        rho = pprod('rho_nmk'); bx = pprod('beta_nmk_xed'); bc = pprod('beta_nmk_c');
        fus = dbase.AU_YHAT_US.data / 100;     % AU_YHAT_US is PERCENT, the state FRACTION
        % ⭑ M5 STEP E: b_yhat_nm IS AU_YHAT_NM now -- the substitution is paid.
        % ⚠ THIS BRANCH IS DEAD since M5 STEP B+C ships AU_YHAT_NMK_GAP from build_dbase.m,
        % so need() stands down. It is repointed anyway: a dead branch left reading the old
        % object is a stale artefact that reads as a fix, this repo's dominant failure mode.
        fy  = dbase.AU_YHAT_NM.data;
        x = nan(size(fy));
        i0 = find(isfinite(fy) & isfinite(fus), 1);
        x(1:i0) = 0;                            % zero-mean gap: seed at 0, not at a forcing level
        for t = i0+1:numel(fy)
            if isfinite(fy(t-1)) && isfinite(fus(t-1))
                x(t) = rho*x(t-1) + bx*fus(t-1) + bc*fy(t-1);
            else
                x(t) = x(t-1);
            end
        end
        dbase.AU_YHAT_NMK_GAP = dseries(x, dbase.dates(1), 'AU_YHAT_NMK_GAP');
    end

    % AU_YHAT_DW_GAP — a PURE AR(1) with no forcing at all, so running its own law from zero
    % would give an EXACTLY ZERO series and a dead channel. Production's state is driven by
    % eps_q_dw. The history is therefore the twin's own dwellings-investment cyclical
    % deviation, de-meaned: a series with the right persistence class and real variation,
    % used ONLY as the NLS's auxiliary history. ⚠ The MINT reads the ported rho_dw from the
    % companion matrix, NOT this series, so the history cannot become the law (the §1.-99
    % mechanism, closed the same way it was for AU_DPOP_BAR).
    if need('AU_YHAT_DW_GAP')
        rho = pprod('rho_dw');
        ih  = log(dbase.AU_IH.data);
        d   = [NaN; diff(ih)];
        d   = d - mean(d(isfinite(d)));
        x   = nan(size(d));
        i0  = find(isfinite(d), 1);
        x(1:i0) = 0;
        for t = i0+1:numel(d)
            if isfinite(d(t-1)), x(t) = rho*x(t-1) + (1-rho)*d(t-1);
            else,                x(t) = x(t-1); end
        end
        dbase.AU_YHAT_DW_GAP = dseries(x, dbase.dates(1), 'AU_YHAT_DW_GAP');
    end

    % ---- M4 STEP B. AU_PI_M is the MILESTONE state, and it is the EASIEST of the constructed
    % ones: unlike AU_YHAT_NMK_GAP / AU_YHAT_DW_GAP it has REAL OBSERVED FORCING (the twin's own
    % FX gap), so its history is its own ported law run on data -- no proxy, no stand-in.
    % ⛔⛔ THE /100 IS THE SAME LOAD-BEARING BRIDGE THE EQUATION CARRIES, FOR THE SAME REASON:
    % production's b_pm_s_belief = 54.9 is calibrated on a FRACTION s_gap and AU_S_GAP is
    % PERCENT (build_dbase.m:603-604). Omitting it here would make the HISTORY 100x too
    % volatile while the EQUATION was right -- the two must agree or the NLS fits a fiction.
    % ⚠ AU_PI_M is a LEVEL (an inflation rate, mean pi_ss_au), NOT a zero-mean gap, so it seeds
    % at bc_pi_ss_au rather than at 0 -- the AU_PIBAR class, not the AU_YHAT_NMK_GAP class.
    if need('AU_PI_M')
        rho = pcore('rho_pm'); bpm = pcore('b_pm_s_belief'); pss = pcore('pi_ss_au');
        sg  = dbase.AU_S_GAP.data;
        x   = nan(size(sg));
        i0  = find(isfinite(sg), 1);
        x(1:i0+1) = pss;                        % the state's own mean, not zero
        for t = i0+2:numel(sg)
            if isfinite(sg(t-1)) && isfinite(sg(t-2))
                x(t) = rho*x(t-1) + (1-rho)*pss + bpm*((sg(t-1) - sg(t-2))/100);
            else
                x(t) = x(t-1);
            end
        end
        dbase.AU_PI_M = dseries(x, dbase.dates(1), 'AU_PI_M');
    end

    % The guard the comment above promises. A constant series here would be a silent
    % wired-but-weightless channel, so it is an ERROR, not a warning.
    for nm = {'AU_S_GAP_LAG', 'AU_G_GAP', 'AU_YHAT_NMK_GAP', 'AU_YHAT_DW_GAP', 'AU_PI_M'}
        d = dbase.(nm{1}).data; d = d(isfinite(d));
        assert(~isempty(d) && std(d) > 0, ...
            'belief_core_dbase: %s has no variation — it would mint a loading of exactly zero', nm{1});
    end
end

function v = local_pcore(txt, nm)
% Parse `bc_<nm> = <value>;` out of the GENERATED belief_core_vals.inc. Never a default:
% a missing value is an ERROR, for the reason make_belief_core.py refuses one.
    t = regexp(txt, ['(?m)^\s*bc_' nm '\s*=\s*(-?[\d.]+(?:[eE][-+]?\d+)?)\s*;'], 'tokens', 'once');
    assert(~isempty(t), 'belief_core_dbase: bc_%s not found in belief_core_vals.inc', nm);
    v = str2double(t{1});
end
