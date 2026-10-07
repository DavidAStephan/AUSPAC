% m3_exports_decomp_probe_b -- LADDER ROW M3 PART (b)/(c)/(d)/(e): AUSPAC. Runs in a SEPARATE
% MATLAB SESSION from PART (a) (m3_exports_decomp_probe.m) -- see that file's header: the
% same-session hypothesis for the earlier Newton failure is FALSIFIED (a fresh, two-session
% run failed identically), so the real cause was the fixed +1.0 trial itself, now replaced
% below by equivalence_battery.m:110-155's own step-down-then-iterate normalisation. The
% two-session STRUCTURE is kept anyway (it is run_shock_battery.m's own shape and costs
% nothing), even though it did not explain the original failure.
%
% LOADS auspac/probes/m3_prod_stage.mat (the production summary values PART (a) saved);
% ASSERTS it exists and its stamp matches PART (a)'s own "PART (a) COMPLETE" report line -- a
% control that can FAIL (stale stage file, or a report overwritten by a later/earlier run).
% APPENDS to m3_exports_decomp_report.txt (fopen 'a') -- PART (a) wrote it fresh.
%
% CWD CONTRACT: a SCRIPT, matching shock_battery.m's OWN contract exactly -- runs with
% CWD = auspac/model/ and M_/oo_/options_ ALREADY COMPILED by the runner
% (run_m3_exports_decomp_probe_b.m), called BY NAME, never via run(). Do NOT call
% archive/startup.m and do NOT compile production here -- that is PART (a)'s job, in the OTHER
% session. This script re-asserts the solver triple (auspac_baseline.m's own canonical values)
% immediately, since dynare() resets options_ on every compile and the runner's compile is the
% most recent one. Local functions (logdev_) follow all executable statements;
% m3_propagate_filter is a FUNCTION FILE (auspac/probes/m3_propagate_filter.m), shared with
% PART (a) -- a local function in one script is not visible to the other, and these two run in
% different sessions entirely.
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('auspac/probes/run_m3_exports_decomp_probe_b.m')"

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), ...
    'm3_exports_decomp_probe_b: CWD must be auspac/model (run via run_m3_exports_decomp_probe_b.m)');
root = fileparts(pwd);                                 % auspac/
repo = fileparts(root);                                % repo root
reportPath = fullfile(root, 'probes', 'm3_exports_decomp_report.txt');
matPath = fullfile(root, 'probes', 'm3_prod_stage.mat');

global M_ options_ %#ok<TLEV>
m3frep_stamp = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
m3fid = fopen(reportPath, 'a');
m3frep = @(varargin) fprintf(m3fid, varargin{:}) + fprintf(varargin{:});
m3frep('\n--- PART (b)/(c)/(d)/(e): AUSPAC (separate MATLAB session; run stamp %s) ---\n\n', m3frep_stamp);

options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;   % re-assert solver triple
m3frep('auspac recompiled OK (by the runner, session shape = run_shock_battery.m''s): endo %d | exo %d | param %d\n\n', ...
    M_.endo_nbr, M_.exo_nbr, numel(M_.param_names));

allctrl = true; failNote = '';
entryDir0 = pwd;
QS = [1 2 3 4 6 8 10 12 15 17 19 20 26 33 40];

% ---- LOAD PART (a)'s stage file; assert existence + stamp match (control that CAN FAIL) ----
if ~isfile(matPath)
    m3frep('M3: FAIL -- PART (b) could not find stage file %s (PART (a) did not complete)\n', matPath);
    fclose(m3fid);
    error('m3_exports_decomp_probe_b: stage file missing -- run PART (a) first');
end
Sstage = load(matPath);
reportTxt0 = fileread(reportPath);
stampTok = regexp(reportTxt0, 'PART \(a\) COMPLETE -- stage file written: [^,]*, ([^\n]*)\n', 'tokens', 'once');
stampMatchOK = ~isempty(stampTok) && strcmp(strtrim(stampTok{1}), Sstage.stampA);
if ~stampMatchOK
    allctrl = false;
    failNote = [failNote, 'PART (a)/(b) stage-stamp mismatch -- stale stage file or report; '];
end
m3frep('C0 (part a/b stamp match): report''s PART (a) stamp vs stage-file stamp -- PASS=%d\n\n', stampMatchOK);
prod_par = Sstage.prod_par; prod_gain_raw = Sstage.prod_gain_raw; prod_gain_perpp = Sstage.prod_gain_perpp;
c1resid = Sstage.c1resid; c1resid_viewB = Sstage.c1resid_viewB; ln_x_level_p_Q19 = Sstage.ln_x_level_p_Q19;
prodQ19dom = Sstage.prodQ19dom; prodQ19domShare = Sstage.prodQ19domShare;
allctrl_a = Sstage.allctrl; failNote_a = Sstage.failNote;
if ~allctrl_a
    allctrl = false; failNote = [failNote, sprintf('PART (a) controls FAILED: %s; ', failNote_a)];
end

addpath(fullfile(root, 'parity'));

% ============================================================================================
% PART (b) -- AUSPAC. C0 dbase pre-flight (m1_prestage_probe.m:161-179 idiom, trap 63);
% auspac_baseline(T=200); shock_defs('equivalence') eps_g arm via shock_run_arm/shock_base_of
% (two-pass norm).
% ============================================================================================
try
    % ---- C0: dbase integrity pre-flight (m1:161-179 idiom, DERIVED sentinel, not typed) ----
    c0dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
    c0dts = c0dbase.dates;
    c0sentinels = {'AU_IB_NM', 'AU_IH', 'AU_PQ_NM', 'AU_S_GAP'};
    c0missing = {}; c0lastIdx = nan(1, numel(c0sentinels));
    for c0k = 1:numel(c0sentinels)
        c0nm = c0sentinels{c0k};
        if ~ismember(c0nm, c0dbase.name)
            c0missing{end+1} = c0nm; %#ok<AGROW>
        else
            c0nz = find(~isnan(c0dbase{c0nm}.data));
            if isempty(c0nz), c0missing{end+1} = [c0nm '(all-NaN)']; %#ok<AGROW>
            else, c0lastIdx(c0k) = c0nz(end); end
        end
    end
    c0maxIdx = max(c0lastIdx(~isnan(c0lastIdx)));
    c0tailGap = c0maxIdx - c0lastIdx;
    c0tailBad = ~isnan(c0lastIdx) & (c0tailGap > 1);
    c0OK = isempty(c0missing) && ~any(c0tailBad);
    m3frep('--- C0 (auspac): dbase integrity pre-flight (tail spread <= 1 quarter) ---\n');
    for c0k = 1:numel(c0sentinels)
        if isnan(c0lastIdx(c0k)), m3frep('  %-10s MISSING\n', c0sentinels{c0k});
        else, m3frep('  %-10s last non-NaN = %s (tail gap %d q)\n', c0sentinels{c0k}, char(c0dts(c0lastIdx(c0k))), c0tailGap(c0k)); end
    end
    if ~c0OK
        allctrl = false;
        failNote = [failNote, sprintf('C0 auspac dbase truncated (missing=%s); ', strjoin(c0missing, ','))];
        error('m3_exports_decomp_probe: M3: FAIL -- C0 dbase truncated');
    end
    m3frep('C0 (auspac) dbase PASS\n\n');

    T = 200;
    [init, innov0, exon, last, bdesc] = auspac_baseline(T); %#ok<ASGLU>
    sim0 = simul_backward_model(init, T, innov0);
    rs = (last+1):(last+T);
    assert(options_.dynatol.f == 1e-9 && options_.dynatol.x == 1e-12 && options_.simul.maxit == 200, ...
        'm3: canonical solver triple not asserted after auspac compile/baseline');

    S = shock_defs('equivalence');
    shidx = find(strcmp({S.cert}, 'eps_g'), 1);
    sh = S(shidx);
    IX = readtable(fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'shock_index.csv'), 'TextType', 'string');
    getix = @(nm) IX(strcmp(IX.shock, nm), :);
    ixr = getix('eps_g');
    target = ixr.target_size;

    % ---- NORMALISATION OF RECORD: equivalence_battery.m:110-155's own procedure, transcribed
    % as literally as this script's context allows (NOT shock_battery.m's fixed trial=1.0 --
    % that is what threw the complex-valued Newton start; the eps_g leg of record is produced
    % by equivalence_battery.m, which never uses a fixed 1.0 probe). Same step-down ladder, same
    % per-unit base, same iterated passes, same wall.
    p1 = 1.0; s1p = [];
    while true
        try
            [s1try, ~] = shock_run_arm(sh, p1, innov0, exon, init, T, last);
            if all(isfinite(s1try.AU_YER(rs).data)), s1p = s1try; break; end
        catch
        end
        p1 = p1 / 100;
        if p1 < 1e-8
            m3frep('  PASS-1 PROBE FAILED at every scale down to 1e-8 -- reported, not worked around\n');
            break
        end
    end
    if isempty(s1p)
        allctrl = false; failNote = [failNote, 'C3 pass-1 probe FAILED at every scale down to 1e-8; '];
        error('m3_exports_decomp_probe_b: no finite pass-1 run for eps_g');
    end
    s1 = s1p;
    if p1 ~= 1.0
        m3frep('  pass-1 probe scale STEPPED DOWN to %.0e (the host is nonlinear at 1.0; P66)\n', p1);
    end
    b1v = shock_base_of(sh.base_kind, s1, sim0, rs, last) / p1;   % base is per UNIT probe
    if abs(b1v) < 1e-12
        allctrl = false; failNote = [failNote, sprintf('C3 normalisation base %.3e below the 1e-12 floor; ', b1v)];
        error('m3_exports_decomp_probe_b: normalisation base below floor for eps_g');
    end
    scale = target / b1v; npass = 1; b2v = b1v;
    while true
        [s1, dbg] = shock_run_arm(sh, scale, innov0, exon, init, T, last);
        b2v = shock_base_of(sh.base_kind, s1, sim0, rs, last); npass = npass + 1;
        normerr = abs(b2v - target) / abs(target);
        m3frep('  normalisation pass %d: scale %+.6g -> achieved %+.6g (err %.3f %%)\n', npass, scale, b2v, 100*normerr);
        if normerr < 0.01 || npass >= 4, break, end
        scale = scale * target / b2v;
    end
    c3norm_ok = normerr < 0.01;
    m3frep('  normalisation: base(pass1) %+.6g ; final err %.3f %% (rule P40 K3 wall 1 %%: %s) ; %s\n\n', ...
        b1v, 100*normerr, string(c3norm_ok), dbg);
    if ~c3norm_ok
        allctrl = false; failNote = [failNote, 'C3 auspac normalisation error >= 1%; '];
    end

    % ---- informational: this scale vs L34C's equivalence_report.txt logged pass-2 scale,
    % read at run time via regex on the EPS_G block, never typed ----
    eqRepPath = fullfile(root, 'parity', 'equivalence_report.txt');
    if isfile(eqRepPath)
        eqTxt0 = fileread(eqRepPath);
        eqBlk = regexp(eqTxt0, 'EPS_G.*?(?=\n\n===|$)', 'match', 'once');
        eqScaleTok = regexp(eqBlk, 'normalisation pass \d+: scale ([+-]?[0-9.eE+-]+)', 'tokens', 'once');
        if ~isempty(eqScaleTok)
            eqScale = str2double(eqScaleTok{1});
            m3frep('  vs L34C equivalence_report.txt logged pass-2 scale %+.6g : this run''s final scale %+.6g (ratio %.4f) -- informational, not a wall (C3''s wall is the 1e-6 leg reproduction)\n\n', ...
                eqScale, scale, scale/eqScale);
        else
            m3frep('  vs L34C equivalence_report.txt: EPS_G normalisation-pass line not found by regex -- informational read skipped\n\n');
        end
    else
        m3frep('  vs L34C equivalence_report.txt: file not found -- informational read skipped\n\n');
    end

    HT = 200;    % auspac decomposition horizon (C4: Q1..Q200)
    dv  = @(nm) s1{nm}(rs).data(1:HT) - sim0{nm}(rs).data(1:HT);
    lagv = @(v) [0; v(1:end-1)];

    % ---- compiled AUSPAC coefficients, via pval ----
    au_ecm_pac_x = pval('au_ecm_pac_x'); au_x_pac_L1 = pval('au_x_pac_L1'); au_x_us = pval('au_x_us');
    au_x_fx = pval('au_x_fx'); au_x_qm_sr = pval('au_x_qm_sr'); au_x_ag_val_t = pval('au_x_ag_val');
    au_x_xdd = pval('au_x_xdd'); au_xdd_c = pval('au_xdd_c'); au_xdd_ib = pval('au_xdd_ib');
    au_xdd_ih = pval('au_xdd_ih'); au_xdd_g = pval('au_xdd_g'); au_xdd_x = pval('au_xdd_x');
    gamma_x_w = pval('gamma_x_w'); au_w_x_res = pval('au_w_x_res'); au_x_wdr_eff = pval('au_x_wdr_eff');

    % ---- T1..T8 (VIEW A): growth-rate deviations via the logdev_ helper (defined at file end) ----
    [lev_X, gr_X]  = logdev_(s1, sim0, 'AU_X',  last, rs, HT);
    [~,     gr_IB] = logdev_(s1, sim0, 'AU_IB', last, rs, HT);
    [~,     gr_IH] = logdev_(s1, sim0, 'AU_IH', last, rs, HT);
    [~,     gr_G]  = logdev_(s1, sim0, 'AU_G',  last, rs, HT);
    levX_now = lev_X + gr_X;   % current-date log(AU_X) deviation at rs(t) (== lev_X shifted by one growth step)

    dv_XO   = dv('AU_X_O');   dv_WDR   = dv('AU_WDR_L');  dv_QNMCYC = dv('AU_QNM_CYC');
    dv_QMTR = dv('AU_QM_TREND'); dv_SGAP = dv('AU_S_GAP'); dv_YHUS = dv('AU_YHAT_US');
    dv_QMGAP = dv('AU_QM_GAP'); dv_XAGUSE = dv('AU_X_AG_USE'); dv_DLNC = dv('AU_DLN_C');
    dv_SBAR = dv('AU_S_BAR'); dv_PCOMBAR = dv('AU_PCOM_BAR'); dv_PCMF = dv('AU_PCM_F_L');
    dv_XGAP = dv('AU_X_GAP');

    T1a = -au_ecm_pac_x * lev_X;                                              % FILTER: pull-back
    T1b_wdr = au_ecm_pac_x * au_x_wdr_eff * lagv(dv_WDR);
    T1b_qnm = au_ecm_pac_x * au_w_x_res  * lagv(dv_QNMCYC);
    T1b_qmt = au_ecm_pac_x * au_w_x_res  * lagv(dv_QMTR);
    T1b_fx  = au_ecm_pac_x * gamma_x_w   * lagv(dv_SGAP);
    T1b = T1b_wdr + T1b_qnm + T1b_qmt + T1b_fx;
    T1 = T1a + T1b;
    resid_t1 = max(abs(au_ecm_pac_x * lagv(dv_XGAP) - T1));   % direct self-check vs the model's own AU_X_GAP

    T2 = au_x_pac_L1 * lagv(gr_X);                                            % FILTER: momentum
    T3 = au_x_us * dv_YHUS / 100;                                             % SOURCE, ~0
    T4 = au_x_fx * dv_SGAP / 100;                                             % SOURCE
    T5 = au_x_qm_sr * (dv_QMGAP - lagv(dv_QMGAP));                            % SOURCE, ~0
    T6 = au_x_ag_val_t * dv_XAGUSE;                                           % SOURCE, ~0

    T7c  = -au_x_xdd * au_xdd_c  * dv_DLNC;
    T7ib = -au_x_xdd * au_xdd_ib * gr_IB;
    T7ih = -au_x_xdd * au_xdd_ih * gr_IH;
    T7g  = -au_x_xdd * au_xdd_g  * gr_G;
    T7x  = -au_x_xdd * au_xdd_x  * gr_X;
    T7 = T7c + T7ib + T7ih + T7g + T7x;
    dv_XDD = dv('AU_XDD');
    resid_xdd_t = max(abs(dv_XDD - (au_xdd_c*dv_DLNC + au_xdd_ib*gr_IB + au_xdd_ih*gr_IH + au_xdd_g*gr_G + au_xdd_x*gr_X)));

    T8 = zeros(HT, 1);                                                        % res_AU_X, not shocked

    recon_t = T1 + T2 + T3 + T4 + T5 + T6 + T7 + T8;
    c4resid = max(abs(recon_t - gr_X));

    % ---- K, derived, phase_attribution.m:261-272 idiom (finest split used) ----
    K_T = abs(au_ecm_pac_x) + abs(au_ecm_pac_x*au_x_wdr_eff) + abs(au_ecm_pac_x*au_w_x_res)*2 + abs(au_ecm_pac_x*gamma_x_w) + ...
          abs(au_x_pac_L1) + abs(au_x_us/100) + abs(au_x_fx/100) + abs(au_x_qm_sr) + abs(au_x_ag_val_t) + ...
          abs(au_x_xdd*au_xdd_c) + abs(au_x_xdd*au_xdd_ib) + abs(au_x_xdd*au_xdd_ih) + abs(au_x_xdd*au_xdd_g) + abs(au_x_xdd*au_xdd_x) + 1;
    nfloorT = max(2*K_T*options_.dynatol.f, 1e-12);
    c4ok_flow = c4resid <= nfloorT;
    m3frep('C4 (auspac identity, DERIVED FLOOR): K=%.6f (Sigma|coeff| at the finest split used) ; nfloor=max(2*K*dynatol.f,1e-12)=%.3e\n', K_T, nfloorT);
    m3frep('  ⚠ the ledger''s ''1e-12'' is the PRODUCTION-side (linear, exact) tolerance; AUSPAC''s solver floor is this DERIVED nfloor, not 1e-12 (register §1.-81 class).\n');
    m3frep('  flow max|resid| Q1..Q%d = %.3e -- PASS=%d ; xdd sub-identity max|resid|=%.3e\n', HT, c4resid, c4ok_flow, resid_xdd_t);

    % ---- C8 (AUSPAC own-dln_x loading, DERIVED): AUSPAC's T7x has no separate exogenous
    % residue (unlike production's P7x -- see the header derivation), so it is PURELY the
    % homogeneous self-term and is excluded from the source list entirely (FIX to the earlier
    % draft, which wrongly kept it as a "filter column"; it is now folded into the recursion's
    % own denominator, matching production's treatment of P7x_own). ----
    k_own_auspac = -au_x_xdd * au_xdd_x;
    denomT = 1 - k_own_auspac;     % = 1 + au_x_xdd*au_xdd_x
    m3frep('C8 (own-dln_x loading, auspac, DERIVED): k_own = -au_x_xdd*au_xdd_x = %+.6f ; denom = 1-k_own = %+.6f (no separate exogenous residue on AUSPAC side, so T7x is FILTER only, not a source column)\n\n', ...
        k_own_auspac, denomT);

    % ---- VIEW (B), AUSPAC: per-source CLOSED-LOOP PROPAGATION (NOT a cumsum). T1a (pull-back),
    % T2 (momentum) and T7x (own-dln_x loading) are the FILTER -- folded into the recursion's
    % own (1-k_own)=denomT denominator via propagate_filter (defined at file end), never a
    % column -- exactly the spec's Sec0 "Two views" prohibition. ----
    srcListT = {T1b_wdr, T1b_qnm, T1b_qmt, T1b_fx, T3, T4, T5, T6, T7c, T7ib, T7ih, T7g};
    srcNamesB_t = {'wdr','qnm','qmt','fx','T3','T4','T5','T6','xdd_c','xdd_ib','xdd_ih','xdd_g'};
    yCols_t = zeros(HT, numel(srcListT));
    for jcol = 1:numel(srcListT)
        yCols_t(:, jcol) = m3_propagate_filter(srcListT{jcol}, au_ecm_pac_x, au_x_pac_L1, denomT);
    end
    levelViewB_t = sum(yCols_t, 2);
    c4resid_viewB = max(abs(levelViewB_t - levX_now));
    nfloorT_B = HT * nfloorT;
    c4ok_viewB = c4resid_viewB <= nfloorT_B;
    c4ok = c4ok_flow && (resid_t1 <= nfloorT) && (resid_xdd_t <= nfloorT) && c4ok_viewB;
    if ~c4ok
        allctrl = false;
        failNote = [failNote, sprintf('C4 auspac identity FAIL: flow=%.3e viewB=%.3e T1=%.3e xdd=%.3e (nfloor=%.3e, nfloorB=%.3e); ', ...
            c4resid, c4resid_viewB, resid_t1, resid_xdd_t, nfloorT, nfloorT_B)];
    end
    m3frep('  viewB(closed-loop propagation, not cumsum) max|resid|=%.3e vs propagated floor %.3e = HT*nfloor -- PASS=%d ; T1 sub-identity max|resid|=%.3e -- OVERALL C4 PASS=%d\n\n', ...
        c4resid_viewB, nfloorT_B, c4ok_viewB, resid_t1, c4ok);

    % ---- C6 (AUSPAC zero-assertions) ----
    z6.AU_S_BAR = max(abs(dv_SBAR)); z6.AU_PCOM_BAR = max(abs(dv_PCOMBAR)); z6.AU_WDR_L = max(abs(dv_WDR));
    z6.AU_YHAT_US = max(abs(dv_YHUS)); z6.AU_QM_GAP = max(abs(dv_QMGAP)); z6.AU_X_AG_USE = max(abs(dv_XAGUSE));
    z6.AU_PCM_F_L = max(abs(dv_PCMF));
    dv_resX = dv('res_AU_X'); dv_resXO = dv('res_AU_X_O');
    z6resX = max(abs(dv_resX)); z6resXO = max(abs(dv_resXO));
    c6t_ok = all(structfun(@(v) v < nfloorT, z6)) && z6resX < nfloorT && z6resXO < nfloorT;   % auspac-side DERIVED floor, not the typed 1e-8
    if ~c6t_ok
        allctrl = false; failNote = [failNote, 'C6 auspac zero-assert exceeded floor; '];
    end
    m3frep('C6 (auspac zero-assertions): AU_S_BAR=%.3e AU_PCOM_BAR=%.3e AU_WDR_L=%.3e AU_YHAT_US=%.3e AU_QM_GAP=%.3e AU_X_AG_USE=%.3e AU_PCM_F_L=%.3e res_AU_X=%.3e res_AU_X_O=%.3e -- PASS=%d\n\n', ...
        z6.AU_S_BAR, z6.AU_PCOM_BAR, z6.AU_WDR_L, z6.AU_YHAT_US, z6.AU_QM_GAP, z6.AU_X_AG_USE, z6.AU_PCM_F_L, z6resX, z6resXO, c6t_ok);

    % ---- C5 SELF-TEST (AUSPAC): drop au_xdd_g component ----
    reconNoG = recon_t - T7g;
    c5t_q3  = abs((reconNoG(3)  - gr_X(3))  - (-T7g(3)))  < max(nfloorT, 1e-12);
    c5t_q19 = abs((reconNoG(19) - gr_X(19)) - (-T7g(19))) < max(nfloorT, 1e-12);
    c5t_ok = c5t_q3 && c5t_q19;
    if ~c5t_ok
        allctrl = false; failNote = [failNote, 'C5 auspac self-test FAILED; '];
    end
    m3frep('C5 SELF-TEST (auspac, drop au_xdd_g @Q3/Q19): breaks by exactly that component -- PASS=%d\n\n', c5t_ok);

    % ---- C7: cross-model coefficient identity ----
    c7.gamma = abs(100*gamma_x_w - prod_par.gamma_x) < 1e-9*max(1,abs(prod_par.gamma_x));
    c7.b0 = abs(au_ecm_pac_x - prod_par.b0_x) < 1e-9*max(1,abs(prod_par.b0_x));
    c7.b1 = abs(au_x_pac_L1 - prod_par.b1_x) < 1e-9*max(1,abs(prod_par.b1_x));
    c7.b3 = abs(au_x_fx - prod_par.b3_x) < 1e-9*max(1,abs(prod_par.b3_x));
    c7.xdd = abs(au_x_xdd - prod_par.chi_xdd/(prod_par.mn_xres_c*prod_par.w_x)) < 1e-9*abs(au_x_xdd);
    c7.g   = abs(au_xdd_g - prod_par.w_gc*prod_par.mn_iad_g) < 1e-9*max(1e-9,abs(au_xdd_g));
    c7.c   = abs(au_xdd_c - prod_par.w_c*prod_par.mn_iad_cnr) < 1e-9*max(1e-9,abs(au_xdd_c));
    c7.ib  = abs(au_xdd_ib - prod_par.w_ib*prod_par.mn_iad_ib) < 1e-9*max(1e-9,abs(au_xdd_ib));
    c7.ih  = abs(au_xdd_ih - prod_par.w_ih*prod_par.mn_iad_ih) < 1e-9*max(1e-9,abs(au_xdd_ih));
    c7.x   = abs(au_xdd_x - prod_par.chi_xddx*prod_par.mn_iad_xoth*prod_par.w_x) < 1e-9*max(1e-9,abs(au_xdd_x));
    c7ok = c7.gamma && c7.b0 && c7.b1 && c7.b3 && c7.xdd && c7.g && c7.c && c7.ib && c7.ih && c7.x;
    if ~c7ok
        allctrl = false; failNote = [failNote, 'C7 cross-model coefficient identity FAILED; '];
    end
    m3frep('C7 (cross-model coefficient identity, each to 1e-9 relative): gamma=%d b0=%d b1=%d b3=%d xdd=%d xdd_g=%d xdd_c=%d xdd_ib=%d xdd_ih=%d xdd_x=%d -- PASS=%d\n\n', ...
        c7.gamma, c7.b0, c7.b1, c7.b3, c7.xdd, c7.g, c7.c, c7.ib, c7.ih, c7.x, c7ok);

    % ---- printed tables, AUSPAC ----
    m3frep('--- AUSPAC VIEW (A), diff(log(AU_X)) (deviation) -- T1a(filter) T1b(src,4-way) T2(filter) T3 T4 T5 T6 T7(5-way) ---\n');
    for qi = 1:numel(QS)
        q = QS(qi); if q > HT, continue; end
        m3frep('  Q%-2d  diff(logX) %+.6e | T1a(filt) %+.3e | T1b[wdr %+.3e qnm %+.3e qmt %+.3e fx %+.3e] | T2(filt) %+.3e | T3 %+.3e | T4 %+.3e | T5 %+.3e | T6 %+.3e | T7[c %+.3e ib %+.3e ih %+.3e g %+.3e x %+.3e]\n', ...
            q, gr_X(q), T1a(q), T1b_wdr(q), T1b_qnm(q), T1b_qmt(q), T1b_fx(q), T2(q), T3(q), T4(q), T5(q), T6(q), ...
            T7c(q), T7ib(q), T7ih(q), T7g(q), T7x(q));
    end
    m3frep('\n--- AUSPAC VIEW (B), 100*exports_pct, PER-SOURCE CLOSED-LOOP PROPAGATION: d_t=(-b0*y(t-1)+b1*d(t-1)+f_t)/(1-k_own), zero ICs, summed over sources -- NOT a cumsum ---\n');
    for qi = 1:numel(QS)
        q = QS(qi); if q > HT, continue; end
        m3frep('  Q%-2d  level %+.6e | SRC[wdr %+.3e qnm %+.3e qmt %+.3e fx %+.3e T3 %+.3e T4 %+.3e T5 %+.3e T6 %+.3e xdd(c/ib/ih/g) %+.3e/%+.3e/%+.3e/%+.3e]\n', ...
            q, 100*levX_now(q), 100*yCols_t(q,1), 100*yCols_t(q,2), 100*yCols_t(q,3), 100*yCols_t(q,4), ...
            100*yCols_t(q,5), 100*yCols_t(q,6), 100*yCols_t(q,7), 100*yCols_t(q,8), ...
            100*yCols_t(q,9), 100*yCols_t(q,10), 100*yCols_t(q,11), 100*yCols_t(q,12));
    end

    % ---- Q19 and argmax dominant term (view B, per-source propagated level, SOURCE columns only) ----
    srcVals19T = 100*yCols_t(19, :);
    [~, ixmax19T] = max(abs(srcVals19T));
    auspacQ19dom = srcNamesB_t{ixmax19T}; auspacQ19domShare = 100*srcVals19T(ixmax19T)/(100*levX_now(19));
    xddShare19 = 100*sum(srcVals19T(9:12))/(100*levX_now(19));   % c,ib,ih,g -- xdd_x is FILTER, excluded
    fxShare19 = 100*(srcVals19T(4) + srcVals19T(6))/(100*levX_now(19));

    [~, auspacArgmaxQ] = max(abs(levX_now(1:40)));
    [~, ixmaxArgmax] = max(abs(100*yCols_t(auspacArgmaxQ, :)));
    auspacArgmaxDom = srcNamesB_t{ixmaxArgmax};
    m3frep('\nAUSPAC Q19 level = %+.6f %% ; dominant SOURCE column = %s (%+.6f %%, %.1f %% share) ; xdd block (c/ib/ih/g, excl. own-loading) share = %.1f %% ; both FX routes (T1b_fx+T4) share = %.1f %%\n', ...
        100*levX_now(19), auspacQ19dom, srcVals19T(ixmax19T), auspacQ19domShare, xddShare19, fxShare19);
    m3frep('AUSPAC own |leg| argmax over Q1..40 = Q%d (%+.6f %%) ; dominant SOURCE column there = %s\n\n', ...
        auspacArgmaxQ, 100*levX_now(auspacArgmaxQ), auspacArgmaxDom);

    % ---- C3: AUSPAC leg reproduction (equivalence_legs.csv / biphasic_legs.csv, read at run time) ----
    % ⚠ [^\n]* NOT .* -- MATLAB's '.' matches newline by default, so a greedy .*$ on a
    % multi-row CSV spans INTO the next row (measured: a 505-char match crossing eps_g,
    % exports_pct into the following eps_g,imports_pct row, shifting every strsplit field).
    % [^\n]* cannot cross a newline at all, so the match is structurally ONE line; the assert
    % below is the control that can FAIL if that ever stops being true.
    eqTxt = fileread(fullfile(root, 'parity', 'equivalence_legs.csv'));
    eqLine = regexp(eqTxt, '(?m)^eps_g,exports_pct,[^\n]*$', 'match', 'once');
    assert(~isempty(eqLine) && ~contains(eqLine, newline), ...
        'm3_exports_decomp_probe_b: C3 equivalence_legs.csv row match spans more than one line');
    eqHdr = regexp(eqTxt, '^[^\n]*', 'match', 'once');
    % ⚠ split(), NOT strsplit() -- strsplit's default CollapseDelimiters=true merges an EMPTY
    % field (",,") into its neighbour, silently shifting every field after it (measured: biF{21}
    % read t1b_sign_ok instead of auspac_at_cert_peak). split() never collapses. The field-count
    % assert is the control that catches this class if it recurs.
    eqF = split(eqLine, ','); eqFH = split(eqHdr, ',');
    assert(numel(eqF) == numel(eqFH), ...
        'm3_exports_decomp_probe_b: C3 equivalence_legs.csv field count (%d) != header (%d)', numel(eqF), numel(eqFH));
    auspac_eq = str2double(eqF{5}); auspacq_eq = str2double(eqF{6});
    biTxt = fileread(fullfile(root, 'parity', 'biphasic_legs.csv'));
    biLine = regexp(biTxt, '(?m)^eps_g,exports_pct,[^\n]*$', 'match', 'once');
    assert(~isempty(biLine) && ~contains(biLine, newline), ...
        'm3_exports_decomp_probe_b: C3 biphasic_legs.csv row match spans more than one line');
    biHdr = regexp(biTxt, '^[^\n]*', 'match', 'once');
    biF = split(biLine, ','); biFH = split(biHdr, ',');
    assert(numel(biF) == numel(biFH), ...
        'm3_exports_decomp_probe_b: C3 biphasic_legs.csv field count (%d) != header (%d)', numel(biF), numel(biFH));
    auspac_at_cert_peak = str2double(biF{21});
    live_leg_argmax = 100*levX_now(auspacArgmaxQ);
    live_leg_at19 = 100*levX_now(19);
    c3ok = (abs(live_leg_argmax - auspac_eq) < 1e-6) && (auspacArgmaxQ == auspacq_eq) && (abs(live_leg_at19 - auspac_at_cert_peak) < 1e-6);
    if ~c3ok
        allctrl = false;
        failNote = [failNote, sprintf('C3 auspac leg reproduction FAIL: live argmax=%+.9f@Q%d vs csv %+.9f@Q%d ; live@Q19=%+.9f vs csv %+.9f; ', ...
            live_leg_argmax, auspacArgmaxQ, auspac_eq, auspacq_eq, live_leg_at19, auspac_at_cert_peak)];
    end
    m3frep('C3 (auspac leg reproduction vs equivalence_legs.csv/biphasic_legs.csv, read at run time): live argmax %+.9f@Q%d vs csv %+.9f@Q%d ; live@Q19 %+.9f vs csv auspac_at_cert_peak %+.9f -- PASS=%d\n\n', ...
        live_leg_argmax, auspacArgmaxQ, auspac_eq, auspacq_eq, live_leg_at19, auspac_at_cert_peak, c3ok);

    % ============================================================================================
    % PART (c) -- counterfactual competitiveness term, REPORTED NOT BUILT.
    % ============================================================================================
    dv_PCMAUD = dv('AU_PCM_AUD_L'); dv_PQNMCYC = dv('AU_PQ_NM_CYC');
    cf_comp = (100*gamma_x_w) * ((dv_PCMAUD - dv_PQNMCYC) / 100);
    actual_fx_term = gamma_x_w * dv_SGAP;
    c7bridge_ok = abs(100*gamma_x_w - prod_par.gamma_x) < 1e-12;
    m3frep('--- PART (c): counterfactual competitiveness term vs the folded fx term ---\n');
    m3frep('  bridge check: 100*gamma_x_w=%.10f vs production gamma_x=%.10f -- PASS(1e-12)=%d\n', 100*gamma_x_w, prod_par.gamma_x, c7bridge_ok);
    if ~c7bridge_ok
        allctrl = false; failNote = [failNote, 'C7 bridge identity (100*gamma_x_w==gamma_x) FAILED at 1e-12; '];
    end
    for qi = 1:numel(QS)
        q = QS(qi); if q > HT, continue; end
        m3frep('  Q%-2d  counterfactual %+.6e | folded gamma_x_w*AU_S_GAP %+.6e | ratio %.2f\n', ...
            q, cf_comp(q), actual_fx_term(q), cf_comp(q)/max(abs(actual_fx_term(q)),realmin)*sign(actual_fx_term(q)+realmin));
    end
    % propagate the counterfactual through AUSPAC's OWN closed-loop filter, holding all other
    % MEASURED sources fixed (PARTIAL-EQUILIBRIUM). otherSrc EXCLUDES T7x (it is own-growth
    % FILTER, not a source -- FIX to the earlier draft, which wrongly included the full T7) and
    % the recursion divides by denomT = 1-k_own_auspac, exactly as PART (e)'s recursion does.
    otherSrc = T1b_wdr + T1b_qnm + T1b_qmt + T3 + T4 + T5 + T6 + T7c + T7ib + T7ih + T7g;   % EXCLUDES T1b_fx (replaced) and T7x (filter)
    T1b_cfcomp = au_ecm_pac_x * lagv(cf_comp);
    fCF = otherSrc + T1b_cfcomp;
    Ycf = m3_propagate_filter(fCF, au_ecm_pac_x, au_x_pac_L1, denomT);
    cfLevelQ19 = 100*Ycf(19);
    % the SAME result, additively: actual level MINUS the fx source's own contribution PLUS the
    % counterfactual competitiveness source's own contribution (both already the per-source
    % closed-loop propagation, from the SAME filter) -- asserted equal to the direct recursion.
    y_cfcomp = m3_propagate_filter(T1b_cfcomp, au_ecm_pac_x, au_x_pac_L1, denomT);
    Ycf_additive = levX_now - yCols_t(:,4) + y_cfcomp;   % column 4 = 'fx' (T1b_fx)
    cfResid = max(abs(Ycf - Ycf_additive));
    cfOk = cfResid <= nfloorT_B;
    if ~cfOk
        allctrl = false; failNote = [failNote, sprintf('PART (c) direct-vs-additive PE recursion mismatch max|resid|=%.3e; ', cfResid)];
    end
    m3frep('  PARTIAL-EQUILIBRIUM propagation (C/IB/IH/G paths held at their MEASURED values, denom=1-k_own_auspac=%.6f -- exact\n', denomT);
    m3frep('  within the exports equation, an approximation in general equilibrium): implied exports_pct @Q19 = %+.6f %% (direct recursion) = %+.6f %% (additive: level - fx + cf_comp) ; max|resid| Q1..Q%d = %.3e -- PASS=%d\n\n', ...
        cfLevelQ19, 100*Ycf_additive(19), HT, cfResid, cfOk);

    % ============================================================================================
    % PART (d) -- AUSPAC RER 5-leg decomposition
    % ============================================================================================
    au_s_rho = pval('au_s_rho'); au_s_uip = pval('au_s_uip'); au_s_tot = pval('au_s_tot'); au_s_pi = pval('au_s_pi');
    dv_I10Y = dv('AU_I10Y_GAP'); dv_PCOML = dv('AU_PCOM_L'); dv_PIGAP = dv('AU_PI_GAP'); dv_PIUSGAP = dv('AU_PI_US_GAP');
    lagLeg = au_s_rho * lagv(dv_SGAP);
    uipLeg = -au_s_uip * dv_I10Y;
    totLeg = -au_s_tot * (dv_PCOML - dv_PCOMBAR);
    piDomLeg = au_s_pi * dv_PIGAP;
    piForLeg = -au_s_pi * dv_PIUSGAP;
    recon_sgap_t = lagLeg + uipLeg + totLeg + piDomLeg + piForLeg;
    c1d_resid_t = max(abs(recon_sgap_t - dv_SGAP));
    rer_t = dv_SGAP + dv_SBAR;
    [~, rerArgmaxT] = max(abs(rer_t(1:40)));
    m3frep('PART (d) AUSPAC AU_S_GAP 5-leg decomposition (on eps_g): identity max|resid| Q1..Q%d = %.3e\n', HT, c1d_resid_t);
    for qq = [26, rerArgmaxT]
        m3frep('  Q%-2d  AU_S_GAP %+.6e | rer(AU_S_GAP+AU_S_BAR) %+.6e | lag %+.3e uip %+.3e tot %+.3e pi_dom %+.3e pi_for %+.3e\n', ...
            qq, dv_SGAP(qq), rer_t(qq), lagLeg(qq), uipLeg(qq), totLeg(qq), piDomLeg(qq), piForLeg(qq));
    end
    m3frep('  AU_S_BAR on eps_g, max|.| Q1..Q%d = %.3e (ASSERT ~0)\n\n', HT, max(abs(dv_SBAR)));
    if c1d_resid_t > max(nfloorT, 1e-9)
        allctrl = false; failNote = [failNote, 'PART (d) auspac s_gap decomposition identity exceeded floor; '];
    end

    % ============================================================================================
    % PART (e) -- the FX gain, the ordering number
    % ============================================================================================
    H2 = 45;
    k_auspac_ol = au_x_xdd*au_xdd_x;
    Se = ones(H2,1);
    de = zeros(H2,1); ye = zeros(H2,1);
    for t = 1:H2
        Sprev = 0; if t>1, Sprev = Se(t-1); end
        ylag = 0; if t>1, ylag = ye(t-1); end
        dlag = 0; if t>1, dlag = de(t-1); end
        xgap = gamma_x_w*Sprev - ylag;
        rhs = au_ecm_pac_x*xgap + au_x_pac_L1*dlag + au_x_fx*Se(t)/100;
        de(t) = rhs/(1+k_auspac_ol);
        ye(t) = ylag + de(t);
    end
    auspac_LR = gamma_x_w + (au_x_fx/100)/au_ecm_pac_x;
    m3frep('--- PART (e): the FX gain, per +1.00 PERCENT sustained AU_S_GAP, auspac ECM filter alone (other sources zero) ---\n');
    m3frep('  own-x loading (auspac, homogeneous, DERIVED) k_auspac = au_x_xdd*au_xdd_x = %.6f ; used as d(t)*(1+k) in the recursion\n', k_auspac_ol);
    m3frep('  Q1 %+.6f %% | Q4 %+.6f %% | Q19 %+.6f %% | Q40 %+.6f %% | analytic LR = gamma_x_w + (au_x_fx/100)/au_ecm_pac_x = %+.6f %% (k_auspac cancels at the LR level; it affects only the transient speed -- DERIVED, not assumed)\n', ...
        100*ye(1), 100*ye(4), 100*ye(19), 100*ye(40), 100*auspac_LR);
    % PRODUCTION comparable gain, the TWO PIECES SEPARATELY -- gamma_x/100 and b3_x/b0_x are
    % NOT the same unit (gamma_x/100 is already per-1%-of-competitiveness; b3_x/b0_x is
    % per-UNIT, i.e. per Delta(s_gap)=1.0=100 percentage points, since s_gap is FRACTION-class)
    % -- the old single combined "prod_gain_raw/prod_gain_perpp" line silently added them.
    comp_gain_frac = prod_par.gamma_x / 100;                    % per 1% competitiveness
    sgap_gain_frac = (prod_par.b3_x / prod_par.b0_x) / 100;     % per 1% s_gap (b3_x/b0_x is per-UNIT)
    prod_sum_frac  = comp_gain_frac + sgap_gain_frac;           % under the 1:1 e_level~=100*s_gap approximation
    m3frep('  PRODUCTION comparable gain, TWO PIECES (NOT the same unit -- printed separately, never summed as one route):\n');
    m3frep('    per 1%% competitiveness: gamma_x/100 = %.6f -> %.4f %%\n', comp_gain_frac, 100*comp_gain_frac);
    m3frep('    per 1%% s_gap: (b3_x/b0_x)/100 = %.6f -> %.4f %%\n', sgap_gain_frac, 100*sgap_gain_frac);
    m3frep('    sum (DISCLOSED CAVEAT: only valid under the 1:1 e_level~=100*s_gap approximation -- production''s\n');
    m3frep('    actual s_gap->competitiveness channel runs through the e_level accumulator + PPP anchor, not a\n');
    m3frep('    direct level map, so this is a STRUCTURAL ANALOGY, not a full LR simulation) = %.4f %% (matches AUSPAC''s analytic LR %.4f %% under that approximation)\n\n', ...
        100*prod_sum_frac, 100*auspac_LR);

    auspacOK = true;
catch ME
    auspacOK = false;
    allctrl = false;
    m3frep('PART (b)/(c)/(d)/(e) AUSPAC -- ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir0);

% ============================================================================================
% C9 -- SCOPE. git clean, mod_sha1 unchanged.
% ============================================================================================
[st1, out1] = system(sprintf('cd %s && git hash-object archive/au_pac.mod', repo));
prodHashOK = (st1==0) && strcmp(strtrim(out1), '81152876c356c591092d579de017fe671ace2b20');
[st2, out2] = system(sprintf('cd %s && git hash-object auspac/model/consumption_joint.mod', repo));
auspacHashShort = strtrim(out2); auspacHashShort = auspacHashShort(1:min(12,numel(auspacHashShort)));
auspacHashOK = (st2==0) && strcmp(auspacHashShort, '6d584195df63');
[st3, out3] = system(sprintf('cd %s && git status --short archive auspac/model', repo));
gitCleanOK = (st3==0) && isempty(strtrim(out3));
c9ok = prodHashOK && auspacHashOK && gitCleanOK;
if ~c9ok
    allctrl = false;
    failNote = [failNote, sprintf('C9 SCOPE FAIL: prodHashOK=%d auspacHashOK=%d gitCleanOK=%d (status: %s); ', prodHashOK, auspacHashOK, gitCleanOK, strtrim(out3))];
end
m3frep('C9 (SCOPE): prod mod_sha1 == 81152876... : %d ; auspac mod_sha1 == 6d584195df63 : %d (live=%s) ; git status clean (archive/, auspac/model/) : %d -- PASS=%d\n\n', ...
    prodHashOK, auspacHashOK, auspacHashShort, gitCleanOK, c9ok);

% ============================================================================================
% TOKEN LINE
% ============================================================================================
if auspacOK && allctrl
    m3frep(['M3: MEASURED -- production Q19 level %+.6f %% dominant %s (%.1f %% share); ' ...
            'auspac Q19 level %+.6f %% dominant %s (%.1f %% share); auspac argmax Q%d dominant %s; ' ...
            'PART(c) counterfactual competitiveness @Q19 %+.6e (folded fx %+.6e), implied PE level %+.6f %%; ' ...
            'PART(e) per-percent gains: auspac %+.6f %% / production %+.6f %%; ' ...
            'C1 max|resid|=%.3e ; C4 max|resid|=%.3e (derived floor %.3e)\n'], ...
        100*ln_x_level_p_Q19, prodQ19dom, prodQ19domShare, ...
        100*levX_now(19), auspacQ19dom, auspacQ19domShare, auspacArgmaxQ, auspacArgmaxDom, ...
        cf_comp(19), actual_fx_term(19), cfLevelQ19, ...
        100*auspac_LR, 100*prod_sum_frac, ...
        max(c1resid, c1resid_viewB), max(c4resid, c4resid_viewB), nfloorT);
else
    m3frep('M3: FAIL -- %s\n', failNote);
end
fclose(m3fid);
fprintf('m3_exports_decomp_probe_b: report written to %s\n', reportPath);
type(reportPath);


% ================================================================================================
% LOCAL FUNCTIONS (a script's local functions must follow all executable statements)
% ================================================================================================
function [levlag, gr] = logdev_(s1x, s0x, nm, lastx, rsx, Hx)
% The deviation of log(nm) at dates [lastx, rsx(1)..rsx(Hx-1)] (levlag, length Hx -- the
% "(-1)" lag series any pull-back term needs) and the deviation of diff(log(nm)) at dates
% rsx(1)..rsx(Hx) (gr, length Hx -- the growth-rate series any flow term needs). lastx is the
% pre-shock anchor, identical on both runs by construction (deviation = 0 there).
pts = [lastx, rsx(1:Hx)];
l1 = log(s1x{nm}(pts).data);
l0 = log(s0x{nm}(pts).data);
d = l1 - l0;
levlag = d(1:Hx);
gr = d(2:end) - d(1:end-1);
end
