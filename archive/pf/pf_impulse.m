function [dev, wall, ok, oo_] = pf_impulse(M_, options_, oo_, ss, exo_ix, val, T)
% PF_IMPULSE  one-period impulse `val` to exogenous column exo_ix at the first simulated
% quarter, horizon T, from a PFMODE=1 compile. Returns deviations from steady state
% (endo_nbr x T), wall time, and the solver status flag.
%
% Requires M_/options_/oo_ from a `dynare au_pac.mod -DREGIME=<r> -DPFMODE=1` compile.
% PF output is a SCENARIO EXHIBIT, NEVER GATE EVIDENCE (R6, register 1.-65): no pin,
% battery item, or conformance verdict may cite a PF path where a stochastic object exists.

maxlag = M_.maximum_lag;
options_.periods = T;
oo_ = perfect_foresight_setup(M_, options_, oo_);
oo_.exo_simul(:) = 0;
oo_.exo_simul(maxlag+1, exo_ix) = val;
tt = tic;
oo_ = perfect_foresight_solver(M_, options_, oo_);
wall = toc(tt);
ok = oo_.deterministic_simulation.status;
dev = oo_.endo_simul(:, maxlag+1:maxlag+T) - ss;
end
