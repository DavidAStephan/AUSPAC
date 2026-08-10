function estimate_financial_block_xm(outfile)
%ESTIMATE_FINANCIAL_BLOCK_XM  XM-F (2026-08-10): financial-block family re-read.
%
%   Four questions raised by reading the ECB-MC financial block first-hand
%   (wp3119 App A.3 eqs (48)-(49) + the German equation listing, App E block
%   FINANCIAL-NFA), which the 2026-08-08 cross-model pass could NOT read:
%
%   S1/S2  MORTGAGE VINTAGE. `i_lh`'s anchor (rho_lh=0.7996, omega_lh=0.8829,
%          spread_lh=0.6851) was estimated on RBA F5 FILRHLBVS — the *posted
%          Standard* variable rate, not the rate borrowers pay. F5 also carries
%          FILRHLBVD (Discounted) and F6 carries FLRHOOTA (outstanding, all
%          institutions), the exact analogue of ECB-MC's MIR-based DE_HH_L_IHN.
%          Register (P5_ADJUDICATION §3) recommends imposing omega=1 on
%          institutional grounds and re-deriving rho_lh/spread_lh; never done.
%
%   S3     ECB-MC eq(49). EVERY one of ECB-MC's six risk spreads is
%          RPR_t = a + rho*RPR_{t-1} + beta*(1/m)*sum_i E_t yhat_{t+i} + e.
%          AUSPAC's mortgage / deposit / cost-of-equity spreads are CONSTANTS
%          or pure ARs. Test the mortgage leg on AU data (the only one of the
%          three with a usable series).
%
%   S4     beta1_tp. The model carries beta1_tp=1.0 on yhat_au(-1) in `tp`.
%          Its own artefact (results_term_premium.txt) recommends 0.00, the
%          adopting commit b1a06ae2 calls it "per workplan" and leaves an
%          explicit RE-VERIFY rider. Never estimated. Estimate it.
%
%   S5     ECB-MC eq(49) for the corporate legs, re-tested against a FORWARD-
%          AVERAGE gap (the ECB-MC regressor) rather than the contemporaneous
%          realized gap that estimate_nfc_accelerator.m used in 2026-07.
%
%   Units: all rates %/q. dataset.csv au_ygap is PERCENT; the model's yhat_au is
%   FRACTION class, so a model-space loading is 100x an au_ygap-space estimate.
%   Quarter keys follow the project convention yq = year*4 + quarter (to_yq).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_financial_block_xm.txt');
end
root = auspac_root();
L = {};

    function add(varargin)
        % NOTE: this is a NESTED function and shares the parent workspace, so its
        % locals must carry names no caller uses (a bare `s` here silently
        % clobbered the S5 spread vector on the first draft).
        add_line_ = sprintf(varargin{:});
        L{end+1} = add_line_; %#ok<AGROW>
        fprintf('%s\n', add_line_);
    end

add('XM-F financial-block family re-read — AU estimation (%s)', datestr(now));
add('ECB-MC wp3119 App A.3 eq(48)/(49) + App E FINANCIAL-NFA listing vs AUSPAC.');
add('All rates %%/q. au_ygap is PERCENT; model yhat_au is FRACTION (model coef = 100 x estimate).');
add('');

%% ---------------------------------------------------------------- data
ds    = readtable(fullfile(root, 'dataset.csv'));
yq_ds = to_yq(ds.date);
cash  = ds.au_irate;            % already %/q
ygap  = ds.au_ygap;             % percent

[yq_t, i10a] = load_macro_csv(fullfile(root, 'data', 'extended_dataset.csv'), 'au_i10');
i10 = i10a / 4;                 % annual % -> %/q

F5 = fullfile(root, 'data', 'abs_rba', 'rba_f5_data.csv');
F6 = fullfile(root, 'data', 'abs_rba', 'rba_f6_data.csv');
[yq_std,  r_std]  = rba_series_q(F5, 'FILRHLBVS');   % posted Standard variable (INCUMBENT)
[yq_disc, r_disc] = rba_series_q(F5, 'FILRHLBVD');   % Discounted variable
[yq_out,  r_out]  = rba_series_q(F6, 'FLRHOOTA');    % OUTSTANDING owner-occ, all institutions

add('DATA VINTAGES (RBA F5/F6, annual %%, quarterly means):');
add('  FILRHLBVS  posted Standard variable  n=%3d  %s..%s   [INCUMBENT]', numel(r_std),  yqs(yq_std(1)),  yqs(yq_std(end)));
add('  FILRHLBVD  Discounted variable       n=%3d  %s..%s', numel(r_disc), yqs(yq_disc(1)), yqs(yq_disc(end)));
add('  FLRHOOTA   OUTSTANDING owner-occ     n=%3d  %s..%s   [= ECB-MC DE_HH_L_IHN concept]', numel(r_out), yqs(yq_out(1)), yqs(yq_out(end)));
add('');

%% ------------------------------------------------- S1  vintage levels
add('== S1  VINTAGE COMPARISON: what does the mortgage rate actually cost? ==');
[k1, a_std, a_disc, a_cash] = align_quarters(yq_std, r_std/4, yq_disc, r_disc/4, yq_ds, cash);
add('  overlap n=%d (%s+):  mean spread over cash  Standard %.4f  Discounted %.4f  (Standard high by %.4f %%/q)', ...
    numel(a_std), yqs(k1(1)), mean(a_std-a_cash), mean(a_disc-a_cash), mean(a_std-a_disc));
[k2, b_out, b_cash] = align_quarters(yq_out, r_out/4, yq_ds, cash);
add('  overlap n=%d (%s+):  mean spread over cash  Outstanding %.4f %%/q', numel(b_out), yqs(k2(1)), mean(b_out-b_cash));
[k3, c_std, c_out] = align_quarters(yq_std, r_std/4, yq_out, r_out/4);
add('  Standard OVERSTATES the OUTSTANDING rate by %.4f %%/q (= %.2f pp p.a.) on the %s+ overlap (n=%d).', ...
    mean(c_std-c_out), 4*mean(c_std-c_out), yqs(k3(1)), numel(c_std));
add('  model spread_lh = 0.6851 %%/q = %.2f pp p.a. over the BLENDED anchor.', 4*0.6851);
add('');

%% ------------------------------- S2  anchor law, per vintage, HAC
add('== S2  ANCHOR LAW  i_lh = rho*i_lh(-1) + (1-rho)*(omega*cash + (1-omega)*i10 + spread) ==');
add('   (a) UNRESTRICTED  i_lh = a0 + a1*i_lh(-1) + a2*cash + a3*i10   [Newey-West HAC]');
V = {{'FILRHLBVS (incumbent)', yq_std, r_std}, {'FILRHLBVD (discounted)', yq_disc, r_disc}, {'FLRHOOTA (outstanding)', yq_out, r_out}};
for k = 1:numel(V)
    nm = V{k}{1};
    [~, m, cs, tn] = align_quarters(V{k}{2}, V{k}{3}/4, yq_ds, cash, yq_t, i10);
    n = numel(m);
    if n < 16, add('  %-24s n=%d — TOO SHORT, skipped', nm, n); continue; end
    y = m(2:end); X = [ones(n-1,1), m(1:end-1), cs(2:end), tn(2:end)];
    R = ols_full(X, y, nwlag(n-1));
    om = R.b(3)/(R.b(3)+R.b(4));
    add('  %-24s n=%3d  rho=%.4f (t %+.2f)  a_cash=%.4f (t %+.2f)  a_i10=%.4f (t %+.2f)', ...
        nm, R.n, R.b(2), R.tstat_nw(2), R.b(3), R.tstat_nw(3), R.b(4), R.tstat_nw(4));
    add('  %-24s        a1+a2+a3=%.3f (model constraint 1)  implied omega=%.4f  R2=%.3f  DW=%.2f', ...
        '', R.b(2)+R.b(3)+R.b(4), om, R.R2, R.dw);
end
add('');
add('   (b) omega=1 IMPOSED (AU mortgages are variable-rate; register P5_ADJUDICATION §3):');
add('       (i_lh - cash)_t = (1-rho)*spread + rho*(i_lh(-1) - cash_t)   [HAC]');
for k = 1:numel(V)
    nm = V{k}{1};
    [~, m, cs] = align_quarters(V{k}{2}, V{k}{3}/4, yq_ds, cash);
    n = numel(m);
    if n < 16, add('  %-24s n=%d — TOO SHORT, skipped', nm, n); continue; end
    y = m(2:end) - cs(2:end); X = [ones(n-1,1), m(1:end-1) - cs(2:end)];
    R = ols_full(X, y, nwlag(n-1));
    rho = R.b(2); sp = R.b(1)/(1-rho);
    add('  %-24s n=%3d  rho_lh=%.4f (t %+.2f)  spread_lh=%.4f %%/q (=%.2f pp p.a.)  R2=%.3f  DW=%.2f', ...
        nm, R.n, rho, R.tstat_nw(2), sp, 4*sp, R.R2, R.dw);
end
add('');

%% ------------------------- S3  ECB-MC eq(49) on the mortgage spread
add('== S3  ECB-MC eq(49): does the AU MORTGAGE spread load the expected output gap? ==');
add('   sp_t = c + rho*sp_(t-1) + beta*Gbar_t ,  sp = i_lh - (omega*cash + (1-omega)*i10)');
add('   Gbar = contemporaneous gap, or FORWARD-AVERAGE gap (ex-post proxy for ECB-MC''s');
add('   VAR-expected average gap DE_G_YER_E10Y). ECB-MC sign: beta<0 (boom => spread narrows).');
for k = 1:2
    nm = V{k}{1};
    [~, m, cs, tn, gg] = align_quarters(V{k}{2}, V{k}{3}/4, yq_ds, cash, yq_t, i10, yq_ds, ygap);
    n = numel(m);
    if n < 24, continue; end
    for om = [1.0, 0.8829]
        sp = m - (om*cs + (1-om)*tn);
        for H = [0 8 20]
            g = fwdavg(gg, H);
            y = sp(2:end); X = [ones(n-1,1), sp(1:end-1), g(2:end)];
            ok = ~any(isnan([X y]), 2);
            R = ols_full(X(ok,:), y(ok), nwlag(sum(ok)));
            add('  %-24s omega=%.4f  %s  beta=%+.4f (t %+.2f)  rho=%.3f  n=%d', ...
                nm, om, glab(H), R.b(3), R.tstat_nw(3), R.b(2), R.n);
        end
    end
end
add('');
add('   S3b ROBUSTNESS. The level spreads above carry rho ~ 0.98-0.997 (near unit root) and');
add('   the forward-average regressor overlaps, so the level t-stats have ~n/H effective d.o.f.');
add('   Re-run (i) in DIFFERENCES (kills the unit root) and (ii) pre-COVID only.');
for k = 1:2
    nm = V{k}{1};
    [kq, m, cs, tn, gg] = align_quarters(V{k}{2}, V{k}{3}/4, yq_ds, cash, yq_t, i10, yq_ds, ygap);
    n = numel(m);
    if n < 24, continue; end
    sp = m - cs;                                   % omega = 1
    for H = [0 8 20]
        g  = fwdavg(gg, H);
        dy = diff(sp); dg = diff(g);
        X  = [ones(n-1,1), dg]; ok = ~any(isnan([X dy]), 2);
        R  = ols_full(X(ok,:), dy(ok), nwlag(sum(ok)));
        add('  %-24s DIFFERENCED   %s  beta=%+.4f (t %+.2f)  n=%d  [eff. dof ~%d]', ...
            nm, glab(H), R.b(2), R.tstat_nw(2), R.n, max(1, floor(R.n/max(H,1))));
    end
    pre = kq <= to_yq(datetime(2019,10,1));
    for H = [8 20]
        g = fwdavg(gg, H);
        y = sp(2:end); X = [ones(n-1,1), sp(1:end-1), g(2:end)];
        ok = pre(2:end) & ~any(isnan([X y]), 2);
        if sum(ok) < 20, continue; end
        R = ols_full(X(ok,:), y(ok), nwlag(sum(ok)));
        add('  %-24s LEVEL pre-COVID %s beta=%+.4f (t %+.2f)  rho=%.3f  n=%d  [eff. dof ~%d]', ...
            nm, glab(H), R.b(3), R.tstat_nw(3), R.b(2), R.n, max(1, floor(R.n/H)));
    end
end
add('');

%% ---------------------------------------------- S4  beta1_tp
add('== S4  beta1_tp: the term premium''s domestic cyclical loading (NEVER ESTIMATED) ==');
add('   tp_proxy = au_i10/4 - au_irate (%%/q).  tp = c + rho*tp(-1) + b1*gap');
add('   MODEL: beta1_tp = 1.0 on yhat_au(-1) (FRACTION) == +0.01 in au_ygap (PERCENT) space.');
[kk, t10, tcash, tg] = align_quarters(yq_t, i10, yq_ds, cash, yq_ds, ygap);
tp = t10 - tcash; n = numel(tp);
for H = [-1 0 8 20]
    g = gapreg(tg, H);
    y = tp(2:end); X = [ones(n-1,1), tp(1:end-1), g(2:end)];
    ok = ~any(isnan([X y]), 2);
    R = ols_full(X(ok,:), y(ok), nwlag(sum(ok)));
    add('  %s  b1=%+.5f (t %+.2f)  [model-space beta1_tp = %+.3f]  rho_tp=%.4f  R2=%.3f  n=%d', ...
        glab(H), R.b(3), R.tstat_nw(3), 100*R.b(3), R.b(2), R.R2, R.n);
end
% pre-COVID robustness (XM-T1 lesson: always re-run a headline coefficient pre-COVID)
pre = kk <= to_yq(datetime(2019,10,1));
g = gapreg(tg, -1);
y = tp(2:end); X = [ones(n-1,1), tp(1:end-1), g(2:end)]; msk = pre(2:end);
ok = msk & ~any(isnan([X y]), 2);
R = ols_full(X(ok,:), y(ok), nwlag(sum(ok)));
add('  gap(-1) PRE-COVID (<=2019Q4)  b1=%+.5f (t %+.2f)  [model-space %+.3f]  rho_tp=%.4f  n=%d', ...
    R.b(3), R.tstat_nw(3), 100*R.b(3), R.b(2), R.n);
add('');

%% -------------------------- S5  corporate spreads, forward-average gap
add('== S5  ECB-MC eq(49) for the CORPORATE legs, re-tested on the FORWARD-AVERAGE gap ==');
add('   (estimate_nfc_accelerator.m 2026-07 used the CONTEMPORANEOUS gap: +0.07, wrong-signed.)');
S = readtable(fullfile(root, 'data', 'au_corporate_spreads_q.csv'));
yq_s = to_yq(S.date);
for c = {'s_A_10y_pp','s_BBB_10y_pp'}
    col = c{1};
    [~, s, gg] = align_quarters(yq_s, S.(col), yq_ds, ygap);
    n = numel(s);
    for H = [0 8 20]
        g = fwdavg(gg, H);
        y = s(2:end); X = [ones(n-1,1), s(1:end-1), g(2:end)];
        ok = ~any(isnan([X y]), 2);
        R = ols_full(X(ok,:), y(ok), nwlag(sum(ok)));
        add('  %-14s %s  beta=%+.4f (t %+.2f)  rho=%.3f  n=%d', col, glab(H), R.b(3), R.tstat_nw(3), R.b(2), R.n);
    end
end
add('');
add('== NOT TESTABLE ON AU DATA (disclose, do not impose) ==');
add('  deposit spread (spread_dep=-0.15): no AU retail deposit-rate series in the repo');
add('    (RBA F4 absent; DATA_DICTIONARY row 177 confirms i_dep is synthesised in-model).');
add('  cost-of-equity spread (s_COE): no AU COE series; ECB-MC infers it from a Hasia-Fuller DDM.');

write_results(outfile, L);
fprintf('\nWrote %s\n', outfile);
end

% ---------------------------------------------------------------- helpers
function [yq, v] = rba_series_q(file, seriesID)
%RBA_SERIES_Q  Read one RBA wide-CSV column BY SERIES ID (never by index —
%   index drift is a known hazard in this repo) and average monthly->quarterly.
%   Returns the project quarter key yq = year*4 + quarter.
% Deterministic line parser. readcell/readtable mis-detect the delimiter on the
% RBA wide CSVs (the BOM + 9 metadata rows make the sniffer pick 3 columns and
% swallow each data line whole), so split the raw text ourselves. The column is
% located BY SERIES ID, never by index — index drift is a known repo hazard.
txt   = fileread(file);
lines = strsplit(txt, {sprintf('\r\n'), sprintf('\n')});
idr = 0;
for r = 1:min(30, numel(lines))
    if startsWith(strtrim(strrep(lines{r}, char(65279), '')), 'Series ID'), idr = r; break; end
end
assert(idr > 0, 'rba_series_q: no "Series ID" row in %s', file);
ids = strtrim(strsplit(lines{idr}, ','));
ci  = find(strcmp(ids, seriesID), 1);
assert(~isempty(ci), 'rba_series_q: series %s not found in %s', seriesID, file);
nr = numel(lines); d = NaT(nr,1); v0 = nan(nr,1);
for r = idr+1:nr
    f = strsplit(lines{r}, ',', 'CollapseDelimiters', false);
    if numel(f) < ci, continue; end
    try, d(r) = datetime(strtrim(f{1}), 'InputFormat', 'dd/MM/uuuu'); catch, continue; end
    x = str2double(strtrim(f{ci}));
    if ~isnan(x), v0(r) = x; end
end
ok = ~isnat(d) & ~isnan(v0); d = d(ok); v0 = v0(ok);
assert(~isempty(d), 'rba_series_q: series %s parsed to zero observations', seriesID);
key = year(d)*4 + quarter(d);
uq = unique(key); yq = uq(:); v = zeros(numel(uq),1);
for i = 1:numel(uq), v(i) = mean(v0(key==uq(i))); end
end

function s = yqs(x)
s = sprintf('%dQ%d', floor((x-1)/4), mod(x-1,4)+1);
end

function L = nwlag(n)
L = max(1, floor(4*(n/100)^(2/9)));
end

function s = glab(H)
if H < 0,      s = 'gap(-1)    ';
elseif H == 0, s = 'gap_t      ';
else,          s = sprintf('fwd-avg %2dq', H);
end
end

function g = gapreg(x, H)
if H < 0, g = [NaN; x(1:end-1)]; else, g = fwdavg(x, H); end
end

function g = fwdavg(x, H)
%FWDAVG  Forward AVERAGE of x over t..t+H (H=0 -> x itself); tail -> NaN.
%   Ex-post proxy for the VAR-expected average gap in ECB-MC eq(49).
if H == 0, g = x(:); return; end
x = x(:); n = numel(x); g = nan(n,1);
for t = 1:n-H, g(t) = mean(x(t:t+H)); end
end
