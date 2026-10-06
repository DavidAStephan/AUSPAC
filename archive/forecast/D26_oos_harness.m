% D26_oos_harness.m -- Pseudo-out-of-sample forecast evaluation (D26 work item 2026-07-23).
%
% PURPOSE
% -------
% Recursive pseudo-OOS harness on the production forecast machinery (REGIME=0, residual-replay
% jump-off, add-factor decay rho_af -- single-sourced from forecast_cfg.m as of 2026-07-27, was a
% hardcoded 0.5 literal here). Evaluates forecast skill at h=1,4,8 quarters for:
%   (1) Output gap       (yhat_au, pp, direct observable)
%   (2) CPI inflation    (pi_au, % q/q, direct observable)
%   (3) Unemployment     (u_meas_rep, pp gap to ABS 6202 A84423050A; DIRECT OBSERVABLE since
%                          the S2 migration -- see note below)
%   (4) GDP growth       (dln_Q state, avg % q/q over h; INTERNAL -- see note below)
%
% S2 MIGRATION (2026-07-25, register item 4.7; design research/model_build/ll_production/stages012_2026-07-25/
% S2_design_u_gap_oos.md + S2_design_verification.md required corrections). Unemployment moves
% from a free-drifting latent state (u_gap, benchmarked against its OWN model-replay path --
% "structurally INVALID for forecast skill", per the 2026-07-23 adversarial review below) to a
% controlled, externally-benchmarked observable (u_meas_rep <- eps_u_meas as of 2026-07-28,
% was eps_n_nm; ABS 6202 data). The
% INVALID markers and the "do not cite" warning for u are RETIRED -- var 3 is now a valid
% external-skill column, reported honestly whichever way it lands (see the RMSE table).
% The FRED extended_dataset.csv read (au_urate, stale 2024Q4, policy-noncompliant for AU data)
% is RETIRED from this role; u_meas_rep is doctrine-compliant ABS data already in
% estimation_data.mat (via data/build_u_meas_rep_observable.m, get_series('A84423050A')).
%
% DESIGN
% ------
% Annual jump-offs: Q4 of 2015-2022 (8 origins). These cover the post-GFC recovery, the
% pre-COVID expansion, the COVID disruption and recovery, and the inflation surge, giving
% diverse macroeconomic regimes without data-vintage rebuilds.
% The on-disk final-vintage dataset (estimation_data.mat, 1993Q2-2026Q1, 132 obs) is used
% throughout -- this is pseudo-OOS (fixed vintage), not true real-time (which would require
% per-origin data vintages; those are not held).
%
% EPISODE REPLAY
% --------------
%   GFC:   jump-off 2008Q3, forecast to 2009Q2 (4 quarters)
%   COVID: jump-off 2020Q1, forecast to 2021Q2 (6 quarters)
% Sign-test: does the model trajectory move in the right direction for yhat_au, pi_au, u_meas_rep?
%
% BENCHMARKS: RW (random walk) and AR(1) with expanding-window re-fit at each origin. For
% u_meas_rep both are now functions of the ABS-derived data series ONLY -- no YP/UV/T/R
% reference in the benchmark path (design acceptance A3).
%
% OUTPUTS: archive/forecast/D26_oos_results.txt
%
% RUN:
%   /Applications/MATLAB_R2026a.app/bin/matlab \
%     -sd /Users/davidstephan/Documents/AUSPAC/archive -batch "D26_oos_harness"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE = '/Users/davidstephan/Documents/AUSPAC/archive';
cd(HERE);   % CWD must be archive/ -- the Dynare preprocessor resolves au_pac.mod from here.
% ...but the OUTPUT belongs beside this script (archive/forecast/), per the 2026-07-27 layout.
% Self-locating so it survives any future move; HERE stays archive/ purely for the cd above.
OUTDIR = fileparts(mfilename('fullpath'));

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
rP  = row_fn('pi_au');
rY  = row_fn('yhat_au');
rUm = row_fn('u_meas_rep');
u_ss = prm('u_star_ss');   % 4.5 pp NAIRU (retained for header context only; not used in the u column)

%% ---- 2. OBSERVABLE MAP (S2: 11-obs production map via forecast_obsmap.m) ----
map = forecast_obsmap('production');
no = size(map,1);
oi = cellfun(@(v) row_fn(v), map(:,1));
ci = cellfun(@(s) col_fn(s), map(:,2));
B  = R(oi, ci);
fprintf('cond(B) = %.3e (11-obs production map)\n', cond(B));
assert(abs(R(rUm, col_fn('eps_u_meas')) - 1) < 1e-12, 'R(u_meas_rep,eps_u_meas) must be exactly 1 (2026-07-28 measurement-shock fix)');
assert(rcond(B) > 1e-7, 'observable/shock map near-singular');

%% ---- 3. LOAD DATA ----
D  = load('estimation_data.mat');
ME = load('estimation_meta.mat');
d0 = ME.meta.sample_start;
Tn = ME.meta.nObs;   % 132 (1993Q2-2026Q1)

D2 = zeros(no, Tn);
for k = 1:no
    x = D.(map{k,1})(:).';
    if map{k,3}, x = x / 100; end
    D2(k,:) = x;
end
k_yhat = find(strcmp(map(:,1), 'yhat_au'), 1);
k_pi   = find(strcmp(map(:,1), 'pi_au'),   1);
k_u    = find(strcmp(map(:,1), 'u_meas_rep'), 1);

qidx = @(y,q) (y - year(d0))*4 + (q - quarter(d0)) + 1;
qlab = @(t) sprintf('%dQ%d', year(d0+calquarters(t-1)), quarter(d0+calquarters(t-1)));

% u_meas_rep IS the data-derived, doctrine-compliant (ABS 6202) observable row of D2 -- no
% separate FRED read needed (A3: RW/AR(1)/actual for u are D2(k_u,.) throughout, data only).

%% ---- 4. FULL HISTORICAL REPLAY ----
fprintf('Full replay (%d periods, 11-obs production map)...\n', Tn);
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
rho_af   = forecast_cfg().rho_af;   % single-sourced (D fix)
Hset     = [1 4 8];
Hmax     = 8;

% Squared error accumulators: [4 vars] x [Hmax]
SEm = zeros(4, Hmax); SEr = zeros(4, Hmax); SEa = zeros(4, Hmax);
CNT = zeros(4, Hmax);

for idx = 1:numel(t0set)
    t0  = t0set(idx);

    % AR(1) on expanding window -- ALL THREE (yhat, pi, u) are D2 data rows now (A3)
    ya = D2(k_yhat, 1:t0)';  Xa=[ones(t0-1,1) ya(1:end-1)]; ba_y=Xa\ya(2:end);
    yb = D2(k_pi,   1:t0)';  Xb=[ones(t0-1,1) yb(1:end-1)]; ba_p=Xb\yb(2:end);
    yc = D2(k_u,    1:t0)';  Xc=[ones(t0-1,1) yc(1:end-1)]; ba_u=Xc\yc(2:end);
    % dln_Q AR(1) on model-replay log-differences (unchanged -- internal consistency only)
    dq = [0 diff(YP(rQ, 1:t0))];  yd=dq'; Xd=[ones(t0-1,1) yd(1:end-1)]; ba_d=Xd\yd(2:end);

    rw_y  = D2(k_yhat, t0);
    rw_pi = D2(k_pi,   t0);
    rw_u  = D2(k_u,    t0);      % RW benchmark = last OBSERVED (data) u_meas_rep, not model state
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
        fm_u    = yf(rUm);                                % pp (already ppx1 scale, map flag 0)
        % h-step avg GDP growth: cumulative change / h
        fm_dq   = (yf(rQ) - YP(rQ, t0)) * 100 / h;      % avg % q/q

        % ACTUAL (at t0+h) -- all data (A3)
        act_yhat = D2(k_yhat, t0+h) * 100;
        act_pi   = D2(k_pi,   t0+h);
        act_u    = D2(k_u,    t0+h);
        act_dq   = (YP(rQ, t0+h) - YP(rQ, t0)) * 100 / h;   % internal-consistency actual

        % RW baselines (data only for yhat/pi/u; model-path persistence for dln_Q by design)
        fr_yhat = rw_y  * 100;
        fr_pi   = rw_pi;
        fr_u    = rw_u;
        fr_dq   = rw_dq * 100;

        % AR(1) iterated
        ar_y  = ba_y(1)  + ba_y(2)  * ar_y;
        ar_pi = ba_p(1)  + ba_p(2)  * ar_pi;
        ar_u  = ba_u(1)  + ba_u(2)  * ar_u;
        ar_dq = ba_d(1)  + ba_d(2)  * ar_dq;

        fa_yhat = ar_y  * 100;
        fa_pi   = ar_pi;
        fa_u    = ar_u;
        fa_dq   = ar_dq * 100;

        % Accumulate
        SEm(1,h) = SEm(1,h) + (fm_yhat - act_yhat)^2;
        SEr(1,h) = SEr(1,h) + (fr_yhat - act_yhat)^2;
        SEa(1,h) = SEa(1,h) + (fa_yhat - act_yhat)^2;
        CNT(1,h) = CNT(1,h) + 1;

        SEm(2,h) = SEm(2,h) + (fm_pi - act_pi)^2;
        SEr(2,h) = SEr(2,h) + (fr_pi - act_pi)^2;
        SEa(2,h) = SEa(2,h) + (fa_pi - act_pi)^2;
        CNT(2,h) = CNT(2,h) + 1;

        SEm(3,h) = SEm(3,h) + (fm_u - act_u)^2;
        SEr(3,h) = SEr(3,h) + (fr_u - act_u)^2;
        SEa(3,h) = SEa(3,h) + (fa_u - act_u)^2;
        CNT(3,h) = CNT(3,h) + 1;

        SEm(4,h) = SEm(4,h) + (fm_dq - act_dq)^2;
        SEr(4,h) = SEr(4,h) + (fr_dq - act_dq)^2;
        SEa(4,h) = SEa(4,h) + (fa_dq - act_dq)^2;
        CNT(4,h) = CNT(4,h) + 1;
    end
end

RM = sqrt(SEm ./ max(CNT, 1));
RR = sqrt(SEr ./ max(CNT, 1));
RA = sqrt(SEa ./ max(CNT, 1));

%% ---- 5b. u_meas_rep sensitivity: rho_af=0 (isolate add-factor transient) ----
SEm0=zeros(1,Hmax); SEr0=zeros(1,Hmax); SEa0=zeros(1,Hmax); CNT0=zeros(1,Hmax);
for idx = 1:numel(t0set)
    t0 = t0set(idx);
    yc = D2(k_u, 1:t0)'; Xc=[ones(t0-1,1) yc(1:end-1)]; ba_u=Xc\yc(2:end);
    rw_u = D2(k_u, t0); ar_u = rw_u;
    yf = YP(:, t0); uvT = UV(:, t0);
    for h = 1:Hmax
        if t0+h > Tn, break; end
        % DELIBERATE literal: rho_af=0 sensitivity arm -- do NOT single-source.
        yf = T*yf + R*(0^h)*uvT;   % rho_af=0
        ar_u = ba_u(1) + ba_u(2)*ar_u;
        act_u = D2(k_u, t0+h);
        SEm0(h)=SEm0(h)+(yf(rUm)-act_u)^2; SEr0(h)=SEr0(h)+(rw_u-act_u)^2;
        SEa0(h)=SEa0(h)+(ar_u-act_u)^2; CNT0(h)=CNT0(h)+1;
    end
end
RM0=sqrt(SEm0./max(CNT0,1)); RR0=sqrt(SEr0./max(CNT0,1)); RA0=sqrt(SEa0./max(CNT0,1));

%% ---- 6. EPISODE REPLAY ----
% GFC: jump-off 2008Q3, horizon to 2009Q2
t_gfc_jo = qidx(2008,3); t_gfc_end = qidx(2009,2); H_gfc = t_gfc_end - t_gfc_jo;
yf_ep = YP(:, t_gfc_jo); uvT_ep = UV(:, t_gfc_jo);
gfc_mod_yhat = zeros(1,H_gfc); gfc_act_yhat = zeros(1,H_gfc);
gfc_mod_pi   = zeros(1,H_gfc); gfc_act_pi   = zeros(1,H_gfc);
gfc_mod_u    = zeros(1,H_gfc); gfc_act_u    = zeros(1,H_gfc);
for h = 1:H_gfc
    yf_ep = T*yf_ep + R*(rho_af^h)*uvT_ep;
    gfc_mod_yhat(h) = yf_ep(rY)*100;   gfc_act_yhat(h) = D2(k_yhat, t_gfc_jo+h)*100;
    gfc_mod_pi(h)   = yf_ep(rP);       gfc_act_pi(h)   = D2(k_pi,   t_gfc_jo+h);
    gfc_mod_u(h)    = yf_ep(rUm);      gfc_act_u(h)    = D2(k_u,    t_gfc_jo+h);
end

% COVID: jump-off 2020Q1, horizon to 2021Q2
t_cov_jo = qidx(2020,1); t_cov_end = qidx(2021,2); H_cov = t_cov_end - t_cov_jo;
yf_ep = YP(:, t_cov_jo); uvT_ep = UV(:, t_cov_jo);
cov_mod_yhat = zeros(1,H_cov); cov_act_yhat = zeros(1,H_cov);
cov_mod_pi   = zeros(1,H_cov); cov_act_pi   = zeros(1,H_cov);
cov_mod_u    = zeros(1,H_cov); cov_act_u    = zeros(1,H_cov);
for h = 1:H_cov
    yf_ep = T*yf_ep + R*(rho_af^h)*uvT_ep;
    cov_mod_yhat(h) = yf_ep(rY)*100;   cov_act_yhat(h) = D2(k_yhat, t_cov_jo+h)*100;
    cov_mod_pi(h)   = yf_ep(rP);       cov_act_pi(h)   = D2(k_pi,   t_cov_jo+h);
    cov_mod_u(h)    = yf_ep(rUm);      cov_act_u(h)    = D2(k_u,    t_cov_jo+h);
end

% Direction agreement helpers
dir_agree = @(mod_path, act_path) (sign(mod_path(end)-mod_path(1)) == sign(act_path(end)-act_path(1)));

%% ---- 7. WRITE REPORT ----
outfile = fullfile(OUTDIR, 'D26_oos_results.txt');
fid = fopen(outfile, 'w');
p = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

p('===================================================================');
p('  AU-PAC D26: PSEUDO-OUT-OF-SAMPLE FORECAST EVALUATION (2026-07-23)');
p('  S2 MIGRATION 2026-07-25 (register 4.7): u_meas_rep replaces u_gap as var 3 -- see below.');
p('===================================================================');
p('');
p('DESIGN');
p('------');
p('Model:       REGIME=0 (VAR backward), production forecast mode, 11-observable map');
p('             (forecast_obsmap.m ''production'').');
p('Data:        estimation_data.mat (%s-%s, %d obs), all four evaluated variables are D2', ...
  qlab(1), qlab(Tn), Tn);
p('             (data) rows; u_meas_rep = ABS 6202 A84423050A minus HP(lambda=1e5) NAIRU trend.');
p('Vintage:     Final (2026Q1); pseudo-OOS not true real-time (no per-origin data vintages).');
p('Jump-offs:   Annual Q4 of %d-%d (%d origins): %s', ...
  yr_range(1), yr_range(end), numel(t0set), ...
  strjoin(arrayfun(qlab, t0set, 'UniformOutput', false), ', '));
p('Horizons:    h = 1, 4, 8 quarters');
p('Add-factor:  rho_af = %.2f (production setting from run_forecast.m)', rho_af);
p('Benchmarks:  RW (random walk) and AR(1) (expanding-window re-fit at each origin)');
p('u_star_ss:   %.1f pp (model NAIRU parameter; NOT used to build the u_meas_rep observable --', u_ss);
p('             that uses the time-varying HP(1e5) trend; see forecast_backtest_mh.m for a');
p('             constant-NAIRU sensitivity check).');
p('');
p('VARIABLE NOTES');
p('--------------');
p('(1) yhat_au:    output gap (pp) -- EXTERNAL; in estimation_data.mat; IS curve E-SAT output');
p('(2) pi_au:      CPI inflation (pp q/q) -- EXTERNAL; in estimation_data.mat');
p('(3) u_meas_rep: unemployment gap (pp) -- EXTERNAL since 2026-07-25 (S2 migration). Model,');
p('    RW and AR(1) are ALL now built against the ABS 6202 A84423050A -derived data row; the');
p('    controlling shock is eps_u_meas (2026-07-28 measurement-shock fix; was eps_n_nm at');
p('    contemporaneous loading -64.4). eps_u_meas loads EXACTLY 1 on u_meas_rep and 0 on every');
p('    other endogenous variable -- u_meas_rep is a pure leaf -- so it has zero impact on the other'); %#ok<*NASGU>
p('    ten observables). This RETIRES the pre-2026-07-25 u_gap column, which benchmarked the');
p('    model against its own free-drifting state (see WARNING retained below for audit trail).');
p('(4) dln_Q:      GDP growth (avg %% q/q over h) -- INTERNAL consistency check only.');
p('    dln_Q is NOT a varobs. Both model and benchmarks derive from the replay ln_Q path,');
p('    so this tests state-projection consistency, not external forecast quality.');
p('');
p('===== RMSE TABLE =====');
p('');
p('Ratio < 1 = model beats benchmark. N = (origin,horizon) pairs evaluated.');
p('');
p('%-20s | h | N  | RMSE_model | m/RW  | m/AR1', 'variable');
p('--------------------|---|----|------------|-------|------');
vshort = {'yhat_au(pp)', 'pi_au(%q/q)', 'u_meas_rep(pp)', 'dln_Q(%q/q,int)'};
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
p('RMSE UNITS: yhat_au pp; pi_au %% q/q; u_meas_rep pp (ABS 6202 SA rate minus HP(1e5) NAIRU); dln_Q avg %% q/q.');
p('NOTE: u_meas_rep m/RW and m/AR are now VALID external-skill ratios (RW/AR built from data,');
p('NOT model state) -- report them honestly whichever way they fall (see table + sensitivity).');
p('NOTE: dln_Q is an internal consistency metric (actual=replay path); m/RW and m/AR meaningful');
p('as internal-consistency ratios only, not external forecast skill.');
p('');
p('===== u_meas_rep SENSITIVITY: rho_af=0 (add-factor transient removed) =====');
p('Isolates pure model dynamics from the rho_af^h*uT add-factor decay. 2026-07-28 MEASUREMENT-');
p('SHOCK FIX: the controlling shock is eps_u_meas (a leaf), so the replay no longer drives');
p('eps_n_nm to ~19x its declared stderr (it is now exactly 0). SIGN REVERSAL vs the pre-fix');
p('reading: with the dedicated measurement residual the persistent add-factor is CARRYING the');
p('unemployment forecast, so every rho_af=0 cell below is much WORSE than the production');
p('rho_af=0.90 table above -- read the production table, not this arm, for skill.');
p('h | N | RMSE_model | m/RW  | m/AR1');
p('--|---|------------|-------|------');
for h = Hset
    if CNT0(h) == 0, continue; end
    p('%d | %d | %9.4f  | %5.2f | %5.2f', h, CNT0(h), RM0(h), RM0(h)/max(RR0(h),1e-12), RM0(h)/max(RA0(h),1e-12));
end
p('');

p('AUDIT TRAIL (superseded 2026-07-23 finding, retained for record):');
p('  Prior to the 2026-07-25 S2 migration, var 3 was the model LATENT STATE u_gap, and its RW/AR');
p('  benchmarks were built from that SAME model-replay path (YP(rU,1:t0)), not from ABS data.');
p('  That made the ratios structurally invalid (RMSE_model 7.52pp at h=1; the old m/RW=0.12 at');
p('  h=8 reflected a catastrophically wrong benchmark, not model skill). The fix scoped in');
p('  register item 4.7 and executed here replaces u_gap with u_meas_rep (ABS-data-controlled)');
p('  and rebuilds RW/AR from the data row. See research/model_build/ll_production/stages012_2026-07-25/S2_design_u_gap_oos.md.');
p('');

% Overall skill summary: all four vars, now that u_meas_rep is externally valid.
% dln_Q (v=4) is still excluded from the skill count -- it is internal-consistency only.
nbeat_rw = 0; nbeat_ar = 0; ntot = 0;
for v = 1:3   % vars 1 (yhat_au), 2 (pi_au), 3 (u_meas_rep) -- all externally valid post-S2
    for h = Hset
        if CNT(v,h) == 0, continue; end
        ntot = ntot + 1;
        nbeat_rw = nbeat_rw + (RM(v,h) < RR(v,h));
        nbeat_ar = nbeat_ar + (RM(v,h) < RA(v,h));
    end
end
p('SUMMARY (valid external vars: yhat_au, pi_au, u_meas_rep): model beats RW in %d/%d cells, AR(1) in %d/%d.', ...
  nbeat_rw, ntot, nbeat_ar, ntot);
p('  [u_meas_rep now included per the 2026-07-25 S2 migration -- see design doc and audit trail above]');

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
p('  yhat_au (pp):      actual: [%s]', sprintf('%6.2f ', gfc_act_yhat));
p('                     model:  [%s]', sprintf('%6.2f ', gfc_mod_yhat));
p('  pi_au (%% q/q):     actual: [%s]', sprintf('%6.2f ', gfc_act_pi));
p('                     model:  [%s]', sprintf('%6.2f ', gfc_mod_pi));
p('  u_meas_rep (pp):   actual: [%s]', sprintf('%6.2f ', gfc_act_u));
p('                     model:  [%s]', sprintf('%6.2f ', gfc_mod_u));
p('  Direction: yhat_au=%s; pi_au=%s; u_meas_rep=%s', ...
  yn(dir_agree(gfc_mod_yhat, gfc_act_yhat)), ...
  yn(dir_agree(gfc_mod_pi,   gfc_act_pi)), ...
  yn(dir_agree(gfc_mod_u,    gfc_act_u)));
p('');
p('--- COVID WINDOW: jump-off %s, forecast to %s (%d quarters ahead) ---', ...
  qlab(t_cov_jo), qlab(t_cov_end), H_cov);
p('Context: sharp V-shaped contraction; GDP -7%% in 2020Q2; u-rate peaked ~7.4%% mid-2020;');
p('  CPI briefly negative then rebounded; fiscal/monetary stimulus extremely large.');
p('  yhat_au (pp):      actual: [%s]', sprintf('%6.2f ', cov_act_yhat));
p('                     model:  [%s]', sprintf('%6.2f ', cov_mod_yhat));
p('  pi_au (%% q/q):     actual: [%s]', sprintf('%6.2f ', cov_act_pi));
p('                     model:  [%s]', sprintf('%6.2f ', cov_mod_pi));
p('  u_meas_rep (pp):   actual: [%s]', sprintf('%6.2f ', cov_act_u));
p('                     model:  [%s]', sprintf('%6.2f ', cov_mod_u));
p('  Direction: yhat_au=%s; pi_au=%s; u_meas_rep=%s', ...
  yn(dir_agree(cov_mod_yhat, cov_act_yhat)), ...
  yn(dir_agree(cov_mod_pi,   cov_act_pi)), ...
  yn(dir_agree(cov_mod_u,    cov_act_u)));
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
p('True real-time OOS requires per-origin data vintages (GDP/CPI/u-rate revisions). These are');
p('not held in this repo. Final-vintage evaluation conflates model forecast error with data');
p('revision error. The bias is largest for yhat_au (HP-filter output gap; endpoint revisions');
p('are large) and small for pi_au (ABS 6401 CPI has limited revisions); u_meas_rep additionally');
p('carries a full-sample (non-recursive) HP(1e5) NAIRU trend, the same pseudo-real-time');
p('convention already used for yhat_au and dy_bar_gap. This is standard practice for structural');
p('models (ECB-BASE, MARTIN do the same) but should be noted when comparing RMSE to DSGE');
p('benchmarks built on real-time data.');
p('');
p('Annual (Q4) jump-offs (8 origins) vs quarterly origins (36, forecast_backtest_mh.m):');
p('  Annual scheme avoids within-year serial correlation in RMSE counts; quarterly scheme');
p('  gives tighter RMSE bands. Both use fixed model coefficients (no per-origin re-estimation),');
p('  and both are now on the same 11-observable production map (S2 migration).');
p('');
p('===== CROSS-REFERENCE TO PRIOR RESULTS =====');
p('');
p('See archive/results_forecast_eval_mh.txt (36 quarterly origins 2015Q1-2023Q4) for the');
p('companion quarterly-origin scheme, regenerated the same day under the same 11-observable');
p('production map, including the legacy10-vs-production comparability block for the four');
p('vars common to both harnesses (pi_au, yhat_au, i_au, dln_c) and the u_meas_rep sensitivity');
p('blocks (rho_af=0, constant-NAIRU). Numbers are NOT reproduced here to avoid a second place');
p('for them to go stale -- see research/model_build/ll_production/stages012_2026-07-25/S2_results.md for the full');
p('old-vs-new reconciliation across both harnesses.');
p('');
p('D26 extends coverage to: annual jump-off scheme (2015-2022 Q4), and GFC/COVID episode');
p('replay notes; u_meas_rep (formerly u_gap) is now shared with the quarterly harness as an');
p('externally-benchmarked variable rather than D26-specific internal state.');
p('');
p('===================================================================');
fclose(fid);
fprintf('\nWrote: %s\n', outfile);

%% ---- local helper ----
function s = yn(b)
    if b; s = 'YES'; else; s = 'NO '; end
end
