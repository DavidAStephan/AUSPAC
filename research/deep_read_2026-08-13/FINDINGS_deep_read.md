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

## F1 — FIXED 2026-08-13 (principal's ruling: faithful Δ-map)

### What changed

`dynare/aux/aux_business_inv_m.mod` — three edits, source kept at
`aux_business_inv_m.mod.BEFORE`:

```
pcom_gap = rho_pcomgap*pcom_gap(-1) + dln_pcom(-1) - eps_tot_perm;   // was: no eps_tot_perm
pcom_bar = pcom_bar(-1) + eps_tot_perm;                              // NEW I(1) trend state
ib_m_hat = A*(pcom_gap(-1) + pcom_bar(-1)) + eps_var_ibm;            // = A*pcom_level, as live
                                                                     // was: AR(0.694) toward A*pcom_gap
```

`au_pac.mod` gains one parameter, `h_pac_ib_m_var_pcom_bar_lag_1`, and its term in the
`pac_expectation_pac_ib_m` expression. **733 → 734 parameters**; endo/exo unchanged at 430/92.

⚠ **A dead end worth recording.** I first tried a *stationary* companion tracking `A*pcom_gap`
alone, reasoning that a driftless RW has `E_t[Δpcom_bar_{t+k}] = 0` so the trend contributes nothing
to the forward sum. **That is true for k ≥ 1 and false for k = 0** — at the shock,
`Δpcom_bar = +ε` and `Δpcom_gap = −ε` cancel to `Δpcom_level = 0`, and the k=0 term dominates the
discounted sum. The regenerated loading came back **+0.000812, still positive**. The companion
genuinely needs the trend state: without it, it cannot distinguish a permanent shock from a
transitory one. That is an *information* limitation, not a parameterisation one.

### Result — the sign is fixed and the response doubles

| Q | 2 | 4 | 8 | 20 | 40 |
|---|---|---|---|---|---|
| `pac_expectation_pac_ib_m` **before** | −0.000046 | −0.000038 | −0.000025 | −0.000007 | −0.000001 |
| `pac_expectation_pac_ib_m` **after** | **+0.000023** | **+0.000030** | **+0.000042** | **+0.000057** | **+0.000062** |
| `ln_ib_m_cyc` **before** | −0.000046 | **−0.000098** | −0.000071 | +0.000230 | +0.000454 |
| `ln_ib_m_cyc` **after** | +0.000023 | +0.000092 | +0.000270 | +0.000710 | **+0.000952** |

`ib_m_hat`, `pcom_level`, `pcom_gap` and `cf_ibm_gap` are **identical** before and after — only the
expectation changed, not the target. The transitory channel is preserved (`pac_expectation` +0.0120
vs +0.0110 at Q2, still correctly signed).

### ★★★ The aggregate consequence, which is larger than the mining block

The `check_bk_var` non-monetary ratchet exposed the real scale of it `[stated]`:

```
BEFORE:  eps_tot_perm -> yhat_au  peak -0.213% @Q8   end -0.042%
AFTER:   eps_tot_perm -> yhat_au  peak +0.107% @Q64  end +0.098%
```

**A permanent improvement in Australia's terms of trade was making GDP permanently LOWER**, and the
ratchet was pinning that wrong-signed value (`NM_END_PIN = 0.0417`, re-pinned as recently as
2026-08-11) as the expected baseline. The pins were re-pinned to 0.9234 / 0.0984 — **values only,
tolerances untouched** — with the adjudication recorded in `check_bk_var.m`.

### Verification `[stated]`

- three stability gates **PASS**; **HYBRID and full-MCE reports bit-identical** (those regimes use
  the MCE recursion, not the h-vector, so they *must* be unchanged — a useful internal control)
- `check_bk_var` diff is confined to the commodity rows; `max|eig(T)| = 1.000000` before **and**
  after, so the production model's spectrum is unchanged — the companion's unit root lives only in
  h-vector generation, never in `au_pac.mod`'s state space
- `derive_nominal_pins` 4/4, `derive_supply_pins` PASS, GN identity 2.22e-16
- `patch_hpac` 136/136; only the four mining parameters moved
- IRF pin diff: 26 lines, all `eps_pcom`/`eps_q_us` commodity-channel, largest relative move
  `dln_ib` +0.706 → +0.738
- ten MATLAB-free checks and the full hook exit 0; paper rebuilt
- `h_pac_ib_m_var_ib_m_hat_lag_1` → exactly 0 (the target no longer self-lags): adjudicated in
  `zero_loaded_verdicts.txt` and re-pinned (Check J)
- paper: 733 → 734 in six places, D-appendix h-vector count 135 → 136, and **16 cited IRF values**
  updated to the new pins

**Tier-3 is OWED** — it requires a clean tree, so it can only run after the commit.

---

## F2 ★★ `m_xnr` is declared twice and assigned twice; the documented pin value is dead

The preprocessor says so on every build and nobody has read it `[stated]`:

> `WARNING: au_pac.mod: line 337, col 1 - line 983, col 1: Symbol m_xnr declared twice.`

`m_xnr` appears in the `parameters` block at both `:596` and `:879`, and is assigned twice:

```
1431: m_xnr = 0.616933;   [superseded]                      // "RAW io_bridge basis … reporting pin only"
1591: m_xnr = (m_x - w_x_res*m_xres)/(1 - w_x_res);        // DERIVED
```

Dynare semantics: last assignment wins, so the compiled value is **0.6194286903649058**, not the
0.616933 the comment at `:1431` presents as the pin. A 0.4% difference on a value the comment calls
a "reporting pin". `model_facts.py m_xnr` reports both assignments and the last-wins rule correctly —
**the tooling is fine; the source is misleading.**

The comment's *other* claim ("no live equation reader") is **true** — I verified `m_xnr` appears
nowhere in the model block `[stated]`.

Fix is a one-line deletion of the dead literal plus one of the two declarations. Comment-only-plus-
declaration, so the byte-identity falsifier applies.

---

## F3 ★★ 99 parameters are unused in the production build, and `find_dead_names.py` reports zero

Also from the preprocessor, also unread `[stated]`. Breakdown:

| group | n | verdict |
|---|---|---|
| `h_pac_ih_*` | 21 | **documented dead** (2026-07-04 T3 audit), verified still true |
| `h_pac_ib_nm_*` | 23 | same |
| discount/PV factors (`beta_pac`, `beta_uip`, `kappa_10`, …) | 8 | expected — regime/PVMODE-conditional branches |
| `iad` family (`mu_iad_*`, `N_iad_*`, …) | 20 | not triaged |
| other | 27 | not triaged |

The 44 dead h-vector parameters are a **known, adjudicated** state: `ih` and `ib_nm` use the
analytical `kappa_pac_*` form in REGIME=0/2 and the MCE recursion in REGIME=1, so their h-vectors
are "kept declared and regen-patched only as the belief-vintage record". I verified the claim still
holds — `h_pac_ih` and `h_pac_ib_nm` are referenced on **0** model-block lines in **any** regime
branch, while the other four families are referenced on exactly 1 each `[stated]`. Not a defect, but
worth knowing that Tier-3 Leg A regenerates and guards 44 parameters no equation reads.

⚠ **The tooling gap.** `find_dead_names.py` reports "PARAM: 0 with no reference anywhere" against
Dynare's 99. Both are correct about different questions — it asks "is this name mentioned in any of
391 sources?", Dynare asks "does an equation read it?". A parameter mentioned only in a comment, an
estimator, or a shielded family passes the first and fails the second. The `h_pac_*` shield, added
to suppress 43 false positives, is what hides the 44 genuinely-unread ones. **Dynare's own unused
list is strictly stronger for this purpose and is free on every build — nothing consumes it.**

---

## What I checked and found clean

- **Unit-class bridges.** Spot-checked the targets that mix classes. `n_hat` mixes unbridged
  percent-class `i_gap`/`pi_au_gap` into a fraction-class target — but `a_n_i = a_n_pi = a_n_u = 0`,
  all three **pinned in `zero_loaded_pin.txt`**, so no 100× error. `c_hat`, `ib_m_hat`, `ih_hat` all
  carry visible `/100` bridges. Doctrine holding.
- **`@#if` branch asymmetry** (the M7 class). The `s_gap` PVMODE branches differ by
  `rho_s*s_gap(-1)` and scale the NFA leg `(1-rho_s)*alpha_s_nfa` vs bare `alpha_s_nfa` — that is
  the *correct* pairing to equalise the long-run loading, not drift. The nested `COMFX` blocks
  quasi-difference in the AR branch and not in the other, again correctly, and are commented as
  such.
- **Steady state.** `assert_ss_resid` max static residual 1.776e-15 against a 1e-6 tolerance, in
  all three regimes. The 15 "not assigned a value" SS warnings are the PAC expectations and
  belief states, which are legitimately solved rather than assigned.
- **Zero-loaded channels.** 87 exactly-zero parameters, all pinned and adjudicated.
- **Dead names.** 0 endogenous, 0 exogenous with no reference.

---

## Recommended order

1. **F1** — re-specify `aux_business_inv_m.mod` against `pcom_level` (and consider the
   `ln_Leff_cyc` anchor), regenerate, measure the IRF change to `eps_tot_perm`. This is a model
   change: full battery plus Tier-3.
2. **F3 tooling** — make the build's unused-parameter list a checked artefact. It is the cheapest
   guard available (free on every compile) and it is what surfaced F1.
3. **F2** — delete the dead `m_xnr` literal and the duplicate declaration.
4. Triage the 47 untriaged unused parameters (`iad` family and the tail).
