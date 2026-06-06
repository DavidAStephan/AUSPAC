addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare partial_real.mod nograph;
ev    = abs(oo_.dr.eigval);
solved= all(isfinite(oo_.dr.ghx(:)));
edim  = oo_.dr.edim;
nexpl = sum(ev > 1+1e-9);
maxeig= max(ev);
ss    = oo_.steady_state;
maxss = max(abs(ss));
nm    = M_.endo_names;
isLevel = startsWith(nm,'ln_') | strcmp(nm,'TTREND') | strcmp(nm,'ihbel');
maxss_level = max(abs(ss(isLevel)));
[~,ix]=max(abs(ss));
nunit = sum(abs(ev-1) < 1e-6);
fprintf('XGATEX solved=%d edim=%d nexpl=%d nunitroot=%d maxeig=%.6f maxSS=%.6e maxSSlevel=%.3e maxSSvar=%s=%g\n', ...
    solved, edim, nexpl, nunit, maxeig, maxss, maxss_level, nm{ix}, ss(ix));

% ---- monetary IRF sign on yhat via the policy function (impact of eps_mp) ----
% impact response = ghu column for eps_mp on the yhat row (decision-rule order).
iy_dr = find(strcmp(M_.endo_names(oo_.dr.order_var),'yhat'));
imp   = strcmp(M_.exo_names,'eps_mp');
ghu   = oo_.dr.ghu;
impact_yhat = ghu(iy_dr, imp);
fprintf('XIRFX impact d(yhat)/d(eps_mp) = %+.6f (sign check)\n', impact_yhat);
