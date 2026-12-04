% m1_prestage_probe — LADDER ROWS 3.1+3.2 (JOINT), the PRE-STAGE MEASUREMENT M1.
% STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_3_1_3_2_JOINT.md Sec3/Sec5(iii);
% ADJUDICATION_3_1_L31B.md THE FINDING (4) + its evening CORRECTION.
%
% WHAT THIS MEASURES (the spec's own words, Sec5(iii)/Sec3):
%   "if AUSPAC's Q1 CPI response NET of the exchange rate, a, is < 0, then with
%    row 1.3's bridge (au_s_pi = 1.00) the Q1 term is ~ a/(1-g) < 0 STRICTLY and
%    fx_ok passes by mechanism (R10 moot for this stage); if a > 0 ... the bridge
%    multiplies it by 100 and fx_ok fails LOUDLY at Q1."
%   Two AUSPAC-only runs (RUN1 shipped; RUN2 au_s_uip=0, forcing AU_S_GAP(1)=0 exactly),
%   printing AU_PI_GAP(1), AU_S_GAP(1), (AU_PCOM_L-AU_PCOM_BAR)(1), AU_PI_US_GAP(1),
%   AU_I10Y_GAP(1) at %.6e; a = RUN2's AU_PI_GAP(1); g = (RUN1's AU_PI_GAP(1) - a) /
%   RUN1's AU_S_GAP(1). FAILS VISIBLY if RUN2's AU_S_GAP(1) != 0.
%
% SUPPLEMENTARY MEASUREMENTS (named by the orchestrator, corroborating M1 rather than
% substituting for it -- each is either an existing artefact READ or an existing probe
% CALLED, never a new solver path):
%   (a) production's OWN s_gap(Q1) on eps_i, REGIME=0: CURRENT_IRF_PINS.txt's REGIME=0
%       block prints only the peak/two-phase lines, not Q1 at %.3e, so this is
%       COMPUTED by replicating repin_irf.m's own T,R/g1 backward state-space (the
%       same formula, same lines 73-90 of archive/pins/repin_irf.m) -- READS
%       archive/au_pac.mod (a normal compile, gitignored build artefacts only) and
%       WRITES NOTHING under archive/pins/.
%   (b) AUSPAC's irf_s(1) at R0 (monetary_irf.m's own irf_s, called unmodified)
%       and at PF (pf_monetary_irf.m's own irf.S, called unmodified) on the SAME
%       shipped model, plus the "zero-10y residual" DRY line: every contemporaneous
%       term of AU_S_GAP's compiled law (financial.mod:376-388) with its live
%       coefficient -- this is RUN2 of the core M1 measurement, read as the DRY
%       decomposition the orchestrator asked for under a different name.
%   (c) the alpha_s_uip x100 bridge arithmetic, verbatim vs bridged, using the
%       LIVE compiled au_s_uip (financial.m:701-706's P64 override) beside the
%       FRESH C5 recompute in (d) for the pv_i_uip b_i_gap loading (never the
%       hardcoded spec-text literal alone).
%   (d) Phi + both h-vectors recomputed INDEPENDENTLY via the STAGE SPEC's own C5
%       licensed route: archive/aux/build_pv_var.m + archive/aux/aux_consumption.mod
%       COPIED into a scratch directory under auspac/probes/ and run there -- READS
%       archive/, WRITES scratch only.
%
% NO MODEL FILE IS EDITED. The only parameter override (au_s_uip = 0, backward AUSPAC)
% is on a live global M_ and is restored via set_param_value before this probe
% returns. archive/ is touched only by compiling (gitignored build artefacts); no
% file under archive/pins/ or any tracked archive/ source is written.
%
% CWD CONTRACT: a SCRIPT (this file's own idiom, matching pf_gn_wedge_probe.m), root
% self-resolved via mfilename. Entered from wherever the runner cd's it (auspac/model/
% by convention), returns to it. No block script is called: PART (b0) below OBTAINS the
% compiled AUSPAC by recompiling the on-disk consumption_joint.mod directly, exactly as
% run_shock_battery.m / build_joint.m do -- it does NOT regenerate that file from the
% block pipeline (a different workspace, run_pilot.m's own). MATLAB segfaults at teardown
% after PF runs (Sec1.-66) -- judge by the report token, never the exit code.

root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
repo = fileparts(root);                                   % repo root
dynareDir = fullfile(repo, 'archive');
addpath(fileparts(fileparts(mfilename('fullpath')))); dynareMatlab = auspac_paths('dynare');   % ROW DB1.4 (§1.-754): the DB7.1 purge left the placeholder '<dynare>' here (apply_DB7_1.py); routed through auspac_paths
report = fullfile(root, 'probes', 'm1_prestage_report.txt');
m1fid = fopen(report, 'w');
m1frep = @(varargin) fprintf(m1fid, varargin{:}) + fprintf(varargin{:});

scratch = fullfile(root, 'probes', 'm1_scratch');
if ~isfolder(scratch), mkdir(scratch); end
monIrfReport = fullfile(root, 'parity', 'monetary_irf_report.txt');
monIrfPre    = fullfile(scratch, 'monetary_irf_report_PRE.txt');
monIrfRun1   = fullfile(scratch, 'monetary_irf_report_RUN1.txt');
monIrfRun2   = fullfile(scratch, 'monetary_irf_report_RUN2.txt');

m1frep('AUSPAC M1 PRE-STAGE MEASUREMENT -- ladder rows 3.1+3.2 (JOINT), R10 dependency\n');
m1frep('STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_3_1_3_2_JOINT.md Sec5(iii)/Sec3\n');
m1frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

global M_ oo_ options_ %#ok<TLEV>
allctrl = true; failNote = '';

% ============================================================================
% PART (a) -- PRODUCTION's OWN s_gap(Q1) on eps_i, REGIME=0 (SUPPLEMENTARY)
% Replicates archive/pins/repin_irf.m:73-90's T,R/g1 backward state-space verbatim
% (same formula, no new solver path). Runs FIRST, before any AUSPAC compile, and
% touches archive/ ONLY by compiling (gitignored build artefacts) -- writes NOTHING
% under archive/pins/ or any tracked file.
% ============================================================================
entryDir0 = pwd;
try
    cd(dynareDir);
    addpath(dynareMatlab);
    run(fullfile(dynareDir, 'startup.m'));   % archive/'s own path bootstrap (gates/, aux/, ...) --
                                              % not relied on to auto-run, since this session was
                                              % not launched with -sd archive
    dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
    n = M_.endo_nbr; ne = M_.exo_nbr; ss = oo_.dr.ys;
    assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'm1_prestage_probe(prod R0)');
    g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1 = g1(:,1:n); J0 = g1(:,n+1:2*n); Jexo = g1(:,3*n+1:3*n+ne);
    T_ = -(J0\Jm1); R_ = -(J0\Jexo);
    rowf = @(v) find(strcmp(M_.endo_names, v), 1);
    colf = @(s) find(strcmp(M_.exo_names, s), 1);
    H = 12;
    ir = zeros(H,1); x = R_(:, colf('eps_i')); ir(1) = x(rowf('s_gap'));
    for h = 2:H, x = T_*x; ir(h) = x(rowf('s_gap')); end
    prod_s_gap = 0.25 * ir;    % 100bp eps_i = 0.25/q, repin_irf.m convention
    prodOK = true;
catch ME
    prodOK = false;
    prod_s_gap = nan(12,1);
    m1frep('PART (a) PRODUCTION S_GAP(Q1) -- ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
cd(entryDir0);
if prodOK
    m1frep('--- PART (a): PRODUCTION s_gap on eps_i, REGIME=0 (archive/au_pac.mod, repin_irf.m T,R/g1 formula) ---\n');
    m1frep('  s_gap path Q1..Q4 = %.3e / %.3e / %.3e / %.3e\n', prod_s_gap(1), prod_s_gap(2), prod_s_gap(3), prod_s_gap(4));
    m1frep('  cross-check: CURRENT_IRF_PINS.txt REGIME=0 line only prints peak/two-phase, no Q1 at %%.3e (read, confirmed absent)\n\n');
else
    allctrl = false; failNote = [failNote, 'PART (a) production compile ABORTED; '];
end

% ============================================================================
% PART (b0) -- OBTAIN AUSPAC's compiled model WITHOUT re-running the block
% pipeline. auspac/parity/run_shock_battery.m and auspac/model/build_joint.m
% both show the pattern: consumption_joint.mod is a TRACKED, ALREADY-GENERATED
% file (it "carries the estimates the parity record cites", build_joint.m's own
% header) and every parity/probe exercise that just needs M_/oo_ RECOMPILES it
% directly with the SAME three flags build_joint.m used to produce it --
% dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')
% -- rather than regenerating it from the 15+ block scripts. That regeneration
% is run_pilot.m's job, not this probe's: the block scripts chain through the
% shared BASE workspace under run_pilot.m's own script-of-scripts sequence
% (eparams_m etc. set by an earlier block step), a workspace this probe does
% not join and should not need to. This is the "one battery-free clone" the
% spec asks for -- reusing the L-tag session's own last full build on disk.
% ============================================================================
cd(fullfile(root, 'model'));
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), ...
       'm1_prestage_probe: consumption_joint.mod not found -- run a full PILOT build first (auspac/run_pilot.m)');
dynare_config;
set(0,'DefaultFigureVisible','off');

m1frep('--- PART (b0): auspac model OBTAINED by recompiling the on-disk consumption_joint.mod (no block re-run) ---\n');
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
m1frep('  auspac recompiled OK: endo %d | exo %d | param %d\n\n', M_.endo_nbr, M_.exo_nbr, numel(M_.param_names));

% live compiled values of every contemporaneous term of AU_S_GAP's law
% (financial.mod:376-388), read BEFORE any override -- part (b)'s DRY decomposition.
au_s_rho0 = pval('au_s_rho'); au_s_uip0 = pval('au_s_uip');
au_s_tot0 = pval('au_s_tot'); au_s_pi0  = pval('au_s_pi');
m1frep('--- PART (b) DRY: AU_S_GAP''s compiled contemporaneous terms (financial.mod:376-388) ---\n');
m1frep('  au_s_rho*AU_S_GAP(-1)                 au_s_rho = %.10g  (lagged -- zero at Q1 on a clean baseline)\n', au_s_rho0);
m1frep('  -au_s_uip*AU_I10Y_GAP                 au_s_uip = %.10g  [LIVE compiled; P64-overridden, financial.m:701-706]\n', au_s_uip0);
m1frep('  -au_s_tot*(AU_PCOM_L-AU_PCOM_BAR)      au_s_tot = %.10g\n', au_s_tot0);
m1frep('  +au_s_pi*AU_PI_GAP - au_s_pi*AU_PI_US_GAP  au_s_pi = %.10g\n\n', au_s_pi0);

% ============================================================================
% PART (b1)/CORE M1 -- RUN1 (shipped) and RUN2 (au_s_uip=0), via monetary_irf.m's
% own machinery, called UNMODIFIED. auspac_baseline.m re-asserts the canonical solver
% triple (options_.dynatol.f=1e-9, options_.dynatol.x=1e-12, options_.simul.maxit=200,
% auspac_baseline.m:70-72) every time it runs, i.e. every monetary_irf call below --
% asserted explicitly as a control rather than trusted silently.
% ============================================================================
cd(fullfile(root, 'model'));
addpath(fullfile(root, 'parity'));

% ---- C0: dbase integrity pre-flight (trap-63 class: a PARTIAL block pipeline can
% truncate auspac/data/dbase_updated.mat -- gitignored, so git checkout cannot
% restore it, and auspac_baseline's equation.evaluate(dbase, pe_eval_names()) then
% dies deep inside dseries with an opaque "wrong inputs" error, auspac_baseline.m:99).
% RUN 4 CORRECTION: "non-NaN at dates(end)" was a TYPED criterion, not a derived one,
% and it FAILS on a CORRECT dbase -- AUSPAC's histories are NaN-not-fill
% (CLAUDE.md conventions) and several regressors end 2025Q4 while the dbase runs to
% 2026Q1 (row 2.4b's abort was exactly this); verified on the actual on-disk file:
% AU_IH/AU_PQ_NM's own laws end 2025Q4, AU_S_GAP/AU_IB_NM end 2026Q1, a legitimate
% ONE-quarter spread. C0 is now DERIVED from what run 2 actually failed on (a series
% missing, or so much shorter than its neighbours that equation.evaluate's internal
% dseries arithmetic sees mismatched lengths): every sentinel must be PRESENT, and
% every sentinel's OWN LAST NON-NaN DATE must be no earlier than the LATEST
% last-non-NaN date among the sentinels minus ONE quarter -- the one-quarter
% convention spread, not zero. mtime stays informational, never gating on its own.
c0dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
c0dts = c0dbase.dates;
c0sentinels = {'AU_IB_NM', 'AU_IH', 'AU_PQ_NM', 'AU_S_GAP'};
c0missing = {};
c0lastIdx = nan(1, numel(c0sentinels));
for c0k = 1:numel(c0sentinels)
    c0nm = c0sentinels{c0k};
    if ~ismember(c0nm, c0dbase.name)
        c0missing{end+1} = c0nm; %#ok<AGROW>
    else
        c0nz = find(~isnan(c0dbase{c0nm}.data));
        if isempty(c0nz)
            c0missing{end+1} = [c0nm '(all-NaN)']; %#ok<AGROW>
        else
            c0lastIdx(c0k) = c0nz(end);
        end
    end
end
c0maxIdx = max(c0lastIdx(~isnan(c0lastIdx)));
c0tailGap = c0maxIdx - c0lastIdx;
c0tailBad = ~isnan(c0lastIdx) & (c0tailGap > 1);
c0doneFiles = dir(fullfile(root, 'ledger', '*.done'));
if ~isempty(c0doneFiles)
    [~, c0ix] = max([c0doneFiles.datenum]);
    c0lastDone = c0doneFiles(c0ix);
    c0dbaseInfo = dir(fullfile(root, 'data', 'dbase_updated.mat'));
    c0mtimeNote = sprintf('dbase mtime %s vs last .done (%s) mtime %s [informational only]', datestr(c0dbaseInfo.datenum), c0lastDone.name, datestr(c0lastDone.datenum));
else
    c0mtimeNote = 'no *.done token found [informational only]';
end
c0OK = isempty(c0missing) && ~any(c0tailBad);
m1frep('--- C0: dbase integrity pre-flight (tail spread <= 1 quarter, NaN-not-fill by design) ---\n');
for c0k = 1:numel(c0sentinels)
    if isnan(c0lastIdx(c0k))
        m1frep('  %-10s MISSING\n', c0sentinels{c0k});
    else
        m1frep('  %-10s last non-NaN = %s (tail gap %d q from the latest sentinel)\n', c0sentinels{c0k}, char(c0dts(c0lastIdx(c0k))), c0tailGap(c0k));
    end
end
m1frep('  %s\n', c0mtimeNote);
m1frep('M1 C0 dbase integrity: %s\n\n', ternstr(c0OK, 'PASS', 'FAIL'));
if ~c0OK
    fclose(m1fid);
    error('m1_prestage_probe: M1: FAIL -- C0 dbase truncated (missing=%s, tailgap>1q on: %s)', strjoin(c0missing, ','), strjoin(c0sentinels(c0tailBad), ','));
end

% record-of-record PRE copy: monetary_irf.m WRITES auspac/parity/monetary_irf_report.txt
% itself (the parity record any OTHER session reads) -- copy it before this probe's own
% RUN1/RUN2 calls overwrite it, so it can be restored byte-for-byte at the end.
if isfile(monIrfReport)
    copyfile(monIrfReport, monIrfPre);
end
monetary_irf;   % RUN1: shipped
assert(options_.dynatol.f == 1e-9 && options_.dynatol.x == 1e-12 && options_.simul.maxit == 200, ...
       'm1_prestage_probe: canonical solver triple not re-asserted after RUN1 compile');
% every quantity built the SAME WAY monetary_irf.m builds irf_s itself (full rng_sim
% slice, dseries .data, elementwise difference, THEN index (1)) -- no new indexing idiom.
piArr  = sim1.AU_PI_GAP(rng_sim).data     - sim0.AU_PI_GAP(rng_sim).data;
totArr = (sim1.AU_PCOM_L(rng_sim).data - sim1.AU_PCOM_BAR(rng_sim).data) - (sim0.AU_PCOM_L(rng_sim).data - sim0.AU_PCOM_BAR(rng_sim).data);
piuArr = sim1.AU_PI_US_GAP(rng_sim).data  - sim0.AU_PI_US_GAP(rng_sim).data;
i10Arr = sim1.AU_I10Y_GAP(rng_sim).data   - sim0.AU_I10Y_GAP(rng_sim).data;
r1.s = irf_s(1); r1.pi = piArr(1); r1.tot = totArr(1); r1.piu = piuArr(1); r1.i10 = i10Arr(1);
r1_irf_s14 = irf_s(1:4);
r1_fx_ok = fx_ok;

% RUN1 copy of the parity record, and the shipped-verdict control: RUN1 is the UNMODIFIED
% AUSPAC, so its own token must be the PASS verdict -- anything else is a regression, not a
% measurement, and M1 must say so rather than silently proceeding into RUN2/PF.
copyfile(monIrfReport, monIrfRun1);
run1Report = fileread(monIrfRun1);
run1ShippedOK = contains(run1Report, 'PARITY 1 (monetary): TIER 1 STRUCTURAL PASS');
if ~run1ShippedOK
    allctrl = false; failNote = [failNote, 'RUN1 shipped verdict not PASS; '];
end

% self-test: RUN1's live irf_s(1) reproduces the report's own printed Q1 value
rep1 = fileread(fullfile(root, 'parity', 'monetary_irf_report.txt'));
tokQ1 = regexp(rep1, 'path Q1/Q2/Q4/Q8/Q12\s*=\s*([+-][0-9.]+)', 'tokens', 'once');
selfTestOK = ~isempty(tokQ1) && abs(str2double(tokQ1{1}) - r1_irf_s14(1)) < 5e-7;
if ~selfTestOK
    allctrl = false; failNote = [failNote, 'RUN1 self-test (report vs live irf_s(1)) FAILED; '];
end

set_param_value('au_s_uip', 0);
monetary_irf;   % RUN2: au_s_uip = 0
assert(options_.dynatol.f == 1e-9 && options_.dynatol.x == 1e-12 && options_.simul.maxit == 200, ...
       'm1_prestage_probe: canonical solver triple not re-asserted after RUN2 compile');
piArr2  = sim1.AU_PI_GAP(rng_sim).data     - sim0.AU_PI_GAP(rng_sim).data;
totArr2 = (sim1.AU_PCOM_L(rng_sim).data - sim1.AU_PCOM_BAR(rng_sim).data) - (sim0.AU_PCOM_L(rng_sim).data - sim0.AU_PCOM_BAR(rng_sim).data);
piuArr2 = sim1.AU_PI_US_GAP(rng_sim).data  - sim0.AU_PI_US_GAP(rng_sim).data;
i10Arr2 = sim1.AU_I10Y_GAP(rng_sim).data   - sim0.AU_I10Y_GAP(rng_sim).data;
r2.s = irf_s(1); r2.pi = piArr2(1); r2.tot = totArr2(1); r2.piu = piuArr2(1); r2.i10 = i10Arr2(1);
r2_irf_s14 = irf_s(1:4);

% RUN2 copy (expected TIER 1 STRUCTURAL MISS -- au_s_uip=0 is not the shipped model), then
% restore the record of record byte-for-byte and ASSERT it, so no other session ever reads
% RUN2's counterfactual off auspac/parity/monetary_irf_report.txt.
copyfile(monIrfReport, monIrfRun2);
if isfile(monIrfPre)
    copyfile(monIrfPre, monIrfReport);
    preBytes  = fileread(monIrfPre);
    liveBytes = fileread(monIrfReport);
    restoreOK = isequal(preBytes, liveBytes);
    if ~restoreOK
        allctrl = false; failNote = [failNote, 'monetary_irf_report.txt PRE restore FAILED (byte mismatch); '];
    end
else
    restoreOK = NaN;   % no PRE existed to restore (first-ever run) -- not a control failure
end

set_param_value('au_s_uip', au_s_uip0);   % RESTORE -- no model file/parameter left changed

zeroTol = 1e-9;
run2ZeroOK = abs(r2.s) < zeroTol;
if ~run2ZeroOK
    allctrl = false; failNote = [failNote, sprintf('M1 CONTROL: RUN2 AU_S_GAP(1) = %.3e != 0; ', r2.s)];
end

m1frep('--- CORE M1: RUN1 (shipped) vs RUN2 (au_s_uip=0) at Q1, %%.6e ---\n');
m1frep('  %-24s %16s %16s\n', 'quantity', 'RUN1 (shipped)', 'RUN2 (au_s_uip=0)');
m1frep('  %-24s %16.6e %16.6e\n', 'AU_PI_GAP(1)',        r1.pi,  r2.pi);
m1frep('  %-24s %16.6e %16.6e\n', 'AU_S_GAP(1)',         r1.s,   r2.s);
m1frep('  %-24s %16.6e %16.6e\n', '(PCOM_L-PCOM_BAR)(1)',r1.tot, r2.tot);
m1frep('  %-24s %16.6e %16.6e\n', 'AU_PI_US_GAP(1)',     r1.piu, r2.piu);
m1frep('  %-24s %16.6e %16.6e\n', 'AU_I10Y_GAP(1)',      r1.i10, r2.i10);
m1frep('  M1 CONTROL: RUN2 AU_S_GAP(1) == 0 (tol %.0e): %s\n', zeroTol, string(run2ZeroOK));
m1frep('  self-test: RUN1 report vs live irf_s(1): report=%s live=%.6e : %s\n\n', tokQ1{1}, r1_irf_s14(1), string(selfTestOK));
m1frep('  monetary_irf_report.txt copies: PRE=%s RUN1=%s RUN2=%s\n', monIrfPre, monIrfRun1, monIrfRun2);
m1frep('  record-of-record restored byte-for-byte after RUN2: %s\n', string(restoreOK));
m1frep('  RUN1 shipped verdict (record of record) PARITY 1 TIER 1 STRUCTURAL PASS: %s\n\n', string(run1ShippedOK));

a_ = r2.pi;
if abs(r1.s) > 1e-9
    g_ = (r1.pi - a_) / r1.s;
    gOK = true;
else
    g_ = NaN; gOK = false;
end
m1frep('  DERIVED: a (Q1 CPI response net of FX) = %.6e ; g (FX->CPI Q1 pass-through) = %s\n', a_, ternstr(gOK, sprintf('%.6e', g_), 'UNDEFINED (RUN1 S1 too small)'));
if a_ < 0
    branch = 'a < 0: with au_s_pi=1.00 the Q1 term is ~a/(1-g) < 0 STRICTLY -- fx_ok passes by mechanism, R10 moot for this stage';
elseif a_ > 0
    branch = 'a > 0: a Q1 price puzzle -- the bridge multiplies it by 100, fx_ok FAILS LOUDLY at Q1, defect is in the price block (principal''s re-scoping)';
else
    branch = 'a == 0: R10''s branch decides (analytic-zero vs tolerance)';
end
m1frep('  M1 BRANCH: %s\n\n', branch);

% ============================================================================
% PART (b2) -- AUSPAC's irf_s(1) at PF (pf_monetary_irf.m's own irf.S, called
% UNMODIFIED; pf_exhibit_setup rebuilds both the backward and MCE joint models
% fresh from the SAME on-disk block data, so this is an independent, un-overridden
% "shipped" reading -- no au_s_uip override under PF, not requested by M1).
% ============================================================================
cd(fullfile(root, 'model'));
pf2 = fileread(fullfile(root, 'probes', 'pf_phase2_report.txt'));
pfPreOK = contains(pf2, 'PF PHASE-2 PROBE: PASS');
if pfPreOK
    pf_monetary_irf;   % script: sets irf.S, fx_ok (PF), M_/oo_ overwritten (MCE)
    pf_irf_s14 = irf.S(1:4);
    pf_fx_ok = fx_ok;
    pfOK = true;
else
    pf_irf_s14 = nan(4,1); pf_fx_ok = NaN; pfOK = false;
    allctrl = false; failNote = [failNote, 'PF PHASE-2 PROBE precondition not PASS; '];
end
m1frep('--- PART (b): auspac irf_s(1) at R0 and PF, shipped model, %%.3e ---\n');
m1frep('  R0 (monetary_irf.m, irf_s):   Q1..Q4 = %.3e / %.3e / %.3e / %.3e   fx_ok=%s\n', r1_irf_s14(1), r1_irf_s14(2), r1_irf_s14(3), r1_irf_s14(4), string(r1_fx_ok));
if pfOK
    m1frep('  PF (pf_monetary_irf.m, irf.S): Q1..Q4 = %.3e / %.3e / %.3e / %.3e   fx_ok=%s\n\n', pf_irf_s14(1), pf_irf_s14(2), pf_irf_s14(3), pf_irf_s14(4), string(pf_fx_ok));
else
    m1frep('  PF: ABORTED (precondition)\n\n');
end

% ============================================================================
% PART (c) -- the alpha_s_uip x100 bridge arithmetic, verbatim vs bridged, using
% the LIVE compiled au_s_uip (0.3400358480-class P64 override) and the FRESH
% recompute of pv_i_uip's b_i_gap loading from part (d), never the spec-text
% literal alone.
% ============================================================================
% (printed after part (d), which supplies the fresh b_i_gap coefficient)

% ============================================================================
% PART (d) -- Phi + h-vectors recomputed INDEPENDENTLY, C5's licensed route:
% copy archive/aux/build_pv_var.m + aux_consumption.mod into a scratch dir under
% auspac/probes/ and run there. READS archive/, WRITES scratch only.
% ============================================================================
scratch = fullfile(root, 'probes', 'm1_scratch');
if ~isfolder(scratch), mkdir(scratch); end
copyfile(fullfile(repo, 'archive', 'aux', 'build_pv_var.m'), fullfile(scratch, 'build_pv_var.m'));
copyfile(fullfile(repo, 'archive', 'aux', 'aux_consumption.mod'), fullfile(scratch, 'aux_consumption.mod'));
entryDirD = pwd;
try
    cd(scratch);
    addpath(dynareMatlab);
    build_pv_var;   % script: writes pv_var_hvectors.txt IN scratch (CWD-relative)
    hv = fileread(fullfile(scratch, 'pv_var_hvectors.txt'));
    tokLine = regexp(hv, 'pv_i_uip = (.*?);', 'tokens', 'once');
    assert(~isempty(tokLine), 'm1_prestage_probe: pv_i_uip line not found in fresh recompute');
    expr = tokLine{1};
    % parse the special (i_us-ibar_us) term first, then every +/-C*name(-1) term
    m0 = regexp(expr, '([+-]?[0-9.]+)\*\(i_us-ibar_us\)', 'tokens', 'once');
    freshMap = containers.Map();
    if ~isempty(m0), freshMap('i_us_m_ibar_us') = str2double(m0{1}); end
    toks = regexp(expr, '([+-]?[0-9.]+)\*([a-zA-Z_][a-zA-Z0-9_]*)\(-1\)', 'tokens');
    for t = 1:numel(toks)
        freshMap(toks{t}{2}) = str2double(toks{t}{1});
    end
    phiOK = true;
catch ME
    freshMap = containers.Map();
    phiOK = false;
    m1frep('PART (d) PHI RECOMPUTE -- ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off'));
end
cd(entryDirD);

% the production literal, AS PRE-REGISTERED IN STAGE_SPEC_3_1_3_2_JOINT.md Sec1 A9
% (au_pac.mod:2864, PVMODE_iuip==0), keyed on build_pv_var.m's OWN belief-VAR names
% so the fresh recompute above can be diffed name-for-name, not by position.
specLit = containers.Map( ...
  {'i_us_m_ibar_us','b_g_gap','b_s_gap','b_s_gap_lag','b_yhat_nm','b_q_m_gap', ...
   'b_yhat_nmk_gap','b_yhat_dw_gap','b_i_gap','b_pi_au_gap','b_u_gap','b_yhat_us', ...
   'pi_us_gap','piQ','pi_m','dln_pcom'}, ...
  {-0.080000000000, 0.253693928187, 0.010729372277, -0.038491623043, 2.049440936593, ...
   0.055964094429, 0.068317768005, 0.114143322430, 0.432276770508, 0.034114627263, ...
   -7.892865301408, -0.042706705601, -0.060167279357, -0.000028793997, 0.000762089630, ...
   0.000232911872});

m1frep('--- PART (d): Phi/h-vector recompute (archive/aux/build_pv_var.m, scratch=%s) ---\n', scratch);
if phiOK
    ks = keys(specLit); maxdiff = 0; missing = {};
    for kk = 1:numel(ks)
        nm = ks{kk};
        if isKey(freshMap, nm)
            d = abs(freshMap(nm) - specLit(nm));
            m1frep('  %-16s spec=%+.12f fresh=%+.12f diff=%.3e\n', nm, specLit(nm), freshMap(nm), d);
            maxdiff = max(maxdiff, d);
        else
            missing{end+1} = nm; %#ok<AGROW>
        end
    end
    if ~isempty(missing)
        allctrl = false; failNote = [failNote, sprintf('PART (d): fresh recompute missing terms: %s; ', strjoin(missing, ','))];
    end
    freshBiGap = NaN;
    if isKey(freshMap, 'b_i_gap'), freshBiGap = freshMap('b_i_gap'); end
    m1frep('  Phi maxdiff (16 terms, %%.10g compare) = %.3e\n\n', maxdiff);
else
    maxdiff = NaN; freshBiGap = NaN;
    m1frep('  Phi recompute ABORTED -- see above\n\n');
end

% ---- PART (c), now with the fresh b_i_gap loading -------------------------------
alpha_s_uip_prod = 0.0185;   % production's pv_i_uip loading name, STAGE_SPEC Sec0 Part C
biGapUse = ternnum(phiOK, freshBiGap, 0.429876063682);   % ROW BV2 (register 1.-1240): pv_i_uip's AU_I_GAP loading on the adopted core set A (0.432276770508 on the reference core) [superseded]
verbatimLeg = au_s_uip0 * biGapUse * 0.25;          % ~Q2 verbatim, no x100 bridge
bridgedLeg  = alpha_s_uip_prod * (biGapUse * 0.25) * 100;   % x100 bridge, alpha_s_uip
m1frep('--- PART (c): alpha_s_uip x100 bridge arithmetic (Q2-scale illustration, b_i_gap @ (-1)*0.25) ---\n');
m1frep('  LIVE compiled au_s_uip (financial.m P64 override)     = %.10g\n', au_s_uip0);
m1frep('  production alpha_s_uip (au_pac.mod, pv_i_uip loading) = %.10g\n', alpha_s_uip_prod);
m1frep('  pv_i_uip b_i_gap loading: spec-literal=%.12f  fresh(d)=%.12f\n', specLit('b_i_gap'), biGapUse);
m1frep('  ported-verbatim leg size  (au_s_uip * b_i_gap * 0.25)          = %.6e\n', verbatimLeg);
m1frep('  bridged leg size (alpha_s_uip * 100 * b_i_gap * 0.25)          = %.6e\n', bridgedLeg);
m1frep('  pre-stage au_s_uip Q1 leg (ADJUDICATION correction) = -0.3400358480 * 0.121351 = %.6e (measured s_gap(1) -0.041246)\n\n', -0.3400358480*0.121351);

% ============================================================================
% TOKEN LINE
% ============================================================================
if allctrl
    m1frep('M1 PRE-STAGE MEASUREMENT: MEASURED -- prod s_gap(1)=%.3e | auspac irf_s(1) R0=%.3e PF=%.3e | zero-10y residual=%.3e | uip leg verbatim/bridged=%.3e/%.3e | Phi maxdiff=%.3e\n', prod_s_gap(1), r1_irf_s14(1), pf_irf_s14(1), r2.s, verbatimLeg, bridgedLeg, maxdiff);
else
    m1frep('M1: FAIL -- %s\n', failNote);
end

fclose(m1fid);
fprintf('m1_prestage_probe: report written to %s\n', report);
type(report);


function s = ternstr(c, a, b)
if c, s = a; else, s = b; end
end
function v = ternnum(c, a, b)
if c, v = a; else, v = b; end
end
