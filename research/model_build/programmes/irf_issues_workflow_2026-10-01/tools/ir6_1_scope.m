function ir6_1_scope()
% ir6_1_scope -- IR6.1 (R171), SCOPING MEASUREMENT ONLY, R0. The employment-target launch add-factor convention (auspac_baseline's opt-in
% AUSPAC_REBASE_NTGT_DECAY=rho; unset = the record, bit-identical) measured on:
%  (A) the no-shock forecast at the six IR2.B2 launches (AUSPAC_LAUNCH, H = 40, the evaluation's recipe): D_n, the unemployment change at
%      h1/2/4/8, the terminal u-gap and output gap (h40), for rho in {off, 0.5, 0.8, 0.9, 0.95};
%  (B) IRF inertness at the record launch: every class-table arm (shock_defs('class'), one fixed scale per arm) simulated on the
%      convention-on baseline and the record baseline; max |dev_on - dev_off| on unemployment, GDP, CPI and the policy rate over 40 q,
%      against the arm's own peak |dev_off|.
%  (C) the record launch with the option UNSET is bit-identical to a run before the edit (the init/innovations of auspac_baseline).
% Writes evidence/ir6/scope.txt and scope_A.csv. Last line 'IR6.1 SCOPE: DONE'. CWD: auspac/model.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ir6_1_scope: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity'));
here = fileparts(mfilename('fullpath')); od = fullfile(here, '..', 'evidence', 'ir6'); if ~isfolder(od), mkdir(od); end
fd = fopen(fullfile(od, 'scope.txt'), 'w'); c1 = onCleanup(@() fclose(fd));
fc = fopen(fullfile(od, 'scope_A.csv'), 'w'); c2 = onCleanup(@() fclose(fc));
fprintf(fc, 'origin,rho,D_n,du_h1,du_h2,du_h4,du_h8,ugap_h40,ygap_h40\n');
global M_ options_ %#ok<GVMIS,NUSED>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
c0 = onCleanup(@() cellfun(@(v) setenv(v, ''), {'AUSPAC_LAUNCH', 'AUSPAC_REBASE_NTGT_DECAY'}));
fprintf(fd, 'ir6_1_scope | %s | auspac_baseline %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), which('auspac_baseline'));
H = 40; RHO = {'', '0.5', '0.8', '0.9', '0.95'};
% ---- (A)
fprintf(fd, '\n(A) no-shock forecast, unemployment change from the launch quarter (pp); terminal gaps at h40\n');
for o = {'2010Q1', '2013Q2', '2015Q4', '2017Q4', '2023Q2', '2026Q2'}
    if strcmp(o{1}, '2026Q2'), setenv('AUSPAC_LAUNCH', ''); else, setenv('AUSPAC_LAUNCH', o{1}); end
    for r = 1:numel(RHO)
        setenv('AUSPAC_REBASE_NTGT_DECAY', RHO{r});
        evalc('[init, innov0, ~, last] = auspac_baseline(H, struct(''res_carry'', ''rebase'', ''trend'', true));');
        s = auspac_simul_bw(init, H, innov0); u0 = init.AU_U(last).data; rs = (last+1):(last+H);
        u = s.AU_U(rs).data - u0; dn = init.AU_N_TARGET(last).data - log(init.AU_N_MKT(last).data);
        ug = s.AU_U_GAP(rs(end)).data; yg = s.AU_Y_GAP(rs(end)).data; lab = RHO{r}; if isempty(lab), lab = 'off'; end
        fprintf(fc, '%s,%s,%.6f,%.4f,%.4f,%.4f,%.4f,%.5f,%.5f\n', o{1}, lab, dn, u([1 2 4 8]), ug, yg);
        fprintf(fd, '  %s rho %-4s D_n(launch state) %+.5f | du h1 %+.3f h2 %+.3f h4 %+.3f h8 %+.3f | u-gap h40 %+.4f y-gap h40 %+.4f\n', o{1}, lab, dn, u([1 2 4 8]), ug, yg);
    end
end
setenv('AUSPAC_LAUNCH', '');
% ---- (B)
fprintf(fd, '\n(B) IRF inertness at the record launch: max|dev_on - dev_off| / peak|dev_off| over 40 q (u, GDP log, CPI log, policy rate)\n');
ARMS = shock_defs('class'); V = {'AU_U', 'AU_YER', 'AU_PQ', 'AU_I_AU'}; lg = [false true true false];
B = struct();
for r = [1 3 5]   % off, 0.8, 0.95
    setenv('AUSPAC_REBASE_NTGT_DECAY', RHO{r});
    evalc('[init, innov0, exon, last] = auspac_baseline(H, struct(''res_carry'', ''rebase'', ''trend'', true));');
    s0 = auspac_simul_bw(init, H, innov0); rs = (last+1):(last+H); D = cell(numel(ARMS), 1);
    for k = 1:numel(ARMS)
        sh = ARMS(k); sc = 0.01; if strcmp(sh.kind, 'res'), sc = 0.25; end
        try
            evalc('s1 = shock_run_arm(sh, sc, innov0, exon, init, H, last);');
            d = zeros(H, numel(V));
            for v = 1:numel(V)
                a = s1.(V{v})(rs).data; b = s0.(V{v})(rs).data; if lg(v), a = 100*log(a); b = 100*log(b); end
                d(:, v) = a - b;
            end
            D{k} = d;
        catch err
            D{k} = err.message;
        end
    end
    B(r).D = D;
end
worst = 0;
for k = 1:numel(ARMS)
    off = B(1).D{k};
    if ischar(off), fprintf(fd, '  %-24s off-run failed: %s\n', ARMS(k).cert, off); continue, end
    pk = max(abs(off), [], 1); line = sprintf('  %-24s peak|off| u %.3f y %.3f p %.3f i %.3f |', ARMS(k).cert, pk);
    for r = [3 5]
        on = B(r).D{k};
        if ischar(on), line = [line sprintf(' rho %s FAILED', RHO{r})]; continue, end %#ok<AGROW>
        rel = max(abs(on - off), [], 1) ./ max(pk, 1e-12); worst = max(worst, max(rel));
        line = [line sprintf(' rho %s rel u %.1e y %.1e p %.1e i %.1e |', RHO{r}, rel)]; %#ok<AGROW>
    end
    fprintf(fd, '%s\n', line);
end
fprintf(fd, '  worst relative deviation change over all arms and variables: %.2e\n', worst);
% ---- (C)
setenv('AUSPAC_REBASE_NTGT_DECAY', '');
evalc('[i1, x1] = auspac_baseline(H, struct(''res_carry'', ''rebase'', ''trend'', true));');
pre = fullfile(here, 'ir6_pre');
if isfolder(pre)
    addpath(pre, '-begin'); evalc('[i0, x0] = twin_baseline_pre(H, struct(''res_carry'', ''rebase'', ''trend'', true));'); rmpath(pre);
    fprintf(fd, '\n(C) option unset vs the pre-edit auspac_baseline (byte copy): init bit-identical %d, innovations bit-identical %d\n', ...
            isequaln(i1.data, i0.data), isequaln(x1.data, x0.data));
end
fprintf(fd, '\nIR6.1 SCOPE: DONE\n');
end
