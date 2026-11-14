% m5_auspac_cpi_perm_probe -- LADDER ROW M5, a PARKED-PHASE MEASUREMENT. Tag M5A. PART (b): the
% AUSPAC's AU_PI_C / AU_PI_AU decomposition on eps_ustar/eps_pop_bar, ONE probe file run under
% FOUR ARMS ('S' shipped | 'L' L35B scratch | 'CF0' counterfactual null | 'CF1' counterfactual
% leg live), selected by the caller setting `m5Arm` BEFORE invoking this script by name (a
% SCRIPT, matching shock_battery.m's/m4_auspac_sgap_legs_probe.m's own contract exactly).
%
% STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_M5_TWIN_CPI_PERMANENT.md Sec1 PART(b).
% TEMPLATE: auspac/probes/m4_auspac_sgap_legs_probe.m (T1 PRIMARY-arm fix, T3/T4/T5 quarters,
% the two-pass normaliser cq_run_norm_arm/cq_parse_labeled_line, C-M7/C-M8/C-M9/C-M10 idioms).
%
% ⚠ FILING CORRECTION (spec header, repeated here because it governs this file's own design):
% the model state MOVED mid-week (battery L37C, row 4a-B3, regenerated consumption_joint.mod);
% this probe NEVER assumes LAND or REVERT. Every arm PRINTS its compiled AU_PI_C/AU_PI_AU/
% AU_PRICE_PAC/AU_WAGE_PC/AU_PV_U/AU_RLONG_DIFF equations VERBATIM (C-M7) and the shipped hash
% (C-M8), and ARM S's C-M1 reproduction targets are RE-READ from the CURRENT
% auspac/parity/equivalence_legs.csv at run time, never typed from the (now stale) spec text.
% ARM S was ALSO found (2026-09-06, at build time) to carry NO au_s_rlong leg and to read
% AU_S_GAP's UIP term directly off AU_I10Y_GAP (not AU_PV_I_UIP) -- the pre-3.1/3.2/3.3 form --
% so AU_S_GAP's own C-M2 identity is built in TWO leg-list branches, selected by `hasRlong`
% (a control that FAILS LOUDLY if the expected terms are not found, never a silent mismeasure):
% ARM S = 5-leg (rho/uip-on-I10Y/tot/pi_dom/pi_for, no rlong); ARM L/CF = 6-leg exactly as M4's
% template (uip-on-100*AU_PV_I_UIP, au_s_rlong present) -- ARM L/CF are built from the FIXED
% snapshot_pre_3_1_3_2_3_3 + the two apply_* scripts (m4_scratch_build.sh), a reproducible
% historical state, not this week's moving shipped tree.
%
% ARM DISPATCH (m5Arm, set by the runner):
%   'S'   -- the REAL repo's shipped auspac, compiled in place, NO EDIT.
%   'L'   -- a scratch rebuilt to L35B (research/model_build/dd_twin_port/ecb_ladder_2026-09-02/m4_scratch_build.sh).
%   'CF0' -- a SECOND scratch (never ARM L's own tree), au_pc_ecm edits applied
%            (apply_m5_cf.py) then FORCED TO 0 after set_param_value -- the null control.
%   'CF1' -- the same CF scratch, au_pc_ecm = pprod('b_ECM_pc') (live). MUST run AFTER CF0 has
%            written and CLOSED its section of the report (this probe re-reads that section for
%            C-M4/P6/P7, since CF0 and CF1 have no other channel to compare against each other).
%
% LEVEL 1 (AU_PI_C, all arms). ARMs S/L carry NO CPI-level ECM (au_pc_ecm absent, C-M7 asserts
%   count==0) -> m3_propagate_filter(f, 1-au_pc_rho, 0, 1) per source (VA=100*dlog(AU_PQ_NM)
%   scaled, AU_PI_G, AU_PI_M, GST, res_AU_PI_C), EXACTLY the algebra m3_propagate_filter's own
%   header proves. ARM CF carries the leg (au_pc_ecm count==1, value 0 in CF0 / live in CF1) ->
%   m5_two_state_pc_filter (the two-state generalisation), state pair (AU_PI_C, AU_P_C_L) --
%   AU_P_C_L ALREADY has its own live Dynare equation (prices.mod:1231, production's
%   p_C_level term for term) in EVERY arm, so it is always readable via dv(); only the ECM's
%   READ of it is new (E1). ARM CF0's au_pc_ecm forced to 0 collapses this to the SAME algebra
%   as ARMs S/L (C-M4, the null).
% LEVEL 2 (100*dlog(AU_PQ_NM), all arms): m3_propagate_filter(f, au_ecm_pac_pq, au_pq_pac_L1, 1)
%   in FRACTION units (the *100 bridge applied only when PRINTING), sources AU_PQ_TARGET(-1),
%   the ULC/RER/YGAP/UCK legs, res_AU_PQ_NM, and pac_expectation(pac_pq) recovered as an EXACT
%   ACCOUNTING RESIDUAL (spec's own [accounting] licence -- the Dynare PAC macro's own aux
%   variable name is not grepped for; totalForcing(t) = actualD(t) + au_ecm_pac_pq*y(t-1) -
%   au_pq_pac_L1*actualD(t-1), pacExp(t) = totalForcing(t) minus every OTHER named leg at t).
% LEVEL 3 (AU_PIW_GAP's own AU_PV_U terms, print only): the compiled AU_PV_U block text (C-M7)
%   plus the AU_U_GAP(-1) and AU_S_GAP(-1)/100 coefficients recovered by a NARROW regex over
%   that text (two named substrings only, not a general expression parser) and dv @Q6/Q8.
%
% CWD CONTRACT: a SCRIPT, matching shock_battery.m's own contract exactly -- runs with
% CWD = <arm root>/auspac/model and M_/oo_/options_ ALREADY COMPILED by the runner. Re-asserts
% the solver triple immediately after the runner's compile. Local functions follow all
% executable statements.
%
%   $AUSPAC_MATLAB -batch "m5Arm='S'; run('.../run_m5_auspac_cpi_perm_probe.m')"

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), ...
    'm5_auspac_cpi_perm_probe: CWD must be auspac/model (run via run_m5_auspac_cpi_perm_probe.m)');
assert(exist('m5Arm', 'var') == 1 && ismember(m5Arm, {'S', 'L', 'CF0', 'CF1'}), ...
    'm5_auspac_cpi_perm_probe: m5Arm must be set to one of S/L/CF0/CF1 before this script runs');

root = fileparts(pwd);                                 % <arm root>/auspac (self-resolved)
repo = fileparts(root);                                % <arm root> (real repo for ARM S; a
                                                        % scratch for ARM L/CF, where research/
                                                        % archive/data/documentation are symlinked)
isCF = ismember(m5Arm, {'CF0', 'CF1'});
hasRlong = ismember(m5Arm, {'L', 'CF0', 'CF1'});   % ARM S carries no row-3.3 leg (measured at build time)

addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
REAL_REPO = auspac_paths('root');   % ALWAYS the real repo -- never edited by this probe

switch m5Arm
    case 'S'
        reportPath = fullfile(REAL_REPO, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'm5_twin_cpi_perm_report_M5A_SHIPPED.txt');
        openMode = 'w';
    case 'L'
        reportPath = fullfile(REAL_REPO, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'm5_twin_cpi_perm_report_M5A_L35B.txt');
        openMode = 'w';
    otherwise
        reportPath = fullfile(REAL_REPO, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'm5_twin_cpi_ecm_cf_report_M5A.txt');
        openMode = 'w'; if strcmp(m5Arm, 'CF1'), openMode = 'a'; end   % CF0 then CF1, ONE file, sectioned
end

% ---- CF1 re-reads CF0's already-written, already-closed section of the SAME report file for
% C-M4/P6/P7 (CF0 and CF1 have no other channel to compare against each other) ----
cf0Snapshot = containers.Map('KeyType', 'char', 'ValueType', 'any');
if strcmp(m5Arm, 'CF1')
    assert(isfile(reportPath), 'm5_auspac: ARM CF1 requires ARM CF0''s report to already exist at %s', reportPath);
    cf0Txt = fileread(reportPath);
    cf0Lines = regexp(cf0Txt, 'CF0-SUMMARY (\w+) (\w+) ([+-]?\d+\.?\d*[eE][+-]?\d+)', 'tokens');
    for kk = 1:numel(cf0Lines)
        cf0Snapshot([cf0Lines{kk}{1} '_' cf0Lines{kk}{2}]) = str2double(cf0Lines{kk}{3});
    end
end

global M_ options_ %#ok<TLEV>
cqStamp = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
cqfid = fopen(reportPath, openMode);
cqrep = @(varargin) fprintf(cqfid, varargin{:}) + fprintf(varargin{:});
cqrep('\n=== M5 AUSPAC CPI PERM PROBE -- ARM %s (run stamp %s) ===\n', m5Arm, cqStamp);
cqrep('STAGE_SPEC_M5_TWIN_CPI_PERMANENT.md Sec1 PART(b) | arm root = %s\n\n', root);

% ---- SELF-TEST of m3_propagate_filter: with b0=1-rho, b1=0, denom=1 the single-state filter
% must reproduce y_t = rho*y_{t-1} + f_t on a synthetic path, to 1e-14, before any model object
% is touched ----
addpath(fullfile(root, 'probes'));
rng(20260906); Hs = 50; fSelf = randn(Hs, 1); rhoSelf = 0.6609;
ySelf = m3_propagate_filter(fSelf, 1 - rhoSelf, 0, 1);
yRef = zeros(Hs, 1); yRef(1) = fSelf(1);   % run-1 fix: the initial value must precede the loop (it was assigned AFTER it, so t=2 read 0)
for t = 2:Hs, yRef(t) = rhoSelf*yRef(t-1) + fSelf(t); end
selfTestErr = max(abs(ySelf - yRef));
selfTestOK = selfTestErr < 1e-14;
cqrep('SELF-TEST (m3_propagate_filter, b0=1-rho b1=0 denom=1, y_t=rho*y_{t-1}+f_t, synthetic H=%d): max|err|=%.3e -- PASS=%d\n', ...
    Hs, selfTestErr, selfTestOK);

% ---- SELF-TEST of m5_two_state_pc_filter: bECM=0 must collapse to the SAME single-state
% algebra as m3_propagate_filter's own self-test ----
[picSelf, ~] = m5_two_state_pc_filter(fSelf, zeros(Hs,1), rhoSelf, 0);
selfTest2Err = max(abs(picSelf - yRef));
selfTest2OK = selfTest2Err < 1e-14;
cqrep('SELF-TEST (m5_two_state_pc_filter, bECM=0 collapse): max|err|=%.3e -- PASS=%d\n\n', selfTest2Err, selfTest2OK);

options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;   % C-M9 (1 of 2)
cqrep('C-M9 (1 of 2) solver triple re-asserted post-compile: dynatol.f=%.3e dynatol.x=%.3e simul.maxit=%d\n', ...
    options_.dynatol.f, options_.dynatol.x, options_.simul.maxit);
cqrep('auspac recompiled OK (by the runner): endo %d | exo %d | param %d\n\n', ...
    M_.endo_nbr, M_.exo_nbr, numel(M_.param_names));

allctrl = selfTestOK && selfTest2OK; failNote = '';
if ~allctrl, failNote = 'SELF-TEST(S) FAILED; '; end
QS = [1 2 4 6 8 10 11 12 16 20 30 40 100 200];

% ---- C-M8 SCOPE, measured at START: the REAL repo's shipped tree. PRINTS the hash and asserts
% START==END; does NOT assert a literal hash prefix (spec's own filing correction) ----
[stHB0, hashOutB0] = system(sprintf('git -C %s hash-object auspac/model/consumption_joint.mod', REAL_REPO));
realHashBefore = strtrim(hashOutB0);
[stSB0, statusOutB0] = system(sprintf('git -C %s status --porcelain', REAL_REPO));
linesBefore = strsplit(statusOutB0, newline);
linesBefore = linesBefore(~cellfun(@isempty, linesBefore));
nonQQBefore = linesBefore(~cellfun(@(l) numel(l) >= 2 && strcmp(l(1:2), '??'), linesBefore));
scopeBeforeOK = (stHB0 == 0) && (stSB0 == 0) && ~isempty(realHashBefore);
cqrep('--- C-M8 SCOPE (REAL repo %s), measured at START -- HASH PRINTED, no literal prefix asserted ---\n', REAL_REPO);
cqrep('  hash-object auspac/model/consumption_joint.mod = %s\n', realHashBefore);
cqrep('  git status --porcelain: %d non-empty line(s), %d non-`??` (DISCLOSED; START==END asserted at END)\n', numel(linesBefore), numel(nonQQBefore));
for kk = 1:numel(nonQQBefore), cqrep('    %s\n', nonQQBefore{kk}); end
cqrep('\n');
if ~scopeBeforeOK
    allctrl = false;
    failNote = [failNote, 'C-M8 FAIL at START (could not read real repo hash/status); '];
end

addpath(fullfile(root, 'parity'));
addpath(root);   % pval.m, pnames.m

try
    % ---- C-M10: dbase integrity pre-flight ----
    c0dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
    c0dts = c0dbase.dates;
    c0sentinels = {'AU_PI_C', 'AU_PI_AU', 'AU_PQ_NM', 'AU_P_QNM_L', 'AU_P_M_NE_L', ...
                   'AU_P_C_L', 'AU_PIW_GAP', 'AU_U_GAP'};
    % run-1 amendment (orchestrator, 2026-09-06): AU_PV_U exists ONLY on the post-4a-B3 wage block
    % (ARM S after L37C); ARM L/CF carry the pre-4a-B3 block (au_w_slack*AU_U_GAP(-1)) by the
    % scratch-state note. It is a sentinel only where the compiled model declares it.
    hasPVU = ismember('AU_PV_U', c0dbase.name);
    if hasPVU, c0sentinels{end+1} = 'AU_PV_U'; end
    if isCF, c0sentinels{end+1} = 'AU_P_C_STAR_L'; end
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
    cqrep('--- C-M10: dbase integrity pre-flight (tail spread <= 1 quarter) ---\n');
    for c0k = 1:numel(c0sentinels)
        if isnan(c0lastIdx(c0k)), cqrep('  %-14s MISSING\n', c0sentinels{c0k});
        else, cqrep('  %-14s last non-NaN = %s (tail gap %d q)\n', c0sentinels{c0k}, char(c0dts(c0lastIdx(c0k))), c0tailGap(c0k)); end
    end
    if ~c0OK
        allctrl = false;
        failNote = [failNote, sprintf('C-M10 dbase truncated (missing=%s); ', strjoin(c0missing, ','))];
        error('m5_auspac_cpi_perm_probe: C-M10: FAIL -- dbase truncated');
    end
    cqrep('C-M10 PASS\n\n');

    T = 200;
    [init, innov0, exon, last, bdesc] = auspac_baseline(T); %#ok<ASGLU>
    sim0 = simul_backward_model(init, T, innov0);
    rs = (last+1):(last+T);
    assert(options_.dynatol.f == 1e-9 && options_.dynatol.x == 1e-12 && options_.simul.maxit == 200, ...
        'm5_auspac: C-M9 (2 of 2): canonical solver triple not asserted after auspac compile/baseline');
    cqrep('C-M9 (2 of 2) solver triple re-asserted after auspac_baseline: PASS\n\n');

    S = shock_defs('equivalence');
    IX = readtable(fullfile(REAL_REPO, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'shock_index.csv'), 'TextType', 'string');

    % ---- C-M7: compiled equation scan, VERBATIM, every arm ----
    modTxt = fileread('consumption_joint.mod');
    picBlock   = regexp(modTxt, "name='AU_PI_C'\][\s\S]*?res_AU_PI_C;", 'match', 'once');
    piauBlock  = regexp(modTxt, "name='AU_PI_AU'\][^\n]*\n[^\n]*;", 'match', 'once');
    % run-1 amendment: build_joint names the pQ PAC host by its LHS variable, [name='AU_PQ_NM']
    % (consumption_joint.mod:2260), not by the block's AU_PRICE_PAC label.
    pacBlock   = regexp(modTxt, "name='AU_PQ_NM'\][\s\S]*?res_AU_PQ_NM;", 'match', 'once');
    wageBlock  = regexp(modTxt, "name='AU_W'\][\s\S]*?res_AU_W;", 'match', 'once');   % run-3 amendment: the joint model tags the wage host by its LHS, [name='AU_W'] (:2428)
    pvuBlock   = regexp(modTxt, "name='AU_PV_U'\][\s\S]*?;", 'match', 'once');
    rlongBlock = regexp(modTxt, "name='AU_RLONG_DIFF'\][\s\S]*?;", 'match', 'once');
    assert(~isempty(picBlock),  'm5_auspac: C-M7: FAIL -- AU_PI_C not found');
    assert(~isempty(pacBlock),  'm5_auspac: C-M7: FAIL -- AU_PRICE_PAC not found');
    assert(~isempty(wageBlock), 'm5_auspac: C-M7: FAIL -- AU_WAGE_PC not found');
    assert(~isempty(pvuBlock) || ~hasPVU,  'm5_auspac: C-M7: FAIL -- AU_PV_U declared but its equation not found');
    if ~hasPVU, pvuBlock = '(no AU_PV_U on this arm: pre-4a-B3 wage block, au_w_slack*AU_U_GAP(-1) -- see the wage block below)'; end
    if hasRlong
        assert(~isempty(rlongBlock), 'm5_auspac: C-M7: FAIL -- AU_RLONG_DIFF expected (arm %s) but not found', m5Arm);
    end
    cqrep('--- C-M7 compiled AU_PI_C, VERBATIM ---\n%s\n\n', picBlock);
    cqrep('--- C-M7 compiled AU_PI_AU, VERBATIM ---\n%s\n\n', piauBlock);
    cqrep('--- C-M7 compiled AU_PRICE_PAC, VERBATIM ---\n%s\n\n', pacBlock);
    cqrep('--- C-M7 compiled AU_WAGE_PC, VERBATIM ---\n%s\n\n', wageBlock);
    cqrep('--- C-M7 compiled AU_PV_U, VERBATIM ---\n%s\n\n', pvuBlock);
    if ~isempty(rlongBlock)
        cqrep('--- C-M7 compiled AU_RLONG_DIFF, VERBATIM ---\n%s\n\n', rlongBlock);
    else
        cqrep('--- C-M7: AU_RLONG_DIFF ABSENT in this arm''s compiled model (disclosed) ---\n\n');
    end

    ecmCount = numel(regexp(picBlock, '\<au_pc_ecm\>', 'match'));
    ecmExpected = double(isCF);
    ecmOK = (ecmCount == ecmExpected);
    if ~ecmOK
        allctrl = false;
        failNote = [failNote, sprintf('C-M7 au_pc_ecm count=%d, expected %d for arm %s; ', ecmCount, ecmExpected, m5Arm)];
    end
    cqrep('C-M7: au_pc_ecm occurs %d times in the compiled AU_PI_C block (expect %d for arm %s) -- PASS=%d\n\n', ...
        ecmCount, ecmExpected, m5Arm, ecmOK);

    au_pc_rho = pval('au_pc_rho'); au_pc_omega = pval('au_pc_omega');
    au_pc_w_nm = pval('au_pc_w_nm'); au_pc_w_nmk = pval('au_pc_w_nmk'); au_pc_gst = pval('au_pc_gst');
    au_piss_au = pval('au_piss_au');
    au_ecm_pac_pq = pval('au_ecm_pac_pq'); au_pq_pac_L1 = pval('au_pq_pac_L1');
    au_pq_ulc_sr = pval('au_pq_ulc_sr'); au_pq_rer = pval('au_pq_rer');
    au_pq_ygap_sr = pval('au_pq_ygap_sr'); au_pq_uck_sr = pval('au_pq_uck_sr');
    au_pc_ecm = 0;
    if isCF, au_pc_ecm = pval('au_pc_ecm'); end
    cqrep('compiled coefficients (pval, never typed): au_pc_rho=%.10f au_pc_omega=%.10f au_pc_w_nm=%.10f au_pc_w_nmk=%.10f au_pc_gst=%.10f au_piss_au=%.10f\n', ...
        au_pc_rho, au_pc_omega, au_pc_w_nm, au_pc_w_nmk, au_pc_gst, au_piss_au);
    cqrep('  au_ecm_pac_pq=%.10f au_pq_pac_L1=%.10f au_pq_ulc_sr=%.10f au_pq_rer=%.10f au_pq_ygap_sr=%.10f au_pq_uck_sr=%.10f au_pc_ecm=%.10f (N/A=0 unless CF)\n\n', ...
        au_ecm_pac_pq, au_pq_pac_L1, au_pq_ulc_sr, au_pq_rer, au_pq_ygap_sr, au_pq_uck_sr, au_pc_ecm);

    if strcmp(m5Arm, 'CF0')
        assert(abs(au_pc_ecm) < 1e-14, 'm5_auspac: ARM CF0 must force au_pc_ecm to 0 (found %.6e)', au_pc_ecm);
    elseif strcmp(m5Arm, 'CF1')
        assert(au_pc_ecm > 0, 'm5_auspac: ARM CF1 must carry au_pc_ecm = pprod(''b_ECM_pc'') > 0 (found %.6e)', au_pc_ecm);
    end

    % ---- DERIVED floors ----
    K_pic = au_pc_rho + (1 - au_pc_rho)*((1 - au_pc_omega)*(100*au_pc_w_nm + au_pc_w_nmk) + au_pc_omega) + 100*au_pc_gst + 1 + isCF*(2*abs(au_pc_ecm)+1);
    nfloorPic = max(2*K_pic*options_.dynatol.f, 1e-12);
    K_pac = abs(au_ecm_pac_pq) + abs(au_pq_pac_L1) + abs(au_pq_ulc_sr) + abs(au_pq_rer) + abs(au_pq_ygap_sr) + abs(au_pq_uck_sr) + 1;
    nfloorPac = max(2*K_pac*options_.dynatol.f, 1e-12);
    K_rlong = 7; nfloorRlong = max(2*K_rlong*options_.dynatol.f, 1e-12);
    K_sgap = 10.625; nfloorSgap = max(2*K_sgap*options_.dynatol.f, 1e-12);
    K_cum1 = au_pc_rho + 1 + isCF*(2*abs(au_pc_ecm)+1);
    % run-5 amendment (orchestrator, 2026-09-06): C-M3 sums per-source paths propagated by the EXACT
    % recursion and compares them to the SIMULATED dv path, which satisfies the equation only to
    % C-M2's per-period residual (2.2e-08 measured, floor nfloorPic). The recursion carries that
    % residual forward geometrically, so the superposition floor is the identity floor summed through
    % the AR: nfloorPic/(1-rho) (CF: the two-state operator's dominant root, bounded by the same
    % 1/(1-rho)). K_cum1*2*dynatol.f (M4's idiom) was the floor for a SUM OF SIMULATED SERIES, a
    % different object. Derived, not tuned: 4.875e-08/0.3391 = 1.44e-07 against a measured 3.09e-08.
    nfloorCum1 = max(nfloorPic/(1 - au_pc_rho), 1e-12);
    cqrep('DERIVED floors: K_pic=%.6f->%.3e | K_pac=%.6f->%.3e | K_rlong=%.6f->%.3e | K_sgap=%.6f->%.3e | K_cum1=%.6f->%.3e\n\n', ...
        K_pic, nfloorPic, K_pac, nfloorPac, K_rlong, nfloorRlong, K_sgap, nfloorSgap, K_cum1, nfloorCum1);

    HT = 200;
    shockList = {'eps_ustar', 'eps_pop_bar'};
    certQ = containers.Map({'eps_ustar', 'eps_pop_bar'}, {10, 11});

    certVal = containers.Map('KeyType', 'char', 'ValueType', 'double');
    for si0 = 1:numel(shockList)
        shN0 = shockList{si0}; qc0 = certQ(shN0);
        CT0 = readtable(fullfile(REAL_REPO, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', [shN0 '.csv']));
        certRow0 = CT0(CT0.regime == 0 & CT0.quarter == qc0, :);
        certVal(shN0) = certRow0.real_exchange_rate_pct;
    end

    % ---- C-M1: ARM S RE-READ from LIVE equivalence_legs.csv (never typed, this week's model
    % moved); ARM L quoted from the FROZEN L35B archive (a reproducible historical state) ----
    cm1_cpi = containers.Map('KeyType', 'char', 'ValueType', 'double');
    cm1_q   = containers.Map('KeyType', 'char', 'ValueType', 'double');   % run-7 amendment
    cm1_rer = containers.Map('KeyType', 'char', 'ValueType', 'double');
    if strcmp(m5Arm, 'S')
        eqLines = strsplit(fileread(fullfile(REAL_REPO, 'auspac', 'parity', 'equivalence_legs.csv')), newline);
        for shN0 = shockList
            hitCpi = eqLines(startsWith(eqLines, [shN0{1} ',cpi_inflation_qtr_pp,']));
            assert(numel(hitCpi) == 1, 'm5_auspac: C-M1 live row count for %s/cpi = %d', shN0{1}, numel(hitCpi));
            fCpi = split(hitCpi{1}, ','); cm1_cpi(shN0{1}) = str2double(fCpi{5}); cm1_q(shN0{1}) = str2double(fCpi{6});   % run-7 amendment: the csv's auspac value sits at ITS OWN argmax quarter (field 6), not at cert_q
        end
        cqrep('C-M1 (ARM S, RE-READ LIVE, never typed): eps_ustar cpi=%.15f ; eps_pop_bar cpi=%.15f\n\n', cm1_cpi('eps_ustar'), cm1_cpi('eps_pop_bar'));
    elseif strcmp(m5Arm, 'L')
        cm1_rer('eps_ustar') = -0.522801786881509; cm1_rer('eps_pop_bar') = -0.507922319648963;   % @Q8, frozen L35B archive
        cqrep('C-M1 (ARM L, quoted from the FROZEN L35B archive): AU_S_GAP+AU_S_BAR@Q8 eps_ustar=%.15f eps_pop_bar=%.15f\n\n', cm1_rer('eps_ustar'), cm1_rer('eps_pop_bar'));
    end

    for si = 1:numel(shockList)
        shName = shockList{si};
        shidx = find(strcmp({S.cert}, shName) & [S.primary], 1);   % T1, MANDATORY (C-M0)
        assert(~isempty(shidx), 'm5_auspac: %s: no PRIMARY arm found in shock_defs(''equivalence'')', shName);
        sh = S(shidx);
        ixr = IX(strcmp(IX.shock, shName), :); target = ixr.target_size;

        [s1, allctrl, failNote] = cq_run_norm_arm(sh, target, innov0, exon, init, T, last, sim0, rs, cqrep, allctrl, failNote);
        if isempty(s1)
            allctrl = false;
            failNote = [failNote, sprintf('%s: C-M0 liveness FAIL; ', shName)]; %#ok<AGROW>
            continue
        end

        dv = @(nm) s1{nm}(rs).data(1:HT) - sim0{nm}(rs).data(1:HT);
        lagv = @(v) [0; v(1:end-1)];
        qc = certQ(shName);

        dv_PIC = dv('AU_PI_C'); dv_PIAU = dv('AU_PI_AU'); dv_PCL = dv('AU_P_C_L');
        dv_PIBAR = dv('AU_PIBAR'); dv_PIG = dv('AU_PI_G'); dv_PIM = dv('AU_PI_M');
        dv_GST = dv('AU_TAU_GST_GAP'); dv_RESPIC = dv('res_AU_PI_C');

        % ---- log(AU_PQ_NM) deviation log-diff, using the pre-shock index `last` as t=0 ----
        % run-4 amendment (orchestrator): `last` is a dates object, not an integer index -- slice the
        % dseries by DATES (last:last+HT, HT+1 points) and difference the logs; the M4 probe's rs idiom.
        pq1 = log(s1{'AU_PQ_NM'}(last:(last+HT)).data);
        pq0 = log(sim0{'AU_PQ_NM'}(last:(last+HT)).data);
        dlogPQNM_dev = diff(pq1) - diff(pq0);   % HT x 1, t = 1..HT relative to the pre-shock quarter

        % ---- LEVEL 1: the six/seven source terms (VA, PIG, PIMNE, GST, RES, [ECMSTAR, PIBAR if CF]) ----
        f_VA = (1 - au_pc_rho)*(1 - au_pc_omega)*au_pc_w_nm*100*dlogPQNM_dev;
        f_PIG = (1 - au_pc_rho)*(1 - au_pc_omega)*au_pc_w_nmk*dv_PIG;
        f_PIMNE = (1 - au_pc_rho)*au_pc_omega*dv_PIM;
        f_GST = au_pc_gst*100*dv_GST;   % ROW FC3: the law's visible *100 on the FRACTION GST gap
        f_RES1 = dv_RESPIC;

        if isCF
            dv_PCSTARL = dv('AU_P_C_STAR_L');
            f_ECMSTAR = au_pc_ecm * lagv(dv_PCSTARL);
            g_PIBAR = -dv_PIBAR;
            [pic_VA, ~]      = m5_two_state_pc_filter(f_VA,      zeros(HT,1), au_pc_rho, au_pc_ecm);
            [pic_PIG, ~]     = m5_two_state_pc_filter(f_PIG,     zeros(HT,1), au_pc_rho, au_pc_ecm);
            [pic_PIMNE, ~]   = m5_two_state_pc_filter(f_PIMNE,   zeros(HT,1), au_pc_rho, au_pc_ecm);
            [pic_GST, ~]     = m5_two_state_pc_filter(f_GST,     zeros(HT,1), au_pc_rho, au_pc_ecm);
            [pic_RES1, ~]    = m5_two_state_pc_filter(f_RES1,    zeros(HT,1), au_pc_rho, au_pc_ecm);
            [pic_ECMSTAR, ~] = m5_two_state_pc_filter(f_ECMSTAR, zeros(HT,1), au_pc_rho, au_pc_ecm);
            [pic_PIBAR, ~]   = m5_two_state_pc_filter(zeros(HT,1), g_PIBAR,   au_pc_rho, au_pc_ecm);
            picSum = pic_VA + pic_PIG + pic_PIMNE + pic_GST + pic_RES1 + pic_ECMSTAR + pic_PIBAR;
            % ---- C-M2 (AU_PI_C identity), CF form ----
            reconPIC = au_pc_rho*lagv(dv_PIC) - au_pc_ecm*lagv(dv_PCL) + f_VA + f_PIG + f_PIMNE + f_GST + f_RES1 + au_pc_ecm*lagv(dv_PCSTARL);
        else
            pic_VA    = m3_propagate_filter(f_VA,    1-au_pc_rho, 0, 1);
            pic_PIG   = m3_propagate_filter(f_PIG,   1-au_pc_rho, 0, 1);
            pic_PIMNE = m3_propagate_filter(f_PIMNE, 1-au_pc_rho, 0, 1);
            pic_GST   = m3_propagate_filter(f_GST,   1-au_pc_rho, 0, 1);
            pic_RES1  = m3_propagate_filter(f_RES1,  1-au_pc_rho, 0, 1);
            picSum = pic_VA + pic_PIG + pic_PIMNE + pic_GST + pic_RES1;
            pic_ECMSTAR = nan(HT, 1); pic_PIBAR = nan(HT, 1);   % run-6 amendment: MATLAB evaluates BOTH ternary arguments -- define them on every arm
            % ---- C-M2 (AU_PI_C identity), non-CF form ----
            reconPIC = au_pc_rho*lagv(dv_PIC) + f_VA + f_PIG + f_PIMNE + f_GST + f_RES1;
        end
        residPIC = max(abs(reconPIC - dv_PIC));
        picOK = residPIC <= nfloorPic;
        residCum1 = max(abs(picSum - dv_PIC));
        cum1OK = residCum1 <= nfloorCum1;
        if ~picOK, allctrl = false; failNote = [failNote, sprintf('%s: C-M2(AU_PI_C) FAIL max|resid|=%.3e>%.3e; ', shName, residPIC, nfloorPic)]; end %#ok<AGROW>
        if ~cum1OK, allctrl = false; failNote = [failNote, sprintf('%s: C-M3(LEVEL1 superposition) FAIL max|resid|=%.3e>%.3e; ', shName, residCum1, nfloorCum1)]; end %#ok<AGROW>
        cqrep('=== %s LEVEL 1 (AU_PI_C): C-M2 identity max|resid|=%.3e (floor %.3e) PASS=%d | C-M3 superposition max|resid|=%.3e (floor %.3e) PASS=%d ===\n', ...
            shName, residPIC, nfloorPic, picOK, residCum1, nfloorCum1, cum1OK);
        for qi = 1:numel(QS)
            q = QS(qi); if q > HT, continue, end
            cqrep('  Q%-3d AU_PI_C %+.6e | VA %+.3e | PIG %+.3e | PIMNE %+.3e | GST %+.3e | RES %+.3e%s\n', ...
                q, dv_PIC(q), pic_VA(q), pic_PIG(q), pic_PIMNE(q), pic_GST(q), pic_RES1(q), ...
                cq_ternary(isCF, sprintf(' | ECMSTAR %+.3e | PIBAR %+.3e', pic_ECMSTAR(q), pic_PIBAR(q)), ''));
        end
        vaShare6 = 100*pic_VA(6)/dv_PIC(6); vaShare8 = 100*pic_VA(8)/dv_PIC(8);
        cqrep('  P2 (VA source share of cumulated dv): @Q6 = %.1f %% ; @Q8 = %.1f %% (predicted >= 60%%)\n\n', vaShare6, vaShare8);

        % ---- LEVEL 2: 100*dlog(AU_PQ_NM) via m3_propagate_filter(f, au_ecm_pac_pq, au_pq_pac_L1, 1),
        % FRACTION units internally, *100 bridge applied only when printing ----
        dv_PQTARGET = dv('AU_PQ_TARGET'); dv_PIWGAP = dv('AU_PIW_GAP'); dv_RERPQGAP = dv('AU_RER_PQ_GAP');
        dv_YHATNMDEM = dv('AU_YHAT_NM_DEM'); dv_RKBGAP = dv('AU_RKB_GAP'); dv_RESPQNM = dv('res_AU_PQ_NM');
        diffRKB = dv_RKBGAP - lagv(dv_RKBGAP);

        f_TARGET = au_ecm_pac_pq * lagv(dv_PQTARGET);
        f_ULC = au_pq_ulc_sr * dv_PIWGAP / 100;
        f_RER = au_pq_rer * lagv(dv_RERPQGAP);
        f_YGAP = au_pq_ygap_sr * dv_YHATNMDEM;
        f_UCK = au_pq_uck_sr * diffRKB;
        f_RES2 = dv_RESPQNM;

        % run-9 amendment (orchestrator, DIAG2): m3_propagate_filter returns the accumulated STATE y
        % (M3 used it on a LEVEL); at LEVEL 2 the state is the log LEVEL and the identity is on its
        % FLOW d, so every source's flow contribution is the first difference of its level path
        % (y(0) = 0). Superposition was exact throughout (1.7e-18); the comparison object was wrong.
        l2flow = @(y) [y(1); diff(y(:))];
        yACTUAL = cumsum(dlogPQNM_dev);   % log(AU_PQ_NM) deviation level, y(t)=sum_{k<=t} d(k)
        totalForcing = dlogPQNM_dev + au_ecm_pac_pq*lagv(yACTUAL) - au_pq_pac_L1*lagv(dlogPQNM_dev);
        f_PACEXP = totalForcing - (f_TARGET + f_ULC + f_RER + f_YGAP + f_UCK + f_RES2);   % [accounting]

        pic2_TARGET = l2flow(m3_propagate_filter(f_TARGET, au_ecm_pac_pq, au_pq_pac_L1, 1));
        pic2_PACEXP = l2flow(m3_propagate_filter(f_PACEXP, au_ecm_pac_pq, au_pq_pac_L1, 1));
        pic2_ULC    = l2flow(m3_propagate_filter(f_ULC, au_ecm_pac_pq, au_pq_pac_L1, 1));
        pic2_RER    = l2flow(m3_propagate_filter(f_RER, au_ecm_pac_pq, au_pq_pac_L1, 1));
        pic2_YGAP   = l2flow(m3_propagate_filter(f_YGAP, au_ecm_pac_pq, au_pq_pac_L1, 1));
        pic2_UCK    = l2flow(m3_propagate_filter(f_UCK, au_ecm_pac_pq, au_pq_pac_L1, 1));
        pic2_RES2   = l2flow(m3_propagate_filter(f_RES2, au_ecm_pac_pq, au_pq_pac_L1, 1));
        picSum2 = pic2_TARGET + pic2_PACEXP + pic2_ULC + pic2_RER + pic2_YGAP + pic2_UCK + pic2_RES2;
        residPAC = max(abs(picSum2 - dlogPQNM_dev));
        % run-7 DIAGNOSTIC (orchestrator): closure of the filter on the TOTAL forcing, and the raw
        % identity residual -- separates a filter-convention mismatch from a forcing-transcription one.
        dTot = l2flow(m3_propagate_filter(totalForcing, au_ecm_pac_pq, au_pq_pac_L1, 1));
        lyA = lagv(yACTUAL); ld = lagv(dlogPQNM_dev);
        cqrep('  DIAG2: b0=au_ecm_pac_pq=%+.6f b1=au_pq_pac_L1=%+.6f | yACTUAL(1:3)=[%+.3e %+.3e %+.3e] lagv(yA)(1:3)=[%+.3e %+.3e %+.3e] | lagv(d)(1:3)=[%+.3e %+.3e %+.3e] | totalForcing(1:3)=[%+.3e %+.3e %+.3e] | dTot(1:3)=[%+.3e %+.3e %+.3e] | which m3_propagate_filter: %s\n', ...
            au_ecm_pac_pq, au_pq_pac_L1, yACTUAL(1), yACTUAL(2), yACTUAL(3), lyA(1), lyA(2), lyA(3), ld(1), ld(2), ld(3), totalForcing(1), totalForcing(2), totalForcing(3), dTot(1), dTot(2), dTot(3), which('m3_propagate_filter'));
        cqrep('  DIAG L2: max|filter(totalForcing)-d| = %.3e ; max|sum_j filter(f_j) - filter(totalForcing)| = %.3e ; d(1:3)=[%+.3e %+.3e %+.3e] ; Sum(1:3)=[%+.3e %+.3e %+.3e] ; numel d=%d f=%d\n', ...
            max(abs(dTot - dlogPQNM_dev)), max(abs(picSum2 - dTot)), dlogPQNM_dev(1), dlogPQNM_dev(2), dlogPQNM_dev(3), picSum2(1), picSum2(2), picSum2(3), numel(dlogPQNM_dev), numel(totalForcing));
        pacOK = residPAC <= nfloorPac;
        if ~pacOK, allctrl = false; failNote = [failNote, sprintf('%s: C-M2(AU_PRICE_PAC) FAIL max|resid|=%.3e>%.3e; ', shName, residPAC, nfloorPac)]; end %#ok<AGROW>
        cqrep('=== %s LEVEL 2 (100*dlog(AU_PQ_NM)): identity+superposition max|resid|=%.3e (floor %.3e) PASS=%d ===\n', shName, residPAC, nfloorPac, pacOK);
        ulcShare6 = 100*100*pic2_ULC(6)/(100*dlogPQNM_dev(6)); ygapShare6 = 100*100*pic2_YGAP(6)/(100*dlogPQNM_dev(6));
        for qi = 1:numel(QS)
            q = QS(qi); if q > HT, continue, end
            cqrep('  Q%-3d 100*dlogPQNM %+.6e | TARGET %+.3e | PACEXP[accounting] %+.3e | ULC %+.3e | RER %+.3e | YGAP %+.3e | UCK %+.3e | RES %+.3e\n', ...
                q, 100*dlogPQNM_dev(q), 100*pic2_TARGET(q), 100*pic2_PACEXP(q), 100*pic2_ULC(q), 100*pic2_RER(q), 100*pic2_YGAP(q), 100*pic2_UCK(q), 100*pic2_RES2(q));
        end
        cqrep('  P3 (ULC leg share of cumulated VA fall @Q6): %.1f %% (predicted >= 40%%, band 40-90%%) ; YGAP leg share @Q6: %.1f %%\n\n', ulcShare6, ygapShare6);

        % ---- LEVEL 3: print only -- AU_PV_U's compiled terms + AU_U_GAP/AU_S_GAP loadings ----
        dv_UGAP = dv('AU_U_GAP');
        try, dv_SGAP3 = dv('AU_S_GAP'); catch, dv_SGAP3 = nan(HT,1); end
        coefU = regexp(pvuBlock, '([+-]\s*[\d.]+)\s*\*\s*\(?AU_U_GAP\(-1\)', 'tokens', 'once');   % admits (AU_U_GAP(-1)/100)
        coefS = regexp(pvuBlock, '([+-]\s*[\d.]+)\s*\*\s*\(AU_S_GAP\(-1\)/100\)', 'tokens', 'once');
        cUval = NaN; if ~isempty(coefU), cUval = str2double(strrep(coefU{1}, ' ', '')); end
        cSval = NaN; if ~isempty(coefS), cSval = str2double(strrep(coefS{1}, ' ', '')); end
        cqrep('LEVEL 3 (print only): AU_PV_U coefficients recovered by regex -- on AU_U_GAP(-1): %+.12f ; on (AU_S_GAP(-1)/100): %+.12f\n', cUval, cSval);
        for q6 = [6, 8]
            cqrep('  Q%-3d AU_U_GAP %+.6e | AU_S_GAP %+.6e | AU_PIW_GAP %+.6e\n', q6, dv_UGAP(q6), dv_SGAP3(q6), dv_PIWGAP(q6));
        end
        cqrep('\n');

        % ---- C-M1 comparisons ----
        if strcmp(m5Arm, 'S')
            % C-M1 for ARM S compares cpi_inflation_qtr_pp (production's AUSPAC counterpart,
            % kind='inf' on AU_PQ == AU_PI_AU since row 2.2) at Q6, against the LIVE csv value
            % RE-READ above (never typed, the model moved this week).
            qS = cm1_q(shName); piauAtQ6 = dv_PIAU(qS);   % run-7 amendment: compare at the csv's OWN auspac argmax quarter (field 6)
            errS = abs(piauAtQ6 - cm1_cpi(shName));
            cqrep('C-M1 (ARM S) @Q6: AU_PI_AU dv = %+.15f vs LIVE equivalence_legs.csv cpi_inflation_qtr_pp = %+.15f (|diff|=%.3e, tol 1e-5) -- PASS=%d\n\n', ...
                piauAtQ6, cm1_cpi(shName), errS, errS < 1e-5);
            if errS >= 1e-5
                allctrl = false; failNote = [failNote, sprintf('%s: C-M1(ARM S) FAIL |diff|=%.3e; ', shName, errS)]; %#ok<AGROW>
            end
        elseif strcmp(m5Arm, 'L')
            if isfinite(dv_SGAP3(qc)) % AU_S_BAR needed too
                try, dv_SBAR3 = dv('AU_S_BAR'); catch, dv_SBAR3 = zeros(HT,1); end
                rerQ8 = dv_SGAP3(8) + dv_SBAR3(8);
                errL = abs(rerQ8 - cm1_rer(shName));
                cqrep('C-M1 (ARM L) @Q8: AU_S_GAP+AU_S_BAR = %+.15f vs frozen L35B archive = %+.15f (|diff|=%.3e, tol 1e-6) -- PASS=%d\n\n', ...
                    rerQ8, cm1_rer(shName), errL, errL < 1e-6);
                if errL >= 1e-6
                    allctrl = false; failNote = [failNote, sprintf('%s: C-M1(ARM L) FAIL |diff|=%.3e -- STOP; ', shName, errL)]; %#ok<AGROW>
                    error('m5_auspac: C-M1(ARM L) FAIL -- this scratch is not the L35B model');
                end
            end
            picQ6 = dv_PIC(6) - au_piss_au; picQ8 = dv_PIC(8) - au_piss_au;   % (AU_PI_C - au_pi_ss), spec's own object
            cqrep('  (AU_PI_C - au_piss_au) @Q6 = %+.6e (spec quotes -1.058e-01/-1.007e-01) ; @Q8 = %+.6e (spec quotes -7.486e-02/-6.910e-02)\n\n', picQ6, picQ8);
        end

        % ---- CF0-only: write the summary line CF1 re-reads (C-M4/P6/P7) ----
        if strcmp(m5Arm, 'CF0')
            cqrep('CF0-SUMMARY %s PIC8 %+.15e\n', shName, dv_PIC(8));
            cqrep('CF0-SUMMARY %s PIC40 %+.15e\n', shName, dv_PIC(40));
            if hasRlong
                try
                    dv_RLONGDIFF_CF = dv('AU_RLONG_DIFF'); dv_SGAP_CF = dv('AU_S_GAP'); dv_SBAR_CF = dv('AU_S_BAR');
                    cqrep('CF0-SUMMARY %s RER8 %+.15e\n', shName, dv_SGAP_CF(8) + dv_SBAR_CF(8));
                catch
                end
            end
        end

        % ---- CF1: C-M4 (null reproduction against ARM L is a SEPARATE scratch and is NOT
        % measured here -- disclosed) and P6/P7 against CF0's own re-read summary ----
        if strcmp(m5Arm, 'CF1')
            keyPIC8 = [shName '_PIC8']; keyPIC40 = [shName '_PIC40'];
            assert(isKey(cf0Snapshot, keyPIC8) && isKey(cf0Snapshot, keyPIC40), ...
                'm5_auspac: CF1: CF0-SUMMARY lines for %s not found in %s', shName, reportPath);
            deltaQ8 = dv_PIC(8) - cf0Snapshot(keyPIC8);
            deltaQ40 = dv_PIC(40) - cf0Snapshot(keyPIC40);
            ratio8 = abs(deltaQ8) / abs(dv_PIC(8) - au_piss_au + eps);
            ratio40 = abs(deltaQ40) / abs(dv_PIC(40) - au_piss_au + eps);
            relRatioLarger = ratio40 > ratio8;
            p6ok = abs(deltaQ8) <= 0.015;
            cqrep('P6 (ARM CF1 vs CF0 @Q8): Delta(AU_PI_C) = %+.6e (predicted |.| <= 0.015) -- MET=%d\n', deltaQ8, p6ok);
            cqrep('P7 (relative repair larger @Q40 than @Q8): ratio@Q8=%.6f ratio@Q40=%.6f -- MET=%d\n\n', ratio8, ratio40, relRatioLarger);
            cqrep('C-M4 (ARM CF0 null vs ARM L''s own report): NOT measured in this session -- CF0 runs on a\n');
            cqrep('  SEPARATE scratch from ARM L (spec: "never ARM L''s own tree"), so this probe has no\n');
            cqrep('  filesystem channel to ARM L''s series beyond the shared REAL_REPO report files; the\n');
            cqrep('  orchestrator diffs m5_twin_cpi_perm_report_M5A_L35B.txt against ARM CF0''s own printed\n');
            cqrep('  Q-grid values (identical QS grid, both printed above) as the C-M4 comparison.\n\n');
        end
    end

    auspacOK = true;
catch ME
    auspacOK = false;
    allctrl = false;
    cqrep('M5 AUSPAC CPI PERM PROBE -- ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end

% ---- C-M8 SCOPE, measured at END ----
[stHB1, hashOutB1] = system(sprintf('git -C %s hash-object auspac/model/consumption_joint.mod', REAL_REPO));
realHashAfter = strtrim(hashOutB1);
[stSB1, statusOutB1] = system(sprintf('git -C %s status --porcelain', REAL_REPO));
linesAfter = strsplit(statusOutB1, newline);
linesAfter = linesAfter(~cellfun(@isempty, linesAfter));
nonQQAfter = linesAfter(~cellfun(@(l) numel(l) >= 2 && strcmp(l(1:2), '??'), linesAfter));
reachable = @(L) L(cellfun(@(l) numel(l) > 3 && any(strncmp(strtrim(l(4:end)), {'archive/', 'data/', 'documentation/'}, 7)), L));
statusStableOK = isequal(sort(reachable(linesBefore)), sort(reachable(linesAfter)));
hashStableOK = strcmp(realHashBefore, realHashAfter);
c8ok = scopeBeforeOK && (stHB1==0) && (stSB1==0) && ~isempty(realHashAfter) && statusStableOK && hashStableOK;
if ~c8ok
    allctrl = false;
    failNote = [failNote, sprintf('C-M8 FAIL at END: hashStable=%d statusStable=%d; ', hashStableOK, statusStableOK)];
end
cqrep('--- C-M8 SCOPE, measured at END ---\n');
cqrep('  hash-object = %s (== START''s %s: %d)\n', realHashAfter, realHashBefore, hashStableOK);
cqrep('  reachable-path status lines: START %d, END %d ; set-equal (START==END): %d\n', numel(reachable(linesBefore)), numel(reachable(linesAfter)), statusStableOK);
cqrep('  C-M8 overall PASS=%d\n\n', c8ok);

if exist('auspacOK', 'var') && auspacOK && allctrl
    cqrep('M5b (ARM %s): MEASURED\n', m5Arm);
else
    cqrep('M5b (ARM %s): FAIL -- %s\n', m5Arm, failNote);
end
fclose(cqfid);
fprintf('m5_auspac_cpi_perm_probe (ARM %s): report written to %s\n', m5Arm, reportPath);


% ================================================================================================
% LOCAL FUNCTIONS (a script's local functions must follow all executable statements)
% ================================================================================================
function r = cq_ternary(cond, a, b)
if cond, r = a; else, r = b; end
end

function [s1, allctrl, failNote] = cq_run_norm_arm(sh, target, innov0, exon, init, T, last, sim0, rs, frep, allctrl, failNote)
% UNCHANGED from m4_auspac_sgap_legs_probe.m (equivalence_battery.m:110-155's own idiom).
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

function m = cq_parse_labeled_line(line)
% UNCHANGED from m4_auspac_sgap_legs_probe.m. Not called by this file directly (kept for parity
% with the template and available to any future T7-style report re-read this stage adds).
tok = regexp(line, '(\w+)\s+([+-]?\d+\.?\d*[eE][+-]?\d+)', 'tokens');
m = containers.Map();
for k = 1:numel(tok)
    m(tok{k}{1}) = str2double(tok{k}{2});
end
end
