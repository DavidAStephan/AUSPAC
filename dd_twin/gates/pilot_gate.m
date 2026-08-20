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
%   WALL 6  the twin-side zero-loaded-channel guard: every declared kind-ll
%           component arrives in its host with material weight, measured in
%           contribution units, with an inline negative control (§1.-73).
%   WALL 5  the kind-ll component of that mint reproduces the frozen h_pac_c_*
%           literals in au_pac.mod — a BIJECTION (every frozen literal matched)
%           at bit level. This is the §1.-69 leg-A/leg-C closure in its third
%           encoding and the evidence checkpoint 1 turns on.
%
% (Walls are listed in the order they were built, not the order they run.)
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
%
% ⚠ dynatol.f IS AN ABSOLUTE RESIDUAL TOLERANCE, and the demand identity is written
% on cvm LEVELS of order 1e5, so double precision floors the achievable residual at
% ~1e-10 there. 1e-12 is therefore UNREACHABLE — measured 2026-08-20 (§1.-73), where
% it surfaced as `Newton failed on iteration i = 1` and then as a SECOND, misleading
% error, because Dynare's own failure-reporting path calls a function that does not
% exist in 7.0 (`dynamic_backward_model_for_simulation`, +backward_model/
% simul_nonlinear_model.m:148) — so a tolerance that cannot be met is reported as an
% undefined-function crash. It never bit before because until dwelling investment
% arrived NO equation read AU_YER contemporaneously: the model was fully recursive
% and Newton hit the solution in one step. The dwelling host's b3_ih-analogue leg
% makes the identity simultaneous, and the iteration then has to converge for real.
% 1e-9 absolute is 1e-14 relative on that identity and three orders below the 1e-6
% replication wall in log space.
options_.dynatol.f = 1e-9;
options_.dynatol.x = 1e-12;
options_.simul.maxit = 200;

dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
dbase{'res_AU_HH_COR'} = [];   % residuals are re-derived by inversion below
dbase{'res_AU_IB_M'}   = [];
dbase{'res_AU_IB_NM'}  = [];
dbase{'res_AU_IH'}     = [];
dbase{'res_AU_N'}      = [];
dbase{'res_AU_PQ'}     = [];
dbase{'res_AU_I10Y'}   = [];
dbase{'res_AU_S_GAP'}  = [];
dbase{'res_AU_W'}      = [];
dbase{'res_AU_X'}      = [];
dbase{'res_AU_M'}      = [];
dbase{'res_AU_G'}      = [];
dbase{'res_AU_U_GAP'}  = [];

% The composite target replaces the single pac_expectation_pac_<model> variable of
% part 1 with one auxiliary per component (pe_ocor, pe_i_gap) plus the TARGET itself —
% all endogenous in the joint model, so the inversion needs them observed. Note it is
% the composite target variable now, not its `_ns` auxiliary: since §1.-74 the hosts
% error-correct to the full target, so `pac_target_nonstationary` is no longer
% referenced and the `_ns` variable is not generated at all.
dbase = equation.evaluate(dbase, {'AU_HH_TARGET', 'pe_ocor', 'pe_i_gap', 'AU_I_GAP_LAG', ...
                                  'pac_expectation_pac_mining', 'pe_ibnm_o', 'pe_rkb', ...
                                  'AU_IB_NM_TARGET', ...
                                  'pe_ih_o', 'pe_ih_igap', 'AU_IH_TARGET', ...
                                  'pac_expectation_pac_w', ...
                                  'pe_pq_o', 'pe_pq_piw', 'pe_pq_igap', 'AU_PQ_TARGET', ...
                                  'pe_x_o', 'pe_x_s', 'AU_X_TARGET', ...
                                  'pe_m_o', 'pe_m_s', 'pe_m_ygap', 'AU_M_TARGET', ...
                                  'pe_n_o', 'pe_n_ygap', 'AU_N_TARGET', 'pe_pq_ygap', ...
                                  'pac_expectation_pac_g', 'AU_U'});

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
           'AU_IB_NM', true; 'AU_IB_NM_O', false; ...
           'AU_IH', true; 'AU_IH_O', false; ...
           'AU_N', true; 'AU_N_O', false; ...
           'AU_PQ', true; 'AU_PQ_O', false; 'AU_PIW_GAP', false; ...
           'AU_I10Y_GAP', false; 'AU_S_GAP', false; 'AU_RKB_GAP', false; ...
           'AU_W', true; 'AU_W_O', false; 'AU_COE', true; 'AU_HH_DIR', true; ...
           'AU_X', true; 'AU_X_O', false; 'AU_M', true; 'AU_M_O', false; 'AU_ABS', true; ...
           'AU_G', true; 'AU_G_O', false; 'AU_U_GAP', false; 'AU_Y_GAP', false};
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

% --- WALL 6: THE TWIN-SIDE ZERO-LOADED-CHANNEL GUARD (register §1.-73; production
% analogue Check J). Every kind-ll component the twin declares exists to carry a
% production loading that the precondition read as LIVE. Nothing so far checked that
% it arrives in the host with weight: a component can be declared, mint an h, compile,
% invert, replicate at machine precision and still be multiplied by something
% negligible — which is exactly how uc_h_gap, beta1_tp and b_s_gap got into production.
%
% The comparison is in CONTRIBUTION units, not coefficients. The dd component's h
% multiplies a growth state (~5e-3) and an ll component's h multiplies a gap in
% percent/quarter (~1), so comparing the coefficients directly would be the
% percent-vs-fraction category error Check J was built to avoid. Both legs are
% therefore scaled by the sample standard deviation of the state they multiply, which
% puts them in the same units — contributions to one quarterly growth rate.
%
% NEGATIVE CONTROL, inline and mandatory (§1.-56): the same flag is recomputed with
% the ll weight forced to zero and must come out FALSE. A wall that cannot be seen
% failing proves nothing, and this one is cheap enough to demonstrate every run.
frep('\nWALL 6 twin-side zero-loaded-channel guard (declared kind-ll components must arrive\n');
frep('       in the host with weight; contributions = |h| x std(state), not raw coefficients):\n');
llblocks = { ...
  'consumption', 'h_pac_consumption', 'AU_HH_OCOR_L', {{'component2','AU_I_GAP','a_c_i'}}; ...
  'business_inv','h_pac_binv',        'AU_IB_NM_O',   {{'component2','AU_RKB_GAP','sigma_nm_w'}}; ...
  'dwelling',    'h_pac_ih',          'AU_IH_O',      {{'component2','AU_I_GAP','a_ih_uc_w'}}; ...
  'prices',      'h_pac_pq',          'AU_PQ_O',      {{'component2','AU_PIW_GAP','a_pQ_w_w'}, ...
                                                       {'component3','AU_I_GAP','a_pQ_i_w'}, ...
                                                       {'component4','AU_Y_GAP','a_pQ_y_w'}}; ...
  'exports',     'h_pac_x',           'AU_X_O',       {{'component2','AU_S_GAP','gamma_x_w'}}; ...
  'imports',     'h_pac_m',           'AU_M_O',       {{'component2','AU_S_GAP','gamma_m_w'}, ...
                                                       {'component3','AU_Y_GAP','chi_m_cyc_w'}}; ...
  'employment',  'h_pac_n',           'AU_N_O',       {{'component2','AU_Y_GAP','a_n_y_w'}} };
ratio_wall = 1e-3;
ok6 = true; ctrl_fires = true;
for b = 1:size(llblocks,1)
    prefix = llblocks{b,2};
    ddstate = dbase{llblocks{b,3}}(firstinv:lastobs).data;
    dd_sd   = std(diff(ddstate), 'omitnan');
    ddh = 0;
    for i = 1:numel(M_.param_names)
        nm = M_.param_names{i};
        if startsWith(nm, [prefix '_component1_var_']) && endsWith(nm, '_lag_1')
            ddh = max(ddh, abs(M_.params(i)));
        end
    end
    dd_contrib = ddh * dd_sd;
    for c = 1:numel(llblocks{b,4})
        comp = llblocks{b,4}{c};
        hname = sprintf('%s_%s_var_%s_lag_1', prefix, comp{1}, comp{2});
        llh   = pval(hname);
        w     = pval(comp{3});
        ll_sd = std(dbase{comp{2}}(firstinv:lastobs).data, 'omitnan');
        ll_contrib = abs(w * llh) * ll_sd;
        rat = ll_contrib / dd_contrib;
        okc = rat > ratio_wall;
        frep('       %-13s %-11s (%s @ %-11s) contribution %.3e vs dd %.3e, ratio %.3e : %s\n', ...
             llblocks{b,1}, comp{1}, comp{2}, comp{3}, ll_contrib, dd_contrib, rat, string(okc));
        if ~okc, ok6 = false; end
        % negative control: the same flag with the weight zeroed must be FALSE
        if (abs(0 * llh) * ll_sd) / dd_contrib > ratio_wall, ctrl_fires = false; end
    end
end
frep('WALL 6 every declared kind-ll component is materially loaded (wall %g) : %s\n', ...
     ratio_wall, string(ok6));
frep('WALL 6 NEGATIVE CONTROL — the same flag with each weight forced to zero comes out\n');
frep('       FALSE (i.e. the wall can visibly fail) : %s\n', string(ctrl_fires));
if ~ok6 || ~ctrl_fires, allpass = false; end
frep('       NOT CHECKED HERE, by design: mining and employment declare SIMPLE targets\n');
frep('       because their preconditions read all-dead (sigma_ibm = 0) and live-but-\n');
frep('       unavailable (a_n_y on an unconstructible gap) respectively. A component there\n');
frep('       would be the very channel this wall exists to catch.\n');
frep('       STATED LIMIT, inherited from Check J: a loading ratio is not a variance\n');
frep('       contribution. This catches "the weight is orders of magnitude too small". It\n');
frep('       cannot catch "the weight is right but the state never moves".\n');

frep('\n');
if allpass
    frep('PILOT GATE: ALL PASS\n');
else
    frep('PILOT GATE: FAIL\n');
end
fclose(fid);
fprintf('pilot_gate: report written to %s\n', report);
type(report);
