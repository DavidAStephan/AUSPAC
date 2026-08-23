function b = shock_base_of(kind, s1, s0, rs, last)
% shock_base_of — the CERTIFIED normalisation base, restated in twin objects. Each case
% reproduces make_shock_csvs.m's OWN `base` definition for that shock. Shared by
% shock_battery.m and phase_attribution.m (rule P41 §1).
switch kind
  case 'c_gdp_pk'
    % 100*ln_C*w_c at its Q1:40 peak. w_c is a STEADY-STATE share; the twin has no steady
    % state, so the LAUNCH-QUARTER share is used — govt_shock.m's choice for w_gc, reused.
    dc = 100*(log(s1.AU_HH_COR(rs).data) - log(s0.AU_HH_COR(rs).data));
    sc = s0.AU_HH_COR(last+1).data / s0.AU_YER(last+1).data;
    w  = dc(1:min(40, numel(dc))) * sc;
    [~, q] = max(abs(w)); b = w(q);
  case 'q1_AU_S_GAP'
    b = s1.AU_S_GAP(rs).data(1) - s0.AU_S_GAP(rs).data(1);
  case 'q1_AU_PIBAR'
    b = s1.AU_PIBAR(rs).data(1) - s0.AU_PIBAR(rs).data(1);
  case 'q1_AU_UBAR'
    % AU_UBAR is exogenous, so its "response" is the perturbation itself, read BACK OFF the
    % simulated path (AU_U = AU_UBAR + AU_U_GAP) rather than assumed — the instrument is
    % verified, not trusted.
    b = s1.AU_U(rs).data(1) - s0.AU_U(rs).data(1) ...
      - (s1.AU_U_GAP(rs).data(1) - s0.AU_U_GAP(rs).data(1));
  case 'lr_AU_ELS_L'
    b = s1.AU_ELS_L(rs).data(end) - s0.AU_ELS_L(rs).data(end);
  case 'lr_AU_WDR_L'
    % AU_WDR_L is exogenous, so its shift is measured THROUGH the only equation that reads it
    % — AU_X_O = ... + au_x_wdr*AU_WDR_L(-1). That verifies the instrument actually reaches
    % the model rather than trusting the innovation matrix. `pval` reads the LIVE global M_
    % (never an anonymous handle — it captures M_ by value, §1.-71).
    b = (s1.AU_X_O(rs).data(end) - s0.AU_X_O(rs).data(end)) / pval('au_x_wdr');
  otherwise
    error('shock_base_of: unknown normalisation base %s', kind);
end
end
