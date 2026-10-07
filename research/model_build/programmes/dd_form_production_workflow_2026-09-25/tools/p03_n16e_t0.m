% p03_n16e_t0 -- ROW P0.3 (= N1.6e) Tier 0, R0, T = 200, CWD auspac/model. The record (population extrapolated at au_g_pop,
% auspac_baseline.m:837-848) against the CONTROL (AU_POP_L held flat at its launch value, the pre-N1.6e projection), on the no-shock
% path. Calibration READ from parity/rebase_calibration.txt and closed on the record as ig7c_built_diag.m does; the control reuses it.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'p03_n16e_t0: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'model_build/programmes/dd_form_production_workflow_2026-09-25', 'evidence', 'p03_n16e_t0.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
ip = @(n) find(strcmp(M_.param_names, n), 1); P0 = M_.params;
fprintf(fid, 'p03_n16e_t0 | %s | R0 | T=%d | model %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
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
fprintf(fid, 'calibration: YUP %+.6f NADD %+.6f MUP %+.6f (%d passes, closed %d); stamped YUP %+.6f NADD %+.6f\n', yup, nadd, mup, it, closed, rd('YUP'), rd('NADD'));
% CONTROL: AU_POP_L flat at its launch value (N1.6e off)
jp = find(strcmp(exonB, 'AU_POP_L'), 1); assert(~isempty(jp), 'AU_POP_L not exogenous');
X1 = innov0B.data; X1(:, jp) = X1(1, jp) - (X1(2, jp) - X1(1, jp)); % back out the launch level: record = launch + g*(1:T)
X1(:, jp) = X1(1, jp);  % flat
g_rec = mean(diff(innov0B.data(:, jp)));
s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
g1 = @(x) s1{x}(rs).data;
Q = [1 4 8 20 40 100 200];
fprintf(fid, 'record projection growth of AU_POP_L %.6f /q (au_g_pop/100 = %.6f); control 0\n', g_rec, P0(ip('au_g_pop'))/100);
fprintf(fid, '\nno-shock at Q%s\n', sprintf(' %9d', Q));
V = {'AU_HD_GAP', 100; 'AU_PH_GAP', 100; 'AU_Y_GAP', 100; 'AU_U_GAP', 1};
for v = 1:size(V, 1)
    a = V{v, 2}*g0(V{v, 1}); b = V{v, 2}*g1(V{v, 1});
    fprintf(fid, '  %-10s record  %s\n', V{v, 1}, sprintf(' %+9.4f', a(Q)));
    fprintf(fid, '  %-10s control %s\n', V{v, 1}, sprintf(' %+9.4f', b(Q)));
end
ih0 = g0('AU_IH'); ih1 = g1('AU_IH'); d = 100*(log(ih0) - log(ih1));
fprintf(fid, '  AU_IH record vs control, %% %s\n', sprintf(' %+9.4f', d(Q)));
hd = 100*g0('AU_HD_GAP'); ph = 100*g0('AU_PH_GAP'); hdc = 100*g1('AU_HD_GAP'); phc = 100*g1('AU_PH_GAP');
p1 = abs(hd(200)) < 0.05 && abs(hd(200)) < abs(hdc(200)); p2 = abs(ph(200)) < abs(phc(200));
fprintf(fid, '\nP0.3 T0 VERDICT: B1 (record AU_HD_GAP at Q200 inside 0.05 %% and below the control) %s | B2 (record house-price gap at Q200 below the control) %s\n', tf(p1), tf(p2));
fprintf(fid, 'P0.3 T0: DONE\n'); fprintf('p03_n16e_t0 -> %s\n', out);
function s = tf(b)
if b, s = 'PASS'; else, s = 'FAIL'; end
end
