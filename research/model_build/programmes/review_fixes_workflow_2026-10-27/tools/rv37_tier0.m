function rv37_tier0(out)
% rv37_tier0 -- PROGRAMME RV row RV3.7 Tier 0 (WORKFLOW_REVIEW_FIXES.md §5 RV3.7; review §3.1 #6/#7/#9): refresh the numbers disclosures
% 15 and 16 quote, on the record. R0, T = 200, the class table's own arms (class_table_report.txt ARM lines): eps_s = res_AU_S_GAP and
% res_bs_s_gap at Q1, impulse -9.9058254 (the 10 % appreciation); eps_g = res_AU_G at Q1, impulse 0.043804861. Prints the unemployment
% path, its two lobes, and the unemployment split (sp_dy4_cp.m's identity: market hours, hours per worker, other heads = non-market,
% mining and farm, trend heads, participation).
% CONTROL C0: the u path at the class table's AUSPAC quarter reproduces its R0 cells (eps_s +0.3494, eps_g -0.3567, both auspac-q9) to 2e-3;
% if not, nothing is read. Token 'RV37 TIER0: DONE' (or 'RV37 TIER0: CONTROL FAILED').
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac';
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('RV37 TIER0 (R0) | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
T = 200;
ARMS = {'eps_s', {'res_AU_S_GAP', 'res_bs_s_gap'}, -9.9058254, 9, +0.3494; ...   % the class table's R0 value sits at its auspac-q (q9), not the
        'eps_g', {'res_AU_G'}, 0.043804861, 9, -0.3567};                                % comparator's cert-q -- attempt 1 read cert-q (Q6/Q5) and its C0 failed on that, not on the model
[initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
s0 = auspac_simul_bw(initB, T, innov0B); g0 = @(v) s0{v}(rs).data;
ok = true;
for a = 1:size(ARMS, 1)
    X = innov0B.data;
    for e = ARMS{a, 2}, j = find(strcmp(exonB, e{1}), 1); assert(~isempty(j), 'rv37: %s not exogenous', e{1}); X(1, j) = X(1, j) + ARMS{a, 3}; end
    s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB)); g1 = @(v) s1{v}(rs).data;
    du = g1('AU_U_GAP') - g0('AU_U_GAP');
    c0 = abs(du(ARMS{a, 4}) - ARMS{a, 5}) < 2e-3; ok = ok && c0;
    p('\n=== %s (impulse %.7g) ===\nC0: u @Q%d %+.4f vs class table %+.4f -> %s\n', ARMS{a, 1}, ARMS{a, 3}, ARMS{a, 4}, du(ARMS{a, 4}), ARMS{a, 5}, string(c0));
    p('u pp Q1..Q24 %s\n', sprintf(' %+.3f', du(1:24)));
    s1g = sign(du(find(abs(du(1:12)) == max(abs(du(1:12))), 1)));
    [m1, i1] = max(s1g*du(1:12)); [m2, i2] = max(-s1g*du(i1:40)); i2 = i2 + i1 - 1;
    p('first lobe %+.3f pp @Q%d; opposite lobe %+.3f pp @Q%d; ratio %.2f\n', s1g*m1, i1, -s1g*m2, i2, m2/m1);
    ub = g0('AU_UBAR_EFF')/100; N0 = g0('AU_N'); kk = -(1 - ub)*100;
    sM = g0('AU_N_MKT')./N0; sK = g0('AU_N_NMK')./N0; sMi = g0('AU_N_M')./N0; sA = g0('AU_N_AG')./N0;
    xL = 100*(log(g1('AU_L_MKT')) - log(g0('AU_L_MKT'))); xH = g1('AU_H_GAP') - g0('AU_H_GAP');
    xT = (g1('AU_HRS_TR_L') - g0('AU_HRS_TR_L')) + (g1('AU_HMKT_REL_L') - g0('AU_HMKT_REL_L'));
    xK = 100*(log(g1('AU_N_NMK')) - log(g0('AU_N_NMK'))); xMi = 100*(log(g1('AU_N_M')) - log(g0('AU_N_M'))); xA = 100*(log(g1('AU_N_AG')) - log(g0('AU_N_AG')));
    xS = g1('AU_NSTAR_L') - g0('AU_NSTAR_L'); xP = g1('AU_LFP_GAP') - g0('AU_LFP_GAP');
    U = [kk.*sM.*xL/100, kk.*sM.*(-xH), kk.*sM.*(-xT), kk.*sK.*xK/100, kk.*(sMi.*xMi + sA.*xA)/100, kk.*(-xS), kk.*(-0.5*xP)];
    nm = {'mkt_hours', 'hours_per_w', 'mkt_other', 'nonmkt_heads', 'mining_farm', 'trend_heads', 'particip'};
    qq = 1:8; p('unemployment split (pp), Q1..Q8\n%-13s', 'du'); p(' %+8.4f', du(qq)); p('\n');
    for i = 1:numel(nm), p('%-13s', nm{i}); p(' %+8.4f', U(qq, i)); p('\n'); end
    p('%-13s', 'market (1-3)'); p(' %+8.4f', sum(U(qq, 1:3), 2)); p('\n');
    p('%-13s', 'residual'); p(' %+8.4f', du(qq) - sum(U(qq, :), 2)); p('\n');
end
if ok, p('\nRV37 TIER0: DONE\n'); else, p('\nRV37 TIER0: CONTROL FAILED -- the arms do not reproduce the class table; nothing is read\n'); end
end
