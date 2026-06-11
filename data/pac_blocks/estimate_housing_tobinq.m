function res = estimate_housing_tobinq(outfile)
%ESTIMATE_HOUSING_TOBINQ  T1.6 (roadmap 2026-06-11, G4/B7): proper Tobin-Q —
%   the housing-investment price term becomes PRICE-TO-COST. The live host
%   carries b_ph_ih*ph_gap(-1) (price level only); true Tobin-Q is house
%   price RELATIVE TO CONSTRUCTION COST: q = RPPI / P_IH (the CPI deflators
%   cancel in the ratio). The 2021-24 construction-cost surge is exactly the
%   episode the price-only regressor mis-reads (prices rose but costs rose
%   faster -> building was NOT profitable -> approvals stalled).
%   Same regression skeleton as estimate_housing_investment_structural.m
%   (matched form), with the price regressor swapped:
%       dln_ih = c + rho*dln_ih(-1) + a_y*ygap(-1) + b_ph_ih*qtob_gap(-1)
%                + a_uc*rmort_gap(-1)
%   qtob_gap = 100*HP-gap(ln RPPI - ln P_IH_dwellings_defl), ABS 5206 IPD.
%   In-model the regressor is ph_gap(-1) - (p_IH_level(-1)-p_C_level(-1))/100
%   (real construction-cost deviation; EXPLICIT /100 — p_*_levels are
%   percent-class accumulators, ph_gap is fraction) — the report-only p_IH
%   ECM becomes live forcing.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_housing_tobinq.matport.txt');
end
root = auspac_root();

T0 = readtable(fullfile(root, 'data', 'dwelling_data_quarterly.csv'), 'VariableNamingRule', 'preserve');
yq_I = double(T0.('year'))*4 + double(T0.('quarter'));
Iv = double(T0.('I_dw_cvm_sa'));
kI = ~isnan(Iv);

[yq_ph, phv] = load_macro_csv(fullfile(root, 'data', 'house_price_spliced.csv'), 'ph_spliced');
[yq_m, mv]   = load_macro_csv(fullfile(root, 'data', 'au_mortgage_rate_q.csv'), 'mortgage_rate_ann_pct');
dsf = fullfile(root, 'dataset.csv');
[yq_yg, ygv] = load_macro_csv(dsf, 'au_ygap');
[yq_pi, piv] = load_macro_csv(dsf, 'au_pi');

% dwellings GFCF deflator (ABS 5206 IPD Data1, as in estimate_houseinv_deflator_ecm)
C = readcell(fullfile(root, 'data', 'abs_rba', 'abs_5206_ipd.xlsx'), 'Sheet', 'Data1');
nrow = size(C, 1);
c_ih = find_col(C(1,:), {'dwellings', 'total'});
pih = nan(nrow-1, 1); yq_c = nan(nrow-1, 1);
for r = 2:nrow
    x = C{r, 1};
    if isdatetime(x) && ~isnat(x)
        yq_c(r-1) = year(x)*4 + ceil(month(x)/3);
        v = C{r, c_ih};
        if isnumeric(v), pih(r-1) = v; end
    end
end
okc = ~isnan(yq_c) & ~isnan(pih);

[keys, Ic, phn, mrt, yg, pi, pIH] = align_quarters( ...
    yq_I(kI), Iv(kI), yq_ph, phv, yq_m, mv, yq_yg, ygv, yq_pi, piv, yq_c(okc), pih(okc));

lnI = log(Ic);
cpi = cumprod(1 + pi/100);
[~, g] = hp_filter(log(phn ./ cpi), 1600);
ph_gap = 100 * g;                                  % price-only gap (the OLD regressor)
[~, g] = hp_filter(log(phn ./ pIH), 1600);
qtob_gap = 100 * g;                                % Tobin-Q price-to-cost gap (CPI cancels)
[~, rmort_gap] = hp_filter(mrt - 4*pi, 1600);
dlnI = 100 * diff(lnI);

T = numel(dlnI);
y = dlnI(2:end);
Xq = [ones(T-1,1), dlnI(1:end-1), yg(2:T), qtob_gap(2:T), rmort_gap(2:T)];
Rq = ols_full(Xq, y);
Xp = [ones(T-1,1), dlnI(1:end-1), yg(2:T), ph_gap(2:T), rmort_gap(2:T)];
Rp = ols_full(Xp, y);

res = struct('b_ph_ih_q', Rq.b(4), 't_q', Rq.tstat(4), 'R2_q', Rq.R2, ...
             'b_ph_ih_p', Rp.b(4), 't_p', Rp.tstat(4), 'R2_p', Rp.R2, 'N', Rq.n);

L = {};
L{end+1} = 'Housing Tobin-Q: price-to-COST swap in the b_ph_ih host term (T1.6 / G4-B7)';
L{end+1} = 'dln_ih = c + rho*lag + a_y*ygap(-1) + b_ph_ih*X(-1) + a_uc*rmort_gap(-1)   [pp]';
L{end+1} = 'qtob_gap = 100*HP-gap(ln RPPI - ln P_IH defl) (ABS 5206 dwellings IPD; CPI cancels)';
L{end+1} = '';
L{end+1} = sprintf('[X = qtob_gap, price-to-cost] b_ph_ih=%+.4f (t=%+.2f) rho=%+.3f a_y=%+.3f a_uc=%+.3f R2=%.3f N=%d', ...
                   Rq.b(4), Rq.tstat(4), Rq.b(2), Rq.b(3), Rq.b(5), Rq.R2, Rq.n);
L{end+1} = sprintf('[X = ph_gap, price-only OLD ] b_ph_ih=%+.4f (t=%+.2f) rho=%+.3f a_y=%+.3f a_uc=%+.3f R2=%.3f N=%d', ...
                   Rp.b(4), Rp.tstat(4), Rp.b(2), Rp.b(3), Rp.b(5), Rp.R2, Rp.n);
L{end+1} = '';
L{end+1} = 'In-model regressor: ph_gap(-1) - (p_IH_level(-1) - p_C_level(-1))/100 (explicit';
L{end+1} = '/100: p_*_level percent-class, ph_gap fraction). The report-only p_IH ECM becomes';
L{end+1} = 'live one-way forcing on dln_ih (no feedback ih->pi_ih: BK-light; gates verify).';

write_results(outfile, L);
end

function j = find_col(hdr, needles)
% FIRST column whose lowercase header contains every needle (Python find_col)
for c = 1:numel(hdr)
    s = lower(cell2str_safe(hdr{c}));
    hit = true;
    for k = 1:numel(needles)
        if ~contains(s, lower(needles{k})), hit = false; break; end
    end
    if hit, j = c; return; end
end
error('find_col: no column matches {%s}', strjoin(needles, ','));
end
