% diag_nfa_units.m -- decompose the post-M4 nfa_gdp monetary IRF (deep-review follow-up)
% Runs REGIME=2 (HYBRID), 100bp eps_i, prints the nfa_gdp flow decomposition.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=2 nograph;
H = 200;
iexo = strmatch('eps_i', M_.exo_names, 'exact');
y0 = zeros(M_.endo_nbr,1);
irf = zeros(M_.endo_nbr, H);
ex = zeros(H, M_.exo_nbr); ex(1,iexo) = 1.00;  % 100bp
yprev = y0;
for t = 1:H
    yprev_dr = yprev(oo_.dr.order_var);
    ynew = oo_.dr.ghx * yprev_dr(M_.nstatic+1:M_.nstatic+M_.nspred) + oo_.dr.ghu * ex(t,:)';
    irf(oo_.dr.order_var, t) = ynew;
    yprev = irf(:, t);
end
pick = @(n) irf(strmatch(n, M_.endo_names, 'exact'), :);
vars = {'nfa_gdp','tb_gap','inc_out_gap','s_gap','x_gap','m_ne_gap','m_e_gap','ln_d_iad_ne','ln_m_ne_level','ln_m_ne_eq'};
fprintf('\n=== nfa decomposition, 100bp eps_i, REGIME=2 ===\n');
fprintf('%-14s %10s %6s %10s %10s\n','var','peak','@Q','Q40','Q200');
for k = 1:numel(vars)
    v = pick(vars{k});
    [~,ip] = max(abs(v));
    fprintf('%-14s %10.4f %6d %10.4f %10.4f\n', vars{k}, v(ip), ip, v(40), v(200));
end
sg = pick('s_gap'); tb = pick('tb_gap'); io = pick('inc_out_gap');
rev = 0.45*100*[sg(1), diff(sg)];
fprintf('reval leg cumulative (45*Delta s_gap x100): %.4f pp at Q200\n', sum(rev));
fprintf('tb_gap cumulative Q1-40: %.4f pp\n', sum(tb(1:40)));
fprintf('inc_out cumulative Q1-40: %.4f pp\n', sum(io(1:40)));
