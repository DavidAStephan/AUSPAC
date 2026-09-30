function res = estimate_qm_world_demand(outfile)
%ESTIMATE_QM_WORLD_DEMAND  T2.2 (roadmap 2026-06-11, G9): two mining
%   short-run channels.
%   (1) QUANTITY world-demand rationing in the utilisation gap:
%         q_m_gap = rho_qm*lag + psi_qm_wd*yhat_us(-1) + eps_q_m
%       — NOT the rejected PRICE channel (psi_qm on pcom_gap gave the
%       spurious +4% GDP and was zeroed); a demand-rationing leg is
%       fraction x fraction, seam-safe. Same gap construction as
%       estimate_mining_supply.m (HP-gap of mining VA).
%   (2) AU-supply -> world-price feedback (Pilbara outages move the index;
%       AU ~ 50% of seaborne iron ore):
%         dln_pcom = [T2.4 law] - phi_q*eps_q_m
%       identified event-study style: regress the T2.4 dln_pcom residual on
%       the (1)'s eps_q_m residual — a NEGATIVE coefficient = supply
%       disruptions raise the world price.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_qm_world_demand.matport.txt');
end
root = auspac_root();

% mining VA gap (estimate_mining_supply construction)
T = readtable(fullfile(root, 'data', 'market_sector_gva_splits.csv'), 'VariableNamingRule', 'preserve');
qmv = T.('q_mining');
if iscell(qmv), qmv = str2double(qmv); end
qmv = double(qmv);
d = T.('date');
keep = ~isnan(qmv);
lnQm = log(qmv(keep));
yq_qm = year(d(keep))*4 + quarter(d(keep));
[~, g] = hp_filter(lnQm, 1600);
qmgap = g;                                  % FRACTION (matches the model class)

% yhat_us (fraction in-model; estimation_data stores percent -> /100)
E = load(fullfile(root, 'archive', 'estimation_data.mat'));
yus = E.yhat_us(:) / 100;
yq_e = (1994*4+3:1994*4+2+numel(yus))';

[keys, qg, yu] = align_quarters(yq_qm, qmgap, yq_e, yus);

% (1) q_m_gap law
y1 = qg(2:end);
X1 = [qg(1:end-1), yu(1:end-1)];
R1 = ols_full(X1, y1);
eps_qm = nan(numel(keys), 1);
v1 = ~any(isnan([X1, y1]), 2);
eps_qm([false; v1]) = R1.e;                 % residuals aligned to t = 2..end

% (2) dln_pcom residual (T2.4 law: rho*lag + b_us*yhat_us + b_cn*cn_gap(-1)) on eps_qm
[dcom, vcom] = get_series('GRCPAIAD');                          % A$ RBA i02 commodity index (consolidated CSV)
yq_c = year(dcom)*4 + quarter(dcom);
[yq_c, oc] = unique(yq_c); cv = vcom(oc);                      % one obs per quarter (already Q-averaged upstream)
kc = ~isnan(cv); yq_c = yq_c(kc); cv = cv(kc);
dpc_all = 100 * diff(log(cv));
yq_d = yq_c(2:end);
[cdt, cval] = get_series('CHNPRINTO01IXPYM');                   % China IP y/y (consolidated CSV)
cval = double(cval);
yq_cn_m = year(cdt)*4 + quarter(cdt);
uq = unique(yq_cn_m);
cnq = arrayfun(@(q) mean(cval(yq_cn_m == q), 'omitnan'), uq);
kcn = ~isnan(cnq); uq = uq(kcn); cnq = cnq(kcn);
[~, gcn] = hp_filter(log(cnq), 1600);
cn_gap = 100 * gcn;

[k2, dpc, yu2] = align_quarters(yq_d, dpc_all, yq_e, yus*100);   % yhat_us back in pp (T2.4 units)
[tfc, locc] = ismember(k2, uq);
cg = nan(numel(k2), 1); cg(tfc) = cn_gap(locc(tfc));
[tfq, locq] = ismember(k2, keys);
eq = nan(numel(k2), 1); eq(tfq) = eps_qm(locq(tfq));

y2 = dpc(2:end);
X2 = [dpc(1:end-1), yu2(2:end), cg(1:end-1), eq(2:end)*100];   % eps_qm fraction -> pp (x100)
R2_ = ols_full(X2, y2);
phi_q = -R2_.b(4);                          % model sign: dln_pcom -= phi_q*eps_q_m(x100)

res = struct('rho_qm', R1.b(1), 'psi_qm_wd', R1.b(2), 'sd_qm', R1.sd, 'N1', R1.n, ...
             'phi_q', phi_q, 't_phi', R2_.tstat(4), 'N2', R2_.n);

L = {};
L{end+1} = 'Mining SR channels: world-demand rationing + AU-supply price feedback (T2.2 / G9)';
L{end+1} = '';
L{end+1} = '(1) q_m_gap = rho_qm*lag + psi_qm_wd*yhat_us(-1) + eps_q_m   [fraction x fraction]';
L{end+1} = sprintf('    rho_qm=%.4f (t=%+.2f)  psi_qm_wd=%.4f (t=%+.2f)  R2=%.3f DW=%.2f N=%d std=%.5f', ...
                   R1.b(1), R1.tstat(1), R1.b(2), R1.tstat(2), R1.R2, R1.dw, R1.n, R1.sd);
L{end+1} = '';
L{end+1} = '(2) dln_pcom(T2.4 residualized) on eps_q_m(x100, pp):  [model: dln_pcom -= phi_q*100*eps_q_m]';
L{end+1} = sprintf('    coeff=%+.4f (t=%+.2f) => phi_q=%+.4f  N=%d   [negative coeff = outages RAISE the index]', ...
                   R2_.b(4), R2_.tstat(4), phi_q, R2_.n);
L{end+1} = '';
L{end+1} = 'Decision rules: psi_qm_wd adopted if right-signed (+: world demand rations mining';
L{end+1} = 'output); phi_q adopted if the event-study coefficient is NEGATIVE (supply down ->';
L{end+1} = 'price up) and |t|>1.64 — else 0 (the psi_qm precedent: no spurious channels).';

write_results(outfile, L);
end
