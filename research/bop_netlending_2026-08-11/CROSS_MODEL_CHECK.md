<!-- model-sha1: 1d0855151442ce9947aee17108b34c2d2f02c98f | repo-head: 82628e03 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-11 -->

# BoP block vs ECB-BASE and FR-BDF/update — alignment check

**Review pass. No model change. `au_pac.mod` untouched.** Follows the 2026-08-11 BoP session
(`SESSION_REPORT.md`, commit `7fa8b532`), which is the source for everything marked *known*.

Sources read directly this pass: ECB-BASE WP2315 eq **56** (+Table D.20), eq **67–70** (+Tables
D.25), §4.2.1; FR-BDF wp736 §5.1/§6.2; **FR-BDF-update** §3.7.4 eq **77–80**, §3.7.5.

---

## 0. The headline

**The block lines up on the accounting and diverges on the closure — and the divergence is
upstream of the one leg the last session declined to build.** One deliberate omission
(`kappa_nfa = 0`) is now *positively corroborated* by ECB-BASE's own estimates. ~~One genuinely
missing leg (price revaluation) is cheap and carries none of the hazard that blocked the others.~~
**— that last clause is WITHDRAWN 2026-08-12: the price-revaluation leg was measured and is CLOSED
NEGATIVE (§4). Adding it would cancel a t = 6.20 estimate.**

---

## 1. Where AUSPAC differs from *all three* references: `theta_nfa`

| model | NFA closure |
|---|---|
| ECB-BASE eq 67 | `NFA_t − NFA_{t−1} = TB_t + REST_t` — **pure accumulation, no EC** |
| FR-BDF | **no BoP block at all** — the CA is the bottom line of a four-sector financial account; stability is endogenous via the household MPC, condition `c > (ī−g)/ī`, plus sector-specific net-asset stabilisation transfers (`τ_TF`, `τ_FN`, eq 78–80) |
| ECB-MC / peer AU models | pure accumulation `[known, .mod:1567]` |
| **AUSPAC** | **`− theta_nfa·(nfa_gdp(-1) − ss)`, a direct stock-EC on the external position** |

The `.mod` already concedes `theta_nfa` is "a PURE BK DEVICE" with "NO EMPIRICAL SUPPORT"
(`:1564-1572`) `[known]`. What this pass adds is that the count is now **4 for 4** — including
FR-BDF, which achieves the same stationarity *through the consumption function* rather than through
any external-stock rule. AUSPAC is alone.

**⚠ Why this is not just a documentation point.** The last session declined the companion **rate
leg** because it would route `i_10y → nfa_gdp → alpha_s_nfa → s_gap` and depreciate the AUD ~4.2%
on a 100bp tightening — "large only because of the same unsupported 1/θ = 20 amplification"
`[known]`. That amplification **is** `1/theta_nfa`. So:

> the non-family closure device (`theta_nfa`) is what makes the family-standard rate leg
> unimplementable.

The rate leg is a symptom; `theta_nfa` is the root. Re-opening the rate leg without touching
`theta_nfa` will keep hitting the same wall — which is why the standing instruction to re-open it
"only together with M7" is right, and should arguably read *"only together with `theta_nfa`"*.

## 2. The income leg is a three-way split of `d(r·B)` — and AUSPAC has one half

| model | net property / interest income |
|---|---|
| **FR-BDF-update eq 77** | `YF_{j,t} = i_{F,j,t} · W_{j,t−1}` — the **full product**, both arguments endogenous, for each of 4 sectors |
| **ECB-BASE eq 56** | `IRN/Y = α + ρ·IRN(-1) + β1·NFA(-1)/Y + β2·STN + β3·(R^m − R^d)` |
| **AUSPAC** | `− chi_nfa_i · (i_ss+tp_ss)/100 · nfa_gdp(-1)` — **stock varies, rate frozen at steady state** |

AUSPAC implements `r̄·dB`. FR-BDF implements the whole `d(r·B)`. ECB-BASE writes down both
arguments — and cannot estimate either (§3).

## 3. ★★ `kappa_nfa = 0` is CORROBORATED by ECB-BASE's own numbers

ECB-BASE eq 56 is the family's structural home for NFA → household income → consumption. Its
estimates (**Table D.20**):

| parameter | estimate | st. error | verdict |
|---|---|---|---|
| `ρ` autoregressive | 0.949 | 0.0300 | strongly significant |
| `β2` **net foreign assets** | **0.065** | **0.0584** | **t = 1.11 — insignificant** |
| `β3` short-term rate | **0.000** | 0.0004 | **exactly zero** |
| `β4` mortgage–deposit spread | **−0.000** | 0.000 | **exactly zero** |

The equation is effectively a **pure AR(1)**. ECB-BASE built the channel and the data did not
support it — two of its three behavioural legs are *literally* zero-loaded, the defect class
AUSPAC's own Check J exists to catch.

⇒ AUSPAC's `kappa_nfa = 0` (NFA→consumption, on the closed list) is not a gap against the family.
It is the same answer the family's data gave. **Record this as positive corroboration of a closed
ruling** — previously it was closed on AU evidence alone.

## 4. ~~★ A genuinely missing leg: price revaluation~~ — **MEASURED 2026-08-12, CLOSED NEGATIVE**

> **⚠ THIS SECTION'S RECOMMENDATION IS WITHDRAWN.** It called the price-revaluation leg "the
> cheapest remaining BoP gap" and a live candidate. Re-running `D1_bop_facts.py` §7 settles it
> against implementation:
>
> | FX basis | fx only | fx + price |
> |---|---|---|
> | TWI avg | 0.213 (t 2.62) | **−0.073 (t −0.60)** |
> | TWI end-of-qtr | **0.384 (t 6.20)**, R² 0.205 | **0.014 (t 0.14)**, R² 0.000 |
> | AUD/USD end-of-qtr | 0.358 (t 7.43) | **0.079 (t 0.96)** |
>
> The AU price-revaluation component is negatively correlated with the FX component, so adding it
> drives the **net** valuation effect on the NIIP to statistical zero on every basis. Implementing
> the ECB-BASE leg would therefore **cancel a t = 6.20 estimate** — precisely the 2026-06-14
> standing prohibition. There is also no driver for it: the ABS price revaluation is dominated by
> global *asset* prices, and AUSPAC has no asset-price state (`fwstock_gap`'s revaluation legs are
> disclosed proxies). ECB-BASE can write β2/β3 because it carries P^y and P^W as model objects.
>
> **CLOSED NEGATIVE — do not re-propose.** The original section is retained below as the
> comparator reading that motivated the test.



ECB-BASE eq 68 drives the NFA residual with **three** terms:

```
REST_t/Y_{t-1} = α + β1·Δ(IR^FL − IR^FA) + β2·Δ(P^y) + β3·Δ(P^W) + e
```

with the stated signs "(ii) a depreciation of the nominal effective exchange rate positively
affects foreign assets; **(iii) a domestic price increase induces a positive revaluation in
foreign liabilities and implies a decrease in the NFA position.**"

AUSPAC's revaluation is **FX only**: `nfa_reval · 100 · (s_gap − s_gap(-1))`. There is **no
domestic-price revaluation term.**

This is the one omission that is *not* blocked by the `theta_nfa` hazard: a `Δ P` term does not
route an interest rate into `s_gap`, so it carries none of the amplification that killed the rate
leg. ⚠ But note the last session's recorded caveat — "the ABS price-revaluation component is
*negatively* correlated…" `[known]` — so **measure before proposing**; the AU sign may not match
ECB-BASE's. Candidate, not a recommendation.

## 5. ★ ECB-BASE's only *significant* NFA coefficients are on the gross rate split

Its two well-estimated NFA-related parameters are not in the income channel at all — they are the
gross asset/liability rate decomposition (eq 69–70, **Table D.25**):

| | estimate | st. error |
|---|---|---|
| `β^ifa` foreign **assets** → US 10-year rate | 0.4151 | 0.055 |
| `β^ifl` foreign **liabilities** → EA 10-year rate | 0.2447 | 0.024 |

i.e. assets earn the *foreign* long rate, liabilities pay the *domestic* long rate, and the two
elasticities differ by ~1.7×. **AUSPAC nets to a single position at a single rate** — the
`.mod:1553` note explains this as an AU-specific choice (the position is short-dated or hedged)
`[known]`. Worth recording that the family's evidence is on the *gross* split rather than on the
net channel AUSPAC calibrated.

## 6. Confirmed aligned — no action

- **Accumulation identity.** `nfa_gdp = nfa_gdp(-1) + tb_gap − inc_out_gap + reval` matches
  ECB-BASE eq 67 term for term, modulo §1's EC.
- **The `nfa_bar` AR-coefficient invariant HOLDS.** `:3637` asserts `nfa_bar`'s AR must equal
  `nfa_gdp`'s. Traced: `inc_out_gap` carries `− chi_nfa_i·r·nfa_gdp(-1)` and `nfa_gdp` carries
  `− inc_out_gap`, so `nfa_gdp`'s effective AR is `(1 − theta_nfa + chi_nfa_i·r)` — **identical** to
  `nfa_bar`'s. Verified this pass; the two equations look inconsistent read side by side and are
  not.
- **Dividend leg off mining profitability, not the equity stock** — matches PEER-A D17, and the
  stock-based rewrite is perversely signed on AU data `[known]`.
- **FX revaluation direction** matches ECB-BASE's stated sign (ii).

## 7. ⚠ One false comment

`au_pac.mod:3633` tags the `nfa_gdp` equation `(report-only)`. **`nfa_gdp` is live**: it drives
`s_gap` through the `alpha_s_nfa` FEER leg in **both** branches (`:3512`, `:3579`).

Check E does not catch it — it judges **4** claims and this phrasing is not among them (verified:
`claims checked: 4`, PASS). Distinct from the RDP "REPORTING-ONLY framing" issue closed at §5.29.
`ca_gap`, `gni_gap` and `tbn_gdp` *are* genuinely report-only (traced: no live readers).

Cheapest fix is to correct the comment. Widening Check E's matcher is the durable fix and would
also cover the `(report-only)` / `(reporting only)` parenthetical form generally.

---

## 8. Suggested disposition

| # | item | class | action |
|---|---|---|---|
| 1 | `theta_nfa` is the root of the rate-leg blockage | **structural**, known device / new causal chain | re-scope; note it is 4-for-4 against the family |
| 2 | price-revaluation leg absent | **missing leg** | measure the AU sign first (caveat on file), then decide |
| 3 | `kappa_nfa = 0` | **closed — now corroborated** | record the corroboration; do not re-open |
| 4 | gross asset/liability rate split | **disclosed divergence** | no action; record that the family's evidence is here |
| 5 | `(report-only)` on `nfa_gdp` | **false comment** | fix comment; consider widening Check E |

Nothing here requires a gate run. Items 1 and 2 would.
