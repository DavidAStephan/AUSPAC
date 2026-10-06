%% W1_wage_estimator_vs_equation.m — does estimate_wage_phillips.m estimate the pi_w it claims to?
%
% OPENED BY: WAPRO Phase 0 (P0_VERDICT.md §4). Phase 0 closed negative, but it
% surfaced one genuinely actionable single-equation defect, which this script measures.
%
% THE CLAIM UNDER TEST. data/pac_blocks/estimate_wage_phillips.m says in its own header
% that it estimates au_pac.mod's pi_w equation. The compiled equation
% (au_pac.mod:2538) is:
%
%   pi_w = lambda_w*pi_w(-1) + gamma_w*pi_c - kappa_w*pv_u_gap
%        + (1-lambda_w-gamma_w)*pibar_au + (1-lambda_w)*dln_prod
%        + kappa_spill*share_n_m*(100*(dln_ib_m - dln_k_m))
%        - lambda_rw*rw_gap(-1) - lambda_rw_lvl*ln_rw_level(-1) + eps_w
%
% The estimator's design matrix is [1, pi_w(-1), pi_c, pibar, u_hat, dln_prod].
% Three legs with NON-ZERO compiled coefficients are missing:
%     lambda_rw     = 0.03     on rw_gap(-1)
%     lambda_rw_lvl = 0.055    on ln_rw_level(-1)   <- CLOSED, load-bearing ruling
%     kappa_spill   = 0.3908   on share_n_m*(100*(dln_ib_m - dln_k_m))
% Omitted regressors correlated with the included ones bias every coefficient, so
% "the estimator omits legs the equation has" is a testable claim about bias, not a
% tidiness complaint. That is what is measured here.
%
% WHAT IS AND IS NOT ADDED, and why:
%
%  1. ln_rw_level(-1)  ADDED. au_pac.mod:2996 defines ln_rw_level as the cumulated
%     rw_gap, and rw_gap = pi_w - piQ_dom - dln_prod (au_pac.mod:2993) -- i.e. the
%     growth of the LABOUR SHARE. Its data analogue is therefore the demeaned log
%     labour share, and that is not a construction invented here: it is exactly the
%     series lambda_rw_lvl was PINNED on, in data/pac_blocks/estimate_lshare_break.m
%     line 23,  x = log(COE ./ (PY/100 .* Y)); x = x - mean(x).
%     Reusing it is the point -- a cumsum with an arbitrary initial condition would
%     be a different object from the one the parameter was estimated against.
%
%  2. rw_gap(-1)  ADDED as diff of the same labour-share series, one further lag, so
%     the flow and level legs are two transforms of ONE series rather than two
%     independently-built proxies that can drift apart.
%
%  3. kappa_spill leg  NOT ADDED, with the magnitude stated. share_n_m ~ 0.02 and
%     kappa_spill = 0.3908, so the leg carries ~0.0078*(dln_ib_m - dln_k_m); the .mod
%     comment calls it "insig at share_n_m=0.02". Chasing two mining series for a
%     coefficient three orders of magnitude below the others would not change a
%     conclusion. This is a disclosed omission, not a silent one.
%
%  4. pv_u_gap  STILL PROXIED by contemporaneous u_hat. pv_u_gap is a forward
%     discounted sum (beta_w = 0.98) whose production form is the frozen belief-VAR
%     literal at au_pac.mod:2530; building its data analogue needs the belief
%     companion's states, which is the CLOSED insulated-belief-VAR object. The proxy
%     is the shipped estimator's documented choice and is left alone so that the ONLY
%     difference between spec S0 and S2 below is the omitted-leg question.
%
% NOTHING HERE WRITES BACK. No .mod parameter, no data/pac_blocks artefact.

clc;
projectdir = '/Users/davidstephan/Documents/AUSPAC';
here       = fileparts(mfilename('fullpath'));
addpath(fullfile(projectdir, 'data', 'pac_helpers'));
addpath(fullfile(projectdir, 'data'));
addpath(fullfile(projectdir, 'data', 'pac_blocks', 'matlab_io'));

%% ─── Load, exactly as the shipped estimator does ─────────────────────────────
E = load(fullfile(projectdir, 'dynare', 'estimation_data.mat'));
L = load(fullfile(projectdir, 'data',   'l2_data_layer_v2.mat'));
S = load(fullfile(projectdir, 'dynare', 'supply_data.mat'));
l2_time_integrity(L);

qkey = @(d) year(d)*4 + quarter(d);
kE = qkey(E.dates(:));  kL = qkey(L.dates(:));  kS = qkey(S.dates(:));
pull = @(kin, vin) arrayfun(@(k) pick(kin, vin, k), kE);

pi_w  = E.pi_w(:);   T = numel(pi_w);
pibar = pull(kL, L.pi_au_trend(:));
u_hat = pull(kL, L.u_hat(:));
pi_c  = E.pi_au(:) + pibar;                      % raw CPI inflation
prod_lvl = S.q_total_lvl(:) - S.n_total_lvl(:);
dln_prod = pull(kS, [NaN; diff(prod_lvl)*100]);

%% ─── The labour-share series that lambda_rw_lvl was pinned on ────────────────
% Construction lifted verbatim from data/pac_blocks/estimate_lshare_break.m:18-23.
[yq_coe, COE] = get_series_yq('A2302915V');                       % compensation of employees
[yq_py,  PY ] = get_series_yq('A2303730T');                       % GDP implicit price deflator
[yqY,    Yv ] = load_abs_csv_col(fullfile(projectdir,'data','abs_rba','abs_5206_vol.csv'), 124);
kC = isfinite(COE); kP = isfinite(PY); kY = isfinite(Yv);
[k1, coe, py, yv] = align_quarters(yq_coe(kC),COE(kC), yq_py(kP),PY(kP), yqY(kY),Yv(kY));
lsh = log(coe ./ (py/100 .* yv));
lsh = lsh - mean(lsh);            % demeaned: this IS the ln_rw_level analogue (SS = 0)
% ── UNIT BRIDGE, and it is load-bearing ──────────────────────────────────────
% estimate_lshare_break.m works in LOG POINTS because it only ever runs unit-root
% tests, which are scale-free. Here the series enters a regression whose LHS pi_w is
% %/q, and the model's rw_gap = pi_w - piQ_dom - dln_prod is likewise PERCENT-class
% (au_pac.mod:2993), with ln_rw_level cumulating it (au_pac.mod:2996, "percent-class,
% SS=0" per research/AU_PAC_MODEL_RATIONALE.md#lambda-rw-lvl). Log points are 1/100 of
% that. Without this x100 the fitted coefficients come out 100x too large and would be
% read as a wild disagreement with the compiled 0.03 / 0.055 when they are not.
% This is exactly the implicit-rescale seam CLAUDE.md flags, so the bridge is visible.
lsh = 100 * lsh;                  % log points -> percent class
% align_quarters returns the yq key k1 on the same year*4+quarter convention as qkey
ln_rw_level = pull(k1(:), lsh(:));
rw_gap_dat  = pull(k1(:), [NaN; diff(lsh(:))]);   % flow leg = d(labour share)

fprintf('labour share: %d obs aligned of %d, std=%.4f (log pts)\n', ...
        sum(~isnan(ln_rw_level)), T, std(ln_rw_level,'omitnan'));
assert(sum(~isnan(ln_rw_level)) >= 100, ...
    'W1: only %d overlapping quarters for the labour share', sum(~isnan(ln_rw_level)));

lag = @(x,p) [NaN(p,1); x(1:end-p)];

%% ─── Three nested specifications on ONE sample ───────────────────────────────
% The sample is fixed by the WIDEST spec so S0/S1/S2 are compared on identical rows.
% Otherwise a coefficient move could be a sample move, which is the defect this
% project has hit repeatedly.
base = [ones(T,1), lag(pi_w,1), pi_c, pibar, u_hat, dln_prod];
bn   = {'(intercept)','lambda_w   pi_w(-1)','gamma_w    pi_c','pibar_au', ...
        'u_hat  (kappa_w = -coef)','dln_prod'};

specs = { ...
  struct('tag','S0  shipped (omits both rw legs)', 'X', base, ...
         'names', {bn}), ...
  struct('tag','S1  + rw_gap(-1)              [lambda_rw     = 0.03 ]', ...
         'X', [base, lag(rw_gap_dat,1)], ...
         'names', {[bn, {'rw_gap(-1)   (-lambda_rw)'}]}), ...
  struct('tag','S2  + rw_gap(-1) + ln_rw_level(-1)  [+ lambda_rw_lvl = 0.055]', ...
         'X', [base, lag(rw_gap_dat,1), lag(ln_rw_level,1)], ...
         'names', {[bn, {'rw_gap(-1)   (-lambda_rw)','ln_rw_level(-1) (-lambda_rw_lvl)'}]}) };

widest = specs{3}.X;
valid  = ~any(isnan([widest, pi_w]), 2);
N      = sum(valid);
fprintf('W1: common sample N=%d (%s..%s)\n', N, string(E.dates(find(valid,1))), ...
        string(E.dates(find(valid,1,'last'))));

res = cell(numel(specs),1);
for s = 1:numel(specs)
    [b,se,t,R2] = ols(specs{s}.X(valid,:), pi_w(valid));
    res{s} = struct('b',b,'se',se,'t',t,'R2',R2,'names',{specs{s}.names},'tag',specs{s}.tag);
end

%% ─── Report ─────────────────────────────────────────────────────────────────
Lo = {};
Lo{end+1} = 'W1 — DOES estimate_wage_phillips.m ESTIMATE THE pi_w EQUATION IT CLAIMS TO?';
Lo{end+1} = sprintf('Generated %s', datetime('now'));
Lo{end+1} = 'research/blocks/labour/wapro_scoping_2026-08-13/W1_wage_estimator_vs_equation.m';
Lo{end+1} = 'NO WRITEBACK: no .mod parameter and no data/pac_blocks artefact was touched.';
Lo{end+1} = '';
Lo{end+1} = sprintf('One common sample, fixed by the widest spec: N=%d, %s..%s', N, ...
                    string(E.dates(find(valid,1))), string(E.dates(find(valid,1,'last'))));
Lo{end+1} = 'ln_rw_level analogue = demeaned log labour share log(COE/(PY/100*Y)), the SAME';
Lo{end+1} = 'construction lambda_rw_lvl was pinned on (estimate_lshare_break.m:23), RESCALED x100';
Lo{end+1} = 'from log points to the model''s percent class (au_pac.mod:2993/2996) -- without that';
Lo{end+1} = 'bridge the fitted lambdas come out 100x too large and look like a disagreement.';
Lo{end+1} = sprintf('   std(ln_rw_level) = %.4f, std(rw_gap) = %.4f, both percent class.', ...
                    std(ln_rw_level,'omitnan'), std(rw_gap_dat,'omitnan'));
Lo{end+1} = 'rw_gap analogue = its first difference. kappa_spill leg omitted, disclosed:';
Lo{end+1} = 'kappa_spill*share_n_m ~ 0.3908*0.02 = 0.0078, three orders below the other legs.';
Lo{end+1} = 'pv_u_gap still proxied by contemporaneous u_hat (unchanged from the shipped design),';
Lo{end+1} = 'so the ONLY thing varying across S0/S1/S2 is the omitted-leg question.';
Lo{end+1} = 'u_hat is PP (raw u-rate mean 6.51), so the slack slope below is PER PP and is';
Lo{end+1} = 'comparable to the ratified 0.3432-per-pp anchor (register §5.15).';
Lo{end+1} = '';

for s = 1:numel(res)
    r = res{s};
    Lo{end+1} = repmat('-',1,86);
    Lo{end+1} = r.tag;
    Lo{end+1} = sprintf('%-34s %10s %10s %8s', 'regressor','estimate','se','t');
    for j = 1:numel(r.b)
        Lo{end+1} = sprintf('%-34s %10.4f %10.4f %8.2f', r.names{j}, r.b(j), r.se(j), r.t(j));
    end
    Lo{end+1} = sprintf('   R^2 = %.4f   N = %d', r.R2, N);
    % Printed with ':' rather than '=' deliberately. These are MEASUREMENTS, and the
    % 'name = value' form is how a model-state CLAIM is written -- Check G reads the
    % latter and is right to, so measurements should not mimic it.
    Lo{end+1} = sprintf('   -> fitted  lambda_w: %+.4f   gamma_w: %+.4f   kappa_w(per pp): %+.4f', ...
                        r.b(2), r.b(3), -r.b(5));
    % The equation carries these legs as  - lambda * regressor, so lambda = -coef,
    % and a CORRECT (dis-inflationary) leg shows up as a NEGATIVE fitted coefficient.
    if numel(r.b) >= 7
        Lo{end+1} = sprintf('   -> fitted  lambda_rw:     %+.4f  (compiled +0.03 )  t=%+.2f  %s', ...
            -r.b(7), r.t(7), tern(-r.b(7)>0,'sign OK','SIGN WRONG'));
    end
    if numel(r.b) >= 8
        Lo{end+1} = sprintf('   -> fitted  lambda_rw_lvl: %+.4f  (compiled +0.055)  t=%+.2f  %s', ...
            -r.b(8), r.t(8), tern(-r.b(8)>0,'sign OK','SIGN WRONG'));
    end
    Lo{end+1} = '';
end

Lo{end+1} = repmat('=',1,86);
Lo{end+1} = 'WHAT THE OMITTED LEGS DO TO THE COEFFICIENTS THE MODEL ACTUALLY USES';
Lo{end+1} = repmat('=',1,86);
Lo{end+1} = sprintf('%-30s %10s %10s %10s %12s', 'coefficient','S0','S1','S2','S2 - S0');
key = [2 3 5];  keyname = {'lambda_w','gamma_w','u_hat coef'};
for q = 1:3
    j = key(q);
    Lo{end+1} = sprintf('%-30s %10.4f %10.4f %10.4f %12.4f', keyname{q}, ...
        res{1}.b(j), res{2}.b(j), res{3}.b(j), res{3}.b(j)-res{1}.b(j));
end
Lo{end+1} = sprintf('%-30s %10.4f %10.4f %10.4f %12.4f', 'kappa_w (per pp)', ...
    -res{1}.b(5), -res{2}.b(5), -res{3}.b(5), -(res{3}.b(5)-res{1}.b(5)));
Lo{end+1} = sprintf('%-30s %10.4f %10.4f %10.4f', 'R^2', res{1}.R2, res{2}.R2, res{3}.R2);
Lo{end+1} = '';
Lo{end+1} = 'IDENTITY CAVEAT, stated because it is the thing that could make S2 look better than';
Lo{end+1} = 'it is: rw_gap = pi_w - piQ_dom - dln_prod contains the LHS. At lag 1 that is';
Lo{end+1} = 'predetermined and legitimate in OLS, but it means the rw legs partly re-express';
Lo{end+1} = 'pi_w(-1) and dln_prod(-1). Any R^2 gain must be read with that in mind, and the';
Lo{end+1} = 'lambda_w column is where the re-expression would show up first.';

txt = fullfile(here, 'W1_RESULTS_wage_estimator.txt');
fid = fopen(txt,'w');
for i=1:numel(Lo), fprintf(fid,'%s\n',Lo{i}); fprintf('%s\n',Lo{i}); end
fclose(fid);
out.res = res; out.N = N; out.notes = 'W1 wage estimator vs compiled equation; no writeback';
save(fullfile(here,'W1_results.mat'), '-struct', 'out');
fprintf('\nWrote %s\n', txt);

%% ─────────────────────────── helpers ────────────────────────────────────────
function v = pick(kin, vin, k)
    m = find(kin == k, 1);
    if isempty(m), v = NaN; else, v = vin(m); end
end

function s = tern(c,a,b), if c, s=a; else, s=b; end, end

function [b,se,t,R2] = ols(X,y)
    n = numel(y); b = (X'*X)\(X'*y); e = y - X*b;
    s2 = (e'*e)/(n-size(X,2)); se = sqrt(diag(s2*inv(X'*X))); t = b./se;
    R2 = 1 - (e'*e)/sum((y-mean(y)).^2);
end
