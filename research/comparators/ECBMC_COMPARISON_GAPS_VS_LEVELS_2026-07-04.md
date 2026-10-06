# AUSPAC vs ECB-MC (App E/F) — Gaps-vs-Levels Comparison, 2026-07-04

Four-stream comparison of the CURRENT au_pac.mod (post industry-PAC fix battery, c1a3d8c) against
research/comparators/ECBMC_APPENDIX_E_F_REFERENCE.md: (1) prior-art baseline (which June verdicts still stand),
(2) demand-side PAC comparison, (3) nominal/supply/trade comparison, (4) expectations/financial +
a fresh EC census. Read-only; line numbers = working copy at c1a3d8c.

---

## Headline verdict

**The gap-variable concern is right in exactly TWO load-bearing places, and largely already
answered everywhere else.**

The demand-side PAC targets do NOT destroy cointegration: every AR-aux target imposes UNIT LR
elasticity to a de-drifted level anchor by parameter restriction (a_c_y = 1−rho_c_aux :3761,
a_ih_y = 1−rho_ih_aux :3788, ib_hat's (1−rho)·X form :1901), so permanent shocks routed through
[D]-class accumulators (ln_QN_cyc, ln_Leff_cyc, ln_QN_m_cyc, pcom_bar) pass 1:1. The AR-aux is an
adaptive lag on the target, not a filter that kills permanence. The deflator block (pi_c, pi_m_ne,
pi_m_e, pi_x, pi_ib, pi_ih) and both trade-volume targets are genuine TRENDING-LEVEL cointegrations
matching ECB-MC's O* pattern. De-drifting is the standard Dynare stationarization (ratified,
DEDRIFT_LEVELS_REPRESENTATION_SCOPE), and the fresh census (49% strict / ~59% effective levels)
is consistent with the ratified ~62/38 near-floor.

**Where the concern bites (the two real holes):**

### H1 — THE LABOUR SHARE IS I(1) (wage level + price-to-ULC level both un-anchored). NEW, HIGH.
Two findings that pair into one structural defect:
- **W1**: rw_gap = pi_w − piQ_dom − dln_prod (:3017) is a FLOW (growth-gap), not a level; the only
  wage "EC" is −lambda_rw·rw_gap(−1) at 0.03 (:2551) — reshapes the lag polynomial, anchors nothing.
  No wage-level variable exists in the model (grep-verified). A permanent eps_w shifts the real-wage
  LEVEL forever. The flow-hysteresis backchannel is off (lambda_hyst = 0) and gamma_w = 0 removes
  realized-price indexation, so even permanent price-LEVEL shifts never feed back to wages.
- **P1**: the VA-price keystone pQ_level_nm (:1968) never error-corrects to a marginal-cost LEVEL —
  its cost content is flow-only (gamma_ulc_nm·(dln_ulc − pibar_au) + gamma_uck_nm·dln_uc_k); level
  anchors are the stationary AR-aux piQ_hat and the tiny theta_rer = 0.0067 RER closure.
ECB-MC pins BOTH legs: the wage level cointegrates with trend-productivity×prices (WAGE block
C_CER_TAR), and the deflator Phillips reads that stationary wage GAP as its marginal-cost regressor.
In AUSPAC a permanent wage shock and a permanent markup shock each move the labour share permanently,
and the two nominal levels co-drift.
**Fix (feasible, in-architecture):** one cumulated stationary state (ln_rw_level accumulating rw_gap,
SS=0, backward, BK-safe) + a level-EC term in pi_w; symmetric ULC-level EC leg in pQ_level_nm.
Real cost = the belief/h_pac regen cascade (pi_w_gap and piQ_hat are companion states); can be landed
gated with the seam disclosed. AU caveat: the wage-level↔productivity cointegration on noisy AENA
data may be weak — estimate before imposing (policy: impose theory target, estimate speed).

### H2 — NO WEALTH STOCK IN CONSUMPTION. NEW-as-stated, HIGH (structural).
ECB-MC's OCOR anchors on real total wealth — a genuine revalued stock-flow object (housing wealth
revalued by house prices, financial wealth by returns + net lending). AUSPAC wealth enters c_hat
only as the REVERTING wealth_gap (a_c_w = 0.05; alpha_c_w retired) — permanent wealth re-levels
(house-price regime shift, equity re-rating) have ZERO consumption pass-through by construction.
**Fix (feasible, in-architecture):** a de-drifted wealth-stock accumulator on the proven
trend+EC+gap pattern (ln_ib_m_cyc :2170, pcom_bar/pcom_level :2134), fed by dln_ph + saving flow,
loaded in c_hat — with the c-PAC netting bracket extended in step (the F9 precedent shows the
maintenance pattern). Related known wall: the truly revaluable per-instrument nominal stock remains
the I(1)-stock-vs-stationary-gap wall (APPENDIX_EF item 7) — the de-drifted real accumulator is the
achievable middle.

---

## Secondary findings (NEW, ranked)

**S1 — The unit-LR-elasticity restriction is UN-GUARDED (cheap, do it).** Cointegration survival
in every demand PAC depends on hand-maintained equalities (a_c_y = 1−rho_c_aux, a_ih_y = 1−rho_ih_aux,
a_n_y = 1−rho_n_aux, ib_hat's algebraic form). Nothing asserts them; a re-estimation of either side
silently breaks the cointegrating relation. One assertion block in a check script closes the class.

**S2 — Trade price/volume decoupling (T2, MED).** ECB-MC volume targets read the model's OWN trade
deflators relative to competitor/domestic price LEVELS; AUSPAC's ln_x_eq/ln_m_*_eq read only the RER
(s_bar + s_gap) — an import-deflator shock produces no expenditure switching unless it travels via
s_gap. gamma_x/gamma_m_ne are calibrated anyway, so re-pointing at the existing p_M_ne_level −
p_C_level objects is mechanically easy BUT re-couples deflator speeds into the volume trend
arithmetic → C1-class re-pin pass, not a drive-by.

**S3 — One commodity index is both the export price and the energy-import price (P5, MED-low, easy).**
p_oil_usd_level accumulates dln_pcom (:2487) and feeds BOTH p_M_e_star_level and p_X_star_level: an
iron-ore boom mechanically raises AU's imported-fuel deflator 1:1. Fix: separate oil exogenous level.

**S4 — No real-wage term in labour demand (MED).** ECB-MC dents trend employment by the real-wage
gap (−0.015·G_C_CER in OLNN); AUSPAC's only wage→employment leg rode lambda_hyst = 0 and is OFF.
Real-wage disequilibria close entirely on the wage side. Fixable: a_n_rw·rw_gap(−1) in n_hat
(stationary, BK-safe; belief seam only) — natural companion to the H1 fix.

**S5 — Growth-neutrality comes in three grades; two are fragile (MED, fragility).**
By-construction analytic kappa (ib :1982, ih :1916 — as good as ECB's) > explicit SR legs
(kappa_c_gn, kappa_ih_pop) > (a) frozen-h TARGET-LAG NETTING (consumption :1859, mining :2164) and
(b) employment LEAF-NETTING (:2260/:2336/:2351). Each fragile grade has a documented historical
blow-up (+22% C overshoot; M8 permanent rate wedge). Every new permanent driver must be mirrored at
every netting site (F9 proved the tax this week). ECB-MC needs none of this (static level targets +
trend var in the companion). Mitigation short of re-architecture: a regen-time consistency check
that diffs the netting brackets against the target anchors.

**S6 — PV(Δȳ*) = 0 on persistent legs, restated precisely (KNOWN, sharper).** ECB-MC's companion
loads each block's own target GROWTH → growth-neutrality intrinsic AND the expectation front-loads
permanent transitions. AUSPAC loads target LEVELS and nets/zeroes the persistent parts → same LR
point, but adjustment to permanent shifts is carried ONLY by b0 error-correction (no expectation-led
front-loading). This is the correct framing of the known §2.4 seam / industry-audit F3.

**S7 — CPI components + public VA price have no level ECs (P2/P3, LOW).** food/energy/tradables
(:3111-3126) and pi_g (:2933) are inflation blends; relative price levels random-walk after shocks.
ECB-MC's HICP components are level ECMs. Cheap per-component fixes; low urgency (core is anchored).

**S8 — Housing user-cost leg is one coefficient from live (LOW, data-gated).** a_ih_uc = 0 (level
not AU-identified) although uc_h_gap fully replicates ECB-MC's U_IHR content — mortgage-spread,
property-tax and expected-capital-gain shocks bypass ih_hat entirely (reach housing only via
i_lh→DSR→C and dln_ph). A data verdict, not architecture; revisit at next re-estimation.

**S9 — Stylized fiscal stocks (KNOWN, restated).** w_F/G/H/N = 0.98·lag + 0.02·ss + b are imposed
reversion, not accounting accumulation, yet w_G is live via cp_gap (post-F7/F7b). ECB carries true
nominal stocks. Same family as the nominal-P×Q order-1 ceiling (known open programme).
ALSO: stale comment at :3067 — tau_G "Reporting-only (feeds nothing live)" is FALSE since W5/F7
(tau_G → b_G → cp_gap → i_10y). One-line comment fix.

**S10 — FX: no level cointegration (KNOWN, ratified workaround; residual cost stated).** s_gap
(stationary UIP gap) + s_bar (commodity RER trend) + e_level (RW absorber) is the ratified split
after the beta_s_perm 49× blow-up. Residual cost now stated precisely: no PPP/BEER level anchor
(the alpha_s_pi leg is on the inflation DIFFERENTIAL), and revaluations read only 100·Δs_gap, so a
permanent equilibrium depreciation exists only by exogenous eps_e_perm. ECB-MC's EXR is exogenous —
AUSPAC's endogenous block is richer, just not level-anchored. No action (terminal), disclose.

**S11 — Trade trend terms (T4, doc-note).** ECB-MC carries import-penetration TREND_AUX terms;
AUSPAC imposes beta_x = beta_m_ne = 1 with constant drifts. Fine on the BGP; any future levels
re-estimation of beta_* without a trend term will bias the elasticities. Note for the estimation doc.

## Census (fresh, current code): 37 EC terms
- Class (i) trending-level targets: 15 (all 6 deflator ECMs, 3 trade-volume ECs, govt spending ×2,
  pcom_level→pcom_bar, theta_rer, lambda_kacc, theta_E report)
- Class (ii) de-drifted level targets: 3 (kappa_pac_ih, kappa_pac_ib, Tobin-Q leg)
- Class (iii) stationary AR-gap/AR-aux targets: 17 (six b0 PAC ECs, theta_dem ×2, hours, house
  price, NFA ratio, inventories, tau_G rule, w_* ×4)
- Class (iv) flow ECs: 2 (lambda_rw wage norm — the H1 exhibit; kappa_c_gn)
Strict split 49/51 levels/gaps; crediting the unit-LR-elasticity anchors: ~59/41 — consistent with
the ratified ~62/38 near-floor (delta = the fiscal w_* constants + theta_dem residuals counted here).

## What ECB-MC has that AUSPAC lacks (non-gap) / and vice versa
LACKS: convex gamma/(1−gamma) accelerator blends with growth-form accelerators (AUSPAC's additive
gap-level terms b3_ib/b5_n are both provenance-flagged repurposes); live disposable-income accounting
identities; wealth stock-flow block; (g+δ) stock→flow conversion in the investment target;
capital-income-share numerator in desired K/Y; real-wage dent in labour demand; self-employment split.
HAS (ECB lacks): DSR/deposit cash-flow legs; three-way HtM decomposition; mining capacity block with
permanent-ToT routing; four-leaf sectoral employment; population/NAIRU/participation/hours as
separately shockable trend margins; leverage financial accelerator; endogenous commodity-currency FX;
a uc_k whose CONTENT fully matches ECB's user cost (tax, depreciation, relative price, WACC).

## Standing terminal verdicts (do not re-litigate; baseline stream)
Trending-target dl belief regen breaks BK (1.087 saddle; Dynare 7.0 preprocessor bug on multi-sector
targets); genuine-dd trade is I(2)-infeasible; pure ECB-MC accumulator gap explosive (rho_ynm = 1 →
monetary −275%); VAR-dl gate-valid for monetary only; kappa_nfa = 0 permanent; hybrid-ll terminal at
~80-85%. De-drifting is stationarization, not a defect. June docs superseded in parts: the old
"rho_ynm discards 88%" critique no longer describes the live model (yhat_nm is belief-only; realized
gap = un-damped yhat_nm_resid); govt level-EC hole CLOSED; commodity block re-architected; "paper
§7.5" cites now point at App H.

## Recommended action order
1. S1 unit-elasticity guard (one assertion block; closes a silent-break class for free).
2. H1 wage/ULC level anchor: estimate the AENA-level↔productivity cointegration FIRST; if it holds
   even weakly, land ln_rw_level + small lambda_rw_lvl (gated) + the pQ_nm ULC-level leg, regen batch.
3. H2 de-drifted wealth-stock accumulator into c_hat (+ netting bracket + regen).
4. S4 a_n_rw employment leg (with H1's regen batch).
5. S3 separate oil price (easy, isolated).
6. S5 netting-consistency check at regen time.
7. S2 trade re-point (needs its own C1-class re-pin pass).
8. S7/S8/S9-comment/S11 opportunistically.
