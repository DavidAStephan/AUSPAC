addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod nograph;
stdv = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'), strcmp(M_.exo_names,'eps_i')));
sc = 0.25/stdv; options_.noprint=1; options_.nograph=1; options_.irf=80;
[~, oo2] = stoch_simul(M_, options_, oo_, {'s_gap';'pi_au';'pi_w';'piQ';'i_10y';'dln_c';'ln_c_level';'yhat_au';'ln_Q'});
g = @(n,m) oo2.irfs.([n '_eps_i']) * sc * m;
V = {'s_gap',100;'pi_au',1;'pi_w',1;'piQ',1;'i_10y',1;'dln_c',100;'ln_c_level',100;'yhat_au',100;'ln_Q',100};
for k=1:size(V,1)
    r = g(V{k,1},V{k,2}); [~,i1]=min(r); [~,i2]=max(abs(r));
    fprintf('PIN %-11s min %+.4f @Q%-3d  maxabs %+.4f @Q%d\n', V{k,1}, min(r), i1, r(i2), i2);
end
