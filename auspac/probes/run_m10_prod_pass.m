% run_m10_prod_pass -- M10 PASS 1 (PRODUCTION), ladder row M10, research/model_build/dd_twin_port/lean/ROW_M10.md.
%
% ⛔ WHY THIS IS ITS OWN MATLAB PROCESS, AND IT IS NOT STYLE. The first build ran PASS 1 and
% PASS 2 in ONE session with `noclearall` on both dynare() calls, so production's globals
% survived into AUSPAC compile: `M_.aux_vars` still carried PRODUCTION orig_index values
% while `M_.endo_names` was AUSPAC's 373, and Dynare's own checkdatabase died on
%     "Index exceeds the number of array elements. Index must not exceed 373."
% inside auspac_baseline. Clearing selectively is guesswork about which globals Dynare reuses;
% a process that NEVER compiles the other model cannot be contaminated at all. So PASS 1
% writes a .mat and exits, and PASS 2 loads it in a fresh process. This is also M4's own
% shape -- m4_prod_sgap_legs_probe.m and m4_auspac_sgap_legs_probe.m are separate probes.
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_m10_prod_pass.m')"
% run_m10_prod_pass -- runner for m10_rlong_split_probe (ladder ROW 16 / ledger M10,
% PARKED-PHASE MEASUREMENT, tag L49A). Runner idiom: run_m4_auspac_sgap_legs_probe.m's own shape
% (the RUNNER compiles, then calls the probe BY NAME so it can read the compiled globals/
% extracted data from the caller's own workspace) -- extended here to TWO compiles in one
% session, because this row needs BOTH sides:
%   THIS FILE IS PASS 1 ONLY -- PRODUCTION (au_pac.mod, REGIME=0, archive/) -- read-only, compiling writes only its
%           own gitignored build artefacts (archive/au_*/  archive/+*/ -- see .gitignore).
%           Template: m4_prod_sgap_legs_probe.m:78-177 (compile + assert_ss_resid + T_/R_
%           Jacobian), trimmed to the six rlong-input constituents this row needs.
%   PASS 2  the LIVE AUSPAC (auspac/model/consumption_joint.mod) -- UNMODIFIED, NOT a scratch
%           clone. Template: run_m4_auspac_sgap_legs_probe.m's own compile block.
% Both dynare() calls carry 'noclearall': without it Dynare's own default behaviour is a
% MATLAB `clear all` at compile start, which on the SECOND call would wipe every PASS-1
% (production) variable this runner leaves in scope for the probe -- disclosed here rather
% than discovered by a silently-empty PROD struct.
%
% P6 SCOPE (no .mod, no coefficient, no pin, no wall, no leg scored) is measured at the very
% top of this runner, BEFORE either compile touches anything, and again at the end of the probe.
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_m10_prod_pass.m')"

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
% PASS 1 -- PRODUCTION (au_pac.mod, REGIME=0). REUSE, DO NOT REINVENT: m4_prod_sgap_legs_probe.m
% ================================================================================================
try
cd(dynareDir);
addpath(dynareMatlab);
run(fullfile(dynareDir, 'startup.m'));
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'm10_rlong_split_probe(prod R0)');

modTxt = fileread('au_pac.mod');
hasPVMODE0 = ~isempty(regexp(modTxt, '@#define PVMODE_iuip\s*=\s*0', 'once'));
hasCOMFX0  = ~isempty(regexp(modTxt, '@#define COMFX\s*=\s*0', 'once'));
sgapBlockProd = regexp(modTxt, "name='s_gap'\][\s\S]*?eps_s;", 'match', 'once');
assert(~isempty(sgapBlockProd), 'run_m10_prod_pass: production s_gap block not found in au_pac.mod');

n = M_.endo_nbr; ne = M_.exo_nbr; ss = oo_.dr.ys;
g1 = full(au_pac.dynamic_g1(repmat(ss, 3, 1), zeros(1, ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1 = g1(:, 1:n); J0 = g1(:, n+1:2*n); Jexo = g1(:, 3*n+1:3*n+ne);
T_ = -(J0 \ Jm1); R_ = -(J0 \ Jexo);
rowf = @(v) find(strcmp(M_.endo_names, v), 1);
colf = @(s) find(strcmp(M_.exo_names, s), 1);
pn = cellstr(M_.param_names);
pvalp = @(nm) M_.params(strcmp(pn, nm));

% ---- every steady-state constant the split needs: READ, never typed ----
i_ss_v         = pvalp('i_ss');
tp_ss_v        = pvalp('tp_ss');
i_ss_us_v      = pvalp('i_ss_us');
pi_ss_au_v     = pvalp('pi_ss_au');
pi_ss_us_v     = pvalp('pi_ss_us');
alpha_s_rlong_v = pvalp('alpha_s_rlong');

H = 400;   % pop_bar's own base reads Q399 (make_shock_csvs.m:106; m4_prod_sgap_legs_probe.m A1)
need = {'i_10y_eh', 'cp_gap', 'pi_c', 'ibar_us', 'ustp_gap', 'pi_us', 'u_star_gap', 'ln_Leff_cyc'};
IX = readtable(fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'shock_index.csv'), 'TextType', 'string');
baseVarMap = containers.Map({'eps_ustar', 'eps_pop_bar'}, {'u_star_gap', 'ln_Leff_cyc'});
baseIdxMap = containers.Map({'eps_ustar', 'eps_pop_bar'}, {1, 399});
certQMap   = containers.Map({'eps_ustar', 'eps_pop_bar'}, {10, 11});
shockList  = {'eps_ustar', 'eps_pop_bar'};

PROD = struct();
for shk = 1:numel(shockList)
    shName = shockList{shk};
    ix = colf(shName);
    assert(~isempty(ix), 'run_m10_prod_pass: %s not found in M_.exo_names', shName);
    P = struct();
    for k = 1:numel(need)
        nm = need{k}; r = rowf(nm);
        assert(~isempty(r), 'run_m10_prod_pass: endogenous %s not found in M_.endo_names', nm);
        y = zeros(H, 1); x = R_(:, ix); y(1) = x(r);
        for h = 2:H, x = T_ * x; y(h) = x(r); end
        P.(nm) = y;
    end
    baseVar = baseVarMap(shName); baseIdx = baseIdxMap(shName);
    rawBase = P.(baseVar)(baseIdx);
    ixr = IX(strcmp(IX.shock, shName), :);
    target = ixr.target_size;   % NEVER typed
    assert(abs(rawBase) >= 1e-12, 'run_m10_prod_pass: %s shock-size base ~ 0', shName);
    sc = target / rawBase;
    fn = fieldnames(P);
    for k = 1:numel(fn), P.(fn{k}) = sc * P.(fn{k}); end
    PROD.(matlab.lang.makeValidName(shName)) = struct('qc', certQMap(shName), 'target', target, ...
        'rawBase', rawBase, 'baseVar', baseVar, 'baseIdx', baseIdx, 'sc', sc, 'P', P);
end
matFile = fullfile(root, 'probes', 'm10_prod_pass.mat');
[~, prodHash] = system(sprintf('git -C %s hash-object archive/au_pac.mod', repo));
prodHash = strtrim(prodHash);
save(matFile, 'PROD', 'i_ss_v', 'tp_ss_v', 'i_ss_us_v', 'pi_ss_au_v', 'pi_ss_us_v', ...
     'alpha_s_rlong_v', 'sgapBlockProd', 'hasPVMODE0', 'hasCOMFX0', 'prodHash', 'H', 'need', ...
     'shockList', 'certQMap');
fprintf('M10 PASS 1 (PRODUCTION): WROTE %s (au_pac.mod hash-object %s)\n', matFile, prodHash(1:12));
cd(entryDir);
catch ME
    cd(entryDir);
    fprintf('M10 PASS 1 (PRODUCTION): ABORTED -- no report written\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
    return
end

