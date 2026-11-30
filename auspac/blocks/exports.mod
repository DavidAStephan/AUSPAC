// --+ options: stochastic,transform_unary_ops,json=compute +--
// AUSPAC exports — PRODUCTION'S GROWTH-FORM ECM, term for term (rule P64 under RE-ORDER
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
// AUSPAC's dd-PAC encoding (forward PE + GN on an estimated EC speed 0.0476 vs
// production's 0.3749) is replaced by the equation production actually runs.
//
// THE MAP, every ported value READ from model_object.json by exports.m (never typed):
//   b0_x  0.3749  -> au_ecm_pac_x  (name kept: harness reads it)   1:1 on the log gap
//   b1_x  0.0979  -> au_x_pac_L1   on (dlog X(-1) - au_g_x/100)     1:1
//   b2_x  0.0220  -> au_x_us       on AU_YHAT_US/100  [AUSPAC gap PERCENT -> fraction]
//   b3_x  0.10    -> au_x_fx       on AU_S_GAP/100    [AUSPAC gap PERCENT -> fraction]
//   [noted 2026-11-30] the two lines above are the PORT MAP: the compiled au_x_us and au_x_fx are both 0 (model_facts).
//   g_x   0.75    -> au_g_x        drift, %/q -> /100 everywhere it appears  [RV1.7: au_g_x is set by exports.m from auspac_bgp_rate() (R69), not 0.75]
//   chi_xsup*w_x_res*eta_xm -> au_x_qm_sr on diff(AU_QM_GAP)  [both FRACTION, no bridge]
//   chi_xdd/(mn_xres_c*w_x) -> au_x_xdd  on AU_XDD            [both FRACTION, no bridge]
//   w_x_res 0.5158 -> au_w_x_res  on (AU_QNM_CYC + AU_QM_TREND) in the target
//   (1-w_x_res-w_x_ag)*beta_x + w_x_ag -> au_x_wdr_eff on AU_WDR_L — the farm leg
//     w_x_ag*ln_Q_ag SUBSTITUTED to the world-demand trend at the same weight (no farm
//     block; the PD-1 class, disclosed)
//   gamma_x/100 = 0.003928 -> gamma_x_w on AU_S_GAP (the existing S_GAP proxy for
//     production's price-competitiveness object, one deflator short — unchanged convention)
// SUBSTITUTED / ABSENT, disclosed: ln_Q_ag (above); the IG, k_dw_use, x_res_use and x_ag
// sub-terms of xdd_absm (no series); eps_q_m (no residual on AUSPAC's AU_QM_GAP).
// The AU_X_O OLS constant is the ONLY estimated object — it absorbs the level of
// production's ln_QN_m and the units of the substituted legs.
//
// THE CAPACITY LEG needs states, not series: AU_QNM_CYC arrived at P63 (mining's
// time-to-build chain), AU_QM_TREND is the deterministic g_qm/100 capacity trend (zero at
// launch, the constant absorbs its level) — ⚠ EXOGENOUS, not an endogenous state: it is a
// TREND DRIVER and must respect auspac_baseline's trend switch like AU_WDR_L does. Declared
// endogenous in P64 pass 1, it kept climbing at 0.75 %/q under trend-OFF while every other
// trend was held flat, putting a 0.387 %/q counterpart-free drift into this target and
// breaking the PINNED trend-OFF PF leg (rule P64 §4(2); the §1.-82/§1.-84 class). Its history
// is built in data/build_dbase.m and its projection drift is DERIVED there from that history.
// AU_QM_GAP is production's mining output gap
// (:2281-2282, psi_qm = 0 READ so the commodity-gap leg is dead in production too).
// AU_XDD is production's xdd_absm (:3120) on AUSPAC's five components; AU_IB is declared
// as a state (the P53 unary-op-auxiliary trap) with history in build_dbase.m.

var
AU_X
AU_X_O
AU_X_RES   // ROW IG3 (register 1.-545): the split
AU_X_NR
AU_X_RES_O
AU_X_NR_O
AU_X_NR_tmp
AU_X_RES_GAP
AU_X_NR_GAP
AU_MN_DOM
AU_BUF_M
AU_X_AG       // ROW FS3 (R414, register §1.-1136): farm exports (the unprocessed BOP bundle, data/farm_series_q.csv), their own host
AU_X_AG_O
AU_X_AG_GAP
// ⭐ M6 STAGE 7 STEP L1: production's x_gap (au_pac.mod:2964), named rather than inline.
AU_X_GAP
AU_QM_GAP
AU_XDD
AU_IB
;

varexo
AU_WDR_L
AU_XNR_TR   // ROW XT (programme A3): the non-resource share trend, quarters since 1995Q1 over 100; FROZEN on the projection (not in auspac_baseline TRENDS)
AU_YHAT_US
AU_S_GAP
AU_PCOM_L
AU_PCOM_BAR
// ROW IG3 (register 1.-545): AU_QNM_CYC no longer read here -- the mining-capacity leg left the export target with the split
AU_RER_PQ_GAP   // ROW 3.5: production's competitiveness level (pcm_aud_level - pQ_level_nm_cyc)/100, prices.mod:1429
// ⛔ M6 STAGE 7 STEP L2 REMOVED AU_HH_COR FROM THIS BLOCK'S DECLARATIONS, and the removal is a
// CONSEQUENCE worth naming: naming production's dln_c as AU_DLN_C left this block reading the
// GROWTH object and never the LEVEL, so Dynare's `not used in model block` check fired -- a
// declared-but-unread variable. The check is right and the declaration is gone rather than
// bypassed with `nostrict`. ⭐ Naming an object can ORPHAN ITS INPUT'S DECLARATION.
AU_DLN_C   // M6 STAGE 7 STEP L2: production's dln_c, defined in consumption.mod
// [retired 2026-11-05, ROW FS3 (R414, register §1.-1136)] AU_X_AG_USE: the farm leg left the non-resource host -- farm exports have their own host (AU_X_AG)
AU_Q_AG   // ROW FS3 (R414, register §1.-1136): farm output (identities), foreign read -- the farm export target
res_AU_X_AG
res_AU_X_AG_O
AU_IB_M
AU_IB_NM
AU_IB_AG   // ROW M2(a) (ruling R418, register §1.-1146; review M2): farm GFCF, exogenous (data/farm_gfcf_q.csv), a foreign read
AU_IH
AU_G
// ---- ROW N1.0b / R69 (register §1.-465): AUSPAC's ONE growth rate (declared and built at S10
// in supply/build_dbase — a cross-block read here, resolved by the joint model exactly as
// AU_QNM_CYC above). AU_XDD's de-drifts read it so the HISTORY keeps production's rate, which is
// the constant build_dbase.m:966 built AU_XDD_BASE with, while the PROJECTION de-drifts at the
// AUSPAC's own BGP. %/q; the /100 bridges stay visible in the equation.
AU_G_QNM
res_AU_X_NR
res_AU_X_NR_O
res_AU_X_RES
res_AU_QM_GAP   // ROW SP.N1 (R352, register 1.-1043): production's eps_q_m -- the mining output gap's residual, data minus law on history (the gap is the measured HP cycle), 0 in projection
AU_Q_M   // ROW IG3: mining output (identities), foreign read
AU_HH_COR
AU_IG
AU_XR_M   // ROW IG3: the mining IO ratio, exogenous
;

parameters
// ROW IG3 (register 1.-545): au_x_qm_leff and au_x_nr_leff LEFT this block -- the mining leg left the export target (the identities block declares
// au_x_qm_leff for AU_Q_M's law), and the non-resource leg is carried as the DERIVED au_xnr_leff on the non-resource level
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
au_x_do
au_g_x
au_rho_qm
au_psi_qm
au_psi_qm_wd
au_x_qm_sr
au_x_xdd
au_xag_a au_ecm_xag au_xag_const au_mnio_xag   // ROW FS3 (R414, register §1.-1136): the farm export host
au_xdd_c
au_xdd_ib
au_xdd_ih
au_xdd_g
au_xdd_x
au_g_c
au_g_ib
au_g_ih
au_g_g
au_mn_xres_c   // ROW IG3: resource exports' mining content, the SAME number supply.mod carries (exports.m asserts it)
au_mnio_c
au_mnio_ibx
au_mnio_ih
au_mnio_gc
au_mnio_gi
au_mnio_xnr
au_xres_a
au_ecm_xres
au_xnr_wdr
au_xnr_gamma
au_xnr_tau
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
au_x_do       = 0;      // REVIEW ROW 1.7b (register 1.-1170): the pass-through of the target's CHANGE into the same quarter; ESTIMATED in exports.m
au_g_x        = 0.75;
au_rho_qm     = 0.6352;
au_psi_qm     = 0.0;
au_psi_qm_wd  = 0.1987;
au_x_qm_sr    = 0.515788;
au_x_xdd      = 5.441851;
au_xag_a = 0.4; au_ecm_xag = 0.1; au_xag_const = -0.74; au_mnio_xag = 0;   // ROW FS3 (R414, register §1.-1136): placeholders; exports.m ESTIMATES the first three, READS the last (io_content_weights)
au_xdd_c      = 0.006781;
au_xdd_ib     = 0.003230;
au_xdd_ih     = 0.001198;
au_xdd_g      = 0.001234;
au_xdd_x      = 0.014926;
au_g_c        = 0.75;
au_g_ib       = 0.75;
au_g_ih       = 0.75;
au_g_g        = 0.75;
// ROW IG3 (register 1.-545): placeholders; exports.m SETS every one (READ from io_content_weights(), or ESTIMATED)
au_mn_xres_c = 0.735062;
au_mnio_c = 0; au_mnio_ibx = 0; au_mnio_ih = 0; au_mnio_gc = 0; au_mnio_gi = 0; au_mnio_xnr = 0;
au_xres_a = 0.5; au_ecm_xres = 0.2; au_xnr_wdr = 1; au_xnr_gamma = 0.8; au_xnr_tau = 0;   // ROW XT: gamma and tau are ESTIMATED in exports.m (placeholders here)

model;

  // ⭐⭐⭐ ROW IG3 (register 1.-545; research/dd_form_industry_gdpe_module_2026-09-23/ROW_IG3_SPEC.md): THE EXPORT SPLIT. With ONE aggregate host every
  // export move carried one IO content and one loading, so no capacity loading could both deliver a permanent mining-capacity rise and keep exports
  // homogeneous (measured, register 1.-544). Resource exports (ABS BOP goods, items 1400+1450+1500 -- the IO bridge's xres) and non-resource exports
  // (total less resources) now have their own equations, and AU_X is their SUM. SUPERSEDED: the aggregate host, its resource leg and its XDD crowd-out.

  // Perceived law of the NON-RESOURCE export target -- STANDALONE-ONLY (balances the AU_X_NR_tmp/rename pair; NOT cherrypicked).
  [name='AU_X_NR_O']
  diff(AU_X_NR_O) = au_x_o_drift + au_x_o_ar_L1*diff(AU_X_NR_O(-1)) + res_AU_X_NR_O;

  // Total business investment as a declared state (the P53 unary-op-auxiliary trap:
  // diff(log(AU_IB_M + AU_IB_NM)) inline would mint an aux the inversion cannot build;
  // history in data/build_dbase.m).
  [name='AU_IB']
  // ROW M2(a) (ruling R418, register §1.-1146; review M2): total business investment keeps farm GFCF. [superseded 2026-11-07] AU_IB_M + AU_IB_NM
  AU_IB = AU_IB_M + AU_IB_NM + AU_IB_AG;

  // production's mining output gap (:2281-2282). psi_qm = 0 READ — the commodity-gap leg
  // is DEAD in production too and is carried at its compiled zero, not dropped. FRACTION:
  // the AU_YHAT_US bridge /100 makes AUSPAC state production's own fraction object.
  // No residual: production's eps_q_m has no AUSPAC series (disclosed).
  // [superseded 2026-10-27, row SP.N1 (R352, register 1.-1043)] the line above: the mining gap's history is now the measured HP(1600) cycle of log mining VA less capacity (data/build_dbase.m), which the
  // residual-free law cannot reproduce (residual sd ~0.019), so production's eps_q_m now has a counterpart: res_AU_QM_GAP, solved by calibrateresiduals on history, zero in projection and not carried by any host.
  [name='AU_QM_GAP']
  AU_QM_GAP = au_rho_qm*AU_QM_GAP(-1) + au_psi_qm*(AU_PCOM_L - AU_PCOM_BAR)
            + au_psi_qm_wd*AU_YHAT_US(-1)/100 + res_AU_QM_GAP;

  // production's xdd_absm (:3120) — the PEER-B-residual crowd-out's absorption index — on
  // AUSPAC's five components, deviation-form FRACTION growths (g's are %/q -> /100).
  // The IG, k_dw_use and x_res/x_ag sub-terms are absent (no series, disclosed).
  // ROW N1.0b / R69 (register §1.-465): the five de-drifts are the varexo AU_G_QNM, not au_g_*.
  // build_dbase.m:966-968 builds AU_XDD_BASE at production's constants, so a parameter carrying the
  // AUSPAC's BGP put -5.4019e-05 into this residual-free identity — measured, and exactly
  // -Sum(au_xdd)*Δg/100. The varexo keeps the history and moves only the projection.
  [name='AU_XDD']
  AU_XDD = au_xdd_c*(AU_DLN_C - AU_G_QNM/100)
         + au_xdd_ib*(diff(log(AU_IB)) - AU_G_QNM/100)
         + au_xdd_ih*(diff(log(AU_IH)) - AU_G_QNM/100)
         + au_xdd_g*(diff(log(AU_G)) - AU_G_QNM/100)
         + au_xdd_x*(diff(log(AU_X)) - AU_G_QNM/100);

  // ---- THE NON-RESOURCE HOST: production's export ECM (:2967) re-expressed for AU_X_NR. The speeds are production's, as before. Every leg that
  // was AGGREGATE-weighted (it moved log AU_X by the non-resource share times its elasticity) is divided by (1 - au_w_x_res) -- the VISIBLE
  // re-expression, parameters unchanged -- because resource exports no longer respond to it directly. au_x_qm_sr and the XDD crowd-out leave:
  // the first now reaches exports through the resource target's actual mining output, the second through its domestic-use netting.
  [name='AU_EXP_ECM']
  diff(log(AU_X_NR)) = au_g_x/100
  + au_ecm_pac_x*AU_X_NR_GAP(-1)
  + au_x_pac_L1*(diff(log(AU_X_NR(-1))) - au_g_x/100)
  + au_x_do*(diff(AU_X_NR_O) - au_g_x/100)   // REVIEW ROW 1.7b (register 1.-1170): world demand and the real exchange rate reach exports in the quarter they move, at a fraction of the target's weights; zero on the balanced growth path, where the target grows at au_g_x
  + (au_x_us*AU_YHAT_US/100 + au_x_fx*AU_S_GAP/100)/(1 - au_w_x_res)   // ROW FS3 (R414, register §1.-1136): the farm leg left with farm exports (AU_X_AG); the non-farm slice keeps its own elasticities
  + res_AU_X_NR;

  [name='AU_X_NR_GAP']
  AU_X_NR_GAP = AU_X_NR_O - log(AU_X_NR);

  // production's ln_x_eq (:2960) WITHOUT its mining-capacity leg, for AU_X_NR. au_x_wdr_eff = au_x_nr_leff = 1 - w_x_res by construction, so the
  // two legs carry unit elasticity once divided -- the non-resource slice's own elasticities, now written on its own level. The OLS constant is the
  // only estimated object, as before.
  [name='AU_EXP_TARGET', rename='AU_X_NR_tmp->AU_X_NR_O']
  // the three loadings are DERIVED in exports.m as the aggregate loading / (1 - au_w_x_res) (dyn_ols cannot parse the quotient inline)
  // ⚖ ROW XC (R428, register §1.-1161): R72's supply leg au_xnr_leff*(AU_ELS_L - AU_QM_TREND) (row N1.10, §1.-487) REMOVED -- non-resource exports ride world demand and
  // competitiveness alone (FR-BDF's form); a home-only supply expansion reaches them through the FEER's relative-supply leg (financial.mod).
  // ROW XT (programme A3): the share trend au_xnr_tau*AU_XNR_TR (ECB-BASE / ECB-MC carry a linear trend in the export relation); gamma and tau ESTIMATED
  AU_X_NR_tmp = au_exp_tar_const + au_xnr_wdr*AU_WDR_L + au_xnr_gamma*AU_RER_PQ_GAP + au_xnr_tau*AU_XNR_TR + res_AU_X_NR_O;

  // ---- THE RESOURCE HOST: a plain growth-neutral ECM (PEER-A's xmin). The target's growth enters with weights summing to one, so the gap closes on
  // ANY smooth target path; au_xres_a (impact pass-through) and au_ecm_xres (speed) are ESTIMATED in exports.m (OLS, no constant).
  [name='AU_X_RES_ECM']
  diff(log(AU_X_RES)) = diff(AU_X_RES_O(-1)) + au_xres_a*(diff(AU_X_RES_O) - diff(AU_X_RES_O(-1))) + au_ecm_xres*AU_X_RES_GAP(-1) + res_AU_X_RES;

  [name='AU_X_RES_GAP']
  AU_X_RES_GAP = AU_X_RES_O - log(AU_X_RES);

  // THE RESOURCE TARGET IS THE IO IDENTITY, NOT A LOADING: mining output net of its IO use at home and in non-resource exports, divided by the
  // resource content. Homogeneous by construction; a permanent capacity rise is delivered in full; domestic absorption crowds resource exports out
  // one-for-one (production's xdd_absm made exact). AU_XR_M is exogenous: its history is the smoothed exact ratio, its projection the exact launch
  // ratio (auspac_baseline.m), so target = actual at launch. ⛔ NO rebase add-factor may sit on this target: it would be a permanent buffer flow.
  [name='AU_X_RES_O']
  AU_X_RES_O = log((AU_Q_M - AU_XR_M*AU_MN_DOM)/(au_mn_xres_c*AU_XR_M));

  [name='AU_MN_DOM']
  AU_MN_DOM = au_mnio_c*AU_HH_COR + au_mnio_ibx*AU_IB + au_mnio_ih*AU_IH + au_mnio_gc*AU_G + au_mnio_gi*AU_IG + au_mnio_xnr*AU_X_NR + au_mnio_xag*AU_X_AG;   // ROW FS3 (R414, register §1.-1136): au_mnio_xnr is the bridge mn_xoth (AU_X_NR is non-farm), au_mnio_xag its mn_xag

  [name='AU_X_SUM']
  AU_X = AU_X_RES + AU_X_NR + AU_X_AG;   // ROW FS3 (R414, register §1.-1136)

  // the COMPOSITE target and gap, kept for their one reader (AU_TB_GAP, financial.mod) and for phase_attribution's host table.
  [name='AU_X_O']
  AU_X_O = log(exp(AU_X_RES_O) + exp(AU_X_NR_O) + exp(AU_X_AG_O));   // ROW FS3 (R414, register §1.-1136)

  [name='AU_X_GAP']
  AU_X_GAP = AU_X_O - log(AU_X);

  // ---- ⭐⭐⭐ ROW FS3 (R414, register §1.-1136): THE FARM EXPORT HOST. Farm exports (the unprocessed BOP bundle: cereals, wool, live animals, fruit and vegetables,
  // oil-seeds, textile fibres; R412 decision 2) error-correct on farm OUTPUT, the resource host's growth-neutral form. θ = 1 IMPOSED (a constant
  // export share, R414; the free estimate 1.51 is disclosed); the speeds are ESTIMATED in exports.m. ABS farm inventories do not absorb farm
  // output surprises (FS2: first-year stock share -0.008), so there is no farm buffer: farm inventories are the exogenous AU_IV_FARM (supply.mod).
  // res_AU_X_AG_O is the launch share's rebase add-factor (auspac_baseline.m); with no buffer reading this target it is not a permanent flow.
  [name='AU_X_AG_ECM']
  diff(log(AU_X_AG)) = diff(AU_X_AG_O(-1)) + au_xag_a*(diff(AU_X_AG_O) - diff(AU_X_AG_O(-1))) + au_ecm_xag*AU_X_AG_GAP(-1) + res_AU_X_AG;

  [name='AU_X_AG_GAP']
  AU_X_AG_GAP = AU_X_AG_O - log(AU_X_AG);

  [name='AU_X_AG_O']
  AU_X_AG_O = log(AU_Q_AG) + au_xag_const + res_AU_X_AG_O;

  // ---- THE SUPPLY BUFFERS (P-7's last clause): a supply sector's output not taken by its IO content of actual final demand is INVENTORY
  // investment, read by AU_IV_L (supply.mod). Long run: AU_X_RES -> its target, so AU_BUF_M -> 0 exactly -- the buffer is the ECM lag only.
  // ⛔ THE FARM BUFFER IS WITHDRAWN (measured: farm exports inside AU_X_NR at the average content left a PERMANENT farm inventory flow whenever
  // non-resource exports moved -- +0.010 % of GDP/q after a terms-of-trade rise). A farm export split needs a data row first; farm stays displaced.
  // [superseded 2026-11-05, ROW FS3 (R414, register §1.-1136)] the line above: the data row is FS1 and the split is the farm host above; the buffer stays withdrawn because
  // the data reject it (FS2), not for want of a split.
  [name='AU_BUF_M']
  AU_BUF_M = AU_Q_M - AU_XR_M*(AU_MN_DOM + au_mn_xres_c*AU_X_RES);


end;
