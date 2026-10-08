%% estimate_trade_imports_dl_precovid.m — PRE-COVID robustness variant (deep-review M7.4)
%
% IDENTICAL to estimate_trade_imports_dl.m (the PRODUCTION dl imports
% estimator behind au_pac.mod b0_m_ne/b1_m_ne) except that the import series
% is cut at 2019Q4 before both Engle-Granger steps, so the cointegrating
% regression AND the ECM run on the pre-COVID sample only (the production
% script runs through 2020-21 with no COVID treatment). Also writes
% results_imports_dl_precovid.{mat,txt} (the production script prints to
% stdout only). Do not use these coefficients in au_pac.mod — they are a
% robustness column for report_precovid_robustness.m.

clc;
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
projectdir = auspac_paths('root');
addpath(fullfile(projectdir, 'data', 'pac_helpers'));

D = load(fullfile(projectdir, 'data', 'trade_price_data.mat'));
E = load(fullfile(projectdir, 'archive', 'estimation_data.mat'));
M = load(fullfile(projectdir, 'archive', 'estimation_meta.mat'));

% wp1044 iad weights (from au_pac.mod lines 819-823)
w_iad_ne_c  = 0.193;
w_iad_ne_ib = 0.276;
w_iad_ne_ih = 0.161;
w_iad_ne_g  = 0.106;
w_iad_ne_x  = 0.337;

%% Align series — use vol_dates as master
qkey = @(d) year(d)*10 + ceil(month(d)/3);
master_dates = D.vol_dates;
T = numel(master_dates);
mk = qkey(master_dates);

dln_m = D.dln_m;
dln_x = D.dln_x;
dln_g = D.dln_g;
ln_m  = log(D.m_vol);

% === PRE-COVID SAMPLE CUT (the ONLY substantive change vs production) =======
covid_cutoff = datetime(2019, 12, 31);
precut = master_dates > covid_cutoff;
dln_m(precut) = NaN;
ln_m(precut)  = NaN;
fprintf('PRE-COVID variant: sample cut at 2019Q4 (%d of %d quarters dropped)\n', ...
        sum(precut), T);
% ============================================================================

% est_data dln_c, dln_ib
est_start = M.meta.sample_start;
n_est     = numel(E.dln_c);
est_dates = est_start + calquarters(0:n_est-1);
ek = qkey(est_dates);

dln_c_full  = NaN(T,1);
dln_ib_full = NaN(T,1);
for t=1:T
    ix = find(ek==mk(t), 1);
    if ~isempty(ix)
        dln_c_full(t)  = E.dln_c(ix);
        dln_ib_full(t) = E.dln_ib(ix);
    end
end

% dln_ih: SA Private GFCF Dwellings-Total (A2304098T). Sourced from the model-data CSV
% (single source of truth) via get_series -- byte-identical to the raw abs_5206_vol.xlsx read.
addpath(fullfile(projectdir,'data'));
addpath(fullfile(projectdir,'data','pac_blocks','matlab_io'));
[ih_dates_full, ih_lvl_raw] = get_series('A2304098T');
if iscell(ih_lvl_raw)
    ih_lvl = NaN(numel(ih_lvl_raw),1);
    for i=1:numel(ih_lvl_raw)
        v=ih_lvl_raw{i}; if isnumeric(v),ih_lvl(i)=v; elseif ischar(v)||isstring(v), ih_lvl(i)=str2double(v); end
    end
else
    ih_lvl = ih_lvl_raw;
end
mask = ~isnan(ih_lvl);
dln_ih_aligned = NaN(T,1);
% Use the same accumulated approach: index by vol_dates (same order)
ix_in_vol = find(~isnan(D.x_vol));
dln_ih_arr = [NaN; diff(log(ih_lvl(mask)))*100];
% Recover positions in full master
if iscell(ih_dates_full)
    dt = NaT(numel(ih_dates_full),1);
    for i=1:numel(ih_dates_full), v=ih_dates_full{i}; if ischar(v)||isstring(v), dt(i)=datetime(v); elseif isdatetime(v), dt(i)=v; end; end
    ih_dates_full = dt;
end
ih_dates_valid = ih_dates_full(mask);
ihk = qkey(ih_dates_valid);
for t=1:T
    ix = find(ihk==mk(t), 1);
    if ~isempty(ix), dln_ih_aligned(t) = dln_ih_arr(ix); end
end

%% Compute iad_data
iad_data = w_iad_ne_c * dln_c_full + w_iad_ne_ib * dln_ib_full + ...
           w_iad_ne_ih * dln_ih_aligned + w_iad_ne_g * dln_g + ...
           w_iad_ne_x * dln_x;

%% Compute ln_d_iad (cumulative) — required for the LR target
% Construction: ln_d_iad starts at 0 at first valid obs, accumulates iad_data
ln_d_iad = NaN(T,1);
first_valid = find(~isnan(iad_data),1);
if ~isempty(first_valid)
    ln_d_iad(first_valid) = 0;
    for t=first_valid+1:T
        if ~isnan(iad_data(t))
            ln_d_iad(t) = ln_d_iad(t-1) + iad_data(t)/100;  % iad in %, convert to log
        else
            ln_d_iad(t) = ln_d_iad(t-1);
        end
    end
end


% s_gap aligned
twi_k = qkey(D.q_twi_dates);
s_gap_full = NaN(T,1);
for t=1:T
    ix = find(twi_k==mk(t),1);
    if ~isempty(ix), s_gap_full(t) = D.s_gap_proxy(ix); end
end

%% === dl RE-ESTIMATION: two-step Engle-Granger, unit demand elasticity imposed ========
% Same recipe as production estimate_trade_imports_dl.m (see its header):
% theory cointegrating vector with income elasticity IMPOSED at 1.0 +
% deterministic penetration trend; step 2 estimates the ECM speed on z(-1).
lag1 = @(x) [NaN; x(1:end-1)];
tt   = (1:T)';                                   % deterministic trend (quarters)
penratio = (ln_m - ln_d_iad) * 100;              % import/demand log ratio, % scale (unit elasticity)

% mining-boom slope ramp (iron-ore/LNG, 2004-2014) for an optional break in step 1
boom = zeros(T,1);
for t=1:T
    yr = year(master_dates(t)) + (quarter(master_dates(t))-1)/4;
    boom(t) = max(0, min(1, (yr-2004)/(2014-2004)));
end

res = struct();   % collect per-spec results for the results files
fprintf('\n========= dl imports re-estimation, PRE-COVID sample <=2019Q4 (beta_m_ne IMPOSED = 1.0, two-step EG) =========\n');
for sp = 1:2
    if sp==1
        X1 = [ones(T,1), tt, s_gap_full];          c1 = {'const','trend','s_gap'};  nm='trend only';
    else
        X1 = [ones(T,1), tt, s_gap_full, boom];    c1 = {'const','trend','s_gap','boom'}; nm='trend + mining-boom';
    end
    v1 = ~any(isnan([X1, penratio]),2);
    [b1c,~,t1,R1,~,N1] = ols_with_se(X1(v1,:), penratio(v1));
    fprintf('\n--- STEP 1 (levels, %s; N=%d, R^2=%.3f) : (ln_m - ln_d_iad)*100 ---\n', nm, N1, R1);
    for k=1:numel(c1), fprintf('  %-10s %+10.4f (t=%+.2f)\n', c1{k}, b1c(k), t1(k)); end
    gamma_est = b1c(3);                            % coef on s_gap = gamma (level)
    % build residual z over full T
    z = NaN(T,1); z(v1) = penratio(v1) - X1(v1,:)*b1c;
    % STEP 2: ECM speed on z(-1)
    y2 = dln_m - iad_data;
    X2 = [ones(T,1), lag1(z), lag1(dln_m)];
    v2 = ~any(isnan([X2, y2]),2);
    [b2,~,t2,R2,~,N2] = ols_with_se(X2(v2,:), y2(v2));
    b0 = -b2(2); b1 = b2(3);
    fprintf('  STEP 2 (ECM; N=%d, R^2=%.3f): z(-1) coef %+0.4f (t=%+.2f) ; dln_m(-1) %+0.4f (t=%+.2f)\n', ...
            N2, R2, b2(2), t2(2), b2(3), t2(3));
    fprintf('  => b0_m_ne(speed)=%+.4f (t=%+.2f) ; gamma_m_ne=%+.3f ; b1_m_ne=%+.4f ; penetration delta=%+.4f%%/q\n', ...
            b0, t2(2), gamma_est, b1, b1c(2));
    res(sp).spec = nm; res(sp).N1 = N1; res(sp).R1 = R1; res(sp).step1_coefs = b1c; res(sp).step1_t = t1;
    res(sp).N2 = N2; res(sp).R2 = R2; res(sp).b0_m_ne = b0; res(sp).t_b0 = t2(2);
    res(sp).b1_m_ne = b1; res(sp).t_b1 = t2(3); res(sp).gamma_est = gamma_est; res(sp).delta = b1c(2);
end

%% Save (the production script prints only; the robustness variant persists)
out.res = res;
out.sample_note = 'PRE-COVID robustness variant: dln_m/ln_m cut at 2019Q4 (M7.4); trend-only spec (sp=1) is the adopted one';
save(fullfile(projectdir, 'data', 'pac_blocks', 'results_imports_dl_precovid.mat'), '-struct', 'out');

fid = fopen(fullfile(projectdir, 'data', 'pac_blocks', 'results_imports_dl_precovid.txt'), 'w');
fprintf(fid, 'dl imports re-estimation — PRE-COVID sample (<=2019Q4, M7.4 robustness)\n');
fprintf(fid, 'Generated %s by estimate_trade_imports_dl_precovid.m (two-step Engle-Granger, beta_m_ne IMPOSED = 1.0)\n\n', datetime('now'));
for sp = 1:2
    fprintf(fid, 'STEP 1 (levels, %s; N=%d, R^2=%.3f): trend %+0.4f (t=%+.2f) ; s_gap %+0.4f (t=%+.2f)\n', ...
            res(sp).spec, res(sp).N1, res(sp).R1, res(sp).step1_coefs(2), res(sp).step1_t(2), ...
            res(sp).step1_coefs(3), res(sp).step1_t(3));
    fprintf(fid, 'STEP 2 (ECM; N=%d, R^2=%.3f): b0_m_ne=%+.4f (t=%+.2f) ; b1_m_ne=%+.4f (t=%+.2f)\n\n', ...
            res(sp).N2, res(sp).R2, res(sp).b0_m_ne, res(sp).t_b0, res(sp).b1_m_ne, res(sp).t_b1);
end
fprintf(fid, 'Adopted spec = trend only (as in production). gamma_m_ne stays CALIBRATED (-0.40): the\n');
fprintf(fid, 'level s_gap coefficient is wrong-signed on AU data in both samples (calibrate where data fails).\n');
fclose(fid);
fprintf('\nWrote results_imports_dl_precovid.mat + .txt\n');
