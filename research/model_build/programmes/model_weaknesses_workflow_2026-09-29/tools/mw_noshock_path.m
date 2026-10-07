% mw_noshock_path -- the R0 no-shock (forecast-mode default) launch path of the live tree: u-gap, y-gap, GDP growth, Q1..Q40.
% CWD = auspac/model, called by name. Prints; writes nothing.
assert(isfile(fullfile(pwd,'consumption_joint.mod'))); root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity'));
global M_ options_
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[init, innov0, exon, last, desc] = auspac_baseline(200); s0 = simul_backward_model(init, 200, innov0); rs = (last+1):(last+200);
u = s0.AU_U_GAP(rs).data; y = 100*s0.AU_Y_GAP(rs).data; g = 400*diff(log(s0.AU_YER((last):(last+200)).data));
[mx, imx] = max(u(1:40)); fprintf('NOSHOCK R0 res_carry %s | u-gap Q1 %+.3f pp, max %+.3f pp @Q%d, Q20 %+.3f, Q40 %+.3f\n', desc.res_carry, u(1), mx, imx, u(20), u(40));
H = [1 2 4 6 8 9 10 12 16 20 40]; fprintf('%-10s', 'h'); fprintf('%8d', H); fprintf('\n');
fprintf('%-10s', 'u-gap pp'); fprintf('%+8.3f', u(H)); fprintf('\n'); fprintf('%-10s', 'y-gap %'); fprintf('%+8.3f', y(H)); fprintf('\n');
fprintf('%-10s', 'GDP g %a'); fprintf('%+8.2f', g(H)); fprintf('\n');
