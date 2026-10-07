% smoke102 -- scratch-clone smoke for ROW 10.2 + 10.2r on 7.5(i)+10.4: PF gates, then nominal/reference diagnostics, monetary exhibit, phase 2.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath'))); addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity')); addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
fprintf('SMOKE102 root = %s\n', root); t0 = tic;
try, cd(fullfile(root,'model')); pf_gates_auspac; catch ME, fprintf('PF GATES: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off')); end
fprintf('SMOKE102 after gates %.1f min\n', toc(t0)/60);
global M_
try
  mc = fileread(fullfile(root,'model','consumption_joint_mce.mod'));
  fprintf('SMOKE102 compiled: X_AU_UREF declared %d, au_pvu_live assigned %d, PV_U forward %d, anchor eq %d\n', ...
     ~isempty(regexp(mc,'^\s*X_AU_UREF\s*$','once','lineanchors')), contains(mc,'au_pvu_live = 1;'), contains(mc,'AU_PV_U(+1)'), contains(mc,'AU_PV_ANCHOR_U =  '));
  ix = @(n) find(strcmp(M_.endo_names,n),1); mlP = S.a.mlP;
  for pth = {'oo2T0', 'ooC', 'ooS', 'ooP'}
     if ~exist(pth{1},'var') && ~isfield(S, pth{1}), continue; end
     if isfield(S, pth{1}), O = S.(pth{1}); else, O = eval(pth{1}); end
     N = size(O.endo_simul,2) - mlP - 1;
     piC = O.endo_simul(ix('AU_PI_C'), mlP+(1:N)); dw = 100*diff(log(O.endo_simul(ix('AU_W'), mlP:mlP+N)));
     pvu = O.endo_simul(ix('AU_PV_U'), mlP+(1:N)); ug = O.endo_simul(ix('AU_U_GAP'), mlP+(1:N)); an = O.endo_simul(ix('AU_PV_ANCHOR_U'), mlP+(1:N));
     fprintf('SMOKE102 %-6s N=%d  max|AU_PI_C| %.4f  max dlogW %.4f %%/q  max|AU_PV_U| %.3e  max|anchor| %.3e  U_GAP Q1 %+.3f Q50 %+.3f QN %+.3f\n', ...
        pth{1}, N, max(abs(piC)), max(abs(dw)), max(abs(pvu)), max(abs(an)), ug(1), ug(min(50,N)), ug(N));
  end
  ur = pf_uref_auspac(S.a);
  uC = ooC.endo_simul(ix('AU_U_GAP'), mlP+(1:200));
  fprintf('SMOKE102 CONTROL no-shock T=200 vs reference: max|u - uref| Q1-100 %.3e, Q1-200 %.3e\n', max(abs(uC(1:100)-ur(1:100).')), max(abs(uC-ur(1:200).')));
  d = 100*(log(ooS.endo_simul(ix('AU_W'), mlP+(1:200))) - log(ooC.endo_simul(ix('AU_W'), mlP+(1:200))));
  dpi = ooS.endo_simul(ix('AU_PI_C'), mlP+(1:200)) - ooC.endo_simul(ix('AU_PI_C'), mlP+(1:200));
  du = ooS.endo_simul(ix('AU_U_GAP'), mlP+(1:200)) - ooC.endo_simul(ix('AU_U_GAP'), mlP+(1:200));
  [~,k1]=max(abs(d)); [~,k2]=max(abs(dpi)); [~,k3]=max(abs(du));
  fprintf('SMOKE102 eps_i IRF: wage level %+.4f %% @Q%d, AU_PI_C %+.4f @Q%d, U_GAP %+.4f @Q%d\n', d(k1),k1, dpi(k2),k2, du(k3),k3);
catch ME, fprintf('SMOKE102 diag failed: %s\n%s\n', ME.message, getReport(ME,'extended','hyperlinks','off')); end
try, cd(fullfile(root,'model')); pf_monetary_irf; catch ME, fprintf('PF MON: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off')); end
fprintf('SMOKE102 after monetary %.1f min\n', toc(t0)/60);
% phase2 already measured PASS in smoke102c
fprintf('SMOKE102 DONE %.1f min\n', toc(t0)/60);
