function cons_mon_tier0(out, root)
% cons_mon_tier0 -- DIAGNOSTIC (principal 2026-10-29: "the consumption response ... falls and almost looks permanently lower. is that just a
% slow recovering thing?"). R0, T = 200, the class table's eps_i arm (res_AU_I_GAP and res_bs_i_gap += 0.25 at Q1, +100 bp annualised).
% Prints the consumption path to Q200, the target AU_HH_TARGET split into its legs, the target gap, and the host decomposed term by term
% (x100 log points per quarter). CONTROL C0: consumption at the class table's AUSPAC quarter reproduces its R0 cell to 2e-3 when run on
% the live tree (the cell is read from class_table_report.txt). Token 'CONS MON TIER0: DONE'.
if nargin < 2 || isempty(root), root = '/Users/davidstephan/Documents/AUSPAC'; end
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = fullfile(root, 'auspac'); cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('CONS MON TIER0 (R0) | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
ct = fileread(fullfile(R, 'probes', 'class_table_report.txt')); i0 = strfind(ct, '-- eps_i '); seg = ct(i0(1):end);
tk = regexp(seg, 'consumption_pct\s+\S+\s+([-+]\d+\.\d+) @Q\d+\(cert-q,auspac-q(\d+)\)', 'tokens', 'once'); cval = str2double(tk{1}); cq = str2double(tk{2});
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pn = cellstr(M_.param_names); Pv = @(n) M_.params(strcmp(pn, n));
T = 200; [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
s0 = auspac_simul_bw(initB, T, innov0B); g0 = @(v) s0{v}(rs).data;
X = innov0B.data;
for e = {'res_AU_I_GAP', 'res_bs_i_gap'}, j = find(strcmp(exonB, e{1}), 1); X(1, j) = X(1, j) + 0.25; end
s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB)); g1 = @(v) s1{v}(rs).data;
d = @(v) g1(v) - g0(v); dl = @(v) 100*(log(g1(v)) - log(g0(v))); lg = @(x) [0; x(1:end-1)];
cc = dl('AU_HH_COR'); c0 = abs(cc(cq) - cval) < 2e-3;
p('C0: consumption @Q%d %+.4f vs class table %+.4f -> %s\n\n', cq, cc(cq), cval, string(c0));
q = [1 2 4 6 8 12 16 20 24 28 32 40 48 60 80 100 120 160 200];
row = @(nm, x) p('%-30s %s\n', nm, sprintf(' %+7.3f', x(q)));
p('%-30s %s\n', 'quarter', sprintf(' %7d', q));
row('policy rate gap pp ann', 4*d('AU_I_GAP'));
row('inflation gap pp ann', 4*d('AU_PI_GAP'));
row('output gap pp', 100*d('AU_Y_GAP'));
row('consumption %', cc);
row('GDP %', dl('AU_YER'));
% target legs (x100 log points)
p('\ntarget AU_HH_TARGET and its legs (x100)\n');
row('TARGET', 100*d('AU_HH_TARGET'));
row('  permanent income OCOR_L', 100*d('AU_HH_OCOR_L'));
row('    of which log YPOT(-1)', 100*Pv('au_hh_ypot')*lg(log(g1('AU_HH_YPOT')) - log(g0('AU_HH_YPOT'))));
row('  expected income PV_YH', 100*d('AU_PV_YH'));
row('  real-rate leg (i, pi)', 100*(Pv('au_c_tw_i_live')*d('AU_I_GAP') + Pv('au_c_tw_pi_live')*d('AU_PI_GAP')));
row('  income-tax leg', 100*Pv('au_c_pvtax')*d('AU_TAU_PAYG_GAP'));
row('  wealth leg (t-1)', 100*Pv('au_c_w')*lg(d('AU_WEALTH_GAP')));
tg = d('AU_HH_TARGET'); lc = log(g1('AU_HH_COR')) - log(g0('AU_HH_COR'));
row('TARGET(-1) - log C(-1)', 100*(lg(tg) - lg(lc)));
% host terms (x100 per quarter)
H = struct('EC', Pv('au_ecm_pac_consumption')*(lg(tg) - lg(lc)), 'MOM', Pv('au_hh_cor_pac_L1')*(lg(lc) - lg(lg(lc))), ...
  'SR_ygap', Pv('b3_c')*d('AU_Y_GAP'), 'SR_wagebill', Pv('alpha_c_wb')*lg(d('AU_WT_H_REAL_GAP') - lg(d('AU_WT_H_REAL_GAP'))), ...
  'SR_dsr_dep', Pv('au_c_dsr')*(d('AU_DSR_GAP') - lg(d('AU_DSR_GAP'))) + Pv('au_c_dep')*(d('AU_DEP_INC_GAP') - lg(d('AU_DEP_INC_GAP'))), ...
  'SR_transfers', Pv('au_c_trwb')*(lg(d('AU_TR_H_REAL_GAP')) - lg(lg(d('AU_TR_H_REAL_GAP')))), ...
  'PE_ocor', d('pe_ocor'), 'PE_rate', Pv('au_c_tw_i')*d('pe_i_gap') + Pv('au_c_tw_pi')*d('pe_pi_gap'), 'PE_yh', Pv('au_c_tw_yh')*d('pe_yh'), ...
  'PE_tax', Pv('au_c_tw_tau')*d('pe_c_tau'), 'GN', Pv('pac_consumption_component1_pac_growth_neutrality_correction')*lg(d('AU_HH_OCOR_L') - lg(d('AU_HH_OCOR_L'))));
p('\nconsumption host, dlog C term by term (x100)\n'); dc = lc - lg(lc); row('dlog C', 100*dc);
hf = fieldnames(H); hs = zeros(T, 1);
for i = 1:numel(hf), x = H.(hf{i}); hs = hs + x; row(hf{i}, 100*x); end
row('rest', 100*(dc - hs));
p('\nEC speed %.4f | momentum %.4f | consumption at Q200 %+.4f %%, target at Q200 %+.4f (x100)\n', Pv('au_ecm_pac_consumption'), Pv('au_hh_cor_pac_L1'), cc(200), 100*tg(200));
p('CONS MON TIER0: %s\n', string(c0) + "" == "true" + "" );
if c0, p('CONS MON TIER0: DONE\n'); else, p('CONS MON TIER0: CONTROL FAILED\n'); end
end
