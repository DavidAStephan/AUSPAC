%% estimate_export_worlddemand_legs.m — P5 / trade F1 deferred leg
%
% QUESTION (orchestrator brief, 2026-08-08): in the export short-run equation
%   dln_x = g_x + b0_x*x_gap(-1) + b1_x*(dln_x(-1)-g_x) + b2_x*yhat_us
%           + b3_x*s_gap + ... + eps_x          (au_pac.mod:3006)
% does a China leg (cn_gap, the model's existing AR(1) leaf, au_pac.mod:3129)
% or the NEW measured world-demand series (data/wdr_observable_q.csv) BEAT or
% COMPLEMENT the incumbent yhat_us leg (b2_x = 0.0220, flagged "insig")?
%
% HOUSE FORM. The artefact that produced the live b0_x/b1_x/b2_x is
% data/pac_blocks/results_exports.txt (estimate_trade_exports.m): a one-step
% ECM-form OLS with the export gap proxied by the HP(1600) cycle of ln(x_vol):
%   dln_x = c + a1*ln_x_c(-1) + a2*yhat_us(-1) + a3*s_gap(-1)
%             + a4*dln_x(-1)  + a5*yhat_us     + a6*s_gap + a7*dln_pcom + e
%   b0_x = -a1, b1_x = a4, b2_x = a5, b3_x = a6.
% This script reproduces that baseline EXACTLY and then adds/substitutes
% foreign-demand legs, always on a COMMON sample so the races are fair.
%
% UNITS (checked against the data, not assumed):
%   dln_x        %/q   (D.dln_x = 100*dlog; mean 1.236, std 4.843)
%   ln_x_c       pp    (100*HP cycle of log x_vol)
%   yhat_us      pp    (E.yhat_us; std 1.839 — a PERCENT gap)
%   s_gap        frac  (D.s_gap_proxy; std 0.0565)
%   dln_pcom     %/q
%   cn_gap       pp    (100*HP cycle of log China IP yoy index — same
%                       construction as estimate_pcom_world_demand.m:41-47)
%   dln_wdr_dm   %/q   (100*(dln_wdr_obs - sample mean))
%   wdr_gap      pp    (HP cycle of ln_wdr_obs_x100 — the LEVEL-GAP analogue
%                       of yhat_us, so the race against yhat_us is like-for-like)
% Because LHS is %/q and the foreign-demand regressors are pp or %/q, every
% reported coefficient on them is DIMENSIONLESS and maps 1:1 onto the model's
% fraction/fraction convention (dln_x and yhat_us are both fractions in
% au_pac.mod). s_gap is already a fraction here, so its coefficient must be
% divided by 100 to reach model units — flagged in the output.
%
% Read-only w.r.t. the model and the panel. Writes only into this folder.

clear; clc;
projectdir = '/Users/davidstephan/Documents/AUSPAC';
here = fileparts(mfilename('fullpath'));
addpath(fullfile(projectdir, 'data', 'pac_helpers'));
addpath(fullfile(projectdir, 'data', 'pac_blocks', 'matlab_io'));
addpath(fullfile(projectdir, 'data'));

qk = @(d) year(d)*4 + quarter(d);
lag1v = @(x) [NaN; x(1:end-1)];

%% ------------------------------------------------------------------ data
D = load(fullfile(projectdir, 'data', 'trade_price_data.mat'));
E = load(fullfile(projectdir, 'dynare', 'estimation_data.mat'));
M = load(fullfile(projectdir, 'dynare', 'estimation_meta.mat'));

master = D.vol_dates(:);  T = numel(master);  mk = qk(master);
dln_x  = D.dln_x(:);
ln_x   = log(D.x_vol(:));
[trx, gx] = hp_filter(ln_x, 1600);   %#ok<ASGLU>
ln_x_c = gx * 100;                   % pp

put = @(src_k, src_v) local_put(src_k, src_v, mk, T);

% yhat_us (percent gap) from the estimation panel
est_dates = M.meta.sample_start + calquarters(0:numel(E.yhat_us)-1);
yhat_us   = put(qk(est_dates), E.yhat_us(:));

s_gap    = put(qk(D.q_twi_dates(:)),  D.s_gap_proxy(:));
dln_pcom = put(qk(D.q_pcom_dates(:)), D.dln_pcom(:));

% China IP yoy HP-gap (pp) -- identical construction to estimate_pcom_world_demand.m
[dt_cn, v_cn] = get_series('CHNPRINTO01IXPYM');
ok_cn = ~isnan(v_cn);
[~, gcn] = hp_filter(log(v_cn(ok_cn)), 1600);
cn_gap = put(qk(dt_cn(ok_cn)), 100*gcn);

% measured world demand addressed to Australia (P3, data/wdr_observable_q.csv)
W = read_wdr(fullfile(projectdir, 'data', 'wdr_observable_q.csv'));
usable = W.k >= 1994*4+2;                       % memo: usable from 1994Q2 (Japan leg enters)
dln_wdr_raw = nan(size(W.k));  dln_wdr_raw(usable) = W.dln(usable);
dln_wdr_dm  = 100*(dln_wdr_raw - mean(dln_wdr_raw(usable)));   % %/q, demeaned
lnw = W.lnx100;  lnw(~usable) = NaN;
[~, gw] = hp_filter(lnw(usable), 1600);
wdr_gap_v = nan(size(W.k));  wdr_gap_v(usable) = gw;            % pp

dln_wdr = put(W.k, dln_wdr_dm);
wdr_gap = put(W.k, wdr_gap_v);
ln_wdr  = put(W.k, lnw);                       % pp-class log level, for the EC panel
ln_X100 = ln_x*100;

%% ---------------------------------------------------------- spec builder
% Column blocks. Baseline S0 == estimate_trade_exports.m exactly.
base_names = {'const','ln_x_c(-1)','yhat_us(-1)','s_gap(-1)','dln_x(-1)','yhat_us','s_gap','dln_pcom'};
BASE = [ones(T,1), lag1v(ln_x_c), lag1v(yhat_us), lag1v(s_gap), lag1v(dln_x), yhat_us, s_gap, dln_pcom];
% same block with the yhat_us legs REMOVED (cols 3 and 6)
NOUS = BASE(:, [1 2 4 5 7 8]);
nous_names = base_names([1 2 4 5 7 8]);

S = struct('tag',{},'name',{},'X',{},'nm',{});
add = @(S,tag,name,X,nm) [S, struct('tag',tag,'name',name,'X',X,'nm',{nm})];

S = add(S,'S0','baseline (house form, = results_exports.txt)', BASE, base_names);
S = add(S,'S1','baseline + cn_gap',        [BASE, cn_gap],            [base_names {'cn_gap'}]);
S = add(S,'S2','baseline + cn_gap(-1)',    [BASE, lag1v(cn_gap)],     [base_names {'cn_gap(-1)'}]);
S = add(S,'S3','baseline + dln_wdr',       [BASE, dln_wdr],           [base_names {'dln_wdr'}]);
S = add(S,'S4','baseline + wdr_gap',       [BASE, wdr_gap],           [base_names {'wdr_gap'}]);
S = add(S,'S5','baseline + dln_wdr(-1)',   [BASE, lag1v(dln_wdr)],    [base_names {'dln_wdr(-1)'}]);
S = add(S,'S6','baseline + cn_gap + dln_wdr', [BASE, cn_gap, dln_wdr],[base_names {'cn_gap','dln_wdr'}]);
S = add(S,'S7','SWAP: cn_gap replaces yhat_us',  [NOUS, cn_gap, lag1v(cn_gap)],  [nous_names {'cn_gap','cn_gap(-1)'}]);
S = add(S,'S8','SWAP: dln_wdr replaces yhat_us', [NOUS, dln_wdr, lag1v(dln_wdr)],[nous_names {'dln_wdr','dln_wdr(-1)'}]);
S = add(S,'S9','SWAP: wdr_gap replaces yhat_us', [NOUS, wdr_gap, lag1v(wdr_gap)],[nous_names {'wdr_gap','wdr_gap(-1)'}]);

y = dln_x;

% common samples
ok_all = ~any(isnan([BASE, cn_gap, lag1v(cn_gap), dln_wdr, lag1v(dln_wdr), wdr_gap, y]), 2);
ok_wdr = ~any(isnan([BASE, dln_wdr, lag1v(dln_wdr), wdr_gap, y]), 2);
precov = mk <= 2019*4+4;

L = {};
L{end+1} = 'Export short-run world-demand legs — trade F1 deferred leg (P5)';
L{end+1} = sprintf('Generated %s', datetime('now'));
L{end+1} = 'LHS dln_x %/q. cn_gap, yhat_us, wdr_gap in pp; dln_wdr in %/q (demeaned).';
L{end+1} = 'Coefficients on those four are DIMENSIONLESS -> directly comparable to model b2_x=0.0220.';
L{end+1} = 's_gap is a FRACTION here: divide its coefficient by 100 for model units (b3_x class).';
L{end+1} = 'HAC = Newey-West, Bartlett, L = floor(4*(n/100)^(2/9)).';
L{end+1} = '';

L = panel(L, 'PANEL A — max sample per spec (unrestricted; samples DIFFER, do not race)', S, y, true(T,1), mk);
L = panel(L, 'PANEL B — COMMON China sample (the decisive race: every spec, identical rows)', S, y, ok_all, mk);
L = panel(L, 'PANEL C — COMMON wdr sample (no China restriction; S0,S3,S4,S5,S8,S9)', ...
              S([1 4 5 6 9 10]), y, ok_wdr, mk);
L = panel(L, 'PANEL D — pre-COVID (<=2019Q4) on the common China sample', S, y, ok_all & precov, mk);

%% ------------------------------------------- PANEL E: measured-wdr EC form
% Replace the HP-cycle EC proxy with a one-step ECM onto the MEASURED ln_wdr
% level (the estimate_exports_tradingpartner.m form), then re-test the legs.
% If the China/wdr SR legs are only picking up EC-proxy misspecification they
% should die here.
ECB_ = [ones(T,1), lag1v(ln_X100), lag1v(ln_wdr), lag1v(s_gap), lag1v(dln_x), yhat_us, s_gap, dln_pcom];
ecn  = {'const','ln_X(-1)','ln_wdr(-1)','s_gap(-1)','dln_x(-1)','yhat_us','s_gap','dln_pcom'};
SE_ = struct('tag',{},'name',{},'X',{},'nm',{});
SE_ = add(SE_,'E0','measured-wdr EC, baseline SR',   ECB_,                 ecn);
SE_ = add(SE_,'E1','measured-wdr EC + cn_gap',       [ECB_, cn_gap],       [ecn {'cn_gap'}]);
SE_ = add(SE_,'E2','measured-wdr EC + dln_wdr',      [ECB_, dln_wdr],      [ecn {'dln_wdr'}]);
SE_ = add(SE_,'E3','measured-wdr EC + cn_gap + dln_wdr', [ECB_, cn_gap, dln_wdr], [ecn {'cn_gap','dln_wdr'}]);
ok_e = ~any(isnan([ECB_, cn_gap, dln_wdr, y]), 2);
L = panel(L, 'PANEL E — measured-ln_wdr EC (not the HP proxy), COMMON China sample', SE_, y, ok_e, mk);

%% ------------------------------------------------ diagnostics + writeback
L{end+1} = '--- Regressor moments on the PANEL B sample ---';
nm2 = {'yhat_us','cn_gap','dln_wdr','wdr_gap','dln_x'};
vv  = {yhat_us, cn_gap, dln_wdr, wdr_gap, dln_x};
for i = 1:numel(nm2)
    z = vv{i}(ok_all);
    L{end+1} = sprintf('  %-9s mean %+7.4f  std %7.4f  AR(1) %+.3f', nm2{i}, mean(z), std(z), arc(z)); %#ok<AGROW>
end
Cm = corr([yhat_us(ok_all), cn_gap(ok_all), dln_wdr(ok_all), wdr_gap(ok_all)]);
L{end+1} = '  pairwise corr (yhat_us, cn_gap, dln_wdr, wdr_gap):';
for i = 1:4
    L{end+1} = sprintf('    %-9s %+6.3f %+6.3f %+6.3f %+6.3f', nm2{i}, Cm(i,1), Cm(i,2), Cm(i,3), Cm(i,4)); %#ok<AGROW>
end
L{end+1} = '';

write_results(fullfile(here, 'results_export_worlddemand_legs.txt'), L);
save(fullfile(here, 'results_export_worlddemand_legs.mat'), 'L');
fprintf('%s\n', L{:});
fprintf('\nWrote results_export_worlddemand_legs.{txt,mat}\n');

%% ------------------------------------------------------------- functions
function L = panel(L, title, S, y, mask, mk)
    L{end+1} = repmat('=', 1, 78);
    L{end+1} = title;
    L{end+1} = repmat('=', 1, 78);
    base = [];
    for s = 1:numel(S)
        X = S(s).X;
        v = mask & ~any(isnan([X, y]), 2);
        if sum(v) < 25
            L{end+1} = sprintf('%-4s %-42s  SKIPPED (n=%d)', S(s).tag, S(s).name, sum(v)); %#ok<AGROW>
            continue
        end
        nwl = floor(4*(sum(v)/100)^(2/9));
        R = ols_full(X(v,:), y(v), nwl);
        q1 = mk(find(v,1)); q2 = mk(find(v,1,'last'));
        L{end+1} = ''; %#ok<AGROW>
        L{end+1} = sprintf('%-4s %s   [%s..%s]  N=%d  R2=%.4f  adjR2=%.4f  DW=%.2f  sd=%.3f', ...
            S(s).tag, S(s).name, qstr(q1), qstr(q2), R.n, R.R2, ...
            1-(1-R.R2)*(R.n-1)/(R.n-R.k), R.dw, R.sd); %#ok<AGROW>
        L{end+1} = sprintf('     %-14s %10s %8s %8s %8s', 'regressor','coef','se','t','t_HAC'); %#ok<AGROW>
        for k = 1:numel(S(s).nm)
            L{end+1} = sprintf('     %-14s %+10.4f %8.4f %+8.2f %+8.2f', ...
                S(s).nm{k}, R.b(k), R.se(k), R.tstat(k), R.tstat_nw(k)); %#ok<AGROW>
        end
        % structural recovery for the house-form specs
        i_ec = find(strcmp(S(s).nm,'ln_x_c(-1)'), 1);
        if ~isempty(i_ec)
            i_ar = find(strcmp(S(s).nm,'dln_x(-1)'), 1);
            L{end+1} = sprintf('     -> b0_x = %+.4f   b1_x = %+.4f', -R.b(i_ec), R.b(i_ar)); %#ok<AGROW>
        end
        if s == 1
            base = R;
        elseif ~isempty(base) && base.n == R.n && R.k > base.k
            df = R.k - base.k;
            F  = ((base.rss - R.rss)/df) / (R.rss/(R.n - R.k));
            L{end+1} = sprintf('     -> F(%d,%d) vs S0 = %.2f   (5%% crit ~%.2f)   dR2 = %+.4f', ...
                df, R.n-R.k, F, fcrit(df), R.R2 - base.R2); %#ok<AGROW>
        end
    end
    L{end+1} = '';
end

function s = qstr(k)
    yy = floor((k-1)/4); qq = k - 4*yy;
    s = sprintf('%dQ%d', yy, qq);
end

function c = fcrit(df)
    % rough 5% F critical values at large denominator df
    tab = [3.84 3.00 2.60 2.37 2.21];
    c = tab(min(df, numel(tab)));
end

function r = arc(z)
    z = z(:); a = z(1:end-1); b = z(2:end);
    r = corr(a, b);
end

function out = local_put(src_k, src_v, mk, T)
    out = NaN(T,1);
    [tf, loc] = ismember(mk, src_k(:));
    out(tf) = src_v(loc(tf));
end

function W = read_wdr(path)
    fid = fopen(path, 'r'); assert(fid > 0, 'cannot open %s', path);
    ks = []; dl = []; lx = [];
    while true
        ln = fgetl(fid);
        if ~ischar(ln), break; end
        if isempty(ln) || ln(1) == '#' || strncmp(ln, 'q,', 2), continue; end
        p = strsplit(ln, ',');
        t = sscanf(p{1}, '%dQ%d');
        ks(end+1,1) = t(1)*4 + t(2);       %#ok<AGROW>
        dl(end+1,1) = str2double(p{2});    %#ok<AGROW>
        lx(end+1,1) = str2double(p{3});    %#ok<AGROW>
    end
    fclose(fid);
    [ks, ix] = sort(ks);
    W = struct('k', ks, 'dln', dl(ix), 'lnx100', lx(ix));
end
