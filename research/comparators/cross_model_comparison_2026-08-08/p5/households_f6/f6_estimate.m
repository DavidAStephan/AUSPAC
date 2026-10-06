%% f6_estimate.m -- F6 re-estimation of the AUSPAC consumption PAC short run
%
% Question set (research/comparators/cross_model_comparison_2026-08-08/households.md F6):
%   (a) is the EC speed b0_c (0.2006) stable / higher on the current vintage?
%   (b) is the SR rate coefficient b2_c genuinely -0.71 on AU data, or weakly
%       identified? (the -0.71 equals the FR-BDF wp736 vintage beta_3)
%   (c) can alpha_c_wb (P1 real wage-bill growth leg, calibrated 0.10) be
%       estimated?
%
% LIVE equation being estimated (au_pac.mod:2181), in pp-on-pp space:
%   dln_c = b0_c*ecm(-1) + b1_c*dln_c(-1) + b2_c*i_gap(-1) + b3_c*yhat_au
%           + b_HtM*(wt_H_real_gap - yhat_au) + kappa_c_gn*dy_bar(-1)
%           + alpha_c_wb*wb(-1) + dummies
% Unit note: the live equation carries b2_c*(i_gap/100) and
% alpha_c_wb*((pi_w-pi_c)/100 + dln n) with LHS in FRACTION. Multiplying both
% sides by 100 gives LHS in pp and the same coefficients on pp regressors, so
% every estimate below is directly comparable with the .mod display value.
%
% Inference: Newey-West HAC (Bartlett, 4 lags) alongside classical OLS SEs.
% Nothing is written back to the model; no file outside this folder is touched.

clear; clc;
here = fileparts(mfilename('fullpath'));
addpath(here);
D = f6_data();

L  = @(x) [NaN; x(1:end-1)];
one = ones(D.nQ,1);

ecm_l  = L(D.ecm);
dc_l   = L(D.dln_c);
ig_l   = L(D.i_gap);
dyb_l  = L(D.dy_bar);
wb_l   = L(D.wb);
drl_l  = L(D.d_r_LH_gap);
dum    = [D.d20q1, D.d20q2, D.d20q3, D.d20q4];
dumn   = {'d_20Q1','d_20Q2','d_20Q3','d_20Q4'};

y = D.dln_c;

% sample masks
full_s  = true(D.nQ,1);
pre_s   = D.dates <= datetime(2019,10,1);
froz_s  = D.dates <= datetime(2024,10,1);   % the vintage the current calibration was fitted on

R = {};   % results accumulator

R{end+1} = runspec('S1  live-form, no wage-bill leg', y, ...
    {one,'(intercept)'; ecm_l,'b0_c  ECM (c*-c)(-1)'; dc_l,'b1_c  dln_c(-1)'; ...
     ig_l,'b2_c  i_gap(-1)'; D.yhat_au,'b3_c  yhat_au'; D.HtM_leg,'b_HtM (wtH_gap-yhat)'; ...
     dyb_l,'kappa_c_gn dy_bar(-1)'}, dum, dumn, full_s, D);

R{end+1} = runspec('S2  live-form + alpha_c_wb wb(-1)   [PRIMARY]', y, ...
    {one,'(intercept)'; ecm_l,'b0_c  ECM (c*-c)(-1)'; dc_l,'b1_c  dln_c(-1)'; ...
     ig_l,'b2_c  i_gap(-1)'; D.yhat_au,'b3_c  yhat_au'; D.HtM_leg,'b_HtM (wtH_gap-yhat)'; ...
     dyb_l,'kappa_c_gn dy_bar(-1)'; wb_l,'alpha_c_wb wb(-1)'}, dum, dumn, full_s, D);

R{end+1} = runspec('S3  as S2 but contemporaneous wb', y, ...
    {one,'(intercept)'; ecm_l,'b0_c  ECM (c*-c)(-1)'; dc_l,'b1_c  dln_c(-1)'; ...
     ig_l,'b2_c  i_gap(-1)'; D.yhat_au,'b3_c  yhat_au'; D.HtM_leg,'b_HtM (wtH_gap-yhat)'; ...
     dyb_l,'kappa_c_gn dy_bar(-1)'; D.wb,'alpha_c_wb wb(0)'}, dum, dumn, full_s, D);

R{end+1} = runspec('S4  FR-BDF rate regressor: D(r_LH gap)(-1) replaces i_gap(-1)', y, ...
    {one,'(intercept)'; ecm_l,'b0_c  ECM (c*-c)(-1)'; dc_l,'b1_c  dln_c(-1)'; ...
     drl_l,'beta_3  D(r_LH gap)(-1)'; D.yhat_au,'b3_c  yhat_au'; D.HtM_leg,'b_HtM (wtH_gap-yhat)'; ...
     dyb_l,'kappa_c_gn dy_bar(-1)'; wb_l,'alpha_c_wb wb(-1)'}, dum, dumn, full_s, D);

R{end+1} = runspec('S5  horse race: i_gap(-1) AND D(r_LH gap)(-1)', y, ...
    {one,'(intercept)'; ecm_l,'b0_c  ECM (c*-c)(-1)'; dc_l,'b1_c  dln_c(-1)'; ...
     ig_l,'b2_c  i_gap(-1)'; drl_l,'beta_3  D(r_LH gap)(-1)'; D.yhat_au,'b3_c  yhat_au'; ...
     D.HtM_leg,'b_HtM (wtH_gap-yhat)'; dyb_l,'kappa_c_gn dy_bar(-1)'; wb_l,'alpha_c_wb wb(-1)'}, ...
     dum, dumn, full_s, D);

R{end+1} = runspec('S6  S2 on 1993Q2-2019Q4 (pre-COVID)', y, ...
    {one,'(intercept)'; ecm_l,'b0_c  ECM (c*-c)(-1)'; dc_l,'b1_c  dln_c(-1)'; ...
     ig_l,'b2_c  i_gap(-1)'; D.yhat_au,'b3_c  yhat_au'; D.HtM_leg,'b_HtM (wtH_gap-yhat)'; ...
     dyb_l,'kappa_c_gn dy_bar(-1)'; wb_l,'alpha_c_wb wb(-1)'}, [], {}, pre_s, D);

R{end+1} = runspec('S7  S2 on 1993Q2-2024Q4 (calibration-vintage window)', y, ...
    {one,'(intercept)'; ecm_l,'b0_c  ECM (c*-c)(-1)'; dc_l,'b1_c  dln_c(-1)'; ...
     ig_l,'b2_c  i_gap(-1)'; D.yhat_au,'b3_c  yhat_au'; D.HtM_leg,'b_HtM (wtH_gap-yhat)'; ...
     dyb_l,'kappa_c_gn dy_bar(-1)'; wb_l,'alpha_c_wb wb(-1)'}, dum, dumn, froz_s, D);

R{end+1} = runspec('S8  S2 minus the HtM level-gap leg (does wb absorb it?)', y, ...
    {one,'(intercept)'; ecm_l,'b0_c  ECM (c*-c)(-1)'; dc_l,'b1_c  dln_c(-1)'; ...
     ig_l,'b2_c  i_gap(-1)'; D.yhat_au,'b3_c  yhat_au'; ...
     dyb_l,'kappa_c_gn dy_bar(-1)'; wb_l,'alpha_c_wb wb(-1)'}, dum, dumn, full_s, D);

R{end+1} = runspec('S9  minimal ECM (b0_c robustness: const + ecm(-1) + dln_c(-1) + dummies)', y, ...
    {one,'(intercept)'; ecm_l,'b0_c  ECM (c*-c)(-1)'; dc_l,'b1_c  dln_c(-1)'}, ...
     dum, dumn, full_s, D);

% S10: rate leg as a 4-quarter distributed lag, to test whether the rate
% channel is present but spread rather than absent at lag 1.
ig1 = L(D.i_gap); ig2 = L(ig1); ig3 = L(ig2); ig4 = L(ig3);
R{end+1} = runspec('S10 rate leg spread over 4 lags of i_gap', y, ...
    {one,'(intercept)'; ecm_l,'b0_c  ECM (c*-c)(-1)'; dc_l,'b1_c  dln_c(-1)'; ...
     ig1,'i_gap(-1)'; ig2,'i_gap(-2)'; ig3,'i_gap(-3)'; ig4,'i_gap(-4)'; ...
     D.yhat_au,'b3_c  yhat_au'; D.HtM_leg,'b_HtM (wtH_gap-yhat)'; ...
     dyb_l,'kappa_c_gn dy_bar(-1)'; wb_l,'alpha_c_wb wb(-1)'}, dum, dumn, full_s, D);

%% ---- predetermined-only specs ----------------------------------------------
% S1-S10 carry CONTEMPORANEOUS yhat_au and HtM_leg, mirroring au_pac.mod:2181.
% In a single equation that is badly endogenous -- consumption is ~55% of GDP,
% so yhat_au is partly the LHS. The specs below lag every non-dummy regressor,
% making the whole design predetermined. These are the inference-grade runs.
yh_l  = L(D.yhat_au);
htm_l = L(D.HtM_leg);
predet = @(ttl, mask) runspec(ttl, y, ...
    {one,'(intercept)'; ecm_l,'b0_c  ECM (c*-c)(-1)'; dc_l,'b1_c  dln_c(-1)'; ...
     ig_l,'b2_c  i_gap(-1)'; yh_l,'b3_c  yhat_au(-1)'; htm_l,'b_HtM (wtH_gap-yhat)(-1)'; ...
     dyb_l,'kappa_c_gn dy_bar(-1)'; wb_l,'alpha_c_wb wb(-1)'}, dum, dumn, mask, D);

R{end+1} = predet('S11 PREDETERMINED, full sample 1993Q2-2026Q1  [INFERENCE-GRADE]', full_s);
R{end+1} = predet('S12 PREDETERMINED, 1993Q2-2024Q4 (calibration window)', froz_s);
R{end+1} = predet('S13 PREDETERMINED, 1993Q2-2019Q4 (pre-COVID)', pre_s);

covid_excl = ~(year(D.dates)==2020 | year(D.dates)==2021);
R{end+1} = predet('S14 PREDETERMINED, 2020-21 quarters DROPPED', full_s & covid_excl);

% S15: does the leg's imposed unit-weight structure hold? The model forces the
% wage term and the employment term into ONE regressor with a single loading:
%   alpha_c_wb*[(pi_w-pi_c) + dln n].
% Free them and test H0: equal coefficients.
piwc_l = L(D.pi_w - D.pi_c);
dn_l   = L(D.dln_n);
R{end+1} = runspec('S15 wage-bill leg SPLIT: (pi_w-pi_c)(-1) vs dln_n(-1)', y, ...
    {one,'(intercept)'; ecm_l,'b0_c  ECM (c*-c)(-1)'; dc_l,'b1_c  dln_c(-1)'; ...
     ig_l,'b2_c  i_gap(-1)'; yh_l,'b3_c  yhat_au(-1)'; htm_l,'b_HtM (wtH_gap-yhat)(-1)'; ...
     dyb_l,'kappa_c_gn dy_bar(-1)'; piwc_l,'  real wage term (pi_w-pi_c)(-1)'; ...
     dn_l,'  employment term dln_n(-1)'}, dum, dumn, full_s, D);

%% ---- S16: the REAL model object as the HtM control -------------------------
% S11-S15 proxy wt_H_real_gap by an HP gap of log(COE/P_C). The genuine model
% object is data/extended_dataset.csv:au_wt_H_real_gap (fraction class, 1993Q1
% -2024Q4). Using it makes the "wb carries information that currently reaches
% consumption nowhere" claim in P1_SPEC.md directly testable.
ext = readtable('/Users/davidstephan/Documents/AUSPAC/data/extended_dataset.csv');
wtH_true = nan(D.nQ,1);
ke = year(datetime(ext.date))*4 + quarter(datetime(ext.date));
kd = year(D.dates)*4 + quarter(D.dates);
for i = 1:D.nQ
    m = find(ke==kd(i),1); if ~isempty(m), wtH_true(i) = ext.au_wt_H_real_gap(m); end
end
wtH_true = wtH_true*100;                       % fraction -> pp
htmT_l   = L(wtH_true - D.yhat_au);
R{end+1} = runspec('S16 PREDETERMINED with the REAL wt_H_real_gap object (to 2024Q4)', y, ...
    {one,'(intercept)'; ecm_l,'b0_c  ECM (c*-c)(-1)'; dc_l,'b1_c  dln_c(-1)'; ...
     ig_l,'b2_c  i_gap(-1)'; yh_l,'b3_c  yhat_au(-1)'; htmT_l,'b_HtM TRUE (wtH-yhat)(-1)'; ...
     dyb_l,'kappa_c_gn dy_bar(-1)'; wb_l,'alpha_c_wb wb(-1)'}, dum, dumn, froz_s, D);

%% ---- S17: is b2_c robust to how i_gap''s trend is built? -------------------
i_gap_smooth = D.i_au - hp_tr_local(D.i_au, 25600);
R{end+1} = runspec('S17 S11 with i_gap on a SMOOTHER trend (HP lambda=25600)', y, ...
    {one,'(intercept)'; ecm_l,'b0_c  ECM (c*-c)(-1)'; dc_l,'b1_c  dln_c(-1)'; ...
     L(i_gap_smooth),'b2_c  i_gap(-1) [lam=25600]'; yh_l,'b3_c  yhat_au(-1)'; ...
     htm_l,'b_HtM (wtH_gap-yhat)(-1)'; dyb_l,'kappa_c_gn dy_bar(-1)'; ...
     wb_l,'alpha_c_wb wb(-1)'}, dum, dumn, full_s, D);

%% ---- S18/S19: which contemporaneous regressor flips b2_c? ------------------
% S1-S10 put b2_c at +0.45; S11-S17 put it at -0.61..-1.00. The two designs
% differ only in whether yhat_au and HtM_leg enter at t or t-1. Isolate.
R{end+1} = runspec('S18 S11 but yhat_au CONTEMPORANEOUS (HtM stays lagged)', y, ...
    {one,'(intercept)'; ecm_l,'b0_c  ECM (c*-c)(-1)'; dc_l,'b1_c  dln_c(-1)'; ...
     ig_l,'b2_c  i_gap(-1)'; D.yhat_au,'b3_c  yhat_au(0) [ENDOGENOUS]'; ...
     htm_l,'b_HtM (wtH_gap-yhat)(-1)'; dyb_l,'kappa_c_gn dy_bar(-1)'; ...
     wb_l,'alpha_c_wb wb(-1)'}, dum, dumn, full_s, D);

R{end+1} = runspec('S19 S11 but HtM_leg CONTEMPORANEOUS (yhat stays lagged)', y, ...
    {one,'(intercept)'; ecm_l,'b0_c  ECM (c*-c)(-1)'; dc_l,'b1_c  dln_c(-1)'; ...
     ig_l,'b2_c  i_gap(-1)'; yh_l,'b3_c  yhat_au(-1)'; ...
     D.HtM_leg,'b_HtM (wtH_gap-yhat)(0)'; dyb_l,'kappa_c_gn dy_bar(-1)'; ...
     wb_l,'alpha_c_wb wb(-1)'}, dum, dumn, full_s, D);

%% ---- spanning: how much of wb(-1) is already in the equation? --------------
Zsp = [one, ecm_l, dc_l, ig_l, yh_l, htm_l, dyb_l, dum];
vsp = ~any(isnan([Zsp, wb_l]),2);
bsp = (Zsp(vsp,:)'*Zsp(vsp,:))\(Zsp(vsp,:)'*wb_l(vsp));
esp = wb_l(vsp) - Zsp(vsp,:)*bsp;
R2_span = 1 - (esp'*esp)/sum((wb_l(vsp)-mean(wb_l(vsp))).^2);

%% ---- Wald test: H0 b2_c = -0.71 in S2 --------------------------------------
S2 = R{2};
j  = find(strcmp(S2.names,'b2_c  i_gap(-1)'),1);
for tag = {'ols','hac'}
    se = S2.(['se_' tag{1}])(j);
    t071 = (S2.b(j) - (-0.71))/se;
    S2.(['t_vs_071_' tag{1}]) = t071;
end
R{2} = S2;

%% ---- implied cumulative rate effect ----------------------------------------
% Live: a 100bp ANNUALISED cash-rate gap = 0.25 pp/q i_gap. Impact on quarterly
% consumption growth = b2_c*0.25 pp; the ECM then unwinds it.
fprintf('\n');

%% ---- write report ----------------------------------------------------------
fid = fopen(fullfile(here,'results_f6_consumption_sr.txt'),'w');
hdr = sprintf(['F6 consumption PAC short-run re-estimation -- current vintage\n' ...
   'generated %s\n' ...
   'sample source: ABS abs_5206_87 (HH FCE vol), A2303940R (HH FCE IPD), A2302915V (COE),\n' ...
   '               data/manual_data_quarterly.csv (GDP cvm, CPI, cash rate, 10y, employment)\n' ...
   'panel: 1993Q1-2026Q1 (133 q; 132 usable after differencing)\n' ...
   'units: LHS dln_c in pp/q; every regressor in pp -> coefficients directly\n' ...
   '       comparable with the au_pac.mod DISPLAY-SPACE values.\n' ...
   'inference: classical OLS SE and Newey-West HAC (Bartlett, 4 lags).\n' ...
   'CURRENT MODEL VALUES: b0_c=0.2006  b1_c=0.0100(clamped)  b2_c=-0.71\n' ...
   '                      b3_c=0.0265  b_HtM=0.32  alpha_c_wb=0.10(calibrated)\n\n'], datestr(now));
fprintf('%s', hdr); fprintf(fid, '%s', hdr);

for k = 1:numel(R)
    s = R{k};
    blk = sprintf('=== %s ===\n  N=%d  R2=%.4f  Rbar2=%.4f  sample %s..%s\n', ...
        s.title, s.n, s.R2, s.R2bar, datestr(s.d1), datestr(s.d2));
    blk = [blk sprintf('  %-30s %10s %10s %8s %10s %8s\n','coefficient','estimate','se(OLS)','t(OLS)','se(HAC)','t(HAC)')];
    for j = 1:numel(s.names)
        blk = [blk sprintf('  %-30s %10.4f %10.4f %8.2f %10.4f %8.2f\n', ...
            s.names{j}, s.b(j), s.se_ols(j), s.t_ols(j), s.se_hac(j), s.t_hac(j))];
    end
    blk = [blk sprintf('\n')];
    fprintf('%s', blk); fprintf(fid, '%s', blk);
end

tail = '=== HYPOTHESIS TESTS ===\n';
tail = sprintf('=== HYPOTHESIS TESTS ===\n');
for kk = [2 11]
    s = R{kk}; j = find(strcmp(s.names,'b2_c  i_gap(-1)'),1);
    if isempty(j), continue; end
    tail = [tail sprintf(['  [%s]\n    b2_c_hat = %+.4f\n' ...
        '    H0 b2_c = -0.71 :  t(OLS) = %+.2f   t(HAC) = %+.2f\n' ...
        '    H0 b2_c =  0    :  t(OLS) = %+.2f   t(HAC) = %+.2f\n'], ...
        s.title, s.b(j), (s.b(j)+0.71)/s.se_ols(j), (s.b(j)+0.71)/s.se_hac(j), ...
        s.t_ols(j), s.t_hac(j))];
end
% equality restriction inside the wage-bill leg (S15)
s = R{end-0};
for kk = 1:numel(R)
    if startsWith(R{kk}.title,'S15'), s = R{kk}; end
end
jw = find(strcmp(s.names,'  real wage term (pi_w-pi_c)(-1)'),1);
jn = find(strcmp(s.names,'  employment term dln_n(-1)'),1);
if ~isempty(jw) && ~isempty(jn)
    Rr = zeros(1,numel(s.b)); Rr(jw)=1; Rr(jn)=-1;
    d_ols = (Rr*s.b)/sqrt(Rr*s.V_ols*Rr');
    d_hac = (Rr*s.b)/sqrt(Rr*s.V_hac*Rr');
    tail = [tail sprintf(['  [S15 wage-bill leg equality restriction]\n' ...
        '    wage term = %+.4f, employment term = %+.4f\n' ...
        '    H0 equal loadings (the form the model imposes): t(OLS) = %+.2f   t(HAC) = %+.2f\n'], ...
        s.b(jw), s.b(jn), d_ols, d_hac)];
end
tail = [tail sprintf(['  [wb(-1) spanning regression]\n' ...
    '    R2 of wb(-1) on the OTHER consumption-equation regressors = %.4f\n' ...
    '    (low R2 => the real wage-bill leg carries information not already in the equation)\n'], R2_span)];
tail = [tail sprintf('\n')];
fprintf('%s', tail); fprintf(fid, '%s', tail);
fclose(fid);

save(fullfile(here,'results_f6_consumption_sr.mat'), 'R');
fprintf('written: %s\n', fullfile(here,'results_f6_consumption_sr.txt'));

%% ---------------------------------------------------------------------------
function s = runspec(title, y, cols, dum, dumn, mask, D)
X = []; names = {};
for i = 1:size(cols,1)
    X = [X, cols{i,1}]; names{end+1} = cols{i,2};
end
if ~isempty(dum)
    X = [X, dum]; names = [names, dumn];
end
y = y(:);
v = mask(:) & ~any(isnan([X y]),2);
% drop all-zero dummy columns inside the mask (e.g. pre-COVID sample)
keep = true(1,size(X,2));
for j = 1:size(X,2), if all(X(v,j)==0), keep(j)=false; end; end
X = X(:,keep); names = names(keep);
Xv = X(v,:); yv = y(v);
n = numel(yv); k = size(Xv,2);
b = (Xv'*Xv)\(Xv'*yv);
e = yv - Xv*b;
s2 = (e'*e)/(n-k);
XtXi = inv(Xv'*Xv);
se_ols = sqrt(diag(s2*XtXi));
% Newey-West, Bartlett, 4 lags
Lg = 4; S = (Xv.*e)'*(Xv.*e);
for l = 1:Lg
    w = 1 - l/(Lg+1);
    G = (Xv(l+1:end,:).*e(l+1:end))'*(Xv(1:end-l,:).*e(1:end-l));
    S = S + w*(G+G');
end
V = XtXi*S*XtXi * n/(n-k);
se_hac = sqrt(diag(V));
R2 = 1 - (e'*e)/sum((yv-mean(yv)).^2);
d  = D.dates(v);
s = struct('title',title,'names',{names},'b',b,'se_ols',se_ols,'t_ols',b./se_ols, ...
           'se_hac',se_hac,'t_hac',b./se_hac,'R2',R2,'R2bar',1-(1-R2)*(n-1)/(n-k), ...
           'n',n,'d1',d(1),'d2',d(end),'V_ols',s2*XtXi,'V_hac',V);
end

function trend = hp_tr_local(y, lambda)
y = y(:); n = numel(y); trend = nan(n,1);
valid = find(~isnan(y)); if numel(valid) < 4, return; end
lo = valid(1); hi = valid(end); span = lo:hi; ys = y(span);
nm = isnan(ys);
if any(nm), idx = find(~nm); ys = interp1(idx, ys(idx), 1:numel(ys), 'linear')'; end
ns = numel(ys); e = ones(ns,1);
D2 = spdiags([e -2*e e], 0:2, ns-2, ns);
A = speye(ns) + lambda*(D2'*D2);
trend(span) = A\ys;
end
