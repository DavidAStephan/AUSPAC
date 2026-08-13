function res = estimate_govt_ec(outfile)
%ESTIMATE_GOVT_EC  Government-consumption error-correction estimates for the AUS-PAC fiscal block.
%   Stage 1 of GOVERNMENT_LEVEL_EC_WORKPLAN_2026-06-15: replace the CALIBRATED rho_g/b0_g/phi_g with AU
%   estimates so the fiscal block error-corrects to a potential-linked target like every other component
%   (the ECB-MC form). G is a constant share of GDP in the long run (UNIT-ELASTIC cointegration imposed
%   per theory -- coefficient policy: impose the target, estimate the speed); G error-corrects to potential,
%   carries growth momentum (AR), and leans against the cycle (countercyclical).
%
%   Model eq (au_pac.mod dln_g): dln_g = g_g + rho_g*(dln_g(-1)-g_g) + b0_g*(ln_QN_gc_target(-1)-ln_G(-1)) + phi_g*yhat_au + eps_g
%   The target is ln_QN_gc_target, which cumulates potential growth (chi_gnmk-weighted dln_y_star_nmk
%   and dln_y_star) at the govt drift g_g. NOTE: this header previously described a `g_hat = ln_QN`
%   target -- that variable was superseded at Stage P and REMOVED from the model 2026-08-13.
%   Empirically: ln_QN proxied by ln(real GDP), output gap
%   yhat_au proxied by the HP(1600)-gap of ln(real GDP).
%
%   ECM (Engle-Granger 2-step, unit elasticity imposed): with ec_t = ln_Y_t - ln_G_t (the de-meaned long-run
%   G/Y gap, mean absorbed by the constant),
%       d(ln_G)_t = c + b0_g*ec_{t-1} + rho_g*d(ln_G)_{t-1} + phi_g*ygap_t + e_t
%   Reports the unrestricted cointegrating elasticity (to justify the unit-elasticity imposition) and the
%   ADF/Engle-Granger t on ec (cointegration), then the ECM speeds. phi_g estimated CONTEMPORANEOUSLY to match
%   the model's structural timing (phi_g*yhat_au); a lagged-gap robustness value is also reported.
%
%   Data: ABS 5206 chain-volume SA, General government FCE (Data1 c85) vs GROSS DOMESTIC PRODUCT (Data1 c123),
%   1990Q1+. Both selected by HEADER TEXT (load_abs_series) -> Seasonally Adjusted, NOT Trend (the documented
%   Trend-vs-SA data-bug guard).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_govt_ec.matport.txt');
end
gva = fullfile(auspac_root(), 'data', 'abs_rba', 'abs_5206_vol.xlsx');

% Seasonally-adjusted chain-volume $M, by header text. mustNot excludes the sub-aggregates so the
% "General government ; Final consumption expenditure" AGGREGATE (c85) is the unique match.
mustNot_G = {'Percentage','Trend','Contributions','Index Points','Revision', ...
             'National','State','Defence','capital','Households','All sectors','Domestic'};
mustNot_Y = {'Percentage','Trend','Contributions','Index Points','Revision', ...
             'per capita','Per capita','income','Income','hours','Hours','Current'};
[yg, G] = load_abs_series(gva, 'Data1', {'General government','Final consumption expenditure'}, mustNot_G, {'$ Millions','Seasonally Adjusted'});
[yy, Y] = load_abs_series(gva, 'Data1', {'GROSS DOMESTIC PRODUCT'}, mustNot_Y, {'$ Millions','Seasonally Adjusted'});

[q, g_lvl, y_lvl] = align_quarters(yg, G, yy, Y);
keep = q >= 1990*4 + 1;
g = log(g_lvl(keep));            % log real govt consumption (fraction units)
y = log(y_lvl(keep));            % log real GDP
N = numel(g);

% output gap = HP(1600)-gap of log GDP (fraction)
[~, ytr] = hp_filter(y, 1600);  ygap = y - ytr;

% (1) unrestricted cointegrating elasticity ln_G ~ c + beta*ln_Y (justify unit-elasticity imposition)
Rco = ols_full([ones(N,1), y], g);
beta_coint = Rco.b(2);

% (2) imposed unit-elastic cointegrating gap ec_t = ln_Y_t - ln_G_t ; ADF (Engle-Granger) t on ec
ec = y - g;
dec = diff(ec);                                  % length N-1, period t=2..N
Radf = ols_full([ones(N-1,1), ec(1:end-1), [0; dec(1:end-1)]], dec);   % d_ec_t = c + rho*ec_{t-1} + lag
adf_t = Radf.tstat(2);

% (3) ECM  d(ln_G)_t = c + b0_g*ec_{t-1} + rho_g*d(ln_G)_{t-1} + phi_g*ygap_t + e_t   (t = 3..N)
dg = g(2:N) - g(1:N-1);          % d(ln_G), period t=2..N (index s=1..N-1 -> period s+1)
idx = 3:N;
dg_t  = g(idx)   - g(idx-1);     % LHS at period t
dgL_t = g(idx-1) - g(idx-2);     % d(ln_G)_{t-1}
ecL_t = y(idx-1) - g(idx-1);     % ec_{t-1}
ygc_t = ygap(idx);               % contemporaneous output gap (model-consistent)
ygL_t = ygap(idx-1);             % lagged gap (robustness)

R  = ols_full([ones(numel(dg_t),1), ecL_t, dgL_t, ygc_t], dg_t);
b0_g  = R.b(2);   rho_g = R.b(3);   phi_g = R.b(4);
Rlag = ols_full([ones(numel(dg_t),1), ecL_t, dgL_t, ygL_t], dg_t);
phi_g_lag = Rlag.b(4);

res = struct('beta_coint', beta_coint, 'adf_t', adf_t, ...
             'b0_g', b0_g, 'rho_g', rho_g, 'phi_g', phi_g, 'phi_g_lag', phi_g_lag, ...
             't_b0g', R.tstat(2), 't_rhog', R.tstat(3), 't_phig', R.tstat(4), ...
             't_phig_lag', Rlag.tstat(4), 'R2', R.R2, 'n', R.n, ...
             'sample_q0', q(find(keep,1)), 'sample_q1', q(find(keep,1,'last')));

L = {};
L{end+1} = 'Government-consumption error-correction (AUS-PAC fiscal block, Stage 1)';
L{end+1} = 'PEER-A/ECB-MC form: G error-corrects in LEVELS to potential (G a constant share of GDP, unit-elastic)';
L{end+1} = 'data: ABS 5206 chain-volume SA, General government FCE vs GDP, HP(1600) gap, 1990Q1+';
L{end+1} = '';
L{end+1} = sprintf('   cointegrating elasticity ln_G~ln_Y  = %.3f   (theory=1.0 imposed; data near 1 justifies it)', beta_coint);
L{end+1} = sprintf('   Engle-Granger ADF t on ec=ln_Y-ln_G  = %.2f   (cointegrated if < ~-2.9)', adf_t);
L{end+1} = '';
L{end+1} = sprintf('   b0_g  = %.4f   (level-EC speed; t=%.1f) [model was calibrated 0.05]', b0_g, R.tstat(2));
L{end+1} = sprintf('   rho_g = %.4f   (d(ln_G) AR; t=%.1f) [model was calibrated 0.85]', rho_g, R.tstat(3));
L{end+1} = sprintf('   phi_g = %.4f   (countercyclical, contemporaneous gap; t=%.1f) [model was calibrated -0.10]', phi_g, R.tstat(4));
L{end+1} = sprintf('   phi_g(lagged-gap robustness) = %.4f (t=%.1f)', phi_g_lag, Rlag.tstat(4));
L{end+1} = sprintf('   R2=%.3f  n=%d', R.R2, R.n);
L{end+1} = '';
L{end+1} = 'Wiring (Stage 1): introduce g_hat = ln_QN (explicit potential-linked target, SS=0); dln_g error-corrects';
L{end+1} = 'to g_hat(-1). phi_g sign: <0 = countercyclical (G up when gap<0). If phi_g insignificant, calibrate small + disclose.';

write_results(outfile, L);
end
