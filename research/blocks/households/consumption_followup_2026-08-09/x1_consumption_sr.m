%% x1_consumption_sr.m -- consumption short-run follow-up battery (2026-08-09)
%
% Four questions, all on the SAME estimation panel as the P5 F6 pass (reuses
% f6_data.m verbatim -- no new data path, no new units convention):
%
%   X1  Retire the LEVEL-GAP hand-to-mouth legs? The live equation carries BOTH
%       b_HtM*(wt_H_real_gap - yhat_au)          [a LEVEL gap in a GROWTH equation]
%       alpha_c_wb*wb(-1)                        [the family's Dlog form, added 2026-08-09]
%       No reference model has the first. Its implied steady-state level effect is
%       b_HtM/b0_c = 1.60x the gap, sitting OUTSIDE c_hat. P5 found b_HtM
%       insignificant in all 15 specs. Question: what does alpha_c_wb estimate at
%       once the level leg is dropped -- i.e. what value does the RETIRED-b_HtM
%       specification actually want? Run on the PREDETERMINED inference-grade form
%       (P5's S11) across four windows.
%
%   X2  b1_c. Live value is a 0.0100 CLAMP justified as "still negative". P5 found
%       that justification COVID-driven: dropping 2020-21 gives +0.16 (t 2.76),
%       close to FR-BDF's 0.17. b1_c also drives chi in the PAC machinery, so this
%       is not cosmetic. Question: is +0.16 robust, and to what?
%
%   X3  PEER-B's Du term. 9.hhblock.prg:90 carries c(9)*d(rnu) -- the change in the
%       unemployment rate -- in the SHORT-RUN consumption equation. AUSPAC has
%       a_c_u = 0 in the target and nothing in the short run. Untested here before.
%       ** Uses supply_data.mat urate, the CLEAN vintage. ** P5's warning that
%       l2_data_layer_v2.mat u_hat is two quarters out of step applies to
%       data/pac_blocks wage estimators; this file does not touch that object.
%
%   X4  Does the AU data support the C2 transfer share? C2 imposed the transfer
%       leg at w_sav_T/w_sav_L x alpha_c_wb. Test the composite regressor against
%       a free-weights alternative.
%
% Inference: Newey-West HAC (Bartlett, 4 lags) alongside classical OLS.
% NOTHING is written back to the model. Evidence only.

clear; clc;
here = fileparts(mfilename('fullpath'));
root = fileparts(fileparts(fileparts(fileparts(here))));
f6   = fullfile(root,'research','comparators/cross_model_comparison_2026-08-08','p5','households_f6');
addpath(f6); addpath(fullfile(root,'data'));
D = f6_data();

L   = @(x) [NaN; x(1:end-1)];
one = ones(D.nQ,1);

ecm_l = L(D.ecm);  dc_l = L(D.dln_c);  ig_l = L(D.i_gap);
dyb_l = L(D.dy_bar); wb_l = L(D.wb);  yh_l = L(D.yhat_au);
htm_l = L(D.HtM_leg);
dum   = [D.d20q1, D.d20q2, D.d20q3, D.d20q4];
dumn  = {'d_20Q1','d_20Q2','d_20Q3','d_20Q4'};
y = D.dln_c;

%% ---- X3 data: unemployment from the CLEAN supply_data vintage --------------
S = load(fullfile(root,'dynare','supply_data.mat'));
u_q = nan(D.nQ,1);
ks = year(S.dates)*4 + quarter(S.dates);
kt = year(D.dates)*4 + quarter(D.dates);
for i = 1:D.nQ
    j = find(ks == kt(i), 1);
    if ~isempty(j), u_q(i) = S.urate(j); end
end
du   = [NaN; diff(u_q)];         % pp change in the unemployment rate
du_l = L(du);
fprintf('[x1] urate matched %d/%d quarters (supply_data.mat, clean vintage)\n', sum(~isnan(u_q)), D.nQ);

%% ---- X4 data: transfer-income growth proxy ---------------------------------
% ABS 5206 household income account, total secondary income receivable (SA),
% deflated by the consumption deflator -> real transfer income growth, pp/q.
[dT, Tr] = get_series('A2302924W');
[dP2,pC2] = get_series('A2303940R');
Trq = nan(D.nQ,1); pCq = nan(D.nQ,1);
kT = year(dT)*4+quarter(dT); kP = year(dP2)*4+quarter(dP2);
for i = 1:D.nQ
    j = find(kT==kt(i),1); if ~isempty(j), Trq(i)=Tr(j); end
    j = find(kP==kt(i),1); if ~isempty(j), pCq(i)=pC2(j); end
end
dtr   = 100*[NaN; diff(log(Trq./pCq))];      % real transfer income growth, pp/q
dtr_l = L(dtr);
wsT = 0.154; wsL = 0.896;                    % au_pac.mod w_sav_T / w_sav_L
wb_comp_l = wb_l + (wsT/wsL)*dtr_l;          % the LIVE C2 composite regressor
fprintf('[x1] transfer series matched %d/%d quarters (A2302924W deflated by A2303940R)\n', sum(~isnan(dtr)), D.nQ);

%% ---- windows ---------------------------------------------------------------
yr = year(D.dates);
w_full = true(D.nQ,1);
w_2024 = D.dates <= datetime(2024,10,1);
w_pre  = D.dates <= datetime(2019,10,1);
w_noC  = ~(yr==2020 | yr==2021);
W = {'full 1993Q2-2026Q1', w_full; '1993Q2-2024Q4', w_2024; ...
     'pre-COVID 1993Q2-2019Q4', w_pre; '2020-21 DROPPED', w_noC};

R = {};
pp_ = @(varargin) fprintf(varargin{:});

%% ===== X1: the retired-b_HtM specification =================================
% A = P5's S11 verbatim (predetermined, inference-grade) -- the incumbent form
% B = S11 MINUS the level-gap HtM leg -- the form the model would have
for i = 1:size(W,1)
    m = W{i,2};
    A = runspec(sprintf('X1.A  INCUMBENT (S11 form, b_HtM in)  [%s]', W{i,1}), y, ...
        {one,'(intercept)'; ecm_l,'b0_c ecm(-1)'; dc_l,'b1_c dln_c(-1)'; ig_l,'b2_c i_gap(-1)'; ...
         yh_l,'b3_c yhat(-1)'; htm_l,'b_HtM (wtH-yhat)(-1)'; dyb_l,'kappa_c_gn dy_bar(-1)'; ...
         wb_l,'alpha_c_wb wb(-1)'}, dum, dumn, m, D);
    B = runspec(sprintf('X1.B  CANDIDATE (b_HtM RETIRED)       [%s]', W{i,1}), y, ...
        {one,'(intercept)'; ecm_l,'b0_c ecm(-1)'; dc_l,'b1_c dln_c(-1)'; ig_l,'b2_c i_gap(-1)'; ...
         yh_l,'b3_c yhat(-1)'; dyb_l,'kappa_c_gn dy_bar(-1)'; ...
         wb_l,'alpha_c_wb wb(-1)'}, dum, dumn, m, D);
    R{end+1} = A; R{end+1} = B;
end

%% ===== X2: b1_c ============================================================
% b1_c on the LIVE (non-predetermined) form, which is where the clamp lives.
for i = 1:size(W,1)
    m = W{i,2};
    R{end+1} = runspec(sprintf('X2  b1_c on the LIVE form  [%s]', W{i,1}), y, ...
        {one,'(intercept)'; ecm_l,'b0_c ecm(-1)'; dc_l,'b1_c dln_c(-1)'; ig_l,'b2_c i_gap(-1)'; ...
         D.yhat_au,'b3_c yhat(0)'; D.HtM_leg,'b_HtM (wtH-yhat)(0)'; dyb_l,'kappa_c_gn dy_bar(-1)'; ...
         wb_l,'alpha_c_wb wb(-1)'}, dum, dumn, m, D);
end
% and on the candidate (b_HtM retired) live form, since that is what would ship
R{end+1} = runspec('X2.B  b1_c, b_HtM RETIRED, live form  [full]', y, ...
    {one,'(intercept)'; ecm_l,'b0_c ecm(-1)'; dc_l,'b1_c dln_c(-1)'; ig_l,'b2_c i_gap(-1)'; ...
     D.yhat_au,'b3_c yhat(0)'; dyb_l,'kappa_c_gn dy_bar(-1)'; wb_l,'alpha_c_wb wb(-1)'}, ...
     dum, dumn, w_full, D);
R{end+1} = runspec('X2.B  b1_c, b_HtM RETIRED, live form  [2020-21 DROPPED]', y, ...
    {one,'(intercept)'; ecm_l,'b0_c ecm(-1)'; dc_l,'b1_c dln_c(-1)'; ig_l,'b2_c i_gap(-1)'; ...
     D.yhat_au,'b3_c yhat(0)'; dyb_l,'kappa_c_gn dy_bar(-1)'; wb_l,'alpha_c_wb wb(-1)'}, ...
     dum, dumn, w_noC, D);

%% ===== X3: PEER-B Delta-u ====================================================
for i = 1:size(W,1)
    m = W{i,2};
    R{end+1} = runspec(sprintf('X3  + PEER-B Du leg  [%s]', W{i,1}), y, ...
        {one,'(intercept)'; ecm_l,'b0_c ecm(-1)'; dc_l,'b1_c dln_c(-1)'; ig_l,'b2_c i_gap(-1)'; ...
         yh_l,'b3_c yhat(-1)'; dyb_l,'kappa_c_gn dy_bar(-1)'; wb_l,'alpha_c_wb wb(-1)'; ...
         du,'alpha_c_du  D(urate)(0)'}, dum, dumn, m, D);
end
R{end+1} = runspec('X3.L  + PEER-B Du leg, LAGGED D(urate)(-1)  [full]', y, ...
    {one,'(intercept)'; ecm_l,'b0_c ecm(-1)'; dc_l,'b1_c dln_c(-1)'; ig_l,'b2_c i_gap(-1)'; ...
     yh_l,'b3_c yhat(-1)'; dyb_l,'kappa_c_gn dy_bar(-1)'; wb_l,'alpha_c_wb wb(-1)'; ...
     du_l,'alpha_c_du  D(urate)(-1)'}, dum, dumn, w_full, D);

%% ===== X4: the C2 transfer composite =======================================
R{end+1} = runspec('X4.A  LIVE C2 composite: wb + (w_T/w_L)*D(tr) as ONE regressor  [full]', y, ...
    {one,'(intercept)'; ecm_l,'b0_c ecm(-1)'; dc_l,'b1_c dln_c(-1)'; ig_l,'b2_c i_gap(-1)'; ...
     yh_l,'b3_c yhat(-1)'; dyb_l,'kappa_c_gn dy_bar(-1)'; wb_comp_l,'alpha_c_wb composite(-1)'}, ...
     dum, dumn, w_full, D);
R{end+1} = runspec('X4.B  FREE weights: wb(-1) and D(tr)(-1) separately  [full]', y, ...
    {one,'(intercept)'; ecm_l,'b0_c ecm(-1)'; dc_l,'b1_c dln_c(-1)'; ig_l,'b2_c i_gap(-1)'; ...
     yh_l,'b3_c yhat(-1)'; dyb_l,'kappa_c_gn dy_bar(-1)'; wb_l,'alpha_c_wb wb(-1)'; ...
     dtr_l,'free  D(tr)(-1)'}, dum, dumn, w_full, D);

%% ---- report ---------------------------------------------------------------
out = fullfile(here,'results_x1_consumption_sr.txt');
fid = fopen(out,'w');
pr = @(varargin) fprintf(fid, varargin{:});
pr('x1_consumption_sr -- consumption SR follow-up battery\n');
pr('generated %s\n', datestr(now));
pr('panel: f6_data.m (ABS abs_5206_87 / A2303940R / A2302915V + manual_data_quarterly.csv)\n');
pr('urate: dynare/supply_data.mat (CLEAN vintage -- NOT l2_data_layer_v2.mat)\n');
pr('transfers: ABS A2302924W deflated by A2303940R\n');
pr('units: LHS dln_c pp/q; regressors pp -> coefficients comparable with .mod DISPLAY values\n');
pr('inference: OLS SE and Newey-West HAC (Bartlett, 4 lags)\n');
pr('LIVE VALUES: b0_c=0.2006 b1_c=0.0100(clamped) b2_c=-0.71 b3_c=0.0265\n');
pr('             b_HtM=0.32  alpha_c_wb=0.18  a_c_u=0 (no Du leg)\n\n');
for i = 1:numel(R)
    s = R{i};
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
function s = runspec(title, y, cols, dum, dumn, mask, D)
X = []; names = {};
for i = 1:size(cols,1), X = [X, cols{i,1}]; names{end+1} = cols{i,2}; end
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
Lg = 4; S = (Xv.*e)'*(Xv.*e);
for l = 1:Lg
    w = 1 - l/(Lg+1);
    G = (Xv(l+1:end,:).*e(l+1:end))'*(Xv(1:end-l,:).*e(1:end-l));
    S = S + w*(G+G');
end
V = XtXi*S*XtXi * n/(n-k);
se_hac = sqrt(diag(V));
R2 = 1 - (e'*e)/sum((yv-mean(yv)).^2);
s = struct('title',title,'names',{names},'b',b,'se_ols',se_ols,'t_ols',b./se_ols, ...
           'se_hac',se_hac,'t_hac',b./se_hac,'R2',R2,'R2bar',1-(1-R2)*(n-1)/(n-k),'n',n);
end
