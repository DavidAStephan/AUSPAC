%% robust_wdr_lag_leg.m — is the dln_wdr(-1) survivor a COVID artefact?
% Companion to estimate_export_worlddemand_legs.m. Panel B found dln_wdr(-1)
% t=+2.12 (HAC +1.97) on 1999Q2-2023Q4 but Panel D found t=+0.80 pre-COVID.
% This script isolates the COVID window on the FULL wdr sample (1994Q3-2025Q4,
% max power) three ways: (a) plain, (b) with COVID dummies 2020Q1-2021Q2,
% (c) sample truncated at 2019Q4. Same house form and units as the parent.
clear; clc;
projectdir = '/Users/davidstephan/Documents/AUSPAC';
here = fileparts(mfilename('fullpath'));
addpath(fullfile(projectdir, 'data', 'pac_helpers'));
addpath(fullfile(projectdir, 'data', 'pac_blocks', 'matlab_io'));
addpath(fullfile(projectdir, 'data'));

qk = @(d) year(d)*4 + quarter(d);
lag1v = @(x) [NaN; x(1:end-1)];

D = load(fullfile(projectdir,'data','trade_price_data.mat'));
E = load(fullfile(projectdir,'dynare','estimation_data.mat'));
M = load(fullfile(projectdir,'dynare','estimation_meta.mat'));
master = D.vol_dates(:); T = numel(master); mk = qk(master);
dln_x = D.dln_x(:);
[~, gx] = hp_filter(log(D.x_vol(:)), 1600); ln_x_c = gx*100;
put = @(k,v) local_put(k,v,mk,T);
est_dates = M.meta.sample_start + calquarters(0:numel(E.yhat_us)-1);
yhat_us  = put(qk(est_dates), E.yhat_us(:));
s_gap    = put(qk(D.q_twi_dates(:)),  D.s_gap_proxy(:));
dln_pcom = put(qk(D.q_pcom_dates(:)), D.dln_pcom(:));
[dt_cn,v_cn] = get_series('CHNPRINTO01IXPYM'); ok=~isnan(v_cn);
[~,gcn] = hp_filter(log(v_cn(ok)),1600);
cn_gap = put(qk(dt_cn(ok)), 100*gcn);
W = read_wdr(fullfile(projectdir,'data','wdr_observable_q.csv'));
us = W.k >= 1994*4+2; dr = nan(size(W.k)); dr(us) = W.dln(us);
dln_wdr = put(W.k, 100*(dr - mean(dr(us),'omitnan')));

BASE = [ones(T,1), lag1v(ln_x_c), lag1v(yhat_us), lag1v(s_gap), lag1v(dln_x), yhat_us, s_gap, dln_pcom];
bn = {'const','ln_x_c(-1)','yhat_us(-1)','s_gap(-1)','dln_x(-1)','yhat_us','s_gap','dln_pcom'};
covid_q = (mk >= 2020*4+1) & (mk <= 2021*4+2);
Dc = double(covid_q);
y = dln_x;

L = {};
L{end+1} = 'dln_wdr(-1) export leg — COVID robustness (companion to results_export_worlddemand_legs.txt)';
L{end+1} = sprintf('Generated %s', datetime('now'));
L{end+1} = 'LHS dln_x %/q; dln_wdr %/q demeaned; cn_gap pp. Coefficients dimensionless (model units).';
L{end+1} = '';

runs = { ...
 'R1  full wdr sample, + dln_wdr(-1)',            [BASE, lag1v(dln_wdr)],            [bn {'dln_wdr(-1)'}],            true(T,1); ...
 'R2  full wdr sample, + dln_wdr(-1) + COVID dum',[BASE, lag1v(dln_wdr), Dc],        [bn {'dln_wdr(-1)','covid20-21'}], true(T,1); ...
 'R3  truncated <=2019Q4, + dln_wdr(-1)',         [BASE, lag1v(dln_wdr)],            [bn {'dln_wdr(-1)'}],            mk<=2019*4+4; ...
 'R4  truncated <=2019Q4, baseline (reference)',  BASE,                              bn,                              mk<=2019*4+4; ...
 'R5  full wdr sample, + cn_gap + COVID dum',     [BASE, cn_gap, Dc],                [bn {'cn_gap','covid20-21'}],    true(T,1); ...
};
for r = 1:size(runs,1)
    X = runs{r,2}; nm = runs{r,3}; msk = runs{r,4};
    v = msk & ~any(isnan([X,y]),2);
    nwl = floor(4*(sum(v)/100)^(2/9));
    R = ols_full(X(v,:), y(v), nwl);
    L{end+1} = sprintf('%s   [%s..%s] N=%d R2=%.4f adjR2=%.4f DW=%.2f', runs{r,1}, ...
        qstr(mk(find(v,1))), qstr(mk(find(v,1,'last'))), R.n, R.R2, 1-(1-R.R2)*(R.n-1)/(R.n-R.k), R.dw); %#ok<AGROW>
    for k = 1:numel(nm)
        L{end+1} = sprintf('     %-14s %+10.4f %8.4f  t %+6.2f  tHAC %+6.2f', nm{k}, R.b(k), R.se(k), R.tstat(k), R.tstat_nw(k)); %#ok<AGROW>
    end
    L{end+1} = ''; %#ok<AGROW>
end

% share of the dln_wdr(-1) t-stat coming from the COVID window: leave-one-out
Xf = [BASE, lag1v(dln_wdr)]; vf = ~any(isnan([Xf,y]),2);
Rf = ols_full(Xf(vf,:), y(vf));
idx = find(vf); tdrop = nan(numel(idx),1);
for j = 1:numel(idx)
    keep = vf; keep(idx(j)) = false;
    Rj = ols_full(Xf(keep,:), y(keep));
    tdrop(j) = Rj.tstat(9);
end
[~, ord] = sort(tdrop);            % most-influential (largest t-drop when removed) first
L{end+1} = 'Leave-one-quarter-out on R1: the 6 quarters whose removal most REDUCES t(dln_wdr(-1))';
L{end+1} = sprintf('  full-sample t = %+.2f', Rf.tstat(9));
for j = 1:6
    L{end+1} = sprintf('   drop %s -> t = %+.2f', qstr(mk(idx(ord(j)))), tdrop(ord(j))); %#ok<AGROW>
end
L{end+1} = '';

write_results(fullfile(here,'results_wdr_lag_covid_robustness.txt'), L);
fprintf('%s\n', L{:});

function s = qstr(k), yy=floor((k-1)/4); s=sprintf('%dQ%d', yy, k-4*yy); end
function out = local_put(sk, sv, mk, T)
    out = NaN(T,1); [tf,loc] = ismember(mk, sk(:)); out(tf) = sv(loc(tf));
end
function W = read_wdr(path)
    fid = fopen(path,'r'); ks=[]; dl=[]; lx=[];
    while true
        ln = fgetl(fid); if ~ischar(ln), break; end
        if isempty(ln) || ln(1)=='#' || strncmp(ln,'q,',2), continue; end
        p = strsplit(ln,','); t = sscanf(p{1},'%dQ%d');
        ks(end+1,1)=t(1)*4+t(2); dl(end+1,1)=str2double(p{2}); lx(end+1,1)=str2double(p{3}); %#ok<AGROW>
    end
    fclose(fid); [ks,ix]=sort(ks); W=struct('k',ks,'dln',dl(ix),'lnx100',lx(ix));
end
