% m10_rlong_split_probe -- LADDER ROW 16 (ledger M10), tag L49A. A PARKED-PHASE MEASUREMENT (no
% .mod, no coefficient, no pin, no wall, no leg scored -- P6). STAGE SPEC research/model_build/dd_twin_port/lean/ROW_M10.md.
%
% OBJECT. au_pac.mod:2878's rlong term inside the production s_gap law is, by PRODUCTION'S OWN
% ALGEBRA (not a design of this probe's), a RATES half minus its US counterpart, less a PRICES
% half minus its US counterpart:
%   RATES  = (i_10y_eh(-1) - cp_gap(-1) - i_ss - tp_ss) - (ibar_us(-1) - i_ss_us + ustp_gap(-1))
%   PRICES = -(pi_c(-1) - pi_ss_au) - (-(pi_us(-1) - pi_ss_us))
%   s_gap's rlong leg = -alpha_s_rlong * (RATES + PRICES)          [algebraically == au_pac.mod's
%                                                                    own unsplit bracket -- P3]
% The live AUSPAC (auspac/model/consumption_joint.mod) carries NO rlong leg at all -- au_pac.mod's
% AU_S_GAP law (checked below) has no au_s_rlong term and no AU_RLONG_DIFF variable. ⛔ UNLIKE
% m4_auspac_sgap_legs_probe.m, THIS PROBE NEVER ASSERTS AU_RLONG_DIFF EXISTS (it would abort on the
% live AUSPAC, per the STAGE SPEC's own warning). Instead RATES/PRICES are CONSTRUCTED from six
% live AUSPAC variables that DO exist -- AU_I10Y_GAP, AU_CP_GAP, AU_PI_C, AU_IBAR_US, AU_USTP_GAP,
% AU_PI_US_GAP -- each printed VERBATIM from the compiled model below as evidence this probe READ
% them rather than assumed them.
%
% FOUR CELLS, per shock, at ONE gain (production's alpha_s_rlong, bridged -- P5):
%   PROD      = production's RATES + production's PRICES
%   AUSPAC      = AUSPAC's RATES       + AUSPAC's PRICES
%   X-PRICES  = production's RATES + AUSPAC's PRICES
%   X-RATES   = AUSPAC's RATES       + production's PRICES
%
% TEMPLATES REUSED, NOT REINVENTED:
%   - shock construction (eps_pop_bar/eps_ustar, PRIMARY-arm selection, target_size normalisation)
%     and cq_run_norm_arm(): m4_auspac_sgap_legs_probe.m (local function copied verbatim below).
%   - dv()/lagv() deviation helpers, US-half-identically-0 control (C-M5 idiom): both m4 probes.
%   - the DERIVED nfloor idiom: phase_attribution.m:261-272 (nfloor = max(2*K*dynatol.f,1e-12)).
%   - production T_/R_ Jacobian IRF + shock-size normalisation: m4_prod_sgap_legs_probe.m.
%   - the C-M7 compiled-equation-assertion style (a missing leg FAILS visibly, never silently 0).
%
% CWD CONTRACT: matches m4_auspac_sgap_legs_probe.m's own contract exactly -- runs with
% CWD = auspac/model, M_/oo_/options_ ALREADY COMPILED (AUSPAC) by the runner
% (run_m10_rlong_split_probe.m), called BY NAME, never via run(). PROD (production's extracted
% rlong-input constituents) and the steady-state constants (i_ss_v/tp_ss_v/i_ss_us_v/pi_ss_au_v/
% pi_ss_us_v/alpha_s_rlong_v), sgapBlockProd, hasPVMODE0/hasCOMFX0, H, and the P6 SCOPE-START
% triple (hashBefore/statusBefore/scopeBeforeOK/SHIPPED_HASH12) are ALREADY IN SCOPE, left there
% by the runner's own PASS 1 (production compile). Local functions follow all executable
% statements (a script's own contract).
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('auspac/probes/run_m10_rlong_split_probe.m')"

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), ...
    'm10_rlong_split_probe: CWD must be auspac/model (run via run_m10_rlong_split_probe.m)');
assert(exist('PROD', 'var') == 1 && exist('alpha_s_rlong_v', 'var') == 1, ...
    'm10_rlong_split_probe: PROD/alpha_s_rlong_v not in scope -- must be called BY NAME from run_m10_rlong_split_probe.m AFTER its PASS-1 (production) compile');

root = fileparts(pwd);          % auspac/ (self-resolved)
repo = fileparts(root);         % repo root

global M_ options_ %#ok<TLEV>
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;   % re-assert after the runner's auspac compile

reportPath = fullfile(root, 'probes', 'm10_rlong_split_report.txt');
fid = fopen(reportPath, 'w');
frep = @(varargin) fprintf(fid, varargin{:}) + fprintf(varargin{:});

frep('AUSPAC M10 MEASUREMENT -- LADDER ROW 16 (tag L49A), PARKED-PHASE (no model change)\n');
frep('STAGE SPEC research/lean/ROW_M10.md\n');
frep('auspac recompiled OK: endo %d | exo %d | param %d\n', M_.endo_nbr, M_.exo_nbr, numel(M_.param_names));
frep('run stamp: %s\n\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));

allctrl = true; failNote = '';

% ---- P6 SCOPE, START (measured by the runner before either compile) ----
frep('--- P6 SCOPE (repo %s), measured at START by the runner, before either compile ---\n', repo);
frep('  git hash-object auspac/model/consumption_joint.mod = %s (expect prefix %s) -- PASS=%d\n', ...
    hashBefore, SHIPPED_HASH12, strncmp(hashBefore, SHIPPED_HASH12, numel(SHIPPED_HASH12)));
frep('  git status --porcelain -- archive/ : "%s" (expect empty)\n\n', statusBefore);
if ~scopeBeforeOK
    allctrl = false; failNote = [failNote, 'P6 SCOPE FAIL at START; '];
end

frep('--- production s_gap law (au_pac.mod:2878, PVMODE_iuip==0/COMFX==0 branch), VERBATIM ---\n');
frep('%s\n\n', sgapBlockProd);
frep('C0: compile clean; PVMODE_iuip==0 %d ; COMFX==0 %d\n\n', hasPVMODE0, hasCOMFX0);

frep('--- steady-state constants (READ via pval from the compiled PRODUCTION model, never typed) ---\n');
frep('  i_ss=%+.10f  tp_ss=%+.10f  i_ss_us=%+.10f  pi_ss_au=%+.10f  pi_ss_us=%+.10f  alpha_s_rlong=%+.10f\n', ...
    i_ss_v, tp_ss_v, i_ss_us_v, pi_ss_au_v, pi_ss_us_v, alpha_s_rlong_v);
frep(['  NOTE: i_ss/tp_ss/i_ss_us/pi_ss_au/pi_ss_us are LEVEL-to-GAP additive constants inside\n' ...
      '  the production LEVEL equation; the runner''s T_/R_ Jacobian IRF already returns each\n' ...
      '  variable as a DEVIATION from its own steady state (a constant''s IRF derivative is\n' ...
      '  exactly zero), so they contribute nothing to the arithmetic below -- the SAME cancellation\n' ...
      '  m4_prod_sgap_legs_probe.m''s own bracket line relies on (it omits them too). Read and\n' ...
      '  printed here for provenance, per the STAGE SPEC''s own instruction; not re-typed anywhere\n' ...
      '  below.\n\n']);

% ---- compiled-equation evidence (C-M7 idiom): every AUSPAC constituent PRINTED, never assumed ----
modTxtAuspac = fileread('consumption_joint.mod');
constituents = {'AU_I10Y_GAP', 'AU_CP_GAP', 'AU_PI_C', 'AU_IBAR_US', 'AU_USTP_GAP', 'AU_PI_US_GAP', 'AU_PIBAR_US'};
frep('--- compiled auspac equations (consumption_joint.mod), VERBATIM -- evidence this probe READ them ---\n');
for ci = 1:numel(constituents)
    cnm = constituents{ci};
    % string CONCATENATION, not sprintf -- avoids sprintf's OWN escape reprocessing of a
    % backslash-laden pattern; matches m4_auspac_sgap_legs_probe.m's own single-backslash
    % "name='X'\][^\n]*\n[^\n]*" idiom exactly, just with X substituted by concatenation.
    pat = char("name='" + string(cnm) + "'\][^\n]*\n[^\n]*");
    blk = regexp(modTxtAuspac, pat, 'match', 'once');
    assert(~isempty(blk), 'm10_rlong_split_probe: C-M7 FAIL -- name=''%s'' not found in consumption_joint.mod', cnm);
    frep('%s\n', blk);
end
sgapBlockAuspac = regexp(modTxtAuspac, "name='AU_S_GAP'\][\s\S]*?res_AU_S_GAP;", 'match', 'once');
assert(~isempty(sgapBlockAuspac), 'm10_rlong_split_probe: C-M7 FAIL -- name=''AU_S_GAP'' not found in consumption_joint.mod');
frep('%s\n', sgapBlockAuspac);
rlongAbsent = isempty(regexp(modTxtAuspac, "name='AU_RLONG_DIFF'", 'once'));
frep('AU_RLONG_DIFF absent from the live auspac: %d (expect 1 -- confirms this row CONSTRUCTS, never READS, an rlong leg)\n\n', rlongAbsent);
if ~rlongAbsent
    allctrl = false;
    failNote = [failNote, 'unexpected: AU_RLONG_DIFF present in the live auspac (row''s premise false); '];
end

% ---- P5 UNIT BRIDGE, evaluated, never assumed ----
S_BRIDGE = 100;   % DERIVED (not typed inline in any formula below): CLAUDE.md's two unit classes
                  % -- s_gap is FRACTION-class (0.01 = 1pp log-dev); the rate/inflation terms
                  % (i_10y_eh, cp_gap, pi_c, ibar_us, ustp_gap, pi_us and their AUSPAC analogues
                  % AU_I10Y_GAP/AU_CP_GAP/AU_PI_C/AU_IBAR_US/AU_USTP_GAP/AU_PI_US_GAP) are
                  % PERCENT-class throughout on BOTH sides, and AUSPAC AU_S_GAP itself is
                  % PERCENT-class (100*log) -- m4_auspac_sgap_legs_probe.m's own T7 comment:
                  % "production s_gap is FRACTION; AUSPAC AU_S_GAP is PERCENT (100*log)". ONE
                  % gain, printed once, applied IDENTICALLY to all four cells below (P4).
au_s_rlong_bridge = alpha_s_rlong_v * S_BRIDGE;
frep('--- P5 UNIT BRIDGE, evaluated ---\n');
frep('  S_BRIDGE = %d (fraction->percent conversion; RATES/PRICES are percent-class on BOTH sides so no bridge is needed THERE -- only at the final leg, to compare against auspac AU_S_GAP)\n', S_BRIDGE);
frep('  au_s_rlong (CONSTRUCTED gain, NOT a compiled auspac parameter -- none exists post-revert) = alpha_s_rlong x S_BRIDGE = %.10f x %d = %+.10f\n\n', ...
    alpha_s_rlong_v, S_BRIDGE, au_s_rlong_bridge);
frep(['  P4 (gain MATCHED across the two models): BY CONSTRUCTION, not an empirical cross-model\n' ...
      '  match -- there is no independent auspac-side rlong coefficient to compare against (the\n' ...
      '  live auspac carries none). M4 (S1.-328) separately measured an 8.889 gain RATIO on the\n' ...
      '  now-reverted L35B leg; cited here only as background per the STAGE SPEC, NOT reused\n' ...
      '  numerically -- this row applies au_s_rlong_bridge IDENTICALLY to all four cells, so the\n' ...
      '  coefficient contributes exactly 0 to any auspac-production DIFFERENCE between cells.\n\n']);

% ================================================================================================
% MAIN LOOP -- one shock at a time
% ================================================================================================
S = shock_defs('equivalence');
IXt = readtable(fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'shock_index.csv'), 'TextType', 'string');

% ---- C-M10 dbase pre-flight (trap 63 idiom, m4_auspac's own C-M10), sentinels extended with this
% row's six constituents ----
c0dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
c0dts = c0dbase.dates;
c0sentinels = {'AU_S_GAP', 'AU_I10Y_GAP', 'AU_CP_GAP', 'AU_PI_C', 'AU_IBAR_US', 'AU_USTP_GAP', 'AU_PI_US_GAP'};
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
frep('--- C-M10: dbase integrity pre-flight (tail spread <= 1 quarter, trap 63 idiom) ---\n');
for c0k = 1:numel(c0sentinels)
    if isnan(c0lastIdx(c0k)), frep('  %-14s MISSING\n', c0sentinels{c0k});
    else, frep('  %-14s last non-NaN = %s (tail gap %d q)\n', c0sentinels{c0k}, char(c0dts(c0lastIdx(c0k))), c0tailGap(c0k)); end
end
if ~c0OK
    allctrl = false;
    failNote = [failNote, sprintf('C-M10 dbase truncated (missing=%s); ', strjoin(c0missing, ','))];
    frep('C-M10 FAIL -- ABORTING (trap 63: a full battery is now required)\n');
    fclose(fid);
    fprintf('m10_rlong_split_probe: report written to %s\n', reportPath);
    return
end
frep('C-M10 PASS\n\n');

T = 200;
[init, innov0, exon, last] = auspac_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
rs = (last+1):(last+T);
assert(options_.dynatol.f == 1e-9 && options_.dynatol.x == 1e-12 && options_.simul.maxit == 200, ...
    'm10_rlong_split_probe: canonical solver triple not asserted after auspac_baseline');

QS = [1 2 4 6 8 10 11 12 16 20 30 40];
HT = 200;
shockList = {'eps_ustar', 'eps_pop_bar'};
certQMap = containers.Map({'eps_ustar', 'eps_pop_bar'}, {10, 11});
lagv = @(v) [0; v(1:end-1)];
K_bracket = 4 + 1;   % 4 unit-weighted (coefficient 1) terms combined per half -- derived-floor idiom
nfloorBracket = max(2 * K_bracket * options_.dynatol.f, 1e-12);

for si = 1:numel(shockList)
    shName = shockList{si};
    qc = certQMap(shName);

    % ---- T1 (m4's own trap): PRIMARY-arm selection ----
    shidx = find(strcmp({S.cert}, shName) & [S.primary], 1);
    assert(~isempty(shidx), 'm10_rlong_split_probe: %s: no PRIMARY arm found in shock_defs(''equivalence'')', shName);
    sh = S(shidx);
    ixr = IXt(strcmp(IXt.shock, shName), :);
    target = ixr.target_size;

    [s1, allctrl, failNote] = cq_run_norm_arm(sh, target, innov0, exon, init, T, last, sim0, rs, frep, allctrl, failNote);
    if isempty(s1)
        allctrl = false;
        failNote = [failNote, sprintf('%s: liveness FAIL (arm skipped or base below 1e-12 floor); ', shName)]; %#ok<AGROW>
        continue
    end

    dv = @(nm) s1{nm}(rs).data(1:HT) - sim0{nm}(rs).data(1:HT);
    dv_I10Y    = dv('AU_I10Y_GAP');
    dv_CP      = dv('AU_CP_GAP');
    dv_PIC     = dv('AU_PI_C');
    dv_IBARUS  = dv('AU_IBAR_US');
    dv_USTPGAP = dv('AU_USTP_GAP');
    dv_PIUSGAP = dv('AU_PI_US_GAP');
    dv_PIBARUS = dv('AU_PIBAR_US');
    dv_SGAP    = dv('AU_S_GAP');

    % ---- US-half asserted (near-)identically 0 (C-M5 idiom, extended with AU_PIBAR_US) --
    % this is what LICENSES using AU_PI_US_GAP as AUSPAC stand-in for the full AU_PI_US
    % deviation (AU_PI_US = AU_PI_US_GAP + AU_PIBAR_US, consumption_joint.mod:2135): if
    % AU_PIBAR_US does not move on these AU-domestic shocks, dv(AU_PI_US) == dv(AU_PI_US_GAP)
    % exactly, and the spec's own constituent list (AU_PI_US_GAP, not AU_PI_US) is validated ----
    usHalfOK = max(abs(dv_IBARUS)) < 1e-10 && max(abs(dv_USTPGAP)) < 1e-10 && max(abs(dv_PIBARUS)) < 1e-10;
    if ~usHalfOK
        allctrl = false;
        failNote = [failNote, sprintf('%s: US-half NOT identically 0 (max|IBARUS|=%.3e max|USTPGAP|=%.3e max|PIBARUS|=%.3e); ', ...
            shName, max(abs(dv_IBARUS)), max(abs(dv_USTPGAP)), max(abs(dv_PIBARUS)))]; %#ok<AGROW>
    end
    frep('=== %s: US-half control (licenses AU_PI_US_GAP standing in for the full AU_PI_US deviation) ===\n', shName);
    frep('  max|dv AU_IBAR_US|=%.3e  max|dv AU_USTP_GAP|=%.3e  max|dv AU_PIBAR_US|=%.3e -- PASS=%d\n\n', ...
        max(abs(dv_IBARUS)), max(abs(dv_USTPGAP)), max(abs(dv_PIBARUS)), usHalfOK);

    RATES_auspac  = lagv(dv_I10Y) - lagv(dv_CP) - lagv(dv_IBARUS) - lagv(dv_USTPGAP);
    PRICES_auspac = -lagv(dv_PIC) + lagv(dv_PIUSGAP);
    bracket_auspac = RATES_auspac + PRICES_auspac;

    PS = PROD.(matlab.lang.makeValidName(shName));
    Pp = PS.P;
    RATES_prod_full  = lagv(Pp.i_10y_eh) - lagv(Pp.cp_gap) - lagv(Pp.ibar_us) - lagv(Pp.ustp_gap);
    PRICES_prod_full = -lagv(Pp.pi_c) + lagv(Pp.pi_us);
    bracket_prod_full = RATES_prod_full + PRICES_prod_full;
    % ---- P3: INTERNAL IDENTITY CONTROL (CAN FAIL) -- our RATES+PRICES split must reproduce the
    % SAME bracket production's own s_gap law computes, transcribed UNSPLIT here a second,
    % independent way (m4_prod_sgap_legs_probe.m's own bracket line) ----
    bracket_prod_direct_full = (lagv(Pp.i_10y_eh) - lagv(Pp.cp_gap) - lagv(Pp.pi_c)) ...
                              - (lagv(Pp.ibar_us) + lagv(Pp.ustp_gap) - lagv(Pp.pi_us));
    residP3 = max(abs(bracket_prod_full - bracket_prod_direct_full));
    p3ok = residP3 <= nfloorBracket;
    if ~p3ok
        allctrl = false;
        failNote = [failNote, sprintf('%s: P3 identity FAIL max|resid|=%.3e > floor %.3e; ', shName, residP3, nfloorBracket)]; %#ok<AGROW>
    end
    rlongLeg_prod_frac = -alpha_s_rlong_v * bracket_prod_full;   % production's OWN units (FRACTION-class s_gap leg)
    frep(['P3 ⚠ THIS IS AN INTERNAL REGROUPING IDENTITY, NOT AGREEMENT WITH THE SOLVED MODEL:\n' ...
          '  it regroups the SAME six lagged constituents two ways in this file, so it can only fail\n' ...
          '  on a transcription slip -- which is worth having, and is NOT evidence about production.\n']);
    frep('P3 (%s): RATES+PRICES split reproduces production''s own unsplit bracket -- max|resid| Q1..Q%d = %.3e (DERIVED floor %.3e = 2*K(%.4g)*dynatol.f) -- PASS=%d\n', ...
        shName, numel(bracket_prod_full), residP3, nfloorBracket, K_bracket, p3ok);
    frep('  production rlong leg (FRACTION-class, -alpha_s_rlong*bracket) @Q%d = %+.6e ; @Q8 = %+.6e\n\n', ...
        qc, rlongLeg_prod_frac(qc), rlongLeg_prod_frac(8));

    RATES_prod = RATES_prod_full(1:HT); PRICES_prod = PRICES_prod_full(1:HT); bracket_prod = bracket_prod_full(1:HT);

    % ---- the four cells, ALL at the SAME gain au_s_rlong_bridge ----
    cell_PROD    = -au_s_rlong_bridge * (RATES_prod + PRICES_prod);
    cell_AUSPAC    = -au_s_rlong_bridge * (RATES_auspac + PRICES_auspac);
    cell_XPRICES = -au_s_rlong_bridge * (RATES_prod + PRICES_auspac);
    cell_XRATES  = -au_s_rlong_bridge * (RATES_auspac + PRICES_prod);

    frep('=== %s: four cells (percent-class, comparable to auspac AU_S_GAP; au_s_rlong_bridge=%.6f) ===\n', shName, au_s_rlong_bridge);
    printQs = unique([QS, qc, 8], 'stable');
    for qi = 1:numel(printQs)
        q = printQs(qi); if q > HT, continue, end
        frep('  Q%-3d PROD %+.6e | AUSPAC %+.6e | X-PRICES %+.6e | X-RATES %+.6e\n', ...
            q, cell_PROD(q), cell_AUSPAC(q), cell_XPRICES(q), cell_XRATES(q));
    end
    frep('  cert quarter Q%d and Q8 values above; auspac AU_S_GAP itself @Q%d=%+.6e @Q8=%+.6e (context, not this row''s object)\n\n', ...
        qc, qc, dv_SGAP(qc), dv_SGAP(8));

    % ---- P1: which half carries AUSPAC-production DIFFERENCE in the rlong INPUT ----
    diffRATES   = RATES_auspac  - RATES_prod;
    diffPRICES  = PRICES_auspac - PRICES_prod;
    diffBracket = bracket_auspac - bracket_prod;
    diffCheck = max(abs(diffBracket - (diffRATES + diffPRICES)));
    pricesShare = 100 * diffPRICES(qc) / diffBracket(qc);
    ratesShare  = 100 * diffRATES(qc)  / diffBracket(qc);
    p1ok    = pricesShare > 50;
    p1rival = ratesShare > 50;
    frep('P1 (%s) @Q%d: rlong-input auspac-production DIFFERENCE (bracket) = %+.6e ; RATES share = %+.1f%% ; PRICES share = %+.1f%% (internal linearity check max|diffBracket-(RATES+PRICES)|=%.3e)\n', ...
        shName, qc, diffBracket(qc), ratesShare, pricesShare, diffCheck);
    frep('  P1 MET (PRICES > 50%%) = %d ; RIVAL MET (RATES > 50%%) = %d\n\n', p1ok, p1rival);

    % ---- P2: crossed cells, KILL CLAUSE EXPLICIT ----
    auspacSign = sign(cell_AUSPAC(qc));
    xpSign = sign(cell_XPRICES(qc));
    xrSign = sign(cell_XRATES(qc));
    matchXP = (xpSign == auspacSign) && (auspacSign ~= 0);
    matchXR = (xrSign == auspacSign) && (auspacSign ~= 0);
    if matchXP && matchXR
        p2verdict = 'INTERACTION -- BOTH crossed cells reproduce AUSPAC sign; NOT collapsed onto one conjunct (kill clause, P2)';
    elseif matchXP && ~matchXR
        p2verdict = 'PRICES conjunct sufficient (X-PRICES reproduces AUSPAC sign, X-RATES does not)';
    elseif ~matchXP && matchXR
        p2verdict = 'RATES conjunct sufficient (X-RATES reproduces AUSPAC sign, X-PRICES does not)';
    else
        p2verdict = 'NEITHER crossed cell reproduces AUSPAC sign -- construction WRONG, P1 VOID (kill clause, P2)';
        allctrl = false;
        failNote = [failNote, sprintf('%s: P2 kill clause fired (neither crossed cell reproduces AUSPAC sign); ', shName)]; %#ok<AGROW>
    end
    frep('P2 (%s) @Q%d: sign(AUSPAC)=%+d sign(X-PRICES)=%+d sign(X-RATES)=%+d -- %s\n', ...
        shName, qc, auspacSign, xpSign, xrSign, p2verdict);
    frep('  ⚠ ONE QUARTER IS NOT THE OBJECT -- see the WINDOW block below before reading the line above.\n\n');

    % ================================================================================================
    % ⭐⭐⭐ P2w / P1w -- THE WINDOW, ADDED 2026-09-07 ON THE ROW'S OWN VERIFIER READ.
    % The first run evaluated P1's shares and P2's sign triple at ONE hardcoded quarter (qc) and read
    % a verdict off it. That is the boundary-is-not-the-object trap: the verdict INVERTS inside the
    % window, and -- worse -- at qc the AUSPAC and PRODUCTION AGREE IN SIGN, so the sign flip this row
    % exists to attribute is NOT PRESENT where P2 was evaluated. The attribution question is only
    % well posed on the quarters where AUSPAC and production actually DISAGREE in sign, and those are
    % DERIVED here, never typed.
    % ================================================================================================
    % ⛔ THE WINDOW IS ITSELF A TYPED CONSTANT, AND THE SECOND VERIFIER READ CAUGHT IT: the flip
    % set is CENSORED at W, not exhausted by it (Q40 is IN the set on both shocks), so a tally
    % over one W is a count over an arbitrary truncation of an ongoing regime -- the struck
    % verdict's error one constant further out. So the tally is reported at SEVERAL windows and
    % the row may quote a direction ONLY if the direction is window-invariant.
    WSET = unique(min([40, 80, 160, numel(cell_AUSPAC)], numel(cell_AUSPAC)));
    dxpAll = zeros(size(WSET)); dxrAll = zeros(size(WSET));
    for iw = 1:numel(WSET)
    W = WSET(iw);
    qq = (1:W)';
    sT = sign(cell_AUSPAC(qq)); sP = sign(cell_PROD(qq));
    sXP = sign(cell_XPRICES(qq)); sXR = sign(cell_XRATES(qq));
    % a quarter counts as a FLIP quarter only if both sides are above the derived noise floor AND
    % their signs disagree -- a near-zero crossing is not a disagreement.
    % the cells carry the gain, so the bracket's floor must be scaled by it -- a floor derived
    % for one object and applied to another is a 2x-loose filter (immaterial here, but wrong).
    nfloorCell = nfloorBracket * abs(au_s_rlong_bridge);
    live = (abs(cell_AUSPAC(qq)) > nfloorCell) & (abs(cell_PROD(qq)) > nfloorCell);
    flipQ = qq(live & (sT ~= sP));
    frep('P2w (%s) THE WINDOW Q1..Q%d -- the attribution is only well posed where AUSPAC and PRODUCTION\n', shName, W);
    frep('  DISAGREE IN SIGN (derived, cell floor %.3e = bracket floor x |gain|; a near-zero crossing is not a disagreement):\n', nfloorCell);
    if isempty(flipQ)
        frep('  ⛔ NO flip quarter in the window -- this row cannot attribute a flip that is not here.\n\n');
    else
        mXP = sum(sXP(flipQ) == sT(flipQ)); mXR = sum(sXR(flipQ) == sT(flipQ));
        both = sum((sXP(flipQ) == sT(flipQ)) & (sXR(flipQ) == sT(flipQ)));
        neither = sum((sXP(flipQ) ~= sT(flipQ)) & (sXR(flipQ) ~= sT(flipQ)));
        frep('  flip quarters (%d): %s\n', numel(flipQ), strjoin(compose('Q%d', flipQ'), ' '));
        frep('  of those, X-PRICES reproduces AUSPAC sign in %d ; X-RATES in %d ; BOTH %d ; NEITHER %d\n', ...
             mXP, mXR, both, neither);
        % ⭐ THE DISCRIMINATING SUBSET IS THE OBJECT. A flip quarter where BOTH crossed cells
        % reproduce AUSPAC sign settles nothing -- it is the interaction case, quarter by
        % quarter. Only the quarters where exactly ONE cell matches can attribute, so they are
        % counted separately and the verdict is read off THEM, not off the raw match counts
        % (the first form of this rule required the loser to be exactly 0 and so labelled a
        % 31-vs-0 discriminating split "MIXED").
        discXP = sum((sXP(flipQ) == sT(flipQ)) & (sXR(flipQ) ~= sT(flipQ)));
        discXR = sum((sXR(flipQ) == sT(flipQ)) & (sXP(flipQ) ~= sT(flipQ)));
        dxpAll(iw) = discXP; dxrAll(iw) = discXR;
        frep('  ⚠ Q%d is IN the flip set: %d (if 1 the set is CENSORED at this window, not exhausted)\n', ...
             W, any(flipQ == W));
        frep('  DISCRIMINATING flip quarters (exactly one cell matches): X-PRICES only %d ; X-RATES only %d ; non-discriminating (both) %d\n', ...
             discXP, discXR, both);
        if discXP > 0 && discXR == 0
            frep('  ⇒ WHEREVER THE CELLS DISCRIMINATE ON A FLIP QUARTER, THE **PRICES** CONJUNCT IS THE SUFFICIENT ONE (%d-0).\n', discXP);
        elseif discXR > 0 && discXP == 0
            frep('  ⇒ WHEREVER THE CELLS DISCRIMINATE ON A FLIP QUARTER, THE **RATES** CONJUNCT IS THE SUFFICIENT ONE (0-%d).\n', discXR);
        elseif discXP == 0 && discXR == 0
            frep('  ⇒ THE CELLS NEVER DISCRIMINATE ON A FLIP QUARTER -- this design cannot attribute here.\n');
        else
            frep('  ⇒ THE DISCRIMINATING QUARTERS SPLIT %d (PRICES) to %d (RATES) -- reported as a split, NOT collapsed.\n', discXP, discXR);
        end
    end
    frep('  is qc=Q%d itself a flip quarter? %d  (if 0, the qc line above tests MAGNITUDE, not the flip)\n', ...
         qc, any(flipQ == qc));
    end   % WSET
    invOK = all((dxpAll > dxrAll) == (dxpAll(1) > dxrAll(1))) && all(dxpAll + dxrAll > 0);
    frep('  ⭐ WINDOW INVARIANCE (the row may quote a DIRECTION only if this holds):\n');
    for iw = 1:numel(WSET)
        frep('     W=%-4d  X-PRICES only %-3d  X-RATES only %-3d  -> %s\n', WSET(iw), dxpAll(iw), dxrAll(iw), ...
             ternstr(dxpAll(iw) > dxrAll(iw), 'PRICES', ternstr(dxrAll(iw) > dxpAll(iw), 'RATES', 'TIE')));
    end
    frep('     direction INVARIANT across %d windows: %d\n', numel(WSET), invOK);
    if ~invOK
        frep('     ⛔ NOT INVARIANT -- this row attributes NOTHING; the tally is a truncation artefact.\n');
    end
    frep('\n');
    qqF = (1:WSET(end))';
    shrP = 100 * diffPRICES(qqF) ./ diffBracket(qqF);
    liveF = (abs(cell_AUSPAC(qqF)) > nfloorBracket*abs(au_s_rlong_bridge)) & (abs(cell_PROD(qqF)) > nfloorBracket*abs(au_s_rlong_bridge));
    inv = qqF(liveF & (sign(shrP - 50) ~= sign(shrP(qc) - 50)));
    frep('  P1w: the PRICES share crosses the 50%% line inside the window -- quarters on the OTHER side\n');
    frep('       of it from qc: %s\n', strjoin(compose('Q%d', inv(1:min(12,numel(inv)))'), ' '));
    frep('       (shares at Q4/Q6/Q8/Q10/Q12: %+.1f%% %+.1f%% %+.1f%% %+.1f%% %+.1f%%)\n\n', ...
         shrP(4), shrP(6), shrP(8), shrP(10), shrP(12));
end

% ---- P6 SCOPE, END ----
[stH1, hashOut1] = system(sprintf('git -C %s hash-object auspac/model/consumption_joint.mod', repo));
hashAfter = strtrim(hashOut1);
[stS1, statusOut1] = system(sprintf('git -C %s status --porcelain -- archive/', repo));
statusAfter = strtrim(statusOut1);
scopeAfterOK = (stH1 == 0) && (stS1 == 0) && strncmp(hashAfter, SHIPPED_HASH12, numel(SHIPPED_HASH12)) && isempty(statusAfter);
hashStableOK = strcmp(hashBefore, hashAfter);
p6ok = scopeBeforeOK && scopeAfterOK && hashStableOK;
if ~p6ok
    allctrl = false;
    failNote = [failNote, sprintf('P6 SCOPE FAIL (before=%d after=%d hashStable=%d); ', scopeBeforeOK, scopeAfterOK, hashStableOK)];
end
frep('--- P6 SCOPE, measured at END ---\n');
frep('  git hash-object auspac/model/consumption_joint.mod = %s (expect prefix %s and == START''s %s) -- PASS=%d\n', ...
    hashAfter, SHIPPED_HASH12, hashBefore, strncmp(hashAfter, SHIPPED_HASH12, numel(SHIPPED_HASH12)) && hashStableOK);
frep('  git status --porcelain -- archive/ : "%s" (expect empty) -- PASS=%d\n', statusAfter, isempty(statusAfter));
frep('  P6 overall PASS=%d (before=%d after=%d hashStable=%d)\n\n', p6ok, scopeBeforeOK, scopeAfterOK, hashStableOK);

if allctrl
    frep('M10: MEASURED -- see P1-P6 blocks above per shock (eps_ustar @Q10, eps_pop_bar @Q11); scope unchanged START==END\n');
else
    frep('M10: FAIL -- %s\n', failNote);
end
fclose(fid);
fprintf('m10_rlong_split_probe: report written to %s\n', reportPath);
type(reportPath);


% ================================================================================================
function o = ternstr(c, a, b)
%TERNSTR pick a string by a condition (row M10's window-invariance table).
o = b; if c, o = a; end
end

% LOCAL FUNCTIONS (a script's local functions must follow all executable statements)
% ================================================================================================
function [s1, allctrl, failNote] = cq_run_norm_arm(sh, target, innov0, exon, init, T, last, sim0, rs, frep, allctrl, failNote)
% cq_run_norm_arm -- equivalence_battery.m:110-155's own two-pass-then-iterate normalisation,
% COPIED VERBATIM from m4_auspac_sgap_legs_probe.m (no anchor of this row touches it; REUSE, DO
% NOT REINVENT).
p1 = 1.0; s1p = [];
while true
    try
        [s1try, ~] = shock_run_arm(sh, p1, innov0, exon, init, T, last);
        if all(isfinite(s1try.AU_YER(rs).data)), s1p = s1try; break; end
    catch
    end
    p1 = p1 / 100;
    if p1 < 1e-8
        frep('  %s: PASS-1 PROBE FAILED at every scale down to 1e-8\n', sh.cert);
        break
    end
end
if isempty(s1p)
    allctrl = false; failNote = [failNote, sprintf('%s: no finite pass-1 run; ', sh.cert)];
    s1 = [];
    return
end
s1 = s1p;
if p1 ~= 1.0
    frep('  %s: pass-1 probe scale STEPPED DOWN to %.0e (P66)\n', sh.cert, p1);
end
b1v = shock_base_of(sh.base_kind, s1, sim0, rs, last) / p1;
if abs(b1v) < 1e-12
    allctrl = false; failNote = [failNote, sprintf('%s: normalisation base %.3e below the 1e-12 floor; ', sh.cert, b1v)];
    s1 = [];
    return
end
scale = target / b1v; npass = 1; b2v = b1v;
while true
    [s1, dbg] = shock_run_arm(sh, scale, innov0, exon, init, T, last);
    b2v = shock_base_of(sh.base_kind, s1, sim0, rs, last); npass = npass + 1;
    normerr = abs(b2v - target) / abs(target);
    frep('  %s normalisation pass %d: scale %+.6g -> achieved %+.6g (err %.3f %%)\n', sh.cert, npass, scale, b2v, 100*normerr);
    if normerr < 0.01 || npass >= 4, break, end
    scale = scale * target / b2v;
end
frep('  %s normalisation: base(pass1) %+.6g ; final err %.3f %% (K3 wall 1 %%: %s) ; %s\n\n', ...
    sh.cert, b1v, 100*normerr, string(normerr < 0.01), dbg);
if normerr >= 0.01
    allctrl = false; failNote = [failNote, sprintf('%s: normalisation error >= 1%%; ', sh.cert)]; %#ok<AGROW>
end
end
