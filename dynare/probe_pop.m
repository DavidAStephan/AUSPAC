% probe_pop.m -- permanent population shock: does +1% population raise output +1%?
% eps_pop_bar hits dln_pop_bar (AR rho_pop=0.95); the population LEVEL = cumsum(dln_pop_bar),
% which converges to a permanent step by the end of the irf=200 horizon. Report LR ratios
% of each output/employment level to the permanent population level. Production regime (VAR).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph noclearall;
g = @(v) oo_.irfs.([v '_eps_pop_bar']);

dpop = g('dln_pop_bar');            % population GROWTH IRF
poplvl = cumsum(dpop);              % population LEVEL = integral
popLR = poplvl(end);                % permanent population level step
fprintf('\n============ PERMANENT POPULATION SHOCK (eps_pop_bar, REGIME=0) ============\n');
fprintf('population LEVEL LR step = %.5f (cumsum dln_pop_bar, end of 200q)\n', popLR);
fprintf('  %-12s %12s %12s   ratio-to-pop (target 1.000 for 1:1)\n','var','LR level','');
for v = {'ln_Q','ln_QN','ln_Q_nmk','ln_QN_nmk','ln_QN_nm','ln_QN_m','ln_Q_dw','ln_Q_ag','ln_N','ln_N_nmk'}
    x = g(v{1}); fprintf('  %-12s %12.5f %12s   %.4f\n', v{1}, x(end), '', x(end)/popLR);
end
% per-capita (should be ~0 if output scales 1:1 with population)
lnQ = g('ln_Q');
fprintf('  %-12s %12.5f %12s   (per-capita: ln_Q - pop, want ~0)\n','ln_Q-pop', lnQ(end)-popLR, '');
fprintf('============================================================================\n');
