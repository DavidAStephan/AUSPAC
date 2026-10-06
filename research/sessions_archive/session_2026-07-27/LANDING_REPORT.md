# LANDING REPORT — 2026-07-27 cycle

**Author:** final verifier (independent pass). **Date:** 2026-07-27.
**HEAD at start and end:** `4e3d4db` on `main`. **No commit, no stash, no push, no branch was
executed. The working tree is left DIRTY.**

Evidence discipline: `[stated]` = directly read off a file or a run log this pass; `[inferred]` = a
reasonable read of what is there; `[assumed-absent]` = flagged because nothing addresses it. Every
number below that is not marked `[stated by <agent>]` was re-measured or re-grepped first-hand in
this pass, not carried over from an implementer's report.

---

## 0. HEADLINE — the forecast verdict

**The unconditional baseline and the density fan are NOT cleared. `forecast_cleared = false`.**

**STOP-8 fires, and it fires deterministically.** `[stated]` I re-ran `run_forecast` serially from a
clean invocation and it halted:

```
STOP-8: raw GDPg 80% width at T+1 = 13.67 pp > 11.63 pp external falsification
bound (h=1/4/8 evidence: GDPg_raw=[13.67 20.52 21.77] URATE_raw=[1.90 5.68
8.53] URATE_cal(c=1.1451)=[2.18 6.50 9.76]).
Error in run_forecast (line 214)
```

The design (`D_forecast_device_fix.md` §4) is unambiguous: *"STOP CONDITIONS — any ONE halts the
unblock"*, and STOP-8's stated consequence is *"the width construction is still wrong somewhere; the
model-free falsification has not been cleared."* That is the gate the whole exercise was erected to
pass. It has not been passed.

Against the three legs the principal asked me to test:

| leg | test | result |
|---|---|---|
| (a) | fan widths defensible against the realised-spread falsification at h = 1/4/8 | **FAIL.** Raw GDP-growth 80% width = **13.67 / 20.52 / 21.77 pp** at h = 1/4/8, against a realised *unconditional* 80% spread of **11.63 pp** (full sample) / **9.84 pp** (ex-COVID). A conditional one-step interval that is wider than the unconditional spread of its own target series is not defensible at any horizon, and it is worse at h = 4 and h = 8 than at h = 1. Separately, URATE **fails STOP-7 at h = 8** (width/yardstick ratio **2.06**, band [0.67, 1.50]). |
| (b) | `rho_af = 0.90` confirmed by OOS skill, not chosen for convenience | **PASS.** `[stated]` `dynare/results_forecast_rho_sweep.txt`: L(ρ) = mean log(RMSE_model/RMSE_RW) over 20 (var, h) cells — 0.7053 / 0.6343 / 0.5161 / 0.3698 / **0.3042** / 0.3001 / 0.3351 at ρ = 0 / 0.25 / 0.50 / 0.75 / **0.90** / 0.95 / 1.00. dL_full(0.90 vs 0.50) = **−0.2119** (skill genuinely improves); nbeat_full 7/20 → **8/20**; RW-invariance check 0.000e+00. The raw argmin was ρ = 0.95 (L = 0.3001) and 0.90 was taken under the pre-registered D5 tie-break (within 0.010). Note the honest direction of that tie-break: **0.90 is not the skill-maximal value**, so it cannot have been reverse-engineered to flatter the round. |
| (c) | no STOP condition tripped | **FAIL.** STOP-8 fires (verified first-hand). STOP-7 fires once (URATE), which the design's pre-registered 1-of-3 branch handles by suppression rather than blocking — that part is correctly executed. |

**Two of the three legs fail. The fan's width is not merely unexplained — it is measured, published
as a diagnostic, and over the externally-set line.** Nothing about the fan or the unconditional
baseline may be released for decision use.

**What did improve, and should be recorded as real progress** `[stated]`:

| quantity | before (ρ = 0.50, single scalar c = 0.8186, level basis) | after (ρ = 0.90, per-variable c, innovation basis) |
|---|---|---|
| GDPg 80% width, h = 1/4/8 | 33.04 / 42.41 / 42.47 pp | **13.67 / 20.52 / 21.77 pp** (raw, c = 1) |
| min URATE over T+1..T+12 | **−2.03 pp** (AC-B5 violated) | **+3.13 pp** (AC-B5 deviation removed) |
| max 10y | 11.08 % | 6.83 % |
| max cash | 8.01 % | 5.71 % |
| OOS skill, model beats RW | 7/20 cells | **8/20** cells |

So the device fix is a genuine 2.4× improvement at T+1 and it disposes of the AC-B5 negative-URATE
deviation. It is simply **not sufficient**: the remaining factor is ~1.18× at T+1 and ~2.2× at h = 8
against the ex-COVID spread.

**Modes, restated so mode confusion cannot re-litigate this:**

| mode | status after this cycle |
|---|---|
| conditional / scenario | **CLEARED for decision use** (unchanged) |
| unconditional baseline | **BLOCKED** — STOP-8 |
| density fan (CPI, cash) | **BLOCKED** — STOP-8 halts the round before publication |
| density fan (URATE) | **SUPPRESSED** independently — STOP-7 at h = 8, ratio 2.06 |
| density fan (GDP growth) | **SUPPRESSED** by design — no OOS yardstick row exists |

⚠ **Hazard: `dynare/forecast_round.txt` on disk is a pre-assert artefact.** `[stated]` It is dated
20:39, was written by a run in which the STOP-8 assert was not yet in force, and it *does* print
P10/P50/P90 rows for CPI and cash. It self-discloses the STOP-8 FAIL in its own GDP-growth block, and
it is untracked (`.gitignore:20`), so it cannot be committed — but it must not be mistaken for a
published round. My re-run halted at line 214 **before** the report writer, and I verified the file
was left byte-unchanged by that halt. Treat it as a diagnostic only.

---

## 1. What landed (verified, not taken on report)

### 1.1 S1 — the false NFA "reporting-only" claim `[stated]`

- `grep -rn "Whole NFA block"` across the whole repo now returns **five** hits, and every one of them
  is the claim **quoted as retracted** — none asserts it. `dynare/au_pac.mod:1438–1445` carries the
  retraction and the correct live/reporting-only split; `theta_nfa`'s comment (`:1447`) and the
  external-position section header (`:3137`) are consistent with it.
- The replacement states **63.31%** of the Q13 REGIME=0 commodity appreciation carried by the live
  `alpha_s_nfa` FEER stabiliser — correct and consistent with `B_m7_feer.md`.
- The stale **91.5%** figure on the `s_gap` trailing comment is corrected to **78.09% (HYBRID) /
  84.25% (full-MCE)**, with an inline provenance note explaining that 91.5% was a pre-fix/post-fix
  apples-to-oranges total.
- `kappa_nfa = 0.00` (`:4418`) and `alpha_s_nfa = 0.002` (`:1454`) both confirmed unchanged; the FEER
  leg is wired into `s_gap` in **both** `PVMODE_iuip` branches (`:3117`, `:3123`).

**Not landed by the implementer, landed by me this pass** (recorded as a real gap in the reported
scope, not a nitpick): the identical false claim was still published verbatim in **two tracked
`.mod` files** — `dynare/au_pac_m6diag.mod:1418` and `dynare/au_pac_m6fix.mod:1418`. The implementer
described these as "untracked scratch" (per `research/blocks/trade_fx/m6_2026-07-26/SESSION_REPORT.md:407`); `git
ls-files` shows they **are tracked** `[stated]`, so the false structural claim was live in the
repository. I replaced each with a single-line, **line-count-preserving** retraction marked
`[FROZEN M6 FIXTURE]` (preserving line numbers matters: `M6_diagnosis.md` cites line offsets in
these files). Comment-only; I re-compiled `au_pac_m6diag.mod -DREGIME=2` serially afterwards and it
preprocesses and solves (410 endo / 92 exo) `[stated]`.

### 1.2 S3 — `beta_s_news` repoint `[stated]`

- `dynare/au_pac.mod:1523`: `beta_s_news = 0.1829` (was 0.0395), inside `@#if COMFX == 1`
  (block opens `:1455`, closes `:1528`).
- `COMFX` default is **0** (`:99–100` `@#ifndef COMFX / @#define COMFX = 0`), so the preprocessor
  excises the whole block at production settings.
- `rho_rp_com = 0.35` **value unchanged**, relabelled **UNIDENTIFIED**, with the mandatory
  `[0.35, 0.90]` sensitivity-band instruction and an explicit "never print this as a point estimate".
- The K6 firing (commodity→CPI impact pin sign flip, `pi_au` Q1 +0.1116 → −0.1082 R0; +0.1193 →
  −0.1006 R1; +0.1115 → −0.1081 R2) and the K3 firing in REGIME=0 are both documented in the block.
- **Whole-file audit of `au_pac.mod`'s diff:** the *only* changed value anywhere in the file is
  `beta_s_news`. Every other `+`/`−` line is a comment. `[stated]` — verified by filtering the diff
  for non-comment lines.

### 1.3 Evidence-file tracking `[stated]`

Thirteen `.gitignore` negation entries were added (`.gitignore:68–80`) for the analyst evidence the
register cites by name. Verified by the definitive tests rather than by `git check-ignore` alone
(whose `-v` output prints the negation pattern and is easy to misread): `git status --short` lists
all thirteen as untracked `??`, and `git add -n` succeeds on them without `-f`.

### 1.4 `repin_irf.m` / pin file label `[stated]`

The stale `eps_lambdaN_LR = 1 s.d.` label is corrected at `repin_irf.m:32–33` (header) and `:53`
(the `pp()` call that writes the published header), and — contrary to the docs agent's report that
the pin file would stay stale until the next cycle — the gate runner's `repin_irf` run **did** land
it: `dynare/CURRENT_IRF_PINS.txt:5` now reads
`eps_lambdaN_LR=0.01 ABSOLUTE one-off (=10 s.d. of the declared 0.001)`. The owed item is closed.

**Pin diff audited line by line:** 4 changed lines, all textual (top vintage string, the convention
label above, two `== ... vintage ==` section headers). **Zero numeric IRF values moved.**

### 1.5 RDP corrections — landed by me this pass

`documentation/rdp/` was swept, not spot-checked. Three surfaces were stale, not one:

1. **`sections/S11_properties.tex`** (the site named in the brief) — the retracted comparator
   `+0.0624, t = 3.10, N = 175` is replaced with an explicit retraction (static gap-on-gap, DW = 0.49,
   double-counts the `theta_rer_com = 0.107` level channel) plus **both** correct comparators, each
   labelled as a distinct object with a do-not-substitute warning:
   - **impact** elasticity of the *level* of ln TWI per 1 pp of ln pcom = **+0.22 to +0.27**
     (tightest +0.2206, HAC se 0.0739, t = 2.99, filter-free, 1993Q2+);
   - **medium-horizon (h = 7…15)** local-projection elasticity of the *RER gap* per contemporaneous
     *commodity gap* = **+0.0673** (full) / **+0.0513** (1993Q2+) — and the text states plainly that
     only this second object is commensurate with the model's own gap response, and that the
     production VAR over-responds against it by **11.4–15.0×**, disclosed as an open calibration
     question rather than a ratified property.
2. **`sections/S09_trade.tex:464`** — **not flagged in the brief and materially worse.** It published
   the *same* retracted `+0.062, t = 3.10, N = 175` **and** the false mechanism claim that the
   calibration "allows the UIP/monetary-reaction channel to carry most of the transitory commodity
   appreciation". That is the exact claim closed as FALSE at register §5.17 and retracted in
   `au_pac.mod:1410–1418`, and it had survived into the published paper. Corrected, with the measured
   attribution printed: NFA/FEER **63.3%**, direct `beta_s_tot` **21.2%**, real-long UIP **10.1%**,
   PPP **3.3%**, forward UIP-PV **2.1%** (exactly zero on impact).
   The register header's claim that *"no RDP file mentions … the NFA block's 'REPORTING-ONLY'
   framing, so B's corrections have no RDP surface at all"* was therefore **wrong in substance**: the
   framing was absent but the *consequence* of the framing — the UIP-carries-it rationale — was
   published in S09.
3. **`appendix/G_oos.tex`** — the implementer's staleness banner was inserted as LaTeX `%%` comments,
   i.e. **invisible in the built PDF**, so the paper still published ρ_af = 0.50-era OOS numbers with
   no reader-visible warning. I added a visible `\begin{quote}` **Vintage warning** at the top of the
   appendix stating that every RMSE / m-RW / m-AR(1) cell was measured at the superseded ρ_af = 0.50,
   that production is now 0.90, and that at 0.90 the model beats the RW in 8/20 rather than 7/20
   cells — so the tables are a lower bound, not the current numbers. The source `%%` banners are
   retained.

**PDF rebuilt** `[stated]`: `documentation/rdp/build.sh` → `Build successful … main.pdf`
(1.5032 MiB). Fresh log `_build_logs/build_20260726T205547.log` grepped case-insensitively for
`undefined`: **zero matches**. `pdftotext` confirms the new text is in the rendered PDF
(`0.0673` ×3, `0.0513` ×3, `0.2206` ×2, "Vintage warning" ×1, and the single surviving `0.0624`
is inside my own "is retracted" sentence).

### 1.6 Closed items — none moved `[stated]`

Grepped at their definition sites in `dynare/au_pac.mod`:
`beta_s_tot = 0.0003` (:1406) · `kappa_nfa = 0.00` (:4418) · `kappa_w = 351.7` (:1235) ·
`sigma_q = 0.0042` (:1134) · `alpha_c_r = 0` (:1358) · `lambda_hyst = 0` (:1797) ·
`b_fill_n = 0.00` (:1307) · `theta_cost = 0` (:1646) · `lambda_rw_lvl = 0.055` (:1339) ·
`a_to_stamp = 1.50` (:4375). All at their closed values.

### 1.7 `rho_af` single-sourcing `[stated]`

`dynare/forecast_cfg.m` is the single source (`C.rho_af = 0.90`). Twelve production call sites read
`forecast_cfg().rho_af` — `run_forecast.m:23`, `forecast_backtest_mh.m:74`, `D26_oos_harness.m:121`,
`forecast_backtest_divisions.m:64`, `forecast_backtest_industry.m:102`, `forecast_optcontrol.m:62`,
`forecast_density.m:26`, `forecast_conditional.m:28`, `forecast_baseline.m:39`,
`forecast_backtest.m:22`, `forecast_currentvintage.m:180`, `forecast_ragged.m:62`. Every surviving
`0.5`/`0` literal is one of three documented, deliberate arms — the ρ_af = 0 sensitivity arms
(`forecast_backtest_mh.m:85`, `D26_oos_harness.m:224`, both carrying an explicit
"do NOT single-source" comment), the frozen two-arm historical proof
(`s2_proof_oneorigin_u_obs.m:156`), and the untracked pre-registered comparator diagnostics
(`c_shock_diag*.m`). `forecast_cfg.m` itself documents the ρ_af = 0 exemptions.

Header stamps verified: live `results_forecast_eval_mh.csv` → `rho_af=0.90`; archived
`results_forecast_eval_mh_rho050.csv` → `rho_af=0.50`; `read_oos_rmse.m:55` asserts the live artefact
matches `forecast_cfg()` to 1e-9.

---

## 2. Gate table

Run **serially**, one Dynare invocation at a time. Legs 1–7 were run by the gate runner; legs marked
✔ were **re-run first-hand by me** this pass after all edits.

| # | gate | expected | measured | verdict |
|---|---|---|---|---|
| 1 ✔ | `check_bk_var` (REGIME=0, VAR) | 1.000000 | **1.000000**; backward=1 ss=1 eig=1 irf=1 nom=1 revert=1 nonmon=1; `eps_pcom` `s_gap` Q13 peak **−4.211%**; 100bp `eps_i` `yhat_au` **−0.3694% @Q8** | **PASS** |
| 2 | `check_bk` (REGIME=2, HYBRID, default) | ≤ 1.088043 | **1.087599** (headroom 0.000444); explosive eig = 3 = nsfwrd = 3 | **PASS** `[stated by gate runner]` |
| 3 | `check_bk` `DYN_FLAGS="-DREGIME=1"` (full-MCE) | ≤ 2.221267 | **2.216785**; explosive eig = 11 = nsfwrd = 11; flag echo confirmed in the log | **PASS** `[stated by gate runner]` |
| 4 | `check_gn_residuals` (from **repo root**) | ~1.11e-16 | **1.11e-16** max deviation from 1.0 (< 1e-14) | **PASS** `[stated by gate runner]` |
| 5 | `repin_irf` + pin diff | textual only | 4 changed lines, all vintage/label text; **zero numeric pins moved** (diff audited line by line ✔); per-regime commodity **SIGN OK** in all three regimes; elasticities R0 **−0.018837** / HYBRID **−0.019518** / full-MCE **−0.018437** pp/pp — all matching committed; `derive_nominal_pins` PASS 4/4; `derive_supply_pins` PASS | **PASS** |
| 6 | `bash -n dynare/aux/check_tier3_sync.sh` | exit 0 | exit 0 | **PASS** `[stated by gate runner]` |
| 7 ✔ | RDP PDF build | zero undefined refs | rebuilt **after my three `.tex` edits**: `Build successful`, 1.5032 MiB, **zero** `undefined` in the fresh log | **PASS** |
| 8 ✔ | `assert_ss_resid` (incidental, on every au_pac REGIME=0 build) | < 1e-6 | **4.441e-16** | **PASS** |
| 9 ✔ | `au_pac_m6diag.mod` recompile after my fixture edit | preprocesses + solves | preprocessing completed, 410 endo / 92 exo | **PASS** |
| — | gate-report pin files | unchanged | `git status` on `dynare/check_bk*.txt` — **clean** after my re-run ✔ | **PASS** |

Legs 2, 3, 4 and 6 are `[stated by gate runner]`; I did not re-run them because nothing I or the
docs/S3 agent touched after them can move them — the only `au_pac.mod` value change is inside a
preprocessor-excised `@#if COMFX == 1` block, and everything else was comments, `.tex`, `.md`,
`.gitignore` and the two frozen fixtures. That is an argument, not a measurement; if the principal
wants the three BK gates re-measured on the exact final tree, that is ~30 s of serial work.

---

## 3. Owed at commit time

1. **Human commit.** Nothing in this cycle was committed. The tree is dirty (see §5).
2. **The four-leg Tier-3 (`dynare/aux/check_tier3_sync.sh`) on the resulting clean tree.** It
   git-mutates the tree and needs a clean checkout, so it cannot be run now. Last full PASS 9/9 at
   `4e3d4db`. **Status this cycle: still confirmatory rather than load-bearing** — no equation, no
   live parameter value, no declared stderr and no numeric pin moved. The one value change
   (`beta_s_news`) is preprocessor-excised at the shipped default.
3. **Regenerate `documentation/rdp/appendix/G_oos.tex` and `tables/tab_oos_quarterly.tex` at
   ρ_af = 0.90.** Currently disclosed (visibly, now) rather than fixed. `nbeat_full` moves 7/20 →
   8/20; `tab_oos_quarterly.tex:75` still carries the 7/20 figure.
4. **The forecast round itself.** STOP-8 is unresolved; see §4.
5. **`.mod` measurement-shock escalation on `u_meas_rep`** — unchanged, still the structurally
   correct fix for the `eps_n_nm` ~19× finding, still needs its own session and full battery.
6. **M7 FIX-A** — deferred on four unmet preconditions (principal sign-off on the T2-failing
   re-calibration, the four NOT-MEASURED blocks, §5.20 landing, lands alone). Unchanged.
7. **`irf_uncertainty_bands.m` `rel_se = 1.1171`** — still sourced from a pre-`dln_prod`-fix
   estimator vintage. Unchanged, flagged in-file.
8. **`check_bk.m` `DYN_FLAGS` composition trap and the per-regime gate-report overwrite hazard** —
   still unfixed. Unchanged.
9. **Session debris disposition** — the untracked `dynare/m7_*.m`, `c_shock_diag*.m`,
   `v_final_verify_*.m`, `a_comfx_activate_measure.m`, `d_rho_af_oos_sweep.m`, `forecast_cfg.m`,
   `forecast_fan_var.m`, `forecast_replay_loop.m`, `forecast_eval_loop.m` files. Note that four of
   these are **not** debris — `forecast_cfg.m`, `forecast_fan_var.m`, `forecast_replay_loop.m` and
   `forecast_eval_loop.m` are now **on the production path** and read by twelve tracked scripts. If
   they are not committed, every tracked forecast publisher breaks. `[stated]`
10. **Minor, noted not fixed:** `dynare/results_forecast_eval_mh_rho050.csv` is untracked-and-addable
    (it is the artefact the STOP-3 guard falsification test fires against), but its human-readable
    twin `..._rho050.txt` is still swallowed by `.gitignore:20` (`dynare/*.txt`) and has no negation
    entry. I did not add one — it is not cited by name in any committed file, so it falls outside
    §5.25's stated criterion — but if the human wants the archived ρ = 0.50 evidence pair kept
    together, one more negation line is needed. `[stated]`

---

## 4. What would have to change for the forecast to clear

Stated so the next pass does not re-derive it:

- **STOP-8 must be cleared on its own terms**, i.e. the raw (c = 1) GDP-growth 80% width at T+1 must
  come in at ≤ 11.63 pp without weakening the assert. It is currently 13.67 pp — a residual factor of
  **1.18×**, and 2.2× against the ex-COVID 9.84 pp figure at h = 8. The implementer's own diagnosis is
  that this is genuine and not an implementation bug, supported by a clean STOP-5b pass (3.94% < 5%)
  and an exact h = 1 identity (0.000e+00). I accept that reading `[inferred]` — the width is
  *correctly computed* from a shock-scale basis that is still too wide for GDP growth specifically.
- **The remaining width lives in the controlled-shock innovation s.d.s, not in the recursion.** The
  round's own FLAG table shows `eps_10y` at 4.0× its declared stderr on the innovation basis with
  AR(1) = 1.002, `eps_ib_nm` 3.2×, `eps_pi_us` 3.0×. §5.22 has already established that the *level*
  ratio is the wrong statistic and that declared stderrs are fine on the innovation basis, so the
  next move is **not** re-declaring stderrs (measured to move the published fan by exactly zero).
- **The honest alternative is to publish the baseline path without any fan**, which the design
  already does for GDP growth and (via STOP-7) for URATE. If the principal wants a releasable
  product this cycle, that is the shape it has to take — and it needs an explicit decision, because
  the design as written blocks the *baseline* too, and the baseline itself is now clean on AC-B5
  (min URATE +3.13 pp) and reproduces its pre-registered row exactly (STOP-4 PASS).
- **Do not clear it by relaxing 11.63 pp.** The bound is model-free, recomputed first-hand from
  `data/rba_h1_gdp_2026q1.csv` (`GGDPCVGDP`, 266 obs) in a prior pass, and the empirical p10–p90
  spread is *narrower* still (9.74 / 9.38 pp). Moving the bound to fit the fan would invert the test.

---

## 5. Tree state

**DIRTY, and left dirty deliberately.** No `git commit`, `stash`, `push` or `branch` was run at any
point in this pass. `[stated]`

Tracked files modified (this pass adds four to what was handed to me):

| file | changed by | nature |
|---|---|---|
| `dynare/au_pac.mod` | docs/S3 agent | comments + one preprocessor-excised value (`beta_s_news`) |
| `dynare/repin_irf.m` | docs agent | two label corrections |
| `dynare/CURRENT_IRF_PINS.txt` | gate runner (`repin_irf`) | 4 textual lines, zero numeric |
| `.gitignore` | docs agent | 13 negation entries |
| 20 × `dynare/forecast_*.m`, `run_forecast.m`, `read_oos_rmse.m`, `D26_oos_harness.m`, `s2_proof_oneorigin_u_obs.m` | forecast implementer | ρ_af single-sourcing + fan device |
| `dynare/results_forecast_eval_mh.{csv,txt}` | forecast implementer | regenerated at ρ_af = 0.90 |
| `documentation/rdp/appendix/G_oos.tex` | implementer (`%%` banner) + **me** (visible warning) | staleness disclosure |
| `documentation/rdp/tables/tab_oos_quarterly.tex` | implementer | `%%` banner |
| **`documentation/rdp/sections/S11_properties.tex`** | **me** | retracted comparator → 0.22–0.27 + object-identity warning |
| **`documentation/rdp/sections/S09_trade.tex`** | **me** | same retracted comparator + the false UIP-carries-it rationale |
| **`dynare/au_pac_m6diag.mod`**, **`dynare/au_pac_m6fix.mod`** | **me** | one-line, line-count-preserving retraction of the false NFA claim |
| **`research/MODEL_HISTORY_AND_FINDINGS.md`** | **me** | section-heading correction + dated retraction bullets (NFA block, MCE-branch commodity term) |
| `documentation/rdp/main.pdf` | gate runner, then **me** | rebuilt after the `.tex` edits |
| `research/open project issues.md` | prior pass + **me** | register update |

Untracked: `research/sessions_archive/session_2026-07-27/` (incl. this file), the diagnostic scripts, and the 13
now-un-ignored evidence `.txt` files.

---

## 6. Operational hazards — recorded permanently

1. ⚠ **SERIALISE every gate run.** Every `dynare au_pac.mod` invocation compiles into the same
   `dynare/au_pac/` directory *regardless of the `-DREGIME` flag*. Running five in parallel (as the
   2026-07-27 gate runner first did) is a race that produced a **bogus `check_bk_var` FAIL**
   (backward = 0, `yhat_au` −0.3309% @Q13 against the committed −0.3694% @Q8) while silently
   corrupting the other four builds. Recovery: kill all, delete `dynare/au_pac/`, re-run serially —
   ~10 s per build, exact reproduction. Never background a multi-gate battery from one working copy.
2. ⚠ **`check_gn_residuals` must be launched from the REPO ROOT.** It resolves
   `fullfile(pwd,'dynare','au_pac.mod')`, so
   `matlab -batch "addpath('dynare'); check_gn_residuals"` from the repo root works and
   `matlab -sd dynare -batch "check_gn_residuals"` errors out.

Both are now recorded in `research/open project issues.md` as standing hazards, not cycle notes.

---

## 7. Object-identity warning — carry this verbatim wherever the commodity→FX comparator is quoted

> The **impact** figure **0.22–0.27** (TWI *level* per ln pcom, filter-free, twelve lags, HAC) and the
> **Q8–Q16** figure **0.0673 / 0.0513** (RER *gap* per contemporaneous commodity *gap*, local
> projection) are **DIFFERENT OBJECTS**. Do not average them, do not substitute one for the other, and
> do not quote the impact figure as the comparator for the model's medium-horizon response. Only
> 0.0673 / 0.0513 is commensurate with the model's `apprec_h / pcom_gap_h`. The previously published
> `+0.0624, t = 3.10, N = 175` is **retracted**: static gap-on-gap, DW = 0.49, no lag structure, and
> it double-counts the cointegrating level channel already carried by `theta_rer_com = 0.107`.
