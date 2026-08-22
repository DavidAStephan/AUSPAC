// --+ options: stochastic,transform_unary_ops,json=compute +--
// dd-twin imports (register §1.-74 Phase C).
//
// THE PER-BLOCK PRECONDITION (§1.-72/§1.-73). Production's non-energy import target is
//   ln_m_ne_eq = beta_m_ne*ln_d_iad_ne + gamma_m_pne*((p_M_ne_level - pQ_level_nm)/100)
//              + chi_m_cyc*(yhat_nm_dem(-1)/w_qn_nm)                  (au_pac.mod:3007)
// with beta_m_ne = 1, gamma_m_pne = -0.8615 LIVE, chi_m_cyc = 0.5 LIVE.
// Two live stationary loadings, and they split the two ways the ruling recognises:
//   * the RELATIVE IMPORT PRICE is constructible — a depreciation raises it — so it is
//     declared as the kind-ll component at production's own weight;
//   * the OUTPUT GAP (chi_m_cyc = 0.5, and it is large) is DECLARED as the second
//     kind-ll component at chi_m_cyc_w = chi_m_cyc/w_qn_nm.
//     ⚠⚠ THIS BULLET READ "is NOT constructible ... the twin has no supply block ...
//     LIVE-BUT-UNAVAILABLE, so a NAMED DEBT, not a component at an invented weight ...
//     the single largest disclosed absence in this block" [superseded] — correct at
//     §1.-73, void from §1.-75 when the supply block constructed the gap, and
//     CONTRADICTED BY THIS FILE'S OWN TARGET EQUATION, which has declared the component
//     ever since (WALL 6 reads it at ratio 9.221, the strongest ll row in the twin).
//     Both halves of the file were true at different times and nobody reconciled them.
//     Corrected at §1.-99's follow-up; found by Check T CLASS C.
//
// THE SCALE DRIVER — REBUILT AT §1.-78, AND THE ELASTICITY IS NOW IMPOSED.
//
// §1.-74 shipped DOMESTIC ABSORPTION (AU_YER - AU_X + AU_M) at an ESTIMATED
// elasticity, disclosing: "Production imposes beta_m_ne = 1 on an index that is
// ALREADY import-content-weighted; the twin's absorption is not, so imposing 1 on it
// would be imposing a different restriction under the same number." That reasoning
// was right, and §1.-77 then measured what it cost: the free estimate au_m_abs =
// 1.731 is the largest single contributor to a no-shock baseline that DEGENERATES
// from Q137, with imports reaching 13x GDP by Q520.
//
// ⚠ THE PRINCIPAL HAS RULED: THE TWIN'S LONG-RUN IMPORT ELASTICITY IS 1. It is an
// IMPOSED THEORY TARGET, not an estimate, and is not to be re-litigated.
//
// The ruling is executed the way §1.-77's employment elasticity was: by fixing the
// OBJECT first, so the restriction is imposed on the same thing production restricts
// rather than overriding an estimate of something else. The driver is now AU_IAD_L,
// the twin's port of production's `ln_d_iad_ne` (au_pac.mod:3003) — see
// data/build_dbase.m for the full construction note and ../iad_weights.m for the
// primitives. The weights are IMPORT-CONTENT-WEIGHTED EXPENDITURE SHARES that sum to
// exactly 1, which is what makes "unit elasticity" a restriction on this index and
// not on this index times an arbitrary scale.
//
// TWO object mismatches with raw absorption, and the SECOND is the easy one to miss:
//   1. WEIGHTING. Government carries 0.0833 here against a 22.9% expenditure share,
//      because G has the lowest import content of any component (mu_iad_g = 0.0959).
//   2. EXPORTS. AU_ABS excludes exports ENTIRELY; production's index carries them at
//      w_iad_ne_x = 0.1316. Australian exports are import-intensive in the sense that
//      matters here — they are a quarter of final demand.
// Both push the same way: the weighted index grows FASTER than raw absorption, so the
// free estimate on it must come out BELOW 1.731. blocks/imports.m estimates it freely
// FIRST and reports the number beside the imposed 1, per the decision rule.
//
// ⚠ STILL SIMPLIFIED, and stated: no ENERGY import twin (production splits at
// w_m_ne = 0.95 / w_m_e = 0.05, the twin has one aggregate import series) and no
// q_iad_* WITHIN-LEG intensities. The second costs less than it looks: every q_iad_*
// is a derived residual pinned so the value-weighted average is exactly 1
// (au_pac.mod:1655, :1663, :1753), so they carry ZERO aggregate elasticity and their
// omission is a composition simplification only.

@#define pac_params = ["au_beta_discount_m", "au_ecm_pac_m", "au_m_pac_L1"]
@#define pac_vals   = [0.98, 0.10, 0.10]

eparams_m2 = struct();
@#for i in 2:length(pac_params)
eparams_m2.@{pac_params[i]}=@{pac_vals[i]};
@#endfor

var
AU_M
AU_M_O
AU_M_tmp
AU_M_TARGET
AU_S_GAP
AU_Y_GAP
AU_IAD_L
;

varexo
res_AU_M
res_AU_M_O
res_AU_S_GAP
res_AU_Y_GAP
res_AU_IAD_L

// The six final-demand components of the weighted index. EXOGENOUS here (this block
// estimates in isolation off the bridge) and ENDOGENOUS in the joint model, where
// each is produced by its own block — the same varexo/endogenous resolution
// aggregate() already performs for AU_S_GAP and AU_Y_GAP.
AU_HH_COR
AU_IB_NM
AU_IB_M
AU_IH
AU_G
AU_X
;

parameters
au_m_o_drift
au_m_o_ar_L1
au_s_gap_ar_L1
au_imp_tar_const
@#for el in pac_params
@{el}
@#endfor

au_m_abs
gamma_m_w
chi_m_cyc_w
au_ygap_ar_L1

// --- the I-O import-content primitives, PORTED from au_pac.mod, and the six index
// weights DERIVED from them with production's own algebra. Declared as parameters
// rather than typed as numbers so cherrypick carries the derivation's OUTPUT into
// the joint model and ../iad_weights.m can be checked against it.
mu_iad_c mu_iad_ib chi_iad_ih mu_iad_ih mu_iad_g chi_iad_x mu_iad_x mu_iad_ig om_iad_ibm
iad_w_c iad_w_ib iad_w_ih iad_w_gc iad_w_x iad_w_gi iad_w_ib_m
N_iad_tw
w_iad_c w_iad_ibnm w_iad_ibm w_iad_ih w_iad_g w_iad_x
;

@#for el in 1:length(pac_params)
@{pac_params[el]} = @{pac_vals[el]};
@#endfor

au_m_o_drift     = 0.008;
au_m_o_ar_L1     = 0.30;
au_s_gap_ar_L1   = 0.90;
au_imp_tar_const = 0.0;

// ⚠ THE LONG-RUN IMPORT ELASTICITY IS 1 — IMPOSED THEORY TARGET, principal ruling
// 2026-08-20. Production's own beta_m_ne = 1.00 (au_pac.mod:3008, "theory unit demand
// elasticity (imposed)") on the same object. blocks/imports.m estimates it FREELY
// first and reports the free number beside this one; the imposed value is what the
// block ships. Do not re-litigate (register §5).
au_m_abs         = 1.00;

// ---------------------------------------------------------------------------
// THE IMPORT-CONTENT-WEIGHTED FINAL-DEMAND INDEX — production's construction,
// ported. mu_* are the io_bridge imp_* rows (import content per dollar, direct plus
// imported intermediates pulled in by the domestic chain; NOT leak_*, which adds net
// product taxes). w_* are the steady-state expenditure shares of GDP. Every value is
// READ from au_pac.mod at the cited line; none is re-derived.
// ---------------------------------------------------------------------------
mu_iad_c   = 0.215480000000;             // au_pac.mod:1707  = io_bridge imp_c
mu_iad_ib  = 0.313865000000;             // au_pac.mod:1708  = io_bridge imp_ibx
chi_iad_ih = 1.132838509317;             // au_pac.mod:1709
mu_iad_ih  = 0.161 * chi_iad_ih;         // au_pac.mod:1710  = io_bridge imp_ih
mu_iad_g   = 0.095941000000;             // au_pac.mod:1711  = io_bridge imp_g
chi_iad_x  = 0.359863501484;             // au_pac.mod:1712
mu_iad_x   = 0.337 * chi_iad_x;          // au_pac.mod:1713  = io_bridge imp_x
mu_iad_ig  = 0.263295000000;             // au_pac.mod:1716  = io_bridge imp_gi
om_iad_ibm = 0.313865000000;             // au_pac.mod:1717  at chi_mcapex = 1

iad_w_c    = 0.55;   // w_c
iad_w_ib   = 0.13;   // w_ib     TOTAL business investment, mining included
iad_w_ih   = 0.06;   // w_ih
iad_w_gc   = 0.20;   // w_gc
iad_w_x    = 0.25;   // w_x
iad_w_gi   = 0.04;   // w_gi     general-government GFCF
iad_w_ib_m = 0.21;   // w_ib_m   mining share OF business investment

// production's N_iad_ne, au_pac.mod:1713. The ig leg is IN the normaliser: it is not
// dropped, it is folded into the non-mining investment weight below.
N_iad_tw = mu_iad_c*iad_w_c + mu_iad_ib*iad_w_ib*(1 - iad_w_ib_m)
         + om_iad_ibm*iad_w_ib*iad_w_ib_m
         + mu_iad_ih*iad_w_ih + mu_iad_g*iad_w_gc + mu_iad_x*iad_w_x
         + mu_iad_ig*iad_w_gi;

// The EFFECTIVE loadings of production's `iad` equation (au_pac.mod:2993), read off
// that equation and not off the w_iad_ne_* names: its investment leg is
//   w_iad_ne_ib*((dln_ib - g_ib) - w_ib_m*dln_ib_m) + s_iad_ne_ibm*w_ib_m*dln_ib_m
// so non-mining investment growth loads at w_iad_ne_ib*(1 - w_ib_m).
//
// ig FOLDS INTO the non-mining investment leg because the twin's AU_IB_NM — the ABS
// 5204 T64 15-market-industry GFCF benchmark — CONTAINS government-owned entities'
// capital formation, and §1.-75 established independently that public investment must
// already sit inside one of the twin's investment series (the demand remainder is
// -0.16% of GDP and cannot hold it). Dropping the leg instead would put the weights
// at 0.9543 and silently turn "impose 1" into "impose 0.954".
w_iad_c    =  mu_iad_c*iad_w_c / N_iad_tw;
w_iad_ibnm = (mu_iad_ib*iad_w_ib*(1 - iad_w_ib_m) + mu_iad_ig*iad_w_gi) / N_iad_tw;
w_iad_ibm  =  om_iad_ibm*iad_w_ib*iad_w_ib_m / N_iad_tw;
w_iad_ih   =  mu_iad_ih*iad_w_ih / N_iad_tw;
w_iad_g    =  mu_iad_g*iad_w_gc / N_iad_tw;
w_iad_x    =  mu_iad_x*iad_w_x / N_iad_tw;

// IMPOSED (disclosed): the relative-import-price weight, at production's own
// gamma_m_pne with the percent -> fraction bridge in one place. SIGN: AU_S_GAP is
// NEGATIVE for an appreciation and an appreciation makes imports CHEAPER, so with
// production's gamma_m_pne = -0.8615 the twin's weight is -(-0.8615)/100 < 0 on
// s_gap — i.e. a depreciation (s_gap > 0) LOWERS desired imports. Production's sign,
// re-expressed in the twin's variable.
gamma_m_w = -0.008615;
au_ygap_ar_L1 = 0.85;

// ⚠ THE §1.-74 DEBT IS DISCHARGED. That entry recorded chi_m_cyc = 0.5 as the single
// largest disclosed absence in this block — imports are the most cyclical part of
// Australian demand and half a unit of output-gap elasticity is exactly the
// cyclicality the twin could not carry. The supply block (§1.-75) constructs the gap,
// so the loading is wired at production's own value with the one visible bridge:
// production loads chi_m_cyc*(yhat_nm_dem/w_qn_nm), so 0.5/0.583. Both sides are
// FRACTION class, so there is no /100 here and there should not be one.
chi_m_cyc_w = 0.857633;

var_model(model_name = esat_m, eqtags = ['AU_M_O', 'AU_S_GAP', 'AU_Y_GAP']);

pac_model(auxiliary_model_name = esat_m, discount = au_beta_discount_m, model_name = pac_m);

pac_target_info(pac_m);
  target AU_M_TARGET;
  auxname_target_nonstationary AU_M_TARGET_ns;

  component AU_M_O;
    auxname pe_m_o;
    kind dd;
    growth diff(AU_M_O(-1));

  component AU_S_GAP;
    auxname pe_m_s;
    kind ll;

  component AU_Y_GAP;
    auxname pe_m_ygap;
    kind ll;

end;

model;

  [name='AU_M_O']
  diff(AU_M_O) = au_m_o_drift + au_m_o_ar_L1*diff(AU_M_O(-1)) + res_AU_M_O;

  [name='AU_S_GAP']
  AU_S_GAP = au_s_gap_ar_L1*AU_S_GAP(-1) + res_AU_S_GAP;

  [name='AU_Y_GAP']
  AU_Y_GAP = au_ygap_ar_L1*AU_Y_GAP(-1) + res_AU_Y_GAP;

  [name='AU_M_TARGET']
  AU_M_TARGET = AU_M_O + gamma_m_w*AU_S_GAP + chi_m_cyc_w*AU_Y_GAP;

  [name='AU_IMP_PAC']
  diff(log(AU_M)) = au_ecm_pac_m*(AU_M_TARGET(-1) - log(AU_M(-1)))
  + au_m_pac_L1*diff(log(AU_M(-1)))
  + pac_expectation(pac_m)
  + res_AU_M;

  // THE IMPORT-CONTENT-WEIGHTED FINAL-DEMAND INDEX. Production accumulates weighted
  // GROWTH rates into a level (au_pac.mod:3003, ln_d_iad_ne = ln_d_iad_ne(-1) + iad)
  // because its variables ARE growth rates; with constant weights that accumulator IS
  // the weighted sum of log levels up to a constant of integration, and the O-target
  // below carries a free constant that absorbs it. So the level form is exact.
  //
  // It is an IDENTITY carrying a residual, and the residual is the guard: WALL 10 in
  // gates/pilot_gate.m inverts res_AU_IAD_L on history and requires machine zero,
  // which fails if these weights and ../iad_weights.m's ever disagree.
  [name='AU_IAD_L']
  AU_IAD_L = w_iad_c*log(AU_HH_COR) + w_iad_ibnm*log(AU_IB_NM) + w_iad_ibm*log(AU_IB_M)
           + w_iad_ih*log(AU_IH) + w_iad_g*log(AU_G) + w_iad_x*log(AU_X)
           + res_AU_IAD_L;

  [name='AU_IMP_TARGET', rename='AU_M_tmp->AU_M_O']
  AU_M_tmp = au_imp_tar_const + au_m_abs*AU_IAD_L(-1) + res_AU_M_O;

end;
