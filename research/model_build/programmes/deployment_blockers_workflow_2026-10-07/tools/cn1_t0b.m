function cn1_t0b(record_root, clone_root, out, label)
% cn1_t0b -- ROW CN1 (PREREG_CN1.md) read on the BUILT model: C-Q1 (R0 no-shock path, record vs clone, Q1..Q200: GDP, mining investment,
% consumption, business investment, employment % of level; u-gap pp; bar 1e-6), the construction check (eps_s: the clone's AU_CF_IBM_GAP
% deviation at h1 = 0.5*dAU_E_L(h1)/100 to 1e-9), the PURPOSE (eps_s, mean h1..h12 of 100*dlog AU_IB_M; control 0.0000, bar < 0), and the
% sides: eps_tot_perm mining-investment peak sign (> 0) and GDP sign; eps_s GDP trough sign and band (-1.42..-0.3). Token 'CN1 T0B: DONE'.
if nargin < 4, label = ''; end
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
T = 200; R = run_one(record_root, T); C = run_one(clone_root, T);
p('CN1 T0B (R0, %s) | record %s | clone %s | %s\n', label, R.sha(1:12), C.sha(1:12), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
vs = {'AU_YER','AU_IB_M','AU_HH_COR','AU_IB_NM','AU_N_MKT'}; dall = [];
for v = vs, dv = 100*(log(C.base.(v{1})) - log(R.base.(v{1}))); dall(end+1) = max(abs(dv(2:end))); end %#ok<AGROW>
dall(end+1) = 100*max(abs(C.base.AU_U_GAP(2:end) - R.base.AU_U_GAP(2:end)));
cq1 = max(dall) <= 1e-6;
p('C-Q1: max |clone - record| Q1-Q200, %s (%% of level) and u-gap (pp): %s (bar 1e-6) : %s\nC-Q1 verdict: %s\n', strjoin(vs, '/'), mat2str(dall, 3), string(cq1), ternary(cq1, 'PASS', 'STOP'));
ccon = abs(C.s.cf1 - 0.5*C.s.de1/100);
p('construction: clone dCF(h1) %+.6e vs 0.5*dRER(h1)/100 %+.6e (|diff| %.2e, wall 1e-9) : %s | record dCF(h1) %+.6e\n', C.s.cf1, 0.5*C.s.de1/100, ccon, string(ccon <= 1e-9), R.s.cf1);
pr = mean(C.s.ibm(2:13)); pc = mean(R.s.ibm(2:13));
p('PURPOSE: eps_s mean h1..h12 100*dlog AU_IB_M: candidate %+.4f vs control %+.4f (bar < 0) -> %s\n', pr, pc, ternary(pr < 0, 'PASS', 'FAIL'));
p('  eps_s mining investment h1..h12: %s\n', mat2str(C.s.ibm(2:13)', 3));
p('SIDE 1: eps_tot_perm mining-investment peak (max |.| h1..h40, signed): record %+.4f, candidate %+.4f (sign kept: %s); GDP h8 record %+.4f candidate %+.4f\n', ...
  R.t.ibmpk, C.t.ibmpk, string(sign(R.t.ibmpk) == sign(C.t.ibmpk)), R.t.y8, C.t.y8);
p('SIDE 2: eps_s GDP trough h1..h20: record %+.4f, candidate %+.4f (band -1.42..-0.3: %s)\n', min(R.s.y(2:21)), min(C.s.y(2:21)), string(min(C.s.y(2:21)) >= -1.42 && min(C.s.y(2:21)) <= -0.3));
p('REPORTED: eps_s NFA %% of GDP at h8/h20 record %+.4f/%+.4f candidate %+.4f/%+.4f; consumption trough record %+.4f candidate %+.4f\n', R.s.nfa(9), R.s.nfa(21), C.s.nfa(9), C.s.nfa(21), min(R.s.c(2:21)), min(C.s.c(2:21)));
p('CN1 T0B: DONE\n'); fclose(fid); type(out);
end

function S = run_one(root, T)
global M_ options_ %#ok<GVMIS,NUSED>
cd(fullfile(root, 'model')); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
[~, sha] = system('git hash-object consumption_joint.mod'); S.sha = strtrim(sha);
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
evalc('[init, innov0, exon, last] = auspac_baseline(T);');
s0 = auspac_simul_bw(init, T, innov0); rs = last:(last+T);
for v = {'AU_YER','AU_IB_M','AU_HH_COR','AU_IB_NM','AU_N_MKT','AU_U_GAP'}, S.base.(v{1}) = s0.(v{1})(rs).data; end
% eps_s: the class arm's residual pair at the DB5.6 scale
X = innov0.data; ex = [{'res_AU_S_GAP'}, belief_partner('res_AU_S_GAP')];
for e = 1:numel(ex), ie = find(strcmp(exon, ex{e}), 1); X(1, ie) = X(1, ie) - 9.5313587; end
s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon));
S.s.ibm = 100*(log(s1.AU_IB_M(rs).data) - log(s0.AU_IB_M(rs).data)); S.s.y = 100*(log(s1.AU_YER(rs).data) - log(s0.AU_YER(rs).data));
S.s.c = 100*(log(s1.AU_HH_COR(rs).data) - log(s0.AU_HH_COR(rs).data)); S.s.nfa = s1.AU_NFA_GDP(rs).data - s0.AU_NFA_GDP(rs).data;
S.s.cf1 = s1.AU_CF_IBM_GAP(rs(2)).data - s0.AU_CF_IBM_GAP(rs(2)).data; S.s.de1 = (s1.AU_S_GAP(rs(2)).data + s1.AU_S_BAR(rs(2)).data) - (s0.AU_S_GAP(rs(2)).data + s0.AU_S_BAR(rs(2)).data);   % v2: the real exchange rate
% eps_tot_perm: +10 % permanent commodity trend
X = innov0.data; ie = find(strcmp(exon, 'res_AU_PCOM_BAR'), 1); X(1, ie) = X(1, ie) + 0.1;
s2 = auspac_simul_bw(init, T, dseries(X, last+1, exon));
ib = 100*(log(s2.AU_IB_M(rs).data) - log(s0.AU_IB_M(rs).data)); [~, k] = max(abs(ib(2:41))); S.t.ibmpk = ib(k+1);
y = 100*(log(s2.AU_YER(rs).data) - log(s0.AU_YER(rs).data)); S.t.y8 = y(9);
end
function v = ternary(c, a, b), if c, v = a; else, v = b; end, end
