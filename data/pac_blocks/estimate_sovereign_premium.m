function res = estimate_sovereign_premium(outfile)
%ESTIMATE_SOVEREIGN_PREMIUM  Government debt -> AU 10y bond yield (Stage 3.2 sovereign-premium channel, D).
%   ECB-MC's keystone has the 10y yield (DE_CP_10Y) load debt-to-GDP (DE_DB2YEN_DM) -- a sovereign-risk premium.
%   This tests it on AU data: does the AGS 10y yield rise with Commonwealth net debt, beyond the rate cycle?
%       AU_10y = c + b*AU_2y + kappa_sov*(net_debt/GDP)        (AU_2y controls for the expected-rate path/cycle)
%   plus a robustness spread spec: (AU_10y - AU_2y) = c + kappa_sov*(net_debt/GDP).
%   Data: RBA F2 (AU 2y col2 + 10y col5, daily -> quarterly avg, 2013+); ABS 5232 T28 general-government net
%   financial worth = total financial assets - total liabilities (closing, 1988+); nominal GDP = 5206 CVM x IPD.
%   Sample is bound by F2 (2013Q2+, ~50q). CAVEAT: short + globally-confounded (AGS tracks global yields), and the
%   true AU sovereign premium is small (AAA, low-moderate debt).
%   RESULT (2026-06-15): DATA-REJECTED / NEGLIGIBLE. Level spec kappa_sov=-0.008 (t=-0.87, wrong sign, the 2y
%   explains 92% of the 10y); spread spec +0.005 (t=0.67, right sign but insignificant, ~0.5bp per pp of net
%   debt/GDP -- economically trivial vs the euro-area peripheral premia ECB-MC carries). => the debt->i_10y leg is
%   NOT supported for AU; keep kappa_sov=0 (calibrate tiny + disclose if ever wired). Australia is AAA: the market
%   prices negligible default risk on AGS, so debt levels do not move the yield beyond the global/rate cycle.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_sovereign_premium.matport.txt');
end
root = auspac_root();

% --- RBA F2: AU 2y (csv field 2) + 10y (field 5), daily -> quarterly average.
%     KEPT RAW (not get_series): the original averages only the days on which BOTH the 2y and 10y
%     are quoted (joint day-filter). That cannot be reproduced from the model-data CSV, which stores
%     the per-column quarterly average, not the daily observations. Verified: migrating it shifts
%     kappa_sov (-0.0079 -> -0.0074), so the daily read stays. The 5232/GDP legs below DO migrate. ---
addpath(fullfile(here, 'matlab_io'));                       % get_series_yq for the 5232/GDP legs below
F = readcell(fullfile(root, 'data', 'abs_rba', 'rba_f2_capital_market_yields.csv'));
key = []; y2 = []; y10 = [];
for i = 1:size(F,1)
    c = F{i,1}; d = NaT;
    if isdatetime(c), d = c;
    elseif ischar(c) || isstring(c)
        s = char(string(c));
        if ~isempty(regexp(s, '^\d{1,2}-[A-Za-z]{3}-\d{4}$', 'once'))
            try, d = datetime(s, 'InputFormat', 'dd-MMM-yyyy', 'Locale', 'en_US'); catch, end
        end
    end
    if isnat(d), continue; end
    v2 = F{i,2}; v10 = F{i,5};
    if isnumeric(v2) && isnumeric(v10) && isscalar(v2) && isscalar(v10) && ~isnan(v2) && ~isnan(v10)
        key(end+1,1) = year(d)*4 + ceil(month(d)/3); y2(end+1,1) = v2; y10(end+1,1) = v10; %#ok<AGROW>
    end
end
uq = unique(key); Q2 = zeros(numel(uq),1); Q10 = zeros(numel(uq),1);
for k = 1:numel(uq), m = key==uq(k); Q2(k) = mean(y2(m)); Q10(k) = mean(y10(m)); end

% --- ABS 5232 general-government financial assets/liabilities ($m), model-data CSV ---
[ya, FA] = get_series_yq('A3407213K'); okA=~isnan(FA); ya=ya(okA); FA=FA(okA);   % Total financial assets
[yl, LI] = get_series_yq('A3422327R'); okL=~isnan(LI); yl=yl(okL); LI=LI(okL);   % Total financial liabilities

% --- nominal GDP = CVM GDP (5206 vol.csv col 124, redirected) x GDP IPD/100 ---
[yg, GDPcvm] = load_abs_csv_col(fullfile(root,'data','abs_rba','abs_5206_vol.csv'), 124);
[yi, IPD] = get_series_yq('A2303730T'); okI=~isnan(IPD); yi=yi(okI); IPD=IPD(okI);   % GDP IPD (Index Numbers)

[K, c10, c2, faa, lia, gcvm, ipd] = align_quarters(uq,Q10, uq,Q2, ya,FA, yl,LI, yg,GDPcvm, yi,IPD);
nfw = faa - lia;                 % general-govt net financial worth ($m); negative = net debtor
ngdp = gcvm .* ipd / 100;        % nominal GDP ($m)
ndr = -nfw ./ (4*ngdp) * 100;    % net debt (= -NFW) as % of annual nominal GDP

R  = ols_full([ones(numel(K),1), c2, ndr], c10);          % level spec
Rs = ols_full([ones(numel(K),1), ndr], c10 - c2);         % spread spec
res = struct('kappa_sov_lvl', R.b(3), 't_lvl', R.tstat(3), 'b_2y', R.b(2), 'R2_lvl', R.R2, ...
             'kappa_sov_spread', Rs.b(2), 't_spread', Rs.tstat(2), 'R2_spread', Rs.R2, 'n', R.n, ...
             'ndr_start', ndr(1), 'ndr_end', ndr(end));

L = {};
L{end+1} = 'Government debt -> AU 10y yield: sovereign-premium channel (Stage 3.2, ECB-MC DE_CP_10Y<-DE_DB2YEN)';
L{end+1} = 'AU_10y = c + b*AU_2y + kappa_sov*(net_debt/GDP)  [+ spread (10y-2y) robustness]';
L{end+1} = 'data: RBA F2 (AU 2y/10y, qtrly avg, 2013+); ABS 5232 T28 gen-govt NFW; nominal GDP = 5206 CVM x IPD';
L{end+1} = '';
L{end+1} = sprintf('   kappa_sov (level, ctrl AU_2y) = %+.4f  (t=%.2f)  [b_2y=%.3f, R2=%.3f]', R.b(3), R.tstat(3), R.b(2), R.R2);
L{end+1} = sprintf('   kappa_sov (spread 10y-2y)     = %+.4f  (t=%.2f)  [R2=%.3f]', Rs.b(2), Rs.tstat(2), Rs.R2);
L{end+1} = sprintf('   net-debt/GDP %.1f%% -> %.1f%% ; n=%d (2013Q2+)', ndr(1), ndr(end), R.n);
L{end+1} = '';
L{end+1} = 'VERDICT: DATA-REJECTED / NEGLIGIBLE. Level spec wrong-signed+insignificant (the AU 2y explains 92% of the';
L{end+1} = '10y -- global/rate cycle dominates); spread spec right-signed but insignificant + economically trivial';
L{end+1} = '(~0.5bp per pp of net debt/GDP). Australia is AAA: AGS yields track global rates, not AU debt levels.';
L{end+1} = '=> keep kappa_sov=0 (the debt->i_10y leg is not AU-supported; calibrate tiny + disclose if ever wired).';

write_results(outfile, L);
end
