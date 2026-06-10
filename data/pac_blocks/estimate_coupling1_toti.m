function res = estimate_coupling1_toti(outfile)
%ESTIMATE_COUPLING1_TOTI  MATLAB port of estimate_coupling1_toti.py (Coupling 1:
%   ToT income effect on consumption — REJECTED channel, lambda_toti=0 in the
%   model). Reproduces results_coupling1_toti.txt (5 spec blocks, n=123).
%
%   tot_gap = 100*HP-gap(log RBA i02 GRCPAIAD A$ index, quarterly mean);
%   cgap = 100*HP-gap(log au_consumption from extended_dataset.csv, finite & >0
%   rows only). HP is computed AFTER the inner join onto commodity quarters
%   (endpoint-dependent — do not reuse a pre-join gap). The ygap control joins
%   on the raw DATE STRING vs dataset.csv (both quarter-start), finite only.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_coupling1_toti.matport.txt');
end
root = auspac_root();

% ---------- commodity quarterly mean (A$ col 2) ----------
[yq_com, comv] = load_commodity_quarterly(fullfile(root, 'data', 'abs_rba', 'rba_i02_commodity.xlsx'));

% ---------- consumption (finite & > 0) + output-gap control ----------
TE = readtable(fullfile(root, 'data', 'extended_dataset.csv'), 'VariableNamingRule', 'preserve');
cd_all = TE.('date');
cv = double(TE.('au_consumption'));
kc = isfinite(cv) & cv > 0;
cdates = cd_all(kc);
lnC = log(cv(kc));

% align commodity log to consumption quarters
yq_c = year(cdates)*4 + quarter(cdates);
[tf, loc] = ismember(yq_c, yq_com);
keep = find(tf);
lnC_a = lnC(keep);
lncom = log(comv(loc(keep)));
dates_a = cdates(keep);

TD = readtable(fullfile(root, 'dataset.csv'), 'VariableNamingRule', 'preserve');
dd = TD.('date');
yg = double(TD.('au_ygap'));
kg = isfinite(yg);
[tf2, loc2] = ismember(dates_a, dd(kg));        % join on the DATE, not the quarter
ygsub = yg(kg);
ygap_a = nan(numel(dates_a), 1);
ygap_a(tf2) = ygsub(loc2(tf2));

% HP gaps on the common sample
[~, g] = hp_filter(lnC_a, 1600);   cgap = 100 * g;
[~, g] = hp_filter(lncom, 1600);   tot_gap = 100 * g;    % == pcom_gap*100
dlnC = 100 * diff(lnC_a);
cr = corrcoef(cgap, tot_gap);

% ===== SPEC A: consumption GAP =====
A1 = ols_full([ones(numel(cgap),1), tot_gap], cgap);
m = isfinite(ygap_a);
A2 = ols_full([ones(sum(m),1), tot_gap(m), ygap_a(m)], cgap(m));
m2 = m(2:end);
y3 = cgap(2:end);   tg3 = tot_gap(2:end);  cl3 = cgap(1:end-1);  yg3 = ygap_a(2:end);
A3 = ols_full([ones(sum(m2),1), tg3(m2), cl3(m2), yg3(m2)], y3(m2));

% ===== SPEC B: consumption GROWTH =====
B1 = ols_full([ones(numel(dlnC),1), tot_gap(1:end-1)], dlnC);
mB = isfinite(ygap_a(2:end));
tgB = tot_gap(2:end);  ygB = ygap_a(2:end);
B2 = ols_full([ones(sum(mB),1), tgB(mB), ygB(mB)], dlnC(mB));

res = struct('lambda_A1', A1.b(2), 'lambda_A2', A2.b(2), 'lambda_A3', A3.b(2), ...
             'lambda_B1', B1.b(2), 'lambda_B2', B2.b(2), 'n', numel(keep));

specs = { ...
    'A1 cgap~tot_gap',                A1, {'const', 'lambda_toti'}; ...
    'A2 cgap~tot_gap+ygap',           A2, {'const', 'lambda_toti', 'ygap'}; ...
    'A3 cgap~tot_gap+cgap(-1)+ygap',  A3, {'const', 'lambda_toti', 'cgap(-1)', 'ygap'}; ...
    'B1 dlnC~tot_gap(-1)',            B1, {'const', 'lambda_toti'}; ...
    'B2 dlnC~tot_gap+ygap',           B2, {'const', 'lambda_toti', 'ygap'}};

L = {};
L{end+1} = 'Coupling 1: ToT income effect on consumption (estimate_coupling1_toti.py)';
L{end+1} = sprintf('common sample n=%d (%s .. %s)', numel(keep), ...
                   char(string(dates_a(1), 'yyyy-MM-dd')), char(string(dates_a(end), 'yyyy-MM-dd')));
L{end+1} = 'tot_gap = pcom_gap = HP-gap(log RBA i02 GRCPAIAD AUD, q-avg), lam=1600, *100 (pp)';
L{end+1} = 'cgap = HP-gap(log au_consumption)*100 (pp); dlnC = 100*dln(au_consumption)';
L{end+1} = sprintf('corr(cgap,tot_gap)=%+.3f', cr(1,2));
L{end+1} = '';
for s = 1:size(specs, 1)
    Rk = specs{s, 2}; nmk = specs{s, 3};
    L{end+1} = sprintf('[%s]', specs{s, 1}); %#ok<AGROW>
    for j = 1:numel(nmk)
        L{end+1} = sprintf('    %-22s = %+.5f (se=%.5f, t=%+.2f)', nmk{j}, Rk.b(j), Rk.se(j), Rk.tstat(j)); %#ok<AGROW>
    end
    L{end+1} = sprintf('    R2=%.3f DW=%.2f N=%d', Rk.R2, Rk.dw, Rk.n); %#ok<AGROW>
    L{end+1} = ''; %#ok<AGROW>
end

write_results(outfile, L);
end
