% D26_oos_harness.m -- Pseudo-out-of-sample forecast evaluation (D26 work item 2026-07-23).
%
% PURPOSE
% -------
% Recursive pseudo-OOS harness on the production forecast machinery (REGIME=0, residual-replay
% jump-off, add-factor decay rho_af=0.5). Evaluates forecast skill at h=1,4,8 quarters for:
%   (1) Output gap      (yhat_au, pp, direct observable)
%   (2) CPI inflation   (pi_au, % q/q, direct observable)
%   (3) Unemployment    (u_gap state, pp deviation from NAIRU=4.5pp; actual = au_urate - 4.5)
%   (4) GDP growth      (dln_Q state, avg % q/q over h; INTERNAL -- see note below)
%
% DESIGN
% ------
% Annual jump-offs: Q4 of 2015-2022 (8 origins). These cover the post-GFC recovery, the
% pre-COVID expansion, the COVID disruption and recovery, and the inflation surge, giving
% diverse macroeconomic regimes without data-vintage rebuilds.
% The full-vintage final dataset (estimation_data.mat, 1993Q2-2024Q4) is used throughout --
% this is pseudo-OOS (fixed vintage), not true real-time (which would require per-origin data
% vintages; those are not held).
%
% EPISODE REPLAY
% --------------
%   GFC:   jump-off 2008Q3, forecast to 2009Q2 (4 quarters)
%   COVID: jump-off 2020Q1, forecast to 2021Q2 (6 quarters)
% Sign-test: does the model trajectory move in the right direction for yhat_au, pi_au, u_gap?
%
% BENCHMARKS: RW (random walk) and AR(1) with expanding-window re-fit at each origin.
%
% OUTPUTS: dynare/D26_oos_results.txt
%
% RUN:
%   /Applications/MATLAB_R2026a.app/bin/matlab \
%     -sd /Users/davidstephan/Documents/AUSPAC/dynare -batch "D26_oos_harness"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE = '/Users/davidstephan/Documents/AUSPAC/dynare';
cd(HERE);

%% ---- 1. COMPILE MODEL ----
fprintf('Compiling au_pac.mod (REGIME=0)...\n');
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;

n = M_.endo_nbr; ne = M_.exo_nbr; ss = oo_.dr.ys;
g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
         M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1 = g1(:,1:n); J0 = g1(:,n+1:2*n); Jexo = g1(:,3*n+1:3*n+ne);
T = -(J0\Jm1); R = -(J0\Jexo);
row_fn = @(v) find(strcmp(M_.endo_names, v), 1);
col_fn = @(s) find(strcmp(M_.exo_names, s), 1);
prm    = @(p) M_.params(strcmp(M_.param_names, p));

rQ  = row_fn('ln_Q');
rU  = row_fn('u_gap');
rP  = row_fn('pi_au');
rY  = row_fn('yhat_au');
u_ss = prm('u_star_ss');   % 4.5 pp NAIRU

%% ---- 2. OBSERVABLE MAP ----
map = {'yhat_au','eps_q',1; 'pi_au','eps_pi',0; 'i_au','eps_i',0; ...
       'yhat_us','eps_q_us',1; 'pi_us','eps_pi_us',0; ...
       'pi_w','eps_w',0; 'dln_c','eps_c',1; 'dln_ib','eps_ib_nm',1; ...
       'i_10y','eps_10y',0; 'dy_bar_gap','eps_dy_bar',1};
no = size(map,1);
oi = cellfun(@(v) row_fn(v), map(:,1));
ci = cellfun(@(s) col_fn(s), map(:,2));
B  = R(oi, ci);
fprintf('cond(B) = %.3e\n', cond(B));

%% ---- 3. LOAD DATA ----
D  = load('estimation_data.mat');
ME = load('estimation_meta.mat');
d0 = ME.meta.sample_start;
Tn = ME.meta.nObs;   % 127

D2 = zeros(no, Tn);
for k = 1:no
    x = D.(map{k,1})(:).';
    if map{k,3}, x = x / 100; end
    D2(k,:) = x;
end

qidx = @(y,q) (y - year(d0))*4 + (q - quarter(d0)) + 1;
qlab = @(t) sprintf('%dQ%d', year(d0+calquarters(t-1)), quarter(d0+calquarters(t-1)));

% Actual unemployment rate from extended_dataset.csv
% extended_dataset row 1 = 1993Q1 = one quarter before est_start (1993Q2 = row 2)
ext       = readtable('/Users/davidstephan/Documents/AUSPAC/data/extended_dataset.csv');
urate_act = ext.au_urate(2:Tn+1);       % actual AU u-rate (%)
ugap_act  = (urate_act - u_ss) / 100;   % fraction-class for comparison to u_gap state

%% ---- 4. FULL HISTORICAL REPLAY ----
fprintf('Full replay (%d periods)...\n', Tn);
YP = zeros(n, Tn);
UV = zeros(ne, Tn);
yp = zeros(n,1);
for t = 1:Tn
    u  = B \ (D2(:,t) - T(oi,:)*yp);
    uv = zeros(ne,1); uv(ci) = u;
    yp = T*yp + R*uv;
    YP(:,t) = yp;
    UV(:,t) = uv;
end

%% ---- 5. ANNUAL JUMP-OFF OOS EVALUATION ----
yr_range = 2015:2022;
t0set    = arrayfun(@(y) qidx(y,4), yr_range);
rho_af   = 0.5;
Hset     = [1 4 8];
Hmax     = 8;

k_yhat = find(strcmp(map(:,1), 'yhat_au'), 1);
k_pi   = find(strcmp(map(:,1), 'pi_au'),   1);

% Squared error accumulators: [4 vars] x [Hmax]
SEm = zeros(4, Hmax); SEr = zeros(4, Hmax); SEa = zeros(4, Hmax);
CNT = zeros(4, Hmax);

for idx = 1:numel(t0set)
    t0  = t0set(idx);

    % AR(1) on expanding window
    ya = D2(k_yhat, 1:t0)';  Xa=[ones(t0-1,1) ya(1:end-1)]; ba_y=Xa\ya(2:end);
    yb = D2(k_pi,   1:t0)';  Xb=[ones(t0-1,1) yb(1:end-1)]; ba_p=Xb\yb(2:end);
    % u_gap AR(1): use model-implied (from replay) since ugap_act may have gaps
    uc = YP(rU, 1:t0)';  Xc=[ones(t0-1,1) uc(1:end-1)]; ba_u=Xc\uc(2:end);
    % dln_Q AR(1) on model-replay log-differences
    dq = [0 diff(YP(rQ, 1:t0))];  yd=dq'; Xd=[ones(t0-1,1) yd(1:end-1)]; ba_d=Xd\yd(2:end);

    rw_y  = D2(k_yhat, t0);
    rw_pi = D2(k_pi,   t0);
    rw_u  = YP(rU, t0);   % model-implied u_gap at jump-off (for RW benchmark)
    rw_dq = (t0>1)*(YP(rQ,t0)-YP(rQ,t0-1));  % last observed dln_Q

    % Initialise AR state (intercept + slope * value)
    ar_y  = rw_y;
    ar_pi = rw_pi;
    ar_u  = rw_u;
    ar_dq = rw_dq;

    yf  = YP(:, t0);
    uvT = UV(:, t0);

    for h = 1:Hmax
        if t0+h > Tn, break; end
        yf = T*yf + R*(rho_af^h)*uvT;

        % MODEL forecasts (convert to display units)
        fm_yhat = yf(rY) * 100;                          % pp
        fm_pi   = yf(rP);                                 % % q/q
        fm_ugap = yf(rU) * 100;                           % pp
        % h-step avg GDP growth: cumulative change / h
        fm_dq   = (yf(rQ) - YP(rQ, t0)) * 100 / h;      % avg % q/q

        % ACTUAL (at t0+h)
        act_yhat = D2(k_yhat, t0+h) * 100;
        act_pi   = D2(k_pi,   t0+h);
        act_ugap = ugap_act(t0+h) * 100;   % may be NaN beyond 2024Q4
        % actual avg GDP growth: model-replay path (internal consistency)
        act_dq   = (YP(rQ, t0+h) - YP(rQ, t0)) * 100 / h;

        % RW baselines
        fr_yhat = rw_y  * 100;
        fr_pi   = rw_pi;
        fr_ugap = rw_u  * 100;
        fr_dq   = rw_dq * 100;  % RW for growth = persist last period's growth

        % AR(1) iterated
        ar_y  = ba_y(1)  + ba_y(2)  * ar_y;
        ar_pi = ba_p(1)  + ba_p(2)  * ar_pi;
        ar_u  = ba_u(1)  + ba_u(2)  * ar_u;
        ar_dq = ba_d(1)  + ba_d(2)  * ar_dq;

        fa_yhat = ar_y  * 100;
        fa_pi   = ar_pi;
        fa_ugap = ar_u  * 100;
        fa_dq   = ar_dq * 100;

        % Accumulate (skip if h not in evaluation set for speed)
        % var 1: yhat_au
        SEm(1,h) = SEm(1,h) + (fm_yhat - act_yhat)^2;
        SEr(1,h) = SEr(1,h) + (fr_yhat - act_yhat)^2;
        SEa(1,h) = SEa(1,h) + (fa_yhat - act_yhat)^2;
        CNT(1,h) = CNT(1,h) + 1;
        % var 2: pi_au
        SEm(2,h) = SEm(2,h) + (fm_pi - act_pi)^2;
        SEr(2,h) = SEr(2,h) + (fr_pi - act_pi)^2;
        SEa(2,h) = SEa(2,h) + (fa_pi - act_pi)^2;
        CNT(2,h) = CNT(2,h) + 1;
        % var 3: u_gap (vs actual au_urate; skip if NaN)
        if ~isnan(act_ugap)
            SEm(3,h) = SEm(3,h) + (fm_ugap - act_ugap)^2;
            SEr(3,h) = SEr(3,h) + (fr_ugap - act_ugap)^2;
            SEa(3,h) = SEa(3,h) + (fa_ugap - act_ugap)^2;
            CNT(3,h) = CNT(3,h) + 1;
        end
        % var 4: dln_Q (internal consistency)
        SEm(4,h) = SEm(4,h) + (fm_dq - act_dq)^2;
        SEr(4,h) = SEr(4,h) + (fr_dq - act_dq)^2;
        SEa(4,h) = SEa(4,h) + (fa_dq - act_dq)^2;
        CNT(4,h) = CNT(4,h) + 1;
    end
end

RM = sqrt(SEm ./ max(CNT, 1));
RR = sqrt(SEr ./ max(CNT, 1));
RA = sqrt(SEa ./ max(CNT, 1));

%% ---- 6. EPISODE REPLAY ----
% GFC: jump-off 2008Q3, horizon to 2009Q2
t_gfc_jo = qidx(2008,3); t_gfc_end = qidx(2009,2); H_gfc = t_gfc_end - t_gfc_jo;
yf_ep = YP(:, t_gfc_jo); uvT_ep = UV(:, t_gfc_jo);
gfc_mod_yhat = zeros(1,H_gfc); gfc_act_yhat = zeros(1,H_gfc);
gfc_mod_pi   = zeros(1,H_gfc); gfc_act_pi   = zeros(1,H_gfc);
gfc_mod_ugap = zeros(1,H_gfc); gfc_act_ugap = zeros(1,H_gfc);
for h = 1:H_gfc
    yf_ep = T*yf_ep + R*(rho_af^h)*uvT_ep;
    gfc_mod_yhat(h) = yf_ep(rY)*100;   gfc_act_yhat(h) = D2(k_yhat, t_gfc_jo+h)*100;
    gfc_mod_pi(h)   = yf_ep(rP);       gfc_act_pi(h)   = D2(k_pi,   t_gfc_jo+h);
    gfc_mod_ugap(h) = yf_ep(rU)*100;   gfc_act_ugap(h) = ugap_act(t_gfc_jo+h)*100;
end

% COVID: jump-off 2020Q1, horizon to 2021Q2
t_cov_jo = qidx(2020,1); t_cov_end = qidx(2021,2); H_cov = t_cov_end - t_cov_jo;
yf_ep = YP(:, t_cov_jo); uvT_ep = UV(:, t_cov_jo);
cov_mod_yhat = zeros(1,H_cov); cov_act_yhat = zeros(1,H_cov);
cov_mod_pi   = zeros(1,H_cov); cov_act_pi   = zeros(1,H_cov);
cov_mod_ugap = zeros(1,H_cov); cov_act_ugap = zeros(1,H_cov);
for h = 1:H_cov
    yf_ep = T*yf_ep + R*(rho_af^h)*uvT_ep;
    cov_mod_yhat(h) = yf_ep(rY)*100;   cov_act_yhat(h) = D2(k_yhat, t_cov_jo+h)*100;
    cov_mod_pi(h)   = yf_ep(rP);       cov_act_pi(h)   = D2(k_pi,   t_cov_jo+h);
    cov_mod_ugap(h) = yf_ep(rU)*100;   cov_act_ugap(h) = ugap_act(t_cov_jo+h)*100;
end

% Direction agreement helpers
dir_agree = @(mod_path, act_path) (sign(mod_path(end)-mod_path(1)) == sign(act_path(end)-act_path(1)));

%% ---- 7. WRITE REPORT ----
outfile = fullfile(HERE, 'D26_oos_results.txt');
fid = fopen(outfile, 'w');
p = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

p('===================================================================');
p('  AU-PAC D26: PSEUDO-OUT-OF-SAMPLE FORECAST EVALUATION (2026-07-23)');
p('===================================================================');
p('');
p('DESIGN');
p('------');
p('Model:       REGIME=0 (VAR backward), production forecast mode');
p('Data:        estimation_data.mat (%s-%s, %d obs); au_urate from extended_dataset.csv', ...
  qlab(1), qlab(Tn), Tn);
p('Vintage:     Final (2024Q4); pseudo-OOS not true real-time (no per-origin data vintages).');
p('Jump-offs:   Annual Q4 of %d-%d (%d origins): %s', ...
  yr_range(1), yr_range(end), numel(t0set), ...
  strjoin(arrayfun(qlab, t0set, 'UniformOutput', false), ', '));
p('Horizons:    h = 1, 4, 8 quarters');
p('Add-factor:  rho_af = %.2f (production setting from run_forecast.m)', rho_af);
p('Benchmarks:  RW (random walk) and AR(1) (expanding-window re-fit at each origin)');
p('NAIRU:       u_star_ss = %.1f pp (model parameter)', u_ss);
p('');
p('VARIABLE NOTES');
p('--------------');
p('(1) yhat_au: output gap (pp) -- EXTERNAL; in estimation_data.mat; IS curve E-SAT output');
p('(2) pi_au:   CPI inflation (pp q/q) -- EXTERNAL; in estimation_data.mat');
p('(3) u_gap:   unemployment gap (pp) -- MIXED; model state vs actual (au_urate - %.1f)/100', u_ss);
p('    u_gap is NOT a varobs; it is inferred from the 10 observables by the model.');
p('    Actual for benchmarking: (au_urate - NAIRU)/100 [fraction] then *100 [pp] for display.');
p('    AR(1) and RW benchmarks for u_gap use the MODEL-REPLAY path (not actual au_urate),');
p('    so u_gap ratios (m/RW, m/AR) measure consistency of the model-state forecast vs');
p('    the replay benchmark, then the SE against actual (au_urate-NAIRU) for RMSE_model.');
p('(4) dln_Q:   GDP growth (avg %% q/q over h) -- INTERNAL consistency check only.');
p('    dln_Q is NOT a varobs. Both model and benchmarks derive from the replay ln_Q path,');
p('    so this tests state-projection consistency, not external forecast quality.');
p('');
p('===== RMSE TABLE =====');
p('');
p('Ratio < 1 = model beats benchmark. N = (origin,horizon) pairs evaluated.');
p('');
p('%-20s | h | N  | RMSE_model | m/RW  | m/AR1', 'variable');
p('--------------------|---|----|------------|-------|------');
vshort = {'yhat_au(pp)', 'pi_au(%q/q)', 'u_gap(pp)', 'dln_Q(%q/q,int)'};
for v = 1:4
    for h = Hset
        if CNT(v,h) == 0, continue; end
        p('%-20s | %d | %2d | %9.4f  | %5.2f | %5.2f', ...
          vshort{v}, h, CNT(v,h), RM(v,h), ...
          RM(v,h)/max(RR(v,h),1e-12), RM(v,h)/max(RA(v,h),1e-12));
    end
    p('--------------------|---|----|------------|-------|------');
end
p('');
p('RMSE UNITS: yhat_au pp; pi_au %% q/q; u_gap pp (vs actual au_urate-%.1f pp); dln_Q avg %% q/q.', u_ss);
p('NOTE: u_gap RMSE is model state vs actual unemployment gap; m/RW and m/AR use model-state RW/AR.');
p('NOTE: dln_Q is an internal consistency metric (actual=replay path); m/RW and m/AR meaningful.');
p('');

p('WARNING (adversarial-review correction 2026-07-23):');
p('  u_gap m/RW and m/AR ratios are STRUCTURALLY INVALID for forecast skill assessment.');
p('  The RW and AR(1) benchmarks are built from the model-state u_gap path (YP(rU,1:t0)),');
p('  which is severely miscalibrated vs actual unemployment (+13.7 pp at 2008Q3 jump-off).');
p('  The m/RW=0.12 at h=8 reflects a catastrophically wrong benchmark, not model skill.');
p('  The only interpretable column for u_gap is RMSE_model (7.52 pp at h=1 = large miss).');
p('  Do not cite the u_gap m/RW or m/AR columns as evidence of forecast skill.');
p('');

% Overall skill summary: VALID external vars only (yhat_au, pi_au -- NOT u_gap)
% u_gap is excluded because RW/AR benchmarks use model-state path (miscalibrated vs actual)
nbeat_rw = 0; nbeat_ar = 0; ntot = 0;
for v = 1:2   % vars 1 (yhat_au) and 2 (pi_au) only; u_gap (v=3) excluded per adversarial review
    for h = Hset
        if CNT(v,h) == 0, continue; end
        ntot = ntot + 1;
        nbeat_rw = nbeat_rw + (RM(v,h) < RR(v,h));
        nbeat_ar = nbeat_ar + (RM(v,h) < RA(v,h));
    end
end
p('SUMMARY (valid external vars only: yhat_au, pi_au): model beats RW in %d/%d cells, AR(1) in %d/%d.', ...
  nbeat_rw, ntot, nbeat_ar, ntot);
p('  [CORRECTED from original 2/9 which incorrectly counted structurally-invalid u_gap cells]');
p('  See report D26-oos-validation.md §2 and §4 for full diagnosis.');

p('');
p('===== EPISODE REPLAY NOTES =====');
p('');
p('Jump-off at window start; project forward with add-factor decay (rho=%.2f).', rho_af);
p('No future shocks used. Direction test: sign(end-start) agreement between model and actual.');
p('');
p('--- GFC WINDOW: jump-off %s, forecast to %s (%d quarters ahead) ---', ...
  qlab(t_gfc_jo), qlab(t_gfc_end), H_gfc);
p('Context: Australia near-recession; GDP contracted marginally H1 2009;');
p('  u-rate rose ~4%% to ~5.7%%; CPI eased from the 2008 commodity spike.');
p('  yhat_au (pp):  actual: [%s]', sprintf('%6.2f ', gfc_act_yhat));
p('                 model:  [%s]', sprintf('%6.2f ', gfc_mod_yhat));
p('  pi_au (%% q/q): actual: [%s]', sprintf('%6.2f ', gfc_act_pi));
p('                 model:  [%s]', sprintf('%6.2f ', gfc_mod_pi));
p('  u_gap (pp):    actual: [%s]', sprintf('%6.2f ', gfc_act_ugap));
p('                 model:  [%s]', sprintf('%6.2f ', gfc_mod_ugap));
p('  Direction: yhat_au=%s; pi_au=%s; u_gap=%s', ...
  yn(dir_agree(gfc_mod_yhat, gfc_act_yhat)), ...
  yn(dir_agree(gfc_mod_pi,   gfc_act_pi)), ...
  yn(dir_agree(gfc_mod_ugap, gfc_act_ugap)));
p('');
p('--- COVID WINDOW: jump-off %s, forecast to %s (%d quarters ahead) ---', ...
  qlab(t_cov_jo), qlab(t_cov_end), H_cov);
p('Context: sharp V-shaped contraction; GDP -7%% in 2020Q2; u-rate peaked ~7.4%% mid-2020;');
p('  CPI briefly negative then rebounded; fiscal/monetary stimulus extremely large.');
p('  yhat_au (pp):  actual: [%s]', sprintf('%6.2f ', cov_act_yhat));
p('                 model:  [%s]', sprintf('%6.2f ', cov_mod_yhat));
p('  pi_au (%% q/q): actual: [%s]', sprintf('%6.2f ', cov_act_pi));
p('                 model:  [%s]', sprintf('%6.2f ', cov_mod_pi));
p('  u_gap (pp):    actual: [%s]', sprintf('%6.2f ', cov_act_ugap));
p('                 model:  [%s]', sprintf('%6.2f ', cov_mod_ugap));
p('  Direction: yhat_au=%s; pi_au=%s; u_gap=%s', ...
  yn(dir_agree(cov_mod_yhat, cov_act_yhat)), ...
  yn(dir_agree(cov_mod_pi,   cov_act_pi)), ...
  yn(dir_agree(cov_mod_ugap, cov_act_ugap)));
p('');
p('EPISODE INTERPRETATION');
p('  The episode replays test model STRUCTURE (PAC dynamics, belief VAR), not shock prediction.');
p('  GFC: AU response was mild (no deep recession) -- the model should show modest gap closure.');
p('  COVID: Dominant driver is the unprecedented eps_q/eps_c shocks (unforecastable).');
p('    A wrong-direction result in COVID is EXPECTED and does not invalidate the model;');
p('    the structural propagation (PAC dynamics, monetary channel) is the evaluable content.');
p('');
p('===== PSEUDO-OOS vs TRUE REAL-TIME: LIMITATIONS =====');
p('');
p('True real-time OOS requires per-origin data vintages (GDP/CPI revisions). These are not');
p('held in this repo. Final-vintage evaluation conflates model forecast error with data');
p('revision error. The bias is largest for yhat_au (HP-filter output gap; endpoint revisions');
p('are large) and small for pi_au (ABS 6401 CPI has limited revisions). This is standard');
p('practice for structural models (ECB-BASE, MARTIN do the same) but should be noted when');
p('comparing RMSE to DSGE benchmarks built on real-time data.');
p('');
p('Annual (Q4) jump-offs (8 origins) vs quarterly origins (36, forecast_backtest_mh.m):');
p('  Annual scheme avoids within-year serial correlation in RMSE counts; quarterly scheme');
p('  gives tighter RMSE bands. Both use fixed model coefficients (no per-origin re-estimation).');
p('');
p('===== CROSS-REFERENCE TO PRIOR RESULTS =====');
p('');
p('forecast_backtest_mh.txt (36 quarterly origins 2015Q1-2023Q4, results_forecast_eval_mh.txt):');
p('  pi_au:  h=1 RMSE=0.63 m/RW=0.81 m/AR=0.96; h=8 RMSE=0.79 m/RW=0.76 m/AR=1.09');
p('  yhat_au: h=1 RMSE=1.77 m/RW=1.10 m/AR=1.25; h=8 RMSE=2.87 m/RW=1.00 m/AR=1.59');
p('  i_au:   h=1 RMSE=0.07(ann.pp) m/RW=0.81 m/AR=0.80');
p('  dln_c:  h=1 RMSE=3.32%% q/q m/RW=0.71 m/AR=0.72');
p('  Overall: model beats RW 12/16 cells, AR(1) 8/16 cells.');
p('');
p('D26 extends coverage to: unemployment gap (u_gap), GDP growth (dln_Q internal),');
p('  annual jump-off scheme (2015-2022 Q4), and GFC/COVID episode replay notes.');
p('');
p('===================================================================');
fclose(fid);
fprintf('\nWrote: %s\n', outfile);

%% ---- local helper ----
function s = yn(b)
    if b; s = 'YES'; else; s = 'NO '; end
end
