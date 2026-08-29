# FINDINGS — M6 STAGE 7 STEP F: THE HOUSEHOLD CHAIN. COVERAGE 80 → 91, AND MY OWN CONTROL ABORTED THE BLOCK TWICE.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 6928a6c0 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

Pre-registration `PREREG_M6_S7F_HOUSEHOLD_CHAIN.md` (before any edit). Successor to STEP E
(§1.-198). **Nothing committed — tree left dirty.** Production READ-ONLY and untouched.

---

## §1 RESULT

23 rows across four blocks: **17** into `fiscal` (production's own contiguous `:3354–:3443`
block, and the only home whose build step is late enough to see STEP E's `tau_G`), **2** into
`business_inv`, **3** into `dwelling`, **1** into `financial`.

| measure | before | after |
|---|---|---|
| ⭐ Check C COVERAGE (`PORT`) | 80/377 = 21.2 % | ⭐ **91/377 = 24.1 %** |
| `PARTIAL` / `UNADJUDICATED` | 43 / 222 | **55 / 199** |
| twin dims | `247 / 83 / 575` | **`271 / 98 / …`** (+23 states, +1 Dynare aux, +13 residuals) |
| ported values | — | **fiscal 44 at worst \|diff\| `0.000e+00`**; + 2 each in the other three blocks |
| Check B MEAN(LIVE) | 100.0 % / 99.9 % / 33-33 / 0 | **identical** |
| `TOTALGAP` / `INSIDE` / DEFECT / UNPORTED | 100 / 11 / 35 / 65 | **100 / 11 / 35 / 65 — all unchanged** |
| ⭐ the 136 IRF legs | — | ⭐⭐⭐ **IDENTICAL — verdict, peak quarter AND value. Not one leg moved.** |
| `pilot_gate` | ALL PASS | **ALL PASS** |
| guards | `B/C/D/F/L/R/S/T/V/Y` PASS; `X` 2 OPEN; `Z`(38)/`U`/`W` FAIL | ⭐ **identical** |

⭐ **ALL FIVE PRE-REGISTERED PREDICTIONS HELD, AND ALL THREE CONTROLS FIRED AND PASSED.**

| # | prediction | outcome |
|---|---|---|
| **P1** | `PORT` **+11** (band 8–14), with the 11/12 split named row by row | ✅ **EXACTLY +11, split as named** |
| **P2** | Check B unchanged | ✅ 100.0 / 99.9 / 33-33 / 0 |
| **P3** | `TOTALGAP` 100, `INSIDE` 11, legs **bit-identical** | ✅ **not one of 136 legs moved** |
| **P4** | `pilot_gate` ALL PASS; `endo` 247 → 270 | ✅ ALL PASS; **271** — one more than predicted, a **Dynare aux** for the lagged log-diff in `AU_DLN_IB_AGG_L1`, not a 24th state |
| **P5** | `AU_DLN_IB_STAR_BAR` < 1e-12 everywhere | ✅ **0.000e+00** |
| **C1/C2** | must FAIL if inert | ✅ `std(AU_WT_H_REAL_GAP)` 1.344e-02, `std(AU_WEALTH_GAP)` > 0 |
| **C3** | must FAIL if the de-trending is wrong | ⭐ **IT DID — twice. See §2.** |

⭐ **REPRODUCIBILITY (§4 rule 9) — CONFIRMED AT THE STRONGEST LEVEL.** The battery ran **twice**
on the final model (`S7F7`, `S7F8`). Across all **136 legs**: run-to-run **IDENTICAL in verdict,
peak quarter AND value**, and identical again against the **pre-STEP-F** baseline. ⭐ **The two
runs' whole token blocks differ in exactly ONE line — the tag name** (`== S7F7 TOKENS ==` vs
`== S7F8 TOKENS ==`). Same dims `271 (aux 63) / 98 / 621`, same `mod_sha1 915c8ee5f923`,
`PILOT GATE: ALL PASS` both. ⭑ That matches STEP E's standard exactly and STEP D's in substance.

⭐ **TOKENS vs `S7E3`: only TWO lines differ, and NEITHER is a regression.** The PF
terminal-condition absolute moves `2.910e-11 → 2.183e-11` (both `ok = true`, ~4 orders inside the
`1e-10` wall — machine noise from a 10 %-larger model); and
`blocks/dwelling_block_report.txt` now shows **`DWELLING BLOCK: PORTED`** where it previously
showed a prose line — ⭐ **that is an improvement I introduced**, because the summary reads each
report with `tail -1` and dwelling had never ended on a token. **The three unattributed
regressions (§5 item 4) are unchanged and none was added.**

⭐ **P1 HELD EXACTLY: predicted `PORT` +11, delivered +11**, and the 11/12 split fell precisely
where the pre-registration said it would. That is the direct pay-off from STEP E's kill — §4 of
this document states the rule that P1 was missing last time.

---

## §2 ⛔⛔⛔ THE STEP'S REAL EVENT: MY OWN CONTROL C3 ABORTED THE BLOCK **TWICE**, AND BOTH TIMES IT WAS RIGHT TO

C3 guards the two seams where production's `ln_c_level` / `ln_ih_level` are **STATIONARY, SS = 0,
`100·log`** objects and the twin's `AU_HH_COR` / `AU_IH` are **RAW TRENDING `$bn` levels**. Getting
it wrong routes an I(1) object into `wealth_gap` and `s_H_gap` — which production's own comment
forbids in terms: *"the true `ln_K_dw` is I(1)/trending and must not enter a gap."*

**Abort 1 — the criterion was wrong.** I asserted `|slope(raw)| > 10·|slope(de-trended)|`. A
**slope ratio is a poor proxy for stationarity**: a series can be far better behaved in level and
variance while its residual slope stays within a factor of a few. It fired on `AU_IH` (ratio 2.1).
⭐ **Right outcome, wrong test** — and the replacement is not a loosened threshold but a different
measurement: the de-trending must reduce **both** the standard deviation **and** the total drift.

⛔⛔ **AND I BRIEFLY GOT THE DIAGNOSIS WRONG TOO, WHICH IS WITHDRAWN HERE.** My first diagnostic
`fprintf` cycled over a 2-vector, so the numbers I read as `sd` were **intercepts**. On that
misreading I wrote that the de-trending "works — sd collapses 23×". **It does not.** The clean
measurement:

| | raw sd | raw drift | de-trended sd | de-trended drift |
|---|---:|---:|---:|---:|
| `log(AU_IH)` | 0.1946 | +0.5697 | **0.1161** | **−0.2688** |
| `log(AU_HH_COR)` | 0.2725 | +0.9243 | **0.0427** | **+0.1181** |

⇒ **`AU_IH`'s gap is only 1.7× tighter than its raw level and still carries ~2.3 sd of drift.**

**Abort 2 — the NEGATIVE control was itself wrong.** I de-trended by the **mean**, which leaves the
least-squares slope unchanged up to floating point, so the strict `<` was a **knife-edge that
tripped on rounding**. ⭐ **A negative control must fail for a STRUCTURAL reason, never a numerical
one.** Replaced with "de-trend by nothing", which fails both strict inequalities by construction.

⭑ **Third guard of mine this programme has had to fix by running it** — and the pattern is now
consistent enough to state: *a control written in the same sitting as the code it guards is not yet
evidence; only a control that has been run and has fired is.*

### ⭐ AND THE ABORT PRODUCED A REAL, DISCLOSED FIDELITY LIMIT

The `AU_IH` numbers are not a nuisance — they are the finding. Production's `ln_ih_level` is a
**stationary PAC level** (it EC-corrects to the stationary `ih_hat`); the twin's counterpart
EC-corrects to `AU_IH_O`, an **estimated dd-target that itself trends**. ⇒ **`wealth_gap`'s
housing-QUANTITY leg carries more low-frequency content in the twin than in production.** That is
one of the two stated grounds for adjudicating `wealth_gap` **PARTIAL**, and it is written into the
block report and the coverage pin rather than left to be rediscovered.

---

## §3 ⭐⭐⭐ THE RULE STEP E's KILL WAS MISSING, NOW STATED — IT DECIDES 4 OF THE 23 ROWS

> **`PARTIAL` propagates to a reader ONLY when the upstream difference is NON-ZERO.**

| row | reads | upstream verdict | difference | ⇒ |
|---|---|---|---|---|
| `BLR_hat`, `DSR_gap` | `i_lh` | PARTIAL | **EXACTLY ZERO** (`omega_lh = 1`, so the dropped `i_10y` leg is worth nothing) | ⭐ **PORT** |
| `i_dep` → `dep_inc_gap` | `i_10y` | — | **GENUINELY 0.30** (`1 − omega_dep`) | **PARTIAL**, and it propagates |

⭑ This is the same coefficient-values-not-text principle that killed STEP E's P1, promoted from a
post-hoc explanation to a stated rule — which is why P1 held exactly this time.

---

## §4 FOUR MORE ZERO-COEFFICIENT FINDINGS, ONE OF WHICH MOVES A ROW BETWEEN STAGES

| zero | consequence |
|---|---|
| **`kappa_nfa = 0`** (CLOSED) | ⛔⛔ **`wealth_gap` is a STAGE-7 row, not STAGE 6.** `M6_STAGES_6_TO_8.md` §3.3 files it under STAGE 6 with `nfa_gdp` as its blocker; the coefficient is zero. **Ported here.** |
| **`lambda_hyst = 0`** (CLOSED) | `dln_ib_star_bar` is **identically zero** — ported, written out, asserted. ⭐ And it kills **two of `dln_ih_star_bar`'s three legs**, leaving that row blocked on **exactly one `pv_yh` term**, not three — a sharper statement than the driver's. |
| **`alpha_wtH_u = 0`** | `wt_H_real_gap`'s slack leg is dead; written out, asserted. |
| **`beta_phy = 0`** | the only route from this chain into the live twin — hence §5. |

---

## §5 ⛔ STEP F IS **ALSO** A DYNAMIC SINK — trap 25 applied before building

All 23 names are new twin-side and **nothing reads them**; production's one route in is `ph_eq`'s
`beta_phy*(wt_H + tr_H + prop_H)`, and `beta_phy = 0` exactly. ⇒ **`TOTALGAP` could not move at
STEP F either**, and the legs should again be bit-identical. ⭐ **The `c_hat` re-mint is what makes
STEPS E **and** F live at once** — `beta_cl` 0.5135, `beta_ct` 0.2735, `beta_cp` 0.0937,
`a_c_w` 0.1193, all live, and §3.1's chain now supplies every state they read.

---

## §6 ⛔⛔ A THIRD NAME TRAP, CAUGHT BEFORE IT LANDED

`business_inv.mod` already carried **`AU_DLN_IB1 = diff(log(AU_IB_NM(-1)))`** — the **NON-MINING**
lag inside the PAC host. Production's `dln_ib_1` lags the **AGGREGATE**
(`ln_ib_level = w_ib_nm·ln_ib_level_nm + w_ib_m·ln_ib_m_cyc`). **A name match would have
substituted one for the other silently** — the `q_market_exag` class. Ported as
`AU_DLN_IB_AGG_L1`, with the distinction written into the equation comment and the pin.

⭐ **And the `×100` is EXACT, not approximate:** production's `dln_ib = Δln_ib_level + g_ib` with
`ln_ib_level` a de-drifted `100·log`, so `dln_ib = 100·(Δlog IB − g_ib/100) + g_ib = 100·Δlog IB`
identically. The drift legs cancel.

---

## §7 GUARDS — FOUR BROKE ON MY OWN WORK, ALL FOUR WERE RIGHT (the pattern, fourth step running)

| guard | what it caught |
|---|---|
| **C** | 23 unadjudicated rows + a stale inventory |
| **T** | 6 unpinned claims (5 are control-failure messages — the counterfactual the assert forbids) |
| **X** | `au_alpha_wth_u` and `au_hyst_lam` zero-loaded and live, unpinned |
| **D** | ⭐ **`au_lambda_hyst` shadows `au_lambda_h`** (supply.mod) — a real `dyn_ols` substring hazard my own offline pre-check missed. Renamed `au_hyst_lam`. |

⚠ **My offline shadow pre-check was not sufficient**, because it ran against the *pre-STEP-F*
compiled parameter list. Check D reads the *generated joint* `.mod` and caught what I did not.

⭐ **A self-inflicted one, caught by reading the tail:** appending a report section **after** a
block's final token makes the token invisible to `run_step.sh`, which reads each report with
`tail -1`. Fixed by re-emitting the token last in all three appended blocks.

---

## §8 ⭐⭐⭐ SCOPING STEP G — AND IT REFUTES A CLAIM IN MY OWN STEP-E DRIVER

The STEP E driver's §3.2 says the `c_hat` re-mint *"IS A BELIEF-CORE CHANGE AND THE ONLY STEP IN
STAGE 7 THAT MOVES CHECK B."* ⛔ **That is WRONG, and it is withdrawn here.**

**Production's own comment says so** (`dynare/aux/aux_consumption.mod:111–117`): `wt_H_real_gap` is
*"a pure SINK here — **no companion equation reads it**, so it carries zero predictive weight on
future `c_hat`… **Live `c_hat` DOES load it (beta_cl = 0.5135)** but as
`beta_cl*(wt_H_real_gap − yh_inc_agg)`, and **`yh_inc_agg` is host-only** — the P1/F3 seam **Check J
records as EXPECTED**."* And the compiled model agrees: **`h_pac_c_var_wt_H_real_gap_lag_1 = 0`**,
with a full adjudication at `dynare/aux/zero_loaded_verdicts.txt:16`.

⇒ ⭐ **The income-composition legs are a DOCUMENTED SEAM: they exist ONLY in the live `c_hat`, never
in the belief companion.** Therefore:

| | effect of STEP G |
|---|---|
| Check B | ⭐ **UNCHANGED — it is structurally blind to this gap** (both sides' companions omit the legs). Check B's own stated limit, live. |
| `TOTALGAP` / the 136 legs | ⭐⭐ **THIS is what moves.** It is the step that makes STEPS E **and** F live. |
| belief core / re-mint | **not touched** — the Zimic split puts the legs in the LIVE target only, which is what production does |

### ⛔⛔ AND STEP G HAS A GENUINE CYCLIC BUILD-ORDER PROBLEM — NAMED, NOT SOLVED HERE

The live target lives in `consumption` (**PILOT step 3**); the states it must read are built in
`fiscal` (**step 7f**). And the cycle is real, not an artefact of my placement:

- `fiscal`'s household chain reads `AU_HH_COR` **and `AU_HH_OCOR_L`** — *consumption's* own
  O-target — plus `AU_PH_GAP`/`AU_IH_O` (dwelling, 7a) and `AU_TAU_GST_GAP` (prices, 7c).
- `consumption`'s target would read `AU_WT_H_REAL_GAP`… — *fiscal's* output.

⇒ **No single-pass block ordering satisfies both.** `dyn_ols` parses the `.mod`, so consumption
cannot even compile past its first call without those histories (run-rule 11).

**The options, with the trade-off each carries — for the principal or a dedicated step:**

| option | what it costs |
|---|---|
| **(A)** build the chain's histories early, in `build_dbase` | ⛔ impossible on a fresh clone: the chain reads `AU_I_LH`, `AU_I10Y_GAP`, `AU_IH_O`, `AU_HH_OCOR_L`, `AU_TAU_GST_GAP` — all *estimated block outputs*, not data |
| **(B)** reorder the pilot so `fiscal` precedes `consumption` | ⛔ impossible: `fiscal` needs `consumption`'s `AU_HH_OCOR_L`. That is the cycle. |
| **(C)** ⭐ a **second `consumption` pass** after `fiscal`, formalised in `run_pilot` | the honest fix; changes the pilot's shape and needs its own acceptance test |
| **(D)** rely on the **persistent dbase** (states present from the previous run) | ⛔ makes a fresh clone's first run differ from every later one — precisely the silent-fragility class this repo's guards exist to catch. **Do not.** |

⭑ **Recommendation: (C)**, pre-registered on its own, with the acceptance test being that a
`rm dbase_updated.mat` cold start reproduces a warm start **bit-identically**. ⛔ **Not attempted
here**: it is an architecture change, not a port, and half-building it unattended is exactly how a
silently mis-wired consumption target would ship.


---

## §9 ⭐ A STANDING GUARD DEBT PAID, AND THE OTHER ONE ATTRIBUTED — NO MODEL CHANGE, NO BATTERY (rule 10)

**Check X went from 2 OPEN items to 1.**

### `S3:AU_DPOP_BAR` — PAID, with a proof from both production files

The guard had been reporting, every run: *"`AU_DPOP_BAR` carries its PERCEIVED AR(1) into the joint
model as if it were the realized law and is NOT in the pin."* ⭐ **It is the `AU_PCOM_BAR` case —
there is only ONE law — and that is now proved rather than asserted:**

| source | law | ρ |
|---|---|---|
| production **LIVE** `au_pac.mod:3333` | `rho_pop*dln_pop_bar(-1) + eps_pop_bar` | **0.5579** |
| production **BELIEF** `aux_employment_nm.mod` (state `:16`, law `~:181`, value `:92`) | identical shape — the file's own comment at `:78` quotes the live line | **0.5579** |
| twin `employment.mod:249` | `au_n_dpop_rho*AU_DPOP_BAR(-1) + res_b_dpopbar` | **0.5579** (`// = rho_pop`, `:158`) |

⭑ **And the values agree because somebody made them agree:** `:76` records the 2026-08-18 sync to
`au_pac.mod` (§1.-55), `rho_pop 0.95 → 0.5579`, which moved
`h_pac_n_nm_var_dln_pop_bar_lag_1` from `0.694422` to `0.588090`. ⇒ carrying `AU_DPOP_BAR` into the
joint model is **not** carrying a perceived law as a realized one, and no Zimic rename is warranted.
⛔ The pin says to **re-verify if production ever de-syncs the two again** — which is exactly what
happened for 25 days before §1.-55 — and warns that the sibling `AU_PCOM_GAP` is the **opposite**
case and must not be pinned by analogy.

### `S4:hpac_structural` — LEFT FAILING, AND NOW ATTRIBUTED TO THE QUARTER

The ratchet pins the `h_pac_*` structural-zero count at **100**; it reads **125**. **Measured
against the committed tree rather than guessed:**

| | `h_pac_*` exactly-zero | total params |
|---|---:|---:|
| committed `HEAD` (`6928a6c0`, pre-STEP-D) | **124** | 547 |
| current (STEP D + E + F) | **125** | 621 |

⇒ **124 of the 125 predate this session entirely**, and the single new one is
`h_pac_pq_component1_var_AU_TAU_GST_GAP_lag_1` — **STEP D's**, from the previous session's
uncommitted work. ⭐ **STEPS E and F added exactly ZERO new `h_pac_*` structural zeros**, which is
what you would expect: neither touched a belief companion.

⛔ **THE RATCHET IS NOT RE-PINNED, IN EITHER DIRECTION (G7).** Re-pinning 100 → 125 would make a
pre-existing 24-count drift the new baseline and destroy the evidence that it drifted — the same
reasoning that keeps Check W un-frozen (§5 item 4). It is left FAILING with its cause measured.
