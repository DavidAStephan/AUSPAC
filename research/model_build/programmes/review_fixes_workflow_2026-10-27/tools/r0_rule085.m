function r0_rule085(out)
% r0_rule085 -- DIAGNOSTIC, no model change (principal 2026-10-29: "set it to 0.85 and see what happens, just test the R0 IRF to a cash
% rate shock"). The class table's eps_i arm (+100 bp annualised, res_AU_I_GAP and res_bs_i_gap += 0.25 at Q1), R0, T = 200, three rules:
% the record; au_taylor_rho = 0.85 alone; au_taylor_rho = 0.85 with the long-run responses held (pi and u coefficients x (1-0.85)/(1-rho0)).
% Prints the main IRF lines at Q1..Q40 (selected). Token 'R0 RULE085: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('R0 RULE085 (diagnostic) | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pn = cellstr(M_.param_names); ix = @(n) find(strcmp(pn, n), 1); P0 = M_.params;
r0 = P0(ix('au_taylor_rho')); pi0 = P0(ix('au_taylor_pi_r')); u0 = P0(ix('au_taylor_u_r'));
CASES = {'record', r0, pi0, u0; 'rho 0.85 alone', 0.85, pi0, u0; 'rho 0.85, long run held', 0.85, pi0*(0.15/(1-r0)), u0*(0.15/(1-r0))};
T = 200; q = [1 2 4 6 8 10 12 16 20 24 32 40];
for k = 1:size(CASES, 1)
    M_.params = P0; M_.params(ix('au_taylor_rho')) = CASES{k,2}; M_.params(ix('au_taylor_pi_r')) = CASES{k,3}; M_.params(ix('au_taylor_u_r')) = CASES{k,4};
    [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
    s0 = auspac_simul_bw(initB, T, innov0B); g0 = @(v) s0{v}(rs).data;
    X = innov0B.data; for e = {'res_AU_I_GAP', 'res_bs_i_gap'}, j = find(strcmp(exonB, e{1}), 1); X(1, j) = X(1, j) + 0.25; end
    s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB)); g1 = @(v) s1{v}(rs).data;
    d = @(v) g1(v) - g0(v); dl = @(v) 100*(log(g1(v)) - log(g0(v)));
    pcy = 100*(log(g1('AU_PQ')) - log(g0('AU_PQ'))); cpiyy = pcy - [zeros(4,1); pcy(1:end-4)];
    p('\n=== %s: rho %.4f, pi %.4f, u %.4f (long-run inflation response %.2f) ===\n', CASES{k,1}, CASES{k,2}, CASES{k,3}, CASES{k,4}, CASES{k,3}/(1-CASES{k,2}));
    p('%-28s %s\n', 'quarter', sprintf(' %7d', q));
    rows = {'policy rate pp ann', 4*d('AU_I_GAP'); 'GDP %', dl('AU_YER'); 'consumption %', dl('AU_HH_COR'); ...
            'business investment %', 100*(log(g1('AU_IB_NM') + g1('AU_IB_M')) - log(g0('AU_IB_NM') + g0('AU_IB_M'))); 'dwelling investment %', dl('AU_IH'); ...
            'exports %', dl('AU_X'); 'unemployment gap pp', d('AU_U_GAP'); 'CPI y/y pp (price level)', cpiyy; 'real exchange rate % (s gap)', d('AU_S_GAP'); ...
            '10-year rate pp ann', 4*d('AU_I10Y_GAP')};
    for i = 1:size(rows, 1), x = rows{i, 2}; p('%-28s %s\n', rows{i, 1}, sprintf(' %+7.3f', x(q))); end
    cc = dl('AU_HH_COR'); yy = dl('AU_YER'); uu = d('AU_U_GAP'); [cm, ic] = min(cc(1:120)); [ym, iy] = min(yy(1:120)); [um, iu] = max(uu(1:120));
    p('troughs/peaks: GDP %+.3f @Q%d | consumption %+.3f @Q%d | unemployment %+.3f @Q%d | consumption at Q60 %+.3f, Q100 %+.3f\n', ym, iy, cm, ic, um, iu, cc(60), cc(100));
end
M_.params = P0; p('\nR0 RULE085: DONE\n');
end
