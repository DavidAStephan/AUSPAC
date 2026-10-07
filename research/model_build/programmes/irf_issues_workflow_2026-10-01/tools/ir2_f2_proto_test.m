function ir2_f2_proto_test()
% ir2_f2_proto_test -- IR2.F2 (F5), DIAGNOSIS ONLY: the scratch prototype tools/proto_f2/condition_path.m against a byte copy of the
% production loop (condition_path_prod.m), R0 record launch, H = 40, beliefs 'partnered'. (A) the example legs: production and
% prototype must be BIT-IDENTICAL (isequal of the path and the innovation matrix). (B-E) diff(log) legs: production vs prototype vs a
% log-step reference (the forecast evaluation harness's log_legs idea, re-coded here). Writes evidence/ir2/F2/proto_test.txt.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ir2_f2_proto_test: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'scenario'));
here = fileparts(mfilename('fullpath')); addpath(fullfile(here, 'proto_f2'), '-begin');   % the prototype shadows production
assert(contains(which('condition_path'), 'proto_f2'), 'ir2_f2_proto_test: the prototype is not first on the path');
fd = fopen(fullfile(here, '..', 'evidence', 'ir2', 'F2', 'proto_test.txt'), 'w'); c1 = onCleanup(@() fclose(fd));
global M_ options_ %#ok<GVMIS,NUSED>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
H = 40; evalc('[init, innov0, exon, last] = auspac_baseline(H, struct(''res_carry'', ''rebase'', ''trend'', true));');
s0 = simul_backward_model(init, H, innov0); rs = (last+1):(last+H);
fprintf(fd, 'ir2_f2_proto_test | %s | launch %s | prototype %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), char(last), which('condition_path'));
mk = @(v, i, m, p, w) struct('var', v, 'instr', i, 'mode', m, 'path', p(:), 'window', w);
lvl = @(v, w) s0.(v)(rs(w(1):w(2))).data;
C = { 'A1 example policy rate',   mk('AU_I_GAP', 'res_AU_I_GAP', 'delta', 0.25*ones(4,1), [1 4]);
      'A2 example commodity',     mk('AU_PCOM_L', 'res_AU_PCOM', 'delta', 0.1*ones(8,1), [1 8]);
      'A3 example world demand',  mk('AU_WDR_L', 'AU_WDR_L', 'delta', 0.01*ones(8,1), [1 8]);
      'A4 near-unit FX (d 1.05)', mk('AU_S_GAP', 'res_AU_S_GAP', 'delta', -2*ones(4,1), [1 4]);
      'B  G +1% q1-8',            mk('AU_G', 'res_AU_G', 'delta', 0.01*lvl('AU_G', [1 8]), [1 8]);
      'C  consumption +1% q1-4',  mk('AU_HH_COR', 'res_AU_HH_COR', 'delta', 0.01*lvl('AU_HH_COR', [1 4]), [1 4]);
      'D  G +1% and rate +100bp', [mk('AU_G', 'res_AU_G', 'delta', 0.01*lvl('AU_G', [1 8]), [1 8]), mk('AU_I_GAP', 'res_AU_I_GAP', 'delta', 0.25*ones(4,1), [1 4])];
      'E  CPI level +0.5% q1-4',  mk('AU_PQ', 'res_AU_PQ_C', 'delta', 0.005*lvl('AU_PQ', [1 4]), [1 4]) };
for c = 1:size(C, 1)
    L = C{c, 2}; fprintf(fd, '\n== %s\n', C{c, 1});
    [rp, Sp, Xp] = runone(@condition_path_prod, init, H, innov0, exon, last, s0, L);
    [rn, Sn, Xn] = runone(@condition_path, init, H, innov0, exon, last, s0, L);
    fprintf(fd, '   production: %s\n   prototype : %s\n', rp, rn);
    if ~isempty(Sp) && ~isempty(Sn)
        fprintf(fd, '   BIT-IDENTICAL path %d, innovations %d; max|diff| %.3e\n', isequaln(Sp.data, Sn.data), isequal(Xp, Xn), max(abs(Sp.data(end-H+1:end, :) - Sn.data(end-H+1:end, :)), [], 'all', 'includenan'));
    end
    if all(arrayfun(@(l) any(strcmp(l.var, {'AU_G', 'AU_HH_COR', 'AU_PQ'})), L)) && numel(L) == 1 && ~isempty(Sn)
        Sr = logref(init, H, innov0, exon, last, s0, L);
        q = rs(1:12); fprintf(fd, '   vs log-step reference (12 q, GDP/CPI log x100, U pp): %.2e / %.2e / %.2e\n', ...
            max(abs(100*log(Sn.AU_YER(q).data ./ Sr.AU_YER(q).data))), max(abs(100*log(Sn.AU_PQ(q).data ./ Sr.AU_PQ(q).data))), max(abs(Sn.AU_U(q).data - Sr.AU_U(q).data)));
    end
end
fprintf(fd, '\nIR2.F2 PROTO: DONE\n');
end

function [r, S, X] = runone(f, init, H, innov0, exon, last, s0, L)
S = []; X = [];
try
    [txt, S, X, info] = evalc_cp(f, init, H, innov0, exon, last, s0, L); nb = nnz(~isfinite(S.data(end-H+1:end, :)));
    nf = 0;
    r = sprintf('hit %s | S2 %s | S3 %d | solves %d | non-finite %d', mat2str([info.leg.hit], 3), mat2str([info.leg.S2]), info.leg(1).S3, info.solves, nb);
    if isfield(info, 'step_divisor'), r = [r sprintf(' | step divisor %s', mat2str(info.step_divisor, 5))]; end
    if nb > 0, S = []; end
catch err
    r = ['THREW: ' strtok(err.message, newline)]; S = [];
end
end

function varargout = evalc_cp(f, init, H, innov0, exon, last, s0, L)
txt = '';   % no evalc: the loop's own prints go to the run log
[s, X, info] = f(init, H, innov0, exon, last, s0, L, struct('beliefs', 'partnered'));
varargout = {txt, s, X, info};
end

function s = logref(init, H, innov0, exon, last, s0, L)
% the forecast evaluation harness's log_legs idea: residual += log(target) - log(simulated), quarter by quarter
X = innov0.data; j = strcmp(exon, L.instr); rs = (last+1):(last+H); t = s0.(L.var)(rs).data; w = L.window(1):L.window(2); t(w) = t(w) + L.path;
for q = w
    for it = 1:60
        s = simul_backward_model(init, H, dseries(X, last+1, exon)); e = log(t(q)) - log(s.(L.var)(rs(q)).data); X(q, j) = X(q, j) + e;
        if abs(e) < 1e-13, break, end
    end
end
s = simul_backward_model(init, H, dseries(X, last+1, exon));
end
