% probe_w3.m -- verify the W3 eps_ustar (trend-NAIRU) shock: direction + reversion.
% Expect: +1std NAIRU -> u_star_gap up & reverts; nairu_rep up. NOTE (2026-06-24): the NAIRU now enters
% EFFECTIVE LABOUR SUPPLY (dln_emprate), so +NAIRU -> labour supply/employment/potential DOWN & revert
% (was the retired additive -kappa_unm*Delta shifter + wage-Phillips +kappa_w*u_star leg).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS'); if isempty(flags), flags='-DREGIME=2'; end
eval(['dynare au_pac.mod ' flags ' nograph']);
fprintf('\n===== W3 eps_ustar (1 std) IRF, %s =====\n', flags);
for nm = {'u_star_gap','nairu_rep','pi_w','yhat_au','pi_au','dln_n'}
  fn=[nm{1} '_eps_ustar'];
  if isfield(oo_.irfs,fn), v=oo_.irfs.(fn); [pk,q]=max(abs(v));
    fprintf('  %-11s peak %+.5f @Q%-3d end %+.6f  revert=%d\n', nm{1}, v(q), q, v(end), abs(v(end))<0.1*abs(pk)+1e-9); end
end
fprintf('=========================================\n');
