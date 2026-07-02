% diag_var_cpi_lobes.m -- VAR-regime 100bp eps_i: pi_au / s_gap / i_au / u_gap paths
% (deep-review M2 follow-up: quantify the disinflation vs depreciation lobes)
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod nograph;   % REGIME=0 default
stdv = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'), strcmp(M_.exo_names,'eps_i')));
sc = 0.25/stdv;   % 1-std IRF -> 100bp annual
pv  = oo_.irfs.pi_au_eps_i * sc;        % %/q
pcv = oo_.irfs.pi_c_eps_i * sc;         % %/q
sv  = oo_.irfs.s_gap_eps_i * sc * 100;  % percent
iv  = oo_.irfs.i_au_eps_i * sc;         % %/q rate
if isfield(oo_.irfs,'u_gap_eps_i'), uv = oo_.irfs.u_gap_eps_i * sc * 100;
elseif isfield(oo_.irfs,'u_meas_rep_eps_i'), uv = oo_.irfs.u_meas_rep_eps_i * sc;
else, uv = nan(size(pv)); end
yv  = oo_.irfs.yhat_au_eps_i * sc * 100;
fprintf('\nQ   pi_au    pi_c     s_gap    i_au     u_gap    yhat\n');
for q = [1:16 20 24 32 40]
    fprintf('%-3d %+.4f  %+.4f  %+.3f  %+.4f  %+.3f  %+.3f\n', q, pv(q), pcv(q), sv(q), iv(q), uv(q), yv(q));
end
neg = min(pv); [~,qn] = min(pv); pos = max(pv); [~,qp] = max(pv);
fprintf('\npi_au lobes: disinflation %+.4f %%/q @Q%d (annualised %+.2f) | depreciation lobe %+.4f %%/q @Q%d\n', neg, qn, 4*neg, pos, qp);
fprintf('4q-MA year-ended trough: %+.4f pp p.a.\n', 4*min(movmean(pv,4)));
