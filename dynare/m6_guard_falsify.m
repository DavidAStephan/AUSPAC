% m6_guard_falsify.m -- falsification test for repin_irf's commodity->FX sign guard.
%
% A guard that has never fired is not evidence of anything. This compiles the PRE-M6-fix model
% (au_pac_m6diag.mod, which lacks "- beta_s_tot * pcom_gap" in the PVMODE_iuip==1 branch) under
% REGIME=2/HYBRID, computes the same impact elasticity repin_irf now pins, and asserts that the
% guard REPORTS THE DEFECT. If this test stops failing-the-old-model, the guard has gone blind.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');

dynare au_pac_m6diag.mod -DREGIME=2 nograph nolog noclearall fast

j  = find(strcmp(M_.exo_names,'eps_pcom'),1);
sc = 10.0/sqrt(M_.Sigma_e(j,j));
sg = 100*sc*oo_.irfs.s_gap_eps_pcom(:);
el = sg(1)/10.0;

fprintf('\n===== M6 GUARD FALSIFICATION TEST (pre-fix model, REGIME=2/HYBRID) =====\n');
fprintf('s_gap Q1 = %+.4f pp ; Q2 = %+.4f pp ; impact elasticity = %+.6f pp/pp\n', sg(1), sg(2), el);

% Reproduce the guard's test verbatim (s_gap<0 = appreciation = OK).
fires = ~(sg(1) < 0);
if fires
    fprintf('GUARD FIRES on the pre-fix model  -> PASS (the pin would have caught M6)\n');
else
    fprintf('GUARD SILENT on the pre-fix model -> FAIL (the guard is blind to M6)\n');
end
assert(fires, 'FALSIFICATION FAILED: the sign guard does not fire on the known-defective pre-fix model.');

% And confirm it stays quiet on the fixed model, so it is not a constant alarm.
clear oo_ M_;
dynare au_pac.mod -DREGIME=2 nograph nolog noclearall fast
j2  = find(strcmp(M_.exo_names,'eps_pcom'),1);
sc2 = 10.0/sqrt(M_.Sigma_e(j2,j2));
sg2 = 100*sc2*oo_.irfs.s_gap_eps_pcom(:);
fprintf('post-fix s_gap Q1 = %+.4f pp ; impact elasticity = %+.6f pp/pp\n', sg2(1), sg2(1)/10.0);
assert(sg2(1) < 0, 'post-fix model should be sign-correct but is not.');
fprintf('GUARD SILENT on the fixed model    -> PASS (not a constant alarm)\n');
fprintf('===== FALSIFICATION TEST PASS: guard discriminates pre-fix from post-fix =====\n');
