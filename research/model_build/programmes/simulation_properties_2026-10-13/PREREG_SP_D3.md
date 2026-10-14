# PREREG SP.D part 3 — the consumption equation estimated on Australian data (Tier 0, no model change)

Written 2026-10-14 BEFORE the run. Record: joint blob 24b23076597f (SPCL1). Register §1.-814 (SP.D opened). Tool: `tools/sp_d_estimate.m`,
output `evidence/sp_d/sp_d_estimate.txt`, token `SP_D ESTIMATE: DONE`.

## What is estimated

The LIVE host (`consumption_joint.mod:2192`) on the data-launched history (`auspac_baseline`'s `init`, history to the launch quarter),
**conditional on the minted expectation terms** (the h-vectors are held at their record values; the PAC expectation sum
E_t = pe_ocor + GN·ΔOCOR(-1) + Σ tw_k·pe_k enters as an offset with coefficient 1). This is a conditional single-equation estimate, not
the PAC NLS: h depends on the EC speed and lag, so a moved speed would also move E. Disclosed as such.

- **H1 (the host set).** OLS of Δln C − E on [EC gap(-1), Δln C(-1), Y_GAP, ΔWB(-1), ΔDSR, ΔDEP, ΔTR(-1)], no constant (the host has
  none), full sample and ex-2020Q1–2021Q4 (one dummy per quarter). Each coefficient: t against 0 and t against its PORTED anchor.
  Adoption arithmetic (reported, not acted on): R89 (|t vs 0| ≥ 1.96) per member; R214 (a speed set comes from one fit, adopted only if
  every member passes R89). Robustness: with a constant.
- **H2 (the expectation term).** The same with E as a free regressor: θ_E = 1 is the model; t of θ_E against 1 and 0.
- **H3 (the long run).** DOLS (±2 leads/lags of each regressor's difference, constant, Newey–West 4) of ln C(t) − AU_HH_OCOR_L(t) on
  the target's terms with their own lags: AU_PV_YH, AU_I_GAP, AU_PI_GAP, AU_TAU_PAYG_GAP, and the four composition legs (labour,
  transfers, property, wealth; each relative to AU_YH_INC_AGG(-1)). Each against its LIVE coefficient. The unit income elasticity on
  AU_HH_OCOR_L stays IMPOSED (a theory target; coefficient policy).
- **H4 (government spending in permanent income).** Add g_t = AU_G(t-1)/AU_HH_YPOT(t-1) to H3. Since
  ln(YPOT + w·G) − ln YPOT ≈ w·G/YPOT: coefficient **0** = households net government's own output from their income as the model says
  (w_nm_g 0.577 right); coefficient **≈ +0.577** = they do not (the ECB-BASE / FR-BDF form). Read with its standard error; the ratio
  moves slowly, so weak identification is a possible outcome and is reported as such.

## Control (measured in the same run)

**C-SYN (code recovery):** a synthetic Δln C built from the ported coefficients on the actual regressors plus seeded Gaussian noise with
the measured residual sd. The H1 estimator must recover every ported coefficient within 2.5 se. FAIL ⇒ the estimates are not read.
**C-ID:** the host residual at the ported values is printed (mean, sd); if `init` carries `res_AU_HH_COR`, the two must agree to 1e-6.

## Reading rules

Nothing here changes the model. A coefficient that is significant and differs from its anchor (|t vs anchor| ≥ 1.96) is a FINDING for
the principal, sent as a ruling question with its own prereg; it is not adopted here. A coefficient insignificant against both 0 and its
anchor is "not identified on AU data" and the anchor stands (coefficient policy: calibrate where unidentified, disclosed).

## §H5 — amendment written AFTER H3/H4 were read (2026-10-14), before H5 ran

H3/H4's split long run returned coefficients no reading can use (PV_YH −22 to −55, labour −9.6, payroll tax +15): the four composition
legs, all relative to AU_YH_INC_AGG, and the PV of the income ratio are collinear on 103–111 quarters. That is a FINDING in itself (FR-BDF
fn 45: separate income components gave 'nonsensical estimates'), and it means H4's G coefficient inside that regression is not readable.
H5 tests the long run in the FR-BDF aggregate form instead: DOLS of ln C − AU_HH_OCOR_L on {I_GAP, PI_GAP}, + G/YPOT(-1), + PV_YH, both,
and G alone, full and ex-2020/21; residual AR(1) printed. H4's reading rule carries over unchanged (0 = the model, +0.577 = households do not
net G). Because this is chosen after seeing H3, H5 is EXPLORATORY: a result from it is reported as such and can only motivate a ruling
question, never an adoption.
