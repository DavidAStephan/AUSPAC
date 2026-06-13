export const meta = {
  name: 'f2-phase0-io-grounding',
  description: 'F2 hybrid residual-gap rebuild, Phase 0: ground the I-O / sector-share accounting so a MARKET-demand GDP can be built that cointegrates with market potential ln_QN_nm; specify the exact bit-identical reporting scaffold + the cointegration feasibility test; adversarially verify the construction.',
  phases: [
    { title: 'Ground', detail: 'Parallel: I-O bridge / VA-content coefficients; the demand-vs-VA share gap (0.787 vs 0.604); the supply-sector level add-back' },
    { title: 'Design', detail: 'Specify the exact Phase-0 reporting scaffold equations + the cointegration test' },
    { title: 'Verify', detail: 'Adversarially check the construction reconstructs GDP / cointegrates with potential' },
  ],
}

const ROOT = '/Users/davidstephan/Documents/AUSPAC'
const MOD = ROOT + '/dynare/au_pac.mod'

const EVIDENCE = `
# F2 PHASE 0 — context (the author chose F2: the hybrid residual rebuild)

## The design (F2, from ECBMC_REARCH_SKETCH.md §0a variant F2)
Replace the MARKET-sector damped accumulator yhat_nm with a market-demand RESIDUAL gap
(market-demand-GDP − market-potential), and add the three SUPPLY-sector LEVELS back into GDP. Gap =
market-demand-gap + the (stationary) supply-sector gaps. This avoids renormalisation (which causes the
resonance) and reconstructs full GDP.

## The foundational obstruction Phase 0 must solve (verified)
- yhat_dom (au_pac.mod:2988) = w_c*(dln_c−g_c)+w_ib*(dln_ib−g_ib)+w_ih*(dln_ih−g_ih)+(1−w_nm_g)*w_g*(dln_g−g_g)
  +w_x*(dln_x−g_x)−w_m*(dln_m−g_m)+(iv_gap−iv_gap(-1)). Its weights sum to 0.787 (govt enters at market share
  (1−w_nm_g)*w_g=0.0273; 88.6% of govt routed to the non-market sector). So the demand aggregate drifts at
  0.787*g_y, NOT g_y.
- Four-sector POTENTIAL value-added shares: w_qn_m=0.118 (mining), w_qn_nm=0.6043 (market), w_qn_nmk=0.1849
  (non-market), w_qn_dw=0.0928 (dwellings). The market sector is 0.6043 of GDP (value-added share).
- Market real output identity (passive reporting): ln_q_nm_real = ln_QN_nm + yhat_nm (:2008).
- Live gap: yhat_nm = rho_ynm*yhat_nm(-1) + (yhat_dom − w_ib*w_ib_m*dln_ib_m + eps_q) (:2007). Aggregate gap:
  yhat_au = w_qn_m*q_m_gap + w_qn_nm*yhat_nm + w_qn_nmk*yhat_nmk_gap + w_qn_dw*yhat_dw_gap (:1969). GDP:
  ln_Q = ln_QN + yhat_au (:2371).
- THE CORE PROBLEM: the market sector's FINAL-DEMAND share (0.787, from yhat_dom) ≠ its VALUE-ADDED share
  (0.6043, from w_qn_nm). The gap is intermediate inputs / the I-O structure. yhat_dom is the market sector's
  CONTRIBUTION to full-GDP growth, NOT the market sector's OWN growth rate. For a residual gap
  (market-demand-GDP − ln_QN_nm) to cointegrate (be I(0)), the demand must be expressed in MARKET-VALUE-ADDED
  units that drift at g_y and match ln_QN_nm's share — NOT full-GDP-contribution units.

## I-O bridge anchors already in the model
- w_nm_g=0.886118 (G→non-market I-O VA-content routing; io_bridge_coefficients.csv).
- theta_g_nmk = w_nm_g*w_g/w_qn_nmk (own-production G → non-market VA growth, :1409).
- w_pq_nm=0.6022 (non-mining-market weight in composite VA-price, "io_bridge w_pq_nm", :1327).
- iad (:2831) = the import-absorption demand with w_iad_* import-content shares.
- The supply-sector OUTPUT LEVELS exist: ln_q_nm_real=ln_QN_nm+yhat_nm (:2008); ln_Q_m=ln_QN_m+100*q_m_gap
  (:2358ish, mining); ln_Q_nmk; ln_Q_dw. Data file: ${ROOT}/data/abs_rba/io_bridge_coefficients.csv (if present).

## Phase 0 deliverable (bit-identical, reporting-only, zero live-equation change)
A REPORTING market-demand-GDP residual gap + the supply-sector level add-back, that:
(1) reconstructs the live ln_Q to machine precision (the four-sector aggregation must still hold), AND
(2) lets us TEST whether the market-demand residual (market-demand-GDP − ln_QN_nm) is STATIONARY (cointegrates)
    — the F2 feasibility gate. If it drifts, the I-O/great-ratios mapping is the next sub-task.
`

phase('Ground')
const GS = { type:'object', additionalProperties:false, properties:{
  area:{type:'string'}, findings:{type:'string'}, equations_or_coeffs:{type:'string', description:'concrete coefficients / equation forms with line refs'} },
  required:['area','findings','equations_or_coeffs'] }

const ground = await parallel([
  () => agent(`${EVIDENCE}

GROUND #1 — the I-O bridge / market-value-added content of each final-demand component. Find how AU-PAC maps
final demand (C, IB, IH, G, X, M) to MARKET (non-mining) value-added. Read ${MOD} around the iad block (:2831),
w_nm_g/theta_g_nmk (:1408-1409), w_pq_nm (:1327), and any w_iad_* / VA-content params; and check
${ROOT}/data/abs_rba/io_bridge_coefficients.csv (and data/pac_blocks for how these were built). Determine the
MARKET-VA content share of each demand component — i.e. the coefficients m_i such that market value-added growth
= Σ m_i·w_i·(dln_i) and Σ m_i·w_i = w_qn_nm = 0.6043 (so it cointegrates with ln_QN_nm). If the model does not
carry a full market-VA-content vector, say so and propose how to derive it from the existing io_bridge anchors.
area="io-bridge".`, { label:'ground:io-bridge', phase:'Ground', schema:GS }),

  () => agent(`${EVIDENCE}

GROUND #2 — the demand-vs-VA share gap (0.787 vs 0.6043). Explain precisely WHY the market final-demand share
(yhat_dom weights, 0.787) exceeds the market value-added share (w_qn_nm, 0.6043) by ~0.18. Is it (a) the import
content of final demand (imports are netted in yhat_dom at −w_m=−0.23 but the market sector doesn't produce
imports), (b) intermediate inputs from the other sectors into market final demand, (c) the govt market-input
slice double-counting, or (d) the iv_gap/inventory term? Quantify each contribution to the 0.787 vs 0.6043 wedge
using the live weights. The goal: identify exactly what must be added/removed from yhat_dom to convert the
market CONTRIBUTION (0.787) into the market VALUE-ADDED growth (0.6043) that cointegrates with ln_QN_nm.
area="share-gap".`, { label:'ground:share-gap', phase:'Ground', schema:GS }),

  () => agent(`${EVIDENCE}

GROUND #3 — the supply-sector level add-back. For F2, full GDP = market-demand-GDP + the three SUPPLY-sector
output levels. Confirm the existing level objects for mining (ln_Q_m = ln_QN_m + 100*q_m_gap), non-market
(ln_Q_nmk = ln_QN_nmk + yhat_nmk_gap), dwellings (ln_Q_dw = ln_QN_dw + yhat_dw_gap) — read their exact
definitions and UNITS (note the mining ln_Q_m carries a x100 from the coupling-rescale!). Specify how to
aggregate them with the market-demand-GDP into a full ln_Q that reconstructs the live ln_Q = ln_QN + yhat_au
(:2371) to machine precision. The aggregation weights are w_qn_* (the value-added shares). Flag any unit
mismatch (the mining x100 is the obvious trap). area="supply-levels".`, { label:'ground:supply-levels', phase:'Ground', schema:GS }),
]).then(rs=>rs.filter(Boolean))

log(`Ground: ${ground.length}/3 strands.`)

phase('Design')
const design = await agent(`${EVIDENCE}

You are the Phase-0 DESIGNER. Using the three grounding strands, specify the EXACT bit-identical reporting
scaffold to add to ${MOD} for F2 Phase 0. Return concrete Dynare equation text (ready to paste), the new var
declarations, the SS-init (=0) entries, and the verification plan.

GROUNDING:
${JSON.stringify(ground, null, 1)}

Requirements:
1. A reporting MARKET-DEMAND value-added level: ln_Q_nm_dem = ln_Q_nm_dem(-1) + dln_Q_nm_dem, where
   dln_Q_nm_dem is the market-VA growth (the share-gap-corrected version of yhat_dom from grounding #2, de-drifted
   so SS=0 — it must drift at g_y to cointegrate with ln_QN_nm). Show the exact coefficients.
2. The reporting market-demand RESIDUAL gap: yhat_nm_resid = ln_Q_nm_dem − ln_QN_nm. (This is the candidate
   replacement for the damped yhat_nm; in Phase 0 it feeds NOTHING — pure reporting.)
3. A reporting FULL bottom-up GDP: ln_Q_recon = w_qn_nm*ln_Q_nm_dem + w_qn_m*ln_Q_m_dev + w_qn_nmk*ln_Q_nmk_dev
   + w_qn_dw*ln_Q_dw_dev (supply levels in DEVIATION/de-drifted form, units reconciled per grounding #3), and a
   check residual sd_recon = ln_Q_recon − ln_Q (should be ~0 if the aggregation is right — or = the known sd_gap,
   which Phase 0 must explain).
4. EVERYTHING reporting-only (feeds no live equation) so the gate is bit-identical. List the var declarations and
   the initval/steady =0 block entries.
5. The verification plan: (a) gate bit-identical (check_bk_var, NONMON=1); (b) the cointegration test — propagate
   the monetary + the 5 non-monetary shocks and check whether yhat_nm_resid REVERTS to ~0 by Q400 (stationary) or
   DRIFTS; (c) measure sd_recon (the reconstruction error). Spell out exactly what a PASS looks like and what a
   drift would mean for F2 feasibility.
Be concrete and units-careful (the mining x100 trap, the de-drift g_y, the SS=0 requirement). Return the full
scaffold spec.`, { label:'design-scaffold', phase:'Design' })

phase('Verify')
const verify = await agent(`${EVIDENCE}

ADVERSARIAL VERIFICATION of the Phase-0 scaffold design below. Read ${MOD} as needed. Challenge:
1. Does dln_Q_nm_dem ACTUALLY drift at g_y (so yhat_nm_resid cointegrates with ln_QN_nm), or does the proposed
   share-gap correction still leave a residual drift? Check the coefficient arithmetic against the live weights.
2. Is the scaffold truly bit-identical (every new var feeds NOTHING live; SS=0 holds for each)? Any new var that
   accidentally enters a live equation, or whose SS != 0, breaks the gate.
3. The mining x100 unit trap — is ln_Q_m handled correctly in the aggregation?
4. Will sd_recon actually be ~0, or will it equal the known sd_gap (production-vs-expenditure wedge) — and does
   the design correctly PREDICT which?
5. Is the cointegration test valid (will a stationary yhat_nm_resid actually prove F2 feasibility, given the
   resonance only appears when it FEEDS BACK at the Phase-5 flip)?
Return {challenge, verdict(sound/flawed), fix} for each, plus an overall go/no-go on implementing this scaffold.`,
  { label:'verify-scaffold', phase:'Verify' })

return { ground: ground.map(g=>g.area), design, verify }
