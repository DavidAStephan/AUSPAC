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
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_cpi_components.matport.txt');
end
root = auspac_root();
W_PQ_M = 0.1166;

% ---- CPI components (long CSV) ----
T = readtable(fullfile(root, 'data', 'abs_6401_cpi_components.csv'), 'VariableNamingRule', 'preserve');
idx = string(T.('INDEX'));
tp = string(T.('TIME_PERIOD'));
yq = str2double(extractBefore(tp, 5))*4 + str2double(extractAfter(tp, '-Q'));
val = double(T.('OBS_VALUE'));
pull = @(code) deal_sorted(yq(idx == code), val(idx == code));
[yq_f, vf] = pull("20001");                  % food & non-alc
[yq_fu, vfu] = pull("40081");                % automotive fuel
[yq_el, vel] = pull("40055");                % electricity
[yq_ga, vga] = pull("115524");               % gas

% ---- GDP IPD + imports IPD (ABS 5206) ----
C = readcell(fullfile(root, 'data', 'abs_rba', 'abs_5206_ipd.xlsx'), 'Sheet', 'Data1');
nrow = size(C, 1);
c_q = find_col(C(1,:), {'gross domestic product'});
c_m = find_col(C(1,:), {'imports of goods'});
pq = nan(nrow-1,1); pm = nan(nrow-1,1); yq_c = nan(nrow-1,1);
for r = 2:nrow
    x = C{r,1};
    if isdatetime(x) && ~isnat(x)
        yq_c(r-1) = year(x)*4 + ceil(month(x)/3);
        if isnumeric(C{r,c_q}), pq(r-1) = C{r,c_q}; end
        if isnumeric(C{r,c_m}), pm(r-1) = C{r,c_m}; end
    end
end
okc = ~isnan(yq_c);
yq_c = yq_c(okc); pq = pq(okc); pm = pm(okc);

% ---- bulk EPI (T2.3 download) for the mining slice ----
TE = readtable(fullfile(root, 'data', 'abs_6457_epi_ores_coal.csv'), 'VariableNamingRule', 'preserve');
eidx = string(TE.('INDEX')); etp = string(TE.('TIME_PERIOD'));
eyq = str2double(extractBefore(etp, 5))*4 + str2double(extractAfter(etp, '-Q'));
ev = double(TE.('OBS_VALUE'));
[yq_o, vo] = deal_sorted(eyq(eidx == "8093745"), ev(eidx == "8093745"));
[yq_k, vk] = deal_sorted(eyq(eidx == "8093751"), ev(eidx == "8093751"));

% ---- AUD ICP ----
[yq_i, cv] = load_commodity_quarterly(fullfile(root, 'data', 'abs_rba', 'rba_i02_commodity.xlsx'));

% align everything on the common grid
[keys, f_, fu_, el_, ga_, pq_, pm_, vo_, vk_, ic_] = align_quarters( ...
    yq_f, vf, yq_fu, vfu, yq_el, vel, yq_ga, vga, yq_c, pq, yq_c, pm, ...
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

function [yqs, vs] = deal_sorted(yq, v)
[yqs, o] = sort(yq); vs = v(o);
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
