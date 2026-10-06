<!-- model-sha1: (run python3 dynare/aux/model_facts.py --stamp after the next export for a fresh stamp) | candidate tree, uncommitted | written: 2026-08-08 -->

# theta_dem = theta_dem_nmk = 0 WITH stability and convergence: SOLVED (2026-08-08)

**The reconciliation drains are OFF and every gate in the standing battery passes.** The
drain is replaced by four family-pedigree closure devices, each traced to a specific
mechanism in peer AU models / FR-BDF / ECB-BASE/MC, each landed switch-gated in
`au_pac.mod`, and each measured before adoption into the candidate vector. Tree left
DIRTY for the human commit; nothing pushed.

## Why the drain existed (measured, pass 1 — DIAG_PERM.txt)

At theta=0 the accumulators `yhat_nm_dem`/`yhat_nmk_dem` are cumulated content-weighted
leg level-gaps minus the potential deviation. Only three shocks leave a truly permanent
displacement (tail ratio ≈ 1 at Q1000): `eps_wdr` (+0.0138, X-leg content +0.0326 vs
kappa_xq absorption −0.0212), `eps_gprod` (−0.0207), `eps_tot_perm` (+0.0006). Everything
else — including `eps_i` — self-reverts through the legs' own ECMs. The AU-specific
reason the family's wage-price-RER closure can't do this: the estimated Phillips slope is
genuinely flat (u_gap ends −0.016 with pi at 0.0000), so the drain was standing in for a
relative-price channel the data refuses to supply. Separately, the drain damped the
cycle: removing it deepened the monetary trough ~30% and pushed full-MCE `pi_au` to
0.2005 vs the 0.15 bound (the price PACs discount the accumulator's tail).

## The four closure devices (final vector)

| device | value | closes | family pedigree |
|---|---|---|---|
| `kappa_xq` 0.1125 → **0.24**, applied through the new gradual state `ln_wdr_cap` (`chi_wdrcap=1`, `rho_wdrcap=0.90`) | LR zero-crossing measured (DIAG_DIALS A: end/peak 0.003) | eps_wdr permanent gap | potential reads actual K in every family member (wp736 fn.32; ECB-MC SKFR); PEER-A mining ECs to capacity lagged 7q — capacity *builds*, it doesn't jump |
| `theta_rer_com` 0.107 → **0.214** | measured real-neutrality point for permanent ToT (DIAG_DIALS B: end/peak 0.018) | eps_tot_perm permanent gap | PEER-A `retwi` jumps on permanent ToT fundamentals (F1); PEER-B TWI reads ToT at 0.5 (finblock:89); the :2595 "real gap stays neutral" claim was previously enforced by the drain |
| `chi_m_cyc` = **0.50** in the `ln_m_ne_eq` target | cycle damping through real trade flows | monetary trough / multiplier | EXACTLY PEER-B's supra-unitary import margin (SR 1.5 vs LR 1.0 on gross sales, IMPOSED there too; tradeblock:217) |
| `chi_i10y_pv` = **4.00** on `pv_u_gap` in the new `i_10y`/`i_10y_eh` split | MCE tail damping (pi_au 0.20→0.143) | full-MCE nominal bound | ECB-BASE prices term premia off EXPECTED output gaps (WP2315 p.37/48); realized premium swing ~0.2pp per 100bp — empirical yield-curve-inversion size |
| `chi_i10y_u` = **0** (built, tested, ruled OUT) | — | — | PEER-B's realized-gap term: solo it breaks the determinacy ray at λ=256 (DIAG_ATTRIB.txt) — do not raise without re-running the attribution |

**The critical structural find** (pass 5–6): a gap premium inside the UIP reader eats the
determinacy-ray margin (91% consumed). Fix: the `i_10y_eh` split — FX arbitrage reads the
premium-free expectations-hypothesis rate (committed FX jumper loop preserved bitwise at
chi=0), domestic borrowing rates (i_COE/i_LB/i_BBB/i_lh/i_dep/i_F/i_G/i_H/i_N) carry the
premium. The expected-gap premium is ray-HARMLESS (eigenvalues identical to bare theta=0)
because at R0/HYBRID `pv_u_gap` is the backward belief literal; the forward recursion —
and therefore the damping — exists exactly and only at MCE, where the bound binds.

## Full battery at the final vector — ALL PASS

- `check_bk_var` (R0): **PASS** incl. the full nonmon battery (eps_wdr end +0.001,
  eps_tot_perm end −0.011; trough −0.4500 @Q8; pi_au 0.0654).
- `check_bk` HYBRID: **PASS** (n_exp=3=nsfwrd; EIG_PIN re-pinned 1.090356→1.091724 per
  its own procedure, note in `check_bk.m`).
- `check_bk` full-MCE: **PASS** — `pi_au` −0.1431 vs 0.15 bound, pi_w −0.3425 vs 0.50;
  EIG_PIN 2.216602→2.216565.
- C21: healthier than the committed baseline — overshoot headroom 13% consumed (was
  ~43%), reversion 0%; the `beta_cl=0.80` [superseded] C21 probe passes BOTH regimes (failed R0 at bare theta=0);
  only the permanently-closed `alpha_c_r` family fails, as at every vintage.
- Determinacy boundary ray: **HOLDS to λ=512**, verified point 1.180550, 50.8% margin
  consumed (baseline ~40%; tracked report regenerated). chi_m_cyc=1.0 [superseded] (probe value; live 0.5) also passes all
  gates but halves the ceiling — kept at the family value 0.5.
- GN identity: PASS (1.11e-16). Check E structural claims: PASS.
- Pins re-based end-to-end: `repin_irf` + `derive_nominal_pins` (4/4) +
  `derive_supply_pins` PASS; C18 fan: pin at p61.5, inside the band.
- Paper: Appendix C/D regenerated (424/93/720, 9/9 checks PASS); Appendix B 376/376
  (+B.TR.40 `ln_wdr_cap`, +B.MF.25 `i_10y`, B.MF.4 re-headed `i_10y_eh`); Check I 39/39
  dimension claims PASS (7 prose sites updated).
- Wedge: the total persistent-peak E−P wedge collapses 2.195 → ~0.26 pp (−88%) — the
  drain WAS most of the measured wedge; the demand≡VA identity now holds structurally.

## Transmission changes (for the principal's eyes — pins re-based, not hidden)

- R0 monetary trough −0.3723 → **−0.4500 @Q9** (deeper: the bookkeeping drain no longer
  bleeds the recession); MCE −0.3951 → −0.3270; HYBRID −0.3883 → −0.4041.
  **The MCE-deepest ordering FLIPPED — MCE is now shallowest** (the expected-gap premium
  is strongest under MCE by construction). §11.1-family claims are superseded AGAIN.
- `s_gap` under eps_i reshaped: old peak −0.682 @Q6, new +1.055 @Q19 (late-horizon
  reversal; impact-side appreciation still present, NFA/trade-balance channel now larger
  through chi_m_cyc). All gate bands pass; eyeball in the C18/pins review before commit.
- i_10y now INVERTS on tightening (−0.17pp per 100bp) — empirically right-signed.

## Owed at adoption (standard riders)

1. **Tier-3 sync** — needs a clean tree; run immediately after the human commit (§3.2).
2. **RDP §11 narrative/figure refresh** — Check F: 29 hard findings (old pin values in
   prose/figures) + the ordering-flip rewrite. Precedent: 2026-08-02 deferred refresh.
3. **Estimation hygiene** — `chi_m_cyc` (import ECM gap regressor) and `chi_i10y_pv`
   (i_10y on the expected gap / yield-curve slope on u-gap) are calibrated-disclosed;
   both have direct data counterparts and should join the next estimation pass.
4. **Housekeeping at theta=0**: `cap_rec_E` is frozen (drain mirror of zero — inert;
   delete or gate at next cleanup); the `tilt_*` division accumulators lost their
   (1−theta_dem) damping and are unit-root REPORT-ONLY objects (drift under permanent
   shocks; harmless to gates, ugly in long simulations — small stationarizer owed).
5. **Disclosed floor**: `eps_gprod` keeps a small permanent gap (−0.05 at 1sd with the
   new kappa_xq; not gate-tested; same class as the W2 permanent-gprod-wedge floor).
6. `census_xdd.m` still asserts chi_xdd==0 (pre-existing stale artifact, noted 08-07).

## Reference-model evidence (full agent reports preserved in this session's record)

PEER-B: no reconciliation term exists — gva_nc is an identity in demand; every LR target
degree-1 homogeneous; imports 1.5-elastic SR; commodity exports supply residuals;
stabilisation entirely u-gap→wage→policy. PEER-A: inventories stock-to-sales ECs +
`sfsup` exact scaling identity + forward RER on ToT fundamentals + ToT-aware policy
rule. FR-BDF: no EC anywhere; level consistency imposed at CALIBRATION time (eqs 39–41
cross-restrictions); gap closes in ~40 years via competitiveness (they tolerate it).
ECB-BASE/MC: un-damped gap disciplined by Taylor-on-gap + gap-priced term premia +
expectations attractors; nominal discrepancy absorbed into inventories; real inventory
stock/GDP-ratio ECM. **No family member has theta_dem.** AUSPAC now doesn't either.

## CLEANUP PASS ADDENDUM (2026-08-08, second commit)

The adoption riders were discharged the same day:
- §11.1 rewritten to the new ordering with the TESTED mechanism (chi_i10y_pv is
  model-consistent at MCE, belief-literal at R0/R2 — measured in DIAG_PV); level and gap
  orderings now agree; MCE-shallowest matches FR-BDF Fig 6.2.2 / ECB-(RE)BASE look-through.
- cap_rec_E DELETED (it mirrored the drains and had frozen at 0); dims 423/93/720
  [superseded values above: 424/93/720 were the adoption-commit dims]; theta_tilt = 0.05
  (report-only) restores the tilt_* damping on a zero sum, adding-up exact.
- chi_i10y_pv disclosure regression (EST_I10Y_UGAP.txt): realized-gap slope ~0 — the crude
  design cannot identify the premium; calibration stands, expected-gap instrument owed.
- Full battery re-run: 3/3 gates PASS, GN 1.11e-16, Check E/F/G/I PASS, App B 375/375.
Remaining next-pass items: chi_m_cyc import-ECM re-estimation; the expected-gap instrument.
