function R = estimate_pq_ulc_ec()
%ESTIMATE_PQ_ULC_EC  Item C (2026-07-04 close-out): does the PRICE side error-correct the labour share?
%   ADL: piQ_t = c + rho*piQ_{t-1} + gamma_ulc_lvl*lshare_{t-1} (+2 lags dpi). Expected gamma>0
%   (labour share above trend = marginal cost above price -> price inflation rises, restoring the markup).
%   Land in pQ_level_nm only if significant at 10% with the right sign; else the wage-side EC
%   (lambda_rw_lvl) remains the sole labour-share anchor (sufficient for stationarity).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here,'matlab_io')); addpath(fullfile(here,'..','pac_helpers'));
root = auspac_root(); dr = fullfile(root,'data');
[yq_coe, COE] = get_series_yq('A2302915V');
[yq_py,  PY ] = get_series_yq('A2303730T');
[yqY,    Yv ] = load_abs_csv_col(fullfile(dr,'abs_rba','abs_5206_vol.csv'), 124);
kC=isfinite(COE); kP=isfinite(PY); kY=isfinite(Yv);
[k1, coe, py, yv] = align_quarters(yq_coe(kC),COE(kC), yq_py(kP),PY(kP), yqY(kY),Yv(kY));
ls = log(coe ./ (py/100 .* yv)); ls = ls - mean(ls);
dpq = 100*diff(log(py));                        % GDP-deflator inflation %/q
i93 = find(k1 >= 1993*4+1, 1);
ls93 = ls(i93:end); dp93 = dpq(i93-1+1:end);    % dpq(t) pairs with k1(t+1); align via same trim
n = min(numel(ls93), numel(dp93)); ls93=ls93(1:n); dp93=dp93(1:n);
y = dp93(3:end); T=numel(y);
X = [ones(T,1), dp93(2:end-1), dp93(1:end-2), 100*ls93(2:end-1)];
Rg = ols_full(X, y);
fprintf('piQ ADL 1993+ (n=%d): rho1=%.3f rho2=%.3f  gamma_ulc_lvl=%+.4f (t=%+.2f)  R2=%.3f\n', ...
    Rg.n, Rg.b(2), Rg.b(3), Rg.b(4), Rg.tstat(4), Rg.R2);
ok = Rg.b(4) > 0 && Rg.tstat(4) > 1.65;
if ok, v='LAND (half estimate)'; else, v='KEEP DEFERRED (wage-side EC remains sole anchor)'; end
fprintf('VERDICT: %s\n', v);
R = struct('gamma',Rg.b(4),'t',Rg.tstat(4),'verdict',v);
fid=fopen(fullfile(here,'results_pq_ulc_ec.txt'),'w');
fprintf(fid,'piQ<-lshare ADL 1993+: gamma=%+.4f t=%+.2f R2=%.3f n=%d -> %s\n',Rg.b(4),Rg.tstat(4),Rg.R2,Rg.n,v);
fclose(fid);
end
