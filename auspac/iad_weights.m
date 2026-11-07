function w = iad_weights()
% iad_weights — AUSPAC's IMPORT-CONTENT-WEIGHTED final-demand weights, computed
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
% ONE. Raw absorption is not that object, which is why AUSPAC's free estimate on
% absorption (1.731, §1.-77) and production's imposed 1 were never estimates of the
% same thing. See the long note in data/build_dbase.m.
%
% PRIMITIVES, all READ from archive/au_pac.mod and cited. None is re-derived here.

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

% --- ENERGY import content per dollar of final demand (mu_iad_e_*), au_pac.mod:1710/1721-.
% M5 STEP B+C, GATE 1 (DECISION_RULE_M5BC.md §1.1). ⭑ THE ENERGY LEG NEEDS NO NEW DATA AND
% NEVER DID. `iad_e` (au_pac.mod:2996) is an EQUATION -- an I-O-weighted sum of the same
% final-demand growth rates as `iad` -- not a series. The driver held the 1.1% residue open
% as the one place a `DATA:` row might be earned, on the ground that no energy-import VOLUME
% series exists. That is TRUE and IRRELEVANT: the equation reads no volume, and neither does
% AU_IAD_L. Every weight below is production's own compiled primitive.
mu_e_c   = 0.030144870466;            % au_pac.mod:1721  mu_iad_e_c
mu_e_ib  = 0.007960344203;            % au_pac.mod:1722  mu_iad_e_ib
mu_e_ih  = 0.001132838509317;         % mu_iad_e_ih
mu_e_g   = 0.008145933962;            % mu_iad_e_g
mu_e_x   = 0.005038089020776;         % mu_iad_e_x
mu_e_ig  = 0.006677766304;            % au_pac.mod:1710  mu_iad_e_ig
om_e_ibm = 0.007960344203;            % om_iad_e_ibm ( == mu_e_ib, as om_ibm == mu_ib )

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

% --- the weights on the SIX series AUSPAC carries, au_pac.mod:1714-1720.
% Read off the EFFECTIVE loadings in production's `iad` equation (au_pac.mod:2993),
% not off the w_iad_ne_* names: that equation's business-investment leg is
%   w_iad_ne_ib*((dln_ib - g_ib) - w_ib_m*dln_ib_m) + s_iad_ne_ibm*w_ib_m*dln_ib_m
% so the loading on NON-MINING investment growth is w_iad_ne_ib*(1 - w_ib_m) and on
% mining capex growth it is s_iad_ne_ibm*w_ib_m.
%
% ⛔⛔ THE ig LEG IS NO LONGER FOLDED. M5 STEP B+C (DECISION_RULE_M5BC.md §1.3), ruled by
% the principal. Until this step, ig was folded into the NON-MINING BUSINESS INVESTMENT
% leg on this stated ground, quoted verbatim from the version this replaces:
%
%   "AU_IB_NM is the ABS 5204 T64 15-market-industry GFCF benchmark and contains
%    government-owned entities' capital formation; §1.-75 established independently that
%    public investment must already sit inside one of AUSPAC's investment series,
%    because the demand remainder is -0.16% of GDP and cannot hold it."   [superseded]
%
% ⛔ THAT GROUND IS THE -0.16% CLAIM FINDINGS_M5_GOVT_INVESTMENT.md §2 REFUTED. The number
% was a HARDCODED LITERAL in a fprintf, it is wrong (AU_REST_DEM is +4.25% of GDP), and the
% inference was BACKWARDS. Measured over 1993Q1-2025Q4 against ABS 5206 SA chain volume:
% AUSPAC's AU_IB_M + AU_IB_NM + AU_IH tracks PRIVATE GFCF (mean gap +1.64 $bn) and misses
% ALL-SECTORS GFCF by -20.21 $bn, while AU_REST_DEM is the right size to hold public GFCF
% (+1.28 $bn). ⇒ AU_IB_NM does NOT contain general-government GFCF, so mu_ig = 0.2633 --
% the HIGHEST import content of the seven legs -- was riding on dollars that are not there.
% ⭑ M5 STEP B+C builds AU_IG (ABS 5206 A2304108K), so the leg now has its own series.
w.c    =  mu_c*w_c / N;
w.ibnm =  mu_ib*w_ib*(1 - w_ib_m) / N;
w.ibm  =  om_ibm*w_ib*w_ib_m / N;
w.ih   =  mu_ih*w_ih / N;
w.g    =  mu_g*w_gc / N;
w.x    =  mu_x*w_x / N;
w.ig   =  mu_ig*w_gi / N;              % ⭑ un-folded; == production's w_iad_ne_ig exactly
% ⭐ ROW IS8 (programme IS batch B, register §1.-1141; review M5): the export leg UN-BLENDED within itself, READ from the bridge
% (data/io_bridge_coefficients.csv): value shares s_xres_val / s_xag_val and import contents imp_xres / imp_xag / imp_xoth. The leg total w.x is kept;
% the non-farm weight is the residual, so the three add to w.x exactly (the bridge's 6-decimal rows rebuild mu_x to 3e-7, asserted below 1e-5).
% Per $ against the blend: resource 0.63x, farm 1.17x, non-resource non-farm 1.41x. [superseded 2026-11-06, ROW IS8] one blended mu_x on AU_X.
bc = readtable(fullfile(fileparts(fileparts(mfilename('fullpath'))), 'data', 'io_bridge_coefficients.csv'), 'TextType', 'string');
bv = @(k) bc.value(find(bc.coefficient == k, 1));
sx_res = bv('s_xres_val'); sx_ag = bv('s_xag_val'); mx_res = bv('imp_xres'); mx_ag = bv('imp_xag'); mx_oth = bv('imp_xoth');
assert(abs(sx_res*mx_res + sx_ag*mx_ag + (1 - sx_res - sx_ag)*mx_oth - mu_x) < 1e-5, 'iad_weights ROW IS8: the export sub-contents do not rebuild mu_x');
w.xres = w.x*sx_res*mx_res/mu_x;
w.xag  = w.x*sx_ag*mx_ag/mu_x;
w.xnr  = w.x - w.xres - w.xag;

% The weights sum to ONE by construction, and that is the whole point: it is what
% makes "unit elasticity" a restriction on this index rather than a restriction on
% this index times an arbitrary scale. Asserted, not assumed.
s = w.c + w.ibnm + w.ibm + w.ih + w.g + w.x + w.ig;
assert(abs(s - 1) < 1e-12, 'iad_weights: weights sum to %.16f, not 1', s);

% --- THE ENERGY AUSPAC (w_iad_e_*), au_pac.mod:2996's weight set. Same algebra, own
% primitives and own normaliser. Production's `iad_e` carries the SAME seven legs, so the
% AUSPAC's energy index carries them too -- including ig, which is why this set could not
% have been written before the un-fold above.
Ne = mu_e_c*w_c + mu_e_ib*w_ib*(1 - w_ib_m) + om_e_ibm*w_ib*w_ib_m ...
   + mu_e_ih*w_ih + mu_e_g*w_gc + mu_e_x*w_x + mu_e_ig*w_gi;   % == N_iad_e

w.e.c    =  mu_e_c*w_c / Ne;
w.e.ibnm =  mu_e_ib*w_ib*(1 - w_ib_m) / Ne;
w.e.ibm  =  om_e_ibm*w_ib*w_ib_m / Ne;
w.e.ih   =  mu_e_ih*w_ih / Ne;
w.e.g    =  mu_e_g*w_gc / Ne;
w.e.x    =  mu_e_x*w_x / Ne;
w.e.ig   =  mu_e_ig*w_gi / Ne;

se = w.e.c + w.e.ibnm + w.e.ibm + w.e.ih + w.e.g + w.e.x + w.e.ig;
assert(abs(se - 1) < 1e-12, 'iad_weights: energy weights sum to %.16f, not 1', se);
w.Ne = Ne;

% ⭑ EVERY WEIGHT ABOVE REPRODUCES PRODUCTION'S COMPILED VALUE TO 0.000e+00 -- verified
% against auspac/ported/model_object.json before this file was written, both sets:
%   w_iad_ne_{c,ib,ih,g,x,ig} = {0.5146111234838946, 0.1771722719290163, 0.04751761596716478,
%                                0.08331894256909451, 0.1316488967325409, 0.045731149318288825}
%   w_iad_e_{c,ib,ih,g,x,ig}  = {0.7956343849973438, 0.04966067651032608, 0.003261795179183132,
%                                0.07818227666952961, 0.06044261952427499, 0.01281824711934217}
%   N_iad_ne = 0.23029817000002925   N_iad_e = 0.020838313513003026
% ⚠ Note w_iad_*_ib is the FULL w_ib weight; production splits mining INSIDE the equation
% via s_iad_*_ibm, so w.ibnm + w.ibm == w_iad_*_ib. The 1e-12 assertion against the
% compiled values lives in blocks/imports.m, which has the pprod handle this file does not.

% What AUSPAC does NOT carry, stated rather than left to inference:
%   * the q_iad_* WITHIN-LEG intensities (rent vs non-rent consumption; resource,
%     farm and other exports). Every one is a DERIVED RESIDUAL pinned so the
%     value-weighted average is exactly 1 (au_pac.mod:1655, :1663, :1753), so they
%     carry ZERO aggregate elasticity and dropping them costs AUSPAC only the
%     composition refinement. AUSPAC has neither sub-split on the bridge.
% ⭑ THE ENERGY AUSPAC IS NO LONGER ABSENT -- it is built above (M5 STEP B+C, GATE 1).
w.N = N;
end
