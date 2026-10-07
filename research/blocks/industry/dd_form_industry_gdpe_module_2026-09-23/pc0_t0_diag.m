% pc0_t0_diag -- ROW PC0-prime Tier 0 on the BUILT model (ROW_PC0_SPEC.md bar B2), R0, T = 200, CWD auspac/model. Derived from
% ig7a_t0b_diag.m (same measurements, no switches). Re-calibrates YUP/NADD/MUP as that script does.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pc0_t0_diag: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'pc0_t0.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
ip = @(n) find(strcmp(M_.param_names, n), 1); P0 = M_.params;
db = dseries(fullfile(root, 'data', 'dbase_updated.mat')); psl = db{'AU_P_STAR_L'}.data;
fprintf(fid, 'pc0_t0_diag | %s | R0 | T=%d | history AU_P_STAR_L: first finite %+.3f, last finite %+.3f\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, psl(find(isfinite(psl), 1)), psl(find(isfinite(psl), 1, 'last')));
Q = [1 4 8 20 40 100 200];
for cs = 4   % the BUILT model (PC0-prime); case-4 report rows kept
    Pv = P0;
    yup = rd('YUP'); nadd = rd('NADD'); mup = rd('MUP');
    for it = 0:14
        M_.params = Pv;
        setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', yup)); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', nadd)); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', mup));
        [initB, innov0B, exonB, lastB] = auspac_baseline(T);
        s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
        g0 = @(x) s0{x}(rs).data; yg = g0('AU_Y_GAP'); ug = g0('AU_U_GAP'); mg = g0('AU_YHAT_NM_DEM');
        if abs(100*yg(end)) < 0.005 && abs(ug(end)) < 0.005 && abs(100*mg(end)) < 0.005, break, end
        yup = yup - yg(end); nadd = nadd + 1.5*ug(end)/100; mup = mup + mg(end)/Pv(ip('au_w_qn_nm'));
    end
    nL = lastB - s0.dates(1) + 1; L = @(x) s0{x}.data(nL);
    fprintf(fid, '\n===== CASE %s: scalars YUP %+.6f NADD %+.6f MUP %+.6f (%d passes); terminal Y %+.4f %% u %+.4f\n', 'PC0-prime BUILT', yup, nadd, mup, it, 100*yg(end), ug(end));
    flow = @(s, r) log(s{'AU_COE'}(r).data) - (s{'AU_P_C_L'}(r).data + s{'AU_P_STAR_L'}(r).data)/100 - s{'AU_NSTAR_L'}(r).data - s{'AU_PROD_LAB'}(r).data;
    fl0 = flow(s0, rs); flL = log(L('AU_COE')) - (L('AU_P_C_L') + L('AU_P_STAR_L'))/100 - L('AU_NSTAR_L') - L('AU_PROD_LAB');
    relc = @(s, r) s{'AU_P_C_L'}(r).data + s{'AU_P_STAR_L'}(r).data - 100*log(s{'AU_PQ_NM'}(r).data);
    relq = @(s, r) 100*log(s{'AU_PQ'}(r).data) - 100*log(s{'AU_PQ_NM'}(r).data);
    rc0 = relc(s0, rs); rq0 = relq(s0, rs); rcL = L('AU_P_C_L') + L('AU_P_STAR_L') - 100*log(L('AU_PQ_NM')); rqL = 100*log(L('AU_PQ')) - 100*log(L('AU_PQ_NM'));
    ps0 = g0('AU_P_STAR_L') - L('AU_P_STAR_L'); inf = 4*g0('AU_PI_AU'); [mx, iq] = max(abs(ug(1:40)));
    fprintf(fid, 'no-shock, change since launch at Q%s\n', sprintf(' %d', Q));
    fprintf(fid, '  P_STAR_L (pp)            %s\n', sprintf(' %+8.3f', ps0(Q)));
    fprintf(fid, '  P_C - P_QNM (%%)          %s\n', sprintf(' %+8.3f', rc0(Q) - rcL));
    fprintf(fid, '  CPI - P_QNM (%%)          %s\n', sprintf(' %+8.3f', rq0(Q) - rqL));
    fprintf(fid, '  IG7a flow (%%)            %s\n', sprintf(' %+8.3f', 100*(fl0(Q) - flL)));
    fprintf(fid, '  inflation ann Q1/Q2/Q4/Q5/Q6/Q8 %s | u-gap peak |%.4f| @Q%d\n', sprintf('%.2f ', inf([1 2 4 5 6 8])), mx, iq);
    ARM = {'monetary 100 bp', {'res_AU_I_GAP', 'res_bs_i_gap'}, 0.25, 'temp'; 'LR4 inflation target +1 pp', {'AU_PITAR_DEV'}, 0.25, 'perm'; ...
           'LR2 efficiency +1 %', {'AU_EFF_L'}, 0.01, 'perm'; 'LR1 population +1 %', {'AU_POP_L', 'AU_NSUP_L', 'AU_LSUP_L'}, 0.01, 'perm'};
    for a = 1:size(ARM, 1)
        X1 = innov0B.data;
        for e = 1:numel(ARM{a, 2}), j = find(strcmp(exonB, ARM{a, 2}{e}), 1);
            if strcmp(ARM{a, 4}, 'temp'), X1(1, j) = X1(1, j) + ARM{a, 3}; else, X1(:, j) = X1(:, j) + ARM{a, 3}; end, end
        s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
        dl = @(x) 100*(log(s1{x}(rs).data) - log(s0{x}(rs).data)); dd = @(x) s1{x}(rs).data - s0{x}(rs).data;
        fprintf(fid, '  ARM %-26s Q%s\n', ARM{a, 1}, sprintf(' %8d', Q));
        R = {'GDP %', dl('AU_YER'); 'cons %', dl('AU_HH_COR'); 'u-gap pp', dd('AU_U_GAP'); 'P_STAR_L pp', dd('AU_P_STAR_L'); ...
             'P_C-P_QNM %', relc(s1, rs) - rc0; 'CPI-P_QNM %', relq(s1, rs) - rq0; 'IG7a flow %', 100*(flow(s1, rs) - fl0); 'RP_K pp', dd('AU_RP_K'); 'RER (S_GAP+S_BAR)', dd('AU_S_GAP') + dd('AU_S_BAR'); 'I10Y_GAP', dd('AU_I10Y_GAP')};
        if cs == 4, for nv = {'AU_P_IH_L','AU_P_IB_L','AU_P_X_L','AU_P_M_NE_L','AU_P_M_E_L','AU_P_EN_L','AU_P_FOOD_L','AU_P_M_L'}, ar = @(s) s{nv{1}}(rs).data + s{'AU_P_STAR_L'}(rs).data - 100*log(s{'AU_PQ_NM'}(rs).data); R(end+1, :) = {[strrep(nv{1}, 'AU_', '') '+S-QNM'], ar(s1) - ar(s0)}; end, end %#ok<AGROW>
        for r = 1:size(R, 1), fprintf(fid, '    %-18s', R{r, 1}); fprintf(fid, ' %+8.4f', R{r, 2}(Q)); fprintf(fid, '\n'); end
        cc = dl('AU_HH_COR'); [~, qc] = max(abs(cc(1:40))); fprintf(fid, '    consumption extremum %+.4f %% @Q%d\n', cc(qc), qc);
    end
end
fprintf(fid, '\nPC0 T0 DIAG: DONE\n'); fprintf('pc0_t0_diag -> %s\n', out);
