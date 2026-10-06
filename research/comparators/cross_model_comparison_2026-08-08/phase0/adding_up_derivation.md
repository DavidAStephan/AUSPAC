<!-- model-sha1: 8e5eca8ce1626a1f44a3c8b5c117a473b3d5499f | repo-head: e675dac | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-08 -->
<!-- Households F3 (research/comparators/cross_model_comparison_2026-08-08/households.md:27) — adding-up / homogeneity
     constraint across the LR income-category propensities in c_hat. Pure desk derivation; nothing applied.
     Ready for a P1 implementer to apply mechanically (§7). -->

# F3 — Adding-up constraint on the c_hat income-category propensities (ECB-BASE Σ(η)=1 form)

**Verdict.** The live LR consumption target `c_hat` violates income homogeneity by **+0.23866**:
a uniform permanent +1% rise in every real household resource (all three income categories +
wealth, with output on the same balanced path) raises the target by **1.23866%**, not 1%. The
excess is exactly the sum of the additive category tilts plus the wealth anchor
(beta_cl + beta_ct + beta_cp + a_c_w), stacked on top of an aggregate income base that already
carries unit elasticity. The ECB-BASE constraint Σ(η)=1 is restored by **residually re-deriving
the aggregate-propensity pair (a_c_y, a_c_yh) jointly**:

```
a_c_y = a_c_yh = 1 − beta_cl − beta_ct − beta_cp − a_c_w = 0.7613365155131264
```

IMPOSED, not estimated (FR-BDF wp736 p.54 fn.45). No new unit-class bridge is needed: every
coefficient in the constraint multiplies a fraction-class regressor (§6).

---

## 1. The live equation and compiled values

`c_hat` (`dynare/au_pac.mod:2149`) [stated]:

```
c_hat = rho_c_aux*c_hat(-1)
      + ((ln_QN_cyc(-1)-ln_QN_g(-1)-phi_fo*w_qn_m*ln_QN_m_cyc(-1))/norm_c_inc)*a_c_y   // production-side income base
      + (i_gap(-1)/100)*a_c_i + (pi_au_gap(-1)/100)*a_c_pi                             // real-rate legs (display space, /100)
      + u_gap(-1)*a_c_u
      + yh_ratio_hat(-1)*a_c_yh                                                        // household income / output RATIO gap
      + tau_PAYG_gap(-1)*a_c_PAYG
      + a_c_w*wealth_gap(-1)
      + beta_cl*wt_H_real_gap(-1) + beta_ct*tr_H_real_gap(-1) + beta_cp*prop_H_real_gap(-1)
      + eps_var_c;
```

All values below from `model_facts.py` against the compiled model (mod-sha1 8e5eca8c, 423/93/720) [stated]:

| param | value (compiled) | assigned | role |
|---|---|---|---|
| `rho_c_aux` | 0 | au_pac.mod:3905 | target AR — zero, so coefficients ARE the LR elasticities |
| `a_c_y` | 1 | au_pac.mod:3906 | production-side income base, "unit permanent-income elasticity (=1-rho_c_aux)" |
| `a_c_yh` | 1 | au_pac.mod:3910 | disposable-income ratio leg, same comment |
| `beta_cl` | 0.07159904534606205 | au_pac.mod:3916 | labour tilt (A2 stage 2, = 0.03 × 2.3866) |
| `beta_ct` | 0.04773269689737471 | au_pac.mod:3917 | transfer tilt (A2 stage 2, = 0.02 × 2.3866) |
| `beta_cp` | 0 | au_pac.mod:3918 | property tilt DROPPED ("wrong-signed/insignificant on AU") |
| `a_c_w` | 0.11933174224343678 | au_pac.mod:3915 | wealth anchor (RBA housing-wealth MPC, = 0.05 × 2.3866) |
| `w_sav_L` | 0.896 | au_pac.mod:4017 | labour-income share of GDI |
| `w_sav_T` | 0.154 | au_pac.mod:4018 | transfer-income share of GDI |
| `w_sav_P` | 0.132 | au_pac.mod:4019 | property-income share of GDI |
| `norm_c_inc` | 0.80121340616172 | au_pac.mod:1655 | derived = s_inc_dom (chi_inc_norm = 1.0, au_pac.mod:1651) |

Reference-graph check [stated]: each of the five constrained coefficients has exactly **one** live
reader — `c_hat` itself (`au_pac.mod:2149`; declarations at 348–353 are not readers). `alpha_c_w`
(the retired SR wealth term, `au_pac.mod:4023`) is 0 and is **not** part of this constraint.

Note (prose staleness): `households.md:11` quotes `a_c_yh=0.419`; the compiled value is **1.0**
(`au_pac.mod:3910`). The 0.419 is the historical value whose reciprocal (1/0.419 = 2.3866) is the
rescale factor visible in the A2 stage-2 comments [inferred from the 3915–3917 comments]. This
derivation uses only compiled values.

## 2. The ECB-BASE reference constraint

wp2315 (`references/ecb-base.pdf`), printed p.15, eq. (5) [stated]:

> c\*_t = η0 + ηT·eyh^T_t + ηP·eyh^P_t + ηD·hw^D_t + ηL·eyh^L_t  — "where, **by construction**, ηT + ηP + ηD + ηL = 1."

App. B.1, printed pp.69–70, eqs. (B.34)–(B.37) [stated]: the Σ(η)=1 property is not an estimate —
it comes from cohort aggregation. Each cohort spends a fraction η̄_i of total lifetime resources
(B.34–B.35); summing across cohorts with income-composition weights π_i^j gives
C\* = ηL·W^L + ηT·W^T + ηP·W^P with η_j = Σ_i η̄_i π_i^j (B.36–B.37), so the η's are a convex
recombination of the cohort propensities and sum to 1 identically. Property wealth is then split
into observed financial/housing wealth and PV property income (B.38), which is how the wealth
term ηD enters the budget on equal footing with the income η's.

p.16 [stated]: the estimated **propensities** (elasticity ÷ income share) rank transfers highest,
property lowest, wealth ("rather low") — the ordering AUSPAC's calibration already matches (§5).

## 3. Mapping AUSPAC's c_hat into ECB-BASE elasticity space

Read the target on its **notional arguments** (the calibration-time reading; the auxiliary-AR
wiring of the regressors is irrelevant to a homogeneity constraint):

- the production-side base is the domestic private income gap in own units: with
  `chi_inc_norm = 1` the divisor `norm_c_inc = s_inc_dom` exactly (au_pac.mod:1651–1655), so a
  balanced +1% expansion of all its components moves the whole bracket by +0.01 → the leg's
  elasticity is `a_c_y` [stated, derivation of s_inc_dom at :1653].
- `yh_ratio_hat` is notionally ln(YH/Y) in gap space, so with `a_c_y = a_c_yh` the pair collapses:
  `a_c_y·lnY_gap + a_c_yh·ln(YH/Y)_gap = a_c_y·lnYH_gap` — a single aggregate propensity on
  household disposable income, exactly FR-BDF's single-propensity form [inferred].
- `wt_H_real_gap`, `tr_H_real_gap`, `prop_H_real_gap`, `wealth_gap` are the category resources
  (fraction-class log-dev gaps, SS=0; equations at au_pac.mod:3333, 3338, 3343, 3350).

**Homogeneity experiment** (the AUSPAC analogue of Σ(η)=1): every real resource permanently +1%
on a balanced path — base +0.01, ratio 0 (**a_c_yh drops out of the balanced sum but is
constrained through the collapse identity above**), category gaps +0.01 each, wealth_gap +0.01.
Excluded legs and why (§6): i_gap/pi_au_gap (relative prices, not resources), tau_PAYG_gap (a tax
rate, invariant to a homogeneous real expansion), u_gap (a_c_u = 0 anyway), eps_var_c.

Response of the target (rho_c_aux = 0, so no (1−ρ) rescale):

```
S = a_c_y·1 + beta_cl + beta_ct + beta_cp + a_c_w
  = 1 + 0.07159904534606205 + 0.04773269689737471 + 0 + 0.11933174224343678
  = 1.23866348448687352          [should be 1]
```

The target over-responds by **+0.23866** ( = 0.10 × 2.3866 — the A2 stage-2 tilts were added
*on top of* the unit base, never netted). Concretely (the F3 motivating case): a durable ToT lift
that permanently recomposes income toward `prop_H_real_gap` via `alpha_prop_com`
(au_pac.mod:3343) changes LR consumption with no budget discipline — beta_cp = 0 currently masks
this for the property leg specifically, but the labour/transfer/wealth legs all breach it.

## 4. Which coefficient is the residual? — `a_c_y` and `a_c_yh`, jointly

Elimination [each anchor stated at the cited line]:

| candidate | why it must NOT be the residual |
|---|---|
| `a_c_w` | externally anchored (RBA housing-wealth MPC, au_pac.mod:4022); residualising gives 1−1−0.11933 < 0 — sign-infeasible anyway |
| `beta_cl`, `beta_ct` | A2 stage-2 calibrated against monetary-IRF shape ("large loadings sign-flip the monetary IRF", au_pac.mod:3916); the relative L>T tilt is the deliberate content |
| `beta_cp` | 0 by ruling (wrong-signed/insignificant, au_pac.mod:3918); do not resurrect |
| `a_c_y` (+`a_c_yh`) | **the residual**: imposed (never estimated — comment says "=1-rho_c_aux", a normalisation, not evidence), and the only leg with no external anchor |

`a_c_y` and `a_c_yh` are one economic object — the aggregate propensity split across two
regressors (the collapse identity in §3). Moving only `a_c_y` would leave the pair
`0.7613·lnY + 1·ln(YH/Y)`, i.e. a spurious −0.2387 loading on output *given* household income
[inferred]. So the pair moves together.

## 5. The algebra, with numbers

**Imposed constraint** (ECB-BASE Σ(η)=1 in AUSPAC coefficients):

```
a_c_y + beta_cl + beta_ct + beta_cp + a_c_w = 1,     a_c_yh = a_c_y

=>  a_c_y = a_c_yh = 1 − 0.07159904534606205 − 0.04773269689737471 − 0 − 0.11933174224343678
                   = 0.7613365155131264
```

**Implied ECB-BASE elasticities**, distributing the aggregate propensity across categories by the
model's own GDI income shares w̃_j = w_sav_j / (w_sav_L + w_sav_T + w_sav_P), Σw_sav = 1.182
(these are shares of *gross* disposable income, au_pac.mod:4014–4019; the normalisation makes
them a proper convex weight):

| category | w̃_j | η_j = a_c_y·w̃_j + beta_cj | propensity η_j / w̃_j |
|---|---|---|---|
| labour (L) | 0.7580372250423012 | **0.6487204648890074** | 0.8558 |
| transfers (T) | 0.13028764805414553 | **0.14692544088131843** | **1.1277** (highest) |
| property (P) | 0.11167512690355332 | **0.08502235198623748** | **0.7613** (lowest) |
| wealth (D) | — | **ηD = a_c_w = 0.11933174224343678** | ("low") |
| **Σ** | 1.000 | **1.00000000000000000** | |

Cross-checks:
- Σ(η) = 1 exactly (machine precision) [stated, computed above].
- Ordering matches ECB-BASE p.16 exactly: transfers highest propensity, property lowest, wealth
  low [stated]. The constraint therefore *preserves* the A2 relative tilts — it only removes the
  24% aggregate over-response.
- Income-only experiment (wealth fixed): elasticity = a_c_yh + Σbeta = 0.7613 + 0.1193 = 0.8807
  = 1 − ηD, the ECB-BASE budget split between income and wealth ✓.
- `beta_cp = 0` mirrors PEER-B's design (property income excluded from the LR MPC base,
  households.md:28 [stated there, hhblock:88]) — no tension.

**Why IMPOSE, not estimate.** FR-BDF wp736 p.54 fn.45 [stated, verbatim from the PDF]: "when we
tried to distinguish different types of income (wages, assets and transfers) with differentiated
propensities, we obtained nonsensical estimates of these propensities." ECB-BASE gets its Σ=1 by
construction, not estimation (§2). This also matches the register's coefficient policy: impose
theory targets, estimate speeds. Nothing here is estimated; one imposed normalisation (unit base)
is replaced by another (unit *budget*).

## 6. Unit-class audit — no bridge needed inside the constraint

- Every constrained coefficient multiplies a **fraction-class** log-deviation gap: the
  norm_c_inc-scaled base, `yh_ratio_hat`, `wt_H_real_gap`, `tr_H_real_gap`, `prop_H_real_gap`,
  `wealth_gap` (0.01 = 1%). The constraint is a pure within-class sum — **no /100 or ×100 bridge**
  [stated, from the equation at :2149 and the two-class doctrine].
- The percent-class legs (`i_gap`, `pi_au_gap`) already carry their explicit `/100` display-space
  bridges at :2149 and sit **outside** the homogeneity budget (relative prices). `a_c_i`/`a_c_pi`
  are untouched.
- `tau_PAYG_gap` (a_c_PAYG = −0.23866348448687355, au_pac.mod:985) is a tax-rate gap — invariant
  under a homogeneous *real* expansion, excluded. (Numerically equal in magnitude to the excess S−1;
  coincidence of the shared 2.3866 rescale, no cancellation — it multiplies a different regressor.)
- **Precondition to re-verify at implementation:** `chi_inc_norm == 1` (au_pac.mod:1651). If it
  were 0, the base's balanced-expansion elasticity is s_inc_dom (=0.8012), not 1, and the residual
  formula changes to a_c_y = (1 − Σbeta − a_c_w)/s_inc_dom.

## 7. Mechanical patch spec (P1)

1. **Reorder + derive, don't hardcode.** Dynare evaluates parameter assignments in file order;
   `a_c_y`/`a_c_yh` (:3906/:3910) currently precede `a_c_w`/`beta_c*` (:3915–3918). Move the two
   assignments to just **after** :3918 and write them as derived expressions (the `kappa_pac_ib`
   pattern at au_pac.mod:4028):
   ```
   a_c_y  = 1 - beta_cl - beta_ct - beta_cp - a_c_w;   // ECB-BASE Sum(eta)=1 adding-up (F3): aggregate propensity is the RESIDUAL of the imposed category+wealth budget; = 0.7613365155131264
   a_c_yh = a_c_y;                                     // pair moves with a_c_y (base+ratio collapse to ln YH — one economic coefficient)
   ```
   Self-enforcing: any future re-tilt of beta_c*/a_c_w keeps Σ=1 automatically.
2. **Comments**: delete the two "(=1-rho_c_aux)" comments (:3906, :3910) — they become false;
   new comment lines must quote 0.7613365155131264 (Check G judges added lines against the
   recompiled model — regenerate `model_object.json` via `export_model_object` after the edit).
3. **Tier-3 h_pac_c regen is REQUIRED, not optional.** The frozen belief PAC literal
   (au_pac.mod:2136) was minted from c_hat's coefficient vector and its netting term
   `h_pac_c_var_c_hat_lag_1*(c_hat(-1) − base)` assumes the unit-coefficient base. Changing
   a_c_y/a_c_yh invalidates the literal; run the Tier-2 regen recipe, then
   `bash dynare/aux/check_tier3_sync.sh` (clean tree). The beta_c*/a_c_w legs themselves are
   NOT belief states (documented seam, au_pac.mod:3912–3914) — the regen is triggered by the
   a_c_y/a_c_yh change, not by the tilts.
4. **Standing battery** (register §3, full): 3× BK gates, tier3 sync, C21 fragility register,
   check_gn_residuals, repin_irf + derive_*_pins, irf_uncertainty_bands, check_appendix_tables,
   check_appendix_b, check_paper_dims. Expect IRF pin drift (the aggregate income propensity in
   the target falls 24%) — repin, don't hand-patch.
5. **Fallback if the monetary IRF degrades materially** (the A2 comment warns the target's income
   loadings shape it): Option 2 — convert the tilts to recomposition form
   `beta_cj·(x_j − yh-aggregate)` (the SR equation's own b_HtM pattern, au_pac.mod:2143), under
   which the budget requires only `a_c_y = a_c_yh = 1 − a_c_w = 0.8806682577565632`. This is an
   equation-form change (S–M, needs the same regen + battery), kept as fallback only.
6. Nothing else reads the five coefficients (§1 reference check) — no other call sites to touch.

*Desk derivation only — no model files were modified; nothing here has been run through the battery.*
