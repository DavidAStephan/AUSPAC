function hours_leg_screen(out)
% hours_leg_screen -- DIAGNOSTIC, no model change (R378 v2 killed at D5: R0 unemployment FALLS after +100 bp). R0, T = 200, the class table's
% eps_i, eps_g and eps_s arms on the LIVE build, with the hours host's level leg on the non-mining demand gap (au_l_ygap_sr, ported -0.0396) at
% its value and at 0. au_l_ygap_sr is NOT in the PAC polynomial (pac_params), so a parameter switch leaves h and the GN correction valid.
% Also prints the leg's own cumulated contribution to log market hours (x100) on the live value. Token 'HOURS LEG SCREEN: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('HOURS LEG SCREEN (R0, diagnostic) | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pn = cellstr(M_.param_names); ix = @(n) find(strcmp(pn, n), 1); P0 = M_.params; v0 = P0(ix('au_l_ygap_sr'));
p('host: EC %.4f, L1 %.4f, dy %.4f, ygap_sr %.4f\n', P0(ix('au_ecm_pac_l')), P0(ix('au_l_pac_L1')), P0(ix('au_l_dy')), v0);
ARMS = {'eps_i (+100 bp)', {'res_AU_I_GAP', 'res_bs_i_gap'}, 0.25; 'eps_g (gov spending +1% GDP)', {'res_AU_G'}, 0.043804861; ...
        'eps_s (10% appreciation)', {'res_AU_S_GAP', 'res_bs_s_gap'}, -9.9058254};
T = 200; q = [1 2 3 4 5 6 8 10 12 14 16 18 20 24 28 32 40];
for vv = [v0 0]
    M_.params = P0; M_.params(ix('au_l_ygap_sr')) = vv;
    p('\n======== au_l_ygap_sr = %+.4f ========\n%-30s %s\n', vv, 'quarter', sprintf(' %6d', q));
    [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
    s0 = auspac_simul_bw(initB, T, innov0B); g0 = @(v) s0{v}(rs).data;
    for a = 1:size(ARMS, 1)
        X = innov0B.data; for e = ARMS{a, 2}, j = find(strcmp(exonB, e{1}), 1); X(1, j) = X(1, j) + ARMS{a, 3}; end
        s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB)); g1 = @(v) s1{v}(rs).data;
        d = @(v) g1(v) - g0(v); dl = @(v) 100*(log(g1(v)) - log(g0(v)));
        p('%s\n', ARMS{a, 1});
        x = d('AU_U_GAP'); p('  %-28s %s\n', 'unemployment gap pp', sprintf(' %+6.3f', x(q)));
        x = 100*d('AU_Y_GAP'); p('  %-28s %s\n', 'output gap pp', sprintf(' %+6.3f', x(q)));
        x = dl('AU_L_MKT'); p('  %-28s %s\n', 'market hours %', sprintf(' %+6.3f', x(q)));
        x = dl('AU_N_MKT'); p('  %-28s %s\n', 'market heads %', sprintf(' %+6.3f', x(q)));
        if vv == v0
            x = cumsum(100*vv*d('AU_YHAT_NM_DEM')); p('  %-28s %s\n', 'cum. ygap_sr leg x100', sprintf(' %+6.3f', x(q)));
        end
    end
end
M_.params = P0; p('\nHOURS LEG SCREEN: DONE\n');
end
