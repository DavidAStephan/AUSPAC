% nl6_c1b_attrib -- ROW NL6-C1b: attribute the no-shock |dNFA| 0.67 pp (verifier STOP). On the POST-build R0 no-shock path, evaluate the
% EXACT trade balance (the live law) and the RETIRED linear law on the SAME inputs, quarter by quarter, and split exact - linear into
%   share leg      100*[(SHE_X - w_x)*(-x) - (SHE_M - w_m)*(-m)]            (first order: live nominal shares off the ported weights)
%   curvature leg  100*[SHE_X*(1 - e^x + x) - SHE_M*(1 - e^m + m)]         (second order in the gaps)
%   pcom leg       the commodity term, exact - linear
% with x = AU_X_GAP, m = AU_M_O - log(AU_M). The sum is checked against exact - linear to 1e-12. Also prints the pre/post AU_TB_GAP and
% AU_NFA_GDP differences against the pre-build snapshot nl_snap_NL6C1bpre.mat, and AU_S_GAP. CWD auspac/model. Writes nl6_c1b_attrib.txt.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nl6_c1b_attrib: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; dirv = fullfile(fileparts(root), 'research', 'model_build/programmes/nonlinear_scope_2026-09-26');
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P = @(n) M_.params(find(strcmp(M_.param_names, n), 1));
[initB, innov0B, ~, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
v = @(n) s0.(n)(rs).data;
x = v('AU_X_GAP'); m = v('AU_M_O') - log(v('AU_M')); shx = v('AU_SHE_X'); shm = v('AU_SHE_M');
pl = v('AU_PCOM_L'); pb = v('AU_PCOM_BAR');
wx = P('au_w_x'); wr = P('au_w_x_res'); wm = 0.23;   % au_w_m is no longer in financial.mod; production's w_m = 0.23 (supply ports the same value)
exact  = 100*(shx.*(1 - exp(x)) - shm.*(1 - exp(m))) + 100*wr*shx.*exp(x).*(1 - exp(pb - pl));
linear = 100*(-wx*x + wm*m) + wr*wx*100*(pl - pb);
share  = 100*((shx - wx).*(-x) - (shm - wm).*(-m));
curv   = 100*(shx.*(1 - exp(x) + x) - shm.*(1 - exp(m) + m));
pcom   = 100*wr*shx.*exp(x).*(1 - exp(pb - pl)) - wr*wx*100*(pl - pb);
tot = exact - linear; chk = max(abs(share + curv + pcom - tot));
live = v('AU_TB_GAP'); lawchk = max(abs(live - exact));   % the live AU_TB_GAP must equal the exact law (res_ is 0 forward)
R = load(fullfile(dirv, 'nl_snap_NL6C1bpre.mat')); R = R.S;
Q = [1 2 4 8 12 20 36 60 100 200];
fid = fopen(fullfile(dirv, 'nl6_c1b_attrib.txt'), 'w'); c1 = onCleanup(@() fclose(fid));
fprintf(fid, 'nl6_c1b_attrib | %s | R0 no-shock, T=%d | model %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
fprintf(fid, 'checks: |live TB - exact law| %.2e ; |share+curv+pcom - (exact-linear)| %.2e\n', lawchk, chk);
fprintf(fid, 'launch-path levels: SHE_X %.4f -> %.4f (Q200), SHE_M %.4f -> %.4f ; w_x %.4f w_m %.4f\n', shx(1), shx(end), shm(1), shm(end), wx, wm);
qlab = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false);
fprintf(fid, '%-34s', 'quarter'); fprintf(fid, ' %9s', qlab{:});
fprintf(fid, '\n');
rowp = @(lbl, z) fprintf(fid, '%-34s%s\n', lbl, sprintf(' %+9.4f', z(Q)));
rowp('x = AU_X_GAP (fraction)', x); rowp('m = M_O - log M (fraction)', m); rowp('SHE_X', shx); rowp('SHE_M', shm);
rowp('exact - linear TB (pp/q)', tot); rowp('  share leg', share); rowp('  curvature leg', curv); rowp('  pcom leg', pcom);
rowp('cumulative (exact - linear), pp', cumsum(tot));
if isfield(R, 'AU_TB_GAP'), rowp('dTB post - pre (pp)', live - R.AU_TB_GAP); end
if isfield(R, 'AU_NFA_GDP'), rowp('dNFA post - pre (pp)', v('AU_NFA_GDP') - R.AU_NFA_GDP); end
if isfield(R, 'AU_S_GAP'), rowp('dS_GAP post - pre', v('AU_S_GAP') - R.AU_S_GAP); end
fprintf(fid, 'NL6 C1b ATTRIB: DONE\n'); fprintf('nl6_c1b_attrib -> %s\n', fullfile(dirv, 'nl6_c1b_attrib.txt'));
