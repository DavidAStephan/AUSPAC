function res = estimate_cpi_components(outfile)
%ESTIMATE_CPI_COMPONENTS  CPI-rides-piQ closure (2026-06-11): the food and
%   energy CPI component legs were CALIBRATED (delta_food_piQ=0.65,
%   delta_food_pcom=0.20, delta_energy_pm=0.50, delta_energy_pcom=0.60) —
%   set before eps_pcom carried its honest std (T2.4) and with the food leg
%   wired to the WRONG concept (aggregate piQ incl. mining export prices).
%   Estimated here in the matched LIVE forms on actual ABS 6401 components
%   (data/abs_6401_cpi_components.csv, ABS Data API CPI/1.x.10.50.Q,
%   downloaded 2026-06-11; weighted-avg 8 capitals):
%     food:   pi_food = d_piQ*piQ_dom + (1-d_piQ)*pibar + d_pcom*dlnICP_aud
%     energy: pi_en   = d_pm*pi_m     + (1-d_pm)*pibar  + d_pcom*dlnICP_aud
%   (demeaned %/q OLS — the pibar anchor is absorbed by demeaning).
%   piQ_dom data analogue = (GDP IPD infl - w_pq_m*bulk-EPI infl)/(1-w_pq_m)
%   (the model's ex-mining domestic VA inflation; bulk EPI = T2.3 download).
%   Energy composite = 0.50 fuel + 0.35 electricity + 0.15 gas (basket).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
addpath(fullfile(here, '..'));               % data/ -- for get_series (single source of truth)
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_cpi_components.matport.txt');
end
root = auspac_root();
W_PQ_M = 0.1166;

% ---- CPI components (via get_series -- consolidated model_data CSVs) ----
[yq_f, vf] = gs_yq('x20001');                 % food & non-alc  (ABS 6401 INDEX 20001)
[yq_fu, vfu] = gs_yq('x40081');               % automotive fuel (ABS 6401 INDEX 40081)
[yq_el, vel] = gs_yq('x40055');               % electricity     (ABS 6401 INDEX 40055)
[yq_ga, vga] = gs_yq('x115524');              % gas             (ABS 6401 INDEX 115524)

% ---- GDP IPD (via get_series, A2303730T) + imports IPD (ABS 5206 raw) ----
%   GDP-IPD (A2303730T) is in the consolidated CSVs; the imports-of-goods-&-services
%   IPD (A2303729J) is NOT in the manifest, so it stays on the raw abs_5206_ipd.xlsx.
[yq_c, pq] = gs_yq('A2303730T');                       % GDP IPD
C = readcell(fullfile(root, 'data', 'abs_rba', 'abs_5206_ipd.xlsx'), 'Sheet', 'Data1');
nrow = size(C, 1);
c_m = find_col(C(1,:), {'imports of goods'});
pm = nan(nrow-1,1); yq_m = nan(nrow-1,1);
for r = 2:nrow
    x = C{r,1};
    if isdatetime(x) && ~isnat(x)
        yq_m(r-1) = year(x)*4 + ceil(month(x)/3);
        if isnumeric(C{r,c_m}), pm(r-1) = C{r,c_m}; end
    end
end
okc = ~isnan(yq_m);
yq_m = yq_m(okc); pm = pm(okc);

% ---- bulk EPI (via get_series) for the mining slice ----
[yq_o, vo] = gs_yq('x8093745');               % ABS 6457 INDEX 8093745 (iron ore)
[yq_k, vk] = gs_yq('x8093751');               % ABS 6457 INDEX 8093751 (coal)

% ---- AUD ICP (via get_series, GRCPAIAD = rba i02 col-2 A$, quarterly-averaged) ----
[yq_i, cv] = gs_yq('GRCPAIAD');

% align everything on the common grid
[keys, f_, fu_, el_, ga_, pq_, pm_, vo_, vk_, ic_] = align_quarters( ...
    yq_f, vf, yq_fu, vfu, yq_el, vel, yq_ga, vga, yq_c, pq, yq_m, pm, ...
    yq_o, vo, yq_k, vk, yq_i, cv);

dl = @(x) 100 * diff(log(x));
pi_food = dl(f_);
pi_en   = 0.50*dl(fu_) + 0.35*dl(el_) + 0.15*dl(ga_);
pi_pq   = dl(pq_); pi_pm = dl(pm_);
pi_epi  = (dl(vo_) + dl(vk_)) / 2;
pi_icp  = dl(ic_);
pi_dom  = (pi_pq - W_PQ_M * pi_epi) / (1 - W_PQ_M);   % piQ_dom data analogue

dm = @(x) x - mean(x, 'omitnan');
y_f = dm(pi_food); y_e = dm(pi_en);
x_dom = dm(pi_dom); x_icp = dm(pi_icp); x_pm = dm(pi_pm);

Rf = ols_full([x_dom, x_icp], y_f);
Re = ols_full([x_pm, x_icp], y_e);

res = struct('d_food_piQ', Rf.b(1), 'd_food_pcom', Rf.b(2), 'sd_f', Rf.sd, ...
             'd_en_pm', Re.b(1), 'd_en_pcom', Re.b(2), 'sd_e', Re.sd, 'N', Rf.n);

L = {};
L{end+1} = 'CPI component legs estimated (CPI-rides-piQ closure, 2026-06-11)';
L{end+1} = 'data: ABS 6401 components (API) x 5206 IPDs x 6457 bulk EPI x rba i02; demeaned %/q';
L{end+1} = 'piQ_dom = (GDP-IPD - 0.1166*bulkEPI)/0.8834 (the model ex-mining domestic VA inflation)';
L{end+1} = '';
L{end+1} = sprintf('[food]   d_piQ_dom=%.4f (t=%+.2f)  d_pcom=%.4f (t=%+.2f)  R2=%.3f DW=%.2f N=%d std=%.3f', ...
                   Rf.b(1), Rf.tstat(1), Rf.b(2), Rf.tstat(2), Rf.R2, Rf.dw, Rf.n, Rf.sd);
L{end+1} = sprintf('         calibrated vintage: 0.65 / 0.20  (set pre-honest-sigma, food leg on aggregate piQ)');
L{end+1} = sprintf('[energy] d_pm=%.4f (t=%+.2f)      d_pcom=%.4f (t=%+.2f)  R2=%.3f DW=%.2f N=%d std=%.3f', ...
                   Re.b(1), Re.tstat(1), Re.b(2), Re.tstat(2), Re.R2, Re.dw, Re.n, Re.sd);
L{end+1} = sprintf('         calibrated vintage: 0.50 / 0.60  (energy = 0.50 fuel + 0.35 elec + 0.15 gas)');
L{end+1} = '';
L{end+1} = 'Writeback rule: estimated values verbatim if right-signed (the component legs are';
L{end+1} = 'reduced-form pass-throughs; the bulk-heavy single index proxies oil/rural — the';
L{end+1} = 'sub-index split is roadmap T3.2).';

write_results(outfile, L);
end

function [yq, v] = gs_yq(name)
%GS_YQ  get_series(name) -> sorted (quarter-key, value), NaN values dropped.
%   Adapts the consolidated-CSV (datetime, value) return to the year*4+quarter
%   key the align_quarters inner-join expects. Dropping NaN reproduces the exact
%   quarter coverage of the original raw reads (validated max|diff|~0).
[d, x] = get_series(name);
yq = year(d)*4 + quarter(d);
ok = ~isnan(x);
yq = yq(ok); v = x(ok);
[yq, o] = sort(yq); v = v(o);
end

function j = find_col(hdr, needles)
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
