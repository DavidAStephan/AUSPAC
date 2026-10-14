function sp_f_acc(out, R)
% sp_f_acc -- ROW SP.F diagnostic (R0): under the PAYG tax shock (res_c_taupayg +0.01) on the model at R, the consumption TARGET by term (level
% deviation x100) and the host's cumulated contributions, with every term read only if its parameter exists. Token 'SP_F ACC: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
has = @(n) any(strcmp(M_.param_names, n)); pv = @(n) M_.params(strcmp(M_.param_names, n)); T = 200;
evalc('[init, innov0, exon, last] = auspac_baseline(T);'); s0 = auspac_simul_bw(init, T, innov0);
X = innov0.data; ie = find(strcmp(exon, 'res_c_taupayg'), 1); X(1, ie) = X(1, ie) + 0.01;
s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon)); r = (last+1):(last+T); rl = r - 1;
d = @(nm, rr) s1.(nm)(rr).data - s0.(nm)(rr).data;
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:}); Q = [1 2 4 6 8 10 12 16 20 40];
ql = arrayfun(@(x) sprintf('Q%d', x), Q, 'UniformOutput', false);
p('SP_F ACC (R0, %s) | PAYG gap +1 pp | %s\n%-28s%s\n', R, char(datetime('now','Format','yyyy-MM-dd HH:mm')), 'term (x100)', sprintf('%9s', ql{:}));
row = @(lab, v) p('%-28s%s\n', lab, sprintf('%+9.4f', 100*v(Q)));
row('PAYG gap (level)', d('AU_TAU_PAYG_GAP', r));
row('target: perm income', d('AU_HH_OCOR_L', r));
row('target: PV income ratio', d('AU_PV_YH', r));
row('target: real-rate gap', pv('au_c_tw_i_live')*d('AU_I_GAP', r) + pv('au_c_tw_pi_live')*d('AU_PI_GAP', r));
if has('au_c_pvtax'), row('target: PV tax (au_c_pvtax)', pv('au_c_pvtax')*d('AU_TAU_PAYG_GAP', rl)); else, row('target: tax (au_c_tw_tau)', pv('au_c_tw_tau')*d('AU_TAU_PAYG_GAP', r)); end
row('target: wealth gap part', pv('au_c_w')*d('AU_WEALTH_GAP', rl));
row('target: -au_c_w*YH_INC_AGG', -pv('au_c_w')*d('AU_YH_INC_AGG', rl));
row('target (level)', d('AU_HH_TARGET', r));
row('  after-tax labour inc gap', d('AU_WT_H_REAL_GAP', r));
row('  YH_INC_AGG', d('AU_YH_INC_AGG', r));
row('consumption (level)', 100*0 + (log(s1.AU_HH_COR(r).data) - log(s0.AU_HH_COR(r).data)));
row('pe_c_tau x weight', pv('au_c_tw_tau')*d('pe_c_tau', r));
row('policy rate gap (pp/100)', d('AU_I_GAP', r)/100);
row('output gap', d('AU_Y_GAP', r));
p('\nSP_F ACC: DONE\n'); fclose(fid); type(out);
end
