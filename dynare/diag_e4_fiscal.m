% diag_e4_fiscal.m -- E4 payoff check: does a fiscal shock now update beliefs / reprice i_10y?
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod nograph;   % REGIME=0
options_.noprint=1; options_.nograph=1; options_.irf=40;
[~, oo2] = stoch_simul(M_, options_, oo_, {'i_10y';'b_g_gap';'b_yhat_nm';'b_i_gap';'pi_w';'yhat_au';'ln_Q';'i_au'});
stdv = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_g'), strcmp(M_.exo_names,'eps_g')));
sc = 1/stdv;  % per 1-unit... report per 1sd and note std
g = @(n,m) oo2.irfs.([n '_eps_g']) * m;
V = {'i_10y',1;'b_i_gap',1;'b_g_gap',100;'b_yhat_nm',100;'pi_w',1;'yhat_au',100;'ln_Q',100;'i_au',1};
fprintf('\n=== eps_g (1sd = %.4f) IRF, REGIME=0, E4 ===\n', stdv);
for k=1:size(V,1)
    r = g(V{k,1},V{k,2}); [~,i2]=max(abs(r));
    fprintf('E4RES %-10s peak %+.5f @Q%-3d Q20 %+.5f\n', V{k,1}, r(i2), i2, r(20));
end
