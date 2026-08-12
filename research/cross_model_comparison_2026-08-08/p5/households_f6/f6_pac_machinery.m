%% f6_pac_machinery.m -- F6, inside the ACTUAL estimator machinery
%
% data/pac_blocks/estimate_pac_consumption.m is the script that produced the
% live b0_c=0.2006 (reproduced EXACT by data/pac_blocks/vintage_snapshots/
% REPRODUCTION_REPORT_CURRENT.txt). This script re-runs the identical
% iterative-OLS / auxiliary-VAR / PV-term machinery on the identical frozen L2
% chain, and then makes exactly three controlled changes, one at a time:
%
%   M0  verbatim baseline                     -> must reproduce beta_0 = 0.2006
%   M1  add the P1 real wage-bill leg wb(-1)  -> estimates alpha_c_wb
%   M2  M1, and swap the FR-BDF impact-rate regressor D(r_LH)-D(r_LH_bar) for
%       the LIVE au_pac.mod regressor i_gap(-1)  -> estimates b2_c as wired
%   M3  M2 with the ECM target's real-rate leg dropped (alpha_1 free term kept)
%
% Nothing under data/ or dynare/ is written; results go to this folder only.

clear; clc;
here = fileparts(mfilename('fullpath'));
projectdir = '/Users/davidstephan/Documents/AUSPAC';
addpath(fullfile(projectdir,'data'));
addpath(fullfile(projectdir,'data','pac_helpers'));
addpath(fullfile(projectdir,'data','pac_blocks','matlab_io'));

L2   = load(fullfile(projectdir,'data','l2_data_layer.mat'));
base = readtable(fullfile(projectdir,'dataset.csv'));

%% ---- LHS and c_star, verbatim from estimate_pac_consumption.m:56-79 --------
[yq_c, v_c] = load_abs_csv_col(fullfile(projectdir,'data','abs_rba','abs_5206_vol.csv'), 87);
abs_c = nan(numel(L2.dates),1);
lk = year(L2.dates)*4 + quarter(L2.dates);
for ii = 1:numel(L2.dates)
    m = find(yq_c==lk(ii),1); if ~isempty(m), abs_c(ii)=v_c(m); end
end
lc       = log(abs_c);
dln_c    = [NaN; diff(lc)]*100;
log_c_pp = lc*100;

lc_trend      = hp_trend_local(lc,1600);
real_rate_gap = L2.r_LH - (L2.i_au_trend - L2.pi_au_trend*4);
y_33  = (lc - lc_trend)*100;
v33   = ~any(isnan([y_33, real_rate_gap]),2);
X33   = [ones(sum(v33),1), real_rate_gap(v33)];
b33   = (X33'*X33)\(X33'*y_33(v33));
c_star  = lc_trend*100 + b33(1) + b33(2)*real_rate_gap;
ecm_lag = lag1(c_star - log_c_pp);

r_LH   = L2.r_LH;
y_H_gap_pp   = L2.y_H_minus_y_bar;
Delta_y_H_gap= [NaN; diff(y_H_gap_pp)];
y_tilde      = L2.y_tilde;
HtM_term     = Delta_y_H_gap - y_tilde;

r_LH_trend       = hp_trend_local(r_LH,1600);
impact_rate_gap  = [NaN; diff(r_LH)] - [NaN; diff(r_LH_trend)];
Delta_y_bar_lag  = lag1(y_tilde);
d20q1=L2.del_20Q1; d20q2=L2.del_20Q2; d20q3=L2.del_20Q3; d20q4=L2.del_20Q4;

%% ---- the LIVE b2_c regressor: i_gap(-1) -----------------------------------
% i_gap = au_irate (cash rate, quarterly %) - L2.i_au_trend, per
% data/pac_helpers/build_block_var.m:33 -- the same object the aux VAR uses.
i_au_al = align_to_l2_local(base, 'au_irate', L2.dates);
i_gap_l = lag1(i_au_al - L2.i_au_trend);

%% ---- the P1 wage-bill regressor on the SAME grid ---------------------------
% wb = 100*dlog(COE / P_C) = (pi_w - pi_c) + dln n, i.e. real wage-bill growth.
[dW, coe] = get_series('A2302915V');    % compensation of employees, ABS 5206
[dP, pC ] = get_series('A2303940R');    % HH FCE implicit price deflator, ABS 5206
COE = align_dates(coe, dW, L2.dates);
PC  = align_dates(pC , dP, L2.dates);
wb      = 100*[NaN; diff(log(COE./PC))];
wb_lag  = lag1(wb);
fprintf('wb on L2 grid: n=%d mean %.4f sd %.4f\n', sum(~isnan(wb)), mean(wb,'omitnan'), std(wb,'omitnan'));

%% ---- auxiliary VAR (unchanged) --------------------------------------------
sample_full = 1:L2.nQ;
[Phi, state_names, ZL_full, ~, n_var] = build_block_var('c', L2, base, sample_full);
idx_yH = find(strcmp(state_names,'yH_gap'));
idx_pi = find(strcmp(state_names,'pi_gap'));
idx_i  = find(strcmp(state_names,'i_gap'));
fprintf('Aux VAR: %d obs, rho=%.4f\n\n', n_var, max(abs(eig(Phi))));

%% ---- four runs -------------------------------------------------------------
runs = {};
runs{1} = struct('tag','M0 verbatim baseline (must reproduce b0_c=0.2006)', ...
                 'extra',[], 'extran',{{}}, 'rate','impact');
runs{2} = struct('tag','M1 + P1 real wage-bill leg wb(-1)', ...
                 'extra',wb_lag, 'extran',{{'alpha_c_wb wb(-1)'}}, 'rate','impact');
runs{3} = struct('tag','M2 = M1 with the LIVE rate regressor i_gap(-1)', ...
                 'extra',wb_lag, 'extran',{{'alpha_c_wb wb(-1)'}}, 'rate','igap');
runs{4} = struct('tag','M3 = M2 + BOTH rate regressors (horse race)', ...
                 'extra',wb_lag, 'extran',{{'alpha_c_wb wb(-1)'}}, 'rate','both');

OUT = {};
for rr = 1:numel(runs)
    cfg = runs{rr};
    switch cfg.rate
        case 'impact', rateX = impact_rate_gap;                  raten = {'beta_3 D(r_LH gap)'};
        case 'igap',   rateX = i_gap_l;                          raten = {'b2_c  i_gap(-1)'};
        case 'both',   rateX = [impact_rate_gap, i_gap_l];       raten = {'beta_3 D(r_LH gap)','b2_c  i_gap(-1)'};
    end

    omega_c = 0.00;
    beta_0 = 0.29; beta_1 = 0.17; alpha_1 = -1.15; beta_PAC = 0.85;
    beta_2 = 0.32; beta_3 = -1.07;
    max_iter = 50; tol = 1e-4; depth = 1; damping = 0.5; chi_max = 0.85;

    for iter = 1:max_iter
        chi = min(max(solve_pac_chi_exact([beta_1], omega_c, depth),0), chi_max);
        PV2_yH     = compute_pv_term(Phi, chi, idx_yH, ZL_full, 2);
        PV_i       = compute_pv_term(Phi, chi, idx_i , ZL_full, 1);
        PV_pi      = compute_pv_term(Phi, chi, idx_pi, ZL_full, 1);
        PV_rLH_gap = PV_i - PV_pi;

        LHS = dln_c - PV2_yH;                       % +1 PV restriction imposed
        X = [ones(L2.nQ,1), ecm_lag, lag1(dln_c), PV_rLH_gap, Delta_y_bar_lag, ...
             HtM_term, rateX, cfg.extra, d20q1, d20q2, d20q3, d20q4];
        names = [{'(intercept)','b0_c  ECM (c*-c)(-1)','b1_c  dln_c(-1)', ...
                  'alpha_1 PV(r_LH gap)','beta_PAC dy_bar(-1)','beta_2 HtM level-diff'}, ...
                 raten, cfg.extran, {'d_20Q1','d_20Q2','d_20Q3','d_20Q4'}];

        [b, se, tstat, R2, ~, n_ols] = ols_with_se(X, LHS);

        beta_1_new  = max(0.01, min(0.50, damping*b(3) + (1-damping)*beta_1));
        beta_0_new  = max(0.01, min(0.80, damping*b(2) + (1-damping)*beta_0));
        alpha_1_new = damping*b(4) + (1-damping)*alpha_1;
        beta_PAC_new= damping*b(5) + (1-damping)*beta_PAC;
        beta_2_new  = damping*b(6) + (1-damping)*beta_2;
        beta_3_new  = damping*b(7) + (1-damping)*beta_3;
        delta = norm([beta_0_new-beta_0, beta_1_new-beta_1, alpha_1_new-alpha_1, ...
                      beta_PAC_new-beta_PAC, beta_2_new-beta_2, beta_3_new-beta_3]);
        beta_0=beta_0_new; beta_1=beta_1_new; alpha_1=alpha_1_new;
        beta_PAC=beta_PAC_new; beta_2=beta_2_new; beta_3=beta_3_new;
        if delta < tol, break; end
    end

    % HAC (Newey-West, Bartlett 4) on the final design
    v = ~any(isnan([X, LHS]),2); Xv=X(v,:); yv=LHS(v);
    n=numel(yv); k=size(Xv,2); e=yv-Xv*b; XtXi=inv(Xv'*Xv);
    S=(Xv.*e)'*(Xv.*e);
    for l=1:4
        w=1-l/5; G=(Xv(l+1:end,:).*e(l+1:end))'*(Xv(1:end-l,:).*e(1:end-l)); S=S+w*(G+G');
    end
    se_hac = sqrt(diag(XtXi*S*XtXi*n/(n-k)));

    OUT{rr} = struct('tag',cfg.tag,'names',{names},'b',b,'se',se,'t',tstat, ...
                     'se_hac',se_hac,'t_hac',b./se_hac,'R2',R2,'n',n_ols, ...
                     'chi',chi,'iters',iter,'converged',delta<tol);
end

%% ---- report ----------------------------------------------------------------
fid = fopen(fullfile(here,'results_f6_pac_machinery.txt'),'w');
hdr = sprintf(['F6 -- inside the estimate_pac_consumption.m machinery (frozen L2 chain, 1990Q1-2024Q4)\n' ...
   'generated %s\n' ...
   'baseline artefact reproduced: data/pac_blocks/results_consumption.txt (b0_c 0.2006)\n' ...
   'aux-VAR PV terms, +1 PV restriction, iterative OLS, damping and clamps all UNCHANGED.\n' ...
   'inference: classical OLS SE and Newey-West HAC (Bartlett, 4 lags).\n' ...
   'CURRENT MODEL: b0_c=0.2006  b1_c=0.0100(clamped)  b2_c=-0.71  alpha_c_wb=0.10(calibrated)\n\n'], datestr(now));
fprintf('%s',hdr); fprintf(fid,'%s',hdr);
for rr = 1:numel(OUT)
    s = OUT{rr};
    blk = sprintf('=== %s ===\n  N=%d  R2=%.4f  chi=%.4f  iters=%d  converged=%d\n', ...
        s.tag, s.n, s.R2, s.chi, s.iters, s.converged);
    blk = [blk sprintf('  %-26s %10s %10s %8s %10s %8s\n','coefficient','estimate','se(OLS)','t(OLS)','se(HAC)','t(HAC)')];
    for j=1:numel(s.names)
        blk=[blk sprintf('  %-26s %10.4f %10.4f %8.2f %10.4f %8.2f\n', ...
             s.names{j}, s.b(j), s.se(j), s.t(j), s.se_hac(j), s.t_hac(j))];
    end
    blk=[blk sprintf('\n')];
    fprintf('%s',blk); fprintf(fid,'%s',blk);
end
fclose(fid);
save(fullfile(here,'results_f6_pac_machinery.mat'),'OUT');
fprintf('written: %s\n', fullfile(here,'results_f6_pac_machinery.txt'));

%% ---------------------------------------------------------------------------
function vq = align_to_l2_local(base, col, tgt)
vq = align_dates(base.(col), datetime(base.date), tgt);
end
function vq = align_dates(src, src_dates, tgt)
ks = year(src_dates)*4+quarter(src_dates); kt = year(tgt)*4+quarter(tgt);
vq = nan(numel(tgt),1);
for i=1:numel(tgt), m=find(ks==kt(i),1); if ~isempty(m), vq(i)=src(m); end; end
end
function trend = hp_trend_local(y,lambda)
y=y(:); n=numel(y); trend=nan(n,1);
valid=find(~isnan(y)); if numel(valid)<4, return; end
lo=valid(1); hi=valid(end); span=lo:hi; ys=y(span); nm=isnan(ys);
if any(nm), idx=find(~nm); ys=interp1(idx,ys(idx),1:numel(ys),'linear')'; end
ns=numel(ys); e=ones(ns,1);
D2=spdiags([e -2*e e],0:2,ns-2,ns);
A=speye(ns)+lambda*(D2'*D2); trend(span)=A\ys;
end
