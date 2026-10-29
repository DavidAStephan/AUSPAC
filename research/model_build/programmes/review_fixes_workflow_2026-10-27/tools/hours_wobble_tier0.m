function hours_wobble_tier0(out)
% hours_wobble_tier0 -- DIAGNOSTIC, no model change (principal 2026-10-29: "the unemployment rate seems to wobble quite a lot around after a
% shock, investigate the total hours worked/avg hours/heads employment equations/identities"). R0, T = 200, the class table's eps_i, eps_g
% and eps_s arms. (1) the market-hours host's characteristic roots from the compiled speeds; (2) per arm, the unemployment path and its
% split (market hours, hours per worker, other heads, participation; sp_dy4_cp.m's identity) plus a wobble measure (sign changes of the
% u gap and the size of the first opposite lobe relative to the first); (3) counterfactual host speeds: the record, the hours host's own
% joint NLS (EC 0.091, momentum 0.241; disclosure 35) and the record EC with momentum 0.40. Token 'HOURS WOBBLE TIER0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('HOURS WOBBLE TIER0 (R0, diagnostic) | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pn = cellstr(M_.param_names); ix = @(n) find(strcmp(pn, n), 1); P0 = M_.params; Pv = @(n) M_.params(ix(n));
ec = Pv('au_ecm_pac_l'); a1 = Pv('au_l_pac_L1'); a2 = Pv('au_l_pac_L2'); a3 = Pv('au_l_pac_L3');
% host in levels, target held: L_t = (1+a1-ec) L_{t-1} + (a2-a1) L_{t-2} + (a3-a2) L_{t-3} - a3 L_{t-4} (L2/L3 legs read AU_DLN_L2 = dlog L(-2))
rt = roots([1, -(1 + a1 - ec), a1 - a2, a2 - a3, a3]);
p('\n(1) market-hours host: EC %.4f, momentum %.4f, L2 %.4f, L3 %.4f\n', ec, a1, a2, a3);
for k = 1:numel(rt), if abs(imag(rt(k))) > 1e-9, per = 2*pi/abs(angle(rt(k))); else, per = Inf; end
    p('    root %+.4f %+.4fi | modulus %.4f | period %.1f q\n', real(rt(k)), imag(rt(k)), abs(rt(k)), per); end
for cs = {[0.091 0.241], [ec 0.40]}
    e2 = cs{1}(1); m2 = cs{1}(2); r2 = roots([1, -(1 + m2 - e2), m2]);
    p('    counterfactual EC %.3f momentum %.3f (2nd order): roots %s | moduli %s\n', e2, m2, mat2str(r2.', 4), mat2str(abs(r2).', 4));
end
ARMS = {'eps_i (+100 bp)', {'res_AU_I_GAP', 'res_bs_i_gap'}, 0.25; 'eps_g (gov spending +1% GDP)', {'res_AU_G'}, 0.043804861; ...
        'eps_s (10% appreciation)', {'res_AU_S_GAP', 'res_bs_s_gap'}, -9.9058254};
SPEEDS = {'record', ec, a1; 'host own NLS (EC 0.091, mom 0.241)', 0.091, 0.241; 'record EC, momentum 0.40', ec, 0.40};
T = 200; q = [1 2 3 4 5 6 8 10 12 14 16 18 20 24 28 32 40];
for s = 1:size(SPEEDS, 1)
    M_.params = P0; M_.params(ix('au_ecm_pac_l')) = SPEEDS{s, 2}; M_.params(ix('au_l_pac_L1')) = SPEEDS{s, 3};
    p('\n======== (%d) host speeds: %s ========\n%-30s %s\n', s+1, SPEEDS{s, 1}, 'quarter', sprintf(' %6d', q));
    [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
    s0 = auspac_simul_bw(initB, T, innov0B); g0 = @(v) s0{v}(rs).data;
    for a = 1:size(ARMS, 1)
        X = innov0B.data; for e = ARMS{a, 2}, j = find(strcmp(exonB, e{1}), 1); X(1, j) = X(1, j) + ARMS{a, 3}; end
        s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB)); g1 = @(v) s1{v}(rs).data;
        d = @(v) g1(v) - g0(v); dl = @(v) 100*(log(g1(v)) - log(g0(v)));
        du = d('AU_U_GAP'); yg = 100*d('AU_Y_GAP');
        k0 = find(abs(du) > 0.1*max(abs(du(1:40))), 1); sg = sign(du(k0:40)); sg = sg(sg ~= 0); nsc = sum(diff(sg) ~= 0);
        [m1, i1] = max(sign(du(k0))*du(1:40)); opp = -sign(du(k0))*du(i1:60); [m2, i2] = max(opp);
        p('%s\n', ARMS{a, 1});
        p('  %-28s %s\n', 'unemployment gap pp', sprintf(' %+6.3f', du(q)));
        p('  %-28s %s\n', 'output gap pp', sprintf(' %+6.3f', yg(q)));
        if s == 1
            ub = g0('AU_UBAR_EFF')/100; N0 = g0('AU_N'); kk = -(1 - ub)*100;
            sM = g0('AU_N_MKT')./N0; sK = g0('AU_N_NMK')./N0; sMi = g0('AU_N_M')./N0; sA = g0('AU_N_AG')./N0;
            U = [kk.*sM.*dl('AU_L_MKT')/100, kk.*sM.*(-d('AU_H_GAP')), kk.*sM.*(-(d('AU_HRS_TR_L') + d('AU_HMKT_REL_L'))), ...
                 kk.*(sK.*dl('AU_N_NMK') + sMi.*dl('AU_N_M') + sA.*dl('AU_N_AG'))/100, kk.*(-d('AU_NSTAR_L')), kk.*(-0.5*d('AU_LFP_GAP'))];
            nm = {'from market hours', 'from hours per worker', 'from trend hours', 'from other heads', 'from trend heads', 'from participation'};
            for i = 1:numel(nm), p('  %-28s %s\n', nm{i}, sprintf(' %+6.3f', U(q, i))); end
            lm = dl('AU_L_MKT'); hg = 100*d('AU_H_GAP'); nh = dl('AU_N_MKT');
            p('  %-28s %s\n', 'market hours %', sprintf(' %+6.3f', lm(q)));
            p('  %-28s %s\n', 'hours per worker %', sprintf(' %+6.3f', hg(q)));
            p('  %-28s %s\n', 'market heads %', sprintf(' %+6.3f', nh(q)));
        end
        p('  wobble: %d sign changes in Q%d..Q40 | first lobe %+.3f @Q%d, opposite lobe %+.3f @Q%d (ratio %.2f)\n', nsc, k0, sign(du(k0))*m1, i1, -sign(du(k0))*m2, i1 + i2 - 1, m2/m1);
    end
end
M_.params = P0; p('\nHOURS WOBBLE TIER0: DONE\n');
end
