% c1_comfx_hybrid_check.m -- C1: is the commodity->FX impact gap WORSE in HYBRID/full-MCE?
% (the PVMODE_iuip==1 s_gap branch has NO beta_s_tot term and NO rho_s AR term)
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
reg = getenv('C1REG'); if isempty(reg), reg='2'; end
eval(sprintf('dynare au_pac.mod -DREGIME=%s nograph nolog', reg));
s = oo_.irfs.s_gap_eps_pcom; p = oo_.irfs.pcom_gap_eps_pcom;
fprintf('\n===== REGIME=%s : eps_pcom IRF (Dynare stoch_simul, shock-std units) =====\n', reg);
fprintf('%4s %12s %12s %10s\n','q','pcom_gap','apprec(pp)','elast');
for t=[1 2 3 4 6 8 13 16 20]
  fprintf('%4d %12.5f %12.5f %10.4f\n', t, p(t), -100*s(t), -100*s(t)/p(t));
end
[pk,ip]=max(-100*s); fprintf('peak apprec %.4f pp @q%d (per shock-std)\n',pk,ip);
