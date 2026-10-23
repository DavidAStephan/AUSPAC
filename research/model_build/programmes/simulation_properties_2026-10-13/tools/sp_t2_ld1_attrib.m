% sp_t2_ld1_attrib -- ROW SP.T2 (PREREG_SP_T2.md; RULING R319): §1.-639's LD1 attribution probe re-run VERBATIM on today's record, with two changes
% only: (1) the simulations go through auspac_simul_bw (R180, the production backward route) instead of a bare simul_backward_model; (2) the report
% is written to evidence/sp_t2/. Everything below the next line is research/model_build/programmes/nonlinear_scope_2026-09-26/ld1_attrib_probe.m.
% ld1_attrib_probe -- workstream 4 of PROMPT_NEXT_SESSION.md: attribute LD1's permanent output gap
% (register §1.-636: a permanent +10 % commodity-trend shock leaves AU_Y_GAP ≈ +0.14 pp in all regimes).
% Replaces ld1_t0_probe.m's two unusable decompositions, R0 ONLY, NO model change:
%   (e1) its signed Sato-Vartia log-mean was NaN whenever a component changed sign;
%   (e2) its K-leg sub-split closed only to 3.4e-7 and its negative control could not fire.
% Here every split is EXACT BY ALGEBRA, not by weighting convention:
%   (A) demand:  dlog YER = sum_i sgn_i*(E1_i - E0_i) / L(Y0,Y1), L = the logarithmic mean of the two
%       POSITIVE totals (never of a component), so a sign change in a component is harmless.
%   (B) supply:  the same formula over GDP(P) = Q_NM + Q_M + Q_NMK + Q_DW + Q_AG + TLS + SD (model.inc:20).
%   (C) potential: Shapley over ELS vs K (two players, exact), then a Shapley over K's three stocks
%       KB_NM / KB_M (= KB - KB_NM) / KH evaluated THROUGH the CES (six orderings, exact).
%   (D) the question: Y_GAP dev = [mining VA contribution - mining-capital potential leg]
%                                + [everything else]  (exact: the two brackets sum to dev(Y_GAP)).
%       With the mining output gap AU_QM_GAP printed, so "mining at capacity" is read, not assumed.
%
% ⚠ CWD = auspac/model, called BY NAME:
%   matlab -batch "addpath('<dynare>/matlab'); addpath('<this dir>'); ld1_attrib_probe"

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ld1_attrib_probe: CWD must be auspac/model');
root = fileparts(pwd);
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'blocks'));
global M_ options_
outdir = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'evidence', 'sp_t2');
out = fullfile(outdir, 'sp_t2_ld1_attrib_report.txt');
fid = fopen(out, 'w'); c1f = onCleanup(@() fclose(fid));
frep = @(varargin) fprintf(fid, varargin{:});
frep('ld1_attrib_probe (workstream 4) | %s | CWD=%s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), pwd);
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[~, sha] = system('git hash-object consumption_joint.mod'); frep('consumption_joint.mod %s\n', strtrim(sha));
pv = @(n) M_.params(find(strcmp(M_.param_names, n), 1));

T = 400; pshk = log(1.10);
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
s0 = auspac_simul_bw(initB, T, innov0B);
ii = find(strcmp(exonB, 'res_AU_PCOM_BAR'), 1); assert(~isempty(ii), 'res_AU_PCOM_BAR not exogenous');
X1 = innov0B.data; X1(1, ii) = X1(1, ii) + pshk;
s1 = auspac_simul_bw(initB, T, dseries(X1, lastB + 1, exonB));
rs = (lastB+1):(lastB+T);
g0 = @(nm) s0.(nm)(rs).data; g1 = @(nm) s1.(nm)(rs).data;
frep('SHOCK res_AU_PCOM_BAR = log(1.10) at Q1, R0, T=%d\n', T);
Q = [20 50 100 200 300 400];
lmean = @(a, b) (a - b) ./ (log(a) - log(b));    % logarithmic mean of POSITIVE totals

% ---- K0: reproduce §1.-636's long-run Y_GAP and u (R0 at Q400: Y_GAP +0.148 pp, u -0.0747 pp)
dYG = 100*(g1('AU_Y_GAP') - g0('AU_Y_GAP')); dU = g1('AU_U_GAP') - g0('AU_U_GAP');
frep('K0: dev Y_GAP @Q400 = %+.4f pp (§1.-636: +0.148), dev U_GAP @Q400 = %+.4f pp (§1.-636: -0.0747)\n', dYG(400), dU(400));
% SP.T2 (PREREG_SP_T2.md K0): the §1.-636 values above are HISTORICAL and printed only; the control is today's LR report's LD1 R0 cell, +0.339 @Q200.
k0 = abs(dYG(200) - 0.339) < 0.005;
frep('K0 (SP.T2): dev Y_GAP @Q200 = %+.4f pp against the LR report''s LD1 R0 +0.339 (tol 0.005) : %s\n', dYG(200), string(k0)); assert(k0, 'sp_t2 K0 FAILED -- STOP');

% ================================================================= (A) DEMAND
ecomp = {'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_X_RES','AU_X_NR','AU_M','AU_G','AU_IG','AU_IV_L','AU_REST_DEM','res_AU_YER','AU_C_RDEV'};
esgn  = [1 1 1 1 1 1 -1 1 1 1 1 1 1];
[cA, clA, ncA] = exact_split(ecomp, esgn, g0, g1, 'AU_YER', lmean);
frep('\n(A) DEMAND: dlog YER = sum sgn*(E1-E0)/L(YER0,YER1)  [consumption_joint.mod:3159, AU_X = X_NR + X_RES :2733]\n');
frep('   closure (levels and split): %.3e : %s | NEG CONTROL (control-period shares x dlog|E|): %.3e FIRES=%s\n', ...
     clA, string(clA < 1e-10), ncA, string(ncA > 1e-6));
assert(clA < 1e-10, '(A) closure failed');
print_split(fid, Q, ecomp, cA, 100*(log(g1('AU_YER')) - log(g0('AU_YER'))));

% ================================================================= (B) SUPPLY
scomp = {'AU_Q_NM','AU_Q_M','AU_Q_NMK','AU_Q_DW','AU_Q_AG','AU_TLS','AU_SD'};
[cB, clB, ncB] = exact_split(scomp, ones(1,7), g0, g1, 'AU_YER', lmean);
frep('\n(B) SUPPLY: GDP(P) = Q_NM + Q_M + Q_NMK + Q_DW + Q_AG + TLS + SD  [model.inc:20]\n');
frep('   closure: %.3e : %s | NEG CONTROL: %.3e FIRES=%s\n', clB, string(clB < 1e-8), ncB, string(ncB > 1e-6));
assert(clB < 1e-8, '(B) closure failed');
print_split(fid, Q, scomp, cB, 100*(log(g1('AU_YER')) - log(g0('AU_YER'))));
frep('   mining output gap dev AU_QM_GAP (x100):'); qg = 100*(g1('AU_QM_GAP') - g0('AU_QM_GAP'));
for q = Q, frep(' Q%d %+.4f;', q, qg(q)); end; frep('\n');
frep('   mining capacity dev 100*d(AU_QNM_CYC):'); qc = 100*(g1('AU_QNM_CYC') - g0('AU_QNM_CYC'));
for q = Q, frep(' Q%d %+.4f;', q, qc(q)); end; frep('\n');

% ================================================================= (C) POTENTIAL
sig = pv('au_ces_sigma'); alp = pv('au_ces_alpha'); gml = pv('au_ces_gamma_l');
ces = @(E, lk) E + gml + sig/(sig-1)*log(alp*exp((sig-1)/sig*(lk - E)) + 1 - alp);
E0 = g0('AU_ELS_L'); E1 = g1('AU_ELS_L');
Kp0 = [g0('AU_KB_NM'), g0('AU_KB') - g0('AU_KB_NM'), g0('AU_KH')];
Kp1 = [g1('AU_KB_NM'), g1('AU_KB') - g1('AU_KB_NM'), g1('AU_KH')];
cc = max(abs([ces(E0, log(sum(Kp0,2))) - g0('AU_YSTAR_L'); ces(E1, log(sum(Kp1,2))) - g1('AU_YSTAR_L')]));
frep('\n(C) POTENTIAL: AU_YSTAR_L CES [consumption_joint.mod:2979], K = KB + KH [:2970], KB_M = KB - KB_NM\n');
frep('   CES reconstruction closure: %.3e : %s\n', cc, string(cc < 1e-10)); assert(cc < 1e-10, '(C) CES closure failed');
% 4-player exact Shapley: ELS, KB_NM, KB_M, KH, evaluated through the CES
players = 4; perms_ = perms(1:players); phi = zeros(T, players);
for p = 1:size(perms_,1)
    on = false(1, players);
    for j = perms_(p,:)
        vb = eval_ces(on, E0, E1, Kp0, Kp1, ces); on(j) = true;
        va = eval_ces(on, E0, E1, Kp0, Kp1, ces);
        phi(:, j) = phi(:, j) + (va - vb);
    end
end
phi = phi / size(perms_,1);
dYS = g1('AU_YSTAR_L') - g0('AU_YSTAR_L');
clC = max(abs(sum(phi,2) - dYS));
% NEGATIVE CONTROL: the same Shapley with KH left OUT of K (the error the (e2) draft could not detect)
phib = zeros(T, 3);
for p = perms(1:3)'
    on = false(1,3);
    for j = p'
        vb = eval_ces([on false], E0, E1, Kp0, Kp1, ces); on(j) = true;   % 4th flag (KH) never switched on
        va = eval_ces([on false], E0, E1, Kp0, Kp1, ces);
        phib(:, j) = phib(:, j) + (va - vb);
    end
end
phib = phib / 6; ncC = max(abs(sum(phib,2) - dYS));
frep('   Shapley closure (ELS + KB_NM + KB_M + KH == dev YSTAR_L): %.3e : %s | NEG CONTROL (KH''s move dropped): %.3e FIRES=%s\n', ...
     clC, string(clC < 1e-12), ncC, string(ncC > 1e-6));
assert(clC < 1e-12, '(C) Shapley closure failed');
pnm = {'ELS','KB_NM','KB_M','KH'};
frep('   %-6s %10s', 'Q', 'dYSTAR'); frep(' %10s', pnm{:}); frep('\n');
for q = Q, frep('   Q%-5d %+10.5f', q, 100*dYS(q)); frep(' %+10.5f', 100*phi(q,:)); frep('\n'); end

% ================================================================= (D) THE QUESTION
iQM = strcmp(scomp, 'AU_Q_M');
mining = cB(:, iQM) - 100*phi(:, 3);
rest   = 100*(log(g1('AU_YER')) - log(g0('AU_YER'))) - sum(cB(:, iQM), 2) - 100*(dYS - phi(:, 3));
resYG  = 100*(g1('res_AU_Y_GAP') - g0('res_AU_Y_GAP'));
clD = max(abs(mining + rest + resYG - dYG));
frep('\n(D) dev Y_GAP = [mining VA contribution - KB_M potential leg] + [non-mining VA - (ELS+KB_NM+KH) legs]\n');
frep('   closure: %.3e : %s\n', clD, string(clD < 1e-8)); assert(clD < 1e-8, '(D) closure failed');
for q = Q
    frep('   Q%-4d dY_GAP %+8.4f = mining %+8.4f (Q_M %+8.4f - KB_M %+8.4f) + non-mining %+8.4f\n', ...
         q, dYG(q), mining(q), cB(q, iQM), 100*phi(q,3), rest(q));
end
frep('   READING: mining share of the Q400 gap = %.3f\n', mining(400)/dYG(400));
frep('     >= 0.5 and AU_QM_GAP ~ 0 -> mining output is capacity-determined but enters aggregate potential only\n');
frep('       through KB at the aggregate CES elasticity: C5 (MI7) class.\n');
frep('     <  0.5 -> non-mining demand sits above non-mining potential: N4.1 class (R108 disclosure stands).\n');
frep('\nld1_attrib_probe: DONE\n');
fprintf('ld1_attrib_probe -> %s\n', out);

% ================================================================= local functions
function [c, cl, nc] = exact_split(names, sg, g0, g1, tot, lmean)
Y0 = g0(tot); Y1 = g1(tot); L = lmean(Y1, Y0);
C0 = []; C1 = [];
for k = 1:numel(names), C0 = [C0, sg(k)*g0(names{k})]; C1 = [C1, sg(k)*g1(names{k})]; end %#ok<AGROW>
lev = max(abs([sum(C0,2) - Y0; sum(C1,2) - Y1]));
c = 100*(C1 - C0) ./ L;
dl = 100*(log(Y1) - log(Y0));
cl = max(lev, max(abs(sum(c,2) - dl)));
bad = 100*(C0 ./ Y0) .* (log(abs(C1)) - log(abs(C0)));
bad(~isfinite(bad)) = 0;
nc = max(abs(sum(bad,2) - dl));
end

function v = eval_ces(on, E0, E1, K0, K1, ces)
E = E0; if on(1), E = E1; end
K = K0;
for j = 2:numel(on), if on(j), K(:, j-1) = K1(:, j-1); end, end
v = ces(E, log(sum(K,2)));
end

function print_split(fid, Q, names, c, tot)
fprintf(fid, '   %-6s %9s', 'Q', 'total');
for k = 1:numel(names), fprintf(fid, ' %11s', strrep(names{k}, 'AU_', '')); end
fprintf(fid, '\n');
for q = Q
    fprintf(fid, '   Q%-5d %+9.4f', q, tot(q)); fprintf(fid, ' %+11.4f', c(q,:)); fprintf(fid, '\n');
end
end
