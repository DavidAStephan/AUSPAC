// lev_external.mod — LAYER-1 (LIVE-SHAPED) prototype of the EXTERNAL block (Trade balance +
// NFA + RER) in genuine LEVELS + BALANCED-GROWTH (kind=dd): offline-paste idiom + Fix-C accumulators.
//
// Proves the WHOLE external block coexists with the pv_i_uip forward jumper at max|SS|=0:
//   - tb_gap        : trade-balance (net-exports) gap in pp of GDP, built from STATIONARY objects
//                     (export/import VOLUME gaps + the commodity terms-of-trade revenue term). STAYS
//                     stationary -> the CA FLOW is stationary -> nfa_gdp stays a CLEAN bounded ratio.
//   - ca_ratio      : current-account-to-GDP ratio (FLOW); = tb_gap + net-income flow + the
//                     BGP-consistent denominator-erosion term. STATIONARY on the BGP.
//   - nfa_gdp       : NFA-to-GDP RATIO (STOCK); the dd PAC HOST. error-corrects to nfa_star, a
//                     STATIONARY desired (sustainable) external position. The host increment is
//                     diff(nfa_gdp); GN*g_ca anticipates the GDP-growth denominator drift. The minted
//                     h-vector + GN are PASTED as frozen literals (from mint_external.mod).
//   - nfa_star      : the desired-NFA-ratio dd PAC TARGET (engineered stationary attractor; MARTIN
//                     device A deterministic level + step dummies for the mining/GFC regime shifts).
//   - NFA_nom_level : the NOMINAL NFA STOCK (report-only I(1)): NFA = NFA(-1)*(1+g_nom) + CA_nom +
//                     reval. Rides the nominal-GDP BGP (g_y+pi_ss). The genuine stock-flow identity.
//   - s_gap, e_level: the RER gap (stationary, couples to pv_i_uip) and the nominal-FX LEVEL
//                     (I(1) RW + PPP drift). e_level's PPP drift feeds pv_i_uip ONLY via the gap s_gap.
//   - pv_i_uip      : the forward MCE jumper (+1 lead) PRESERVED unchanged; discounts a STATIONARY
//                     UIP gap, so no trend enters its (+1) recursion (§6 invariant 1).
//
// BGP: nfa_gdp / nfa_star / tb_gap / ca_ratio / s_gap are STATIONARY (real ratios, SS const);
//      NFA_nom_level / e_level ride their nominal trends. This is the RER/NFA "ratios stay stationary"
//      precedent elevated to a dd HOST via a stationary cointegrating target — the SAFEST dd block.

var
    // --- stationary gaps / ratios (SS const) ---
    yhat            // output gap (the channel; couples to tb via import demand)
    s_gap           // real exchange-rate gap (mean-reverting; couples to pv_i_uip)
    pcom_gap        // commodity-price gap (stationary; drives s_gap + ToT revenue)
    x_gap           // export-volume gap (stationary; error-corrects to its own target elsewhere)
    m_gap           // import-volume gap (stationary)
    tb_gap          // trade-balance gap, pp of GDP (stationary)
    ca_ratio        // current-account-to-GDP ratio (stationary on BGP)
    nfa_gdp         // NFA-to-GDP RATIO (dd PAC HOST; stationary, EC to nfa_star)
    nfa_star        // desired (sustainable) NFA ratio (dd PAC TARGET; stationary attractor)
    nbel            // belief EC state the h-vector loads on (stationary)
    // --- forward MCE jumper ---
    pv_i_uip        // UIP present value (+1 lead) — PRESERVED; feeds s_gap
    // --- growth-rate vars (nonzero SS = balanced-growth drifts) ---
    dln_nom_gdp     // nominal-GDP growth (SS = g_nom = g_y + pi_ss); the NFA-stock denominator drift
    // --- I(1) report-only LEVELS (nominal trends) ---
    NFA_nom_level   // NOMINAL NFA stock (report-only I(1); rides g_nom)
    e_level         // nominal exchange-rate LEVEL (I(1) RW + PPP drift)
    ;
varexo eps_y eps_s eps_pcom eps_x eps_m eps_mp eps_nfa eps_nfastar eps_nbel eps_e_perm;

parameters
    g_y pi_ss g_nom g_ca
    rho_y rho_s alpha_s beta_uip beta_s_tot rho_pcom
    w_x w_m w_x_res
    b0_nfa b1_nfa a_bel nfa_reval
    rho_x rho_m phi_m
    nfa_star_ss tb_ratio_ss ppp_drift
    // --- minted dd literals (PASTED verbatim from mint_external.mod) ---
    h_pac_nfa_var_nfa_star_lag_1 h_pac_nfa_var_nbel_lag_1
    h_pac_nfa_var_nfa_star_lag_2 h_pac_nfa_var_nbel_lag_2
    pac_nfa_pac_growth_neutrality_correction;

g_y      = 0.0055;   // real BGP rate (g_tfp/(1-alpha_k)+g_pop)
pi_ss    = 0.00625;  // quarterly steady inflation (2.5%/yr) — live pi_ss_au
g_nom    = 0.01175;  // nominal-GDP BGP = g_y + pi_ss
g_ca     = 0.01175;  // NFA-ratio GN driver = nominal-GDP growth eroding a fixed stock-share
rho_y    = 0.70;
rho_s    = 0.775;    // live rho_s
alpha_s  = 0.15;     // live alpha_s
beta_uip = 0.92;     // live beta_uip
beta_s_tot = 0.0624; // live commodity-currency term
rho_pcom = 0.80;     // commodity-price gap persistence
w_x      = 0.25;     // live export weight in GDP
w_m      = 0.23;     // live import weight in GDP
w_x_res  = 0.513;    // live resource-export share
b0_nfa   = 0.08;     // NFA-ratio EC speed (debt-dynamics; slow & stable)
b1_nfa   = 0.10;     // nfa_gdp AR(1)
a_bel    = 0.25;
nfa_reval= 0.45;     // live FX revaluation loading
rho_x    = 0.85;     // export-gap persistence (proxy; lives in its own block live)
rho_m    = 0.85;     // import-gap persistence
phi_m    = 0.30;     // output-gap loading into import demand (absorption channel)
nfa_star_ss = -0.55; // desired sustainable NFA/GDP ratio (~ -55% of GDP, AU's structural net-debtor
                     //   position; MARTIN device A: a deterministic level the ratio cointegrates to)
tb_ratio_ss = 0.0;   // trade-balance ratio at SS (the CA-ratio SS is pinned by debt dynamics below)
ppp_drift = 0.0;     // relative-PPP drift in e_level = pi_ss - pi_ss_us; set 0 here (us trend omitted)

// ===== PASTED minted literals (from mint_external.mod) =====
h_pac_nfa_var_nfa_star_lag_1 = 0.7498631273330569;
h_pac_nfa_var_nbel_lag_1     = 0.0000000000000000;
h_pac_nfa_var_nfa_star_lag_2 = 0.0000000000000000;
h_pac_nfa_var_nbel_lag_2     = 0.0000000000000000;
pac_nfa_pac_growth_neutrality_correction = 0.1501368726669425;

model;
    // ---- stationary GAP block ----
    yhat = rho_y*yhat(-1) + eps_y;

    // ---- forward MCE jumper (BK saddle leg) — PRESERVED unchanged ----
    // pv_i_uip discounts a STATIONARY UIP gap (here: -s_gap, a Fisher/UIP gap proxy). No trend in its
    // (+1) recursion. e_level's PPP drift feeds pv_i_uip ONLY via s_gap (the gap), never the level (§6).
    pv_i_uip = (1-beta_uip)*(-s_gap) + beta_uip*pv_i_uip(+1) + eps_mp;

    // ---- RER block: s_gap (stationary), e_level (I(1) RW + PPP drift) ----
    pcom_gap = rho_pcom*pcom_gap(-1) + eps_pcom;
    s_gap    = rho_s*s_gap(-1) - alpha_s*pv_i_uip - beta_s_tot*pcom_gap + eps_s;
    // e_level: nominal FX LEVEL, Fix-C style — the PPP drift is the deterministic part, cumulate the
    //   stationary RER-gap delta + permanent FX shock. (Report-only I(1); not in any jumper recursion.)
    e_level  = e_level(-1) + ppp_drift + eps_e_perm + (s_gap - s_gap(-1));

    // ---- export / import VOLUME gaps (stationary; their own dd blocks live elsewhere) ----
    x_gap = rho_x*x_gap(-1) - 0.20*s_gap + eps_x;          // RER up (depr) -> exports up (lagged)
    m_gap = rho_m*m_gap(-1) + phi_m*yhat + 0.15*s_gap + eps_m;  // absorption + RER (depr -> imports down... sign per gap convention)

    // ---- trade-balance gap (pp of GDP) — built from STATIONARY objects (the live tb_gap idiom) ----
    // net export VOLUME gaps + the commodity terms-of-trade REVENUE term (resource-export value rises
    // with the commodity gap). Stationary by construction -> the CA flow is stationary -> nfa_gdp is a
    // clean bounded ratio (no I(2)).
    tb_gap = w_x*x_gap - w_m*m_gap + w_x_res*w_x*pcom_gap;

    // ---- current-account RATIO (FLOW) = trade balance + net primary income + the BGP closure ----
    // On the BGP a constant NFA/GDP ratio nfa_star_ss requires a CA ratio of -g_nom*nfa_star_ss/(1+g_nom)
    // (the stock-share is held constant while nominal GDP grows). ca_ratio is the DEVIATION-form flow:
    // the stationary tb_gap + the net-income flow on the (deviation) NFA position. The BGP CA level is
    // carried by the denominator-erosion term in the nominal stock law below, NOT here -> ca_ratio is 0
    // at SS (a stationary deviation flow), keeping max|SS|=0.
    ca_ratio = tb_gap + (g_nom/(1+g_nom))*(nfa_gdp(-1) - nfa_star_ss);

    // ---- NFA-to-GDP RATIO: the dd PAC HOST (offline-paste; EC to the STATIONARY target nfa_star) ----
    // diff(nfa_gdp) is the host increment. The EC + h-vector are written on the cointegrating gap
    // (nfa_star(-1)-nfa_gdp(-1)) so they are 0 at SS. The CA flow ca_ratio enters as the stock-flow
    // accounting term (CA accrues 1:1 into the NFA ratio) + the FX revaluation. The GN term anticipates
    // the GDP-growth denominator drift g_ca. GN SS-neutrality: explicit baseline drift is (0 - GN*g_ca)
    // and the GN term adds (+GN*g_ca) -> the host increment SS == 0 exactly (nfa_gdp stationary; max|SS|=0).
    [name='eq_nfa']
    diff(nfa_gdp) = (0 - pac_nfa_pac_growth_neutrality_correction*g_ca)
                  + b0_nfa*(nfa_star(-1) - nfa_gdp(-1))
                  + b1_nfa*diff(nfa_gdp(-1))
                  + ca_ratio                                              // stock-flow: CA accrues into NFA
                  + nfa_reval*(s_gap - s_gap(-1))                         // FX revaluation on the net position
                  + ( h_pac_nfa_var_nfa_star_lag_1*(nfa_star(-1) - nfa_gdp(-1))   // re-centered on the coint gap (SS 0)
                    + h_pac_nfa_var_nbel_lag_1*nbel(-1)
                    + h_pac_nfa_var_nfa_star_lag_2*(nfa_star(-2) - nfa_gdp(-2))
                    + h_pac_nfa_var_nbel_lag_2*nbel(-2) )
                  + pac_nfa_pac_growth_neutrality_correction*g_ca
                  + eps_nfa;

    // ---- desired-NFA-ratio dd PAC TARGET (stationary attractor; MARTIN device A level) ----
    // nfa_star is a stationary RW-deviation around the engineered sustainable level nfa_star_ss.
    // (Live: + step dummies for the 2003-12 mining boom and 2008 GFC regime shifts in the desired
    // external position; here a clean stationary deviation.)
    nfa_star = nfa_star_ss + (nfa_star(-1) - nfa_star_ss)*0.95 + eps_nfastar;

    // ---- belief EC state (separate additive lagged levels — the bg_test7 rule) ----
    diff(nbel) = -a_bel*nbel(-1) + a_bel*(nfa_star(-1) - nfa_gdp(-1)) + eps_nbel;

    // ---- GROWTH-RATE var: nonzero SS = the nominal-GDP balanced-growth drift ----
    dln_nom_gdp = g_nom + 0.30*yhat + pi_ss*0;   // nominal-GDP growth = nominal trend + cyclical

    // ---- NOMINAL NFA STOCK (report-only I(1)): the GENUINE stock-flow identity ----
    // NFA_nom = NFA_nom(-1)*(1+g_nom) + CA_nom + FX-reval. Written Fix-C in LOG-deviation form so the
    // static residual is 0: the level cumulates the stationary part (the deviation CA + reval), the
    // deterministic g_nom drift is reported offline. This is the ECB-MC DE_NFAN accumulator; rides g_nom.
    NFA_nom_level = NFA_nom_level(-1) + (dln_nom_gdp - g_nom) + ca_ratio + nfa_reval*(s_gap - s_gap(-1));
end;

steady_state_model;
    yhat=0; s_gap=0; pcom_gap=0; x_gap=0; m_gap=0; tb_gap=0; ca_ratio=0;
    nfa_gdp=nfa_star_ss; nfa_star=nfa_star_ss; nbel=0;
    pv_i_uip=0;
    dln_nom_gdp=g_nom;
    NFA_nom_level=0; e_level=0;
end;

shocks;
    var eps_y=1; var eps_s=0.01; var eps_pcom=0.01; var eps_x=0.01; var eps_m=0.01;
    var eps_mp=1; var eps_nfa=0.01; var eps_nfastar=0.01; var eps_nbel=0.01; var eps_e_perm=0.01;
end;

resid;
steady;
check;
stoch_simul(order=1, irf=0, nograph);
