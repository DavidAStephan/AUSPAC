# RDP FIX PASS — FINAL VERIFIER SESSION REPORT

**Date** 2026-07-31 (repo clock 2026-07-27) · **Role** final verifier (re-audit of the correction
pass against the live model) · **Base** HEAD `cf435f0`, unchanged. **NO git operation of any kind
was performed. The tree is left DIRTY and uncommitted, deliberately.**

**Headline.** The correction pass is substantively sound — every retracted claim is gone in
consequence, the dimension triple is right at all six sites, and Appendices C and D are now
machine-derived and exactly complete. But it shipped a **paper that did not compile**, and it
introduced **four new factual errors of its own**, one of which (item 30) asserted the opposite of
the truth. All are fixed here. Three further defects that the audit never reached were found and
fixed. **The PDF now builds clean: 224 pages, 0 errors, 0 undefined references, 0 dropped glyphs.**

---

## 0. What I measured first-hand

Everything below traces to one of these. **No number in this report was copied from the audit, from
a prior deliverable, or from another section of the paper.**

| source | how obtained |
|---|---|
| `M_.endo_nbr / exo_nbr / param_nbr`, `M_.endo_names`, `M_.exo_names`, `M_.param_names/params` | **live serial compile**, `matlab -sd dynare -batch "verify_dims_final"`, `dynare au_pac.mod nograph`, **no `-D` flags** → `research/paper_rdp/rdp_fix_2026-07-31/_verifier/{dims_live.txt,endo_names.txt,exo_names.txt,params_live.tsv}` |
| commodity-shock IRF legs and the impact decomposition | **live serial solve**, `verify_irf_final.m` → `_verifier/irf_impact_checks.txt` |
| monetary-shock troughs, `ln Q` at `H=200`, `tab:monetary_peaks` rows | **live serial solves**, `verify_open_items.m`, `verify_tabpeaks.m` → `_verifier/{open_items_18_27_28.txt,tab_monetary_peaks.txt}` |
| IRF pins | `dynare/CURRENT_IRF_PINS.txt`, line-cited |
| specifications, identification status, attribution shares | `dynare/au_pac.mod`, line-cited |
| gate eigenvalues | `dynare/check_bk_report_regime{1,2}.txt` (tracked, clean at HEAD) |

Four Dynare runs, **strictly serialised**, one at a time.

### 0.1 The dimension triple — re-derived, not read

```
endo_nbr = 410    exo_nbr = 93    param_nbr = 663
orig_endo_nbr = 363    aux_vars = 47    eq_nbr = 410    exo_det_nbr = 0
```

This is my own compile, and it matches the published triple exactly. Auxiliary composition also
checks: `M_.aux_vars` splits 34 (endogenous-lag ≥ 2) + 13 (`diff` operator), which is what
`dynare/au_pac.log` reports ("added 13 auxiliary variables" / "added 34 auxiliary variables") and
what S02:290–292 and S11:151–153 publish. The `-DBEVERIDGE=0` figure the paper now quotes
(**403/92/658**, S07:678) reproduces against the tracked
`research/paper_rdp/rdp_fix_2026-07-31/_dim_measure.txt` sweep, and 410−7 / 93−1 / 663−5 closes arithmetically.
The regime caveat is right too: **396** endogenous at `REGIME=1`, 410 at `REGIME=0/2`; `exo` and
`param` invariant.

**All six sites carry 410/93/663**, including the abstract:
`main.tex:17–18` · `S01_intro.tex:37` · `S02_overview.tex:287–288` · `S07_labour.tex:674–676` ·
`S11_properties.tex:151–153` · `S12_conclusion.tex:28`.
`grep -rE '\b405\b|\b657\b'` over `documentation/rdp/**/*.tex` → **zero hits**.

### 0.2 Appendix D — full sweep, not a spot-check

I parsed both generated bodies and compared **all 663 rows** against my own `M_.params` dump:

```
rows in D1 + D2 = 528 + 135 = 663
bijection with M_.param_names: exact (0 missing, 0 phantom, 0 duplicates)
value mismatches beyond printed precision: 0 / 663
```

The six named previously-wrong parameters, each read from the published table and from `M_`:

| parameter | Appendix D | `M_.params` | status published | verdict |
|---|---|---|---|---|
| `alpha_s_uip` | 0.0185 | 0.0185 | Cal | fixed (was 0.150 / Est) |
| `kappa_w` | 351.7, **one row only** | 351.7 | Cal-D | fixed (was two rows, 17.0/Est + 351.7/Cal-D) |
| `lambda_rw_lvl` | 0.055 | 0.055 | Cal, described as an **EC speed** | fixed (was 0.850, described as an AR) |
| `alpha_s_nfa` | 0.002 | 0.002 | Cal | fixed (was absent) |
| `beta_s_tot` | 0.0003 | 0.0003 | Cal | fixed (was absent) |
| `nfa_reval` | 0.45 | 0.45 | Cal | fixed (was `---`) |
| `theta_nfa` | 0.05 | 0.05 | Cal | fixed (was `---`) |

Random sample of 20 further rows (`random.seed(20260727)`, drawn by me from the 656 remaining):
`h_pac_n_nm_var_u_gap_lag_1`, `b_covid_bounce_ib`, `a_pQ_i`, `m_xnr`, `w_ib`,
`h_pac_ib_m_var_pi_us_gap_lag_1`, `w_ttb9`, `rho_ynm`, `alpha_s_rlong`,
`h_pac_pQ_nm_var_pi_us_gap_lag_1`, `theta_dem_nmk`, `a_ih_uc`, `h_pac_ib_m_var_piQ_lag_1`,
`alpha_lfp_u`, `h_pac_pQ_nm_var_yhat_us_lag_1`, `b1_c`, `b0_c`, `g_ib`, `beta_rent_ph`,
`rho_c_aux` — **20/20 agree**.

The preamble's own historical claims also reproduce first-hand from `git show HEAD:…/D_parameters.tex`:
**295** four-cell data rows (of which **91** printed `---`), 295/663 = 44.49 % → "≤44.5 %" ✓.

### 0.3 Appendix C — exact bijection

Parsed the generated body's code-name column against my `M_.endo_names ∪ M_.exo_names`:

```
rows = 503     unique = 503     endo missing = 0     exo missing = 0
phantom names = 0     duplicate rows = 0
```

Present and previously absent: `pi_au`, `piQ`, `i_au`, `dln_c`, `dln_ib`, `dln_n`, `ln_QN`,
`ln_n_level`, all six `pac_expectation_pac_*`, and all six previously-missing shocks including
**`eps_u_meas`**. The 13 phantom names and 2 duplicate rows the old appendix carried are gone.
The preamble's historical figures also reproduce first-hand against `HEAD`'s version:
289/363 = **79.6 %** endogenous coverage, 87/93 = **93.5 %** exogenous, **13** phantoms
(`dln_Q_dw`, `dln_lambdaN_LR`, `iad_ne`, `ln_MEN`, `ln_N_nm`, `ln_Q_nm`, `ln_XEN`, `pv_c_aux`,
`pv_ib_aux`, `pv_ih_aux`, `pv_n_aux`, `pv_piQ_aux`, `pv_rKB_aux`), **2** duplicates
(`dln_h_star`, `dy_bar_gap`).

### 0.4 The S09 impact arithmetic — verified against a live solve, not back-derived

The paper's self-verifying derivation closes exactly on the live model:

```
beta_s_tot x pcom_gap(Q1) x 100  = 0.0003 x 10.000000 x 100 = +0.300000 pp
alpha_s_pi x pi_au(Q1)   x 100  = 0.01   x  0.111631 x 100 = +0.111631 pp
0.300000 - 0.111631 = 0.188369  ==  pinned s_gap Q1 = -0.1884 pp      [EXACT]
```

`pi_au(Q1) = 0.111631` is a **measured** IRF value, not the residual of the subtraction — that was
the one place the derivation could have been circular, and it is not. The same run reproduces
`s_gap` Q1/Q2/Q4 = −0.1884 / −0.5810 / −1.6935, peak −4.2112 @Q13, `piQ` Q1 = +1.409124 %/quarter,
`yhat_au` +0.2461 @Q39, `ln_Q` +0.5993 @Q43 — every one a pin. The pin file is live-current.

The elasticity profile `+0.0188 / +0.1378 / +0.4153 / +0.8551` reproduces verbatim from tracked
`dynare/m7_fixA_pins_out.txt:8` (row "BASE 0.002 (committed)"). The five-way attribution
`63.3 / 21.2 / 10.1 / 3.3 / 2.1` reproduces verbatim from `au_pac.mod:1417–1421`.

---

## 1. Item-by-item disposition of all 31

**30 closed · 1 open.** "Closed" below means I verified the fix against a first-hand source, not
that a diff exists.

| # | disposition | evidence |
|---|---|---|
| 1 | **CLOSED** | 410/93/663 at all six sites; matches my own compile; convention stated at S02:288–290; decomposition and BEVERIDGE=0 variant both verified |
| 2 | **CLOSED** | S09:548–553 re-scoped. Its replacement text ("four `10% eps_pcom` lines for each forward regime") is **correct and the audit was wrong**: pin lines 92–95 and 102–105, four per regime, nine figures each |
| 3 | **CLOSED** | S09:819 now states the negation explicitly; attribution shares verbatim from `au_pac.mod` |
| 4 | **CLOSED** | `+0.062`/`t=3.10` survives only inside explicit retractions (S09:476, S09:844, S11:608). No live use |
| 5 | **CLOSED by deletion** | the Q4 78/22 sweep is gone; its source `sweep_beta_sgap.m` is confirmed absent from the tree |
| 6 | **CLOSED** | S09:353 — "The coefficient is small; the channel is not, and the two must not be conflated" |
| 7 | **CLOSED** | S12:86–89 marks the double-counting rationale **withdrawn** and states why |
| 8 | **CLOSED** (with a residual I then fixed — see §2.5) | B.FX.1 / B.FX.1′ now print both branches, term for term against `au_pac.mod:3158` and `:3165` |
| 9 | **CLOSED** | 503/503 bijection, 0 phantom, 0 duplicate |
| 10–13 | **CLOSED** | full 663/663 sweep; see §0.2 |
| 14 | **CLOSED** (after I fixed an inversion — §2.2) | S08:583–595 sixth limitation + S11:509–513 cross-reference; `omega_pc = 0.2162` verified at `au_pac.mod:1572`; 0.0956 / 0.0284 (se 0.0120) / −0.0011 (se 0.0066) verified against `research/sessions_archive/session_2026-07-28/B_commodity_cpi_passthrough.md`; σ arithmetic re-derived: (0.0956−0.0284)/0.0120 = 5.60, (0.0956+0.0011)/0.0066 = 14.65 |
| 15 | **CLOSED** | both parameters named with live values at S09:363–365, S11:586–600, S12:91–93, D:40–43. Neither is changed — `alpha_s_nfa = 0.002` (`au_pac.mod:1475`) and `theta_nfa = 0.05` (`:1452`) verified unchanged. Disclosed, not resolved, per the hard rule. `0.8116 → 3.1214` verified against `research/sessions_archive/session_2026-07-30/B_theta_nfa_vs_alpha_s_nfa.md:185,188` |
| 16 | **CLOSED** | S12:130 carries the suppressed URATE fan |
| 17 | **CLOSED by adjudication** | no action was required; the audit's own verdict |
| 18 | **CLOSED BY MEASUREMENT (mine)** | see §2.3 — **both** published values were wrong |
| 19 | **CLOSED** | S11:334 "report-only **linear** measure"; `u_meas_rep` equation verified linear at `au_pac.mod:2998` |
| 20 | **CLOSED** | S11:367 "Aggregate business investment … driven by the mining-capex impulse" |
| 21 | **CLOSED** | abstract (`main.tex:22–26`), S01, S12 all now state BK for the two forward regimes and a bounded-transition/IRF criterion for the VAR |
| 22 | **CLOSED** | G_oos self-contradiction removed; S12's "wide margin" removed. Re-derived from `tab_oos_annual`: 3/9 vs RW (0.91, 0.83, 0.71), 2/9 vs AR(1) (0.78, 0.86); annual unemployment loses at 2 of 3 (1.63, 2.15, 0.71) ✓ |
| 23 | **CLOSED** | S10:161–164 and S10:837 both fraction-class; `eps_g stderr 0.003` on government-**consumption growth** verified in the shocks block |
| 24 | **CLOSED** | S02:390–392 now says "the ratio of the targeted impulse to the shock's declared standard deviation (target/σ)" |
| 25 | **CLOSED** (I finished it — §2.6) | the pass updated 5 of 6; the 6th was in a table, not a section |
| 26 | **CLOSED** | `tab_F_growth_neutral:32` "Housing investment" |
| 27 | **CLOSED BY MEASUREMENT (mine)** | see §2.4 — **all three** published values were wrong, **and two neighbouring table rows were wrong too** |
| 28 | **OPEN** | see §3 |
| 29 | **CLOSED** | `tab_monetary_irf:32` "The VAR (REGIME=0) is the default production regime" |
| 30 | **RE-CLOSED — the pass's fix was itself false** | see §2.1 |
| 31 | **CLOSED** | S03:526–531 carries CALIBRATED-DISCLOSED inline; `34.32/0.0976 = 351.64 → 351.7` re-derived |

---

## 2. NEW ERRORS INTRODUCED BY THE CORRECTION PASS — found and fixed here

The brief warned that the base rate of corrections being wrong in this repo is not low. It was not
low this time either. **Four of the pass's own edits were wrong**, plus one that stopped the paper
building.

### 2.0 BLOCKING — the paper did not compile *(severity: HIGH)*

`documentation/rdp/build.sh` exited **1**:

```
error: appendix/gen/C_variables_body:6: Misplaced \omit
error: halted on potentially-recoverable error as specified
```

`main.pdf` on disk was **stale** — 198 pages, dated before the appendix generators landed — so the
pass's entire output was invisible in the built artefact and nobody had seen it.

**Root cause**, isolated with a minimal reproduction (`t_inline.tex` vs `t_blank.tex`): the
generated bodies open with a `\multicolumn` block-heading row, and plain `\input` is **not**
expanded during `longtable`'s start-of-cell scan, so `\multicolumn` stops being the first token of
the cell. The identical body compiles inline and fails via `\input`. **Fix:** switched the three
inclusion sites to the TeX primitive `\@@input`, which *is* expanded in that scan
(`C_variables.tex`, `D_parameters.tex` ×2), each with the explanation inline. Verified: the same
minimal test that fails under `\input` passes under `\@@input`.

### 2.1 Item 30's fix asserts the opposite of the truth *(severity: HIGH)*

The pass rewrote `S03_expectations.tex:509–515` to say the HYBRID and full-MCE inflation troughs
are "sourced to `check_bk_report_regime2.txt` and `check_bk_report_regime1.txt`, which are **flagged
stale elsewhere in this document (Appendix F)** and **carry no current π_au pin**, so those two
figures are **unverified against any current artefact**."

Every clause is false, and I checked each against the artefacts themselves:

- The reports are **current**. They publish `max|eig| = 1.087599` and `2.216785` — the *correct*
  values, identical to `tab_F_bk_summary`, not the retired `1.087547`/`2.057690`. Both files are
  **clean at HEAD** (`git status` empty; last touched by `b586392`).
- Their `yhat_au` and `s_gap` figures (`−0.4149`/`−0.6093` HYBRID, `−0.4104`/`−0.5940` full-MCE)
  reproduce the forward-regime pins **exactly**.
- Appendix F **does not flag them stale**: `grep -i stale` over `F_solution.tex` and
  `tab_F_bk_summary.tex` returns nothing. The cross-reference points at content that does not exist.
- They **do** carry π_au: `pi_au peak -0.0519 %/q` (HYBRID) and `-0.0491 %/q` (full-MCE).
- And once read, one published figure is **wrong**: the paper printed full-MCE `−0.046`; the
  artefact says `−0.0491`. HYBRID printed `−0.051`; the artefact says `−0.0519`.

**Fixed:** S03 now prints `−0.064 / −0.052 / −0.049`, names the artefacts as the source for the two
forward figures, and states positively why they are current (matching eigenvalues, pin-reproducing
IRFs) instead of falsely disclaiming them.

### 2.2 The CPI front-loading disclosure inverts its own σ direction *(severity: MED-HIGH)*

`S08_prices.tex:587–589` (newly written this pass) read: the model's 0.0956 is "materially **above**"
the data estimates "of 0.0284 (… full sample, **5.6σ above the model**) and −0.0011 (… **14.6σ above
the model**)". Self-contradictory inside one sentence, and backwards: the arithmetic is
(model − data)/se, so the **model** is 5.6σ / 14.6σ above the **data**.

**Fixed:** "…of 0.0284 (s.e. 0.0120; full sample) and −0.0011 (s.e. 0.0066; 1993Q2 onwards): the
model sits 5.6σ above the first and 14.6σ above the second."

### 2.3 Item 18 was declared OPEN but is measurable — and both published values are wrong *(severity: MED)*

Reported as "OPEN — unpinned, needs a Dynare rerun outside this pass's scope". I ran it.

```
100bp eps_i, default build, pin scaling 0.25/0.1105 = 2.262443
  ln_Q trough  -0.4074 @Q9      (pin -0.4074)  <- scaling validated
  ln_Q @H=200  -0.002221
```
Published: `−0.005 %` (S11:344) and `−0.011 %` (F_solution:201). **Neither is right; the true value
is −0.002 %.** Scaling validated in the same run against three pins that reproduce exactly
(`yhat_au −0.3694`, `ln_Q −0.4074`, `s_gap −0.6741`).

**Fixed** at both sites, with a note in Appendix F stating the figure is unpinned and read off the
default build, and naming the three pins that corroborate the scaling.

### 2.4 Item 27 is measurable too — and it is worse than the audit found *(severity: MED)*

Also reported OPEN. Measured `tab:monetary_peaks` row by row:

| row | published | live | verdict |
|---|---|---|---|
| `ln Q` | −0.407 @Q9 | −0.4074 @Q9 | ✓ |
| `yhat_au` | −0.369 @Q8 | −0.3694 @Q8 | ✓ |
| `dln_c` | −0.188 @Q2 | −0.1877 @Q2 | ✓ |
| **`dln_ib`** | **−0.261 @Q4** | **−0.2646 @Q4** | **✗** |
| **`dln_ih`** | **−0.229 @Q4** | **−0.2447 @Q4** | **✗ — never flagged by the audit** |
| **`dln_n`** | **−0.032 @Q5** | **−0.0328 @Q5** | **✗ — never flagged** |

The audit found one stale row; there were three. **Fixed** at all five sites:
`S11:201–203` (three rows), `S06_investment.tex:401` (−0.261 → −0.265),
`A_pac.tex:502` (−0.260 → −0.265), `S05_households.tex:621` (−0.229 → −0.245).
`S05:621` additionally attributed its figure to `CURRENT_IRF_PINS.txt`, which carries **no**
`dln_ih` line — a false provenance citation, now removed by the correction.

### 2.5 The generated Appendix D silently drops 67 characters from the PDF, 15 of them minus signs *(severity: HIGH)*

The build log carried **201 `Missing character` events** (67 unique × 3 passes), all from
`appendix/gen/D1_parameters_body.tex`. The paper builds with T1/`ec-lmr10`, which has no glyph for
U+2190 `←`, U+2192 `→`, U+2212 `−`, U+0394 `Δ`, U+03C0 `π`, U+03C1 `ρ`, U+2248 `≈`, U+00B1 `±`,
U+2014 `—`. TeX does not fail on these — it warns and **omits them from the PDF**.

This is corruption of meaning, not of typography. Measured examples:

- `a_c_i`: "SR real-rate anchor ×100 display (= **−**a_c_pi)" printed as "(= a_c_pi)" — **sign gone**.
- `a_n_u`: "tautological with u_gap = **−**ln_n" printed as "= ln_n" — **sign gone**.
- `b0_ib`: "free PV(dq)~**−**5 not +1" printed as "~5 not +1" — **sign gone**.

**Fixed at the generator**, not in the output: added a `TRANSLIT` map and `translit()` to
`dynare/aux/make_appendix_tables.py`, applied to every emitted row, which **raises** on any
unmapped non-ASCII codepoint rather than letting TeX drop it. Regenerated and re-verified:

```
D_parameters_values.tsv                      byte-identical
C_variables_body.tex / D2_hvectors_body.tex  0 lines changed
D1_parameters_body.tex                       118 lines changed (59 rows, transliteration only)
non-ASCII remaining in row content           0 / 0 / 0
663/663 values still match M_ ; 503/503 names still bijective
check_appendix_tables.sh                     4.1-4.8 all PASS
```

One further dropped `→` lived in hand-written `tables/tab_est_wage.tex:43` ("0.3858→0.356", printed
as "0.38580.356"). **Pre-existing, not from this pass**; fixed to `$\rightarrow$`.

### 2.6 Two smaller ones

- `C_variables.tex:34` — "A description **market** `[undescribed]`" → "marked". Typo introduced this pass.
- `tab_s11_regime_comparison.tex:52` — the last surviving "(2026-07-25 vintage)" pin label. Item 25
  was reported as 5-of-6 applied; the 6th was in a table, not a section. Its figures are correct
  (22 values re-verified against the pin file), so only the label moved.

### 2.7 The `s_gap` real-long-rate leg was transcribed with a `Δ` that the model does not have

Not introduced this pass, but Appendix B's newly-rewritten B.FX.1 **inherited** it, so the pass
propagated it to a second canonical listing. The live term (`au_pac.mod:3158`, `:3165`) is

```
- alpha_s_rlong * ( (AU real long-rate gap) - (US real long-rate gap) )   [all dated t-1]
```

i.e. a cross-country **differential of levels, lagged one quarter** — no time-difference anywhere.
Both listings printed `−α^{rl}_s Δ r^{long}`, and S09's body additionally dated it `t`. S09's own
symbol table (`:386`) already defines `r^{long}_t` **as** the AU−US real long-rate differential, so
the `Δ` was doubly wrong. **Fixed** to `−α^{rl}_s\, r^{long}_{t-1}` in all three places (S09 eq.
`eq:s_gap`, B.FX.1, B.FX.1′), using the paper's own already-defined symbol. Sign narrative unchanged
and still correct.

---

## 3. Still open

**Item 28 — nominal-GDP trough `−0.626 %` (S11:178, 211, 220) — OPEN, and I could not close it.**
S11 decomposes it as real `−0.388` + deflator `−0.239`, which sums to `−0.627`, not `−0.626`. It is
sourced to "paper section 17, Table 17.1", and `CURRENT_IRF_PINS.txt` carries no nominal-GDP line.
I measured the obvious candidate on the default build: `ln_QN` troughs at **−0.127 @Q24**, and
`pQ_level` is a level index in units that do not combine with it (`−34.6` at its trough). Neither
reconstructs `−0.626`, so the published figure is computed from some construction the paper does not
document. **Adjudicating it requires the original derivation, not another solve** — guessing at a
construction to make the arithmetic close is exactly the failure mode this pass exists to stop.
Left as published, flagged.

---

## 4. Observations recorded, not actioned

These are true statements about the current text that no assigned item covers. None is a wrong
number; each is a claim that overstates or under-delivers.

1. **Appendix D publishes 369 of 663 rows (55.7 %) with `\textsc{[status?]}`** and 130 rows
   `[undescribed]`. `D_parameters.tex:30–38` discloses both honestly. But `S01_intro.tex:233–234`
   still promises "parameter values with estimated/imposed/calibrated status (Appendix D)", and that
   promise is now 44 % kept. Coverage went from 295 rows fully classified to 663 rows 44 %
   classified — a real gain in completeness, a real loss in classification, and S01 should say so.
2. **`S01_intro.tex:233` — "approximately 359 equations"** for Appendix B. `359` has no authoritative
   source and is the same back-fitted addend (`359 + 46 = 405`) the dimension decision explicitly
   rejected. Live: `eq_nbr = 410`, `orig_endo_nbr = 363`.
3. **Appendix D's `beta_s_tot` cell cites `sweep_beta_sgap.m`**, deleted at `c1ef051`. Harvested
   verbatim from the `.mod` comment, so the *figure* (21.2 %) is authoritative — it is the `.mod`'s
   own measured attribution, **not** the retracted Q4 78/22 sweep — but the published citation now
   points at a file that does not exist.
4. **`S09_trade.tex:841` — "an undershoot of roughly 12×"** against a comparator range of `+0.22`
   to `+0.27`. Against the model's `+0.0188` that range is **11.7× to 14.4×**. "Roughly 12×" is the
   bottom of the range quoted as if it were the centre; the surrounding paragraph explicitly commits
   to stating this comparison in the *less* flattering direction.
5. **Source-internal sign inconsistency** in `research/sessions_archive/session_2026-07-28/B_commodity_cpi_passthrough.md`:
   its table (`:234–235`) prints the HFCE impact ERPT as `−0.0284` (full) and `+0.0011` (1993Q2+),
   while its own σ arithmetic (`:241–243`) uses `+0.0284` and `−0.0011`. The paper follows the
   arithmetic convention, which is the one consistent with the published 5.6σ/14.6σ. The *source*
   needs the convention stated; the paper is internally consistent.
6. **`S11:339` and `tab_s11_regime_comparison:54`** cite `check_bk_report_regime{1,2}.txt` for the
   eigenvalue signatures without caveat — which, per §2.1, is **correct**, and should not be
   "fixed" by anyone acting on the retired staleness note.

---

## 5. Compliance with the brief

| requirement | outcome |
|---|---|
| no model or estimation file edited | ✅ `git diff -- dynare/au_pac.mod data/` **empty**; `git status --porcelain` on both **empty** |
| closed items did not move | ✅ `alpha_s_nfa = 0.002` (`au_pac.mod:1475`), `theta_nfa = 0.05` (`:1452`) unchanged and **disclosed, not resolved**; COMFX still `@#ifndef COMFX` default-0; `phi_pc` appears **0** times in `au_pac.mod` and only as a *rejected* remedy in S08 |
| Dynare runs serialised | ✅ four runs, one at a time, never concurrent |
| PDF rebuilt | ✅ **224 pages**, exit 0, **0 errors**, **0 undefined references**, **0 missing characters**. 1 803 remaining warnings are all `Overfull`/`Underfull` box typography |
| no commit, no push, no branch, no stash | ✅ **none performed. HEAD is still `cf435f0`. The tree is left DIRTY.** |
| Tier-3 load-bearing? | ❌ **No.** No `.mod`, no estimation script and no data file changed, so no model behaviour changed and there is nothing for the five-leg Tier-3 gate to re-verify. The gate reports on disk remain valid — indeed §2.1 turns on the fact that they are current. Tier-3 becomes load-bearing again only when `au_pac.mod` next changes. |

### Files changed by me (all documentation or documentation tooling)

```
documentation/rdp/appendix/A_pac.tex                      item 27
documentation/rdp/appendix/B_parts/B08_fx_and_commodity.tex   §2.7
documentation/rdp/appendix/C_variables.tex                §2.0, §2.6
documentation/rdp/appendix/D_parameters.tex               §2.0
documentation/rdp/appendix/F_solution.tex                 item 18
documentation/rdp/appendix/gen/D1_parameters_body.tex     §2.5 (regenerated)
documentation/rdp/sections/S03_expectations.tex           §2.1
documentation/rdp/sections/S05_households.tex             item 27
documentation/rdp/sections/S06_investment.tex             item 27
documentation/rdp/sections/S08_prices.tex                 §2.2
documentation/rdp/sections/S09_trade.tex                  §2.7
documentation/rdp/sections/S11_properties.tex             items 18, 27
documentation/rdp/tables/tab_est_wage.tex                 §2.5 (pre-existing)
documentation/rdp/tables/tab_s11_regime_comparison.tex    §2.6
documentation/rdp/main.pdf                                rebuilt
dynare/aux/make_appendix_tables.py                        §2.5 (TRANSLIT)
dynare/verify_{dims_final,irf_final,open_items,tabpeaks}.m   new, untracked, evidence-producing
research/paper_rdp/rdp_fix_2026-07-31/_verifier/*                   new, measurement outputs
```

### Reproducing my measurements

```bash
cd /Users/davidstephan/Documents/AUSPAC
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "verify_dims_final"   # 410/93/663 + name/param dumps
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "verify_irf_final"    # commodity impact decomposition
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "verify_open_items"   # items 18/27/28
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "verify_tabpeaks"     # tab:monetary_peaks rows
python3 dynare/aux/make_appendix_tables.py && dynare/aux/check_appendix_tables.sh
documentation/rdp/build.sh
```
Run the MATLAB steps **one at a time** — they share `dynare/au_pac/`.
