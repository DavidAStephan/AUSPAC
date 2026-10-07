function [pes, tbl] = pf_termpe(binfo, Y, mlP, Tn, mode)
% pf_termpe — the auspac's PF TERMINAL CONDITION for the ten forward expectation states,
% derived from the model's own no-shock path. Register §1.-81.
%
% THE OBJECT. `build_joint_mce` rewrites every PAC host to production's m=1 recursion
%
%     PE_t = (1-ec)*beta*PE_{t+1} + ec*(TARGET_t - TARGET_{t-1})
%
% whose forward solution is  PE_t = sum_k ((1-ec)*beta)^k * ec * dTARGET_{t+k}.  §1.-80
% pinned PE_{T+1} = 0. That is the correct terminal condition for a STATIONARY target and
% the wrong one here: the auspac is in dd/LEVELS space and its targets DRIFT (§1.-72 — no
% balanced growth path), so for a target growing at g the stationary expectation is
%
%     PE* = ec*g / (1 - (1-ec)*beta)
%
% and a wrong terminal value decays backward at (1-ec)*beta per quarter, which at
% beta = 0.98 and the auspac's own estimated speeds is slow — half-lives of 4 to 14
% quarters, so at the slow end a terminal error is still 13% of itself 40 quarters
% earlier. MEASURED at §1.-81 on the converged T=80 path: every one of the ten PE states
% is dragged essentially to zero by its own terminal quarter (|PE_T - PE*|/|PE*| between
% 0.89 and 1.18 across the ten hosts), so the mis-specification is real and visible
% inside the window, not confined to the last few quarters.
%
% ⚠ WHAT IT IS *NOT*. It is NOT why the 2T solve failed — that was an absolute
% convergence wall below the double-precision floor (`pf_solve_auspac`'s header). §1.-80
% named the terminal condition by elimination and the elimination was wrong. It is fixed
% here because it is wrong, not because it was the blocker.
%
% ⚠ g IS MEASURED, NEVER TYPED, and it is measured from THAT HOST'S OWN TARGET on the
% auspac's own no-shock baseline — the §1.-70 pinning doctrine ("pin to the model's own
% sustained moments") applied to a boundary condition. It is taken over the last 20
% quarters of the supplied path, i.e. as far from the launch transient as the path goes.
%
% INPUTS   binfo  from build_joint_mce (hosts, ec parameter names, target names, beta)
%          Y      a converged no-shock endo_simul, ny x (mlP+Tn+mldP)
% OUTPUTS  pes    terminal PE, ordered as find(startsWith(M_.endo_names,'PE_MCE_'))
%          tbl    per-host record, for the report

% ⭐⭐⭐ STRUCTURAL MODE (2026-08-30) — DEFAULT ON. `g` FROM THE MODEL'S BALANCED GROWTH
% PATH, NOT FROM THE PATH'S TAIL, AND THE OLD MODE IS RETAINED FOR COMPARISON.
%
% ⛔ WHY THE TAIL MEASUREMENT IS CIRCULAR, MEASURED NOT ARGUED. `g` was the mean drift over
% the LAST 20 quarters -- the part of the path that has drifted FURTHEST from balanced growth.
% On the 2T = 400 no-shock path the price target's tail drift is ~2.9e-3 while its balanced
% value is ~1.155e-2, so PE* is pinned FOUR TIMES TOO SMALL, which drags the path down, which
% lowers the tail drift, which lowers PE* again. pf_phase2's own four-window table records the
% symptom: AU_PQ_TARGET's drift decays 1.124e-02 -> 1.528e-03 (spread 1.51) while the other
% five hosts sit at 0.00-0.05, and AU_RW_L and PE_MCE_AU_PQ both march LINEARLY with
% last/first step ratios of 0.95 and 1.02 -- unit roots, not convergence.
% ⭑ The file's own header already suspected the class: "a terminal condition read off each
% run's own tail is horizon-dependent BY CONSTRUCTION, so it ADDS to the very thing LEG C is
% measuring." This removes the last of that self-reference.
%
% ⭐ THE BALANCED RATE IS MEASURED AND EXACT ON THE NO-SHOCK PATH. AU_ELS_L -- effective labour
% supply, built from population, participation and hours trends -- drifts at 5.302e-3 with a
% four-window spread of 0.00, i.e. constant to every printed digit. That is the auspac's real BGP
% rate. A NOMINAL host adds au_pi_ss/100. Both are read from the model, never typed (§1.-70:
% pin to the model's own sustained moments; a contaminated endogenous TAIL is not one).
% ⛔ THE FIRST VERSION OF THIS COMMENT CALLED AU_ELS_L "EXOGENOUS" AND CHECK T REFUTED IT IN THE
% SAME RUN: its closure reaches the endogenous AU_UBAR_EFF and AU_USTAR_GAP, so it is wired to
% the NAIRU block. ⭑ The derivation does NOT need exogeneity and never did -- it needs a
% constant drift ON THE NO-SHOCK PATH, which is what a terminal condition is a statement about,
% and which the assert below tests directly at run time. Corrected rather than pinned away,
% because "exogenous" would invite a later reader to assume the series cannot move under a
% shock. It can.
% ⚠ CLASSIFICATION IS MEASURED AND ASSERTED, NOT HARDCODED BY NAME: each host's own drift is
% read in an EARLY window (25-50 % of the path, past the launch transient and before the
% contamination), and must sit unambiguously nearer g_real or g_real + pi_ss. The two candidates
% differ by au_pi_ss/100 = 6.25e-3, so "unambiguous" is a real test and it fires if a host is
% neither.
global M_
if nargin < 5 || isempty(mode), mode = 'structural'; end
ipe = find(startsWith(M_.endo_names, 'PE_MCE_'));
pes = zeros(numel(ipe), 1);
% ⛔ the initialiser must carry EVERY field the assignment below sets, or MATLAB refuses with
% "Subscripted assignment between dissimilar structures" -- which is exactly how g_tail/mode
% failed on their first run.
% ⭐ ADDED 2026-09-01 (register §1.-248, the principal's OPTION B): `p`, `gObs`, `gR`, `gN`.
% PURELY ADDITIVE REPORTING FIELDS — no classification logic is changed by this commit and the
% 0.45 wall below is byte-identical to what it was. `p = (gObs-gR)/(gN-gR)` is the drift's
% NORMALISED POSITION from the real BGP rate to the nominal one. It is stored rather than left
% to the caller because reconstructing it from `dist` requires knowing which side of the gap
% the host fell on (`p = dist*0.45` if cls=='REAL' else `1 - dist*0.45`) AND that the host sits
% between the two rates at all — arithmetic a caller will eventually get wrong. ⚠ THREE
% NORMALISATIONS NOW TRAVEL IN THIS TABLE AND EACH IS LABELLED (trap 40): `gObs`/`gR`/`gN` are
% DRIFTS in log points per quarter, `p` is a FRACTION OF THE GAP between them, and `dist` is
% normalised to the 0.45 WALL. They are not interchangeable.
tbl = struct('host', {}, 'ec', {}, 'g', {}, 'pestar', {}, 'pe_T_zeroterm', {}, ...
             'g_tail', {}, 'mode', {}, 'dist', {}, 'cls', {}, ...
             'p', {}, 'gObs', {}, 'gR', {}, 'gN', {});

for k = 1:binfo.n_hosts
    pv = sprintf('PE_MCE_%s', binfo.hosts{k});
    iP = find(strcmp(M_.endo_names, pv), 1);
    iT = find(strcmp(M_.endo_names, binfo.target{k}), 1);
    ec = M_.params(strcmp(M_.param_names, binfo.ec{k}));
    tgt = Y(iT, mlP+(1:Tn));
    dT  = diff(tgt);
    K   = min(20, numel(dT));
    g_tail = mean(dT(end-K+1:end));                 % the OLD, self-referential estimate
    if strcmp(mode, 'structural')
        % ⭐ S0.2 (2026-09-01, register §1.-245): the nested classifier now RETURNS its
        % normalised distance to the 0.45 wall as well as g, so the MARGIN can travel with
        % the VERDICT into the report instead of living only in stdout. Trap 62: a binary
        % guard near its threshold reports a CAUSE it cannot see, and the only cure is to
        % put the margin where the verdict is read. NO CLASSIFICATION LOGIC IS CHANGED.
        [g, gdist, gcls, ginfo] = pf_bgp_drift(dT, Tn, binfo.hosts{k}, binfo.target{k});   % nested below; asserts its own classification
    else
        g = g_tail; gdist = NaN; gcls = 'tail';
        % tail mode never derives gR/gN, so the position is UNDEFINED, not zero. NaN so a
        % consumer cannot silently read a fabricated 0 as "converged to the real rate".
        ginfo = struct('p', NaN, 'gObs', NaN, 'gR', NaN, 'gN', NaN);
    end
    aa  = (1-ec)*binfo.beta;
    ps  = ec*g/(1-aa);
    j   = find(ipe == iP, 1);
    assert(~isempty(j), 'pf_termpe: %s is not in the PE index set', pv);
    pes(j) = ps;
    tbl(end+1) = struct('host', binfo.hosts{k}, 'ec', ec, 'g', g, 'pestar', ps, ...
                        'pe_T_zeroterm', Y(iP, mlP+Tn), 'g_tail', g_tail, 'mode', mode, ...
                        'dist', gdist, 'cls', gcls, ...
                        'p', ginfo.p, 'gObs', ginfo.gObs, 'gR', ginfo.gR, 'gN', ginfo.gN); %#ok<AGROW>
end

% ---- the structural BGP drift, classified per host and ASSERTED ----------------------
    function [g, dist, cls, info] = pf_bgp_drift(dT, Tn, hostnm, tgtnm)
        % BGP2 diagnostics: the assert below now NAMES the host/target it fired on — its
        % first firing (BGP2 run 4) burned a battery run identifying the host by hand.
        if nargin < 3, hostnm = '?'; tgtnm = '?'; end
        iELS = find(strcmp(M_.endo_names, 'AU_ELS_L'), 1);
        assert(~isempty(iELS), ...
            ['pf_termpe: AU_ELS_L is not in the MCE model, so the auspac''s real balanced ' ...
             'growth rate cannot be read. It is the EXOGENOUS effective-labour-supply trend ' ...
             'and it is what makes this terminal condition non-circular -- do not substitute ' ...
             'an endogenous trend for it.']);
        dE = diff(Y(iELS, mlP+(1:Tn)));
        gR = mean(dE);
        % the exogenous trend must BE exogenous: constant to machine precision, or the
        % premise of this whole derivation is false and the assert says so.
        assert(std(dE) < 1e-9, ...
            ['pf_termpe: AU_ELS_L''s drift is NOT constant (std %.3e), so it is no longer a ' ...
             'clean exogenous trend and cannot anchor the terminal condition. Re-derive ' ...
             'before trusting PE*.'], std(dE));
        pss = M_.params(strcmp(M_.param_names, 'au_pi_ss'));
        gN  = gR + pss/100;
        % classify on an EARLY window: past the launch transient, before the contamination
        w   = round(0.25*Tn):round(0.50*Tn);
        gObs = mean(dT(w(w <= numel(dT))));
        if abs(gObs - gR) <= abs(gObs - gN), g = gR; else, g = gN; end
        gap = abs(gN - gR);
        % S2-session instrumentation (principal-ruled 2026-08-31, print-only — §1.-228's
        % trap 45): the margin is printed on SUCCESS too, so the next marginal move is
        % visible BEFORE it crosses the 0.45 wall. The S1A abort had no before-record.
        if g == gR, cls = 'REAL'; else, cls = 'NOMINAL'; end
        % ⚠ `dist` is computed for REPORTING ONLY and the pass/fail expression below is left
        % BYTE-IDENTICAL to what it was, so this cannot move a verdict by a rounding step.
        % dist < 1 is the accept region; dist -> 1.000 from either side is TOO CLOSE TO CALL.
        dist = min(abs(gObs-gR), abs(gObs-gN)) / (0.45*gap);
        % ⭐ ADDED 2026-09-01 (§1.-248). `p` is the drift's NORMALISED POSITION from gR to gN —
        % a DIFFERENT normalisation from `dist`, which is measured against the 0.45 wall. It is
        % computed here, from the same three numbers the classifier uses, and RETURNED WITH
        % THEM so a consumer can re-derive it and check this line (control C-B4). ⚠ REPORTING
        % ONLY: nothing below reads `info`, and the pass/fail expression is untouched.
        info = struct('p', (gObs - gR)/(gN - gR), 'gObs', gObs, 'gR', gR, 'gN', gN);
        fprintf('pf_termpe: %s (%s) gObs %+.4e -> %s (distance %.3f of the 0.45 wall, p %.5f)\n', ...
                hostnm, tgtnm, gObs, cls, dist, info.p);
        if ~(min(abs(gObs-gR), abs(gObs-gN)) < 0.45*gap)
            % BGP2/R2 diagnostics: the full drift PROFILE decides between "a transient the
            % window has not outlived" (drift converging toward gR or gN late) and "a
            % structurally mixed drift" (parked between them). Printed INTO the error so a
            % failing battery run is itself the measurement.
            wins = [0.10 0.25; 0.25 0.50; 0.50 0.75; 0.75 0.95];
            prof = '';
            for wi = 1:size(wins,1)
                ww = round(wins(wi,1)*Tn):round(wins(wi,2)*Tn);
                ww = ww(ww >= 1 & ww <= numel(dT));
                prof = sprintf('%s  [%3.0f-%3.0f%%%%] %+.4e', prof, 100*wins(wi,1), 100*wins(wi,2), mean(dT(ww)));
            end
            error(['pf_termpe: host %s (target %s): early-window drift (%.4e) is near NEITHER the real BGP ' ...
                   'rate (%.4e) nor the nominal one (%.4e). Classification unsafe; PE* must not be pinned by ' ...
                   'this route until understood. DRIFT PROFILE:%s  [tail 20q] %+.4e'], ...
                  hostnm, tgtnm, gObs, gR, gN, prof, mean(dT(end-min(19,numel(dT)-1):end)));
        end
    end
end
