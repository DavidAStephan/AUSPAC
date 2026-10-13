function sp_b_t0(record_root, clone_root, out, label)
% sp_b_t0 -- ROW SP.B (PREREG_SP_B.md §2) read on the BUILT clone against the record: (1) the history-estimated and history-normalised
% constants (compiled values in each tree: au_mining_tar_const, au_imp_tar_const, au_pcom_norm, au_gosm_y0, au_vnm_y0); (2) construction
% C2: the clone's dbase AU_PCOM_L = log(GRCPAIUSD) and AU_PCOM_BAR = AU_PCOM_L on history; (3) C-Q1 REPORTED (R0 no-shock, clone minus
% record, Q1/Q4/Q8/Q20/Q40/Q200: GDP, mining investment, consumption, business investment, CPI level % of level; u-gap pp; RER level %);
% (4) R0 class cells for eps_i, eps_s, eps_tot_perm (impulses from the record's class table; belief partners fired). Token 'SP_B T0: DONE'.
if nargin < 4, label = ''; end
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
T = 200; R = run_one(record_root, T); C = run_one(clone_root, T);
p('SP_B T0 (R0, %s) | record %s | clone %s | %s\n', label, R.sha(1:12), C.sha(1:12), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
p('(1) constants (record -> clone):\n'); for k = 1:numel(R.cn), p('  %-22s %+.6f -> %+.6f  (change %+.6f)\n', R.cn{k}, R.cv(k), C.cv(k), C.cv(k) - R.cv(k)); end
p('(2) construction C2: clone max|AU_PCOM_L - log(GRCPAIUSD)| on history %.3g; max|AU_PCOM_BAR - AU_PCOM_L| %.3g; record max|AU_PCOM_L - log(GRCPAIAD)| %.3g\n', C.c2a, C.c2b, R.c2r);
Q = [1 4 8 20 40 200]; qi = Q + 1; qlab = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false);
p('(3) C-Q1 REPORTED (clone - record, no-shock R0):%s\n', sprintf('%10s', qlab{:}));
for v = {'AU_YER','AU_IB_M','AU_HH_COR','AU_IB_NM','AU_PQ'}, d = 100*(log(C.base.(v{1})) - log(R.base.(v{1}))); p('  %-10s (%% lvl) %s\n', v{1}, sprintf('%+10.4f', d(qi))); end
d = C.base.AU_U_GAP - R.base.AU_U_GAP; p('  %-10s (pp)    %s\n', 'AU_U_GAP', sprintf('%+10.4f', d(qi)));
d = C.base.RER - R.base.RER; p('  %-10s (%%)     %s\n', 'RER', sprintf('%+10.4f', d(qi)));
p('(4) R0 class cells (record | clone):\n');
for a = 1:numel(R.arm), p('  %-13s GDP peak %+.4f | %+.4f   u peak %+.4f | %+.4f   mining inv peak %+.4f | %+.4f   RER @Q4 %+.4f | %+.4f\n', R.arm(a).n, R.arm(a).y, C.arm(a).y, R.arm(a).u, C.arm(a).u, R.arm(a).m, C.arm(a).m, R.arm(a).s, C.arm(a).s); end
p('SP_B T0: DONE\n'); fclose(fid); type(out);
end

function S = run_one(root, T)
global M_ options_ %#ok<GVMIS,NUSED>
cd(fullfile(root, 'model')); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
[~, sha] = system('git hash-object consumption_joint.mod'); S.sha = strtrim(sha);
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
S.cn = {'au_mining_tar_const','au_imp_tar_const','au_pcom_norm','au_gosm_y0','au_vnm_y0'};
S.cv = cellfun(@(n) M_.params(strcmp(M_.param_names, n)), S.cn);
db = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
P = readtable(fullfile(fileparts(root), 'data', 'model_data_quarterly.csv'));
qk = @(d) year(d)*4 + floor((month(d)-1)/3); ds = db.dates.strings; kk = cellfun(@(x) str2double(x(1:4))*4 + str2double(x(6)) - 1, ds(:));
[tf, ix] = ismember(kk, qk(P.date)); pl = db.AU_PCOM_L.data; pb = db.AU_PCOM_BAR.data;
S.c2a = max(abs(pl(tf) - log(P.GRCPAIUSD(ix(tf)))), [], 'omitnan'); S.c2b = max(abs(pb - pl), [], 'omitnan'); S.c2r = max(abs(pl(tf) - log(P.GRCPAIAD(ix(tf)))), [], 'omitnan');
evalc('[init, innov0, exon, last] = auspac_baseline(T);');
s0 = auspac_simul_bw(init, T, innov0); rs = last:(last+T);
for v = {'AU_YER','AU_IB_M','AU_HH_COR','AU_IB_NM','AU_PQ','AU_U_GAP'}, S.base.(v{1}) = s0.(v{1})(rs).data; end
S.base.RER = s0.AU_S_GAP(rs).data + s0.AU_S_BAR(rs).data;
ctab = fileread(fullfile(root, 'probes', 'class_table_report.txt'));
A = {'eps_i','eps_s','eps_tot_perm'};
for a = 1:numel(A)
    sz = str2double(regexp(ctab, ['^ARM ' A{a} '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'], 'tokens', 'once', 'lineanchors'));
    ex = strsplit(char(regexp(ctab, ['^ARM ' A{a} '\s+kind=\S+\s+exo=\{([^}]*)\}'], 'tokens', 'once', 'lineanchors')), ',');
    X = innov0.data; for e = 1:numel(ex), ie = find(strcmp(exon, strtrim(ex{e})), 1); X(1, ie) = X(1, ie) + sz; end
    s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon)); r40 = (last+1):(last+40);
    pk = @(x) x(find(abs(x) == max(abs(x)), 1));
    S.arm(a).n = A{a};
    S.arm(a).y = pk(100*(log(s1.AU_YER(r40).data) - log(s0.AU_YER(r40).data)));
    S.arm(a).u = pk(s1.AU_U_GAP(r40).data - s0.AU_U_GAP(r40).data);
    S.arm(a).m = pk(100*(log(s1.AU_IB_M(r40).data) - log(s0.AU_IB_M(r40).data)));
    dr = (s1.AU_S_GAP(r40).data + s1.AU_S_BAR(r40).data) - (s0.AU_S_GAP(r40).data + s0.AU_S_BAR(r40).data); S.arm(a).s = dr(4);
end
end
