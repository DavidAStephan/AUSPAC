function ri_g_t0(record_root, clone_root, out, label)
% ri_g_t0 -- ROW RI.G (PREREG_RI_G.md §2 S1/S3) read on the BUILT clone: the record's two treated estimates (from each tree's block reports),
% C-Q1 REPORTED (the R0 no-shock path, clone minus record, at Q1/Q4/Q8/Q20/Q40/Q200: GDP, consumption, business investment, employment
% in % of level; u-gap pp; the price level AU_PQ and the wage AU_W in % of level), and the R0 monetary cells (+100 bp, the class arm with
% its belief partner: GDP trough, u peak, year-ended CPI trough, Q1..Q40). Token 'RI_G T0: DONE'. No bar: S3 is a report, not a STOP.
if nargin < 4, label = ''; end
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
T = 200; R = run_one(record_root, T); C = run_one(clone_root, T);
p('RI_G T0 (R0, %s) | record %s | clone %s | %s\n', label, R.sha(1:12), C.sha(1:12), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
p('estimates (block reports):\n  record %s\n  clone  %s\n  record %s\n  clone  %s\n', R.epq, C.epq, R.ew, C.ew);
Q = [1 4 8 20 40 200]; qi = Q + 1;
qlab = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false); p('C-Q1 REPORTED (clone - record, no-shock R0):%s\n', sprintf('%10s', qlab{:}));
vs = {'AU_YER','AU_HH_COR','AU_IB_NM','AU_N','AU_PQ','AU_W'};
for v = vs, d = 100*(log(C.base.(v{1})) - log(R.base.(v{1}))); p('  %-10s (%% lvl) %s\n', v{1}, sprintf('%+10.4f', d(qi))); end
d = C.base.AU_U_GAP - R.base.AU_U_GAP; p('  %-10s (pp)    %s\n', 'AU_U_GAP', sprintf('%+10.4f', d(qi)));
p('R0 +100 bp: GDP trough record %+.4f clone %+.4f | u peak record %+.4f clone %+.4f | CPI y/y trough record %+.4f clone %+.4f | wage growth y/y trough record %+.4f clone %+.4f\n', ...
  min(R.m.y), min(C.m.y), max(R.m.u), max(C.m.u), min(R.m.cpi), min(C.m.cpi), min(R.m.w), min(C.m.w));
p('RI_G T0: DONE\n'); fclose(fid); type(out);
end

function S = run_one(root, T)
global M_ options_ %#ok<GVMIS,NUSED>
t1 = fileread(fullfile(root, 'blocks', 'prices_block_report.txt')); t2 = fileread(fullfile(root, 'blocks', 'wages_block_report.txt'));
S.epq = strtrim(regexp(t1, 'au_pq_pac_L1\s+= [^\n]*', 'match', 'once')); S.ew = strtrim(regexp(t2, 'au_w_pac_L1\s+= [^\n]*', 'match', 'once'));
cd(fullfile(root, 'model')); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
[~, sha] = system('git hash-object consumption_joint.mod'); S.sha = strtrim(sha);
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
evalc('[init, innov0, exon, last] = auspac_baseline(T);');
s0 = auspac_simul_bw(init, T, innov0); rs = last:(last+T);
for v = {'AU_YER','AU_HH_COR','AU_IB_NM','AU_N','AU_PQ','AU_W','AU_U_GAP'}, S.base.(v{1}) = s0.(v{1})(rs).data; end
X = innov0.data; ex = [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')];
for e = 1:numel(ex), ie = find(strcmp(exon, ex{e}), 1); X(1, ie) = X(1, ie) + 0.25; end
s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon)); r40 = (last+1):(last+40);
S.m.y = 100*(log(s1.AU_YER(r40).data) - log(s0.AU_YER(r40).data)); S.m.u = s1.AU_U_GAP(r40).data - s0.AU_U_GAP(r40).data;
yy = @(s, n) 100*(log(s.(n)((last+1):(last+40)).data) - log(s.(n)((last-3):(last+36)).data));
S.m.cpi = yy(s1, 'AU_PQ') - yy(s0, 'AU_PQ'); S.m.w = yy(s1, 'AU_W') - yy(s0, 'AU_W');
end
