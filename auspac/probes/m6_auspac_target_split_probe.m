% m6_auspac_target_split_probe -- LADDER ROW M6, a MEASUREMENT (no model change). Tag M6A.
% ONE ARM, ARM S, the SHIPPED AUSPAC compiled in place -- no edit, no scratch (STAGE SPEC's own
% L35B decision, Sec1.1: the L35B scratch predates row 4a-B3 and has no AU_PV_U, so the one leg
% this stage owes could not be measured on it at all).
%
% STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_M6_TARGET_SPLIT.md Sec1.
% TEMPLATE: auspac/probes/m5_auspac_cpi_perm_probe.m (ARM-S skeleton, cq_run_norm_arm, the C-M7
% LHS-tagged equation scan, the C-M9 triple, C-M10 pre-flight with c0dbase.name, the run-7+
% LEVEL-2 flow discipline, the self-test with yRef(1) assigned BEFORE its loop, the dates-object
% slicing `s1{name}(last:(last+HT)).data`, the C-M1 comparison at the csv's own auspac_q).
%
% This file does NOT repeat the M5 instrument defects (PREREG_M5_TWIN_CPI_PERMANENT.md's
% appended amendment notes): (1) self-test init BEFORE the loop; (2) equations are tagged by
% LHS variable name in this joint model ([name='AU_PQ_NM'], not a block label); (3) the dbase
% pre-flight sentinel object is `c0dbase.name`, never a bare `dbase.name`; (4) `last` is a dates
% object -- series are sliced by DATES (`last:(last+HT)`), never used as an integer index;
% (5) `m3_propagate_filter` returns the accumulated STATE (a LEVEL) -- a FLOW comparison object
% needs `l2flow = @(y) [y(1); diff(y)]` applied to its output, and a LEVEL comparison (LEVEL-4,
% Sec1.6) must NOT apply it; (6) a ternary helper evaluates BOTH branches, so every branch
% variable must be defined on every code path; (7) a superposition floor for a SUM OF FILTERED
% PATHS compared to a SIMULATED series carries the per-period identity residual forward
% geometrically (`nfloor/(1-rho)`), never M4's flat `K*2*dynatol.f` idiom; (8)/(9) C-N1
% comparators are RE-READ from the live artefact at run time, at THAT artefact's own quarter,
% never typed from a stale spec table; (10) `dvlogW` (Sec1.3) is built from the two SIMULATED
% LEVEL paths and only then logged and lagged -- never `log(dv(...))` nor `dv(log(...))`.
%
% CWD CONTRACT: a SCRIPT, matching m5's own contract exactly -- runs with CWD = REAL_REPO's
% auspac/model and M_/oo_/options_ ALREADY COMPILED by the runner. Local functions follow all
% executable statements.
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_m6_auspac_target_split_probe.m')"

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), ...
    'm6_auspac_target_split_probe: CWD must be auspac/model (run via run_m6_auspac_target_split_probe.m)');

root = fileparts(pwd);                                 % REAL_REPO/auspac (self-resolved)
REAL_REPO = fileparts(root);                            % ALWAYS the real repo -- never edited by this probe
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
assert(strcmp(REAL_REPO, auspac_paths('root')), ...
    'm6_auspac_target_split_probe: ARM S runs on the REAL repo only, no scratch');

reportPath = fullfile(REAL_REPO, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'm6_twin_target_split_report_M6A.txt');
doneGuard = fullfile(root, 'ledger', 'M6A.done');

global M_ options_ %#ok<TLEV>
cqStamp = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
cqfid = fopen(reportPath, 'w');
cqrep = @(varargin) fprintf(cqfid, varargin{:}) + fprintf(varargin{:});
cqrep('\n=== M6 AUSPAC TARGET SPLIT PROBE -- ARM S (run stamp %s) ===\n', cqStamp);
cqrep('STAGE_SPEC_M6_TARGET_SPLIT.md | arm root = %s\n\n', root);

% ---- C-N12 SELF-TEST of m3_propagate_filter: with b0=1-rho, b1=0, denom=1 the single-state
% filter must reproduce y_t = rho*y_{t-1} + f_t on a synthetic path, to 1e-14, before any model
% object is touched -- yRef(1) assigned BEFORE the loop (M5's own run-1 fix) ----
addpath(fullfile(root, 'probes'));
rng(20260906); Hs = 50; fSelf = randn(Hs, 1); rhoSelf = 0.6609;
ySelf = m3_propagate_filter(fSelf, 1 - rhoSelf, 0, 1);
yRef = zeros(Hs, 1); yRef(1) = fSelf(1);
for t = 2:Hs, yRef(t) = rhoSelf*yRef(t-1) + fSelf(t); end
selfTestErr = max(abs(ySelf - yRef));
selfTestOK = selfTestErr < 1e-14;
cqrep('C-N12 SELF-TEST (m3_propagate_filter, b0=1-rho b1=0 denom=1, y_t=rho*y_{t-1}+f_t, synthetic H=%d): max|err|=%.3e -- PASS=%d\n\n', ...
    Hs, selfTestErr, selfTestOK);

options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;   % C-N9 (1 of 2)
cqrep('C-N9 (1 of 2) solver triple re-asserted post-compile: dynatol.f=%.3e dynatol.x=%.3e simul.maxit=%d\n', ...
    options_.dynatol.f, options_.dynatol.x, options_.simul.maxit);
cqrep('auspac recompiled OK (by the runner): endo %d | exo %d | param %d\n\n', ...
    M_.endo_nbr, M_.exo_nbr, numel(M_.param_names));

allctrl = selfTestOK; failNote = '';
if ~allctrl, failNote = 'C-N12 SELF-TEST FAILED; '; end
QS = [1 2 3 4 5 6 7 8 9 10 11 12 16 20 30 40 100 200];   % contiguous Q4-Q12

% ---- C-N8 SCOPE, measured at START ----
[stHB0, hashOutB0] = system(sprintf('git -C %s hash-object auspac/model/consumption_joint.mod', REAL_REPO));
realHashBefore = strtrim(hashOutB0);
[stSB0, statusOutB0] = system(sprintf('git -C %s status --porcelain', REAL_REPO));
linesBefore = strsplit(statusOutB0, newline);
linesBefore = linesBefore(~cellfun(@isempty, linesBefore));
reachable = @(L) L(cellfun(@(l) numel(l) > 3 && any(strncmp(strtrim(l(4:end)), {'archive/', 'data/', 'documentation/'}, 7)), L));
scopeBeforeOK = (stHB0 == 0) && (stSB0 == 0) && ~isempty(realHashBefore);
doneAbsentBefore = ~isfile(doneGuard);
cqrep('--- C-N8 SCOPE (REAL repo %s), measured at START ---\n', REAL_REPO);
cqrep('  hash-object auspac/model/consumption_joint.mod = %s (expect 737d70bf9331...: %d)\n', ...
    realHashBefore, startsWith(realHashBefore, '737d70bf9331'));
cqrep('  reachable-path git status --porcelain: %d non-empty line(s)\n', numel(reachable(linesBefore)));
for kk = 1:numel(reachable(linesBefore)), cqrep('    %s\n', linesBefore{kk}); end
cqrep('  auspac/M6A.done ABSENT at START: %d\n\n', doneAbsentBefore);
if ~scopeBeforeOK || ~doneAbsentBefore
    allctrl = false;
    failNote = [failNote, 'C-N8 FAIL at START; ']; %#ok<AGROW>
end

addpath(fullfile(root, 'parity'));
addpath(root);   % pval.m, pnames.m

try
    % ---- C-N10: dbase integrity pre-flight ----
    c0dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
    c0dts = c0dbase.dates;
    % run-1 amendment (orchestrator, 2026-09-06): the pilot dbase (auspac/data/dbase_updated.mat,
    % 369 columns) stores a SUBSET of AUSPAC's 373 endo + 122 exo -- 51 of the 122 varexo and
    % not every endogenous. The four names the first draft listed are not among its columns:
    % pe_pq_o / pe_pq_hat (the price block's PAC expectation terms, ENDOGENOUS at
    % consumption_joint.mod:2254 ff.) and res_AU_PQ_O / res_b_pqhat (two of the 71 varexo it
    % does not carry). Their absence is the dbase's storage convention, not a truncation, so
    % run 1's C-N10 FAIL was an instrument error. Sentinels are now the eleven stored series
    % (M5's template class); tail-spread is the control's object.
    c0sentinels = {'AU_PQ_NM', 'AU_PQ_O', 'AU_PQ_TARGET', 'AU_PQ_HAT', 'AU_PIW_GAP', 'AU_W', ...
                   'AU_PROD_TR', 'AU_PV_U', 'AU_U_GAP', 'AU_PI_C', 'AU_PI_AU'};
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
    cqrep('--- C-N10: dbase integrity pre-flight (tail spread <= 1 quarter) ---\n');
    for c0k = 1:numel(c0sentinels)
        if isnan(c0lastIdx(c0k)), cqrep('  %-14s MISSING\n', c0sentinels{c0k});
        else, cqrep('  %-14s last non-NaN = %s (tail gap %d q)\n', c0sentinels{c0k}, char(c0dts(c0lastIdx(c0k))), c0tailGap(c0k)); end
    end
    if ~c0OK
        allctrl = false;
        failNote = [failNote, sprintf('C-N10 dbase truncated (missing=%s); ', strjoin(c0missing, ','))];
        error('m6_auspac_target_split_probe: C-N10: FAIL -- dbase truncated');
    end
    cqrep('C-N10 PASS\n\n');

    T = 200;
    [init, innov0, exon, last, bdesc] = auspac_baseline(T); %#ok<ASGLU>
    sim0 = simul_backward_model(init, T, innov0);
    rs = (last+1):(last+T);
    assert(options_.dynatol.f == 1e-9 && options_.dynatol.x == 1e-12 && options_.simul.maxit == 200, ...
        'm6_auspac: C-N9 (2 of 2): canonical solver triple not asserted after auspac compile/baseline');
    cqrep('C-N9 (2 of 2) solver triple re-asserted after auspac_baseline: PASS\n\n');

    S = shock_defs('equivalence');
    IX = readtable(fullfile(REAL_REPO, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'shock_index.csv'), 'TextType', 'string');

    % ---- C-N7: compiled equation scan, VERBATIM, tagged by LHS variable name ----
    modTxt = fileread('consumption_joint.mod');
    pqnmBlock = regexp(modTxt, "name='AU_PQ_NM'\][\s\S]*?res_AU_PQ_NM;", 'match', 'once');
    pqoBlock  = regexp(modTxt, "name='AU_PQ_O'[^\]]*\][\s\S]*?;", 'match', 'once');
    pqtBlock  = regexp(modTxt, "name='AU_PQ_TARGET'\][\s\S]*?;", 'match', 'once');
    pqhBlock  = regexp(modTxt, "name='AU_PQ_HAT'\][\s\S]*?res_b_pqhat;", 'match', 'once');
    piwBlock  = regexp(modTxt, "name='AU_PIW_GAP'[^\]]*\][\s\S]*?;", 'match', 'once');
    wBlock    = regexp(modTxt, "name='AU_W'\][\s\S]*?res_AU_W;", 'match', 'once');
    pvuBlock  = regexp(modTxt, "name='AU_PV_U'\][\s\S]*?;", 'match', 'once');
    peoBlock  = regexp(modTxt, "name='pe_pq_o'\][\s\S]*?;", 'match', 'once');
    pehBlock  = regexp(modTxt, "name='pe_pq_hat'\][\s\S]*?;", 'match', 'once');
    c7names = {'AU_PQ_NM','AU_PQ_O','AU_PQ_TARGET','AU_PQ_HAT','AU_PIW_GAP','AU_W','AU_PV_U','pe_pq_o','pe_pq_hat'};
    c7blocks = {pqnmBlock, pqoBlock, pqtBlock, pqhBlock, piwBlock, wBlock, pvuBlock, peoBlock, pehBlock};
    c7ok = true;
    for kk = 1:numel(c7blocks)
        found = ~isempty(c7blocks{kk});
        c7ok = c7ok && found;
        cqrep('--- C-N7 compiled %s, VERBATIM (found=%d) ---\n%s\n\n', c7names{kk}, found, c7blocks{kk});
    end
    if ~c7ok
        allctrl = false;
        failNote = [failNote, 'C-N7 FAIL -- one or more named equations not found; ']; %#ok<AGROW>
        error('m6_auspac: C-N7: FAIL');
    end

    % ---- compiled coefficients (pval, never typed) ----
    au_ecm_pac_pq = pval('au_ecm_pac_pq'); au_pq_pac_L1 = pval('au_pq_pac_L1');
    au_pq_ulc = pval('au_pq_ulc'); au_pq_ulc_sr = pval('au_pq_ulc_sr'); au_pq_rer = pval('au_pq_rer');
    au_pq_ygap_sr = pval('au_pq_ygap_sr'); au_pq_uck_sr = pval('au_pq_uck_sr'); au_pq_hat_tw = pval('au_pq_hat_tw');
    au_pq_hat_rho = pval('au_pq_hat_rho'); au_pq_hat_y = pval('au_pq_hat_y'); au_pq_hat_i = pval('au_pq_hat_i');
    au_pq_hat_pi = pval('au_pq_hat_pi'); au_pq_hat_u = pval('au_pq_hat_u'); au_pq_hat_w = pval('au_pq_hat_w');
    au_pq_hat_gst = pval('au_pq_hat_gst'); au_w_kappa = pval('au_w_kappa');
    gn = pval('pac_pq_component1_pac_growth_neutrality_correction');
    cqrep('compiled coefficients (pval, never typed): au_ecm_pac_pq=%.10f au_pq_pac_L1=%.10f au_pq_ulc=%.10f au_pq_ulc_sr=%.10f au_pq_rer=%.10f\n', ...
        au_ecm_pac_pq, au_pq_pac_L1, au_pq_ulc, au_pq_ulc_sr, au_pq_rer);
    cqrep('  au_pq_ygap_sr=%.10f au_pq_uck_sr=%.10f au_pq_hat_tw=%.10f au_pq_hat_rho=%.10f au_pq_hat_y=%.10f au_pq_hat_i=%.10f au_pq_hat_pi=%.10f au_pq_hat_u=%.10f au_pq_hat_w=%.10f au_pq_hat_gst=%.10f gn=%.10f au_w_kappa=%.10f\n\n', ...
        au_pq_ygap_sr, au_pq_uck_sr, au_pq_hat_tw, au_pq_hat_rho, au_pq_hat_y, au_pq_hat_i, au_pq_hat_pi, au_pq_hat_u, au_pq_hat_w, au_pq_hat_gst, gn, au_w_kappa);

    % ---- LEVEL-4 (Sec1.6): recover the AU_PQ_HAT block's 6 named drivers + AR term, coefficients
    % keyed by parameter NAME via regexp, values via pval (exact strcmp) ----
    l4vars = {'AU_YHAT_NM','AU_I_GAP','AU_PI_GAP','AU_U_GAP','AU_PIW_GAP','AU_TAU_GST_GAP'};
    l4par = struct(); l4bridge = struct(); l4found = true;
    for kk = 1:numel(l4vars)
        V = l4vars{kk};
        pat = ['\<' V '\>\(-1\)(?<br>/\s*100)?\s*\*\s*(?<par>\w+)'];
        tok = regexp(pqhBlock, pat, 'names', 'once');
        if isempty(tok), l4found = false; cqrep('  LEVEL-4: driver %s NOT recovered\n', V); continue; end
        l4par.(V) = tok.par; l4bridge.(V) = ~isempty(tok.br);
    end
    arTok = regexp(pqhBlock, '(?<par>\w+)\*\<AU_PQ_HAT\>\(-1\)', 'names', 'once');
    l4found = l4found && ~isempty(arTok);
    n4legs = numel(l4vars) + double(~isempty(arTok));
    cqrep('--- C-N4 LEVEL-4 leg recovery (AU_PQ_HAT), quadruples (variable, parameter, bridge, pval) ---\n');
    if ~isempty(arTok), cqrep('  AR-TERM  par=%-14s bridge=0  pval=%.10f\n', arTok.par, pval(arTok.par)); end
    for kk = 1:numel(l4vars)
        V = l4vars{kk};
        if isfield(l4par, V)
            cqrep('  %-9s par=%-14s bridge=%d  pval=%.10f\n', V, l4par.(V), l4bridge.(V), pval(l4par.(V)));
        end
    end
    bridgeOK = l4found && l4bridge.AU_U_GAP && ~l4bridge.AU_YHAT_NM && ~l4bridge.AU_I_GAP && ...
        ~l4bridge.AU_PI_GAP && ~l4bridge.AU_PIW_GAP && ~l4bridge.AU_TAU_GST_GAP;
    n4ok = l4found && (n4legs == 7) && bridgeOK;
    cqrep('C-N4 LEVEL-4: legs found=%d (expect 7); AU_U_GAP bridge present (expect 1); all others absent -- PASS=%d\n\n', n4legs, n4ok);
    if ~n4ok, allctrl = false; failNote = [failNote, 'C-N4 LEVEL-4 leg recovery FAIL; ']; end %#ok<AGROW>

    % ---- AU_PV_U (Sec1.7): the corrected 13-term regex, all three compiled shapes ----
    pvuVars = {'AU_G_GAP','AU_S_GAP','AU_S_GAP_LAG','AU_YHAT_NM','AU_QM_GAP','AU_YHAT_NMK_GAP', ...
               'AU_YHAT_DW_GAP','AU_I_GAP','AU_PI_GAP','AU_U_GAP','AU_YHAT_US','AU_PI_M','AU_DPCOM'};
    pvuPatPre = ['(?<sgn1>[+-])?\s*\(?\s*(?<sgn2>[+-])?\s*(?<mag>\d+\.?\d*(?:[eE][+-]?\d+)?)\s*\)?\s*\*\s*' ...
                 '(?<pre>100\s*\*\s*)?\(?\s*\<'];
    pvuPatPost = '\>\(-1\)(?<post>\s*/\s*100)?';
    coefEff = nan(1, numel(pvuVars)); pvuFound = true;
    cqrep('--- C-N4 AU_PV_U leg recovery, corrected regex, 13 terms expected ---\n');
    for kk = 1:numel(pvuVars)
        V = pvuVars{kk};
        tok = regexp(pvuBlock, [pvuPatPre V pvuPatPost], 'names', 'once');
        if isempty(tok), pvuFound = false; cqrep('  %-15s NOT recovered\n', V); continue; end
        s1c = 1; if strcmp(tok.sgn1, '-'), s1c = -1; end
        s2c = 1; if strcmp(tok.sgn2, '-'), s2c = -1; end
        mag = str2double(tok.mag);
        preM = 1; if ~isempty(tok.pre), preM = 100; end
        postM = 1; if ~isempty(tok.post), postM = 0.01; end
        coefEff(kk) = s1c*s2c*mag*preM*postM;
        cqrep('  %-15s sgn1=%s sgn2=%s mag=%s pre=%d post=%d -> coefEff=%+.12e\n', ...
            V, tok.sgn1, tok.sgn2, tok.mag, ~isempty(tok.pre), ~isempty(tok.post), coefEff(kk));
    end
    n13ok = pvuFound && (sum(~isnan(coefEff)) == 13);
    cqrep('C-N4 AU_PV_U: legs found=%d (expect 13) -- PASS=%d\n\n', sum(~isnan(coefEff)), n13ok);
    if ~n13ok, allctrl = false; failNote = [failNote, 'C-N4 AU_PV_U leg recovery FAIL; ']; end %#ok<AGROW>

    % ---- C-N5: substring-collision sweep over every recovered parameter NAME ----
    recoveredPars = {};
    if ~isempty(arTok), recoveredPars{end+1} = arTok.par; end
    for kk = 1:numel(l4vars)
        if isfield(l4par, l4vars{kk}), recoveredPars{end+1} = l4par.(l4vars{kk}); end %#ok<AGROW>
    end
    recoveredPars = unique(recoveredPars);
    cqrep('--- C-N5 substring-collision sweep over recovered parameter NAMEs (LEVEL-4 only; PV_U has no named parameter, its coefficients are literals) ---\n');
    for kk = 1:numel(recoveredPars)
        nm = recoveredPars{kk};
        others = M_.param_names(~strcmp(M_.param_names, nm));
        collide = others(cellfun(@(o) (contains(o, nm) || contains(nm, o)) && ~strcmp(o, nm), others));
        if ~isempty(collide)
            cqrep('  %-16s collides with: %s\n', nm, strjoin(collide, ', '));
        else
            cqrep('  %-16s no collision\n', nm);
        end
        cqrep('    pval(%s) resolved by exact strcmp = %.10f\n', nm, pval(nm));
    end
    cqrep('  known live case checked: au_pq_ulc (%.6f) subset of au_pq_ulc_sr (%.6f) -- both resolve to DIFFERENT values by exact strcmp: %d\n\n', ...
        au_pq_ulc, au_pq_ulc_sr, au_pq_ulc ~= au_pq_ulc_sr);

    % ---- C-N6: flow-vs-level declaration ----
    cqrep('C-N6: LEVEL-4 compares LEVELS (no l2flow); LEVEL-2e compares FLOWS (l2flow applied). Verdict rides on C-N2''s LEVEL-4 and LEVEL-2e identities below.\n\n');

    % ---- DERIVED floors (never typed) ----
    K_2b = 1 + 1 + au_pq_hat_tw;
    nfloor2b = max(2*K_2b*options_.dynatol.f, 1e-12);
    K_2c = 1 + 2*au_pq_ulc;
    nfloor2c = max(2*K_2c*options_.dynatol.f, 1e-12);
    K_2d = 1 + au_pq_hat_tw + 2*abs(gn);
    nfloor2d = max(2*K_2d*options_.dynatol.f, 1e-12);
    K_pac2e = abs(au_ecm_pac_pq) + abs(au_pq_pac_L1) + abs(au_pq_ulc_sr) + abs(au_pq_rer) + abs(au_pq_ygap_sr) + abs(au_pq_uck_sr) + 1;
    nfloorPac2e = max(2*K_pac2e*options_.dynatol.f, 1e-12);
    K_4 = au_pq_hat_rho + abs(au_pq_hat_y) + abs(au_pq_hat_i) + abs(au_pq_hat_pi) + abs(au_pq_hat_u)/100 + abs(au_pq_hat_w) + abs(au_pq_hat_gst) + 1;
    nfloor4 = max(2*K_4*options_.dynatol.f, 1e-12);
    nfloor4s = max(K_4*2*options_.dynatol.f/(1 - au_pq_hat_rho), 1e-12);
    cqrep('DERIVED floors: K_2b=%.6f->%.3e | K_2c=%.6f->%.3e | K_2d=%.6f->%.3e | K_pac2e=%.6f->%.3e | K_4=%.6f->%.3e | K_4s(superposition)->%.3e\n\n', ...
        K_2b, nfloor2b, K_2c, nfloor2c, K_2d, nfloor2d, K_pac2e, nfloorPac2e, K_4, nfloor4, nfloor4s);

    HT = 200;
    shockList = {'eps_ustar', 'eps_pop_bar'};

    % ---- C-N1a: RE-READ LIVE equivalence_legs.csv, cpi_inflation_qtr_pp row, never typed ----
    cm1a_val = containers.Map('KeyType', 'char', 'ValueType', 'double');
    cm1a_q   = containers.Map('KeyType', 'char', 'ValueType', 'double');
    eqLines = strsplit(fileread(fullfile(REAL_REPO, 'auspac', 'parity', 'equivalence_legs.csv')), newline);
    for shN0 = shockList
        hit = eqLines(startsWith(eqLines, [shN0{1} ',cpi_inflation_qtr_pp,']));
        assert(numel(hit) == 1, 'm6_auspac: C-N1a live row count for %s/cpi = %d', shN0{1}, numel(hit));
        f = split(hit{1}, ','); cm1a_val(shN0{1}) = str2double(f{5}); cm1a_q(shN0{1}) = str2double(f{6});
    end
    cqrep('C-N1a (RE-READ LIVE equivalence_legs.csv, never typed): eps_ustar cpi=%.15f @Q%d ; eps_pop_bar cpi=%.15f @Q%d\n\n', ...
        cm1a_val('eps_ustar'), cm1a_q('eps_ustar'), cm1a_val('eps_pop_bar'), cm1a_q('eps_pop_bar'));

    % ---- C-N1b: RE-READ M5 ARM-S LEVEL-2 report, Q6 TARGET/ULC, never typed ----
    m5Path = fullfile(REAL_REPO, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'm5_twin_cpi_perm_report_M5A_SHIPPED.txt');
    m5q6lines = {};
    if isfile(m5Path)
        m5Txt = fileread(m5Path);
        m5q6lines = regexp(m5Txt, '^  Q6\s+100\*dlogPQNM[^\n]*', 'match', 'lineanchors');
    end
    m5TargetQ6 = nan(1, numel(shockList)); m5UlcQ6 = nan(1, numel(shockList));
    cn1bOK = numel(m5q6lines) == numel(shockList);
    if cn1bOK
        for kk = 1:numel(shockList)
            tT = regexp(m5q6lines{kk}, 'TARGET\s+([+-][\d.]+e[+-]\d+)', 'tokens', 'once');
            tU = regexp(m5q6lines{kk}, 'ULC\s+([+-][\d.]+e[+-]\d+)', 'tokens', 'once');
            if ~isempty(tT), m5TargetQ6(kk) = str2double(tT{1}); end
            if ~isempty(tU), m5UlcQ6(kk) = str2double(tU{1}); end
        end
    end
    cqrep('C-N1b (RE-READ M5 ARM-S LEVEL-2, m5_twin_cpi_perm_report_M5A_SHIPPED.txt, Q6): lines found=%d (expect %d)\n', numel(m5q6lines), numel(shockList));
    for kk = 1:numel(shockList)
        cqrep('  %-12s M5 TARGET@Q6=%+.3e ULC@Q6=%+.3e\n', shockList{kk}, m5TargetQ6(kk), m5UlcQ6(kk));
    end
    cqrep('\n');

    % ---- C-N13: shipped Check Z count, printed ----
    czPath = fullfile(REAL_REPO, 'auspac', 'ledger', 'L38D.done');
    czOK = false; czLine = '';
    if isfile(czPath)
        czTxt = fileread(czPath);
        m = regexp(czTxt, 'CHECK Z:[^\n]*', 'match', 'once');
        h = regexp(czTxt, 'mod_sha1\s+(\w+)', 'tokens', 'once');
        if ~isempty(m)
            czLine = m; czOK = ~isempty(h) && startsWith(realHashBefore, h{1});
        end
    end
    if czOK
        cqrep('C-N13 shipped Check Z count (auspac/L38D.done, shipped hash matches): %s -- PASS=1\n\n', czLine);
    else
        cqrep('C-N13 CHECK Z COUNT: NOT AVAILABLE -- PASS=0\n\n');
        allctrl = false; failNote = [failNote, 'C-N13 Check Z count not resolvable; ']; %#ok<AGROW>
    end

    for si = 1:numel(shockList)
        shName = shockList{si};
        shidx = find(strcmp({S.cert}, shName) & [S.primary], 1);
        assert(~isempty(shidx), 'm6_auspac: %s: no PRIMARY arm found in shock_defs(''equivalence'')', shName);
        sh = S(shidx);
        ixr = IX(strcmp(IX.shock, shName), :); target = ixr.target_size;

        [s1, allctrl, failNote] = cq_run_norm_arm(sh, target, innov0, exon, init, T, last, sim0, rs, cqrep, allctrl, failNote);
        if isempty(s1)
            allctrl = false;
            failNote = [failNote, sprintf('%s: C-N0 liveness FAIL; ', shName)]; %#ok<AGROW>
            continue
        end

        dv = @(nm) s1{nm}(rs).data(1:HT) - sim0{nm}(rs).data(1:HT);
        lagv = @(v) [0; v(1:end-1)];
        lagv2 = @(v) [0; 0; v(1:end-2)];

        % =========================== LEVEL-2b (Sec1.2) ===========================
        dv_PQTARGET = dv('AU_PQ_TARGET'); dv_PQO = dv('AU_PQ_O'); dv_PQHAT = dv('AU_PQ_HAT');
        r2b = dv_PQTARGET - dv_PQO - au_pq_hat_tw*dv_PQHAT;
        resid2b = max(abs(r2b));
        ok2b = resid2b <= nfloor2b;
        shareO = dv_PQO ./ dv_PQTARGET; decidable = abs(dv_PQTARGET) >= 1e-6;
        shareO(~decidable) = NaN;
        cqrep('=== %s LEVEL-2b (Sec1.2 identity): max|resid|=%.3e (floor %.3e) PASS=%d ===\n', shName, resid2b, nfloor2b, ok2b);
        for qi = 1:numel(QS)
            q = QS(qi); if q > HT, continue, end
            cqrep('  Q%-3d TARGET %+.6e | O %+.6e | HAT(scaled) %+.6e | share_O %.3f%% (DECIDABLE=%d)\n', ...
                q, dv_PQTARGET(q), dv_PQO(q), au_pq_hat_tw*dv_PQHAT(q), 100*shareO(q), decidable(q));
        end
        cqrep('\n');
        if ~ok2b, allctrl = false; failNote = [failNote, sprintf('%s: C-N2(2b) FAIL max|resid|=%.3e>%.3e; ', shName, resid2b, nfloor2b)]; end %#ok<AGROW>

        % PRE-STATED OUTCOME at Q6 (Sec0.6)
        so6 = shareO(6);
        cqrep('  Sec0.6 OUTCOME datum @Q6: share_O = %.2f%% (U if >=60%%, H if <=40%%, S otherwise) DECIDABLE=%d\n\n', 100*so6, decidable(6));

        % =========================== LEVEL-2c (Sec1.3) ===========================
        dv_RESPQO = dv('res_AU_PQ_O'); dv_PRODTR = dv('AU_PROD_TR');
        wA = log(s1{'AU_W'}(last:(last+HT)).data);   % (HT+1)x1, index i => t=(i-1)
        wB = log(sim0{'AU_W'}(last:(last+HT)).data);
        dvlogW = wA - wB;   % LEVEL deviations, logged only AFTER differencing the two simulated LEVEL paths
        dvlogW_lag = dvlogW(1:HT);   % dvlogW_lag(q) = dvlogW at t=(q-1), i.e. "dvlogW(q-1)"
        wageIn = au_pq_ulc * dvlogW_lag;
        prodIn = -au_pq_ulc * lagv(dv_PRODTR);
        resIn2c = dv_RESPQO;
        r2c = dv_PQO - (resIn2c + wageIn + prodIn);
        resid2c = max(abs(r2c));
        ok2c = resid2c <= nfloor2c;
        cqrep('=== %s LEVEL-2c (Sec1.3, per-source AU_PQ_O): max|resid|=%.3e (floor %.3e) PASS=%d ===\n', shName, resid2c, nfloor2c, ok2c);
        decid2c = abs(dv_PQO) >= 1e-6;
        for qi = 1:numel(QS)
            q = QS(qi); if q > HT, continue, end
            cqrep('  Q%-3d AU_PQ_O %+.6e | wageIn %+.3e (%.1f%%) | prodIn %+.3e (%.1f%%) | res %+.3e (%.1f%%) DECIDABLE=%d\n', ...
                q, dv_PQO(q), wageIn(q), 100*wageIn(q)/dv_PQO(q), prodIn(q), 100*prodIn(q)/dv_PQO(q), resIn2c(q), 100*resIn2c(q)/dv_PQO(q), decid2c(q));
        end
        cqrep('\n');
        if ~ok2c, allctrl = false; failNote = [failNote, sprintf('%s: C-N2(2c) FAIL max|resid|=%.3e>%.3e; ', shName, resid2c, nfloor2c)]; end %#ok<AGROW>

        % =========================== M5-style LEVEL-2 reconstruction (needed for
        % LEVEL-2d's f_PACEXP_M5 and LEVEL-2e's pic2_TARGET/pic2_ULC comparators) ===========
        pq1 = log(s1{'AU_PQ_NM'}(last:(last+HT)).data);
        pq0 = log(sim0{'AU_PQ_NM'}(last:(last+HT)).data);
        dlogPQNM_dev = diff(pq1) - diff(pq0);
        dv_PIWGAP = dv('AU_PIW_GAP'); dv_RERPQGAP = dv('AU_RER_PQ_GAP');
        dv_YHATNMDEM = dv('AU_YHAT_NM_DEM'); dv_RKBGAP = dv('AU_RKB_GAP'); dv_RESPQNM = dv('res_AU_PQ_NM');
        diffRKB = dv_RKBGAP - lagv(dv_RKBGAP);
        f_TARGET = au_ecm_pac_pq * lagv(dv_PQTARGET);
        f_ULC = au_pq_ulc_sr * dv_PIWGAP / 100;
        f_RER = au_pq_rer * lagv(dv_RERPQGAP);
        f_YGAP = au_pq_ygap_sr * dv_YHATNMDEM;
        f_UCK = au_pq_uck_sr * diffRKB;
        f_RES2 = dv_RESPQNM;
        l2flow = @(y) [y(1); diff(y(:))];
        yACTUAL = cumsum(dlogPQNM_dev);
        totalForcing = dlogPQNM_dev + au_ecm_pac_pq*lagv(yACTUAL) - au_pq_pac_L1*lagv(dlogPQNM_dev);
        f_PACEXP_M5 = totalForcing - (f_TARGET + f_ULC + f_RER + f_YGAP + f_UCK + f_RES2);   % [accounting], M5's own construction
        pic2_TARGET = l2flow(m3_propagate_filter(f_TARGET, au_ecm_pac_pq, au_pq_pac_L1, 1));
        pic2_ULC    = l2flow(m3_propagate_filter(f_ULC, au_ecm_pac_pq, au_pq_pac_L1, 1));

        % =========================== LEVEL-2d (Sec1.4) ===========================
        dv_PEO = dv('pe_pq_o'); dv_PEHAT = dv('pe_pq_hat');
        gnTerm = gn * (lagv(dv_PQO) - lagv2(dv_PQO));
        r2d = f_PACEXP_M5 - (dv_PEO + au_pq_hat_tw*dv_PEHAT + gnTerm);
        resid2d = max(abs(r2d));
        ok2d = resid2d <= nfloor2d;
        cqrep('=== %s LEVEL-2d (Sec1.4, pe_pq_o/pe_pq_hat NAMED legs vs M5''s accounting PACEXP): max|resid|=%.3e (floor %.3e) PASS=%d ===\n', shName, resid2d, nfloor2d, ok2d);
        for qi = 1:numel(QS)
            q = QS(qi); if q > HT, continue, end
            cqrep('  Q%-3d f_PACEXP_M5 %+.6e | pe_pq_o %+.3e | 0.01*pe_pq_hat %+.3e | gn*diff(PQ_O(-1)) %+.3e\n', ...
                q, f_PACEXP_M5(q), dv_PEO(q), au_pq_hat_tw*dv_PEHAT(q), gnTerm(q));
        end
        cqrep('\n');
        if ~ok2d, allctrl = false; failNote = [failNote, sprintf('%s: C-N2(2d) FAIL max|resid|=%.3e>%.3e; ', shName, resid2d, nfloor2d)]; end %#ok<AGROW>

        % =========================== LEVEL-2e (Sec1.5) ===========================
        f_TARGET_O = au_ecm_pac_pq * lagv(dv_PQO);
        f_TARGET_HAT = au_ecm_pac_pq * au_pq_hat_tw * lagv(dv_PQHAT);
        pic2_TARGET_O = l2flow(m3_propagate_filter(f_TARGET_O, au_ecm_pac_pq, au_pq_pac_L1, 1));
        pic2_TARGET_HAT = l2flow(m3_propagate_filter(f_TARGET_HAT, au_ecm_pac_pq, au_pq_pac_L1, 1));
        residPac2e = max(abs(pic2_TARGET - (pic2_TARGET_O + pic2_TARGET_HAT)));
        okPac2e = residPac2e <= nfloorPac2e;
        cqrep('=== %s LEVEL-2e (Sec1.5, TARGET source split, M5''s own filtered units): max|resid|=%.3e (floor %.3e) PASS=%d ===\n', shName, residPac2e, nfloorPac2e, okPac2e);
        for qi = 1:numel(QS)
            q = QS(qi); if q > HT, continue, end
            cqrep('  Q%-3d pic2_TARGET %+.6e | O-part %+.3e | HAT-part %+.3e\n', ...
                q, 100*pic2_TARGET(q), 100*pic2_TARGET_O(q), 100*pic2_TARGET_HAT(q));
        end
        cqrep('\n');
        if ~okPac2e, allctrl = false; failNote = [failNote, sprintf('%s: C-N3(2e superposition) FAIL max|resid|=%.3e>%.3e; ', shName, residPac2e, nfloorPac2e)]; end %#ok<AGROW>

        % C-N1b comparator against re-read M5 values
        if cn1bOK
            diffT = abs(100*pic2_TARGET(6) - m5TargetQ6(si));
            diffU = abs(100*pic2_ULC(6) - m5UlcQ6(si));
            okC1b = diffT < 1e-4 && diffU < 1e-4;
            cqrep('C-N1b (%s @Q6): TARGET this-run=%+.6e vs M5=%+.6e (|diff|=%.3e) | ULC this-run=%+.6e vs M5=%+.6e (|diff|=%.3e) -- PASS=%d\n\n', ...
                shName, 100*pic2_TARGET(6), m5TargetQ6(si), diffT, 100*pic2_ULC(6), m5UlcQ6(si), diffU, okC1b);
            if ~okC1b, allctrl = false; failNote = [failNote, sprintf('%s: C-N1b FAIL; ', shName)]; end %#ok<AGROW>
        else
            allctrl = false; failNote = [failNote, 'C-N1b FAIL -- M5 SHIPPED report Q6 lines not found; ']; %#ok<AGROW>
        end

        % C-N1a comparator
        qStar = cm1a_q(shName);
        dv_PIAU = dv('AU_PI_AU');
        errA = abs(dv_PIAU(qStar) - cm1a_val(shName));
        okC1a = errA < 1e-5;
        cqrep('C-N1a (%s) @Q%d: AU_PI_AU dv=%+.15f vs LIVE equivalence_legs.csv=%+.15f (|diff|=%.3e) -- PASS=%d\n\n', ...
            shName, qStar, dv_PIAU(qStar), cm1a_val(shName), errA, okC1a);
        if ~okC1a, allctrl = false; failNote = [failNote, sprintf('%s: C-N1a FAIL |diff|=%.3e; ', shName, errA)]; end %#ok<AGROW>

        % =========================== LEVEL-4 (Sec1.6) ===========================
        dvV = struct();
        dvV.AU_YHAT_NM = dv('AU_YHAT_NM'); dvV.AU_I_GAP = dv('AU_I_GAP'); dvV.AU_PI_GAP = dv('AU_PI_GAP');
        dvV.AU_U_GAP = dv('AU_U_GAP'); dvV.AU_PIW_GAP = dv_PIWGAP; dvV.AU_TAU_GST_GAP = dv('AU_TAU_GST_GAP');
        yj = struct(); sumAbsY = zeros(HT, 1); sumY = zeros(HT, 1);
        for kk = 1:numel(l4vars)
            V = l4vars{kk};
            br = 1; if l4bridge.(V), br = 0.01; end
            fj = pval(l4par.(V)) * br * lagv(dvV.(V));
            yj.(V) = m3_propagate_filter(fj, 1 - au_pq_hat_rho, 0, 1);   % LEVEL comparison object -- NO l2flow
            sumAbsY = sumAbsY + abs(yj.(V));
            sumY = sumY + yj.(V);
        end
        f_res4 = dv('res_b_pqhat');
        y_res4 = m3_propagate_filter(f_res4, 1 - au_pq_hat_rho, 0, 1);
        lagPQHAT = lagv(dv_PQHAT);
        % identity built directly from the compiled equation (each y_j is the AR-propagated STATE
        % for its own source; the equation-form identity below is checked against dv_PQHAT via the
        % one-period-ahead forcing sum, never via the y_j sums, which is the SEPARATE superposition
        % control r4s):
        sumFj = zeros(HT, 1);
        for kk = 1:numel(l4vars)
            V = l4vars{kk}; br = 1; if l4bridge.(V), br = 0.01; end
            sumFj = sumFj + pval(l4par.(V)) * br * lagv(dvV.(V));
        end
        r4 = dv_PQHAT - (au_pq_hat_rho*lagPQHAT + sumFj + f_res4);
        resid4 = max(abs(r4));
        ok4 = resid4 <= nfloor4;
        r4s = dv_PQHAT - (sumY + y_res4);
        resid4s = max(abs(r4s));
        ok4s = resid4s <= nfloor4s;
        cqrep('=== %s LEVEL-4 (Sec1.6, AU_PQ_HAT decomposition; LEVELS, no l2flow): identity max|resid|=%.3e (floor %.3e) PASS=%d | superposition max|resid|=%.3e (floor %.3e) PASS=%d ===\n', ...
            shName, resid4, nfloor4, ok4, resid4s, nfloor4s, ok4s);
        for qi = 1:numel(QS)
            q = QS(qi); if q > HT || q < 4 || q > 12, continue, end
            line = sprintf('  Q%-3d dv(AU_PQ_HAT) %+.6e |', q, dv_PQHAT(q));
            for kk = 1:numel(l4vars)
                V = l4vars{kk};
                yjV = yj.(V);
                sh = 100*abs(yjV(q))/max(sumAbsY(q), 1e-300);
                line = [line sprintf(' %s %+.3e(%.1f%%)', V, yjV(q), sh)]; %#ok<AGROW>
            end
            cqrep('%s | AR-carry %+.3e | r4 %+.3e | r4s %+.3e\n', line, au_pq_hat_rho*lagPQHAT(q), r4(q), r4s(q));
        end
        cqrep('\n');
        if ~ok4, allctrl = false; failNote = [failNote, sprintf('%s: C-N2(4) FAIL max|resid|=%.3e>%.3e; ', shName, resid4, nfloor4)]; end %#ok<AGROW>
        if ~ok4s, allctrl = false; failNote = [failNote, sprintf('%s: C-N3(4 superposition) FAIL max|resid|=%.3e>%.3e; ', shName, resid4s, nfloor4s)]; end %#ok<AGROW>

        % ---- P4/P5: leg ranking at Q4..Q12 ----
        yUGAP = yj.AU_U_GAP; yPIW = yj.AU_PIW_GAP; yYHAT = yj.AU_YHAT_NM;
        for q = 4:12
            shU = 100*abs(yUGAP(q))/max(sumAbsY(q), 1e-300);
            shPIW = 100*abs(yPIW(q))/max(sumAbsY(q), 1e-300);
            shY = 100*abs(yYHAT(q))/max(sumAbsY(q), 1e-300);
            cqrep('  P4/P5 Q%-2d: AU_PIW_GAP share=%.2f%% (predicted >=70%%) | AU_U_GAP share=%.2f%% (predicted <=3%%) | AU_YHAT_NM share=%.2f%% (predicted <=25%%)\n', ...
                q, shPIW, shU, shY);
        end
        cqrep('\n');

        % =========================== AU_PV_U term-by-term (Sec1.7) ===========================
        dvPvLag = struct();
        for kk = 1:numel(pvuVars), dvPvLag.(pvuVars{kk}) = lagv(dv(pvuVars{kk})); end
        dv_PVU = dv('AU_PV_U');
        rPVU = zeros(HT, 1);
        for kk = 1:numel(pvuVars)
            rPVU = rPVU + coefEff(kk)*dvPvLag.(pvuVars{kk});
        end
        residPVU = max(abs(dv_PVU - rPVU));
        K_pvu = sum(abs(coefEff)) + 1;
        nfloorPvu = max(2*K_pvu*options_.dynatol.f, 1e-12);
        okPVU = residPVU <= nfloorPvu;
        cqrep('=== %s AU_PV_U (Sec1.7) identity: K_pvu=%.6f -> floor %.3e | max|resid|=%.3e -- PASS=%d ===\n', shName, K_pvu, nfloorPvu, residPVU, okPVU);
        for q6 = [6, 8]
            termVals = zeros(1, numel(pvuVars));
            for kk = 1:numel(pvuVars)
                lagKK = dvPvLag.(pvuVars{kk});
                termVals(kk) = coefEff(kk)*lagKK(q6);
            end
            sumAbsPvu = sum(abs(termVals));
            cqrep('  Q%-3d dv(AU_PV_U)=%+.6e | terms:\n', q6, dv_PVU(q6));
            for kk = 1:numel(pvuVars)
                cqrep('    %-15s %+.6e (%.4f%% of Sum|terms|)\n', pvuVars{kk}, termVals(kk), 100*abs(termVals(kk))/max(sumAbsPvu, 1e-300));
            end
            wageHostContrib = -au_w_kappa * dv_PVU(q6) / 100;
            cqrep('    onward contribution to diff(log(AU_W)): -au_w_kappa*dv(AU_PV_U)/100 = %+.6e\n', wageHostContrib);
        end
        cqrep('\n');
        if ~okPVU, allctrl = false; failNote = [failNote, sprintf('%s: C-N2(PVU) FAIL max|resid|=%.3e>%.3e; ', shName, residPVU, nfloorPvu)]; end %#ok<AGROW>
    end

    auspacOK = true;
catch ME
    auspacOK = false;
    allctrl = false;
    cqrep('M6 AUSPAC TARGET SPLIT PROBE -- ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end

% ---- C-N8 SCOPE, measured at END ----
[stHB1, hashOutB1] = system(sprintf('git -C %s hash-object auspac/model/consumption_joint.mod', REAL_REPO));
realHashAfter = strtrim(hashOutB1);
[stSB1, statusOutB1] = system(sprintf('git -C %s status --porcelain', REAL_REPO));
linesAfter = strsplit(statusOutB1, newline);
linesAfter = linesAfter(~cellfun(@isempty, linesAfter));
statusStableOK = isequal(sort(reachable(linesBefore)), sort(reachable(linesAfter)));
hashStableOK = strcmp(realHashBefore, realHashAfter);
doneAbsentAfter = ~isfile(doneGuard);
c8ok = scopeBeforeOK && (stHB1==0) && (stSB1==0) && ~isempty(realHashAfter) && statusStableOK && hashStableOK && doneAbsentAfter;
if ~c8ok
    allctrl = false;
    failNote = [failNote, sprintf('C-N8 FAIL at END: hashStable=%d statusStable=%d doneAbsent=%d; ', hashStableOK, statusStableOK, doneAbsentAfter)];
end
cqrep('--- C-N8 SCOPE, measured at END ---\n');
cqrep('  hash-object = %s (== START''s %s: %d)\n', realHashAfter, realHashBefore, hashStableOK);
cqrep('  reachable-path status lines: START %d, END %d ; set-equal (START==END): %d\n', numel(reachable(linesBefore)), numel(reachable(linesAfter)), statusStableOK);
cqrep('  auspac/M6A.done ABSENT at END: %d\n', doneAbsentAfter);
cqrep('  C-N8 overall PASS=%d\n\n', c8ok);

if exist('auspacOK', 'var') && auspacOK && allctrl
    cqrep('M6: MEASURED\n');
else
    cqrep('M6: FAIL -- %s\n', failNote);
end
fclose(cqfid);
fprintf('m6_auspac_target_split_probe: report written to %s\n', reportPath);

% ---- run-2 amendment (orchestrator, 2026-09-06): the two-pass normaliser is a LOCAL function of
% the M5 template (m5_auspac_cpi_perm_probe.m:562-607), not on the path; run 2 aborted on
% "Undefined function cq_run_norm_arm". Copied VERBATIM below (script-file local function).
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

