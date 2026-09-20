// --+ options: stochastic,transform_unary_ops,json=compute +--
// dd-twin exports — PRODUCTION'S GROWTH-FORM ECM, term for term (rule P64 under RE-ORDER
// RULE R3; register §1.-146/-153). Built at §1.-74 as a kind=dd PAC host; re-specified here.
//
// ⭑⭑⭑ WHY THIS BLOCK IS NOT A PAC HOST ANY MORE (the P58 wages class, R3 §5 amendment).
// Production's export equation (au_pac.mod:2967) is NOT a PAC block. It is a growth-form ECM
// with NO forward expectation and NO growth-neutrality term:
//   dln_x = g_x + b0_x*x_gap(-1) + b1_x*(dln_x(-1)-g_x) + b2_x*yhat_us + b3_x*s_gap
//         + chi_xsup*w_x_res*eta_xm*(q_m_gap - q_m_gap(-1)) + w_x_ag_val*dln_x_ag_use
//         - chi_xdd*xdd_absm/(mn_xres_c*w_x) + eps_x
//   x_gap = ln_x_eq - ln_x_level                                          (:2964)
//   ln_x_eq = (1-w_x_res-w_x_ag)*beta_x*ln_wdr + w_x_res*ln_QN_m + w_x_ag*ln_Q_ag
//           + gamma_x*((pcm_aud_level - pQ_level_nm_cyc)/100)             (:2960)
// Under the §1.-136 FULL FIDELITY ruling and the principal's brief (architecture changes,
// economics does not), the architecture to keep for a non-PAC equation is production's own.
// The twin's dd-PAC encoding (forward PE + GN on an estimated EC speed 0.0476 vs
// production's 0.3749) is replaced by the equation production actually runs.
//
// THE MAP, every ported value READ from model_object.json by exports.m (never typed):
//   b0_x  0.3749  -> au_ecm_pac_x  (name kept: harness reads it)   1:1 on the log gap
//   b1_x  0.0979  -> au_x_pac_L1   on (dlog X(-1) - au_g_x/100)     1:1
//   b2_x  0.0220  -> au_x_us       on AU_YHAT_US/100  [twin gap PERCENT -> fraction]
//   b3_x  0.10    -> au_x_fx       on AU_S_GAP/100    [twin gap PERCENT -> fraction]
//   g_x   0.75    -> au_g_x        drift, %/q -> /100 everywhere it appears
//   chi_xsup*w_x_res*eta_xm -> au_x_qm_sr on diff(AU_QM_GAP)  [both FRACTION, no bridge]
//   chi_xdd/(mn_xres_c*w_x) -> au_x_xdd  on AU_XDD            [both FRACTION, no bridge]
//   w_x_res 0.5158 -> au_w_x_res  on (AU_QNM_CYC + AU_QM_TREND) in the target
//   (1-w_x_res-w_x_ag)*beta_x + w_x_ag -> au_x_wdr_eff on AU_WDR_L — the farm leg
//     w_x_ag*ln_Q_ag SUBSTITUTED to the world-demand trend at the same weight (no farm
//     block; the PD-1 class, disclosed)
//   gamma_x/100 = 0.003928 -> gamma_x_w on AU_S_GAP (the existing S_GAP proxy for
//     production's price-competitiveness object, one deflator short — unchanged convention)
// SUBSTITUTED / ABSENT, disclosed: ln_Q_ag (above); the IG, k_dw_use, x_res_use and x_ag
// sub-terms of xdd_absm (no series); eps_q_m (no residual on the twin's AU_QM_GAP).
// The AU_X_O OLS constant is the ONLY estimated object — it absorbs the level of
// production's ln_QN_m and the units of the substituted legs.
//
// THE CAPACITY LEG needs states, not series: AU_QNM_CYC arrived at P63 (mining's
// time-to-build chain), AU_QM_TREND is the deterministic g_qm/100 capacity trend (zero at
// launch, the constant absorbs its level) — ⚠ EXOGENOUS, not an endogenous state: it is a
// TREND DRIVER and must respect twin_baseline's trend switch like AU_WDR_L does. Declared
// endogenous in P64 pass 1, it kept climbing at 0.75 %/q under trend-OFF while every other
// trend was held flat, putting a 0.387 %/q counterpart-free drift into this target and
// breaking the PINNED trend-OFF PF leg (rule P64 §4(2); the §1.-82/§1.-84 class). Its history
// is built in data/build_dbase.m and its projection drift is DERIVED there from that history.
// AU_QM_GAP is production's mining output gap
// (:2281-2282, psi_qm = 0 READ so the commodity-gap leg is dead in production too).
// AU_XDD is production's xdd_absm (:3120) on the twin's five components; AU_IB is declared
// as a state (the P53 unary-op-auxiliary trap) with history in build_dbase.m.

var
AU_X
AU_X_O
AU_X_tmp
// ⭐ M6 STAGE 7 STEP L1: production's x_gap (au_pac.mod:2964), named rather than inline.
AU_X_GAP
AU_QM_GAP
AU_XDD
AU_IB
;

varexo
AU_ELS_L   // ROW N1.2: effective labour supply (supply.mod), foreign read
AU_WDR_L
AU_QM_TREND
AU_YHAT_US
AU_S_GAP
AU_PCOM_L
AU_PCOM_BAR
AU_QNM_CYC
AU_RER_PQ_GAP   // ROW 3.5: production's competitiveness level (pcm_aud_level - pQ_level_nm_cyc)/100, prices.mod:1429
// ⛔ M6 STAGE 7 STEP L2 REMOVED AU_HH_COR FROM THIS BLOCK'S DECLARATIONS, and the removal is a
// CONSEQUENCE worth naming: naming production's dln_c as AU_DLN_C left this block reading the
// GROWTH object and never the LEVEL, so Dynare's `not used in model block` check fired -- a
// declared-but-unread variable. The check is right and the declaration is gone rather than
// bypassed with `nostrict`. ⭐ Naming an object can ORPHAN ITS INPUT'S DECLARATION.
AU_DLN_C   // M6 STAGE 7 STEP L2: production's dln_c, defined in consumption.mod
AU_X_AG_USE   // ladder row 1.7 / T16 (2026-09-03): production's dln_x_ag_use (au_pac.mod:2984), defined in supply.mod:1054
AU_IB_M
AU_IB_NM
AU_IH
AU_G
// ---- ROW N1.0b / R69 (register §1.-465): the twin's ONE growth rate (declared and built at S10
// in supply/build_dbase — a cross-block read here, resolved by the joint model exactly as
// AU_QNM_CYC above). AU_XDD's de-drifts read it so the HISTORY keeps production's rate, which is
// the constant build_dbase.m:966 built AU_XDD_BASE with, while the PROJECTION de-drifts at the
// twin's own BGP. %/q; the /100 bridges stay visible in the equation.
AU_G_QNM
res_AU_X
res_AU_X_O
;

parameters
au_x_qm_leff   // ROW N1.2: 1 - kappa_qk_m, READ in exports.m
au_x_nr_leff   // ROW N1.10: 1 - w_x_res, the NON-RESOURCE slice's effective-labour leg, READ in exports.m
au_exp_tar_const
au_x_o_drift
au_x_o_ar_L1
au_x_wdr_eff
au_w_x_res
au_gamma_x
au_ecm_pac_x
au_x_pac_L1
au_x_us
au_x_fx
au_g_x
au_rho_qm
au_psi_qm
au_psi_qm_wd
au_x_qm_sr
au_x_xdd
au_x_ag_val
au_xdd_c
au_xdd_ib
au_xdd_ih
au_xdd_g
au_xdd_x
au_g_c
au_g_ib
au_g_ih
au_g_g
;

// Placeholders — every ported/derived value is OVERWRITTEN by exports.m from
// model_object.json; only au_exp_tar_const is estimated (OLS).
au_exp_tar_const = 0.0;
au_x_o_drift     = 0.008;
au_x_o_ar_L1     = 0.30;
au_x_wdr_eff  = 0.484212;
au_w_x_res    = 0.515788;
au_gamma_x    = 0.3928;     // ROW 3.5: placeholder; exports.m READS production gamma_x
au_ecm_pac_x  = 0.3749;
au_x_pac_L1   = 0.0979;
au_x_us       = 0.0220;
au_x_fx       = 0.10;
au_g_x        = 0.75;
au_rho_qm     = 0.6352;
au_psi_qm     = 0.0;
au_psi_qm_wd  = 0.1987;
au_x_qm_sr    = 0.515788;
au_x_xdd      = 5.441851;
au_x_ag_val   = 0.040509;   // placeholder; exports.m READS production w_x_ag_val (ladder row 1.7 / T16). A NEW NAME, not a second assignment of supply's au_w_x_ag_val.
au_xdd_c      = 0.006781;
au_xdd_ib     = 0.003230;
au_xdd_ih     = 0.001198;
au_xdd_g      = 0.001234;
au_xdd_x      = 0.014926;
au_g_c        = 0.75;
au_g_ib       = 0.75;
au_g_ih       = 0.75;
au_g_g        = 0.75;

model;

  // Perceived law of the trending export target — STANDALONE-ONLY (balances the
  // AU_X_tmp/rename pair; NOT cherrypicked: the joint model reads only the structural
  // target, with res_AU_X_O exogenous there, exactly as before P64).
  [name='AU_X_O']
  diff(AU_X_O) = au_x_o_drift + au_x_o_ar_L1*diff(AU_X_O(-1)) + res_AU_X_O;

  // Total business investment as a declared state (the P53 unary-op-auxiliary trap:
  // diff(log(AU_IB_M + AU_IB_NM)) inline would mint an aux the inversion cannot build;
  // history in data/build_dbase.m).
  [name='AU_IB']
  AU_IB = AU_IB_M + AU_IB_NM;

  // production's mining output gap (:2281-2282). psi_qm = 0 READ — the commodity-gap leg
  // is DEAD in production too and is carried at its compiled zero, not dropped. FRACTION:
  // the AU_YHAT_US bridge /100 makes the twin state production's own fraction object.
  // No residual: production's eps_q_m has no twin series (disclosed).
  [name='AU_QM_GAP']
  AU_QM_GAP = au_rho_qm*AU_QM_GAP(-1) + au_psi_qm*(AU_PCOM_L - AU_PCOM_BAR)
            + au_psi_qm_wd*AU_YHAT_US(-1)/100;

  // production's xdd_absm (:3120) — the PEER-B-residual crowd-out's absorption index — on
  // the twin's five components, deviation-form FRACTION growths (g's are %/q -> /100).
  // The IG, k_dw_use and x_res/x_ag sub-terms are absent (no series, disclosed).
  // ROW N1.0b / R69 (register §1.-465): the five de-drifts are the varexo AU_G_QNM, not au_g_*.
  // build_dbase.m:966-968 builds AU_XDD_BASE at production's constants, so a parameter carrying the
  // twin's BGP put -5.4019e-05 into this residual-free identity — measured, and exactly
  // -Sum(au_xdd)*Δg/100. The varexo keeps the history and moves only the projection.
  [name='AU_XDD']
  AU_XDD = au_xdd_c*(AU_DLN_C - AU_G_QNM/100)
         + au_xdd_ib*(diff(log(AU_IB)) - AU_G_QNM/100)
         + au_xdd_ih*(diff(log(AU_IH)) - AU_G_QNM/100)
         + au_xdd_g*(diff(log(AU_G)) - AU_G_QNM/100)
         + au_xdd_x*(diff(log(AU_X)) - AU_G_QNM/100);

  // PRODUCTION'S EXPORT ECM (:2967), fraction/q. Not a PAC host: no pac_expectation, no
  // growth-neutrality correction — production has neither.
  [name='AU_EXP_ECM']
  diff(log(AU_X)) = au_g_x/100
  + au_ecm_pac_x*AU_X_GAP(-1)
  + au_x_pac_L1*(diff(log(AU_X(-1))) - au_g_x/100)
  + au_x_us*AU_YHAT_US/100
  + au_x_fx*AU_S_GAP/100
  + au_x_qm_sr*diff(AU_QM_GAP)
  + au_x_ag_val*AU_X_AG_USE
  - au_x_xdd*AU_XDD
  + res_AU_X;

  // ⭐ M6 STAGE 7 STEP L1 -- production's x_gap (au_pac.mod:2964) VERBATIM:
  //     x_gap = ln_x_eq - ln_x_level
  // The twin carried this gap INLINE inside the ECM above and never named it, so production's
  // own object had no counterpart to point at. Naming it changes no arithmetic: the ECM now
  // reads AU_X_GAP(-1) where it read (AU_X_O(-1) - log(AU_X(-1))), the same expression.
  // ⭐ THE PAC-HOST GRAMMAR CONSTRAINT (rule 12) DOES NOT BIND HERE, AND THAT WAS CHECKED RATHER
  // THAN ASSUMED: AU_EXP_ECM carries no pac_expectation and no growth-neutrality correction --
  // production's export equation is a plain ECM and so is this one. In a PAC host Dynare
  // recognises the error-correction term STRUCTURALLY and this substitution would be refused.
  // ⚠ IT LANDS `PARTIAL`, NOT `PORT`, AND THE REASON IS UPSTREAM. ln_x_eq -> AU_X_O is pinned
  // SUBST: the twin substitutes gamma_x_w*AU_S_GAP for production's price-competitiveness LEVEL
  // gamma_x*((pcm_aud_level - pQ_level_nm_cyc)/100), which is spine-blocked. That difference is
  // NON-ZERO, so it propagates (driver §4). Naming a gap does not close a substitution.
  [name='AU_X_GAP']
  AU_X_GAP = AU_X_O - log(AU_X);

  // production's ln_x_eq (:2960) in twin states. The OLS constant is the only estimated
  // object; the farm leg rides the world-demand trend at w_x_ag (disclosed above).
  [name='AU_EXP_TARGET', rename='AU_X_tmp->AU_X_O']
  AU_X_tmp = au_exp_tar_const + au_x_wdr_eff*AU_WDR_L
           + au_w_x_res*(AU_QNM_CYC + AU_QM_TREND + au_x_qm_leff*(AU_ELS_L - AU_QM_TREND))
           // ROW N1.10: the NON-RESOURCE slice scales with domestic effective labour supply too. Under R66's PPP closure the RER is
           // stationary, so a 1 % larger economy places 1 % more output only if export capacity scales with it; world demand keeps
           // its own elasticity (au_x_wdr_eff). CONSTANT on the bgp baseline, exactly as N1.2's leg above.
           + au_x_nr_leff*(AU_ELS_L - AU_QM_TREND)
           // ROW N1.2: production's (1-kappa_qk_m)*ln_Leff_cyc leg of ln_QN_m (au_pac.mod:2456). AU_ELS_L - AU_QM_TREND is constant on the
           // bgp baseline (both drift at g_EFF + g_LSUP) and moves one-for-one with effective labour supply.
           // ⭐ ROW 3.5 (2026-09-15): production's price-competitiveness LEVEL gamma_x*((pcm_aud_level - pQ_level_nm_cyc)/100); the /100
           // PERCENT->FRACTION bridge is visible in AU_RER_PQ_GAP's own definition (prices.mod:1429).
           // [superseded] + gamma_x_w*AU_S_GAP (the cyclical proxy; it parks near zero under a PERMANENT terms-of-trade shock, §1.-439)
           + au_gamma_x*AU_RER_PQ_GAP + res_AU_X_O;

end;
