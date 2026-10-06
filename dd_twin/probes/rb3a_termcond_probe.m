% rb3a_termcond_probe — REPORT-ONLY attribution of the R-B3(a) K6 kill (LEG C 1.510e-03
% against 1e-3; research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/). Question: is the horizon dependence
% the TERMINAL CONTINUATION of the 10y's lead auxiliaries (a harness object — the
% policy-rate gap held FLAT beyond T+1, the pre-registered condition) or the economics?
% Two conditions, same everything else: 'flat' (reproduces the kill) and 'ar' (the gap
% decays at the rule's own au_taylor_rho beyond T+1). NOTHING here is adopted: a kill
% clause fired and the rule forbids tuning the harness past it. CWD = dd_twin/model.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'rb3a_termcond_probe: CWD must be dd_twin/model');
root = fileparts(pwd); repo = fileparts(root);
report = fullfile(root, 'probes', 'rb3a_termcond_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin R-B3(a) TERMINAL-CONTINUATION ATTRIBUTION — REPORT-ONLY (no wall, nothing adopted)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
T = 200; RELWALL = 1e-10;
global M_
bOn = build_joint_mce(struct('fin', true));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[init, innov0, exon, last] = twin_baseline(2*T);
enames = M_.endo_names; xnames = M_.exo_names;
ishk = find(strcmp(exon, 'res_AU_I_GAP'));
pintxt = fileread(fullfile(repo, 'dd_twin', 'ported', 'CURRENT_IRF_PINS.txt'));
tk = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once'); shock = str2double(tk{1});
mlB = M_.maximum_lag; Binit = zeros(numel(enames), mlB);
for i = 1:numel(enames), Binit(i,:) = init{enames{i}}(last-mlB+1:last).data; end
Xall = zeros(2*T, numel(xnames)); for j = 1:numel(xnames), Xall(:,j) = innov0{xnames{j}}.data; end
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
a = pf_map_twin(enames, xnames, init, last, Binit, Xall, ishk, shock);
rho = pval('au_taylor_rho');
iC = find(strcmp(M_.endo_names, 'AU_HH_COR'), 1); iI = find(strcmp(M_.endo_names, 'AU_I10Y_GAP'), 1);
iG = find(strcmp(M_.endo_names, 'AU_I_GAP'), 1);
mlP = a.mlP; w = 1:round(T/2);
conds = {'flat', 'ar'};
frep('conditions: flat = lead auxiliaries'' terminal = i_gap(T+1) held flat (pre-registered);\n');
frep('ar = i_gap(T+1+h) = rho^h i_gap(T+1), rho = au_taylor_rho = %.4f (READ). PESTAR re-derived\n', rho);
frep('per condition at 2T (its own doctrine); LEG C = T=%d vs %d over Q1-%d, consumption IRF.\n\n', T, 2*T, round(T/2));
for c = 1:2
    base = struct('tolmode','relative','auxinit',true,'leadterm',conds{c},'leadrho',rho);
    [ooP, dP] = pf_solve_ramp(2*T, a, base);
    po = base; po.guess = ooP.endo_simul;
    [~, dPS, fpPS] = pf_solve_fp(2*T, a, po, bOn, 1e-4, 40);
    fb = base; fb.termPE = dPS.termPE; fs = fb; fs.shock = true;
    [oT0, dT0] = pf_solve_ramp(T, a, fb);  [oT1, dT1] = pf_solve_ramp(T, a, fs);
    [o20, d20] = pf_solve_ramp(2*T, a, fb); [o21, d21] = pf_solve_ramp(2*T, a, fs);
    okc = all([dP.relres dPS.relres dT0.relres dT1.relres d20.relres d21.relres] < RELWALL);
    irfM = 100*(log(oT1.endo_simul(iC, mlP+1:mlP+T)) - log(oT0.endo_simul(iC, mlP+1:mlP+T)))';
    irf2 = 100*(log(o21.endo_simul(iC, mlP+1:mlP+T)) - log(o20.endo_simul(iC, mlP+1:mlP+T)))';
    [mx, q] = max(abs(irf2(w) - irfM(w))); hz = mx / max(abs(irfM(w)));
    dI = oT1.endo_simul(iI, mlP+1:mlP+T) - oT0.endo_simul(iI, mlP+1:mlP+T);
    dI2 = o21.endo_simul(iI, mlP+1:mlP+T) - o20.endo_simul(iI, mlP+1:mlP+T);
    hzI = max(abs(dI2(w) - dI(w))) / max(abs(dI(w)));
    % the terminal wedge itself: the 10y at T on the T-solve vs the same quarter on the 2T-solve
    wedge = oT0.endo_simul(iI, mlP+T) - o20.endo_simul(iI, mlP+T);
    gT = oT0.endo_simul(iG, mlP+T+1);
    frep('[%s] all six solves under the relative wall : %s | PESTAR fp %d iters, relres %.2e\n', ...
         conds{c}, string(okc), numel(fpPS), dPS.relres);
    frep('   LEG C consumption %.3e (wall 1e-3) worst @Q%d | 10y-IRF read %.3e\n', hz, q, hzI);
    frep('   no-shock terminal wedge on the 10y at Q%d: T-solve minus 2T-solve = %+.3e %%/q\n', T, wedge);
    frep('   (i_gap terminal value used beyond T+1: %+.4f %%/q)\n', gT);
    dprof = abs(irf2 - irfM);
    frep('   profile:'); for qq = 10:10:round(T/2), frep(' Q%d %.2e', qq, dprof(qq)); end; frep('\n\n');
end
frep('REPORT-ONLY: no verdict attaches; the K6 kill stands on its pre-registered clause.\n');
fclose(fid); type(report);
