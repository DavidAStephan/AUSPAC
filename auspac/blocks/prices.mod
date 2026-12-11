// --+ options: stochastic,transform_unary_ops,json=compute +--
// AUSPAC prices (register §1.-73 Step 4, fourth block) — production's pQ_nm, and
// AUSPAC's widest composite target: FIVE components since the §1.-97 inflation-gap
// state port (it was the first THREE-component target when written at §1.-73, gained the
// output gap at §1.-75 and the CPI-inflation gap at §1.-97).
//
// THE PER-BLOCK PRECONDITION (§1.-72 ruling). Read off the COMPILED model,
//   piQ_hat = rho_pQ_aux*piQ_hat(-1) + (yhat_nm_dem(-1)/w_qn_nm)*a_pQ_y
//           + i_gap(-1)*a_pQ_i + pi_au_gap(-1)*a_pQ_pi + u_gap(-1)*a_pQ_u
//           + pi_w_gap(-1)*a_pQ_w + tau_GST_gap(-1)*a_pQ_GST + eps_var_pQ
// with (model_facts.py, 2026-08-20)
//   a_pQ_w = 0.4367   <- LIVE and DOMINANT     a_pQ_i  = -0.021  <- LIVE
//   a_pQ_u = -0.021   a_pQ_pi = 0.007          a_pQ_y  = 0.043   a_pQ_GST = 0.05
// EVERY loading is live. This is the strongest Design II reading of the four Step-4
// blocks, and unlike consumption's it is dominated by a COST leg rather than a rate
// leg — so the composite declares the wage-inflation gap FIRST and the rate gap
// second, in that order of economic weight.
//
// WHERE EACH LOADING ENDED UP, so the precondition table is read for what is LEFT OVER
// and not only for what is wired (the §1.-97 lesson):
//   a_pQ_w   0.4367  -> AU_PIW_GAP  (§1.-73)
//   a_pQ_i  -0.021   -> AU_I_GAP    (§1.-73)
//   a_pQ_y   0.043   -> AU_Y_GAP    (§1.-75, once the supply block built the gap)
//   a_pQ_pi  0.007   -> AU_PI_GAP   (§1.-97, THIS PORT)
//   a_pQ_u  -0.021   -> AU_U_GAP  (§1.-97 follow-up — DECLARED, after the §1.-75
//                      "immaterial, 1:2000" argument failed re-verification in WALL 6's
//                      own CONTRIBUTION units. WALL 6 decides whether it stays; see the
//                      weight below and the block report's measurement)
//   a_pQ_GST 0.05    -> AU_TAU_GST_GAP (M6 STAGE 7 STEP D, 2026-08-29) — THE LAST ONE.
//                      ⛔⛔ THIS ROW READ "NOT CONSTRUCTIBLE: there is no GST or tax-rate
//                      series anywhere in data/ … a disclosed absence" AND IT WAS REFUTED, not
//                      by a data search but by re-reading the DEPENDENCY SET. The state needs
//                      NO series: its history is generated from production's own live law, the
//                      construction already used for the SIBLING tau_PAYG_gap since M3
//                      (consumption.m:196-200). ⭑ An absence verified against ONE object must
//                      not be carried to a SECOND without re-testing it — the fourth such claim
//                      dissolved in three sessions.
//
// MULTIPLE kind-ll COMPONENTS — TWO when this block was written, FOUR now. Nothing in
// the API restricted the count, and the question of whether a multi-gap composite mints
// per-component h-vectors correctly had not been tested in this repo before this block:
// it is a Design II scaling test as much as a price block. Consumption has since gone to
// five (§1.-95) and this one to four, so the scaling answer is measured rather than
// hoped for — WALL 6 reads every component's contribution separately, every run.
//
// THE TREND, and the one genuine theory restriction imposed here. Production's price
// target has NO trend driver at all: piQ_hat is a PERCENT-CLASS target for the
// DE-TRENDED VA price level (au_pac.mod:1875), so its trend lives elsewhere in the
// ll model. In dd form the trend must be carried explicitly, and the family answer
// is the standard one: the desired price level is a markup over NOMINAL UNIT LABOUR
// COST, homogeneous of degree one in the long run. So
//   AU_PQ_O = markup + 1.0*(log(AU_W(-1)) - AU_PROD_TR(-1))
// ⛔ [superseded 2026-09-13, ledger row 11.14] this paragraph's target form. AU_PQ_O is now
//   log(AU_PQ_NM) - AU_PQ_NM_CYC/100 (production's de-drifted price path); see AU_PRICE_TARGET.
// with the unit elasticity IMPOSED (long-run homogeneity is a theory target, not an
// estimate) and the markup ESTIMATED. Production's own short-run cost legs
// gamma_ulc_nm*(dln_ulc - pibar_au) and gamma_uck_nm*dln_uc_k are the au_pq_ulc_sr and
// au_pq_uck_sr legs in the host below. ⚠ BOTH ARE PORTED SINCE RULE P55 — they were
// "the estimated au_pq_ulc_sr leg" (singular) until then, and gamma_uck_nm had no leg
// at all. See THE HOST PORT below.
//
// ═══ THE HOST PORT (written at rule P55, LANDED ALONE at rule P56 under RE-ORDER RULE R2,
// driver NEXT_SESSION_dd_twin_PQ_FIRST.md §1 row 1; P55's own driver was NOMINAL_FIRST §1 row 1,
// under RE-ORDER RULE R1 and the §1.-136 FULL FIDELITY FIRST ruling) ═══════════════
// The COMPANION half of row 1 was already paid: every one of production's live piQ_hat
// loadings is a declared Design II component with a derived weight (§1.-97/-98, the
// table above). What P55 ports is the HOST — production's speeds and cost legs, which
// had never been ported. Read off au_pac.mod:2211 (a PERCENT-class level equation; the
// AUSPAC's host is a FRACTION-class log difference, so a PERCENT regressor carries /100):
//   b0_pQ        0.2577   -> au_ecm_pac_pq   1:1   (both EC gaps are own-unit)
//   b1_pQ        0.3037   -> au_pq_pac_L1    1:1   (lagged own inflation)
//   [noted 2026-11-30] HISTORY, here and where this formula recurs below: the compiled au_pq_ygap_sr is 0.09/w_qn_nm = 0.1544 with NO /100 (prices.m), fraction on fraction.
//   b2_pQ       -0.076    -> au_pq_ygap_sr   = b2_pQ/w_qn_nm/100, the SAME two bridges
//                                              a_pQ_y_w already carries
//   gamma_ulc_nm 0.3488   -> au_pq_ulc_sr    1:1, ON A CORRECTED REGRESSOR (below)
//   gamma_uck_nm 0.1878   -> au_pq_uck_sr    = gamma_uck_nm/100, on diff(AU_RKB_GAP)
//   theta_rer    0.0067   -> S-3(b): NOT PORTED. Production loads a de-drifted PERCENT
//                            level difference (pcm_aud_level - pQ_level_nm_cyc); the
//                            AUSPAC's AU_PCOM_L is a driftless RW and log(AU_PQ) trends at
//                            pi_ss_au, so AUSPAC analogue is I(1) WITH DRIFT. Wiring
//                            it would route a trending object into a gap — the §1.-63 /
//                            commodity-trend class. Needs a de-drifted VA-price
//                            companion. Sized and recorded in DECISION_RULE_P55.md §4.
//   rho_pQ_aux   0.334    -> S-3(a): NOT PORTED. Production's target is an AR(1) in its
//                            gap composite; Design II's composite is contemporaneous, so
//                            AUSPAC's LONG-RUN target gap response is 1/(1-0.334) =
//                            1.5015x too small. Porting it collapses six components to
//                            two and re-opens §1.-98's WALL 6 adjudication of a_pQ_u.
//   theta_cost   0        -> CLOSED (register §5). Nothing to port.
//   a_pQ_GST     0.05     -> S-3(c) CLOSED at M6 STAGE 7 STEP D: PORTED to AU_TAU_GST_GAP.
//                            The "not constructible" ground was wrong; see the row above.
//
// ⚠⚠ THE gamma_ulc_nm LEG IS A REGRESSOR CORRECTION, NOT ONLY A COEFFICIENT. The native
// leg was au_pq_ulc_sr*diff(log(AU_COE/AU_YER)) — actual nominal ULC growth, NOT demeaned.
// Production's is gamma_ulc_nm*(dln_ulc - pibar_au), and dln_ulc = pi_w - dln_prod
// (au_pac.mod:2679) IS nominal ULC growth. Setting the coefficient to 0.3488 without the
// demeaning would inject 0.3488 x E[dln_ulc] ~ +0.21 %/q of permanent extra inflation —
// a growth-neutrality BREAK, not a port. So the anchor is netted, and it is written as
// TWO ADDITIVE REGRESSORS SHARING ONE PARAMETER because one bracketed regressor combining
// two unary-op terms is the measured preprocessor HARD ABORT documented at the host below.
//
// ⚠ gamma_uck_nm LOADS THE AUSPAC'S OWN DECLARED USER-COST CARRIER, and the proxy is
// PARTIAL AND DISCLOSED. AU_RKB_GAP is the real 10y rate, PERCENT PER QUARTER, demeaned
// (build_dbase.m:29,145) and is already production's rKB_hat analogue in
// business_inv.mod:136. Production's uc_k (au_pac.mod:2774) is a real rate in the same
// units but also carries corporate spreads, depreciation, capital gains and CIT — none of
// which is in AUSPAC's bridge. That is build_dbase.m:33-35's own standing disclosure,
// inherited here rather than newly incurred. AU_RKB_GAP is mean-zero by construction, so
// diff(AU_RKB_GAP) carries no P53 cold-init kick (the §1.-88 class).
//
// ⚠⚠ THE TARGET USES *TREND* UNIT LABOUR COST, AND THAT IS THE §1.-75 FIX FOR THE
// PERVERSE PRICE SIGN. It is the first thing in this whole migration attributable to
// the dd FORM rather than to a missing block, so it is worth stating exactly.
//   * Production's price target `piQ_hat` carries NO trend at all — it targets the
//     DE-TRENDED price level, and actual unit labour cost enters only the HOST, as a
//     SHORT-RUN leg (gamma_ulc_nm*dln_ulc).
//   * The dd form REQUIRES the target to carry a trend. The only trend available is
//     unit labour cost. So AUSPAC was forced to put in the TARGET an object
//     production keeps out of it.
//   * With ACTUAL ULC there, a downturn raised the desired price level PERSISTENTLY,
//     because employment falls less than output (AUSPAC's own estimated elasticity
//     is 0.67), measured productivity falls, and ULC = W - prod rises. §1.-73 and
//     §1.-74 both measured that perverse response and attributed it first to wages and
//     then to slack; §1.-75 built BOTH and it barely moved, which is what localised the
//     cause here rather than in a missing block.
//   * TREND productivity fixes it without touching the family form: firms price off
//     NORMAL unit labour cost, cyclical productivity swings are not passed through, and
//     the cyclical part still reaches prices through the short-run host leg — exactly
//     where production puts it. AU_PROD_TR is the same trend path the supply block's
//     potential output is built from, so nothing new is fabricated.
//
// OBJECT MISMATCH, DISCLOSED AND MATERIAL. Production's pQ_nm is the NON-MINING
// MARKET VA DEFLATOR. The manual panel carries no VA deflator, so AUSPAC's price
// host is the CPI. They are different objects — the CPI includes imported goods,
// indirect taxes and housing costs, and excludes mining VA prices — so AUSPAC's
// price block is compared against production's CONSUMER price line pi_au, with piQ
// printed beside it as a comparator only. This is a data gap, not a design choice.
//
// ⚠⚠⚠ THE REAL-INCOME CHANNEL IS WIRED, AND THIS PARAGRAPH SAID THE OPPOSITE FOR SIX
// SESSIONS. It read: *"It is NOT wired, deliberately: AUSPAC has no wage block, so
// nominal COE would stay fixed while prices moved ... until then AU_HH_DIR stays
// exogenous"* [superseded]. That was correct at §1.-73. **§1.-74 built the wage block and
// made AU_HH_DIR the identity `AU_COE / AU_PQ`** (`simulation/identities/model.inc:14`,
// live in the joint model), which is precisely what the paragraph argued against doing —
// and the argument's own premise ("AUSPAC has no wage block") went false in the same
// pass. The condition it set for closing, "this closes when wages migrate", was MET, and
// nobody came back to the sentence.
//
// So the live state, read from the compiled joint model rather than asserted: consumption
// DOES inherit a real-income channel from prices, and the sign concern the old paragraph
// raised is answered by the wage block rather than by leaving the channel out — nominal
// COE is no longer fixed, because AU_COE = AU_W*AU_N with AU_W an estimated wage host.
// Found by `aux/check_auspac_claims.py` (Check T), built at §1.-97 for exactly this class.

@#define pac_params = ["au_beta_discount_pq", "au_ecm_pac_pq", "au_pq_pac_L1", "au_pq_ulc_sr", "au_pq_mgn_m", "au_pq_mgn_c"]
@#define pac_vals   = [0.98, 0.10, 0.30, 0.10, 0.0, 0.0]   // ROW MB (register §1.-1249): the two short-run margin legs are estimated in the host NLS

eparams_p = struct();
@#for i in 2:length(pac_params)
eparams_p.@{pac_params[i]}=@{pac_vals[i]};
@#endfor

var
AU_PQ
AU_PQ_MGN_M   // ROW MB (register §1.-1249): change in the relative import price, fraction (the margin leg's regressor)
AU_PQ_MGN_C   // ROW MB: change in the relative A$ commodity price, fraction
// ⭑⭑⭑ THE AU_PQ SPLIT (stage PQ1, research/aupq_split_2026-09-01/). AU_PQ_NM is production's
// `pQ_level_nm`, the NON-MINING MARKET VA DEFLATOR, substituted by ABS 5206 T5 DFD IPD under the
// PERMANENT ruling §1.-245(7) and built inert at §1.-251. It is now ENDOGENOUS and it HOSTS the
// price PAC equation below, which AU_PQ used to host.
// ⛔ WHY THIS IS FIDELITY AND NOT A COVERAGE MOVE. The PAC equation is production's :2211 ported
// term for term -- gamma_ulc_nm, gamma_uck_nm and b2_pQ included -- and those three coefficients
// were identified against `dfd_ipd` (data/pac_blocks/results_ces_nm_deflator_retest.txt,
// 2026-06-02: sigma 0.1175 -> 0.5451, GATE-1a PASS). Hosting them on a CPI applied coefficients
// to the wrong object. AU_PQ keeps the duties that ARE a CPI's (AU_PIBAR, AU_PI_GAP, AU_HH_DIR)
// and gains production's own CPI law below.
AU_PQ_NM
AU_PQ_O
AU_PQ_tmp
AU_PQ_TARGET
AU_PIW_GAP
AU_PIW_tmp
// ⚠ AU_I_GAP / AU_Y_GAP / AU_PI_GAP / AU_U_GAP ARE NO LONGER DECLARED HERE. The SHARED BELIEF
// CORE supplies all four with production's own b_* laws (au_pac.mod:2075/2097/2103/2106) in
// place of the four DIAGONAL AR(1)s that stood here. A diagonal companion mints cross-state h
// of exactly zero (§1.-97), which is one of the three causes of this block's five
// order-of-magnitude `scale` misses. NONE of the core's equations is cherrypicked.
// ⭑ THE BLOCK'S OWN TARGET LAW, production's var_piQ_hat, as ONE state.
AU_PQ_HAT
// ⭑ M6 STAGE 4: production's report-only GDP-deflator activity Phillips (au_pac.mod:3454).
AU_PIQ_PHIL_REP
// ⭑⭑⭑ M6 STAGE 7 STEP D: production's tau_GST_gap, the LAST missing state of this block's
// belief vector (4.84 % of |h|). Two forms, the Zimic split — see the equations below.
AU_TAU_GST_GAP
AU_TAU_GST_tmp
// ⭑⭑ M6 STAGE 8 ITEM C: the BUSINESS-INVESTMENT DEFLATOR pair, au_pac.mod :3067 and :2310.
// See the [C] block at the foot of the model.
AU_PI_IB
AU_P_IB_L
// ⭑⭑⭑ LADDER ROW 2.3a (2026-09-03, PREREG_2_3A_PI_IH_FAMILY.md): production's HOUSING-INVESTMENT
// DEFLATOR family, au_pac.mod :3069 (pi_ih), :2317 (p_IH_level), :2320 (p_IH_star_level), plus the
// CONSUMPTION-DEFLATOR LEVEL :2297 (p_C_level) that the dwelling target's a_ih_pnew leg reads as
// (p_IH_level - p_C_level)/100. See the [IH] block at the foot of the model. INERT BY DESIGN: nothing
// outside the family reads any of the four until row 2.3b lands the a_ih_pnew leg (the dwelling
// block runs at PILOT 7a, BEFORE this block at 7c -- the §8.5 ordering fact 2.3b owns).
AU_PI_IH
AU_P_IH_L
AU_P_IH_STAR_L
AU_P_C_L
// ⭑⭑⭑ LADDER ROW 2.4a (2026-09-03, PREREG_2_4A_EXPORT_DEFLATOR_FAMILY.md): PHASE F, production's
// EXPORT-DEFLATOR family, au_pac.mod :3075 (p_X_star_level), :3078 (p_X_level), :3081 (pi_x). See the
// [X] block at the foot of the model. INERT BY DESIGN: production's only readers of p_X_level are the
// nominal-overlay reporting identities share_x_nom (:2567) and ln_XN (:2910), neither of which AUSPAC
// carries; nothing outside [X] reads any of the three.
// [superseded 2026-11-10, PROGRAMME XD (register §1.-1166)] AU_PI_X AU_P_X_L AU_P_X_STAR_L: the single export deflator. AU_P_X_L is now the
// AGGREGATE implicit deflator, an identity of the nominal layer (identities/model.inc), varexo here; AU_PI_X and AU_P_X_STAR_L retired.
// ⭑⭑⭑ PROGRAMME XD (row XD1): the export deflators BY TYPE, their targets and the four A$ driver levels they read.
AU_PI_XRES
AU_P_XRES_L
AU_P_XRES_STAR_L
AU_PI_XAG
AU_P_XAG_L
AU_P_XAG_STAR_L
AU_PI_XNR
AU_P_XNR_L
AU_P_XNR_STAR_L
AU_P_BULK_XD_L
AU_P_COM_XD_L
AU_P_FARM_XD_L
AU_P_PCM_XD_L
// ⭑ M6 STAGE 8 ITEM E: the two remaining price-level accumulators, au_pac.mod :2302 and :2614.
AU_P_M_L
AU_P_STAR_L
// ⭑⭑⭑ STAGE A (driver PHASE A1/A2, 2026-09-01): the three objects the AU_PQ SPLIT unblocked.
// See the [A] block at the foot of the model. All three are RESIDUAL-FREE.
AU_PQ_NM_CYC
AU_P_QNM_L
AU_P_IB_STAR_L
// ⭑⭑⭑ PHASE B (2026-09-01): production's NOMINAL FX LEVEL and the commodity price in AUD.
// au_pac.mod:2622-2627 and :2648. See the [PPP] block at the foot of the model.
AU_E_L
AU_PCM_AUD_L
// ⭑⭑⭑ LADDER ROW 2.1 (2026-09-03): the theta_rer FOLD, (AU_PCM_AUD_L - AU_PQ_NM_CYC)/100, the
// price host's RER/commodity error-correction gap (au_pac.mod:2211). RESIDUAL-FREE. See [RER]
// at the foot of the model. Built and reverted ALONE at C0A (§1.-263); lands here WITH the
// AU_PI_M composite (imports.mod), the joint stage §1.-266(5) scoped.
AU_RER_PQ_GAP
AU_RER_PQ_EQ   // ROW RE (R433): the fold the price law reads -- AU_RER_PQ_GAP net of the equilibrium rate's move from its reference
// ⭑⭑⭑ PHASE C STEP 1 (2026-09-02): production's IMPORT-PRICE BLOCK, au_pac.mod :2660,
// :3039, :3042, :3046, :3049, :3052, :3060. Seven equations, and every input was already
// live -- STAGE A supplied AU_PQ_NM_CYC / AU_P_QNM_L and PHASE B supplied AU_E_L /
// AU_PCM_AUD_L. See the [C] block at the foot of the model.
// [superseded 2026-09-03, ladder row 2.1] "AU_PI_M IS DELIBERATELY NOT TOUCHED AT THIS STEP. The
// family is INERT by construction so that STEP 2's flip carries an exact attribution (the §1.-251
// idiom)." -- TRUE at STEP 1; the flip has now LANDED: AU_PI_M is the live composite
// au_wm_ne*AU_PI_M_NE + au_wm_e*AU_PI_M_E in imports.mod, its history composed in prices.m.
AU_P_FUEL_AUD_L
AU_P_M_NE_STAR_L
AU_PI_M_NE
AU_P_M_NE_L
AU_P_M_E_STAR_L
AU_PI_M_E
AU_P_M_E_L
// ⭑⭑⭑ STAGE 1 — THE MINING VA DEFLATOR (2026-09-02). au_pac.mod:2453 and :2405.
// ⭐⭐⭐ WHY IT MATTERS AND WHY IT IS HERE: §1.-270 measured that AUSPAC's missing ToT impact
// impulse is exactly this object. Production's pi_Q_m reads eps_tot_perm DIRECTLY and
// contemporaneously -- its own comment reads "a permanent ToT shift durably lifts the mining VA
// deflator" -- and it is the entry point by which a commodity boom reaches production's price
// system. AUSPAC had NO mining VA deflator at all, so a boom reached its prices only through
// the exchange rate, which is why the certified piQ spikes +1.1888 @Q1 against AUSPAC's
// substitute at -0.0223.
// ⛔ INERT BY CONSTRUCTION, AND THAT IS THE DESIGN: nothing reads either object yet. [superseded] NL7-F2 2026-09-27: AU_PI_Q_M is now read by AU_P_QM_L, which is read by AU_VN_M. The
// consumer is pQ_level -> piQ, which needs four ENDOGENOUS VA-share equations and collides with
// the standing pQ_level -> AU_PQ SUBST ruling. §1.-251's idiom, as PHASE C STEP 1 used it.
// ⛔ HOME: pi_Q_m reads e_level, and AU_E_L is built by PHASE B in THIS block at PILOT step 7c;
// mining runs at step 5 where it does not exist yet. prices is the first block where all three
// inputs are live -- the same reason PHASE B and STEP 1 live here.
AU_PI_Q_M
AU_P_QM_L
// ⭑⭑⭑ STAGE 2 — THE CPI's FOOD AND ENERGY COMPONENTS (2026-09-02). au_pac.mod:2653, :3290,
// :3293, :3296, :3302, :3305, :3308. Prereg PREREG_CPI_COMPONENTS.md.
// ⭐⭐⭐ WHY: §1.-272 decomposed the certified cpi_inflation_qtr_pp leg on a PRODUCTION run
// (residual ~1e-17) and found it is pi_au, a FOUR-COMPONENT aggregate whose ENTIRE +0.1965 Q1
// spike is FOOD (+0.1055) and ENERGY (+0.1335), against CORE at -0.0424. And pi_au_core IS
// pi_c -- the equation this block's AU_CPI already models, both -0.0610 at Q1. ⇒ THE AUSPAC IS
// NOT WRONG-SIGNED ON THE OBJECT IT MODELS; it has no food or energy component at all, and the
// parity leg has been comparing a CORE-shaped CPI against production's HEADLINE.
// ⛔ INERT BY CONSTRUCTION: nothing reads AU_PI_AU_EN or AU_PI_AU_FOOD yet. [superseded] NL7-F2 2026-09-27: STAGE 3 landed -- both are now read by AU_PI_AU (STAGE 3a), beside their own level accumulators. The aggregate pi_au
// and the AU_PQ repoint are STAGE 3. §1.-251's idiom, as PHASE C STEP 1 and STAGE 1 used it.
AU_P_OIL_AUD_L
AU_P_EN_STAR_L
AU_PI_AU_EN
AU_P_EN_L
AU_P_FOOD_STAR_L
AU_PI_AU_FOOD
AU_P_FOOD_L
// ⭑⭑⭑ STAGE 3a — THE pi_au AGGREGATE (2026-09-02). au_pac.mod:3063, :3314, :2293.
// ⛔ PURELY ADDITIVE: AU_CPI is NOT touched, so nothing live reads any of these three and the [superseded] NL7-F2 2026-09-27, STAGE 3b: AU_CPI (AU_PQ) now reads AU_PI_AU -- all three are live.
// stage is INERT. STAGE 3b is the one-line repoint that makes AU_PQ read AU_PI_AU, and it
// carries the entire attribution. §1.-251's idiom, fourth use this session.
AU_PI_C
AU_PI_AU_CORE
AU_PI_AU
AU_PI_AU_RENT   // ROW SP.DN6 (R349, register 1.-1038): the CPI rent leg as a named object, PERCENT
// ---- T9 TRANCHE 2: the two NOMINAL expenditure levels whose deflator this block has ----
AU_MN_L
AU_IBN_L
// ---- T13: the GOVERNMENT-DEFLATOR CASCADE, four rows, one chain ----
// ---- T15: AU_PI_W_M, the MINING sibling of AU_PI_W_NMK ----
AU_PI_W_M
AU_PI_W_NMK
AU_PI_G
AU_P_QG_L
AU_GN_L
// ---- LADDER ROW 2.6 (2026-09-03, §1.-300): three nominal levels [F3]-[F5] + the tradables pair [T] ----
AU_XN_L
AU_CN_L
AU_IHN_L
AU_PI_AU_TRAD
AU_PI_AU_NONTRAD
;

varexo
AU_PITAR_DEV   // ROW N3.1: the inflation target's deviation from au_pi_ss, %/q -- IDENTICALLY ZERO in history and on every baseline
AU_PTREND_L    // ROW DF (ruling R427, register §1.-1158): the trend price level (simulation/identities owns it), a FOREIGN READ for the export target's mining leg
AU_P_QDW_LEVEL // ROW DF (ruling R427, register §1.-1158): the dwelling VA price level (dwelling owns it), a FOREIGN READ for the consumption target's dwelling leg
// ⭑⭑ PHASE B. res_AU_E_L is production's OWN eps_e_lvl (au_pac.mod:2623) under AUSPAC's
// residual naming. AU_S_BAR and AU_PCM_F_L are FOREIGN READS declared exogenous HERE so this
// block compiles standalone (trap 35/41); financial.m owns the first and mining.m the second,
// and BOTH ARE CHERRYPICKED BY THEIR OWNERS, so aggregate() resolves them ENDOGENOUS in the
// joint model.
// ⚠ AU_S_GAP IS DELIBERATELY ABSENT FROM THIS LIST: belief_core_decl.inc:34 ALREADY DECLARES IT
// (with a trailing comment, which is how a `^NAME$` grep misses it), and this block includes that
// file at the @#include below. Declaring it again is a duplicate-declaration error.
res_AU_E_L
AU_S_BAR
AU_S_BAR_REF   // ROW RE (R433, register §1.-1165): AU_S_BAR on history (build_dbase.m), held at launch on the projection -- the RER leg's reference
AU_PCM_F_L
// ⭑⭑ STAGE 1 (the mining VA deflator): a FOURTH foreign read on the same footing. mining owns
// AU_PCOM_BAR and cherrypicks it, so aggregate() resolves it ENDOGENOUS in the joint model
// (verified: consumption_joint.mod carries one AU_PCOM_BAR equation and no varexo entry).
// ⚠ AU_DPCOM is DELIBERATELY ABSENT from this list -- belief_core_decl.inc:38 already declares
// it, and the @#include below brings that in. Declaring it again is a duplicate-declaration
// error, exactly as the AU_S_GAP note above records.
// REVIEW ROW 1.1 (2026-11-10): AU_PCOM_BAR is no longer read here (the mining VA deflator reads dAU_PCOM_L), so its declaration is removed.
// ⭐ ROW M9a (ruling R416, register §1.-1142/-1144; review M9): AU_XUSD_W, the cross-rate wedge (FRACTION), a foreign read on the same footing. The identities layer
// declares it exogenous in the joint (simulation/identities/exogenous.inc); financial.m builds its history (R368).
AU_XUSD_W
// ⭑⭑ STAGE 3a: a SIXTH foreign read. dwelling owns AU_PI_Q_DW and cherrypicks it (the
// coverage pin adjudicates pi_Q_dw -> AU_PI_Q_DW as PORT), so aggregate() resolves it
// ENDOGENOUS in the joint model. The rent leg of pi_au is (pibar_au + pi_Q_dw), production's
// own SS-exact form, so this block must be able to read it.
AU_PI_Q_DW
// ⭑⭑ STAGE 2: a FIFTH foreign read. mining owns AU_P_OIL_USD_L and cherrypicks it, so
// aggregate() resolves it ENDOGENOUS in the joint model (verified: consumption_joint.mod
// carries one AU_P_OIL_USD_L equation and no varexo entry).
AU_P_OIL_USD_L
// ⭑⭑ PHASE C STEP 1: a THIRD foreign read on the same footing as AU_PCM_F_L above.
// AU_P_FUEL_USD_L is mining.m's (mining.mod:452) and is IN MINING'S CHERRYPICK LIST
// (mining.m:547), so aggregate() resolves it ENDOGENOUS in the joint model; it is declared
// exogenous HERE only so this block compiles standalone (trap 35/41).
AU_P_FUEL_USD_L
// ⭑ M6 STAGE 1: AU_Y_GAP IS GONE FROM THIS BLOCK. Its last reader was the host's short-run gap
// leg, which now reads AU_YHAT_NM_DEM -- production's own object at that site. A declared-but-
// unread exogenous is a HARD Dynare ERROR, which is the free liveness check that proves the
// repoint reached every reader rather than most of them.
AU_YHAT_NM_DEM
AU_W
AU_PROD_LAB   // ROW 11.26 (R63): [superseded] AU_PROD_TR
AU_RKB_GAP
// ⭑ M6 STAGE 4: AU_Y_GAP RETURNS TO THIS BLOCK, AND IT IS READ. §1.-189 removed it when its last
// reader was repointed, on the rule that a declared-but-unread exogenous is a HARD Dynare error
// and therefore a free liveness check. production's piQ_phil_rep reads yhat_au -- the AGGREGATE
// output gap -- so the declaration comes back with a reader, not ahead of one.
AU_Y_GAP
// ⭑ T9 TRANCHE 2: the two REAL expenditure levels the nominal rows below multiply by a
// deflator. Both are built in data/build_dbase.m (:307 imports, :890 total business
// investment), so a COLD pilot has their histories here even though imports.mod and
// exports.mod -- which carry their LAWS in the joint model -- run after this block.
AU_M
AU_IB
// ⭑ T13: government final consumption, read by AU_GN_L. build_dbase.m:328, so cold-safe here
// even though fiscal.mod -- which carries its LAW in the joint model -- runs after this block.
AU_G
// ⭑ ROW 2.6 [F3]-[F5]: the three REAL levels the new nominal rows multiply by a deflator. All three
// are build_dbase.m series (AU_X :893, AU_HH_COR :890, AU_IH :891), so a COLD pilot has their
// histories here even though exports.mod / consumption.mod / dwelling.mod carry their LAWS.
// AU_S_GAP, AU_DPCOM, AU_PIBAR and AU_PI_M, which [T1] reads, come from belief_core_decl.inc.
AU_X
AU_HH_COR
AU_IH
// ⭑ T15: the mining-capex wage-spillover leg's two inputs. Both build_dbase.m series
// (AU_IB_M :837, AU_DLN_KM :867), so cold-safe here even though mining.mod runs after.
AU_IB_M
AU_DLN_KM
res_AU_PI_W_M
res_AU_PI_W_NMK
res_AU_PI_G
res_AU_PI_Q_M
res_AU_PI_AU_EN
res_AU_PI_AU_FOOD
// ⭑⭑⭑ PQ1 — RENAMED FROM res_AU_PQ, AND THE RENAME IS LOAD-BEARING RATHER THAN TIDY.
// build_joint_mce.m:140 builds the full-MCE variant by splicing PE_MCE_<host> in beside
// `+res_<host>`, so it REQUIRES the host's residual to be named after the host. With the host
// moved to AU_PQ_NM and its residual still called res_AU_PQ, the splice found nothing and BOTH
// the PF battery and the RB3A probe ABORTED on
//     build_joint_mce: could not splice PE_MCE_AU_PQ_NM into its host
// ⭐ THAT ASSERT IS THE ONLY THING THAT CAUGHT IT: the backward model compiled, the pilot gate
// passed ALL, and every BGP wall passed, because nothing in the R0 path cares what a residual is
// called. The guard was right and the port was wrong.
// ⛔ AND res_AU_PQ IS NOT RECYCLED FOR THE CPI. The obvious-looking move — give AU_PQ's new law
// the name res_AU_PQ, since res_<var> is the convention — would leave every existing reference
// to res_AU_PQ (auspac_baseline's carry set, tot_parking's T7-D ledger, two probe mirrors, three
// delete lists) SILENTLY POINTING AT A DIFFERENT OBJECT. Retiring the name entirely means a
// missed site fails LOUDLY instead. The family was enumerated and updated in one edit:
// prices.mod, prices.m, gates/pilot_gate.m, parity/auspac_baseline.m, parity/tot_parking.m,
// probes/{res_window,baseline_residual,p60_nan,pigap_channel}_probe.m.
res_AU_PQ_NM
// ⭑ PQ1: the CPI law's own residual, on AU_PQ. Distinct object from res_AU_PQ_NM above, which
// belongs to the PAC host and moved to AU_PQ_NM with it.
res_AU_PQ_C
res_AU_PQ_O
res_AU_PIW_GAP
res_b_pqhat
// ⭑ M6 STAGE 7 STEP D: shared by BOTH tau_GST forms, exactly as res_c_taupayg is shared by
// AU_TAU_PAYG_GAP and AU_TAU_PAYG_LIVE (consumption.mod:422/431). Zero by construction: the
// history is generated by the LIVE law itself, so that law fits it exactly.
res_pq_taugst
// ⭑ M6 STAGE 8 ITEM C: production's eps_pib (au_pac.mod:3067).
res_AU_PI_IB
// ⭑ LADDER ROW 2.3a: production's eps_pih (au_pac.mod:3069). Identically ZERO by construction --
// pi_ih has NO data, its history is GENERATED by the ported law (the res_AU_PI_IB idiom).
res_AU_PI_IH
// ⭑ LADDER ROW 2.4a: production's eps_px (au_pac.mod:3081). Identically ZERO by construction --
// pi_x has NO data, its history is GENERATED by the ported law (the res_AU_PI_IB / res_AU_PI_IH idiom).
// [superseded 2026-11-10, PROGRAMME XD (register §1.-1166)] res_AU_PI_X. The three typed laws' residuals (data minus the law, prices.m):
res_AU_PI_XRES
res_AU_PI_XAG
res_AU_PI_XNR
// PROGRAMME XD: the two new export-price drivers (EXOGENOUS: data on history, held at launch), the real US$ commodity price (mining.mod's;
// endogenous in the joint) and the aggregate export deflator (identities/model.inc's; endogenous in the joint), read here by AU_XN_L.
AU_PBULK_W
AU_P_FARM_USD_L
AU_PCOM_L
AU_P_X_L
// ⭑⭑⭑ PHASE C STEP 1: production's eps_pm_ne (au_pac.mod:3042) and eps_pm_e (:3052).
// Both identically ZERO by construction -- the histories are generated by the ported laws
// themselves (the res_AU_PI_IB / res_pq_taugst idiom, prices.m).
// ⭑ STAGE 3a: production carries eps_pc on pi_c and eps_pi on pi_au_core, so the joint model
// gets both shocks. Their HISTORIES are identically ZERO (AG-C5) -- the res_AU_PI_IB /
// res_AU_PI_M_NE idiom: the law generates the history, the residual exists for the model.
res_AU_PI_C
res_AU_PI_AU_CORE
res_AU_PI_AU_RENT   // ROW SP.DN6 (R349): the rent leg's data gap -- zero in projection, CPI rents minus (AU_PIBAR + AU_PI_Q_DW) on history
res_AU_PI_M_NE
res_AU_PI_M_E
;

parameters
// ⭑⭑⭑ PQ1 -- production's pi_c law (au_pac.mod:3063), five coefficients.
// ⛔⛔ THE au_pc_* FAMILY NAMES ARE NOT PRODUCTION'S, AND CHECK D IS WHY -- the SAME reason
// this file already records for au_piss_au. The natural transliterations COLLIDE as
// SHORT-INSIDE-LONG substrings with parameters AUSPAC already has:
//     au_rho_pc       is inside the existing au_rho_pcom   (3 uses, the commodity-price AR)
//     au_w_c_nm_core  contains the existing au_w_c         (11 uses)
//     au_w_c_nmk_core contains the existing au_w_c
// Check D FAILED on all three on the first pass. ⭐ IT WAS FIXED BY RENAMING, NOT BY PINNING:
// the pin exists for collisions that CANNOT be avoided, and these can. A pinned collision
// leaves the hazard live for the next regex that touches au_w_c.
// au_pc_omega and au_pc_gst carry NO collision -- they are renamed so that all five
// coefficients of AU_CPI read as one family, which is the property a reader needs here.
// Every one is still READ from production by pprod(); only AUSPAC-side SPELLING differs.
//   au_pc_rho <- rho_pc | au_pc_omega <- omega_pc | au_pc_w_nm <- w_c_nm_core
//   au_pc_w_nmk <- w_c_nmk_core | au_pc_gst <- alpha_GST Every one is READ from
// the compiled production model by prices.m via pprod() and asserted at 1e-12; the literals below
// are PLACEHOLDERS the estimator overwrites, never the values the model runs.
// ⛔ THE TWO NESTS SUM TO ONE AND THAT IS LOAD-BEARING, NOT TIDY:
//   (1-au_pc_omega)*(au_pc_w_nm + au_pc_w_nmk) + au_pc_omega == 1
// is what gives the CPI a steady state equal to every other deflator's. prices.m CONTROL PQ1-D
// asserts it at 1e-12; without it the model has no BGP and every wall below is meaningless.
au_pc_rho
au_pc_omega
au_pc_w_nm
au_pc_w_nmk
au_pc_gst
au_gstpt_sr
au_gstpt_lr
au_pc_en
au_pc_food
au_b_ecm_pc
au_pc_lvl0
au_pc_alpha    // ROW DF (ruling R427, register §1.-1158): consumption deflator, market VA inflation (ESTIMATED)
au_pc_sm       // ROW DF (ruling R427, register §1.-1158): consumption deflator, import inflation (ESTIMATED)
au_pc_wn       // ROW DF (ruling R427, register §1.-1158): consumption target, non-market VA content (IO bridge n_c)
au_pc_wdw      // ROW DF (ruling R427, register §1.-1158): consumption target, dwellings VA content (IO bridge dw_c)
au_pc_wl       // ROW DF (ruling R427, register §1.-1158): consumption target, imports + net product taxes (IO bridge leak_c)
// ROW AMR (the AUS-M remainder, register §1.-1246): the MINING and NON-MARKET VA content the DF targets folded into the market weight (IO bridge)
au_pc_wmn      // ROW AMR: consumption target, mining VA content (IO bridge mn_c)
au_pib_wmn     // ROW AMR: business-investment target, mining VA content (IO bridge mn_ibx)
au_pib_wnk     // ROW AMR: business-investment target, non-market VA content (IO bridge n_ibx)
au_pih_wmn     // ROW AMR: dwelling-investment target, mining VA content (IO bridge mn_ih_io)
au_pih_wnk     // ROW AMR: dwelling-investment target, non-market VA content (IO bridge n_ih_io)
au_rp_qm0      // ROW AMR: the mining VA price relative to the market VA price in the FIRST history quarter (a DECLARED NORMALISATION, prices.m)
au_rp_qg0      // ROW AMR: the non-market VA price relative to the market VA price in the FIRST history quarter (a DECLARED NORMALISATION, prices.m)
// [superseded 2026-11-10, PROGRAMME XD (register §1.-1166)] au_px_wqm au_px_wm au_px_sqm au_px_sm (ROW DF's single export law). The typed laws:
au_pxr_wb      // PROGRAMME XD (row XD1): resource target, weight on the A$ bulk price (DOLS) -- prices.m overwrites (ESTIMATED)
au_pxr_rho     // PROGRAMME XD (row XD1): resource deflator, own lag -- prices.m overwrites (ESTIMATED)
au_pxr_b0      // PROGRAMME XD (row XD1): resource deflator, the A$ bulk-price change -- prices.m overwrites (ESTIMATED)
au_pxr_b1      // PROGRAMME XD (row XD1): resource deflator, the A$ bulk-price change lagged -- prices.m overwrites (ESTIMATED)
au_pxr_ecm     // PROGRAMME XD (row XD1): resource deflator, EC -- prices.m overwrites (ESTIMATED)
au_pxa_wf      // PROGRAMME XD (row XD1): farm target, weight on the A$ world farm price (DOLS) -- prices.m overwrites (ESTIMATED)
au_pxa_wc      // PROGRAMME XD (row XD1): farm target, weight on the A$ competitor price (DOLS) -- prices.m overwrites (ESTIMATED)
au_pxa_rho     // PROGRAMME XD (row XD1): farm deflator, own lag -- prices.m overwrites (ESTIMATED)
au_pxa_f0      // PROGRAMME XD (row XD1): farm deflator, the A$ farm-price change -- prices.m overwrites (ESTIMATED)
au_pxa_c0      // PROGRAMME XD (row XD1): farm deflator, the A$ competitor-price change -- prices.m overwrites (ESTIMATED)
au_pxa_c1      // PROGRAMME XD (row XD1): farm deflator, the A$ competitor-price change lagged -- prices.m overwrites (ESTIMATED)
au_pxa_ecm     // PROGRAMME XD (row XD1): farm deflator, EC -- prices.m overwrites (ESTIMATED)
au_pxn_wc      // PROGRAMME XD (row XD1): non-resource target, weight on the A$ competitor price (DOLS) -- prices.m overwrites (ESTIMATED)
au_pxn_wm      // PROGRAMME XD (row XD1): non-resource target, weight on the A$ all-items commodity price (DOLS) -- prices.m overwrites (ESTIMATED)
au_pxn_wf      // PROGRAMME XD (row XD1): non-resource target, weight on the A$ world farm price (DOLS) -- prices.m overwrites (ESTIMATED)
au_pxn_rho     // PROGRAMME XD (row XD1): non-resource deflator, own lag -- prices.m overwrites (ESTIMATED)
au_pxn_c0      // PROGRAMME XD (row XD1): non-resource deflator, the A$ competitor-price change -- prices.m overwrites (ESTIMATED)
au_pxn_m0      // PROGRAMME XD (row XD1): non-resource deflator, the A$ commodity-price change -- prices.m overwrites (ESTIMATED)
au_pxn_f0      // PROGRAMME XD (row XD1): non-resource deflator, the A$ farm-price change -- prices.m overwrites (ESTIMATED)
au_pxn_ecm     // PROGRAMME XD (row XD1): non-resource deflator, EC -- prices.m overwrites (ESTIMATED)
// ⭑ STAGE 1 (the mining VA deflator): rho_pQm / alpha_pQm / alpha_pQm1, au_pac.mod:2453.
// ⚠⚠ RENAMED, AND NOT FOR TIDINESS: production's OWN `alpha_pQm` is a SUBSTRING of its OWN
// `alpha_pQm1`, so a verbatim port would leave the second coefficient unreachable under
// dyn_ols's substring resolution (Check D) -- the b_sr_pm / b_sr_pm_e collision STEP 1 hit, in
// the same family. au_pqm_alpha0 and au_pqm_alpha1 are not substrings of each other; CONTROL
// MQ-C4 sweeps the live list in BOTH directions rather than trusting this note.
au_pqm_rho
au_pqm_alpha0
au_pqm_alpha1
// ⭑ STAGE 2: the food and energy component coefficients (au_pac.mod:3290-3312). Grouped by
// family so the two triples read as two objects; CONTROL EF-C7 sweeps the live list in BOTH
// directions AND the six against each other, which is the case production's own names fail
// elsewhere in this file (b_sr_pm inside b_sr_pm_e).
au_en_omega au_en_rho au_en_ecm
au_food_omega au_food_rho au_food_ecm
// ⭑ STAGE 3a: the four CPI aggregate weights (au_pac.mod:2293). The fourth is DERIVED as
// (1 - the three) exactly as production writes it, so only three are declared.
au_cpi_w_food au_cpi_w_en au_cpi_w_rent
// ⭑ ROW 2.6 [T]: the tradables-inflation proxy's four constants (au_pac.mod:3319 / :3322), READ via
// pprod and asserted to 1e-12 (prices.m R26-C7). au_cpi_trad_w is production's w_cpi_trad; it is NOT
// named au_w_cpi_trad because au_w_c is a SUBSTRING of that name and dyn_ols resolves by substring
// (Check D) -- caught by the pre-build sweep, not by a battery.
au_delta_trad_pm au_delta_trad_pcom au_delta_trad_s au_cpi_trad_w
au_pq_o_drift
au_pq_o_ar_L1
au_pq_c0   // ROW WP3 (rulings R423/R424, register §1.-1153/-1154)
au_pq_pitar   // ROW WP3 (rulings R423/R424, register §1.-1153/-1154): the FR-BDF anchor term's coefficient, DERIVED in prices.m
// production's var_pi_w_gap (aux_pQ_nm.mod:203-204) replaces the bare AR(1) au_piw_ar_L1.
au_piw_rho
au_piw_pi
au_piw_u
// production's var_piQ_hat (aux_pQ_nm.mod:211-212), leg by leg.
au_pq_hat_rho
au_pq_hat_y
au_pq_hat_i
au_pq_hat_pi
au_pq_hat_u
au_pq_hat_w
// ⭑ M6 STAGE 7 STEP D: production's a_pQ_GST leg + the two coefficients of tau_GST_gap's own law.
au_pq_hat_gst
au_tau_gst_rho
au_tau_gst_y
au_pq_hat_tw
@#for el in pac_params
@{el}
@#endfor

au_pq_ygap_sr
au_pq_uck_sr
// ⭑ LADDER ROW 2.1: theta_rer, PORTED 1:1 (the /100 bridge is INSIDE the fold's definition).
// Named au_pq_rer, NOT au_theta_rer: the latter is a SUBSTRING of the existing au_theta_rer_com
// and dyn_ols resolves by substring (Check D) -- renaming beats pinning (the au_pib_wq precedent).
au_pq_rer
// ⭑ M6 STAGE 4: production's report-only deflator Phillips (au_pac.mod:3454). Placeholders only —
// prices.m overwrites all three from model_object.json and asserts each to 1e-12.
au_lambda_yed
au_theta_yed
au_gamma_yed_w
// ⭑ M6 STAGE 8 ITEM C: the BI-deflator law (au_pac.mod:3067) and the trending offset of its
// level accumulator (:2310). Placeholders only — prices.m overwrites all four from
// model_object.json via pprod and asserts each to 1e-12.
au_rho_pib
au_alpha_pib
au_beta_pib_m
au_piss_au
// ⭑⭑ STAGE A: the two constants of the ECM leg [C] had to DROP until AUSPAC had a VA
// deflator. Placeholders only — prices.m overwrites both from model_object.json via pprod
// and asserts each to 1e-12. ⚠ NAMED `au_pib_wq`, NOT `au_omega_pib`: the latter is a
// SUBSTRING of the existing `au_omega_pibar` and dyn_ols resolves parameter names by
// substring (Check D). This follows the au_piss_au/au_piss_us precedent three lines below —
// renaming beats pinning when a clean name exists.
au_pib_wq
au_b_ecm_pib
// ⭑ LADDER ROW 2.3a: the pi_ih law's five coefficients (au_pac.mod:1440-1455). Placeholders only --
// prices.m overwrites all five from model_object.json via pprod and asserts each to 1e-12, AND
// asserts beta_pih_m < 0 (production's import leg on this deflator is NEGATIVE: a sign no magnitude
// gate catches). Named au_pih_wq for omega_pih on the au_pib_wq precedent (Check D substring hazard
// against au_omega_pibar). Sweep on auspac_model_object.json before writing: no substring relation.
au_rho_pih
au_alpha_pih
au_beta_pih_m
au_pih_wq
au_b_ecm_pih
// [superseded 2026-11-10, PROGRAMME XD (register §1.-1166)] LADDER ROW 2.4a's ported pi_x coefficients au_rho_px au_alpha_px au_px_wva au_b_sr_px au_b_ecm_px.
// SUPERSEDED 2026-11-05, ROW RX1 (R409, §1.-1131): au_lambda_ppp, the PPP-anchor speed, RETIRED -- the nominal law is the real-rate identity in differences.
// ---- T13: the four government-deflator cascade constants. ALL READ from production via
// pprod() and asserted to 1e-12 in prices.m; two of them are ZERO and are written OUT rather
// than folded away (trap 11), so the equations keep production's shape and CONTROL T13-C3
// FIRES the day production moves either off zero.
// ---- T15: the mining wage satellite's two constants (READ from production) ----
au_rho_wm
au_theta_wm
au_rho_wnmk
au_alpha_pg
au_rho_pg
au_prod_pub
au_pg_eff_on   // ROW PG (2026-11-21): 1 = the non-market price law reads the efficient wage (FR-BDF wp736 eq. 92); set in prices.m
// ⭑⭑⭑ PHASE C STEP 1: the import-price block's ten constants. ALL placeholders — prices.m
// overwrites each from model_object.json via pprod() and asserts to 1e-12.
// ⛔⛔ THE NAMES ARE NOT PRODUCTION'S, AND CHECK D IS WHY — PRODUCTION'S OWN NAMES COLLIDE.
// `b_sr_pm` is a SUBSTRING of `b_sr_pm_e`, and `beta0_pm` of `beta0_pm_e`. dyn_ols resolves
// parameter names by substring, so ported verbatim the energy leg's two constants would be
// unreachable behind the non-energy leg's. The au_pib_wq / au_pq_rer precedent, third and
// fourth use: renaming beats pinning when a clean name exists.
// ⚠ AND THE NEW NAMES ARE TESTED AGAINST EACH OTHER TOO (§7.8), not only against what exists:
// prices.m's CONTROL C1-C6 asserts no new name is a substring of ANY other compiled parameter
// in BOTH directions, over the live parameter list rather than by eye.
au_pmne_rho
au_pmne_alpha
au_pmne_sr
au_pmne_ecm
au_pmne_w
au_pme_rho
au_pme_alpha
au_pme_sr
au_pme_ecm
au_pme_w
au_m9b_lvl
au_xd_lvl
;

// ---- THE SHARED BELIEF CORE (register 1.-173): 88 % of the belief layer is the SAME states
// rebuilt six times, so it is built ONCE and included. GENERATED from the compiled production
// model by auspac/aux/make_belief_core.py -- never edited here. decl/vals/eqns are THREE
// includes and all three are required: eqns alone gives "Unknown symbol: AU_Y_GAP".
@#include "belief_core_decl.inc"

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

au_pq_o_drift      = 0.00625;   // ROW WP3 (rulings R423/R424, register §1.-1153/-1154): ESTIMATED again in prices.m [superseded: IMPOSED = au_piss_au/100, the CYC identity]
au_pq_o_ar_L1      = 0.0;       // ROW WP3 (rulings R423/R424, register §1.-1153/-1154): ESTIMATED again in prices.m [superseded: IMPOSED = 0]
au_pq_c0           = 7.76;      // ROW WP3 (rulings R423/R424, register §1.-1153/-1154): SET by prices.m, the mean markup over the OLS range
au_pq_pitar        = 0;         // ROW WP3 (rulings R423/R424, register §1.-1153/-1154): SET by prices.m after the final mint (dynamic homogeneity in the inflation target)
// M2: production's own belief laws replace the five diagonal AR(1) speeds that stood here.
// Placeholders only -- prices.m SETS every one, from the compiled model where it exists and from
// the READ-ONLY companion (with a self-asserting guard) where production never compiled it.
au_piw_rho = 0.21;  au_piw_pi = 0.35;  au_piw_u = -0.05;
au_pq_hat_rho = 0.334;  au_pq_hat_y = 0.043;  au_pq_hat_i = -0.021;
au_pq_hat_pi  = 0.007;  au_pq_hat_u = -0.021;  au_pq_hat_w = 0.4367;   // RV2.6: placeholder set to the reference's a_pQ_u (prices.m overwrites it); it read -0.00021, 100x off
au_pq_hat_gst = 0;  au_tau_gst_rho = 0.90;  au_tau_gst_y = 0;   // ROW FC2: au_tau_gst_y IMPOSED 0 (prices.m sets it); [superseded 2026-11-14] alpha_tau 0.05. ROW AU2.F6 (2026-11-15, audit 2: research/model_build/programmes/close_out_2026-11-13/evidence/audit2/FINDINGS.md): au_pq_hat_gst IMPOSED 0 (prices.m sets it); [superseded 2026-11-15, row AU2.F6] a_pQ_GST 0.05
// The ll component's target weight: production's companion target IS piQ_hat, so it is 1 by
// construction -- but written as a NAMED parameter, not a literal, so pilot_gate's WALL 6 (the
// AUSPAC-side zero-loaded-channel guard) can read this channel as it reads every other block's.
// ⭑ It also carries the ONE host-unit bridge this block needs: production's piQ_hat is PERCENT
// (pQ_level_nm, au_pac.mod:2211, + pi_ss_au = 0.625 %/q) and AUSPAC's target is a LOG LEVEL
// (fraction), so au_pq_hat_tw = 0.01. This is the same class error Check B itself carried until
// 2026-08-26, and it is the reason this block read 100x small.
au_pq_hat_tw = 0.01;
// au_price_tar_const RETIRED (ledger row 11.14, 2026-09-13): the ULC markup has no reader once the
// target's trend half is production's de-drifted price path (AU_PRICE_TARGET below).

// ⭑ PQ1 placeholders. prices.m overwrites all five from the compiled production model.
// ⚠ WRITTEN TO THE COMPILED MODEL'S OWN PRECISION, NOT ROUNDED. The first pass typed 0.66 /
// 0.22 / 0.85 / 0.15 and CONTROL PQ1-E FIRED on four of the five (au_pc_rho at 1.362e-03
// relative against a 1e-03 threshold). That is the guard working as designed: a placeholder's
// only job is to make a TYPO visible, so it has to sit inside the typo threshold to begin with.
// Kept in the record rather than silently corrected.
au_pc_rho        = 0.6609;
au_pc_omega      = 0.2162;
au_pc_w_nm   = 0.8484;
au_pc_w_nmk  = 0.1516;
au_pc_gst     = 0.05;
au_gstpt_sr   = 0.417;   // ROW GST (programme A3): impact GST pass-through into the consumption deflator; ESTIMATED in prices.m ROW DF (3a) on the raw rate, this is the placeholder
au_gstpt_lr   = 1;       // ROW GST: long-run GST pass-through, IMPOSED (the budget books the whole gap on nominal consumption; FR-BDF wp736 eq. 78)
au_pc_en      = 0.0426;   // R381: ESTIMATED, HFCE IPD history ex-2020-21, t 6.36 (pc_hfce_tier0.m)
au_pc_food    = 0.0801;   // R381: ESTIMATED, HFCE IPD history ex-2020-21, t 3.27 (pc_hfce_tier0.m)
au_b_ecm_pc   = 0.03;   // ROW N3.3: = b_ECM_pc, READ by prices.m (PQ1-E)
au_pc_lvl0    = 0;      // ROW N3.3: the level gap's LAUNCH value, a DECLARED NORMALISATION written by prices.m from its own series
// ROW DF (ruling R427, register §1.-1158): placeholders at the Tier 0 values (evidence/df_tier0.txt); prices.m's DF section ESTIMATES / reads each one and sets it.
au_pc_alpha   = 0.297;
au_pc_sm      = 0.021;
au_pc_wn      = 0.079612;
au_pc_wdw     = 0.176550;
au_pc_wl      = 0.229063;
// ROW AMR (register §1.-1246): placeholders at the IO bridge values; prices.m's DF section reads each from data/io_bridge_coefficients.csv and sets it,
// and sets the two relative-price constants from its own series (the first history quarter, so each new leg is zero where the investment families launch).
au_pc_wmn     = 0.010275;
au_pib_wmn    = 0.024843;
au_pib_wnk    = 0.016901;
au_pih_wmn    = 0.019960;
au_pih_wnk    = 0.013869;
au_rp_qm0     = 0;
au_rp_qg0     = 0;
// PROGRAMME XD (row XD1) placeholders (the Tier 0 estimates, DESIGN.md §1) -- prices.m overwrites every one.
au_pxr_wb     = 0.894;
au_pxr_rho    = 0.35;
au_pxr_b0     = 0.63;
au_pxr_b1     = -0.22;
au_pxr_ecm    = 0.095;
au_pxa_wf     = 0.639;
au_pxa_wc     = 0.32;
au_pxa_rho    = 0.23;
au_pxa_f0     = 0.21;
au_pxa_c0     = 0.52;
au_pxa_c1     = -0.26;
au_pxa_ecm    = 0.4;
au_pxn_wc     = 0.232;
au_pxn_wm     = 0.077;
au_pxn_wf     = 0.168;
au_pxn_rho    = 0.07;
au_pxn_c0     = 0.22;
au_pxn_m0     = 0.1;
au_pxn_f0     = 0.03;
au_pxn_ecm    = 0.076;

// M6 STAGE 8 ITEM C placeholders — prices.m overwrites every one from the compiled model.
// ⛔ THE NAME IS au_piss_au AND NOT au_pi_ss_au, AND CHECK D IS WHY. fiscal.mod already
// declares au_pi_ss, which is a SHORT-INSIDE-LONG substring of au_pi_ss_au -- the DANGEROUS
// direction, because dyn_ols resolves parameter names by substring. mining.mod:461 already
// carries au_piss_us for production's pi_ss_us, so this follows AUSPAC's existing sibling
// rather than adjudicating a new hazard: renaming beats pinning when a clean name exists.
au_rho_pib    = 0.4659;
au_alpha_pib  = 0.0;
au_beta_pib_m = 0.0927;
au_piss_au   = 0.625;
au_pib_wq     = 0.678;    // = omega_pib   (compiled, exact)
au_b_ecm_pib  = 0.07;     // = b_ECM_pib   (compiled, exact — NOT zero, which is the whole point)
// ⭑ LADDER ROW 2.3a placeholders -- OVERWRITTEN by prices.m from model_object.json.
au_rho_pih    = 0.356;    // = rho_pih
au_alpha_pih  = 0.256;    // = alpha_pih   (LIVE and material -- PHASE E's open decision, settled by STEP 1's piQ ruling)
au_beta_pih_m = -0.0318;  // = beta_pih_m  (NEGATIVE, asserted in prices.m)
au_pih_wq     = 0.9626;   // = omega_pih
au_b_ecm_pih  = 0.07;     // = b_ECM_pih
// SUPERSEDED 2026-11-05, ROW RX1: au_lambda_ppp = 0.0937 (= the reference's BIS lambda_ppp): retired with the PPP leg.

// ⭑⭑⭑ PHASE C STEP 1 — the import-price block's ten constants. PLACEHOLDERS ONLY, kept so the
// block compiles standalone (trap 35/41); prices.m overwrites every one from
// model_object.json via pprod() and asserts to 1e-12. The comment beside each names the
// PRODUCTION parameter it carries, because AUSPAC name is deliberately different (Check D).
au_pmne_rho   = 0.2230;   // = rho_pm_ne
au_pmne_alpha = 0.0568;   // = alpha_pm_ne  -- NOT zero, so the piQ leg cannot be omitted on
                          //   the alpha_pib = 0 precedent. See [C] and CONTROL C1-C8.
au_pmne_sr    = 0.5494;   // = b_sr_pm      (renamed: b_sr_pm is a SUBSTRING of b_sr_pm_e)
au_pmne_ecm   = 0.0255;   // = b_ECM_pm_ne
au_pmne_w     = 0.4400;   // = beta0_pm     (renamed: beta0_pm is a SUBSTRING of beta0_pm_e)
au_pme_rho    = 0.1000;   // = rho_pm_e
au_pme_alpha  = 0.0500;   // = alpha_pm_e   -- also NOT zero
au_pme_sr     = 0.8000;   // = b_sr_pm_e
au_pme_ecm    = 0.1000;   // = b_ECM_pm_e
au_pme_w      = 0.8000;   // = beta0_pm_e
au_m9b_lvl    = 0;        // ROW M9b (ruling R418, register §1.-1146; review M9): SET by prices.m (eL - the real A$ rate at the last history quarter; PERCENT)
au_xd_lvl     = 0;        // ROW XP (register §1.-1169): SET by prices.m (100 log CPI - AU_P_QNM_L at the last history quarter; PERCENT)

// IMPOSED target coefficients (coefficient policy), every one disclosed:
//  * long-run homogeneity of the desired price level in nominal unit labour cost;
//  * the wage-inflation weight. Production loads a_pQ_w*pi_w_gap where piQ_hat is
//    PERCENT-CLASS and pi_w_gap is percent/q, so 0.4367 is percent-of-price-level
//    per percent/q. AUSPAC's target is a LOG level (fraction class), so the
//    percent -> fraction bridge is carried at the weight: a_pQ_w/100;
//  * the rate-gap weight, same bridge: a_pQ_i/100.
//
// ⚠⚠ ALL FOUR TARGET WEIGHTS ARE PLACEHOLDERS AND ARE DERIVED IN prices.m FROM
// dynare/aux/model_object.json (§1.-97 follow-up). They were TYPED decimal literals until
// then, and one of them had already drifted: a_pQ_y_w was typed 0.000738 where
// a_pQ_y/w_qn_nm/100 = 0.00073756432... — a 5.9e-04 relative error, tiny in size and
// EXACTLY this repo's dominant failure class (a hand-copied number that stops tracking the
// object it was copied from). consumption.m has derived its ported constants since §1.-90
// for the same reason; there is no argument for two conventions in one AUSPAC. The literals
// below are kept only so the block compiles standalone, and prices.m ASSERTS each is within
// 1e-3 relative of the derived value before overwriting it — a typo guard, deliberately not
// an equality test, because an equality test here would just re-freeze the drift.
// au_pq_ulc RETIRED (ledger row 11.14, 2026-09-13) -- the imposed ULC elasticity of a target that no longer
// reads unit labour cost. [superseded] au_pq_ulc = 1.0; (long-run homogeneity in ULC, §1.-73)
// a_pQ_w_w / a_pQ_i_w / a_pQ_pi_w / a_pQ_u_w / a_pQ_y_w ARE RETIRED with the five loose
// components they weighted: production does not decompose its target along those states,
// it PARTIALLY ADJUSTS toward a combination of them (var_piQ_hat). See AU_PQ_HAT below.


// ⚠⚠ THE INFLATION-GAP WEIGHT, wired at §1.-97 — and the reason it was missing is worth
// writing down, because it was never a decision. a_pQ_pi = 0.007 is LIVE in production's
// piQ_hat (au_pac.mod:2121) and this block LISTED it in the precondition table from the
// day it was written, but it appears in neither the ported set nor the disclosed-absent
// set: prices_block_report.txt's "NOT PORTED" line names "the u_gap, output-gap and GST
// legs" and simply does not mention it. An UNDECLARED, UNDISCLOSED omission — the one
// failure mode the three-outcome precondition table (§1.-73) exists to make impossible,
// surviving because the table was read for what to WIRE and never for what was LEFT OVER.
//
// UNITS: production's piQ_hat is PERCENT class and pi_au_gap is percent/quarter, so
// a_pQ_pi is percent-of-price-level per percent/q. AUSPAC's target is a LOG LEVEL
// (fraction class), so the bridge is the same /100 the other three weights carry, visible
// here and nowhere else. ⚠ Note the contrast with c_hat, which writes the bridge INSIDE
// the equation as (pi_au_gap(-1)/100)*a_c_pi (au_pac.mod:2140) because ITS target is a log
// level already; piQ_hat writes pi_au_gap(-1)*a_pQ_pi RAW. Same economics, opposite
// placement of the /100 — read the target's own unit class, never the sibling block's.
// The value is OVERWRITTEN by prices.m from dynare/aux/model_object.json (never typed —
// consumption.m:21's convention); this literal is a placeholder asserted against there.


// ⚠⚠⚠ THE SLACK WEIGHT, and it carries TWO bridges — the only weight in AUSPAC that does.
// It was excluded from §1.-75 to §1.-97 on the argument that it is "about 1:2000" against
// a_pQ_w and therefore immaterial. That argument compares RAW COEFFICIENTS; WALL 6 — AUSPAC's
// Check J — is a CONTRIBUTION test, |w*h| x std(state), and a raw comparison is precisely the
// percent-vs-fraction shortcut that wall exists to refuse. Redone in the wall's own units at
// §1.-97 the upper bound came out 1.998e-03, ABOVE the 1e-3 wall, so the exclusion was neither
// confirmed nor refuted and the question was re-opened. It could not be settled without
// declaring the component, because the bound is loose exactly where the block estimates
// nothing: h is a function of the state's OWN perceived persistence in a block-diagonal
// companion, and AU_U_GAP had no perceived law here. So the component is declared and WALL 6
// decides, on a rule pre-registered before the run
// (research/dd_twin_pQnm_port_2026-08-22/DECISION_RULE_apQu.md).
//
// UNITS — TWO bridges, both visible, and this is where the block could acquire a 10,000x:
//   production's u_gap is FRACTION class and AUSPAC's AU_U_GAP is pp        -> x 0.01
//   production's piQ_hat is PERCENT class and AUSPAC's target is a LOG level -> / 100
// so a_pQ_u_w = a_pQ_u * 0.01 / 100 = -2.1e-06. Derived in prices.m, never typed.


// The OUTPUT-GAP weight, wired at §1.-75 now that the supply block constructs the gap.
// Production loads a_pQ_y*(yhat_nm_dem/w_qn_nm) where yhat is FRACTION class and
// piQ_hat is PERCENT class, so AUSPAC's log-level weight is 0.043/0.583/100. The
// /w_qn_nm converts the aggregate gap to a non-mining one and is carried here.


// ⚠ THE TWO NEW HOST COST LEGS (rule P55). Both are PLACEHOLDERS, DERIVED in prices.m
// from dynare/aux/model_object.json and asserted at 1e-3 relative before being applied —
// the a_pQ_*_w convention, for the same §1.-97 reason (a hand-copied number stops
// tracking the object it was copied from). They are NOT in pac_params, so pac.estimate.nls
// holds them fixed at the ported value while it fits the three native comparators.
//   au_pq_ygap_sr = b2_pQ/w_qn_nm/100. Production's SR activity leg is
//   (yhat_nm_dem/w_qn_nm)*b2_pQ, CONTEMPORANEOUS, on a FRACTION-class gap in a
//   PERCENT-class equation; AUSPAC's AU_Y_GAP is percent and the host fraction, so the
//   bridge is /w_qn_nm then /100 — bit for bit a_pQ_y_w's. ⚠ b2_pQ is wrong-signed and
//   insignificant in production (au_pac.mod:3920 says so); FULL FIDELITY FIRST ports the
//   live value anyway, and re-estimation is the later phase.
au_pq_ygap_sr = 0.09;  // placeholder; ROW RV1 (RDP review D1, register 1.-1236): FR-BDF beta2 0.09 on the market gap's CONTRIBUTION, CALIBRATED, set in prices.m [superseded: 0.154374 = 0.09/w_qn_nm, row DH4.3]
au_pq_rer     = 0.0013;     // placeholder; = theta_rer x au_ecm_pac_pq / b0_pQ, SET in prices.m (ROW AU2.B1, 2026-11-15; prices.m asserts it within 1e-3 relative of the port value). [superseded 2026-11-15, row AU2.B1] = theta_rer 0.0067, 1:1 (ladder row 2.1)
//   au_pq_uck_sr = gamma_uck_nm/100. dln_uc_k and diff(AU_RKB_GAP) are both changes in a
//   real rate in %/q, so the only bridge is percent -> fraction.
au_pq_uck_sr  =  0.001878;  // placeholder; = gamma_uck_nm/100, derived in prices.m

// ⚠ a_pQ_u = -0.021 IS LIVE IN PRODUCTION AND IS DELIBERATELY NOT DECLARED, and the
// reason is arithmetic rather than availability — the supply block supplies the state.
// Production's u_gap is FRACTION class and piQ_hat PERCENT class, so a_pQ_u re-expressed
// on AUSPAC's pp-class AU_U_GAP in a LOG target is -0.021 x 0.01 / 100 = -2.1e-6,
// against a_pQ_w's 4.367e-3 per pp of wage inflation. That is a ratio of about 1:2000:
// the leg is IMMATERIAL, exactly as a_n_rw was for employment. Declaring it would wire
// a channel this gate's own WALL 6 exists to catch. THE FINDING IS THE ARITHMETIC:
// production's price TARGET barely responds to slack directly — its demand response
// runs through WAGES, which is why the wage block's slack leg is the one that matters.

// The companion. TREND ENTRY: the O-target's GROWTH is the member and the component
// is kind dd. Neither AU_COE nor AU_YER is a member — the O-target is an exact
// affine map of their log ratio, and an O-target plus its own driver as members is
// the singular-`sur` trap (§1.-72).
@#include "belief_core_vals.inc"

// M2. `structural` is REQUIRED once the core is in: the core's laws are contemporaneously
// triangular (AU_U_GAP loads AU_Y_GAP at t, AU_I_GAP loads AU_U_GAP at t -- belief_core_eqns.inc),
// which is production's own A0 (aux_pQ_nm.mod:166,175). Omitting it silently changes what the
// mint solves.
// ⛔ [superseded 2026-08-27, M4 STEP B] THIS PARAGRAPH DESCRIBED FOUR DELIBERATE OMISSIONS AND
// ALL FOUR ARE NOW IN THE TAGS. It read: "AU_QM_GAP, AU_S_GAP, AU_S_GAP_LAG and AU_PIBAR have
// NO route to this target once the core's aggregate substitution collapses production's
// four-sector combos onto AU_Y_GAP, and once pi_m is not emitted (belief_core_decl.inc:11).
// Including them would mint a column of EXACT ZEROS -- the wired-and-weightless class Check J
// and WALL 6 exist to catch. Their weight (11.0 %) is recorded as MISSING with a named
// milestone (M3 for q_m_gap, M4 for the FX pair and pibar_au)."
// ⭑ IT WAS RIGHT WHEN WRITTEN, AND BOTH ITS CONDITIONS HAVE SINCE BEEN PAID. M3 STAGE B
// un-collapsed the four-sector combination, which gave AU_QM_GAP a route; M4 STEP B emits
// pi_m, which gives the FX pair and AU_PIBAR one. The omission was never a preference -- it
// named the exact condition under which it would end, and the condition ended. Kept rather
// than deleted so the reasoning is on the record.
// ⭑⭑⭑ M4 STEP B: prices.mod:341-345 made exactly the M3C call for exactly these states, for the
//     same reason, and it is GONE for the same reason. ⭑ THIS IS THE BLOCK THE MILESTONE IS
//     FOR: production loads s_gap_lag 3.46 %, s_gap 2.84 %, pibar_au 0.19 %, pi_m 0.11 % --
//     6.60 pp, the whole of pQ_nm's remaining gap bar tau_GST_gap (4.84 %, NOT M4 work).
var_model(model_name = esat_pq, structural, eqtags = [
    'AU_PQ_O', 'AU_PIW_GAP', 'AU_PQ_HAT',
    'AU_YHAT_NM', 'AU_I_GAP', 'AU_I_GAP_LAG', 'AU_PI_GAP', 'AU_U_GAP',
    // ⭑ M3 STAGE B: the three OTHER sector gaps join the companion. They MUST, because the
    // core's AU_PI_GAP and AU_U_GAP now READ them (production's four-sector VA-weighted
    // combination, au_pac.mod:2103/:2106) instead of collapsing the combination onto
    // AU_Y_GAP. A state the target's components depend on that is NOT a companion member
    // cannot carry h weight -- the §1.-97 / §1.-173(4) mechanism.
    'AU_QM_GAP', 'AU_YHAT_NMK_GAP', 'AU_YHAT_DW_GAP',
    'AU_G_GAP', 'AU_YHAT_US', 'AU_DPCOM', 'AU_S_GAP', 'AU_S_GAP_LAG', 'AU_PIBAR', 'AU_PI_M',
    // ⭑⭑⭑ M6 STAGE 7 STEP D: the LAST of production's pQ_nm belief states to arrive. It MUST
    // be a member -- AU_PQ_HAT (this block's target law) now reads it, and a state the
    // target depends on that is NOT a companion member mints h of exactly zero
    // (the §1.-97 / §1.-173(4) mechanism).
    'AU_TAU_GST_GAP']);

pac_model(auxiliary_model_name = esat_pq, discount = au_beta_discount_pq, model_name = pac_pq);

pac_target_info(pac_pq);
  target AU_PQ_TARGET;
  auxname_target_nonstationary AU_PQ_TARGET_ns;

  component AU_PQ_O;
    auxname pe_pq_o;
    kind dd;
    growth diff(AU_PQ_O(-1));

  // ⭑ THE BLOCK'S OWN TARGET LAW AS ONE ll COMPONENT, replacing the five loose legs that stood
  // here (pe_pq_piw, pe_pq_igap, pe_pq_ygap, pe_pq_pigap, pe_pq_ugap). Same reason measured on
  // business investment and dwelling: production's target does NOT track its forcing
  // contemporaneously along five separate channels, it PARTIALLY ADJUSTS toward a combination of
  // them at rho_pQ_aux. Adding the right TERMS in the wrong STRUCTURE is not a port.
  // ⚠ AU_PIW_GAP, AU_Y_GAP, AU_I_GAP, AU_PI_GAP and AU_U_GAP all REMAIN companion members --
  // they still PREDICT; they simply no longer decompose the target.
  component AU_PQ_HAT;
    auxname pe_pq_hat;
    kind dl;   // ROW DB1.4 (R195, register §1.-753; first attempt §1.-739): was ll. A level member of this block's var_model; dl mints the
               // forecast of its future CHANGES (BDT A.74); the EC on the full target keeps its level pull (§1.-74). The ll form double-counted
               // the gap (S > 0 at §1.-738); the mining host's own dl form is the precedent (archive/aux/aux_business_inv_m.mod:238-245).

end;

model;

  // Perceived law of the trending desired price level: AR(1) in growth.
  // ⭐ ROW WP3 (rulings R423/R424, register §1.-1153/-1154): AU_PQ_O is the markup over trend ULC again, so this AR(1) is ESTIMATED (prices.m). [superseded, row 11.14:]
  // ⭐ ROW 11.14 (2026-09-13): AU_PQ_O is now log(AU_PQ_NM) - AU_PQ_NM_CYC/100, whose growth is
  // au_piss_au/100 EXACTLY (AU_PQ_NM_CYC's own law), so this law holds with drift = au_piss_au/100 and
  // AR = 0 and NO residual variance -- the two are IMPOSED in prices.m and the identity is asserted there.
  [name='AU_PQ_O']
  diff(AU_PQ_O) = au_pq_o_drift + au_pq_o_ar_L1*diff(AU_PQ_O(-1)) + res_AU_PQ_O;

  // Perceived law of the wage-inflation gap — the dominant cost leg.
  // ---- THE SHARED BELIEF CORE: production's insulated belief VAR (au_pac.mod:2074-2108),
  // generated from the compiled model by auspac/aux/make_belief_core.py. ⛔ NONE of these may be
  // cherrypicked -- the joint model keeps its LIVE laws and only the MINT sees these.
  @#include "belief_core_eqns.inc"

  // ⭑ production's var_pi_w_gap (aux_pQ_nm.mod:203-204), replacing the bare AR(1). This is the
  // SECOND equation port in this block and it carries 17.8 % of the vector -- MORE than
  // piQ_hat's own 11.1 %. ⚠ Its three coefficients are COMPANION-ONLY (not in the compiled
  // model), so prices.m types them from the read-only aux file behind a self-asserting guard --
  // the one case where "never type a ported number" cannot be met, because the number is not in
  // model_object.json to be read. UNITS: AU_PIW_GAP and AU_PI_GAP are both PERCENT so a_w_pi
  // needs no bridge; production's u_gap is FRACTION against AUSPAC's PERCENT AU_U_GAP, so
  // a_w_u carries a VISIBLE /100.
  [name='AU_PIW_GAP']
  AU_PIW_GAP = au_piw_rho*AU_PIW_GAP(-1) + au_piw_pi*AU_PI_GAP(-1)
             + au_piw_u*(AU_U_GAP(-1)/100) + res_AU_PIW_GAP;

  // P50 (§1.-137 successor; stage 4): the REALIZED law, cherrypicked in place of the
  // perceived AR above — the Zimic rename idiom, exactly the consumption tau pattern.
  // Production's object is pi_w − pibar_au (au_pac.mod:2267), SS 0; on AUSPAC's data
  // the raw form parks at trend productivity (+0.288 %/q measured), so AUSPAC-
  // consistent construction nets it: mean +0.025 ≈ 0, corr 0.9988 with the dbase's
  // demeaned series.
  // ROW SP.DN4 (R349, register 1.-1038): the dbase history of AU_PIW_GAP is now THIS law evaluated on the data (build_dbase.m), not the demeaned series. The numbers above are
  // superseded: they predate SP.H7 (measured before AU_W became compensation per employee); on the record 1995Q1+ the law has mean +0.0104, sd 1.0884.
  // ⚠ AU_PIBAR WAS varexo HERE AND IS NOW ENDOGENOUS: the SHARED BELIEF CORE declares it and
  // gives it production's own COMPANION law (var_pibar_au), which is the more faithful object --
  // the mint should see agents' perceived inflation target, not an exogenous path. It is still
  // NOT cherrypicked and NOT a var_model member (it has no route to this block's target), so the
  // JOINT model still takes AU_PIBAR's LIVE law from the policy block exactly as before.
  // ⛔ Its belief and live forms DIFFER by design: production's live pibar_au (au_pac.mod:2335)
  // additionally loads omega_pibar*pi_au(-1); the companion's does not (belief_core_eqns.inc).
  [name='AU_PIW_LIVE', rename='AU_PIW_tmp->AU_PIW_GAP']
  AU_PIW_tmp = 100*(diff(log(AU_W)) - diff(AU_PROD_LAB)) - (au_piss_au + AU_PITAR_DEV) + res_AU_PIW_GAP;   // ROW 11.26: production's dln_ulc nets dln_lambdaN

  // Perceived law of the real rate gap.

  // Perceived law of the output gap (§1.-75). NOT cherrypicked — the realized gap is
  // the supply block's identity.

  // Perceived law of the CPI-inflation gap (§1.-97). NOT cherrypicked — the REALIZED law
  // is policy.mod:123, AU_PI_GAP = 100*diff(log(AU_PQ)) - AU_PIBAR, and pilot_gate WALL 11
  // already asserts that identity inverts to machine zero. ⚠ So this port adds NO new
  // state and needs NO new identity wall, which is stated rather than skipped: what is
  // new is a WALL 6 row, not a WALL 12. The residual is named res_pq_pigap rather than
  // res_AU_PI_GAP for the reason consumption.mod names its own res_c_pigap — the realized
  // law owns that name, and the perceived/realized split is AUSPAC's convention (§1.-72).

  // Perceived law of the unemployment gap (§1.-97 follow-up). NOT cherrypicked — the REALIZED
  // gap is supply.mod's Okun identity, and AU_U_GAP is already carried by four other blocks'
  // companions under the same perceived/realized split. No new state, so no new identity wall;
  // what is new is a WALL 6 row, and that row is what decides whether this component stays.

  // ⭑⭑⭑ M6 STAGE 7 STEP D — production's tau_GST_gap, in BOTH its forms. This is the ZIMIC
  // SPLIT and production declares it in its own comment at au_pac.mod:3345:
  // "(belief stays AR(1) -> documented seam, no regen)".
  //   BELIEF  aux_pQ_nm.mod:208   tau_GST_gap = rho_tau_GST*tau_GST_gap(-1) + eps_tau_GST
  //   LIVE    au_pac.mod:3345     ... + alpha_tau*yhat_au(-1)          <- automatic stabiliser
  // ⭑ EXACT PRECEDENT, already in this repo: consumption.mod:421-431 does this for the SIBLING
  // tau_PAYG_gap (au_pac.mod:3348) -- the same law shape, the SAME alpha_tau, adjudicated PORT
  // in coverage_inventory.csv:351 with an IDENTICAL dependency set (eps_*, yhat_au).
  //
  // ⛔⛔ THE "no GST series" BLOCKER THAT STOOD IN THIS FILE IS REFUTED, and it was never the
  // binding constraint. The sibling needs no series either: its history is CONSTRUCTED from
  // production's own live law (consumption.m:196-200). This is that same construction, so it is
  // a PORT and not the substitution the old comment rightly forbade.
  //
  // ⛔ UNITS -- and the point is that this construction does NOT need the answer. prices.m builds
  // the history by iterating THIS live law on AU_Y_GAP with zero innovations. AU_Y_GAP is
  // FRACTION (build_dbase.m:663) and production's yhat_au is FRACTION, so the recursion emits a
  // series in EXACTLY production's units for tau_GST_gap, whatever those units are: the
  // construction is unit-class COVARIANT and every bridge here is 1.0, derived not assumed.
  // ⚠ Production's OWN unit class for this state is internally inconsistent -- five readers
  // (b_G's w_c/w_bG_payg/w_bG_cit, c_hat's a_c_PAYG, to_gap's a_to_stamp) are coherent only
  // under FRACTION while pi_c's alpha_GST and eps_tau_GST's stderr 0.10 are coherent only under
  // PERCENT. That is a candidate 100x INSIDE PRODUCTION, recorded for the principal in
  // research/dd_twin_m6_2026-08-29/PREREG_M6_S7D_TAU_GST.md §5 and NOT acted on here:
  // production is READ-ONLY and this port is covariant to the answer.
  // ROW FC3 (2026-11-14): THE UNIT QUESTION IS RESOLVED HERE. AUSPAC's AU_TAU_GST_GAP is a FRACTION (the rate gap in fractions: fiscal.mod's budget reads it as au_w_c*AU_TAU_GST_GAP, with no scale), and AU_PI_C is %/q,
  // so the consumer-price law carries a visible 100* on it (au_pc_gst*100*AU_TAU_GST_GAP; the coefficient stays the ported 0.05 per percentage point). Every history twin of that law in prices.m reads the same 100*.
  [name='AU_TAU_GST_GAP']
  AU_TAU_GST_GAP = au_tau_gst_rho*AU_TAU_GST_GAP(-1) + res_pq_taugst;

  // The LIVE law, written on a dummy and renamed at cherrypick -- the Zimic idiom, exactly as
  // AU_TAU_PAYG_LIVE and AU_PIW_LIVE above. The JOINT model runs this; the companion mint sees
  // the AR(1). ⭑ AU_Y_GAP is the right object: production's :3345 reads yhat_au(-1), the
  // AGGREGATE gap -- the identical call consumption.mod:431 makes for the sibling.
  [name='AU_TAU_GST_LIVE', rename='AU_TAU_GST_tmp->AU_TAU_GST_GAP']
  AU_TAU_GST_tmp = au_tau_gst_rho*AU_TAU_GST_tmp(-1) + au_tau_gst_y*AU_Y_GAP(-1) + res_pq_taugst;

  // ⭑ production's var_piQ_hat (aux_pQ_nm.mod:211-212), VERBATIM in AUSPAC's namespace:
  //     piQ_hat = rho_pQ_aux*piQ_hat(-1) + a_pQ_y*yhat_nm(-1) + a_pQ_i*i_gap(-1)
  //             + a_pQ_pi*pi_au_gap(-1) + a_pQ_u*u_gap(-1) + a_pQ_w*pi_w_gap(-1)
  //             + a_pQ_GST*tau_GST_gap(-1)
  // ⛔ NO LEG IS DEAD at production's own values -- the opposite of dwelling.
  // ⭐⭐⭐ AND SINCE M6 STAGE 7 STEP D (2026-08-29) NO LEG IS OMITTED EITHER: a_pQ_GST is the
  // last one, and it is wired below. The text that stood here -- "a_pQ_GST*tau_GST_gap is DATA
  // (no GST series exists), worth 4.84 % of this block's |h|. Do NOT substitute for it." -- is
  // WITHDRAWN. Its verdict was right (do not substitute) and its GROUND was wrong: the state
  // never needed a series. See the AU_TAU_GST_GAP equations above.
  // BRIDGES, derived: a_pQ_y / a_pQ_i / a_pQ_pi / a_pQ_w need none (all percent-on-percent, and
  // AU_Y_GAP substitutes 1:1 for yhat_nm per belief_core_decl.inc:19); a_pQ_u carries a VISIBLE
  // /100 because production's u_gap is FRACTION and AU_U_GAP is PERCENT.
  // ⚠ THE /w_qn_nm THIS BLOCK USED TO CARRY IS RETIRED HERE, and it was wrong for the BELIEF
  // form twice over: production's companion writes a_pQ_y*yhat_nm RAW (no division), and
  // yhat_nm_dem is ALREADY share-scaled (au_pac.mod:3156) so dividing un-scales it rather than
  // converting an aggregate. It multiplied this leg by 1/0.583 = 1.715x.
  // ⚠ SCOPED OUT, recorded: the HOST leg au_pq_ygap_sr = b2_pQ/w_qn_nm/100 reads the same
  // argument and is open to the same objection, but it is a host leg landed under P55 and this is
  // a belief-layer port. NOT touched here.
  [name='AU_PQ_HAT']
  // ⭑⭑⭑ M5 STEP E: the gap is AU_YHAT_NM (aux_pQ_nm.mod:212, a_pQ_y*yhat_nm(-1) RAW). This
  // CLOSES the item the comment above scoped out in its own last line: the BELIEF form was
  // repointed here, and the HOST leg au_pq_ygap_sr is a different object again (yhat_nm_dem,
  // :2211) and is REFUSED at this step -- see its own comment. 26.34 % of this block's |h|,
  // the largest single slot in AUSPAC.
  AU_PQ_HAT = au_pq_hat_rho*AU_PQ_HAT(-1) + au_pq_hat_y*AU_YHAT_NM(-1) + au_pq_hat_i*AU_I_GAP(-1)
            + au_pq_hat_pi*AU_PI_GAP(-1) + au_pq_hat_u*(AU_U_GAP(-1)/100)
            + au_pq_hat_w*AU_PIW_GAP(-1)
  // ⭑⭑⭑ M6 STAGE 7 STEP D: production's a_pQ_GST leg, the last one this block was missing
  // (4.84 % of |h|). NO BRIDGE -- percent-on-percent, exactly as a_pQ_w; see the AU_TAU_GST_GAP
  // equations above for why the state's units are production's by construction.
            + au_pq_hat_gst*AU_TAU_GST_GAP(-1) + res_b_pqhat;   // ROW AU2.F6 (2026-11-15): au_pq_hat_gst is IMPOSED 0 (prices.m): a value-added price at basic prices carries no GST; the term stays as a zero loading

  // The COMPOSITE target. au_pq_hat_tw = 0.01 is the HOST-UNIT bridge: production's piQ_hat is
  // PERCENT (pQ_level_nm, au_pac.mod:2211) and AUSPAC's target is a LOG LEVEL (fraction).
  // ⭑ NO Zimic rename here, and that is PROVED not assumed: production's belief and live
  // piQ_hat (aux_pQ_nm.mod:211 vs au_pac.mod:2120) share every coefficient, the AR term and the
  // shock name, and differ ONLY in the activity object (yhat_nm vs yhat_nm_dem/w_qn_nm) -- for
  // which AUSPAC has exactly ONE object. The disclosure that comes with that: AUSPAC CANNOT
  // represent production's belief/live wedge here, and M3 is what would restore it.
  [name='AU_PQ_TARGET']
  AU_PQ_TARGET = AU_PQ_O + au_pq_hat_tw*AU_PQ_HAT;

  // The PAC host. The short-run unit-labour-cost leg is production's gamma_ulc_nm
  // analogue and is ESTIMATED.
  //
  // ⚠ WRITTEN AS ONE log OF A RATIO, NEVER AS A DIFFERENCE OF TWO LOGS, and that is
  // not a style preference — it is the workaround for a preprocessor CRASH measured
  // here on 2026-08-20 and reproduced minimally in
  // probes/pac_host_two_difflog.mod. In a PAC host equation, a regressor that
  // combines TWO diff(log(.)) terms with + or - aborts dynare-preprocessor with
  //   .../c++/15/optional:1179: ... optional<int>::operator*() ...
  //   Assertion 'this->_M_is_engaged()' failed.
  // i.e. an unguarded std::optional dereference — a hard abort, not a diagnostic.
  // This IS the historical Path-B `std::optional` signature that §1.-69's Phase-0
  // probe recorded as never reproducing; it reproduces on 7.0-arm64/R2026a. The
  // mathematically identical single-unary-op forms diff(log(X/Y)) and log(X(-1)/Y(-1))
  // compile and are used below.
  //
  // ⚠⚠⚠ AND THE SAME RULE IS WHY THE ULC LEG'S ANCHOR NETTING IS WRITTEN AS TWO TERMS.
  // Production's leg is gamma_ulc_nm*(dln_ulc - pibar_au); writing that as one regressor
  // au_pq_ulc_sr*(diff(log(AU_COE/AU_YER)) - AU_PIBAR/100) combines a unary-op term with
  // another term inside ONE regressor, which is the shape the abort above was measured on.
  // Two ADDITIVE regressors sharing one parameter are algebraically identical and safe.
  // The /100 is the percent -> fraction bridge and is visible in exactly this one place.
  // ⭑⭑⭑ PQ1 -- THE HOST IS AU_PQ_NM, NOT AU_PQ. Three occurrences moved together: the LHS, the
  // error-correction gap and the own lag. Nothing else in this equation changed -- the target
  // chain (AU_PQ_O over unit labour cost, plus au_pq_hat_tw*AU_PQ_HAT) was ALREADY production's
  // VA-price target and was always the right object; only its host was wrong.
  [name='AU_PRICE_PAC']
  diff(log(AU_PQ_NM)) = au_ecm_pac_pq*(AU_PQ_TARGET(-1) - log(AU_PQ_NM(-1)))
  + au_pq_pac_L1*diff(log(AU_PQ_NM(-1)))
  + pac_expectation(pac_pq)
  // ⭐ LADDER ROW 1.6 / T6 (2026-09-03, PREREG_1_6_ULC_REGRESSOR.md): the ULC leg reads AU_PIW_GAP,
  // which IS production's object, 100*(dln_ulc - pibar_au) with dln_prod = TREND productivity
  // (au_pac.mod:2676-2679); /100 is the percent -> fraction bridge, visible. [superseded] the two
  // lines "+ au_pq_ulc_sr*diff(log(AU_COE/AU_YER)) - au_pq_ulc_sr*AU_PIBAR/100" netted REALISED
  // productivity (B §A.1.1). The coefficient is unchanged (PORTED gamma_ulc_nm).
  + au_pq_ulc_sr*AU_PIW_GAP/100
  // ⭐ ROW WP3 (rulings R423/R424, register §1.-1153/-1154): FR-BDF's inflation-anchor term (wp736 eq 44, (1-b1-omega)*pibar). DERIVED in prices.m so that a permanent
  // inflation-target change leaves a zero steady-state target gap: c = 1 - L1 - GN - h(target growth) - 100*h(AU_PIBAR), both PAC components.
  + au_pq_pitar*AU_PITAR_DEV/100
  // ⭐ LADDER ROW 2.1 (2026-09-03, PREREG_2_1_PI_M_THETA_RER_JOINT.md): production's
  // theta_rer*(pcm_aud_level(-1) - pQ_level_nm_cyc(-1)) at :2211, theta_rer = 0.0067 LIVE. A
  // FOLD because a PAC additive term takes only <one parameter>*<one variable> (§8.7; the grammar
  // ACCEPTED this exact shape at battery C0A, §1.-263(2)); the pct -> frac /100 sits inside
  // AU_RER_PQ_GAP's own definition, so au_pq_rer carries over 1:1. ⛔ Landed WITH the AU_PI_M
  // composite, never alone: alone it flipped the ToT->CPI leg (§1.-263), and so did the composite
  // alone (§1.-266) -- and §1.-272 then measured that the leg compares CORE against HEADLINE.
  // ⭐ ROW RE (R433, register §1.-1165): the leg reads AU_RER_PQ_EQ, the real rate NET OF THE EQUILIBRIUM RATE's move (S_GAP/100 in deviations).
  // Since RX1 (R409) the PPP real rate is S_GAP + S_BAR, and S_BAR moves permanently (R429, theta_rer_com): read whole, the leg was a permanent
  // constant in this growth law, held off only by a permanent markup gap (the R0/HY real-wage / U gap of §1.-1164). [superseded] AU_RER_PQ_GAP(-1).
  + au_pq_rer*AU_RER_PQ_EQ(-1)   // ROW AU2.B1 (2026-11-15): au_pq_rer = theta_rer x au_ecm_pac_pq / b0_pQ (prices.m), the reference's long-run loading at the imposed speed; [superseded 2026-11-15, row AU2.B1] theta_rer 1:1
  // ROW MB (option B of the reduced-EMMA scope, register §1.-1248/-1249): SHORT-RUN MARGIN LEGS, level-neutral (changes of relative
  // prices; the target is untouched, R494). With a sticky gross-output price a rise in input costs squeezes the VA price for a time.
  // The regressors AU_PQ_MGN_M / AU_PQ_MGN_C are defined below AU_RER_PQ_EQ (PAC hosts take parameter*variable terms only).
  + au_pq_mgn_m*AU_PQ_MGN_M(-1)
  + au_pq_mgn_c*AU_PQ_MGN_C(-1)
  // ⛔⛔ M5 STEP E: NOT REPOINTED, REFUSED ON A MEASUREMENT -- and this is the leg the
  // AU_PQ_HAT comment above flagged as "open to the same objection". Production's :2211 reads
  // (yhat_nm_dem/w_qn_nm)*b2_pQ and au_pq_ygap_sr already folds /w_qn_nm/100 (prices.m:56).
  // AUSPAC's AU_YHAT_NM_DEM TRENDS -10.85 pp across the sample where production's is
  // stationary by construction, and this is a LEVEL leg. DECISION_RULE_M5E.md §2.
  // ⭑⭑⭑ M6 STAGE 1 (DECISION_RULE_M6S1.md): THE OBJECT IS AU_YHAT_NM_DEM, production's own
  // yhat_nm_dem. The coefficient ALREADY carried the /w_qn_nm fold, so only the object moved.
  // ⚠ §1.-188 REFUSED THIS LEG ON A TREND MEASUREMENT (AU_YHAT_NM_DEM walks -10.85 pp across the
  // sample), and that refusal stated its cost on the LEVEL PATH while the battery scores an IRF --
  // a DIFFERENCE of two runs from one launch point, in which a deterministic drift largely
  // cancels. The two were never connected. S1.0 lands the leg to MEASURE that, with both outcomes
  // pre-registered: if a gate wall breaks the refusal is vindicated and the trend repair (S1.2)
  // comes first. ⭑ A HISTORY STATISTIC DOES NOT BOUND AN IRF.
  // Production's :2211 is (yhat_nm_dem/w_qn_nm)*b2_pQ; au_pq_ygap_sr = b2_pQ/w_qn_nm/100
  // (prices.m:56) -- the extra /100 is the host's percent->fraction bridge. ⭑ THIS CLOSES the
  // item AU_PQ_HAT's comment scoped out as 'open to the same objection'.
  + au_pq_ygap_sr*AU_YHAT_NM_DEM
  + au_pq_uck_sr*diff(AU_RKB_GAP)
  + res_AU_PQ_NM;

  // ⭐⭐⭐ LEDGER ROW 11.14 (2026-09-13, register §1.-418; research/lean/ROW_11.14.md): THE TARGET's TREND HALF
  // IS PRODUCTION's DE-DRIFTED PRICE PATH. [superseded] "a markup over nominal unit labour cost, at imposed
  // unit elasticity, read at a lag": AU_PQ_tmp = au_price_tar_const + au_pq_ulc*(log(AU_W(-1)) - AU_PROD_TR(-1)).
  // WHY IT MOVED: §1.-75 put ULC in the target because "the dd form REQUIRES the target to carry a trend. The
  // only trend available is unit labour cost." STAGE A (§1.-258) has since built AU_PQ_NM_CYC, production's
  // pQ_level_nm_cyc (au_pac.mod:2220), so log(AU_PQ_NM) - AU_PQ_NM_CYC/100 IS the de-drifted price path and the
  // host's EC gap becomes (100*au_pq_hat_tw*AU_PQ_HAT(-1) - AU_PQ_NM_CYC(-1))/100 = production's
  // b0_pQ*(piQ_hat(-1) - pQ_level_nm_cyc(-1)) (:2211) in FRACTION units. Measured cost of the old form
  // (ROW_11_13/p1113_pq_*): on eps_i its ECM leg ran -0.322 against production's +0.372 (cum Q1-12), because a
  // transitory rate shock lowers the NOMINAL wage level permanently. ECB-MC keeps nominal cost levels out of
  // its price equation too (ecb-mc.pdf eq.36 p.45: a Phillips curve on stationary gaps). ULC still reaches
  // prices through the host's short-run leg au_pq_ulc_sr*AU_PIW_GAP -- exactly where production puts it.
  // /100 is the PERCENT -> LOG-LEVEL bridge on AU_PQ_NM_CYC, visible. RESIDUAL-FREE on history (prices.m).
  [name='AU_PRICE_TARGET', rename='AU_PQ_tmp->AU_PQ_O']
  // ⭐ ROW WP3 (rulings R423/R424, register §1.-1153/-1154): the desired price is a MARKUP OVER TREND UNIT LABOUR COST (the labour FOC at a constant markup; EMMA eq 6,
  // FR-BDF wp736 eq 38 on a balanced growth path): unit elasticity imposed, c0 the mean markup. The CES K/E term is NOT carried (R424: with it,
  // labour demand and the price side disagreed on the real wage, WP2). IMPOSED against WP1's data (not cointegrated there; the price EC
  // insignificant), R423, disclosed. [superseded 2026-11-07, ROW WP3] log(AU_PQ_NM) - AU_PQ_NM_CYC/100 + res (the own trend path, row 11.14).
  // The CURRENT wage and trend productivity (the timing fix after the second clone run: with W(-1) inside a target the host already reads
  // at (-1), a permanent inflation rise left the real wage +0.22 %, one quarter of inflation; FR-BDF eq 38 dates the ULC at t).
  AU_PQ_tmp = au_pq_c0 + log(AU_W) - AU_PROD_LAB + res_AU_PQ_O;

  // ======================================================================
  // ⭑⭑⭑ PQ1 -- THE CPI, DOWNSTREAM OF THE VA DEFLATOR. Production's pi_c, au_pac.mod:3063:
  //   pi_c = rho_pc*pi_c(-1)
  //        + (1-rho_pc)*( (1-omega_pc)*( w_c_nm_core*(pQ_level_nm - pQ_level_nm(-1))
  //                                    + w_c_nmk_core*pi_g )
  //                       + omega_pc*pi_m_ne )
  //        + b_ECM_pc*(p_C_star_level(-1) - p_C_level(-1)) + alpha_GST*tau_GST_gap + eps_pc
  //
  // ⛔⛔ WHY THIS EQUATION IS NEW RATHER THAN MOVED, AND WHY THE STAGE IS NOT DECOMPOSABLE.
  // In production the causal order is pQ_level_nm -> pi_c: the VA deflator is UPSTREAM and the
  // CPI DOWNSTREAM of it. AUSPAC had that INVERTED -- its CPI *was* the PAC host and it had no
  // VA deflator at all. So re-pointing the host is only half a split; without this equation
  // AU_PQ would be left with no law of its own while AU_PIBAR, AU_PI_GAP and AU_HH_DIR still
  // read it. That is why DESIGN §2 ruled the earlier three-step sequence not viable.
  //
  // ⚠ THE UNITS. Every term here is PERCENT (%/q). The LHS and the AU_PQ_NM leg are log
  // differences (fraction), so each carries a VISIBLE *100 -- production's pQ_level_nm is
  // already a percent-cumulated level, so its first difference needs no bridge and AUSPAC's
  // does. AU_PI_G, AU_PI_M, AU_PIBAR and AU_TAU_GST_GAP are percent already. The bridges are in
  // this equation and nowhere else.
  //
  // ⚠ THE NESTED SHAPE IS PRODUCTION'S AND IS KEPT DELIBERATELY (trap 11 / the pi_g precedent):
  // the two weight nests are written out rather than folded into flat products, so a reader can
  // see that they sum to one and CONTROL PQ1-D can assert it. Folding them would hide the very
  // property that gives the CPI a steady state.
  // ⚠ SAFE UNDER THE SINGLE-UNARY-OP RULE documented above AU_PRICE_PAC: the two diff(log(.))
  // terms are SEPARATE ADDITIVE terms, never combined inside one regressor. policy.mod's
  // AU_PIBAR already nests 100*diff(log(AU_PQ(-1))) inside a (1-lambda)*(...) bracket and
  // compiles, which is the precedent this follows.
  //
  // ⛔⛔ THREE DEBTS, DISCLOSED AND NOT CLOSED. None is cosmetic.
  //  (1) b_ECM_pc*(p_C_star_level(-1) - p_C_level(-1)) is DROPPED, so this row is PARTIAL and
  //      not PORT. Production's anchor (au_pac.mod:2306) is
  //      (1-omega_pc)*pQ_level_nm + omega_pc*p_M_ne_level, and p_M_ne_level (:3059) accumulates
  //      the NON-ENERGY import price. [RESTATED 2026-09-02, ladder row 0.4; B §A.3.1 / SYNTHESIS
  //      §2.2] The CONSTRUCTIBILITY ground that stood here -- "AUSPAC's AU_P_M_L is production's
  //      p_M_level (:2302), which accumulates the COMPOSITE pi_m -- a DIFFERENT object ... drop only
  //      when an object CANNOT exist" -- is STALE: AU_P_M_NE_L, production's p_M_ne_level, EXISTS
  //      since PHASE C STEP 1 (§1.-264), so the anchor IS constructible. The OPERATIVE ground is
  //      §1.-268: the full pi_c port INCLUDING this leg was BUILT, MEASURED and REVERTED on a sign
  //      flip of eps_tot_perm/cpi_inflation_qtr_pp; the leg returns with ladder row 2.1/2.2, where
  //      the kill clause is re-pointed to AU_PI_C. b_ECM_pc = 0.03 is NOT zero, so this is a real
  //      debt, not a cosmetic one.
  //  (2) production's import leg is pi_m_ne; AUSPAC has only the COMPOSITE AU_PI_M. This is a
  //      SUBST inside a rate equation, which is survivable in a way (1) is not -- the composite
  //      and the non-energy rate share a mean and a sign -- but it is still a substitution.
  //  (3) [superseded 2026-09-03, ladder row 2.1] "AU_PI_M IS A FROZEN VAREXO (one of Check F's
  //      remaining two), so au_pc_omega = 0.2162 -- 21.62 % OF THE CPI'S CORE WEIGHT -- CANNOT
  //      MOVE ON ANY SHOCK ... PRE-REGISTERED as prediction P3's mechanism." TRUE when written
  //      (PQ1) and the largest disclosed cost of that stage; CLOSED by row 2.1: AU_PI_M is the
  //      live composite (imports.mod, au_pac.mod:3056), so the 21.62 % import leg now MOVES.
  // ⛔⛔ WRITTEN IN FRACTION, NOT PERCENT, AND THE REASON IS A HARD CONSTRAINT OF aggregate().
  // The first pass wrote this equation in percent, with `100*diff(log(AU_PQ))` on the left. It
  // COMPILED as a block and CHERRYPICKED cleanly, and then build_joint died with
  //   aggregate (line 240): Something is wrong with the endogenous variables.
  // aggregate()'s getendovar (aggregate.m:348) identifies an equation's endogenous by SPLITTING
  // the LHS on {'diff','log','(',')','+','-','*','/'} and requiring exactly one token left. On
  // `100*diff(log(AU_PQ))` that leaves TWO -- '100' and 'AU_PQ' -- so the equation never gets an
  // endogenous and the joint model is one equation short of its endogenous list.
  // ⇒ THE LHS OF ANY EQUATION DESTINED FOR THE JOINT MODEL MUST BE A BARE VARIABLE OR A BARE
  //   diff()/log() OF ONE. A leading coefficient is not allowed there, anywhere in this repo.
  // The equation is therefore divided through by 100: the LHS and the AU_PQ/AU_PQ_NM legs are
  // FRACTION, and the three PERCENT inputs (AU_PI_G, AU_PI_M, AU_TAU_GST_GAP) each carry their
  // own VISIBLE /100. That is strictly better under the two-unit-class rule than one 100 in
  // front -- the bridge is now attached to each term that needs it, and no term that does not
  // need one has one. res_AU_PQ_C is FRACTION to match; prices.m reports it in both.
  // ⭑⭑⭑ LADDER ROW 2.2 / STAGE 3b (2026-09-03, PREREG_2_2_STAGE_3B_AU_PQ_REPOINT.md): THE AUSPAC's CPI
  // IS PRODUCTION's HEADLINE pi_au (au_pac.mod:2293), the object the certified cpi_inflation_* legs
  // measure (§1.-272). AU_PI_AU is PERCENT (STAGE 3a), so /100 is the ONE visible bridge and the only
  // term. TWO repairs land in this line: the AGGREGATE (food, energy, rent join the core) and the AR
  // OBJECT (AU_PI_C carries au_pc_rho*AU_PI_C(-1), lagged CORE, where the law below carried lagged
  // HEADLINE). ⛔ OBJECT REPAIR, MAGNITUDE NOT PROMISED. [superseded 2026-09-03, before this line ever
  // landed: the L22A archive read 'the core still routes 21.62 % of its weight through the FROZEN
  // AU_PI_M until T5 lands with Phase 3 (§1.-285)' -- row 2.1 LANDED first under R8 (§1.-289), so the
  // core's import leg reads the LIVE composite here.]
  [name='AU_CPI']
  diff(log(AU_PQ)) = AU_PI_AU/100
  + res_AU_PQ_C;
  // [superseded 2026-09-03, STAGE 3b] the pi_c-SHAPED law that stood here from PQ1 (§1.-256) to STAGE 3a:
  //   diff(log(AU_PQ)) = au_pc_rho*diff(log(AU_PQ(-1)))
  //   + (1 - au_pc_rho)*( (1 - au_pc_omega)*( au_pc_w_nm*diff(log(AU_PQ_NM)) + au_pc_w_nmk*AU_PI_G/100 )
  //                       + au_pc_omega*AU_PI_M/100 )
  //   + au_pc_gst*AU_TAU_GST_GAP/100 + res_AU_PQ_C;
  // It lives on, in production's own PERCENT units and with the lagged-CORE AR term, as AU_PI_C below.
  // ======================================================================

  // ======================================================================
  // ⭑ M6 STAGE 4 — production's REPORT-ONLY GDP-deflator activity Phillips, verbatim
  // (au_pac.mod:3454). Pre-registered in DECISION_RULE_M6S4.md.
  //     piQ_phil_rep = lambda_yed*piQ_phil_rep(-1) + (1 - lambda_yed)*pibar_au
  //                  + theta_yed*yhat_au(-1) + gamma_yed_w*pi_w_gap(-1)
  //
  // ⭑ WHY THIS ONE AND ALMOST NOTHING ELSE IN THE STAGE. It is the only STAGE-4 row whose
  // every input AUSPAC already carries AND whose production reader closure is EMPTY —
  // production's own comment on :3453 is "report-only ... Routes nothing live". an AUSPAC
  // equation that nothing reads therefore REPRODUCES production's inertness instead of
  // manufacturing a weightless channel, which is the same adjudication AU_H_GAP got at
  // M6 STAGE 3. Every other portable candidate is blocked on the substituted VA-deflator
  // spine (G3, closed negative and EARNED) or on STAGE 5/6/8 -- the map is in the rule.
  //
  // ⛔ UNITS: EVERY TERM IS PERCENT AND THERE IS NO BRIDGE ANYWHERE IN THIS EQUATION.
  // production's piQ_phil_rep, pibar_au and pi_w_gap are all %/q, and so are AUSPAC's
  // AU_PIBAR and AU_PIW_GAP. ⚠ THE ONE EXCEPTION IS THE ACTIVITY LEG: yhat_au is a
  // FRACTION and so is AU_Y_GAP, so theta_yed carries over 1:1 -- production applies a
  // percent-per-fraction coefficient and AUSPAC does the same. A /100 or *100 on that
  // leg would be an error, and it is written here rather than left to be re-derived.
  //
  // ⚠ AU_PIW_GAP AND AU_PIBAR ARE THE **LIVE** LAWS IN THE JOINT MODEL, WHICH IS WHAT
  // PRODUCTION READS HERE. In THIS file AU_PIW_GAP is the perceived AR and AU_PIBAR the
  // belief core's companion; neither is cherrypicked, so the joint model takes the live
  // rename (AU_PIW_LIVE) and the policy block's anchor. That is the Zimic split working,
  // and getting it backwards is what cost §1.-173 two reversals.
  [name='AU_PIQ_PHIL_REP']
  AU_PIQ_PHIL_REP = au_lambda_yed*AU_PIQ_PHIL_REP(-1) + (1 - au_lambda_yed)*AU_PIBAR
                  + au_theta_yed*AU_Y_GAP(-1) + au_gamma_yed_w*AU_PIW_GAP(-1);
  // ======================================================================

  // ======================================================================
  // [C] ⭑⭑ M6 STAGE 8 ITEM C — THE BUSINESS-INVESTMENT DEFLATOR PAIR.
  // au_pac.mod:3067 (pi_ib) and :2310 (def_p_IB_level).
  //
  // ⛔ UNITS: PERCENT THROUGHOUT, NO BRIDGE ANYWHERE. production's pi_ib, pi_m, pibar_au and
  // pi_ss_au are all %/q, and so are AUSPAC's AU_PI_M and AU_PIBAR. The level accumulator
  // joins the family whose only existing AUSPAC member is AU_P_QDW_LEVEL (dwelling.mod:576),
  // pinned "no bridge, percent on percent", and mining.mod's [B1e/f/g] followed that sibling
  // for the three foreign price levels. This one follows it too.
  //
  // [superseded 2026-09-03, ladder row 2.1] "AU_PI_M IS FROZEN (varexo in the joint model, Check
  // F's remaining two). So AU_PI_IB moves only on its own residual until AUSPAC gains an
  // import-price block." The import-price block landed at STEP 1 and the composite at row 2.1:
  // AU_PI_M is LIVE, and AU_PI_IB now moves on it through au_beta_pib_m as production's does.
  //
  // ⭐⭐⭐ [PAID 2026-09-01 BY STAGE A. THE PARAGRAPH THIS REPLACES IS KEPT VERBATIM BELOW,
  // because a superseded claim that is deleted leaves no record that it was ever believed.]
  // WHAT STOOD HERE, AND WAS TRUE WHEN WRITTEN:
  //     "⛔⛔ ONE LEG IS **DROPPED** AND IT COSTS THIS ROW ITS `PORT`. production's
  //      `b_ECM_pib*(p_IB_star_level(-1) - p_IB_level(-1))` cannot be written: p_IB_star_level
  //      (:2313) is omega_pib*pQ_level_nm + (1-omega_pib)*p_M_level and AUSPAC has NO VA
  //      DEFLATOR -- the same impossibility that refused pQ_level_nm_cyc and rp_k."
  // ⛔ THE IMPOSSIBILITY WAS REAL AND IT ENDED FOR A NAMED REASON: stage PQ1 made AU_PQ_NM
  // endogenous, so AUSPAC HAS a VA deflator (a RULED substitute for one — see [A]). The leg
  // is now WRITTEN, below, against AU_P_IB_STAR_L built at [A2b].
  // ⭑ WHAT IS UNCHANGED: b_ECM_pib = 0.07, NOT zero -- §6.1's inverse error class, where a
  // NON-ZERO coefficient is what proves a leg missing. It is what made this a real debt rather
  // than a cosmetic one, and prices.m's CONTROL C-C2 still asserts both halves.
  // ⚠ AND THE ROW IS NOT CLEAN: the star level is SUBST (67.8 % of it is the substituted VA
  // deflator), so the LEG is production's but ONE OF ITS INPUTS IS NOT production's object.
  // That is disclosed at [A2b] and adjudicated in coverage_map_pin.txt, not papered over here.
  //
  // ⛔ ONE LEG IS **OMITTED**, WHICH IS A DIFFERENT THING, AND IT IS STATED NOT INFERRED.
  // production's `alpha_pib*piQ` has alpha_pib = 0 identically (:1189 region, "@prov-exempt
  // IMPOSED at the family value, not estimated"). AUSPAC has no piQ NAME: its single
  // inflation rate AU_PI_GAP + AU_PIBAR is 100*diff(log(AU_PQ)), which is a
  // CPI-for-VA-deflator SUBSTITUTION everywhere else in this repo. Writing a substitute into
  // a x0 slot would import a SUBST into the row for no numerical content, so the leg is
  // omitted on the AU_YHAT_DW_GAP / psi_dw precedent (supply.mod:891-898) -- where the same
  // choice was made for the same reason and recorded as a stated fact rather than an
  // inferred absence. ⭑ au_alpha_pib IS STILL DECLARED AND READ, in the intercept weight
  // below, so production's arithmetic is intact and C-C2 fires if the value leaves zero.
  //
  // ⚠ NO ESTIMATION AND NO DATA. AUSPAC's panel carries no business-investment deflator
  // (build_dbase.m has one deflator note and it is about the missing VA deflator), so the
  // history is GENERATED BY THIS LAW with its residual identically zero -- the
  // AU_TAU_GST_GAP / res_pq_taugst idiom above, disclosed at the point of construction.
  // [superseded 2026-11-08, ROW DF (ruling R427, register §1.-1158)] RV2.6: au_alpha_pib sat in the PIBAR weight with no matching VA leg (harmless at the compiled 0).
  // ⭐ ROW DF (ruling R427, register §1.-1158): the VA leg is written (FR-BDF 2026 carries it, 0.151); au_alpha_pib ESTIMATED on the dd history (prices.m DF section).
  [name='AU_PI_IB']
  AU_PI_IB = au_rho_pib*AU_PI_IB(-1) + au_beta_pib_m*AU_PI_M + au_alpha_pib*100*diff(log(AU_PQ_NM))
           + (1 - au_rho_pib - au_alpha_pib - au_beta_pib_m)*(au_piss_au + AU_PITAR_DEV)   // ROW PT1 (R398, §1.-1105): reads the target path, not the belief AU_PIBAR; a belief shock has no cost behind it
  // ROW PC0-prime (register 1.-564): the EC compares ACTUAL levels, the target omega*P_QNM + (1-omega)*(P_M + S) against P_IB + S
           + au_b_ecm_pib*(AU_P_IB_STAR_L(-1) - au_pib_wq*AU_P_STAR_L(-1) - AU_P_IB_L(-1))
           + res_AU_PI_IB;

  // au_pac.mod:2310  p_IB_level = p_IB_level(-1) + (pi_ib - pibar_au) + pi_ss_au.
  // The BI-deflator LEVEL accumulator, with production's trending +pi_ss_au offset. Exact.
  // ⛔ Its ONLY production reader is the ECM leg dropped above, so in AUSPAC it is a pure
  // sink today. Inertness is not a reason to refuse a port (§8); it IS a reason to say so.
  [name='AU_P_IB_L']
  AU_P_IB_L = AU_P_IB_L(-1) + (AU_PI_IB - AU_PIBAR) + au_piss_au + AU_PITAR_DEV;   // ROW N3.1: the level trends at the TARGET
  // ======================================================================
  // ⭑⭑⭑ [IH] LADDER ROW 2.3a (2026-09-03) -- PRODUCTION'S HOUSING-INVESTMENT DEFLATOR FAMILY.
  // The same shape as [C]/[A2b] above, with production's pi_ih coefficients. Every term PERCENT, no
  // bridge. ⛔ THE SUBSTITUTION, NAMED (the pi_ib / pi_m_ne rule): production's alpha_pih*piQ reads
  // WHOLE-ECONOMY VA inflation; AUSPAC reads 100*diff(log(AU_PQ_NM)), NON-MINING VA inflation -- the
  // substitution PHASE C STEP 1 ruled (§1.-264(4)), reused, not reopened. So pi_ih is PARTIAL.
  // ⛔ INERT BY DESIGN at this row: no equation outside [IH] reads any of the four. Row 2.3b lands
  // the reader (-a_ih_pnew*((AU_P_IH_L(-1) - AU_P_C_L(-1))/100) on the dwelling target) and owns
  // the ordering question, since dwelling.m runs before this block builds these histories.
  // au_pac.mod:3069
  [name='AU_PI_IH']
  AU_PI_IH = au_rho_pih*AU_PI_IH(-1)
           + au_alpha_pih*100*diff(log(AU_PQ_NM))
           + au_beta_pih_m*AU_PI_M
           + (1 - au_rho_pih - au_alpha_pih - au_beta_pih_m)*(au_piss_au + AU_PITAR_DEV)   // ROW PT1 (R398, §1.-1105): reads the target path, not the belief AU_PIBAR; a belief shock has no cost behind it
  // ROW PC0-prime (register 1.-564): the EC compares ACTUAL levels, as AU_PI_IB
           + au_b_ecm_pih*(AU_P_IH_STAR_L(-1) - au_pih_wq*AU_P_STAR_L(-1) - AU_P_IH_L(-1))
           + res_AU_PI_IH;
  // au_pac.mod:2317  p_IH_level = p_IH_level(-1) + (pi_ih - pibar_au) + pi_ss_au. ECM-ZERO-AT-LAUNCH
  // base (§8.3): seeded so the gap to AU_P_IH_STAR_L is exactly 0 at the family's launch (prices.m).
  [name='AU_P_IH_L']
  AU_P_IH_L = AU_P_IH_L(-1) + (AU_PI_IH - AU_PIBAR) + au_piss_au + AU_PITAR_DEV;   // ROW N3.1: the level trends at the TARGET
  // au_pac.mod:2320  p_IH_star_level = omega_pih*pQ_level_nm + (1-omega_pih)*p_M_level. SUBST on the
  // def_p_IB_star_level rule: 96.26 % of it is the ruled-PERMANENT DFD-IPD substitute AU_P_QNM_L.
  [name='AU_P_IH_STAR_L']
  // ⭐ ROW AMR (register §1.-1246; AUS-M's Leontief mapping): the mining and non-market VA content (IO bridge mn_ih_io, n_ih_io) leave the market weight,
  // each as its RELATIVE price against the market VA price net of the first history quarter's (au_rp_qm0, au_rp_qg0); level conventions as the consumption target's.
  AU_P_IH_STAR_L = au_pih_wq*AU_P_QNM_L + (1 - au_pih_wq)*AU_P_M_L
                 + au_pih_wmn*(AU_P_QM_L + AU_PTREND_L - AU_P_QNM_L - au_rp_qm0) + au_pih_wnk*(AU_P_QG_L + AU_P_STAR_L - AU_P_QNM_L - au_rp_qg0);
  // au_pac.mod:2297  p_C_level = p_C_level(-1) + (pi_c - pibar_au) + pi_ss_au, the CONSUMPTION-
  // deflator LEVEL on STAGE 3a's AU_PI_C. LAUNCH-ZERO base: it has NO error-correction reader in the
  // AUSPAC (the b_ECM_pc leg stays absent, §1.-268) and its future reader is a DIFFERENCE against
  // AU_P_IH_L; production's SS has both at 0. PORT, term for term.
  [name='AU_P_C_L']
  AU_P_C_L = AU_P_C_L(-1) + (AU_PI_C - AU_PIBAR) + au_piss_au + AU_PITAR_DEV;   // ROW N3.1: the level trends at the TARGET
  // ======================================================================
  // ⭑⭑⭑ [X] PROGRAMME XD (row XD1, register §1.-1166; research/blocks/trade_fx/export_deflators_2026-11-10/DESIGN.md): THE EXPORT DEFLATORS BY TYPE,
  // matching the volume split -- resource (AU_X_RES, BOP 1400+1450+1500), farm (AU_X_AG, the R412 bundle), non-resource (AU_X_NR). Nominal exports are
  // their sum (identities/model.inc), and AU_P_X_L the aggregate implicit deflator there. [superseded 2026-11-10, PROGRAMME XD] ONE deflator for all
  // three: AU_P_X_STAR_L = AU_P_QNM_L + au_px_wqm*(AU_P_QM_L + AU_PTREND_L - AU_P_QNM_L) + au_px_wm*(AU_P_M_L + AU_P_STAR_L - AU_P_QNM_L) and AU_PI_X's law
  // (ROW DF, R427), which priced iron ore, wheat and education at one price.
  // THE A$ DRIVERS, ABSOLUTE 100 log levels. A world price in A$ = 100 log of the CPI (AU_PQ) + the REAL A$ price, which is the model's own
  // conversion (SP.H5, R368; M9a/M9b): the real US$ price + the real TWI (AU_S_GAP + AU_S_BAR, PERCENT) + 100 x the cross-rate wedge AU_XUSD_W, so
  // AU_PCOM_AUD_L = AU_PCOM_L + (AU_S_GAP + AU_S_BAR)/100 + AU_XUSD_W = log(the A$ index / the CPI) on history. These levels are therefore EXACTLY 100 log
  // of the nominal A$ prices on history and grow with the CPI on the projection (homogeneous). AU_PCOM_L, AU_PBULK_W and AU_XUSD_W are FRACTION logs,
  // bridged by a visible *100; AU_P_FARM_USD_L (100 log of the real US$ world farm-bundle price, deflated like AU_PCOM_L) is PERCENT. AU_PBULK_W and
  // AU_P_FARM_USD_L are EXOGENOUS (data on history, held at launch). RESIDUAL-FREE; Check H reads them here.
  // ⭐ ROW XP (review 2026-11-11, R434 delegation, register §1.-1169; first review A8, second review N1): the conversion price is the MARKET VA PRICE
  // LEVEL AU_P_QNM_L plus a launch constant au_xd_lvl (SET by prices.m: 100 log CPI - AU_P_QNM_L at the last history quarter, so every level is
  // unchanged at launch), the M9b idiom and the price the nominal exchange-rate law AU_E_L is built on. [superseded] 100*log(AU_PQ): the CPI LEVEL
  // shifts for ever against the VA price after an inflation-anchor shock (the kept cpi_rel_va row, §1.-558), and through these drivers that nominal
  // artefact became a real export-price gain (MCE eps_pibar_au output gap +0.012 pp at Q200 and rising; +0.0005 with this row). On history the
  // drivers now differ from 100 log of the nominal A$ prices by the CPI-to-VA-price wedge's drift from its launch value.
  [name='AU_P_BULK_XD_L']
  AU_P_BULK_XD_L = AU_P_QNM_L + au_xd_lvl + 100*(AU_PCOM_L + AU_PBULK_W + AU_XUSD_W) + AU_S_GAP + AU_S_BAR;
  [name='AU_P_COM_XD_L']
  AU_P_COM_XD_L = AU_P_QNM_L + au_xd_lvl + 100*(AU_PCOM_L + AU_XUSD_W) + AU_S_GAP + AU_S_BAR;
  [name='AU_P_FARM_XD_L']
  AU_P_FARM_XD_L = AU_P_QNM_L + au_xd_lvl + AU_P_FARM_USD_L + 100*AU_XUSD_W + AU_S_GAP + AU_S_BAR;
  [name='AU_P_PCM_XD_L']
  AU_P_PCM_XD_L = AU_P_QNM_L + AU_PCM_AUD_L - AU_PQ_NM_CYC;   // the competitor price in A$ (the non-energy import target's form)
  // THE TARGETS, homogeneous by construction (the weights ESTIMATED by DOLS on these histories, prices.m's XD section; the market VA price takes the
  // rest; each driver enters RELATIVE to AU_P_QNM_L, so a base offset is a constant, carried by df_ols's constant and SP.LD3a's launch rebase): resource exports on the A$ bulk-commodity price; farm exports on the world price of the bundle and the competitor price; non-resource
  // exports (services, manufactures, gold, metals, processed food) on the competitor price, the A$ all-items commodity price and the farm price.
  [name='AU_P_XRES_STAR_L']
  AU_P_XRES_STAR_L = AU_P_QNM_L + au_pxr_wb*(AU_P_BULK_XD_L - AU_P_QNM_L);
  [name='AU_P_XAG_STAR_L']
  AU_P_XAG_STAR_L = AU_P_QNM_L + au_pxa_wf*(AU_P_FARM_XD_L - AU_P_QNM_L) + au_pxa_wc*(AU_P_PCM_XD_L - AU_P_QNM_L);
  [name='AU_P_XNR_STAR_L']
  AU_P_XNR_STAR_L = AU_P_QNM_L + au_pxn_wc*(AU_P_PCM_XD_L - AU_P_QNM_L) + au_pxn_wm*(AU_P_COM_XD_L - AU_P_QNM_L) + au_pxn_wf*(AU_P_FARM_XD_L - AU_P_QNM_L);
  // THE LAWS, %/q, the DF form (homogeneous in the short run: the anchor share loads the target path); every coefficient ESTIMATED; each EC compares
  // ACTUAL levels (the PC0-prime convention); the launch gap is SP.LD3a's add-factor (auspac_baseline.m).
  [name='AU_PI_XRES']
  AU_PI_XRES = au_pxr_rho*AU_PI_XRES(-1)
           + au_pxr_b0*(AU_P_BULK_XD_L - AU_P_BULK_XD_L(-1))
           + au_pxr_b1*(AU_P_BULK_XD_L(-1) - AU_P_BULK_XD_L(-2))
           + (1 - au_pxr_rho - au_pxr_b0 - au_pxr_b1)*(au_piss_au + AU_PITAR_DEV)   // the target path (ROW PT1's convention)
           + au_pxr_ecm*(AU_P_XRES_STAR_L(-1) - AU_P_STAR_L(-1) - AU_P_XRES_L(-1))
           + res_AU_PI_XRES;
  [name='AU_PI_XAG']
  AU_PI_XAG = au_pxa_rho*AU_PI_XAG(-1)
           + au_pxa_f0*(AU_P_FARM_XD_L - AU_P_FARM_XD_L(-1))
           + au_pxa_c0*(AU_P_PCM_XD_L - AU_P_PCM_XD_L(-1))
           + au_pxa_c1*(AU_P_PCM_XD_L(-1) - AU_P_PCM_XD_L(-2))
           + (1 - au_pxa_rho - au_pxa_f0 - au_pxa_c0 - au_pxa_c1)*(au_piss_au + AU_PITAR_DEV)   // the target path (ROW PT1's convention)
           + au_pxa_ecm*(AU_P_XAG_STAR_L(-1) - AU_P_STAR_L(-1) - AU_P_XAG_L(-1))
           + res_AU_PI_XAG;
  [name='AU_PI_XNR']
  AU_PI_XNR = au_pxn_rho*AU_PI_XNR(-1)
           + au_pxn_c0*(AU_P_PCM_XD_L - AU_P_PCM_XD_L(-1))
           + au_pxn_m0*(AU_P_COM_XD_L - AU_P_COM_XD_L(-1))
           + au_pxn_f0*(AU_P_FARM_XD_L - AU_P_FARM_XD_L(-1))
           + (1 - au_pxn_rho - au_pxn_c0 - au_pxn_m0 - au_pxn_f0)*(au_piss_au + AU_PITAR_DEV)   // the target path (ROW PT1's convention)
           + au_pxn_ecm*(AU_P_XNR_STAR_L(-1) - AU_P_STAR_L(-1) - AU_P_XNR_L(-1))
           + res_AU_PI_XNR;
  // THE LEVELS, on AU_P_X_L's convention (net of the star; the level trends at the TARGET, ROW N3.1).
  [name='AU_P_XRES_L']
  AU_P_XRES_L = AU_P_XRES_L(-1) + (AU_PI_XRES - AU_PIBAR) + au_piss_au + AU_PITAR_DEV;
  [name='AU_P_XAG_L']
  AU_P_XAG_L = AU_P_XAG_L(-1) + (AU_PI_XAG - AU_PIBAR) + au_piss_au + AU_PITAR_DEV;
  [name='AU_P_XNR_L']
  AU_P_XNR_L = AU_P_XNR_L(-1) + (AU_PI_XNR - AU_PIBAR) + au_piss_au + AU_PITAR_DEV;
  // ======================================================================
  // ======================================================================

  // ======================================================================
  // [E] ⭑ M6 STAGE 8 ITEM E — THE TWO REMAINING PRICE-LEVEL ACCUMULATORS.
  // Same family, same PERCENT class, same absence of any bridge as [C] above and as
  // AU_P_QDW_LEVEL (dwelling.mod:576) and mining.mod's [B1e/f/g]. Both are read by nothing [superseded] -- TRUE when written, FALSE since
  // STAGE M2 (2026-09-21) gave AU_P_QDW_LEVEL its reader AU_VN_DW (the dwelling nominal VA), found by the CLASS R guard 2026-09-22 (1.-520)
  // live, which is the tranche's whole falsifiable prediction.

  // [E1] au_pac.mod:2302  p_M_level = p_M_level(-1) + (pi_m - pibar_au) + pi_ss_au.
  // The IMPORT-price LEVEL accumulator — structurally identical to AU_P_IB_L above, with
  // pi_m in place of pi_ib, and both its inputs are already live here.
  // ⭐ THIS IS THE OBJECT WHOSE ABSENCE FORCED [C]'s DROPPED ECM LEG, and building it paid
  // HALF that debt: p_IB_star_level (:2313) is omega_pib*pQ_level_nm + (1-omega_pib)*p_M_level,
  // so the (1-omega_pib) half exists here.
  // ⭐⭐ [2026-09-01, STAGE A: THE OTHER HALF NOW EXISTS TOO, and the objection this paragraph
  // raised is ANSWERED rather than overridden.] What stood here was: "THE OTHER HALF STILL DOES
  // NOT ... Writing it would mean substituting AU_PQ (a CPI) at omega_pib = 0.678, which is a
  // modelling decision and not a port." ⛔ THAT OBJECTION WAS CORRECT AND IS NOW MOOT ON ITS OWN
  // TERMS: the substitute is NOT a CPI. It is AU_PQ_NM, which §1.-245(7) ruled FOR THIS PURPOSE
  // (a domestic-absorption deflator, chosen over a CPI on a controlled test). The star level is
  // built at [A2b] and pi_ib's ECM leg at [C]. ⚠ The substitution is still a substitution — the
  // DFD-vs-VA import-price wedge is a ruled PERMANENT cap — so [A2b] is SUBST, not PORT.
  // [superseded 2026-09-03, ladder row 2.1] "AU_PI_M IS FROZEN, exactly as for AU_PI_IB, so this
  // level moves only with AU_PIBAR and its own history." AU_PI_M is now the live composite, so
  // this level accumulates production's (pi_m - pibar_au) as :2302 does.
  [name='AU_P_M_L']
  AU_P_M_L = AU_P_M_L(-1) + (AU_PI_M - AU_PIBAR) + au_piss_au + AU_PITAR_DEV;   // ROW N3.1: the level trends at the TARGET

  // [E2] au_pac.mod:2614  ln_P_star = ln_P_star(-1) + (pibar_au - pi_ss_au).
  // The target price LEVEL: a deterministic accumulator of the inflation-target gap, with ONE
  // live input. Note the sign is the MIRROR of the accumulators above — they carry
  // (inflation - target) + pi_ss, this carries (target - pi_ss) — and that is production's
  // arithmetic, not a transcription slip: ln_P is the TARGET path, ln_P_star + pQ_level.
  // ⛔ PORTED UNWIRED, and it will STAY unwired for a reason worth naming: its only production [superseded] NL7-F2 2026-09-27: AU_P_STAR_L now has 21 readers in the joint model (e.g. AU_PI_IB, AU_PI_C, AU_PI_AU_FOOD) -- the SUBST ruling on pQ_level does not block cross-block reads elsewhere.
  // reader is ln_P (:2616) = ln_P_star + pQ_level, and pQ_level is adjudicated SUBST (AU_PQ is
  // a CPI, production's pQ_level a four-sector VA composite). Inertness never justifies a
  // refusal (§8); it does oblige saying so.
  [name='AU_P_STAR_L']
  AU_P_STAR_L = AU_P_STAR_L(-1) + (AU_PIBAR - au_piss_au - AU_PITAR_DEV);   // ROW N3.1
  // ======================================================================

  // ======================================================================
  // [A] ⭑⭑⭑ STAGE A — THE THREE OBJECTS THE AU_PQ SPLIT UNBLOCKED.
  // Driver research/next_session.md §3 PHASE A; prereg
  // research/aupq_a1a2_2026-09-01/PREREG_A1_A2_VA_DEFLATOR_COMPANIONS.md.
  //
  // ⭐⭐⭐ WHAT CHANGED, AND IT IS ONE FACT. Stage PQ1 made AU_PQ_NM — the §1.-245(7) RULED
  // substitute for production's non-mining market VA deflator (ABS 5206 T5 dfd_ipd) —
  // ENDOGENOUS, hosting the price PAC equation. Three objects that this file previously
  // recorded as IMPOSSIBLE became CONSTRUCTIBLE by that single change. [C]'s header said the
  // ECM leg "cannot be written ... AUSPAC has NO VA DEFLATOR", and [E1] said writing the
  // star level "would mean substituting AU_PQ (a CPI) at omega_pib = 0.678, which is a
  // modelling decision and not a port". ⭑ THE SECOND OBJECTION IS ANSWERED, NOT OVERRIDDEN:
  // the substitute is no longer a CPI. It is AU_PQ_NM, the object §1.-245(7) ruled FOR THIS
  // PURPOSE. Both comments are corrected in place below rather than left to outlive their cause.
  //
  // ⛔ WHAT IS STILL TRUE AND IS NOT FIXED HERE: DFD is an EXPENDITURE deflator and
  // pQ_level_nm is a VALUE-ADDED price. They differ by the import-price wedge and §1.-245(7)
  // ruled that cap PERMANENT. Every object below INHERITS that cap. That is why [A1] can only
  // ever reach SUBST (coverage_map_pin.txt:101) and is NOT priced in coverage.
  //
  // ⛔ UNITS — the one real risk, and every bridge is VISIBLE (two-unit-class doctrine).
  // AU_PQ_NM is an INDEX; production's pQ_level_nm and pi_ss_au are PERCENT (%/q). So the
  // difference carries an explicit 100* at each site. There is no implicit rescale anywhere.

  // [A1] au_pac.mod:2220
  //      pQ_level_nm_cyc = pQ_level_nm_cyc(-1) + (pQ_level_nm - pQ_level_nm(-1) - pi_ss_au)
  // The DE-DRIFTED (SS = 0) VA-deflator companion. `pQ_level_nm - pQ_level_nm(-1)` IS
  // 100*diff(log(AU_PQ_NM)) because AUSPAC hosts production's own PAC equation in
  // diff(log(·)) form — the same object in difference, not an approximation of it.
  // ⛔ READ BY NOTHING TODAY, deliberately and disclosed: its value is that it is ONE OF
  // e_level's TWO BLOCKERS (the other is pcm_aud_level). Inertness never justifies a refusal
  // (§8); it does oblige saying so. Its landing is the prereg's CONTROL A-1 — it must move
  // ZERO equivalence legs, which is what makes [A2]'s leg attribution exact in a shared stage.
  [name='AU_PQ_NM_CYC']
  // ROW N3.1: THE ONE THAT MATTERS. This level sits inside the price ECM, so its path IS the nominal anchor: de-trended by a CONSTANT it
  // forces inflation back to the OLD pi_ss whatever the target; de-trended by AU_PIBAR (tested) the model loses its anchor and overshoots.
  AU_PQ_NM_CYC = AU_PQ_NM_CYC(-1) + 100*diff(log(AU_PQ_NM)) - au_piss_au - AU_PITAR_DEV;

  // [A2a] production's pQ_level_nm AS A LEVEL ON THIS FAMILY'S BASE. Same difference as [A1],
  // WITHOUT the de-drifting: production's pQ_level_nm trends at pi_ss_au, and so must this,
  // because [A2b] pairs it against AU_P_M_L, which carries production's own +pi_ss_au.
  // ⭐⭐ WHY A SEPARATE OBJECT AND NOT `100*log(AU_PQ_NM)` INLINE — this is the whole reason
  // the pair works. AU_PQ_NM is an INDEX: its raw log level carries an arbitrary base
  // (~100*log(100) = 460.5). AU_P_IB_L and AU_P_M_L are NORMALISED TO 0 AT THE LAUNCH DATE
  // (the AU_P_QDW_LEVEL / AU_PCM_F_L convention this family already uses). Writing the index's
  // raw log level into [A2b] would inject a ~460 constant into an ECM gap whose steady state
  // must be 0. The accumulator INHERITS the family normalisation instead, so NO new constant
  // is calibrated and none is invented — prices.m CONTROL A-C2 asserts the gap is exactly 0
  // at the launch date, which is the test that this reasoning is right.
  [name='AU_P_QNM_L']
  AU_P_QNM_L = AU_P_QNM_L(-1) + 100*diff(log(AU_PQ_NM));

  // [A2b] au_pac.mod:2313  p_IB_star_level = omega_pib*pQ_level_nm + (1-omega_pib)*p_M_level.
  // Production term for term at omega_pib = 0.678. ⛔ SUBST, NOT PORT: 67.8 % of this object
  // IS the substituted VA deflator, so it inherits that verdict on the pQ_level_nm_cyc rule
  // (coverage_map_pin.txt:101). Adjudicated in the pin, not assumed here.
  [name='AU_P_IB_STAR_L']
  // ⭐ ROW AMR (register §1.-1246): the mining and non-market VA content (IO bridge mn_ibx, n_ibx) out of the market weight, as relative prices (see [IH-star]).
  AU_P_IB_STAR_L = au_pib_wq*AU_P_QNM_L + (1 - au_pib_wq)*AU_P_M_L
                 + au_pib_wmn*(AU_P_QM_L + AU_PTREND_L - AU_P_QNM_L - au_rp_qm0) + au_pib_wnk*(AU_P_QG_L + AU_P_STAR_L - AU_P_QNM_L - au_rp_qg0);
  // ======================================================================

  // ======================================================================
  // [PPP] ⭑⭑⭑ PHASE B — THE NOMINAL FX LEVEL AND THE COMMODITY PRICE IN AUD.
  // au_pac.mod:2622-2627 (e_level) and :2648 (pcm_aud_level). Prereg
  // research/e_level_2026-09-01/PREREG_PHASE_B_E_LEVEL.md; register §1.-259 (the FIRST attempt,
  // which ABORTED) and §1.-262 (this one).
  //
  // ⭐⭐⭐ WHY THIS IS THE **FULL** PORT, PPP ANCHOR INCLUDED. T18 ruled the choice the
  // principal's because BOTH branches were bad: (i) drop the PPP leg -- REMOVING production's
  // only level anchor on a random-walk accumulator -- or (ii) a full port needing pcm_aud_level.
  // ⭑ BRANCH (ii) IS AVAILABLE: pcm_aud_level is a TWO-TERM IDENTITY, pcm_f_level + e_level, and
  // pcm_f_level is ALREADY LIVE as AU_PCM_F_L (mining.mod [B1]); STAGE A supplied AU_PQ_NM_CYC.
  // ⇒ THIS BUILD **ADDS** PRODUCTION'S ANCHOR. And the pair is NOT a cycle (T18 §1.1): AU_E_L
  // reads AU_PCM_AUD_L at a LAG while AU_PCM_AUD_L reads AU_E_L contemporaneously.
  //
  // ⛔⛔ THE FIRST ATTEMPT ABORTED HERE AND THE REASON IS WORTH THE SPACE. Battery PHB1 died on
  // its own control: "the launch-date PPP residual is 7.268607e+01, not 0". The anchor reads
  // s_bar as a LEVEL, and AU_S_BAR carried a raw-log base ~85 pp off production's pcom_bar = 0
  // steady state. ⭐ financial.mod:384 HAD ALREADY PREDICTED IT -- "that invariance does NOT
  // survive into a target equation" -- and this is that target equation. TWO fixes, both in this
  // commit: (1) AU_S_BAR now carries au_pcom_norm, this repo's OWN declared normalisation, which
  // fiscal.mod's AU_REV_RES_GAP and financial.mod's AU_NFA_BAR already use and AU_S_BAR alone
  // lacked; (2) AU_E_L's initial condition is set so the PPP disequilibrium is EXACTLY ZERO at
  // the launch date -- e_level's base is genuinely free (no data, no other consumer) and starting
  // the anchor in equilibrium is what reproduces production's SS, where all five objects are 0.
  //
  // ⛔⛔ UNITS — EVERY TERM IS PERCENT AND NO NEW BRIDGE IS WRITTEN. The hazard is a bridge that
  // DISAPPEARS: production writes 100*(s_gap - s_gap(-1)) because ITS s_gap is FRACTION; the
  // AUSPAC's AU_S_GAP is ALREADY PERCENT, so the same object is (AU_S_GAP - AU_S_GAP(-1)).
  // ⚠ DO NOT "RESTORE" THE 100 -- it is absorbed by the unit class, not dropped.
  // AU_S_BAR is PERCENT (its own *100), AU_PCM_F_L is PERCENT (mining.mod:78), AU_PQ_NM_CYC is
  // PERCENT by [A1]. ⛔ INHERITED, NOT REOPENED: mining.mod:460-463 discloses that production's
  // own beta_pcmf_us*(pibar_us(-1) - pi_ss_us)/100 is a FRACTION-scaled term in a PERCENT level.
  //
  // ⚠ WHAT IT IS WORTH: NOTHING LIVE IN THE AUSPAC READS EITHER OBJECT YET. Production's readers --
  // pQ_level_nm's theta_rer leg (0.0067, LIVE), ln_x_eq, and the trade-price family -- are all
  // still unported and NONE is smuggled in here. This phase makes them PORTABLE.
  // ⛔⛔ SO EXPECT 0 OF 136 LEGS TO MOVE -- AND THAT IS ALSO WHAT A CHERRYPICK FAILURE PRODUCES
  // (the STAGE A mistake, register §1.-258(3)). `0 legs` means nothing until the dimension triple
  // and Check S say the equations are IN the joint model. RULE 15: both names are in prices.m's
  // cherrypick list in this same edit, and CONTROL A-C7 asserts it.
  [name='AU_E_L']
  AU_E_L = AU_E_L(-1) + res_AU_E_L
         + (AU_S_GAP - AU_S_GAP(-1)) + (AU_S_BAR - AU_S_BAR(-1))
  // ⭐⭐ ROW RX1 (R409, register §1.-1131; PREREG_RX1.md): ONE REAL EXCHANGE RATE. The nominal rate moves with the total real rate AU_S_GAP + AU_S_BAR
  // PLUS the inflation differential, so in deviations the PPP real rate 100*AU_RER_PQ_GAP = (AU_PCM_AUD_L - AU_PQ_NM_CYC) IS AU_S_GAP + AU_S_BAR (ECB-BASE
  // eq. 38's prices at 1/-1; FR-BDF's q = xi + p - p*). SUPERSEDED: - au_lambda_ppp*(AU_PCM_AUD_L(-1) - AU_PQ_NM_CYC(-1) - AU_S_BAR(-1)): a PPP
  // correction that let the latent gap and the PPP real rate part (IRD, §1.-1130: +12.5 % against -0.2 % at Q40 under a nominal pin). All PERCENT.
         + (AU_PQ_NM_CYC - AU_PQ_NM_CYC(-1)) - (AU_PCM_F_L - AU_PCM_F_L(-1));

  // au_pac.mod:2648. A pure identity, RESIDUAL-FREE -- so Check H holds its history to its own
  // law, which is the acceptance test for the .m/.mod replication rule.
  [name='AU_PCM_AUD_L']
  AU_PCM_AUD_L = AU_PCM_F_L + AU_E_L;

  // ======================================================================
  // ⭑⭑⭑ [RER] LADDER ROW 2.1 (2026-09-03): the theta_rer fold. Both inputs PERCENT (PHASE B and
  // STAGE A), the host's LHS is a log difference (FRACTION), so the /100 is the ONE visible bridge
  // and it lives HERE, inside the fold, not on the host's coefficient (trap 40). Production's SS
  // has pcm_aud_level = pQ_level_nm_cyc = 0 (au_pac.mod:3820/:3824), so the gap's SS is 0 and
  // the leg is a pure error correction. RESIDUAL-FREE; Check H reads it against this line.
  [name='AU_RER_PQ_GAP']
  AU_RER_PQ_GAP = (AU_PCM_AUD_L - AU_PQ_NM_CYC)/100;
  // ⭐ ROW RE (R433, register §1.-1165): the price law's fold. Its SS is 0 again, as the reference intended: AU_S_BAR_REF equals AU_S_BAR on
  // history (so this IS AU_RER_PQ_GAP there) and is held at launch on the projection. Both inputs PERCENT; the /100 is the visible bridge.
  // RESIDUAL-FREE; Check H reads it against this line.
  [name='AU_RER_PQ_EQ']
  AU_RER_PQ_EQ = AU_RER_PQ_GAP - (AU_S_BAR - AU_S_BAR_REF)/100;

  // ROW MB (register §1.-1249): the margin legs' regressors. FRACTION class: AU_RER_PQ_GAP carries its own /100; the commodity
  // leg bridges AU_S_GAP, AU_S_BAR and AU_PQ_NM_CYC (percent) by a visible /100; AU_PCOM_L is a fraction log level.
  [name='AU_PQ_MGN_M']
  AU_PQ_MGN_M = AU_RER_PQ_GAP - AU_RER_PQ_GAP(-1);
  [name='AU_PQ_MGN_C']
  AU_PQ_MGN_C = AU_PCOM_L - AU_PCOM_L(-1) + (AU_S_GAP + AU_S_BAR - AU_S_GAP(-1) - AU_S_BAR(-1))/100 - (AU_PQ_NM_CYC - AU_PQ_NM_CYC(-1))/100;
  // ======================================================================

  // ======================================================================
  // ⭑⭑⭑ [C] PHASE C STEP 1 (2026-09-02) — PRODUCTION'S IMPORT-PRICE BLOCK.
  // au_pac.mod :2660, :3039, :3042, :3046, :3049, :3052, :3060. Seven equations.
  //
  // ⭐⭐⭐ THE DRIVER SAID THIS PHASE HAD TO START WITH A DATA-LAYER CHANGE. IT DOES NOT, AND
  // THE REASON IS THIS REPO'S OWN IDIOM. next_session_2sept.md §3.1 measured, correctly, that
  // AUSPAC carries NO import-price data -- AU_PI_M's history is GENERATED by production's
  // belief law (belief_core_dbase.m:112-125), build_dbase.m has no such series and
  // model_data_quarterly.csv has no such column. All true. But the inference "⇒ PHASE C's
  // first step is a build_dbase.m change" does not follow: pi_m_ne and pi_m_e are FULLY
  // MODEL-DETERMINED endogenous equations, exactly as pi_ib is, and prices.m:322 already
  // states the rule for that case -- "NO DATA ... the history is GENERATED BY THE PORTED LAW
  // with res_AU_PI_IB identically zero". These two follow it. NO data file is touched.
  // ⭐⭐ AND §3.2's MODELLING DECISION DISSOLVES WITH IT. The warning -- that recovering the
  // 95 % non-energy leg by differencing a 6457 fixed-basket INDEX against a 5206 implicit
  // DEFLATOR is a modelling decision -- is sound, and is about a construction THIS PHASE DOES
  // NOT PERFORM. pi_m_ne is not a residual of pi_m and pi_m_e; it is production's own
  // equation. The ABS 6457 files stay unused and stay valid; they matter only to a stage that
  // ESTIMATES these coefficients rather than PORTING them.
  //
  // [superseded 2026-09-03, ladder row 2.1] "AU_PI_M IS DELIBERATELY NOT TOUCHED HERE, AND THE
  // INERTNESS IS THE DESIGN. Nothing outside this family reads it while AU_PI_M stays a frozen
  // varexo, so STEP 2's flip (:3056) carries an EXACT attribution." The design worked as
  // written: STEP 1 measured 0 of 136 legs moved, and the flip -- imports.mod's AU_PI_M, with
  // the theta_rer fold -- is what row 2.1 attributes. The family is LIVE from here.
  // ⛔⛔ SO EXPECT 0 OF 136 LEGS TO MOVE -- AND THAT IS ALSO EXACTLY WHAT A CHERRYPICK FAILURE
  // PRODUCES (§7.1, register §1.-258(3), where the prediction was confirmed for the wrong
  // reason). `0 legs` means NOTHING until the dimension triple and Check S say these equations
  // are IN the joint model. RULE 15: all seven names are in prices.m's cherrypick list in this
  // same edit, and CONTROL C1-C7 asserts it BEFORE a battery is spent.
  //
  // ⛔ THE SUBSTITUTION, NAMED: production's piQ is WHOLE-ECONOMY VA inflation and AUSPAC has
  // no piQ. alpha_pm_ne = 0.0568 and alpha_pm_e = 0.05 are BOTH NON-ZERO, so the leg has real
  // numerical content and the alpha_pib = 0 precedent (omit it, prices.mod [C] above) DOES NOT
  // TRANSFER -- it must be written. Of the two available substitutes the NARROWER one is used:
  // 100*diff(log(AU_PQ_NM)), NON-MINING VA inflation, a VA deflator standing for a VA deflator
  // and differing only in mining coverage -- against the standing CPI-for-VA substitution,
  // which is a consumer price standing for a value-added price. It is available only because
  // PQ1 made AU_PQ_NM endogenous, and it is already a written object here ([A1] builds
  // AU_PQ_NM_CYC from exactly this expression). ⇒ THESE ROWS ARE SUBST/PARTIAL, NEVER PORT.
  // Disclosed here and adjudicated in coverage_map_pin.txt, not papered over.
  //
  // ⛔⛔ THE BASE, AND IT IS §7.5's TRAP LIVE ON THIS EXACT ECM. Production's SS sets
  // p_M_ne_star_level = p_M_ne_level = 0 (:3670-3671), so ITS error-correction disequilibrium
  // is zero at steady state. THE AUSPAC'S IS NOT, and PHASE B's own anchor is the reason: [PPP]
  // above error-corrects AU_PCM_AUD_L - AU_PQ_NM_CYC to AU_S_BAR, NOT to zero. A launch-zero
  // seed for AU_P_M_NE_L would therefore start this ECM at (1 - au_pmne_w)*AU_S_BAR != 0 -- a
  // CONSTANT injected into an error-correction term, which is battery PHB1's abort verbatim
  // and exactly what [C]'s own :395 note warns of for AU_P_IB_STAR_L.
  // ⇒ THE CURE IS THE ONE [PPP] ALREADY USES: prices.m seeds AU_P_M_NE_L and AU_P_M_E_L so
  // that EACH ECM DISEQUILIBRIUM IS EXACTLY ZERO AT THE LAUNCH DATE, not so the level is zero.
  // Both bases are free at this step (no data, and no consumer until STEP 2). CONTROL C1-C3
  // asserts it, and is written to fire the same way PHB1's did.
  // ⛔ REJECTED: subtracting AU_S_BAR inside the star definition. It would add a term
  // production does not have. Unfaithful, and it would hide the base problem rather than fix it.
  //
  // ⛔ UNITS — EVERY TERM IS PERCENT AND NO BRIDGE IS WRITTEN, WHICH IS A CLAIM, NOT AN
  // OMISSION. AU_PIBAR, au_piss_au, AU_PCM_AUD_L, AU_PQ_NM_CYC, AU_P_QNM_L, AU_P_FUEL_USD_L
  // and AU_E_L are all PERCENT-class; 100*diff(log(AU_PQ_NM)) is percent BY ITS OWN 100.
  // Production's originals are percent throughout, so there is nothing to bridge. CONTROL
  // C1-C5 tests the one term that could hide a rescale.
  // ⚠ THESE ARE ORDINARY EQUATIONS, NOT PAC HOSTS, so §7.4's additive-part restriction does
  // not apply and no fold is needed. §7.3 does apply: every LHS below is a BARE variable.

  // au_pac.mod:2660  p_fuel_aud_level = p_fuel_usd_level + e_level.  A pure identity,
  // RESIDUAL-FREE -- so Check H holds its history to its own law. ⭐ Its coverage row was the
  // one candidate in this family whose blocker column already read NONE.
  // ⭐ ROW M9b (ruling R418, register §1.-1146; review M9): the REAL US$ fuel price at the REAL A$ rate (S_GAP + S_BAR + the cross-rate wedge, FRACTION -> *100) plus domestic
  // cyclical inflation, + a launch constant (prices.m) so the launch level is unchanged. [superseded 2026-11-07, ROW M9b] + AU_E_L, the NOMINAL
  // TWI: a foreign price-level rise read as an A$ fuel price fall (Addendum J).
  [name='AU_P_FUEL_AUD_L']
  AU_P_FUEL_AUD_L = AU_P_FUEL_USD_L + AU_S_GAP + AU_S_BAR + 100*AU_XUSD_W + AU_PQ_NM_CYC + au_m9b_lvl;

  // au_pac.mod:3039  p_M_ne_star_level = pQ_level_nm + (1-beta0_pm)*(pcm_aud_level - pQ_level_nm_cyc).
  // The NON-ENERGY import price's long-run target: a blend of the domestic VA deflator and the
  // commodity price in AUD. RESIDUAL-FREE.
  [name='AU_P_M_NE_STAR_L']
  AU_P_M_NE_STAR_L = AU_P_QNM_L + (1 - au_pmne_w)*(AU_PCM_AUD_L - AU_PQ_NM_CYC);

  // au_pac.mod:3042  pi_m_ne.  The NON-ENERGY import price inflation rate: own inertia, the
  // piQ leg (SUBST, see above), the target anchor, a short-run pass-through from the AUD
  // commodity price, and the ECM onto the target level.
  [name='AU_PI_M_NE']
  AU_PI_M_NE = au_pmne_rho*AU_PI_M_NE(-1)
             + au_pmne_alpha*(100*diff(log(AU_PQ_NM)))
             + (1 - au_pmne_rho - au_pmne_alpha)*(au_piss_au + AU_PITAR_DEV)   // ROW PT1 (R398, §1.-1105): reads the target path, not the belief AU_PIBAR; a belief shock has no cost behind it
             + au_pmne_sr*(AU_PCM_AUD_L - AU_PCM_AUD_L(-1))
  // ROW PC0-prime (register 1.-564): the EC compares ACTUAL levels
             + au_pmne_ecm*(AU_P_M_NE_STAR_L(-1) - AU_P_STAR_L(-1) - AU_P_M_NE_L(-1))
             + res_AU_PI_M_NE;

  // au_pac.mod:3060  p_M_ne_level = p_M_ne_level(-1) + (pi_m_ne - pibar_au) + pi_ss_au.
  // The same family, sign and trending offset as AU_P_IB_L / AU_P_M_L above. RESIDUAL-FREE.
  [name='AU_P_M_NE_L']
  AU_P_M_NE_L = AU_P_M_NE_L(-1) + (AU_PI_M_NE - AU_PIBAR) + au_piss_au + AU_PITAR_DEV;   // ROW N3.1: the level trends at the TARGET

  // au_pac.mod:3046  p_M_e_star_level = pQ_level_nm + beta0_pm_e*(p_fuel_aud_level - pQ_level_nm_cyc).
  // The ENERGY counterpart of AU_P_M_NE_STAR_L, on fuel-in-AUD instead of the commodity basket.
  // ⚠ NOTE THE WEIGHT SITS ON THE OTHER SIDE: production writes (1-beta0_pm) for the
  // non-energy leg and beta0_pm_e for the energy one. That asymmetry is production's and is
  // reproduced verbatim, not tidied.
  // NOTE (2026-11-29, review finding F09, register 1.-1222): REPORTING ONLY since row DF (R427) -- AU_PI_M_E follows the A$ fuel price one for one (the same ABS series) and no equation reads this target.
  [name='AU_P_M_E_STAR_L']
  AU_P_M_E_STAR_L = AU_P_QNM_L + au_pme_w*(AU_P_FUEL_AUD_L - AU_PQ_NM_CYC);

  // au_pac.mod:3052  pi_m_e.  Same five-leg shape as AU_PI_M_NE, with the short-run
  // pass-through on fuel-in-AUD rather than the commodity basket.
  [name='AU_PI_M_E']
  // ⭐ ROW DF (ruling R427, register §1.-1158): AN IDENTITY. The energy import price IS the A$ fuel price: on history both are the ABS 6457 SITC-3 mineral fuels import price
  // (build_foreign_prices_q.py builds AU_P_FUEL_AUD_L's real US$ leg from it; a fit of one on the other: pass-through 1.02, t 184). AU_P_FUEL_AUD_L
  // is a level net of the trend path (AU_PQ_NM_CYC's convention), so the full inflation adds the target path back. res_AU_PI_M_E carries the
  // history's conversion gap (US CPI against the domestic cyclical price). [superseded 2026-11-08, ROW DF (ruling R427, register §1.-1158)] the five-leg EC law on the
  // reference's placeholder coefficients au_pme_rho 0.1, au_pme_alpha 0.05, au_pme_sr 0.8, au_pme_ecm 0.1 (they stay declared for the history code).
  AU_PI_M_E = (AU_P_FUEL_AUD_L - AU_P_FUEL_AUD_L(-1)) + au_piss_au + AU_PITAR_DEV
            + res_AU_PI_M_E;

  // au_pac.mod:3049  p_M_e_level = p_M_e_level(-1) + (pi_m_e - pibar_au) + pi_ss_au.
  [name='AU_P_M_E_L']
  AU_P_M_E_L = AU_P_M_E_L(-1) + (AU_PI_M_E - AU_PIBAR) + au_piss_au + AU_PITAR_DEV;   // ROW N3.1: the level trends at the TARGET

  // ======================================================================
  // ⭑⭑⭑ STAGE 1 — THE MINING VA DEFLATOR (2026-09-02). au_pac.mod:2453, :2405.
  // Prereg research/phase_c_2026-09-02/PREREG_MINING_VA_DEFLATOR.md.
  //
  // ⛔⛔ TWO BRIDGES, AND BOTH ARE THIS REPO'S OWN EXISTING IDIOM, NOT NEW INVENTIONS.
  // [1] eps_tot_perm HAS NO CARRIER IN THE AUSPAC AND THE SUBSTITUTION IS AN IDENTITY.
  //     mining.m:241-245 established it, forced by the container forbidding one residual in two
  //     equations: AU_PCOM_BAR = AU_PCOM_BAR(-1) + res_AU_PCOM_BAR, so
  //         eps_tot_perm == AU_PCOM_BAR - AU_PCOM_BAR(-1)   at every date, in every simulation.
  //     This equation reuses THAT, and deliberately does NOT read res_AU_PCOM_BAR, which would
  //     be the forbidden second use. CONTROL MQ-C6 asserts the identity against mining.m's own
  //     construction.
  // [2] THE 100* IS THE PERCENT BRIDGE AND IT IS MEASURED, NOT ASSUMED. mining.m:248-250 says
  //     it in its own words: production's dln_pcom and pcom_bar are PERCENT; AUSPAC's
  //     AU_DPCOM and AU_PCOM_BAR are FRACTION (build_dbase.m:153 sets AU_PCOM_L = log(pcom)).
  //     Measured: sd(AU_DPCOM) = 0.067 (percent would be ~6.7), and AU_S_BAR's own sd 9.975
  //     reproduces au_theta_rer_com*100*sd(AU_PCOM_BAR) = 0.214*100*0.466 EXACTLY.
  //     ⚠⚠ belief_core_decl.inc:38 annotates AU_DPCOM as "percent". THAT NAMES PRODUCTION'S
  //     CLASS, NOT THE AUSPAC'S, and building from it without this bridge is a 100x error.
  //     CONTROL MQ-C5 asserts the class rather than trusting either comment.
  // ⭐ AU_E_L takes NO BRIDGE: AUSPAC's AU_E_L equation already omits production's 100* on
  // s_gap because AU_S_GAP is PERCENT, so AU_E_L and e_level are the same class.
  //
  // ⚠ AU_E_L(-2) IS A SECOND LAG in a maximum_lag 1 model, so Dynare creates ONE auxiliary --
  // predicted as endo +3 / aux +1, not +2 (prereg MQ-P1). Production writes the same lag.
  [name='AU_PI_Q_M']
  AU_PI_Q_M = au_pqm_rho*AU_PI_Q_M(-1)
  // ⭐ ROW M9a (ruling R416, register §1.-1142/-1144; review M9): the driver is the REAL A$ commodity price (R368's object: the real US$ index at the total real rate
  // S_GAP + S_BAR and the cross-rate wedge AU_XUSD_W, FRACTION -> *100) plus domestic cyclical inflation AU_PQ_NM_CYC, i.e. the A$ commodity
  // price net of the inflation trend. [superseded 2026-11-07, ROW M9a] AU_E_L - AU_E_L(-1): the REAL US$ price at the NOMINAL TWI, which
  // subtracted the foreign price level dAU_PCM_F_L (a +3.57 % foreign price level left the mining VA price -4.2 % permanently; PREREG_ISB Addendum J).
  // REVIEW ROW 1.1 (2026-11-10, research/audits_reviews/dynamics_review_2026-11-10, finding A1): the OBSERVED price level change. [superseded] 100*AU_DPCOM + 100*dAU_PCOM_BAR,
  // which never followed AU_PCOM_L back to trend (a +10 % one-quarter rise left the level up for ever).
            + au_pqm_alpha0*(100*(AU_PCOM_L - AU_PCOM_L(-1))
                             + (AU_S_GAP + AU_S_BAR) - (AU_S_GAP(-1) + AU_S_BAR(-1)) + 100*(AU_XUSD_W - AU_XUSD_W(-1))
                             + AU_PQ_NM_CYC - AU_PQ_NM_CYC(-1))
            + au_pqm_alpha1*(100*(AU_PCOM_L(-1) - AU_PCOM_L(-2)) + (AU_S_GAP(-1) + AU_S_BAR(-1)) - (AU_S_GAP(-2) + AU_S_BAR(-2))
                             + 100*(AU_XUSD_W(-1) - AU_XUSD_W(-2)) + AU_PQ_NM_CYC(-1) - AU_PQ_NM_CYC(-2))
  // ROW PM0 (register 1.-573): the domestic INPUT-COST leg, so a uniform nominal shift moves the mining VA deflator 1:1 (the FX leg's long-run
  // pass-through is (a0 + a1)/(1 - rho), the commodity leverage -- 1.17 on the ISCL1 record [superseded: 1.53, the ported values] -- which must apply
  // to the RELATIVE commodity price only)
            - (au_pqm_alpha0 + au_pqm_alpha1 - 1 + au_pqm_rho)*(AU_PQ_NM_CYC - AU_PQ_NM_CYC(-1))
  // ROW SP.H2b (register §1.-926): the residual that carries the mining VA deflator's data on history; zero in simulation
            + res_AU_PI_Q_M;

  // au_pac.mod:2405 -- a pure accumulator, RESIDUAL-FREE, no anchor and no trending offset.
  // ⛔ NOTE WHAT IS *ABSENT*: unlike AU_P_M_L / AU_P_IB_L / AU_P_M_NE_L this carries NO
  // (- AU_PIBAR + au_piss_au) term, because production's :2405 does not. pi_Q_m has no pibar
  // anchor at all -- at rest its three drivers are zero and pi_Q_m = rho*pi_Q_m(-1), so its
  // steady state is ZERO, not pibar_au. Adding the family's usual offset here would inject a
  // permanent +0.625 %/q drift into a level that production leaves flat.
  [name='AU_P_QM_L']
  AU_P_QM_L = AU_P_QM_L(-1) + AU_PI_Q_M;

  // ======================================================================
  // ⭑⭑⭑ STAGE 2 — THE CPI's FOOD AND ENERGY COMPONENTS (2026-09-02).
  // Prereg research/phase_c_2026-09-02/PREREG_CPI_COMPONENTS.md; motivation in §1.-272.
  //
  // ⛔ NO UNIT BRIDGE ANYWHERE, AND ITS ABSENCE IS ASSERTED RATHER THAN ASSUMED. Every object
  // here is PERCENT-class -- AU_P_OIL_USD_L (sd 93.2), AU_P_M_E_L (79.4), AU_P_QNM_L (21.8),
  // AU_E_L (16.8), AU_PIBAR (0.039 %/q) -- and production's equations are PERCENT throughout.
  // CONTROL EF-C5 asserts the level inputs are PERCENT-sized, so a future rebase cannot make
  // this a silent 100x error. That is STAGE 1's AU_DPCOM lesson applied forward.

  // [E0] au_pac.mod:2653 -- oil in AUD. A PURE TWO-TERM IDENTITY, residual-free, and the same
  // shape as PHASE C STEP 1's AU_P_FUEL_AUD_L. Its blocker column already read NONE.
  // ⭐ ROW M9b (ruling R418, register §1.-1146; review M9): as AU_P_FUEL_AUD_L. [superseded 2026-11-07, ROW M9b] + AU_E_L.
  [name='AU_P_OIL_AUD_L']
  AU_P_OIL_AUD_L = AU_P_OIL_USD_L + AU_S_GAP + AU_S_BAR + 100*AU_XUSD_W + AU_PQ_NM_CYC + au_m9b_lvl;

  // ---- ENERGY. :3302, :3308, :3305. ⭐ THE LARGEST Q1 CONTRIBUTOR OF THE FOUR (+0.1335), and
  // it was unblocked by PHASE C STEP 1: its star level reads p_M_e_level = AU_P_M_E_L.
  [name='AU_P_EN_STAR_L']
  AU_P_EN_STAR_L = (1 - au_en_omega)*AU_P_QNM_L + au_en_omega*AU_P_M_E_L;

  // ⛔⛔ ONE LEG IS DELIBERATELY OMITTED AND IT IS A STRUCTURAL ZERO. Production writes
  // `+ delta_energy_pcom*(dln_pcom + e_level - e_level(-1))` and delta_energy_pcom = 0, with
  // production's own comment reading "SHIPS 0: see the parameter block". Carrying it would ship
  // a DEAD CHANNEL WEARING A LIVE LEG'S NAME -- trap 11, and the alpha_pib = 0 precedent this
  // file already follows. CONTROL EF-C6 asserts it is still zero, so the day production makes
  // it non-zero this decision is re-adjudicated rather than silently wrong.
  [name='AU_PI_AU_EN']
  AU_PI_AU_EN = AU_PIBAR + au_en_rho*(AU_PI_AU_EN(-1) - AU_PIBAR)
  // ROW PC0-prime (register 1.-564): the growth leg reads the ACTUAL target growth (its P_M_E part is net) and the EC compares ACTUAL levels
              + (1 - au_en_rho)*((AU_P_EN_STAR_L - AU_P_EN_STAR_L(-1)) + au_en_omega*(AU_P_STAR_L - AU_P_STAR_L(-1)) - AU_PIBAR)
              + au_en_ecm*(AU_P_EN_STAR_L(-1) - (1 - au_en_omega)*AU_P_STAR_L(-1) - AU_P_EN_L(-1))
  // ROW SP.H2c (register §1.-928): the residual that carries the CPI energy data on history; zero in simulation
              + res_AU_PI_AU_EN;

  [name='AU_P_EN_L']
  AU_P_EN_L = AU_P_EN_L(-1) + (AU_PI_AU_EN - AU_PIBAR) + au_piss_au + AU_PITAR_DEV;   // ROW N3.1: the level trends at the TARGET

  // ---- FOOD. :3290, :3296, :3293. Its star reads OIL-in-AUD, which [E0] above supplies.
  [name='AU_P_FOOD_STAR_L']
  AU_P_FOOD_STAR_L = AU_P_QNM_L + au_food_omega*(AU_P_OIL_AUD_L - AU_PQ_NM_CYC);

  // ⛔ The delta_food_pcom leg is omitted on the identical ground: it too SHIPS 0 (EF-C6).
  [name='AU_PI_AU_FOOD']
  AU_PI_AU_FOOD = AU_PIBAR + au_food_rho*(AU_PI_AU_FOOD(-1) - AU_PIBAR)
                + (1 - au_food_rho)*((AU_P_FOOD_STAR_L - AU_P_FOOD_STAR_L(-1)) - AU_PIBAR)
  // ROW PC0-prime (register 1.-564): the EC compares ACTUAL levels
                + au_food_ecm*(AU_P_FOOD_STAR_L(-1) - AU_P_STAR_L(-1) - AU_P_FOOD_L(-1))
  // ROW SP.H2c (register §1.-928): the residual that carries the CPI food data on history; zero in simulation
                + res_AU_PI_AU_FOOD;

  [name='AU_P_FOOD_L']
  AU_P_FOOD_L = AU_P_FOOD_L(-1) + (AU_PI_AU_FOOD - AU_PIBAR) + au_piss_au + AU_PITAR_DEV;   // ROW N3.1: the level trends at the TARGET

  // ======================================================================
  // ⭑⭑⭑ STAGE 3a — THE pi_au AGGREGATE (2026-09-02). Prereg PREREG_CPI_AGGREGATE.md.
  //
  // ⛔⛔ AU_PI_C IS NOT A PURE RENAME OF AU_CPI's RHS, AND THE DIFFERENCE IS A SECOND OBJECT
  // MISMATCH. AU_CPI writes its AR term as au_pc_rho*diff(log(AU_PQ(-1))) -- LAGGED HEADLINE --
  // where production's pi_c (:3063) writes rho_pc*pi_c(-1) -- LAGGED CORE. This equation uses
  // AU_PI_C(-1), production's object. ⇒ the repair is made HERE and changes NO leg, because
  // nothing reads AU_PI_C until STAGE 3b flips AU_CPI. [superseded] NL7-F2 2026-09-27: STAGE 3b landed -- AU_CPI/AU_PQ now reads AU_PI_AU, which reads AU_PI_AU_CORE, which reads AU_PI_C. Recorded so 3b's attribution names BOTH
  // repairs (the aggregate AND the AR object), not one.
  //
  // ⛔ UNITS: AU_PI_C is PERCENT, production's own class. That is why AU_CPI's three /100
  // bridges become ONE visible 100* on diff(log(AU_PQ_NM)) here -- AU_PI_G and AU_PI_M are already PERCENT and take none.
  // ROW FC3 (2026-11-14): AU_TAU_GST_GAP is NOT percent, it is a FRACTION, and carries its own visible 100* on the GST term below. [superseded] 'AU_TAU_GST_GAP are already PERCENT and take none'. §8.6: the LHS is bare, the 100* is on
  // the right.
  //
  // ⭐ ROW N3.3 (2026-09-21, register §1.-494): THE b_ECM_pc CPI-LEVEL LEG IS PRESENT. §1.-268 built it and reverted it on a
  // production-parity kill clause; under the dd-form charter (§1.-451) the feature it supplies is EXACT-tier: without a level anchor a
  // permanent inflation-target change leaves the consumer price level 2.67 % above every other deflator and dwelling investment +0.47 %.
  // The star level is the integral of THIS equation's own rate law (composite AU_P_M_L, as AU_PI_M is read above); au_pc_lvl0 is the
  // gap's launch value, so the leg is zero at launch.
  [name='AU_PI_C']
  // ⭐ ROW DF (ruling R427, register §1.-1158): FR-BDF's form (wp736 eq 80; the 2026 update eq 51) -- an anchor share on the target path, market VA and import inflation, the
  // energy and food legs (R381) and the GST gap, and the level EC on the IO SECTOR-CONTENT target: a dollar of consumption at the market VA price
  // (1 - wn - wdw - wl), the non-market VA price (au_pc_wn), the dwelling VA price (au_pc_wdw; rents are 22 % of consumption) and the import level
  // (au_pc_wl), all FULL levels; au_pc_lvl0 zeroes the gap at launch (ROW N3.3). rho, alpha, sm, en, food and the EC ESTIMATED (prices.m DF);
  // au_pc_gst stays ported (its estimate is insignificant). [superseded 2026-11-08, ROW DF (ruling R427, register §1.-1158)] the partial-adjustment form au_pc_rho*AU_PI_C(-1)
  // + (1-au_pc_rho)*((1-au_pc_omega)*(au_pc_w_nm*piQ + au_pc_w_nmk*AU_PI_G) + au_pc_omega*AU_PI_M), the EC on (1-omega)*P_QNM + omega*P_M, the
  // energy and food legs quasi-differenced at au_pc_rho (au_pc_omega, au_pc_w_nm, au_pc_w_nmk stay declared for the history code).
  AU_PI_C = au_pc_rho*AU_PI_C(-1)
          + au_pc_alpha*100*diff(log(AU_PQ_NM))
          + au_pc_sm*AU_PI_M
          + (1 - au_pc_rho - au_pc_alpha - au_pc_sm)*(au_piss_au + AU_PITAR_DEV)
          + au_gstpt_sr*100*(diff(AU_TAU_GST_GAP) - au_pc_rho*diff(AU_TAU_GST_GAP(-1)))   // ROW GST (programme A3): the impact, quasi-differenced on the own lag; was the LEVEL of the gap at the ported au_pc_gst
          + au_b_ecm_pc*( (1 - au_pc_wn - au_pc_wdw - au_pc_wl)*AU_P_QNM_L(-1) + au_pc_wn*(AU_P_QG_L(-1) + AU_P_STAR_L(-1))
                          + au_pc_wmn*(AU_P_QM_L(-1) + AU_PTREND_L(-1) - AU_P_QNM_L(-1) - au_rp_qm0)   // ROW AMR (register §1.-1246): mining content (IO bridge mn_c)
                          + au_pc_wdw*(AU_P_QDW_LEVEL(-1) + AU_PTREND_L(-1)) + au_pc_wl*(AU_P_M_L(-1) + AU_P_STAR_L(-1))
                          - AU_P_C_L(-1) - AU_P_STAR_L(-1) - au_pc_lvl0 + au_gstpt_lr*100*AU_TAU_GST_GAP(-1) )   // ROW GST: the tax is in the level the EC closes on
          + au_pc_en*(AU_PI_AU_EN - AU_PIBAR)
          + au_pc_food*(AU_PI_AU_FOOD - AU_PIBAR)
          + res_AU_PI_C;

  // au_pac.mod:3314 -- pi_au_core = pi_c + eps_pi. A pure identity plus production's own shock.
  [name='AU_PI_AU_CORE']
  // R381: the CPI core is the consumption deflator LESS its energy and food legs (the CPI carries its own energy and food components)
  // ROW DF (ruling R427, register §1.-1158): the legs are no longer quasi-differenced (the consumption law above). [superseded 2026-11-08] + au_pc_en*au_pc_rho*(...)(-1) terms.
  AU_PI_AU_CORE = AU_PI_C
          - au_pc_en*(AU_PI_AU_EN - AU_PIBAR)
          - au_pc_food*(AU_PI_AU_FOOD - AU_PIBAR)
          + res_AU_PI_AU_CORE;

  // au_pac.mod:2293 -- the CPI as a structural aggregate. RESIDUAL-FREE, as production's is.
  // ⭐ THE FOUR WEIGHTS SUM TO EXACTLY 1 and that is load-bearing, not tidy: without it the
  // aggregate has no steady state and every wall measures a drifting object. CONTROL AG-C4
  // asserts it on production's values -- the PQ1-D control's reason, reused.
  // ⚠ THE RENT LEG IS (AU_PIBAR + AU_PI_Q_DW), production's own SS-exact form: a trend plus the
  // dwelling-rent deflator, NOT a separate estimated component. AU_PI_Q_DW is already PORT.
  [name='AU_PI_AU']
  AU_PI_AU = au_cpi_w_food*AU_PI_AU_FOOD + au_cpi_w_en*AU_PI_AU_EN
           + au_cpi_w_rent*AU_PI_AU_RENT   // ROW SP.DN6 (R349): [superseded 2026-10-27] au_cpi_w_rent*(AU_PIBAR + AU_PI_Q_DW), now the named object AU_PI_AU_RENT below
           + (1 - au_cpi_w_food - au_cpi_w_en - au_cpi_w_rent)*AU_PI_AU_CORE;
  // ROW SP.DN6 (R349, register 1.-1038): the rent leg, PERCENT on PERCENT (no bridge). With the residual at zero (all projection) this is the old rent term exactly; on history the residual
  // carries CPI rents growth minus the dwellings VA deflator leg. AU_PI_Q_DW is also the ownership-of-dwellings deflator, so it is not overwritten with CPI rents.
  // ROW AU2.B4 (2026-11-15, audit 2: research/model_build/programmes/close_out_2026-11-13/evidence/audit2/FINDINGS.md): the rent leg adds the inflation TARGET (au_piss_au + AU_PITAR_DEV, the object every deflator law adds) to the dwelling price inflation, not the belief anchor AU_PIBAR. Since R426
  // AU_PI_Q_DW is net of the TARGET, so with the anchor here the rent LEVEL drifted by the cumulated gap between anchor and target (an anchor impulse of 1 lifted it about 14 and the CPI level about 0.93).
  // [superseded 2026-11-15, row AU2.B4] AU_PIBAR + AU_PI_Q_DW + res_AU_PI_AU_RENT. The history twin in prices.m reads the same right-hand side, so the residual is this equation's residual on history.
  [name='AU_PI_AU_RENT']
  AU_PI_AU_RENT = au_piss_au + AU_PITAR_DEV + AU_PI_Q_DW + res_AU_PI_AU_RENT;
  // ======================================================================
  // ======================================================================
  // ======================================================================
  // ======================================================================
  // ======================================================================

  // ======================================================================
  // [F] ⭑ T9 TRANCHE 2 -- THE TWO NOMINAL EXPENDITURE LEVELS WHOSE DEFLATOR EXISTS HERE.
  // Pre-registration: research/t9_2026-08-31/PREREG_T9_TRANCHE2_NOMINAL_AND_IDENTITIES.md
  //
  // ⛔⛔ THE /100 IS THE WHOLE RISK IN THIS PAIR AND IT IS WRITTEN VISIBLY. p_M_level and
  // p_IB_level are PERCENT-class (production divides by 100 at :2912/:2917 for exactly this
  // reason); ln_m_level and ln_IB are LOGS. A folded or missing bridge would inflate the
  // deflator's contribution 100-fold -- trap 40's class -- so prices.m's CONTROL T9B-C3
  // asserts the bridge STRUCTURALLY, by regexp over this file's code lines, rather than by
  // reading the number it produces.
  //
  // ⚠ THE LEVEL BASE IS THE AUSPAC'S, NOT PRODUCTION'S, AND NO CONSTANT IS INVENTED TO HIDE IT.
  // Production's ln_m_level / ln_IB are deviation accumulators; AU_M and AU_IB are ACTUAL
  // levels in $bn (build_dbase.m), which is why both are adjudicated DDFORM. So these two rows
  // carry AUSPAC's own base and their FIRST DIFFERENCE -- the only content a nominal log
  // level has -- is production's exactly. CONTROL T9B-C1 asserts that decomposition, and it is
  // base-invariant by construction, which is why it is the correctness test and std() is not.
  //
  // ⛔ PORTED UNWIRED: nothing in AUSPAC reads either. [superseded 2026-09-03, ladder row 2.6: the
  // sentence that follows was TRUE when written and is FALSE since rows 2.3a/2.4a built AU_P_C_L,
  // AU_P_IH_L and AU_P_X_L (and T13 built AU_P_QG_L / AU_GN_L). ln_XN, ln_CN and ln_IHN LAND as
  // [F3]-[F5] below; only ln_YEN cannot follow, because pQ_level is the §1.-245(7) substitute.]
  // Their five overlay siblings
  // (ln_YEN/XN/CN/IHN/GN) are NOT here and cannot be -- p_C_level, p_X_level, p_IH_level and
  // p_Qg_level have no AUSPAC counterpart, because AUSPAC carries no pi_c / pi_x / pi_ih /
  // pi_g. [E]'s header above says the same thing from the other side: it built the two
  // accumulators it could.

  // [F1] au_pac.mod:2912  ln_MN = ln_m_level + p_M_level/100.
  [name='AU_MN_L']
  AU_MN_L = log(AU_M) + AU_P_M_L/100;

  // [F2] au_pac.mod:2917  ln_IBN = ln_IB + p_IB_level/100.
  [name='AU_IBN_L']
  AU_IBN_L = log(AU_IB) + AU_P_IB_L/100;

  // ⭐ LADDER ROW 2.6 (2026-09-03, §1.-300) [F3]-[F5]: the three overlay siblings whose deflator now
  // exists -- AU_P_X_L (row 2.4a), AU_P_C_L and AU_P_IH_L (row 2.3a). Same idiom, same two controls
  // (prices.m R26-C1 growth decomposition, R26-C3 the /100 VISIBLE, asserted structurally), same
  // level-base disclosure: AU_X / AU_HH_COR / AU_IH are ACTUAL levels (DDFORM for ln_x_level / ln_C /
  // ln_IH), so each row carries AUSPAC's base and its FIRST DIFFERENCE is production's exactly.
  // ⛔ PORTED UNWIRED: nothing in AUSPAC reads any of the three, and nothing live reads them in
  // production either (REPORTING-ONLY: share_*_nom closures, tbn_gdp). AU_HH_COR IS total consumption
  // (its growth law carries the rent leg since M6 STAGE 8 ITEM B), which is what makes it ln_C.
  // ⚠ AU_CN_L sits one suffix from AU_CN_GAP, the CHINA IP gap (mining.mod): two objects, trap 42.
  // [F3] au_pac.mod:2910  ln_XN  = ln_x_level + p_X_level/100.
  [name='AU_XN_L']
  AU_XN_L = log(AU_X) + AU_P_X_L/100;
  // [F4] au_pac.mod:2915  ln_CN  = ln_C + p_C_level/100.
  [name='AU_CN_L']
  AU_CN_L = log(AU_HH_COR) + AU_P_C_L/100;
  // [F5] au_pac.mod:2919  ln_IHN = ln_IH + p_IH_level/100.
  [name='AU_IHN_L']
  AU_IHN_L = log(AU_IH) + AU_P_IH_L/100;

  // ⭐ LADDER ROW 2.6 [T]: production's TRADABLES / NON-TRADABLES inflation proxies (au_pac.mod:3319,
  // :3322), reporting-only there and PORTED UNWIRED here (read by nothing in AUSPAC).
  // ⛔⛔ TWO BRIDGES, BOTH VISIBLE, BOTH PRODUCTION'S OWN CLASS. (i) The commodity leg reads
  // 100*AU_DPCOM + AU_E_L - AU_E_L(-1): AUSPAC's AU_DPCOM is FRACTION where production's dln_pcom is
  // PERCENT -- the STAGE 1 AU_PI_Q_M idiom (:2455's bracket), asserted structurally by R26-C4.
  // (ii) Production writes delta_trad_s*(100*s_gap) because ITS s_gap is FRACTION; AUSPAC's AU_S_GAP
  // is ALREADY PERCENT, so the x100 DISAPPEARS -- the e_level precedent: a bridge that vanishes needs
  // the comment and NOT the multiplier, and R26-C4 asserts the ABSENCE of any multiplier on AU_S_GAP
  // here. Every other term is PERCENT (AU_PI_M, AU_PIBAR, AU_E_L, AU_PI_AU). Check BR: factor 1 x4.
  // [T1] au_pac.mod:3319  pi_au_trad = delta_trad_pm*pi_m + (1-delta_trad_pm)*pibar_au
  //                        + delta_trad_pcom*(dln_pcom + e_level - e_level(-1)) + delta_trad_s*(100*s_gap).
  // ⚠ RV2.6: REPORTING-ONLY (read only by AU_PI_AU_NONTRAD, which nothing reads). Inherited verbatim: au_delta_trad_s*AU_S_GAP is a LEVEL inside an
  // inflation rate, so a sustained exchange-rate gap raises tradables inflation indefinitely; disclosed, not fixed.
  [name='AU_PI_AU_TRAD']
  AU_PI_AU_TRAD = au_delta_trad_pm*AU_PI_M + (1 - au_delta_trad_pm)*AU_PIBAR
                + au_delta_trad_pcom*(100*AU_DPCOM + AU_E_L - AU_E_L(-1))
                + au_delta_trad_s*AU_S_GAP;
  // [T2] au_pac.mod:3322  pi_au_nontrad = (pi_au - w_cpi_trad*pi_au_trad)/(1 - w_cpi_trad).
  [name='AU_PI_AU_NONTRAD']
  AU_PI_AU_NONTRAD = (AU_PI_AU - au_cpi_trad_w*AU_PI_AU_TRAD)/(1 - au_cpi_trad_w);
  // ======================================================================

  // ======================================================================
  // [G] ⭑⭑⭑ T13 — THE GOVERNMENT-DEFLATOR CASCADE. Pre-registration:
  // research/t9_2026-08-31/PREREG_T13_GOVT_DEFLATOR_CASCADE.md
  //     pi_w_nmk (:2452) -> pi_g (:3107) -> p_Qg_level (:2117) -> ln_GN (:2921)
  //
  // ⛔⛔ TWO UNIT BRIDGES IN OPPOSITE DIRECTIONS IN ONE CHAIN, and that is the hazard this
  // section was scoped around. Production's pi_w / pi_w_nmk / pi_g / pibar_au / pi_ss_au /
  // p_Qg_level are ALL PERCENT (%/q), so [G2] and [G3] carry NO bridge at all. But AUSPAC
  // has NO VARIABLE HOLDING production's pi_w -- AU_W is the wage LEVEL, and wages.mod:49
  // says it in its own words: "this LHS is diff(log(AU_W)), i.e. pi_w/100". So [G1] needs a
  // visible x100, and [G4] the usual /100 the other way. ⭐ The x100 is NOT a new pattern
  // here: AU_PIW_LIVE above already writes 100*(diff(log(AU_W)) - diff(AU_PROD_TR)).
  // prices.m CONTROL T13-C2 asserts BOTH bridges STRUCTURALLY, by regexp over this file's
  // code lines, built by CONCATENATION and never sprintf (trap 56).
  //
  // ⚠ AU_PIBAR HERE IS THE BELIEF FORM and is not cherrypicked, so the JOINT model takes the
  // LIVE law from the policy block -- the identical standing AU_P_IB_L / AU_P_M_L /
  // AU_P_STAR_L already have, and they are adjudicated PORT on it.
  //
  // ⚠⚠ DISCLOSED, NOT DISCOVERED LATER: pi_w_nmk and pi_g are LIVE in production and this
  // chain sits on top of a wage host the coverage pin adjudicates PARTIAL. In the AUSPAC the
  // chain is PORTED UNWIRED -- nothing reads any of the four -- which is the tranche's own [superseded] NL7-F2 2026-09-27: 3 of 4 are now read (AU_PI_W_NMK by AU_PI_G, AU_PI_G by AU_PI_C/AU_P_QG_L, AU_P_QG_L by AU_GN_L/AU_EN_G/AU_EN_IG/AU_VN_NMK); AU_GN_L alone remains unread.
  // falsifiable prediction, not a claim that the partiality does not matter.

  // [G1] au_pac.mod:2452  pi_w_nmk = rho_wnmk*pi_w_nmk(-1) + (1-rho_wnmk)*pi_w + eps_wnmk.
  // The PUBLIC-SECTOR wage follower: an AR(1) toward aggregate wage inflation.
  [name='AU_PI_W_NMK']
  AU_PI_W_NMK = au_rho_wnmk*AU_PI_W_NMK(-1)
              + (1 - au_rho_wnmk)*100*diff(log(AU_W))
              + res_AU_PI_W_NMK;

  // [G5] ⭑ T15 — au_pac.mod:2449  pi_w_m = rho_wm*pi_w_m(-1) + (1-rho_wm)*pi_w
  //                                        + theta_wm*(100*(dln_ib_m - dln_k_m)) + eps_wm.
  // The MINING wage satellite, [G1]'s sibling: the same AR(1) toward aggregate wage inflation,
  // plus a build-phase capex spillover. ⛔ TWO x100 BRIDGES AND BOTH ARE MANDATORY: the first is
  // [G1]'s (AU_W is the wage LEVEL, so percent pi_w is 100*diff(log(AU_W))); the SECOND is
  // PRODUCTION'S OWN -- it writes 100*(dln_ib_m - dln_k_m) because those are fraction log
  // differences and pi_w_m is percent, and AUSPAC's diff(log(AU_IB_M)) and AU_DLN_KM are the
  // same fraction class, so that x100 TRANSFERS UNCHANGED rather than being re-derived.
  // ⚠ pi_w_m IS READ BY NOTHING IN PRODUCTION -- checked over the whole reference graph, and
  // production's own :2450 comment says it ("additive; aggregate pi_w never recomposed"). So it
  // is PORTED UNWIRED here BECAUSE IT IS UNWIRED THERE, which is a stronger statement than the
  // usual one. ⚠ Same disclosure as [G1]: it sits on a wage host adjudicated PARTIAL.
  // ⭐ theta_wm = 0.0013 is small, and prices.m CONTROL T15-C5 MEASURES the capex leg's share of
  // this row's variation rather than assuming it is visible -- an invisible leg is Check J's class.
  // ⚠ RV2.6 (§1.-1052+): REPORTING-ONLY (read by no equation). Its mining bracket is NOT de-drifted the way the wage Phillips curve's is
  // (wages.mod: diff(log(AU_IB_M)) - au_g_km/100 - AU_DLN_KM), so it carries a constant +au_theta_wm*au_g_km (~+0.0007 pp/q); disclosed, not fixed.
  [name='AU_PI_W_M']
  AU_PI_W_M = au_rho_wm*AU_PI_W_M(-1)
            + (1 - au_rho_wm)*100*diff(log(AU_W))
            + au_theta_wm*(100*(diff(log(AU_IB_M)) - AU_DLN_KM))
            + res_AU_PI_W_M;

  // [G2] au_pac.mod:3107  pi_g = rho_pg*pi_g(-1) + alpha_pg*(pi_w_nmk - prod_pub)
  //                              + (1 - rho_pg - alpha_pg)*pibar_au + eps_pg.
  // The GOVERNMENT consumption deflator: public wages plus a Baumol productivity term,
  // anchored on the inflation target. ⛔ au_rho_pg = 0 and au_prod_pub = 0 in production, and
  // BOTH ARE WRITTEN OUT rather than folded away -- the equation keeps production's shape and
  // T13-C3 fires the day either moves.
  [name='AU_PI_G']
  AU_PI_G = au_rho_pg*AU_PI_G(-1)
          // ⭐ ROW PG (the principal, 2026-11-21, re-opening R110; register §1.-1198): the EFFICIENT wage, public-wage inflation less trend productivity growth, as FR-BDF
          // (wp736 eq. 92: pi_G = 0.54*(pi_W - d ebar) + 0.46*pibar). AU_PROD_LAB is the trend the wage law grows with; it is a FRACTION-class log level and this law
          // PERCENT a quarter: the 100* is the visible bridge. With no offset the non-market price outran every other price for ever (§1.-638, §1.-1197).
          // [superseded 2026-11-21, row PG] au_alpha_pg*(AU_PI_W_NMK - au_prod_pub): "a Baumol productivity term", au_prod_pub zero.
          + au_alpha_pg*(AU_PI_W_NMK - au_prod_pub - au_pg_eff_on*100*diff(AU_PROD_LAB))
          // ⭐ ROW R426 (ruling R426, register §1.-1157): the anchor share reads MARKET VA INFLATION, so the non-market price follows the market price level one for one (row WP3
          // made that level drift; with the target here it followed only the wage share alpha). A cost, not a belief, so PT1's reason holds.
          // [superseded 2026-11-08, R426] (1 - au_rho_pg - au_alpha_pg)*(au_piss_au + AU_PITAR_DEV), ROW PT1 (R398, §1.-1105): the target path.
          + (1 - au_rho_pg - au_alpha_pg)*100*diff(log(AU_PQ_NM))
          + res_AU_PI_G;

  // [G3] au_pac.mod:2117  p_Qg_level = p_Qg_level(-1) + (pi_g - pibar_au) + pi_ss_au.
  // The government-deflator LEVEL accumulator -- the same family, sign and trending offset as
  // AU_P_IB_L and AU_P_M_L above, with pi_g in place of pi_ib / pi_m. Residual-free.
  [name='AU_P_QG_L']
  AU_P_QG_L = AU_P_QG_L(-1) + (AU_PI_G - AU_PIBAR) + au_piss_au + AU_PITAR_DEV;   // ROW N3.1: the level trends at the TARGET

  // [G4] au_pac.mod:2921  ln_GN = ln_G + p_Qg_level/100. Nominal government consumption.
  // ⚠ Same LEVEL-BASE disclosure as [F]: AU_G is an ACTUAL level in $bn (build_dbase.m:328)
  // where production's ln_G is a deviation accumulator, so this row carries AUSPAC's base
  // and its FIRST DIFFERENCE is production's exactly. T13-C1 tests the growth, not the level,
  // and no normalising constant is invented.
  [name='AU_GN_L']
  AU_GN_L = log(AU_G) + AU_P_QG_L/100;
  // ======================================================================

end;
