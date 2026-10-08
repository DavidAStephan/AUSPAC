% p38_prod_ugap_probe -- LADDER ROW 3.8, a MEASUREMENT-first row (no model change). Tag 3.8A.
% STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_3_8_LABOUR_UGAP.md Sec1.2, ARM P (production).
%
% WHAT THIS MEASURES. Production's u_gap = -ln_n_level + phi_lfp*lfp_gap (au_pac.mod:2684) on the
% two PERMANENT supply shocks eps_ustar/eps_pop_bar, split into P-L1..P-L4 (spec Sec1.2):
%   P-L1 u_gap split exactly into -ln_n_level and +phi_lfp*lfp_gap (identity, C2).
%   P-L2 ln_n_level split into its four weighted leaves (:2196) and each of ln_N_m/ln_N_nmk/ln_N_ag
%        split into its OWN-VA term and its TREND-NETTING term (the number that decides the
%        spec's 0.0900 mechanical trend content, §0 D(2)).
%   P-L3 ln_n_level_nm split into its b0_n ECM, three b*_n lags, pac_expectation_pac_n_nm, b5_n,
%        eps_n_nm; n_hat split into its six legs (only a_n_y, a_n_pop, a_n_rw non-zero).
%   P-L4 dln_pop_bar/cumulant, u_star_gap, dln_emprate/cumulant at every QS -- the arrival profile.
%
% TEMPLATE: auspac/probes/m5_prod_cpi_perm_probe.m (same compile, T=-(J0\Jm1)/R=-(J0\Jexo) state
% space, pval off M_.params via a LOCAL anonymous handle -- never a captured-by-value M_ --, H=400,
% the A3 shock-size normalisation off shock_index.csv's own target_size column, ONE fprintf per
% number). PRODUCTION SIDE ONLY -- one compile, REGIME=0, archive/ read-only.
%
% BECAUSE ln_N_m/ln_N_nmk/ln_N_ag/ln_n_level_nm/n_hat are THEMSELVES compiled endogenous STATES
% (each carries its own accumulator law in au_pac.mod), every split in P-L1..P-L4 is a per-period
% ACCOUNTING identity built directly from the compiled coefficients and the ACTUAL T/R-simulated
% paths of their own regressors -- exactly M5's VIEW-A idiom, never re-derived through a filter,
% because the state itself already carries the full closed-loop recursion. No m3_propagate_filter
% call is needed on the production side (nothing here isolates one source's COUNTERFACTUAL path).
%
% CONTROLS this probe computes and PRINTS (STAGE_SPEC_3_8 Sec3, the production-side reads):
%   C1  liveness: both shocks normalised, err < 1%% PRINTED (A3).
%   C2  identities, whole sweep, DERIVED floors (never a typed 1e-10):
%       K_ugap = 1 + phi_lfp + 1 (u_gap = -ln_n_level + phi_lfp*lfp_gap, both terms plus the sum)
%       K_nlevel = (share_n_nm-share_n_nmk-share_n_ag) + share_n_nmk + share_n_m + share_n_ag + 1
%       K_lfp = rho_lfp + |alpha_lfp_u| + 1
%       K_nlnm = 1 + b1_n + b2_n + b3_n + 1 (b4_n = 0, dropped) + 1 (n_lag+lags+pacexp+SR = dnlnm)
%       K_nhat = rho_n_aux + a_n_y + a_n_pop + abs(a_n_rw) + 1
%   C3  superposition: the ln_N_m/ln_N_nmk/ln_N_ag own-VA + trend-netting cumulative splits sum to
%       the actual dv at every q<=H, DERIVED floor (accounting, exact by construction to fp noise).
%   C8  dbase pre-flight (au_pac.mod reads archive/estimation_data.mat via the model's own baseline,
%       not a dseries file here -- the PRODUCTION-side C8 substitute is the compiled endo/exo/param
%       triple PRINTED, matching C9's AUSPAC-side scope discipline).
%   C10 solver triple re-asserted post-compile, PRINTED.
%
% NO MODEL FILE IS EDITED. archive/ touched only by compiling (its own gitignored build artefacts).
%
% CWD CONTRACT: a SCRIPT (m4/m5 prod-probe idiom), root self-resolved via mfilename.
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_p38_prod_ugap_probe.m')"

root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
repo = fileparts(root);                                % repo root
dynareDir = fullfile(repo, 'archive');
addpath(fileparts(fileparts(mfilename('fullpath')))); dynareMatlab = auspac_paths('dynare');   % ROW DB1.4 (§1.-754): the DB7.1 purge left the placeholder '<dynare>' here (apply_DB7_1.py); routed through auspac_paths
reportPath = fullfile(repo, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'p38_prod_ugap_report_3_8A.txt');
p38fid = fopen(reportPath, 'w');
p38rep = @(varargin) fprintf(p38fid, varargin{:}) + fprintf(varargin{:});

p38rep('AUSPAC 3.8A MEASUREMENT -- ladder row 3.8, LABOUR-side (no model change), ARM P production\n');
p38rep('STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_3_8_LABOUR_UGAP.md Sec1.2\n');
p38rep('run stamp: %s\n\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));

[~, mfOut] = system(sprintf('cd %s && python3 auspac/aux/model_facts.py --stamp', repo));
p38rep('%s\n', mfOut);

global M_ oo_ options_ %#ok<TLEV>
allctrl = true; failNote = '';
entryDir0 = pwd;
prodOK = false;

try
    cd(dynareDir);
    addpath(dynareMatlab);
    run(fullfile(dynareDir, 'startup.m'));
    dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
    assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'p38_prod_ugap_probe(prod R0)');

    % ---- C10: solver triple re-asserted after compile, PRINTED ----
    options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
    p38rep('C10 solver triple (post-compile): dynatol.f=%.3e dynatol.x=%.3e simul.maxit=%d\n\n', ...
        options_.dynatol.f, options_.dynatol.x, options_.simul.maxit);

    % ---- C8 (production-side substitute): compiled triple PRINTED ----
    p38rep('C8 (production-side): compiled endo=%d exo=%d param=%d\n\n', ...
        M_.endo_nbr, M_.exo_nbr, numel(M_.param_names));

    n = M_.endo_nbr; ne = M_.exo_nbr; ss = oo_.dr.ys;
    g1 = full(au_pac.dynamic_g1(repmat(ss, 3, 1), zeros(1, ne), M_.params, ss, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1 = g1(:, 1:n); J0 = g1(:, n+1:2*n); Jexo = g1(:, 3*n+1:3*n+ne);
    T_ = -(J0 \ Jm1); R_ = -(J0 \ Jexo);
    rowf = @(v) find(strcmp(M_.endo_names, v), 1);
    colf = @(s) find(strcmp(M_.exo_names, s), 1);
    pn = cellstr(M_.param_names);
    pval = @(nm) M_.params(strcmp(pn, nm));

    phi_lfp = pval('phi_lfp'); rho_lfp = pval('rho_lfp'); alpha_lfp_u = pval('alpha_lfp_u');
    share_n_nm = pval('share_n_nm'); share_n_nmk = pval('share_n_nmk');
    share_n_m = pval('share_n_m'); share_n_ag = pval('share_n_ag');
    n_q_m = pval('n_q_m'); n_q_nmk = pval('n_q_nmk'); n_q_ag = pval('n_q_ag');
    b0_n = pval('b0_n'); b1_n = pval('b1_n'); b2_n = pval('b2_n'); b3_n = pval('b3_n'); b4_n = pval('b4_n');
    b5_n = pval('b5_n'); w_qn_nm = pval('w_qn_nm');
    rho_n_aux = pval('rho_n_aux'); a_n_y = pval('a_n_y'); a_n_i = pval('a_n_i'); a_n_pi = pval('a_n_pi');
    a_n_u = pval('a_n_u'); a_n_pop = pval('a_n_pop'); a_n_rw = pval('a_n_rw');
    rho_pop = pval('rho_pop'); rho_ustar = pval('rho_ustar'); u_star_ss = pval('u_star_ss');
    a3_nem = pval('a3_nem');

    p38rep('--- compiled coefficient VALUES (M_.params, never typed) ---\n');
    p38rep('  phi_lfp=%+.10f rho_lfp=%+.10f alpha_lfp_u=%+.10f\n', phi_lfp, rho_lfp, alpha_lfp_u);
    p38rep('  share_n_nm=%+.10f share_n_nmk=%+.10f share_n_m=%+.10f share_n_ag=%+.10f\n', ...
        share_n_nm, share_n_nmk, share_n_m, share_n_ag);
    p38rep('  n_q_m=%+.10f n_q_nmk=%+.10f n_q_ag=%+.10f\n', n_q_m, n_q_nmk, n_q_ag);
    p38rep('  b0_n=%+.10f b1_n=%+.10f b2_n=%+.10f b3_n=%+.10f b4_n=%+.10f b5_n=%+.10f w_qn_nm=%+.10f\n', ...
        b0_n, b1_n, b2_n, b3_n, b4_n, b5_n, w_qn_nm);
    p38rep('  rho_n_aux=%+.10f a_n_y=%+.10f a_n_i=%+.10f a_n_pi=%+.10f a_n_u=%+.10f a_n_pop=%+.10f a_n_rw=%+.10f\n', ...
        rho_n_aux, a_n_y, a_n_i, a_n_pi, a_n_u, a_n_pop, a_n_rw);
    p38rep('  rho_pop=%+.10f rho_ustar=%+.10f u_star_ss=%+.10f\n\n', rho_pop, rho_ustar, u_star_ss);

    % ---- P3's own trend-netting constant, DERIVED from compiled shares/elasticities ----
    trendNetConst = share_n_m*n_q_m + share_n_nmk*n_q_nmk + share_n_ag*n_q_ag;
    p38rep('P3 DERIVED trend-netting constant: share_n_m*n_q_m + share_n_nmk*n_q_nmk + share_n_ag*n_q_ag = %.6f (predicted 0.090 +/- 0.015)\n\n', trendNetConst);

    uGapBlock = regexp(fileread('au_pac.mod'), "name='u_gap'\][^\n]*\n[^\n]*;", 'match', 'once');
    nLevelBlock = regexp(fileread('au_pac.mod'), "name='ln_n_level'\][^\n]*\n[^\n]*;", 'match', 'once');
    lfpBlock = regexp(fileread('au_pac.mod'), "name='lfp_gap'\][^\n]*\n[^\n]*;", 'match', 'once');
    nHatBlock = regexp(fileread('au_pac.mod'), "name='n_hat'\][^\n]*\n[^\n]*;", 'match', 'once');
    p38rep('--- production u_gap law (au_pac.mod:2684), VERBATIM ---\n%s\n\n', uGapBlock);
    p38rep('--- production ln_n_level law (au_pac.mod:2196), VERBATIM ---\n%s\n\n', nLevelBlock);
    p38rep('--- production lfp_gap law, VERBATIM ---\n%s\n\n', lfpBlock);
    p38rep('--- production n_hat law (au_pac.mod:2199), VERBATIM ---\n%s\n\n', nHatBlock);

    H = 400;
    need = {'u_gap', 'ln_n_level', 'lfp_gap', 'ln_N_m', 'ln_N_nmk', 'ln_N_ag', 'ln_n_level_nm', ...
            'n_hat', 'dln_Q_m', 'dln_Q_nmk', 'dln_Q_ag', 'dln_pop_bar', 'dln_emprate', ...
            'dln_lfp_star', 'dln_h_star', 'dln_lambdaN', 'dln_ib_m', 'dln_k_m', 'nmk_trend', ...
            'yhat_nm_dem', 'i_gap', 'pi_au_gap', 'ln_rw_level', 'pac_expectation_pac_n_nm', ...
            'u_star_gap', 'ln_Leff_cyc'};

    IX = readtable(fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'shock_index.csv'), 'TextType', 'string');
    baseVarMap = containers.Map({'eps_ustar', 'eps_pop_bar'}, {'u_star_gap', 'ln_Leff_cyc'});
    baseIdxMap = containers.Map({'eps_ustar', 'eps_pop_bar'}, {1, 399});

    qs = [1 2 3 4 5 6 7 8 9 10 11 12 16 20 30 40 100 200];
    shockList = {'eps_ustar', 'eps_pop_bar'};
    TOK = struct();

    for shk = 1:numel(shockList)
        shName = shockList{shk};
        ix = colf(shName);
        if isempty(ix)
            error('p38_prod_ugap_probe: %s not found in M_.exo_names', shName);
        end

        P = struct();
        for k = 1:numel(need)
            nm = need{k};
            r = rowf(nm);
            if isempty(r)
                error('p38_prod_ugap_probe: endogenous %s not found in M_.endo_names', nm);
            end
            y = zeros(H, 1);
            x = R_(:, ix); y(1) = x(r);
            for h = 2:H, x = T_ * x; y(h) = x(r); end
            P.(nm) = y;
        end

        baseVar = baseVarMap(shName); baseIdx = baseIdxMap(shName);
        rawBase = P.(baseVar)(baseIdx);
        ixr = IX(strcmp(IX.shock, shName), :);
        target = ixr.target_size;
        if abs(rawBase) < 1e-12
            allctrl = false;
            failNote = [failNote, sprintf('%s: shock-size base %s(%d) ~ 0; ', shName, baseVar, baseIdx)];
            sc = 0;
        else
            sc = target / rawBase;
        end
        p38rep('=== %s: shock-size normalisation (A3, target read from shock_index.csv) -- C1 ===\n', shName);
        p38rep('  raw unit-shock %s(Q%d) = %+.6e ; target = %+.6f ; scale sc = %+.6f -- PASS=%d\n\n', ...
            baseVar, baseIdx, rawBase, target, sc, abs(rawBase) >= 1e-12);
        fn = fieldnames(P);
        for k = 1:numel(fn), P.(fn{k}) = sc * P.(fn{k}); end

        lag = @(v, h) 0*(h==1) + v(max(h-1,1))*(h>1);

        % ---- P-L1: u_gap = -ln_n_level + phi_lfp*lfp_gap (identity, C2) ----
        reconUgap = -P.ln_n_level + phi_lfp * P.lfp_gap;
        residUgap = max(abs(reconUgap - P.u_gap));
        K_ugap = 1 + phi_lfp + 1;
        floorUgap = max(2*K_ugap*options_.dynatol.f, 1e-12);
        okUgap = residUgap <= floorUgap;
        if ~okUgap, allctrl = false; failNote = [failNote, sprintf('%s: P-L1 identity FAIL max|resid|=%.3e>%.3e; ', shName, residUgap, floorUgap)]; end
        p38rep('P-L1 (u_gap = -ln_n_level + phi_lfp*lfp_gap): K=%.6f -> floor=%.3e ; max|resid|=%.3e -- PASS=%d\n', ...
            K_ugap, floorUgap, residUgap, okUgap);

        % ---- lfp_gap identity (C2) ----
        reconLfp = zeros(H,1);
        for h = 1:H, reconLfp(h) = rho_lfp*lag(P.lfp_gap,h) + alpha_lfp_u*lag(P.u_gap,h); end
        residLfp = max(abs(reconLfp - P.lfp_gap));
        K_lfp = rho_lfp + abs(alpha_lfp_u) + 1;
        floorLfp = max(2*K_lfp*options_.dynatol.f, 1e-12);
        okLfp = residLfp <= floorLfp;
        if ~okLfp, allctrl = false; failNote = [failNote, sprintf('%s: lfp_gap identity FAIL max|resid|=%.3e>%.3e; ', shName, residLfp, floorLfp)]; end
        p38rep('lfp_gap identity: K=%.6f -> floor=%.3e ; max|resid|=%.3e -- PASS=%d\n\n', K_lfp, floorLfp, residLfp, okLfp);

        % ---- P-L2: ln_n_level's four weighted leaves + own-VA/trend-netting split per leaf ----
        wNm = share_n_nm - share_n_nmk - share_n_ag;
        reconNlevel = wNm*P.ln_n_level_nm + share_n_nmk*P.ln_N_nmk + share_n_m*P.ln_N_m + share_n_ag*P.ln_N_ag;
        residNlevel = max(abs(reconNlevel - P.ln_n_level));
        K_nlevel = wNm + share_n_nmk + share_n_m + share_n_ag + 1;
        floorNlevel = max(2*K_nlevel*options_.dynatol.f, 1e-12);
        okNlevel = residNlevel <= floorNlevel;
        if ~okNlevel, allctrl = false; failNote = [failNote, sprintf('%s: P-L2 four-leaf identity FAIL max|resid|=%.3e>%.3e; ', shName, residNlevel, floorNlevel)]; end
        p38rep('P-L2 (ln_n_level four-leaf composite, weights %.4f/%.4f/%.4f/%.4f): K=%.6f -> floor=%.3e ; max|resid|=%.3e -- PASS=%d\n', ...
            wNm, share_n_nmk, share_n_m, share_n_ag, K_nlevel, floorNlevel, residNlevel, okNlevel);

        % ---- own-VA + trend-netting cumulative split (accounting, C3) for ln_N_m/ln_N_nmk/ln_N_ag ----
        ownM = zeros(H,1); netM = zeros(H,1); ownNmk = zeros(H,1); netNmk = zeros(H,1); ownAg = zeros(H,1); netAg = zeros(H,1);
        for h = 1:H
            ownM(h)   = (h>1)*ownM(max(h-1,1))   + n_q_m*P.dln_Q_m(h) + a3_nem*(P.dln_ib_m(h)-P.dln_k_m(h));
            netM(h)   = (h>1)*netM(max(h-1,1))   - n_q_m*(P.dln_pop_bar(h)+P.dln_emprate(h)+P.dln_lfp_star(h)+P.dln_h_star(h)+P.dln_lambdaN(h));
            ownNmk(h) = (h>1)*ownNmk(max(h-1,1)) + n_q_nmk*(P.dln_Q_nmk(h) - P.nmk_trend(h));
            netNmk(h) = (h>1)*netNmk(max(h-1,1)) - n_q_nmk*(P.dln_pop_bar(h)+P.dln_emprate(h)+P.dln_lfp_star(h)+P.dln_h_star(h)+P.dln_lambdaN(h));
            ownAg(h)  = (h>1)*ownAg(max(h-1,1))  + n_q_ag*P.dln_Q_ag(h);
            netAg(h)  = (h>1)*netAg(max(h-1,1))  - n_q_ag*(P.dln_pop_bar(h)+P.dln_emprate(h)+P.dln_lfp_star(h)+P.dln_h_star(h)+P.dln_lambdaN(h));
        end
        residM = max(abs((ownM+netM) - P.ln_N_m));
        residNmk = max(abs((ownNmk+netNmk) - P.ln_N_nmk));
        residAg = max(abs((ownAg+netAg) - P.ln_N_ag));
        K_leaf = 3; floorLeaf = max(2*K_leaf*options_.dynatol.f, 1e-12);
        okM = residM <= floorLeaf; okNmk = residNmk <= floorLeaf; okAg = residAg <= floorLeaf;
        if ~okM, allctrl = false; failNote = [failNote, sprintf('%s: ln_N_m own-VA/net split FAIL %.3e; ', shName, residM)]; end
        if ~okNmk, allctrl = false; failNote = [failNote, sprintf('%s: ln_N_nmk own-VA/net split FAIL %.3e; ', shName, residNmk)]; end
        if ~okAg, allctrl = false; failNote = [failNote, sprintf('%s: ln_N_ag own-VA/net split FAIL %.3e; ', shName, residAg)]; end
        p38rep('C3 own-VA+trend-netting superposition (floor %.3e): ln_N_m max|resid|=%.3e PASS=%d ; ln_N_nmk max|resid|=%.3e PASS=%d ; ln_N_ag max|resid|=%.3e PASS=%d\n\n', ...
            floorLeaf, residM, okM, residNmk, okNmk, residAg, okAg);

        p38rep('=== %s: P-L2 table (quarter | ln_n_level | ownM | netM | ownNmk | netNmk | ownAg | netAg) ===\n', shName);
        for qi = 1:numel(qs)
            q = qs(qi); if q > H, continue, end
            p38rep('  Q%-3d ln_n_level %+.6e | ownM %+.3e | netM %+.3e | ownNmk %+.3e | netNmk %+.3e | ownAg %+.3e | netAg %+.3e\n', ...
                q, P.ln_n_level(q), ownM(q), netM(q), ownNmk(q), netNmk(q), ownAg(q), netAg(q));
        end
        % P3 is a PREDICTION (STAGE_SPEC Sec2), gated against its OWN band only, NEVER against
        % allctrl. The 25-45%% band is named for eps_ustar's PEAK (@Q4); "the whole of the Q10
        % plateau" is named for eps_pop_bar (share >= 90%% counts as MET, a derived reading of
        % "the whole").
        netTotalShare = 100*(share_n_m*netM + share_n_nmk*netNmk + share_n_ag*netAg) ./ P.ln_n_level;
        if strcmp(shName, 'eps_ustar')
            p3ok = netTotalShare(4) >= 25 && netTotalShare(4) <= 45;
            p38rep('  P3 (trend-netting share of ln_n_level, weighted @Q4 peak): %.1f %% (predicted 25-45%%) -- MET=%d [PREDICTION, does not gate the token]\n\n', ...
                netTotalShare(4), p3ok);
        else
            p3ok = abs(netTotalShare(10)) >= 90;
            p38rep('  P3 (trend-netting share of ln_n_level, weighted @Q10 plateau): %.1f %% (predicted ~= the whole, i.e. >= 90%%) -- MET=%d [PREDICTION, does not gate the token]\n\n', ...
                netTotalShare(10), p3ok);
        end

        % ---- P-L3: ln_n_level_nm split (ECM/lags/pacexp/SR) + n_hat six-leg split ----
        eA = zeros(H,1); e1 = zeros(H,1); e2 = zeros(H,1); e3 = zeros(H,1); eSR = zeros(H,1); ePE = P.pac_expectation_pac_n_nm;
        dnm = [P.ln_n_level_nm(1); diff(P.ln_n_level_nm)];   % dnm(h) = ln_n_level_nm(h)-ln_n_level_nm(h-1), dnm(1) vs baseline 0 (diff(ln_n_level_nm), the host's own LHS)
        for h = 1:H
            eA(h) = b0_n*(lag(P.n_hat,h) - lag(P.ln_n_level_nm,h));
            e1(h) = b1_n * lagk(dnm, h, 1);
            e2(h) = b2_n * lagk(dnm, h, 2);
            e3(h) = b3_n * lagk(dnm, h, 3);
            eSR(h) = b5_n * (P.yhat_nm_dem(h) / w_qn_nm);
        end
        reconDnm = eA + e1 + e2 + e3 + ePE + eSR;
        residDnm = max(abs(reconDnm - dnm));
        K_dnm = b0_n + abs(b1_n) + abs(b2_n) + abs(b3_n) + 1 + 1;
        floorDnm = max(2*K_dnm*options_.dynatol.f, 1e-12);
        okDnm = residDnm <= floorDnm;
        if ~okDnm, allctrl = false; failNote = [failNote, sprintf('%s: P-L3 diff(ln_n_level_nm) identity FAIL %.3e; ', shName, residDnm)]; end
        p38rep('P-L3a (diff(ln_n_level_nm) = ECM+L1+L2+L3+pacexp+SR): K=%.6f -> floor=%.3e ; max|resid|=%.3e -- PASS=%d\n', ...
            K_dnm, floorDnm, residDnm, okDnm);

        nAY = zeros(H,1); nAI = zeros(H,1); nAPI = zeros(H,1); nAU = zeros(H,1); nAPOP = zeros(H,1); nARW = zeros(H,1); nAR = zeros(H,1);
        for h = 1:H
            nAR(h)   = rho_n_aux * lag(P.n_hat,h);
            nAY(h)   = a_n_y * (lag(P.yhat_nm_dem,h) / w_qn_nm);
            nAI(h)   = a_n_i * lag(P.i_gap,h);
            nAPI(h)  = a_n_pi * lag(P.pi_au_gap,h);
            nAU(h)   = a_n_u * lag(P.u_gap,h);
            nAPOP(h) = a_n_pop * lag(P.dln_pop_bar,h);
            nARW(h)  = a_n_rw * (lag(P.ln_rw_level,h) / 100);
        end
        reconNhat = nAR + nAY + nAI + nAPI + nAU + nAPOP + nARW;
        residNhat = max(abs(reconNhat - P.n_hat));
        K_nhat = rho_n_aux + abs(a_n_y) + abs(a_n_pop) + abs(a_n_rw) + 1;
        floorNhat = max(2*K_nhat*options_.dynatol.f, 1e-12);
        okNhat = residNhat <= floorNhat;
        if ~okNhat, allctrl = false; failNote = [failNote, sprintf('%s: n_hat six-leg identity FAIL %.3e; ', shName, residNhat)]; end
        p38rep('P-L3b (n_hat six-leg split): K=%.6f -> floor=%.3e ; max|resid|=%.3e -- PASS=%d\n\n', K_nhat, floorNhat, residNhat, okNhat);

        p38rep('=== %s: P-L3 n_hat table (quarter | n_hat | AR | a_n_y | a_n_pop | a_n_rw | [a_n_i/pi/u ~0]) ===\n', shName);
        for qi = 1:numel(qs)
            q = qs(qi); if q > H, continue, end
            p38rep('  Q%-3d n_hat %+.6e | AR %+.3e | AY %+.3e | APOP %+.3e | ARW %+.3e | (AI %+.1e AI_pi %+.1e AU %+.1e)\n', ...
                q, P.n_hat(q), nAR(q), nAY(q), nAPOP(q), nARW(q), nAI(q), nAPI(q), nAU(q));
        end
        % P4 is a PREDICTION (STAGE_SPEC Sec2), gated against its OWN band only, NEVER against
        % allctrl -- P4 names eps_pop_bar specifically ("production's eps_pop_bar negative lobe
        % is the a_n_pop route"); a_n_pop is a category error on eps_ustar (dln_pop_bar is
        % untouched by that shock) so it is printed there for completeness but not scored MET/NOT.
        popShare = zeros(1,3);
        for qi2 = 1:3
            qq = [2 3 4]; qq = qq(qi2);
            popShare(qi2) = 100*abs(nAPOP(qq)) / (abs(nAR(qq))+abs(nAY(qq))+abs(nAPOP(qq))+abs(nARW(qq))+eps);
        end
        if strcmp(shName, 'eps_pop_bar')
            p4ok = all(popShare >= 60);
            p38rep('  P4 (a_n_pop share of |n_hat forcing| @Q2/Q3/Q4): %.1f / %.1f / %.1f %% (predicted >= 60%%) -- MET=%d [PREDICTION, does not gate the token]\n\n', ...
                popShare(1), popShare(2), popShare(3), p4ok);
        else
            p38rep('  P4 (a_n_pop share, N/A on eps_ustar -- dln_pop_bar untouched by this shock): %.1f / %.1f / %.1f %%\n\n', ...
                popShare(1), popShare(2), popShare(3));
        end

        % ---- P-L4: arrival profile ----
        cumPop = cumsum(P.dln_pop_bar); cumEmp = cumsum(P.dln_emprate);
        p38rep('=== %s: P-L4 arrival profile (quarter | dln_pop_bar | cum | u_star_gap | dln_emprate | cum) ===\n', shName);
        for qi = 1:numel(qs)
            q = qs(qi); if q > H, continue, end
            p38rep('  Q%-3d dln_pop_bar %+.6e | cum %+.6e | u_star_gap %+.6e | dln_emprate %+.6e | cum %+.6e\n', ...
                q, P.dln_pop_bar(q), cumPop(q), P.u_star_gap(q), P.dln_emprate(q), cumEmp(q));
        end
        p38rep('\n');

        % ---- C5: reproduction of csv/<shock>.csv unemployment_gap_pp, Q1-Q12 ----
        csvPath = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', [shName '.csv']);
        CT = readtable(csvPath);
        certRows = CT(CT.regime == 0 & CT.quarter >= 1 & CT.quarter <= 12, :);
        measGapPp = 100 * P.u_gap(1:12);
        certGapPp = certRows.unemployment_gap_pp;
        c5err = max(abs(measGapPp - certGapPp));
        c5ok = c5err < 1e-5;
        if ~c5ok, allctrl = false; failNote = [failNote, sprintf('%s: C5 reproduction FAIL max|diff|=%.3e; ', shName, c5err)]; end
        p38rep('C5 reproduction (csv/%s.csv unemployment_gap_pp, Q1-Q12): max|diff| = %.3e (tol 1e-5) -- PASS=%d\n', shName, c5err, c5ok);
        for q = 1:12
            p38rep('  Q%-2d measured %+.6f vs cert %+.6f\n', q, measGapPp(q), certGapPp(q));
        end
        p38rep('\n');

        TOK.(matlab.lang.makeValidName(shName)) = struct('ugap6', P.u_gap(6), 'ugap8', P.u_gap(8), 'trendNetConst', trendNetConst);
    end

    prodOK = true;
catch ME
    prodOK = false;
    allctrl = false;
    p38rep('PROBE ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir0);

if prodOK && allctrl
    U = TOK.eps_ustar; PB = TOK.eps_pop_bar;
    p38rep(['P38a: MEASURED -- eps_ustar u_gap@Q6=%+.6e u_gap@Q8=%+.6e | ' ...
            'eps_pop_bar u_gap@Q6=%+.6e u_gap@Q8=%+.6e | trend-netting const=%.6f | ' ...
            'all identities PASS both shocks\n'], ...
        U.ugap6, U.ugap8, PB.ugap6, PB.ugap8, U.trendNetConst);
else
    p38rep('P38a: FAIL -- %s\n', failNote);
end
fclose(p38fid);


% ================================================================================================
% LOCAL FUNCTIONS (a script's local functions must follow all executable statements)
% ================================================================================================
function v = lagk(series, h, k)
% v = series(h-k), with series(t)=0 for t<1 (pre-shock baseline).
if h - k < 1, v = 0; else, v = series(h-k); end
end
