% ig7a_t0_diag -- ROW IG7a Tier 0 (ROW_IG7A_SPEC.md), DIAGNOSIS ONLY, never scoreable. R0, T = 200. CWD = auspac/model with the scratch
% ig7a.mod from make_ig7a_t0_scratch.py. v = 0 is the CONTROL (the model of record on the dbase of record). v = 1 is IG7a on a PATCHED dbase
% (IG7a-D: AU_PADJ_C time-varying so the consumption deflator is the ABS HFCE IPD on history; AU_HH_DIR = AU_COE/(IPD/100); AU_WB_L netted by
% AU_NSTAR_L + AU_PROD_LAB and re-centred at launch as consumption.m does; AU_WT_H_REAL_GAP = AU_WB_L + the PAYG leg). The dbase of record is
% backed up first and restored by onCleanup, with its md5 re-checked. Bars P1-P5 are the spec's, pre-registered before this ran.
assert(isfile(fullfile(pwd, 'ig7a.mod')), 'ig7a_t0_diag: CWD must be auspac/model with ig7a.mod');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
addpath(fullfile(fileparts(root), 'data'));   % get_series
global M_ options_ %#ok<NUSED>
T = 200; here = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23');
out = fullfile(here, 'evidence', 'ig7a_t0.txt'); fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dbf = fullfile(root, 'data', 'dbase_updated.mat'); bak = [tempname '_dbase_updated.mat']; copyfile(dbf, bak);
md5 = @(f) strtrim(evalc(sprintf('system(''md5 -q "%s"'');', f)));
m0 = md5(dbf); c2 = onCleanup(@() restore_db(bak, dbf, m0, md5));
dynare('ig7a', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
ip = @(n) find(strcmp(M_.param_names, n), 1); P0 = M_.params;
fprintf(fid, 'ig7a_t0_diag | %s | scratch ig7a | R0 | T=%d | dbase md5 %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, m0);
Q = [1 2 4 8 12 16 20 40 100 200]; verdict = {};
for v = [0 1]
    Pv = P0; Pv(ip('au_ig7_on')) = v;
    if v == 1   % ---- IG7a-D / -1 / -2: patch the history (law = history), then re-set the launch constant as consumption.m does
        db = dseries(dbf); g = @(n) db{n}.data; dq = db.dates;
        [d, x] = get_series('A2303940R'); key = year(d)*4 + quarter(d) - 1;
        dk = zeros(db.nobs, 1); for t = 1:db.nobs, s = char(dq(t)); dk(t) = str2double(s(1:4))*4 + str2double(s(end)) - 1; end
        ipd = nan(db.nobs, 1); [tf, loc] = ismember(dk, key); ipd(tf) = x(loc(tf));
        pcl = g('AU_P_C_L'); psl = g('AU_P_STAR_L');
        padj = 100*log(ipd/100) - pcl - psl; f1 = find(isfinite(padj), 1); f2 = find(isfinite(padj), 1, 'last');
        padj(1:f1-1) = padj(f1); padj(f2+1:end) = padj(f2);
        hh = g('AU_COE')./(ipd/100);
        lawhh = hh - g('AU_COE')./exp((pcl + psl + padj)/100); kh = isfinite(lawhh);
        wbraw = log(hh) - g('AU_NSTAR_L') - g('AU_PROD_LAB'); wbl = wbraw(find(isfinite(wbraw), 1, 'last')); wb = wbraw - wbl;
        payg = [NaN; g('AU_TAU_PAYG_GAP')]; payg = payg(1:end-1);
        wth = wb + Pv(ip('au_alpha_wth_payg'))*payg;
        px = g('AU_WT_H_REAL_GAP'); o = isfinite(wth) & isfinite(px);
        db{'AU_PADJ_C'} = dseries(padj, dq(1), 'AU_PADJ_C'); db{'AU_HH_DIR'} = dseries(hh, dq(1), 'AU_HH_DIR');
        db{'AU_WB_L'} = dseries(wb, dq(1), 'AU_WB_L'); db{'AU_WT_H_REAL_GAP'} = dseries(wth, dq(1), 'AU_WT_H_REAL_GAP');
        db{'AU_EN_C'} = dseries(g('AU_HH_COR').*exp((pcl + psl + padj)/100), dq(1), 'AU_EN_C');   % reporting layer, law = history
        db.save(fullfile(root, 'data', 'dbase_updated'), 'mat');
        Pv(ip('au_wb_l_launch')) = wbl;
        p1 = max(abs(lawhh(kh)));
        fprintf(fid, '\nPATCH: PADJ_C %s..%s finite (held outside), range %+.3f..%+.3f; au_wb_l_launch %+.6f (record %+.6f)\n', char(dq(f1)), char(dq(f2)), min(padj), max(padj), wbl, P0(ip('au_wb_l_launch')));
        fprintf(fid, 'P1 law = history: max |AU_HH_DIR - COE/exp(P_C/100)| over %d q = %.3e ; AU_WB_L and AU_WT_H built by their laws (res 0 by construction)\n', sum(kh), p1);
        fprintf(fid, '   history corr(flow, proxy) %.3f; sd flow %.4f vs proxy %.4f; flow launch-12q mean %+.4f vs proxy %+.4f\n', corr(wth(o), px(o)), std(wth(o)), std(px(o)), mean(wth(find(o, 12, 'last'))), mean(px(find(o, 12, 'last'))));
        verdict{end+1} = sprintf('P1 %s (%.2e)', pf(p1 < 1e-10), p1);
    end
    yup = rd('YUP'); nadd = rd('NADD'); mup = rd('MUP');
    for it = 0:14
        M_.params = Pv;
        setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', yup)); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', nadd)); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', mup));
        [initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
        g0 = @(x) s0{x}(rs).data; yg = g0('AU_Y_GAP'); ug = g0('AU_U_GAP'); mg = g0('AU_YHAT_NM_DEM');
        if abs(100*yg(end)) < 0.005 && abs(ug(end)) < 0.005 && abs(100*mg(end)) < 0.005, break, end
        if v == 0 && it == 0, fprintf(fid, '  control: the record''s stamped scalars leave terminal Y %+.4f %% u %+.4f NMdem %+.4f %% -- iterating\n', 100*yg(end), ug(end), 100*mg(end)); end
        yup = yup - yg(end); nadd = nadd + 1.5*ug(end)/100; mup = mup + mg(end)/Pv(ip('au_w_qn_nm'));
    end
    closed = abs(100*yg(end)) < 0.005 && abs(ug(end)) < 0.005 && abs(100*mg(end)) < 0.005;
    fprintf(fid, '\n===== %s: scalars YUP %+.6f NADD %+.6f MUP %+.6f (%d passes, closed %d); terminal Y gap %+.4f %%, u-gap %+.4f pp, NMdem %+.4f %%\n', ...
            string(ifelse(v, 'IG7a FLOW (consumption deflator)', 'CONTROL (record)')), yup, nadd, mup, it, closed, 100*yg(end), ug(end), 100*mg(end));
    inf = 4*g0('AU_PI_AU'); [mx, iq] = max(abs(ug(1:40)));
    lib = log(s0{'AU_IB'}.data) - s0{'AU_YSTAR_L'}.data; nL = lastB - s0.dates(1) + 1; lib = 100*(lib - lib(nL)); lib = lib(nL+1:nL+T); [mib, qib] = min(lib(1:12));
    fprintf(fid, 'no-shock: inflation ann Q1/Q2/Q4/Q5/Q6/Q8 %s | u-gap peak |%.4f| @Q%d | IB-vs-potential worst Q1-Q12 %+.3f %% @Q%d\n', sprintf('%.2f ', inf([1 2 4 5 6 8])), mx, iq, mib, qib);
    w = g0('AU_WT_H_REAL_GAP'); wbp = g0('AU_WB_L'); dwb = diff(wbp(20:200));
    fprintf(fid, '          WT_H %% Q1/Q4/Q20/Q100/Q200 %+.4f %+.4f %+.4f %+.4f %+.4f | mean diff(AU_WB_L) Q21-Q200 %+.3e\n', 100*w([1 4 20 100 200]), mean(dwb));
    p2 = closed && all(abs(inf(4:8) - 2.5) <= 0.5); p3 = abs(100*w(200)) < 0.5 && abs(100*(w(200) - w(100))) < 0.1; p5 = abs(mean(dwb)) < 1e-4;
    ARM = {'monetary 100 bp', {'res_AU_I_GAP', 'res_bs_i_gap'}, 0.25, 'temp'; 'LR2 efficiency +1 %', {'AU_EFF_L'}, 0.01, 'perm'; ...
           'LR1 population +1 %', {'AU_POP_L', 'AU_NSUP_L', 'AU_LSUP_L'}, 0.01, 'perm'; 'LR4 inflation target +1 pp', {'AU_PITAR_DEV'}, 0.25, 'perm'};
    p4 = true;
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
        if a > 1, wd = dd('AU_WT_H_REAL_GAP', 100); p4 = p4 && abs(wd(200)) < 0.05; end
    end
    if v == 1, verdict = [verdict, {sprintf('P2 %s', pf(p2)), sprintf('P3 %s', pf(p3)), sprintf('P4 %s', pf(p4)), sprintf('P5 %s', pf(p5))}]; %#ok<AGROW>
    else, fprintf(fid, '  (control, not barred: P2 %s P3 %s P4 %s P5 %s)\n', pf(p2), pf(p3), pf(p4), pf(p5)); end
end
fprintf(fid, '\nIG7a-T0 VERDICT (flow variant): %s\n', strjoin(verdict, ' | '));
fprintf(fid, 'IG7a-T0 DIAG: DONE\n'); fprintf('ig7a_t0_diag -> %s\n', out);

function r = ifelse(c, a, b)
if c, r = a; else, r = b; end
end
function r = pf(b)
if b, r = 'PASS'; else, r = 'FAIL'; end
end
function restore_db(bak, dbf, m0, md5)
copyfile(bak, dbf); m1 = md5(dbf);
if ~strcmp(m0, m1), error('ig7a_t0_diag: dbase_updated.mat NOT restored (md5 %s vs %s) -- backup at %s', m1, m0, bak); end
fprintf('ig7a_t0_diag: dbase_updated.mat restored (md5 %s)\n', m1);
end
