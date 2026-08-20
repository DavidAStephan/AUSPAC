function [init, innov0, exon, last] = twin_baseline(T)
% twin_baseline — the common setup every parity exercise needs: invert the
% residuals on history, then build a no-shock forward baseline of T quarters in
% which the exogenous LEVEL variables are held at their terminal values and every
% residual is zero. An exercise then copies innov0, perturbs one column, and
% differences the two simulations.
%
% Runs with CWD = dd_twin/model/ (the joint model's json lookups are CWD-relative).
% Every date is DERIVED: blocks arrive with different vintages (mining investment
% ends a quarter before the consumption panel) and a hardcoded terminal date would
% launch an experiment off a row of NaNs.

global M_ options_

root = fileparts(pwd);                                    % dd_twin/

% dynatol.f is an ABSOLUTE residual tolerance and the demand identity is written on
% cvm levels of order 1e5, so 1e-12 is below the double-precision floor there and the
% Newton cannot converge — see the long note in gates/pilot_gate.m (§1.-73). It only
% ever appeared to work while the model was recursive.
options_.dynatol.f = 1e-9;
options_.dynatol.x = 1e-12;
options_.simul.maxit = 200;

dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
dbase{'res_AU_HH_COR'} = [];
dbase{'res_AU_IB_M'}   = [];
dbase{'res_AU_IB_NM'}  = [];
dbase{'res_AU_IH'}     = [];
dbase{'res_AU_N'}      = [];
dbase{'res_AU_PQ'}     = [];
dbase{'res_AU_I10Y'}   = [];
dbase{'res_AU_S_GAP'}  = [];
dbase{'res_AU_W'}      = [];
dbase{'res_AU_X'}      = [];
dbase{'res_AU_M'}      = [];
dbase{'res_AU_G'}      = [];
dbase{'res_AU_U_GAP'}  = [];
dbase{'res_AU_KB'}     = [];   % §1.-76: the two capital accumulation identities
dbase{'res_AU_KH'}     = [];
dbase = equation.evaluate(dbase, {'AU_HH_TARGET', 'pe_ocor', 'pe_i_gap', 'AU_I_GAP_LAG', ...
                                  'pac_expectation_pac_mining', 'pe_ibnm_o', 'pe_rkb', ...
                                  'AU_IB_NM_TARGET', ...
                                  'pe_ih_o', 'pe_ih_igap', 'AU_IH_TARGET', ...
                                  'pac_expectation_pac_w', ...
                                  'pe_pq_o', 'pe_pq_piw', 'pe_pq_igap', 'AU_PQ_TARGET', ...
                                  'pe_x_o', 'pe_x_s', 'AU_X_TARGET', ...
                                  'pe_m_o', 'pe_m_s', 'pe_m_ygap', 'AU_M_TARGET', ...
                                  'pe_n_o', 'pe_n_ygap', 'AU_N_TARGET', 'pe_pq_ygap', ...
                                  'pac_expectation_pac_g', 'AU_U'});
dbase = dbase(dates('1994Q1'):dbase.dates(end));

mv   = intersect(dbase.name, [M_.endo_names; M_.exo_names]);
obs  = all(isfinite(dbase{mv{:}}.data), 2);
last     = dbase.dates(find(obs, 1, 'last'));
firstinv = max(dates('1995Q1'), dbase.dates(find(obs, 1, 'first')));

[dbase, info]     = checkdatabaseforinversion(dbase(firstinv:last), M_);
[residuals, ~]    = calibrateresiduals(dbase(firstinv+2:last), info, M_);

dbase_full = merge(dbase, residuals);
all_vars   = [setdiff(M_.exo_names, residuals.name); M_.endo_names];
dbase_mod  = dbase{all_vars{:}};

exon  = M_.exo_names;
Xterm = dbase_full{exon{:}};
X0    = repmat(Xterm(last).data, T, 1);
X0(:, startsWith(exon, 'res_')) = 0;
innov0 = dseries(X0, last+1, exon);

init = dbase_mod(firstobservedperiod(dbase_mod):last);
end
