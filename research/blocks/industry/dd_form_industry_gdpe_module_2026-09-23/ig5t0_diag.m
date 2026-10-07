% ig5t0_diag -- ROW IG5-T0 (T0-b), DIAGNOSIS ONLY, never scoreable. R0, T = 200. CWD = auspac/model, scratch copies from make_ig5t0_scratch.py.
% ENV IG5T0_MOD = ig5c (control: the record with the exact u-gap) | ig5a (market host, aggregate-gap leg) | ig5b (market host, market-gap leg).
% Every variant: au_nsec = 0 (the exact u-gap); ig5a/ig5b: au_n_mkt_w = 1. The three steady-state scalars are RE-CALIBRATED (unconditional_close's
% PASS 1 rule, as ig3t0_diag.m). For ig5a/ig5b the market O-target's constant is the history mean of log N_MKT - log(N* - others) and the
% O-target / target / growth-lag HISTORIES are rewritten to the market objects, so the launch quarter reads the same object the law does.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ig5t0_diag: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
modn = getenv('IG5T0_MOD'); T = 200; mkt = ~strcmp(modn, 'ig5c');
out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', ['ig5t0_' modn '.txt']);
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid));
dynare(modn, 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
yup = rd('YUP'); nadd = rd('NADD'); mup = rd('MUP');
ip = @(n) find(strcmp(M_.param_names, n), 1);
M_.params(ip('au_nsec')) = 0;
if mkt, M_.params(ip('au_n_mkt_w')) = 1; end
fprintf(fid, 'ig5t0_diag | %s | model %s | T=%d | R0 | au_nsec 0 | au_n_mkt_w %g\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), modn, T, M_.params(ip('au_n_mkt_w')));
% ---- the market O-target constant, from history (same window rule as employment.m: 1995Q1 on, lagged N*)
if mkt
    setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', yup)); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', nadd)); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', mup));
    [initB, ~, ~, lastB] = auspac_baseline(T);
    [lm, sx] = mkt_objects(initB, lastB);
    k0 = max(1, dates('1995Q1') - initB.dates(1) + 1); k = find(isfinite(lm) & isfinite(sx)); k = k(k >= k0);
    M_.params(ip('au_emp_tar_mkt')) = mean(lm(k) - sx(k));
    fprintf(fid, 'au_emp_tar_mkt = %+.6f (history mean of log N_MKT - log(N* - N_M - N_NMK - N_AG)(-1), %d q); the aggregate constant was %+.6f\n', ...
            M_.params(ip('au_emp_tar_mkt')), numel(k), M_.params(ip('au_emp_tar_const')));
end
P0 = M_.params;
% ---- re-calibrate YUP / NADD / MUP
for it = 0:14
    M_.params = P0;
    setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', yup)); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', nadd)); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', mup));
    [initB, innov0B, exonB, lastB] = auspac_baseline(T);
    if mkt, initB = fix_history(initB, lastB, P0(ip('au_emp_tar_mkt'))); end
    s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
    g = @(v) s0{v}(rs).data; yg = g('AU_Y_GAP'); ug = g('AU_U_GAP'); mg = g('AU_YHAT_NM_DEM');
    fprintf(fid, '  it %2d YUP %+.8f NADD %+.8f MUP %+.8f | Y_GAP(T) %+.5f %% U_GAP(T) %+.5f pp mkt gap(T) x100 %+.5f\n', it, yup, nadd, mup, 100*yg(end), ug(end), 100*mg(end));
    if abs(100*yg(end)) < 0.005 && abs(ug(end)) < 0.005 && abs(100*mg(end)) < 0.005, break, end
    yup = yup - yg(end); nadd = nadd + 1.5*ug(end)/100; mup = mup + mg(end)/P0(ip('au_w_qn_nm'));
end
% ---- the no-shock path
Q = [1 2 3 4 5 6 8 10 12 16 20 40 100 200];
[mx, iq] = max(ug(1:40));
fprintf(fid, '\n--- NO-SHOCK (re-calibrated) --- u-gap max over Q1-Q40 %+.4f pp @Q%d\n%-14s', mx, iq, 'q'); fprintf(fid, ' %8s', "Q" + string(Q)); fprintf(fid, '\n');
N = g('AU_N'); NM = g('AU_N_MKT');
R = {'u-gap pp', ug; 'Y gap %', 100*yg; 'N_MKT/N %', 100*NM./N; 'N-N* %', 100*(log(N) - g('AU_NSTAR_L')); 'RW_L %', 100*g('AU_RW_L'); 'N_HAT %', 100*g('AU_N_HAT')};
for r = 1:size(R, 1), fprintf(fid, '%-14s', R{r, 1}); fprintf(fid, ' %+8.4f', R{r, 2}(Q)); fprintf(fid, '\n'); end
% ---- temporary arms
ARM = {'monetary 100 bp', {'res_AU_I_GAP', 'res_bs_i_gap'}, 0.25; 'non-market gap +1 %', {'res_AU_YHAT_NMK_GAP'}, 0.01; ...
       'farm gap +1 %', {'res_AU_YHAT_AG_GAP'}, 0.01; 'dwelling gap +1 %', {'res_AU_YHAT_DW_GAP'}, 0.01};
QB = [1 2 4 6 8 10 12 14 16 20 40];
for k = 1:size(ARM, 1)
    X1 = innov0B.data; for e = 1:numel(ARM{k, 2}), j = find(strcmp(exonB, ARM{k, 2}{e}), 1); X1(1, j) = X1(1, j) + ARM{k, 3}; end
    s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
    dl = @(v) 100*(log(s1{v}(rs).data) - log(s0{v}(rs).data)); du = s1{'AU_U_GAP'}(rs).data - ug; dy = dl('AU_YER');
    [~, qa] = max(abs(du(1:40)));
    [~, qy] = max(abs(dy(1:40)));
    fprintf(fid, '\n--- ARM %s --- u-gap extremum %+.4f pp @Q%d, GDP there %+.4f %%; GDP extremum %+.4f %% @Q%d\n%-10s', ARM{k, 1}, du(qa), qa, dy(qa), dy(qy), qy, 'q');
    fprintf(fid, ' %8s', "Q" + string(QB)); fprintf(fid, '\n');
    RR = {'GDP %', dy; 'u-gap pp', du; 'N %', dl('AU_N'); 'N_MKT %', dl('AU_N_MKT'); 'rate pp ann', 4*(s1{'AU_I_AU'}(rs).data - s0{'AU_I_AU'}(rs).data)};
    for r = 1:size(RR, 1), fprintf(fid, '%-10s', RR{r, 1}); fprintf(fid, ' %+8.4f', RR{r, 2}(QB)); fprintf(fid, '\n'); end
end
% ---- permanent arms: LR2 efficiency +1 %, LR1 population +1 %
PA = {'LR2 eps_eff_bar +1 %', {'AU_EFF_L'}; 'LR1 eps_pop_bar_B +1 %', {'AU_POP_L', 'AU_NSUP_L', 'AU_LSUP_L'}};
for k = 1:size(PA, 1)
    X1 = innov0B.data; for e = 1:numel(PA{k, 2}), j = find(strcmp(exonB, PA{k, 2}{e}), 1); X1(:, j) = X1(:, j) + 0.01; end
    s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
    dl = @(v) 100*(log(s1{v}(rs).data) - log(s0{v}(rs).data)); du = s1{'AU_U_GAP'}(rs).data - ug;
    fprintf(fid, '\n--- PERMANENT %s --- deviation at Q20 / Q100 / Q160 / Q200 (%% for levels)\n', PA{k, 1});
    for v = {'AU_YER', 'AU_N', 'AU_N_MKT', 'AU_N_NMK', 'AU_K'}, x = dl(v{1}); fprintf(fid, '  %-9s %+8.4f %+8.4f %+8.4f %+8.4f\n', v{1}, x([20 100 160 200])); end
    fprintf(fid, '  %-9s %+8.4f %+8.4f %+8.4f %+8.4f\n', 'u-gap pp', du([20 100 160 200]));
end
fprintf(fid, '\nIG5-T0 DIAG: DONE\n'); fprintf('ig5t0_diag -> %s\n', out);

function [lm, sx] = mkt_objects(db, lastB)
% log N_MKT(t) and log(N*(t-1) - N_M(t-1) - N_NMK(t-1) - N_AG(t-1)) on the history rows of db (1..lastB)
n = lastB - db.dates(1) + 1; v = @(nm) db{nm}.data(1:n);
lm = log(v('AU_N_MKT'));
oth = exp(v('AU_NSTAR_L')) - v('AU_N_M') - v('AU_N_NMK') - v('AU_N_AG');
sx = [NaN; log(oth(1:end-1))];
end

function db = fix_history(db, lastB, cst)
% the market host's HISTORY objects, residual-free (law = history for the scratch): AU_N_O, AU_N_TARGET, AU_DLN_N1..3 on AU_N_MKT
[~, sx] = mkt_objects(db, lastB); lastB = lastB - db.dates(1) + 1;
d = db.data; nm = db.name; c = @(x) find(strcmp(nm, x), 1);
o = cst + sx; hat = d(1:lastB, c('AU_N_HAT'));
d(1:lastB, c('AU_N_O')) = o; d(1:lastB, c('AU_N_TARGET')) = o + hat;
g = [NaN; diff(log(d(1:lastB, c('AU_N_MKT'))))];
d(1:lastB, c('AU_DLN_N1')) = [NaN; g(1:end-1)]; d(1:lastB, c('AU_DLN_N2')) = [NaN; NaN; g(1:end-2)]; d(1:lastB, c('AU_DLN_N3')) = [NaN; NaN; NaN; g(1:end-3)];
db = dseries(d, db.dates(1), nm);
end
