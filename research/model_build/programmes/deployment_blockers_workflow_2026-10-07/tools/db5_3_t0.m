function db5_3_t0(record_root, clone_root, out, label)
% db5_3_t0 -- ROW DB5.3 (R202) Tier 0, R0, the clone's model against the record's in one session (db1_4_t0's pattern). PREREG_DB5_3.md §1:
%   STOP C-Q1 (construction): max |clone - record| on the no-shock path, Q1-Q12 and Q1-Q200: GDP and consumption (% of level), the u-gap (pp)
%            -- bar 1e-6; the term is zero on the no-shock path by construction (auspac_baseline's X_AU_RPREF fill)
%   REPORTED: the reference fill's cost (seconds per auspac_baseline call, clone vs record); the class arms eps_tot_perm (+10 % permanent
%            commodity prices, the export control: consumption h8 > 0), eps_s and eps_pQ_nm consumption, clone vs record, h1..h12 and h8.
if nargin < 4, label = 'before recalibration'; end
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
T = 200;
R = run_one(record_root, T); C = run_one(clone_root, T);
p('DB5.3 TIER 0 (R0, %s) | record %s | clone %s | %s\n', label, R.sha(1:12), C.sha(1:12), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
p('baseline call: record %.1f s, clone %.1f s (the clone fills X_AU_RPREF from one extra backward simulation)\n', R.tb, C.tb);
d12 = []; dall = [];
for v = {'AU_YER','AU_HH_COR','AU_IB_NM','AU_N_MKT','AU_PQ_NM'}
    dv = 100*(log(C.base.(v{1})) - log(R.base.(v{1}))); d12(end+1) = max(abs(dv(2:13))); dall(end+1) = max(abs(dv(2:end))); %#ok<AGROW>
end
du = C.base.AU_U_GAP - R.base.AU_U_GAP; d12(end+1) = 100*max(abs(du(2:13))); dall(end+1) = 100*max(abs(du(2:end)));
cq1 = max(dall) <= 1e-6;
p('C-Q1 (construction): max |clone - record| on the no-shock path, GDP/consumption/binv/employment/VA price (%% of level), u-gap (pp): Q1-Q12 %s | Q1-Q200 %s (bar 1e-6) : %s\n', ...
  mat2str(d12, 3), mat2str(dall, 3), string(cq1));
p('C-Q1 verdict: %s\n\n', ternary(cq1, 'PASS', 'STOP'));
arms = {'eps_tot_perm', 'eps_s', 'eps_pQ_nm'};
p('consumption %% dev, record vs clone: h1..h12 | h8 | mean h1-h12\n');
for a = 1:numel(arms)
    r = R.arm.(arms{a}); c = C.arm.(arms{a});
    p('  %-13s record %s | %+8.4f | %+8.4f\n', arms{a}, mat2str(r(2:13)', 3), r(9), mean(r(2:13)));
    p('  %-13s clone  %s | %+8.4f | %+8.4f\n', '', mat2str(c(2:13)', 3), c(9), mean(c(2:13)));
end
ec = C.arm.eps_tot_perm(9) > 0; p('EXPORT CONTROL: eps_tot_perm consumption h8 clone %+.4f > 0 : %s\n', C.arm.eps_tot_perm(9), string(ec));
p('DB5.3 T0: DONE\n'); fclose(fid); type(out);
end

function S = run_one(root, T)
global M_ options_ %#ok<GVMIS>
cd(fullfile(root, 'model')); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
[~, sha] = system('git hash-object consumption_joint.mod'); S.sha = strtrim(sha);
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
t0 = tic; evalc('[init, innov0, exon, last] = auspac_baseline(T);'); S.tb = toc(t0);
s0 = auspac_simul_bw(init, T, innov0); rs = last:(last+T);
for v = {'AU_YER','AU_HH_COR','AU_IB_NM','AU_N_MKT','AU_PQ_NM','AU_U_GAP'}, S.base.(v{1}) = s0.(v{1})(rs).data; end
A = struct('eps_tot_perm', {{{'res_AU_PCOM_BAR'}, 0.1}}, 'eps_s', {{[{'res_AU_S_GAP'}, belief_partner('res_AU_S_GAP')], -9.5313587}}, ...
           'eps_pQ_nm', {{{'res_AU_PQ_NM'}, 0.01}});
for a = fieldnames(A)'
    X = innov0.data; ex = A.(a{1}){1}; sz = A.(a{1}){2};
    for e = 1:numel(ex), ie = find(strcmp(exon, ex{e}), 1); assert(~isempty(ie), 'db5_3_t0: %s missing', ex{e}); X(1, ie) = X(1, ie) + sz; end
    s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon));
    S.arm.(a{1}) = 100*(log(s1.AU_HH_COR(rs).data) - log(s0.AU_HH_COR(rs).data));
end
end
function v = ternary(c, a, b), if c, v = a; else, v = b; end, end
