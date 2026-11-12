% system_roots_probe -- REVIEW ROW 0.7 (register §1.-1173): the eigenvalues of the R0 one-step map at the END of the no-shock baseline,
% READ not walled. The backward model is G0*y(t) + G1*y(t-1) + Gx*x(t) = 0 to first order; the roots are those of -G0\G1 evaluated at the
% last two quarters of the data-launched no-shock path (Dynare's own sparse dynamic Jacobian; no numerical differencing).
% A modulus above 0.995 is NAMED (the variables that load most on its eigenvector) so that it can be owned: unit roots here are the level
% states the model carries by design (prices, stocks, trends in levels); a root above one is a finding.
% CWD = auspac/model. ENV: ROOTS_OUT (default ../probes/system_roots_report.txt), ROOTS_T (horizon, default 200).
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ oo_
out = getenv('ROOTS_OUT'); if isempty(out), out = fullfile(root, 'probes', 'system_roots_report.txt'); end
RT = str2double(getenv('ROOTS_T')); if ~isfinite(RT), RT = 200; end
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
evalc('[init, innov0, exon, last] = auspac_baseline(RT);'); s0 = simul_backward_model(init, RT, innov0);
n = M_.endo_nbr; names = cellstr(M_.endo_names);
s0x = feval([M_.fname '.dynamic_set_auxiliary_series'], s0, M_.params);   % the auxiliaries (lags beyond one, diff terms) are not in the simulated dseries
Y = nan(n, 2); for j = 1:n, d = s0x{names{j}}.data; Y(j, :) = d(end-1:end)'; end
assert(all(isfinite(Y(:))), 'system_roots_probe: the baseline path carries a non-finite value at its end (%s)', strjoin(names(any(~isfinite(Y), 2))', ' '));
xT = innov0.data(end, :); assert(numel(xT) == M_.exo_nbr, 'system_roots_probe: exogenous count');
assert(M_.maximum_lead == 0, 'system_roots_probe: the model carries a lead; this probe is for the backward (R0) model');
y3 = [Y(:, 1); Y(:, 2); Y(:, 2)];
res = feval([M_.fname '.dynamic_resid'], y3, xT, M_.params, zeros(n, 1));
g1 = feval([M_.fname '.dynamic_g1'], y3, xT, M_.params, zeros(n, 1), M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr);
G1 = full(g1(:, 1:n)); G0 = full(g1(:, n+1:2*n)); assert(nnz(g1(:, 2*n+1:3*n)) == 0, 'system_roots_probe: a lead column is not empty');
A = -G0 \ G1; [V, D] = eig(A); ev = diag(D); [~, o] = sort(abs(ev), 'descend'); ev = ev(o); V = V(:, o);
f = fopen(out, 'w');
fprintf(f, 'AUSPAC SYSTEM ROOTS PROBE -- review row 0.7, R0, READ not walled. run stamp %s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'));
fprintf(f, 'the one-step map -G0\\G1 at the last two quarters of the %d-quarter no-shock baseline; %d endogenous (auxiliaries included); max |residual| there %.2e\n', RT, n, max(abs(res)));
m = abs(ev); fprintf(f, 'roots: %d nonzero (|.| > 1e-8); above 1 + 1e-6: %d; in (0.995, 1 + 1e-6]: %d; in (0.95, 0.995]: %d; complex pairs with modulus > 0.5: %d\n', ...
        sum(m > 1e-8), sum(m > 1 + 1e-6), sum(m > 0.995 & m <= 1 + 1e-6), sum(m > 0.95 & m <= 0.995), sum(m > 0.5 & abs(imag(ev)) > 1e-8)/2);
fprintf(f, 'READING: the model carries prices, nominal flows and capital stocks in LEVELS that grow on the baseline, so their roots are one plus the\n');
fprintf(f, 'quarterly growth rate of that level (the price level at one plus inflation, nominal GDP at one plus nominal growth); the unit roots are\n');
fprintf(f, 'accumulators with no feedback (reporting levels, the residual debt account). Neither is an instability of the gaps. A root above one\n');
fprintf(f, 'whose eigenvector loads on a GAP or a RATE would be a finding.\n');
fprintf(f, '\n%-4s %-12s %-12s %-10s %-9s  %s\n', '#', 'real', 'imag', 'modulus', 'period q', 'largest eigenvector loadings');
for k = 1:numel(ev)
    if m(k) < 0.5, break, end
    if imag(ev(k)) < -1e-12, continue, end   % one line per complex pair
    per = ''; if abs(imag(ev(k))) > 1e-8, per = sprintf('%.1f', 2*pi/abs(angle(ev(k)))); end
    v = abs(V(:, k)); [~, iv] = sort(v, 'descend'); lab = strjoin(arrayfun(@(i) sprintf('%s %.2f', names{i}, v(i)/v(iv(1))), iv(1:4)', 'UniformOutput', false), ', ');
    tag = ''; if m(k) > 1 + 1e-6, tag = '  <-- ABOVE ONE'; elseif m(k) > 0.995, tag = '  <-- unit / near-unit'; end
    fprintf(f, '%-4d %+-12.6f %+-12.6f %-10.6f %-9s  %s%s\n', k, real(ev(k)), imag(ev(k)), m(k), per, lab, tag);
end
fprintf(f, '\n(%d further roots have modulus below 0.5 and are not listed)\n', sum(m < 0.5));
fclose(f); disp('SYSTEM ROOTS PROBE: DONE');
