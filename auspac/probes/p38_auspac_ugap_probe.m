% p38_auspac_ugap_probe -- LADDER ROW 3.8, a MEASUREMENT-first row (no model change). Tag 3.8A.
% STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_3_8_LABOUR_UGAP.md Sec1.3, ARM T (AUSPAC,
% the SHIPPED tree, compiled as it stands, NO EDIT). Runs T-L1..T-L6 for eps_ustar/eps_pop_bar.
%
% TEMPLATE: auspac/probes/m5_auspac_cpi_perm_probe.m's ARM-S skeleton (the amended T1 [S.primary]
% fix as C1; cq_run_norm_arm; the LHS-tagged C-M7-style compiled equation scan as C6; C-M9-style
% solver triple as C10; C-M10-style dbase pre-flight via c0dbase.name as C8; the LEVEL-2 flow
% discipline -- m3_propagate_filter returns the STATE, a diff(log) host needs l2flow of the level
% path; the self-test with yRef(1) BEFORE its loop; dates-object slicing). SINGLE ARM (no L/CF0/CF1
% dispatch -- this row's T-L6 sensitivity arms run WITHIN this same compiled session, never a
% separate scratch build).
%
% WHY MOST OF T-L1..T-L5's IDENTITIES NEED NO PROPAGATION FILTER. AU_N_LEVEL, AU_LFP_GAP, AU_N_HAT,
% AU_PIW_GAP, AU_PQ_TARGET, AU_PQ_O are THEMSELVES compiled endogenous STATES (each carries its own
% closed-loop law in consumption_joint.mod), so every identity check on them is a per-period
% ACCOUNTING reconstruction from the ACTUAL simulated dv() paths -- no isolated per-source
% propagation is needed because the state already IS the full recursion. The ONE exception is
% diff(log(AU_N)) (T-L3): AU_N's own host carries THREE own lags (au_n_pac_L1/L2/L3, via the
% AU_DLN_N1/N2/N3 chain), so ISOLATING one source's contribution (the C3 superposition control,
% mirroring M5's VIEW B) needs a THIRD-ORDER generalisation of m3_propagate_filter.m's single-lag
% recursion -- p38_arp_filter (a LOCAL function below, self-tested against m3_propagate_filter's
% OWN algebra at p=1 before any model object is touched, exactly M5's bECM=0-collapse idiom).
%
% CWD CONTRACT: a SCRIPT, matching m4/m5's own contract -- runs with CWD = auspac/model and
% M_/oo_/options_ ALREADY COMPILED by the runner. Re-asserts the solver triple immediately after.
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('auspac/probes/run_p38_auspac_ugap_probe.m')"

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), ...
    'p38_auspac_ugap_probe: CWD must be auspac/model (run via run_p38_auspac_ugap_probe.m)');

root = fileparts(pwd);                                 % auspac/ (self-resolved, real repo only)
repo = fileparts(root);                                % repo root
REAL_REPO = repo;

% ⛔⭐⭐ [row 3.8C, KEPT THROUGH THAT ROW'S REVERT AND DECLARED] THIS PATH WAS `..._3_8A.txt`
% AND A RE-RUN OVERWROTE IT: 439 lines of the file `PROVISIONAL_RULINGS.md:108-126` cites at
% :149/:326 (and STAGE_SPEC_3_8C_R22_BETA.md quotes) were replaced by a 195-line aborted run,
% restored only by file copy from HEAD. THE CITATION WOULD STILL HAVE RESOLVED, TO DIFFERENT
% NUMBERS -- the worst shape of this repo's dominant failure mode. The tag now names the RUN;
% a dated evidence file is written only when one is asked for explicitly.
reportTag  = getenv('P38_AUSPAC_TAG'); if isempty(reportTag), reportTag = 'LIVE'; end
reportPath = fullfile(REAL_REPO, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', ...
                      sprintf('p38_auspac_ugap_report_%s.txt', reportTag));

global M_ options_ %#ok<TLEV>
cqStamp = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
cqfid = fopen(reportPath, 'w');
cqrep = @(varargin) fprintf(cqfid, varargin{:}) + fprintf(varargin{:});
cqrep('AUSPAC 3.8A MEASUREMENT -- ladder row 3.8, LABOUR-side (no model change), ARM T auspac\n');
cqrep('STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_3_8_LABOUR_UGAP.md Sec1.3 (run stamp %s)\n\n', cqStamp);

% ---- SELF-TEST 1: m3_propagate_filter (single-lag), b0=1-rho b1=0 denom=1 collapse ----
addpath(fullfile(root, 'probes'));
rng(20260906); Hs = 50; fSelf = randn(Hs, 1); rhoSelf = 0.6609;
ySelf = m3_propagate_filter(fSelf, 1 - rhoSelf, 0, 1);
yRef = zeros(Hs, 1); yRef(1) = fSelf(1);   % the initial value MUST precede the loop (M5's run-1 fix)
for t = 2:Hs, yRef(t) = rhoSelf*yRef(t-1) + fSelf(t); end
selfTestErr = max(abs(ySelf - yRef));
selfTestOK = selfTestErr < 1e-14;
cqrep('SELF-TEST 1 (m3_propagate_filter, single-lag collapse): max|err|=%.3e -- PASS=%d\n', Hs, selfTestOK); %#ok<CTPCT>
cqrep('SELF-TEST 1 (m3_propagate_filter, single-lag collapse, H=%d): max|err|=%.3e -- PASS=%d\n', Hs, selfTestErr, selfTestOK);

% ---- SELF-TEST 2: p38_arp_filter (this file's OWN 3-lag generalisation) at p=1 must collapse
% BIT-IDENTICALLY to m3_propagate_filter's own recursion on the SAME synthetic path ----
yArp1 = p38_arp_filter(fSelf, 1 - rhoSelf, [0], 1);
selfTest2Err = max(abs(yArp1 - ySelf));
selfTest2OK = selfTest2Err < 1e-14;
cqrep('SELF-TEST 2 (p38_arp_filter at p=1 vs m3_propagate_filter): max|err|=%.3e -- PASS=%d\n', selfTest2Err, selfTest2OK);

% ---- SELF-TEST 3: p38_arp_filter genuinely uses THREE lags -- a synthetic AR(3) recursion
% checked against its own closed-form recursion, independent of m3_propagate_filter ----
b0Self3 = 0.31; bvecSelf3 = [0.22, -0.03, 0.05];
yArp3 = p38_arp_filter(fSelf, b0Self3, bvecSelf3, 1);
yRef3 = zeros(Hs,1); dRef3 = zeros(Hs,1);
for t = 1:Hs
    ylag = 0; if t>1, ylag = yRef3(t-1); end
    dsum = 0;
    for k = 1:3, if t-k>=1, dsum = dsum + bvecSelf3(k)*dRef3(t-k); end, end
    dRef3(t) = -b0Self3*ylag + dsum + fSelf(t);
    yRef3(t) = ylag + dRef3(t);
end
selfTest3Err = max(abs(yArp3 - yRef3));
selfTest3OK = selfTest3Err < 1e-14;
cqrep('SELF-TEST 3 (p38_arp_filter, genuine 3-lag recursion vs its own closed form): max|err|=%.3e -- PASS=%d\n\n', selfTest3Err, selfTest3OK);

options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;   % C10 (1 of 2)
cqrep('C10 (1 of 2) solver triple re-asserted post-compile: dynatol.f=%.3e dynatol.x=%.3e simul.maxit=%d\n', ...
    options_.dynatol.f, options_.dynatol.x, options_.simul.maxit);
cqrep('auspac recompiled OK (by the runner): endo %d | exo %d | param %d\n\n', M_.endo_nbr, M_.exo_nbr, numel(M_.param_names));

allctrl = selfTestOK && selfTest2OK && selfTest3OK; failNote = '';
if ~allctrl, failNote = 'SELF-TEST(S) FAILED; '; end
QS = [1 2 3 4 5 6 7 8 9 10 11 12 16 20 30 40 100 200];

% ================================================================================================
% C9 SCOPE (the T10-amended scope control + the L37C lesson): git hash/status AND AUSPAC object
% stamp (auspac/aux/auspac_model_object.json), asserted START==END, PLUS "no battery in flight"
% (no auspac/model/*.mod newer than the stamp's own 'generated' time) -- measured at START.
% ================================================================================================
[stH0, hashOut0] = system(sprintf('git -C %s hash-object auspac/model/consumption_joint.mod', REAL_REPO));
realHashBefore = strtrim(hashOut0);
[stS0, statusOut0] = system(sprintf('git -C %s status --porcelain', REAL_REPO));
linesBefore = strsplit(statusOut0, newline);
linesBefore = linesBefore(~cellfun(@isempty, linesBefore));
reachable = @(L) L(cellfun(@(l) numel(l) > 3 && any(strncmp(strtrim(l(4:end)), {'archive/', 'data/', 'documentation/'}, 7)), L));
tmoPath = fullfile(REAL_REPO, 'auspac', 'aux', 'auspac_model_object.json');
tmoTxt0 = fileread(tmoPath);
tmoStamp0 = regexp(tmoTxt0, '"generated"\s*:\s*"([^"]+)"', 'tokens', 'once');
tmoSha0 = regexp(tmoTxt0, '"mod_sha1"\s*:\s*"([^"]+)"', 'tokens', 'once');
modDir = fullfile(REAL_REPO, 'auspac', 'model');
modFiles = dir(fullfile(modDir, '*.mod'));
tmoGenTime0 = datenum(tmoStamp0{1}, 'yyyy-mm-ddTHH:MM:SS'); %#ok<DATNM>
newerThanStamp = {};
headIdentical = {};   % run-2 amendment (orchestrator, 2026-09-06): see below
for mfk = 1:numel(modFiles)
    if datenum(modFiles(mfk).datenum) > tmoGenTime0 + 1/86400   %#ok<DATNM> % 1s slack
        % run-2 amendment (orchestrator, 2026-09-06): a NEWER mtime on a TRACKED .mod whose
        % content hash equals HEAD's blob is a byte-identical restore (row 4b-M6 restored
        % consumption_joint_mce.mod from its snapshot after two ON runs), NOT a battery in
        % flight -- the control's object. Run 1 failed C9 on exactly that. Untracked/generated
        % .mod files keep the mtime rule.
        relp = ['auspac/model/' modFiles(mfk).name];
        [stT, ~] = system(sprintf('git -C %s ls-files --error-unmatch %s', REAL_REPO, relp));
        isHeadIdentical = false;
        if stT == 0
            [~, hW] = system(sprintf('git -C %s hash-object %s', REAL_REPO, relp));
            [~, hH] = system(sprintf('git -C %s rev-parse HEAD:%s', REAL_REPO, relp));
            isHeadIdentical = strcmp(strtrim(hW), strtrim(hH));
        end
        if isHeadIdentical
            headIdentical{end+1} = modFiles(mfk).name; %#ok<AGROW>
        else
            newerThanStamp{end+1} = modFiles(mfk).name; %#ok<AGROW>
        end
    end
end
noBatteryInFlight0 = isempty(newerThanStamp);
c9okStart = (stH0 == 0) && (stS0 == 0) && ~isempty(realHashBefore) && strcmp(tmoSha0{1}, realHashBefore);
cqrep('--- C9 SCOPE (real repo %s), measured at START ---\n', REAL_REPO);
cqrep('  hash-object consumption_joint.mod = %s\n', realHashBefore);
cqrep('  auspac_model_object.json: generated=%s mod_sha1=%s (== hash-object: %d)\n', tmoStamp0{1}, tmoSha0{1}, strcmp(tmoSha0{1}, realHashBefore));
cqrep('  no auspac/model/*.mod newer than the stamp (no battery in flight): %d', noBatteryInFlight0);
if ~noBatteryInFlight0, cqrep(' -- NEWER: %s', strjoin(newerThanStamp, ', ')); end
if ~isempty(headIdentical), cqrep(' -- NEWER mtime but HEAD-identical content (a restore, not a battery): %s', strjoin(headIdentical, ', ')); end
cqrep('\n');
nonQQBefore = linesBefore(~cellfun(@(l) numel(l) >= 2 && strcmp(l(1:2), '??'), linesBefore));
cqrep('  git status --porcelain: %d non-empty line(s), %d non-`??` (START; == END asserted below)\n', numel(linesBefore), numel(nonQQBefore));
for kk = 1:numel(nonQQBefore), cqrep('    %s\n', nonQQBefore{kk}); end
cqrep('  C9 (at START) PASS=%d\n\n', c9okStart && noBatteryInFlight0);
if ~(c9okStart && noBatteryInFlight0)
    allctrl = false;
    failNote = [failNote, 'C9 FAIL at START; ']; %#ok<AGROW>
end

% ================================================================================================
% C11: shipped Check Z count (evidence, not a wall -- clause 2) PRINTED at START, plus sha1 of the
% four standing pins/legs at both ends (M4's/M5's own standing disclosure gap, closed here).
% ================================================================================================
[~, czOut0] = system(sprintf('cd %s && python3 auspac/aux/check_equivalence.py 2>&1 | tail -3', REAL_REPO));
cqrep('--- C11 Check Z (shipped, PRINTED not asserted) at START ---\n%s\n', czOut0);
pinFiles = {'auspac/aux/equivalence_pin.txt', 'auspac/parity/equivalence_legs.csv', ...
            'auspac/parity/biphasic_legs.csv', 'auspac/aux/identity_history_pin.txt'};
sha1Before = struct();
for pfk = 1:numel(pinFiles)
    [~, shOut] = system(sprintf('shasum -a1 %s | cut -d" " -f1', fullfile(REAL_REPO, pinFiles{pfk})));
    sha1Before.(matlab.lang.makeValidName(pinFiles{pfk})) = strtrim(shOut);
    cqrep('  sha1 %s = %s\n', pinFiles{pfk}, strtrim(shOut));
end
cqrep('\n');

addpath(fullfile(root, 'parity'));
addpath(root);   % pval.m, pnames.m

try
    % ---- C8: dbase integrity pre-flight (sentinels via c0dbase.name, tail spread <= 1 quarter) ----
    c0dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
    c0dts = c0dbase.dates;
    c0sentinels = {'AU_N', 'AU_NSTAR_L', 'AU_NSUP_L', 'AU_UBAR', 'AU_U_GAP', 'AU_LFP_GAP', ...
                   'AU_W', 'AU_PROD_TR', 'AU_PIW_GAP', 'AU_PQ_NM'};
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
    cqrep('--- C8: dbase integrity pre-flight (tail spread <= 1 quarter) ---\n');
    for c0k = 1:numel(c0sentinels)
        if isnan(c0lastIdx(c0k)), cqrep('  %-12s MISSING\n', c0sentinels{c0k});
        else, cqrep('  %-12s last non-NaN = %s (tail gap %d q)\n', c0sentinels{c0k}, char(c0dts(c0lastIdx(c0k))), c0tailGap(c0k)); end
    end
    if ~c0OK
        allctrl = false;
        failNote = [failNote, sprintf('C8 dbase truncated (missing=%s); ', strjoin(c0missing, ','))];
        error('p38_auspac_ugap_probe: C8 FAIL -- dbase truncated');
    end
    cqrep('C8 PASS\n\n');

    T = 200;
    [init, innov0, exon, last, bdesc] = auspac_baseline(T); %#ok<ASGLU>
    sim0 = simul_backward_model(init, T, innov0);
    rs = (last+1):(last+T);
    assert(options_.dynatol.f == 1e-9 && options_.dynatol.x == 1e-12 && options_.simul.maxit == 200, ...
        'p38_auspac: C10 (2 of 2): canonical solver triple not asserted after auspac compile/baseline');
    cqrep('C10 (2 of 2) solver triple re-asserted after auspac_baseline: PASS\n\n');

    S = shock_defs('equivalence');
    IX = readtable(fullfile(REAL_REPO, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'shock_index.csv'), 'TextType', 'string');

    % ---- C6: compiled equation scan, VERBATIM, LHS-tagged (the C-M7 idiom) ----
    modTxt = fileread('consumption_joint.mod');
    % [^\]]* between the quoted name and the closing bracket admits a trailing ", rename='...'"
    % clause (present on AU_N_O/AU_PQ_O/AU_PIW_GAP/AU_TAU_GST_GAP/AU_W_O -- the port_pmx rename
    % idiom), which a bare '\]' immediately after the quote does not match.
    grabOne = @(nm) regexp(modTxt, ['name=''' nm '''[^\]]*\][^\n]*\n[^\n]*;'], 'match', 'once');
    ugapBlk = grabOne('AU_U_GAP'); nlevBlk = grabOne('AU_N_LEVEL'); lfpBlk = grabOne('AU_LFP_GAP');
    nstarBlk = grabOne('AU_NSTAR_L'); nBlk = regexp(modTxt, "name='AU_N'\][\s\S]*?res_AU_N;", 'match', 'once');
    noBlk = grabOne('AU_N_O'); ntargetBlk = grabOne('AU_N_TARGET'); nhatBlk = grabOne('AU_N_HAT');
    dpopBlk = grabOne('AU_DPOP_BAR'); pvuBlk = regexp(modTxt, "name='AU_PV_U'\][\s\S]*?;", 'match', 'once');
    piwBlk = grabOne('AU_PIW_GAP'); pqoBlk = grabOne('AU_PQ_O'); pqtargetBlk = grabOne('AU_PQ_TARGET');
    allBlk = {ugapBlk, nlevBlk, lfpBlk, nstarBlk, nBlk, noBlk, ntargetBlk, nhatBlk, dpopBlk, pvuBlk, piwBlk, pqoBlk, pqtargetBlk};
    allNames = {'AU_U_GAP','AU_N_LEVEL','AU_LFP_GAP','AU_NSTAR_L','AU_N','AU_N_O','AU_N_TARGET','AU_N_HAT','AU_DPOP_BAR','AU_PV_U','AU_PIW_GAP','AU_PQ_O','AU_PQ_TARGET'};
    for k = 1:numel(allBlk)
        if isempty(allBlk{k})
            allctrl = false; failNote = [failNote, sprintf('C6 FAIL -- %s not found; ', allNames{k})]; %#ok<AGROW>
        end
        cqrep('--- C6 compiled %s, VERBATIM ---\n%s\n\n', allNames{k}, allBlk{k});
    end
    popInDpop = numel(regexp(dpopBlk, '\<AU_POP_L\>', 'match'));
    c6b = (popInDpop == 0);
    if ~c6b, allctrl = false; failNote = [failNote, 'C6 FAIL -- AU_POP_L unexpectedly present in AU_DPOP_BAR law; ']; end %#ok<AGROW>
    cqrep('C6b: AU_POP_L occurs %d time(s) in AU_DPOP_BAR''s own law (expect 0, the orphan-AR(1) seam) -- PASS=%d\n\n', popInDpop, c6b);

    % ---- C7: unit-scan, structural (exactly ONE 100* in AU_U_GAP, ONE /100 in AU_LFP_GAP) ----
    n100InUgap = numel(regexp(ugapBlk, '100\*', 'match'));
    nDiv100InLfp = numel(regexp(lfpBlk, '/100', 'match'));
    c7ok = (n100InUgap == 1) && (nDiv100InLfp == 1);
    if ~c7ok, allctrl = false; failNote = [failNote, sprintf('C7 FAIL -- 100* in AU_U_GAP=%d, /100 in AU_LFP_GAP=%d; ', n100InUgap, nDiv100InLfp)]; end %#ok<AGROW>
    cqrep('C7 unit scan: exactly-ONE ''100*'' in AU_U_GAP (%d) ; exactly-ONE ''/100'' in AU_LFP_GAP (%d) -- PASS=%d\n\n', n100InUgap, nDiv100InLfp, c7ok);

    % ---- compiled coefficients (pval, never typed) ----
    au_ecm_pac_n = pval('au_ecm_pac_n'); au_emp_scale = pval('au_emp_scale');
    au_n_dpop_rho = pval('au_n_dpop_rho'); au_n_dy = pval('au_n_dy');
    au_n_hat_pop = pval('au_n_hat_pop'); au_n_hat_rho = pval('au_n_hat_rho'); au_n_hat_w = pval('au_n_hat_w');
    au_n_hat_y = pval('au_n_hat_y');
    au_n_pac_L1 = pval('au_n_pac_L1'); au_n_pac_L2 = pval('au_n_pac_L2'); au_n_pac_L3 = pval('au_n_pac_L3');
    au_n_ygap_sr = pval('au_n_ygap_sr'); au_phi_lfp = pval('au_phi_lfp');
    au_rho_lfp = pval('au_rho_lfp'); au_alpha_lfp_u = pval('au_alpha_lfp_u'); au_u_star_ss = pval('au_u_star_ss');
    au_pq_ulc = pval('au_pq_ulc'); au_pq_hat_tw = pval('au_pq_hat_tw');
    GN_const = pval('pac_n_component1_pac_growth_neutrality_correction');
    au_w_kappa = pval('au_w_kappa'); au_rho_ustar = pval('au_rho_ustar');
    cqrep('compiled coefficients (pval, never typed): au_ecm_pac_n=%.10f au_emp_scale=%.10f au_n_dpop_rho=%.10f au_n_dy=%.10f\n', ...
        au_ecm_pac_n, au_emp_scale, au_n_dpop_rho, au_n_dy);
    cqrep('  au_n_hat_pop=%.10f au_n_hat_rho=%.10f au_n_hat_w=%.10f au_n_hat_y=%.10f\n', au_n_hat_pop, au_n_hat_rho, au_n_hat_w, au_n_hat_y);
    cqrep('  au_n_pac_L1=%.10f au_n_pac_L2=%.10f au_n_pac_L3=%.10f au_n_ygap_sr=%.10f au_phi_lfp=%.10f\n', ...
        au_n_pac_L1, au_n_pac_L2, au_n_pac_L3, au_n_ygap_sr, au_phi_lfp);
    cqrep('  au_rho_lfp=%.10f au_alpha_lfp_u=%.10f au_u_star_ss=%.10f au_pq_ulc=%.10f au_pq_hat_tw=%.10f GN_const=%.10f au_w_kappa=%.10f au_rho_ustar=%.10f\n\n', ...
        au_rho_lfp, au_alpha_lfp_u, au_u_star_ss, au_pq_ulc, au_pq_hat_tw, GN_const, au_w_kappa, au_rho_ustar);

    % ---- AU_PV_U's AU_U_GAP(-1) coefficient: extracted with its /100 bridge CONFIRMED present in
    % the SAME regex match (the M5 defect this row must not repeat) ----
    coefUMatch = regexp(pvuBlk, '([+-]?[\d.]+)\*AU_U_GAP\(-1\)/100', 'tokens', 'once');
    assert(~isempty(coefUMatch), 'p38_auspac: AU_PV_U AU_U_GAP(-1)/100 term not found by regex (with its /100 bridge)');
    coefU = str2double(coefUMatch{1});
    cqrep('AU_PV_U on AU_U_GAP(-1)/100 (regex CONFIRMED /100 in the match, then applied explicitly): coef=%+.12f\n\n', coefU);

    % ---- DERIVED floors ----
    K_ugap = 1 + au_phi_lfp + 1;                          floor_ugap = max(2*K_ugap*options_.dynatol.f, 1e-12);
    K_nlevel = 2;                                          floor_nlevel = max(2*K_nlevel*options_.dynatol.f, 1e-12);
    K_lfp = au_rho_lfp + abs(au_alpha_lfp_u) + 1;          floor_lfp = max(2*K_lfp*options_.dynatol.f, 1e-12);
    K_nstarl = 2;                                          floor_nstarl = max(2*K_nstarl*options_.dynatol.f, 1e-12);
    K_dnm = au_ecm_pac_n + abs(au_n_pac_L1) + abs(au_n_pac_L2) + abs(au_n_pac_L3) + au_n_hat_w + 1 + 1;
    floor_dnm = max(2*K_dnm*options_.dynatol.f, 1e-12);
    floor_cumN = max(floor_dnm/(1 - (au_n_pac_L1+au_n_pac_L2+au_n_pac_L3)), 1e-12);
    K_target = au_n_hat_w + 1;                             floor_target = max(2*K_target*options_.dynatol.f, 1e-12);
    K_nhat = au_n_hat_rho + au_n_hat_y + au_n_hat_pop + 1;  floor_nhat = max(2*K_nhat*options_.dynatol.f, 1e-12);
    K_piwgap = 1 + 100 + 100 + 1;                          floor_piwgap = max(2*K_piwgap*options_.dynatol.f, 1e-12);
    K_pqtarget = 1 + au_pq_hat_tw + 1;                     floor_pqtarget = max(2*K_pqtarget*options_.dynatol.f, 1e-12);
    K_pqo = 1 + au_pq_ulc + 1;                             floor_pqo = max(2*K_pqo*options_.dynatol.f, 1e-12);
    cqrep(['DERIVED floors: K_ugap=%.4f->%.3e | K_nlevel=%.4f->%.3e | K_lfp=%.4f->%.3e | K_nstarl=%.4f->%.3e |\n' ...
           '  K_dnm=%.6f->%.3e | floor_cumN=%.3e | K_target=%.4f->%.3e | K_nhat=%.4f->%.3e |\n' ...
           '  K_piwgap=%.4f->%.3e | K_pqtarget=%.4f->%.3e | K_pqo=%.4f->%.3e\n\n'], ...
        K_ugap, floor_ugap, K_nlevel, floor_nlevel, K_lfp, floor_lfp, K_nstarl, floor_nstarl, ...
        K_dnm, floor_dnm, floor_cumN, K_target, floor_target, K_nhat, floor_nhat, ...
        K_piwgap, floor_piwgap, K_pqtarget, floor_pqtarget, K_pqo, floor_pqo);

    HT = 200;
    shockList = {'eps_ustar', 'eps_pop_bar'};

    % ---- C5 reproduction targets: RE-READ from equivalence_legs.csv fields 5/6 (AUSPAC, auspac_q),
    % never typed, and from m5_twin_cpi_perm_report_M5A_SHIPPED.txt:106 by regexp ----
    eqTxt = fileread(fullfile(REAL_REPO, 'auspac', 'parity', 'equivalence_legs.csv'));
    eqLines = strsplit(eqTxt, newline);
    c5Q1 = containers.Map('KeyType', 'char', 'ValueType', 'double');
    c5QN = containers.Map('KeyType', 'char', 'ValueType', 'double');
    for shN0 = shockList
        hit = eqLines(startsWith(eqLines, [shN0{1} ',unemployment_gap_pp,']));
        assert(numel(hit) == 1, 'p38_auspac: C5 live row count for %s/unemployment_gap_pp = %d', shN0{1}, numel(hit));
        f = split(hit{1}, ',');
        c5Q1(shN0{1}) = str2double(f{5});   % field 5 = auspac (its own argmax VALUE)
        % ⛔⭐⭐ [row 3.8C, KEPT THROUGH THAT ROW'S REVERT] THIS LINE ASSERTED `auspac_q == 1`, i.e.
        % IT ASSUMED THE DEFECT THE PROBE WAS BUILT TO MEASURE -- row 3.8C's repair moved the
        % AUSPAC's argmax off Q1 (to Q8 on both trend shocks) and the assert ABORTED the probe
        % before it could measure the repair. ⇒ a probe built around a defect encodes that
        % defect in its controls. The quarter is now READ from field 6 exactly as the value is
        % read from field 5; the control is unchanged in strength (it still reproduces the
        % battery's own number at the battery's own quarter, to 1e-6).
        c5QN(shN0{1}) = str2double(f{6});   % field 6 = auspac_q, READ not assumed
        assert(isfinite(c5QN(shN0{1})) && c5QN(shN0{1}) >= 1, ...
            'p38_auspac: C5 could not read auspac_q for %s (got %s)', shN0{1}, f{6});
    end
    % ⭐ RUN-3 AMENDMENT (§1.-336's own filed defect): P8 needs the CERTIFICATE's OWN path, which
    % `c5Q1` is NOT -- that map holds the AUSPAC's argmax value (field 5), the C5 reproduction target.
    % Reading it as "cert" printed AUSPAC-cert = -0.000000 on both shocks, which reads as a perfect
    % match rather than as a degenerate comparison. The certificate path is the standard-shock csv
    % the ARM P probe also reproduces; both sides now carry a PRINTED PROVENANCE and a control
    % (C-P8PROV) fails if they resolve to the same file.
    certQ = containers.Map('KeyType', 'char', 'ValueType', 'any');
    certSrc = containers.Map('KeyType', 'char', 'ValueType', 'char');
    for shN0 = shockList
        cpath = fullfile(REAL_REPO, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', [shN0{1} '.csv']);
        CT = readtable(cpath, 'TextType', 'string');
        cvar = CT.Properties.VariableNames;
        icol = find(strcmp(cvar, 'unemployment_gap_pp'), 1);
        assert(~isempty(icol), 'p38_auspac: unemployment_gap_pp absent from %s (P8 cert side)', cpath);
        certQ(shN0{1}) = CT{:, icol};
        certSrc(shN0{1}) = cpath;
    end
    p8provOK = ~strcmp(certSrc('eps_ustar'), fullfile(REAL_REPO, 'auspac', 'parity', 'equivalence_legs.csv'));
    cqrep('C-P8PROV (the two sides of P8 come from DIFFERENT files): auspac side = auspac/parity/equivalence_legs.csv field 5 (auspac) ; cert side = research/comparators/standard_shocks_2026-08-19/csv/<shock>.csv col unemployment_gap_pp -- PASS=%d\n\n', p8provOK);
    if ~p8provOK, allctrl = false; failNote = [failNote, 'C-P8PROV: P8 sides share a source; ']; end
    shippedTxt = fileread(fullfile(REAL_REPO, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'm5_twin_cpi_perm_report_M5A_SHIPPED.txt'));
    q6Match = regexp(shippedTxt, 'Q6\s+AU_U_GAP\s+([+-][\d.]+e[+-]\d+)\s*\|\s*AU_S_GAP\s+[+-][\d.]+e[+-]\d+\s*\|\s*AU_PIW_GAP\s+([+-][\d.]+e[+-]\d+)', 'tokens', 'once');
    assert(~isempty(q6Match), 'p38_auspac: C5 could not regexp SHIPPED.txt:106 for the AU_U_GAP/AU_PIW_GAP @Q6 pair');
    c5Q6_ugap = str2double(q6Match{1}); c5Q6_piwgap = str2double(q6Match{2});
    cqrep('C5 reproduction targets (RE-READ, never typed): eps_ustar Q1 AU_U_GAP=%.15f (equivalence_legs.csv) | eps_pop_bar Q1 AU_U_GAP=%.15f\n', ...
        c5Q1('eps_ustar'), c5Q1('eps_pop_bar'));
    cqrep('  eps_ustar Q6 AU_U_GAP=%.6e AU_PIW_GAP=%.6e (SHIPPED.txt:106, regexp)\n\n', c5Q6_ugap, c5Q6_piwgap);

    % ---- rho_pop, READ from au_pac.mod by regexp, never typed (T-L6 ramp arm) ----
    prodModTxt = fileread(fullfile(REAL_REPO, 'archive', 'au_pac.mod'));
    rhoPopMatch = regexp(prodModTxt, 'rho_pop\s*=\s*([\d.]+)', 'tokens', 'once');
    assert(~isempty(rhoPopMatch), 'p38_auspac: rho_pop not found in au_pac.mod by regexp');
    rho_pop_prod = str2double(rhoPopMatch{1});
    cqrep('T-L6 ramp arm: rho_pop = %.6f (READ from archive/au_pac.mod by regexp, never typed)\n\n', rho_pop_prod);

    % ================================================================================================
    % C4: the seam-2 self-test (the control that makes P2 falsifiable). A SEPARATE simulation fires
    % res_b_dpopbar at 1e-3 in Q1 (NOT eps_ustar/eps_pop_bar): AU_DPOP_BAR must become non-zero AND
    % AU_N_HAT must move by au_n_hat_pop x it. If it does not, the leg is not merely dead -- it is
    % not compiled, and P2's evidence (measured per-shock, above) is VOID. This DOES gate allctrl.
    % ================================================================================================
    iiDpop = find(strcmp(exon, 'res_b_dpopbar'), 1);
    assert(~isempty(iiDpop), 'p38_auspac: C4 -- res_b_dpopbar not found in M_.exo_names (exon)');
    X1c4 = innov0.data; X1c4(1, iiDpop) = X1c4(1, iiDpop) + 1e-3;
    s1C4 = simul_backward_model(init, T, dseries(X1c4, last+1, exon));
    dv_DPOPBAR_C4 = s1C4{'AU_DPOP_BAR'}(rs).data(1:5) - sim0{'AU_DPOP_BAR'}(rs).data(1:5);
    dv_NHAT_C4 = s1C4{'AU_N_HAT'}(rs).data(1:5) - sim0{'AU_N_HAT'}(rs).data(1:5);
    c4_dpopMoved = abs(dv_DPOPBAR_C4(1) - 1e-3) < 1e-9;
    c4_nhatMoved = abs(dv_NHAT_C4(2) - au_n_hat_pop*dv_DPOPBAR_C4(1)) < 1e-9;
    c4ok = c4_dpopMoved && c4_nhatMoved;
    if ~c4ok
        allctrl = false;
        failNote = [failNote, sprintf('C4 seam-2 self-test FAIL (dpopMoved=%d nhatMoved=%d) -- P2''s evidence is VOID; ', c4_dpopMoved, c4_nhatMoved)]; %#ok<AGROW>
    end
    cqrep('C4 seam-2 self-test (res_b_dpopbar fired 1e-3 @Q1, SEPARATE simulation): AU_DPOP_BAR@Q1=%.6e (expect ~1e-3) ; AU_N_HAT@Q2=%.6e vs au_n_hat_pop*AU_DPOP_BAR@Q1=%.6e -- PASS=%d\n\n', ...
        dv_DPOPBAR_C4(1), dv_NHAT_C4(2), au_n_hat_pop*dv_DPOPBAR_C4(1), c4ok);

    TOK = struct();

    for si = 1:numel(shockList)
        shName = shockList{si};
        shidx = find(strcmp({S.cert}, shName) & [S.primary], 1);   % T1, MANDATORY (C1)
        assert(~isempty(shidx), 'p38_auspac: %s: no PRIMARY arm found in shock_defs(''equivalence'')', shName);
        sh = S(shidx);
        ixr = IX(strcmp(IX.shock, shName), :); target = ixr.target_size;

        [s1, allctrl, failNote] = cq_run_norm_arm(sh, target, innov0, exon, init, T, last, sim0, rs, cqrep, allctrl, failNote);
        if isempty(s1)
            allctrl = false; failNote = [failNote, sprintf('%s: C1 liveness FAIL; ', shName)]; %#ok<AGROW>
            continue
        end

        dv = @(nm) s1{nm}(rs).data(1:HT) - sim0{nm}(rs).data(1:HT);
        lagv = @(v) [0; v(1:end-1)];

        dv_UGAP = dv('AU_U_GAP'); dv_NLEVEL = dv('AU_N_LEVEL'); dv_LFP = dv('AU_LFP_GAP');
        dv_RESUGAP = dv('res_AU_U_GAP'); dv_RESLFP = dv('res_AU_LFP_GAP');

        % ---- T-L1: AU_U_GAP = 100*(phi_lfp*AU_LFP_GAP - AU_N_LEVEL) + res (identity, C2) ----
        reconUgap = 100*(au_phi_lfp*dv_LFP - dv_NLEVEL) + dv_RESUGAP;
        residUgap = max(abs(reconUgap - dv_UGAP));
        okUgap = residUgap <= floor_ugap;
        if ~okUgap, allctrl = false; failNote = [failNote, sprintf('%s: T-L1 identity FAIL %.3e; ', shName, residUgap)]; end %#ok<AGROW>
        cqrep('=== %s T-L1 (AU_U_GAP identity): max|resid|=%.3e (floor %.3e) PASS=%d ===\n', shName, residUgap, floor_ugap, okUgap);

        lagUgap = lagv(dv_UGAP); lagLfp = lagv(dv_LFP);
        reconLfp = au_rho_lfp*lagLfp + au_alpha_lfp_u*lagUgap/100 + dv_RESLFP;
        residLfp = max(abs(reconLfp - dv_LFP));
        okLfp = residLfp <= floor_lfp;
        if ~okLfp, allctrl = false; failNote = [failNote, sprintf('%s: AU_LFP_GAP identity FAIL %.3e; ', shName, residLfp)]; end %#ok<AGROW>
        cqrep('  AU_LFP_GAP identity: max|resid|=%.3e (floor %.3e) PASS=%d\n', residLfp, floor_lfp, okLfp);

        % P1 is a PREDICTION (STAGE_SPEC Sec2) -- MET/NOT printed against its own band, never
        % gating allctrl (only C1-C11 controls gate; predictions are findings, not defects).
        p1PartQ1 = 100*au_phi_lfp*dv_LFP(1);
        p1PartOK = abs(p1PartQ1) <= floor_ugap;
        cqrep('  P1 (participation leg EXACTLY 0 @Q1): 100*phi_lfp*AU_LFP_GAP@Q1 = %+.3e -- MET=%d [PREDICTION]\n', p1PartQ1, p1PartOK);

        for qi = 1:numel(QS)
            q = QS(qi); if q > HT, continue, end
            cqrep('  Q%-3d AU_U_GAP %+.6e | -100*AU_N_LEVEL %+.3e | +100*phi_lfp*AU_LFP_GAP %+.3e | res %+.3e\n', ...
                q, dv_UGAP(q), -100*dv_NLEVEL(q), 100*au_phi_lfp*dv_LFP(q), dv_RESUGAP(q));
        end
        cqrep('\n');

        % ---- T-L2: -100*AU_N_LEVEL = -100*Dlog(AU_N) + 100*D(AU_NSTAR_L) (identity, C2) ----
        dv_logAN = log(s1{'AU_N'}(rs).data(1:HT)) - log(sim0{'AU_N'}(rs).data(1:HT));
        dv_NSTARL = dv('AU_NSTAR_L');
        reconNlevel = dv_logAN - dv_NSTARL;
        residNlevel2 = max(abs(reconNlevel - dv_NLEVEL));
        okNlevel2 = residNlevel2 <= floor_nlevel;
        if ~okNlevel2, allctrl = false; failNote = [failNote, sprintf('%s: T-L2 AU_N_LEVEL identity FAIL %.3e; ', shName, residNlevel2)]; end %#ok<AGROW>
        cqrep('=== %s T-L2 (AU_N_LEVEL = log(AU_N) - AU_NSTAR_L): max|resid|=%.3e (floor %.3e) PASS=%d ===\n', shName, residNlevel2, floor_nlevel, okNlevel2);

        dv_NSUPL = dv('AU_NSUP_L');
        dv_logUbarTerm = log(1 - s1{'AU_UBAR_EFF'}(rs).data(1:HT)/100) - log(1 - sim0{'AU_UBAR_EFF'}(rs).data(1:HT)/100);
        reconNstarl = dv_NSUPL + dv_logUbarTerm;
        residNstarl = max(abs(reconNstarl - dv_NSTARL));
        okNstarl = residNstarl <= floor_nstarl;
        if ~okNstarl, allctrl = false; failNote = [failNote, sprintf('%s: AU_NSTAR_L identity FAIL %.3e; ', shName, residNstarl)]; end %#ok<AGROW>
        cqrep('  AU_NSTAR_L = AU_NSUP_L + log(1-AU_UBAR_EFF/100): max|resid|=%.3e (floor %.3e) PASS=%d\n', residNstarl, floor_nstarl, okNstarl);

        % P1 (PREDICTION): MET/NOT against its own band, never gating allctrl.
        p1TrendQ1 = 100*dv_NSTARL(1); p1EmpQ1 = -100*dv_logAN(1);
        if strcmp(shName, 'eps_ustar')
            p1ok = abs(p1TrendQ1 - 1.047) <= 0.02 && abs(p1EmpQ1) <= 0.05;
        else
            p1ok = abs(p1TrendQ1 - 1.000) <= 0.005 && abs(p1EmpQ1) <= 0.05;
        end
        cqrep('  P1 @Q1: 100*D(AU_NSTAR_L)=%+.6f pp ; -100*Dlog(AU_N)=%+.6f pp -- MET=%d [PREDICTION]\n\n', p1TrendQ1, p1EmpQ1, p1ok);

        for qi = 1:numel(QS)
            q = QS(qi); if q > HT, continue, end
            cqrep('  Q%-3d -100*AU_N_LEVEL %+.6e | -100*Dlog(AU_N) %+.3e | +100*D(AU_NSTAR_L) %+.3e | [NSUPL %+.3e | log(1-UBAREFF/100) %+.3e]\n', ...
                q, -100*dv_NLEVEL(q), -100*dv_logAN(q), 100*dv_NSTARL(q), 100*dv_NSUPL(q), 100*dv_logUbarTerm(q));
        end
        cqrep('\n');

        % ---- T-L3: diff(log(AU_N)) accounting identity + isolated per-source superposition (C3) ----
        dv_TARGET = dv('AU_N_TARGET'); dv_NO = dv('AU_N_O'); dv_NHAT = dv('AU_N_HAT');
        dv_PEO = dv('pe_n_o'); dv_PEHAT = dv('pe_n_hat'); dv_YHATNMDEM = dv('AU_YHAT_NM_DEM');
        dv_RESN = dv('res_AU_N');

        reconNO_target = dv_NO + au_n_hat_w*dv_NHAT;
        residTarget = max(abs(reconNO_target - dv_TARGET));
        okTarget = residTarget <= floor_target;
        if ~okTarget, allctrl = false; failNote = [failNote, sprintf('%s: AU_N_TARGET split FAIL %.3e; ', shName, residTarget)]; end %#ok<AGROW>
        cqrep('=== %s T-L3 (AU_N_TARGET = AU_N_O + au_n_hat_w*AU_N_HAT): max|resid|=%.3e (floor %.3e) PASS=%d ===\n', shName, residTarget, floor_target, okTarget);

        diffANO = dv_NO - lagv(dv_NO);
        d_actual = dv_logAN - lagv(dv_logAN);
        eECM = au_ecm_pac_n*(lagv(dv_TARGET) - lagv(dv_logAN));
        eGN = GN_const * lagv(diffANO);
        eYGAP = au_n_ygap_sr * dv_YHATNMDEM;
        eL1 = au_n_pac_L1 * lagv(d_actual);
        eL2 = au_n_pac_L2 * lagv(lagv(d_actual));
        eL3 = au_n_pac_L3 * lagv(lagv(lagv(d_actual)));
        reconD = eECM + eL1 + eL2 + eL3 + dv_PEO + eGN + au_n_hat_w*dv_PEHAT + eYGAP + dv_RESN;
        residD = max(abs(reconD - d_actual));
        okD = residD <= floor_dnm;
        if ~okD, allctrl = false; failNote = [failNote, sprintf('%s: diff(log(AU_N)) accounting identity FAIL %.3e; ', shName, residD)]; end %#ok<AGROW>
        cqrep('  diff(log(AU_N)) accounting identity: max|resid|=%.3e (floor %.3e) PASS=%d\n', residD, floor_dnm, okD);

        f_TARGET = au_ecm_pac_n * lagv(dv_TARGET);
        f_PEO = dv_PEO; f_PEHAT = au_n_hat_w * dv_PEHAT; f_GN = eGN; f_YGAP = eYGAP; f_RES = dv_RESN;
        bvecN = [au_n_pac_L1, au_n_pac_L2, au_n_pac_L3];
        y_TARGET = p38_arp_filter(f_TARGET, au_ecm_pac_n, bvecN, 1);
        y_PEO    = p38_arp_filter(f_PEO,    au_ecm_pac_n, bvecN, 1);
        y_PEHAT  = p38_arp_filter(f_PEHAT,  au_ecm_pac_n, bvecN, 1);
        y_GN     = p38_arp_filter(f_GN,     au_ecm_pac_n, bvecN, 1);
        y_YGAP   = p38_arp_filter(f_YGAP,   au_ecm_pac_n, bvecN, 1);
        y_RES    = p38_arp_filter(f_RES,    au_ecm_pac_n, bvecN, 1);
        ySumN = y_TARGET + y_PEO + y_PEHAT + y_GN + y_YGAP + y_RES;
        residCumN = max(abs(ySumN - dv_logAN));
        okCumN = residCumN <= floor_cumN;
        if ~okCumN, allctrl = false; failNote = [failNote, sprintf('%s: C3 diff(log(AU_N)) superposition FAIL %.3e; ', shName, residCumN)]; end %#ok<AGROW>
        cqrep('  C3 isolated per-source superposition (p38_arp_filter, 3 lags): max|resid|=%.3e (floor %.3e) PASS=%d\n\n', residCumN, floor_cumN, okCumN);

        cqrep('=== %s: T-L3 per-source table (quarter | log(AU_N) dv | TARGET | PEO | PEHAT | GN | YGAP | RES) ===\n', shName);
        for qi = 1:numel(QS)
            q = QS(qi); if q > HT, continue, end
            cqrep('  Q%-3d dv_logAN %+.6e | TARGET %+.3e | PEO %+.3e | PEHAT %+.3e | GN %+.3e | YGAP %+.3e | RES %+.3e\n', ...
                q, dv_logAN(q), y_TARGET(q), y_PEO(q), y_PEHAT(q), y_GN(q), y_YGAP(q), y_RES(q));
        end
        cqrep('\n');

        % ---- T-L4: AU_N_HAT split + AU_DPOP_BAR printed (P2) ----
        dv_YHATNM = dv('AU_YHAT_NM'); dv_DPOPBAR = dv('AU_DPOP_BAR'); dv_RESNHAT = dv('res_b_nhat');
        lagNhat = lagv(dv_NHAT); lagYhatNm = lagv(dv_YHATNM); lagDpopBar = lagv(dv_DPOPBAR);
        legAR = au_n_hat_rho*lagNhat; legAY = au_n_hat_y*lagYhatNm; legAPOP = au_n_hat_pop*lagDpopBar;
        reconNhat = legAR + legAY + legAPOP + dv_RESNHAT;
        residNhat2 = max(abs(reconNhat - dv_NHAT));
        okNhat2 = residNhat2 <= floor_nhat;
        if ~okNhat2, allctrl = false; failNote = [failNote, sprintf('%s: AU_N_HAT identity FAIL %.3e; ', shName, residNhat2)]; end %#ok<AGROW>
        cqrep('=== %s T-L4 (AU_N_HAT identity): max|resid|=%.3e (floor %.3e) PASS=%d ===\n', shName, residNhat2, floor_nhat, okNhat2);

        % P2 (PREDICTION): MET/NOT against its own floor, never gating allctrl (the seam-2
        % falsifier is C4, a SEPARATE simulation firing res_b_dpopbar -- not run in this sweep).
        maxAbsDpop = max(abs(dv_DPOPBAR));
        p2ok = maxAbsDpop <= floor_nhat;
        cqrep('  P2 (AU_DPOP_BAR identically 0 on this shock): max|dv| = %.6e (floor %.3e) -- MET=%d [PREDICTION]\n', maxAbsDpop, floor_nhat, p2ok);
        for qi = 1:numel(QS)
            q = QS(qi); if q > HT, continue, end
            cqrep('  Q%-3d AU_N_HAT %+.6e | AR %+.3e | au_n_hat_y*AU_YHAT_NM(-1) %+.3e | au_n_hat_pop*AU_DPOP_BAR(-1) %+.3e | AU_DPOP_BAR %+.6e\n', ...
                q, dv_NHAT(q), legAR(q), legAY(q), legAPOP(q), dv_DPOPBAR(q));
        end
        cqrep('\n');

        % ---- T-L5: downstream chain, print + identities on AU_PIW_GAP / AU_PQ_TARGET / AU_PQ_O ----
        dv_PIWGAP = dv('AU_PIW_GAP'); dv_RESPIWGAP = dv('res_AU_PIW_GAP'); dv_PIBAR = dv('AU_PIBAR');
        dv_PRODTR = dv('AU_PROD_TR'); dv_PVU = dv('AU_PV_U'); dv_SGAP5 = dv('AU_S_GAP');
        dv_PQO = dv('AU_PQ_O'); dv_PQHAT = dv('AU_PQ_HAT'); dv_PQTARGET = dv('AU_PQ_TARGET');
        dv_RESPQO = dv('res_AU_PQ_O'); dv_PIC5 = dv('AU_PI_C'); dv_PIAU5 = dv('AU_PI_AU');

        dlogW = log(s1{'AU_W'}(rs).data(1:HT)) - log(sim0{'AU_W'}(rs).data(1:HT));
        dflowLogW = dlogW - lagv(dlogW);
        dflowProdTR = dv_PRODTR - lagv(dv_PRODTR);
        reconPiwgap = dv_RESPIWGAP + 100*(dflowLogW - dflowProdTR) - dv_PIBAR;
        residPiwgap = max(abs(reconPiwgap - dv_PIWGAP));
        okPiwgap = residPiwgap <= floor_piwgap;
        if ~okPiwgap, allctrl = false; failNote = [failNote, sprintf('%s: AU_PIW_GAP identity FAIL %.3e; ', shName, residPiwgap)]; end %#ok<AGROW>
        cqrep('=== %s T-L5 (AU_PIW_GAP identity): max|resid|=%.3e (floor %.3e) PASS=%d ===\n', shName, residPiwgap, floor_piwgap, okPiwgap);

        termUgapAlone = coefU * lagv(dv_UGAP) / 100;   % explicit /100 bridge, applied in code (never left inside a regex match)
        reconPqtarget = dv_PQO + au_pq_hat_tw*dv_PQHAT;
        residPqtarget = max(abs(reconPqtarget - dv_PQTARGET));
        okPqtarget = residPqtarget <= floor_pqtarget;
        if ~okPqtarget, allctrl = false; failNote = [failNote, sprintf('%s: AU_PQ_TARGET identity FAIL %.3e; ', shName, residPqtarget)]; end %#ok<AGROW>
        cqrep('  AU_PQ_TARGET = AU_PQ_O + au_pq_hat_tw*AU_PQ_HAT: max|resid|=%.3e (floor %.3e) PASS=%d\n', residPqtarget, floor_pqtarget, okPqtarget);

        dlogWlevel = log(s1{'AU_W'}(rs).data(1:HT)) - log(sim0{'AU_W'}(rs).data(1:HT));   % LEVEL, not flow
        reconPqo = dv_RESPQO + au_pq_ulc*(lagv(dlogWlevel) - lagv(dv_PRODTR));
        residPqo = max(abs(reconPqo - dv_PQO));
        okPqo = residPqo <= floor_pqo;
        if ~okPqo, allctrl = false; failNote = [failNote, sprintf('%s: AU_PQ_O identity FAIL %.3e; ', shName, residPqo)]; end %#ok<AGROW>
        cqrep('  AU_PQ_O = res + au_pq_ulc*(log(AU_W(-1))-AU_PROD_TR(-1)) [the M6 by-product split]: max|resid|=%.3e (floor %.3e) PASS=%d\n\n', residPqo, floor_pqo, okPqo);

        pq1 = log(s1{'AU_PQ_NM'}(last:(last+HT)).data);
        pq0 = log(sim0{'AU_PQ_NM'}(last:(last+HT)).data);
        dlogPQNM_dev = diff(pq1) - diff(pq0);

        cqrep('=== %s: T-L5 downstream chain (quarter | AU_PV_U | U_GAP(-1)/100 term | AU_PIW_GAP | AU_PQ_O | 0.01*AU_PQ_HAT | AU_PQ_TARGET | 100*dlog(PQ_NM) | AU_PI_C | AU_PI_AU) ===\n', shName);
        for qi = 1:numel(QS)
            q = QS(qi); if q > HT, continue, end
            cqrep('  Q%-3d AU_PV_U %+.6e | ugapTerm %+.3e | AU_PIW_GAP %+.6e | AU_PQ_O %+.3e | 0.01*AU_PQ_HAT %+.3e | AU_PQ_TARGET %+.3e | 100dlogPQNM %+.3e | AU_PI_C %+.3e | AU_PI_AU %+.3e\n', ...
                q, dv_PVU(q), termUgapAlone(q), dv_PIWGAP(q), dv_PQO(q), 0.01*dv_PQHAT(q), dv_PQTARGET(q), 100*dlogPQNM_dev(q), dv_PIC5(q), dv_PIAU5(q));
        end
        cqrep('\n');

        % ---- C5: reproduction of AU_U_GAP@Q1 against equivalence_legs.csv (never typed) ----
        c5q = c5QN(shName);                    % the quarter is READ (field 6), never assumed
        c5errQ1 = abs(dv_UGAP(c5q) - c5Q1(shName));
        c5okQ1 = c5errQ1 < 1e-6;
        if ~c5okQ1, allctrl = false; failNote = [failNote, sprintf('%s: C5 argmax reproduction FAIL |diff|=%.3e; ', shName, c5errQ1)]; end %#ok<AGROW>
        cqrep('C5 (argmax reproduction, equivalence_legs.csv fields 5/6, never typed): AU_U_GAP@Q%d=%.15f vs %.15f (|diff|=%.3e) -- PASS=%d\n', ...
            c5q, dv_UGAP(c5q), c5Q1(shName), c5errQ1, c5okQ1);
        p7err = NaN;
        if strcmp(shName, 'eps_ustar')
            c5errQ6 = abs(dv_UGAP(6) - c5Q6_ugap);
            c5okQ6 = c5errQ6 < 1e-6;
            if ~c5okQ6, allctrl = false; failNote = [failNote, sprintf('%s: C5 Q6 reproduction FAIL |diff|=%.3e; ', shName, c5errQ6)]; end %#ok<AGROW>
            cqrep('C5 (Q6 reproduction, SHIPPED.txt:106, never typed): AU_U_GAP@Q6=%.6e vs %.6e (|diff|=%.3e) -- PASS=%d\n', ...
                dv_UGAP(6), c5Q6_ugap, c5errQ6, c5okQ6);
            p7err = abs(dv_PIWGAP(6) - c5Q6_piwgap);
            p7c5ok = p7err < 1e-6;
            if ~p7c5ok, allctrl = false; failNote = [failNote, sprintf('%s: C5 AU_PIW_GAP@Q6 reproduction FAIL |diff|=%.3e; ', shName, p7err)]; end %#ok<AGROW>
            cqrep('C5 (Q6 reproduction, SHIPPED.txt:106, never typed): AU_PIW_GAP@Q6=%.6e vs %.6e (|diff|=%.3e) -- PASS=%d\n', ...
                dv_PIWGAP(6), c5Q6_piwgap, p7err, p7c5ok);
        end
        cqrep('\n');

        % ---- P7 (PREDICTION): LEVEL route (AU_PQ_O) dominates FLOW route (0.01*AU_PQ_HAT); the
        % direct u-leg is negligible. Never gates allctrl (the AU_PIW_GAP@Q6 reproduction itself
        % is C5, above, and DOES gate). ----
        p7dom6 = abs(dv_PQO(6)) > abs(0.01*dv_PQHAT(6));
        p7dom8 = abs(dv_PQO(8)) > abs(0.01*dv_PQHAT(8));
        directUleg = -0.021 * lagv(dv_UGAP)/100 * 0.01;   % au_pq_hat_u=-0.021 * AU_U_GAP(-1)/100 * au_pq_hat_tw
        p7uNegl = max(abs(directUleg)) <= 1e-05;
        p7ok = p7dom6 && p7dom8 && p7uNegl;
        cqrep('P7: LEVEL>FLOW @Q6=%d @Q8=%d ; direct u-leg negligible (max|.|<=1e-5)=%d -- MET=%d [PREDICTION]\n\n', ...
            p7dom6, p7dom8, p7uNegl, p7ok);

        % ---- P6 (PREDICTION): Q6 sign reversal is EMPLOYMENT, not participation. Never gates
        % allctrl (a finding, not a control). ----
        partShareQ6 = 100*au_phi_lfp*dv_LFP(6);
        empShareQ6 = -100*dv_logAN(6);
        p6ok = partShareQ6 >= -0.40 && partShareQ6 <= -0.05 && abs(partShareQ6) < abs(dv_UGAP(6));
        cqrep('P6 @Q6: participation leg=%+.6f pp (predicted [-0.40,-0.05], |.|<total) ; employment leg=%+.6f pp ; AU_U_GAP=%+.6f -- MET=%d [PREDICTION]\n\n', ...
            partShareQ6, empShareQ6, dv_UGAP(6), p6ok);

        % ---- P8: stated arithmetic (not a run) -- signed repair direction on AU_PIW_GAP.
        % A repair moves AU_U_GAP FROM AUSPAC TOWARD cert, i.e. by (cert - AUSPAC); each pp of that
        % move changes AU_PIW_GAP by -au_w_kappa/100 pp (the wage curve's own coefficient,
        % au_w_kappa=289.8781, /100 bridge visible) -- arithmetic only, no run. ----
        % ⭐ RUN-3 AMENDMENT (§1.-336): the cert side is the certificate's OWN path (certQ), never
        % c5Q1 (AUSPAC's C5 target); and the loading is the FULL chain the spec derives at :56 --
        % AU_PV_U reads +0.063269927274*AU_U_GAP(-1)/100 and the wage host reads
        % -au_w_kappa*AU_PV_U/100, so per pp of AU_U_GAP the move on AU_PIW_GAP (pp) is
        % -au_w_kappa*au_pvu_ugap/100/100*100 = -0.183406, NOT -au_w_kappa/100 = -2.898781 (15.8x).
        au_pvu_ugap = 0.063269927274;   % READ below from the compiled AU_PV_U line, asserted
        pvuLine = regexp(modTxt, '^\s*AU_PV_U\s*=[^\n]*$', 'match', 'once', 'lineanchors');
        pvuTok = regexp(pvuLine, '([+-]?[0-9]+\.[0-9]+)\*AU_U_GAP\(-1\)/100', 'tokens', 'once');
        assert(~isempty(pvuTok), 'p38_auspac: could not read AU_PV_U''s AU_U_GAP loading (P8 chain)');
        au_pvu_ugap = str2double(pvuTok{1});
        piwPerPP = -au_w_kappa * au_pvu_ugap / 100 / 100 * 100;   % pp of AU_PIW_GAP per pp of AU_U_GAP
        certPath = certQ(shName);
        for qq = [1 6]
            gapQ = dv_UGAP(qq) - certPath(qq);          % auspac minus cert, pp (>0 = auspac too HIGH)
            piwgapMoveQ = piwPerPP * (-gapQ);           % the repair moves u_gap by (cert - auspac)
            cqrep('P8 (stated arithmetic, not a run) @Q%d: AU_U_GAP auspac=%+.6f [equivalence path] cert=%+.6f [%s] (auspac-cert=%+.6f pp) ; a repair to cert implies AU_PIW_GAP moves by %+.6f pp (loading %+.6f pp/pp = -au_w_kappa*%.12f/100/100*100)\n', ...
                qq, dv_UGAP(qq), certPath(qq), 'standard_shocks csv', gapQ, piwgapMoveQ, piwPerPP, au_pvu_ugap);
        end
        cqrep('\n');

        TOK.(matlab.lang.makeValidName(shName)) = struct('ugapQ1', dv_UGAP(1), 'ugapQ6', dv_UGAP(6));

        % ============================================================================
        % T-L6 SENSITIVITY ARMS (NOT scored, NOT written to any csv) -- printed in a
        % clearly-labelled section at the end of each shock's block.
        % ============================================================================
        if strcmp(shName, 'eps_ustar')
            shidxB = find(strcmp({S.cert}, 'eps_ustar') & strcmp({S.arm}, 'B'), 1);
            assert(~isempty(shidxB), 'p38_auspac: T-L6 -- eps_ustar ARM B not found in shock_defs');
            shB = S(shidxB);
            [s1B, allctrl, failNote] = cq_run_norm_arm(shB, target, innov0, exon, init, T, last, sim0, rs, cqrep, allctrl, failNote);
            if ~isempty(s1B)
                dv_UGAP_B = s1B{'AU_U_GAP'}(rs).data(1:HT) - sim0{'AU_U_GAP'}(rs).data(1:HT);
                cqrep('--- T-L6 SENSITIVITY (eps_ustar ARM B, decay at rho_ustar=0.97) -- NOT scored, NOT written to any csv ---\n');
                for qi = 1:numel(QS)
                    q = QS(qi); if q > HT, continue, end
                    cqrep('  Q%-3d AU_U_GAP %+.6e\n', q, dv_UGAP_B(q));
                end
                cqrep('\n');
            end
        else
            [s1R, allctrl, failNote] = p38_run_ramp_arm({'AU_POP_L', 'AU_NSUP_L', 'AU_LSUP_L'}, rho_pop_prod, target, ...
                innov0, exon, init, T, last, sim0, rs, cqrep, allctrl, failNote);
            if ~isempty(s1R)
                dv_UGAP_R = s1R{'AU_U_GAP'}(rs).data(1:HT) - sim0{'AU_U_GAP'}(rs).data(1:HT);
                cqrep('--- T-L6 SENSITIVITY (eps_pop_bar RAMP, production''s rho_pop=%.4f cumulation) -- NOT scored, NOT written to any csv ---\n', rho_pop_prod);
                for qi = 1:numel(QS)
                    q = QS(qi); if q > HT, continue, end
                    cqrep('  Q%-3d AU_U_GAP %+.6e\n', q, dv_UGAP_R(q));
                end
                cqrep('\n');
            end
        end
    end

    auspacOK = true;
catch ME
    auspacOK = false;
    allctrl = false;
    cqrep('P38 AUSPAC UGAP PROBE -- ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end

% ---- C9 SCOPE, measured at END ----
[stH1, hashOut1] = system(sprintf('git -C %s hash-object auspac/model/consumption_joint.mod', REAL_REPO));
realHashAfter = strtrim(hashOut1);
[stS1, statusOut1] = system(sprintf('git -C %s status --porcelain', REAL_REPO));
linesAfter = strsplit(statusOut1, newline);
linesAfter = linesAfter(~cellfun(@isempty, linesAfter));
statusStableOK = isequal(sort(reachable(linesBefore)), sort(reachable(linesAfter)));
hashStableOK = strcmp(realHashBefore, realHashAfter);
c9okEnd = (stH1==0) && (stS1==0) && ~isempty(realHashAfter) && statusStableOK && hashStableOK;
cqrep('--- C9 SCOPE, measured at END ---\n');
cqrep('  hash-object = %s (== START''s %s: %d)\n', realHashAfter, realHashBefore, hashStableOK);
cqrep('  reachable-path status lines: START %d, END %d ; set-equal: %d\n', numel(reachable(linesBefore)), numel(reachable(linesAfter)), statusStableOK);
cqrep('  C9 (at END) overall PASS=%d\n\n', c9okEnd);
if ~c9okEnd
    allctrl = false;
    failNote = [failNote, sprintf('C9 FAIL at END: hashStable=%d statusStable=%d; ', hashStableOK, statusStableOK)]; %#ok<AGROW>
end

% ---- C11: Check Z + pin sha1, measured at END (evidence, not a wall) ----
[~, czOut1] = system(sprintf('cd %s && python3 auspac/aux/check_equivalence.py 2>&1 | tail -3', REAL_REPO));
cqrep('--- C11 Check Z (shipped, PRINTED not asserted) at END ---\n%s\n', czOut1);
allSha1Stable = true;
for pfk = 1:numel(pinFiles)
    [~, shOut] = system(sprintf('shasum -a1 %s | cut -d" " -f1', fullfile(REAL_REPO, pinFiles{pfk})));
    shAfter = strtrim(shOut);
    stable = strcmp(shAfter, sha1Before.(matlab.lang.makeValidName(pinFiles{pfk})));
    allSha1Stable = allSha1Stable && stable;
    cqrep('  sha1 %s = %s (== START: %d)\n', pinFiles{pfk}, shAfter, stable);
end
cqrep('  all four pins/legs byte-identical START==END: %d\n\n', allSha1Stable);
if ~allSha1Stable
    allctrl = false;
    failNote = [failNote, 'C11 pin/leg sha1 NOT stable START==END; ']; %#ok<AGROW>
end

if exist('auspacOK', 'var') && auspacOK && allctrl
    U = TOK.eps_ustar; PB = TOK.eps_pop_bar;
    cqrep('P38b: MEASURED -- eps_ustar AU_U_GAP@Q1=%+.6e AU_U_GAP@Q6=%+.6e | eps_pop_bar AU_U_GAP@Q1=%+.6e AU_U_GAP@Q6=%+.6e | all identities PASS both shocks, C9/C11 stable\n', ...
        U.ugapQ1, U.ugapQ6, PB.ugapQ1, PB.ugapQ6);
else
    cqrep('P38b: FAIL -- %s\n', failNote);
end
fclose(cqfid);
fprintf('p38_auspac_ugap_probe: report written to %s\n', reportPath);


% ================================================================================================
% LOCAL FUNCTIONS (a script's local functions must follow all executable statements)
% ================================================================================================
function y = p38_arp_filter(f, b0, bvec, denom)
% p38_arp_filter -- THIS FILE's OWN third-order generalisation of m3_propagate_filter.m's
% single-lag recursion, needed because AU_N's own host (diff(log(AU_N))) carries THREE own lags
% (au_n_pac_L1/L2/L3, via the AU_DLN_N1/N2/N3 chain) -- one exogenous SOURCE f fed ALONE through
% the host's own closed-loop filter, zero initial conditions:
%   d_t = (-b0*y_{t-1} + sum_k bvec(k)*d_{t-k} + f_t)/denom ; y_t = y_{t-1} + d_t
% At p=1 (bvec a scalar) this collapses BIT-IDENTICALLY to m3_propagate_filter(f,b0,bvec,denom)
% (SELF-TEST 2, this file's own header). Summing this function's output over every source in
% AU_N's own equation reproduces the actual log(AU_N) deviation path EXACTLY (superposition of a
% linear recursion) -- the C3 control asserts that sum against the actual path.
H = numel(f); p = numel(bvec);
d = zeros(H, 1); y = zeros(H, 1);
for t = 1:H
    ylag = 0; if t > 1, ylag = y(t-1); end
    dsum = 0;
    for k = 1:p
        if t - k >= 1, dsum = dsum + bvec(k)*d(t-k); end
    end
    d(t) = (-b0*ylag + dsum + f(t)) / denom;
    y(t) = ylag + d(t);
end
end

function [s1, allctrl, failNote] = cq_run_norm_arm(sh, target, innov0, exon, init, T, last, sim0, rs, frep, allctrl, failNote)
% UNCHANGED from m4_auspac_sgap_legs_probe.m / m5_auspac_cpi_perm_probe.m's own copy.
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

function [s1, allctrl, failNote] = p38_run_ramp_arm(exoNames, rhoPop, target, innov0, exon, init, T, last, sim0, rs, frep, allctrl, failNote)
% p38_run_ramp_arm -- T-L6's eps_pop_bar RAMP sensitivity arm: applies production's own rho_pop
% cumulation profile scale*(1-rhoPop.^t), t=1..T, to exoNames (AU_POP_L/AU_NSUP_L/AU_LSUP_L)
% instead of shock_run_arm's 'level' kind (an instant permanent step). Normalised on the SAME
% base_kind ('lr_AU_ELS_L') as the PRIMARY step arm via the SAME two-pass procedure
% (cq_run_norm_arm's own idiom, restated here because shock_run_arm has no 'ramp' kind).
p1 = 1.0; s1p = [];
while true
    try
        s1try = p38_build_ramp(exoNames, rhoPop, p1, innov0, exon, init, T, last);
        if all(isfinite(s1try.AU_YER(rs).data)), s1p = s1try; break; end
    catch
    end
    p1 = p1 / 100;
    if p1 < 1e-8
        frep('  eps_pop_bar RAMP: PASS-1 PROBE FAILED at every scale down to 1e-8\n');
        break
    end
end
if isempty(s1p)
    allctrl = false; failNote = [failNote, 'eps_pop_bar RAMP: no finite pass-1 run; '];
    s1 = [];
    return
end
s1 = s1p;
b1v = shock_base_of('lr_AU_ELS_L', s1, sim0, rs, last) / p1;
if abs(b1v) < 1e-12
    allctrl = false; failNote = [failNote, 'eps_pop_bar RAMP: normalisation base below the 1e-12 floor; '];
    s1 = [];
    return
end
scale = target / b1v; npass = 1;
while true
    s1 = p38_build_ramp(exoNames, rhoPop, scale, innov0, exon, init, T, last);
    b2v = shock_base_of('lr_AU_ELS_L', s1, sim0, rs, last); npass = npass + 1;
    normerr = abs(b2v - target) / abs(target);
    frep('  eps_pop_bar RAMP normalisation pass %d: scale %+.6g -> achieved %+.6g (err %.3f %%)\n', npass, scale, b2v, 100*normerr);
    if normerr < 0.01 || npass >= 4, break, end
    scale = scale * target / b2v;
end
frep('  eps_pop_bar RAMP normalisation: final err %.3f %% (K3 wall 1%%: %s)\n\n', 100*normerr, string(normerr < 0.01));
if normerr >= 0.01
    allctrl = false; failNote = [failNote, 'eps_pop_bar RAMP: normalisation error >= 1%; ']; %#ok<AGROW>
end
end

function s1 = p38_build_ramp(exoNames, rhoPop, scale, innov0, exon, init, T, last)
X1 = innov0.data;
prof = scale * (1 - rhoPop .^ (1:T)');
for a = 1:numel(exoNames)
    ii = find(strcmp(exon, exoNames{a}), 1);
    assert(~isempty(ii), 'p38_build_ramp: %s is not an exogenous of the joint model', exoNames{a});
    X1(:, ii) = X1(:, ii) + prof;
end
s1 = simul_backward_model(init, T, dseries(X1, last+1, exon));
end
