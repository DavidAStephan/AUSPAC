function res = estimate_dwelling_supply(outfile)
%ESTIMATE_DWELLING_SUPPLY  MATLAB port of estimate_dwelling_supply.py
%   (Milestone-A / D1 dwelling-quasi-industry params). Reproduces
%   results_dwelling_supply.txt: delta_h=0.00718, kappa_qh=0.9497 (ANNUAL
%   growth elasticity), h_dw=1, rho_pdw=0.7580, rho_dw=0.9453, psi_dw=0.0119.
%
%   Four estimators + a seeded/Denton-lite quarterly PIM, all from
%   dwelling_data_quarterly.csv (+ house_price_spliced.csv for D1b):
%   [A] delta_h: annual PIM inversion on FY(June) stocks, (K_t - I_t) =
%       (1-delta)K_{t-1} through the origin, 1990+; FY-t investment =
%       Q3(t-1)+Q4(t-1)+Q1(t)+Q2(t).
%   [B] kappa_qh: HEADLINE = annual growth slope (0.9497, the committed
%       write-back); quarterly levels/growth-lag-grid are cross-checks on the
%       interpolated PIM path. h_dw = best-R2 lag (strict >, first wins ties).
%   [D] rho_pdw: demeaned AR(1) of rent-deflator inflation 1990+;
%       std(eps_pdw) is np.std ddof-0 => std(e,1).
%   [C] rho_dw/psi_dw: no-const gap law on HP gaps; std ddof-0 again.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_dwelling_supply.matport.txt');
end
root = auspac_root();

T0 = readtable(fullfile(root, 'data', 'dwelling_data_quarterly.csv'), 'VariableNamingRule', 'preserve');
yr = double(T0.('year'));
qt = double(T0.('quarter'));
Q  = double(T0.('Q_dw_cvm_sa'));            % ownership-of-dwellings GVA, CVM SA, quarterly
I  = double(T0.('I_dw_cvm_sa'));            % private dwelling GFCF total, CVM SA, quarterly
Kj = double(T0.('K_dw_cvm_annual_june'));   % net dwelling capital stock, CVM, June (Q2) rows only
Pr = double(T0.('rent_defl'));              % HFCE rent deflator

% ================= delta_h : annual PIM inversion =================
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
sel = yrs >= 1990;                          % modern sample (consistent vintages)
Ks = Kann(sel); Is = Iann(sel);
Kt = Ks(2:end); Kt1 = Ks(1:end-1); It = Is(2:end);
s = (Kt1 * (Kt - It)') / (Kt1 * Kt1');      % (K_t - I_t) = (1-delta) K_{t-1} through origin
delta_a_reg = 1 - s;
delta_a_avg = mean(1 - (Kt - It) ./ Kt1);
delta_h_q = 1 - (1 - delta_a_reg)^0.25;

% ================= quarterly capital path via PIM (for kappa cross-check) =================
qmaskI = ~isnan(I);
Kq = nan(numel(I), 1);
s0 = find(qt == 2 & ~isnan(Kj) & qmaskI, 1);   % seed: first June with K available
Kq(s0) = Kj(s0);
for t_ = s0+1:numel(I)
    if isnan(I(t_)), break; end
    Kq(t_) = (1 - delta_h_q) * Kq(t_-1) + I(t_);
end
% benchmark drift-correct to the annual June stocks (proportional, Denton-lite)
for ii = 1:numel(years)
    y_ = years(ii);
    j = find(yr == y_ & qt == 2, 1);
    if ~isempty(j) && ~isnan(Kj(j)) && ~isnan(Kq(j))
        Kq(yr == y_) = Kq(yr == y_) * (Kj(j) / Kq(j));
    end
end

lnQ = log(Q); lnK = log(Kq);

% ================= kappa_qh : levels (cointegrating) + growth, quarterly =================
m = ~isnan(lnQ) & ~isnan(lnK);
idx = find(m); idx = idx(idx >= s0);
t = (idx - idx(1)) / 4;
Rl = ols_full([ones(numel(idx),1), lnK(idx), t], lnQ(idx));

% growth, quarterly, lag grid h=0..6 (best R2, strict >)
dlnQ = diff(lnQ); dlnK = diff(lnK);
best_r2 = -Inf; h_dw = NaN; kappa_g = NaN;
for h = 0:6
    yv = dlnQ(h+1:end);
    if h > 0, xv = dlnK(1:end-h); else, xv = dlnK; end
    Lm = min(numel(yv), numel(xv)); yv = yv(1:Lm); xv = xv(1:Lm);
    mm = ~isnan(yv) & ~isnan(xv);
    yv = yv(mm); xv = xv(mm);
    if numel(yv) < 40, continue; end
    Rh = ols_full([ones(numel(yv),1), xv], yv);
    if Rh.R2 > best_r2
        best_r2 = Rh.R2; h_dw = h; kappa_g = Rh.b(2);
    end
end

% ================= kappa_qh : annual (cleaner, no interpolation) =================
Qa = []; Ka = []; yA = [];
for ii = 1:numel(years)
    y_ = years(ii);
    qm = (yr == y_) & ~isnan(Q);
    if sum(qm) == 4
        jj = find(yr == y_ & qt == 2, 1);
        if ~isempty(jj) && ~isnan(Kj(jj))
            Qa(end+1) = sum(Q(qm)); Ka(end+1) = Kj(jj); yA(end+1) = y_; %#ok<AGROW>
        end
    end
end
sa = yA >= 1990;
laQ = log(Qa(sa))'; laK = log(Ka(sa))';
ta = (yA(sa))'; ta = ta - ta(1);              % years since first
Rla = ols_full([ones(numel(laQ),1), laK, ta], laQ);          % levels annual
Rga = ols_full([ones(numel(laQ)-1,1), diff(laK)], diff(laQ)); % growth annual
kappa_qh = Rga.b(2);                          % HEADLINE write-back

% ================= rho_pdw : rent-deflator persistence (1990+) =================
piR = 100 * diff(log(Pr));                    % quarterly rent inflation (%)
selP = (yr(2:end) >= 1990) & ~isnan(piR);
piRs = piR(selP);
muP = mean(piRs);
yP = piRs(2:end) - muP; xP = piRs(1:end-1) - muP;
rho_pdw = (xP' * yP) / (xP' * xP);
eP = yP - rho_pdw * xP;
sd_pdw = std(eP, 1);                          % np.std ddof-0

% ================= rho_dw, psi_dw : dwelling-services utilisation gap (D1b) =================
[yq_hp, hpv] = load_macro_csv(fullfile(root, 'data', 'house_price_spliced.csv'), 'ph_spliced');
yq_rows = yr*4 + qt;
[tfh, loch] = ismember(yq_rows, yq_hp);
both = find(~isnan(Q) & tfh & yr >= 1990);
lnQg = log(Q(both));
lnHg = log(hpv(loch(both)));
[~, g] = hp_filter(lnQg, 1600);  gQ = 100 * g;
[~, g] = hp_filter(lnHg, 1600);  gH = 100 * g;
RG = ols_full([gQ(1:end-1), gH(1:end-1)], gQ(2:end));   % no constant
rho_dw = RG.b(1); psi_dw = RG.b(2);
sdG = std(RG.e, 1);                           % np.std ddof-0

res = struct('delta_h', delta_h_q, 'kappa_qh', kappa_qh, 'h_dw', h_dw, ...
             'rho_pdw', rho_pdw, 'rho_dw', rho_dw, 'psi_dw', psi_dw);

L = {};
L{end+1} = 'Dwelling Production-of-Rent capacity-ratchet params (Milestone-A / D1 + D1b)';
L{end+1} = '';
L{end+1} = sprintf('[A] delta_h (qtrly) = %.5f   [annual PIM %.4f reg / %.4f avg; FR-BDF bound 0.0045=1.8%%/yr]', ...
                   delta_h_q, delta_a_reg, delta_a_avg);
L{end+1} = sprintf(['[B] kappa_qh        = %.4f    [growth-A %.3f t=%.1f R2=%.3f; levels-A %.3f t=%.1f; ' ...
                    'growth-q %.3f; ~1 => PEER-A cre=xrcre*kdw validated]'], ...
                   kappa_qh, Rga.b(2), Rga.tstat(2), Rga.R2, Rla.b(2), Rla.tstat(2), kappa_g);
L{end+1} = sprintf('[B] h_dw            = %d             [quarterly capital->rent lag, best fit; PEER-A kdw(-1) => 1]', h_dw);
L{end+1} = sprintf(['[D] rho_pdw         = %.4f    [rent-deflator AR(1), HFCE CP/CVM 1990+; mean infl %.2f%%/yr; ' ...
                    'std(eps_pdw)=%.3f]'], rho_pdw, muP*4, sd_pdw);
L{end+1} = sprintf(['[C] rho_dw          = %.4f    [util-gap persistence; std(gap)=%.2f%% NEAR-ACYCLICAL vs ' ...
                    'multi-%% non-mining placeholder]'], rho_dw, std(gQ, 1));
L{end+1} = sprintf(['[C] psi_dw          = %.4f   [ph_gap pass-through, t=%.1f borderline; write verbatim; ' ...
                    'std(eps_q_dw)=%.3f]'], psi_dw, RG.tstat(2), sdG);
L{end+1} = '';
L{end+1} = sprintf('levels-quarterly: lnQ_dw = %+.2f + %.3f lnK_dw + %+.4f t  (t_K=%+.1f R2=%.3f DW=%.2f n=%d)', ...
                   Rl.b(1), Rl.b(2), Rl.b(3), Rl.tstat(2), Rl.R2, Rl.dw, Rl.n);
L{end+1} = 'data: K_dw 5204 net capital stock (ALL INDUSTRIES Dwellings CVM annual); I_dw=au_gfcf_dwelling (A2304098T CVM SA);';
L{end+1} = '      Q_dw ownership-of-dwellings GVA (A2529209F CVM SA). built by data/build_dwelling_data.py';   % DATA-AUDIT 2026-06-22 HD-1: was A2529206X (Trend); runtime uses SA A2529209F

write_results(outfile, L);
end
