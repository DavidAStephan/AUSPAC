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
  case 'q1_AU_USTAR_GAP'
    % ARM C (completion workflow row W1.1): production normalises eps_ustar on u_star_gap @Q1
    % (make_shock_csvs.m:104); the twin's ported counterpart is AU_USTAR_GAP. Read BACK off the
    % simulated path, never trusted from the innovation.
    b = s1.AU_USTAR_GAP(rs).data(1) - s0.AU_USTAR_GAP(rs).data(1);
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
    % — the export target. That verifies the instrument actually reaches the model rather than
    % trusting the innovation matrix. `pval` reads the LIVE global M_ (never an anonymous
    % handle — it captures M_ by value, §1.-71).
    % ⚠ RESTATED AT P64 (rule P64 §4(1)). Until P64 the target was
    % AU_X_O = c + au_x_wdr*AU_WDR_L(-1) and one division recovered the shift. Production's
    % own target (au_pac.mod:2960), ported at P64, also carries the mining-capacity and
    % competitiveness legs, so those are NETTED here before dividing by the world-demand
    % coefficient — same measurement, same routing through the compiled equation, three terms
    % instead of one. AU_QM_TREND is deterministic and identical across the two runs, so it
    % cancels and is not netted.
    % ⭐ ROW IG3 (register 1.-545): world demand now reaches ONLY the NON-RESOURCE target, where its loading is au_x_wdr_eff/(1 - au_w_x_res);
    % the RER leg sits beside it at the same division. The composite AU_X_O is not linear in them, so it is not read here.
    dXO = s1.AU_X_NR_O(rs).data(end) - s0.AU_X_NR_O(rs).data(end);
    % ROW 3.5: the competitiveness leg is now production's LEVEL, AU_RER_PQ_GAP, netted with its own loading.
    dCP = s1.AU_RER_PQ_GAP(rs).data(end) - s0.AU_RER_PQ_GAP(rs).data(end);
    b = (dXO - pval('au_xnr_gamma')*dCP) / pval('au_xnr_wdr');   % ROW IG3: the non-resource target's own DERIVED loadings
  case 'q1_AU_I_GAP'
    % eps_i (P51): production normalises on i_au at Q1 (0.25 %/q). The residual enters
    % AU_I_GAP directly, read BACK OFF the path rather than trusted.
    b = s1.AU_I_GAP(rs).data(1) - s0.AU_I_GAP(rs).data(1);
  case 'q1_AU_PQ_NM_INFL'
    % eps_pQ_nm (ROW 5.1, L43P — class comparator, never a shock_index.csv parity leg):
    % production normalises on the certified piQ Q1 value (+0.6649 %/q, PARSED from
    % CURRENT_IRF_PINS.txt by the caller, never typed here). The residual enters
    % AU_PQ_NM's own state law directly (consumption_joint.mod:2261, the PAC host law), so
    % — exactly like q1_AU_I_GAP — pass 2 is exact.
    b = 100*(log(s1.AU_PQ_NM(rs).data(1)) - log(s0.AU_PQ_NM(rs).data(1)));
  case 'q1_AU_I10Y_GAP'
    % eps_tp (ROW 7.6 -- class comparator against the pin block, never a shock_index.csv parity
    % leg): production normalises on the certified i_10y Q1 value (+0.2500 %/q, PARSED from
    % CURRENT_IRF_PINS.txt by the caller, never typed here). res_AU_TP enters AU_TP_GAP with
    % coefficient 1 and AU_TP_GAP enters AU_I10Y_GAP with coefficient 1 (financial.mod:327), so
    % — like q1_AU_I_GAP — pass 2 is exact and the caller ASSERTS that rather than iterating.
    % ⛔ BOTH SIDES PERCENT: no bridge, and its absence is the claim.
    b = s1.AU_I10Y_GAP(rs).data(1) - s0.AU_I10Y_GAP(rs).data(1);
  case 'g_gdp_pk'
    % eps_g (P51): 100*ln_G*w_g at its Q1:40 peak, launch-quarter share (govt_shock.m's w_gc).
    dg = 100*(log(s1.AU_G(rs).data) - log(s0.AU_G(rs).data));
    sg = s0.AU_G(last+1).data / s0.AU_YER(last+1).data;
    w  = dg(1:min(40, numel(dg))) * sg;
    [~, q] = max(abs(w)); b = w(q);
  case 'lr_AU_PCOM_L'
    % eps_tot_perm (P51): pcom_bar @Q399 in production is a log-level in log-points (x100);
    % AU_PCOM_L is the twin's log level (tot_parking.m applies log(1+10/100) to it).
    b = 100*(s1.AU_PCOM_L(rs).data(end) - s0.AU_PCOM_L(rs).data(end));
  otherwise
    error('shock_base_of: unknown normalisation base %s', kind);
end
end
