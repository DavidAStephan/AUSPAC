% diag_eps_nt_ugap.m -- deep-review M8: does a permanent care-economy employment trend shock
% (eps_nt -> nmk_trend) permanently shift u_gap (natural-rate violation)?
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod nograph;   % REGIME=0 production
options_.noprint = 1; options_.nograph = 1; options_.irf = 400;
[~, oo2] = stoch_simul(M_, options_, oo_, {'u_gap';'yhat_au';'ln_QN_nmk';'pi_w';'i_gap'});
sc = 1;  % 1-sigma
g = @(n) oo2.irfs.([n '_eps_nt']) * sc;
u = g('u_gap')*100; y = g('yhat_au')*100; q = g('ln_QN_nmk')*100; w = g('pi_w'); ii = g('i_gap');
fprintf('\n=== eps_nt (1sd) long IRF, REGIME=0 ===\n');
fprintf('%-10s %10s %10s %10s %10s\n','Q','u_gap(pp)','yhat(%)','QN_nmk(%)','i_gap');
for q_ = [4 20 40 100 200 400]
    fprintf('%-10d %10.4f %10.4f %10.4f %10.4f\n', q_, u(q_), y(q_), q(q_), ii(q_));
end
fprintf('u_gap end-drift (Q392->Q400): %.5f pp; VERDICT: %s\n', u(400)-u(392), ...
    merge_verdict(abs(u(400)) > 0.02));
function s = merge_verdict(bad); if bad, s='PERMANENT u_gap SHIFT (M8 confirmed)'; else, s='u_gap reverts (M8 not confirmed)'; end; end
