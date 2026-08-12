<!-- model-sha1: 5ecbaa3e4bf5a3f8c940be66e6e0c44be81f60a9 | repo-head: 0ad4def | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-09 -->
<!-- NB: dynare/aux/model_object.json is STALE (stamped 9a997c5a, working tree 5ecbaa3e). All model
     values below were read with `model_facts.py --allow-stale` AND cross-checked against the
     au_pac.mod assignment line cited. Regenerating the object would have written into dynare/,
     which this agent is forbidden to do. -->

# Trade F1 deferred leg (P5) — a China / measured-world-demand leg in `dln_x`

**Verdict: REJECT `b_cn_x`. REJECT every measured-`wdr` short-run variant too.
No candidate beats or complements `yhat_us`; the incumbent `yhat_us` leg remains
insignificant, which is a separate (and real) problem the orchestrator should see —
`b2_x` in the model is an orphan from a superseded estimation chain.**

## 1. What was asked and what was estimated

The brief: in the export short-run equation

```
dln_x = g_x + b0_x*x_gap(-1) + b1_x*(dln_x(-1) - g_x) + b2_x*yhat_us + b3_x*s_gap
        + chi_xsup*... + w_x_ag_val*dln_x_ag_use - chi_xdd*... + eps_x
```
(`dynare/au_pac.mod:3006`), does the model's existing China state `cn_gap`
(`au_pac.mod:3129`, AR(1) leaf, `rho_cn = 0.3650`, `au_pac.mod:1200`) or the new
measured world-demand series `data/wdr_observable_q.csv` beat or complement
`yhat_us` (`b2_x = 0.0220`, `au_pac.mod:1344`, comment "insig")?

**Estimation form.** The artefact that produced the live `b0_x`/`b1_x` is
`data/pac_blocks/results_exports.txt` (from `data/pac_blocks/estimate_trade_exports.m`,
run 2026-07-02): one-step ECM-form OLS with the export gap proxied by the HP(1600)
cycle of `log(x_vol)`. That baseline is reproduced exactly and then extended.
Scripts: `estimate_export_worlddemand_legs.m` (5 panels, 10 specs) and
`robust_wdr_lag_leg.m` (COVID isolation + leave-one-out).

**Units [stated, checked in the data, not assumed].** LHS `dln_x` is %/q
(`D.dln_x` mean 1.236, std 4.843). `yhat_us` is a **percent** gap (`E.yhat_us`
std 1.839; the model side is a fraction — see the visible `*100` bridge in
`dln_pcom = ... + b_us_pcom*(100*yhat_us)`, `au_pac.mod:3126`). `cn_gap` is pp,
`dln_wdr` %/q, `wdr_gap` pp. So **every coefficient reported on those four
regressors is dimensionless and maps 1:1 onto the model's fraction/fraction
convention** — they are directly comparable to `b2_x`. (`s_gap` is a *fraction*
in this data, so its coefficient needs ÷100 to reach `b3_x` units.)

Four cyclical foreign-demand candidates, so the race is like-for-like:

| regressor | construction | class |
|---|---|---|
| `yhat_us` | incumbent, estimation panel | level gap, pp |
| `cn_gap` | 100×HP(1600) cycle of log China IP-yoy index — **identical** to `estimate_pcom_world_demand.m:41-47` | level gap, pp |
| `dln_wdr` | 100×(demeaned `dln_wdr_obs`), `data/wdr_observable_q.csv` | growth, %/q |
| `wdr_gap` | HP(1600) cycle of `ln_wdr_obs_x100` — the level-gap analogue of `yhat_us` | level gap, pp |

Samples: `cn_gap` is available **1999Q1–2023Q4 only** (FRED `CHNPRINTO01IXPYM`,
OECD-MEI, discontinued). `wdr` is usable 1994Q2–2026Q1. `x_vol` ends 2025Q4.
Panel B holds every spec on the identical 99-row China-common sample.

## 2. Baseline replicates

`S0`, 1993Q3–2025Q4, N=130: `b0_x = +0.3740` (t −4.68), `b1_x = +0.0992` (t +1.10),
`yhat_us` contemp `+0.3351` (t +1.62, HAC +1.39), R²=0.2005 [stated].
Against `results_exports.txt` (N=126): 0.3749 / 0.0979 / 0.3267, R²=0.2008. The
small drift is the four extra panel quarters. The baseline is the house baseline.

## 3. `cn_gap` — reject, and not close

| panel | spec | coef | t | HAC t | F vs S0 (5% crit) | ΔR² |
|---|---|---|---|---|---|---|
| B (common, N=99) | `+ cn_gap` | +0.0990 | **+0.82** | +1.03 | 0.67 (3.84) | +0.006 |
| B | `+ cn_gap(-1)` | +0.0271 | +0.20 | +0.12 | 0.04 (3.84) | +0.000 |
| D (pre-COVID, N=83) | `+ cn_gap` | +0.2003 | **+1.22** | +1.19 | 1.50 (3.84) | +0.014 |
| E (measured-`ln_wdr` EC, N=100) | `+ cn_gap` | +0.1390 | +1.11 | +1.12 | 1.23 (3.84) | +0.012 |
| R5 (+ COVID dummy, N=100) | `+ cn_gap` | +0.0946 | +0.83 | +1.04 | — | — |
| B | **SWAP** `cn_gap` for `yhat_us` | +0.0845 / +0.0917 | +0.69 / +0.76 | — | — | R² **falls** 0.2174→0.1928 |

The sign is right (+) in every single specification, and the magnitude is stable
(0.08–0.20), but **the largest t-statistic anywhere in the design is +1.22**
(pre-COVID, classical). Replacing `yhat_us` with `cn_gap` *lowers* fit. Joint with
`dln_wdr` (S6): F(2,89) = 0.40. Robust to the EC form: swapping the HP-cycle proxy
for a measured-`ln_wdr` error-correction term (Panel E) does not rescue it, so this
is not EC-proxy misspecification hiding the signal.

**Adopt-only-if-significant ⇒ reject `b_cn_x`.**

Two further reasons not to force it, beyond the t-statistic:

1. **The series is dead.** `CHNPRINTO01IXPYM` was discontinued at 2023Q4
   (`data/fred_china_ip_yoy.csv` ends 2023-11; header of
   `estimate_pcom_world_demand.m:8` records the discontinuation). `cn_gap`'s current
   home — `dln_pcom` (`au_pac.mod:3126`) — already carries that exposure. Putting a
   *second* live loading on a series that cannot be updated raises the cost of the
   eventual replacement without buying fit.
2. **It would partly double-count.** AU exports to China are resource-dominated, and
   AUSPAC's resource exports are **supply**-determined: `dln_x_res = eta_xm*(dln_Q_m
   - g_qm) + b_xres*s_gap - chi_xdd*...` (`au_pac.mod:3009`, `eta_xm = 1`). A China
   *demand* leg on the composite `dln_x` would load on the same shipments the mining
   VA chain already delivers. The insignificance is consistent with that structure,
   not merely a power failure.

## 4. Measured world demand — one spec clears 5%, and it is one quarter

`dln_wdr` contemporaneous and `wdr_gap` both fail everywhere:

| panel | regressor | coef | t | HAC t | F vs S0 |
|---|---|---|---|---|---|
| B (N=99) | `dln_wdr` | +0.0595 | +0.57 | +0.60 | 0.32 |
| C (N=126) | `dln_wdr` | +0.0668 | +0.66 | +0.74 | 0.43 |
| B | `wdr_gap` | +0.0213 | +0.25 | +0.21 | 0.06 |
| C | `wdr_gap` | +0.1207 | +1.78 | +1.52 | 3.17 (crit 3.84) |
| D (pre-COVID) | `wdr_gap` | +0.0606 | +0.74 | +0.82 | 0.54 |

The single spec that clears 5% anywhere is **`dln_wdr(-1)` on Panel B**:
`+0.1941`, t = **+2.12**, HAC t = +1.97, F(1,90) = **4.49** > 3.84, ΔR² = +0.037.
That result does not survive contact with the sample:

- Full `wdr` sample (1994Q3–2025Q4, N=126): +0.1561, t +1.74, F = 3.02 — **below** 3.84.
- **Truncated at 2019Q4 (N=102): +0.0271, t = +0.28.** The leg vanishes.
- **Leave-one-quarter-out on the full sample: dropping 2020Q3 alone takes
  t from +1.74 to +0.56.** Dropping 2020Q2 takes it to +1.21. No other quarter
  moves it by more than 0.15.

So `dln_wdr(-1)` is the 2020Q3 world-trade rebound, not a transmission coefficient.
(The COVID-dummy spec R2 keeps t = +1.83 only because a flat 2020Q1–2021Q2 level
dummy cannot absorb a single-quarter rebound spike; the truncated sample R3 and the
leave-one-out are the clean tests, and they agree.) **Reject.**

**Complementarity: also no.** `S6` (`cn_gap` *and* `dln_wdr` alongside `yhat_us`) gives
F(2,89) = 0.40 on Panel B and F(2,73) = 0.78 pre-COVID. Neither adds to the other.

Why the measured series does not help here, despite the strong phase-0 case for it
[inferred]: on the common sample `corr(cn_gap, dln_wdr) = +0.517` and
`corr(yhat_us, wdr_gap) = +0.547`, but `dln_x` itself has AR(1) = −0.014 and std
2.35 %/q against `dln_wdr` std 2.82 — quarterly AU export volume is close to noise
around the EC term, and no cyclical foreign-demand measure at any of these
constructions gets purchase on it. This is a statement about the **short-run** leg
only. It is **not** evidence against the phase-0 F1 finding, whose claim is about
measuring the `ln_wdr` **level** that the export EC target anchors to
(`ln_x_eq`, `au_pac.mod:2937`) — Panel E in fact shows the measured `ln_wdr` entering
that EC with the right sign (`ln_wdr(-1)` +0.0450, t +1.81 in E2), which is the
adoption path the memo actually proposes.

## 5. Finding not in the brief: `b2_x = 0.0220` is an orphan

`b2_x` traces to commit `b4aed463` ("Phase L2 — replace calibrated coefficients with
AU OLS estimates"), which set `b0_x = 0.2990`, `b1_x = 0.8673`, `b2_x = 0.0220`,
`b3_x = -0.3610` from an estimation chain with N=103, R²=0.73 [stated, `git show`].
On 2026-07-03 `b0_x` and `b1_x` were re-transcribed to the current chain — the mod
comments say so explicitly: `b0_x = 0.3749 // ... re-transcribed 2026-07-03, current
chain; was 0.3632` and `b1_x = 0.0979 // ... was 0.0923` (`au_pac.mod:1342-1343`).
**`b2_x` was not.** Its comment carries no re-transcription note, and `git log -S`
confirms the literal `0.0220` has never been rewritten.

The current-chain value of the same coefficient, from the same artefact that supplied
its two siblings, is **0.3267** (`results_exports.txt` line 20); on the longer panel
it re-estimates to **0.3351** (t +1.62, HAC +1.39). The model therefore carries a
`b2_x` roughly **15× below** its own estimation chain. The units mapping is
dimensionless (§1), so this is a genuine value discrepancy, not a class confusion.

It is *insignificant either way*, so no doctrine rule forces the change — this is a
transcription-consistency question, and I flag it rather than recommend it, because
raising `b2_x` 15× is a live IRF change (`yhat_us` is a belief-companion state) that
belongs to whoever owns the export block, not to this leg's adjudication.

## 6. Scope and limits

- `[assumed-absent]` No resource/non-resource export-volume split was tested. The only
  candidate in-repo is `data/abs_bop_goods_exports_cvm.csv`, which
  `DATA_DICTIONARY.md:192` records as **Original (not SA)**, zero consumers, and "a
  latent Trend/Original-vs-SA landmine if ever wired in". Wiring it in to chase a
  China leg on goods exports alone would have violated the data-type discipline, so
  the composite-`dln_x` rejection is not decomposed by export type.
- The EC proxy is the house HP(1600) cycle, not the model's actual `x_gap`
  (`ln_x_eq - ln_x_level`, `au_pac.mod:2937-2940`), which would need `ln_QN_m` and
  `ln_Q_ag` reconstructed. Panel E's measured-`ln_wdr` EC is the robustness check
  against that choice, and the leg verdicts are identical under both.
- No gate, repin, or Dynare compile was run; `dynare/` was read-only. Tree is left
  dirty and uncommitted.

## Files

- `estimate_export_worlddemand_legs.m` → `results_export_worlddemand_legs.{txt,mat}`
  (Panels A–E, 10 specs, classical + Newey-West t)
- `robust_wdr_lag_leg.m` → `results_wdr_lag_covid_robustness.txt`
  (COVID isolation R1–R5 + leave-one-quarter-out)

---

## WRITEBACK RECOMMENDATION

| # | parameter | current value | estimated value | t (classical / HAC) | recommendation |
|---|---|---|---|---|---|
| 1 | **`b_cn_x`** (new `cn_gap` leg in `dln_x`) | — (does not exist) | +0.0990 | **+0.82 / +1.03** (max anywhere +1.22, pre-COVID) | **REJECT** — adopt-only-if-significant. Fails on every sample, every EC form, and both lags; F(1,90)=0.67 vs 3.84. Swapping it in for `yhat_us` *lowers* R². Two structural reasons reinforce: the source series is discontinued at 2023Q4, and a China demand leg would partly double-count the supply-determined `dln_x_res` chain (`eta_xm=1`). **Do not create the parameter.** |
| 2 | **`b_wdr_x`** (measured `dln_wdr` leg in `dln_x`) | — (does not exist) | +0.0595 contemp / +0.1941 at lag 1 | +0.57 / +2.12 | **REJECT** — the only 5%-clearing spec (`dln_wdr(-1)`, Panel B) is a single-quarter artefact: t collapses to +0.28 when the sample stops at 2019Q4, and dropping 2020Q3 alone takes t from +1.74 to +0.56. `wdr_gap` peaks at t +1.78 (F 3.17 < 3.84). **Do not create the parameter.** |
| 3 | `b2_x` (incumbent `yhat_us` leg) | **0.0220** (`au_pac.mod:1344`) | **0.3351** (0.3267 in `results_exports.txt`) | +1.62 / +1.39 | **FLAG, do not auto-adopt.** Insignificant, so no doctrine rule compels a change — but the live value is an orphan from the superseded Phase-L2 chain (`b4aed463`), while its siblings `b0_x`/`b1_x` were re-transcribed to the current chain on 2026-07-03 and `b2_x` was left behind. A 15× correction is a live IRF change on a belief-companion state; **orchestrator's call**, and it belongs with the export block, not with this leg. |
| 4 | `b0_x`, `b1_x` | 0.3749 / 0.0979 | 0.3740 / 0.0992 | −4.68 / +1.10 | **NO CHANGE.** Replication confirms the live values on the longer panel (drift is 4 extra quarters). Reported only as evidence the baseline is the house baseline. |

**Net: nothing to write back.** The trade F1 deferred leg is closed negative — neither
`cn_gap` nor measured world-demand growth earns a place in the export short-run
equation. Item 3 is a pre-existing transcription defect surfaced in passing, not a
product of this estimation.
