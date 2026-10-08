% m4_prod_sgap_legs_probe -- LADDER ROW M4, a PARKED-PHASE MEASUREMENT. Tag M4A.
% STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_M4_SGAP_LEGS_PERMANENT.md
%   Sec1 PART (a).
%
% WHAT THIS MEASURES. Production's six-leg au_pac.mod:2878 s_gap decomposition
% (lag/uip/pi/tot/rlong/nfa) on the TWO PERMANENT supply shocks eps_ustar (NAIRU -1pp) and
% eps_pop_bar (population +1%, PERMANENT), at H=400 (pop_lr's own base reads Q399,
% make_shock_csvs.m:106). PART (b) (m4_auspac_sgap_legs_probe.m, run on a SCRATCH L35B clone)
% reads THIS report to compare production's shares against AUSPAC's at the same quarters,
% via a VISIBLE fraction(production)->percent(AUSPAC) x100 bridge. Nothing here decides which
% AUSPAC leg owns -0.5228/-0.5079 @Q8 -- that is PART (b)'s job; this probe measures only
% production's OWN decomposition and certificate reproduction.
%
% TEMPLATE: auspac/probes/m2_r8_channel_probe.m (repin_irf.m:73-90's own T,R/g1 backward
% state-space, replicated verbatim: T=-(J0\Jm1), R=-(J0\Jexo) from au_pac.dynamic_g1 at SS).
% PRODUCTION SIDE ONLY -- one compile, REGIME=0, no AUSPAC model touched, archive/ read-only
% (compiling writes only its own gitignored build artefacts).
%
% CHANGES FROM THE TEMPLATE (STAGE_SPEC_M4_SGAP_LEGS_PERMANENT.md Sec1 PART(a) table):
%   A1  H = 40 -> H = 400 (pop_lr's base reads Q399)
%   A2  single shock (eps_pibar_au) -> loop over {'eps_ustar','eps_pop_bar'}
%   A3  shock-size scale read from shock_index.csv's own target_size column at run time
%       (eps_ustar base = u_star_gap(Q1); eps_pop_bar base = ln_Leff_cyc(Q399);
%       make_shock_csvs.m:104/106 restated, targets NEVER typed)
%   A4  need-list extended with s_bar, pcom_bar, u_star_gap, ln_Leff_cyc (pi_au_gap already
%       present); pv_i added (mechanically required by A7's print list, not itself named in
%       the spec's A4 row -- disclosed here)
%   A5  the Q16-only shares block -> shares at the certified quarter (Q10/Q11), AUSPAC's
%       argmax Q8, and Q40/Q200/Q399 (terminal)
%   A6  (new) certified column 100*s_gap+s_bar printed and s_bar asserted ~0 over the WHOLE
%       Q1..H series (a control that CAN fail), not a sample
%   A7  (new) pi_c/pv_i/i_10y_eh/cp_gap/i_gap/pi_au_gap printed at the same quarters, plus
%       the CUMULATED decomposition of Sec1(c): AU_S_GAP(q) = sum_k rho^k f_j(q-k) over the
%       five FLOW legs (uip/pi/tot/rlong/nfa; "lag" is the AR term itself, not a flow leg),
%       computed by the equivalent per-leg recursion cum_j(q) = rho*cum_j(q-1) + f_j(q),
%       cum_j(0)=0 -- algebraically identical to the summation form (checked by induction),
%       and the sum of the five cumulated legs is checked against s_gap to a DERIVED floor.
%
% The C2 self-test (drop-the-rlong-leg) is MOVED from the template's fixed Q16 to each
% shock's own certified quarter (qc = 10 or 11) -- not itself a named A-anchor, but P1's own
% falsification circuit ("the drop-the-leg self-test breaks the identity by exactly the leg")
% is stated in terms of Q10/Q11, so the self-test is kept meaningful rather than left at an
% arbitrary quarter that lost its referent when the shock changed.
%
% CONTROLS retained UNCHANGED from the template (not named as changing in the A-table):
%   C0  compile clean (assert_ss_resid) AND the compiled flags read back from the SOURCE text
%       (PVMODE_iuip==0, COMFX==0) match the branch this probe's algebra assumes
%   C1  the five legs + rho*lag SUM to s_gap at EVERY quarter Q1..H, max|resid| < 1e-10
%   C2  SELF-TEST (see above, now at qc): dropping the rlong leg breaks C1's identity by
%       EXACTLY that leg's own value -- proves C1 is not a tautology
%   C3  i_gap(Q1..Q25) sign (F2's own falsification object, informational -- printed, not a
%       clause on this stage)
%   C4  ibar's law block (au_pac.mod:2329) grepped for 'pibar_au' -- ASSERTED ABSENT (carried
%       forward harmlessly; not this stage's object)
%
% NO MODEL FILE IS EDITED. No AUSPAC compile. archive/ touched only by compiling.
%
% CWD CONTRACT: a SCRIPT (m2_r8_channel_probe.m idiom), root self-resolved via mfilename.
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_m4_prod_sgap_legs_probe.m')"

root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
repo = fileparts(root);                                % repo root
dynareDir = fullfile(repo, 'archive');
addpath(fileparts(fileparts(mfilename('fullpath')))); dynareMatlab = auspac_paths('dynare');   % ROW DB1.4 (§1.-754): the DB7.1 purge left the placeholder '<dynare>' here (apply_DB7_1.py); routed through auspac_paths
reportPath = fullfile(root, 'probes', 'm4_prod_sgap_legs_report.txt');
m4fid = fopen(reportPath, 'w');
m4frep = @(varargin) fprintf(m4fid, varargin{:}) + fprintf(varargin{:});

m4frep('AUSPAC M4a MEASUREMENT -- ladder row M4, PARKED-PHASE (no model change), PART (a) production\n');
m4frep('STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_M4_SGAP_LEGS_PERMANENT.md Sec1 PART(a)\n');
m4frep('run stamp: %s\n\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));

global M_ oo_ options_ %#ok<TLEV>
allctrl = true; failNote = '';
entryDir0 = pwd;
prodOK = false;

try
    cd(dynareDir);
    addpath(dynareMatlab);
    run(fullfile(dynareDir, 'startup.m'));
    dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
    assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'm4_prod_sgap_legs_probe(prod R0)');

    modTxt = fileread('au_pac.mod');
    hasPVMODE0 = ~isempty(regexp(modTxt, '@#define PVMODE_iuip\s*=\s*0', 'once'));
    hasCOMFX0  = ~isempty(regexp(modTxt, '@#define COMFX\s*=\s*0', 'once'));
    c0ok = hasPVMODE0 && hasCOMFX0;
    if ~c0ok
        allctrl = false;
        failNote = [failNote, 'C0 compiled-flag mismatch (PVMODE_iuip==0/COMFX==0 not both live); '];
    end
    m4frep('--- C0: compile clean; PVMODE_iuip==0 %d ; COMFX==0 %d ---\n\n', hasPVMODE0, hasCOMFX0);

    sgapBlock = regexp(modTxt, "name='s_gap'\][\s\S]*?eps_s;", 'match', 'once');
    ibarBlock = regexp(modTxt, "name='ibar'\][^\n]*\n[^\n]*", 'match', 'once');
    m4frep('--- production s_gap law (au_pac.mod:2878, PVMODE_iuip==0/COMFX==0 branch), VERBATIM ---\n');
    m4frep('%s\n\n', sgapBlock);
    m4frep('--- production ibar law (au_pac.mod:2329), VERBATIM ---\n');
    m4frep('%s\n\n', ibarBlock);

    c4NoPibar = isempty(regexp(ibarBlock, 'pibar_au', 'once'));
    m4frep('C4 (ibar carries no pibar_au; carried forward from the template, not this stage''s object) = %d\n\n', c4NoPibar);

    n = M_.endo_nbr; ne = M_.exo_nbr; ss = oo_.dr.ys;
    g1 = full(au_pac.dynamic_g1(repmat(ss, 3, 1), zeros(1, ne), M_.params, ss, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1 = g1(:, 1:n); J0 = g1(:, n+1:2*n); Jexo = g1(:, 3*n+1:3*n+ne);
    T_ = -(J0 \ Jm1); R_ = -(J0 \ Jexo);
    rowf = @(v) find(strcmp(M_.endo_names, v), 1);
    colf = @(s) find(strcmp(M_.exo_names, s), 1);
    pn = cellstr(M_.param_names);
    pval = @(nm) M_.params(strcmp(pn, nm));

    alpha_s_uip   = pval('alpha_s_uip');
    alpha_s_pi    = pval('alpha_s_pi');
    beta_s_tot    = pval('beta_s_tot');
    alpha_s_rlong = pval('alpha_s_rlong');
    alpha_s_nfa   = pval('alpha_s_nfa');
    rho_s_v       = pval('rho_s');
    m4frep('--- compiled coefficient VALUES (M_.params, never typed) [C-M6] ---\n');
    m4frep('  alpha_s_uip   = %+.12f\n', alpha_s_uip);
    m4frep('  alpha_s_pi    = %+.12f\n', alpha_s_pi);
    m4frep('  beta_s_tot    = %+.12f\n', beta_s_tot);
    m4frep('  alpha_s_rlong = %+.12f\n', alpha_s_rlong);
    m4frep('  alpha_s_nfa   = %+.12f\n', alpha_s_nfa);
    m4frep('  rho_s         = %+.12f\n\n', rho_s_v);

    H = 400;   % A1
    need = {'s_gap', 'pv_i_uip', 'pv_i', 'pi_au_gap', 'pi_us_gap', 'pcom_gap', ...
            'i_10y_eh', 'cp_gap', 'pi_c', 'ibar_us', 'ustp_gap', 'pi_us', ...
            'nfa_gdp', 'nfa_bar', 'i_gap', 'ibar', 'i_au', 'pibar_au', ...
            's_bar', 'pcom_bar', 'u_star_gap', 'ln_Leff_cyc'};   % A4

    IX = readtable(fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'shock_index.csv'), 'TextType', 'string');
    baseVarMap = containers.Map({'eps_ustar', 'eps_pop_bar'}, {'u_star_gap', 'ln_Leff_cyc'});
    baseIdxMap = containers.Map({'eps_ustar', 'eps_pop_bar'}, {1, 399});
    certQMap   = containers.Map({'eps_ustar', 'eps_pop_bar'}, {10, 11});

    qs = [1 2 4 6 8 10 11 12 16 20 40 100 200 399];
    shockList = {'eps_ustar', 'eps_pop_bar'};   % A2
    TOK = struct();

    for shk = 1:numel(shockList)
        shName = shockList{shk};
        ix = colf(shName);
        if isempty(ix)
            error('m4_prod_sgap_legs_probe: %s not found in M_.exo_names', shName);
        end

        P = struct();
        for k = 1:numel(need)
            nm = need{k};
            r = rowf(nm);
            if isempty(r)
                error('m4_prod_sgap_legs_probe: endogenous %s not found in M_.endo_names', nm);
            end
            y = zeros(H, 1);
            x = R_(:, ix); y(1) = x(r);
            for h = 2:H, x = T_ * x; y(h) = x(r); end
            P.(nm) = y;
        end

        baseVar = baseVarMap(shName); baseIdx = baseIdxMap(shName);
        rawBase = P.(baseVar)(baseIdx);
        ixr = IX(strcmp(IX.shock, shName), :);
        target = ixr.target_size;   % A3: NEVER typed
        if abs(rawBase) < 1e-12
            allctrl = false;
            failNote = [failNote, sprintf('%s: shock-size base %s(%d) ~ 0; ', shName, baseVar, baseIdx)];
            sc = 0;
        else
            sc = target / rawBase;
        end
        m4frep('=== %s: shock-size normalisation (A3) ===\n', shName);
        m4frep('  raw unit-shock %s(Q%d) = %+.6e ; target (shock_index.csv target_size, READ) = %+.6f ; scale sc = target/raw = %+.6f\n\n', ...
            baseVar, baseIdx, rawBase, target, sc);
        fn = fieldnames(P);
        for k = 1:numel(fn), P.(fn{k}) = sc * P.(fn{k}); end

        lag_ = zeros(H, 1);
        for h = 2:H, lag_(h) = rho_s_v * P.s_gap(h-1); end
        uip_ = -alpha_s_uip * P.pv_i_uip;
        pi_  =  alpha_s_pi  * (P.pi_au_gap - P.pi_us_gap);
        tot_ = -beta_s_tot  * P.pcom_gap;
        bracket = zeros(H, 1);
        for h = 2:H
            bracket(h) = (P.i_10y_eh(h-1) - P.cp_gap(h-1) - P.pi_c(h-1)) ...
                       - (P.ibar_us(h-1) + P.ustp_gap(h-1) - P.pi_us(h-1));
        end
        rlong_ = -alpha_s_rlong * bracket;
        nfaBr = zeros(H, 1);
        for h = 2:H, nfaBr(h) = P.nfa_gdp(h-1) - P.nfa_bar(h-1); end
        nfa_ = -(1 - rho_s_v) * alpha_s_nfa * nfaBr;

        reconstructed = lag_ + uip_ + pi_ + tot_ + rlong_ + nfa_;
        resid = reconstructed - P.s_gap;
        maxResid = max(abs(resid));
        c1ok = maxResid < 1e-10;
        if ~c1ok
            allctrl = false;
            failNote = [failNote, sprintf('%s: C1 identity max|resid| %.3e >= 1e-10; ', shName, maxResid)];
        end
        m4frep('C1 (five legs + rho*lag sum to s_gap, Q1..Q%d) max|resid| = %.3e -- PASS=%d\n\n', H, maxResid, c1ok);

        qc = certQMap(shName);
        reconNoRlong = lag_(qc) + uip_(qc) + pi_(qc) + tot_(qc) + nfa_(qc);
        residNoRlong = reconNoRlong - P.s_gap(qc);
        c2ok = abs(residNoRlong - (-rlong_(qc))) < 1e-10;
        if ~c2ok
            allctrl = false;
            failNote = [failNote, sprintf('%s: C2 self-test @Q%d did not reproduce the zeroed leg size; ', shName, qc)];
        end
        m4frep('C2 SELF-TEST (drop rlong leg @Q%d, the certified quarter): identity breaks by %+.6e ; rlong leg itself = %+.6e -- PASS=%d\n\n', ...
            qc, residNoRlong, rlong_(qc), c2ok);

        c3AllPos = all(P.i_gap(1:min(25, H)) >= 0);
        m4frep('C3: i_gap sign Q1..Q25, all >= 0 : %d\n', c3AllPos);
        m4frep('  i_gap Q1/Q4/Q8/Q12/Q16/Q20/Q25 = %+.6e / %+.6e / %+.6e / %+.6e / %+.6e / %+.6e / %+.6e\n\n', ...
            P.i_gap(1), P.i_gap(4), P.i_gap(8), P.i_gap(12), P.i_gap(16), P.i_gap(20), P.i_gap(25));

        m4frep('=== %s: table (quarter | s_gap | lag | uip | pi | tot | rlong | nfa) ===\n', shName);
        for qi = 1:numel(qs)
            q = qs(qi); if q > H, continue, end
            m4frep('  Q%-3d  s_gap %+.6e | lag %+.3e | uip %+.3e | pi %+.3e | tot %+.3e | rlong %+.3e | nfa %+.3e\n', ...
                q, P.s_gap(q), lag_(q), uip_(q), pi_(q), tot_(q), rlong_(q), nfa_(q));
        end
        m4frep('=== END %s table ===\n\n', shName);

        % ---- A5: shares at the certified quarter, AUSPAC's argmax Q8, and Q40/Q200/Q399 ----
        legNames = {'lag', 'uip', 'pi', 'tot', 'rlong', 'nfa'};
        shareQs = unique([qc, 8, 40, 200, 399], 'stable');
        m4frep('--- A5 shares of s_gap (%%): certified quarter Q%d, auspac argmax Q8, Q40/Q200/Q399 ---\n', qc);
        for qi = 1:numel(shareQs)
            q = shareQs(qi); if q > H, continue, end
            legVals = [lag_(q), uip_(q), pi_(q), tot_(q), rlong_(q), nfa_(q)];
            shares = 100 * legVals / P.s_gap(q);
            m4frep('  Q%-3d s_gap = %+.6e\n', q, P.s_gap(q));
            for k = 1:numel(legNames)
                m4frep('    %-6s %+.6e  (%+.1f %% of s_gap)\n', legNames{k}, legVals(k), shares(k));
            end
        end
        m4frep('\n');

        % ---- A6: certified column, s_bar asserted ~0 over the WHOLE Q1..H series ----
        maxSbar = max(abs(P.s_bar(1:H)));
        cA6ok = maxSbar < 1e-10;
        if ~cA6ok
            allctrl = false;
            failNote = [failNote, sprintf('%s: A6 max|s_bar| %.3e >= 1e-10 over Q1..Q%d; ', shName, maxSbar, H)];
        end
        m4frep('A6: certified column 100*s_gap+s_bar (s_bar asserted ~0 over the WHOLE Q1..Q%d series, max|s_bar|=%.3e, PASS=%d):\n', H, maxSbar, cA6ok);
        for qi = 1:numel(qs)
            q = qs(qi); if q > H, continue, end
            m4frep('  Q%-3d 100*s_gap+s_bar = %+.6f\n', q, 100*P.s_gap(q) + P.s_bar(q));
        end
        m4frep('\n');

        % ---- P5: certificate reproduction against csv/<shock>.csv regime 0, real_exchange_rate_pct, 1e-5 ----
        csvPath = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', [shName '.csv']);
        CT = readtable(csvPath);
        certRow = CT(CT.regime == 0 & CT.quarter == qc, :);
        certCsvVal = certRow.real_exchange_rate_pct;
        measCert = 100*P.s_gap(qc) + P.s_bar(qc);
        p5err = abs(measCert - certCsvVal);
        p5ok = p5err < 1e-5;
        if ~p5ok
            allctrl = false;
            failNote = [failNote, sprintf('%s: P5 certificate reproduction FAIL |%.6f - %.6f| = %.3e >= 1e-5; ', shName, measCert, certCsvVal, p5err)];
        end
        m4frep('P5: certificate reproduction @Q%d: measured 100*s_gap+s_bar = %+.6f vs csv/%s.csv real_exchange_rate_pct = %+.6f (|diff|=%.3e) -- PASS=%d\n\n', ...
            qc, shName, measCert, certCsvVal, p5err, p5ok);

        % ---- P1: rlong leg SMALL and DEPRECIATING (sign >= 0) @qc, on the 100*s_gap scale ----
        p1ok = (100*rlong_(qc) >= 0) && (abs(100*rlong_(qc)) < 0.010);
        m4frep('P1: rlong leg @Q%d on the 100*s_gap scale = %+.6f (predicted: |.| < 0.010 and >= 0, i.e. small+depreciating) -- MET=%d\n\n', qc, 100*rlong_(qc), p1ok);

        % ---- A7: bracket/rate inputs at the same quarters ----
        m4frep('--- A7: bracket/rate inputs (pi_c | pv_i | i_10y_eh | cp_gap | i_gap | pi_au_gap) ---\n');
        for qi = 1:numel(qs)
            q = qs(qi); if q > H, continue, end
            m4frep('  Q%-3d pi_c %+.6e | pv_i %+.6e | i_10y_eh %+.6e | cp_gap %+.6e | i_gap %+.6e | pi_au_gap %+.6e\n', ...
                q, P.pi_c(q), P.pv_i(q), P.i_10y_eh(q), P.cp_gap(q), P.i_gap(q), P.pi_au_gap(q));
        end
        m4frep('\n');

        % ---- Sec1(c): THE CUMULATED DECOMPOSITION ----
        % s_gap(q) = rho*s_gap(q-1) + f(q), f = uip+pi+tot+rlong+nfa, s_gap(0)=0
        %   => s_gap(q) = sum_{k=0}^{q-1} rho^k f_j(q-k) summed over the five flow legs.
        % Algebraically identical to the per-leg recursion cum_j(q) = rho*cum_j(q-1) + f_j(q),
        % cum_j(0)=0 (proved by induction: c(q) = f(q) + rho*sum_{k'=0}^{q-2} rho^k' f((q-1)-k')
        % = f(q) + rho*c(q-1)); the recursion is used because it is O(H) rather than O(H^2).
        cum_uip = zeros(H, 1); cum_pi = zeros(H, 1); cum_tot = zeros(H, 1); cum_rlong = zeros(H, 1); cum_nfa = zeros(H, 1);
        cum_uip(1) = uip_(1); cum_pi(1) = pi_(1); cum_tot(1) = tot_(1); cum_rlong(1) = rlong_(1); cum_nfa(1) = nfa_(1);
        for h = 2:H
            cum_uip(h)   = rho_s_v*cum_uip(h-1)   + uip_(h);
            cum_pi(h)    = rho_s_v*cum_pi(h-1)    + pi_(h);
            cum_tot(h)   = rho_s_v*cum_tot(h-1)   + tot_(h);
            cum_rlong(h) = rho_s_v*cum_rlong(h-1) + rlong_(h);
            cum_nfa(h)   = rho_s_v*cum_nfa(h-1)   + nfa_(h);
        end
        cumSum = cum_uip + cum_pi + cum_tot + cum_rlong + cum_nfa;
        K_cum = abs(rho_s_v) + 1;   % derived-floor idiom (phase_attribution.m:261-272)
        nfloorCum = max(2*K_cum*options_.dynatol.f, 1e-12);
        cumResid = max(abs(cumSum - P.s_gap));
        cumOK = cumResid <= nfloorCum;
        if ~cumOK
            allctrl = false;
            failNote = [failNote, sprintf('%s: cumulated identity FAIL max|resid|=%.3e > floor %.3e; ', shName, cumResid, nfloorCum)];
        end
        m4frep('Sec1(c) CUMULATED DECOMPOSITION (five cumulated flow legs sum to s_gap; floor K=%.6f -> %.3e): max|resid| Q1..Q%d = %.3e -- PASS=%d\n', ...
            K_cum, nfloorCum, H, cumResid, cumOK);
        for qi = 1:numel(qs)
            q = qs(qi); if q > H, continue, end
            m4frep('  Q%-3d s_gap %+.6e | cum_uip %+.3e cum_pi %+.3e cum_tot %+.3e cum_rlong %+.3e cum_nfa %+.3e | sum %+.6e\n', ...
                q, P.s_gap(q), cum_uip(q), cum_pi(q), cum_tot(q), cum_rlong(q), cum_nfa(q), cumSum(q));
        end
        m4frep('\n');

        TOK.(matlab.lang.makeValidName(shName)) = struct('qc', qc, 'sgap', P.s_gap(qc), ...
            'rlong', rlong_(qc), 'rlongPct', 100*rlong_(qc)/P.s_gap(qc), ...
            'pi', pi_(qc), 'piPct', 100*pi_(qc)/P.s_gap(qc), ...
            'uip', uip_(qc), 'uipPct', 100*uip_(qc)/P.s_gap(qc));
    end

    prodOK = true;
catch ME
    prodOK = false;
    allctrl = false;
    m4frep('PROBE ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir0);

if prodOK && allctrl
    U = TOK.eps_ustar; PB = TOK.eps_pop_bar;
    m4frep(['M4a: MEASURED -- eps_ustar Q%d s_gap(cert,frac)=%+.6f rlong=%+.6e(%.1f%%) pi=%+.6e(%.1f%%) uip=%+.6e(%.1f%%) | ' ...
            'eps_pop_bar Q%d s_gap(cert,frac)=%+.6f rlong=%+.6e(%.1f%%) pi=%+.6e(%.1f%%) uip=%+.6e(%.1f%%) | ' ...
            'rho_s=%.6f alpha_s_rlong=%.6f alpha_s_pi=%.6f; identity max|resid| both shocks < 1e-10\n'], ...
        U.qc, U.sgap, U.rlong, U.rlongPct, U.pi, U.piPct, U.uip, U.uipPct, ...
        PB.qc, PB.sgap, PB.rlong, PB.rlongPct, PB.pi, PB.piPct, PB.uip, PB.uipPct, ...
        rho_s_v, alpha_s_rlong, alpha_s_pi);
else
    m4frep('M4a: FAIL -- %s\n', failNote);
end
fclose(m4fid);
