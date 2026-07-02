function res = estimate_public_capital(outfile)
%ESTIMATE_PUBLIC_CAPITAL  Fix B / b-full (GOVT_NONMARKET_WORKPLAN_2026-06-14):
%   public capital -> public-services CAPACITY channel for the non-market sector.
%   Grounds the two calibrated params of the public-capital PIM + capacity term:
%       dln_k_g    = (1-delta_k_g-g)*dln_k_g(-1) + (delta_k_g+g)*(dln_g-g_g)   [PIM]
%       dln_y_star_nmk += kappa_qk_g * dln_k_g(-1)                              [at-cost capacity]
%   from ABS 5204 (System of National Accounts), the three PUBLIC-SERVICES
%   industries (Public administration & safety, Education & training, Health
%   care & social assistance) that constitute the model's non-market sector:
%       delta_k_g  = CFC / K               (consumption of fixed capital / net capital stock)
%       kappa_qk_g = CFC / (COE + CFC)     (capital COST SHARE = output elasticity at cost)
%   Non-market output is measured at cost (output == COE + CFC), so the capital
%   cost share IS the production-function output elasticity (cost-minimisation).
%   Both are deterministic data ratios (no regression): a 5-year average.
%   Sources: abs_5204_compensation.xlsx, abs_5204_depreciation.xlsx,
%            abs_5204_net_capital_stock.xlsx  (all in data/abs_rba/, Table 5/13/...).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_public_capital.matport.txt');
end
root = auspac_root();
NYR = 5;   % trailing-years average window

% --- public-services (pubadm+edu+health) COE/CFC/K, summed over the 3 industries, from the
%     model-data CSV (single source of truth). get_series-by-ID replaces the raw col-index read:
%       COE = A3347667A+A3347707J+A3347748C   (5204 compensation of employees, cols 56/57/58)
%       CFC = A3347655T+A3347695K+A3347736V   (5204 consumption of fixed capital, cols 16/17/18)
%       K   = A3347684C+A3347724K+A3347765F   (5204 net capital stock, current prices, cols 193/198/203)
[yC, COE] = getsum_yr({'A3347667A','A3347707J','A3347748C'});
[yF, CFC] = getsum_yr({'A3347655T','A3347695K','A3347736V'});
[yK, K]   = getsum_yr({'A3347684C','A3347724K','A3347765F'});

% align on common years
yrs = intersect(intersect(yC, yF), yK);
gi = @(y, yy, vv) vv(arrayfun(@(t) find(yy==t,1), y));
COE = gi(yrs, yC, COE);  CFC = gi(yrs, yF, CFC);  K = gi(yrs, yK, K);

last = yrs(end-NYR+1:end);
li = ismember(yrs, last);
delta_annual = mean(CFC(li) ./ K(li));     % CFC/K, annual
delta_k_g    = delta_annual / 4;           % -> quarterly
kappa_qk_g   = mean(CFC(li) ./ (COE(li) + CFC(li)));   % capital cost share

res = struct('delta_k_g', delta_k_g, 'delta_annual', delta_annual, ...
             'kappa_qk_g', kappa_qk_g, 'y0', last(1), 'y1', last(end), ...
             'COE_last', COE(end), 'CFC_last', CFC(end), 'K_last', K(end));

L = {};
L{end+1} = 'Public-capital -> non-market-capacity channel (Fix B / b-full, workplan 2026-06-14)';
L{end+1} = 'ABS 5204 public-services industries: Public admin&safety + Education + Health care';
L{end+1} = 'delta_k_g = CFC/K ; kappa_qk_g = CFC/(COE+CFC) (capital cost share = at-cost output elasticity)';
L{end+1} = '';
L{end+1} = sprintf('   window = %d-%d (trailing %d-yr avg)', last(1), last(end), NYR);
L{end+1} = sprintf('   CFC/K (annual depreciation)   = %.4f /yr  -> delta_k_g = %.5f /q', delta_annual, delta_k_g);
L{end+1} = sprintf('   CFC/(COE+CFC) (capital share) = %.4f      -> kappa_qk_g = %.4f', kappa_qk_g, kappa_qk_g);
L{end+1} = '';
L{end+1} = sprintf('=> delta_k_g = %.5f CALIBRATED (data ratio; public-services CFC/K, ~%.1f%%/yr)', delta_k_g, delta_annual*100);
L{end+1} = sprintf('   kappa_qk_g = %.4f CALIBRATED (data ratio; at-cost capital share, no public user-cost FOC)', kappa_qk_g);
L{end+1} = 'Wiring: new dln_k_g PIM (driver = dln_g-g_g, public investment a fixed slice of G);';
L{end+1} = 'ln_K_g reporting leaf; dln_y_star_nmk += kappa_qk_g*dln_k_g(-1) (slow public-capacity hump).';

write_results(outfile, L);
end

function [yrs, vals] = local_yearsum(fn, cols)
% Sum the given columns of an ABS time-series workbook by calendar year of col-1 date.
C = readcell(fn, 'Sheet', 'Data1');
nr = size(C, 1);
isdate = false(nr, 1);
for r = 1:nr
    isdate(r) = isa(C{r,1}, 'datetime');
end
dr = find(isdate);
yy = zeros(numel(dr), 1);
ss = zeros(numel(dr), 1);
for i = 1:numel(dr)
    r = dr(i);
    yy(i) = year(C{r,1});
    s = 0;
    for c = cols
        v = C{r, c};
        if isnumeric(v) && isscalar(v) && ~isnan(v), s = s + v; end
    end
    ss(i) = s;
end
% one row per year (ABS annual; guard duplicates)
[yrs, ~, ic] = unique(yy);
vals = accumarray(ic, ss);
end

function [yrs, vals] = getsum_yr(ids)
% Sum the given get_series IDs by calendar year (public-services 3-industry sum), sourcing from
% the model-data CSV (single source of truth). Byte-identical replacement for the former
% local_yearsum() col-index read of the raw ABS 5204 workbooks (each ID is one industry column).
    if isempty(which('get_series')), addpath(fullfile(fileparts(mfilename('fullpath')), '..')); end
    yrs = []; vals = [];
    for k = 1:numel(ids)
        [d, v] = get_series(ids{k}); ok = ~isnan(v); y = year(d(ok)); v = v(ok);
        if k == 1
            yrs = y; vals = v;
        else
            [yrs, ia, ib] = intersect(yrs, y); vals = vals(ia) + v(ib);
        end
    end
end
