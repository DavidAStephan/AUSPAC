<!-- model-sha1: aa6e295e79616f8b60449c1c7572734f84c995a6 | repo-head: 7fa8b532 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-11 -->

# Monetary transmission, the exchange rate, and the external position — M7 deep dive

Nothing here is landed. `dynare/au_pac.mod` is **untouched** by this document; the only new file is
the read-only diagnostic `dynare/diagnostics/m7_feer_ecform.m`. Reproducers:
`D2_monetary_rer_lp.py` (data) and `m7_feer_ecform.m` (model, all three regimes).

---

## 0. Summary

Three results, in descending order of how much they should change what happens next.

1. **M7 has no decisive empirical comparator, and now that is established on *both* objects.** The
   commodity→RER comparators were withdrawn or fail both the incumbent and FIX-A (§5.33, §5.36).
   This pass built the monetary→RER comparator that never existed — the one now binding — and it is
   **mute**: the smallest phase-ratio difference the AU sample can resolve is **~1.6**, while the
   entire spread across the model's three regimes is **0.86**. Stop looking for a comparator.
2. **The defect is confined to the tail, and the impact response is fine.** Measured across regimes:
   the monetary *impact* appreciation is regime-comparable (0.82–1.76×), while the *medium-horizon*
   depreciation is **2.8–5.7×** larger in the production regime. Monetary transmission's headline
   claim is not what is broken.
3. **`rho_s`'s 4.44× is now measured, not inferred, and it is a BRANCH-level factor — which makes
   FIX-A a partial fix to a general problem.** The commodity→RER peak in REGIME=0 is **4.01×**
   HYBRID and **4.48×** full-MCE, bracketing `1/(1−rho_s) = 4.444` almost exactly. That factor
   applies to *every* leg of the REGIME=0 `s_gap` branch, not just the NFA leg.

Plus a structural finding from the BOP-1 work that bears directly on the remedy (§4).

---

## 1. The comparator that never existed, and why it is mute

Every M7 comparator to date (`m7_rer_horizon_lp.m`, `m7_model_vs_data.m`) measures the
**commodity→RER** elasticity. The quantity that now binds the model is different: the **monetary FX
phase balance**, `|Q20 depreciation hump| / |Q7 appreciation trough|`, pinned in `check_bk_var.m`.
No diagnostic in the repo compares it to data — verified by inspection: `fx_sign_decomp.m`,
`fx_sign_phases.m`, `fx_sign_sensitivity.m`, `m7_fixA_pins.m` and `m7_feer_*.m` are all
model-internal and read no data at all.

**Construction.** Recursive SOE VAR, foreign block (`us_ygap`, `us_pi`, `dln_pcom` in US\$) ordered
first, then `dlnY`, `dlnP`, then `cash`, with `dlnTWI` last so a policy shock moves the currency
within the quarter. Shock = the cash-rate equation residual (n = 130, sd 0.244pp, first-stage
R² 0.985, residual autocorrelation 0.084). Response by local projection in **Jordà cumulative
form** — regressing the I(1) log level directly makes the LP variance grow with horizon and was what
made the first pass uninformative. LHS signed to the model's convention (`s_gap` up = depreciation).
No HP filter on either side: §5.33 established that an HP1600 numerator shrinks the measured
response over exactly the window under test.

**The profile (full sample, per 100bp):**

| h | 0 | 4 | 7 | 12 | 18 | **20** | 24 | 28 |
|---|---|---|---|---|---|---|---|---|
| b (%) | −4.81 | −1.00 | −4.83 | −2.17 | −6.95 | **−7.18** | −4.52 | −5.06 |
| t | −1.87 | −0.42 | −1.80 | −0.57 | −2.05 | **−2.33** | −1.12 | −0.70 |

The data show appreciation on impact that **persists and deepens out to ~Q20 and never crosses into
depreciation** within the horizon. The model puts a depreciation hump of +0.5605% at exactly Q20.

**But the ratio test has no power.** `1.96·se(hump)/|trough|` = **1.74** (full), **1.68** (ex-COVID),
**1.57** (pre-GFC). Every candidate — R0 0.999, HYBRID 0.612, FIX-A 0.443, full-MCE 0.137 — is
"not rejected", because the sample cannot resolve ratio differences below ~1.6 and the whole model
spread is 0.86. This is not a defect of the construction; exchange rates are near-random-walks and
monetary shocks explain little of their variance at 5-year horizons.

**The one scale-free test that does discriminate — and it is only directional.** A *level*
comparison is invalid here and repeating it would repeat the §5.33 error: the data's impact response
(≈ −4.8% per 100bp) is an order of magnitude larger than the model's (−0.56%), as VAR-identified FX
responses always are. What needs no normalisation is the **sign at Q20**:

| specification | t at h18…h22 | verdict |
|---|---|---|
| baseline | −2.05 −2.33 −2.33 −2.32 −1.65 | significant h18–21 |
| cash ordered before y, p | −2.71 −2.88 −2.96 −2.90 −2.10 | **significant throughout** |
| 4 lags | −1.22 −1.21 −1.17 −0.77 −0.36 | **not significant** |
| no foreign block | −1.87 −2.40 −2.29 −2.41 −2.00 | significant h19–21 |

**All four specifications put the AUD still *above* baseline at Q20, where the model puts it below —
but only two of four reach significance.** That is directional support, not a rejection. Recording
it as a rejection would be the same over-claim that cost this item its `11.4×` and `+9.2σ` figures.

> **Verdict.** M7 cannot be settled empirically with in-repo AU data, on either object. The
> remaining evidence is internal-consistency evidence, which is where §5.36 already said the
> surviving arguments live. **The next move is a specification decision, not another comparator.**

---

## 2. Where the distortion actually is: the tail, not the impact

`m7_feer_ecform.m`, all three regimes, same parameters, same shocks (100bp = 0.25 %/q; 10% commodity):

| | REGIME=0 (production) | HYBRID | full-MCE |
|---|---|---|---|
| `eps_i` → `s_gap` trough | −0.5609% @**Q7** | −0.3183% @**Q3** | −0.6859% @**Q4** |
| `eps_i` → `s_gap` hump | +0.5605% @Q20 | +0.1983% @Q18 | +0.0976% @Q15 |
| **phase ratio** | **0.9993** | **0.6230** | **0.1423** |
| `eps_pcom` → `s_gap` peak | −4.2309% @Q15 | −1.0542% @Q12 | −0.9438% @Q11 |

REGIME=0 as a multiple of the forward regimes:

| object | vs HYBRID | vs full-MCE |
|---|---|---|
| impact appreciation | 1.76× | **0.82×** |
| medium-horizon hump | 2.83× | 5.74× |
| commodity peak | **4.01×** | **4.48×** |

Two things fall out.

**(a) The impact response is not distorted.** At 0.82–1.76× the production regime's impact
appreciation sits *among* the forward regimes — full-MCE's is larger. The claim `fx_ok` guards
(a tightening appreciates the AUD) is sound and is not what M7 is about. The 7.0× spread in the
phase ratio is generated entirely after the trough.

**(b) `rho_s`'s 4.44× is now measured.** The commodity multiples, **4.01× and 4.48×**, bracket
`1/(1−rho_s) = 4.444`. The register inferred that factor from the algebra; here it is read directly
off the IRFs of a shock whose transmission is not confounded by regime-specific expectations. The
commodity→RER over-response *is* the `rho_s` accumulation, quantitatively.

The monetary trough does not show the factor (0.82–1.76×) because it comes mostly through
`pv_i_uip`, which is itself an expectations object and differs across regimes by construction. The
monetary *hump* does (2.83–5.74×) because it is dominated by the FEER leg, which is a slow stock
channel with no regime-specific expectations content.

---

## 3. What this does to FIX-A

FIX-A multiplies **one** leg — the NFA leg — by `(1 − rho_s)`. But `rho_s` sits on `s_gap(-1)` in the
`PVMODE_iuip==0` branch, so **every** leg of that branch carries the same 4.44× long-run gain:
`alpha_s_uip`, `alpha_s_pi`, `beta_s_tot`, `alpha_s_rlong`, `alpha_s_nfa`. §2(b) shows the factor is
real and is visible on a non-NFA object (the commodity peak).

So the question M7 has been asking — *"is `alpha_s_nfa` too big?"* — is a narrowing of a
branch-level question: **should the production branch carry a uniform 4.44× long-run gain, applied
to coefficients that were calibrated once and used unchanged in both branches?** Nobody chose 0.889;
it is `0.002/(1−0.775)`. The same is true of every other leg in that branch.

That does not make FIX-A wrong — §5.36 established `alpha_s_nfa` is the right *locus* for reducing
the over-response, and the NFA leg is where the tail damage is concentrated. It makes FIX-A **a
partial fix whose partiality is now measurable**, and it means "FIX-A lands" and "the branch is
re-specified" are different decisions that have been running under one ticket.

---

## 4. A structural defect found while landing BOP-1, and why it matters here

The repo already ruled on this error class for commodity prices (*"never route an I(1) object into a
gap"*). Compare the two blocks as written:

```
pcom_bar   = pcom_bar(-1) + eps_tot_perm                                 // I(1) trend
pcom_level = pcom_level(-1) + dln_pcom - lambda_pcom*(pcom_level(-1) - pcom_bar(-1))
pcom_gap   = pcom_level - pcom_bar                                       // <- IS the EC residual
```

```
nfa_gdp = nfa_gdp(-1) - theta_nfa*(nfa_gdp(-1) - nfa_gdp_ss) + ...       // ECs to a CONSTANT (0)
nfa_bar = (1 - theta_nfa + chi_nfa_i*(i_ss+tp_ss)/100)*nfa_bar(-1) - phi_fo*w_qn_m*pcom_bar
FEER leg reads (nfa_gdp - nfa_bar)                                       // <- NOT an EC residual
```

In the commodity block the level error-corrects **to the trend it is later differenced against**, so
the gap is stationary *by construction*. In the NFA block `nfa_gdp` error-corrects to the **constant
`nfa_gdp_ss = 0`**, while the FEER leg differences it against a **separately specified, wandering
anchor**. Their difference is well behaved only because two independent recursions were hand-tuned
to share a decay rate.

**That is not a theoretical concern — it fired today.** Adding the estimated `chi_nfa_i` interest leg
to `nfa_gdp` alone changed one of the two decays and the tuned cancellation vanished: the permanent-ToT
terminal `s_gap` response went **+0.049% → +1.058% (21×)** and the terminal `yhat_au` response
**flipped sign**. A 0.0067 change in a decay rate produced a 21× change in a response, because it
broke a cancellation rather than because it was large. The fix that landed (match the decays) restores
the cancellation but leaves it **tuned**, so the next edit to either leg can break it again — which is
why the invariant is now written at the site in capitals.

`theta_nfa` doing double duty — stationarity device *and* gain `1/theta_nfa = 20` — is the same
double duty the commodity re-architecture removed by giving the trend and the gap separate
parameters. And BOP-1 supplied the missing fact that the critique needs: AU NIIP/GDP really is I(1)
(AR(1) ρ = 1.0078, ADF-style t = +0.52).

---

## 5. Recommendation

**Do not commission another comparator.** §1 closes that route on the monetary object as §5.33/§5.36
closed it on the commodity object.

**Separate the two decisions now running under one ticket.**

- **M7a — the branch gain.** Should the `PVMODE_iuip==0` branch carry a uniform `1/(1−rho_s) = 4.44×`
  long-run gain on coefficients calibrated for a branch that has no such accumulation? This is
  answerable without any comparator: the branch asymmetry is arithmetic, and §2(b) measures it.
  If the answer is "no", the remedy is branch-level, and FIX-A is one leg of it.
- **M7b — the FEER channel's form.** Give the NIIP block the commodity block's structure, so the
  FEER gap is an EC residual by construction rather than a tuned cancellation, and so `theta_nfa`
  stops doing double duty. This is the structurally principled change and it would have made
  today's 21× failure impossible.

**Sequencing.** M7b changes what M7a is measured on, so M7b first. Both are IRF-moving in the
ratified REGIME=0 domain and both need the §5.18 T2 sign-off that FIX-A's precondition (1) names.

**What I would *not* do:** land FIX-A as it stands. Its `0.200` target is rejected by every
comparator in the repo (§5.36), §1 shows no comparator can adjudicate it, and §3 shows it is a
one-leg patch to a branch-level factor. It would move two published RDP headline numbers on the
strength of an argument that has been withdrawn twice.

**Meanwhile, one thing is unambiguous and cheap:** the FX phase ratio has no headroom (0.9993, tol
0.02). Until M7a/M7b are settled, any change touching the external block should be treated as
blocked if it grows that hump further, rather than re-pinned a third time.
