# Deep read of the AUSPAC model — findings

> <!-- model-sha1: 10ec1561da99499562f057cbb23eb1d70b3b1e51 | repo-head: 41a4754b | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-13 -->

**Status: NOTHING CHANGED. No `.mod` edit, no parameter moved. This is a read-only audit.**

Entry point was the compiler: the preprocessor emits 17 warnings on every production build and
nothing in the battery reads them. Two of the three findings below start there.

---

## F1 ★★★ The mining-investment PAC companion models a driver the live model stopped using

**This is the one real defect found. It is unrecorded anywhere.**

### The claim

`dynare/aux/aux_business_inv_m.mod` mints the frozen `h_pac_ib_m_*` vector — the forward-looking
term in mining capex. Its header states `[stated]`:

> "…retargeted to the mining-investment target `ib_m_hat`, which error-corrects to the COMMODITY
> quasi-rent cash flow (**`cf_ibm_gap = (1-s_rent_m)*pcom_gap`**). Adds `pcom_gap` as a belief-VAR
> state … so the h-vector **discounts the mean-reverting commodity cycle correctly** (the
> analytical growth-neutral form used by `pac_ib_nm` would mis-forecast a mean-reverting driver)."

and encodes it at `aux_business_inv_m.mod:175` `[stated]`:

```
ib_m_hat = rho_ibm_aux*ib_m_hat(-1) + (1-rho_ibm_aux)*(theta_ibm_cf*(1-s_rent_m)/100)*pcom_gap(-1) + eps_var_ibm;
```

**The live model has not worked that way since 2026-06-25** `[stated]`, `au_pac.mod:2230,2232`:

```
cf_ibm_gap = (1 - s_rent_m) * pcom_level;                    // P2: reads the observed price LEVEL
ib_m_hat   = theta_ibm_cf*(cf_ibm_gap/100) - sigma_ibm*(i_gap/100) + ln_Leff_cyc;
```

Three divergences, in descending order of consequence:

| | companion (mints the h-vector) | live model |
|---|---|---|
| **driver** | `pcom_gap` — **stationary** | `pcom_level` — **contains the I(1) trend** |
| **persistence** | own AR(0.694) via `rho_ibm_aux` | none; inherited from the drivers |
| **labour anchor** | absent | `+ ln_Leff_cyc` |

### Why the driver difference is first-order, not cosmetic

`[stated]`, `au_pac.mod:2217–2221`:

```
pcom_bar   = pcom_bar(-1) + eps_tot_perm;                                   // driftless RW => I(1)
pcom_level = pcom_level(-1) + dln_pcom - lambda_pcom*(pcom_level(-1) - pcom_bar(-1));
pcom_gap   = pcom_level - pcom_bar;                                          // the STATIONARY part
```

`eps_tot_perm` carries `stderr 0.05` in the shocks block `[stated]`, so the trend genuinely moves —
this is not a dormant branch. `lambda_pcom = 0.1`, so `pcom_level` tracks the trend slowly.

A PAC h-vector is a discounted sum of *expected future target changes*. Under the companion, a
commodity shock decays and the sum is finite and small. Under the live model, the permanent
component of a ToT shock moves `ib_m_hat` **permanently**. The companion cannot represent that at
all — `pcom_bar` and `pcom_level` appear in **no satellite** `[stated]`.

**The sharpest way to put it:** P2 (`9b1f9329`, 2026-06-25, "permanent ToT now drives mining
capex/capacity") exists precisely so a permanent terms-of-trade shock reaches mining investment.
The forward-looking term in that same equation is minted by a companion that is **blind to the
permanent component**. The channel P2 created is the one the expectation cannot see.

### Why nothing caught it

**Tier-3 Leg A verifies that the spliced h-vector matches what the satellite currently produces. It
does not verify that the satellite matches the live model.** Those are different questions, and only
the first has a guard. Leg A passes 10/10 today and would keep passing however far the satellite's
specification drifted from `au_pac.mod`.

Check J cannot see it either: its Section 1 compares loadings *within* a vector, so a vector that is
internally sensible but externally mis-specified is invisible.

The other satellites do **not** have this problem — `c_hat`, `n_hat` and `piQ_hat` are all
simplified in their companions but preserve the persistence parameter and the principal drivers
`[stated]`. Mining is the sole outlier.

### MEASURED 2026-08-13 — the defect is a SIGN ERROR, and it is confirmed

Manual IRFs from `oo_.dr` (validated: the computed `pcom_gap` path reproduces Dynare's own
`oo_.irfs` exactly). Full output in `F1_evidence_irfs.txt`. **No model change was made to measure
this.**

**Permanent ToT shock `eps_tot_perm` (+1 sd = 0.05):**

| Q | 1 | 2 | 4 | 8 | 20 | 40 |
|---|---|---|---|---|---|---|
| `pcom_bar` | 0.050 | 0.050 | 0.050 | 0.050 | 0.050 | 0.050 |
| `pcom_level` | 0 | 0.005 | 0.014 | 0.026 | 0.043 | 0.049 |
| `pcom_gap` | **−0.050** | −0.045 | −0.036 | −0.024 | −0.007 | −0.001 |
| `ib_m_hat` (target) | 0 | **+0.000050** | +0.000135 | +0.000260 | +0.000430 | +0.000489 |
| `pac_expectation_pac_ib_m` | 0 | **−0.000046** | −0.000038 | −0.000025 | −0.000007 | −0.000001 |
| `dln_ib_m` | 0 | −0.000046 | −0.000018 | +0.000017 | +0.000022 | +0.000004 |
| `ln_ib_m_cyc` | 0 | −0.000046 | **−0.000098** | −0.000071 | +0.000230 | +0.000454 |

**A permanent terms-of-trade improvement makes mining investment FALL for about six quarters.**
The target rises monotonically from Q2; the forward-looking term that exists to anticipate that
rise is negative throughout. At Q2 the error-correction term is still ≈0, so the wrong-signed
expectation *is* the entire response. The wrong-signed trough (−0.000098) is ~20% of the eventual
correct long-run move (+0.000454).

Arithmetic check: the h-vector loads `pcom_gap(-1)` at **+0.000609**, and `pcom_gap` is **−0.05**,
giving −0.0000305 — most of the observed −0.000046 (the remainder is the other states).

**Transitory shock `eps_pcom` — the sign is CORRECT here** (`pac_expectation` +0.011 at Q2,
`dln_ib_m` +0.021, investment rises). Because for a transitory shock `pcom_gap` and `pcom_level`
move *together*, whereas under a permanent shock the gap moves *opposite* to the level.

**So the companion is not simply broken — it is correct for the mean-reverting cycle Route B1 built
it for, and wrong for the permanent channel P2 introduced on the same day (2026-06-25).**

### The full divergence list `[stated]`

| | companion (mints the h-vector) | live model |
|---|---|---|
| `pcom_gap` persistence | `rho_pcomgap` = **0.745** | `1 − lambda_pcom` = **0.9** |
| `pcom_gap` driver | `dln_pcom(-1)` only | `dln_pcom` **− `eps_tot_perm`** |
| `eps_tot_perm` in shock set | **absent** | live, `stderr 0.05` |
| `ib_m_hat` law | AR(0.694) toward `+A·pcom_gap` | `A·pcom_level + ln_Leff_cyc`, no own AR |
| implied sign on `pcom_gap` in Δtarget | **+(1−ρ)A = +0.00304** | **−A·λ = −0.000995** |
| `ln_Leff_cyc` anchor | absent | present |

where `A = theta_ibm_cf·(1−s_rent_m)/100 = 0.009949`. Note `rho_pcomgap` is itself in Dynare's
unused-parameter list for the live build — it exists only in the companion.

### The candidate fix, and why it needs a ruling

The faithful correction is to make the companion's target follow the live map:

```
pcom_gap = (1 - lambda_pcom)*pcom_gap(-1) + dln_pcom(-1);        // 0.9, not rho_pcomgap = 0.745
ib_m_hat = ib_m_hat(-1) + A*(dln_pcom(-1) - lambda_pcom*pcom_gap(-1));   // no own AR; live Δ-map
```

**This makes the companion's `ib_m_hat` I(1)** — which is *correct*, because the live `ib_m_hat`
inherits `pcom_bar`'s unit root, but it puts a unit eigenvalue in the belief companion. That is a
structural change to the belief VAR, it re-mints `h_pac_ib_m_*`, and it flows through Tier-3 Leg A
and all three stability gates. It is not a change to make unilaterally.

**Open question the ruling must settle:** whether to keep the companion route at all. Route B1 chose
a companion over the analytical `kappa` form (used by `pac_ib_nm`/`pac_ih`) precisely because the
kappa form "would mis-forecast a mean-reverting driver" — but the driver is no longer purely
mean-reverting, which weakens that argument.

---

## F1 — FIX ATTEMPTED, DEFECT INTRODUCED, REVERTED 2026-08-13

**The F1 fix was committed (`87f993ed`), found to break the long run, and reverted. The model is
back to the pre-F1 specification: the SIGN DEFECT DESCRIBED ABOVE IS LIVE AGAIN and remains open.**

### What the fix did, and what it broke

The fix added `pcom_bar` — a unit-root state — to the companion so it could distinguish a
permanent commodity shock from a transitory one. It corrected the sign, confirmed by IRF. **It also
doubled the long-run response, and I did not check that before committing.**

Dynare minted `h_pac_ib_m_var_pcom_bar_lag_1 = 0.0012625281`, which is **exactly `b0_ibm × A`**.
`pcom_bar` never mean-reverts, so that expectation term never dies. The long-run error-correction
then solves

```
b0·(target − x) + pac_exp = 0,    with pac_exp → b0·target    ⇒    x → 2·target
```

Measured at Q399 `[stated]`:

| | `ib_m_hat` | `ln_ib_m_cyc` | `pac_exp` | ratio |
|---|---|---|---|---|
| pre-F1 (`41a4754b`) | 0.000497 | 0.000497 | 0.000000 | **1.0000** ✓ |
| post-F1 (`87f993ed`) | 0.000497 | 0.000994 | 0.000063 | **2.0000** ✗ |
| after revert | 0.000497 | 0.000497 | 0.000000 | **1.0000** ✓ |

The `+0.098%` permanent-GDP figure re-pinned into `NM_END_PIN` was that doubled response. The
ratchet did its job — it flagged the move and demanded adjudication — and **the adjudication was
wrong**: I read a number that moved because of a defect as a number that moved because of a fix.

### Why the obvious repair does not work

`pac_model(..., growth = g)` is AUSPAC's established mechanism for a trending target
(`aux_consumption_dd.mod` mints `kappa_c_gn` this way). Applied to the mining satellite it returns
`pac_ib_m_pac_growth_neutrality_correction = **NaN**`, against `0.0718` for the working consumption
case. The reason is structural: `growth=` corrects a **deterministic drift** — a constant `g`, as
`aux_housing_trend.mod` states outright ("g is a placeholder… the coefficient depends only on the
discount + AR structure"). The F1 defect comes from **stochastic unit roots**. Different object.

### What is actually needed

The decomposition is clean and every piece is stationary or a one-off innovation:

```
Δtarget = A·Δpcom_gap  +  A·Δpcom_bar  +  Δln_Leff_cyc
```

A driftless RW has `E_t[Δpcom_bar_{t+k}] = 0` for k ≥ 1, so the permanent part contributes **only
its k=0 term**. In principle a fully stationary companion plus two closed-form host-side terms
gives both the right sign and `pac_exp → 0`.

⚠ **But I could not reproduce Dynare's h-vector convention by hand** — my derivation gives −0.000549
where Dynare produces +0.000812 for the stationary case. **That gap is exactly how F1 went wrong:
the fix was validated against a sign and never against the long run.** Re-scoping this work must
start from the Dynare PAC solution convention (Adjemian, Bokan, Darracq Pariès, Müller & Zimic
2024, the paper ECB-MC cites) rather than from pattern-matching, and must carry **both** acceptance
tests:

1. the permanent-ToT IRF is correctly signed, **and**
2. `ln_ib_m_cyc / ib_m_hat → 1` at Q399.

### Lesson

**An h-vector loading on a unit-root state is a permanent expectation term, and a permanent
expectation term rescales the long run.** Any future change that puts a non-stationary state into a
belief companion must be checked against the long-run EC ratio, not only against an IRF sign. The
attempts are preserved under `f3_attempts/`.

