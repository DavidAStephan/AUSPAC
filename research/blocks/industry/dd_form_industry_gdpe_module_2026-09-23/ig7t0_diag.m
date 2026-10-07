% ig7t0_diag -- ROW IG7-T0, DIAGNOSIS ONLY, never scoreable. R0, T = 200. CWD = auspac/model; scratch ig7a.mod from make_ig7t0_scratch.py.
% Two variants on ONE compiled scratch: au_ig7_on = 0 (the ported labour-income PROXY = the model of record, the CONTROL) and = 1 (the FLOW:
% the real wage bill against its trend). The flow variant's launch constant makes its launch-window mean equal the proxy's, and the three
% steady-state scalars are re-calibrated for it (ig3t0_diag.m's loop). Measured: no-shock path; monetary 100 bp; LR1 population, LR2
% efficiency, LR4 inflation target (the flow must be neutral: a price-level shift moves COE and P together).
assert(isfile(fullfile(pwd, 'ig7a.mod')), 'ig7t0_diag: CWD must be auspac/model with ig7a.mod');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'ig7t0_ig7a.txt');
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid));
dynare('ig7a', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
ip = @(n) find(strcmp(M_.param_names, n), 1); P0 = M_.params;
fprintf(fid, 'ig7t0_diag | %s | scratch ig7a | R0 | T=%d\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T);
Q = [1 2 4 8 12 16 20 40 100 200];
for v = [0 1]
    yup = rd('YUP'); nadd = rd('NADD'); mup = rd('MUP');
    Pv = P0; Pv(ip('au_ig7_on')) = v;
    if v == 1   % the launch constant: the flow's launch-window mean = the proxy's
        M_.params = Pv; setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', yup)); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', nadd)); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', mup));
        [iB, ~, ~, lB] = auspac_baseline(T); nB = lB - iB.dates(1) + 1; h = @(x) iB{x}.data(1:nB);
        payg = [NaN; h('AU_TAU_PAYG_GAP')]; payg = payg(1:end-1);
        fl = h('AU_RW_L') + h('AU_N_LEVEL') + Pv(ip('au_alpha_wth_payg'))*payg;   % IG7a-p: the PRODUCT-wage bill gap
        px = h('AU_WT_H_REAL_GAP'); d = fl - px; k = find(isfinite(d), 12, 'last');
        Pv(ip('au_wt_flow_c')) = mean(d(k));
        fprintf(fid, '\nFLOW launch constant au_wt_flow_c = %+.6f; history corr(flow, proxy) over the common sample = %.3f; sd flow %.4f vs proxy %.4f\n', ...
                Pv(ip('au_wt_flow_c')), corr(fl(isfinite(d)), px(isfinite(d))), std(fl(isfinite(d)) - mean(fl(isfinite(d)))), std(px(isfinite(d))));
    end
    for it = 0:14
        M_.params = Pv;
        setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', yup)); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', nadd)); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', mup));
        [initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
        g = @(x) s0{x}(rs).data; yg = g('AU_Y_GAP'); ug = g('AU_U_GAP'); mg = g('AU_YHAT_NM_DEM');
        if v == 0 || (abs(100*yg(end)) < 0.005 && abs(ug(end)) < 0.005 && abs(100*mg(end)) < 0.005), break, end
        yup = yup - yg(end); nadd = nadd + 1.5*ug(end)/100; mup = mup + mg(end)/Pv(ip('au_w_qn_nm'));
    end
    fprintf(fid, '\n===== %s (au_ig7_on = %d): scalars YUP %+.6f NADD %+.6f MUP %+.6f (%d passes); terminal Y gap %+.4f %%, u-gap %+.4f pp\n', ...
            string(ifelse(v, 'FLOW', 'PROXY (control = record)')), v, yup, nadd, mup, it, 100*yg(end), ug(end));
    [mx, iq] = max(abs(ug(1:40)));
    fprintf(fid, 'no-shock: max |u-gap| Q1-Q40 %.4f @Q%d\n', mx, iq);
    w = g('AU_WT_H_REAL_GAP'); fprintf(fid, '          WT_H gap %% Q1/Q4/Q20/Q100/Q200 %+.4f %+.4f %+.4f %+.4f %+.4f\n', 100*w([1 4 20 100 200]));
    ARM = {'monetary 100 bp', {'res_AU_I_GAP', 'res_bs_i_gap'}, 0.25, 'temp'; 'LR2 efficiency +1 %', {'AU_EFF_L'}, 0.01, 'perm'; ...
           'LR1 population +1 %', {'AU_POP_L', 'AU_NSUP_L', 'AU_LSUP_L'}, 0.01, 'perm'; 'LR4 inflation target +1 pp', {'AU_PITAR_DEV'}, 0.25, 'perm'};
    for a = 1:size(ARM, 1)
        X1 = innov0B.data;
        for e = 1:numel(ARM{a, 2}), j = find(strcmp(exonB, ARM{a, 2}{e}), 1); assert(~isempty(j), '%s', ARM{a, 2}{e});
            if strcmp(ARM{a, 4}, 'temp'), X1(1, j) = X1(1, j) + ARM{a, 3}; else, X1(:, j) = X1(:, j) + ARM{a, 3}; end, end
        s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
        dl = @(x) 100*(log(s1{x}(rs).data) - log(s0{x}(rs).data)); dd = @(x, k) k*(s1{x}(rs).data - s0{x}(rs).data);
        fprintf(fid, '  ARM %-26s q:', ARM{a, 1}); fprintf(fid, ' %8s', "Q" + string(Q)); fprintf(fid, '\n');
        R = {'GDP %', dl('AU_YER'); 'cons %', dl('AU_HH_COR'); 'u-gap pp', dd('AU_U_GAP', 1); 'WT_H gap %', dd('AU_WT_H_REAL_GAP', 100); 'rate pp ann', dd('AU_I_AU', 4)};
        for r = 1:size(R, 1), fprintf(fid, '    %-10s', R{r, 1}); fprintf(fid, ' %+8.4f', R{r, 2}(Q)); fprintf(fid, '\n'); end
        cc = dl('AU_HH_COR'); [~, qc] = max(abs(cc(1:40))); fprintf(fid, '    consumption extremum %+.4f %% @Q%d\n', cc(qc), qc);
    end
end
fprintf(fid, '\nIG7-T0 DIAG: DONE\n'); fprintf('ig7t0_diag -> %s\n', out);

function r = ifelse(c, a, b)
if c, r = a; else, r = b; end
end
