addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod nograph;
stdv = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_g'), strcmp(M_.exo_names,'eps_g')));
sc = 1/(stdv*3.33); % 1pp of govt spending = scale 3.33 per the paper convention... use raw 1-sigma then rescale in print
options_.noprint=1; options_.nograph=1; options_.irf=40;
[~, oo2] = stoch_simul(M_, options_, oo_, {'ln_Q';'yhat_au';'dln_g'});
r = oo2.irfs.ln_Q_eps_i; %#ok<NASGU>
q = oo2.irfs.ln_Q_eps_g * 100; y = oo2.irfs.yhat_au_eps_g * 100;
% normalise: paper uses a 1pp-of-GDP govt shock = eps_g scaled 3.33 (w_g=0.24 -> 1/0.24=4.17? paper says 3.33)
[pk,ip] = max(q); [py,iy] = max(y);
fprintf('PING raw-1sd lnQ peak %+.4f%% @Q%d ; yhat %+.4f @Q%d ; 1sd eps_g = %.4f\n', pk, ip, py, iy, stdv);
fprintf('PING per-1pp-G (x3.33/sd conv as paper): lnQ %+.4f @Q%d\n', pk*3.33*stdv/stdv*(1/(stdv*100))*0, 0); % placeholder
