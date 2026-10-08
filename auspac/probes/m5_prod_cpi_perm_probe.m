% m5_prod_cpi_perm_probe -- LADDER ROW M5, a PARKED-PHASE MEASUREMENT. Tag M5A.
% STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_M5_TWIN_CPI_PERMANENT.md Sec1 PART (a).
%
% WHAT THIS MEASURES. Production's pi_c (au_pac.mod:3063) SIX-TERM decomposition (AR, VA, pi_g,
% pi_m_ne, ECM, GST) on the TWO PERMANENT supply shocks eps_ustar/eps_pop_bar, at H=400, exactly
% as m4_prod_sgap_legs_probe.m does for AU_S_GAP's six legs. VIEW A is accounting (the six terms
% sum to pi_c by construction). VIEW B is the closed-loop per-source propagation via the
% two-state (pi_c, p_C_level) operator (m5_two_state_pc_filter.m) -- "the whole point of VIEW B:
% the absent leg is a STABILISER, not a forcing term, and only VIEW B shows that" (spec Sec1
% PART a). PART (b) (m5_auspac_cpi_perm_probe.m, three arms) reads THIS report's certificate
% cross-check line to confirm it is comparing against the same production run M4 used.
%
% TEMPLATE: auspac/probes/m4_prod_sgap_legs_probe.m (same compile, T=-(J0\Jm1)/R=-(J0\Jexo)
% state space, pval off M_.params, H=400, A3 shock-size normalisation off shock_index.csv's own
% target_size column). PRODUCTION SIDE ONLY -- one compile, REGIME=0, no AUSPAC model touched,
% archive/ read-only (compiling writes only its own gitignored build artefacts).
%
% CHANGES FROM THE TEMPLATE:
%   the six-leg s_gap decomposition -> the six-term pi_c decomposition (au_pac.mod:3063);
%   need-list re-pointed to pi_c's own regressors (pQ_level_nm, pi_g, pi_m_ne, p_C_star_level,
%   p_C_level, pibar_au, tau_GST_gap) plus s_gap/s_bar (kept ONLY for the M4 cross-check line);
%   VIEW B added (m5_two_state_pc_filter.m, NEW, the two-state generalisation of
%   m3_propagate_filter.m's single-state trick -- production's pi_c ALWAYS carries the ECM
%   pull-back live, b_ECM_pc = 0.03, so LEVEL 1 here is never the plain single-state AR form);
%   the M4 cross-check (100*s_gap+s_bar @Q10/Q11) reads its target from shock_index.csv's own
%   companion certificate csv, ONE fprintf per number (M4's own "P5:" fprintf was garbled and
%   is explicitly NOT re-used, spec Sec1 PART a).
%
% CONTROLS this probe computes and PRINTS (spec Sec "CONTROLS", the production-side half):
%   C-M2 (VIEW A accounting): the six terms sum to pi_c at every Q1..H, DERIVED floor
%        K_pic_prod = rho_pc + (1-rho_pc)*((1-omega_pc)*(w_c_nm_core+w_c_nmk_core)+omega_pc)
%                     + alpha_GST + 1 (production's own unit class throughout -- no *100 bridge:
%                     that bridge belongs to the AUSPAC's reconstruction, spec's K_pic ~= 24.4,
%                     which uses AU_PI_C's 100*diff(log(AU_PQ_NM)) fraction->percent bridge and
%                     is computed instead in m5_auspac_cpi_perm_probe.m)
%   C-M3 (VIEW B superposition): summing the per-source two-state pic_j outputs over all seven
%        sources reproduces the actual pi_c deviation path at every Q<=H, DERIVED floor
%        K_cum_prod = rho_pc + 1 (M4's own K_cum idiom, transcribed for this state's own rho)
%   C-M9 (solver triple): re-asserted immediately after compile and PRINTED
%   self-test of m5_two_state_pc_filter (embedded): with bECM=0 the two-state recursion
%        collapses to y_t = rho*y_{t-1} + f_t on a synthetic path, checked to 1e-14 -- the
%        two-state generalisation of the brief's own m3_propagate_filter self-test
%
% NO MODEL FILE IS EDITED. No AUSPAC compile. archive/ touched only by compiling.
%
% CWD CONTRACT: a SCRIPT (m4_prod_sgap_legs_probe.m idiom), root self-resolved via mfilename.
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_m5_prod_cpi_perm_probe.m')"

root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
repo = fileparts(root);                                % repo root
dynareDir = fullfile(repo, 'archive');
addpath(fileparts(fileparts(mfilename('fullpath')))); dynareMatlab = auspac_paths('dynare');   % ROW DB1.4 (§1.-754): the DB7.1 purge left the placeholder '<dynare>' here (apply_DB7_1.py); routed through auspac_paths
reportPath = fullfile(repo, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'm5_prod_cpi_perm_report_M5A.txt');
m5fid = fopen(reportPath, 'w');
m5frep = @(varargin) fprintf(m5fid, varargin{:}) + fprintf(varargin{:});

m5frep('AUSPAC M5A MEASUREMENT -- ladder row M5, PARKED-PHASE (no model change), PART (a) production\n');
m5frep('STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_M5_TWIN_CPI_PERMANENT.md Sec1 PART(a)\n');
m5frep('run stamp: %s\n\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));

% ---- SELF-TEST of m5_two_state_pc_filter (bECM=0 collapse), on a synthetic path, BEFORE
% touching the model at all -- if this fails nothing downstream is interpretable ----
addpath(fullfile(root, 'probes'));
rng(20260906); Hs = 50; fSelf = randn(Hs, 1); rhoSelf = 0.6609;
ySelf = m5_two_state_pc_filter(fSelf, zeros(Hs, 1), rhoSelf, 0);
yRef = zeros(Hs, 1); yRef(1) = fSelf(1);   % run-1 fix: the initial value must precede the loop (it was assigned AFTER it, so t=2 read 0)
for t = 2:Hs, yRef(t) = rhoSelf*yRef(t-1) + fSelf(t); end
selfTestErr = max(abs(ySelf - yRef));
selfTestOK = selfTestErr < 1e-14;
m5frep('SELF-TEST (m5_two_state_pc_filter, bECM=0 collapse to y_t=rho*y_{t-1}+f_t, synthetic H=%d): max|err| = %.3e -- PASS=%d\n\n', ...
    Hs, selfTestErr, selfTestOK);

global M_ oo_ options_ %#ok<TLEV>
allctrl = selfTestOK; failNote = '';
if ~selfTestOK, failNote = 'SELF-TEST of m5_two_state_pc_filter FAILED; '; end
entryDir0 = pwd;
prodOK = false;

try
    cd(dynareDir);
    addpath(dynareMatlab);
    run(fullfile(dynareDir, 'startup.m'));
    dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
    assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'm5_prod_cpi_perm_probe(prod R0)');

    % ---- C-M9: solver triple re-asserted after compile, PRINTED ----
    options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
    m5frep('C-M9 solver triple (post-compile): dynatol.f=%.3e dynatol.x=%.3e simul.maxit=%d\n\n', ...
        options_.dynatol.f, options_.dynatol.x, options_.simul.maxit);

    n = M_.endo_nbr; ne = M_.exo_nbr; ss = oo_.dr.ys;
    g1 = full(au_pac.dynamic_g1(repmat(ss, 3, 1), zeros(1, ne), M_.params, ss, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1 = g1(:, 1:n); J0 = g1(:, n+1:2*n); Jexo = g1(:, 3*n+1:3*n+ne);
    T_ = -(J0 \ Jm1); R_ = -(J0 \ Jexo);
    rowf = @(v) find(strcmp(M_.endo_names, v), 1);
    colf = @(s) find(strcmp(M_.exo_names, s), 1);
    pn = cellstr(M_.param_names);
    pval = @(nm) M_.params(strcmp(pn, nm));

    rho_pc = pval('rho_pc'); b_ECM_pc = pval('b_ECM_pc'); omega_pc = pval('omega_pc');
    w_c_nm_core = pval('w_c_nm_core'); w_c_nmk_core = pval('w_c_nmk_core'); alpha_GST = pval('alpha_GST');
    m5frep('--- compiled coefficient VALUES (M_.params, never typed) ---\n');
    m5frep('  rho_pc = %+.10f | b_ECM_pc = %+.10f | omega_pc = %+.10f | w_c_nm_core = %+.10f | w_c_nmk_core = %+.10f | alpha_GST = %+.10f\n\n', ...
        rho_pc, b_ECM_pc, omega_pc, w_c_nm_core, w_c_nmk_core, alpha_GST);

    piCBlock = regexp(fileread('au_pac.mod'), "name='pi_c'\][^\n]*\n[^\n]*;", 'match', 'once');
    m5frep('--- production pi_c law (au_pac.mod:3063), VERBATIM ---\n%s\n\n', piCBlock);

    H = 400;
    need = {'pi_c', 'pi_au', 'pQ_level_nm', 'pi_g', 'pi_m_ne', 'p_C_star_level', 'p_C_level', ...
            'pibar_au', 'tau_GST_gap', 's_gap', 's_bar', 'u_star_gap', 'ln_Leff_cyc'};

    IX = readtable(fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'shock_index.csv'), 'TextType', 'string');
    baseVarMap = containers.Map({'eps_ustar', 'eps_pop_bar'}, {'u_star_gap', 'ln_Leff_cyc'});
    baseIdxMap = containers.Map({'eps_ustar', 'eps_pop_bar'}, {1, 399});
    certQMap   = containers.Map({'eps_ustar', 'eps_pop_bar'}, {10, 11});

    qs = [1 2 4 6 8 10 11 12 16 20 30 40 100 200];
    shockList = {'eps_ustar', 'eps_pop_bar'};
    TOK = struct();

    for shk = 1:numel(shockList)
        shName = shockList{shk};
        ix = colf(shName);
        if isempty(ix)
            error('m5_prod_cpi_perm_probe: %s not found in M_.exo_names', shName);
        end

        P = struct();
        for k = 1:numel(need)
            nm = need{k};
            r = rowf(nm);
            if isempty(r)
                error('m5_prod_cpi_perm_probe: endogenous %s not found in M_.endo_names', nm);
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
        m5frep('=== %s: shock-size normalisation (A3, target read from shock_index.csv) ===\n', shName);
        m5frep('  raw unit-shock %s(Q%d) = %+.6e ; target = %+.6f ; scale sc = %+.6f\n\n', baseVar, baseIdx, rawBase, target, sc);
        fn = fieldnames(P);
        for k = 1:numel(fn), P.(fn{k}) = sc * P.(fn{k}); end

        % ---- VIEW A: the six terms of pi_c, and their sum (C-M2, production accounting) ----
        AR_ = zeros(H, 1); VA_ = zeros(H, 1); PIG_ = zeros(H, 1); PIMNE_ = zeros(H, 1);
        ECM_ = zeros(H, 1); GST_ = zeros(H, 1);
        for h = 1:H
            picLag = 0; pqLag = 0; pclLag = 0; pcstarLag = 0;
            if h > 1
                picLag = P.pi_c(h-1); pqLag = P.pQ_level_nm(h-1);
                pclLag = P.p_C_level(h-1); pcstarLag = P.p_C_star_level(h-1);
            end
            AR_(h)    = rho_pc * picLag;
            VA_(h)    = (1 - rho_pc) * (1 - omega_pc) * w_c_nm_core * (P.pQ_level_nm(h) - pqLag);
            PIG_(h)   = (1 - rho_pc) * (1 - omega_pc) * w_c_nmk_core * P.pi_g(h);
            PIMNE_(h) = (1 - rho_pc) * omega_pc * P.pi_m_ne(h);
            ECM_(h)   = b_ECM_pc * (pcstarLag - pclLag);
            GST_(h)   = alpha_GST * P.tau_GST_gap(h);
        end
        reconVA = AR_ + VA_ + PIG_ + PIMNE_ + ECM_ + GST_;
        residVA = reconVA - P.pi_c;
        maxResidVA = max(abs(residVA));
        K_pic_prod = rho_pc + (1 - rho_pc)*((1 - omega_pc)*(w_c_nm_core + w_c_nmk_core) + omega_pc) + alpha_GST + 1;
        nfloorVA = max(2*K_pic_prod*options_.dynatol.f, 1e-12);
        cM2ok = maxResidVA <= nfloorVA;
        if ~cM2ok
            allctrl = false;
            failNote = [failNote, sprintf('%s: C-M2 VIEW-A accounting FAIL max|resid|=%.3e > floor %.3e; ', shName, maxResidVA, nfloorVA)];
        end
        m5frep('C-M2 (VIEW A, six terms sum to pi_c, Q1..Q%d): K_pic_prod=%.6f -> floor=%.3e ; max|resid|=%.3e -- PASS=%d\n\n', ...
            H, K_pic_prod, nfloorVA, maxResidVA, cM2ok);

        m5frep('=== %s: VIEW A table (quarter | pi_c | pi_au | AR | VA | pi_g | pi_m_ne | ECM | GST) ===\n', shName);
        for qi = 1:numel(qs)
            q = qs(qi); if q > H, continue, end
            m5frep('  Q%-3d pi_c %+.6e | pi_au %+.6e | AR %+.3e | VA %+.3e | pi_g %+.3e | pi_m_ne %+.3e | ECM %+.3e | GST %+.3e\n', ...
                q, P.pi_c(q), P.pi_au(q), AR_(q), VA_(q), PIG_(q), PIMNE_(q), ECM_(q), GST_(q));
        end
        m5frep('\n');

        % ---- P1: the ECM leg small and STABILISING (opposite sign to pi_c) at Q6/Q8 ----
        qc = certQMap(shName);
        for qP1 = [6, 8]
            ecmShare = 100 * abs(ECM_(qP1)) / abs(P.pi_c(qP1));
            oppSign = sign(ECM_(qP1)) ~= sign(P.pi_c(qP1)) || P.pi_c(qP1) == 0;
            p1ok = ecmShare < 15 && oppSign;
            m5frep('P1 @Q%d: ECM=%+.6e (%.2f %% of |pi_c|=%.6e) ; opposite sign to pi_c = %d -- MET=%d\n', ...
                qP1, ECM_(qP1), ecmShare, abs(P.pi_c(qP1)), oppSign, p1ok);
        end
        m5frep('\n');

        % ---- VIEW B: two-state per-source closed-loop propagation (C-M3 superposition) ----
        f_VA = VA_; f_PIG = PIG_; f_PIMNE = PIMNE_; f_GST = GST_;
        f_ECMSTAR = zeros(H, 1);
        for h = 1:H
            pcstarLag = 0; if h > 1, pcstarLag = P.p_C_star_level(h-1); end
            f_ECMSTAR(h) = b_ECM_pc * pcstarLag;
        end
        f_EPSPC = zeros(H, 1);   % eps_pc never hit by these shocks -- disclosed, always 0
        g_PIBAR = -P.pibar_au;   % the ONE source entering p_C_level's own equation, not pi_c's forcing

        [pic_VA, ~]      = m5_two_state_pc_filter(f_VA, zeros(H,1), rho_pc, b_ECM_pc);
        [pic_PIG, ~]     = m5_two_state_pc_filter(f_PIG, zeros(H,1), rho_pc, b_ECM_pc);
        [pic_PIMNE, ~]   = m5_two_state_pc_filter(f_PIMNE, zeros(H,1), rho_pc, b_ECM_pc);
        [pic_GST, ~]     = m5_two_state_pc_filter(f_GST, zeros(H,1), rho_pc, b_ECM_pc);
        [pic_ECMSTAR, ~] = m5_two_state_pc_filter(f_ECMSTAR, zeros(H,1), rho_pc, b_ECM_pc);
        [pic_EPSPC, ~]   = m5_two_state_pc_filter(f_EPSPC, zeros(H,1), rho_pc, b_ECM_pc);
        [pic_PIBAR, ~]   = m5_two_state_pc_filter(zeros(H,1), g_PIBAR, rho_pc, b_ECM_pc);

        picSum = pic_VA + pic_PIG + pic_PIMNE + pic_GST + pic_ECMSTAR + pic_EPSPC + pic_PIBAR;
        residB = picSum - P.pi_c;
        maxResidB = max(abs(residB));
        K_cum_prod = rho_pc + 1;
        nfloorB = max(2*K_cum_prod*options_.dynatol.f, 1e-12);
        cM3ok = maxResidB <= nfloorB;
        if ~cM3ok
            allctrl = false;
            failNote = [failNote, sprintf('%s: C-M3 VIEW-B superposition FAIL max|resid|=%.3e > floor %.3e; ', shName, maxResidB, nfloorB)];
        end
        m5frep('C-M3 (VIEW B, seven-source superposition sums to pi_c, Q1..Q%d) [accounting: pibar_au and p_C_star_level taken as GIVEN endogenous paths]: K_cum_prod=%.6f -> floor=%.3e ; max|resid|=%.3e -- PASS=%d\n\n', ...
            H, K_cum_prod, nfloorB, maxResidB, cM3ok);

        m5frep('=== %s: VIEW B table (quarter | pi_c | VA | pi_g | pi_m_ne | GST | ECM(p_C_star_level) | pibar_au ) [accounting] ===\n', shName);
        for qi = 1:numel(qs)
            q = qs(qi); if q > H, continue, end
            m5frep('  Q%-3d pi_c %+.6e | pic_VA %+.3e | pic_PIG %+.3e | pic_PIMNE %+.3e | pic_GST %+.3e | pic_ECMSTAR %+.3e | pic_PIBAR %+.3e\n', ...
                q, P.pi_c(q), pic_VA(q), pic_PIG(q), pic_PIMNE(q), pic_GST(q), pic_ECMSTAR(q), pic_PIBAR(q));
        end
        m5frep('\n');

        % ---- M4 cross-check: 100*s_gap+s_bar @ the certified quarter, ONE fprintf per number ----
        csvPath = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', [shName '.csv']);
        CT = readtable(csvPath);
        certRow = CT(CT.regime == 0 & CT.quarter == qc, :);
        certCsvVal = certRow.real_exchange_rate_pct;
        measCert = 100*P.s_gap(qc) + P.s_bar(qc);
        m5frep('M4 CROSS-CHECK %s @Q%d: measured 100*s_gap+s_bar = %+.6f\n', shName, qc, measCert);
        m5frep('M4 CROSS-CHECK %s @Q%d: csv/%s.csv real_exchange_rate_pct = %+.6f\n', shName, qc, shName, certCsvVal);
        p8err = abs(measCert - certCsvVal);
        p8ok = p8err < 1e-5;
        m5frep('M4 CROSS-CHECK %s @Q%d: |diff| = %.3e -- PASS=%d\n\n', shName, qc, p8err, p8ok);
        if ~p8ok
            allctrl = false;
            failNote = [failNote, sprintf('%s: M4 cross-check FAIL |diff|=%.3e; ', shName, p8err)];
        end

        TOK.(matlab.lang.makeValidName(shName)) = struct('qc', qc, 'pic6', P.pi_c(6), 'pic8', P.pi_c(8), ...
            'ecm6', ECM_(6), 'ecm8', ECM_(8), 'piau6', P.pi_au(6));
    end

    prodOK = true;
catch ME
    prodOK = false;
    allctrl = false;
    m5frep('PROBE ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir0);

if prodOK && allctrl
    U = TOK.eps_ustar; PB = TOK.eps_pop_bar;
    m5frep(['M5a: MEASURED -- eps_ustar pi_c@Q6=%+.6e pi_c@Q8=%+.6e ECM@Q6=%+.3e ECM@Q8=%+.3e | ' ...
            'eps_pop_bar pi_c@Q6=%+.6e pi_c@Q8=%+.6e ECM@Q6=%+.3e ECM@Q8=%+.3e | ' ...
            'VIEW A/B identities PASS both shocks, self-test PASS\n'], ...
        U.pic6, U.pic8, U.ecm6, U.ecm8, PB.pic6, PB.pic8, PB.ecm6, PB.ecm8);
else
    m5frep('M5a: FAIL -- %s\n', failNote);
end
fclose(m5fid);
