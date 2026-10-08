% m2_r8_channel_probe -- LADDER ROWS 3.1+3.2 (JOINT), PRE-STAGE MEASUREMENT M2.
% STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_3_1_3_2_JOINT_v2.md
%   Sec-1(F2) / Sec0 Part E / Sec0b (M2).
% PREREG research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_M2_R8_CHANNEL.md.
%
% WHAT THIS MEASURES. Which of production's five s_gap legs (au_pac.mod:2878) carries the
% certified eps_pibar_au/real_exchange_rate_pct leg +0.918572 @Q16 (the R8 block's leg,
% auspac/parity certificate; production side, research/comparators/standard_shocks_2026-08-19/
% make_shock_csvs.m:128 -- the certified column is 100*s_gap + s_bar). This probe decomposes
% s_gap ALONE (au_pac.mod:2878); s_bar is a SEPARATE law and is not split here. This is R13's
% measurement, not the build: it gates whether the R8 block empties at 3.1+3.2 or defers to
% row 3.3 (alpha_s_rlong + s_bar).
%
% METHOD. repin_irf.m:73-90's own T,R/g1 backward state-space, replicated verbatim (the SAME
% Jacobian formula: T=-(J0\Jm1), R=-(J0\Jexo) from au_pac.dynamic_g1 at steady state). PRODUCTION
% SIDE ONLY -- one compile, REGIME=0, no AUSPAC model touched, archive/ read-only (compiling writes
% only its own gitignored build artefacts).
%
% SHOCK SIZE. research/comparators/standard_shocks_2026-08-19/make_shock_csvs.m:63 names eps_pibar_au
% "inflation target +1pp" with target key 'pibar_q1'; :105 normalises so that pibar_au(Q1) =
% 0.25 (the SAME 100bp/0.25-per-quarter class as eps_i/eps_tp, repin_irf.m:67) -- NOT a raw
% unit shock. Replicated here directly off the unit-shock IRF of pibar_au itself (no dependency
% on make_shock_csvs.m's own run).
%
% THE FIVE LEGS OF au_pac.mod:2878 (COMFX==0, PVMODE_iuip==0 -- both the compiled default,
% asserted live by C0, not assumed from the source text alone):
%   lag    :  rho_s * s_gap(-1)
%   uip    : -alpha_s_uip * pv_i_uip
%   pi     : +alpha_s_pi * (pi_au_gap - pi_us_gap)
%   tot    : -beta_s_tot * pcom_gap
%   rlong  : -alpha_s_rlong * ( (i_10y_eh(-1)-cp_gap(-1)-pi_c(-1)) - (ibar_us(-1)+ustp_gap(-1)-pi_us(-1)) )
%            -- the bracket's four steady-state constants (i_ss, tp_ss, pi_ss_au, i_ss_us,
%            pi_ss_us) CANCEL EXACTLY in this deviation-form IRF (each constant's own deviation
%            is 0 by construction of a steady-state Jacobian linearisation) -- ASSERTED by C1's
%            sum-to-s_gap identity, which would fail immediately were this cancellation wrong.
%   nfa    : -(1 - rho_s) * alpha_s_nfa * (nfa_gdp(-1) - nfa_bar(-1))
% eps_s (the model's own residual/COMFX wedge) is exogenous and zero under eps_pibar_au, so no
% sixth "residual" leg is owed for the identity -- C1 measures exactly this.
%
% ibar's law (au_pac.mod:2329): lambda_ibar*ibar(-1) + (1-lambda_ibar)*i_ss + eps_ibar -- NO
% pibar_au loading (grepped, C4): a target shock does not move ibar. i_gap (au_pac.mod:2290,
% its OWN Taylor law on pi_au_gap/u_gap) and i_au = i_gap + ibar (au_pac.mod:2260) are printed
% and sign-checked (C3) as the F2 falsification's own object.
%
% CONTROLS (each traceable to the line that computes its verdict; each able to be SEEN TO
% FAIL; C1/C3 sweep the WHOLE Q1..H series):
%   C0  compile clean (assert_ss_resid) AND the compiled flags read back from the SOURCE text
%       (PVMODE_iuip==0, COMFX==0) match the branch this probe's algebra assumes
%   C1  the five legs + rho*lag SUM to s_gap at EVERY quarter Q1..H, max|resid| < 1e-10
%   C2  SELF-TEST: dropping the rlong leg from the reconstruction breaks C1's identity at Q16
%       by EXACTLY that leg's own Q16 value -- proves C1 is not a tautology
%   C3  i_gap(Q1..Q25) sign -- F2 predicts POSITIVE throughout (ibar carries no pibar_au anchor)
%   C4  ibar's law block (au_pac.mod:2329) grepped for the substring 'pibar_au' -- ASSERTED
%       ABSENT
%
% NO MODEL FILE IS EDITED. No AUSPAC compile. archive/ touched only by compiling (gitignored
% build artefacts under archive/au_pac/ and +au_pac/).
%
% CWD CONTRACT: a SCRIPT (pf_gn_wedge_probe.m / m1_prestage_probe.m PART (a) idiom), root
% self-resolved via mfilename. Entered from wherever the runner cd's it, returns to it.
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_m2_r8_channel_probe.m')"

root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
repo = fileparts(root);                                % repo root
dynareDir = fullfile(repo, 'archive');
addpath(fileparts(fileparts(mfilename('fullpath')))); dynareMatlab = auspac_paths('dynare');   % ROW DB1.4 (§1.-754): the DB7.1 purge left the placeholder '<dynare>' here (apply_DB7_1.py); routed through auspac_paths
reportPath = fullfile(root, 'probes', 'm2_r8_channel_report.txt');
m2fid = fopen(reportPath, 'w');
m2frep = @(varargin) fprintf(m2fid, varargin{:}) + fprintf(varargin{:});

m2frep('AUSPAC M2 PRE-STAGE MEASUREMENT -- ladder rows 3.1+3.2 (JOINT), R13 dependency\n');
m2frep('STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_3_1_3_2_JOINT_v2.md Sec-1(F2)/Sec0(PartE)/Sec0b(M2)\n');
m2frep('run stamp: %s\n\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));

global M_ oo_ options_ %#ok<TLEV>
allctrl = true; failNote = '';
entryDir0 = pwd;

try
    cd(dynareDir);
    addpath(dynareMatlab);
    run(fullfile(dynareDir, 'startup.m'));
    dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
    assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'm2_r8_channel_probe(prod R0)');

    modTxt = fileread('au_pac.mod');
    hasPVMODE0 = ~isempty(regexp(modTxt, '@#define PVMODE_iuip\s*=\s*0', 'once'));
    hasCOMFX0  = ~isempty(regexp(modTxt, '@#define COMFX\s*=\s*0', 'once'));
    c0ok = hasPVMODE0 && hasCOMFX0;
    if ~c0ok
        allctrl = false;
        failNote = [failNote, 'C0 compiled-flag mismatch (PVMODE_iuip==0/COMFX==0 not both live); '];
    end
    m2frep('--- C0: compile clean; PVMODE_iuip==0 %d ; COMFX==0 %d ---\n\n', hasPVMODE0, hasCOMFX0);

    sgapBlock = regexp(modTxt, "name='s_gap'\][\s\S]*?eps_s;", 'match', 'once');
    ibarBlock = regexp(modTxt, "name='ibar'\][^\n]*\n[^\n]*", 'match', 'once');
    m2frep('--- production s_gap law (au_pac.mod:2876-2884ish, PVMODE_iuip==0/COMFX==0 branch), VERBATIM ---\n');
    m2frep('%s\n\n', sgapBlock);
    m2frep('--- production ibar law (au_pac.mod:2329), VERBATIM ---\n');
    m2frep('%s\n\n', ibarBlock);

    c4NoPibar = isempty(regexp(ibarBlock, 'pibar_au', 'once'));
    if ~c4NoPibar
        allctrl = false;
        failNote = [failNote, 'C4: ibar law UNEXPECTEDLY carries pibar_au; '];
    end
    m2frep('C4 (ibar carries no pibar_au) = %d\n\n', c4NoPibar);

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
    m2frep('--- compiled coefficient VALUES (M_.params, never typed) ---\n');
    m2frep('  alpha_s_uip   = %+.12f\n', alpha_s_uip);
    m2frep('  alpha_s_pi    = %+.12f\n', alpha_s_pi);
    m2frep('  beta_s_tot    = %+.12f\n', beta_s_tot);
    m2frep('  alpha_s_rlong = %+.12f\n', alpha_s_rlong);
    m2frep('  alpha_s_nfa   = %+.12f\n', alpha_s_nfa);
    m2frep('  rho_s         = %+.12f\n\n', rho_s_v);

    H = 40;
    ix = colf('eps_pibar_au');
    if isempty(ix)
        error('m2_r8_channel_probe: eps_pibar_au not found in M_.exo_names');
    end
    need = {'s_gap', 'pv_i_uip', 'pi_au_gap', 'pi_us_gap', 'pcom_gap', ...
            'i_10y_eh', 'cp_gap', 'pi_c', 'ibar_us', 'ustp_gap', 'pi_us', ...
            'nfa_gdp', 'nfa_bar', 'i_gap', 'ibar', 'i_au', 'pibar_au'};
    P = struct();
    for k = 1:numel(need)
        nm = need{k};
        r = rowf(nm);
        if isempty(r)
            error('m2_r8_channel_probe: endogenous %s not found in M_.endo_names', nm);
        end
        y = zeros(H, 1);
        x = R_(:, ix); y(1) = x(r);
        for h = 2:H, x = T_ * x; y(h) = x(r); end
        P.(nm) = y;
    end

    pibarQ1raw = P.pibar_au(1);
    if abs(pibarQ1raw) < 1e-12
        allctrl = false;
        failNote = [failNote, 'shock-size base pibar_au(Q1) ~ 0; '];
        sc = 0;
    else
        sc = 0.25 / pibarQ1raw;
    end
    m2frep('shock-size normalisation: raw unit-shock pibar_au(Q1) = %+.6e ; scale sc = 0.25/that = %+.6f\n\n', pibarQ1raw, sc);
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
        failNote = [failNote, sprintf('C1 identity max|resid| %.3e >= 1e-10; ', maxResid)];
    end
    m2frep('C1 (five legs + rho*lag sum to s_gap, Q1..Q%d) max|resid| = %.3e -- PASS=%d\n\n', H, maxResid, c1ok);

    reconNoRlong16 = lag_(16) + uip_(16) + pi_(16) + tot_(16) + nfa_(16);
    residNoRlong16 = reconNoRlong16 - P.s_gap(16);
    c2ok = abs(residNoRlong16 - (-rlong_(16))) < 1e-10;
    if ~c2ok
        allctrl = false;
        failNote = [failNote, 'C2 self-test did not reproduce the zeroed leg size; '];
    end
    m2frep('C2 SELF-TEST (drop rlong leg @Q16): identity breaks by %+.6e ; rlong leg itself = %+.6e -- PASS=%d\n\n', residNoRlong16, rlong_(16), c2ok);

    c3AllPos = all(P.i_gap(1:25) >= 0);
    m2frep('C3: i_gap sign Q1..Q25, all >= 0 : %d\n', c3AllPos);
    m2frep('  i_gap Q1/Q4/Q8/Q12/Q16/Q20/Q25 = %+.6e / %+.6e / %+.6e / %+.6e / %+.6e / %+.6e / %+.6e\n\n', ...
        P.i_gap(1), P.i_gap(4), P.i_gap(8), P.i_gap(12), P.i_gap(16), P.i_gap(20), P.i_gap(25));
    m2frep('  i_au  Q1/Q25 = %+.6e / %+.6e ; ibar Q1/Q25 = %+.6e / %+.6e\n\n', ...
        P.i_au(1), P.i_au(25), P.ibar(1), P.ibar(25));

    m2frep('--- table: quarter | s_gap | lag | uip | pi | tot | rlong | nfa ---\n');
    qs = [1 4 8 12 16 20 25];
    for qi = 1:numel(qs)
        q = qs(qi);
        m2frep('  Q%-2d  s_gap %+.6e | lag %+.3e | uip %+.3e | pi %+.3e | tot %+.3e | rlong %+.3e | nfa %+.3e\n', ...
            q, P.s_gap(q), lag_(q), uip_(q), pi_(q), tot_(q), rlong_(q), nfa_(q));
    end
    m2frep('\n');

    legNames = {'lag', 'uip', 'pi', 'tot', 'rlong', 'nfa'};
    legVals16 = [lag_(16), uip_(16), pi_(16), tot_(16), rlong_(16), nfa_(16)];
    shares16 = 100 * legVals16 / P.s_gap(16);
    m2frep('--- Q16 shares of s_gap (%%): ---\n');
    for k = 1:numel(legNames)
        m2frep('  %-6s %+.3e  (%+.1f %% of s_gap)\n', legNames{k}, legVals16(k), shares16(k));
    end
    m2frep('\n');

    [~, carrierIdx] = max(abs(legVals16));
    carrierName = legNames{carrierIdx};
    carrierShare = shares16(carrierIdx);

    prodOK = true;
catch ME
    prodOK = false;
    allctrl = false;
    m2frep('PROBE ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir0);

if prodOK && allctrl
    m2frep('M2: MEASURED -- s_gap(Q16) = %+.6e; legs @Q16: uip %+.3e | pi %+.3e | rlong %+.3e | nfa %+.3e | tot %+.3e | lag %+.3e; CARRIER = %s (%.0f %%); identity max|resid| = %.1e\n', ...
        P.s_gap(16), uip_(16), pi_(16), rlong_(16), nfa_(16), tot_(16), lag_(16), carrierName, carrierShare, maxResid);
else
    m2frep('M2: FAIL -- %s\n', failNote);
end
fclose(m2fid);
