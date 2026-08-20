function w = iad_weights()
% iad_weights — the twin's IMPORT-CONTENT-WEIGHTED final-demand weights, computed
% from production's own I-O primitives with production's own algebra (register
% §1.-78). ONE definition, called by data/build_dbase.m (which builds the AU_IAD_L
% series) and by blocks/imports.m (which checks it against the compiled ll model).
%
% The .mod side — blocks/imports.mod — recomputes the same thing in Dynare parameter
% syntax, because a parameter must exist in the compiled model to reach the joint
% model through cherrypick. That duplication is GUARDED, not trusted: pilot_gate
% WALL 10 requires res_AU_IAD_L to invert to machine zero, which it cannot do if the
% two sides disagree.
%
% WHY THIS EXISTS AT ALL. Production imposes beta_m_ne = 1 on `ln_d_iad_ne`
% (au_pac.mod:3008, comment "theory unit demand elasticity (imposed)"), an index
% whose weights are import-content-weighted expenditure shares NORMALISED TO SUM TO
% ONE. Raw absorption is not that object, which is why the twin's free estimate on
% absorption (1.731, §1.-77) and production's imposed 1 were never estimates of the
% same thing. See the long note in data/build_dbase.m.
%
% PRIMITIVES, all READ from dynare/au_pac.mod and cited. None is re-derived here.

% --- import content per dollar of final demand (mu_iad_*), au_pac.mod:1707-1713.
% These are the io_bridge imp_* rows: direct imported final demand plus imported
% intermediates pulled in by the domestic chain. NOT leak_* — that adds net product
% taxes and would overstate import content (data/io_bridge_coefficients.csv).
mu_c   = 0.215480000000;              % au_pac.mod:1707  = io_bridge imp_c
mu_ib  = 0.313865000000;              % au_pac.mod:1708  = io_bridge imp_ibx
chi_ih = 1.132838509317;              % au_pac.mod:1709  AU dwelling factor
mu_ih  = 0.161 * chi_ih;              % au_pac.mod:1710  = io_bridge imp_ih
mu_g   = 0.095941000000;              % au_pac.mod:1711  = io_bridge imp_g
chi_x  = 0.359863501484;              % au_pac.mod:1712  AU export factor
mu_x   = 0.337 * chi_x;               % au_pac.mod:1713  = io_bridge imp_x
mu_ig  = 0.263295000000;              % au_pac.mod:1716  = io_bridge imp_gi
om_ibm = 0.313865000000;              % au_pac.mod:1717  om_iad_ibm at chi_mcapex = 1
                                      %   = (1-chi_mcapex)*omega_m_imp + chi_mcapex*mu_iad_ib

% --- steady-state expenditure shares of GDP (w_*), au_pac.mod parameter block.
w_c    = 0.55;   % w_c
w_ib   = 0.13;   % w_ib    TOTAL business investment, mining included
w_ih   = 0.06;   % w_ih
w_gc   = 0.20;   % w_gc
w_x    = 0.25;   % w_x
w_gi   = 0.04;   % w_gi    general-government GFCF
w_ib_m = 0.21;   % w_ib_m  mining share OF business investment

% --- the normaliser, au_pac.mod:1713 (N_iad_ne). Production's exact expression,
% including the ig leg: it is not dropped, it is folded below.
N = mu_c*w_c + mu_ib*w_ib*(1 - w_ib_m) + om_ibm*w_ib*w_ib_m ...
  + mu_ih*w_ih + mu_g*w_gc + mu_x*w_x + mu_ig*w_gi;

% --- the weights on the SIX series the twin carries, au_pac.mod:1714-1720.
% Read off the EFFECTIVE loadings in production's `iad` equation (au_pac.mod:2993),
% not off the w_iad_ne_* names: that equation's business-investment leg is
%   w_iad_ne_ib*((dln_ib - g_ib) - w_ib_m*dln_ib_m) + s_iad_ne_ibm*w_ib_m*dln_ib_m
% so the loading on NON-MINING investment growth is w_iad_ne_ib*(1 - w_ib_m) and on
% mining capex growth it is s_iad_ne_ibm*w_ib_m.
%
% ig is FOLDED INTO the non-mining business investment leg, not dropped. AU_IB_NM is
% the ABS 5204 T64 15-market-industry GFCF benchmark and contains government-owned
% entities' capital formation; §1.-75 established independently that public
% investment must already sit inside one of the twin's investment series, because the
% demand remainder is -0.16% of GDP and cannot hold it. Dropping the leg would put
% the weights at 0.9543 and silently turn "impose 1" into "impose 0.954".
w.c    =  mu_c*w_c / N;
w.ibnm = (mu_ib*w_ib*(1 - w_ib_m) + mu_ig*w_gi) / N;
w.ibm  =  om_ibm*w_ib*w_ib_m / N;
w.ih   =  mu_ih*w_ih / N;
w.g    =  mu_g*w_gc / N;
w.x    =  mu_x*w_x / N;

% The weights sum to ONE by construction, and that is the whole point: it is what
% makes "unit elasticity" a restriction on this index rather than a restriction on
% this index times an arbitrary scale. Asserted, not assumed.
s = w.c + w.ibnm + w.ibm + w.ih + w.g + w.x;
assert(abs(s - 1) < 1e-12, 'iad_weights: weights sum to %.16f, not 1', s);

% What the twin does NOT carry, stated rather than left to inference:
%   * the q_iad_* WITHIN-LEG intensities (rent vs non-rent consumption; resource,
%     farm and other exports). Every one is a DERIVED RESIDUAL pinned so the
%     value-weighted average is exactly 1 (au_pac.mod:1655, :1663, :1753), so they
%     carry ZERO aggregate elasticity and dropping them costs the twin only the
%     composition refinement. The twin has neither sub-split on the bridge.
%   * the ENERGY import twin (w_iad_e_*). The twin has one aggregate import series;
%     production splits at w_m_ne = 0.95 / w_m_e = 0.05.
w.N = N;
end
