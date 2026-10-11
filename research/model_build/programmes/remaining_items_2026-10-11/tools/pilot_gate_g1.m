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
%   WALL 6  AUSPAC-side zero-loaded-channel guard: every declared kind-ll
%           component arrives in its host with material weight, measured in
%           contribution units, with an inline negative control (§1.-73).
%   WALL 5  the kind-ll component of that mint reproduces the frozen h_pac_c_*
%           literals in au_pac.mod — a BIJECTION (every frozen literal matched)
%           at bit level. This is the §1.-69 leg-A/leg-C closure in its third
%           encoding and the evidence checkpoint 1 turns on.
%
%   WALL 7  the capital accumulation identity inverts to machine zero (§1.-76).
%   WALL 8  the CES production function holds END TO END THROUGH THE SIMULATION —
%           on the simulated paths, not on the database, so it tests the compiled
%           equation, the cherrypicked parameters and the solver together.
%   WALL 9  the structural output gap is mean-zero and driftless WITHOUT having
%           been re-centred. §1.-75's construction re-centred explicitly, which
%           made any such check a tautology; this one can fail.
%
%   WALL 10 the import-content-weighted demand index AU_IAD_L agrees between the
%           bridge that built the series and the compiled model that carries the
%           identity (§1.-78) — the guard on a deliberate two-copy construction.
%   WALL 11 the same, for the NOMINAL ANCHOR AU_PIBAR / AU_PI_GAP (§1.-79). It is the
%           guard that would have caught §1.-79's own defect: AU_I_GAP was the wrong
%           object for four sessions because nothing compared AUSPAC's rate state
%           against production's definition of it.
%
% (Walls are listed in the order they were built, not the order they run.)
%
% Runs with CWD = auspac/model/ (needs the compiled consumption_joint). Writes
% ../gates/pilot_gate_report.txt; the report's final token is the verdict —
% judge by it, never by exit codes (§1.-66 discipline).

% CWD CONTRACT: this script runs with CWD = auspac/model/ (the joint model's json
% lookups are CWD-relative) and is called BY NAME with gates/ on the path — never
% via run(), whose evalin execution breaks mfilename and cd anchoring.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pilot_gate: CWD must be auspac/model');
root = fileparts(pwd);                                 % auspac/
addpath(fullfile(root, 'blocks'));                     % design2_spec, for WALL 5b
addpath(fullfile(root, 'parity'));                     % auspac_simul_bw, the production backward simulation (R180, §1.-726)
report = fullfile(root, 'gates', 'pilot_gate_g1_report.txt');   % RI.G G1: a DIAGNOSTIC copy of pilot_gate.m up to WALL 3; never the gate's report
fid = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC consumption-pilot gate — composite target (Design II), 11 walls\n');
frep('model: consumption_joint (auspac/model) | mint article: blocks/consumption_design2\n');
% Self-dating: a gate report is not proof the gate ran (§1.-2). On 2026-08-20 a
% pilot run died at step 2 and the PREVIOUS run''s complete report sat on disk
% reading ALL PASS. The stamp makes that visible without opening a log.
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

allpass = true;

% The backward simulator's Newton reads options_.dynatol.{f,x} (defaults 1e-5 —
% shipped +backward_model/simul_nonlinear_model.m:83). The replication wall is
% solver-tolerance-sized, so pin the tolerance well below the wall.
%
% ⚠ dynatol.f IS AN ABSOLUTE RESIDUAL TOLERANCE, and the demand identity WAS written
% on cvm LEVELS of order 1e5, so double precision floored the achievable residual at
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
% ⚠ R183 (register §1.-726, IR2.F4): "three orders below" holds only for a variable whose row of the
% contemporaneous inverse Jacobian is O(1). AU_S_GAP's row amplifies a residual-sized solver error
% 319x (record) to 389x (a 2020Q2 T2 build), mostly through the CPI-level equation, so 1e-9 can leave
% 3-4e-7 per quarter in it; post-COVID T2 builds then failed this wall on solver precision alone
% (1.0-1.5e-6, scaling with dynatol). WALL 1's replication therefore runs at dynatol.f 1e-11 / x 1e-14
% (reachable; 1e-13 is not), and the 1e-6 wall is unchanged. Every other wall keeps 1e-9 / 1e-12.
options_.dynatol.f = 1e-9;
options_.dynatol.x = 1e-12;
if ~isempty(getenv('AUSPAC_SOLVE_ALGO')), options_.solve_algo = str2double(getenv('AUSPAC_SOLVE_ALGO')); fprintf('pilot_gate: AUSPAC_SOLVE_ALGO -- backward solver solve_algo %d (forecast evaluation T2-F, register 1.-715 A1)\n', options_.solve_algo); end
options_.simul.maxit = 200;

dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
dbase{'res_AU_HH_COR'} = [];   % residuals are re-derived by inversion below
dbase{'res_AU_IB_M'}   = [];
dbase{'res_AU_IB_NM'}  = [];
dbase{'res_AU_IH'}     = [];
dbase{'res_AU_N_MKT'}  = [];   % ROW IG5
dbase{'res_AU_PQ_NM'}     = [];
dbase{'res_AU_I10Y'}   = [];
dbase{'res_AU_S_GAP'}  = [];
dbase{'res_AU_W'}      = [];
dbase{'res_AU_X_NR'}   = [];   % ROW IG3 (register 1.-545)
dbase{'res_AU_X_RES'}  = [];
dbase{'res_AU_M'}      = [];
dbase{'res_AU_G'}      = [];
dbase{'res_AU_U_GAP'}  = [];
dbase{'res_AU_KB'}     = [];   % §1.-76: the two capital accumulation identities
dbase{'res_AU_KH'}     = [];
dbase{'res_AU_HD_GAP'} = [];   % §1.-96

% The composite target replaces the single pac_expectation_pac_<model> variable of
% part 1 with one auxiliary per component (pe_ocor, pe_i_gap) plus the TARGET itself —
% all endogenous in the joint model, so the inversion needs them observed. Note it is
% the composite target variable now, not its `_ns` auxiliary: since §1.-74 the hosts
% error-correct to the full target, so `pac_target_nonstationary` is no longer
% referenced and the `_ns` variable is not generated at all.
% §1.-91: the evaluate list is FACTORED — auspac/pe_eval_names.m is the one copy
% (auspac_baseline.m reads the same function). Extend THAT list when a block gains a
% pac_target_info component (the §1.-90 calibrateresiduals lesson).
dbase = equation.evaluate(dbase, pe_eval_names());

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
%
% ⚠ RESTATED, NOT WIDENED, at §1.-94 (the scale-hygiene pass). The wall was written
% as the literal `1e-9*1e5`, i.e. "1e-9 RELATIVE on cvm levels ~1e5" — a DERIVED wall
% frozen into a literal. The scale-hygiene pass moved the cvm flows from $m to $bn, so
% the literal would have become 100x LOOSER in the relative terms it was written in:
% a silent weakening, which is the one thing a wall may never do quietly. The scale is
% now MEASURED from the series the wall is read on (§1.-81's doctrine — measure the
% offending equation's OWN scale, never infer it), so the wall means the same thing
% before and after, and BOTH numbers are printed so the change can be seen to tighten
% rather than loosen. Nothing about the criterion moved: 1e-9 relative, as always.
r = residuals.res_AU_YER.data; r = r(isfinite(r));
idmax = max(abs(r));
sc2   = max(abs(dbase.AU_YER(firstinv:lastobs).data));      % the identity's OWN scale
w2    = 1e-9*sc2;
frep('WALL 2 identity residual: max|res_AU_YER| = %.3e (wall 1e-9 relative on the\n', idmax);
frep('       identity''s own measured scale %.4e => %.3e; the retired §1.-73 literal\n', sc2, w2);
frep('       1e-9*1e5 = 1.000e-04 would now be %.0fx looser) : %s\n', 1e-4/w2, string(idmax < w2));
if ~(idmax < w2), allpass = false; end

% --- WALL 1: replication. Simulate 2013Q1..2015Q4 with the INVERTED residuals;
% the paths must reproduce the observed data. AU_HH_OCOR_L is already a LOG (the
% composite-target API forbids unary ops in the target equation, so the O-target
% is carried as a log variable) — comparing it in logs again would be a log of a
% log, so it is differenced in its own space.
start_date = dates('2013Q1'); end_date = dates('2015Q4');
if end_date > lastobs   % E1 (register 1.-715): a cut-off before 2015Q4 -- the same 12-quarter replication, ending at the last observation
    end_date = lastobs; start_date = lastobs - 11;
    frep('WALL 1 window: the data end at %s, before 2015Q4 -- replication over %s..%s instead (AUSPAC_DATA_END)\n', char(lastobs), char(start_date), char(end_date));
end
dbase_full = merge(dbase, residuals);
innovations = dbase_full{M_.exo_names{:}};
all_vars  = [setdiff(M_.exo_names, residuals.name); M_.endo_names];
dbase_mod = dbase{all_vars{:}};
options_.dynatol.f = 1e-11; options_.dynatol.x = 1e-14;   % R183: the replication solve only (see the note above)
sim = auspac_simul_bw(dbase_mod(firstobservedperiod(dbase_mod):start_date-1), ...
    length(start_date:end_date), innovations(start_date:end_date));
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12;    % restored for every later wall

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
           'AU_IAD_L', false; ...
           'AU_I_GAP', false; 'AU_PIBAR', false; 'AU_PI_GAP', false; ...
           'AU_G', true; 'AU_G_O', false; 'AU_U_GAP', false; 'AU_Y_GAP', false; ...
           'AU_KB', true; 'AU_KH', true; 'AU_K', true; ...
           'AU_YSTAR_L', false; 'AU_PROD_TR', false; 'AU_U', false; ...
           'AU_NSTAR_L', false; 'AU_ELS_L', false; ...
           ... % ⭑ M6 STAGE 3: the labour block's four new states. A port whose replication
           ... % is not walled is a port nothing tests — and AU_U_GAP, which they now
           ... % DETERMINE, is already the worst leg on this wall.
           'AU_N_LEVEL', false; 'AU_LFP_GAP', false; 'AU_H_GAP', false; ...
           'AU_H_STAR_GAP', false; ...
           ... % ⭑ M6 STEP s_bar: production's RER trend (au_pac.mod:2381). Walled for the
           ... % SAME reason STAGE 3's four are -- and walling it is not a formality here:
           ... % AU_S_BAR is a RESIDUAL-FREE identity, so its replication gap is the ONLY
           ... % thing that can catch its history disagreeing with its equation (§6 trap 2,
           ... % which broke WALL 1 twice). A residual would have hidden exactly that.
           'AU_S_BAR', false; ...
           ... % ⭑ M6 STAGE 7 STEP A: the rate chain and the house-price/user-cost chain.
           ... % FOUR of these are RESIDUAL-FREE identities -- AU_I_AU, AU_PH_EQ, AU_PH_GAP
           ... % and AU_UC_H_GAP -- so their replication gap is the ONLY thing that can catch a
           ... % history disagreeing with its equation: there is no residual to absorb the error
           ... % (§6 trap 2, which broke WALL 1 twice). ⚠ This sentence first named THREE and
           ... % omitted AU_PH_EQ; corrected by REPHRASING rather than pinning, which is Check R's
           ... % standing instruction and the right treatment for a claim that was simply wrong.
           'AU_I_AU', false; 'AU_I_LH', false; ...
           'AU_TAU_PROP_GAP', false; 'AU_TAU_STAMP_GAP', false; 'AU_UC_TREND', false; ...
           'AU_PH_EQ', false; 'AU_DLN_PH', false; 'AU_PH_GAP', false; 'AU_UC_H_GAP', false; ...
           ... % ⭑ M6 STAGE 7 STEP D: production's tau_GST_gap. Walled for the §1.-192 reason and
           ... % for one more that is specific to it: its history is GENERATED by the very law the
           ... % joint model runs (au_pac.mod:3345 on AU_Y_GAP, zero innovations), so this wall is
           ... % the direct test that the CONSTRUCTION and the EQUATION agree -- §6 trap 2, which
           ... % broke WALL 1 at each of the last two steps. res_pq_taugst is identically zero, so
           ... % there is no residual to absorb a disagreement.
           'AU_TAU_GST_GAP', false; ...
           ... % ROW IG0 (register 1.-529): the discrepancy account's RESIDUAL-FREE identities -- their histories are generated by their own laws
           'AU_TLS', true; 'AU_GDPI_N', true; ...
           ... % ROW IG2 (register 1.-539): AU_SD is EXOGENOUS (data) since IG2; the market RESIDUAL and the demand gap DERIVED from it take its row
           'AU_Q_NM', true; 'AU_YHAT_NM_DEM', false; ...
           ... % ROW IG3 (register 1.-545): the export split's two levels and the inventory flow that now carries the supply buffers
           'AU_X_RES', true; 'AU_X_NR', true; 'AU_IV_L', false};
for k = 1:size(repvars,1)
    v = repvars{k,1}; takelog = repvars{k,2};
    a = sim{v}(start_date:end_date).data; b = dbase{v}(start_date:end_date).data;
    if takelog, a = log(a); b = log(b); end
    gap = max(abs(a - b), [], 'includenan'); if ~isfinite(gap), gap = Inf; end   % R183: a NaN path fails (max() omits NaN by default)
    frep('WALL 1 replication %-14s max|log-space sim-data| = %.3e\n', v, gap);
    if gap > worst, worst = gap; worstname = v; end
end
frep('WALL 1 replication worst = %.3e on %s (wall 1e-6; replication solved at dynatol.f 1e-11, R183) : %s\n', ...
    worst, worstname, string(worst < 1e-6));
if ~(worst < 1e-6), allpass = false; end

% --- WALL 3: the zero-residual counterfactual is finite (the forecast mode exists)
% AND it actually MOVES. Finiteness alone cannot fail if simul_backward_model were
% silently echoing the input database — which is the failure mode WALL 1's
% machine-zero replication would also survive. Zeroing the host residual must
% change the consumption path by an economically visible amount (§1.-56: a control
% that cannot visibly FAIL proves nothing).

% ====================== RI.G G1 DIAGNOSTIC (not the gate): WALL 3's counterfactual with the consumption residual SCALED ======================
rw = innovations.res_AU_HH_COR(start_date:end_date).data; rall = innovations.res_AU_HH_COR.data; rall = rall(isfinite(rall));
frep('G1 res_AU_HH_COR over the WALL 3 window: max|.| %.4e, mean %.4e | full sample: sd %.4e, max|.| %.4e\n', max(abs(rw)), mean(rw), std(rall), max(abs(rall)));
for lam = [1 0.9 0.75 0.5 0.25 0.1 0]
    innL = innovations; innL.res_AU_HH_COR = innL.res_AU_HH_COR*lam;
    try
        simL = auspac_simul_bw(dbase_mod(firstobservedperiod(dbase_mod):start_date-1), length(start_date:end_date), innL(start_date:end_date));
        fin = all(isfinite(simL.AU_HH_COR(start_date:end_date).data));
        mv = max(abs(log(simL.AU_HH_COR(start_date:end_date).data) - log(dbase.AU_HH_COR(start_date:end_date).data)));
        frep('G1 lambda %.2f : SOLVED, finite %d, max|dlog C vs data| %.4e\n', lam, fin, mv);
    catch err
        frep('G1 lambda %.2f : FAILED -- %s\n', lam, strrep(err.message(1:min(160,end)), newline, ' '));
    end
end
frep('G1 DIAGNOSTIC: DONE\n'); fclose(fid); return
