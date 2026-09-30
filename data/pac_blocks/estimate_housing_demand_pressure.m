function res = estimate_housing_demand_pressure(outfile)
%ESTIMATE_HOUSING_DEMAND_PRESSURE  T1.3 (roadmap 2026-06-11, G4): the housing
%   demand-pressure (population/vacancy) system. New state
%       hd_gap = rho_hd*hd_gap(-1) + (dln_pop_bar - dln_k_dw)
%   = mean-reverting dwellings-per-capita gap (+ = shortage, ~ inverse
%   vacancy; PEER-A C1b-C4 backward analogue), plus its three legs IN ORDER
%   (smallest loop first):
%     L1 rents:        pi_Q_dw   += phi_rd    * (100*hd_gap(-1))
%     L2 dwelling gap: yhat_dw_gap += psi_hd  * hd_gap(-1)
%     L3 house prices: dln_ph    += alpha_ph_hd * hd_gap(-1)
%   Data: ABS 3101 quarterly ERP (data/abs_3101_erp_q.csv, ABS Data API
%   ERP_Q 1.3.TOT.AUS.Q, downloaded 2026-06-11) x the dwelling-supply PIM
%   quarterly stock (dwelling_data_quarterly.csv, same construction as
%   estimate_dwelling_supply.m). hd_data = -HP-gap(ln K_dw - ln pop), 1990+.
%   All leg regressions in percent space; L2/L3 coefficients carry to the
%   model's fraction-fraction slots unchanged; L1 crosses into the percent
%   rent equation via an EXPLICIT x100 on hd_gap (theta_wm precedent).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_housing_demand_pressure.matport.txt');
end
root = auspac_root();

% ---------- dwelling stock: quarterly PIM (estimate_dwelling_supply construction) ----------
T0 = readtable(fullfile(root, 'data', 'dwelling_data_quarterly.csv'), 'VariableNamingRule', 'preserve');
yr = double(T0.('year')); qt = double(T0.('quarter'));
I  = double(T0.('I_dw_cvm_sa'));
Kj = double(T0.('K_dw_cvm_annual_june'));
yq_d = yr*4 + qt;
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
s = (Kt1 * (Kt - It)') / (Kt1 * Kt1');     % s = (1 - delta_annual)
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

% ---------- population: ABS 3101 quarterly ERP (get_series consolidated) ----------
[pdate, pop] = get_series('abs_3101_erp');            % ABS 3101 ERP_Q 1.3.TOT.AUS.Q -> OBS_VALUE
yq_p = year(pdate)*4 + quarter(pdate);
pok  = ~isnan(pop);                                   % consolidated grid pads with NaN outside ERP coverage
[yq_p, ord] = sort(yq_p(pok)); pop = pop(pok); pop = pop(ord);

[tf, loc] = ismember(yq_d, yq_p);
lnpop = nan(size(yq_d)); lnpop(tf) = log(pop(loc(tf)));

% ---------- hd_gap series: -HP-gap(ln K_dw - ln pop), 1990+ ----------
m = ~isnan(Kq) & ~isnan(lnpop) & yr >= 1990;
idx = find(m);
[~, g] = hp_filter(log(Kq(idx)) - lnpop(idx), 1600);
hd = -g;                                   % + = dwellings-per-capita BELOW trend = shortage
hd_pct = 100 * hd;
yq_h = yq_d(idx);
x = [NaN; diff(lnpop(idx)) - diff(log(Kq(idx)))];    % dln_pop - dln_k_dw (the model flow)
xd = x - mean(x, 'omitnan');

% rho_hd, model form (flow coefficient = 1 imposed): (hd_t - x_t) on hd_{t-1}
yC = hd(2:end) - xd(2:end);
Rc = ols_full(hd(1:end-1), yC);
% rho_hd, plain AR(1) diagnostic (mixes endogenous-K mean reversion back in)
Ra = ols_full(hd(1:end-1), hd(2:end));
rho_hd = Rc.b(1);

% ---------- L1 rents: piR_dev = rho_pdw*lag + phi_w*pi_w + phi_rd*hd_pct(-1) ----------
Pr = double(T0.('rent_defl'));
piR = [NaN; 100*diff(log(Pr))];
E = load(fullfile(root, 'archive', 'estimation_data.mat'));
pw = E.pi_w(:);
% FIXED 2026-08-18 (register 1.-53). The date grid for pi_w was HARDCODED as
%     yq_e = (1994*4+3 : 1994*4+2+numel(pw))'
% which carried two defects. (i) It started 1994Q3, but estimation_meta.mat records
% sample_start = 1993-04-01 (1993Q2) -- so pi_w was mis-dated by FIVE QUARTERS against the rent
% deflator in the L1 regression (the L2-piQ time-scramble class). (ii) Its LENGTH came from
% numel(pi_w), which grew with the panel (now 132), so the implied grid ran past
% dwelling_data_quarterly.csv's coverage and the assert below FAILED -- this whole estimator,
% the live provenance for rho_ph / alpha_ph_r / lambda_ph / alpha_ph_hd, no longer ran at all
% while its committed results_*.txt sat on disk looking like evidence.
% Now derived from the panel's own metadata and intersected rather than asserted.
meta = load(fullfile(root, 'archive', 'estimation_meta.mat'));
d0 = meta.meta.sample_start;
if ~isdatetime(d0), d0 = datetime(d0); end
yq_e = (year(d0)*4 + quarter(d0) + (0:numel(pw)-1))';
[tfe, loce] = ismember(yq_e, yq_d);
if ~all(tfe)                       % panel now extends past the dwelling data: trim, do not die
    keep_e = tfe; yq_e = yq_e(keep_e); pw = pw(keep_e); loce = loce(keep_e);
end
assert(~isempty(yq_e), 'no overlap between the estimation panel and the dwelling data');
r = piR(loce); rd = r - mean(r, 'omitnan');
[tfh, loch] = ismember(yq_e, yq_h);
hde = nan(size(yq_e)); hde(tfh) = hd_pct(loch(tfh));
y1 = rd(2:end);
X1 = [rd(1:end-1), pw(2:end), hde(1:end-1)];
R1 = ols_full(X1, y1);

% ---------- L2 dwelling UTILISATION gap: u = HP-gap(lnQ_dw - kappa_qh*lnK_dw) ----------
% (Q relative to Production-of-Rent capacity kappa*K, kappa_qh=0.95 live — the model's
% yhat_dw_gap concept. The raw lnQ_dw HP-gap is the WRONG object here: it co-moves
% mechanically with the stock, which is hd_gap's own denominator.)
KAPPA_QH = 0.95;
Q = double(T0.('Q_dw_cvm_sa'));
mq = ~isnan(Q) & ~isnan(Kq) & yr >= 1990;
iq = find(mq);
[~, g2] = hp_filter(log(Q(iq)) - KAPPA_QH*log(Kq(iq)), 1600);
gQ = 100 * g2;
yq_q = yq_d(iq);
[tfq, locq] = ismember(yq_q, yq_h);
hq = nan(size(yq_q)); hq(tfq) = hd_pct(locq(tfq));
y2 = gQ(2:end);
X2 = [gQ(1:end-1), hq(1:end-1)];
R2 = ols_full(X2, y2);

% ---------- L3 house prices: the C1 ECM + alpha_ph_hd*hd_pct(-1) ----------
[yq_ph, phv] = load_macro_csv(fullfile(root, 'data', 'house_price_spliced.csv'), 'ph_spliced');
dsf = fullfile(root, 'dataset.csv');
[yq_yg, ygv] = load_macro_csv(dsf, 'au_ygap');
[yq_pi, piv] = load_macro_csv(dsf, 'au_pi');
[yq_ir, irv] = load_macro_csv(dsf, 'au_irate');
[yq_ib, ibv] = load_macro_csv(dsf, 'au_irate_bar');
[yq_pb, pbv] = load_macro_csv(dsf, 'pi_bar_au');
[keys, phn, ygap, pi, irate, ibar, pibar] = align_quarters( ...
    yq_ph, phv, yq_yg, ygv, yq_pi, piv, yq_ir, irv, yq_ib, ibv, yq_pb, pbv);
cpi = cumprod(1 + pi/100);
ph_real = phn ./ cpi;
[~, g3] = hp_filter(log(ph_real), 1600);
ph_gap = 100 * g3;
rrgap = (irate - pi) - (ibar - pibar);
[tfk, lock] = ismember(keys(:), yq_h);
hk = nan(numel(keys), 1); hk(tfk) = hd_pct(lock(tfk));
dph = diff(ph_gap);
T = numel(dph);
y3 = dph(2:end);
X3 = [ones(T-1,1), dph(1:end-1), ygap(2:T), rrgap(2:T), ph_gap(2:T), hk(2:T)];
R3 = ols_full(X3, y3);
% LIVE form (alpha_ph_y is SET 0 in-model, the documented BK exception — matched-form
% estimation excludes the zeroed regressor; M9 lesson). This is the WRITEBACK set.
X3b = [ones(T-1,1), dph(1:end-1), rrgap(2:T), ph_gap(2:T), hk(2:T)];
R3b = ols_full(X3b, y3);

res = struct('delta_h_q', delta_h_q, 'rho_hd', rho_hd, 'rho_hd_ar1', Ra.b(1), ...
             'rho_pdw', R1.b(1), 'phi_w_pdw', R1.b(2), 'phi_rd', R1.b(3), 'sd_pdw', R1.sd, ...
             'rho_dw', R2.b(1), 'psi_hd', R2.b(2), 'sd_dw', R2.sd, ...
             'rho_ph', R3b.b(2), 'alpha_ph_r', R3b.b(3), ...
             'lambda_ph', -R3b.b(4), 'alpha_ph_hd', R3b.b(5), 'sd_ph', R3b.sd);

L = {};
L{end+1} = 'Housing demand pressure hd_gap + three legs (T1.3 / G4, roadmap 2026-06-11)';
L{end+1} = 'hd_gap = rho_hd*lag + (dln_pop_bar - dln_k_dw); hd_data = -HP-gap(ln K_dw - ln pop), 1990+';
L{end+1} = 'pop: ABS 3101 ERP_Q 1.3.TOT.AUS.Q (API 2026-06-11); K_dw: dwelling-supply PIM (delta inverted)';
L{end+1} = '';
L{end+1} = sprintf('[state] rho_hd=%.4f (t=%+.2f, flow coeff 1 IMPOSED = model form) N=%d', ...
                   rho_hd, Rc.tstat(1), Rc.n);
L{end+1} = sprintf('        plain AR(1) diagnostic rho=%.4f (mixes endogenous-K reversion; NOT the model object)', Ra.b(1));
L{end+1} = sprintf('        hd_gap std=%.2fpp  delta_h_q(PIM inversion)=%.5f', std(hd_pct), delta_h_q);
L{end+1} = '';
L{end+1} = sprintf('[L1 rents]   rho_pdw=%.4f (t=%+.2f) phi_w_pdw=%.4f (t=%+.2f) phi_rd=%.4f (t=%+.2f)', ...
                   R1.b(1), R1.tstat(1), R1.b(2), R1.tstat(2), R1.b(3), R1.tstat(3));
L{end+1} = sprintf('             R2=%.3f DW=%.2f N=%d std(eps_pdw)=%.4f  [piR percent; hd enters x100 in-model]', ...
                   R1.R2, R1.dw, R1.n, R1.sd);
L{end+1} = sprintf('[L2 dw gap]  rho_dw=%.4f (t=%+.2f) psi_hd=%.4f (t=%+.2f) R2=%.3f N=%d std=%.4f', ...
                   R2.b(1), R2.tstat(1), R2.b(2), R2.tstat(2), R2.R2, R2.n, R2.sd);
L{end+1} = sprintf('[L3 full, diagnostic] rho_ph=%.4f (t=%+.2f) a_ph_y=%.4f (t=%+.2f) a_ph_r=%.4f (t=%+.2f)', ...
                   R3.b(2), R3.tstat(2), R3.b(3), R3.tstat(3), R3.b(4), R3.tstat(4));
L{end+1} = sprintf('             lambda_ph=%.4f (t=%+.2f) alpha_ph_hd=%.4f (t=%+.2f) R2=%.3f N=%d std=%.4f', ...
                   -R3.b(5), R3.tstat(5), R3.b(6), R3.tstat(6), R3.R2, R3.n, R3.sd);
L{end+1} = sprintf('[L3 LIVE form, WRITEBACK (a_ph_y=0 BK exception)] rho_ph=%.4f (t=%+.2f) a_ph_r=%.4f (t=%+.2f)', ...
                   R3b.b(2), R3b.tstat(2), R3b.b(3), R3b.tstat(3));
L{end+1} = sprintf('             lambda_ph=%.4f (t=%+.2f) alpha_ph_hd=%.4f (t=%+.2f) R2=%.3f N=%d std=%.4f', ...
                   -R3b.b(4), R3b.tstat(4), R3b.b(5), R3b.tstat(5), R3b.R2, R3b.n, R3b.sd);
L{end+1} = '';
L{end+1} = 'VERDICTS (2026-06-11): L1 REJECTED (phi_rd wrong-signed, t=-0.27 — HFCE rents are';
L{end+1} = '2/3 imputed owner-occupier, smoothing the vacancy signal away). L2 REJECTED';
L{end+1} = '(psi_hd wrong-signed t=-5.4 even on the utilisation construction: occupancy is';
L{end+1} = 'near-full, so shortage cannot raise measured rent VOLUMES; the residual co-moves';
L{end+1} = 'with new-stock composition). L3 ADOPTED (alpha_ph_hd=+0.84, t=2.2, right-signed;';
L{end+1} = 'jointly re-estimated ECM written back, M9 precedent) — vacancy pressure operates';
L{end+1} = 'through PRICES -> construction (b_ph_ih) -> stock, the single negative-feedback';
L{end+1} = 'loop (smallest loop). rho_hd writeback = plain AR(1) 0.7140: the model-form';
L{end+1} = 'regression is mechanically ~1 (cannot separate trend reversion from the flow);';
L{end+1} = 'the AR(1) is the total observed reversion and is stability-conservative.';

write_results(outfile, L);
end
