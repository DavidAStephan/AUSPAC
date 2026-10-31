function bc2u_tail(R, out)
% bc2u_tail -- row BC2.U Tier 0: do the LR3 capital tails die with the horizon? R0, T = 500, the two arms whose rows the screen failed; the terminal-relevant quarters. No model change. Token 'BC2U TAIL: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ oo_ %#ok<GVMIS,NUSED>
cd(fullfile(R,'model')); addpath(R); addpath(fullfile(R,'parity')); addpath(fullfile(R,'probes'));
fid = fopen(out,'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
T = 500; [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
s0 = auspac_simul_bw(initB, T, innov0B); q = [100 150 200 240 300 350 400 450 500];
for a = {{'eps_i +100bp', {'res_AU_I_GAP','res_bs_i_gap'}, 0.25}, {'eps_pibar_au +1pp', {'res_AU_PIBAR'}, 0.25}}
   X = innov0B.data; for e = a{1}{2}, j = find(strcmp(exonB,e{1}),1); X(1,j) = X(1,j) + a{1}{3}; end
   s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
   p('\n== %s\n%-12s %s\n', a{1}{1}, 'q', sprintf(' %8d', q));
   for v = {'AU_K','AU_KH','AU_KB_NM','AU_HH_COR','AU_YER','AU_G'}
      d = 100*(log(s1{v{1}}(rs).data) - log(s0{v{1}}(rs).data)); p('%-12s %s\n', v{1}, sprintf(' %+8.4f', d(q)));
   end
   d = 100*(s1{'AU_PH_GAP'}(rs).data - s0{'AU_PH_GAP'}(rs).data); p('%-12s %s\n', 'PH_GAP', sprintf(' %+8.4f', d(q)));
   d = 100*(s1{'AU_RENT_L'}(rs).data - s0{'AU_RENT_L'}(rs).data); p('%-12s %s\n', 'RENT_L', sprintf(' %+8.4f', d(q)));
end
p('\nBC2U TAIL: DONE\n');
end
