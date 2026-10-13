function sp_b_mining_decomp(record_root, clone_root, out)
% sp_b_mining_decomp -- SP.B adjudication read (R0, no-shock): why the clone's no-shock mining investment sits ~+7 % above the record's.
% Prints, record and clone, at Q0 (launch) Q1 Q4 Q8 Q20 Q40 Q200: AU_PCOM_L, AU_DPCOM, AU_PCOM_GAP, AU_PCOM_BAR - au_pcom_norm, the mining
% target AU_IB_M_O, log AU_IB_M, target minus log investment, pac_expectation_pac_mining, res_AU_IB_M_O (the rebase add-factor),
% AU_S_BAR. Token 'SP_B MINING DECOMP: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
Q = [0 1 4 8 20 40 200]; ql = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false);
roots = {record_root, clone_root}; labs = {'RECORD', 'CLONE'};
for k = 1:2
    S = run_one(roots{k});
    p('=== %s (%s) | au_pcom_norm %.6f | au_mining_tar_const %.6f\n', labs{k}, S.sha(1:12), S.norm, S.tc);
    p('%-30s%s\n', 'quarter', sprintf('%11s', ql{:}));
    f = fieldnames(S.v);
    for j = 1:numel(f), x = S.v.(f{j}); p('%-30s%s\n', f{j}, sprintf('%+11.4f', x(Q+1))); end
end
p('SP_B MINING DECOMP: DONE\n'); fclose(fid); type(out);
end

function S = run_one(root)
global M_ options_ %#ok<GVMIS,NUSED>
T = 200;
cd(fullfile(root, 'model')); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
[~, sha] = system('git hash-object consumption_joint.mod'); S.sha = strtrim(sha);
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pv = @(n) M_.params(strcmp(M_.param_names, n)); S.norm = pv('au_pcom_norm'); S.tc = pv('au_mining_tar_const');
evalc('[init, innov0, exon, last] = auspac_baseline(T);');
s0 = auspac_simul_bw(init, T, innov0); rs = last:(last+T);
g = @(n) s0.(n)(rs).data;
S.v.PCOM_L = g('AU_PCOM_L'); S.v.DPCOM_x100 = 100*g('AU_DPCOM'); S.v.PCOM_GAP = g('AU_PCOM_GAP'); S.v.PCOM_BAR_minus_norm = g('AU_PCOM_BAR') - S.norm;
S.v.IB_M_O_target = g('AU_IB_M_O'); S.v.log_IB_M = log(g('AU_IB_M')); S.v.target_minus_logIBM = S.v.IB_M_O_target - S.v.log_IB_M;
S.v.pac_expectation_mining = g('pac_expectation_pac_mining'); S.v.S_BAR = g('AU_S_BAR');
ri = find(strcmp(exon, 'res_AU_IB_M_O'), 1); X = [zeros(1, size(innov0.data, 2)); innov0.data];
S.v.res_IB_M_O_addfactor = X(1:(T+1), ri);
end
