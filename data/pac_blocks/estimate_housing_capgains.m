function res = estimate_housing_capgains(outfile)
%ESTIMATE_HOUSING_CAPGAINS  T1.5 (roadmap 2026-06-11, G4; LAST of the housing
%   set — the documented BK-fragile spot). Two estimations:
%   (1) c_eg: expected-capital-gains (adaptive = lagged real appreciation)
%       term in the housing-investment HOST, added to the T1.6 Tobin-Q form:
%         dln_ih = c + rho*lag + a_y*ygap(-1) + b_ph*qtob_gap(-1)
%                  + a_uc*rmort_gap(-1) + c_eg*dph_real(-1)
%       (ECB-MC carries weight 0.4 as the prior; PEER-A uses adaptive D4
%       gains). HOST-ONLY, estimated coefficient only.
%   (2) the housing-rate switch i_gap -> i_lh in the house-price ECM: the
%       live dln_ph reads the POLICY real rate; AU house prices respond to
%       the MORTGAGE rate (i_lh, cash-anchored since T0.3 — i_lh appears
%       nowhere in the live housing block). Live-form ECM (incl. the T1.3
%       hd term, no ygap) re-estimated with rmlh_gap = HP-gap(mort/4 - pi)
%       (%/q, the model class) replacing the policy rrgap; both reported.
%   NOTE the c_eg loop: dln_ph(-1) -> ih -> K_dw -> hd_gap -> dln_ph is
%   negative-feedback; the OLD fragile loop (ph->ih->yhat->ph) stays closed
%   (alpha_ph_y=0). Gate must verify edim + Q200 reversion.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_housing_capgains.matport.txt');
end
root = auspac_root();

% ---------- shared data assembly (T1.6 skeleton + T1.3 hd series) ----------
T0 = readtable(fullfile(root, 'data', 'dwelling_data_quarterly.csv'), 'VariableNamingRule', 'preserve');
yr = double(T0.('year')); qt = double(T0.('quarter'));
yq_I = yr*4 + qt;
Iv = double(T0.('I_dw_cvm_sa'));
kI = ~isnan(Iv);

[yq_ph, phv] = load_macro_csv(fullfile(root, 'data', 'house_price_spliced.csv'), 'ph_spliced');
[yq_m, mv]   = load_macro_csv(fullfile(root, 'data', 'au_mortgage_rate_q.csv'), 'mortgage_rate_ann_pct');
dsf = fullfile(root, 'dataset.csv');
[yq_yg, ygv] = load_macro_csv(dsf, 'au_ygap');
[yq_pi, piv] = load_macro_csv(dsf, 'au_pi');
[yq_ir, irv] = load_macro_csv(dsf, 'au_irate');
[yq_ib, ibv] = load_macro_csv(dsf, 'au_irate_bar');
[yq_pb, pbv] = load_macro_csv(dsf, 'pi_bar_au');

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

[keys, Ic, phn, mrt, yg, pi, irate, ibar, pibar, pIH] = align_quarters( ...
    yq_I(kI), Iv(kI), yq_ph, phv, yq_m, mv, yq_yg, ygv, yq_pi, piv, ...
    yq_ir, irv, yq_ib, ibv, yq_pb, pbv, yq_c(okc), pih(okc));

% hd series (same construction as estimate_housing_demand_pressure)
Kj = double(T0.('K_dw_cvm_annual_june')); I = Iv;
years = unique(yr(qt == 2 & ~isnan(Kj)));
Kann = []; Iann = []; yrs = [];
for ii = 1:numel(years)
    y_ = years(ii);
    i2 = find(yr == y_ & qt == 2, 1);
    if isempty(i2) || isnan(Kj(i2)), continue; end
    q3 = I(yr == y_-1 & qt == 3); q4 = I(yr == y_-1 & qt == 4);
    q1 = I(yr == y_   & qt == 1); q2 = I(yr == y_   & qt == 2);
    if isempty(q3) || isempty(q4) || isempty(q1) || isempty(q2) || ...
       isnan(q3(1)) || isnan(q4(1)) || isnan(q1(1)) || isnan(q2(1))
        continue;
    end
    Kann(end+1) = Kj(i2); Iann(end+1) = q3(1)+q4(1)+q1(1)+q2(1); yrs(end+1) = y_; %#ok<AGROW>
end
sel = yrs >= 1990;
Ks = Kann(sel); Is = Iann(sel);
Kt = Ks(2:end); Kt1 = Ks(1:end-1); It = Is(2:end);
s = (Kt1 * (Kt - It)') / (Kt1 * Kt1');
delta_h_q = 1 - s^0.25;
Kq = nan(numel(I), 1);
s0 = find(qt == 2 & ~isnan(Kj) & ~isnan(I), 1);
Kq(s0) = Kj(s0);
for t_ = s0+1:numel(I)
    if isnan(I(t_)), break; end
    Kq(t_) = (1 - delta_h_q) * Kq(t_-1) + I(t_);
end
for ii = 1:numel(years)
    y_ = years(ii);
    j = find(yr == y_ & qt == 2, 1);
    if ~isempty(j) && ~isnan(Kj(j)) && ~isnan(Kq(j))
        Kq(yr == y_) = Kq(yr == y_) * (Kj(j) / Kq(j));
    end
end
TP = readtable(fullfile(root, 'data', 'abs_3101_erp_q.csv'), 'VariableNamingRule', 'preserve');
tps = string(TP.('TIME_PERIOD'));
[yq_p, ord] = sort(str2double(extractBefore(tps, 5))*4 + str2double(extractAfter(tps, '-Q')));
pop = double(TP.('OBS_VALUE')); pop = pop(ord);
[tfp, locp] = ismember(yq_I, yq_p);
lnpop = nan(size(yq_I)); lnpop(tfp) = log(pop(locp(tfp)));
mh = ~isnan(Kq) & ~isnan(lnpop) & yr >= 1990;
ih = find(mh);
[~, g] = hp_filter(log(Kq(ih)) - lnpop(ih), 1600);
hd_pct = -100 * g;
yq_h = yq_I(ih);
[tfk, lock] = ismember(keys(:), yq_h);
hk = nan(numel(keys), 1); hk(tfk) = hd_pct(lock(tfk));

% gaps
lnI = log(Ic);
cpi = cumprod(1 + pi/100);
[~, g] = hp_filter(log(phn ./ cpi), 1600);
ph_gap = 100 * g;
[~, g] = hp_filter(log(phn ./ pIH), 1600);
qtob_gap = 100 * g;
[~, rmort_gap] = hp_filter(mrt - 4*pi, 1600);
rrgap = (irate - pi) - (ibar - pibar);                 % policy real-rate gap (live vintage)
[~, rmlh_gap] = hp_filter(mrt/4 - pi, 1600);           % MORTGAGE real-rate gap, %/q model class
dlnI = 100 * diff(lnI);
dph = diff(ph_gap);                                    % real house-price appreciation (pp/q)

% ---------- (1) c_eg in the housing-investment host (T1.6 form + capgains) ----------
T = numel(dlnI);
y1 = dlnI(2:end);
X1 = [ones(T-1,1), dlnI(1:end-1), yg(2:T), qtob_gap(2:T), rmort_gap(2:T), dph(1:end-1)];
R1 = ols_full(X1, y1);

% ---------- (2) house-price ECM: policy vs mortgage real rate (live form + hd) ----------
T2 = numel(dph);
y2 = dph(2:end);
Xp = [ones(T2-1,1), dph(1:end-1), rrgap(2:T2),    ph_gap(2:T2), hk(2:T2)];
Rp = ols_full(Xp, y2);
Xm = [ones(T2-1,1), dph(1:end-1), rmlh_gap(2:T2), ph_gap(2:T2), hk(2:T2)];
Rm = ols_full(Xm, y2);

res = struct('c_eg', R1.b(6), 't_eg', R1.tstat(6), 'b_ph_ih', R1.b(4), 'R2_host', R1.R2, ...
             'a_r_policy', Rp.b(3), 'R2_policy', Rp.R2, ...
             'a_r_mort', Rm.b(3), 't_mort', Rm.tstat(3), 'R2_mort', Rm.R2, ...
             'rho_ph_m', Rm.b(2), 'lambda_ph_m', -Rm.b(4), 'a_hd_m', Rm.b(5), 'sd_m', Rm.sd, 'N', Rm.n);

L = {};
L{end+1} = 'Housing capital-gains expectations + mortgage-rate switch (T1.5 / G4)';
L{end+1} = '';
L{end+1} = '(1) HOST + c_eg*dph_real(-1)  [T1.6 Tobin-Q form; ECB-MC prior 0.4, PEER-A adaptive]';
L{end+1} = sprintf('    c_eg=%+.4f (t=%+.2f)  [b_ph=%+.4f (t=%+.2f) rho=%+.3f a_y=%+.3f a_uc=%+.3f] R2=%.3f N=%d', ...
                   R1.b(6), R1.tstat(6), R1.b(4), R1.tstat(4), R1.b(2), R1.b(3), R1.b(5), R1.R2, R1.n);
L{end+1} = '';
L{end+1} = '(2) dln_ph ECM, LIVE form (lag, rate, ph_gap, hd) — POLICY vs MORTGAGE real rate:';
L{end+1} = sprintf('    [policy i_gap  ] a_r=%+.4f (t=%+.2f) rho=%+.3f lambda=%+.4f a_hd=%+.3f R2=%.3f', ...
                   Rp.b(3), Rp.tstat(3), Rp.b(2), -Rp.b(4), Rp.b(5), Rp.R2);
L{end+1} = sprintf('    [mortgage i_lh ] a_r=%+.4f (t=%+.2f) rho=%+.3f lambda=%+.4f a_hd=%+.3f R2=%.3f N=%d std=%.4f', ...
                   Rm.b(3), Rm.tstat(3), Rm.b(2), -Rm.b(4), Rm.b(5), Rm.R2, Rm.n, Rm.sd);
L{end+1} = '';
L{end+1} = 'VERDICTS (2026-06-11): c_eg ADOPTED (+0.548, t=2.5, right-signed, brackets the';
L{end+1} = 'ECB-MC 0.4 prior) with the JOINTLY re-estimated b_ph_ih=+0.0778 (matched form —';
L{end+1} = 'momentum absorbs part of the level-gap effect). i_lh SWITCH REJECTED: the policy';
L{end+1} = 'rate fits better on every stat (R2 0.361 vs 0.347, t -2.85 vs -2.34) — house';
L{end+1} = 'prices respond to rate NEWS faster than the mortgage stock reprices; the i_lh';
L{end+1} = 'cash-flow channel already runs through DSR->consumption (T1.2). BK-fragility';
L{end+1} = 'protocol: alpha_ph_y=0 loop stays closed; gates verify edim + Q200 reversion.';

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
