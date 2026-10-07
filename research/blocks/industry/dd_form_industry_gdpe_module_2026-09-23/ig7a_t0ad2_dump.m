% ig7a_t0ad2_dump -- DIAGNOSIS ONLY. As ig7a_t0cd_dump.m, but the record (A, all switches 0) against case D2 (au_absfix = 1, the 11 readers on actual levels).
% (au_qnmfix) and case D (au_absfix), each re-calibrated as ig7a_t0b_diag does; every endogenous variable's response at Q20/Q100/Q200,
% ranked by |D - C| at Q200. Positive-valued variables in 100*log, others in levels.
assert(isfile(fullfile(pwd, 'ig7a.mod')), 'CWD must be auspac/model with ig7a.mod');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'ig7a_t0ad2_dump.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('ig7a', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
ip = @(n) find(strcmp(M_.param_names, n), 1); P0 = M_.params; en = cellstr(M_.endo_names);
RESP = cell(1, 2);
for cs = 1:2   % 1 = A (record), 2 = D2
    Pv = P0; Pv(ip('au_qnmfix')) = 0; Pv(ip('au_absfix')) = double(cs == 2);
    yup = rd('YUP'); nadd = rd('NADD'); mup = rd('MUP');
    for it = 0:14
        M_.params = Pv;
        setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', yup)); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', nadd)); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', mup));
        [initB, innov0B, exonB, lastB] = auspac_baseline(T);
        if cs == 2 && it == 0, Pv(ip('au_s0')) = initB{'AU_P_STAR_L'}.data(end); M_.params = Pv; [initB, innov0B, exonB, lastB] = auspac_baseline(T); end
        s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
        yg = s0{'AU_Y_GAP'}(rs).data; ug = s0{'AU_U_GAP'}(rs).data; mg = s0{'AU_YHAT_NM_DEM'}(rs).data;
        if abs(100*yg(end)) < 0.005 && abs(ug(end)) < 0.005 && abs(100*mg(end)) < 0.005, break, end
        yup = yup - yg(end); nadd = nadd + 1.5*ug(end)/100; mup = mup + mg(end)/Pv(ip('au_w_qn_nm'));
    end
    X1 = innov0B.data; j = find(strcmp(exonB, 'AU_PITAR_DEV'), 1); X1(:, j) = X1(:, j) + 0.25;
    s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
    R = nan(numel(en), 3); lg = false(numel(en), 1);
    for k = 1:numel(en)
        if ~ismember(en{k}, s0.name), continue, end
        a = s0{en{k}}(rs).data; b = s1{en{k}}(rs).data;
        if all(a > 0) && all(b > 0), R(k, :) = 100*(log(b([20 100 200])) - log(a([20 100 200])))'; lg(k) = true;
        else, R(k, :) = (b([20 100 200]) - a([20 100 200]))'; end
    end
    RESP{cs} = R; fprintf(fid, 'case %s: %d passes, YUP %+.6f\n', char('A' + 3*(cs - 1)), it, yup);
end
d = abs(RESP{2}(:, 3) - RESP{1}(:, 3)); d(isnan(d)) = -1; [~, o] = sort(d, 'descend');
fprintf(fid, '\nLR4 response (s1 - s0), [L] = 100*log. Ranked by |D2 - A| at Q200.\n%-28s %10s %10s %10s | %10s %10s %10s\n', 'variable', 'A Q20', 'A Q100', 'A Q200', 'D Q20', 'D Q100', 'D Q200');
for k = o(1:60)'
    fprintf(fid, '%-28s %+10.4f %+10.4f %+10.4f | %+10.4f %+10.4f %+10.4f\n', [en{k} ifl(lg(k))], RESP{1}(k, :), RESP{2}(k, :));
end
fprintf(fid, 'DUMP DONE\n');
function s = ifl(b)
if b, s = ' [L]'; else, s = ''; end
end
