<!-- model-sha1: 35be50df87f400993a902db5cb5e872c16eba0f7 | repo-head: d319db02 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-11 -->

# W1–W3 results — the FX block re-measured on BIS effective exchange rates

Model **UNCHANGED** by this pass. R-B (`lambda_ppp`) remains as landed and uncommitted.
Evidence: `R2_rer_bis.py` → `_out.txt`, `R3_interest_legs.py` → `_out.txt`.

## W1 — the broken estimator, repaired

`data/pac_blocks/estimate_va_price_rer_ecm.m` now refuses to bless a pair its own test rejects.
Re-running prints:

```
cointegration gate: EG-ADF t = -1.496 vs 5% critical -3.34  -> NOT COINTEGRATED
long-run consistency: Step 1 a = 2.3444 vs the unit coefficient Step 2 IMPOSES -> INCONSISTENT
VERDICT: **NOT IDENTIFIED** ... theta_rer=0.0067 (t=5.04) is a SPURIOUS-REGRESSION statistic
```

Retained, not deleted: it is the provenance record for the shipped `theta_rer`.

## W2 — the data problem, solved better than planned

The workflow called for hand-building a trade-weighted partner price. **BIS effective exchange
rates are strictly better** and were used instead: they embed correct *time-varying* trade weights,
and the real/nominal pair makes a constructed foreign price unnecessary altogether.

```
z        = -ln(REER)              the real exchange rate      (model: pcm_aud - pQ)
FX leg   = -ln(NEER)
price leg=  ln(NEER) - ln(REER)   = ln P_foreign* - ln P_AU
identity :  FX leg + price leg = z     (exact by construction)
```

**Sample 1964Q1–2026Q2, T=250 — nearly double R1's 133**, which was the binding constraint on
every caveat in §1.-37. Registered for reproducibility in `data/download_extended_data.m`.

## W3 — four questions, answered

### (1) `lambda_ppp` — the shipped value is at the LOW end, not the high end

My §1.-37 caveat said 0.0709 was the *upper* end of the defensible range and flagged it as the
first thing to sweep down. **On the better data that was the wrong direction.** The like-for-like
object (the model's EC nets out `s_bar`, so the commodity-conditioned row is the comparator):

| panel | FX-side EC speed | t | implied HL |
|---|---|---|---|
| R1, US price proxy, T=133 | −0.0709 | −1.90 | 8.7 q |
| **BIS narrow, T=175** | **−0.1072** | **−3.08** | **5.9 q** |
| **BIS broad, T=129** | **−0.0801** | **−2.06** | 6.5 q |

The range is now **[0.080, 0.107]** and — unlike anything in R1 — **conventionally significant**.
The shipped 0.0709 sits just below it. ⚠ Unconditional-`ec` rows are much slower (0.023–0.037);
the model's own EC is commodity-netted, so the commodity rows are the right comparator, but the
spread across ec definitions is the honest uncertainty.

### (2) The interest-leg split — NOT IDENTIFIED. Do not re-split on this evidence.

| spec | real 10y differential | real short differential |
|---|---|---|
| levels, long only | −0.0105 (t −0.46) | — |
| levels, short only | — | −0.0152 (t −0.98) |
| levels, both | **+0.0174 (t 0.44)** sign flip | −0.0244 (t −0.86) |
| differences, long only | −0.0135 (t −1.56) | — |
| differences, short only | — | −0.0102 (t −1.61) |
| differences, both | −0.0176 (t −1.55) | **+0.0042 (t 0.77)** sign flip |

The two regressors correlate **+0.776 in levels and +0.904 in differences** (R² of long on short
= 0.602). Whichever is entered second flips sign — textbook collinearity. **AU data cannot
adjudicate AUSPAC's two-leg structure against ECB-BASE's one-leg structure.** Collapsing to one leg
is *not contradicted*, but it is also *not supported*; the split stays a modelling choice, and
should be labelled as one rather than defended empirically.

⚠ Magnitude note: the best-behaved estimate (differences, long only) is **−0.0135 against
ECB-BASE's −0.042** — about a third, and insignificant. Low R² (0.04–0.09) is expected here
(Meese–Rogoff); it does not indict the model.

### (3) `theta_rer` — still not identified, and the price side is small in every spec

The price leg carries 3–21% of the reversion depending on specification. The three-way split that
would isolate the *domestic* price leg is **contaminated**: BIS deflates by CPI and the only long AU
price series is the GDP deflator, and the resulting domestic leg comes out **wrong-signed and
anti-reverting (−85.6% share)**. Reported in `R2 §4` and explicitly not leaned on. No `theta_rer`
recommendation.

### (4) `theta_rer_com = 0.214` — CORROBORATED, and R1's apparent conflict was an artefact

| panel | commodity → RER level elasticity |
|---|---|
| R1, US price proxy | −0.2590 (se 0.0350) / −0.3215 pre-COVID |
| **BIS narrow** | **−0.1980 (se 0.0357, t −5.55)** |
| **BIS broad** | **−0.1954 (se 0.0305, t −6.41)** |

The model's 0.214 is **0.45 se** from the narrow estimate and **0.6 se** from the broad — not
rejected, by two independent constructions that agree with each other. R1's −0.26/−0.32, which
looked like it put 0.214 4.5 se low, was **a US-price-proxy artefact**. `theta_rer_com` should be
left alone, and §1.-37's side-note is superseded by this.

### Bonus — the first actual unit-root rejection in this whole exercise

BIS narrow, RER on commodity prices: **EG-ADF = −3.113, rejects at 10%** (T=175). Every earlier
test failed to reject. So the commodity-conditioned RER anchor now has *some* direct empirical
support rather than resting purely on theory + family precedent. It is a 10% rejection, not a 5%
one — stated as such.

### And the core R-B finding survives everything

FX does **84–97%** of the correction across narrow/broad, long/short, conditional/unconditional.
That was the basis for putting the anchor on `e_level` rather than on `theta_rer`, and better data
strengthened it.

## What this implies for the model

1. **Candidate: `lambda_ppp` 0.0709 → ~0.09** (mid-range of the two BIS estimates, or 0.107/0.080
   as the bracketing sweep). ⚠ NOT applied — R-B is uncommitted and stacking a second FX change on
   an unreviewed one is how attribution gets lost.
2. `theta_rer_com` — no change; now positively corroborated.
3. Interest legs — no change; relabel the split as calibrated-disclosed, not measured.
4. `theta_rer` — no change; still unidentified pending a CPI-basis long AU price series.
