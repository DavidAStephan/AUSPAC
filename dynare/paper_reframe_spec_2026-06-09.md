# AUSPAC paper §7–§9 REFRAME SPEC — the post-cure thesis (2026-06-09)

> The cure (path-B + 3 sectoral-mapping fixes, now on `main`) changed BOTH the monetary and the non-monetary
> IRFs. The paper's §7–§9 narrative is written for the PRE-CURE model and must be reframed. This file is the
> CANONICAL thesis + numbers. Use these EXACTLY. Cross-check every number against
> `paper_numbers_manifest_2026-06-09.md` (the machine-generated source). Units: rate/inflation vars are %/q
> (display ×1); quantities are % (×100). The OLD generator over-stated inflation/rate rows 100× — those are fixed.

## THE TWO HEADLINE CHANGES (the thesis reversal)
1. **Monetary transmission is now MODERATE and CENTRAL in the RBA suite — NOT "strong / upper-end".** Path-B
   replaced the free demand accumulator with a stationary AR gap (`rho_ynm=0.30`), which moderated the monetary
   multiplier (the pre-cure free-accumulator VAR gave output gap −1.40% / GDP −2.35%; the cured model gives
   −0.36% / −0.58%). The retired hybrid was −0.115% (suite bottom). So the ordering is now hybrid (−0.12%) <
   cured VAR (−0.58%) « pre-cure VAR (−2.35%), and the cured VAR sits in the MIDDLE of the RBA suite. RETIRE all
   "plausible-but-strong / upper end / exceeds Beckers / inverts the suite" framing → "moderate, central, credible".
2. **Non-monetary IRFs are now PRODUCTION-GRADE (full gate 10/10) — the blow-up was CURED, not an intrinsic
   limitation.** The earlier blow-up was path-B (resonant free accumulator) + THREE sectoral-mapping errors, each
   hidden behind a coefficient flagged insignificant/unused: govt own-production counted as market demand
   (`w_nm_g=0.886`); world-demand elasticity applied to supply-constrained mining exports (`w_x_res=0.513` split);
   commodity price driving supply-constrained mining utilisation (`psi_qm=0`). RETIRE all "non-monetary IRFs are
   not production-grade / disclosed limitation / carried over from the retired hybrid / structural diagnosis only /
   monetary-only validated" framing → "all six shocks are production-grade; the full non-monetary gate passes 10/10".

## CANONICAL NUMBERS — 100bp monetary tightening (Table 7.2; production VAR, units-fixed)
| Variable | peak (Q1–Q40) | Q | Q200 level | note |
|---|---|---|---|---|
| Real GDP (ln_Q) | **−0.58%** | ~Q40 | −0.296 (→0 by ~Q1000) | trough is slow/late (accumulator) |
| Output gap (yhat_au) | **−0.36%** | Q5 | +0.001 | reverts |
| CPI inflation (pi_au) | **−0.001 %/q** | Q8 | 0 | near-flat — the AU flat Phillips |
| VA-price inflation (piQ) | −0.002 %/q | Q4 | — | |
| Consumer-defl. inflation (pi_c) | −0.001 %/q | Q9 | — | |
| Wage inflation (pi_w) | −0.002 %/q | Q9 | — | |
| Consumption growth (dln_c) | −0.53% | Q4 | — | |
| Business-inv growth (dln_ib) | −0.74% | Q5 | — | (was −1.75% pre-cure) |
| Housing-inv growth (dln_ih) | −7.10% | Q4 | — | most rate-sensitive (≈unchanged) |
| Employment growth (dln_n) | −0.083% | Q2 | — | |
| Exchange rate (s_gap) | **−0.38%** | Q2 | 0 | AUD appreciation (≈unchanged) |
| 10Y yield (i_10y) | **+0.0008 %/q** | Q2 | 0 | TINY — was buggy +0.076; 10y barely moves on a transitory shock |
| Employment level (ln_N) | −0.59% | Q5 | −0.199 | |
| Business-inv level (ln_ib_level) | −4.49% | Q12 | −0.195 | (was −16.2% pre-cure) |
| Housing-inv level (ln_ih_level) | −27.99% | Q8 | −0.461 | most rate-sensitive (≈unchanged) |

**Monetary headline sentence (use ~verbatim):** "A 100bp tightening produces a real-GDP trough of −0.58%
(slow, around Q40) and an output-gap trough of −0.36% @Q5, with the AUD appreciating −0.38% @Q2, a near-flat CPI
response (−0.001 %/q, the AU flat Phillips), and a negligible 10-year-yield move (+0.0008 %/q). The long run is
money-neutral (cyclical variables revert by Q200, real levels over ~1000 quarters)."

## RBA SUITE COMPARISON (§7.2.3) — AU-PAC is now CENTRAL
Suite: Beckers VAR −1.5%, MARTIN −0.45/−0.50%, DINGO −0.60/−0.75%, Murphy −0.30%. **AU-PAC −0.58% @~Q40** now sits
in the MIDDLE (close to DINGO; between MARTIN and DINGO), NOT the top. The cured model is a *typical/central*
member of the suite. DISTINCTIVE features that remain: (a) the late trough (slow accumulator; suite peaks Q4–Q8);
(b) the SMALL FX channel (s_gap −0.38%, vs MARTIN/DINGO attributing 25–67% of the GDP response to FX); (c) a small
inflation response (CPI ~−0.001 %/q → y/y ~−0.004 pp, at the LOW end of the suite's −0.10 to −0.50, the flat AU
Phillips). Verdict → "moderate, central-of-suite transmission with a distinctive late, domestic-demand-driven,
low-pass-through profile" — NOT "strong/upper-end".

## CANONICAL NUMBERS — non-monetary shocks (production VAR, all PRODUCTION-GRADE now)
- **Govt spending (1pp; a PERSISTENT expansion ≈ +6.65% govt level / +1.6% of GDP, since dln_g is an AR(0.85)
  growth-gap):** yhat_au **+0.23% @Q1**, ln_Q +0.23% @Q1, dln_c −0.07% (mild crowding-out), s_gap −0.001%.
  (Pre-cure resonance gave +72.9%/+117% — CURED.)
- **Commodity (10%):** ln_Q **+4.00% @Q21**, yhat_au **+0.68% @Q13**, pi_au **+0.81%/q@Q1**, piQ +1.30%/q@Q1,
  s_gap **−5.41% @Q5** (AUD appreciation), dln_ib +35.5%@Q2 (mining capex). Mildly expansionary, capacity-driven
  late peak, inflationary on impact. (SUPERSEDES the stale hybrid −2.88% / +0.14%; and the pre-audit single-sector
  −0.441% contraction.)
- **Foreign demand (1pp):** ln_Q +0.42% @Q24, yhat_au −0.23% @Q5, s_gap −4.41% @Q7, dln_ib +2.02%@Q3.
- **Cost-push (eps_pQ_nm, 1pp):** piQ +0.69%/q@Q1, pi_au +0.078%/q, s_gap +1.05%@Q5, yhat_au −0.09%@Q13.
- **Term premium (100bp):** i_10y +0.25%/q@Q1 (one-for-one), s_gap −0.043%@Q14, ln_Q −0.004%@Q12.
- All gaps revert; long-run neutral (lambda_hyst=0; potential reverts to 0 by ~Q1000-2000 — the slow capital
  channel, ECB-BASE-consistent, NOT hysteresis).

## s_gap EQUATION (new split spec)
s_gap = rho_s·s_gap(-1) − **alpha_s_uip**·pv_uip + **alpha_s_pi**·(pi_au_gap − pi_us_gap) − beta_s_tot·pcom_gap + eps_s,
with alpha_s_uip=0.15, alpha_s_pi=0.05, beta_s_tot=0.0012 (rescaled from the OLS estimate 0.0624), rho_s=0.775.
The commodity appreciation (−5.41%) combines a monetary-reaction (UIP) part ≈ −2.9% and the direct ToT term beta_s_tot.

## DIMENSIONS: 264 endogenous / 65 shocks / 488 parameters.

## O2-vs-VAR (§7.5 second half) — KEEP this result, but drop the "non-monetary scaling caveat".
The O2-vs-VAR comparison (real-side identical, nominal-side sign-flips via the surviving forward wage PV) is still
valid and is a genuine result. Just remove any sentence that says the magnitudes "inherit the non-monetary scaling
caveat" — there is no such caveat now.

## §8.5 / open items — REMOVE the non-monetary limitation as an open item.
The non-monetary IRFs are no longer an open limitation. If §8.5 lists "restore usable non-monetary responses /
tame the accumulator" as future work, REPLACE it with the genuine remaining open items (the capital-share K/Y
wedge §7.6.3; the offline levels + omitted self-employed sector §7.6.4; the commodity-magnitude calibration —
beta_s_tot held at the working 0.0012, the −5.41% appreciation is on the high side vs external DSGEs ~1.4% and is
a disclosed commodity-exporter feature). Keep the "monetary at upper end" open item ONLY if recast as "the late
trough timing".
