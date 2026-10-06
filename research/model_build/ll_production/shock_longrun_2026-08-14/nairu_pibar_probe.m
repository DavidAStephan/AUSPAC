function nairu_pibar_probe(regime)
% nairu_pibar_probe(regime) -- all-endo Q1200 UNIT-impulse IRFs for eps_ustar and eps_pibar_au.
% Consumed by sustained_fixedpoints.py, which builds the HELD-PERMANENTLY paths by superposition
% (linear model): NAIRU held -1pp forever, inflation-target exogenous component held +0.25/q.
%   matlab -sd dynare -batch "addpath('../research/model_build/ll_production/shock_longrun_2026-08-14'); nairu_pibar_probe(1); nairu_pibar_probe(0)"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base', sprintf('dynare au_pac.mod -DREGIME=%d nograph noclearall', regime));
M_ = evalin('base','M_'); oo_ = evalin('base','oo_');

T = 1200;
dr = oo_.dr; iv = dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else,                     ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx = iv(ns + (1:(np+nb)));
exo = cellstr(M_.exo_names);

R = struct(); R.regime = regime; R.T = T; R.endo_names = char(cellstr(M_.endo_names));
for S = {'eps_ustar','eps_pibar_au'}
    nm = S{1}; j = find(strcmp(exo,nm));
    Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j)=1.0;   % UNIT impulse, no scaling
    Y(iv,1) = dr.ghu*u;
    for t=2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
    R.data.(nm) = Y;
end
out = fullfile(fileparts(mfilename('fullpath')), sprintf('nairu_pibar_regime%d.mat', regime));
save(out,'-struct','R','-v7');
fprintf('nairu_pibar_probe: regime=%d endo=%d wrote %s\n', regime, M_.endo_nbr, out);
end
