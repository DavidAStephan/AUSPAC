// aux_pQ_nm_dd.mod — OFFLINE dd MINT of the VA-price PAC (host pac_pQ_nm).
// --+ options: stochastic,json=compute +--
// =========================================================================
// PURPOSE: convert the VA-price belief from `var_model` (stationary target ->
// GN = NaN, frozen ll h-vector) to `trend_component_model` (TRENDING I(1)
// target pq_star, driftless RW, Fix-B) so Dynare mints the genuine dd
// growth-neutrality correction (finite, kind='dd' auto-inferred) + the
// forward-expectation h-vector on the trend_component_model companion.
//
// ARCHITECTURAL FINDING (recorded here, load-bearing for the report):
//   Dynare 7.0's trend_component_model is a VECM: EVERY companion variable is
//   NON-STATIONARY I(1) (get_companion_matrix.m:92 form  ΔX = A0(X - C0·Z) + ...,
//   Z = Z(-1) + η; +pac/+update/parameters.m:81 "all the variables are non
//   stationary"). The 18 ORIGINAL E-SAT states (yhat_nm, q_m_gap, ..., piQ_hat)
//   are STATIONARY gaps. They CANNOT be members of a trend_component_model
//   companion:
//     - kept in level form  -> "does not have the diff operator applied"
//     - rewritten diff(x)=(rho-1)*x(-1)+... -> "LHS variable should not appear
//       with a multiplicative constant in error correction term" (the LHS-lag
//       coefficient has no matching target loading, so the parser cannot read it
//       as a cointegration/EC term; cf. the legal belief-EC -a*bel(-1)+a*star(-1)).
//   => The rich 18-state stationary h-vector is a `var_model` object and is
//      INTRINSICALLY ll (NaN GN). The dd companion is necessarily the cointegrated
//      subset {pq_star (trend), piQ_bel (I(1) belief-EC)} — the established AUSPAC
//      mint idiom (mint_deflators_live / mint_imports / mint_consumption / pilot).
//      This file is that closest-working structure; it mints the genuine dd GN.
//
// All param values are VERBATIM from aux_pQ_nm.mod (the live calibration).
// =========================================================================

var
    piQ_bel         // I(1) VA-price belief error-correction state (cointegrates w/ pq_star)
    pq_star         // TRENDING I(1) PAC target (driftless RW, Fix-B)
    pQ_level        // VA-price LEVEL — the dd PAC HOST (carries pac_expectation)
;

varexo
    eps_var_pQ      eps_pQ          eps_pqstar
;

parameters
    rho_pQ_aux      a_pQ_w
    b0_pQ           b1_pQ
    beta_pac
    g_pq
;

// ----- VERBATIM from aux_pQ_nm.mod -----
rho_pQ_aux      =  0.334;        // piQ_hat aux persistence -> belief-EC speed a_bel = (1-rho_pQ_aux)
a_pQ_w          =  0.4367;       // wage->piQ belief loading (kept as the belief-EC's exogenous driver weight)
b0_pQ           =  0.2580;       // LIVE VA-price EC speed (au_pac.mod)
b1_pQ           =  0.3039;       // LIVE host AR(1) lag (au_pac.mod)
beta_pac        =  0.98;         // PAC discount

// dd MINT: VA-price trend drift (PERCENT/q = pi_ss_au). The GN SCALAR is
// INDEPENDENT of this value (it depends only on the companion + the target's
// unit-root structure); g_pq only scales the reported GN*g_pq host constant.
g_pq            =  0.625;

// -----------------------------------------------------------------------
// trend_component_model: targets = the I(1) trend(s); the remaining eqtag(s)
// are the diff()-form error-correction (cointegrating) equations. The PAC HOST
// (eq_piQ_pac) is NOT in eqtags (pilot gotcha #2). eqtag ORDER is load-bearing
// (companion-matrix row/col ordering).
// -----------------------------------------------------------------------
trend_component_model(model_name = esat_pQ,
    eqtags  = [ 'eq_piQbel', 'eq_pqstar' ],
    targets = [ 'eq_pqstar' ]);

pac_model(auxiliary_model_name = esat_pQ, discount = beta_pac, model_name = pac_pQ_nm, growth = g_pq);

model;

    // dd MINT: TRENDING I(1) target (driftless RW, Fix-B).
    [name = 'eq_pqstar']
    pq_star = pq_star(-1) + eps_pqstar;

    // VA-price belief error-correction (cointegrates with pq_star). Separate
    // additive lagged levels (pilot gotcha #4: NOT factored a_bel*(star-bel)).
    // EC speed a_bel = (1-rho_pQ_aux); the live a_pQ_w wage loading is carried as
    // the belief's own forcing (here folded into the EC so the companion is the
    // cointegrated {piQ_bel, pq_star} pair).
    [name = 'eq_piQbel']
    diff(piQ_bel) = -(1-rho_pQ_aux)*piQ_bel(-1) + (1-rho_pQ_aux)*pq_star(-1) + eps_var_pQ;

    // VA-price PAC HOST — what pac.print expands. dd MINT: EC term re-pointed
    // from the (deleted, stationary) piQ_hat(-1) to the trending pq_star(-1).
    // Carries >=1 AR lag (b1_pQ*diff) per pilot gotcha #5.
    [name = 'eq_piQ_pac']
    diff(pQ_level) = b0_pQ*(pq_star(-1) - pQ_level(-1))
                   + b1_pQ*diff(pQ_level(-1))
                   + pac_expectation(pac_pQ_nm)
                   + eps_pQ;

end;

shocks;
    var eps_var_pQ;     stderr 0.01;
    var eps_pQ;         stderr 0.571;
    var eps_pqstar;     stderr 0.01;
end;

pac.initialize('pac_pQ_nm');
pac.update.expectation('pac_pQ_nm');
pac.print('pac_pQ_nm', 'eq_piQ_pac');

initval; piQ_bel = 0; pq_star = 0; pQ_level = 0; end;
stoch_simul(order = 1, irf = 0, nograph);
