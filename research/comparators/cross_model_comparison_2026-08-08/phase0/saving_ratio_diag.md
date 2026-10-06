<!-- model-sha1: 8e5eca8ce1626a1f44a3c8b5c117a473b3d5499f | repo-head: e675dac | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-08 -->

# F7 diagnostic — s_H_gap vs the measured ABS household saving ratio

**Task** (households.md F7): does the linearized share-form saving gap at `dynare/au_pac.mod:3356`
plausibly reproduce measured ABS household saving-ratio movements, and is there a units seam?
Diagnostic only — no equation change proposed.

**Reproduce:** `python3 research/comparators/cross_model_comparison_2026-08-08/phase0/saving_ratio_diag.py`
(numpy+openpyxl, no MATLAB; n=132, 1993Q2–2026Q1, matching the estimation panel window).

## Verdict

**PASS with two flagged seams.** The weighted combination with the compiled weights tracks the
measured saving-ratio gap well — corr **+0.87**, regression slope **+0.96**, std 2.01pp vs 2.24pp
measured, and it reproduces the COVID spike (+11.3 vs +11.9pp at 2020Q2). No *live* units seam:
every term is fraction-class and the one downstream reader is fraction-class too. Two real but
non-blocking issues: (1) s_H_gap is the linearization of the saving *level* scaled by SS
disposable income, not of the saving *ratio* — empirically immaterial; (2) a transfers
**double-count seam** in the income side, via the data pedigree of `wt_H_real_gap` [stated,
below].

## 1. The object under test

`dynare/au_pac.mod:3356` [stated]:

```
s_H_gap = w_sav_L * wt_H_real_gap + w_sav_T * tr_H_real_gap + w_sav_P * prop_H_real_gap - c_share_sav * ln_c_level;
```

Compiled values via `model_facts` (assigned `au_pac.mod:4017-4020`) [stated]:

| param | value | pedigree (assignment comment) |
|---|---|---|
| `w_sav_L` | 0.896 | labour share of GDI (compensation + gross mixed income), SA re-pin 2026-07-10 |
| `w_sav_T` | 0.154 | transfer share of GDI (total secondary income receivable) |
| `w_sav_P` | 0.132 | property share of GDI (receivable) |
| `c_share_sav` | 0.826 | consumption share of gross disposable income |

Weights were pinned by `data/pac_blocks/estimate_sfc_saving_lite.m` (all-SA legs, GDI
A2302939L denominator — the HGI-01 wrong-denominator audit bug is fixed there) [stated,
estimate_sfc_saving_lite.m:28-32]. s_H_gap is report-only except for one reader:
`fwstock_gap` takes `omega_sav * s_H_gap(-1)` with `omega_sav = 0.10` (`au_pac.mod:3346`,
`:4021`) [stated].

## 2. What the formula linearizes — level vs ratio

With SS shares, ΔS/YDss = ŷd − cs·ĉ, whereas the saving-**ratio** deviation is
Δ(S/YD) = cs·(ŷd − ĉ). The model formula is the first (income gaps un-multiplied by cs,
consumption multiplied by cs), so **s_H_gap is the saving-level gap in shares of SS disposable
income, not the ratio gap** [inferred, algebra]. The two differ by s_ss·ŷd ≈ 0.17·ŷd.
Empirically the distinction is immaterial (both comparators corr ≥ 0.998 with the measured
ratio gap, §4) because ŷd and ĉ co-move. Flag only so nobody labels s_H_gap "the saving-ratio
gap" in prose; as a report-only construct it needs no change.

## 3. Data used (all already in repo — no missing ABS series)

`data/abs_rba/abs_5206_household_income.xlsx`, SA block [stated, Data1 row 10 IDs]:
comp A2302915V + GMI A2302914T (labour), transfers A2302924W, property A2302916W,
GDI A2302939L, **nominal HFCE A2304037L, net saving A2302837X, CoFC A2302940W** — so the
measured ratio is computable directly; the standalone ABS HSR series (A2323382F) is *not*
needed. Deflator: HFCE IPD A2303940R from `data/abs_rba/abs_5206_ipd.xlsx`. Income/consumption
gaps proxied by HP(1600) gaps of log real series — the model gaps are AR(1) constructs, so
this tests whether the *weights-and-shares formula* reproduces ratio movements when fed
measured counterparts, which is F7's question [inferred, by construction].

## 4. Results (1993Q2–2026Q1, n=132)

Measured levels: mean gross ratio 1−C/GDI = **13.7%** (model's `c_share_sav`=0.826 implies
17.4%); mean ABS-concept net HSR (net saving / (GDI−CoFC)) = **4.7%**, consistent with the
estimator's own "ABS publishes ~5–12%" cross-check [stated, script output].

vs the measured **gross ratio HP-gap** (fraction units, pp = ×100):

| reconstruction | corr | slope (ref~x) | std(x) | std(ref) |
|---|---|---|---|---|
| **s_model** — mod:3356 weights | **+0.866** | **+0.963** | 2.01pp | 2.24pp |
| s_exact — cs·(ŷd−ĉ) | +0.998 | +0.980 | 2.28pp | |
| s_level — ŷd−cs·ĉ | +0.999 | +0.896 | 2.50pp | |
| income proxy Σw·legs vs true ŷd | +0.645 | +0.719 | 1.36pp | 1.52pp |

vs the **ABS net-HSR gap**: s_model corr +0.859, slope +1.134 (ref std 2.66pp).
COVID: 2020Q2 measured gross-ratio gap **+11.9pp**; s_model reconstruction **+11.3** [stated,
script output].

Reading: the formula's *shares structure* is essentially exact (0.998 when fed the true GDI
gap). The entire loss down to 0.87 sits in the **income-side proxy**: the three receivable
legs (Σw = 1.182, sample 1.200) omit the payable legs — income tax A2302931V and interest
payable A2302929J — so Σw·legs correlates only 0.645 with the true disposable-income gap
[inferred from decomposition]. The interest-payable omission is the rate-sensitive slice;
in consumption itself that cash-flow channel is separately carried by `alpha_DSR`/`alpha_dep`
(`au_pac.mod:2143`) [stated], so it is only s_H_gap's *reporting* accuracy that is degraded.

Weight drift on the model window (weights were pinned on the longer full-history sample):
sample means wL=0.875 / wT=0.182 / wP=0.143 / cs=0.863 vs compiled 0.896/0.154/0.132/0.826
[stated, script output]. Slow shares; no action needed.

## 5. Units seam

- **Within-model: none.** All three income gaps and `ln_c_level` are fraction-class
  (log-deviations; upstream `i_gap` legs carry visible `/100` bridges at `au_pac.mod:3343`
  and `:3346` [stated]), so s_H_gap is fraction-class (0.01 = 1pp of ratio), and its only
  reader `fwstock_gap` is fraction-class with no bridge — consistent.
- **At the data interface: latent, not live.** The ABS-published HSR is percent-class. Any
  future confrontation of s_H_gap with data (e.g. making it an observable, as peer AU models do)
  needs a visible ×100 bridge per the two-unit-class doctrine. Today no such wiring exists
  [assumed-absent: no s_H reference in `data/build_from_manual.m` or the varobs list].

## 6. Flagged seam: transfers double-counted in the income side

`wt_H_real_gap`'s observable counterpart is **compensation + social-assistance transfers**
(W_H + TG_H, A2302915V + A2302919C) [stated, `data/prepare_household_income.m:33-34`, header
`:14`], and the equation comment calls it the "wage+transfer real-income gap"
(`au_pac.mod:3330`) [stated]. In s_H_gap it enters under the labour-only weight `w_sav_L`
while `tr_H_real_gap` (transfers) *also* enters under `w_sav_T` — so transfer income is
represented twice, and conversely the GMI half of `w_sav_L`'s pedigree has no counterpart in
wt_H's data basis. Effect is bounded by w_sav_T=0.154 on a report-only leaf feeding
`fwstock_gap` at weight 0.10 — small, but it is the cleanest single-line improvement if F7 is
ever acted on (re-pin `w_sav_L`'s pedigree to comp+social-assistance, or drop the separate
`w_sav_T` leg). **No change made — diagnostic only.**

## 7. Caveats

- HP(1600) proxies for the model's AR(1) gap constructs — this validates the accounting
  linearization, not the AR(1) dynamics of the gap equations themselves.
- Benign `RuntimeWarning`s from macOS Accelerate in the HP solve; outputs finite and the
  s_exact comparator's 0.998 corr confirms pipeline integrity.
- Std comparisons above are descriptive context, not accept/reject criteria (per the
  no-std-matching ruling); the verdict rests on the corr/slope/episode identity check, which
  F7 explicitly sanctions.
