function res = estimate_mining_capital_elasticity(outfile)
%ESTIMATE_MINING_CAPITAL_ELASTICITY  MATLAB port of
%   estimate_mining_capital_elasticity.py (audit L3 / kappa_qk_m). Reproduces
%   results_mining_capital_elasticity.txt:
%   [levels] kK=+0.514 (t=+18.64) kL=-0.174 (t=-5.56) R2=0.989 DW=0.34
%   [growth] kK=+0.326 (t=+2.27)  kL=+0.068 (t=+1.51) R2=0.078 DW=2.27
%
%   Levels + growth production-function estimates of the mining capital
%   elasticity on supply_data_sector.mat (*_lvl = already-log; do NOT re-log),
%   controlling for the commodity HP-gap (RBA i02 A$ index, col 2/GRCPAIAD,
%   quarterly mean) on the 1990Q1+ grid. The live kappa_qk_m=0.51 is the
%   labour-controlled LEVELS slope.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'matlab_io'));
addpath(fullfile(here, '..', 'pac_helpers'));
if nargin < 1 || isempty(outfile)
    outfile = fullfile(here, 'results_mining_capital_elasticity.matport.txt');
end

S = load_supply_sector();
lnQ = S.q_m_lvl(:); lnK = S.k_m_lvl(:); lnN = S.n_m_lvl(:); lnH = S.h_m_lvl(:);
nQ = numel(S.yq);

% commodity (RBA i02 A$ index), monthly -> quarterly mean, log, mapped onto the grid
f = fullfile(auspac_root(), 'data', 'abs_rba', 'rba_i02_commodity.xlsx');
[yq_c, cv] = load_commodity_quarterly(f);
lncom = nan(nQ, 1);
[tf, loc] = ismember(S.yq, yq_c);
lncom(tf) = log(cv(loc(tf)));

ln_lab = lnN + lnH;                       % labour input (persons * hours/worker)
mask = ~isnan(lnQ) & ~isnan(lnK) & ~isnan(ln_lab) & ~isnan(lncom);

% commodity HP-gap (utilisation control), on the grid-mapped series' valid span
comgap = nan(nQ, 1);
v = ~isnan(lncom);
[~, g] = hp_filter(lncom(v), 1600);
comgap(v) = g;

% ---------- LEVELS (cointegrating) production fn: lnQ = a + kK*lnK + kL*lnL + comgap + trend ----------
idx = find(mask);
t = (idx - idx(1)) / 4;
Xl = [ones(numel(idx),1), lnK(idx), ln_lab(idx), comgap(idx), t];
Rl = ols_full(Xl, lnQ(idx));

% ---------- GROWTH form: dlnQ = c + kK*dlnK + kL*dlnL + b*d(comgap) ----------
dlnQ = diff(lnQ); dlnK = diff(lnK); dlnL = diff(ln_lab); dcom = diff(comgap);
m2 = mask(2:end) & mask(1:end-1);
Xg = [ones(sum(m2),1), dlnK(m2), dlnL(m2), dcom(m2)];
Rg = ols_full(Xg, dlnQ(m2));

res = struct('kK_levels', Rl.b(2), 'kL_levels', Rl.b(3), 'R2_levels', Rl.R2, ...
             'kK_growth', Rg.b(2), 'kL_growth', Rg.b(3), 'R2_growth', Rg.R2, ...
             'n_levels', Rl.n, 'n_growth', Rg.n);

L = {};
L{end+1} = 'Mining capacity capital elasticity kappa_qk_m (audit L3)';
L{end+1} = '';
L{end+1} = sprintf('[levels]  kK=%+.3f (t=%+.2f) kL=%+.3f (t=%+.2f) R2=%.3f DW=%.2f', ...
                   Rl.b(2), Rl.tstat(2), Rl.b(3), Rl.tstat(3), Rl.R2, Rl.dw);
L{end+1} = sprintf('[growth]  kK=%+.3f (t=%+.2f) kL=%+.3f (t=%+.2f) R2=%.3f DW=%.2f', ...
                   Rg.b(2), Rg.tstat(2), Rg.b(3), Rg.tstat(3), Rg.R2, Rg.dw);
L{end+1} = '';
L{end+1} = 'PEER-A anchor (CRS-CES capital share, rent lumped in): kappa ~ alpha_m = 0.84';
L{end+1} = 'PEER-B anchor (rent as fixed factor): reproducible-capital ~ 0.42-0.59';
L{end+1} = 'Direct VA slopes are cycle/small-sample-contaminated; use the structural capital-share anchor.';

write_results(outfile, L);
end
