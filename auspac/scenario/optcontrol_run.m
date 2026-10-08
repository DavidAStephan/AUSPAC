function ok = optcontrol_run(specfile)
% optcontrol_run -- OPTIMAL-CONTROL policy paths on the dd-form model, in all three regimes (register §1.-712, 2026-09-30). The port of
% the frozen reference's archive/forecast/forecast_optcontrol.m (its loss, its constraints, its QP, its mandate panel and its audit) onto
% the model of record. Run through the scenario tool's shell, which applies the same C-STAMP:
%
%   zsh auspac/scenario/run_scenario.sh auspac/scenario/specs/PHASE_OC_EXAMPLE_R0.json
%
% THE PROBLEM. Choose deviations e_1..e_Hc (%/q) of the policy rate from its estimated rule (added to res_AU_I_GAP and, under beliefs
% 'partnered', to its belief partner res_bs_i_gap: the scenario tool's leg convention, condition_legs.m) to minimise
%     L = sum_{t=1..Hl} beta^(t-1) [ w_pi*pigap_t^2 + w_y*act_t^2 + w_di*dcash_t^2 + w_i*igap_t^2 ]      (annualised pp)
%   pigap = 4*(100*dlog AU_PQ - au_pi_ss - AU_PITAR_DEV)   headline CPI inflation against the official target
%   act   = AU_U_GAP (pp) | 100*AU_Y_GAP (pp)              the spec's `activity`
%   dcash = 4*(AU_I_AU_t - AU_I_AU_{t-1})                  the cash-rate change (the first quarter against the launch quarter)
%   igap  = 4*AU_I_GAP                                     the cash rate against its neutral level
% subject to an optional ELB (4*AU_I_AU >= elb over the first `window` quarters) and an optional unemployment floor
% (AU_U >= level over quarters start..start+window-1), solved jointly as one QP. After Hc the estimated rule runs again.
%
% THE METHOD. The old tool linearised the ll model at its steady state. The dd model is nonlinear in levels and solved by simulation,
% so the port is IMPULSE-BASED around the actual baseline (the method the old tool's header cites, FEDS 2021-042): the response of every
% loss variable to a +100 bp (0.25 %/q) policy deviation at each control quarter is measured with the regime's own simulator, one
% column per quarter; the QP is solved on those multipliers; the FULL NONLINEAR model is re-run at the optimum, and the gap between the
% nonlinear path and the linear prediction is fed back as an offset until the plan stops moving (a fixed point: the plan is optimal for
% the multipliers and the path it produces is the nonlinear model's own). The loss the report quotes is the nonlinear path's.
%   R0      simul_backward_model on auspac_baseline(Hl): the forecast of record. The plan is a sequence of policy SURPRISES; private agents
%           learn of it only as it happens (the belief VAR's partner sees each surprise).
%   MCE/HY  perfect-foresight solves on the class table's baselines (fwd_setup.m, shared with scenario_run_fwd.m): the whole plan is
%           ANNOUNCED AT LAUNCH AND FULLY CREDIBLE, i.e. optimal policy UNDER COMMITMENT. Under R9-P (register §1.-314) a forward
%           regime publishes DEVIATIONS ONLY, so its own no-shock level is never used: the loss is taken on the R0 forecast of record
%           PLUS the regime's policy deviations (the FRB/US practice of add-factoring the forward model onto the staff forecast, to
%           first order). Only deviations are written to disk; the loss arguments are printed in the report, labelled.
%
% THE SPEC (JSON; every field required, none defaulted silently -- C-SPEC):
%   name, tool 'optcontrol', regime 'R0'|'MCE'|'HY', H (quarters reported), Hc (control quarters), Hl (loss quarters), beta,
%   activity 'u_gap'|'y_gap', weights {w_pi, w_y, w_di, w_i}, elb {level_ann (null = off), window}, u_floor {level (null = off),
%   start, window}, res_carry, trend, beliefs 'partnered'|'naive', sensitivity (true = the mandate panel), scenario ([] = the forecast
%   of record; else legs in scenario_run.m's format -- not on res_AU_I_GAP/res_bs_i_gap, the control, nor AU_PITAR_DEV, the loss's anchor).
%
% A SCENARIO (register §1.-713) is imposed UNDER THE RULE by the scenario tool's own loop for the regime (condition_path.m in R0,
% condition_path_fwd.m forward: announced at launch), and the residual and driver paths it finds are then HELD while the policy
% deviates: the scenario enters as shocks, so a conditioned endogenous variable may respond to policy (the report prints how far).
% The rule path then includes the scenario, and the report adds section (0), the scenario against the forecast of record.
%   Forward regimes: res_carry 'rebase', trend true, Hl <= 160 (the class table's baseline and inner window).
%
% WALLS (the report's first line reads WALLS PASS only if all hold):
%   BASE      the regime's simulator reproduces its own rule path with e = 0 (with the scenario, the loop's conditioned path; R0 exactly,
%             forward to 1e-8)
%   SCN       every scenario leg hits under the rule and only its residuals moved (the loop's own S2/S3)
%   MANDATES  every mandate-panel row reaches its own fixed point, feasible on the nonlinear path, its QP audited (§1.-713)
%   RELRES    every forward solve inside the 1e-10 correctness wall
%   FIXPOINT  the nonlinear feedback converged: plan change < 1e-7 %/q and prediction error < 1e-6 pp
%   FEASIBLE  the ELB and the u-floor hold on the NONLINEAR path at the optimum (to 1e-6)
%   QP        the constrained optimum agrees between quadprog and the ported active-set solver (1e-6), or the unconstrained
%             optimum satisfies its first-order condition
%   GAIN      the nonlinear loss at the optimum is no higher than at the rule (e = 0) when the rule is feasible, else no higher than at
%             the min-norm feasible plan (the old tool's audit fix: an infeasible rule is not a valid comparator)
%   FINITE    every number finite
%   C-EQ (R0) the first multiplier column equals the scenario tool's conditioned one-quarter +100 bp AU_I_GAP path (condition_path.m)
%   (C-EQ and C-CT are measured on the FORECAST, without the scenario: one extra run when a scenario is present)
%   C-CT      the first column's GDP peak equals the published class table's eps_i gdp_pct cell for the regime (5e-5): the tie between
%             the multipliers and the model's published IRFs
here = fileparts(mfilename('fullpath')); root = fileparts(here); repo = fileparts(root);
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare')); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model')); addpath(here);
S = jsondecode(fileread(specfile));
forb_ = {'au_taylor_rho','au_taylor_pi_r','au_taylor_u_r','au_omega_pibar','au_lambda_pibar','rstar','r_star','params','set','switches'};   % ROW DB3.5
bad_ = forb_(isfield(S, forb_)); assert(isempty(bad_), '%s C-RULE: REFUSED -- a spec may not change the policy rule, the inflation anchor or add an r* path (field(s): %s); what the rule is and cannot do is DISCLOSURES line 33 (register §1.-743)', 'optcontrol_run', strjoin(bad_, ','));
req = {'name','tool','regime','H','Hc','Hl','beta','activity','weights','elb','u_floor','res_carry','trend','beliefs','sensitivity','scenario'};
miss = req(~isfield(S, req)); assert(isempty(miss), 'optcontrol_run C-SPEC: spec %s lacks %s', specfile, strjoin(miss, ', '));
assert(strcmp(S.tool, 'optcontrol'), 'optcontrol_run C-SPEC: tool must be ''optcontrol''');
assert(any(strcmp(S.regime, {'R0','MCE','HY'})) && any(strcmp(S.activity, {'u_gap','y_gap'})) && ...
       any(strcmp(S.beliefs, {'partnered','naive'})) && any(strcmp(S.res_carry, {'rebase','hosts','none'})), ...
       'optcontrol_run C-SPEC: an enumerated field has an unknown value');
wreq = {'w_pi','w_y','w_di','w_i'}; assert(all(isfield(S.weights, wreq)), 'optcontrol_run C-SPEC: weights needs w_pi, w_y, w_di, w_i');
wt = S.weights; assert(all(cellfun(@(f) wt.(f) >= 0, wreq)) && wt.w_pi + wt.w_y > 0, 'optcontrol_run C-SPEC: weights must be >= 0');
assert(all(isfield(S.elb, {'level_ann','window'})) && all(isfield(S.u_floor, {'level','start','window'})), ...
       'optcontrol_run C-SPEC: elb needs level_ann, window; u_floor needs level, start, window');
Hc = S.Hc; Hl = S.Hl; H = S.H; fwd = ~strcmp(S.regime, 'R0');
assert(Hc >= 1 && Hc <= Hl && H <= Hl, 'optcontrol_run C-SPEC: need 1 <= Hc <= Hl and H <= Hl');
if fwd
    assert(Hl <= 160, 'optcontrol_run C-SPEC: a forward regime reads at most 160 quarters (Hl = %d)', Hl);
    assert(strcmp(S.res_carry, 'rebase') && logical(S.trend), ['optcontrol_run C-SPEC: the forward regimes run on the class table''s ' ...
           'baseline (res_carry ''rebase'', trend true)']);
end
elb = S.elb.level_ann; if isempty(elb), elb = -Inf; end
ufl = S.u_floor.level; if isempty(ufl), ufl = -Inf; end
odir = fullfile(here, 'out', S.name); if ~isfolder(odir), mkdir(odir); end
for f = {'baseline.csv', 'optimal.csv', 'forecast.csv', 'deviations.csv'}, if isfile(fullfile(odir, f{1})), delete(fullfile(odir, f{1})); end, end
delta = 0.25;                                          % the impulse: +100 bp annualised, the class table's eps_i arm

% ---- the scenario (C-SPEC): [] = the forecast of record; otherwise legs in the scenario tool's format (scenario_run.m's header)
SL = parse_legs(S.scenario); hasS = ~isempty(SL);
assert(~any(ismember({SL.instr}, {'res_AU_I_GAP', 'res_bs_i_gap'})), ['optcontrol_run C-SPEC: a scenario leg may not use the ' ...
       'policy instrument or its belief partner -- they are the control']);
xv = unique({SL(~strcmp({SL.var}, {SL.instr})).var});  % endogenous conditioned variables: reported at the optimum (they may move)

% ---- the R0 baseline: the forecast of record. In the forward regimes it supplies the LEVELS the loss is taken on (R9-P).
global M_ options_ oo_ %#ok<GVMIS,NUSED>
cd(fullfile(root, 'model')); setenv('AUSPAC_RES_CARRY', '');
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[init, innov0, exon, last, desc] = auspac_baseline(Hl, struct('res_carry', S.res_carry, 'trend', logical(S.trend)));
s0 = auspac_simul_bw(init, Hl, innov0); rs = (last+1):(last+Hl);
pis = M_.params(strcmp(M_.param_names, 'au_pi_ss'));
getR = @(s) @(v) s.(v)(last:(last+Hl)).data;          % launch quarter, then Hl projected quarters
Zfc = zvars(getR(s0), pis, S.activity, xv);            % the forecast of record, no scenario
cleg = struct('var', 'AU_I_GAP', 'instr', 'res_AU_I_GAP', 'mode', 'delta', 'path', zeros(Hc, 1), 'window', [1 Hc]);
e1q = [delta; zeros(Hc-1, 1)]; sinfo = []; relres = 0;
% THE SCENARIO IS IMPOSED UNDER THE RULE by the scenario tool's own loop for the regime; the residual and driver paths it finds are then
% HELD while the policy deviates, so a conditioned endogenous variable is free to respond to policy (a shock, not a path).
if ~fwd
    G = condition_legs(cleg, S.beliefs, exon); cols = [G.jl, G.jp];
    Xs = innov0.data; Zsc = Zfc;
    if hasS
        [s1, Xs, sinfo] = condition_path(init, Hl, innov0, exon, last, s0, SL, struct('beliefs', S.beliefs));
        Zsc = zvars(getR(s1), pis, S.activity, xv);
    end
    simE = @(X, e) auspac_simul_bw(init, Hl, dseries(addc(X, cols, e), last+1, exon));
    zE = @(e) r0_eval(@(ee) simE(Xs, ee), getR, e, pis, S.activity, xv);
    armE = @() r0_eval(@(ee) simE(innov0.data, ee), getR, e1q, pis, S.activity, xv);
    Zr = zE(zeros(Hc, 1)); base_err = maxdiff(Zr, Zsc);
    fwdmod = ''; bdesc = desc; solver = 'simul_backward_model (R0)';
else
    [F, lastF, bdesc, fwdmod] = fwd_setup(S.regime, 200);
    assert(lastF == last, 'optcontrol_run: the forward baseline launches at %s, the R0 forecast at %s', char(strings(lastF)), char(strings(last)));
    G = condition_legs(cleg, S.beliefs, F.xnames); cols = [G.jl, G.jp];
    ix = containers.Map(F.enames, num2cell(1:numel(F.enames)));
    getF = @(oo) @(v) fget(oo, F, ix, v, Hl);          % an exogenous name (AU_PITAR_DEV) is read from the plan-free path F.a.Xall
    ZF0 = zvars(getF(F.oo0), pis, S.activity, xv);
    Fs = F; Zsc = Zfc;
    if hasS
        [oo1, a1, sinfo] = condition_path_fwd(F, SL, struct('beliefs', S.beliefs)); Fs.a = a1;
        relres = max(relres, sinfo.worst_relres);
        Zsc = compose(Zfc, zvars(getF(oo1), pis, S.activity, xv), ZF0);
    end
    zE = @(e) fwd_eval(Fs, cols, e, Zfc, ZF0, getF, pis, S.activity, xv);
    armE = @() fwd_eval(F, cols, e1q, Zfc, ZF0, getF, pis, S.activity, xv);
    [Zr, rb] = zE(zeros(Hc, 1)); base_err = maxdiff(Zr, Zsc); relres = max(relres, rb);
    solver = sprintf('perfect foresight (%s, %s)', S.regime, fwdmod);
end
scn_ok = ~hasS || (all([sinfo.leg.S2]) && sinfo.leg(1).S3);

% ---- the multipliers: one column per control quarter, measured by the regime's own simulator around the rule path (with the scenario)
fn = fieldnames(Zr); fn = fn(~strcmp(fn, 'cash0'));
for k = 1:numel(fn), A.(fn{k}) = zeros(Hl, Hc); end
tic;
for h = 1:Hc
    e = zeros(Hc, 1); e(h) = delta; [Zh, rr] = zE(e); relres = max(relres, rr);
    for k = 1:numel(fn), A.(fn{k})(:, h) = (Zh.(fn{k}) - Zr.(fn{k})) / delta; end
    if h == 1 && ~hasS, Zarm = Zh; end
end
tmult = toc;
A.di = [A.cash(1, :); diff(A.cash)];

% ---- C-EQ (R0) and C-CT, both on the FORECAST (no scenario): the +100 bp arm is the scenario tool's conditioned one-quarter path and
% its GDP peak is the class table's. With a scenario the arm is one extra run on the forecast; without, it is the first column.
if hasS, [Zarm, rr] = armE(); relres = max(relres, rr); end
ceq = NaN;
if ~fwd
    leg1 = struct('var', 'AU_I_GAP', 'instr', 'res_AU_I_GAP', 'mode', 'delta', 'path', delta, 'window', [1 1]);
    sc = condition_path(init, Hl, innov0, exon, last, s0, leg1, struct('beliefs', S.beliefs));
    ceq = maxdiff(zvars(getR(sc), pis, S.activity, xv), Zarm);
end
gpath = Zarm.gdp - Zfc.gdp; gW = gpath(1:min(Hl, 160)); [~, qg] = max(abs(gW)); gpk = gW(qg);
ct = fileread(fullfile(root, 'probes', 'class_table_report.txt'));
blk = regexp(ct, '-- eps_i \(100bp[^\n]*\n(.*?)\n-- eps_g', 'tokens', 'once');
row = regexp(blk{1}, '\n\s*gdp_pct\s+\S+\s+(\S+) @Q\d+\S*\s+\S+\s+(\S+) @Q\d+\s+\S+\s+(\S+) @Q\d+', 'tokens', 'once');
ctv = str2double(row{find(strcmp(S.regime, {'R0','MCE','HY'}))});
cct = abs(gpk - ctv) <= 5e-5 + 1e-12;

% ---- the rule path's loss arguments and the problem
wvec = S.beta .^ (0:Hl-1)';
g = gvec(Zr);
P = struct('A', A, 'wvec', wvec, 'Hc', Hc, 'elb', elb, 'elb_window', min(Hl, S.elb.window), ...
           'ufl', ufl, 'uf_rows', max(1, S.u_floor.start):min(Hl, S.u_floor.start + S.u_floor.window - 1));

% ---- the primary solve, with the nonlinear feedback to a fixed point
R = fixpoint(P, g, wt, S.activity, zE, Hc); relres = max(relres, R.relres);
Zopt = R.Z; zopt = R.z; eStar = R.e; feas = R.feas; qpx = R.qpx; status = R.status; ftrace = R.trace; de = R.de; pe = R.pe;
fix_ok = R.ok;
LD = lossparts(zopt, wvec, wt, S.activity); Lbase = lossparts(g, wvec, wt, S.activity);
% the feasible comparator, evaluated on the nonlinear model too
if feas.active && ~feas.base_feasible
    [Zc, rr] = zE(feas.ref_e); relres = max(relres, rr); Lref = lossparts(gvec(Zc), wvec, wt, S.activity); Lref = Lref.total; reflabel = feas.ref_label;
else
    Lref = Lbase.total; reflabel = 'the estimated rule (e = 0)';
end
gain_ok = LD.total <= Lref + 1e-8;
[fe_ok, fe_txt] = feasible_nl(zopt, P);

% ---- the mandate panel: every row re-simulated to its OWN fixed point (register §1.-713); `linerr` is how far the one-shot linear
% read on the primary plan's multipliers and offset (the panel's method until §1.-713) misses the row's nonlinear cash path
MAND = {'FRB/US equal weights', 1.0, 1.0, 1.0; 'Balanced approach (w_y = 3)', 1.0, 3.0, 1.0; ...
        'Inflation-focused (w_y = 0.3)', 1.0, 0.3, 1.0; 'Inertial (w_di = 3)', 1.0, 1.0, 3.0};
Sens = {};
if S.sensitivity
    for m = 1:size(MAND, 1)
        wm = struct('w_pi', MAND{m, 2}, 'w_y', MAND{m, 3}, 'w_di', MAND{m, 4}, 'w_i', wt.w_i);
        Rm = fixpoint(P, g, wm, S.activity, zE, Hc); relres = max(relres, Rm.relres);
        em = solve_oc(P, addg(g, R.r), wm, S.activity); clin = g.cash + R.r.cash + A.cash * em;
        cm = Rm.Z.cash; Lm = lossparts(Rm.z, wvec, wm, S.activity); fm_ok = feasible_nl(Rm.z, P);
        Sens{end+1} = struct('name', MAND{m, 1}, 'c1', cm(1), 'c4', cm(4), 'c8', cm(8), 'pk', max(cm(1:H)), 'tr', min(cm(1:H)), ...
                             'loss', Lm.total, 'linerr', max(abs(clin(1:H) - cm(1:H))), 'passes', size(Rm.trace, 1), ...
                             'ok', Rm.ok && fm_ok && Rm.qpx.ok); %#ok<AGROW>
    end
end
mand_ok = all(cellfun(@(q) q.ok, Sens));

% ---- walls
fin_ok = all(isfinite(eStar)) && all(structfun(@(x) all(isfinite(x(:))), Zopt)) && all(structfun(@(x) all(isfinite(x(:))), A));
base_ok = base_err <= ifelse_(fwd, 1e-8, 0);
rel_ok = relres < 1e-10;
ceq_ok = fwd || ceq < 1e-12;
ok = base_ok && rel_ok && scn_ok && fix_ok && fe_ok && qpx.ok && gain_ok && fin_ok && ceq_ok && cct && mand_ok;

% ---- outputs: deviations always (the optimal plan minus the rule path, both with the scenario); levels only in R0 (R9-P)
qlab = strings(rs); qlab = qlab(:);
dvn = {'rule_deviation_ann_pp','cash_rate_pp','cpi_inflation_ann_pp','unemployment_rate_pp','output_gap_pp','gdp_pct','gdp_growth_ann_pp', ...
       'wage_growth_ann_pp','real_exchange_rate_gap_pct'};
dv = @(n) Zopt.(n) - Zr.(n);
Dv = [4*[eStar; zeros(Hl-Hc, 1)], dv('cash'), dv('pi'), dv('ulev'), dv('ygap'), dv('gdp'), dv('gdpg'), dv('wg'), dv('s')];
writetable(array2table(Dv, 'VariableNames', dvn, 'RowNames', qlab), fullfile(odir, 'deviations.csv'), 'WriteRowNames', true);
if ~fwd
    lvn = {'cash_rate_ann','cpi_inflation_gap_ann_pp','unemployment_gap_pp','unemployment_rate','output_gap_pp','gdp_growth_ann', ...
           'wage_growth_ann','real_exchange_rate_gap_pct'};
    lv = @(Z) [Z.cash, Z.pi, Z.u, Z.ulev, Z.ygap, Z.gdpg, Z.wg, Z.s];
    writetable(array2table(lv(Zr), 'VariableNames', lvn, 'RowNames', qlab), fullfile(odir, 'baseline.csv'), 'WriteRowNames', true);
    writetable(array2table(lv(Zopt), 'VariableNames', lvn, 'RowNames', qlab), fullfile(odir, 'optimal.csv'), 'WriteRowNames', true);
    if hasS, writetable(array2table(lv(Zfc), 'VariableNames', lvn, 'RowNames', qlab), fullfile(odir, 'forecast.csv'), 'WriteRowNames', true); end
end

% ---- report
fid = fopen(fullfile(odir, 'report.txt'), 'w'); c1 = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, [varargin{1} '\n'], varargin{2:end});
[~, sha] = system('git hash-object consumption_joint.mod'); [~, md] = system('md5 -q consumption_joint.mod'); md = strtrim(md);
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt')); cm = regexp(cal, 'model_md5=(\w+)', 'tokens', 'once');
cts = regexp(ct, 'run stamp: ([^\n]+)', 'tokens', 'once');
dev = ~isempty(getenv('SCN_DEV')); verdict = ifelse_(ok, 'WALLS PASS', 'A WALL FAILED'); if dev, verdict = ['DEV RUN -- NOT A RECORD (walls ' verdict ')']; end
p('OPTIMAL CONTROL %s: %s', S.name, verdict);
fmd = ''; if fwd, [~, fmd] = system(['md5 -q ' fwdmod]); fmd = sprintf(' | %s md5 %s', fwdmod, strtrim(fmd)); end
p('run %s | model sha1 %s | consumption_joint.mod md5 %s%s | calibration md5 %s (%s) | class table %s', ...
  char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), strtrim(sha), md, fmd, cm{1}, ifelse_(strcmp(cm{1}, md), 'FRESH', 'STALE'), cts{1});
[~, sh] = system(sprintf('shasum -a 256 "%s" | cut -c1-64', fullfile(repo, specfile)));
[~, tsh] = system(sprintf('git hash-object "%s"', fullfile(here, 'optcontrol_run.m')));
p('spec %s sha256 %s | optcontrol_run.m blob %s', specfile, strtrim(sh), strtrim(tsh));
if fwd
    p(['REGIME %s -- DEVIATIONS ONLY (R9-P, register §1.-314): the plan is ANNOUNCED AT %s AND FULLY CREDIBLE (optimal policy under ' ...
       'COMMITMENT). Its effects are this regime''s solves minus its own no-shock solve; the loss is taken on the R0 forecast of record ' ...
       'plus those deviations, and only deviations are written to disk.'], S.regime, char(strings(last+1)));
else
    p(['REGIME R0 -- the plan is a sequence of policy SURPRISES on the forecast of record; private agents see each deviation only as ' ...
       'it happens (under beliefs ''%s'' the belief VAR''s partner receives it). Levels and deviations are published.'], S.beliefs);
end
p('baseline (auspac_baseline, resolved): res_carry %s | res_window %d | res_decay %g | trend %d | launch %s | Hl %d | beliefs %s%s', ...
  desc.res_carry, desc.res_window, desc.res_decay, desc.trend, char(strings(last)), Hl, S.beliefs, ...
  ifelse_(fwd, sprintf(' | forward baseline res_carry %s, res_window %d, calibration pair %s', bdesc.res_carry, bdesc.res_window, ...
  ifelse_(strcmp(S.regime, 'MCE'), 'ref (legs off)', 'default')), ''));
p(['loss = sum beta^(t-1) [ w_pi*pigap^2 + w_y*%s^2 + w_di*dcash^2 + w_i*igap^2 ] over %d quarters (annualised pp); w_pi %.2f  w_y %.2f  ' ...
   'w_di %.2f  w_i %.2f  beta %.3f; inflation target %.2f %% (4*au_pi_ss + AU_PITAR_DEV).'], ...
  S.activity, Hl, wt.w_pi, wt.w_y, wt.w_di, wt.w_i, S.beta, 4*pis);
p('control: deviations from the estimated rule in quarters 1-%d via %s (+%s), the rule runs again after Q%d; multipliers %d columns by %s in %.0f s.', ...
  Hc, 'res_AU_I_GAP', ifelse_(numel(cols) > 1, 'res_bs_i_gap', 'no belief partner'), Hc, Hc, solver, tmult);
p('constraints: ELB %s ; u-floor %s ; solve: %s.', ifelse_(isfinite(elb), sprintf('cash >= %.2f %% over Q1-Q%d', elb, P.elb_window), 'off'), ...
  ifelse_(isfinite(ufl), sprintf('u >= %.2f %% over Q%d-Q%d', ufl, P.uf_rows(1), P.uf_rows(end)), 'off'), status);
if ~hasS
    p('scenario: none -- the rule path is the forecast of record.');
else
    p(['scenario: imposed UNDER THE RULE by the scenario tool''s %s loop (beliefs %s); the residual and driver paths it found are HELD ' ...
       'while policy deviates, so a conditioned endogenous variable may move (section 0). The rule path below includes the scenario.'], ...
      ifelse_(fwd, 'forward (condition_path_fwd, announced at launch)', 'R0 (condition_path)'), S.beliefs);
    for k = 1:numel(SL)
        p('scenario leg %d: %s via %s (%s) window Q%d-Q%d path %s | hit under the rule %.2e | partner %s', k, SL(k).var, SL(k).instr, ...
          SL(k).mode, SL(k).window, mat2str(SL(k).path', 4), sinfo.leg(k).hit, ifelse_(isempty(sinfo.leg(k).partner), 'none', sinfo.leg(k).partner));
    end
end
p('WALLS: BASE %d (%.1e) | RELRES %d (max %.1e) | SCN %s | MANDATES %s | FIXPOINT %d (%d passes, plan change %.1e, prediction error %.1e) | FEASIBLE %d%s | QP %d (%s) | GAIN %d | FINITE %d | C-EQ %s | C-CT %d (GDP peak %+.4f @Q%d vs class table %+.4f)', ...
  base_ok, base_err, rel_ok, relres, ifelse_(hasS, sprintf('%d', scn_ok), 'n/a (no scenario)'), ...
  ifelse_(S.sensitivity, sprintf('%d (%d rows at their own fixed point)', mand_ok, numel(Sens)), 'n/a'), fix_ok, size(ftrace, 1), de, pe, fe_ok, fe_txt, qpx.ok, qpx.txt, gain_ok, fin_ok, ...
  ifelse_(fwd, 'n/a (forward)', sprintf('%d (%.1e)', ceq_ok, ceq)), cct, gpk, qg, ctv);

Q = [1 2 4 6 8 12 20]; Q = Q(Q <= H); hd = sprintf('%8s', strcat('Q', string(Q)));
row_ = @(lbl, x) p('  %-34s|%s', lbl, sprintf('%8.2f', x(Q)));
if hasS
    p(''); p('===== (0) THE SCENARIO against the forecast of record (%s) =====', ifelse_(fwd, ...
      'this regime''s deviations; the forecast is R0''s', 'R0'));
    p('  %-34s|%s', 'quarter', hd);
    row_('cash rate, rule - forecast', Zr.cash - Zfc.cash); row_('cash rate, optimal - forecast', Zopt.cash - Zfc.cash);
    row_('CPI infl. gap, rule - forecast', Zr.pi - Zfc.pi); row_('CPI infl. gap, optimal - forecast', Zopt.pi - Zfc.pi);
    row_(sprintf('%s, rule - forecast', S.activity), actv(Zr, S.activity) - actv(Zfc, S.activity));
    row_(sprintf('%s, optimal - forecast', S.activity), actv(Zopt, S.activity) - actv(Zfc, S.activity));
    row_('GDP %, rule - forecast', Zr.gdp - Zfc.gdp); row_('GDP %, optimal - forecast', Zopt.gdp - Zfc.gdp);
    for k = 1:numel(xv)
        w = [];
        for j = find(strcmp({SL.var}, xv{k})), w = [w, SL(j).window(1):SL(j).window(2)]; end %#ok<AGROW>
        d = Zopt.(['x_' xv{k}]) - Zr.(['x_' xv{k}]);
        p('  held shocks, free path: %s moved max |%.2e| inside its window under the optimal plan (%.2e outside to Q%d)', xv{k}, ...
          max(abs(d(w))), max([0; abs(d(setdiff(1:H, w)'))]), H);
    end
end
p(''); p('===== (1) OPTIMAL POLICY vs THE ESTIMATED RULE (annualised %%; pp) =====');
p('  %-34s|%s', 'quarter', hd);
if fwd
    p('  (loss arguments: R0 forecast of record + this regime''s policy deviations -- not a forward-regime level, R9-P)');
    row_('cash rate, optimal', Zopt.cash); row_('cash rate, rule', Zr.cash);
    row_('  -> policy gap (pp)', Zopt.cash - Zr.cash);
    row_('CPI inflation gap, optimal', Zopt.pi); row_('CPI inflation gap, rule', Zr.pi);
    row_(sprintf('%s, optimal', S.activity), actv(Zopt, S.activity)); row_(sprintf('%s, rule', S.activity), actv(Zr, S.activity));
    p('  %s', '---- deviations of the optimal plan from the rule, this regime''s own');
    row_('GDP (%)', Zopt.gdp - Zr.gdp); row_('GDP growth (pp)', Zopt.gdpg - Zr.gdpg); row_('unemployment rate (pp)', Zopt.ulev - Zr.ulev);
    row_('output gap (pp)', Zopt.ygap - Zr.ygap); row_('wage growth (pp)', Zopt.wg - Zr.wg); row_('RER gap (%)', Zopt.s - Zr.s);
else
    row_('cash rate, optimal', Zopt.cash); row_('cash rate, rule', Zr.cash); row_('  -> policy gap (pp)', Zopt.cash - Zr.cash);
    p('  %s', '----');
    row_('CPI inflation gap, optimal', Zopt.pi); row_('  -> vs rule (pp)', Zopt.pi - Zr.pi);
    row_('unemployment rate, optimal', Zopt.ulev); row_('  -> vs rule (pp)', Zopt.ulev - Zr.ulev);
    row_('output gap, optimal', Zopt.ygap); row_('  -> vs rule (pp)', Zopt.ygap - Zr.ygap);
    row_('GDP growth, optimal', Zopt.gdpg); row_('  -> vs rule (pp)', Zopt.gdpg - Zr.gdpg);
    row_('wage growth, optimal', Zopt.wg); row_('RER gap (%), optimal', Zopt.s);
end

p(''); p('===== (2) LOSS DECOMPOSITION (discounted, %d quarters; the NONLINEAR path at each plan) =====', Hl);
p('  %-34s| %10s %10s', 'component', 'rule', 'optimal');
p('  %-34s| %10.3f %10.3f', 'inflation gap   (w_pi term)', Lbase.pi, LD.pi);
p('  %-34s| %10.3f %10.3f', sprintf('%-15s (w_y term)', S.activity), Lbase.y, LD.y);
p('  %-34s| %10.3f %10.3f', 'rate change     (w_di term)', Lbase.di, LD.di);
if wt.w_i > 0, p('  %-34s| %10.3f %10.3f', 'rate level      (w_i term)', Lbase.i, LD.i); end
p('  %-34s| %10.3f %10.3f', 'TOTAL', Lbase.total, LD.total);
p('  loss reduction: %.1f %% (%.3f -> %.3f).', 100*(Lbase.total - LD.total)/max(Lbase.total, eps), Lbase.total, LD.total);

if S.sensitivity
    p(''); p('===== (3) MANDATE SENSITIVITY (cash rate, annualised %%; each row minimises its OWN loss) =====');
    p('  %-34s| %8s %8s %8s %8s %8s %10s %9s %7s', 'mandate', 'Q1', 'Q4', 'Q8', sprintf('max<=Q%d', H), sprintf('min<=Q%d', H), ...
      'own loss', 'lin err', 'passes');
    for m = 1:numel(Sens)
        q = Sens{m}; p('  %-34s| %8.2f %8.2f %8.2f %8.2f %8.2f %10.2f %9.4f %7d%s', q.name, q.c1, q.c4, q.c8, q.pk, q.tr, q.loss, q.linerr, ...
                       q.passes, ifelse_(q.ok, '', '  <- NOT CONVERGED / INFEASIBLE'));
    end
    p(['  Every row is re-simulated to its OWN fixed point (nonlinear path and loss). lin err = max |cash| gap (pp) over Q1-Q%d between ' ...
       'that path and the one-shot linear read on the primary plan''s multipliers and offset. The loss column is not comparable ' ...
       'across rows.'], H);
end

p(''); p('===== (4) AUDIT =====');
p('  nonlinearity: the first linear plan''s prediction missed the nonlinear path by %.2e pp (max over the loss arguments); the', R.lin1);
p('    feedback moved the plan by at most %.2e pp annualised and the nonlinear loss %.4f -> %.4f.', 4*max(abs(eStar - R.e1)), R.L1, LD.total);
p('  fixed point, pass by pass (plan change %%/q | prediction error pp | nonlinear loss):');
for k = 1:size(ftrace, 1), p('    pass %d: %.2e | %.2e | %.4f', ftrace(k, 1), ftrace(k, 2), ftrace(k, 3), ftrace(k, 4)); end
p('  truncation: a Q1 deviation''s effect at Q%d: |pigap| %.2e, |%s| %.2e per +1 %%/q (~0 => the loss horizon is long enough).', ...
  Hl, abs(A.pi(end, 1)), S.activity, abs(A.act(end, 1)));
p('  anticipation: max |effect before the deviation| = %.2e (%s).', max(max(abs(triu(A.act(1:Hc, :), 1)))), ...
  ifelse_(fwd, '> 0: a FUTURE announced deviation moves activity today', '0 in R0: causal'));
if feas.active && ~feas.base_feasible
    p('  the rule path (e = 0) VIOLATES the constraints (%d of %d enforced quarters, worst %.2f pp); GAIN is judged against %s (loss %.4f).', ...
      feas.nviol, feas.ntotal, feas.maxviol, reflabel, Lref);
else
    p('  GAIN: loss(optimal) %.4f <= loss(%s) %.4f.', LD.total, reflabel, Lref);
end
p(''); p('LIMITS: the plan is optimal for multipliers measured at the rule path; the nonlinear feedback makes the path exact, not the');
p('  multipliers. R0 has no expectations channel except the belief partner; MCE/HY solve under commitment with perfect credibility.');
p('  The standing model properties every scenario inherits are listed in auspac/scenario/DISCLOSURES.txt.');
p('  Calibrated-leg sensitivity (ROW DB2.7): auspac/probes/calibrated_leg_sensitivity_report.txt (DISCLOSURES line 32).');
p('DISCLOSURES (auspac/scenario/DISCLOSURES.txt; each line is removed only by the landing that closes it; printed in full since ROW DB6.7, Check SCN S8)');
dl_ = splitlines(string(fileread(fullfile(here, 'DISCLOSURES.txt')))); dl_ = dl_(~startsWith(dl_, '#') & strlength(strtrim(dl_)) > 0); for k_ = 1:numel(dl_), p('%s', dl_{k_}); end
fprintf('OPTIMAL CONTROL %s: %s -> %s\n', S.name, verdict, odir);
end

% =====================================================================================================================================
function Z = zvars(get, pis, activity, xv)
% the loss arguments and report objects, Hl x 1 each (quarter 1 = the first projected quarter); `get(v)` returns launch..launch+Hl
pq = get('AU_PQ'); ia = get('AU_I_AU'); td = get('AU_PITAR_DEV'); yer = get('AU_YER'); w = get('AU_W');
Z.pi = 4*(100*diff(log(pq)) - pis - td(2:end));
Z.u = get1(get, 'AU_U_GAP'); Z.ygap = 100*get1(get, 'AU_Y_GAP'); Z.ulev = get1(get, 'AU_U');
Z.act = actv(Z, activity);
Z.cash = 4*ia(2:end); Z.cash0 = 4*ia(1); Z.igap = 4*get1(get, 'AU_I_GAP');
Z.gdp = 100*log(yer(2:end)); Z.gdpg = 400*diff(log(yer)); Z.wg = 400*diff(log(w)); Z.s = get1(get, 'AU_S_GAP');
for k = 1:numel(xv), Z.(['x_' xv{k}]) = get1(get, xv{k}); end   % the scenario's conditioned endogenous variables
end
function x = get1(get, v), x = get(v); x = x(2:end); end
function a = actv(Z, activity), if strcmp(activity, 'u_gap'), a = Z.u; else, a = Z.ygap; end, end

function [Z, relres] = fwd_eval(F, cols, e, Zfc, ZF0, getF, pis, activity, xv)
% a forward solve with the plan announced at launch; returns the R0 forecast plus this regime's deviation from its own no-shock path
a = F.a; a.Xall(1:numel(e), cols) = a.Xall(1:numel(e), cols) + e(:);
[oo, d] = F.solve(a); relres = d.relres;
Z = compose(Zfc, zvars(getF(oo), pis, activity, xv), ZF0);
end
function Z = compose(Zfc, Zs, ZF0), Z = Zfc; for f = fieldnames(Zfc)', Z.(f{1}) = Zfc.(f{1}) + (Zs.(f{1}) - ZF0.(f{1})); end, end

function [Z, relres] = r0_eval(simE, getR, e, pis, activity, xv), Z = zvars(getR(simE(e)), pis, activity, xv); relres = 0; end

function L = parse_legs(sc)
% the spec's `scenario`: [] (none) or legs in scenario_run.m's format {var, instrument, mode, path, window}
L = struct('var', {}, 'instr', {}, 'mode', {}, 'path', {}, 'window', {});
if isempty(sc), return, end
if ~isstruct(sc), sc = [sc{:}]; end
for k = 1:numel(sc)
    assert(all(isfield(sc(k), {'var','instrument','mode','path','window'})), 'optcontrol_run C-SPEC: scenario leg %d lacks a field', k);
    assert(~strcmp(sc(k).instrument, 'AU_PITAR_DEV'), 'optcontrol_run C-SPEC: the inflation target is the loss''s anchor, not a scenario leg');
    L(k) = struct('var', sc(k).var, 'instr', sc(k).instrument, 'mode', sc(k).mode, 'path', sc(k).path(:), 'window', sc(k).window(:)');
end
end

function R = fixpoint(P, g, wt, act, zE, Hc)
% solve the QP on the multipliers, re-run the NONLINEAR model at the plan, feed the prediction error back as an offset; repeat until the
% plan stops moving. Returns the plan, its nonlinear path, the pass trace and the solver's audit (the old tool's solve_oc, per pass).
r = zoff(g); ep = zeros(Hc, 1); tr = zeros(0, 4); relres = 0;
for it = 1:8
    [e, ~, status, feas, qpx] = solve_oc(P, addg(g, r), wt, act);
    [Zk, rr] = zE(e); relres = max(relres, rr); zk = gvec(Zk);
    rnew = subg(zk, addg(g, linpred(P.A, e)));
    pe = maxg(subg(rnew, r)); de = max(abs(e - ep));
    tr(end+1, :) = [it, de, pe, lossof(zk, P.wvec, wt, act)]; %#ok<AGROW>
    if it == 1, e1 = e; L1 = tr(1, 4); lin1 = maxg(rnew); end
    r = rnew; ep = e;
    if it > 1 && de < 1e-7 && pe < 1e-6, break, end
end
R = struct('e', e, 'Z', Zk, 'z', zk, 'trace', tr, 'de', de, 'pe', pe, 'ok', de < 1e-7 && pe < 1e-6, 'e1', e1, 'L1', L1, ...
           'lin1', lin1, 'r', r, 'relres', relres, 'status', status, 'feas', feas, 'qpx', qpx);
end
function x = fget(oo, F, ix, v, Hl)
if isKey(ix, v), x = oo.endo_simul(ix(v), F.mlP + (0:Hl))'; return, end
j = find(strcmp(F.xnames, v)); assert(isscalar(j), 'optcontrol_run: %s is neither endogenous nor exogenous in the forward model', v);
x = [NaN; F.a.Xall(1:Hl, j)];                          % the launch value is never read (only diff/levels from quarter 1 on)
end
function X = addc(X, cols, e), X(1:numel(e), cols) = X(1:numel(e), cols) + e(:); end
function m = maxdiff(A, B), m = max(cellfun(@(f) max(abs(A.(f)(:) - B.(f)(:))), fieldnames(A))); end

function g = gvec(Z)
% the loss arguments of a path: pi, act, cash, di (change, the first against the launch quarter), igap, ulev
g = struct('pi', Z.pi, 'act', Z.act, 'cash', Z.cash, 'di', [Z.cash(1) - Z.cash0; diff(Z.cash)], 'igap', Z.igap, 'ulev', Z.ulev);
end
function r = zoff(g), r = structfun(@(x) zeros(size(x)), g, 'UniformOutput', false); end
function c = addg(a, b), c = a; for f = fieldnames(a)', c.(f{1}) = a.(f{1}) + b.(f{1}); end, end
function c = subg(a, b), c = a; for f = fieldnames(a)', c.(f{1}) = a.(f{1}) - b.(f{1}); end, end
function m = maxg(a), m = max(structfun(@(x) max(abs(x)), a)); end
function z = linpred(A, e), z = struct('pi', A.pi*e, 'act', A.act*e, 'cash', A.cash*e, 'di', A.di*e, 'igap', A.igap*e, 'ulev', A.ulev*e); end
function L = lossof(g, w, wt, act), L = lossparts(g, w, wt, act); L = L.total; end
function L = lossparts(g, w, wt, ~)
L.pi = wt.w_pi*sum(w.*g.pi.^2); L.y = wt.w_y*sum(w.*g.act.^2); L.di = wt.w_di*sum(w.*g.di.^2); L.i = wt.w_i*sum(w.*g.igap.^2);
L.total = L.pi + L.y + L.di + L.i;
end

function [e, LD, status, feas, qpx] = solve_oc(P, g, wt, act)
% the old tool's solve_oc, on the dd multipliers: min e'Qe + 2c'e subject to G e >= d (ELB and u-floor rows)
A = P.A; W = diag(P.wvec);
Q = wt.w_pi*(A.pi'*W*A.pi) + wt.w_y*(A.act'*W*A.act) + wt.w_di*(A.di'*W*A.di) + wt.w_i*(A.igap'*W*A.igap);
c = wt.w_pi*(A.pi'*(P.wvec.*g.pi)) + wt.w_y*(A.act'*(P.wvec.*g.act)) + wt.w_di*(A.di'*(P.wvec.*g.di)) + wt.w_i*(A.igap'*(P.wvec.*g.igap));
Q = (Q + Q')/2 + 1e-8*eye(P.Hc); e = -Q\c;
G = zeros(0, P.Hc); d = zeros(0, 1); tags = {}; rng = zeros(0, 2);
if isfinite(P.elb)
    nw = P.elb_window; G = [G; A.cash(1:nw, :)]; d = [d; P.elb - g.cash(1:nw)]; tags{end+1} = sprintf('ELB@%.2f', P.elb); rng(end+1, :) = [size(G, 1)-nw+1, size(G, 1)];
end
if isfinite(P.ufl)
    ix = P.uf_rows; G = [G; A.ulev(ix, :)]; d = [d; P.ufl - g.ulev(ix)]; tags{end+1} = sprintf('u-floor@%.2f', P.ufl); rng(end+1, :) = [size(G, 1)-numel(ix)+1, size(G, 1)];
end
feas = struct('active', ~isempty(G), 'base_feasible', true, 'nviol', 0, 'ntotal', size(G, 1), 'maxviol', 0, 'ref_e', zeros(P.Hc, 1), ...
              'ref_label', 'the estimated rule (e = 0)');
qpx = struct('ok', norm(Q*e + c) <= 1e-8*max(1, norm(c)), 'txt', sprintf('unconstrained, |Qe+c| %.1e', norm(Q*e + c)));
status = 'off (unconstrained)';
if isempty(G), LD = lossparts(addg(g, linpred(A, e)), P.wvec, wt, act); return, end
viol0 = max(0, d); feas.nviol = sum(viol0 > 1e-4); feas.maxviol = max(viol0); feas.base_feasible = feas.nviol == 0;
optq = optimoptions('quadprog', 'Display', 'off', 'OptimalityTolerance', 1e-12, 'ConstraintTolerance', 1e-12, 'StepTolerance', 1e-14);
if ~feas.base_feasible
    [eP, ~, flP] = quadprog(2*eye(P.Hc), zeros(P.Hc, 1), -G, -d, [], [], [], [], [], optq);
    if flP == 1, feas.ref_e = eP; feas.ref_label = 'the min-norm feasible plan'; end
end
[eC, ~, flag] = quadprog(2*Q, 2*c, -G, -d, [], [], [], [], [], optq);
[eA, okA] = qp_activeset(2*Q, 2*c, G, d);
if flag == 1 && okA
    e = eC; slack = G*e - d; parts = cell(1, numel(tags));
    for k = 1:numel(tags), ix = rng(k, 1):rng(k, 2); parts{k} = sprintf('%s: %d/%d quarters binding', tags{k}, sum(slack(ix) < 1e-6), numel(ix)); end
    status = sprintf('constrained QP -- %s', strjoin(parts, ' ; '));
    dq = max(abs(eC - eA)); qpx = struct('ok', dq < 1e-6, 'txt', sprintf('quadprog vs active set %.1e', dq));
else
    qpx = struct('ok', false, 'txt', sprintf('quadprog flag %d, active set ok %d', flag, okA)); status = 'constrained QP FAILED';
end
LD = lossparts(addg(g, linpred(A, e)), P.wvec, wt, act);
end

function [ok, txt] = feasible_nl(z, P)
ok = true; txt = '';
if isfinite(P.elb), m = min(z.cash(1:P.elb_window)) - P.elb; ok = ok && m >= -1e-6; txt = [txt sprintf(' ELB slack %+.1e', m)]; end
if isfinite(P.ufl), m = min(z.ulev(P.uf_rows)) - P.ufl; ok = ok && m >= -1e-6; txt = [txt sprintf(' u-floor slack %+.1e', m)]; end
if ~isempty(txt), txt = [' (' strtrim(txt) ')']; end
end

function [x, ok, nbind] = qp_activeset(H, f, G, d)
% min 0.5 x'H x + f' x  s.t.  G x >= d   (primal active set; H SPD, few constraints bind) -- ported from forecast_optcontrol.m WITH ONE
% SIGN CORRECTED (register §1.-712): the KKT solve [H G'; G 0][x; lam] = [-f; d] returns lam = -(the true multiplier), so a constraint
% leaves the working set when lam > 0, not when lam < 0. The original dropped exactly the constraints that bind and cycled to its
% 400-iteration cap (measured: ok = 0 on min x^2/2 s.t. x >= 1). It was a fallback there (quadprog ran first), so no old number used it.
m = size(G, 1); W = false(m, 1); x = -H\f; ok = false; nbind = 0;
for it = 1:400
    if any(W)
        GA = G(W, :); nA = sum(W);
        K = [H, GA.'; GA, zeros(nA)]; sol = K\[-f; d(W)];
        x = sol(1:end-nA); lam = sol(end-nA+1:end);
    else, x = -H\f; lam = []; end
    viol = d - G*x; viol(W) = -Inf; [mx, ix] = max(viol);
    if mx > 1e-9, W(ix) = true; continue; end
    if any(W)
        [mx2, jx] = max(lam);
        if mx2 > 1e-9, idx = find(W); W(idx(jx)) = false; continue; end
    end
    ok = true; nbind = sum(W); return;
end
end

function v = ifelse_(c, a, b), if c, v = a; else, v = b; end, end
