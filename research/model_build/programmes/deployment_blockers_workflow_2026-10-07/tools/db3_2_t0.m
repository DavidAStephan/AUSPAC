function db3_2_t0(record_root, clone_root, out)
% db3_2_t0 -- ROW DB3.2 Tier-0 comparison (R0, no recalibration): the price LEVEL path at Q12/Q28/Q40 and CPI y/y at Q3/Q8/Q21 on five
% arms, record (price-level-path anchor) vs clone (ULC-markup target), plus the no-shock path difference. The LR4 wall reading is
% appended by the chain from lr_probe (LR_ARMS=eps_pibar_perm) run in the clone.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:}); T = 200;
R = run_one(record_root, T); C = run_one(clone_root, T);
p('DB3.2 TIER 0 (R0, no recalibration) | record %s (price-level-path anchor) | clone %s (ULC-markup target) | %s\n', R.sha(1:12), C.sha(1:12), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
q = [0 1 4 8 20 40 100 200]; p('no-shock path, clone - record: Q'); p('%9d', q); p('\n');
for v = {'AU_YER','AU_HH_COR','AU_PQ_NM','AU_W','AU_N_MKT'}, p('  %-10s', v{1}); for k = q, p('%+9.4f', 100*(log(C.base.(v{1})(k+1)) - log(R.base.(v{1})(k+1)))); end; p('\n'); end
p('  %-10s', 'AU_U pp'); for k = q, p('%+9.4f', C.base.AU_U(k+1) - R.base.AU_U(k+1)); end; p('\n');
p('  %-10s', 'PI_AU %/q'); for k = q, p('%+9.4f', C.base.AU_PI_AU(k+1) - R.base.AU_PI_AU(k+1)); end; p('\n\n');
p('%-12s | %-7s | %9s %9s %9s | %9s %9s %9s   (price level AU_PQ_NM %% dev at Q12/Q28/Q40; CPI y/y pp at Q3/Q8/Q21)\n', 'arm', 'model', 'PL Q12', 'PL Q28', 'PL Q40', 'CPI Q3', 'CPI Q8', 'CPI Q21');
for a = fieldnames(R.arm)'
    for mdl = {{'record', R}, {'clone', C}}
        S = mdl{1}{2}.arm.(a{1}); pl = S.AU_PQ_NM; yy = filter(ones(4,1), 1, S.AU_PI_AU);
        p('%-12s | %-7s | %+9.4f %+9.4f %+9.4f | %+9.4f %+9.4f %+9.4f\n', a{1}, mdl{1}{1}, pl(13), pl(29), pl(41), yy(4), yy(9), yy(22));
    end
end
p('\nDB3.2 T0: DONE\n'); fclose(fid); type(out);
end
function S = run_one(root, T)
global M_ options_ %#ok<GVMIS>
cd(fullfile(root, 'model')); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
[~, sha] = system('git hash-object consumption_joint.mod'); S.sha = strtrim(sha);
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
evalc('[init, innov0, exon, last] = auspac_baseline(T);'); s0 = simul_backward_model(init, T, innov0); rs = last:(last+T);
for v = {'AU_YER','AU_HH_COR','AU_PQ_NM','AU_W','AU_N_MKT','AU_U','AU_PI_AU'}, S.base.(v{1}) = s0.(v{1})(rs).data; end
A = struct('eps_i', {{[{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')], 0.25, 'res'}}, 'eps_eff_bar', {{{'AU_EFF_L'}, 0.01, 'level'}}, ...
           'eps_g', {{{'res_AU_G'}, 0.04373137, 'res'}}, 'eps_pQ_nm', {{{'res_AU_PQ_NM'}, 0.01, 'res'}}, 'eps_pibar_au', {{{'res_AU_PIBAR'}, 0.25, 'res'}});
for a = fieldnames(A)'
    X = innov0.data; ex = A.(a{1}){1}; sz = A.(a{1}){2}; kind = A.(a{1}){3};
    for e = 1:numel(ex), ie = find(strcmp(exon, ex{e}), 1); if strcmp(kind, 'level'), X(:, ie) = X(:, ie) + sz; else, X(1, ie) = X(1, ie) + sz; end, end
    s1 = simul_backward_model(init, T, dseries(X, last+1, exon));
    S.arm.(a{1}).AU_PQ_NM = 100*(log(s1.AU_PQ_NM(rs).data) - log(s0.AU_PQ_NM(rs).data)); S.arm.(a{1}).AU_PI_AU = s1.AU_PI_AU(rs).data - s0.AU_PI_AU(rs).data;
end
end
