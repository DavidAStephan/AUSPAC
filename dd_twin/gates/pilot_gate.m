% pilot_gate — the consumption-pilot correctness WALL (G1-pattern, register §1.-69
% §6, extended at §1.-70 Step 1 part 2 for the Design II composite target).
%
%   WALL 1  BASELINE REPLICATION. Invert the residuals on history, re-simulate the
%           joint model with the INVERTED residuals, assert the simulation
%           reproduces the observed series (solver-tolerance-sized, measured).
%   WALL 2  the identity residual inverted to machine zero.
%   WALL 3  the zero-residual counterfactual stays finite.
%   WALL 4  the Design II composite mint on the PRODUCTION 23-state companion is
%           finite per component, with a finite nonzero growth-neutrality scalar.
%   WALL 5  the kind-ll component of that mint reproduces the frozen h_pac_c_*
%           literals in au_pac.mod — a BIJECTION (every frozen literal matched)
%           at bit level. This is the §1.-69 leg-A/leg-C closure in its third
%           encoding and the evidence checkpoint 1 turns on.
%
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
frep('dd-twin consumption-pilot gate — composite target (Design II), 5 walls\n');
frep('model: consumption_joint (dd_twin/model) | mint article: blocks/consumption_design2\n');
% Self-dating: a gate report is not proof the gate ran (§1.-2). On 2026-08-20 a
% pilot run died at step 2 and the PREVIOUS run''s complete report sat on disk
% reading ALL PASS. The stamp makes that visible without opening a log.
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

allpass = true;

% The backward simulator's Newton reads options_.dynatol.{f,x} (defaults 1e-5 —
% shipped +backward_model/simul_nonlinear_model.m:83). The replication wall is
% solver-tolerance-sized, so pin the tolerance well below the wall.
options_.dynatol.f = 1e-12;
options_.dynatol.x = 1e-12;
options_.simul.maxit = 200;

dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
dbase{'res_AU_HH_COR'} = [];   % residuals are re-derived by inversion below
dbase{'res_AU_IB_M'}   = [];
dbase{'res_AU_IB_NM'}  = [];

% The composite target replaces the single pac_expectation_pac_<model> variable of
% part 1 with one auxiliary per component (pe_ocor, pe_i_gap) plus the target's
% nonstationary part — all endogenous in the joint model, so the inversion needs
% them observed. 7.0 tag convention (§1.-69) still applies to the auxnames.
dbase = equation.evaluate(dbase, {'AU_HH_TARGET_ns', 'pe_ocor', 'pe_i_gap', 'AU_I_GAP_LAG', ...
                                  'pac_expectation_pac_mining', 'pe_ibnm_o', 'pe_rkb', ...
                                  'AU_IB_NM_TARGET_ns'});

% Ranges are DERIVED, never hardcoded: blocks arrive with different vintages (mining
% investment ends a quarter before the consumption panel) and a fixed end date would
% invert off a row of NaNs. lastobs is the last period at which EVERY model variable
% is observed.
dbase = dbase(dates('1994Q1'):dbase.dates(end));
mv    = intersect(dbase.name, [M_.endo_names; M_.exo_names]);
obs   = all(isfinite(dbase{mv{:}}.data), 2);
lastobs  = dbase.dates(find(obs, 1, 'last'));
firstinv = max(dates('1995Q1'), dbase.dates(find(obs, 1, 'first')));
frep('derived sample: inversion %s..%s (last period with every model variable observed)\n\n', ...
     char(firstinv), char(lastobs));

[dbase, info] = checkdatabaseforinversion(dbase(firstinv:lastobs), M_);
[residuals, info] = calibrateresiduals(dbase(firstinv+2:lastobs), info, M_);

% --- WALL 2 (checked first, it needs only the residuals): the identity residual
% res_AU_YER must invert to machine zero — AU_REST_DEM was built as AU_YER-AU_HH_COR.
r = residuals.res_AU_YER.data; r = r(isfinite(r));
idmax = max(abs(r));
frep('WALL 2 identity residual: max|res_AU_YER| = %.3e (wall 1e-9 on cvm levels ~1e5) : %s\n', ...
    idmax, string(idmax < 1e-9*1e5));
if ~(idmax < 1e-9*1e5), allpass = false; end

% --- WALL 1: replication. Simulate 2013Q1..2015Q4 with the INVERTED residuals;
% the paths must reproduce the observed data. AU_HH_OCOR_L is already a LOG (the
% composite-target API forbids unary ops in the target equation, so the O-target
% is carried as a log variable) — comparing it in logs again would be a log of a
% log, so it is differenced in its own space.
start_date = dates('2013Q1'); end_date = dates('2015Q4');
dbase_full = merge(dbase, residuals);
innovations = dbase_full{M_.exo_names{:}};
all_vars  = [setdiff(M_.exo_names, residuals.name); M_.endo_names];
dbase_mod = dbase{all_vars{:}};
sim = simul_backward_model(dbase_mod(firstobservedperiod(dbase_mod):start_date-1), ...
    length(start_date:end_date), innovations(start_date:end_date));

worst = 0; worstname = '';
repvars = {'AU_HH_COR', true; 'AU_HH_OCOR_L', false; 'AU_YER', true; ...
           'AU_IB_M', true; 'AU_IB_M_O', false; 'AU_PCOM_L', false; ...
           'AU_IB_NM', true; 'AU_IB_NM_O', false};
for k = 1:size(repvars,1)
    v = repvars{k,1}; takelog = repvars{k,2};
    a = sim{v}(start_date:end_date).data; b = dbase{v}(start_date:end_date).data;
    if takelog, a = log(a); b = log(b); end
    gap = max(abs(a - b));
    frep('WALL 1 replication %-14s max|log-space sim-data| = %.3e\n', v, gap);
    if gap > worst, worst = gap; worstname = v; end
end
frep('WALL 1 replication worst = %.3e on %s (wall 1e-6, solver-tolerance-sized) : %s\n', ...
    worst, worstname, string(worst < 1e-6));
if ~(worst < 1e-6), allpass = false; end

% --- WALL 3: the zero-residual counterfactual is finite (the forecast mode exists)
% AND it actually MOVES. Finiteness alone cannot fail if simul_backward_model were
% silently echoing the input database — which is the failure mode WALL 1's
% machine-zero replication would also survive. Zeroing the host residual must
% change the consumption path by an economically visible amount (§1.-56: a control
% that cannot visibly FAIL proves nothing).
innovations0 = innovations;
innovations0.res_AU_HH_COR = innovations0.res_AU_HH_COR*0;
sim0 = simul_backward_model(dbase_mod(firstobservedperiod(dbase_mod):start_date-1), ...
    length(start_date:end_date), innovations0(start_date:end_date));
fin0 = all(isfinite(sim0.AU_HH_COR(start_date:end_date).data)) && all(isfinite(sim0.AU_YER(start_date:end_date).data));
moved = max(abs(log(sim0.AU_HH_COR(start_date:end_date).data) - log(dbase.AU_HH_COR(start_date:end_date).data)));
ok0 = fin0 && moved > 1e-4;
frep('WALL 3 zero-residual counterfactual: finite = %s, max|dlog vs data| = %.3e (must exceed 1e-4) : %s\n', ...
     string(fin0), moved, string(ok0));
if ~ok0, allpass = false; end

% --- WALLS 4 and 5: the Design II mint on the PRODUCTION companion. Read from the
% artefact blocks/consumption_design2.m saved this run — never re-derived here and
% never hardcoded (hardcoded baselines have silently decoupled three times).
mintmat = fullfile(root, 'blocks', 'consumption_design2_mint.mat');
if ~isfile(mintmat)
    frep('\nWALL 4/5 SKIPPED: %s absent — run blocks/consumption_design2 first\n', mintmat);
    allpass = false;
else
    S = load(mintmat); d2 = S.d2;
    n1 = numel(d2.vals_c1); n2 = numel(d2.vals_c2);
    ok4 = all(isfinite(d2.vals_c1)) && all(isfinite(d2.vals_c2)) && isfinite(d2.gn1) && d2.gn1 ~= 0;
    frep('\nWALL 4 Design II per-component mint on the production 23-state companion:\n');
    frep('       component1 (c_star, dd): %d h-params, max|h| = %.6e\n', n1, max(abs(d2.vals_c1)));
    frep('       component2 (c_hat,  ll): %d h-params, max|h| = %.6e\n', n2, max(abs(d2.vals_c2)));
    frep('       growth-neutrality correction = %.16f (finite and nonzero)\n', d2.gn1);
    frep('WALL 4 all component h finite AND dd GN finite/nonzero : %s\n', string(ok4));
    if ~ok4, allpass = false; end

    bijective = (d2.nmatched == d2.nfrozen);
    ok5 = bijective && (d2.worst_reconciliation < 1e-12);
    frep('\nWALL 5 ll component vs the frozen h_pac_c_* literals in dynare/au_pac.mod:\n');
    frep('       matched %d of %d frozen literals (bijection required) : %s\n', ...
         d2.nmatched, d2.nfrozen, string(bijective));
    frep('       worst |diff| = %.3e on %s (wall 1e-12, a BIT-LEVEL claim)\n', ...
         d2.worst_reconciliation, d2.worstname);
    frep('WALL 5 composite target preserves production''s forward transmission : %s\n', string(ok5));
    if ~ok5, allpass = false; end
end

frep('\n');
if allpass
    frep('PILOT GATE: ALL PASS\n');
else
    frep('PILOT GATE: FAIL\n');
end
fclose(fid);
fprintf('pilot_gate: report written to %s\n', report);
type(report);
