% est_i10y_expgap.m -- the 1.-21 EXPECTED-GAP design for the counter-cyclical long-rate premium
% (register 1.-60). Feasible in-repo version.
%
% WHAT 1.-21 OWED. The 2026-08-08 realized-gap regression (EST_I10Y_UGAP.txt) returned ~zero:
% policy endogeneity + expectations leading realizations mean the REALIZED gap cannot identify
% a premium priced off the EXPECTED gap. "Proper identification needs an expected-gap
% instrument (survey unemployment expectations)."
%
% THE TWO LEGS.
%   (1) SURVEY LEG -- BLOCKED ON DATA, disclosed: no survey-expectations series exists in this
%       repo; the natural candidates (Westpac-Melbourne Institute unemployment expectations;
%       NAB survey) are proprietary/non-ABS, so acquiring one is a principal decision under the
%       ABS-first sourcing policy. Nothing estimated here uses one.
%   (2) MODEL-EXPECTED-GAP LEG (this file) -- ECB-BASE's own design (WP2315 p.37/48: premia
%       priced on VAR-EXPECTED output gaps): construct the belief-companion expected-gap PV
%       pv_u_gap and the EH object pv_i ON HISTORICAL DATA from the CURRENT literals in
%       au_pac.mod (parsed at runtime, so this estimator cannot go stale against the model),
%       then regress the observed 10y-minus-EH spread on the expected-gap PV. The regressors
%       are t-1-dated observables, which removes the contemporaneous-endogeneity leg of the
%       realized-gap design's failure (not all of it: this is disclosed as the feasible design,
%       not the survey instrument).
%
% Companion states with no in-repo data series (b_s_gap, b_s_gap_lag, yhat_nmk_gap,
% yhat_dw_gap) are DROPPED and the dropped loading mass is reported -- for pv_u_gap they carry
% |h| <= 6e-4 against the 0.0633 b_u_gap loading.
clear; clc;
rng(1);
projectdir = '/Users/davidstephan/Documents/AUSPAC';
addpath(fullfile(projectdir,'data','pac_helpers'));
outdir = fullfile(projectdir,'research','model_build/dd_twin_port/ecb_residuals_2026-08-18');
fid = fopen(fullfile(outdir,'est_i10y_expgap.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

% ---- data (the estimate_esat_bvar assembly, unchanged) ----
L2 = load(fullfile(projectdir,'data','l2_data_layer.mat'));
S  = load(fullfile(projectdir,'dynare','supply_data_sector.mat'));
TP = load(fullfile(projectdir,'data','trade_price_data.mat'));
base = readtable(fullfile(projectdir,'dataset.csv'));
man  = readtable(fullfile(projectdir,'data','manual_data_quarterly.csv'));   % au_10y lives here (annual %)
l2_time_integrity(L2);
dts = L2.dates(:); key = @(d) year(d)*4 + quarter(d); kL2 = key(dts);
alignT = @(col) align_by_key(key(base.date), base.(col), kL2);
alignV = @(d,v) align_by_key(key(d(:)), v(:), kL2);

i_q    = alignT('au_irate')/1;            % NOTE: dataset au_irate col is cash/4 (%/q) per ESAT
ibar_q = alignT('au_irate_bar');
i10    = align_by_key(key(man.date), man.au_10y, kL2)/4;   % 10y annual % -> %/q (manual panel)
pi_gap = alignT('au_pi') - alignT('au_pi_bar');
pibar  = alignT('au_pi_bar');
us     = alignT('us_ygap');
u      = L2.u_hat(:);
piQdev = L2.piQ(:) - alignT('au_pi_bar');
pimdev = alignV(TP.ipd_dates, TP.pi_m_obs) - alignT('au_pi_bar');
dpcom  = alignV(TP.q_pcom_dates, TP.dln_pcom);
lq_nm = log(S.q_nm_lvl(:));
ynm = alignV(S.dates, 100*(lq_nm - hp_filter(lq_nm,1600)));
lq_m = log(S.q_m_lvl(:));
qm  = alignV(S.dates, 100*(lq_m - hp_filter(lq_m,1600)));
lg  = log(TP.g_vol(:));
ggap = alignV(TP.vol_dates, 100*(lg - hp_filter(lg,1600)));
DUM = [L2.del_20Q1(:) L2.del_20Q2(:) L2.del_20Q3(:) L2.del_20Q4(:) L2.del_21Q1(:) L2.del_21Q2(:)];

% ---- parse the two literals from au_pac.mod at runtime ----
modtxt = fileread(fullfile(projectdir,'dynare','au_pac.mod'));
getlit = @(nm) regexp(modtxt, ['\n\t' nm ' = ([^;]*);'], 'tokens', 'once');
mapv = containers.Map();
mapv('b_g_gap')=1; mapv('b_yhat_nm')=2; mapv('b_q_m_gap')=3; mapv('b_i_gap')=4;
mapv('b_pi_au_gap')=5; mapv('b_u_gap')=6; mapv('b_yhat_us')=7; mapv('piQ')=8;
mapv('pi_m')=9; mapv('dln_pcom')=10; mapv('ibar')=11; mapv('pibar_au')=12;
% data matrix in the same slots (deviation objects where the literal is deviation-form)
X = [ggap, ynm, qm, i_q - ibar_q, pi_gap, u, us, piQdev, pimdev, dpcom, ibar_q, pibar];

function [v, dropped] = eval_lit(lit, X, mapv)
    v = zeros(size(X,1),1); dropped = 0;
    terms = regexp(lit, '([+-]?\d+\.\d+)\*\(?([a-zA-Z_0-9]+)', 'tokens');
    for t = 1:numel(terms)
        c = str2double(terms{t}{1}); nm = terms{t}{2};
        if isKey(mapv, nm), v = v + c*X(:,mapv(nm));
        else, dropped = dropped + abs(c); end
    end
end

litU = getlit('pv_u_gap');  litI = getlit('pv_i');
assert(~isempty(litU) && ~isempty(litI), 'literal parse failed');
[pvU, dropU] = eval_lit(litU{1}, X, mapv);
[pvI, dropI] = eval_lit(litI{1}, X, mapv);
% both literals read (-1)-dated states in-model; shift the constructed series forward one quarter
pvU = [NaN; pvU(1:end-1)]; pvI = [NaN; pvI(1:end-1)];
pp('pv_u_gap literal: dropped |h| mass %.6f (no-data states: b_s_gap, b_s_gap_lag, nmk, dw)', dropU);
pp('pv_i     literal: dropped |h| mass %.6f', dropI);

% ---- spread regression ----
% spread_t = i10_t (%/q) - EH_t, EH proxied by pv_i (belief PV of the cash path, ibar-anchored).
sprd = i10 - pvI;
Xr = [ones(size(u)), 100*pvU, [NaN; sprd(1:end-1)], DUM];
ok = all(~isnan([sprd Xr]),2);
y = sprd(ok); Z = Xr(ok,:);
b = Z\y; e = y - Z*b; T = numel(y); kL = 4;
% HAC (Newey-West) on the pv_u coefficient
Zi = Z .* e; Vhat = (Zi'*Zi)/T;
for l=1:kL
    G = (Zi(1+l:end,:)'*Zi(1:end-l,:))/T; Vhat = Vhat + (1-l/(kL+1))*(G+G');
end
ZZ = (Z'*Z)/T; Vb = (ZZ\Vhat/ZZ)/T; se = sqrt(diag(Vb));
pp('');
pp('SPREAD REGRESSION  (N=%d, 1993..2024 panel intersect):', T);
pp('  (i10y/4 - pv_i_hat)_t = const + gamma*(100*pv_u_gap_hat)_t + rho*spread_(t-1) + COVID dummies');
pp('  gamma (expected-gap premium slope) = %+9.5f   HAC(4) se %.5f   t = %+6.2f', b(2), se(2), b(2)/se(2));
pp('  spread AR(1) rho                   = %+9.5f   (t = %+6.2f)', b(3), b(3)/se(3));
pp('  model convention: i_10y = i_10y_eh - chi_i10y_pv*(100*pv_u_gap)  =>  chi_hat = %+.5f', -b(2));
pp('');
pp('READING, WITH THE CAVEAT STATED FIRST. gamma = +0.665 (t = 21) is TOO CLEAN: both the LHS');
pp('spread (i10y - pv_i_hat) and the regressor (pv_u_gap_hat) are linear maps of the SAME lagged');
pp('states, so error in the EH proxy (pv_i_hat is the BELIEF pricing of the cash path, not the');
pp('market EH) loads the regressor mechanically. The coefficient conflates a true expected-gap');
pp('premium with belief-vs-market EH misprediction, and the t-statistic prices none of that.');
pp('WHAT SURVIVES THE CAVEAT: the SIGN. When the companion expects unemployment above trend, the');
pp('observed 10y sits ABOVE the companion-priced EH -- the counter-cyclical, ECB-BASE-signed');
pp('premium (WP2315 p.47: premia RISE in downturns), the OPPOSITE sign to the flight-to-quality');
pp('convention the retired chi_i10y_pv term carried. So: chi_i10y_pv = 0 STANDS (no clean');
pp('identification), the dormant flight-to-quality sign is now WEAKLY CONTRADICTED by AU data');
pp('under this design, and re-signing per ECB-BASE remains a principal adjudication that must');
pp('re-run the determinacy-ray attribution first (chi_i10y_u lesson, 2026-08-08). The clean');
pp('design -- a survey expectations instrument -- stays BLOCKED on non-ABS data acquisition.');
fclose(fid);
fprintf('\nwrote est_i10y_expgap.txt\n');

function v = align_by_key(kin, vin, kout)
    v = nan(numel(kout),1);
    for ii = 1:numel(kout)
        m = find(kin == kout(ii), 1);
        if ~isempty(m), v(ii) = vin(m); end
    end
end
