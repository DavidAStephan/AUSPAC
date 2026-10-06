function regime_anticipation_run(regime)
% regime_anticipation_run(regime) -- compute permanent-shock IRFs under one expectation regime
% and cache them by NAME (indices differ across regimes: REGIME=1 drops the belief-VAR b_* block).
%
%   matlab -sd dynare -batch "addpath(<here>); regime_anticipation_run(0)"
%   matlab -sd dynare -batch "addpath(<here>); regime_anticipation_run(1)"
%
% REGIME=0 forms the PAC expectation from the FROZEN h-vector on a backward belief VAR.
% REGIME=1 uses the forward MCE recursion  pac_exp = (1-b0)*beta*pac_exp(+1) + b0*(target - target(-1)),
% i.e. genuine model-consistent anticipation, permanent shifts included.
% The gap between them IS the cost of the backward-VAR approximation.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base', sprintf('dynare au_pac.mod -DREGIME=%d nograph noclearall', regime));
M_ = evalin('base','M_'); oo_ = evalin('base','oo_');

T = 400;
dr = oo_.dr; iv = dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else,                     ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx = iv(ns + (1:(np+nb)));
endo = cellstr(M_.endo_names); exo = cellstr(M_.exo_names);

shk  = {'eps_pop_bar','eps_gprod','eps_lambdaN_LR','eps_tot_perm'};
vars = {'c_hat','ln_c_level','pac_expectation_pac_c','pv_yh','yh_ratio_hat', ...
        'dln_c','yhat_au','ib_m_hat','ln_ib_m_cyc','pac_expectation_pac_ib_m', ...
        's_gap','s_bar','e_level','de_level','pcom_level','pcom_bar','dln_ib_m','pv_i_uip'};

R = struct(); R.regime = regime; R.T = T; R.shocks = shk; R.vars = vars;
R.endo_nbr = M_.endo_nbr; R.exo_nbr = M_.exo_nbr;
for s = 1:numel(shk)
    j = find(strcmp(exo, shk{s}));
    if isempty(j), continue, end
    Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j)=1.0;
    Y(iv,1) = dr.ghu*u;
    for t=2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
    for v = 1:numel(vars)
        k = find(strcmp(endo, vars{v}));
        if isempty(k), R.(shk{s}).(vars{v}) = nan(1,T);
        else,          R.(shk{s}).(vars{v}) = Y(k,:);
        end
    end
end

out = fullfile(fileparts(mfilename('fullpath')), sprintf('regime%d_irf.mat', regime));
save(out, '-struct', 'R');
fprintf('regime_anticipation_run: wrote %s (endo=%d exo=%d)\n', out, M_.endo_nbr, M_.exo_nbr);
end
