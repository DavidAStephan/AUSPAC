function sp_ld3_gaps(out, R)
% sp_ld3_gaps -- ROW SP.LD3 Tier 0 (PREREG_SP_LD3.md): every price law's EC gap at the launch and its launch inflation jump, on the record's R0 baseline.
% Token 'SP_LD3 GAPS: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
if nargin < 2, R = '/Users/davidstephan/Documents/AUSPAC/auspac'; end
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('SP_LD3 GAPS | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pn = cellstr(M_.param_names); Pv = @(n) M_.params(strcmp(pn, n));
T = 12; [initB, innov0B, ~, lastB] = auspac_baseline(T); s = auspac_simul_bw(initB, T, innov0B);
v = @(n) s{n}(lastB).data;   % the launch quarter (history)
L = {'business inv deflator', 'AU_PI_IB', 'au_b_ecm_pib', v('AU_P_IB_STAR_L') - Pv('au_pib_wq')*v('AU_P_STAR_L') - v('AU_P_IB_L');
     'dwelling deflator', 'AU_PI_IH', 'au_b_ecm_pih', v('AU_P_IH_STAR_L') - Pv('au_pih_wq')*v('AU_P_STAR_L') - v('AU_P_IH_L');
     'export deflator', 'AU_PI_X', 'au_b_ecm_px', v('AU_P_X_STAR_L') - v('AU_P_STAR_L') - v('AU_P_X_L');
     'fuel import price', 'AU_PI_M_E', 'au_pme_ecm', v('AU_P_M_E_STAR_L') - v('AU_P_STAR_L') - v('AU_P_M_E_L');
     'non-fuel import price (rebased, SP.LD2a)', 'AU_PI_M_NE', 'au_pmne_ecm', v('AU_P_M_NE_STAR_L') - v('AU_P_STAR_L') - v('AU_P_M_NE_L');
     'CPI energy', 'AU_PI_AU_EN', 'au_en_ecm', v('AU_P_EN_STAR_L') - v('AU_P_STAR_L')*(1 - Pv('au_en_omega')) - v('AU_P_EN_L');
     'CPI food', 'AU_PI_AU_FOOD', 'au_food_ecm', v('AU_P_FOOD_STAR_L') - v('AU_P_STAR_L') - v('AU_P_FOOD_L');
     'consumption deflator', 'AU_PI_C', 'au_b_ecm_pc', v('AU_P_QNM_L')*(1 - Pv('au_pc_omega')) + v('AU_P_M_L')*Pv('au_pc_omega') - v('AU_P_C_L') - v('AU_P_STAR_L')*(1 - Pv('au_pc_omega')) - Pv('au_pc_lvl0')};
p('launch %s | gap G in log points (x100 units of the _L levels); push = ecm*G in %%/q; inflation %%/q: last 4 history quarters | first 4 projected\n', char(lastB));
p('%-40s %8s %9s %9s | %s | %s | %s\n', 'law', 'ecm', 'G', 'push', 'hist Q-3..Q0', 'proj Q1..Q4', 'jump');
rs = (lastB-3):(lastB+4);
for k = 1:size(L, 1)
    ec = Pv(L{k, 3}); G = L{k, 4}; pi = s{L{k, 2}}(rs).data; jump = max(abs(pi(5:6) - mean(pi(1:4))));
    flag = ''; if abs(ec*G) >= 0.5 && jump >= 1, flag = '  <-- CANDIDATE'; end
    p('%-40s %8.4f %+9.2f %+9.3f | %s | %s | %+.2f%s\n', L{k, 1}, ec, G, ec*G, sprintf(' %+6.2f', pi(1:4)), sprintf(' %+6.2f', pi(5:8)), jump, flag);
end
p('SP_LD3 GAPS: DONE\n');
end
