function dw1_t0b(record_root, clone_root, out, label)
% dw1_t0b -- ROW DW1 (PREREG_DW1.md) construction read on the BUILT model (apply_DW1 + pilot): the record's R0 no-shock path against the
% clone's, C-Q1 = max |clone - record| Q1..Q200 on GDP, dwellings, consumption, business investment, employment (% of level) and the u-gap
% (pp), bar 1e-6 (zero by construction: the gap-form deflator equals the headline one along the no-shock path). Also eps_i dwellings
% (class arm, 100 bp = res_AU_I_GAP + partner +0.25 at Q1), record vs clone, h1..h12 and the trough over h1..h20. Token 'DW1 T0B: DONE'.
if nargin < 4, label = ''; end
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
T = 200; R = run_one(record_root, T); C = run_one(clone_root, T);
p('DW1 T0B (R0, %s) | record %s | clone %s | %s\n', label, R.sha(1:12), C.sha(1:12), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
p('baseline call: record %.1f s, clone %.1f s\n', R.tb, C.tb);
vs = {'AU_YER','AU_IH','AU_HH_COR','AU_IB_NM','AU_N_MKT'}; d12 = []; dall = [];
for v = vs, dv = 100*(log(C.base.(v{1})) - log(R.base.(v{1}))); d12(end+1) = max(abs(dv(2:13))); dall(end+1) = max(abs(dv(2:end))); end %#ok<AGROW>
du = C.base.AU_U_GAP - R.base.AU_U_GAP; d12(end+1) = 100*max(abs(du(2:13))); dall(end+1) = 100*max(abs(du(2:end)));
cq1 = max(dall) <= 1e-6;
p('C-Q1: max |clone - record| on the no-shock path, %s (%% of level) and u-gap (pp): Q1-Q12 %s | Q1-Q200 %s (bar 1e-6) : %s\n', strjoin(vs, '/'), mat2str(d12, 3), mat2str(dall, 3), string(cq1));
p('C-Q1 verdict: %s\n', ternary(cq1, 'PASS', 'STOP'));
p('eps_i dwellings %% dev h1..h12: record %s\n                              clone  %s\n', mat2str(R.ih(2:13)', 3), mat2str(C.ih(2:13)', 3));
p('eps_i dwelling trough h1..h20: record %+.4f, clone %+.4f\n', min(R.ih(2:21)), min(C.ih(2:21)));
p('DW1 T0B: DONE\n'); fclose(fid); type(out);
end

function S = run_one(root, T)
global M_ options_ %#ok<GVMIS,NUSED>
cd(fullfile(root, 'model')); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
[~, sha] = system('git hash-object consumption_joint.mod'); S.sha = strtrim(sha);
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
t0 = tic; evalc('[init, innov0, exon, last] = auspac_baseline(T);'); S.tb = toc(t0);
s0 = auspac_simul_bw(init, T, innov0); rs = last:(last+T);
for v = {'AU_YER','AU_IH','AU_HH_COR','AU_IB_NM','AU_N_MKT','AU_U_GAP'}, S.base.(v{1}) = s0.(v{1})(rs).data; end
X = innov0.data; ex = [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')];
for e = 1:numel(ex), ie = find(strcmp(exon, ex{e}), 1); assert(~isempty(ie), 'dw1_t0b: %s missing', ex{e}); X(1, ie) = X(1, ie) + 0.25; end
s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon));
S.ih = 100*(log(s1.AU_IH(rs).data) - log(s0.AU_IH(rs).data));
end
function v = ternary(c, a, b), if c, v = a; else, v = b; end, end
