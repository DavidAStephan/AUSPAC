% totattr -- attribution of MCE eps_tot_perm/gdp_pct +0.966 (fin-OFF, L91A) -> +1.103 (Form-A, L92A). Same harness (7.5(i)), FIN on vs off.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath'))); addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity')); addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
global M_
bj = fullfile(root,'model','build_joint_mce.m'); src0 = fileread(bj);
for finOn = [true false]
  s = regexprep(src0, 'FIN_DEFAULT = (true|false);', sprintf('FIN_DEFAULT = %s;', mat2str(finOn)), 'once'); fh=fopen(bj,'w'); fwrite(fh,s); fclose(fh); clear build_joint_mce
  cd(fullfile(root,'model')); T = 200;
  S0 = pf_exhibit_setup(T);
  b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul; [oo0, d0] = pf_solve_auspac(T, S0.a, b0);
  a = S0.a; a.ishk = find(strcmp(S0.xnames,'res_AU_PCOM_BAR')); a.shock = 0.1; a.shape = [1; zeros(T-1,1)];
  b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul; [oo1, d1] = pf_solve_auspac(T, a, b1);
  ix = @(n) find(strcmp(M_.endo_names,n),1); m = S0.mlP; q = [4 8 20 40 80 120 160 200];
  dv = @(n) oo1.endo_simul(ix(n), m+(1:T)) - oo0.endo_simul(ix(n), m+(1:T));
  dl = @(n) 100*(log(oo1.endo_simul(ix(n), m+(1:T))) - log(oo0.endo_simul(ix(n), m+(1:T))));
  fprintf('TOTATTR fin=%d relres0 %.2e relres1 %.2e nleadfp %d\n  Q            %s\n', finOn, d0.relres, d1.relres, d1.nleadfp, mat2str(q));
  prs = {'GDP log%%', dl('AU_YER'); 'IB_NM log%%', dl('AU_IB_NM'); 'IB log%%', dl('AU_IB'); 'KB_NM log%%', dl('AU_KB_NM'); 'I_GAP ann', 4*dv('AU_I_GAP'); 'I10Y ann', 4*dv('AU_I10Y_GAP'); 'U_GAP pp', dv('AU_U_GAP'); 'HH_COR log%%', dl('AU_HH_COR'); 'PV_I_UIP', dv('AU_PV_I_UIP'); 'S_GAP', dv('AU_S_GAP')};
  for r = 1:size(prs,1), x = prs{r,2}; fprintf(['  %-12s ' repmat('%+9.4f ',1,numel(q)) '\n'], sprintf(prs{r,1}), x(q)); end
end
fh=fopen(bj,'w'); fwrite(fh,src0); fclose(fh);
fprintf('TOTATTR DONE (build_joint_mce restored: %d)\n', strcmp(fileread(bj), src0));
