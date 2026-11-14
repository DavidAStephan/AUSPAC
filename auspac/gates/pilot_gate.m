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
report = fullfile(root, 'gates', 'pilot_gate_report.txt');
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
dbase{'res_AU_L_MKT'}  = [];   % ROW IG5
dbase{'res_AU_PQ_NM'}     = [];
dbase{'res_AU_I10Y'}   = [];
dbase{'res_AU_S_GAP'}  = [];
dbase{'res_AU_W'}      = [];
dbase{'res_AU_X_NR'}   = [];   % ROW IG3 (register 1.-545)
dbase{'res_AU_X_RES'}  = [];
dbase{'res_AU_X_AG'}   = [];   % ROW FS3 (R414, register §1.-1136): the farm export host's residual, solved by the inversion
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
% ⭐ CONTROL SP.N1-P1(d) (R352, register §1.-1043; PREREG_SP_NK.md): the NEW residuals are the SOLVED data-minus-law, and the shock-state identities hold on history. Checked on the residuals calibrateresiduals returned:
% res_AU_DWS = -res_AU_YHAT_DW_GAP and res_AU_NMKS = -res_AU_YHAT_NMK_GAP (the efficiency/shock components stay 0 on history, so AU_DWS, AU_NMKS and AU_C_RDEV are 0 and the GDP history is exact), AU_EPS_NMK =
% res_AU_YHAT_NMK_GAP (fiscal C-D1), and the mining gap's law reproduces AU_QM_GAP with res_AU_QM_GAP. Tolerance 1e-9 (the solver's, as WALL 7's old assert); AUSPAC_N1_GAPS=0 skips it (the record has no history residual).
if ~strcmp(getenv('AUSPAC_N1_GAPS'), '0')
    n1g_q = strings(dbase.nobs, 1); for n1g_i = 1:dbase.nobs, n1g_q(n1g_i) = string(strtrim(char(dbase.dates(n1g_i)))); end
    n1g_n = residuals.res_AU_QM_GAP.nobs; n1g_r = residuals.res_AU_QM_GAP.dates; n1g_rq = strings(n1g_n, 1);
    for n1g_i = 1:n1g_n, n1g_rq(n1g_i) = string(strtrim(char(n1g_r(n1g_i)))); end
    [n1g_f, n1g_ix] = ismember(n1g_rq, n1g_q);
    assert(all(n1g_f) && all(n1g_ix > 1), 'pilot_gate SP.N1 (P1d): a residual date is outside the database or has no lagged value');
    n1g_v = @(nm) residuals.(nm).data;
    for n1g_nm = {'res_AU_DWS', 'res_AU_NMKS', 'res_AU_YHAT_DW_GAP', 'res_AU_YHAT_NMK_GAP', 'res_AU_YHAT_AG_GAP'}
        assert(residuals.(n1g_nm{1}).nobs == n1g_n, 'pilot_gate SP.N1 (P1d): %s is not on the same dates as res_AU_QM_GAP', n1g_nm{1});
    end
    n1g_dws = n1g_v('res_AU_DWS') + n1g_v('res_AU_YHAT_DW_GAP'); n1g_nmks = n1g_v('res_AU_NMKS') + n1g_v('res_AU_YHAT_NMK_GAP');
    n1g_eps = dbase.AU_EPS_NMK.data(n1g_ix) - n1g_v('res_AU_YHAT_NMK_GAP');
    n1g_qm  = dbase.AU_QM_GAP.data(n1g_ix) - (pval('au_rho_qm')*dbase.AU_QM_GAP.data(n1g_ix - 1) + pval('au_psi_qm')*(dbase.AU_PCOM_L.data(n1g_ix) - dbase.AU_PCOM_BAR.data(n1g_ix)) ...
              + pval('au_psi_qm_wd')*dbase.AU_YHAT_US.data(n1g_ix - 1)/100) - n1g_v('res_AU_QM_GAP');
    n1g_z = [max(abs(dbase.AU_DWS.data(n1g_ix)), [], 'omitnan'), max(abs(dbase.AU_NMKS.data(n1g_ix)), [], 'omitnan')];
    if ismember('AU_C_RDEV', dbase.name), n1g_z(3) = max(abs(dbase.AU_C_RDEV.data(n1g_ix)), [], 'omitnan'); end
    n1g_w = [max(abs(n1g_dws), [], 'omitnan'), max(abs(n1g_nmks), [], 'omitnan'), max(abs(n1g_eps), [], 'omitnan'), max(abs(n1g_qm), [], 'omitnan')];
    n1g_s = [std(n1g_v('res_AU_QM_GAP'), 'omitnan'), std(n1g_v('res_AU_YHAT_NMK_GAP'), 'omitnan'), std(n1g_v('res_AU_YHAT_DW_GAP'), 'omitnan'), std(n1g_v('res_AU_YHAT_AG_GAP'), 'omitnan')];
    n1g_ok = all(n1g_w < 1e-9) && all(n1g_z < 1e-12);
    frep('SP.N1 P1(d): max|res_AU_DWS + res_AU_YHAT_DW_GAP| %.2e  max|res_AU_NMKS + res_AU_YHAT_NMK_GAP| %.2e  max|AU_EPS_NMK - res_AU_YHAT_NMK_GAP| %.2e  max|AU_QM_GAP law with res_AU_QM_GAP| %.2e (wall 1e-9); max|AU_DWS| %.1e max|AU_NMKS| %.1e (wall 1e-12) : %s\n', ...
         n1g_w, n1g_z(1), n1g_z(2), string(n1g_ok));
    frep('SP.N1 residual sds (REPORTED; Tier 0 0.0193 / 0.0101 / 0.0020 / 0.0557): res_AU_QM_GAP %.4f  res_AU_YHAT_NMK_GAP %.4f  res_AU_YHAT_DW_GAP %.4f  res_AU_YHAT_AG_GAP %.4f\n', n1g_s);
    if ~n1g_ok, allpass = false; end
end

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
           'AU_N', true; 'AU_L_O', false; ...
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
           'AU_TAU_STAMP_GAP', false; 'AU_UC_TREND', false; ...   % R367: AU_TAU_PROP_GAP, AU_UC_H_GAP deleted
           'AU_PH_EQ', false; 'AU_DLN_PH', false; 'AU_PH_GAP', false; ...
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
innovations0 = innovations;
innovations0.res_AU_HH_COR = innovations0.res_AU_HH_COR*0;
sim0 = auspac_simul_bw(dbase_mod(firstobservedperiod(dbase_mod):start_date-1), ...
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
    frep('\nWALL 5 ll component vs the frozen h_pac_c_* literals in archive/au_pac.mod:\n');
    frep('       matched %d of %d frozen literals (bijection required) : %s\n', ...
         d2.nmatched, d2.nfrozen, string(bijective));
    frep('       worst |diff| = %.3e on %s (wall 1e-12, a BIT-LEVEL claim)\n', ...
         d2.worst_reconciliation, d2.worstname);
    frep('WALL 5 composite target preserves production''s forward transmission : %s\n', string(ok5));
    if ~ok5, allpass = false; end

    % --- WALL 5b (§1.-76 Step 5): the same bijection on the OTHER FIVE production
    % companions. WALL 5 alone cannot separate "the composite target preserves the
    % forward transmission" from "consumption's companion happens to be block-diagonal
    % in a way that makes it work". Five more companions, with different state sets,
    % member counts and target economics, can — and mining is the control that keeps
    % the precondition from being decorative: it reads DEAD (sigma_ibm = 0) and takes a
    % SIMPLE kind-dl target rather than a composite.
    frep('\nWALL 5b the same bijection on the other five production companions (Step 5):\n');
    ok5b = true; nb = 0;
    for s5 = design2_spec()
        m5 = fullfile(root, 'blocks', [s5.key '_design2_mint.mat']);
        if ~isfile(m5)
            frep('       %-16s MINT ABSENT — run run_design2_mint or the pilot\n', s5.key);
            ok5b = false; continue
        end
        Q = load(m5); q = Q.d2; nb = nb + 1;
        okq = q.bijective && q.worst_reconciliation < 1e-12 && q.allpass;
        frep('       %-16s %-8s %2d/%2d frozen literals, worst |diff| = %.3e : %s\n', ...
             q.key, q.form, q.nmatched, q.nfrozen, q.worst_reconciliation, string(okq));
        if ~okq, ok5b = false; end
    end
    % ⭐ E6-b (ROW 5.4, register §1.-353; ruled at R12-P §1.-316 and authorised with the
    % versioned re-freeze at R6 §1.-343). The single sentence that stood here read "all N
    % further companions reproduce their frozen vectors bijectively", which CONFLATES TWO
    % CLAIMS that gates/wall5b_claim_split.txt measured separately: reproducing the frozen
    % LITERAL is 6 of 6, but reproducing production's LIVE REGIME=0 expectation TERM is only
    % 3 of 6. This line was left alone until now precisely because pilot_gate_report.txt is
    % IN the sealed frozen-parity record; it is split here in the same row that re-freezes it.
    % ⛔ THE 5b(ii) COUNT IS READ, NEVER TYPED -- kappa_live_report.txt is written by
    % aux/kappa_live_comparator.py from au_pac.mod at run time (wall5b_claim_split.txt's own
    % C9 control proves the count is parsed). If it cannot be read, say so; do not substitute.
    frep('WALL 5b(i)  all %d further companions reproduce their FROZEN LITERAL bijectively : %s\n', ...
         nb, string(ok5b));
    klr = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'aux', 'kappa_live_report.txt');
    if isfile(klr)
        ktxt = fileread(klr);
        k2 = regexp(ktxt, 'WALL 5b\(ii\)[^\n]*', 'match', 'once');
        if isempty(k2)
            frep('WALL 5b(ii) NOT READABLE -- kappa_live_report.txt carries no 5b(ii) line; NOT substituted\n');
        else
            frep('%s\n', strtrim(k2));
        end
    else
        frep('WALL 5b(ii) NOT READABLE -- aux/kappa_live_report.txt absent; NOT substituted\n');
    end
    frep('       ⚠ 5b(i) AND 5b(ii) ARE DIFFERENT CLAIMS. Bijective reproduction of the frozen\n');
    frep('       literal does NOT imply the companion reproduces production''s LIVE expectation\n');
    frep('       term; three of the six are DORMANT on that second test. The wall gates on\n');
    frep('       5b(i) only, which is what it has always measured.\n');
    frep('       ⚠ AND THE FIVE SHIP THE §1.-74 CORRECTED HOST EC FORM while consumption\n');
    frep('       ships the §1.-71 one. Both reconcile at bit level, which MEASURES that the\n');
    frep('       minted h-vector is invariant to the host''s error-correction expression —\n');
    frep('       what hVectors.m implies but nothing had tested. The §1.-74 defect was\n');
    frep('       therefore a SIMULATION defect only: the expectation was always right.\n');
    if ~ok5b, allpass = false; end
end

% --- WALL 6: THE AUSPAC-SIDE ZERO-LOADED-CHANNEL GUARD (register §1.-73; production
% analogue Check J). Every kind-ll component AUSPAC declares exists to carry a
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
frep('\nWALL 6 auspac-side zero-loaded-channel guard (declared kind-ll components must arrive\n');
frep('       in the host with weight; contributions = |h| x std(state), not raw coefficients):\n');
llblocks = { ...
  'consumption', 'h_pac_consumption', 'AU_HH_OCOR_L', {{'component2','AU_I_GAP','au_c_tw_i'}, ...
                                                       {'component3','AU_PI_GAP','au_c_tw_pi'}, ...
                                                       {'component4','AU_YH_RATIO','au_c_tw_yh'}}; ...
  ... % ROW TX1 2026-11-14: the WALL 6 row {'component5','AU_TAU_PAYG_GAP','au_c_tw_tau'} is DELETED -- belief component 5 (pe_c_tau) is retired, au_c_tw_tau = 0.
  ... % ⚠ M2/c 2026-08-26: consumption went 7 components -> 5. The AU_Y_GAP and AU_U_GAP ll legs
  ... % were retired (production's COMPANION has a_c_y = a_c_u = 0 exactly), and TAU RENUMBERED
  ... % FROM component7 TO component5. ⛔ REMOVING A COMPONENT RENUMBERS EVERY LATER ONE, so a
  ... % surviving row can silently point at the WRONG state. Verified against the compiled
  ... % h_pac_consumption_component*_var_* names, not assumed.
  ... % ⚠ M3/ib_nm 2026-08-26: the loose AU_RKB_GAP ll leg (@ sigma_nm_w) is replaced by ONE
  ... % component carrying production's whole var_ib. AU_RKB_GAP stays a COMPANION member.
  'business_inv','h_pac_binv',        'AU_IB_NM_O',   {{'component2','AU_IB_NM_HAT','au_binv_hat_w'}}; ...
  ... % ⚠ M2/ih 2026-08-26: dwelling went 3 components -> 2. The two loose ll legs (AU_I_GAP @
  ... % a_ih_uc_w, AU_HD_GAP @ a_ih_hd_w) are replaced by ONE carrying production's whole var_ih
  ... % (aux_housing_inv.mod:171). AU_I_GAP and AU_HD_GAP remain COMPANION members -- they still
  ... % predict, they just no longer decompose the target. ⛔ REMOVING A COMPONENT RENUMBERS THE
  ... % SURVIVORS; this row was read from the compiled h_pac_ih_component*_var_* names, and the
  ... % two asserts below now fail loudly rather than dying inside pval().
  'dwelling',    'h_pac_ih',          'AU_IH_O',      {{'component2','AU_IH_HAT','au_ih_hat_w'}}; ...
  ... % ⚠ M2/pQ 2026-08-26: prices went 6 components -> 2. Production's var_piQ_hat is ported as
  ... % ONE ll component (AU_PQ_HAT) in place of five loose legs, so a_pQ_w_w/i_w/y_w/pi_w/u_w are
  ... % all retired. ⭑ WALL 6 IS NOW MEASURING A DIFFERENT CHANNEL: the weight on this row is the
  ... % HOST-UNIT bridge au_pq_hat_tw = 0.01, and the h behind it is production's whole target law,
  ... % NOT a standalone slack or wage leg. The pre-registered a_pQ_u rule keyed on the OLD
  ... % standalone AU_U_GAP component and does NOT bind against this row -- see prices_block_report.
  'prices',      'h_pac_pq',          'AU_PQ_O',      {{'component2','AU_PQ_HAT','au_pq_hat_tw'}}; ...
  ... % P64 (R3): the exports/imports rows are GONE — trade is production's growth-form ECMs
  ... % since P64, not PAC hosts; there is no h_pac_x / h_pac_m mint to weigh any more. Their
  ... % stationary legs (gamma_x_w, gamma_m_w, chi_m_cyc_w) now sit INSIDE the O-objects.
  ... % ⚠ M3/n_nm 2026-08-26: the loose AU_Y_GAP ll leg (@ a_n_y_w, now RETIRED) is replaced by ONE
  ... % component carrying production's whole var_n. AU_Y_GAP stays a COMPANION member.
  'employment',  'h_pac_l',           'AU_L_O',       {{'component2','AU_L_HAT','au_l_hat_w'}} };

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
        % ⛔ A STALE llblocks ROW MUST SAY SO. Retiring a component renumbers the survivors and
        % retires its weight parameter; without this the run dies inside pval() with
        % "no compiled parameter named <x>" and no hint that THIS TABLE is what went stale.
        % It cost a full 15-minute battery on 2026-08-26.
        assert(any(strcmp(comp{3}, M_.param_names)), ...
            ['pilot_gate WALL 6: llblocks row %s/%s names weight `%s`, which is not a compiled ' ...
             'parameter. The block''s pac_target_info components changed -- re-read the compiled ' ...
             '%s_component*_var_* names and update the table (removing a component RENUMBERS the rest).'], ...
            llblocks{b,1}, comp{1}, comp{3}, prefix);
        assert(any(startsWith(M_.param_names, [prefix '_' comp{1} '_var_'])), ...
            'pilot_gate WALL 6: llblocks row %s names %s, which the mint did not produce.', ...
            llblocks{b,1}, comp{1});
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
frep('       NOT CHECKED HERE, by design: MINING declares a SIMPLE target because its\n');
frep('       precondition reads all-dead (sigma_ibm = 0), and a component there would be the\n');
frep('       very channel this wall exists to catch. ⚠ This note named EMPLOYMENT alongside\n');
frep('       it until the §1.-98 follow-up, on the §1.-73 reading that a_n_y sat on an\n');
frep('       unconstructible gap [superseded] — §1.-75 CONSTRUCTED that gap and the block has\n');
frep('       declared an AU_Y_GAP component ever since, so employment IS checked above like any\n');
frep('       other block. ⚠ Its population leg (a_n_pop = 1, the largest loading in n_hat) was\n');
frep('       ported and KILLED at K7 (§1.-98 follow-up) — see the register; it is a DEBT again,\n');
frep('       now a measured one rather than an unavailable one.\n');
frep('       STATED LIMIT, inherited from Check J: a loading ratio is not a variance\n');
frep('       contribution. This catches "the weight is orders of magnitude too small". It\n');
frep('       cannot catch "the weight is right but the state never moves".\n');

% ===================== THE STRUCTURAL SUPPLY SIDE: WALLS 7, 8, 9 =====================
% Three walls the §1.-76 supply block owes, each with a negative control that can be
% seen failing in the report (§1.-56).

% --- WALL 7: the capital accumulation identity. Same class as WALL 2's res_AU_YER —
% AU_KB and AU_KH were built in build_dbase.m as exact perpetual inventories of the
% AUSPAC's own investment, so inverting them must return machine zero. The wall is
% ABSOLUTE on $bn levels ~8e3, where double precision floors the residual at ~2e-12.
% Carrying the stock in $m would have put that floor at ~1e-9 — the wall itself.
frep('\nWALL 7 capital accumulation identity (register §1.-76):\n');
ok7 = true;
% ⭐ ROW SP.KS (R352, register §1.-1043; PREREG_SP_NK.md) WALL 7 RESTATED. [superseded 2026-10-27, row SP.KS] "inverting them must return machine zero" above -- true only while the stocks were exact PIMs of the model's own flow. The
% stocks are now the ABS 5204 stocks (build_dbase.m, SP.KS), so the capital law's residual is DATA MINUS LAW and is no longer zero by construction. The wall becomes three legs, each able to fail: (a) the quarters the projection
% continues from (after the last June benchmark) are the law itself: res_AU_KB_NM = res_AU_KH = 0 and res_AU_KB = (delta_k - delta_k_m)*KM(-1) (the one disclosed post-benchmark residual, the mining wedge inside AU_KB), all < 1e-9;
% (b) within every June year the residual is a PURE DEPRECIATION WEDGE: res_X(t)/X(t-1) constant to 1e-9 for KB_NM and KH, and for KB after removing res_KB_NM, per KM(-1); (c) the June levels equal the ABS stocks to 1e-9 $bn
% (KB_NM, KH, KB = k_market, KM = AU_KB - AU_KB_NM = k_mining). AUSPAC_KS_STOCKS=0 keeps the old assert (control C0). KM here is the implied stock AU_KB - AU_KB_NM (the identity), independent of the SP.DN3 switch.
ks7_on = ~strcmp(getenv('AUSPAC_KS_STOCKS'), '0');
if ~ks7_on
    for v = {'res_AU_KB', 'res_AU_KH'}
        r = residuals.(v{1}).data; r = r(isfinite(r));
        m7 = max(abs(r));
        frep('       max|%-11s| = %.3e (wall 1e-9 on $bn stocks ~8e3) : %s\n', v{1}, m7, string(m7 < 1e-9));
        if ~(m7 < 1e-9), ok7 = false; end
    end
else
    ks7_q = strings(dbase.nobs, 1); for ks7_i = 1:dbase.nobs, ks7_q(ks7_i) = string(strtrim(char(dbase.dates(ks7_i)))); end
    ks7_n = residuals.res_AU_KB.nobs; ks7_r = residuals.res_AU_KB.dates; ks7_rq = strings(ks7_n, 1);
    for ks7_i = 1:ks7_n, ks7_rq(ks7_i) = string(strtrim(char(ks7_r(ks7_i)))); end
    [ks7_f, ks7_ix] = ismember(ks7_rq, ks7_q);
    assert(all(ks7_f) && all(ks7_ix > 1), 'pilot_gate WALL 7 (SP.KS): a residual date is outside the database or has no lagged stock');
    assert(residuals.res_AU_KH.nobs == ks7_n && residuals.res_AU_KB_NM.nobs == ks7_n, 'pilot_gate WALL 7 (SP.KS): res_AU_KH / res_AU_KB_NM are not on the same dates as res_AU_KB');
    ks7_rB = residuals.res_AU_KB.data; ks7_rH = residuals.res_AU_KH.data; ks7_rN = residuals.res_AU_KB_NM.data;
    ks7_fin = isfinite(ks7_rB) & isfinite(ks7_rH) & isfinite(ks7_rN);
    ks7_KB = dbase.AU_KB.data; ks7_KH = dbase.AU_KH.data; ks7_KN = dbase.AU_KB_NM.data; ks7_KA = dbase.AU_KB_AG.data; ks7_KM = ks7_KB - ks7_KN - ks7_KA;   % ROW M2(a) (R418, register §1.-1146): AU_KB = KB_NM + KM + the farm stock
    ks7_rA = residuals.res_AU_KB_AG.data;   % ROW M2(a) (R418, register §1.-1146)
    ks7_C = readtable(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'data', 'market_sector_capital.csv'));
    [ks7_fb, ks7_bi] = ismember(string(ks7_C.year) + "Q2", ks7_q);
    ks7_fb = ks7_fb & isfinite(ks7_C.k_market) & isfinite(ks7_C.k_nonmining_market) & isfinite(ks7_C.k_dwellings) & isfinite(ks7_C.k_mining);
    ks7_bi = ks7_bi(ks7_fb); ks7_Cb = ks7_C(ks7_fb, :);
    % ROW M2(a) (R418, register §1.-1146): the farm net capital stock (ABS 5204 T63, data/farm_gfcf_q.csv) at each June; KB_NM's benchmark is k_nonmining_market MINUS it
    ks7_F = readtable(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'data', 'farm_gfcf_q.csv'), 'CommentStyle', '#', 'TextType', 'string');
    ks7_Fj = isfinite(double(ks7_F.k_ag_june)); ks7_Fy = str2double(extractBefore(ks7_F.TIME_PERIOD(ks7_Fj), 5)); ks7_Fv = double(ks7_F.k_ag_june(ks7_Fj));
    [ks7_Fin, ks7_Floc] = ismember(ks7_Cb.year, ks7_Fy); assert(all(ks7_Fin), 'pilot_gate WALL 7 (ROW M2(a) (R418, register §1.-1146)): a June benchmark year has no farm stock');
    ks7_kag = ks7_Fv(ks7_Floc);
    assert(numel(ks7_bi) >= 25 && all(diff(ks7_bi) > 0), 'pilot_gate WALL 7 (SP.KS): fewer than 25 June benchmarks inside the database (%d)', numel(ks7_bi));
    % (c) June levels = ABS
    assert(all(isfinite(ks7_KN(ks7_bi))) && all(isfinite(ks7_KH(ks7_bi))) && all(isfinite(ks7_KB(ks7_bi))), 'pilot_gate WALL 7 (SP.KS): a stock is not finite at a June benchmark');
    ks7_lv = [max(abs(ks7_KN(ks7_bi) - (ks7_Cb.k_nonmining_market - ks7_kag)/1000)), max(abs(ks7_KH(ks7_bi) - ks7_Cb.k_dwellings/1000)), ...
              max(abs(ks7_KB(ks7_bi) - ks7_Cb.k_market/1000)), max(abs(ks7_KM(ks7_bi) - ks7_Cb.k_mining/1000)), max(abs(ks7_KA(ks7_bi) - ks7_kag/1000))];   % ROW M2(a) (R418, register §1.-1146): KB_NM ex-farm; + the farm stock
    ks7_okc = all(ks7_lv < 1e-9);
    frep('       (c) June levels = ABS 5204 at %d benchmarks: max|KB_NM %.2e  KH %.2e  KB(k_market) %.2e  KM(KB-KB_NM-KB_AG vs k_mining) %.2e  KB_AG(farm) %.2e| (wall 1e-9 $bn) : %s\n', numel(ks7_bi), ks7_lv, string(ks7_okc));
    % (a) the post-benchmark window is the law itself, bar the mining wedge
    ks7_post = ks7_fin & (ks7_ix > max(ks7_bi)); assert(any(ks7_post), 'pilot_gate WALL 7 (SP.KS): no residual quarter after the last June benchmark');
    ks7_dk = pval('au_delta_k'); ks7_dm = pval('au_delta_k_m');
    ks7_a = [max(abs(ks7_rN(ks7_post))), max(abs(ks7_rH(ks7_post))), max(abs(ks7_rB(ks7_post))), max(abs(ks7_rA(ks7_post)))];   % ROW RV2.3: res_AU_KB is the stock identity's residual; ROW M2(a) (R418, register §1.-1146): + res_AU_KB_AG
    ks7_oka = all(ks7_a([1 2 4]) < 1e-9) && ks7_a(3) < 1e-6;
    frep('       (a) after the last benchmark %s..%s (%d q): max|res_AU_KB_NM| %.2e  max|res_AU_KH| %.2e  max|res_AU_KB| (RV2.3 identity, wall 1e-6) %.2e  max|res_AU_KB_AG| %.2e (walls 1e-9 / 1e-6) : %s\n', ...
         char(ks7_q(min(ks7_ix(ks7_post)))), char(ks7_q(max(ks7_ix(ks7_post)))), nnz(ks7_post), ks7_a, string(ks7_oka));
    % (b) a pure depreciation wedge inside every June year
    ks7_sp = zeros(1, 4); ks7_ny = 0;
    for ks7_j = 2:numel(ks7_bi)
        if ks7_bi(ks7_j) - ks7_bi(ks7_j-1) ~= 4, continue; end
        ks7_s = ks7_fin & ks7_ix >= ks7_bi(ks7_j-1) + 1 & ks7_ix <= ks7_bi(ks7_j);
        if nnz(ks7_s) < 2, continue; end
        ks7_lg = ks7_ix(ks7_s) - 1;
        ks7_wN = ks7_rN(ks7_s) ./ ks7_KN(ks7_lg); ks7_wH = ks7_rH(ks7_s) ./ ks7_KH(ks7_lg); ks7_wM = ks7_rB(ks7_s) ./ ks7_KB(ks7_lg);   % ROW RV2.3: the identity residual per KB(-1) -- ~0, so its spread is ~0
        ks7_wA = ks7_rA(ks7_s) ./ ks7_KA(ks7_lg);   % ROW M2(a) (R418, register §1.-1146)
        ks7_sp = max(ks7_sp, [max(ks7_wN) - min(ks7_wN), max(ks7_wH) - min(ks7_wH), max(ks7_wM) - min(ks7_wM), max(ks7_wA) - min(ks7_wA)]); ks7_ny = ks7_ny + 1;
    end
    assert(ks7_ny >= 20, 'pilot_gate WALL 7 (SP.KS): only %d June years inside the residual window', ks7_ny);
    ks7_okb = all(ks7_sp < 1e-9);
    frep('       (b) pure depreciation wedge inside %d June years: max within-year spread of res/K(-1): KB_NM %.2e  KH %.2e  res_AU_KB per KB(-1) (RV2.3 identity) %.2e  KB_AG %.2e (wall 1e-9) : %s\n', ks7_ny, ks7_sp, string(ks7_okb));
    ok7 = ks7_okc && ks7_oka && ks7_okb;
end
% NEGATIVE CONTROL: what the same residual would be if the depreciation rate were
% wrong by 1e-4/q. It is arithmetic on the inverted series rather than a re-solve, and
% it demonstrates the wall's sensitivity rather than merely asserting it.
kb_lag = dbase.AU_KB(firstinv+1:lastobs).data;
ctrl7  = 1e-4*max(abs(kb_lag));
if ks7_on, frep('WALL 7 (SP.KS, restated) the capital laws hold as a depreciation wedge on the ABS stocks (legs a, b, c) : %s\n', string(ok7));
else,      frep('WALL 7 all capital identities invert to machine zero : %s\n', string(ok7)); end
frep('WALL 7 NEGATIVE CONTROL — a depreciation rate wrong by 1e-4/q would put %.3e in\n', ctrl7);
frep('       this residual, %.0e times the wall, so the wall can visibly fail : %s\n', ...
     ctrl7/1e-9, string(ctrl7 > 1e-9));
if ~ok7 || ~(ctrl7 > 1e-9), allpass = false; end

% --- WALL 8: THE PRODUCTION FUNCTION HOLDS END TO END THROUGH THE SIMULATION. Not on
% the database — that would only re-test build_dbase.m against itself — but on the
% SIMULATED paths of WALL 1, so it tests the compiled equation, the cherrypicked
% parameters and the solver together. This is the tot_parking T6 pattern (a homogeneity
% identity tested through the simulation) applied to the CES.
sg = pval('au_ces_sigma'); al = pval('au_ces_alpha'); gl = pval('au_ces_gamma_l');
xi8   = (sg - 1)/sg;
k8    = sim.AU_K(start_date:end_date).data;
els8  = sim.AU_ELS_L(start_date:end_date).data;   % SIMULATED, not the database:
% AU_ELS_L became endogenous at §1.-76 (it carries the live NAIRU margin), so reading it
% off the database would have quietly turned this into a data-vs-data check.
ys8   = sim.AU_YSTAR_L(start_date:end_date).data;
ces   = @(a) gl + els8 + (1/xi8)*log(a*exp(xi8*(log(k8) - els8)) + (1 - a));
w8    = max(abs(ces(al) - ys8));
ok8   = w8 < 1e-10;
frep('\nWALL 8 CES production function, END TO END THROUGH THE SIMULATION:\n');
frep('       simulated AU_YSTAR_L vs the CES recomputed from the simulated AU_K and the\n');
frep('       exogenous AU_ELS_L at sigma = %.4f, alpha = %.2f (both cherrypicked):\n', sg, al);
frep('       max|diff| = %.3e (wall 1e-10) : %s\n', w8, string(ok8));
c8 = max(abs(ces(al + 0.01) - ys8));
frep('WALL 8 NEGATIVE CONTROL — the same comparison with the capital share perturbed by\n');
frep('       0.01 gives %.3e, which MUST exceed the wall : %s\n', c8, string(c8 > 1e-10));
if ~ok8 || ~(c8 > 1e-10), allpass = false; end
frep('       STATED LIMIT: this tests that the model computes the CES it declares. It\n');
frep('       does NOT test that the CES is the right production function — sigma and\n');
frep('       alpha are IMPOSED from the compiled ll model and are not identified here.\n');

% --- WALL 9: the output gap is mean-zero and driftless WITHOUT having been re-centred.
% §1.-75's construction added mean(log Y - ystar) explicitly, which made any such check
% a tautology. The structural gap's scale constant is pinned by the wp1044 normalisation
% at a base period chosen as the quarter closest to potential, so the mean and the drift
% are OUTCOMES and this wall can fail. It matters because every EC term that loads the
% gap inherits a constant from a non-zero mean.
yg   = dbase.AU_Y_GAP(firstinv:lastobs).data;
yg   = yg(isfinite(yg));
ng   = numel(yg);
pfit = polyfit((1:ng)', yg, 1);
mg   = mean(yg); dg = pfit(1)*ng;
ok9  = abs(mg) < 5e-3 && abs(dg) < 2e-2;
frep('\nWALL 9 output-gap centring and drift (NOT re-centred by construction):\n');
frep('       mean(AU_Y_GAP) = %+.6f (wall |.| < 5e-3 = 0.5pp)\n', mg);
frep('       drift over the sample = %+.6f (wall |.| < 2e-2 = 2pp), OLS slope %+.3e/q\n', dg, pfit(1));
frep('WALL 9 the structural gap is centred and driftless on its own : %s\n', string(ok9));
yg_c = yg + 0.02 + 0.03*((1:ng)'/ng);
pf_c = polyfit((1:ng)', yg_c, 1);
c9   = ~(abs(mean(yg_c)) < 5e-3 && abs(pf_c(1)*ng) < 2e-2);
frep('WALL 9 NEGATIVE CONTROL — the same test on the gap plus a 2pp level shift and a\n');
frep('       3pp sample drift comes out FALSE : %s\n', string(c9));
if ~ok9 || ~c9, allpass = false; end

% --- WALL 10: THE IMPORT-CONTENT-WEIGHTED DEMAND INDEX IS THE SAME OBJECT ON BOTH
% SIDES (register §1.-78). AU_IAD_L is built twice from the same ported I-O
% primitives: once in data/build_dbase.m (via ../iad_weights.m) to make the series the
% target is estimated on, and once in blocks/imports.mod as a compiled identity so it
% can be endogenous in the joint model. Both copies are needed and neither can be
% eliminated; this wall is what makes the duplication safe rather than a staleness
% hazard of exactly the kind this repo's dominant failure mode is made of.
%
% The test is the WALL 2 pattern: invert res_AU_IAD_L on history and require machine
% zero. It can only be zero if every one of the six weights agrees between the two
% copies, because the demand components in the identity are the same series the bridge
% used. The index is a LOG level of order 11.5, so double precision floors the
% achievable residual at ~1e-15 and the wall sits at 1e-12.
frep('\nWALL 10 the weighted demand index agrees between the bridge and the compiled\n');
frep('        model (register §1.-78; the guard on a DELIBERATE duplication):\n');
r10 = residuals.res_AU_IAD_L.data; r10 = r10(isfinite(r10));
m10 = max(abs(r10));
ok10 = m10 < 1e-12;
frep('        max|res_AU_IAD_L| = %.3e (wall 1e-12 on a log level ~11.5) : %s\n', m10, string(ok10));
% ⭐ ROW MI6 (2026-09-22, register 1.-522): THE ENERGY COUNTERPART OF THE INDEX IS THE SAME DUPLICATION AND GETS THE SAME WALL. AU_IAD_E_L is now an
% EQUATION in imports.mod (it was a varexo held at launch) and its series is still built in data/build_dbase.m from the same iad_weights() call,
% so the two copies can drift exactly as AU_IAD_L's can. A new duplication that is not walled is the staleness hazard this wall exists to prevent.
r10e = residuals.res_AU_IAD_E_L.data; r10e = r10e(isfinite(r10e));
m10e = max(abs(r10e));
ok10e = m10e < 1e-12;
frep('        max|res_AU_IAD_E_L| = %.3e (the ENERGY set, same wall) : %s\n', m10e, string(ok10e));
if ~ok10e, allpass = false; end
% NEGATIVE CONTROL: what the same residual would read if ONE weight were wrong by
% 1e-6 — arithmetic on the inverted series rather than a re-solve, so it demonstrates
% the wall's sensitivity in the report rather than merely asserting it. The government
% leg is used because it is the one the §1.-78 re-specification moves furthest from
% its expenditure share, so a slip there is the most likely real failure.
ctrl10 = 1e-6*max(abs(log(dbase.AU_G(firstinv:lastobs).data)));
frep('WALL 10 NEGATIVE CONTROL — one weight wrong by 1e-6 would put %.3e in this\n', ctrl10);
frep('        residual, %.0e times the wall, so the wall can visibly fail : %s\n', ...
     ctrl10/1e-12, string(ctrl10 > 1e-12));
if ~ok10 || ~(ctrl10 > 1e-12), allpass = false; end
% What this wall does NOT establish, stated: it checks that the two copies agree, not
% that either reproduces production's construction. That is CHECK A in
% blocks/imports.m, which compares the reconstruction against the compiled ll model's
% own w_iad_ne_* in auspac/ported/model_object.json and asserts at 1e-14.
frep('        STATED LIMIT: this proves the two copies AGREE, not that either is\n');
frep('        production''s construction. That is CHECK A in blocks/imports.m, which\n');
frep('        reconciles the reconstruction against the compiled ll model''s own\n');
frep('        w_iad_ne_* at 1e-14 and would fail on a wrong mu_iad_* or w_*.\n');

% --- WALL 11: THE NOMINAL ANCHOR AGREES BETWEEN THE BRIDGE AND THE COMPILED MODEL
% (register §1.-79). Same class as WALL 10 and for the same reason: AU_PIBAR and
% AU_PI_GAP are each built twice — once in data/build_dbase.m to make the series the
% Taylor rule is estimated on, once in blocks/policy.mod as compiled equations so they
% can be endogenous in the joint model. The bridge reads production's five anchor
% constants out of auspac/ported/model_object.json; the .mod carries its own copies. If
% those ever diverge, or if the bridge's recursion and the compiled law stop being the
% same recursion, these residuals stop inverting to zero.
%
% ⚠ THIS IS THE GUARD THAT WOULD HAVE CAUGHT THE §1.-79 DEFECT ITSELF. AU_I_GAP was
% the wrong object for four sessions because nothing compared AUSPAC's rate state
% against production's definition of it. A residual that must invert to machine zero
% is a comparison that cannot be forgotten.
frep('\nWALL 11 the nominal anchor agrees between the bridge and the compiled model\n');
frep('        (register §1.-79; the WALL 10 pattern applied to AU_PIBAR / AU_PI_GAP):\n');
ok11 = true;
for v = {'res_AU_PIBAR', 'res_AU_PI_GAP'}
    if ~ismember(v{1}, residuals.name)
        frep('        %-16s ABSENT from the inverted residuals — the policy block did not\n', v{1});
        frep('                         cherrypick its anchor equations\n');
        ok11 = false; continue
    end
    r11 = residuals.(v{1}).data; r11 = r11(isfinite(r11));
    m11 = max(abs(r11));
    frep('        max|%-14s| = %.3e (wall 1e-12 on %%/q objects ~0.6) : %s\n', ...
         v{1}, m11, string(m11 < 1e-12));
    if ~(m11 < 1e-12), ok11 = false; end
end
% NEGATIVE CONTROL: what the same residual would read if lambda_pibar were wrong by
% 1e-6. Arithmetic on the inverted series, not a re-solve, so the wall's sensitivity
% is demonstrated in the report rather than asserted.
ctrl11 = 1e-6*max(abs(dbase.AU_PIBAR(firstinv:lastobs).data));
frep('WALL 11 both anchor identities invert to machine zero : %s\n', string(ok11));
frep('WALL 11 NEGATIVE CONTROL — lambda_pibar wrong by 1e-6 would put %.3e in this\n', ctrl11);
frep('        residual, %.0e times the wall, so the wall can visibly fail : %s\n', ...
     ctrl11/1e-12, string(ctrl11 > 1e-12));
if ~ok11 || ~(ctrl11 > 1e-12), allpass = false; end

% --- WALL 12: THE DWELLINGS-PER-CAPITA SCARCITY GAP AGREES BETWEEN THE BRIDGE AND THE
% COMPILED MODEL (register §1.-96; the WALL 10/11 pattern, third instance). AU_HD_GAP is
% built twice by construction — once in data/build_dbase.m so the block can estimate the
% perceived AR and the inversion has something to match, once in blocks/supply.mod as the
% REALIZED law that makes it endogenous — and the two must be the same object.
%
% ⚠ WHAT THIS WALL IS ACTUALLY PROTECTING, stated so it is not mistaken for a formality.
% The gap accumulates dlog(POP/K_dw) at a PORTED persistence, and it is the only state in
% AUSPAC whose law reads a CAPITAL STOCK the model itself builds. Three ways it could
% silently stop being production's object: the bridge and the .mod drifting on rho_hd
% (the §1.-79 class); a unit slip, since AU_POP_L is a log LEVEL in millions and AU_KH a
% $bn LEVEL — their DIFFERENCE is unit-free but only if both are logs, and one raw level
% here would read as an enormous drift rather than as an error; and the burn-in, since
% the bridge seeds the recursion at zero and the .mod inherits whatever history hands it.
% A residual that must invert to machine zero catches all three at once.
frep('\nWALL 12 the dwellings-per-capita scarcity gap agrees between the bridge and the\n');
frep('        compiled model (register §1.-96; the WALL 10/11 pattern):\n');
ok12 = true;
if ~ismember('res_AU_HD_GAP', residuals.name)
    frep('        res_AU_HD_GAP ABSENT from the inverted residuals — the supply block did\n');
    frep('                      not cherrypick the scarcity law\n');
    ok12 = false;
else
    r12 = residuals.res_AU_HD_GAP.data; r12 = r12(isfinite(r12));
    m12 = max(abs(r12));
    sc12 = max(abs(dbase.AU_HD_GAP(firstinv:lastobs).data));
    frep('        max|res_AU_HD_GAP| = %.3e (wall 1e-12; the gap''s own scale is %.4e, so\n', m12, sc12);
    frep('        this is %.1e relative — a FRACTION-class object, no /100 anywhere) : %s\n', ...
         m12/max(sc12,eps), string(m12 < 1e-12));
    if ~(m12 < 1e-12), ok12 = false; end
end
% NEGATIVE CONTROL, same construction as WALL 11's: what a rho_hd wrong by 1e-6 would
% put in this residual. Arithmetic on the inverted series, never a re-solve.
ctrl12 = 1e-6*max(abs(dbase.AU_HD_GAP(firstinv:lastobs).data));
frep('WALL 12 the scarcity identity inverts to machine zero : %s\n', string(ok12));
frep('WALL 12 NEGATIVE CONTROL — au_rho_hd wrong by 1e-6 would put %.3e in this\n', ctrl12);
frep('        residual, %.0e times the wall, so the wall can visibly fail : %s\n', ...
     ctrl12/1e-12, string(ctrl12 > 1e-12));
if ~ok12 || ~(ctrl12 > 1e-12), allpass = false; end


% --- WALL 13, ROW IG0 (register 1.-529): THE IDENTITIES BLOCK'S GENERATED PARAMETERS ARE THE BRIDGE'S. build_sector_layer.m writes
% simulation/identities/parameter-values.inc from tls_weights() on every pilot; this wall reads the COMPILED joint model and asserts the
% seven au_tlsp_* equal a fresh tls_weights() call, so a stale generated file (or a hand edit of it) cannot reach a battery.
% ⚠ The printed csv carries 6 decimals, so equality is to %.16g of the SAME parsed number, not to the Table 4/5 arithmetic.
frep('\nWALL 13 the identities block''s au_tlsp_* are the bridge''s tlsp_* rows (ROW IG0):\n');
tw13 = tls_weights(); f13 = {'cnr','crent','ibx','ih','gc','gi','x','inv'}; ok13 = true;
for k13 = 1:numel(f13)
    pn = ['au_tlsp_' f13{k13}]; i13 = find(strcmp(M_.param_names, pn), 1);
    if isempty(i13), frep('        %-12s ABSENT from the compiled model\n', pn); ok13 = false; continue, end
    d13 = abs(M_.params(i13) - tw13.(f13{k13}));
    frep('        %-12s compiled %.10f  bridge %.10f  |diff| %.1e\n', pn, M_.params(i13), tw13.(f13{k13}), d13);
    if ~(d13 < 1e-12), ok13 = false; end
end
frep('WALL 13 the eight purchasers''-price tax contents reached the compiled model unchanged : %s\n', string(ok13));
if ~ok13, allpass = false; end


frep('\n');
if allpass
    frep('PILOT GATE: ALL PASS\n');
else
    frep('PILOT GATE: FAIL\n');
end
fclose(fid);
fprintf('pilot_gate: report written to %s\n', report);
type(report);
