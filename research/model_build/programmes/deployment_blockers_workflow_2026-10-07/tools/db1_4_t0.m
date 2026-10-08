function db1_4_t0(record_root, clone_root, out, label)
if nargin < 4, label = 'before recalibration'; end   % read (a) note 3 on DB1.4b: the post-recalibration read was headed 'before'
% db1_4_t0 -- ROW DB1.4 Tier-0 reads on the CLONE's compiled model against the RECORD's, R0, before any recalibration (R147: a
% specification row reads C-Q1 BEFORE recalibration). Two models in one session: the record (main tree) then the clone.
%   C-Q1: the no-shock projection's 100*dlog AU_YER at Q1 (bar 0.005 %) and consumption's level at Q20 and Q200 (bar 0.05 %).
%   The four named arms (eps_i, eps_g, eps_s, eps_pQ_nm) in R0: peak deviations within Q1..Q40 of GDP, consumption, business
%   investment, the VA price level and unemployment, record vs clone, with the named class bands printed beside consumption/eps_i.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
T = 200; W = 40;
R = run_one(record_root, T); C = run_one(clone_root, T);
p('DB1.4 TIER 0 (R0, %s) | record %s | clone %s | %s\n', label, R.sha(1:12), C.sha(1:12), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
dY1 = 100*(log(C.base.AU_YER(2)) - log(C.base.AU_YER(1))) - 100*(log(R.base.AU_YER(2)) - log(R.base.AU_YER(1)));
dC20 = 100*(log(C.base.AU_HH_COR(21)) - log(R.base.AU_HH_COR(21))); dC200 = 100*(log(C.base.AU_HH_COR(201)) - log(R.base.AU_HH_COR(201)));
dY20 = 100*(log(C.base.AU_YER(21)) - log(R.base.AU_YER(21))); dY200 = 100*(log(C.base.AU_YER(201)) - log(R.base.AU_YER(201)));
p('C-Q1: no-shock dlog AU_YER at Q1, clone - record = %+.5f %% (bar 0.005) : %s | consumption level Q20 %+.4f %% Q200 %+.4f %% (bar 0.05) : %s | GDP level Q20 %+.4f %% Q200 %+.4f %%\n', ...
  dY1, string(abs(dY1) <= 0.005), dC20, dC200, string(max(abs([dC20 dC200])) <= 0.05), dY20, dY200);
p('C-Q1 verdict: %s\n\n', string(abs(dY1) <= 0.005 && max(abs([dC20 dC200])) <= 0.05));
q = 0:8:200; p('no-shock path, clone - record (%% of level): Q   '); p('%8d', q); p('\n');
for v = {'AU_YER','AU_HH_COR','AU_IB_NM','AU_N_MKT','AU_PQ_NM'}
    p('  %-10s', v{1}); for k = q, p('%+8.4f', 100*(log(C.base.(v{1})(k+1)) - log(R.base.(v{1})(k+1)))); end; p('\n');
end
p('  %-10s', 'AU_U (pp)'); for k = q, p('%+8.4f', C.base.AU_U(k+1) - R.base.AU_U(k+1)); end; p('\n\n');
p('first 12 quarters, clone - record (DB5.6 found a 3-quarter dive the 8-quarter grid hid): h   '); p('%8d', 1:12); p('\n');
for v = {'AU_YER','AU_HH_COR','AU_N_MKT'}, p('  %-10s', v{1}); for k = 1:12, p('%+8.4f', 100*(log(C.base.(v{1})(k+1)) - log(R.base.(v{1})(k+1)))); end; p('\n'); end
p('  %-10s', 'AU_U (pp)'); for k = 1:12, p('%+8.4f', C.base.AU_U(k+1) - R.base.AU_U(k+1)); end; p('\n');
p('  %-10s', 'AU_U clone'); for k = 1:12, p('%8.3f', C.base.AU_U(k+1)); end; p('\n\n');
arms = {'eps_i', 'eps_g', 'eps_s', 'eps_pQ_nm'};
p('%-10s %-12s %12s %12s %12s %12s   class band (eps_i/consumption -0.30..-0.12)\n', 'arm', 'object', 'record pk', 'clone pk', 'rec @Q8', 'clone @Q8');
for a = 1:numel(arms)
    for v = {'AU_YER','AU_HH_COR','AU_IB_NM','AU_PQ_NM','AU_U'}
        [rp, cp, r8, c8] = peaks(R, C, arms{a}, v{1}, W);
        p('%-10s %-12s %+12.4f %+12.4f %+12.4f %+12.4f\n', arms{a}, v{1}, rp, cp, r8, c8);
    end
end
p('\n(peaks = the largest |deviation| within Q1..Q40, sign kept; %% of level for logs, pp for AU_U)\nDB1.4 T0: DONE\n'); fclose(fid); type(out);
end

function S = run_one(root, T)
global M_ options_ %#ok<GVMIS>
cd(fullfile(root, 'model')); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
[~, sha] = system('git hash-object consumption_joint.mod'); S.sha = strtrim(sha);
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
evalc('[init, innov0, exon, last] = auspac_baseline(T);');
s0 = simul_backward_model(init, T, innov0); rs = last:(last+T);
V = {'AU_YER','AU_HH_COR','AU_IB_NM','AU_N_MKT','AU_PQ_NM','AU_U'};
for v = V, S.base.(v{1}) = s0.(v{1})(rs).data; end
A = struct('eps_i', {{[{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')], 0.25}}, 'eps_g', {{{'res_AU_G'}, 0.04373137}}, ...
           'eps_s', {{[{'res_AU_S_GAP'}, belief_partner('res_AU_S_GAP')], -9.5313587}}, 'eps_pQ_nm', {{{'res_AU_PQ_NM'}, 0.01}});
for a = fieldnames(A)'
    X = innov0.data; ex = A.(a{1}){1}; sz = A.(a{1}){2};
    for e = 1:numel(ex), ie = find(strcmp(exon, ex{e}), 1); X(1, ie) = X(1, ie) + sz; end
    s1 = simul_backward_model(init, T, dseries(X, last+1, exon));
    for v = V
        if strcmp(v{1}, 'AU_U'), S.arm.(a{1}).(v{1}) = s1.(v{1})(rs).data - s0.(v{1})(rs).data;
        else, S.arm.(a{1}).(v{1}) = 100*(log(s1.(v{1})(rs).data) - log(s0.(v{1})(rs).data)); end
    end
end
end

function [rp, cp, r8, c8] = peaks(R, C, a, v, W)
r = R.arm.(a).(v)(2:W+1); c = C.arm.(a).(v)(2:W+1);
[~, i] = max(abs(r)); rp = r(i); [~, j] = max(abs(c)); cp = c(j); r8 = R.arm.(a).(v)(9); c8 = C.arm.(a).(v)(9);
end
