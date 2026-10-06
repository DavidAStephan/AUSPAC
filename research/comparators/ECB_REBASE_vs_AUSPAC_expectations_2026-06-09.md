# ECB-(RE)BASE (ECB WP 2965) vs. AUSPAC forward-looking expectations

**Date:** 2026-06-09
**Source paper:** Adjemian, Bokan, Darracq Pariès, Müller, Zimic (2024), *"ECB-(RE)BASE: Heterogeneity in expectation formation and macroeconomic dynamics"*, ECB Working Paper Series No 2965. PDF: `references/ecb-re-base.pdf` (61 pp).
**Companions:** `references/ecb-base.pdf` (WP 2315, the VAR-based blueprint), `references/ecb-mc.pdf` (wp3119, multi-country PAC).
**Purpose:** explain why AUSPAC's full-MCE/hybrid forward expectations blow up (full-MCE `yhat_au −4.1%`, `s_gap −99%`) while the ECB authors' own MCE on the same model family is bounded and *dampening*; and seed the fix workplan.

---

## 0. Headline finding (changes a project assumption)

The prior project assumption — recorded in `MCE_FAILURE_INVESTIGATION_2026-06-08.md` and the `reference_ecbmc_appendixE_no_leads` memory — was that **the canonical PAC authors ship backward-VAR and never actually run full MCE (ECB-MC App E has zero forward leads), so AUSPAC's full-MCE-blows-up merely replicates their engineering choice.**

**WP 2965 refutes the strong form of that claim.** It is the *same* ECB-BASE / Dynare-PAC team (Adjemian — a Dynare core maintainer — Bokan, Darracq Pariès, Müller, Zimic) deliberately building and **successfully running full MCE and hybrid MCE** on the euro-area blueprint. Their MCE is **bounded** and, for the monetary shock, **dampening**: output troughs *shallower* and consumption is *smoother* than under backward expectations (Figs 1, 3), and the FX appreciates ~2% and reverts (Fig 2). Nothing blows up.

**Conclusion:** the AUSPAC catastrophe is **not** intrinsic to the PAC/ECB-BASE family. It is specific to three AUSPAC architectural choices that diverge from the ECB design. WP 2965 effectively documents *why theirs stays bounded*, which is the diagnosis of *where AUSPAC goes wrong*.

*Caveat for the paper:* the `reference_ecbmc_appendixE_no_leads` fact remains **operationally** true (ECB-MC's shipped forecasting config is backward-VAR). What must be softened is the stronger "the family treats MCE as never-run / intrinsically catastrophic." Honest framing of AUSPAC's contribution: *a faithful MCE rebuild is achievable on the gap-with-external-trend architecture (as the ECB show); it becomes catastrophic when (i) trends are pushed inside the saddle, (ii) an explicit real-rate spending channel is present, and (iii) the FX carries a persistent, feedback-coupled PV — three features AUSPAC's dl/commodity structure has and ECB-BASE does not.*

---

## 1. The ECB-(RE)BASE reference architecture

Four expectation settings, selectable **per model block** (Table 1, p17) — conceptually identical to AUSPAC's `PVMODE_*` per-object switches:

1. **VAR-based** (original ECB-BASE) — every expectation is a frozen-coefficient projection of a separately-estimated VAR.
2. **Backward with financial and/or UIP MCE** — only the financial block (long rate, equity) and the exchange rate are forward. *They make this the reference benchmark* (financial professionals are the most plausibly forward-looking).
3. **Hybrid MCE** — adds forward wage/price (WAPRO) setting.
4. **Full MCE** — all blocks model-consistent.

Forward machinery, block by block:

- **Long rate** (§2.1.1, Eqs 1–6): Woodford (2001) coupon-console, `Q^10Y_t = c/(1+i_t) + ρ·E_t[Q^10Y_{t+1}/((1+i_t)(1+tp_{t+1}))]`, ρ ↔ 40-quarter Macaulay duration. **Structurally identical to AUSPAC `pv_i`** (`(1−kappa_10)·i_au + kappa_10·pv_i(+1)`, `kappa_10=0.97`).
- **Equity** (§2.1.2, Eqs 7–9): forward dividend-discount model. No AUSPAC analogue.
- **Exchange rate** (§2.1.3, Eq 10): the **textbook one-period UIP**, `i_t = i^F_t + E_t(s_{t+1} − s_t)`, with **`s` the only jumper**. Explicitly: *"foreign markets are exogenous and therefore do not transmit feedback via exchange rate effects… Any exchange rate response is triggered by domestic interest rate changes."*
- **Consumption** (§2.2.2, Eqs 13–21): a weighted function of **permanent incomes** (transfer/property/labour) and **wealth**, weights summing to 1. The real rate enters *only* via the discount factor `(1+r+φ_0)^{−k}` inside permanent income and via wealth valuation. Explicit (p20): *"contrary to most DSGE specifications, consumption is **not based on an Euler equation where the real interest rate would directly steer** the consumption-saving decision."*
- **WAPRO Phillips** (§2.2.1, Eq 11): price/wage curves with medium-term inflation expectations gradually updated and pinned to the steady-state target; MCE evaluates `E_tπ_{t+1}`, `E_tW_{t+1}` as RE forward terms.
- **PAC equations** (§2.3, Eqs 22–27): the forward term is on **`Δy*` — the expected change in the *target*** — not the level. VAR form `Z_t = h'·x_{t-1}` (Eq 26); MCE form a recursive finite-lead rewrite (Eq 27) **keeping the VAR-estimated `a_k` unchanged**.

### The three structural devices that keep their `(I−βΦ)⁻¹` bounded

- **(A) Trend pulled OUT of every PV sum; the resolvent acts only on stationary gaps.** Permanent income (Eq 18): `log Ŵ_t ≈ log(θ̄·X̄/(1−β̆)) + (1−β̆)·E_t Σ β̆^k(θ̃_{t+k}+X̃_{t+k})` — trend `θ̄·X̄` outside the sum; only the **stationary** gap inside `(I−β̆H)⁻¹`. The Base VAR (Eq 12) is in gap form `Δz = Λ₀(z−z*) + …` with `z*` an **external random walk**, so the inverted companion `H` never holds the unit root. BGP Table 3: *"gaps in Taylor rule and permanent income gaps = 0."* (BGP growth is quarterly: `γ_n+γ_a = 0.5%`/q ≈ 2% p.a. GDP; `π = 0.5%`/q ≈ 2% p.a.)
- **(B) No explicit real-interest-rate channel in spending** → (p3, p20) *"ECB-(RE)BASE does not feature an explicit and overly powerful real-interest rate channel and therefore **does not suffer from a forward guidance puzzle**."* This is why MCE *dampens* rather than amplifies.
- **(C) Even "full MCE" keeps selected objects VAR/backward.** The term premium *"embeds an estimated counter-cyclical factor… related to VAR-expectations on the output gap. This endogenous term is kept across all expectations settings"* (p7). Foreign stays exogenous. "Full MCE" is never literally everything-forward.

### Empirical IRF signatures (the bounded/dampening behaviour to target)

- **Monetary shock (Figs 1–3):** MCE → output less negative, consumption smoother, *no amplification*. Output gap trough ≈ −0.6% backward, shallower under MCE. FX ≈ −2% and reverts.
- **Anticipation / news shocks (Figs 5, 7, 9, 11, 13):** the analytical prize — perfect-foresight transition paths after pre-announced policy. *No forward guidance puzzle* under Hybrid/Full MCE.
- **Scenarios (Figs 16–18):** MCE *limits* pandemic volatility but *exacerbates* inflation-surge price pressures.

---

## 2. AUSPAC's implementation (verified against `dynare/au_pac.mod`)

AUSPAC re-implements the same mechanism **by hand**: five present-value objects, each with a VAR branch (`PVMODE_x==0`: a frozen `(I−βΦ)⁻¹` h-vector from `aux/build_pv_var.m`, reading a shadow belief-VAR `b_*`) and a jumper branch (explicit `(+1)` lead). The `PVMODE_*` switches are the hybrid mechanism — directly equivalent to ECB Table 1.

| PV object | jumper (discount) | consumer | ECB analogue |
|---|---|---|---|
| `pv_yh` (~L2293) | `(1−beta_c)·yhat_au + beta_c·pv_yh(+1)`, `beta_c=0.95` | perm-income in consumption/housing target growth | Eqs 13–21 perm income |
| `pv_u_gap` | `(1−beta_w)·u_gap + beta_w·pv_u_gap(+1)`, `beta_w=0.98` | wage Phillips | WAPRO |
| `pv_r_lh_gap` (~L2300) | `(1−beta_c)·(real rate gap) + beta_c·pv(+1)` | consumption real-rate term | **none (no direct real-rate term)** |
| `pv_i` (~L2371) | `(1−kappa_10)·i_au + kappa_10·pv_i(+1)`, `kappa_10=0.97` | 10y yield → wacc → investment | Eqs 1–2 console |
| `pv_i_uip` (~L2411) | `(i_au−ibar) + beta_uip·pv_i_uip(+1)`, `beta_uip=0.92`, **weight 1.0** | `s_gap` (UIP/FX) | Eq 10 UIP |

Two AUSPAC cores are in play (git-corrected 2026-06-09): the **trending-`dl` rebuild** currently occupies `main` (merged from `ecbbase-p0` at `344541d`; REGIME=0 VAR production) — its earlier non-monetary blow-up was **subsequently cured** on `main` via path-B (`5d06467`, free demand accumulator → stationary AR gap + sectoral fixes; **re-verify on HEAD**). The **legacy hybrid-`ll`** core is recoverable at ancestor commit `7f16989` (stationary-gap, trend external = closest to ECB device A; BK-PASS in REGIME=1). The MCE-fix base decision is **conditional** on re-verifying the non-monetary cure — see [ECB_REBASE_MCE_FIX_WORKPLAN_2026-06-09.md](ECB_REBASE_MCE_FIX_WORKPLAN_2026-06-09.md) §1.

---

## 3. The three divergences (why AUSPAC blows up where ECB doesn't)

### D1 — Consumption: permanent-income-dominated (ECB) vs real-rate-dominated (AUSPAC)

The cleanest explanation of why AUSPAC's MCE is **wrong-signed (amplifying)**. Consumption host PAC (`au_pac.mod:1732`) carries `+ alpha_c_r·pv_r_lh_gap`. Verified coefficients:

| channel | AUSPAC | ECB-(RE)BASE |
|---|---|---|
| real-rate PV (`alpha_c_r · pv_r_lh_gap`) | **−0.95** (L1099) | **absent** (not Euler) |
| permanent-income PV (`kappa_inc · Δpv_yh`) | **0.05** (L1097) | dominant (Eq 13) |
| perm-income elasticity in target (`a_c_yh`) | **0.10** (L3309) | unit |

The real-rate channel is **~19× the permanent-income channel**. The target perm-income elasticity is `a_c_yh=0.10`, with the code comment stating verbatim that the ECB-faithful unit value `0.419` *"breaks BK edim 5→7"* in the forward regime — **BK-safe only in the backward (VAR) regime** (L3305/L3309). Smoking gun: AUSPAC **cannot** run the ECB's dampening permanent-income channel under forward expectations, so it is calibrated down, leaving the strong real-rate channel to dominate. Under MCE, `alpha_c_r=−0.95` multiplies a forward sum of the live real-rate gap → exactly the *"explicit and overly powerful real-interest rate channel"* the ECB removed. **AUSPAC's MCE amplifies for the reason the ECB's doesn't.** (In the VAR/production branch `pv_r_lh_gap` reads the tamed belief-VAR, so the channel is muted there; it bites only in the forward/MCE branch.)

### D2 — Exchange rate: clean jumper (ECB) vs persistent PV inside a GE loop (AUSPAC)

ECB UIP (Eq 10) is a one-period no-arbitrage condition: `s` the only jumper, foreign exogenous, **no backward persistence, no commodity term, no feedback**.

AUSPAC `s_gap` (`au_pac.mod:2419`):
```
s_gap = rho_s*s_gap(-1) - alpha_s_uip*pv_i_uip + alpha_s_pi*(pi_au_gap - pi_us_gap) - beta_s_tot*pcom_gap + eps_s
```
with `rho_s=0.775` (backward inertia, L1135), an **un-normalized** PV `pv_i_uip=(i_au−ibar)+0.92·pv_i_uip(+1)` (weight 1.0, L2415), a direct commodity term, **and** a GE loop (`s_gap → trade → output → Taylor → rate → pv_i_uip`). `PHASE0_FALSIFICATION_RESULTS.md`: un-insulated `yhat −12.3% / s_gap −95%`; state-insulation does **not** cure it; only *amputating* the rate-gap loadings does (≈ approximating the ECB's "FX responds to rate, no amplifying feedback"). The commodity-currency channel has **no ECB analogue** (euro area has no terms-of-trade block); `CURE_NONMONETARY_INVESTIGATION` attributes ~91% of the non-monetary `s_gap` blow-up to the direct `pcom_gap` term. The near-unit-root smoothing `lambda_i=0.9576` summed at `beta_uip=0.92` gives the documented loading `1/(1−0.92·0.9576)≈8.4`; the `lambda_i_belief=0.1` cure works only in the VAR branch.

### D3 — Architecture: gap-with-external-trend (ECB) vs trends pushed inside the saddle (AUSPAC dl)

ECB keeps trends **external** to every PV sum (Eqs 12, 18); the resolvent acts only on stationary gaps. AUSPAC's legacy hybrid-`ll` does the same and is the configuration closest to passing BK. The trending-`dl` rebuild pushed trends *inside* the saddle and broke BK (`nfa_gdp` I(2) → `n_exp` 5→6; consumption `edim` 5→7; VA-price `n_exp=6`) and blows up non-monetary shocks regime-agnostically. ECB even keeps the term premium VAR in "full MCE" → AUSPAC's **O2 selective-MCE** (demote `pv_i_uip`/`pv_i`/`pv_r_lh_gap` to VAR, keep `pv_yh`/`pv_u_gap` forward) is the *same instinct* and is legitimate/ECB-sanctioned.

---

## 4. Scorecard

| Aspect | ECB-(RE)BASE | AUSPAC | Verdict |
|---|---|---|---|
| Per-block / per-object hybrid switching | Table 1 | `PVMODE_*` | ✅ faithful |
| Console long rate | Eqs 1–2 | `pv_i`, `kappa_10=0.97` | ✅ faithful |
| PAC forward = `E·Δy*`, keep `a_k` | Eqs 23/27 | h-vectors / jumpers | ✅ faithful in form |
| Selective MCE (keep amplifiers VAR) | term premium kept VAR | O2 option | ✅ same instinct |
| PV acts on stationary gaps; trend external | Eqs 12, 18 | trending-`dl` pushed levels in | ❌ D3 (BK wall) |
| Exchange rate | clean 1-period UIP, exog foreign | PV + `rho_s` + commodity + GE loop | ❌ D2 (resonance) |
| Real-rate channel in consumption | none (not Euler) | `alpha_c_r=−0.95` dominant | ❌ D1 (FG-puzzle amplification) |
| Permanent-income smoothing | dominant, unit elasticity | calibrated to 0.05–0.10 for BK | ❌ D1 (dampening channel disabled) |
| Full-MCE result | bounded, **dampening** | **catastrophic / amplifying** | consequence of D1–D3 |

---

## 5. Implications for the fix (seed for the workplan)

Bounded MCE in this family requires: **(A)** every PV sum on a stationary gap, trend external; **(B)** no explicit strong real-rate channel in spending; **(C)** keep the resonant objects (FX, term premium) VAR even in "full" MCE. AUSPAC's legacy hybrid-`ll` already honours (A). The blow-ups came from violating (A) in the `dl` rebuild and never having (B). In rough order of leverage:

1. **Don't chase full-MCE on trending-`dl`.** The ECB runs MCE *on gaps* with trend external — that is the hybrid-`ll` core. Re-frame hybrid-`ll` as the faithful target, not a fallback.
2. **Adopt the ECB consumption structure (D1).** Demote/remove `alpha_c_r·pv_r_lh_gap`; route the real rate only through the permanent-income discount factor + wealth; test whether removing the competing real-rate jumper *frees determinacy budget* to restore `a_c_yh=0.419` without the `edim 5→7` break. This is the lever most likely to flip MCE from amplifying to dampening.
3. **Make the FX the clean ECB jumper (D2).** Strip `rho_s` and the commodity term from the *expectational* path (keep them in the VAR/reporting layer); the principled version of O2.
4. **O2 is defensible and ECB-sanctioned.** Keeping `pv_i_uip`/`pv_i`/`pv_r_lh_gap` VAR while `pv_yh`/`pv_u_gap` are forward mirrors ECB keeping the term premium VAR — cite WP 2965 to justify O2 as a legitimate variant.
5. **The prize:** bounded MCE unlocks anticipation / news-shock / announcement analysis (Figs 5, 7, 9, 11, 13) with no forward-guidance puzzle — the reason to pursue the bounded-MCE route rather than settle on VAR.
