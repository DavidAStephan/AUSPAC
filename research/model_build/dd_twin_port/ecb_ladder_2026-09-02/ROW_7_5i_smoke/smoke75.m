% smoke75 -- scratch-clone smoke for ROW 7.5(i) + ROW 10.4 (FIN in MCE): PF gates (W1/W3e), E2/E3, HY exhibit. Judge by report tokens.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath'))); addpath(root); addpath(fullfile(root,'probes')); addpath(fullfile(root,'parity')); addpath(fullfile(root,'gates')); addpath(fullfile(root,'model'));
fprintf('SMOKE75 root = %s\n', root);
t0 = tic;
try, cd(fullfile(root,'model')); pf_gates_auspac; catch ME, fprintf('PF GATES: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off')); end
global M_
try
  fprintf('SMOKE75 after gates %.1f min; maximum_lead %d\n', toc(t0)/60, M_.maximum_lead);
  hasLead = M_.lead_lag_incidence(end,:)' > 0; nm = M_.endo_names(hasLead);
  isAux = startsWith(nm,'AUX_ENDO_LEAD'); isPE = startsWith(nm,'PE_'); isPV = startsWith(nm,'AU_PV_');
  fprintf('SMOKE75 lead-bearing endo: %d total, aux %d, PE %d, PV %d; OTHER:\n', numel(nm), sum(isAux), sum(isPE), sum(isPV));
  fprintf('   %s\n', nm{~isAux & ~isPE & ~isPV});
catch ME, fprintf('diag failed: %s\n', ME.message); end
try, cd(fullfile(root,'model')); pf_e2_e3; catch ME, fprintf('PF E2E3: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off')); end
fprintf('SMOKE75 after e2e3 %.1f min\n', toc(t0)/60);
try, cd(fullfile(root,'model')); hyb_monetary_irf; catch ME, fprintf('HYB: ABORTED\n%s\n', getReport(ME,'extended','hyperlinks','off')); end
fprintf('SMOKE75 DONE %.1f min\n', toc(t0)/60);
