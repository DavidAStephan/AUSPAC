# ROW PM0 — the mining VA deflator is nominally homogeneous (prerequisite of IG7b; register §1.-573)
<!-- written 2026-09-25 under the principal's "implement your recommended decisions" (on §1.-571), before the build. -->

**Written for:** the session that builds it and the principal reading the result.

## Why (measured, `evidence/ig7b_lr4_decomp.txt`)
- **The exchange-rate leg's long-run pass-through** is (α0 + α1)/(1 − ρ) = (1.2194 − 0.0265)/0.7774 = **1.53**. That is the commodity leverage of
  a VALUE-ADDED deflator (production's `alpha_pQm`, `alpha_pQm1`, `rho_pQm`).
- **A permanent inflation-target shift** moves `AU_E_L`, the nominal rate against the target trend, by −0.67 (the PIBAR lag). So the mining
  price fell 1.03 against a domestic price level that fell 0.67 against the same trend: a −0.36 % relative price from a purely nominal
  shift.
- **The leverage should apply to the RELATIVE commodity price only.** When domestic prices move with the exchange rate, input costs move too.

## The change (`apply_PM0.py`)
- **`AU_PI_Q_M` gains a domestic input-cost leg:**
  `−(au_pqm_alpha0 + au_pqm_alpha1 − 1 + au_pqm_rho)·(AU_PQ_NM_CYC − AU_PQ_NM_CYC(−1))`.
  - The coefficient is DERIVED from the ported parameters (0.4155), so the long-run response to a uniform nominal shift of `AU_E_L` and
    `AU_PQ_NM_CYC` is exactly 1.
  - The commodity-price leverage is untouched.
- **Law = history:** the `prices.m` loop, its evaluability mask and control MQ-C1 all carry the leg.
- **Readers in the record:** only `AU_VN_M` (reporting). With IG7b, mining GOS feeds the mining cash flow.

## Bars
- **Built with IG7b** (PM0 alone moves only reporting identities), on IG7b's bars B1–B5.
- **Additional bar:** under LR4 at Q200, |Δ mining investment| < 0.05 % (IG7b alone: −0.27 %).

## Outcome
- **With IG7b:** killed on L133A (IG7b's capital feedback).
- **With IG7b2:** killed on L134A (the monetary channel into mining).
- **✅ LANDED with IG7c2 on L135A** (register §1.-575). Mining nominal VA feeds IG7c2's distributable base, and there PM0's LR4 homogeneity holds: property income ΔLR4 at Q200 +0.041 % (bar 0.05). No battery row failed.
