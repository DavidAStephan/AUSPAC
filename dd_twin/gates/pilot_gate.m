% pilot_gate — the consumption-pilot correctness WALL (G1-pattern, register §1.-69 §6):
% BASELINE REPLICATION. Invert the residuals on history, re-simulate the joint model
% with the INVERTED residuals, and assert the simulation reproduces the observed
% series exactly (solver-tolerance-sized wall, measured and reported). Then assert
% the identity residual inverted to machine zero (the data satisfies the GDP split
% exactly by construction) and that the zero-residual counterfactual stays finite.
% Runs with CWD = dd_twin/model/ (needs the compiled consumption_joint). Writes
% ../gates/pilot_gate_report.txt; the report's final token is the verdict —
% judge by it, never by exit codes (§1.-66 discipline).

% CWD CONTRACT: this script runs with CWD = dd_twin/model/ (the joint model's json
% lookups are CWD-relative) and is called BY NAME with gates/ on the path — never
% via run(), whose evalin execution breaks mfilename and cd anchoring.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pilot_gate: CWD must be dd_twin/model');
root = fileparts(pwd);                                 % dd_twin/
report = fullfile(root, 'gates', 'pilot_gate_report.txt');
fid = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin consumption-pilot gate — baseline replication wall\n');
frep('run: 2026-08-20, model: consumption_joint (dd_twin/model)\n\n');

allpass = true;

% The backward simulator's Newton reads options_.dynatol.{f,x} (defaults 1e-5 —
% shipped +backward_model/simul_nonlinear_model.m:83). The replication wall is
% solver-tolerance-sized, so pin the tolerance well below the wall.
options_.dynatol.f = 1e-12;
options_.dynatol.x = 1e-12;
options_.simul.maxit = 200;

dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
dbase = dbase(dates('1994Q1'):dates('2026Q1'));
dbase{'res_AU_HH_COR'} = [];   % residuals are re-derived by inversion below

% The PAC expectation series the inversion needs (7.0 tag convention, §1.-69).
dbase = equation.evaluate(dbase, {'pac_expectation_pac_consumption'});

[dbase, info] = checkdatabaseforinversion(dbase(dates('1995Q1'):dates('2026Q1')), M_);
[residuals, info] = calibrateresiduals(dbase(dates('1995Q3'):dates('2026Q1')), info, M_);

% --- WALL 2 (checked first, it needs only the residuals): the identity residual
% res_AU_YER must invert to machine zero — AU_REST_DEM was built as AU_YER-AU_HH_COR.
r = residuals.res_AU_YER.data; r = r(isfinite(r));
idmax = max(abs(r));
frep('WALL 2 identity residual: max|res_AU_YER| = %.3e (wall 1e-9 on cvm levels ~1e5) : %s\n', ...
    idmax, string(idmax < 1e-9*1e5));
if ~(idmax < 1e-9*1e5), allpass = false; end

% --- WALL 1: replication. Simulate 2013Q1..2015Q4 with the INVERTED residuals;
% the paths must reproduce the observed data.
start_date = dates('2013Q1'); end_date = dates('2015Q4');
dbase_full = merge(dbase, residuals);
innovations = dbase_full{M_.exo_names{:}};
all_vars  = [setdiff(M_.exo_names, residuals.name); M_.endo_names];
dbase_mod = dbase{all_vars{:}};
sim = simul_backward_model(dbase_mod(firstobservedperiod(dbase_mod):start_date-1), ...
    length(start_date:end_date), innovations(start_date:end_date));

worst = 0; worstname = '';
for v = {'AU_HH_COR','AU_HH_OCOR','AU_YER'}
    gap = max(abs(log(sim{v{1}}(start_date:end_date).data) - log(dbase{v{1}}(start_date:end_date).data)));
    frep('WALL 1 replication %-12s max|dlog sim-data| = %.3e\n', v{1}, gap);
    if gap > worst, worst = gap; worstname = v{1}; end
end
frep('WALL 1 replication worst = %.3e on %s (wall 1e-6, solver-tolerance-sized) : %s\n', ...
    worst, worstname, string(worst < 1e-6));
if ~(worst < 1e-6), allpass = false; end

% --- WALL 3: the zero-residual counterfactual is finite (the forecast mode exists).
innovations0 = innovations;
innovations0.res_AU_HH_COR = innovations0.res_AU_HH_COR*0;
sim0 = simul_backward_model(dbase_mod(firstobservedperiod(dbase_mod):start_date-1), ...
    length(start_date:end_date), innovations0(start_date:end_date));
ok0 = all(isfinite(sim0.AU_HH_COR(start_date:end_date).data)) && all(isfinite(sim0.AU_YER(start_date:end_date).data));
frep('WALL 3 zero-residual counterfactual finite : %s\n', string(ok0));
if ~ok0, allpass = false; end

frep('\n');
if allpass
    frep('PILOT GATE: ALL PASS\n');
else
    frep('PILOT GATE: FAIL\n');
end
fclose(fid);
fprintf('pilot_gate: report written to %s\n', report);
type(report);
