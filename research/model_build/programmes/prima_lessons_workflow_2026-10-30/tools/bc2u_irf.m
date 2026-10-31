function bc2u_irf(R, out, variant)
% bc2u_irf -- row BC2.U Tier 0 diagnostic, R0: IRF paths to Q200 for the arms the screen moved. R = an auspac dir (live or clone). variant:
% 'asbuilt', or 'lag1' = the 1-lag law's own T0 estimates by parameter switch (these parameters are outside pac_params). Token 'BC2U IRF: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ oo_ %#ok<GVMIS,NUSED>
cd(fullfile(R,'model')); addpath(R); addpath(fullfile(R,'parity')); addpath(fullfile(R,'probes'));
fid = fopen(out,'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pn = cellstr(M_.param_names); ix = @(n) find(strcmp(pn,n),1);
if strcmp(variant,'lag1')
   M_.params(ix('au_rho_ph')) = 0.5277; M_.params(ix('au_rho_ph2')) = 0; M_.params(ix('au_rho_ph3')) = 0;   % evidence/bc2u_row/t0.txt (D), 1 lag, full sample
   M_.params(ix('au_alpha_ph_r')) = -0.2091; M_.params(ix('au_alpha_ph_hd')) = 0.5246; M_.params(ix('au_lambda_ph')) = 0.0228;
end
[~, sha] = system('git hash-object consumption_joint.mod'); p('BC2U IRF %s | joint %s | %s\n', variant, strtrim(sha), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
T = 200; [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
s0 = auspac_simul_bw(initB, T, innov0B); g0 = @(v) s0{v}(rs).data;
q = [1 2 4 6 8 12 16 20 24 32 40 60 80 100 150 200];
ARMS = {'eps_i +100bp', {'res_AU_I_GAP','res_bs_i_gap'}, 0.25; 'eps_g +1%GDP', {'res_AU_G'}, 0.043804861; 'eps_pibar_au +1pp', {'res_AU_PIBAR'}, 0.25};
VL = {'PH_GAP %', 'AU_PH_GAP', 'lv100'; 'DLN_PH %/q', 'AU_DLN_PH', 'lv100'; 'WEALTH %', 'AU_WEALTH_GAP', 'lv100'; 'cons %', 'AU_HH_COR', 'log'; 'dwell %', 'AU_IH', 'log'; 'GDP %', 'AU_YER', 'log'; 'u gap pp', 'AU_U_GAP', 'lv'; 'mortgage pp/q', 'AU_I_LH', 'lv'; 'PIBAR pp/q', 'AU_PIBAR', 'lv'; 'cash gap pp/q', 'AU_I_GAP', 'lv'; 'K %', 'AU_K', 'log'};
if ~isempty(ix('au_uc_ss')), VL = [VL; {'uc pp', 'AU_UC_H', 'lv100'; 'PH_EQ %', 'AU_PH_EQ', 'lv100'; 'real rent %', 'AU_RENT_L', 'lv100'}]; end
for a = 1:size(ARMS,1)
   X = innov0B.data; for e = ARMS{a,2}, j = find(strcmp(exonB,e{1}),1); X(1,j) = X(1,j) + ARMS{a,3}; end
   s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB)); g1 = @(v) s1{v}(rs).data;
   p('\n== %s\n%-14s %s\n', ARMS{a,1}, 'q', sprintf(' %7d', q));
   for i = 1:size(VL,1)
      v = VL{i,2}; switch VL{i,3}, case 'log', d = 100*(log(g1(v)) - log(g0(v))); case 'lv', d = g1(v) - g0(v); case 'lv100', d = 100*(g1(v) - g0(v)); end
      p('%-14s %s\n', VL{i,1}, sprintf(' %+7.3f', d(q)));
   end
end
p('\nBC2U IRF: DONE\n');
end
