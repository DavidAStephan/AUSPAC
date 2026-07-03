% diag_c_decomp.m -- deep-review M6: decompose the consumption monetary IRF into channel legs
% (REGIME=0 production; 100bp eps_i; zero one channel at a time and measure the trough change).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod nograph;
configs = { ...
  'baseline',        {}; ...
  'no wealth',       {{'a_c_w',0}}; ...
  'no perm-income',  {{'a_c_yh',0}}; ...
  'no rate legs',    {{'b2_c',0},{'a_c_i',0},{'a_c_pi',0}}; ...
  'no HtM legs',     {{'b_HtM',0},{'b_HtM_tr',0},{'b_HtM_pr',0}}; ...
  'no DSR/dep',      {{'alpha_DSR',0},{'alpha_dep',0}}; ...
  'no leverage',     {{'kappa_debt',0}} ...
};
p0 = M_.params;
stdv = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'), strcmp(M_.exo_names,'eps_i')));
sc = 0.25/stdv;
options_.noprint = 1; options_.nograph = 1; options_.irf = 60;
base_tr = NaN;
for c = 1:size(configs,1)
    M_.params = p0;
    ov = configs{c,2};
    for j = 1:numel(ov), M_.params(strcmp(M_.param_names, ov{j}{1})) = ov{j}{2}; end
    try
        [~, oo2] = stoch_simul(M_, options_, oo_, {'ln_c_level';'yhat_au'});
        cv = oo2.irfs.ln_c_level_eps_i * sc * 100; yv = oo2.irfs.yhat_au_eps_i * sc * 100;
        [tr, qtr] = min(cv);
        if c == 1, base_tr = tr; end
        fprintf('RES %-16s C trough %+.3f%% @Q%-3d (leg contribution %+.3f pp) | yhat trough %+.3f%%\n', ...
            configs{c,1}, tr, qtr, tr - base_tr, min(yv));
    catch ME
        fprintf('RES %-16s FAIL: %s\n', configs{c,1}, ME.message);
    end
end
fprintf('leg contribution = trough(no-leg) - trough(baseline); positive = the leg DEEPENS the C fall\n');
