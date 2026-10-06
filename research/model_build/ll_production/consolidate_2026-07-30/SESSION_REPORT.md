# CONSOLIDATION SESSION REPORT — final verification pass

**Repo:** `/Users/davidstephan/Documents/AUSPAC` · **HEAD:** `66d4aed` (unchanged) · **Tree: DIRTY, left dirty.**
**Nothing was committed, stashed, pushed or branched. No branch was created. No repo scratch was deleted.**
**Verifier date stamp:** repo clock `2026-07-27` (session artifacts are labelled `2026-07-30`; the register
discloses this as *"Last updated: 2026-07-30 (repo clock 2026-07-27)"*).

Evidence discipline: `[stated]` = measured/read first-hand this pass · `[inferred]` = reasonable read ·
`[assumed-absent]` = flagged because nothing addresses it.

---

## 0. Headline

Seven of the eight assigned spot-checks **confirm**. The eighth surfaced a real defect. Two further
defects were found outside the assigned list, both by re-deriving a number rather than reading it.

| # | spot-check | verdict |
|---|---|---|
| 1 | `build_from_manual.m` divides by 4 | **CONFIRMED** `[stated]` |
| 2 | the new units assertion fires on `/16` | **CONFIRMED** — reproduced independently `[stated]` |
| 3 | `i_au` `check_moments` ratio back inside `[0.3, 3]` | **CONFIRMED** — 1.34 `[stated]` |
| 4 | cash-rate fan published only if it passes its band | **CONFIRMED** — passes, and is published `[stated]` |
| 5 | Leg E backlog recorded as MEASUREMENT CORRECTION, not a ratchet win | **CONFIRMED** in wording — **but the correction's own arithmetic was wrong (V-1)** |
| 6 | register: both comparators reject FIX-A's `0.200`; `theta_nfa` closed-by-omission | **CONFIRMED** `[stated]` |
| 7 | no closed item moved | **CONFIRMED** — all 15 re-grepped at value `[stated]` |
| 8 | `git diff dynare/au_pac.mod` is comment-only | **CONFIRMED** — mechanically, not by eye `[stated]` |

**Three defects found and fixed by this pass:**

- **V-1** — the provenance guard's own MEASUREMENT CORRECTION published **48 of 76**; measured **42 of 76**.
  48 is a real number *of a different population*. This is the eighth confidently-written number to fail on
  audit in a week, and the second time a *correction* carried a wrong figure.
- **V-2** — `dynare/CURRENT_IRF_PINS.txt` had its provenance label silently **regressed** by the gate run
  (`2026-07-27 comment retractions + inert COMFX estimate` → `2026-07-25`). Numbers were untouched. Restored;
  the file is now **byte-identical to HEAD**.
- **V-3** — the paper's *newly rewritten* HYBRID-headroom footnote (audit item B17, written this session) is
  itself wrong on both its denominator and its threshold: it names the wrong interval and states a failure
  threshold ~3.8× too lenient. Recomputed from the band's own definition and fixed, in the paper and in
  `check_bk.m`.

---

## 1. Spot-checks, in detail

### 1.1 `build_from_manual.m` — `/4`, and the guard fires on `/16`

`[stated]` `data/build_from_manual.m:24` reads `i_au_raw = M.au_cash_rate/4;`. `i_10y_raw` on the same
line-block (`:38`) reads `M.au_10y/4` and was never affected. `grep` confirms **no `/16` survives in any code
line** — the seven remaining occurrences of "16" are all inside the dated FIX comment, the guard comment, or
the assert message.

The guard sits at `:58–63`, **before** the `save` at `:64`, so a failure writes nothing.
`i_ss = 1.0491` is verbatim `dynare/au_pac.mod:1187` (checked; the comment's line citation is correct).

**Falsification, run independently** — a scratch script (`scratchpad/vfy_guard.m`) that re-implements the
builder's ten transforms and its HP(1600) filter from `data/manual_data_quarterly.csv`, touching neither the
builder nor the repo:

```
DIV= 4  nObs=132  i_au_mean=1.0065  |diff|=0.0426  guard(<0.6)=true
DIV=16  nObs=132  i_au_mean=0.2516  |diff|=0.7975  guard(<0.6)=false
DIV=4 demeaned i_au std = 0.4954
ON-DISK estimation_data.mat: i_au std=0.4954  n=132  fields=11
ON-DISK meta i_au_mean=1.0065
```

The guard **fires on `/16` and passes on `/4`**, at exactly the figures the forensics doc reports. The
on-disk `.mat` carries the `/4` series (sd `0.4954`, matching the freshly recomputed value to 4 dp) and
retains its 11th field (`u_meas_rep`), so the `build_u_meas_rep_observable.m` restore step landed. `[stated]`

**One stale line corrected by me:** the file header (`:6`) still advertised *"/4 & /16 rate scalings"*. There
is no `/16`. Corrected, with a dated note. `checkcode` clean (only pre-existing `datestr` deprecation notes).

### 1.2 `check_moments` — `i_au` back in band

`[stated]` `dynare/check_moments_report.txt:9`:

```
i_au          P(x1)       0.6639       0.4954     1.34   [i_au]
```

Data sd `0.4954` (was `0.1239`; pre-bug `0.5049`), sim/data ratio **1.34**, inside the report's own
`[0.3, 3]` expectation. The `0.4954` reproduces exactly from the raw CSV in my independent script above, so
this is not merely a copied cell.

### 1.3 Cash-rate fan — passes its band, and is published

`[stated]` `dynare/forecast_round.txt`:

- `:5` — `fan: per-variable c (CPI 0.4385, cash 0.7995, urate 1.1242)`
- `:97` — `[STOP-7] Cash rate  1.02  0.98  0.97  1.03  PASS` (target `[0.67, 1.50]`, h = 1/2/4/8)
- `:64–66` — the Cash-rate P90/P50/P10 rows **are printed** in Section (3).
- `:11–14` — the two suppressions are Real GDP growth (no CSV row) and URATE (ratio profile
  `[1.17 0.84 0.87 2.50]`, outside band), each with its reason.

**Disposition is correct**: the one fan that passes is the one that is published; the two that fail their
acceptance test are suppressed with their measured ratio profiles disclosed. `c_i` is a *live computation*
(`run_forecast.m:167`, median over h of `RMSE_oos / analytic sd`), not a hardcode, and its input CSV was
regenerated this session — so `1.1647 → 0.7995` is a consequence of the data fix, as claimed. `[inferred]`

### 1.4 Leg E — recorded as a measurement correction ✔, but its arithmetic was wrong ✘

The **framing** is correct and explicit. `dynare/aux/provenance_backlog.txt:9–21` carries a
`2026-07-30 MEASUREMENT CORRECTION (not a ratchet win)` block ending *"This is a RULER fix: the backlog did
not shrink, it was miscounted. Do not report 76→34 as remediation progress."* `[stated]` Guard re-run this
pass: `TAG_OK n_c` / `BACKLOG_NOW 34` / `BACKLOG_PIN 34` / `EXEMPT_COUNT 0` / `rc=2` (WARN). The pin file's
34 names are set-identical to what the live classifier produces. `[stated]`

**V-1 — the correction's own headline number is wrong.** Both `provenance_backlog.txt:17` and
`check_provenance.sh:115` asserted *"48 of the original 76 pinned names qualified ONLY via that collision"*
and *"inflating the backlog ~2.7×"*. I re-ran the script's own `extract_claims`/`classify` logic against
`git show HEAD:dynare/au_pac.mod` under both the old and the new `EST_MARKER`:

```
HEAD .mod as committed:  OLD = 76   NEW = 34   dropped = 42   added = 0
ALL 890 assignment claims whose comment loses its EST match = 48
76/34 = 2.24x     76/28 = 2.71x
```

- **42**, not 48, of the 76 pinned names qualified only via the collision. The NEW marker set is a strict
  subset of OLD (nothing was added), so `76 − 34 = 42` is forced.
- **48 is a real measurement of a different population** — all 890 single-line assignment claims in the file
  that lose the marker. Six of those were `@prov`-tagged/exempt or carried a `CLASS_KW` and were therefore
  never in the 76-name pin. Writing it as "48 **of the 76**" is a category error.
- **2.24×**, not ~2.7×. The 2.7 was `76/28`, computed against the superseded ~28 estimate that the same
  paragraph elsewhere correctly disowns.

Corrected in place at all four sites: `dynare/aux/provenance_backlog.txt`, `dynare/aux/check_provenance.sh`
(comment only — `bash -n` clean, guard re-run identical), `research/open project issues.md:2748`, and both
occurrences in `research/audits_reviews/provenance_2026-07-30/SESSION_REPORT.md` (annotated as SUPERSEDED rather than
rewritten, since that report is a historical record).

**Side finding `[stated]`:** `n_c` was *already out* of the backlog under the corrected regex at HEAD — so
the F4 `@prov` tag, while genuine and correctly resolving, did **not** reduce the backlog by one. The whole
`76 → 34` movement is the ruler. That is consistent with what the file claims, and worth stating positively.

### 1.5 Register — both comparators reject `0.200`; `theta_nfa` closed-by-omission

`[stated]` `research/open project issues.md`:

- `:53–54` — *"in commensurate units **FIX-A's `0.200` is itself rejected (`t = +2.99`, and `t = +3.41 / +3.45`
  under the register's own C1 comparator)**. **There is now no comparator under which `0.200` clears.**"*
- `:611–613` repeats it against the direct object, and states the direction survives on **comparator-free
  grounds only**.
- `theta_nfa` **CLOSED-BY-OMISSION, NOT CLOSED-BY-DECISION** at register `:23` and `:2658`, and at the
  parameter site itself, `dynare/au_pac.mod:1456`.

Both required records are present, in the register *and* at the code site.

### 1.6 No closed item moved

`[stated]` All fifteen re-grepped from the live `.mod`, with line numbers:

`theta_cost = 0` (:1667) · `lambda_hyst = 0` (:1825) · `kappa_nfa = 0.00` (:4461) ·
`lambda_rw_lvl = 0.055` (:1339) · `b_fill_n = 0.00` (:1307) · `a_to_stamp = 1.50` (:4418) ·
`kappa_w = 351.7` (:1235) · `sigma_q = 0.0042` (:1134) · `beta_s_tot = 0.0003` (:1406) ·
`alpha_c_r = 0` (:1358) · `alpha_s_pi = 0.01` (:1402) · `b_sr_pm = 0.5494` (:1862) ·
`@#define COMFX = 0` (:100) · **`alpha_s_nfa = 0.002`** (:1475) · **`theta_nfa = 0.05`** (:1452).

The two parameters the 2026-07-30 adjudication ruled *land-nothing and decide together* are both at their
inherited values. FIX-A did not land.

### 1.7 `git diff dynare/au_pac.mod` is comment-only — verified mechanically

`[stated]` Not read by eye. Stripping `//` comments and trailing whitespace from the unified diff leaves
exactly three `-`/`+` pairs of **identical** text:

```
nfa_reval = 0.45;      theta_nfa = 0.05;      + eps_s;
```

The `n_c` hunk vanishes entirely (pure comment insertion). No executable or equation token changed.

---

## 2. The abstract — verified directly against the pin file

Checked first, as instructed; `main.tex:14–29` against `dynare/CURRENT_IRF_PINS.txt` and the compiled object
`dynare/+au_pac/driver.m` (`-DREGIME=0`, per `dynare/au_pac.log:2`). `[stated]`

| abstract claim | measured | verdict |
|---|---|---|
| commodity boom lifts output gap **0.246 %** at **Q39** | pin: `10% eps_pcom: yhat_au peak +0.246% @Q39` | **AGREES, exact** |
| appreciating the AUD **4.2 %** | pin: `s_gap peak -4.211% @Q13` | **AGREES** |
| 100 bp tightening contracts output gap **0.369 %** at **Q8** | pin: `100bp eps_i: yhat_au peak -0.369% @Q8`; regime-ordering line `VAR -0.3694` | **AGREES, exact** |
| **93** shocks | `M_.exo_nbr = 93` | **AGREES** |
| **405** endogenous variables | `M_.endo_nbr = 410` (`M_.orig_endo_nbr = 363` + 47 aux: 13 diff-op + 34 endo-lag ≥ 2, per `au_pac.log:20–21`) | **DISAGREES** |
| **657** parameters | `M_.param_nbr = 663` | **DISAGREES** |
| three regimes "each satisfy Blanchard–Kahn" | App. F: REGIME=0 is backward, `max\|eig\| = 1.000000`, no BK condition | **overstated** |

**The three IRF figures — the highest-cost place for a stale number, and the two the FEER work would have
moved — are exact.** `[stated]` This is the load-bearing result of the abstract check and it is clean.

**The dimension triple is not the live model's.** It is wrong at six published sites, and `S11:151–153`
decomposes it as *"359 block-declared plus 46 Dynare auxiliaries"* — internally consistent (359 + 46 = 405)
but neither addend reproduces (measured 363 + 47). Stripping `BEVERIDGE=2` gives 356/92/658, so **no counting
convention yields 405 or 657.** `[stated]` I did **not** patch this: it needs one convention decision
propagated to six sites, which is a judgement call, and patching the abstract alone would create a seventh
inconsistency. It is audit item 1 / owed item **O1**.

---

## 3. Paper audit — the discrepancy list and its disposition

Source: `research/model_build/ll_production/consolidate_2026-07-30/PAPER_CONSISTENCY_AUDIT.md`. **50 discrepancies. 19 fixed
mechanically. 31 left for judgement.** Eight `.tex` files touched; `main.tex` deliberately untouched.

**Dominant finding, and I concur on the evidence:** the paper held **two mutually contradictory vintages of
the same conditional IRFs**. S11 and `tab_s11_regime_comparison` had been re-pinned; S02's headline table,
S10, S09's *Signature Dynamics* and `tab_monetary_irf` had not. Six of seven conditional shocks were quoted
at two different values in two places.

### 3.1 Fixed mechanically (19) — spot-verified

I re-checked a sample against the pin file and the current `.tex`, and every one I checked landed correctly:

| item | published | corrected to | pin line | verified |
|---|---|---|---|---|
| B5/B10 | foreign demand `s_gap −0.531 @Q17` | **−0.551 @Q18** | `1pp eps_q_us: s_gap peak -0.551% @Q18` | ✔ `S02:368` |
| B7/B9/B11 | govt `ln_Q +0.396 / yhat +0.394 / s_gap −0.192 / pi_au +0.010` | **+0.413 / +0.411 / −0.242 / +0.012** | govt block, `@Q4`/`@Q14` | ✔ `S02:371–372` |
| B8/B12 | term prem `ln_Q −0.322 / yhat −0.252 / s_gap −1.546` | **−0.350 / −0.269 / −1.540** | term-prem block | ✔ `S02:373–374` |
| B14 | `tab_monetary_irf` `s_gap` −0.624/−0.586/−0.611 | **−0.674@Q6 / −0.594@Q3 / −0.609@Q3** | REGIME=0 / full-MCE / HYBRID blocks | ✔ rows 21/23/25 |
| B15 | *"A **positive** `s_gap` corresponds to AUD appreciation"* | **negative** = appreciation | pin's own `[SIGN OK: s_gap<0 = AUD appreciates]` | ✔ |
| B16 | App. F body Hybrid `1.08755`, full-MCE **`2.05769`** | **1.087599 / 2.216785** | live gates | ✔ `F_solution:53,64,87,89` |
| B1a | S11 *"92 exogenous shocks"* | **93** | `M_.exo_nbr` | ✔ |
| B4 | *"1 s.d. TFP shock"* | it is **10 s.d.** (`stderr 0.001`, one-off `0.01`) | pin header line 5 | ✔ |
| B2/B3 | two *"LR ratio → 1.000"* claims | **0.990 / 0.992** | supply-multiplier block | ✔ |

The `2.05769` figure was the known-stale `repin_log_bk_*.txt` value — a *third* surface still publishing a
number retired days earlier. `tab_monetary_irf` additionally stated the `s_gap` **sign convention backwards**,
while printing negative troughs and calling them appreciations.

### 3.2 V-3 — one of the 19 "fixes" was itself wrong, and I corrected it

`[stated]` Item B17 rewrote the App. F band footnote to *"the committed model consumes about 59 per cent of
the headroom **between 1 and the bound**, so a structural displacement … of **a few tenths of a per cent** is
enough to fail it."* Recomputing from `check_bk.m:88–89`'s own definition (`eig_band = max(1./disc)*(1+1e-3)`,
binding `1/beta_uip = 1/0.92`):

```
1/beta_uip      1.086956522        band            1.088043478
total headroom  0.001086957        used  0.000642657  (59.12%)
remaining       0.000444299 (40.88%)  =  0.0409% of the eigenvalue level 1.087599179
```

Two errors. **(a)** The headroom is the interval `[1.086957, 1.088043]`, **not** `[1, 1.088043]` — on the
stated denominator the consumed share would be 99.5 %, not 59 %, so the sentence contradicted its own figure.
**(b)** The failure threshold is **0.041 %** of the root's level, not "a few tenths". The `0.154 %` that
seeded that phrasing is the *measured* `rho_s` displacement (to `1.089274`, overshooting the bound by
`0.113 %`) — an observed failure, not the minimum. `check_bk.m`'s own comment made the same slip, writing
*"as little as +0.154 %"*, which understates the tightness by ~3.8×, i.e. in the **reassuring** direction —
the exact failure mode that comment block was written to warn against.

Fixed in `documentation/rdp/appendix/F_solution.tex` (footnote now states the correct interval, the 59.1 %
share, the 0.041 % threshold, and keeps the `rho_s` case as a labelled worked example) and in
`dynare/check_bk.m` (comment only — verified: the comment-stripped diff is empty). `S09_trade.tex:512` uses
`0.154 %`/`0.11 %` correctly, as a description of the `rho_s` experiment, and was left alone.

### 3.3 Not fixed — 31 judgement items

Unchanged and owed. Ranked by the audit's own priority:

| owed | items | what it is |
|---|---|---|
| **O1** | 1 | The `405/93/657` triple at six sites, **including the abstract**. One convention decision, then one re-derivation. Do not patch one site. |
| **O2** | 3, 4 | `S09:803–806` still says the UIP channel carries the commodity appreciation, **350 lines after `S09:446` retracts exactly that**; the retracted `+0.062 (t = 3.10)` comparator is still live evidence at `S09:812`. |
| **O3** | 2 | Two sentences assert no forward-regime commodity pin has ever existed. **Twelve now do** (six `10% eps_pcom` lines in each of the HYBRID and full-MCE blocks). The *reassurance* attached to M6 went stale, not the correction. |
| **O4** | 8 | Appendix B's `s_gap` equation is a two-term reduced form that **omits the commodity and NFA/FEER legs entirely** — the equation appendix denies the existence of the branch the whole FEER debate is about. |
| **O5** | 14, 15 | CPI front-loading limitation **absent** (`phi_pc`/COMFX appear zero times in the RDP). FEER limitation names **neither** `alpha_s_nfa` **nor** `theta_nfa`. |
| **O6** | 10–13 | Appendix D: `alpha_s_uip = 0.150` "Est" (live `0.0185`, calibrated); `kappa_w` published **twice**, at `17.0` and `351.7`; `lambda_rw_lvl = 0.850` (live `0.055`). Three wrong values in a ~15-row spot-check of ~400 rows. |
| **O7** | 9 | Appendix C: ~80 name-level errors; regenerate from `M_.endo_names`/`M_.exo_names`. |
| — | 5–7, 16–31 | Coherence, self-consistency and labelling items (BK claim for REGIME=0, `dln_ib` naming, OOS verdict contradiction, pin-vintage labels, …). |

Clean, and confirmed clean by me: the withdrawn **9.2 σ** and **11.4–15.0×** appear nowhere as live claims —
only inside their own retraction paragraphs. `phi_pc` and COMFX are named nowhere, so no surviving claim
presents either as a live remedy. `[stated]`

*(Minor: the audit's §F says "15 `.tex` files changed in §B" in one sentence and lists 8 in its own table.
The table is right — 8 files, `main.tex` untouched. `[stated]`)*

---

## 4. Gate numbers

All eight gate steps were run serially by the gate agent from the repo root. **I independently re-ran the
tight one.** `[stated]`

| gate | band | measured | source |
|---|---|---|---|
| VAR (`REGIME=0`) `max\|eig(T)\|` | 1.000000 | **1.000000** | gate agent |
| **HYBRID (`REGIME=2`) `max\|eig\|`** | **≤ 1.088043** | **1.087599** | **re-run by me this pass — `HYBRID GATE PASSED`, `bk(nexp==nfwd) 3==3`, `nom_ok=1`, static resid `4.441e-16`** |
| full-MCE (`REGIME=1`) `max\|eig\|` | ≤ 2.221267 | **2.216785**, `11==11` | gate agent |
| GN residuals | < 1e-14 | **1.11e-16**, all 5 flows | gate agent |
| `CURRENT_IRF_PINS.txt` | no numeric drift | **byte-identical to HEAD** after V-2 restore | verified by me (`git diff` empty) |
| sign guard | 3× `SIGN OK` | −0.018837 / −0.019518 / −0.018437 pp/pp | gate agent |
| nominal / supply pins | self-asserting | **PASS 4/4** · **PASS** | gate agent |
| Leg E provenance | rc ∈ {0,2} | **rc = 2 (WARN)**, `34/34`, `TAG_OK n_c` | re-run by me after my edits |
| `bash -n check_tier3_sync.sh` | exit 0 | **0** | gate agent |
| RDP PDF | 0 undefined refs | **rebuilt by me after the V-3 edit** — `Build successful`, 1.51 MiB, `grep -ci undefined` = **0** | this pass |

**No gate moved.** The HYBRID value I measured is the pinned value to all six decimals, and the regenerated
pin file is byte-for-byte HEAD's. The band consumes 59.1 % of its headroom — it is tight, and V-3 above makes
the paper and `check_bk.m` say so correctly.

---

## 5. COMMIT-READINESS

### `ready_to_commit = FALSE`

**Not because anything is broken.** Every gate passes, no closed item moved, no equation changed, and the
abstract's IRF figures are exact. It is false for one reason, stated plainly:

> **31 discrepancies requiring a judgement call are unresolved, and one of them — the `405/93/657` dimension
> triple — is in the abstract.** A commit now publishes a paper whose first paragraph misstates the size of
> the model at six coordinated sites. The convention decision is the principal's, not a modeller's, and it
> cannot be patched at one site without creating a seventh inconsistency.

The gate/code half of the tree **is** commit-ready and is separable. Recommendation: **two commits**, or one
commit that explicitly excludes the RDP.

### What a commit should include

**Commit 1 — model/tooling/data (ready now):**

```
data/build_from_manual.m                 # /16 -> /4 fix, units guard, header correction
dynare/estimation_data.mat               # regenerated, 11 fields, i_au sd 0.4954
dynare/estimation_meta.mat  dynare/nairu_bar.mat  dynare/estimation_data_scaled.mat
dynare/check_moments_report.txt          # i_au ratio 1.34
dynare/results_forecast_eval_mh.{csv,txt}  dynare/D26_oos_results.txt  dynare/forecast_round.txt
dynare/run_forecast.m
dynare/au_pac.mod                        # COMMENT-ONLY (verified mechanically)
dynare/check_bk.m                        # COMMENT-ONLY (V-3 headroom arithmetic)
dynare/aux/check_provenance.sh           # F1-F3 + V-1 comment correction
dynare/aux/provenance_backlog.txt        # re-pinned 76 -> 34 + V-1 correction
.gitignore                               # provenance inversion, widened to the directory
data/pac_blocks/*.txt                    # 49 estimator outputs, ALREADY STAGED
data/FORECASTING_DATA_UPDATE_GUIDE.md
research/open project issues.md  research/MODEL_HISTORY_AND_FINDINGS.md
research/blocks/trade_fx/m6_2026-07-26/{M6_diagnosis.md,SESSION_REPORT.md}
research/{provenance_,session_,consolidate_}2026-07-30/  research/sessions_archive/session_2026-07-29/
```

`dynare/CURRENT_IRF_PINS.txt` is **byte-identical to HEAD** after V-2 — it will not appear in the commit,
and that is the correct outcome: the regeneration confirmed zero drift.

**Commit 2 — RDP (hold until O1–O3 are decided):** the eight `.tex` files plus `main.pdf`. The 19 mechanical
fixes are individually correct and independently verified, so this commit is *safe*; it is held only because
shipping it implies the abstract is current, and it is not.

### What the commit message must say

Non-negotiable, because each is a claim a future reader will otherwise get wrong:

1. **`i_au` was contaminated by a re-introduced double-`/4`** in `build_from_manual.m:24` from 2026-07-01
   (`588463d`) to 2026-07-25 — one day *before* `0c89118` retired that convention from the *other* builder.
   Everything downstream of `estimation_data.mat` (forecast/OOS/OPS) was affected; **no `.mod`, parameter or
   estimator was touched.** The fan calibration `c_i` moved `1.1647 → 0.7995` as a direct consequence.
2. **`76 → 34` is a MEASUREMENT CORRECTION, not remediation.** The backlog did not shrink; the ruler was
   wrong (`EST_MARKER`'s unbounded case-insensitive `IV`). **42** of the 76 qualified only via that collision;
   inflation factor **2.24×**. Do not report it as ratchet progress. (Earlier drafts said 48 and ~2.7× — both
   corrected this pass; see V-1.)
3. **`au_pac.mod` and `check_bk.m` are comment-only.** Verified by stripping comments from the diff, not by
   inspection. No equation, no parameter, no `@#define` moved.
4. **FIX-A did not land.** `alpha_s_nfa = 0.002` and `theta_nfa = 0.05` are unchanged and were ruled
   *land-nothing, decide together*. `theta_nfa` is **closed-by-omission, not closed-by-decision**.
5. **The RDP abstract's `405 / 657` is known-wrong** (measured 410 / 663) and is deliberately not patched.
6. **The `i_au` OOS RMSE cells in the register (`§5.30` and the URATE-landing banner) are flagged stale, not
   re-measured** — the before/after harness has not been re-run against corrected data.

### Is the five-leg Tier-3 load-bearing?

**No — it is confirmatory here.** `[stated]`

`dynare/au_pac.mod` changed **comment-only**, mechanically verified. No live equation in the ratified
REGIME=0 domain moved, so Tier-3's synchronisation legs have nothing new to synchronise. All three BK gates,
the GN identity and the full pin regeneration were run and reproduce their committed values exactly — that is
the substantive evidence, and it is already in hand. Leg E was run standalone (`rc = 2`, WARN, `34/34`).

**Operational trap, and it is real:** `check_tier3_sync.sh:49–50` **aborts on a dirty `au_pac.mod`**
(`git diff --quiet -- dynare/au_pac.mod`). It therefore **cannot** run before this commit. Run it **after**,
or accept the abort knowingly. `[stated]`

**When it becomes load-bearing:** the moment FIX-A (or any `.mod` equation edit) is authorised. Then Tier-3
is mandatory *before* merge, not after.

---

## 6. State of the tree

**The tree is DIRTY and I have left it dirty.** No `git commit`, `git stash`, `git push` or `git branch` was
run. No `git add -A`. No repo scratch was touched or deleted — `dynare/au_pac_A3141*`, `dynare/*_m7fixa.*`,
`dynare/*_SCRATCH.*` and `data/pac_blocks/estimate_phi_pc_narrowing*.m` are all present and untracked, for
the human to decide.

**Note on the index:** a prior workflow ran `git add` on 49 `data/pac_blocks/*.txt` files and part of
`.gitignore`, so `.gitignore` shows as `MM` (staged **and** unstaged). Whoever commits should re-`add` it so
the F1 directory-wide widening is not left out of the staged version. `[stated]`

**Files I modified this pass** (all corrections of measured errors; nothing rewritten on judgement):

```
dynare/CURRENT_IRF_PINS.txt                        V-2  label restored -> byte-identical to HEAD
dynare/check_bk.m                                  V-3  comment only, headroom arithmetic
documentation/rdp/appendix/F_solution.tex          V-3  band footnote
documentation/rdp/main.pdf                              rebuilt (0 undefined refs)
dynare/aux/check_provenance.sh                     V-1  comment only (bash -n clean, guard re-run identical)
dynare/aux/provenance_backlog.txt                  V-1  correction note (34 names unchanged)
research/open project issues.md                    V-1  correction note at :2748
research/audits_reviews/provenance_2026-07-30/SESSION_REPORT.md   V-1  two SUPERSEDED annotations
data/build_from_manual.m                                stale "/4 & /16" header line
research/model_build/ll_production/consolidate_2026-07-30/SESSION_REPORT.md       this file
```

## 7. Open, and honestly out of scope

- **O1–O7** above (31 paper judgement items).
- `forecast_conditional.m:36` — a **separate** `/4`-vs-history scale inconsistency, diagnosed but untouched.
- The two builders' observable transforms are still **duplicated, not single-sourced**. This pass wired a
  bounded tripwire; it did not remove the divergence that caused the bug. `[stated]`
- `PROV_TAG_RE` matches the literal phrase `@prov tag` in free text — a latent regex fragility that already
  produced one false `TAG_FAIL` during authoring. Not fixed.
- `repin_irf.m:45` defaults `VINTAGE` to a hardcoded `'2026-07-25'` when `AUSPAC_PIN_VINTAGE` is unset. **This
  is the V-2 root cause**: any gate re-run without the env var silently back-dates the pin file's provenance
  label. Left as-is rather than changing a gate-adjacent default late in the session; **recommend the script
  refuse to write an unset vintage.**
- `research/open project issues.md` `§5.30` / URATE-banner `i_au` RMSE cells: flagged stale, re-measurement owed.
- Session artifacts carry both `2026-07-30` and `2026-07-27` stamps (repo clock is `2026-07-27`). Disclosed in
  the register's header; cosmetic, but worth one convention decision at commit time.
