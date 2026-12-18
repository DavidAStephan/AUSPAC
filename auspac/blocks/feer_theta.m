function [theta, parts] = feer_theta(pp)
% feer_theta -- ROW N4.2 (2026-09-22, register 1.-518): the FEER coefficient, DERIVED from production's long-run trade elasticities.
%   ⚖ RDP review D4 (register 1.-1236): the result is a CALIBRATION at the frozen reference's elasticities, not a derivation on the live model: the live
%   estimates give 0.6748, read at Tier D with au_feer_qm recalibrated and NOT adopted (nine long-run real-wage rows fail on the supply arms; apply_review_rows ROW RV4).
%   ⚖ ROW FT (ruling R515, register 1.-1257, 2026-12-18): theta is now CALIBRATED TO LONG-RUN INTERNAL BALANCE at 0.50 -- the value at which the
%   permanent world-demand arm and the home supply arms return the R0 output gap and the policy rate to neutral at Q200 (Tier D sweep, linear in
%   theta; research/model_build/programmes/feer_theta_2026-12-18/). At the Marshall-Lerner value below (0.5895) LR5 left an output gap of -0.0175 %
%   and a policy rate below neutral. Net foreign assets are left to settle (ECB-BASE practice). The Marshall-Lerner value is kept in parts.theta_ml.
%   pp : a lookup handle into production's compiled model object (pprod / h24b_pp), so the SAME formula runs at PILOT 4b (financial_anchors.m)
%        and 7c-ii (financial.m) off the SAME numbers -- two copies of a formula are a drift hazard (row 12.7's lesson).
% MARSHALL-LERNER AT INTERNAL BALANCE. A permanent +1 % of world demand raises the export target by x_wdr_eff; the real appreciation q (FRACTION,
% depreciation positive) that leaves NET EXPORTS unchanged with absorption unchanged solves
%     w_x*(x_wdr_eff*dwdr + gamma_x*q) - w_m*(gamma_m_ne_w*(1-beta0_pm) + gamma_m_e_w*beta0_pm_e)*q = 0
% where the import gammas are share-weighted and NEGATIVE (imports.m ROW 3.5m), and (1-beta0_pm) / beta0_pm_e are the long-run pass-through of the
% competitor / fuel price in AUD into the two relative import-price gaps (prices.mod AU_P_M_NE_STAR_L / AU_P_M_E_STAR_L). The income channel
% (absorption) is OMITTED here and DISCLOSED: the GE measurement of 2026-09-22 (register 1.-516, the integral device) needed 0.64 for full closure.
x_wdr_eff = (1 - pp('w_x_res') - pp('w_x_ag'))*pp('beta_x') + pp('w_x_ag');   % exports.m:61, the SAME expression
g_m_ne_w  = pp('w_m_ne')*pp('gamma_m_pne');                                    % imports.m:113
g_m_e_w   = pp('w_m_e') *pp('gamma_m_pe');                                     % imports.m:114
den = pp('w_x')*pp('gamma_x') - pp('w_m')*(g_m_ne_w*(1 - pp('beta0_pm')) + g_m_e_w*pp('beta0_pm_e'));
assert(den > 0, 'feer_theta: the Marshall-Lerner denominator is not positive (%.6g) -- a depreciation would WORSEN net exports; the FEER sign is undefined', den);
theta_ml = pp('w_x')*x_wdr_eff/den;
assert(theta_ml > 0.1 && theta_ml < 3, 'feer_theta: theta = %.4f is outside (0.1, 3); re-derive before building', theta_ml);
theta = 0.50;   % ROW FT (R515): CALIBRATED to long-run internal balance (see the header); theta_ml is the Marshall-Lerner value, reported only
parts = struct('x_wdr_eff', x_wdr_eff, 'gamma_x', pp('gamma_x'), 'g_m_ne_w', g_m_ne_w, 'g_m_e_w', g_m_e_w, 'pt_ne', 1 - pp('beta0_pm'), 'pt_e', pp('beta0_pm_e'), 'den', den, 'theta_ml', theta_ml);
end
