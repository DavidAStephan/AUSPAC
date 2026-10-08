% m4_auspac_sgap_legs_probe -- LADDER ROW M4, a PARKED-PHASE MEASUREMENT. Tag M4A. PART (b): the
% AUSPAC's AU_S_GAP SIX-LEG decomposition on eps_ustar/eps_pop_bar, run on a SCRATCH clone rebuilt
% to the L35B model (mod_sha1 74ec895497d317f25150ffd14ae47476e6f8ed55). Read-only against the
% REAL repo: this script never edits blocks/, parity/, model/, any pin, or the dbase, and T10
% asserts the REAL repo's shipped auspac/model/consumption_joint.mod is untouched.
%
% STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_M4_SGAP_LEGS_PERMANENT.md Sec1 PART(b).
% TEMPLATE: auspac/probes/cq16_sgap_legs_probe.m (STAGE_SPEC_3_1_3_2_3_3_JOINT_v3.md C-Q16).
%
% CHANGES FROM THE TEMPLATE (spec's T-table):
%   T1  PRIMARY-arm selection: shidx = find(strcmp({S.cert},shName) & [S.primary], 1) --
%       eps_pop_bar ARM A is listed FIRST in shock_defs.m and is NOT primary (its base
%       lr_AU_ELS_L is EXACTLY ZERO by design); without this fix the normaliser silently
%       skips it ("base below the 1e-12 floor") and PART (b) measures nothing.
%   T2  shockList = {'eps_ustar', 'eps_pop_bar'}
%   T3  certQ = containers.Map({'eps_ustar','eps_pop_bar'}, {10, 11}) -- production's own
%       certified quarters
%   T4  certVal READ from research/comparators/standard_shocks_2026-08-19/csv/<shock>.csv, regime 0,
%       real_exchange_rate_pct at the certified quarter -- never typed
%   T5  QS = [1 2 4 6 8 10 11 12 16 20 30 40 100 200]
%   T6  argmax computed over BOTH 1:40 and 1:200; shares also anchored at Q8 (the L35B
%       reproduction quarter), beside the certified quarter
%   T7  the M2/M3 report readers DELETED (no eps_ustar/eps_pop_bar rows exist in those
%       reports); replaced by a reader of PART (a)'s own report
%       (auspac/probes/m4_prod_sgap_legs_report.txt) at the same quarters, same
%       cq_parse_labeled_line scraper, VISIBLE x100 fraction(production)->percent(AUSPAC) bridge.
%       PART (a) is production-only and never runs inside this scratch (it needs no AUSPAC
%       model), so its report is read from the REAL repo via REAL_REPO below, not via the
%       symlinked/self-resolved `repo` variable (which here is the SCRATCH root).
%   T8  THE CUMULATED DECOMPOSITION (spec Sec1(c)): the five FLOW legs (uip/tot/rlong/pi_dom/
%       pi_for; "lag" is the AR term itself) cumulated via cum_j(q) = au_s_rho*cum_j(q-1)+f_j(q),
%       cum_j(0)=0 -- algebraically identical to summing au_s_rho^k*f_j(q-k) over k=0..q-1 (see
%       PART (a)'s header comment for the induction) -- sum of the five checked against
%       dv_SGAP to the SAME derived floor as C-Q16's six-leg identity (nfloorSgap).
%   T9  print (AU_PI_C - au_pi_ss), AU_PV_I, AU_S_GAP, AU_PI_GAP, AU_PIBAR at Q40 and Q200
%       (the PERMANENT-shock terminal)
%   T10 the C9 SCOPE block now points at the REAL repo, not this scratch: asserts
%       `git -C <REAL_REPO> hash-object auspac/model/consumption_joint.mod` starts with
%       `6d584195df63` (the SHIPPED hash, unchanged by this stage) and
%       `git -C <REAL_REPO> status --porcelain` has no line whose first two chars are not `??`
%       -- measured at BOTH START and END (P7/C-M8).
%
% NEW CONTROLS this stage adds:
%   C-M0  liveness: a normalisation line for BOTH shocks with err<1%% and a non-empty six-leg
%         table (a skipped arm FAILS rather than yielding an empty section)
%   C-M1  leg reproduction (the licence for skipping the batteries): AU_S_GAP(8)+AU_S_BAR(8)
%         reproduces the ARCHIVED L35B decomposition
%         (research/model_build/dd_twin_port/ecb_ladder_2026-09-02/L35B_reports/equivalence_legs_L35B.csv) to 1e-6 --
%         read with `split`, never typed. FAIL => STOP (nothing downstream is interpretable).
%   C-M3  the cumulated identity (T8) to the derived floor
%   C-M5  extended to also assert max|AU_TP_GAP| < 1e-12 (au_beta1_tp = 0)
%   C-M9  the canonical solver triple re-asserted after the runner's compile (already the
%         template's own idiom: the reassert line immediately below this header) AND again
%         after auspac_baseline (already the template's own `assert(...)` after auspac_baseline)
%   C-M10 dbase pre-flight sentinel list extended with AU_PIBAR, AU_PQ_NM
%
% CWD CONTRACT: a SCRIPT, matching shock_battery.m's own contract exactly -- runs with
% CWD = $SCR/auspac/model and M_/oo_/options_ ALREADY COMPILED by the runner
% (run_m4_auspac_sgap_legs_probe.m), called BY NAME, never via run(). Re-asserts
% auspac_baseline.m:70-72's solver triple immediately after the runner's compile (dynare()
% resets options_ on every compile). Local functions follow all executable statements.
%
%   $AUSPAC_MATLAB -batch "run('$SCR/auspac/probes/run_m4_auspac_sgap_legs_probe.m')"

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), ...
    'm4_auspac_sgap_legs_probe: CWD must be auspac/model (run via run_m4_auspac_sgap_legs_probe.m)');
root = fileparts(pwd);                                 % $SCR/auspac (self-resolved: works
                                                        % identically in place or copied into $SCR)
repo = fileparts(root);                                % $SCR (research/archive/data/documentation
                                                        % are SYMLINKED here, so repo-relative
                                                        % reads of THOSE resolve to the real repo)
reportPath = fullfile(root, 'probes', 'm4_auspac_sgap_legs_report.txt');

% T10: the C9 SCOPE block now checks the REAL repo, which has NO filesystem relationship to
% this scratch other than this one deliberate constant -- unlike every other path in this
% probe (self/symlink-resolved), this one is hardcoded absolute because its whole job is to
% look OUTSIDE the scratch.
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
REAL_REPO = auspac_paths('root');
SHIPPED_HASH12 = '6d584195df63';

global M_ options_ %#ok<TLEV>
cqStamp = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
cqfid = fopen(reportPath, 'w');
cqrep = @(varargin) fprintf(cqfid, varargin{:}) + fprintf(varargin{:});
cqrep('M4 AUSPAC SGAP LEGS PROBE (PART b) -- STAGE_SPEC_M4_SGAP_LEGS_PERMANENT.md Sec1 (run stamp %s)\n\n', cqStamp);

options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;   % C-M9 (1 of 2): re-assert solver triple right after the runner's compile
cqrep('auspac recompiled OK (by the runner): endo %d | exo %d | param %d\n\n', ...
    M_.endo_nbr, M_.exo_nbr, numel(M_.param_names));

allctrl = true; failNote = '';
QS = [1 2 4 6 8 10 11 12 16 20 30 40 100 200];   % T5

% ---- T10 (P7/C-M8), measured at START: the REAL repo's shipped tree ----
[stHB0, hashOutB0] = system(sprintf('git -C %s hash-object auspac/model/consumption_joint.mod', REAL_REPO));
realHashBefore = strtrim(hashOutB0);
[stSB0, statusOutB0] = system(sprintf('git -C %s status --porcelain', REAL_REPO));
linesBefore = strsplit(statusOutB0, newline);
linesBefore = linesBefore(~cellfun(@isempty, linesBefore));
nonQQBefore = linesBefore(~cellfun(@(l) numel(l) >= 2 && strcmp(l(1:2), '??'), linesBefore));
% T10 (amended 2026-09-06 by the orchestrator BEFORE the first run, per the P4B3 PC6 precedent):
% the real repo carries concurrent stages' tracked edits (4c-H1's build_joint_mce.m /
% check_mce_form.py / .gitignore, 4a-B3's wages block) that this probe neither reads nor
% touches. The control therefore asserts (i) the shipped consumption_joint.mod hash and
% (ii) START == END on the porcelain status restricted to the symlink-reachable paths (archive/, data/, documentation/; set equality), and DISCLOSES the non-`??` lines
% rather than requiring none.
scopeBeforeOK = (stHB0 == 0) && (stSB0 == 0) && strncmp(realHashBefore, SHIPPED_HASH12, numel(SHIPPED_HASH12));
cqrep('--- T10/P7 SCOPE (REAL repo %s), measured at START ---\n', REAL_REPO);
cqrep('  hash-object auspac/model/consumption_joint.mod = %s (expect prefix %s) -- PASS=%d\n', realHashBefore, SHIPPED_HASH12, strncmp(realHashBefore, SHIPPED_HASH12, numel(SHIPPED_HASH12)));
cqrep('  git status --porcelain: %d non-empty line(s), %d non-`??` (DISCLOSED, concurrent stages; asserted START==END at END)\n', numel(linesBefore), numel(nonQQBefore));
for kk = 1:numel(nonQQBefore), cqrep('    %s\n', nonQQBefore{kk}); end
cqrep('\n');
if ~scopeBeforeOK
    allctrl = false;
    failNote = [failNote, 'T10 SCOPE FAIL at START (real repo consumption_joint.mod not at the shipped hash); '];
end

addpath(fullfile(root, 'parity'));

try
    % ---- C-M10: dbase integrity pre-flight (cq16 template's C0 idiom, trap 63), sentinel list
    % extended with AU_PIBAR, AU_PQ_NM ----
    c0dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
    c0dts = c0dbase.dates;
    c0sentinels = {'AU_S_GAP', 'AU_RLONG_DIFF', 'AU_PI_C', 'AU_PV_I', 'AU_PIBAR', 'AU_PQ_NM'};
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
        error('m4_auspac_sgap_legs_probe: C-M10: FAIL -- dbase truncated');
    end
    cqrep('C-M10 PASS\n\n');

    T = 200;
    [init, innov0, exon, last, bdesc] = auspac_baseline(T); %#ok<ASGLU>
    sim0 = simul_backward_model(init, T, innov0);
    rs = (last+1):(last+T);
    assert(options_.dynatol.f == 1e-9 && options_.dynatol.x == 1e-12 && options_.simul.maxit == 200, ...
        'm4_auspac: C-M9 (2 of 2): canonical solver triple not asserted after auspac compile/baseline');

    S = shock_defs('equivalence');
    IX = readtable(fullfile(REAL_REPO, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'shock_index.csv'), 'TextType', 'string');

    % ---- compiled equation text (C-M7): a missing leg is a visible FAIL, not a silent zero ----
    modTxt = fileread('consumption_joint.mod');
    sgapBlock = regexp(modTxt, "name='AU_S_GAP'\][\s\S]*?res_AU_S_GAP;", 'match', 'once');
    rlongBlock = regexp(modTxt, "name='AU_RLONG_DIFF'\][\s\S]*?;", 'match', 'once');
    assert(~isempty(sgapBlock), 'm4_auspac: C-M7: FAIL -- name=''AU_S_GAP'' equation not found in consumption_joint.mod');
    assert(~isempty(rlongBlock), 'm4_auspac: C-M7: FAIL -- name=''AU_RLONG_DIFF'' equation not found in consumption_joint.mod (row 3.3 leg absent)');
    legNames = {'au_s_rho', 'au_s_uip', 'au_s_tot', 'au_s_rlong', 'au_s_pi'};
    legPresent = cellfun(@(n) ~isempty(regexp(sgapBlock, ['\<' n '\>'], 'once')), legNames);
    piCount = numel(regexp(sgapBlock, '\<au_s_pi\>', 'match'));
    legsOK = all(legPresent) && piCount == 2;
    if ~legsOK
        allctrl = false;
        failNote = [failNote, sprintf('C-M7 compiled-equation scan: missing leg(s) [%s] or au_s_pi count=%d (expect 2); ', ...
            strjoin(legNames(~legPresent), ','), piCount)];
    end
    cqrep('--- compiled AU_S_GAP equation (consumption_joint.mod), VERBATIM ---\n%s\n\n', sgapBlock);
    cqrep('--- compiled AU_RLONG_DIFF equation (consumption_joint.mod), VERBATIM ---\n%s\n\n', rlongBlock);
    cqrep('leg-name scan: %s present=[%s] ; au_s_pi occurs %d times (expect 2) -- PASS=%d\n\n', ...
        strjoin(legNames, ','), strjoin(string(legPresent), ','), piCount, legsOK);

    au_s_rho = pval('au_s_rho'); au_s_uip = pval('au_s_uip'); au_s_tot = pval('au_s_tot');
    au_s_rlong = pval('au_s_rlong'); au_s_pi = pval('au_s_pi'); au_pi_ss = pval('au_pi_ss');
    cqrep('compiled coefficients (pval): au_s_rho=%.10f au_s_uip=%.10f au_s_tot=%.10f au_s_rlong=%.10f au_s_pi=%.10f au_pi_ss=%.10f\n\n', ...
        au_s_rho, au_s_uip, au_s_tot, au_s_rlong, au_s_pi, au_pi_ss);

    K_sgap = abs(au_s_rho) + abs(au_s_uip*100) + abs(au_s_tot) + abs(au_s_rlong) + 2*abs(au_s_pi) + 1;
    nfloorSgap = max(2*K_sgap*options_.dynatol.f, 1e-12);
    K_rlong = 6*1 + 1;
    nfloorRlong = max(2*K_rlong*options_.dynatol.f, 1e-12);
    K_cum = abs(au_s_rho) + 1;   % T8's derived floor (same idiom, applied to the cumulated recursion)
    nfloorCum = max(2*K_cum*options_.dynatol.f, 1e-12);
    cqrep('DERIVED floors (phase_attribution.m:261-272 idiom): K_sgap=%.6f -> nfloor=%.3e ; K_rlong=%.6f -> nfloor=%.3e ; K_cum=%.6f -> nfloor=%.3e\n\n', ...
        K_sgap, nfloorSgap, K_rlong, nfloorRlong, K_cum, nfloorCum);

    HT = 200;
    shockList = {'eps_ustar', 'eps_pop_bar'};   % T2
    certQ = containers.Map({'eps_ustar', 'eps_pop_bar'}, {10, 11});   % T3

    % ---- T4: certVal read from the standard-shocks CSVs at run time, never typed ----
    certVal = containers.Map('KeyType', 'char', 'ValueType', 'double');
    for si0 = 1:numel(shockList)
        shN0 = shockList{si0};
        qc0 = certQ(shN0);
        CT0 = readtable(fullfile(REAL_REPO, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', [shN0 '.csv']));
        certRow0 = CT0(CT0.regime == 0 & CT0.quarter == qc0, :);
        certVal(shN0) = certRow0.real_exchange_rate_pct;
    end
    cqrep('T4 certVal (READ from csv/<shock>.csv, regime 0, real_exchange_rate_pct @ certified Q): eps_ustar=%.6f @Q%d ; eps_pop_bar=%.6f @Q%d\n\n', ...
        certVal('eps_ustar'), certQ('eps_ustar'), certVal('eps_pop_bar'), certQ('eps_pop_bar'));

    % ---- C-M1 archived-leg reproduction values, READ with split(), never typed ----
    archPath = fullfile(REAL_REPO, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'L35B_reports', 'equivalence_legs_L35B.csv');
    archLines = strsplit(fileread(archPath), newline);
    archLookup = containers.Map('KeyType', 'char', 'ValueType', 'double');
    for shN0 = shockList
        pat = [shN0{1} ',real_exchange_rate_pct,'];
        hit = archLines(startsWith(archLines, pat));
        assert(numel(hit) == 1, 'm4_auspac: C-M1 archived row count for %s = %d (expect 1)', shN0{1}, numel(hit));
        fields = split(hit{1}, ',');
        archLookup(shN0{1}) = str2double(fields{5});   % shock,leg,cert,cert_q,auspac,...
    end
    cqrep('C-M1 archived L35B auspac values (split(), never typed): eps_ustar=%.15f ; eps_pop_bar=%.15f\n\n', ...
        archLookup('eps_ustar'), archLookup('eps_pop_bar'));

    for si = 1:numel(shockList)
        shName = shockList{si};
        % T1: PRIMARY-arm selection
        shidx = find(strcmp({S.cert}, shName) & [S.primary], 1);
        assert(~isempty(shidx), 'm4_auspac: %s: no PRIMARY arm found in shock_defs(''equivalence'')', shName);
        sh = S(shidx);
        ixr = IX(strcmp(IX.shock, shName), :);
        target = ixr.target_size;

        [s1, allctrl, failNote] = cq_run_norm_arm(sh, target, innov0, exon, init, T, last, sim0, rs, cqrep, allctrl, failNote);
        % ---- C-M0: liveness ----
        if isempty(s1)
            allctrl = false;
            failNote = [failNote, sprintf('%s: C-M0 liveness FAIL (arm skipped or base below 1e-12 floor -- T1''s trap fired); ', shName)]; %#ok<AGROW>
            continue
        end

        dv = @(nm) s1{nm}(rs).data(1:HT) - sim0{nm}(rs).data(1:HT);
        lagv = @(v) [0; v(1:end-1)];

        dv_SGAP = dv('AU_S_GAP'); dv_SBAR = dv('AU_S_BAR');
        dv_PVIUIP = dv('AU_PV_I_UIP'); dv_PCOML = dv('AU_PCOM_L'); dv_PCOMBAR = dv('AU_PCOM_BAR');
        dv_PIGAP = dv('AU_PI_GAP'); dv_PIUSGAP = dv('AU_PI_US_GAP'); dv_RLONGDIFF = dv('AU_RLONG_DIFF');
        dv_PVI = dv('AU_PV_I'); dv_TPGAP = dv('AU_TP_GAP'); dv_PIC = dv('AU_PI_C');
        dv_IBARUS = dv('AU_IBAR_US'); dv_USTPGAP = dv('AU_USTP_GAP'); dv_PIUS = dv('AU_PI_US');
        dv_PIBAR = dv('AU_PIBAR');

        rer = dv_SGAP + dv_SBAR;

        % ---- C-M1: leg reproduction against the ARCHIVED L35B decomposition, the licence for
        % skipping the equivalence batteries. FAIL => STOP -- nothing downstream is interpretable ----
        cm1err = abs(rer(8) - archLookup(shName));
        cm1ok = cm1err < 1e-6;
        cqrep('C-M1 (%s): AU_S_GAP(8)+AU_S_BAR(8) = %+.15f vs archived L35B auspac = %+.15f (|diff|=%.3e) -- PASS=%d\n', ...
            shName, rer(8), archLookup(shName), cm1err, cm1ok);
        if ~cm1ok
            allctrl = false;
            failNote = [failNote, sprintf('%s: C-M1 FAIL |diff|=%.3e >= 1e-6 -- STOP, this run is not the L35B model; ', shName, cm1err)]; %#ok<AGROW>
            error('m4_auspac_sgap_legs_probe: C-M1: FAIL -- %s leg reproduction missed (this scratch is not the L35B model)', shName);
        end

        lagLeg = au_s_rho * lagv(dv_SGAP);
        uipLeg = -au_s_uip * (100*dv_PVIUIP);
        totLeg = -au_s_tot * (dv_PCOML - dv_PCOMBAR);
        rlongLeg = -au_s_rlong * lagv(dv_RLONGDIFF);
        piDomLeg = au_s_pi * dv_PIGAP;
        piForLeg = -au_s_pi * dv_PIUSGAP;
        recon = lagLeg + uipLeg + totLeg + rlongLeg + piDomLeg + piForLeg;
        residSgap = max(abs(recon - dv_SGAP));
        sgapOK = residSgap <= nfloorSgap;
        if ~sgapOK
            allctrl = false; failNote = [failNote, sprintf('%s: C-M2 six-leg identity FAIL max|resid|=%.3e > %.3e; ', shName, residSgap, nfloorSgap)]; %#ok<AGROW>
        end

        bracketRecon = (dv_PVI + dv_TPGAP - dv_PIC) - (dv_IBARUS + dv_USTPGAP - dv_PIUS);
        residBracket = max(abs(bracketRecon - dv_RLONGDIFF));
        bracketOK = residBracket <= nfloorRlong;
        if ~bracketOK
            allctrl = false; failNote = [failNote, sprintf('%s: C-M4 AU_RLONG_DIFF bracket identity FAIL max|resid|=%.3e > %.3e; ', shName, residBracket, nfloorRlong)]; %#ok<AGROW>
        end

        % ---- C-M5: US half AND AU_TP_GAP identically 0 (a control that CAN fail) ----
        usHalfOK = max(abs(dv_IBARUS)) < 1e-10 && max(abs(dv_USTPGAP)) < 1e-10 && max(abs(dv_PIUS)) < 1e-10 && max(abs(dv_TPGAP)) < 1e-12;
        if ~usHalfOK
            allctrl = false; failNote = [failNote, sprintf('%s: C-M5 NOT identically 0 (max|IBAR_US|=%.3e max|USTP_GAP|=%.3e max|PI_US|=%.3e max|TP_GAP|=%.3e); ', ...
                shName, max(abs(dv_IBARUS)), max(abs(dv_USTPGAP)), max(abs(dv_PIUS)), max(abs(dv_TPGAP)))]; %#ok<AGROW>
        end

        qc = certQ(shName);
        reconNoRlong = recon - rlongLeg;
        selfTestOK = abs((reconNoRlong(qc) - dv_SGAP(qc)) - (-rlongLeg(qc))) < max(nfloorSgap, 1e-12);
        if ~selfTestOK
            allctrl = false; failNote = [failNote, sprintf('%s: self-test (drop rlong @Q%d) FAILED; ', shName, qc)]; %#ok<AGROW>
        end

        % ---- T6: argmax over BOTH 1:40 and 1:200 ----
        [~, argmaxQ40] = max(abs(dv_SGAP(1:40)));
        [~, argmaxQ200] = max(abs(dv_SGAP(1:200)));
        cqrep('=== %s -- AU_S_GAP six-leg decomposition (identity max|resid| Q1..%d = %.3e, PASS=%d) ===\n', shName, HT, residSgap, sgapOK);
        cqrep('  argmax|AU_S_GAP| Q1..40 = Q%d (%+.6e) ; Q1..200 = Q%d (%+.6e)\n', argmaxQ40, dv_SGAP(argmaxQ40), argmaxQ200, dv_SGAP(argmaxQ200));
        printQs = unique([QS, argmaxQ40, argmaxQ200], 'stable');
        for qi = 1:numel(printQs)
            q = printQs(qi);
            tag = '';
            if q == argmaxQ40, tag = [tag ' [ARGMAX Q1..40]']; end
            if q == argmaxQ200, tag = [tag ' [ARGMAX Q1..200]']; end
            cqrep('  Q%-3d AU_S_GAP %+.6e | rer(+S_BAR) %+.6e | lag %+.3e uip %+.3e tot %+.3e rlong %+.3e pi_dom %+.3e pi_for %+.3e%s\n', ...
                q, dv_SGAP(q), rer(q), lagLeg(q), uipLeg(q), totLeg(q), rlongLeg(q), piDomLeg(q), piForLeg(q), tag);
        end
        cqrep('\n  AU_RLONG_DIFF bracket identity max|resid| Q1..%d = %.3e (floor %.3e) -- PASS=%d\n', HT, residBracket, nfloorRlong, bracketOK);
        cqrep('  US-half + AU_TP_GAP asserted identically 0 (C-M5, a control that CAN fail): max|AU_IBAR_US|=%.3e max|AU_USTP_GAP|=%.3e max|AU_PI_US|=%.3e max|AU_TP_GAP|=%.3e -- PASS=%d\n', ...
            max(abs(dv_IBARUS)), max(abs(dv_USTPGAP)), max(abs(dv_PIUS)), max(abs(dv_TPGAP)), usHalfOK);
        cqrep('  self-test (drop rlong leg @Q%d): breaks by exactly %+.6e (the rlong leg itself) -- PASS=%d\n', qc, -rlongLeg(qc), selfTestOK);
        cqrep('--- bracket inputs at the same quarters ---\n');
        for qi = 1:numel(printQs)
            q = printQs(qi);
            cqrep('  Q%-3d AU_PV_I %+.3e AU_TP_GAP %+.3e (AU_PI_C-ss) %+.3e | AU_IBAR_US-ss %+.3e AU_USTP_GAP %+.3e AU_PI_US-ss %+.3e | AU_RLONG_DIFF %+.6e\n', ...
                q, dv_PVI(q), dv_TPGAP(q), dv_PIC(q), dv_IBARUS(q), dv_USTPGAP(q), dv_PIUS(q), dv_RLONGDIFF(q));
        end
        cqrep('\n');

        % ---- T6 (cont.): shares at the certified quarter AND Q8 (each quarter's own struct,
        % kept in a Map keyed by quarter so a later quarter in the loop cannot overwrite an
        % earlier one that PART (a)'s comparison below still needs) ----
        shareQs = unique([qc, 8], 'stable');
        sharesByQ = containers.Map('KeyType', 'double', 'ValueType', 'any');
        for qi = 1:numel(shareQs)
            q = shareQs(qi);
            piComb = piDomLeg(q) + piForLeg(q);
            qShares = struct('lag', lagLeg(q), 'uip', uipLeg(q), 'tot', totLeg(q), 'rlong', rlongLeg(q), 'pi', piComb);
            sharesByQ(q) = qShares;
            fn = fieldnames(qShares);
            cqrep('--- auspac shares of AU_S_GAP @Q%d (s_gap=%+.6e) ---\n', q, dv_SGAP(q));
            for k = 1:numel(fn)
                cqrep('  %-6s %+.6e (%+.1f %% of s_gap)\n', fn{k}, qShares.(fn{k}), 100*qShares.(fn{k})/dv_SGAP(q));
            end
        end
        auspacShares = sharesByQ(qc);   % the certified-quarter shares, for PART (a)'s comparison below

        % ---- T7: read PART (a)'s report instead of the M2/M3 reports (DELETED) ----
        prodReportPath = fullfile(REAL_REPO, 'auspac', 'probes', 'm4_prod_sgap_legs_report.txt');
        prodTxt = fileread(prodReportPath);
        blockPat = sprintf('=== %s: table \\(quarter[\\s\\S]*?=== END %s table ===', regexptranslate('escape', shName), regexptranslate('escape', shName));
        prodBlock = regexp(prodTxt, blockPat, 'match', 'once');
        assert(~isempty(prodBlock), 'm4_auspac: PART (a) table block for %s not found in %s', shName, prodReportPath);
        qLine = regexp(prodBlock, sprintf('(?m)^\\s*Q%d\\s+s_gap[^\\n]*$', qc), 'match');
        assert(numel(qLine) == 1, 'm4_auspac: PART (a) Q%d line count for %s = %d (expect 1)', qc, shName, numel(qLine));
        prodMap = cq_parse_labeled_line(qLine{1});
        cqrep('\n  PART (a) production Q%d line (READ, verbatim): %s\n', qc, qLine{1});
        prodS = prodMap('s_gap') * 100;   % production s_gap is FRACTION; auspac AU_S_GAP is PERCENT (100*log) -- VISIBLE x100 bridge
        fnP = {'lag', 'uip', 'tot', 'rlong'};
        piComb_qc = piDomLeg(qc) + piForLeg(qc);
        cqrep('  PART (a) production shares @Q%d (x100 fraction->percent bridge, VISIBLE here):\n', qc);
        for k = 1:numel(fnP)
            pv = prodMap(fnP{k}) * 100;
            cqrep('    %-6s %+.6e (%+.1f %% of s_gap)  [auspac %+.6e (%+.1f %% of s_gap)]\n', ...
                fnP{k}, pv, 100*pv/prodS, auspacShares.(fnP{k}), 100*auspacShares.(fnP{k})/dv_SGAP(qc)); %#ok<*USENS>
        end
        pvPi = prodMap('pi') * 100;
        cqrep('    %-6s %+.6e (%+.1f %% of s_gap)  [auspac pi_dom+pi_for %+.6e (%+.1f %% of s_gap)]\n', ...
            'pi', pvPi, 100*pvPi/prodS, piComb_qc, 100*piComb_qc/dv_SGAP(qc));
        cqrep('  PART (a) production nfa leg @Q%d = %+.6e (%+.1f %%) -- ABSENT in auspac (disclosed, alpha_s_nfa not ported)\n', ...
            qc, prodMap('nfa')*100, 100*prodMap('nfa')*100/prodS);

        certified = certVal(shName);
        auspacQc = dv_SGAP(qc);
        cqrep('\n  CERTIFIED %s/real_exchange_rate_pct @Q%d = %+.6f ; production (this-run x100) = %+.6f ; auspac = %+.6f (%.1f %% of certified)\n\n', ...
            shName, qc, certified, prodS, auspacQc, 100*auspacQc/certified);

        % ---- T8: THE CUMULATED DECOMPOSITION (five flow legs; "lag" is the AR term itself) ----
        cum_uip = zeros(HT, 1); cum_tot = zeros(HT, 1); cum_rlong = zeros(HT, 1); cum_piDom = zeros(HT, 1); cum_piFor = zeros(HT, 1);
        cum_uip(1) = uipLeg(1); cum_tot(1) = totLeg(1); cum_rlong(1) = rlongLeg(1); cum_piDom(1) = piDomLeg(1); cum_piFor(1) = piForLeg(1);
        for h = 2:HT
            cum_uip(h)   = au_s_rho*cum_uip(h-1)   + uipLeg(h);
            cum_tot(h)   = au_s_rho*cum_tot(h-1)   + totLeg(h);
            cum_rlong(h) = au_s_rho*cum_rlong(h-1) + rlongLeg(h);
            cum_piDom(h) = au_s_rho*cum_piDom(h-1) + piDomLeg(h);
            cum_piFor(h) = au_s_rho*cum_piFor(h-1) + piForLeg(h);
        end
        cumSum = cum_uip + cum_tot + cum_rlong + cum_piDom + cum_piFor;
        cumResid = max(abs(cumSum - dv_SGAP));
        cumOK = cumResid <= nfloorCum;
        if ~cumOK
            allctrl = false; failNote = [failNote, sprintf('%s: C-M3 cumulated identity FAIL max|resid|=%.3e > %.3e; ', shName, cumResid, nfloorCum)]; %#ok<AGROW>
        end
        cqrep('T8/C-M3 CUMULATED DECOMPOSITION (five cumulated flow legs sum to AU_S_GAP; floor %.3e): max|resid| Q1..%d = %.3e -- PASS=%d\n', ...
            nfloorCum, HT, cumResid, cumOK);
        cumQs = unique([8, 10, 11, 16, 40, 200], 'stable');
        for qi = 1:numel(cumQs)
            q = cumQs(qi); if q > HT, continue, end
            cqrep('  Q%-3d AU_S_GAP %+.6e | cum_uip %+.3e cum_tot %+.3e cum_rlong %+.3e cum_piDom %+.3e cum_piFor %+.3e | sum %+.6e | rlong share %+.1f%%\n', ...
                q, dv_SGAP(q), cum_uip(q), cum_tot(q), cum_rlong(q), cum_piDom(q), cum_piFor(q), cumSum(q), 100*cum_rlong(q)/dv_SGAP(q));
        end
        cqrep('\n');

        % ---- T9: print (AU_PI_C - au_pi_ss), AU_PV_I, AU_S_GAP, AU_PI_GAP, AU_PIBAR at Q40/Q200 ----
        cqrep('T9 terminal check (Q40, Q200): (AU_PI_C-au_pi_ss) | AU_PV_I | AU_S_GAP | AU_PI_GAP | AU_PIBAR\n');
        for q = [40, 200]
            cqrep('  Q%-3d %+.6e | %+.6e | %+.6e | %+.6e | %+.6e\n', q, dv_PIC(q), dv_PVI(q), dv_SGAP(q), dv_PIGAP(q), dv_PIBAR(q));
        end
        cqrep('\n');
    end

    auspacOK = true;
catch ME
    auspacOK = false;
    allctrl = false;
    cqrep('M4 AUSPAC SGAP LEGS PROBE -- ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end

% ---- T10/P7 SCOPE, measured at END ----
[stHB1, hashOutB1] = system(sprintf('git -C %s hash-object auspac/model/consumption_joint.mod', REAL_REPO));
realHashAfter = strtrim(hashOutB1);
[stSB1, statusOutB1] = system(sprintf('git -C %s status --porcelain', REAL_REPO));
linesAfter = strsplit(statusOutB1, newline);
linesAfter = linesAfter(~cellfun(@isempty, linesAfter));
nonQQAfter = linesAfter(~cellfun(@(l) numel(l) >= 2 && strcmp(l(1:2), '??'), linesAfter));
% Set equality is asserted on the paths this scratch can REACH through its symlinks (archive/,
% data/, documentation/ -- m4_scratch_build.sh step 2; research/ is symlinked too but is
% being edited by concurrent DOCS steps and the probe only READS it, so it is disclosed, not
% asserted). auspac/ in the real repo has no filesystem relationship to this scratch.
reachable = @(L) L(cellfun(@(l) numel(l) > 3 && any(strncmp(strtrim(l(4:end)), {'archive/', 'data/', 'documentation/'}, 7)), L));
statusStableOK = isequal(sort(reachable(linesBefore)), sort(reachable(linesAfter)));   % START == END on the reachable set
cqrep('  reachable-path status lines (archive/ data/ documentation/): START %d, END %d\n', numel(reachable(linesBefore)), numel(reachable(linesAfter)));
scopeAfterOK = (stHB1 == 0) && (stSB1 == 0) && strncmp(realHashAfter, SHIPPED_HASH12, numel(SHIPPED_HASH12)) && statusStableOK;
hashStableOK = strcmp(realHashBefore, realHashAfter);
c9ok = scopeBeforeOK && scopeAfterOK && hashStableOK;
if ~c9ok
    allctrl = false;
    failNote = [failNote, sprintf('T10/C-M8 SCOPE FAIL: before=%d after=%d hashStable=%d; ', scopeBeforeOK, scopeAfterOK, hashStableOK)];
end
cqrep('\n--- T10/P7 SCOPE (REAL repo), measured at END ---\n');
cqrep('  hash-object auspac/model/consumption_joint.mod = %s (expect prefix %s, and == START''s %s) -- PASS=%d\n', ...
    realHashAfter, SHIPPED_HASH12, realHashBefore, strncmp(realHashAfter, SHIPPED_HASH12, numel(SHIPPED_HASH12)) && hashStableOK);
cqrep('  git status --porcelain: %d non-empty line(s), %d non-`??`; START==END (set) PASS=%d\n', numel(linesAfter), numel(nonQQAfter), statusStableOK);
cqrep('  C-M8/T10 overall PASS=%d (START=%d, END=%d, hash STABLE=%d, status STABLE=%d)\n\n', c9ok, scopeBeforeOK, scopeAfterOK, hashStableOK, statusStableOK);

if exist('auspacOK', 'var') && auspacOK && allctrl
    cqrep('M4b: MEASURED -- see per-shock blocks above (eps_ustar @Q10, eps_pop_bar @Q11, shares also @Q8); all identities/self-tests/US-half/cumulated PASS; REAL repo shipped hash + status unchanged START==END\n');
else
    cqrep('M4b: FAIL -- %s\n', failNote);
end
fclose(cqfid);
fprintf('m4_auspac_sgap_legs_probe: report written to %s\n', reportPath);
type(reportPath);


% ================================================================================================
% LOCAL FUNCTIONS (a script's local functions must follow all executable statements)
% ================================================================================================
function [s1, allctrl, failNote] = cq_run_norm_arm(sh, target, innov0, exon, init, T, last, sim0, rs, frep, allctrl, failNote)
% cq_run_norm_arm -- equivalence_battery.m:110-155's own two-pass-then-iterate normalisation,
% transcribed as literally as this context allows (P66/P40 K3), shared across both shocks.
% UNCHANGED from cq16_sgap_legs_probe.m (no T-anchor touches this function).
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
% cq_parse_labeled_line -- generic "label value" scraper (register §1.-322's lesson: split()/
% [^\n]* over strsplit()/.*). UNCHANGED from cq16_sgap_legs_probe.m (T7 re-points WHICH report
% is read, not how a line is parsed).
tok = regexp(line, '(\w+)\s+([+-]?\d+\.?\d*[eE][+-]?\d+)', 'tokens');
m = containers.Map();
for k = 1:numel(tok)
    m(tok{k}{1}) = str2double(tok{k}{2});
end
end
