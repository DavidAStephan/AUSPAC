% ig7a_t0b_diag -- ROW IG7a Tier 0b, DIAGNOSIS ONLY (never scoreable). R0, T = 200, CWD = auspac/model with the scratch ig7a.mod. The dbase of
% record, unpatched; au_ig7_on = 0 throughout. Question: are IG7a's P3/P4 failures the AU_PI_C level-EC's MIXED CONVENTION (AU_P_QNM_L is a raw
% cumulation, AU_P_C_L and AU_P_M_L are net of the anchor AU_P_STAR_L)? Case A = the record; case B = au_pcfix = 1 (the bracket reads
% AU_P_QNM_L - AU_P_STAR_L), with au_pc_lvl0 moved by -(1-omega)*AU_P_STAR_L(launch) so the LAUNCH-QUARTER gap is the record's (no launch pull
% added). Case C (env IG7A_T0B_CASES=3, file ig7a_t0c.txt) = au_qnmfix = 1: AU_P_QNM_L's projection law subtracts the AU_P_STAR_L increment, so
% every reader compares net-of-anchor levels (history untouched: the projection continues from the launch level). Reads the consumption-deflator flow from simulated series: log COE - (P_C_L + P_STAR_L)/100 - NSTAR - PROD_LAB (PADJ is a constant).
assert(isfile(fullfile(pwd, 'ig7a.mod')), 'ig7a_t0b_diag: CWD must be auspac/model with ig7a.mod');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'ig7a_t0b.txt');
if ~isempty(getenv('IG7A_T0B_CASES')), out = strrep(out, 'ig7a_t0b.txt', sprintf('ig7a_t0%s.txt', char('a' + str2double(getenv('IG7A_T0B_CASES')) - 1))); end
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('ig7a', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
ip = @(n) find(strcmp(M_.param_names, n), 1); P0 = M_.params;
db = dseries(fullfile(root, 'data', 'dbase_updated.mat')); psl = db{'AU_P_STAR_L'}.data;
fprintf(fid, 'ig7a_t0b_diag | %s | R0 | T=%d | history AU_P_STAR_L: first finite %+.3f, last finite %+.3f\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, psl(find(isfinite(psl), 1)), psl(find(isfinite(psl), 1, 'last')));
Q = [1 4 8 20 40 100 200];
CS = [1 2]; if ~isempty(getenv('IG7A_T0B_CASES')), CS = str2double(getenv('IG7A_T0B_CASES')); end
for cs = CS
    Pv = P0; Pv(ip('au_ig7_on')) = 0; Pv(ip('au_pcfix')) = double(cs == 2); Pv(ip('au_qnmfix')) = double(cs == 3); Pv(ip('au_absfix')) = double(cs == 4);
    yup = rd('YUP'); nadd = rd('NADD'); mup = rd('MUP');
    for it = 0:14
        M_.params = Pv;
        setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', yup)); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', nadd)); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', mup));
        [initB, innov0B, exonB, lastB] = auspac_baseline(T);
        if cs == 4 && it == 0, Pv(ip('au_s0')) = initB{'AU_P_STAR_L'}.data(end); M_.params = Pv; fprintf(fid, '\nCASE D: au_s0 = AU_P_STAR_L(launch) = %+.4f\n', Pv(ip('au_s0'))); [initB, innov0B, exonB, lastB] = auspac_baseline(T); end
        if cs == 2 && it == 0   % the launch-quarter gap preserved: lvl0 absorbs -(1-omega)*P_STAR_L(launch)
            pl = initB{'AU_P_STAR_L'}.data(end); Pv(ip('au_pc_lvl0')) = P0(ip('au_pc_lvl0')) - (1 - Pv(ip('au_pc_omega')))*pl; M_.params = Pv;
            fprintf(fid, '\nCASE B: AU_P_STAR_L(launch) = %+.4f -> au_pc_lvl0 %+.6f -> %+.6f\n', pl, P0(ip('au_pc_lvl0')), Pv(ip('au_pc_lvl0')));
            [initB, innov0B, exonB, lastB] = auspac_baseline(T);
        end
        s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
        g0 = @(x) s0{x}(rs).data; yg = g0('AU_Y_GAP'); ug = g0('AU_U_GAP'); mg = g0('AU_YHAT_NM_DEM');
        if abs(100*yg(end)) < 0.005 && abs(ug(end)) < 0.005 && abs(100*mg(end)) < 0.005, break, end
        yup = yup - yg(end); nadd = nadd + 1.5*ug(end)/100; mup = mup + mg(end)/Pv(ip('au_w_qn_nm'));
    end
    nL = lastB - s0.dates(1) + 1; L = @(x) s0{x}.data(nL);
    fprintf(fid, '\n===== CASE %s: scalars YUP %+.6f NADD %+.6f MUP %+.6f (%d passes); terminal Y %+.4f %% u %+.4f\n', char('A' + cs - 1), yup, nadd, mup, it, 100*yg(end), ug(end));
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
             'P_C-P_QNM %', relc(s1, rs) - rc0; 'CPI-P_QNM %', relq(s1, rs) - rq0; 'IG7a flow %', 100*(flow(s1, rs) - fl0); 'RP_K pp', dd('AU_RP_K'); 'RER (S_GAP+S_BAR)', dd('AU_S_GAP') + dd('AU_S_BAR')};
        if cs == 4, for nv = {'AU_P_IH_L','AU_P_IB_L','AU_P_X_L','AU_P_M_NE_L','AU_P_M_E_L','AU_P_EN_L','AU_P_FOOD_L','AU_P_M_L'}, ar = @(s) s{nv{1}}(rs).data + s{'AU_P_STAR_L'}(rs).data - 100*log(s{'AU_PQ_NM'}(rs).data); R(end+1, :) = {[strrep(nv{1}, 'AU_', '') '+S-QNM'], ar(s1) - ar(s0)}; end, end %#ok<AGROW>
        for r = 1:size(R, 1), fprintf(fid, '    %-18s', R{r, 1}); fprintf(fid, ' %+8.4f', R{r, 2}(Q)); fprintf(fid, '\n'); end
        cc = dl('AU_HH_COR'); [~, qc] = max(abs(cc(1:40))); fprintf(fid, '    consumption extremum %+.4f %% @Q%d\n', cc(qc), qc);
    end
end
fprintf(fid, '\nIG7a-T0b DIAG: DONE\n'); fprintf('ig7a_t0b_diag -> %s\n', out);
