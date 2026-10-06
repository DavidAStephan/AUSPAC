# Scope — real mining-investment response to a PERMANENT commodity price increase

**Date:** 2026-06-25 · **File:** `dynare/au_pac.mod`
**Trigger:** the mining-investment PAC (and the mining block generally) responds only to the **transitory**
commodity cycle (`pcom_gap`). A genuinely **permanent** commodity price increase (`eps_tot_perm`) is wired as
**nominal-only** — verified: under `eps_tot_perm`, `pcom_gap`, `ib_m_hat`, and `ln_ib_m_level` are all **0**; only
the mining VA deflator `pi_Q_m` moves. So real mining investment/capacity does **not** respond to a permanent ToT
rise, which is economically wrong (the AU 2000s mining boom = a permanent China-driven price rise → a massive,
durable mining-capex/capacity expansion).

---

## 1. Current wiring

```
pcom_gap   = rho_pcomgap*pcom_gap(-1) + dln_pcom;              // TRANSITORY commodity cycle (eps_pcom; mean-reverts)
cf_ibm_gap = (1 - s_rent_m)*pcom_gap;                          // quasi-rent cash flow -> mining-inv target ONLY
ib_m_hat   = theta_ibm_cf*(cf_ibm_gap/100) + ln_Leff_cyc;      // EC target (sigma_ibm=0)
```
`eps_tot_perm` feeds only **nominal** objects — `pi_Q_m` ([:2158](../dynare/au_pac.mod#L2158)) and
`p_oil_usd_level` ([:2374](../dynare/au_pac.mod#L2374)) — never `pcom_gap` or `ib_m_hat`. (Shock flagged
"Placeholder", std 0.50.)

## 2. The fix — add the permanent price level to the cash-flow target

**One new state + one edited line:**
```
[name='pcom_perm']  pcom_perm = pcom_perm(-1) + eps_tot_perm;        // permanent commodity price-LEVEL deviation (RW, I(1), %; SS=0)
cf_ibm_gap = (1 - s_rent_m)*(pcom_gap + pcom_perm);                  // cash flow ride on BOTH price components
```
Economic logic: the quasi-rent cash flow is proportional to the **price**, whether transitory or permanent. A
permanent price rise lifts the cash flow **permanently** → the EC drives mining investment to a permanently higher
level → mining capital (PIM `ln_K_m`) → mining potential (`dln_y_star_m`, the time-to-build ratchet) → durably
higher mining capacity/VA/GDP. The existing deflator channel is unchanged (no double-count: real capex vs nominal price).

## 3. Why it's clean (and needs NO belief regen)

- **Same elasticity, different persistence.** Reuse `theta_ibm_cf` — the larger response to a *permanent* vs
  *transitory* price comes from the EC **fully** adjusting to a permanent target shift (vs partially adjusting then
  reverting for the transitory gap), not from a different coefficient. Calibration-free.
- **No PAC regen.** `pcom_perm` is a random walk, so its expected growth is **0** (martingale) → the PAC's
  forward `pac_expectation_pac_ib_m` term (which forecasts target *growth*) is unaffected; it keeps forecasting the
  transitory cycle. The permanent leg is carried entirely by the **EC level-anchoring**, exactly like the existing
  I(1) `ln_Leff_cyc` anchor in `ib_m_hat`. So the `h_pac_ib_m_*` vector is untouched.
- **Mirrors an existing pattern.** `ib_m_hat` already error-corrects to the I(1) `ln_Leff_cyc`; `pcom_perm` is a
  second I(1) anchor of the same kind (cointegrated EC residual → stationary → BK-safe).

## 4. Magnitude (sanity)

`+1%` permanent price → `cf_ibm_gap += 0.5` → `ib_m_hat += theta_ibm_cf*0.5/100 ≈ +0.00995` ≈ **+1% permanent
mining investment** → `ln_K_m` ~+1% → mining potential `~+kappa_qk_m`·(...) (decreasing returns to mining capital,
~+0.5% capacity). Elasticity ≈ 1 on capex, damped on capacity — plausible and consistent with the mining-boom
history.

## 5. Gates & risks

- **3-regime BK** — `pcom_perm` is a backward I(1) anchor (not a jumper), analogous to `ln_Leff_cyc`/`ibar`, which
  the model already carries; expect PASS, but verify the forward regimes (HYBRID/MCE) handle the new unit root.
- **Permanent-supply neutrality of the gap** — a permanent mining-capacity rise lifts both actual and potential
  output, so the **output GAP should revert** (LR supply-neutral, like a population/productivity shock). Verify
  `yhat_au` reverts under `eps_tot_perm` (hyst-style check) and that inflation/rates settle.
- **Bit-identical guards** — `pcom_perm = 0` for every non-`eps_tot_perm` shock ⇒ monetary/commodity-cycle
  (`eps_pcom`) IRFs **unchanged**; verify.
- **Recalibrate `eps_tot_perm` std** — it was a real-neutral "Placeholder" (0.50); activating a real channel makes
  its size load-bearing. Set from the ABS ToT permanent-component, or keep small pending estimation.
- **Update the stale comments** — `eps_tot_perm`'s "real gap stays neutral" / "Feeds the price-level channels NOT
  the real cycle" lines become inaccurate (it now has a real mining channel).

## 6. Scope boundary (important)

This fixes **only the mining-investment/capacity** channel — the direct gap identified. A *full* permanent-ToT
real transmission is a larger, separate project and would also wire `pcom_perm` into:
- **FX / Dutch disease** — a permanent ToT rise should appreciate the AUD durably (`s_gap`/`e_level` currently read
  only the transitory `pcom_gap`);
- **Real national income → consumption** — the windfall is partly permanent (household property income, GNI);
- **Fiscal** — royalties/CIT on the permanently higher resource rent (`rev_res_gap` reads `pcom_gap` only).

With *only* this fix, a permanent ToT raises mining capex/capacity but leaves FX, consumption, and fiscal on the
transitory cycle — an **asymmetry** worth being explicit about. Recommend shipping the mining channel first (it's
the clean, contained piece), then scoping the economy-wide permanent-ToT transmission as a follow-up.

**Effort:** small (~3 lines + SS + gates), **no regen**. **Decision needed:** this reverses the deliberate
"`eps_tot_perm` is real-neutral" design — confirm that a permanent ToT *should* move real mining capacity (it
should, but it's a substantive change to the ToT transmission).

*Scope only — not implemented.*
