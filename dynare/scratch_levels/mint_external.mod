// mint_external.mod — OFFLINE MINT (Layer 2) for the EXTERNAL / NFA dd PAC.
// Goal: mint the genuine dd `h_pac_nfa_*` h-vector + a FINITE, RIGHT-SIGNED
// `pac_nfa_pac_growth_neutrality_correction` for the NFA-to-GDP RATIO host that
// error-corrects to a DESIRED (sustainable) net-foreign-asset RATIO target.
//
// THE DISTINCTIVE FEATURE OF THIS BLOCK (vs exports/imports/housing):
// NFA is a genuine STOCK = cumulated current-account FLOW (an accounting identity,
//   NFA_t = NFA_{t-1} + CA_t). In NOMINAL LEVELS, NFA rides the nominal-GDP BGP
//   (g_y + pi_ss). But the BEHAVIORAL object is the NFA-to-GDP RATIO nfa_gdp, which is
//   STATIONARY on the balanced-growth path (a constant nfa_star), because the
//   sustainable CA ratio is exactly ca_ratio_ss = -(g_y+pi_ss)/(1+g_y+pi_ss)*nfa_star
//   (the debt-dynamics fixed point: a country with NFA/GDP = nfa_star runs the CA
//   deficit/surplus that holds the ratio constant while GDP grows). So the dd PAC HOST
//   here is the RATIO nfa_gdp error-correcting to a STATIONARY target nfa_star — NOT a
//   trending I(1) level. The "trend" that the GN term anticipates is the GDP-growth
//   denominator drift g_y+pi_ss (the thing that erodes a fixed NFA stock as a ratio).
//
// This is the ECB-MC DE_NFAN / sustainable-NFA closure (a country-risk / debt-stabilising
// CA target), written the AUSPAC way. Because the target is STATIONARY, the mint is the
// SAFEST in the whole conversion: no new unit root is introduced by the ratio host itself
// (the unit root lives in the NOMINAL NFA stock level, which is report-only).
//
// Recipe = PILOT_FINDINGS.md verbatim:
//   - target  = I(1) RW (DRIFTLESS in deviation form, Fix-B per bg_ddpac2) = the desired
//     NFA RATIO nfa_star (cointegrating attractor for nfa_gdp). On the BGP it is a constant.
//   - belief  = diff-form EC eq (nbel) cointegrated with the target (separate additive levels).
//   - host    = diff(nfa_gdp) EC to the target + AR lag + pac_expectation + GN*g_ca.
//   - pac_model(growth = g_ca): the NFA-ratio balanced-growth driver = the CA-ratio drift
//     implied by GDP growth eroding the stock denominator (g_y+pi_ss nominal-GDP growth).
//
// R3 GRAFTABILITY GATE: assert the minted GN is FINITE (kind=dd, not the ll NaN) and
// RIGHT-SIGNED for the host EC speed b0_nfa before pasting.

var nfa_star nbel nfa_gdp pv_i_uip s_gap;
varexo eps_nfastar eps_nbel eps_nfa eps_mp eps_s;
parameters g_ca b0_nfa b1_nfa a_bel beta_pac beta_uip rho_s alpha_s nfa_reval;

g_ca     = 0.0102;   // nominal-GDP BGP rate (g_y+pi_ss ~ 0.55+0.625 ~ 1.02%/q); the GN driver: the
                     //   pace at which GDP growth erodes a fixed NFA stock as a share of GDP.
b0_nfa   = 0.08;     // NFA-ratio EC speed (SLOW, debt-dynamics: ~3% of the gap closed per quarter is
                     //   typical for an external-position adjustment; chosen conservative & stable).
b1_nfa   = 0.10;     // nfa_gdp AR(1) in the diff.
a_bel    = 0.25;
beta_pac = 0.98;
beta_uip = 0.92;     // live beta_uip
rho_s    = 0.775;    // live rho_s
alpha_s  = 0.15;     // live alpha_s
nfa_reval= 0.45;     // live nfa_reval (FX revaluation loading on the NFA stock)

trend_component_model(model_name = toy_n, eqtags = ['eq_nfastar','eq_nbel'], targets = ['eq_nfastar']);
pac_model(auxiliary_model_name = toy_n, discount = beta_pac, model_name = pac_nfa, growth = g_ca);

model;
    [name='eq_nfastar']
    nfa_star = nfa_star(-1) + eps_nfastar;                                // DRIFTLESS RW target (Fix-B)

    [name='eq_nbel']
    diff(nbel) = -a_bel*nbel(-1) + a_bel*nfa_star(-1) + eps_nbel;         // belief EC, separate additive levels

    [name='eq_nfa']
    diff(nfa_gdp) = b0_nfa*(nfa_star(-1) - nfa_gdp(-1)) + b1_nfa*diff(nfa_gdp(-1))
                  + pac_expectation(pac_nfa) + eps_nfa;

    // forward MCE jumper (pv_i_uip): the NFA-ratio host sits in the SAME model as the UIP PV.
    // This is the §6 "trend-driven dd-PAC host coexisting with the pv_i_uip jumper" keystone seam.
    // pv_i_uip discounts a stationary UIP gap; s_gap couples to it (NOT the NFA trend) (§6 invariant 1).
    [name='eq_pv']
    pv_i_uip = (1-beta_uip)*s_gap + beta_uip*pv_i_uip(+1) + eps_mp;
    [name='eq_s']
    s_gap = rho_s*s_gap(-1) - alpha_s*pv_i_uip + eps_s;
end;

pac.initialize('pac_nfa');
pac.update.expectation('pac_nfa');
pac.print('pac_nfa','eq_nfa');

initval; nfa_star=0; nbel=0; nfa_gdp=0; pv_i_uip=0; s_gap=0; end;
shocks; var eps_nfastar=0.01; var eps_nbel=0.01; var eps_nfa=0.01; var eps_mp=1; var eps_s=0.01; end;
stoch_simul(order=1, irf=0, nograph);
