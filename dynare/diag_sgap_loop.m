% diag_sgap_loop.m -- isolate the driver of the VAR-regime FX-CPI oscillation
% (deep-review M2 follow-up). Compile once, re-solve under param overrides.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod nograph;   % REGIME=0
configs = { ...
  'pi=0.01 kw=17',         {{'alpha_s_pi',0.01}}; ...
  'pi=0.01 kw=25',         {{'alpha_s_pi',0.01},{'kappa_w',25}}; ...
  'pi=0.01 kw=34',         {{'alpha_s_pi',0.01},{'kappa_w',34}}; ...
  'pi=0.01 kw=50',         {{'alpha_s_pi',0.01},{'kappa_w',50}}; ...
  'pi=0.02 kw=34',         {{'alpha_s_pi',0.02},{'kappa_w',34}}; ...
  'pi=0.01 kw=70',         {{'alpha_s_pi',0.01},{'kappa_w',70}} ...
};
p0 = M_.params;
stdv = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'), strcmp(M_.exo_names,'eps_i')));
sc = 0.25/stdv;
options_.noprint = 1; options_.nograph = 1; options_.irf = 60;
for c = 1:size(configs,1)
    M_.params = p0;
    ov = configs{c,2};
    for j = 1:numel(ov), M_.params(strcmp(M_.param_names, ov{j}{1})) = ov{j}{2}; end
    try
        [info, oo2] = stoch_simul(M_, options_, oo_, {'pi_au';'s_gap';'yhat_au';'pi_w'});
        pv = oo2.irfs.pi_au_eps_i * sc; sv = oo2.irfs.s_gap_eps_i * sc * 100; yv = oo2.irfs.yhat_au_eps_i * sc * 100; wv = oo2.irfs.pi_w_eps_i * sc;
        ye = 4*movmean(pv,4);
        fprintf('RES %-16s pi lobes: %+.4f/%+.4f | yr-ended trough %+.3f pp | pi_w peak %+.4f | s_gap %+.2f/%+.2f | yhat %+.3f\n', ...
            configs{c,1}, min(pv), max(pv(2:end)), min(ye), wv(find(abs(wv)==max(abs(wv)),1)), min(sv), max(sv(2:end)), min(yv));
    catch ME
        fprintf('RES %-20s SOLVE FAIL: %s\n', configs{c,1}, ME.message);
    end
end
