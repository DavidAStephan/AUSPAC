function mon_probe(regime)
% mon_probe(regime) -- all-endo T=400 unit-impulse IRF for eps_i, one regime.
% Diagnosis input for the REGIME=1 wrong-signed business-investment response to a
% monetary tightening (+1.05% @Q11 vs -0.91/-1.10 in R0/R2; STANDARD_SHOCKS 2026-08-14).
% Consumed by mon_decompose.py: decomposes i_10y into pv_i / tp / cp_gap / premium legs
% and traces the investment chain (uc_k_gap -> rKB_hat -> ib_hat -> ln_ib_level_nm).
%   matlab -sd dynare -batch "addpath('../research/model_build/ll_production/shock_longrun_2026-08-14'); mon_probe(1); mon_probe(2); mon_probe(0)"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base', sprintf('dynare au_pac.mod -DREGIME=%d nograph noclearall', regime));
M_ = evalin('base','M_'); oo_ = evalin('base','oo_');

T = 400;
dr = oo_.dr; iv = dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else,                     ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx = iv(ns + (1:(np+nb)));
exo = cellstr(M_.exo_names);

j = find(strcmp(exo,'eps_i'));
Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j)=1.0;   % unit impulse; scale to 100bp in the consumer
Y(iv,1) = dr.ghu*u;
for t=2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end

R = struct(); R.regime = regime; R.T = T; R.endo_names = char(cellstr(M_.endo_names));
R.data = Y;
out = fullfile(fileparts(mfilename('fullpath')), sprintf('mon_regime%d.mat', regime));
save(out,'-struct','R','-v7');
fprintf('mon_probe: regime=%d endo=%d wrote %s\n', regime, M_.endo_nbr, out);
end
