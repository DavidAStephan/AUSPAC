# C4 — Mining-Capex Domestic-Content Spillover (Audit Finding 4)

2026-07-11. Branch `orchestator`. Implements Change Plan item C4 against `AUDIT_FINDINGS.md` Finding 4
("The flagship mining-capex spillover is netted to zero by architecture").

## 1. Confirming the finding

`au_pac.mod`'s `dln_Q_nm_dem` (non-mining-market demand aggregate, live — feeds `yhat_nm_resid` ->
`yhat_au` -> headline `ln_Q`) carried an investment leg of the form:

```
w_ib*m_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m)
```

i.e. mining investment growth (`dln_ib_m`, weighted by its flow share `w_ib_m`) is subtracted OUT of
total business-investment growth before the I-O routing coefficient `m_ib` is applied. The net effect:
mining capex's contribution to non-mining-market demand is *exactly* `w_ib*m_ib*(dln_ib_nm)`, i.e.
**zero** contribution from `dln_ib_m` itself. The parallel `iad`/`iad_e` (import-demand) blocks carry a
`+omega_m_imp*w_ib_m*dln_ib_m` leg (`omega_m_imp=0.174`, "import content of mining capex"), so only the
17.4% import leakage of a mining-capex move shows up anywhere in the model. This matches the audit
finding and an earlier internal note (`research/model_build/ll_production/COUPLING_RESCALE_DECISION_2026-06-11.md`): "Mining
investment demand nets to zero in every gap regardless of scale — by architecture." Confirmed as a real,
not straw-man, gap: no other equation routes mining capex's domestic content to non-mining suppliers.

## 2. Why there is no literal "mining-GFCF column" to extract

The audit's suggested next step was to "extract the mining-GFCF column from `io_tables_australia.xlsx`
via `build_io_bridge.m`." Checked directly: `data/io_tables_australia.xlsx` Table 2 (the ABS I-O
use table) has GFCF as **3 final-demand columns by product/type** (columns 120–122 in the MATLAB 1-based
indexing `build_io_bridge.m` uses), aggregated across **all investing industries combined**. The 115
industry columns in Table 2 are the *intermediate-use* axis (who buys each product as a running input),
not a capital-formation-by-purchasing-industry axis. None of Tables 1–39 in the workbook (checked the
`table` sheet's table-of-contents) carry a industry-by-capital-goods breakdown — that data (ABS 5625.0
Private New Capital Expenditure by industry) exists but is not in this workbook and does not cross-walk
to the 115-product classification without a separate data-acquisition exercise. **There is genuinely no
mining-specific GFCF-by-product cell to extract from this table**, confirmed by inspecting the sheet
structure directly (not assumed).

## 3. Construction used

Given (2), the wire reuses the model's own already-vetted I-O coefficients rather than inventing a new
mining-specific product-mix breakdown:

- `m_ib = 0.670678` — market-ex-agriculture VA content per $ of the **economy-wide** capital-goods
  bundle (`build_io_bridge.m`, Table 2 GFCF columns × Table 7 Leontief inverse × Table 2 `V1` row,
  restricted to the market-ex-ag/ex-nonmarket industry group). Already used for every other investment
  leg in `dln_Q_nm_dem` (housing, govt investment).
- `omega_m_imp = 0.174` — the model's existing, separately-sourced mining-specific import-content pin
  ("I-O investment import content ~0.16-0.18"; not itself a `build_io_bridge.m` output, cited in the
  original P3.5 comment at `dynare/au_pac.mod`).
- New parameter: `phi_mcapex_dom = (1 - omega_m_imp) * m_ib = 0.826 * 0.670678 = 0.553980`.

Interpretation: a dollar of mining capex growth is treated as an average-basket investment dollar
(`m_ib` routing, same as every other investment leg) **minus** its documented extra import leakage.
`phi_mcapex_dom < m_ib` by construction, so the domestic-content add-back at `dln_Q_nm_dem` is *strictly
smaller* than the `w_ib*m_ib*w_ib_m*dln_ib_m` subtraction it partially offsets — no double-counting, and
the `iad` import leg (`omega_m_imp*w_ib_m*dln_ib_m`) is untouched (mining capex still leaks to imports at
exactly 17.4%, as before).

**Cross-check performed and flagged, not acted on:** a fresh computation (following the exact
`build_io_bridge.m` logic) of the *economy-wide* aggregate-GFCF import+tax leakage — analogous to the
existing `leak_C=0.171851` (consumption) — gives `leak_I = 0.288660` (28.9%), i.e. *higher* than the
mining-specific `omega_m_imp=0.174` pin. This is counter-intuitive (mining capex, being LNG-module/
heavy-equipment-heavy, would naively be expected to have a *higher* import share than the economy-average
capital-goods basket, which is dominated by domestically-built construction). This tension is noted for
whoever owns the `omega_m_imp` pin's provenance to look at; it was **not** used to adjust
`phi_mcapex_dom` or `omega_m_imp` (no existing estimation pin was touched, per the task's invariant) — the
direction of the (1-omega_m_imp) discount is still conservative regardless.

## 4. Equation change

`dynare/au_pac.mod`, `dln_Q_nm_dem` block (`[blockname='',name='dln_Q_nm_dem']`):

```
dln_Q_nm_dem = w_c*m_c*(dln_c-g_c)
  + w_ib*m_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m)
  + w_ib*phi_mcapex_dom*w_ib_m*dln_ib_m         <-- NEW add-back term
  + w_ih*m_ih*(dln_ih-g_ih) + w_gc*m_g*(dln_g-g_g) + w_gi*m_ib*(dln_ig-g_g)
  + w_x*m_x*(dln_x-g_x) - theta_dem*yhat_nm_resid(-1) + w_qn_nm*g_qnm;
```

`dln_Q_nmk_dem` (the parallel non-market demand aggregate, `au_pac.mod:3162` in the pre-C4 line
numbering) was **deliberately left unchanged** — the audit's next-step language names `dln_Q_nm_dem`
specifically, the non-market VA content of investment (`n_ib=0.013219`) is ~50x smaller than `m_ib`, and
the flagship spillover story (mining capex -> construction/engineering services) is a market-sector
story, not a public-services one. Extending the same treatment there was judged out of scope / not
requested.

`phi_mcapex_dom` is gated by value: `=0` reproduces the pre-C4 equation bit-identically (verified, §6).
No `@#if` compile flag was added — this matches the repo's existing convention for optional single-value
channels (`dep_m=0`, `lambda_hyst=0`).

## 5. Evidence: is the contribution "visibly non-zero"?

### 5a. IRF (linearized T,R, REGIME=0/VAR, eps_pcom 10% commodity shock — same convention as `check_bk_var.m`'s non-monetary coverage)

| var | ON (phi=0.55398) peak | OFF (phi=0) peak | diff@Q1 | diff@Q4 | diff@Q8 | diff@Q20 |
|---|---|---|---|---|---|---|
| yhat_au | +0.2033% @Q36 | +0.2325% @Q38 | +0.013 | +0.125 | +0.142 | +0.058 |
| ln_Q_nm_dem | +0.2461% @Q41 | +0.3037% @Q41 | +0.013 | +0.116 | +0.150 | +0.057 |

The new channel adds a clear, positive, non-trivial short/medium-run boost (roughly half the peak IRF
magnitude by Q8); the very-long-run peak (Q36-41, dominated by the slow mining-*capacity* → export
channel, not the demand channel) is very slightly damped by general-equilibrium feedback through the
`theta_dem` error-correction and FX/`s_gap` channels — expected in a fully simultaneous system, not a
sign of a broken wire (all gate bands are still comfortably satisfied either way).

### 5b. Historical decomposition, 2003Q1–2012Q4, using ACTUAL ABS mining-investment data (the real test)

The repo's residual-replay/jump-off machinery (`forecast_histreplay.m`'s technique) forces only 10
aggregate observables and does not itself carry a commodity/mining-investment shock, so it cannot see the
real mining boom (checked directly: replayed `dln_ib_m` under that scheme has mean ≈ -0.55%, not a boom
signal — the replay is the wrong tool for this specific question). Instead, the direct, transparent
calculation was used: apply the model's `dln_Q_nm_dem` investment-leg formula to the **actual quarterly
mining GFCF series** (`data/mining_investment_quarterly_cvm.csv`, ABS chain-volume measure), which grew
**6.19x** from 2002Q4 to 2012Q4 — the real historical mining investment boom.

| | cumulative log-point contribution, 2003Q1–2012Q4 |
|---|---|
| domestic-content add-back (NEW, `w_ib*phi_mcapex_dom*w_ib_m*Σdln_ib_m`) | **+2.756%** |
| amount previously subtracted to zero (`w_ib*m_ib*w_ib_m*Σdln_ib_m`) | +3.337% |
| ratio (add-back / original subtraction) | 0.826 = `1-omega_m_imp`, exactly as designed |

Concentrated in the boom years: +0.96pp cumulative by end-2006, +1.93pp by end-2011, +2.76pp by
end-2012Q4. This is **visibly non-zero** — a persistent, multi-percentage-point cumulative level effect
on the non-mining-market demand aggregate over the decade, versus exactly zero under the pre-C4
architecture.

## 6. Decision

Per the Change Plan's decision rule: the contribution is clearly non-negligible (§5b). **The channel is
kept ON as the new default** (`phi_mcapex_dom = (1-omega_m_imp)*m_ib = 0.553980`, live). The
zero-multiplier design is *not* vindicated as scope.

## 7. Gate verification

All four gates were run before and after, and the `phi_mcapex_dom=0` OFF-state was verified to reproduce
the pristine pre-C4 baseline **exactly** (not just "close"):

| gate | before (pristine) | after (phi=0, OFF-test) | after (phi=0.55398, live default) |
|---|---|---|---|
| `check_bk` (HYBRID) | PASS, max\|eig\|=1.087546, eps_i yhat_au peak -0.3860%/-0.0079% | PASS, **identical** | PASS, **identical** (dln_ib_m~0 under eps_i) |
| `check_bk_var` (VAR) | PASS, eps_i yhat_au peak -0.3388%@Q7, eps_pcom yhat_au peak +0.232%@Q38 | PASS, **identical** | PASS, eps_pcom yhat_au peak +0.203%@Q36 (real, expected change); eps_i/eps_g/eps_q/eps_wdr **unchanged** |
| `check_identities` | PASS, (1)-(3) < 1e-8 (~8e-14), closure sums unchanged | PASS, **identical** | PASS, **identical** (1)-(3) — demand-routing change does not touch VA-sum=potential or GDP=ΣVAs |
| `check_moments` | yhat_au sim std 2.2196 (ratio 2.14), etc. | **identical** | yhat_au sim std 2.1693 (ratio 2.09) — small, expected shift, still O(1) |

GDP=ΣVAs additivity (`check_identities` items 1–3) is untouched: the new term reallocates *demand*
within the already-existing `dln_Q_nm_dem` aggregate at its already-existing weight `w_qn_nm`; it does
not add a new industry, change any `w_qn_*` weight, or touch the VA-sum identity.

## 8. Files changed

- `dynare/au_pac.mod` — new parameter `phi_mcapex_dom` (declaration + pin + comment); one new term in
  the `dln_Q_nm_dem` equation.
- `dynare/check_bk_report.txt`, `dynare/check_bk_var_report.txt`, `dynare/check_moments_report.txt` —
  regenerated (reflect the live phi_mcapex_dom≠0 state; also happen to correct the pre-existing
  REGIME=1-vs-REGIME=2 staleness in `check_bk_report.txt` flagged separately under audit Finding 5 / C5 —
  not introduced by this change).
- `research/blocks/investment/MCAPEX_SPILLOVER_C4_NOTE.md` — this note.

No estimation pins were changed. `data/build_io_bridge.m`, `data/io_bridge_coefficients.csv`,
`data/closure_shares.csv` are untouched (re-ran `build_io_bridge.m` once for cross-checking and confirmed
byte-identical deterministic regeneration).

## 9. Downstream impacts to flag for `fix-orchestrator`

- **`impl-estimation-identification` (belief-VAR / h-vector regen, C5):** `dln_Q_nm_dem` feeds
  `yhat_nm_resid` -> `yhat_au`, which is a PV-belief target elsewhere in the model (`pv_yh_aux` etc. under
  MCE/HYBRID regimes). The new term is small under historical shock realizations (dln_ib_m mean ≈ small
  as replayed) and both `check_bk` (HYBRID) and `check_bk_var` gates pass with current h-vectors, so no
  regen was forced. But if C5's h-vector regen pass runs regardless, this channel should be included
  going forward (belief targets built off `yhat_au`/`yhat_nm` implicitly now include the mining-capex
  domestic-content channel). Flag for C5, not done here per task scope.
- **`impl-validation-testing` (C6, industry-level backtest):** since C6 explicitly extends the backtest to
  2003–2012 + industry VA series, it should now see a live (not zeroed) mining-capex transmission channel
  into non-mining-market VA — this is the piece of machinery C6 will be testing against.
- **Paper:** the disclosure currently sits in a research memo (`COUPLING_RESCALE_DECISION_2026-06-11.md`);
  per the audit, the model's mining-capex treatment (previously zero-multiplier, now a live domestic-content
  spillover) should be documented in the paper body, not just research notes. Not done here (out of
  implementer scope — flagged for the paper pass).

## 10. Anything noticed but not fixed (out of scope for C4)

- `omega_m_imp=0.174` vs the freshly-computed aggregate-GFCF `leak_I=0.288660` tension (§3) — worth a
  dedicated look at `omega_m_imp`'s provenance, but that is an existing estimation/calibration pin;
  touching it was explicitly out of scope here.
- No cross-industry factor mobility was added (explicitly out of scope per the task).
- Only 1 of 5 industries has a true production function — unchanged, explicitly out of scope per the
  task (audit Finding 4's other two sub-findings; the task instructions restricted C4 to the
  demand-routing wire only).
- `dln_Q_nmk_dem` (non-market demand aggregate) still fully nets mining capex to zero — left unchanged
  deliberately (§4); if a future pass wants symmetry, the same construction
  (`n_ib`-scaled, `(1-omega_m_imp)*n_ib` analog) could be wired the same way, but the economic case is
  much weaker (public-services suppliers barely sell capital goods to mining) and this would be new scope.

## Addendum (change-reviewer note, 2026-07-11)

Why the wire nets out positive and does not double-count: `dln_ib` mechanically **contains**
`w_ib_m*dln_ib_m` via the aggregation identity `ln_ib_level = w_ib_nm*ln_ib_level_nm + w_ib_m*ln_ib_m_cyc`
(with `diff(ln_ib_m_cyc) == dln_ib_m` exactly). The pre-existing `-w_ib*m_ib*w_ib_m*dln_ib_m` subtraction
exactly cancels that embedded term (this is the "nets to zero by architecture" of audit Finding 4), so
after the C4 add-back the equation collapses to
`w_ib*m_ib*w_ib_nm*diff(ln_ib_level_nm) + w_ib*phi_mcapex_dom*w_ib_m*dln_ib_m` — a clean, unambiguously
non-negative mining-capex coefficient strictly below the gross `m_ib` routing. A reader who treats
`dln_ib` as independent of `dln_ib_m` will mis-sign the net effect; the identity above is the missing step.
