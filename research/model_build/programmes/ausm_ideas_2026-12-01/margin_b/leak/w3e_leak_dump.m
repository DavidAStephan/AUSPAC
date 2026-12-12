% w3e_leak_dump -- diagnose the W3e FAIL on AU_PQ_NM (MBPF1, joint 861773eafe22).
% Repeats pf_gates_auspac's W3E-R construction (T = 200 ramp control, grown to 260 and 320 in
% 60-q steps, the +10% permanent res_AU_PCOM_BAR shock warm from the grown control) and dumps
% every endogenous variable's control and permanent path, so the leak can be traced offline.
% CWD = auspac/model. Read-only on the model; writes only into this folder.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'w3e_leak_dump: CWD must be auspac/model');
here = fileparts(mfilename('fullpath'));
T = 200; TS = 320;
S = pf_exhibit_setup(T);
global M_
[ooC, dC] = pf_solve_ramp(T, S.a, S.fullb);
fprintf('LEAK control T=%d relres %.2e\n', T, dC.relres);
C = ooC.endo_simul; Tc = T;
for Tg = (T+60):60:TS
    b = S.fullb; b.guess = pf_grow_continue(C, S.mlP, Tc, Tg, S.a.mldP);
    [oc, d] = pf_solve_auspac(Tg, S.a, b); C = oc.endo_simul; Tc = Tg;
    fprintf('LEAK control T=%d relres %.2e\n', Tg, d.relres);
end
pshk = log(1 + 0.10);
ipc = find(strcmp(S.xnames, 'res_AU_PCOM_BAR'));
aP = S.a; aP.Xall(1, ipc) = S.a.Xall(1, ipc) + pshk;
b = S.fullb; b.guess = C;
[oP, dP] = pf_solve_auspac(TS, aP, b);
fprintf('LEAK permanent T=%d relres %.2e\n', TS, dP.relres);
P = oP.endo_simul;
names = M_.endo_names; mlP = S.mlP; %#ok<NASGU>
pnames = M_.param_names; params = M_.params; %#ok<NASGU>
save(fullfile(here, 'w3e_leak_paths.mat'), 'C', 'P', 'names', 'mlP', 'TS', 'pnames', 'params', 'pshk');
% ranking: drift deviation g = diff(P - C) on the gate's windows
fid = fopen(fullfile(here, 'w3e_leak_rank.txt'), 'w');
fprintf(fid, 'W3e leak dump, joint 861773eafe22, T* %d; dv = P - C (raw units of each variable); g = diff(dv)\n', TS);
fprintf(fid, '%-28s %12s %12s %12s %12s %12s %10s\n', 'variable', 'dv Q100', 'dv Q200', 'dv Q280', 'g L1max', 'g L2max', 'rho2');
rows = {};
for i = 1:numel(names)
    dv = P(i, mlP+(1:TS)) - C(i, mlP+(1:TS));
    if any(~isfinite(dv)), continue, end
    g = [dv(1), diff(dv)];
    e1 = max(abs(g(146:280))); e2 = max(abs(g(196:280)));
    r2 = NaN; if e1 > 0, r2 = (e2/e1)^(1/50); end
    rows(end+1, :) = {names{i}, dv(100), dv(200), dv(280), e1, e2, r2}; %#ok<AGROW>
end
[~, ord] = sort(cell2mat(rows(:, 6)), 'descend');
for k = ord'
    if rows{k, 6} < 1e-7, break, end
    fprintf(fid, '%-28s %12.4e %12.4e %12.4e %12.4e %12.4e %10.5f\n', rows{k, :});
end
fclose(fid);
fprintf('LEAK DUMP DONE\n');
