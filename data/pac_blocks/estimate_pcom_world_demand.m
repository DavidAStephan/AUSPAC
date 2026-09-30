function res = estimate_pcom_world_demand(outfile)
%ESTIMATE_PCOM_WORLD_DEMAND  T2.4 (roadmap 2026-06-11, G5): world-demand
%   upgrade of the commodity-price law. The live law is
%       dln_pcom = rho_pcom*lag + 0.10*yhat_us + eps,  rho=0.42 OLS, the
%   0.10 CALIBRATED and "China inexpressible". Estimated here:
%       dln_pcom = rho_pcom*lag + b_us*yhat_us + b_cn*cn_gap(-1) + eps
%   cn_gap = HP-gap of China industrial production yoy (FRED/OECD-MEI
%   CHNPRINTO01IXPYM, monthly 1999-2023m11 DISCONTINUED -> quarterly mean;
%   data/fred_china_ip_yoy.csv, downloaded 2026-06-11). The 2003-08
%   superboom and 2014-15 slowdown identify the China leg. cn_gap enters
%   the MODEL as an exogenous AR leaf (production law only — the belief
%   dln_pcom stays the coarse AR, the roadmap's sanctioned relabel:
%   beliefs already omit even the yhat_us leg).
%   Index: RBA i02 col 2 A$ (GRCPAIAD) — the SAME index every pcom
%   estimator in-repo uses (M9 comgap, capital-elasticity control).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_pcom_world_demand.matport.txt');
end
root = auspac_root();

% RBA i02 col-2 A$ commodity index (GRCPAIAD), quarterly mean -- via get_series
% (single source of truth). get_series returns datetimes; rebuild the year*4+quarter
% key and drop the NaN-padded quarters so (yq_c, cv) match load_commodity_quarterly.
[dt_c, cv] = get_series('GRCPAIAD');
ok_c = ~isnan(cv);
yq_c = year(dt_c(ok_c))*4 + quarter(dt_c(ok_c));
cv   = cv(ok_c);
dpc_all = 100 * diff(log(cv));
yq_d = yq_c(2:end);

E = load(fullfile(root, 'archive', 'estimation_data.mat'));
yus = E.yhat_us(:);
yq_e = (1994*4+3:1994*4+2+numel(yus))';

% China IP yoy index (FRED CHNPRINTO01IXPYM), quarterly mean -- via get_series.
% get_series already stores the omitnan quarterly mean (byte-identical to the old
% monthly->quarter block); rebuild the year*4+quarter key and drop NaN-padded quarters.
[dt_cn, v_cn] = get_series('CHNPRINTO01IXPYM');
ok_cn = ~isnan(v_cn);
uq  = year(dt_cn(ok_cn))*4 + quarter(dt_cn(ok_cn));
cnq = v_cn(ok_cn);
lncn = log(cnq);                          % yoy index (100 = flat): log ~ yoy growth
[~, g] = hp_filter(lncn, 1600);
cn_gap = 100 * g;                         % pp deviation of China IP yoy from trend
yq_cn = uq;

% common sample (estimation window x China availability)
[keys, dpc, yu] = align_quarters(yq_d, dpc_all, yq_e, yus);
[tfc, locc] = ismember(keys, yq_cn);
cg = nan(numel(keys), 1); cg(tfc) = cn_gap(locc(tfc));

y  = dpc(2:end);
X3 = [dpc(1:end-1), yu(2:end), cg(1:end-1)];
R3 = ols_full(X3, y);
X2 = [dpc(1:end-1), yu(2:end)];           % no-China diagnostic (the live form, b_us freed)
R2_ = ols_full(X2, y);

res = struct('rho_pcom', R3.b(1), 'b_us', R3.b(2), 'b_cn', R3.b(3), ...
             'sd', R3.sd, 'N', R3.n, 'rho_noCN', R2_.b(1), 'b_us_noCN', R2_.b(2));

% China gap own-AR (for the cn_gap leaf)
vcn = ~isnan(cg);
Rcn = ols_full(cg([vcn(2:end); false]), cg([false; vcn(2:end)]));   % placeholder; redone below
cgv = cg(vcn);
Rcn = ols_full(cgv(1:end-1), cgv(2:end));

L = {};
L{end+1} = 'Commodity-price world-demand law (T2.4 / G5, roadmap 2026-06-11)';
L{end+1} = 'dln_pcom = rho*lag + b_us*yhat_us + b_cn*cn_gap(-1) + eps   [A$ ICP %/q; cn_gap pp]';
L{end+1} = 'China: FRED CHNPRINTO01IXPYM yoy-index (1999-2023m11, OECD-MEI discontinued), HP-gap';
L{end+1} = '';
L{end+1} = sprintf('[with China] rho_pcom=%.4f (t=%+.2f)  b_us=%.4f (t=%+.2f)  b_cn=%.4f (t=%+.2f)', ...
                   R3.b(1), R3.tstat(1), R3.b(2), R3.tstat(2), R3.b(3), R3.tstat(3));
L{end+1} = sprintf('             R2=%.3f DW=%.2f N=%d  std(eps_pcom)=%.4f %%/q', R3.R2, R3.dw, R3.n, R3.sd);
L{end+1} = sprintf('[no China ]  rho_pcom=%.4f (t=%+.2f)  b_us=%.4f (t=%+.2f)  R2=%.3f N=%d std=%.4f', ...
                   R2_.b(1), R2_.tstat(1), R2_.b(2), R2_.tstat(2), R2_.R2, R2_.n, R2_.sd);
L{end+1} = sprintf('[cn leaf  ]  rho_cn = %.4f (t=%+.2f)  std(eps_cn)=%.4f pp  AR(1) of the China IP-yoy HP-gap, N=%d', ...
                   Rcn.b(1), Rcn.tstat(1), Rcn.sd, Rcn.n);
L{end+1} = '';
L{end+1} = 'Writeback decision per significance: b_cn leg + cn_gap AR leaf into the PRODUCTION';
L{end+1} = 'law only; the BELIEF dln_pcom stays the coarse AR at the re-estimated rho_pcom';
L{end+1} = '(beliefs already omit the yhat_us leg — same approximation class; eps_pcom is the';
L{end+1} = 'residual world-demand shock, the roadmap relabel). sigma_pcom: calibrated 3.0 -> residual std.';

write_results(outfile, L);
end
