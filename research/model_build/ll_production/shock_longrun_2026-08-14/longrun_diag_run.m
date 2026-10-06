function longrun_diag_run(regime)
% longrun_diag_run(regime) -- full-endogenous long-horizon IRFs for the two PERMANENT shocks
% (eps_pop_bar, eps_tot_perm), one expectation regime, T=1200. Diagnosis input for the
% REGIME=1 long-run failures found in research/blocks/industry/mining_pac_2026-08-14/STANDARD_SHOCKS.txt:
%   eps_pop_bar : R1 GDP -> +1.55 and rising at Q399 (homogeneity says +1.00; R0 delivers 1.001)
%   eps_tot_perm: R1 GDP -> -0.03 falling vs R0 +0.752 settled (destination disagreement)
%
%   matlab -sd dynare -batch "addpath('research/model_build/ll_production/shock_longrun_2026-08-14'); longrun_diag_run(1)"
%
% Saves ALL endogenous paths (endo_nbr x T) per shock so the excess can be attributed to
% specific states. Normalisation matches standard_shocks_run.m but at Q1199:
% pop scaled so ln_Leff_cyc(Q1199) = +1%, tot scaled so pcom_bar(Q1199) = +10.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base', sprintf('dynare au_pac.mod -DREGIME=%d nograph noclearall', regime));
M_ = evalin('base','M_'); oo_ = evalin('base','oo_');

T = 1200;
dr = oo_.dr; iv = dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else,                     ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx = iv(ns + (1:(np+nb)));
endo = cellstr(M_.endo_names); exo = cellstr(M_.exo_names);
gi = @(n) find(strcmp(endo,n));

R = struct(); R.regime = regime; R.T = T; R.endo_names = char(endo);
R.endo_nbr = M_.endo_nbr; R.param_nbr = M_.param_nbr;

S = { 'eps_pop_bar',  'pop_lr',  0.01
      'eps_tot_perm', 'pcombar', 10.00 };

for k = 1:size(S,1)
    nm = S{k,1}; j = find(strcmp(exo,nm));
    Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j)=1.0;
    Y(iv,1) = dr.ghu*u;
    for t=2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
    switch S{k,2}
      case 'pop_lr',  base = Y(gi('ln_Leff_cyc'),T-1);
      case 'pcombar', base = Y(gi('pcom_bar'),T-1);
    end
    Y = Y * (S{k,3}/base);
    R.data.(nm)  = Y;
    R.scale.(nm) = S{k,3}/base;
end

out = fullfile(fileparts(mfilename('fullpath')), sprintf('longrun_regime%d.mat', regime));
save(out,'-struct','R','-v7');
fprintf('longrun_diag_run: regime=%d endo=%d wrote %s\n', regime, M_.endo_nbr, out);
end
