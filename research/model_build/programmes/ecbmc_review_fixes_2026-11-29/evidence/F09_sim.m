% F09_sim -- review 2026-11-29 F09: R0, on the joint in THIS tree (CWD = auspac/model of the Tier D workspace). The class arm eps_tot_perm
% (res_AU_PCOM_BAR and res_AU_PCOM_STEP +0.1 at Q1: commodity prices +10 % for ever): deviations from the no-shock path of the fuel, import-price
% and CPI chain, plus the launch value of the energy import price's error-correction gap. Diagnostic, not scoreable. Token 'F09 SIM: DONE'.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'F09_sim: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; tag = getenv('F09_TAG');
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
evalc('[init, innov0, exon, last] = auspac_baseline(T);'); rs = (last+1):(last+T);
s0 = auspac_simul_bw(init, T, innov0, [2 9 0]);
ix = cellfun(@(n) find(strcmp(exon, n)), {'res_AU_PCOM_BAR','res_AU_PCOM_STEP'});
X1 = innov0.data; X1(1, ix) = X1(1, ix) + 0.1;
s1 = auspac_simul_bw(init, T, dseries(X1, last+1, exon), [2 9 0]);
gapf = @(s, r) s.AU_P_M_E_STAR_L(r).data - s.AU_P_STAR_L(r).data - s.AU_P_M_E_L(r).data;
g0 = gapf(s0, [rs(1)-1, rs]);
fprintf('F09 SIM | joint %s | T=%d | energy import EC gap STAR - P_STAR - L on the NO-SHOCK path: launch (last history quarter) %+.6f | Q1 %+.4f Q8 %+.4f Q40 %+.4f Q200 %+.4f\n', tag, T, g0(1), g0(2), g0(9), g0(41), g0(201));
d = @(n) s1.(n)(rs).data - s0.(n)(rs).data;
V = {'PCOM_L x100', 100*d('AU_PCOM_L'); 'OIL_USD_L', d('AU_P_OIL_USD_L'); 'FUEL_USD_L', d('AU_P_FUEL_USD_L'); 'S_GAP+S_BAR', d('AU_S_GAP') + d('AU_S_BAR'); ...
     'FUEL_AUD_L', d('AU_P_FUEL_AUD_L'); 'PI_M_E %/q', d('AU_PI_M_E'); 'P_M_E level', d('AU_P_M_E_L') + d('AU_P_STAR_L'); 'M_E EC gap', gapf(s1, rs) - gapf(s0, rs); ...
     'PI_M_NE %/q', d('AU_PI_M_NE'); 'PI_M %/q', d('AU_PI_M'); 'P_M level', d('AU_P_M_L') + d('AU_P_STAR_L'); ...
     'PI_AU_EN %/q', d('AU_PI_AU_EN'); 'PI_AU %/q', d('AU_PI_AU'); 'CPI level', cumsum(d('AU_PI_AU')); 'I_GAP', d('AU_I_GAP'); 'Y_GAP x100', 100*d('AU_Y_GAP')};
Q = [1 2 3 4 6 8 12 20 40 80 200];
fprintf('F09 SIM %-4s %-12s', tag, 'eps_tot_perm'); hq = compose('Q%d', Q); fprintf(' %9s', hq{:}); fprintf('\n');
for k = 1:size(V, 1), fprintf('F09 SIM %-4s %-12s', tag, V{k, 1}); fprintf(' %+9.4f', V{k, 2}(Q)); fprintf('\n'); end
pa = d('AU_PI_AU'); yy = filter(ones(1, 4), 1, pa); [~, q] = max(abs(yy(1:40)));
fprintf('F09 SIM %s | CPI year-ended peak %+.4f pp @Q%d | CPI quarterly Q1 %+.4f | import price (all) Q1 %+.4f %%/q, level Q4 %+.4f Q20 %+.4f | energy import price level Q1 %+.4f Q4 %+.4f Q20 %+.4f\n', ...
    tag, yy(q), q, pa(1), V{10, 2}(1), V{11, 2}(4), V{11, 2}(20), V{7, 2}(1), V{7, 2}(4), V{7, 2}(20));
fprintf('F09 SIM: DONE\n');
