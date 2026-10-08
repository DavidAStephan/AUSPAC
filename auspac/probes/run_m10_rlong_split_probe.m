% run_m10_rlong_split_probe -- runner for m10_rlong_split_probe (ladder ROW 16 / ledger M10,
% PARKED-PHASE MEASUREMENT, tag L49A). Runner idiom: run_m4_auspac_sgap_legs_probe.m's own shape
% (the RUNNER compiles, then calls the probe BY NAME so it can read the compiled globals/
% extracted data from the caller's own workspace) -- extended here to TWO compiles in one
% session, because this row needs BOTH sides:
%   PASS 1  runs in run_m10_prod_pass.m, IN ITS OWN MATLAB PROCESS, and is LOADED here.
%           Template: m4_prod_sgap_legs_probe.m:78-177 (compile + assert_ss_resid + T_/R_
%           Jacobian), trimmed to the six rlong-input constituents this row needs.
%   PASS 2  the LIVE AUSPAC (auspac/model/consumption_joint.mod) -- UNMODIFIED, NOT a scratch
%           clone. Template: run_m4_auspac_sgap_legs_probe.m's own compile block.
% ⛔ THIS PROCESS COMPILES THE AUSPAC AND ONLY THE AUSPAC. The first build ran both passes in one
% session with 'noclearall' on both dynare() calls and production's globals survived into the
% AUSPAC compile -- M_.aux_vars still carrying PRODUCTION orig_index values against AUSPAC's 373
% endo_names, killing Dynare's own checkdatabase inside auspac_baseline with "Index exceeds the
% number of array elements. Index must not exceed 373." A process that never compiles the other
% model cannot be contaminated; selective clearing would be guesswork about Dynare's own reuse.
% The single remaining 'noclearall' below is what preserves the PASS-1 struct LOADED
% (production) variable this runner leaves in scope for the probe -- disclosed here rather
% than discovered by a silently-empty PROD struct.
%
% P6 SCOPE (no .mod, no coefficient, no pin, no wall, no leg scored) is measured at the very
% top of this runner, BEFORE either compile touches anything, and again at the end of the probe.
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_m10_rlong_split_probe.m')"

root = fileparts(fileparts(mfilename('fullpath')));   % auspac/
repo = fileparts(root);                                % repo root
dynareDir = fullfile(repo, 'archive');
addpath(fileparts(fileparts(mfilename('fullpath')))); dynareMatlab = auspac_paths('dynare');   % ROW DB1.4 (§1.-754): the DB7.1 purge left the placeholder '<dynare>' here (apply_DB7_1.py); routed through auspac_paths
entryDir = pwd;

SHIPPED_HASH12 = '737d70bf9331';   % ROW_M10.md header stamp: "auspac mod_sha1: 737d70bf9331"

% ---- P6 SCOPE, measured at START (before either compile) ----
[stH0, hashOut0] = system(sprintf('git -C %s hash-object auspac/model/consumption_joint.mod', repo));
hashBefore = strtrim(hashOut0);
[stS0, statusOut0] = system(sprintf('git -C %s status --porcelain -- archive/', repo));
statusBefore = strtrim(statusOut0);
scopeBeforeOK = (stH0 == 0) && (stS0 == 0) && strncmp(hashBefore, SHIPPED_HASH12, numel(SHIPPED_HASH12)) && isempty(statusBefore);

global M_ oo_ options_ %#ok<TLEV>

% ================================================================================================
% PASS 1's RESULT, LOADED -- NOT RECOMPUTED. This process must NEVER compile production: see
% run_m10_prod_pass.m's header for the contamination that forced the split (production's
% M_.aux_vars surviving into AUSPAC's M_, and Dynare's checkdatabase dying on it).
% The load happens BEFORE AUSPAC compile so `noclearall` preserves it.
% ================================================================================================
matFile = fullfile(root, 'probes', 'm10_prod_pass.mat');
assert(isfile(matFile), ['run_m10_rlong_split_probe: %s missing -- run PASS 1 FIRST:\n' ...
    '  matlab -batch "run(''auspac/probes/run_m10_prod_pass.m'')"'], matFile);
load(matFile);
[~, prodHashNow] = system(sprintf('git -C %s hash-object archive/au_pac.mod', repo));
prodHashNow = strtrim(prodHashNow);
assert(strcmp(prodHashNow, prodHash), ['run_m10_rlong_split_probe: m10_prod_pass.mat was taken ' ...
    'against au_pac.mod %s but the file on disk is %s -- re-run PASS 1'], prodHash(1:12), prodHashNow(1:12));
fprintf('M10 PASS 2: loaded PASS 1 (au_pac.mod hash-object %s, FRESH)\n', prodHash(1:12));

% ================================================================================================
% PASS 2 -- the LIVE AUSPAC, UNMODIFIED. Compile only (as run_m4_auspac_sgap_legs_probe.m's own
% compile block); all analysis/report-writing happens inside m10_rlong_split_probe.m, called by
% name below with PROD (and the constants/flags above) already in scope.
% ================================================================================================
addpath(dynareMatlab);
dynare_config;
set(0, 'DefaultFigureVisible', 'off');
addpath(root);                         % pval.m
addpath(fullfile(root, 'parity'));
addpath(fullfile(root, 'probes'));
try
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime', 'noclearall');
    m10_rlong_split_probe;   % SCRIPT, CWD = auspac/model, PROD/M_/options_ already in scope
catch ME
    fprintf('M10 RLONG SPLIT PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
cd(entryDir);
