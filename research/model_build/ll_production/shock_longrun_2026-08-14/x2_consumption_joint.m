%% x2_consumption_joint.m -- register 1.-49 follow-up (i): joint estimation of b2_c
%% with the pac_expectation_pac_c composite built IN DATA SPACE.
%
% Hypothesis under test (FINDINGS_consumption_monetary.md): b2_c = -0.71 is a
% reduced-form slope fitted on data where expectation channels operated, and the
% model stacks pac_expectation_pac_c (-0.66 by Q12 on the monetary shock) ON TOP,
% double-counting the rate channel.
%
% Test: construct the REGIME=0 expectation term (au_pac.mod ~L2052, the @#else
% h-vector branch) as a data-space composite -- COMPILED h_pac_c_* loadings read
% from dynare/aux/model_object.json (never hardcoded), applied to data
% counterparts of the lagged states in MODEL units -- and add it to the x1
% incumbent regression (P5 S11 predetermined inference-grade form).
%
% Decision object: what happens to b2_c when the composite is present?
%   collapse to |b2_c| <~ 0.2-0.3 with composite significant  => double-count CONFIRMED
%   b2_c survives ~ -0.7 alongside the composite               => real AU feature
%
% COMPOSITE COVERAGE (18 nonzero loadings of 24; 6 are compiled zeros -- asserted):
%   INCLUDED (state <- data source, model units):
%     yh_ratio_hat   <- l2_data_layer_v2 y_H_minus_y_bar / 100      (fraction)  [DOMINANT, h=0.160]
%     tau_PAYG_gap   <- HP-gap log(A2302931V tax / A2302939L GDI)   (fraction)  [h=-0.037]
%     yhat_nm        <- supply_data_sector: log q_nm - HP1600       (fraction)  [h=0.021]
%     q_m_gap        <- supply_data_sector: log q_m  - HP1600       (fraction)
%     u_gap          <- l2 u_hat / 100                              (fraction)
%     yhat_us        <- dataset.csv us_ygap / 100                   (fraction)
%     g_dem_gap      <- trade_price_data g_vol: log - HP1600        (fraction)
%     s_gap(-1,-2)   <- -trade_price_data s_gap_proxy               (fraction; model s up = DEPRECIATION,
%                        TWI up = appreciation => negate; estimate_rer_commodity.m:9-12)
%     i_gap          <- dataset au_irate - au_irate_bar             (%/q)
%     pi_au_gap      <- dataset au_pi - au_pi_bar                   (%/q)
%     pibar_au       <- dataset au_pi_bar                           (%/q)
%     piQ            <- l2 piQ                                      (%/q)
%     pi_m           <- trade_price_data pi_m_obs                   (%/q)
%     dln_pcom       <- trade_price_data dln_pcom                   (%)
%   OMITTED (no clean data counterpart on this panel; documented, bias signed):
%     yhat_nmk_gap (h=0.0039), yhat_dw_gap (h=0.0062) -- both PROCYCLICAL with
%     positive loadings; omitting them ATTENUATES the composite's cyclical
%     amplitude, which biases its coefficient toward zero and so biases the test
%     AGAINST confirming the double-count (conservative direction).
%   The compiled constant (1.46e-05) is absorbed by the regression intercept.
%
% Units: composite is built in model units (fraction/q, the units of
% diff(ln_c_level)) then x100 -> pp/q, matching the pp/q LHS. If the model's
% stacking is data-consistent the composite takes coefficient ~1 and, in the
% model-consistent OFFSET spec (S2), it is imposed at exactly 1.
%
% Inference: OLS + Newey-West HAC (Bartlett, 4 lags), same as x1. IV spec:
% composite instrumented by its own lag (just-identified, HAC on Z'e moments).
% NOTHING is written back to the model. Evidence only.

clear; clc;
here = fileparts(mfilename('fullpath'));
root = fileparts(fileparts(fileparts(fileparts(here))));
f6   = fullfile(root,'research','comparators/cross_model_comparison_2026-08-08','p5','households_f6');
addpath(f6); addpath(fullfile(root,'data')); addpath(fullfile(root,'data','pac_helpers'));
D = f6_data();

L   = @(x) [NaN; x(1:end-1)];
one = ones(D.nQ,1);
kt  = year(D.dates)*4 + quarter(D.dates);
alignk = @(kk, vv) local_align(kk, vv, kt);

%% ---- 1. compiled h_pac_c loadings from model_object.json -------------------
J = jsondecode(fileread(fullfile(root,'dynare','aux','model_object.json')));
pn = {J.param.name}; pv = [J.param.value];
gp = @(nm) pv(strcmp(pn, nm));
need = {'h_pac_c_constant','h_pac_c_var_yhat_nm_lag_1','h_pac_c_var_q_m_gap_lag_1', ...
 'h_pac_c_var_yhat_nmk_gap_lag_1','h_pac_c_var_yhat_dw_gap_lag_1','h_pac_c_var_i_gap_lag_1', ...
 'h_pac_c_var_i_gap_lag_lag_1','h_pac_c_var_pi_au_gap_lag_1','h_pac_c_var_u_gap_lag_1', ...
 'h_pac_c_var_yhat_us_lag_1','h_pac_c_var_pi_us_gap_lag_1','h_pac_c_var_ibar_lag_1', ...
 'h_pac_c_var_pibar_au_lag_1','h_pac_c_var_pibar_us_lag_1','h_pac_c_var_piQ_lag_1', ...
 'h_pac_c_var_pi_m_lag_1','h_pac_c_var_dln_pcom_lag_1','h_pac_c_var_tau_PAYG_gap_lag_1', ...
 'h_pac_c_var_wt_H_real_gap_lag_1','h_pac_c_var_yh_ratio_hat_lag_1','h_pac_c_var_c_hat_lag_1', ...
 'h_pac_c_var_s_gap_lag_1','h_pac_c_var_s_gap_lag_lag_1','h_pac_c_var_g_gap_lag_1'};
for i=1:numel(need), assert(sum(strcmp(pn,need{i}))==1, 'missing %s in model_object.json', need{i}); end
% the composite build below assumes these are compiled ZEROS (they are as of
% mod-sha1 076ded8d); if the h-vector is regenerated with nonzero values here,
% the build is incomplete -- fail loudly rather than silently under-build.
zs = {'h_pac_c_var_c_hat_lag_1','h_pac_c_var_i_gap_lag_lag_1','h_pac_c_var_ibar_lag_1', ...
      'h_pac_c_var_pi_us_gap_lag_1','h_pac_c_var_pibar_us_lag_1','h_pac_c_var_wt_H_real_gap_lag_1'};
for i=1:numel(zs), assert(gp(zs{i})==0, '%s is no longer zero -- extend the composite', zs{i}); end
b2c_live = gp('b2_c'); b0c_live = gp('b0_c');

%% ---- 2. data-space states in MODEL units -----------------------------------
% dataset.csv (belief-VAR-native gaps; stops 2025Q4 -- panel truncates there)
B = readtable(fullfile(root,'dataset.csv'));
kB = year(B.date)*4 + quarter(B.date);
i_gap_e   = alignk(kB, B.au_irate - B.au_irate_bar);   % %/q
pi_gap_e  = alignk(kB, B.au_pi   - B.au_pi_bar);       % %/q
pibar_e   = alignk(kB, B.au_pi_bar);                   % %/q
yus_e     = alignk(kB, B.us_ygap) / 100;               % fraction

% L2 layer v2 (time-integrity-guarded; the guard refuses scrambled vintages)
L2 = load(fullfile(root,'data','l2_data_layer_v2.mat'));
l2_time_integrity(L2);
kL = year(L2.dates)*4 + quarter(L2.dates);
u_e   = alignk(kL, L2.u_hat(:)) / 100;                 % fraction
piQ_e = alignk(kL, L2.piQ(:));                         % %/q
yh_e  = alignk(kL, L2.y_H_minus_y_bar(:)) / 100;       % fraction  [DOMINANT]

% trade/price layer
TP = load(fullfile(root,'data','trade_price_data.mat'));
kIP = year(TP.ipd_dates)*4   + quarter(TP.ipd_dates);
kPC = year(TP.q_pcom_dates)*4+ quarter(TP.q_pcom_dates);
kTW = year(TP.q_twi_dates)*4 + quarter(TP.q_twi_dates);
kVO = year(TP.vol_dates)*4   + quarter(TP.vol_dates);
pim_e   = alignk(kIP, TP.pi_m_obs(:));                 % %/q
dpcom_e = alignk(kPC, TP.dln_pcom(:));                 % %
s_e     = -alignk(kTW, TP.s_gap_proxy(:));             % fraction, model sign (up = depreciation)
lg      = log(TP.g_vol(:));
g_e     = alignk(kVO, lg - hp_tr(lg,1600));            % fraction

% sector VA gaps (same build as estimate_esat_bvar.m, in fraction)
S = load(fullfile(root,'dynare','supply_data_sector.mat'));
kS = year(S.dates)*4 + quarter(S.dates);
lqnm = log(S.q_nm_lvl(:)); lqm = log(S.q_m_lvl(:));
ynm_e = alignk(kS, lqnm - hp_tr(lqnm,1600));           % fraction
qm_e  = alignk(kS, lqm  - hp_tr(lqm, 1600));           % fraction

% tau_PAYG gap: HP-gap of log(income_tax_payable/GDI), fraction
% (estimate_household_income_block.m build: tax A2302931V read from the hh xlsx
%  col 66 with the series-ID assert; GDI A2302939L via get_series)
hh_xlsx = fullfile(root,'data','abs_rba','abs_5206_household_income.xlsx');
raw = readcell(hh_xlsx,'Sheet','Data1');
assert(strcmp(char(string(raw{10,66})),'A2302931V'), ...
    'expected A2302931V at col 66 of abs_5206_household_income.xlsx');
nr = size(raw,1); kTX = nan(nr,1); TX = nan(nr,1);
for r = 11:nr
    d = raw{r,1}; v = raw{r,66};
    if isdatetime(d), kTX(r) = year(d)*4 + quarter(d); end
    if isnumeric(v) && ~isnan(v), TX(r) = v; end
end
gtx = ~isnan(kTX) & ~isnan(TX);
[dGD, GD] = get_series('A2302939L');
kGD = year(dGD)*4 + quarter(dGD);
TXq = alignk(kTX(gtx), TX(gtx)); GDq = alignk(kGD, GD(:));
tau_raw = nan(D.nQ,1); gt = ~isnan(TXq) & ~isnan(GDq) & TXq>0 & GDq>0;
tau_raw(gt) = log(TXq(gt)./GDq(gt));
tau_e = tau_raw - hp_tr(tau_raw,1600);                 % fraction

%% ---- 3. the composite (model units -> pp/q) --------------------------------
states = { ...
  'h_pac_c_var_yh_ratio_hat_lag_1', yh_e;   'h_pac_c_var_tau_PAYG_gap_lag_1', tau_e; ...
  'h_pac_c_var_yhat_nm_lag_1',      ynm_e;  'h_pac_c_var_q_m_gap_lag_1',      qm_e; ...
  'h_pac_c_var_u_gap_lag_1',        u_e;    'h_pac_c_var_yhat_us_lag_1',      yus_e; ...
  'h_pac_c_var_g_gap_lag_1',        g_e;    'h_pac_c_var_i_gap_lag_1',        i_gap_e; ...
  'h_pac_c_var_pi_au_gap_lag_1',    pi_gap_e; 'h_pac_c_var_pibar_au_lag_1',   pibar_e; ...
  'h_pac_c_var_piQ_lag_1',          piQ_e;  'h_pac_c_var_pi_m_lag_1',         pim_e; ...
  'h_pac_c_var_dln_pcom_lag_1',     dpcom_e; 'h_pac_c_var_s_gap_lag_1',       s_e};
comp0 = zeros(D.nQ,1);
fprintf('\n[x2] composite coverage (non-NaN of %d panel quarters):\n', D.nQ);
for i = 1:size(states,1)
    h = gp(states{i,1}); x = states{i,2};
    comp0 = comp0 + h*x;
    fprintf('  %-36s h=%+12.6g  n=%d\n', states{i,1}, h, sum(~isnan(x)));
end
comp = L(comp0) + gp('h_pac_c_var_s_gap_lag_lag_1')*L(L(s_e)) + gp('h_pac_c_constant');
comp_pp = 100*comp;                                    % pp/q, timed for dln_c(t)
fprintf('[x2] comp_pp: n=%d  std=%.4f pp/q  (compare: model Q12 cum contribution -0.66pp)\n', ...
    sum(~isnan(comp_pp)), std(comp_pp,'omitnan'));

% variance decomposition of the composite (which states carry it)
fprintf('[x2] composite std contribution by state (pp/q, unconditional):\n');
for i = 1:size(states,1)
    fprintf('  %-36s %8.4f\n', states{i,1}, 100*abs(gp(states{i,1}))*std(states{i,2},'omitnan'));
end

%% ---- 4. regressors (x1 incumbent form = P5 S11, predetermined) -------------
ecm_l = L(D.ecm); dc_l = L(D.dln_c); ig_l = L(D.i_gap);
dyb_l = L(D.dy_bar); wb_l = L(D.wb); yh_l = L(D.yhat_au); htm_l = L(D.HtM_leg);
dum  = [D.d20q1, D.d20q2, D.d20q3, D.d20q4];
dumn = {'d_20Q1','d_20Q2','d_20Q3','d_20Q4'};
y = D.dln_c;
fprintf('[x2] corr(comp_pp, i_gap(-1)) = %+.3f on common sample\n', ...
    corr(comp_pp(~isnan(comp_pp)&~isnan(ig_l)), ig_l(~isnan(comp_pp)&~isnan(ig_l))));

base = {one,'(intercept)'; ecm_l,'b0_c ecm(-1)'; dc_l,'b1_c dln_c(-1)'; ig_l,'b2_c i_gap(-1)'; ...
        yh_l,'b3_c yhat(-1)'; htm_l,'b_HtM (wtH-yhat)(-1)'; dyb_l,'kappa_c_gn dy_bar(-1)'; ...
        wb_l,'alpha_c_wb wb(-1)'};
withE = [base; {comp_pp,'theta_E composite'}];

yr = year(D.dates);
m_comp  = ~isnan(comp_pp);                              % composite-available quarters
w_full  = true(D.nQ,1);
w_pre08 = D.dates <= datetime(2007,10,1);
w_post08= D.dates >= datetime(2008,1,1);
w_pre15 = D.dates <= datetime(2014,10,1);
w_post15= D.dates >= datetime(2015,1,1);
w_noC   = ~(yr==2020 | yr==2021);

R = {};
R{end+1} = runspec('S0   incumbent, FULL x1 sample (baseline replication)', y, base, dum, dumn, w_full, D);
R{end+1} = runspec('S0r  incumbent, RESTRICTED to composite sample (apples-to-apples)', y, base, dum, dumn, m_comp, D);
R{end+1} = runspec('S1   incumbent + composite (theta_E FREE)  [restricted]', y, withE, dum, dumn, m_comp, D);
R{end+1} = runspec('S2   MODEL-CONSISTENT OFFSET: LHS = dln_c - composite (theta_E == 1)', ...
                   y - comp_pp, base, dum, dumn, m_comp, D);
R{end+1} = runspec('S1   sub: pre-2008', y, withE, dum, dumn, m_comp & w_pre08, D);
R{end+1} = runspec('S1   sub: 2008 on',  y, withE, dum, dumn, m_comp & w_post08, D);
R{end+1} = runspec('S1   sub: pre-2015', y, withE, dum, dumn, m_comp & w_pre15, D);
R{end+1} = runspec('S1   sub: 2015 on',  y, withE, dum, dumn, m_comp & w_post15, D);
R{end+1} = runspec('S1   sub: 2020-21 DROPPED', y, withE, dum, dumn, m_comp & w_noC, D);
R{end+1} = runspec('S2   sub: 2020-21 DROPPED (offset form)', y - comp_pp, base, dum, dumn, m_comp & w_noC, D);

% IV: composite instrumented by its own lag (simultaneity with dln_c)
RIV = runiv('S3   IV: composite instrumented by composite(-1)  [restricted]', ...
            y, base, comp_pp, L(comp_pp), dum, dumn, m_comp, D);

%% ---- 5. report --------------------------------------------------------------
out = fullfile(here,'results_x2_consumption_joint.txt');
fid = fopen(out,'w');
pr = @(varargin) fprintf(fid, varargin{:});
pr('x2_consumption_joint -- register 1.-49 follow-up (i): b2_c vs the expectation composite\n');
pr('generated %s\n', datestr(now));
pr('loadings: COMPILED h_pac_c_* from dynare/aux/model_object.json (stamp %s)\n', J.stamp.mod_sha1);
pr('live values: b2_c=%.4f  b0_c=%.4f\n', b2c_live, b0c_live);
pr('panel: f6_data.m; composite states: dataset.csv + l2_data_layer_v2 (guarded) + trade_price_data\n');
pr('       + supply_data_sector + ABS tax/GDI. OMITTED states: yhat_nmk_gap, yhat_dw_gap\n');
pr('       (procyclical, positive loadings => attenuates composite => biases AGAINST double-count).\n');
pr('units: LHS dln_c pp/q; composite pp/q (model fraction x100); theta_E ~ 1 if model stacking is data-consistent\n');
pr('inference: OLS + Newey-West HAC (Bartlett, 4 lags)\n');
pr('DECISION OBJECT: b2_c in S1/S2 vs the x1 incumbent -0.9073 (t -2.34) / live -0.71.\n');
pr('  collapse to |b2_c| <~ 0.2-0.3 with theta_E significant => double-count CONFIRMED\n');
pr('  b2_c survives ~ -0.7 => real AU feature, accept-and-document\n\n');
pr('comp_pp std = %.4f pp/q;  corr(comp_pp, i_gap(-1)) = %+.3f\n\n', std(comp_pp,'omitnan'), ...
    corr(comp_pp(~isnan(comp_pp)&~isnan(ig_l)), ig_l(~isnan(comp_pp)&~isnan(ig_l))));
allR = [R, {RIV}];
for i = 1:numel(allR)
    s = allR{i};
    pr('=== %s ===\n', s.title);
    pr('  N=%d  R2=%.4f  Rbar2=%.4f\n', s.n, s.R2, s.R2bar);
    pr('  %-34s %9s %10s %8s %10s %8s\n','coefficient','estimate','se(OLS)','t(OLS)','se(HAC)','t(HAC)');
    for j = 1:numel(s.names)
        pr('  %-34s %9.4f %10.4f %8.2f %10.4f %8.2f\n', s.names{j}, s.b(j), s.se_ols(j), s.t_ols(j), s.se_hac(j), s.t_hac(j));
    end
    pr('\n');
end
fclose(fid);
fprintf('\nWROTE %s\n', out);
type(out);

%% ---------------------------------------------------------------------------
function vq = local_align(ks, vs, kt)
vq = nan(numel(kt),1);
for i = 1:numel(kt)
    j = find(ks == kt(i), 1);
    if ~isempty(j), vq(i) = vs(j); end
end
end

function trend = hp_tr(y, lambda)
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

function s = runspec(title, y, cols, dum, dumn, mask, D) %#ok<INUSD>
X = []; names = {};
for i = 1:size(cols,1), X = [X, cols{i,1}]; names{end+1} = cols{i,2}; end %#ok<AGROW>
if ~isempty(dum), X = [X, dum]; names = [names, dumn]; end
y = y(:);
v = mask(:) & ~any(isnan([X y]),2);
keep = true(1,size(X,2));
for j = 1:size(X,2), if all(X(v,j)==0), keep(j)=false; end; end
X = X(:,keep); names = names(keep);
Xv = X(v,:); yv = y(v);
n = numel(yv); k = size(Xv,2);
b = (Xv'*Xv)\(Xv'*yv);
e = yv - Xv*b;
s2 = (e'*e)/(n-k); XtXi = inv(Xv'*Xv);
se_ols = sqrt(diag(s2*XtXi));
se_hac = sqrt(diag(hacV(Xv, e, n, k)));
R2 = 1 - (e'*e)/sum((yv-mean(yv)).^2);
s = struct('title',title,'names',{names},'b',b,'se_ols',se_ols,'t_ols',b./se_ols, ...
           'se_hac',se_hac,'t_hac',b./se_hac,'R2',R2,'R2bar',1-(1-R2)*(n-1)/(n-k),'n',n);
end

function s = runiv(title, y, cols, endg, inst, dum, dumn, mask, D) %#ok<INUSD>
% just-identified IV: X = [W endg], Z = [W inst]; bIV = (Z'X)\(Z'y); HAC on z_t e_t
W = []; names = {};
for i = 1:size(cols,1), W = [W, cols{i,1}]; names{end+1} = cols{i,2}; end %#ok<AGROW>
W = [W, dum]; names = [names, dumn];
names{end+1} = 'theta_E composite (IV)';
y = y(:);
v = mask(:) & ~any(isnan([W endg inst y]),2);
keep = true(1,size(W,2));
for j = 1:size(W,2), if all(W(v,j)==0), keep(j)=false; end; end
W = W(:,keep); names = [names([keep true])];
X = [W(v,:), endg(v)]; Z = [W(v,:), inst(v)]; yv = y(v);
n = numel(yv); k = size(X,2);
ZX = Z'*X;
b = ZX\(Z'*yv);
e = yv - X*b;
S = hacS(Z, e);
V = (ZX\S)/(ZX') * n/(n-k);
se_hac = sqrt(diag(V));
% classical IV SE for reference
s2 = (e'*e)/(n-k);
Vc = s2 * ((ZX)\(Z'*Z))/(ZX');
se_ols = sqrt(diag(Vc));
R2 = 1 - (e'*e)/sum((yv-mean(yv)).^2);
s = struct('title',title,'names',{names},'b',b,'se_ols',se_ols,'t_ols',b./se_ols, ...
           'se_hac',se_hac,'t_hac',b./se_hac,'R2',R2,'R2bar',1-(1-R2)*(n-1)/(n-k),'n',n);
end

function V = hacV(Xv, e, n, k)
XtXi = inv(Xv'*Xv);
V = XtXi*hacS(Xv, e)*XtXi * n/(n-k);
end

function S = hacS(Xv, e)
Lg = 4; S = (Xv.*e)'*(Xv.*e);
for l = 1:Lg
    w = 1 - l/(Lg+1);
    G = (Xv(l+1:end,:).*e(l+1:end))'*(Xv(1:end-l,:).*e(1:end-l));
    S = S + w*(G+G');
end
end
