% hm_w3e_cf -- ROW HM: the gate's W3E-R score of AU_PQ_NM's target on the Tier D variant joint (HMD1, 7b00edfa13cf), run in ~/AUSPAC_devws.
% Adapted from margin_b/leak/w3e_leak_cf.m: counterfactual for the W3e leak (joint 7b00edfa13cf (HMD1 variant)): does the hours law's load on the
% aggregate output gap (au_alpha_h_y) carry the permanent unemployment gap and the AU_PQ_NM target drift?
% Case 1 = the record; case 2 = au_alpha_h_y 0 set on the MCE model after setup (PESTAR shared by control and
% permanent, so it cancels in the deviation W3e scores). Scores AU_PQ_NM's target exactly as pf_gates_auspac's W3E-R.
% DIAGNOSTIC ONLY: nothing here is a proposed calibration. CWD = auspac/model.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'hm_w3e_cf: CWD must be auspac/model');
here = fileparts(mfilename('fullpath'));
T = 200; TS = 320; Wn = [96 105; 146 155; 196 205];
S = pf_exhibit_setup(T);
global M_
p0 = M_.params;
pshk = log(1 + 0.10);
ipc = find(strcmp(S.xnames, 'res_AU_PCOM_BAR'));
aP = S.a; aP.Xall(1, ipc) = S.a.Xall(1, ipc) + pshk;
kq = find(strcmp(S.binfo.hosts, 'AU_PQ_NM'), 1);
itgt = find(strcmp(M_.endo_names, S.binfo.target{kq}), 1);
show = {'AU_U_GAP', 'AU_Y_GAP', 'AU_H_GAP', 'AU_N_LEVEL', 'AU_PIW_GAP', 'AU_PI_GAP', 'AU_I_GAP', 'AU_YHAT_NM_DEM'};
cases = {'HM variant 7b00edfa13cf', {}};
fid = fopen(fullfile(here, 'hm_w3e_cf.txt'), 'w');
fprintf(fid, 'W3e leak counterfactual, joint 7b00edfa13cf (HMD1 variant), T* %d, +10%% res_AU_PCOM_BAR; target %s; floor %.3e\n', TS, S.binfo.target{kq}, 1e-4*pshk);
for c = 1:size(cases, 1)
    M_.params = p0;
    for j = 1:2:numel(cases{c, 2})
        M_.params(strcmp(M_.param_names, cases{c, 2}{j})) = cases{c, 2}{j+1};
    end
    [oc, d] = pf_solve_ramp(T, S.a, S.fullb); ok = d.relres < 1e-10; Cs = oc.endo_simul; Tc = T;
    for Tg = (T+60):60:TS
        b = S.fullb; b.guess = pf_grow_continue(Cs, S.mlP, Tc, Tg, S.a.mldP);
        [oc, d] = pf_solve_auspac(Tg, S.a, b); Cs = oc.endo_simul; Tc = Tg; ok = ok && d.relres < 1e-10;
    end
    b = S.fullb; b.guess = Cs;
    [op, d] = pf_solve_auspac(TS, aP, b); ok = ok && d.relres < 1e-10; Ps = op.endo_simul;
    dv = Ps(itgt, S.mlP+(1:TS)) - Cs(itgt, S.mlP+(1:TS)); g = [dv(1), diff(dv)];
    E = zeros(1, 3); for w = 1:3, E(w) = max(abs(g(Wn(w,1):Wn(3,2)))); end
    rho = [E(2)/E(1), E(3)/E(2)].^(1/50);
    fprintf(fid, '\nCASE %s: solves converged %d; %s E(M) %.3e E(L1) %.3e E(L2) %.3e rho1 %.5f rho2 %.5f\n', ...
            cases{c, 1}, ok, S.binfo.target{kq}, E, rho);
    fprintf(fid, '  %-16s %11s %11s %11s %11s\n', 'variable', 'Q50', 'Q100', 'Q200', 'Q280');
    for k = 1:numel(show)
        i = find(strcmp(M_.endo_names, show{k}), 1);
        x = Ps(i, S.mlP+(1:TS)) - Cs(i, S.mlP+(1:TS));
        fprintf(fid, '  %-16s %11.3e %11.3e %11.3e %11.3e\n', show{k}, x([50 100 200 280]));
    end
    fprintf('LEAK CF %s done ok %d E(L2) %.3e\n', cases{c, 1}, ok, E(3));
end
M_.params = p0;
fclose(fid);
fprintf('LEAK CF DONE\n');
