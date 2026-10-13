function sp_c1_t0(record_root, clone_root, out)
% sp_c1_t0 -- ROW SP.C1 (PREREG_SP_C1.md §2), R0, read on the BUILT clone with the record as CONTROL.
% Deviations (shocked minus no-shock) are computed identically in both trees: hours per worker dH = 100*dAU_H_GAP; market heads
% dN_MKT = 100*dlog AU_N_MKT; total hours dL = 100*(dlog AU_N + dAU_H_GAP) (the trend cancels in a deviation); GDP per hour
% dYPH = 100*dlog AU_YER - dL. In the record AU_H_GAP is read by nothing, so its "total hours" is the reporting construction the
% control measures. C1: the clone's heads identity |log AU_N_MKT - (log AU_L_MKT - AU_HRS_TR_L - AU_H_GAP)| over every path.
% P1 (a) sign dH(Q1) = sign dY(Q1); (b) peak quarter |dN_MKT| > peak quarter |dH| over Q1..Q20; (c) sign dYPH(Q1) = sign dY(Q1);
% for eps_g and eps_i. S1: C-Q1 (no-shock clone - record) and the R0 cells. Token 'SP_C1 T0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
A = {'eps_g','eps_i','eps_s','eps_c'};
R = run_one(record_root, A, false); C = run_one(clone_root, A, true);
p('SP_C1 T0 (R0) | record %s | clone %s | %s\n', R.sha(1:12), C.sha(1:12), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
p('C1 construction: clone heads identity max |residual| over the no-shock path and every arm = %.3e (wall 1e-10) : %s\n', C.c1, string(C.c1 < 1e-10));
Q = [1 2 3 4 6 8 10 12 16 20 40]; ql = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false);
verdict = true;
for a = 1:numel(A)
    for k = 1:2
        if k == 1, S = R; lab = 'RECORD (control)'; else, S = C; lab = 'CLONE'; end
        x = S.arm(a);
        p('\n=== %s %s ===%s\n', A{a}, lab, sprintf('%9s', ql{:}));
        for f = {'dY','dH','dN_MKT','dN','dL','dYPH','du'}, v = x.(f{1}); p('  %-8s%s\n', f{1}, sprintf('%+9.4f', v(Q))); end
        [~, ph] = max(abs(x.dH(1:20))); [~, pn] = max(abs(x.dN_MKT(1:20)));
        ca = sign(x.dH(1)) == sign(x.dY(1)) && x.dH(1) ~= 0; cb = pn > ph; cc = sign(x.dYPH(1)) == sign(x.dY(1));
        p('  P1 (a) sign dH(Q1) = sign dY(Q1): %s | (b) heads peak Q%d > hours peak Q%d: %s | (c) GDP per hour procyclical at Q1: %s\n', string(ca), pn, ph, string(cb), string(cc));
        p('  GDP peak %+.4f | u peak %+.4f @Q%d | CPI y/y trough %+.4f\n', x.ypk, x.upk, x.uq, x.cpi);
        if k == 2 && any(strcmp(A{a}, {'eps_g','eps_i'})), verdict = verdict && ca && cc; end   % v2 (R215): P1 = (a) and (c); (b) REPORTED
    end
end
p('\nP1 VERDICT v2 (R215: statements (a) and (c) under eps_g and eps_i in the clone; (b) reported, dropped and disclosed): %s\n', string(verdict));
Qc = [1 4 8 20 40 200]; qc = arrayfun(@(q) sprintf('Q%d', q), Qc, 'UniformOutput', false);
p('\nS1 C-Q1 (no-shock, clone - record):%s\n', sprintf('%10s', qc{:}));
for f = {'YER','N','N_MKT','U_GAP','H'}, d = C.base.(f{1}) - R.base.(f{1}); p('  %-8s%s\n', f{1}, sprintf('%+10.4f', d(Qc+1))); end
p('SP_C1 T0: DONE\n'); fclose(fid); type(out);
end

function S = run_one(root, A, isclone)
global M_ options_ %#ok<GVMIS,NUSED>
T = 200;
cd(fullfile(root, 'model')); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
[~, sha] = system('git hash-object consumption_joint.mod'); S.sha = strtrim(sha);
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
evalc('[init, innov0, exon, last] = auspac_baseline(T);');
s0 = auspac_simul_bw(init, T, innov0); rs = last:(last+T); r = (last+1):(last+T);
S.base.YER = 100*log(s0.AU_YER(rs).data); S.base.N = 100*log(s0.AU_N(rs).data); S.base.N_MKT = 100*log(s0.AU_N_MKT(rs).data);
S.base.U_GAP = s0.AU_U_GAP(rs).data; S.base.H = 100*s0.AU_H_GAP(rs).data;
S.c1 = 0; if isclone, S.c1 = c1(s0, rs); end
ctab = fileread(fullfile(root, 'probes', 'class_table_report.txt'));
for a = 1:numel(A)
    sz = str2double(regexp(ctab, ['^ARM ' A{a} '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'], 'tokens', 'once', 'lineanchors'));
    ex = strsplit(char(regexp(ctab, ['^ARM ' A{a} '\s+kind=\S+\s+exo=\{([^}]*)\}'], 'tokens', 'once', 'lineanchors')), ',');
    X = innov0.data; for e = 1:numel(ex), ie = find(strcmp(exon, strtrim(ex{e})), 1); X(1, ie) = X(1, ie) + sz; end
    s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon));
    dl = @(n) 100*(log(s1.(n)(r).data) - log(s0.(n)(r).data));
    x.dY = dl('AU_YER'); x.dH = 100*(s1.AU_H_GAP(r).data - s0.AU_H_GAP(r).data); x.dN_MKT = dl('AU_N_MKT'); x.dN = dl('AU_N');
    x.dL = x.dN + x.dH; x.dYPH = x.dY - x.dL; x.du = s1.AU_U_GAP(r).data - s0.AU_U_GAP(r).data;
    [~, iy] = max(abs(x.dY(1:40))); x.ypk = x.dY(iy); [~, x.uq] = max(abs(x.du(1:40))); x.upk = x.du(x.uq);
    yy = @(s) 100*(log(s.AU_PQ((last+1):(last+40)).data) - log(s.AU_PQ((last-3):(last+36)).data)); cp = yy(s1) - yy(s0); [~, ic] = max(abs(cp(4:40))); x.cpi = cp(3 + ic);
    S.arm(a) = x; %#ok<AGROW>
    if isclone, S.c1 = max(S.c1, c1(s1, rs)); end
end
end

function m = c1(s, rs)
m = max(abs(log(s.AU_N_MKT(rs).data) - (log(s.AU_L_MKT(rs).data) - s.AU_HRS_TR_L(rs).data - s.AU_H_GAP(rs).data)));
end
