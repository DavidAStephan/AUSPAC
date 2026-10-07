% ig7b_built_diag -- ROW IG7b Tier 0 (ROW_IG7B_SPEC.md bars B2-B4), run on the RECORD first (the control) and on the build. Env IG7B_TAG names the evidence file., R0, T = 200, CWD auspac/model.
% Re-calibrates YUP/NADD/MUP from the stamped values as ig7a_t0_diag.m does. Scores on AU_WT_H_REAL_GAP and AU_WB_L directly.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ig7b_built_diag: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', ['ig7b_t0_' getenv('IG7B_TAG') '.txt']);
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
ip = @(n) find(strcmp(M_.param_names, n), 1); P0 = M_.params;
fprintf(fid, 'ig7b_built_diag | %s | R0 | T=%d | model %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
yup = rd('YUP'); nadd = rd('NADD'); mup = rd('MUP');
for it = 0:14
    M_.params = P0;
    setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', yup)); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', nadd)); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', mup));
    [initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
    g0 = @(x) s0{x}(rs).data; yg = g0('AU_Y_GAP'); ug = g0('AU_U_GAP'); mg = g0('AU_YHAT_NM_DEM');
    if abs(100*yg(end)) < 0.005 && abs(ug(end)) < 0.005 && abs(100*mg(end)) < 0.005, break, end
    yup = yup - yg(end); nadd = nadd + 1.5*ug(end)/100; mup = mup + mg(end)/P0(ip('au_w_qn_nm'));
end
closed = abs(100*yg(end)) < 0.005 && abs(ug(end)) < 0.005 && abs(100*mg(end)) < 0.005;
fprintf(fid, 'calibration: YUP %+.6f NADD %+.6f MUP %+.6f (%d passes, closed %d); terminal Y %+.4f %% u %+.4f\n', yup, nadd, mup, it, closed, 100*yg(end), ug(end));
nL = lastB - s0.dates(1) + 1; L = @(x) s0{x}.data(nL);
Q = [1 4 8 20 40 100 200];
w = g0('AU_CF_IBM_GAP'); wb = g0('AU_WB_L'); inf = 4*g0('AU_PI_AU'); [mx, iq] = max(abs(ug(1:40)));
relc = g0('AU_P_C_L') + g0('AU_P_STAR_L') - 100*log(g0('AU_PQ_NM')); relcL = L('AU_P_C_L') + L('AU_P_STAR_L') - 100*log(L('AU_PQ_NM'));
emp = 100*(log(g0('AU_N')) - g0('AU_NSTAR_L')); empL = 100*(log(L('AU_N')) - L('AU_NSTAR_L'));
fprintf(fid, '\nno-shock at Q%s\n', sprintf(' %8d', Q));
fprintf(fid, '  CF_IBM_GAP (x100)       %s   (launch history %+.4f)\n', sprintf(' %+8.4f', 100*w(Q)), 100*L('AU_CF_IBM_GAP'));
fprintf(fid, '  attribution: -(P_C - P_QNM) change %s\n', sprintf(' %+8.4f', -(relc(Q) - relcL)));
fprintf(fid, '  attribution: employment vs NSTAR     %s\n', sprintf(' %+8.4f', emp(Q) - empL));
fprintf(fid, '  inflation ann Q1/Q2/Q4/Q5/Q6/Q8 %s | u-gap peak |%.4f| @Q%d\n', sprintf('%.2f ', inf([1 2 4 5 6 8])), mx, iq);
dwb = diff(wb(20:200)); fprintf(fid, '  mean diff(AU_WB_L) Q21-Q200 %+.3e\n', mean(dwb));
p2 = closed && all(abs(inf(4:8) - 2.5) <= 0.5); p3 = abs(w(200) - w(100)) < 0.005; p5 = abs(mean(dwb)) < 1e-4; p4 = true;
ARM = {'monetary 100 bp', {'res_AU_I_GAP', 'res_bs_i_gap'}, 0.25, 'temp'; 'LR2 efficiency +1 %', {'AU_EFF_L'}, 0.01, 'perm'; ...
       'LR1 population +1 %', {'AU_POP_L', 'AU_NSUP_L', 'AU_LSUP_L'}, 0.01, 'perm'; 'LR4 inflation target +1 pp', {'AU_PITAR_DEV'}, 0.25, 'perm'; 'commodity +10 % permanent', {'res_AU_PCOM_BAR'}, 0.10, 'temp'};
for a = 1:size(ARM, 1)
    X1 = innov0B.data;
    for e = 1:numel(ARM{a, 2}), j = find(strcmp(exonB, ARM{a, 2}{e}), 1); assert(~isempty(j), '%s', ARM{a, 2}{e});
        if strcmp(ARM{a, 4}, 'temp'), X1(1, j) = X1(1, j) + ARM{a, 3}; else, X1(:, j) = X1(:, j) + ARM{a, 3}; end, end
    s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
    dl = @(x) 100*(log(s1{x}(rs).data) - log(s0{x}(rs).data)); dd = @(x, k) k*(s1{x}(rs).data - s0{x}(rs).data);
    fprintf(fid, '  ARM %-26s Q%s\n', ARM{a, 1}, sprintf(' %8d', Q));
    R = {'GDP %', dl('AU_YER'); 'cons %', dl('AU_HH_COR'); 'u-gap pp', dd('AU_U_GAP', 1); 'CF x100', dd('AU_CF_IBM_GAP', 100); 'IB_M %', dl('AU_IB_M'); 'K_M (KM_L x100)', dd('AU_KM_L', 100); 'rate pp ann', dd('AU_I_AU', 4)};
    for r = 1:size(R, 1), fprintf(fid, '    %-10s', R{r, 1}); fprintf(fid, ' %+8.4f', R{r, 2}(Q)); fprintf(fid, '\n'); end
    cc = dl('AU_HH_COR'); [~, qc] = max(abs(cc(1:40))); fprintf(fid, '    consumption extremum %+.4f %% @Q%d\n', cc(qc), qc);
    if a > 1 && a < 5, wd = dd('AU_CF_IBM_GAP', 1); p4 = p4 && abs(wd(200)) < 0.005; end
end
pf = @ternary_pf;
fprintf(fid, '\nIG7b T0 VERDICT: P2 %s | P3'' %s | P4 %s | P5 %s\n', pf(p2), pf(p3), pf(p4), pf(p5));
fprintf(fid, 'IG7b DIAG: DONE\n'); fprintf('ig7b_built_diag -> %s\n', out);
function s = ternary_pf(b)
if b, s = 'PASS'; else, s = 'FAIL'; end
end
