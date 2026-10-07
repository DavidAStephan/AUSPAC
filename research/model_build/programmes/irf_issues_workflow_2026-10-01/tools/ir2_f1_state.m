function ir2_f1_state()
% 2026-10-06: TOL env -- 'default' leaves Dynare's dynatol/maxit (as the evaluation harness does); else the tight setting below.
% ir2_f1_state -- IR2.F1 (F2), DIAGNOSIS ONLY: which global state does the forecast evaluation's WALL4 inversion step leave behind that makes
% the next simul_backward_model fail? (2011Q1 T0: auspac_baseline -> simulate = OK; auspac_baseline -> inversion re-simulation -> simulate = errorcode 4.)
% Reproduces forecast_eval_origin.m's inversion_wall body (a COPY, scratch, read-only intent), snapshots M_/options_/oo_ before and after it,
% lists every changed top-level field, then restores each changed field alone and re-runs the forecast simulation.
% Writes evidence/ir2/F1/state_diag.txt. CWD: auspac/model.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ir2_f1_state: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'blocks')); addpath(fullfile(root, 'scenario'));
here = fileparts(mfilename('fullpath')); addpath(fullfile(here, 'newton_shim'));
addpath(fullfile(root, '..', 'research', 'forecasting/forecast_evaluation_2026-10-01', 'tools'));   % pe_eval_names
fd = fopen(fullfile(here, '..', 'evidence', 'ir2', 'F1', ['state_diag_' getenv('IRF1_TOL') '.txt']), 'w'); c1 = onCleanup(@() fclose(fd));
global M_ options_ oo_ %#ok<GVMIS>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
tolmode = getenv('IRF1_TOL'); if ~strcmp(tolmode, 'default'), options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200; end
setenv('AUSPAC_LAUNCH', '2011Q1'); c0 = onCleanup(@() setenv('AUSPAC_LAUNCH', ''));
H = 40;
evalc('[init, innov0, exon, last, desc] = auspac_baseline(H, struct(''res_carry'', ''rebase'', ''trend'', true));');
fprintf(fd, 'ir2_f1_state | %s | launch %s | tol %s: dynatol.f %g x %g maxit %d solve_algo %d\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), char(last), tolmode, options_.dynatol.f, options_.dynatol.x, options_.simul.maxit, options_.solve_algo);
fprintf(fd, 'A. forecast right after auspac_baseline: %s\n', try_sim(init, H, innov0));
M0 = M_; O0 = options_; R0 = oo_;
% ---- the inversion_wall body (forecast_eval_origin.m:104-125), copied
R = desc.residuals;
db = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
drop = intersect(db.name, R.name); for k = 1:numel(drop), db{drop{k}} = []; end
db = equation.evaluate(db, pe_eval_names());
db = db(dates('1994Q1'):last);
firstinv = R.dates(1) - 2;
[db, ~] = checkdatabaseforinversion(db(firstinv:last), M_);
full = merge(db, R); innov = full{M_.exo_names{:}};
allv = [setdiff(M_.exo_names, R.name); M_.endo_names]; dm = full{allv{:}};
st = last - 7;
evalc('simul_backward_model(dm(firstobservedperiod(dm):st-1), 8, innov(st:last));');
% ----
M1 = M_; O1 = options_; R1 = oo_;
fprintf(fd, 'B. forecast after the inversion step: %s\n', try_sim(init, H, innov0));
chg = {};
for pair = {{'M_', M0, M1}, {'options_', O0, O1}, {'oo_', R0, R1}}
    p = pair{1}; f = union(fieldnames(p{2}), fieldnames(p{3}));
    for i = 1:numel(f)
        a = getfield_or(p{2}, f{i}); b = getfield_or(p{3}, f{i});
        if ~isequaln(a, b), chg(end+1, :) = {p{1}, f{i}}; fprintf(fd, '   changed: %s.%s\n', p{1}, f{i}); end %#ok<AGROW>
    end
end
for i = 1:size(chg, 1)   % restore ONE changed field (all others left as the inversion left them), re-run
    M_ = M1; options_ = O1; oo_ = R1;
    switch chg{i, 1}
      case 'M_', M_.(chg{i, 2}) = getfield_or(M0, chg{i, 2});
      case 'options_', options_.(chg{i, 2}) = getfield_or(O0, chg{i, 2});
      case 'oo_', oo_.(chg{i, 2}) = getfield_or(R0, chg{i, 2});
    end
    fprintf(fd, 'C. restore %s.%s alone -> forecast %s\n', chg{i, 1}, chg{i, 2}, try_sim(init, H, innov0));
end
fprintf(fd, '\nIR2.F1 STATE: DONE\n');
end

function r = try_sim(init, H, innov0)
try
    txt = evalc('s = simul_backward_model(init, H, innov0);'); nb = nnz(~isfinite(s.data(end-H+1:end, :)));   % no throw on Newton failure: test finiteness
    if nb == 0, r = 'OK (all finite)'; else, fp = regexp(txt, 'Newton failed in period (\S+)', 'tokens', 'once'); if isempty(fp), fp = {'?'}; end, r = sprintf('NEWTON FAILED in %s (%d non-finite)', fp{1}, nb); end
catch err
    m = regexprep(err.message, '\s+', ' '); r = ['FAILED -- ' m(1:min(end, 160))];
end
end

function v = getfield_or(s, f)
if isfield(s, f), v = s.(f); else, v = '<absent>'; end
end
