% ig7b_lr4_decomp -- DIAGNOSIS ONLY, the built IG7b model, R0. The LR4 arm (+1 pp permanent target): every piece of the mining profit rate
% AU_CF_M = log GOS_M - (P_IB_L + P_STAR_L + PADJ_IB)/100 - KM_L at Q40/Q100/Q200 against the no-shock path.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')));
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'ig7b_lr4_decomp.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; setenv('AUSPAC_RES_CARRY', 'rebase'); T = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
X1 = innov0B.data; j = find(strcmp(exonB, 'AU_PITAR_DEV'), 1); X1(:, j) = X1(:, j) + 0.25;
s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
Q = [40 100 200]; d = @(x) s1{x}(rs).data(Q) - s0{x}(rs).data(Q); dl = @(x) 100*(log(s1{x}(rs).data(Q)) - log(s0{x}(rs).data(Q)));
fprintf(fid, 'ig7b_lr4_decomp | LR4 (+1 pp target) minus no-shock, at Q40/Q100/Q200\n');
R = {'100 log GOS_M', dl('AU_GOS_M'); '100 log VN_M', dl('AU_VN_M'); '100 log Q_M', dl('AU_Q_M'); 'P_QM_L (pp)', d('AU_P_QM_L'); 'PTREND_L (pp)', d('AU_PTREND_L'); ...
     'P_IB_L + P_STAR_L (pp)', d('AU_P_IB_L') + d('AU_P_STAR_L'); '100 log PQ_NM (pp)', dl('AU_PQ_NM'); 'E_L (pp)', d('AU_E_L'); '100 log COE_M', dl('AU_COE_M'); '100 KM_L', 100*d('AU_KM_L'); '100 CF_M', 100*d('AU_CF_M')};
for r = 1:size(R, 1), fprintf(fid, '  %-24s %s\n', R{r, 1}, sprintf(' %+10.4f', R{r, 2})); end
fprintf(fid, 'DONE\n');
