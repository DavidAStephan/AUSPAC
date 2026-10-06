<!-- model-sha1: aa6e295e79616f8b60449c1c7572734f84c995a6 | repo-head: 49dbe6d | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-11 -->

# Balance of payments and net lending — cross-model re-read

Continues the block-by-block cross-model programme (consumption, dwelling investment, business
investment, prices, wages, exports, imports, financial markets, belief VAR). Comparators read in
code, not in summary: **PEER-A** equation listing §D (`D16` current account, `D17`–`D21` income
flows, `D22`–`D29` stocks, `D37`–`D38` net foreign liabilities), **PEER-B**
`16b.netlendingblock projection.prg` (639 lines, the full four-sector HH/BU/GG/WO financial
account), **ECB-MC** wp3119 eq. (55) and (62)–(65), **FR-BDF** wp736 §4.10 and §5.1.3.

Everything below was measured this session against ABS data **already in the repository**. The
three ABS 5302 workbooks (`abs_5302_bop_summary`, `abs_5302_iip_niip`,
`abs_5302_foreign_debt_levels`) were carried as `(UNCONSUMED)` in `DATA_DICTIONARY.md` with
**zero consuming scripts**. The whole block had been calibrated without contact with them.
Reproduce: `python3 research/blocks/trade_fx/bop_netlending_2026-08-11/D1_bop_facts.py`.

> ⚠ **`research/` is gitignored in its entirety** (`.gitignore:248`), so `git diff` against anything
> under it — this report, the register, any gate artefact — is **vacuously empty** and proves nothing.
> The C21 comparison below was redone by hand against `HEAD`'s `.mod` after an initial `git diff`
> check turned out to be meaningless.

---

## 1. The finding that reframes the block

ABS 5302 Table 1, 1988Q3–2026Q1, per cent of **annual** GDP:

| | mean | min | max |
|---|---|---|---|
| Current account | **−3.50** | −6.92 | +2.72 |
| — goods & services | **−0.25** | −2.90 | +5.22 |
| — primary income | **−3.21** | −4.72 | −1.30 |
| — secondary income | −0.04 | −0.24 | +0.18 |

**Australia's current account is almost entirely the primary-income deficit.** The
goods-and-services balance averages −0.25 per cent of GDP; the primary-income balance is
**12.9× larger** in mean magnitude.

AUSPAC built its external block around the trade balance (`tb_gap`, an elaborate volume-gap EC
residual) and proxied the dominant term with a mining-dividend leg alone. Of the −3.21, the
net-interest component is **−1.81** and the equity/dividend residual **−1.40**. The −1.81 had
**no model counterpart of any kind**: a larger net foreign debt cost the current account nothing.

Every comparator has this term. PEER-A `D19`/`D21` (`ydpoz = vdpoaz(-1)*ri90/400 +
vdpofz(-1)*wrigl/400`); PEER-B (`YDEZ_xy = VDEZ_xy(-1)*rde_xy` for every bilateral position);
ECB-MC eq. (64)–(65) (foreign assets earn `R_US10Y`, foreign liabilities pay the **domestic**
long rate). AUSPAC was the outlier.

## 2. What was implemented

**BOP-1 — the net-interest leg (`chi_nfa_i`, new).**

```
inc_out_gap = phi_fo*w_qn_m*(pcom_level + 100*q_m_gap)     // dividends, unchanged
            - chi_nfa_i*((i_ss + tp_ss)/100)*nfa_gdp(-1)   // NEW: net interest
```

Estimated, not assumed: `NII/Y = 0.500 × (i10 × NFD/Y)`, HAC(8) se 0.067, **t 7.43**, R² 0.70,
n = 133 (1993Q1–2026Q1). Stable across subsamples — 0.483 ex-COVID, 0.506 second half, 0.299
first half (t 2.01), same sign throughout. The 0.50 (not 1.0) is the **net** concept: gross
foreign assets earn interest back and much of the debt is short-dated or hedged.

Applied to the whole `nfa_gdp` rather than a debt slice because **Australia's NIIP is 94 per cent
net debt** (−47.0 vs −49.8 per cent of annual GDP) and, as PEER-A `D37` makes explicit, the
marginal financing instrument *is* debt. The residual ~6 per cent equity slice is double-counted
against the `phi_fo` dividend leg, inside the estimate's own noise.

The SS rate `(i_ss+tp_ss)/100` is used rather than live `i_10y` — see §5.

**⚠⚠ The load-bearing discovery: `nfa_bar` had to move with it.** The FEER stabiliser reads the
*difference* `nfa_gdp(-1) − nfa_bar(-1)`. Under a permanent commodity shock each side converges
to its own flow/decay ratio, so the difference is well-behaved **only when the two decay rates are
identical**. Adding the interest leg to `nfa_gdp` alone left `nfa_bar` decaying at `theta_nfa`
while `nfa_gdp` decayed at `theta_nfa − chi_nfa_i*(i_ss+tp_ss)/100`. That mismatch alone:

- moved the `eps_tot_perm` terminal `s_gap` response **+0.049% → +1.058% (21×)**;
- **flipped the sign** of the terminal `yhat_au` response (−0.029% → +0.076%);
- failed `check_bk_var` on both `fxphase` and `nonmon`.

Matching the recursion restored both to baseline (+0.045%, −0.029%). It is also the right
economics: an equilibrium net foreign position pays interest on the equilibrium debt exactly as
the actual one does. The invariant is now written at the site: **if either decay is edited, edit
both.**

## 3. Two register tickets closed by measurement

**§5.39 `nfa_reval` — CLOSED, and its proposed fix REFUTED.** The ticket flagged `nfa_reval = 0.45`
as an annual-GDP-class figure ("~45% of GDP net foreign-currency exposure") sitting beside
quarterly-GDP-class flow legs, which implies rescaling to 0.45 × 4 = **1.80**. Measured directly
against the ABS 5302 T2 *"changes in position reflecting exchange rate changes"* line, in the
model's own quarterly-GDP class:

| basket / concept | coefficient | se | t | R² |
|---|---|---|---|---|
| TWI **end-of-quarter**, fx only | **0.384** | 0.062 | 6.20 | 0.205 |
| AUD/USD end-of-quarter, fx only | 0.358 | 0.048 | 7.43 | 0.271 |
| TWI quarter-**average**, fx only | 0.213 | 0.081 | 2.62 | 0.044 |
| TWI end-of-quarter, fx **+ price** | 0.014 | 0.101 | 0.14 | 0.000 |

`0.45` sits ~1.1 se from the estimate and is **not rejected**; `1.80` is **22.8 se away and is**.
The value stays; the unsupported provenance is replaced by the estimate. Timing matters — the
quarter-average TWI attenuates the coefficient by 45 per cent because the stock being revalued is
an end-of-quarter stock.

**⚠ Caveat recorded, not fixed:** the ABS price-revaluation component is *negatively* correlated
with the FX component, so fx+price together give ~0.014 (t 0.14) — the **net** valuation effect on
the NIIP is statistically zero. The model carries the currency-translation channel only; offsetting
it needs a global asset-price state the model does not have. Deliberately not imposed, because
zeroing a t = 6.2 estimate to match a stylised aggregate is exactly the 2026-06-14 lesson.

**`theta_nfa` — the 1/θ = 20 FEER gain has no empirical support.** AU NIIP/GDP, 1988Q3–2026Q1:
AR(1) **ρ = 1.0078 (se 0.0150)**, ADF-style t on (ρ−1) = **+0.52**. A unit root is not rejected and
the point estimate is *above* one. Nor is there a peer counterpart: ECB-MC eq. (62) is a pure
accumulation `NFA_t − NFA_{t−1} = TB_t + REST_t`; peer AU models `D38` accumulate flows into
stocks; FR-BDF's stabilisation rules act on net **lending ratios**, not the stock, and are
explicitly "non-aggressive". `theta_nfa` must stay — it is what keeps `nfa_gdp` BK-safe under the
forward jumpers — but the ×20 level gain it hands the FEER leg is an **artefact of that device**.
This is the quantitative core of open ticket **M7**.

## 4. What was found correct and left alone

- **The dividend leg's specification is right, and a stock-based rewrite would be wrong.** Equity
  income does **not** scale with the net foreign equity stock: regressing one on the other gives a
  **perversely signed** −0.014 (t −3.18, R² 0.07). Driving foreign dividends off mining
  profitability is better supported — and is how PEER-A writes `D17` (remitted profits off the
  realised return on capital, not off a fixed yield).
- **`tbn_gdp` feeds nothing live, deliberately.** It is the true nominal trade balance/GDP;
  `nfa_gdp`/`ca_gap` read `tb_gap` instead. They are different objects (`tbn_gdp` is a
  price×volume identity; `tb_gap` is a volume-gap construct with one `pcom_gap` ToT patch and no
  import-price leg). The EC-gap form is what keeps `nfa_gdp` BK-safe. Documented at the site so it
  is not "reconciled" later; the claim is now mechanically checked (Check E, 4/4 judged).
- **`kappa_nfa = 0`** (NFA→consumption) untouched — closed, and a different object from the CA's
  income term.

## 5. Deliberately NOT implemented

**The companion rate leg.** The estimate supports both legs with one coefficient (it is the
linearisation of `income = 0.5·i·NFD` in both arguments), and the constant is measured
(`nfa_level_ss = −188.16` in quarterly-GDP class). It was still declined: it would route `i_10y`
into `nfa_gdp → alpha_s_nfa → s_gap`, and at the committed `alpha_s_nfa`/`theta_nfa` a 100bp rate
rise would **depreciate the AUD by ~4.2 per cent** — wrong-signed for monetary transmission, and
large only because of the same unsupported 1/θ = 20 amplification. Re-open **only together with
M7**. Recorded at the `chi_nfa_i` site.

**Not modelled at all** (sized, so the gap is visible): no secondary-income leg (−0.04 per cent of
GDP, negligible) and no compensation-of-employees leg.

## 6. Gate battery — 3/3 stability gates PASS

| item | result |
|---|---|
| `check_bk_var` (REGIME=0, production) | **PASS** (after two adjudicated re-pins, below) |
| `check_bk` (HYBRID) | **PASS** — drift −6.80e-06 vs 1e-05 tol; margin 39.3% consumed |
| `DYN_FLAGS=-DREGIME=1 check_bk` (full-MCE) | **PASS** — BK 11==11, drift +1.21e-08 |
| C21 fragility register | **PASS** — re-run against HEAD's `.mod`: 35 rows, **zero verdict-column changes**, PASS=19/FAIL=8 both sides (the 8 are the known load-bearing `alpha_c_r` rows) |
| `check_gn_residuals` | identity exact, max dev 2.22e-16 |
| `repin_irf` + `derive_nominal_pins` / `derive_supply_pins` | 4/4 nominal PASS, supply PASS, §11.1 regime ordering PRESERVED |
| `irf_uncertainty_bands` | complete |
| Checks E / G / I, Appendix C-D (9), Appendix B (6), Check F, `find_dead_names` | all PASS |
| `check_tier3_sync.sh` | **NOT RUN** — aborts on a dirty `au_pac.mod` by design, and the tree must stay dirty (the human commits). Verified independently that no leg is implicated: `nfa_gdp`/`nfa_bar`/`inc_out_gap` appear nowhere in `dynare/aux/*.mod` or `pv_var_hvectors.txt`, so no `h_pac` regen is implied; `kappa_c_gn`, the PV literals and `kappa_w` are untouched. **Owed after commit.** |

### The two re-pins — adjudicated, not absorbed

Both were caused by this change, both move in the direction the economics predicts, and neither
tolerance was widened (the gate's own instruction).

**`NM_REV_PIN` 0.1656 → 0.1761.** The metric fired from its *numerator* this time: end −0.0286% →
−0.0290% (+1.4%), peak flat. **`NM_END_PIN` — the absolute tail the ratchet exists to watch — is
UNMOVED at 0.029 and PASSES.** The 2026-08-09 lesson (that a ratio ratchet can trip from either
end, so pin the tail absolutely as well) worked exactly as designed.

**⚠⚠ `FX_PHASE_PIN` 0.969508 → 0.999298, AND THE HEADROOM IS NOW GONE.** The monetary FX
depreciation hump grew +0.5446% → +0.5605% @Q20 (+2.9%) while the **appreciation phase — the
actual monetary-transmission claim — is untouched** (trough −0.5617% → −0.5609% @Q7). The cause is
correct economics: a tightening appreciates the AUD, worsens the trade balance, accumulates
foreign debt, and that debt now accrues interest, so the later FEER correction is bigger. HYBRID
and full-MCE both still pass `fxphase`.

**But the ratio is now 0.9993 ≈ 1.000.** At 1.0 the medium-horizon depreciation exactly equals the
impact appreciation; past it the medium-run FX response reverses sign. Only `FX_PHASE_TOL` now
stands between the model and that boundary. This is the M7 quantity, and this session measured
*why* it is so sensitive (§3). **Treat any further growth in this hump as blocking and resolve M7
rather than re-pinning a third time.**

## 7. Paper

`S09_trade.tex` §"The External Position" rewritten: the new `inc_out_gap` equation with both legs
labelled and sourced to peer AU models/ECB-MC; the CA-composition table; the `nfa_reval` measurement
with the timing and price-offset caveats; the `theta_nfa` unit-root result and the peer-model
comparison; and the `nfa_bar` matching invariant with the numbers that establish it.

Dimension counts 738 → 739 across 7 files (Check I). Check F caught **10** paper IRF values moved
by this change; all corrected. Two further numbers in the same S04 paragraph (household
property-income gap, wealth gap) were **already stale at HEAD** — corrected too rather than left
wrong beside corrected ones. Paper builds; artefacts regenerated via `regen_all_artifacts`.

## 8. Owed

1. ~~`check_tier3_sync.sh` after commit~~ — **DONE. Committed `7fa8b532`, pushed, Tier-3 PASS 10/10** (Leg A h_pac diff EMPTY, Legs B/C/D synced, Leg E PASS-with-WARN at the pinned 21 backlog).
2. **M7 is now the binding constraint on this block.** Three of this session's results converge on
   it: `theta_nfa` has no data support; the FEER hump has no headroom left; and the rate leg is
   blocked behind it.
3. The ABS 5302 workbooks are no longer `(UNCONSUMED)` — `DATA_DICTIONARY.md` rows 47–49 and
   193–195 need updating to name `D1_bop_facts.py` as their consumer.
