<!-- model-sha1: 566bed8a9f6187fe94ed3b382a61e6c2d56ef650 | written: 2026-10-15 -->
# WORKFLOW SP.G–SP.J — the remaining gaps between AUSPAC's consumption function and FR-BDF / ECB-BASE

The principal (2026-10-15): "develop a plan to scope and implement in your preferred order". Record 566bed8a9f61 (SPFL1, Amendment 19).
Sources: wp736 §4.6.1 (eq. 59–60, fn 45), ECB-BASE WP 2315 eq. 5–7 and App. B. Findings carried: SP.D (§1.-814..-822), SP.E (§1.-826..-829),
SP.F (§1.-830..-837).

## Standing rules for every row (as SP.E / SP.F)

1. **Tier 0 first, no model change:** a PAC-consistent estimate on the h grid (`evidence/sp_e/sp_d_pacnls_H.mat`, asserted against the live h;
   COVID dummies) and, where a parameter switch can express the change, the R0 knock-out (`tools/sp_d_knockout.m`, arms eps_i, eps_g, eps_c,
   eps_s, eps_tot_perm, eps_wdr, eps_tax). An estimate is adopted iff |t| ≥ 1.96 (R89); a set iff every member passes (R214); otherwise the
   anchor stands and the choice is the principal's, asked with the test it touches.
2. **Prereg before any build**, with bars calibrated on the control (the record's measured cells): the purpose bar the control FAILS, and
   collateral bars on eps_i consumption / GDP, eps_g GDP, eps_s and eps_tot_perm consumption, the tax arm.
3. **Lean battery** (the principal, 2026-10-14): clone pilot + C1 + Check RC + R0 bars + mini (no clone battery) → live pilot + recalibration +
   ONE landing battery → landing examples + sector probe → hand acts → guard sweep → commit and push. A STOP at any step halts; a KILL reverts.
4. **Phase close after SP.J** (owed anyway): one fast battery, the PHASE examples (Check SCN S8), the comparator sentinel, and the paper-wide
   results refresh against the class table.

## SP.G — wealth as a LEVEL term (first: cheap, a measured artefact)

- **Gap.** Since SP.E the target carries au_c_w·(wealth − aggregate income)_{t−1}; with the income tilts gone, its −0.1193·yh_agg piece makes
  a FALL in household income RAISE the target (SP.F accounting: +0.036 at Q4 against the tax effect). ECB-BASE carries wealth as its own term
  (η_D 0.078, the weights summing to one with the incomes); FR-BDF has none (insignificant on French data, wp736 fn 45).
- **Change.** The target's wealth term reads au_c_w·AU_WEALTH_GAP(−1) only; AU_YH_INC_AGG leaves the consumption block (if no other reader).
- **Tier 0.** (a) R0 knock-out: the yh_agg piece off — a parameter switch is not available (same parameter), so measure by the target-term
  accounting (`tools/sp_f_acc.m` on each arm) the contribution of the −au_c_w·yh_agg piece; (b) the long-run DOLS with wealth as a level vs
  relative (fit, coefficient against 0.1193); (c) whether to keep au_c_w at 0.1193 (ported) or the estimate if significant.
- **Purpose bar.** In the target accounting the aggregate-income piece is gone (exactly zero contribution); the tax arm's consumption response
  is at least as negative as the record's.
- **Expected effect.** Small on the class cells; household-income shocks (tax, transfers, wages) no longer lift the target through wealth.

## SP.H — a rule-of-thumb channel (+ the output-gap leg form): the largest behavioural gap

- **Gap.** ECB-BASE eq. 7: Δc_t = (1−θ)·[PAC part] + θ·Δ(yh^L_t + yh^T_t), θ = 0.361 on disposable labour + transfer income. FR-BDF carries
  the rule-of-thumb behaviour through the output gap (Δŷ, 0.26). AUSPAC: an after-tax wage-bill leg (0.18, ported, LAGGED), a transfer leg
  (0.031, ported; the data give it the wrong sign) and a contemporaneous output-gap level leg (0.0265, ported). None was identified one by
  one (SP.D/SP.E).
- **Change (candidates, chosen at Tier 0).** H1: one share θ on the CURRENT growth of disposable labour + transfer income (the weights
  w_sav_l, w_sav_t), the PAC part scaled by (1−θ) as ECB-BASE; the wage-bill and transfer legs retired into it. H2: the same without the
  (1−θ) scaling (an additive leg). H3: the output-gap leg as FR-BDF's Δŷ. The contemporaneous income term is endogenous: estimate with the
  lagged income growth as instrument (2SLS inside the grid) and report OLS beside it.
- **Tier 0.** The PAC-consistent grid with θ free (one coefficient for the combined income growth), the (1−θ) scaling applied to the PAC
  regressors; BIC against the record's legs; θ against 0 and against ECB-BASE's 0.361. Then the R0 knock-out with θ set (requires the leg; done
  in the clone if a switch is not expressible).
- **Purpose bar.** θ significant, or (if not) a ruling on a calibrated θ with the evidence; the tax arm and a transfer shock move consumption
  in the right direction with an impact response larger than the record's.
- **Risk.** A larger current-income channel raises every demand multiplier (fiscal GDP 1.15 is mid-band; monetary consumption is already at the
  band edge in HY) — bars on both.

## SP.I — interest-rate transmission

- **Gap.** FR-BDF: a long-run real-rate gap on the household real LENDING rate (α1 −0.95, estimated) AND a short-run change-in-rate-gap leg
  (−0.71). AUSPAC: the long-run term only, on the policy-rate gap, calibrated to FR-BDF (−0.0115 per pp, ruling R155); Australian data support
  the nominal gap but not the inflation gap's opposite sign (SP.D H5); MCE monetary consumption is the one regime clearly beyond its band
  (−0.38 vs −0.30).
- **Change (candidates).** I1: FR-BDF's short-run Δ(real lending-rate gap) leg (the mortgage rate is on disk, data/au_mortgage_rate_q.csv).
  I2: the long-run term on the real mortgage rate gap instead of the policy-rate gap. ⚠ R155 kept the semi-elasticity: the ruling question
  must carry its test (the anchor's t on the same sample).
- **Tier 0.** PAC-consistent grid with I1's leg free; the long-run DOLS on the mortgage-rate gap (nominal and real); the R0 knock-out on eps_i
  (all three regimes read in the clone: the MCE excess is the target).
- **Purpose bar.** The leg significant and the monetary consumption cells at or inside the band in R0 and HY without breaking MCE further.

## SP.J — terms-of-trade gains in the history (last: it moves the history and the launch)

- **Gap.** AUSPAC's permanent income adds residents' terms-of-trade gains (no counterpart in FR-BDF / ECB-BASE; justified for a commodity
  exporter). On history the inverted residual res_AU_HH_OCOR cancels that term almost exactly (§1.-821), so the target the speed is estimated
  against EXCLUDES the gains the simulation adds.
- **Change.** Build AU_HH_OCOR_L's history with the gains term (consumption.m), re-estimate the target constant; check the PAC-consistent EC
  on the corrected target (SP.D2's grid) and the long-run fit.
- **Tier 0.** The decomposition of the residual on history (`tools/sp_d_step.m`), the EC and fit with and without the gains in the history.
- **Purpose bar.** The history residual no longer mirrors the gains term (correlation < 0.3 in absolute value); the speed estimate reported
  against 0.12 (a change of speed would be its own ruling).

## Order and size

SP.G → SP.H → SP.I → SP.J → phase close. Each row: Tier 0 about 15–30 min, a lean landing about 2.5 h if it proceeds. Every model change goes
to the principal as a ruling question with its prereg; nothing is adopted outside the rules above.
