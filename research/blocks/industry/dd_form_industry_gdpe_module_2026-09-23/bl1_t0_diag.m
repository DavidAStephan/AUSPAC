% bl1_t0_diag -- ROW BL1 Tier 0 (ROW_BL1_SPEC.md), R0, T = 200, CWD auspac/model, the model of record. Case 0 = the record (window-mean D),
% case 1 = AUSPAC_REBASE_LAUNCHQ=1 (launch-quarter D). Each re-calibrated (YUP/NADD/MUP loop). Bars Q1-Q3 scored; monetary cells reported.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')));
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'bl1b_t0.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
ip = @(n) find(strcmp(M_.param_names, n), 1); P0 = M_.params;
fprintf(fid, 'bl1_t0_diag | %s | R0 | T=%d\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T);
V = {'AU_YER','AU_IH','AU_IB','AU_HH_COR','AU_X','AU_M','AU_G','AU_Q_NM'};
for cs = 0:1
    setenv('AUSPAC_REBASE_TGTSHIFT', num2str(cs));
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
    nL = lastB - s0.dates(1) + 1;
    fprintf(fid, '\n===== CASE %d (%s): YUP %+.6f NADD %+.6f MUP %+.6f (%d passes, closed %d)\n', cs, string(ifelse(cs, 'target launch states shifted (BL1b)', 'record')), yup, nadd, mup, it, closed);
    fprintf(fid, '  %-10s %9s %9s %9s %9s %9s | Q1 - window mean\n', 'var', 'win mean', 'Q1', 'Q2', 'Q4', 'Q8');
    q1ok = true;
    for k = 1:numel(V)
        x = s0{V{k}}.data; gr = 100*diff(log(x));   % gr(i) = growth into quarter i+1
        wm = mean(gr(nL-12:nL-1)); p = gr(nL:nL+7);
        fprintf(fid, '  %-10s %+9.3f %+9.3f %+9.3f %+9.3f %+9.3f | %+7.3f\n', V{k}, wm, p(1), p(2), p(4), p(8), p(1) - wm);
        if any(strcmp(V{k}, {'AU_YER','AU_IH','AU_IB'})), q1ok = q1ok && abs(p(1) - wm) <= 1; end
    end
    inf = 4*g0('AU_PI_AU'); [mx, iq] = max(abs(ug(1:40)));
    fprintf(fid, '  inflation ann Q4/Q5/Q6/Q8 %s | u-gap peak |%.4f| @Q%d\n', sprintf('%.2f ', inf([4 5 6 8])), mx, iq);
    X1 = innov0B.data; for e = {'res_AU_I_GAP', 'res_bs_i_gap'}, j = find(strcmp(exonB, e{1}), 1); X1(1, j) = X1(1, j) + 0.25; end
    s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
    dl = @(x) 100*(log(s1{x}(rs).data) - log(s0{x}(rs).data));
    c = dl('AU_HH_COR'); y = dl('AU_YER'); [~, qc] = max(abs(c(1:40))); [~, qy] = max(abs(y(1:40)));
    fprintf(fid, '  monetary 100 bp: consumption %+.4f @Q%d, GDP %+.4f @Q%d\n', c(qc), qc, y(qy), qy);
    if cs == 0, ug0 = mx; end
    if cs == 1
        fprintf(fid, '\nBL1b T0 VERDICT: Q1 %s | Q2 %s | Q3 %s (peak %.4f vs record %.4f)\n', pf(q1ok), pf(closed && all(abs(inf(4:8) - 2.5) <= 0.5)), pf(mx <= ug0 + 0.1), mx, ug0);
    end
end
setenv('AUSPAC_REBASE_TGTSHIFT', '');
fprintf(fid, 'BL1 T0 DIAG: DONE\n');
function r = ifelse(c, a, b)
if c, r = a; else, r = b; end
end
function s = pf(b)
if b, s = 'PASS'; else, s = 'FAIL'; end
end
