# FINDINGS — M6 STAGE 7 STEP E: THE FISCAL SECTOR ACCOUNTS. COVERAGE 70 → 80, AND THE NAMED DEBT PAID.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 6928a6c0 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

Pre-registration: `PREREG_M6_S7E_FISCAL_ACCOUNTS.md` (written before any edit). Driver:
`research/sessions_archive/NEXT_SESSION_PROMPT.md` §3.1. **Nothing committed — tree left dirty for the principal.**

---

## §1 RESULT

27 rows ported: `au_pac.mod:3212–3281` (the sector-account system) plus `:2951`/`:2953`
(resource-fiscal), `:3371` (CIT) and `:3459` (the sovereign premium).

| measure | before | after |
|---|---|---|
| ⭐ Check C COVERAGE (`PORT`) | 70/377 = 18.6 % | ⭐ **80/377 = 21.2 %** |
| Check C `PARTIAL` / `UNADJUDICATED` | 26 / 249 | **43 / 222** |
| twin dims | `220 (aux 62) / 82 / 552` | ⭐ **`247 (aux 62) / 83 / 575`** (`mod_sha1 640cde2247a1` → `fb6ae4358852`) |
| Check B MEAN(LIVE) | 100.0 % / 99.9 % / 33-33 / missing 0 | **identical** |
| `TOTALGAP` / `INSIDE` / DEFECT / UNPORTED | 100 / 11 / 35 / 65 | **100 / 11 / 35 / 65 — all unchanged** |
| ⭐ the 136 IRF legs | — | ⭐⭐⭐ **IDENTICAL — verdict, peak quarter AND value. Not one leg moved.** |
| `pilot_gate` | ALL PASS | **ALL PASS** |
| guards | `B/C/D/F/L/R/S/T/V/Y` PASS; `X` 2 OPEN; `Z`(38)/`U`/`W` FAIL | ⭐ **identical** |
| PORT fidelity | — | **29 values equal production's to 1e-12; worst \|diff\| 0.000e+00** |

⭐ **REPORT TOKENS ARE IDENTICAL TO `S7D6` IN EVERY LINE BUT ONE**, and that one is the PF
terminal-condition `CORRECTNESS relres` moving `1.299e-15 → 1.181e-15` — both `true`, both ~5
orders of magnitude inside the `1e-10` wall. Machine noise from a 12 %-larger model, not a
regression. ⭐ **The three unattributed regressions the driver §5.4 preserves as evidence
(`pf_monetary_irf` DIRECTION, `tot_parking` WALL FAILURE, `PF BATTERY: ABORTED`) are UNCHANGED**,
and Check W is still deliberately not re-frozen.

⭐ **REPRODUCIBILITY (§4 rule 9), and it is the strongest result this measure has returned.** The
battery ran **twice** on the final model (`S7E2`, `S7E3`). Across all **136 legs**: run-to-run
**IDENTICAL in verdict, peak quarter AND value**, and identical again against the **pre-STEP-E**
baseline. ⭐ **The two runs' whole token blocks differ in exactly one character sequence — the tag
name itself** (`== S7E2 TOKENS ==` vs `== S7E3 TOKENS ==`); every report line, including the PF
`relres`, is byte-identical. Same `mod_sha1 fb6ae4358852`, same dims, `PILOT GATE: ALL PASS` both.

⚠ **The PF `Newton failed` and the 2394 `err. = NaN` lines are PRE-EXISTING, verified by count:**
`S7D3`, `S7D5` and `S7D6` each carry exactly **1** Newton failure and exactly **2394** NaN lines,
and so does this run. Attribution checked rather than assumed, because the failure dump lists this
step's own new variables and would otherwise read as caused by them.

⭐ **`dd_twin/blocks/fiscal.mod`'s own header ended, until today:** *"the twin has no debt, no
deficit and no tax block, so a rule reacting to any of them would be reacting to nothing. NAMED
DEBT."* **It now has all three.**

---

## §2 ⛔⛔ THE HEADLINE IS A REFUTATION OF THE WORKFLOW'S OWN ACCEPTANCE CLAUSE

`WORKFLOW_dd_twin_M6_STAGES_6_TO_8.md` §3.1: *"**Expect `TOTALGAP` to move** — this is the biggest
live block left."*

⭐ **Measured before building, and it decided the whole step's predictions: THE BLOCK IS A DYNAMIC
SINK.** None of the 27 names existed twin-side, and **no existing twin equation reads any of
them** (grep, all 27 uppercased, over `dd_twin/blocks/*.mod`: zero hits). In production the block
is very live — it escapes four ways, and **every one is closed twin-side today**:

| production route | site | twin reader present? |
|---|---|---|
| `tr_H_fisc`/`tau_G` → `tr_H_real_gap` → `c_hat` | `:2140` `beta_ct` | ⛔ **NO** — `consumption.mod:19`: the `beta_cl/ct/cp` legs *"read states the twin lacks — NOT ported"* |
| `tau_G` → `ph_eq` | `beta_phy` | ⛔ NO — and `beta_phy` is itself **exactly 0** |
| `cp_gap` → `i_10y_eh` → `s_gap` | `:2833`/`:2878` | ⛔ NO — `AU_I10Y_GAP` reads `AU_I_GAP` only; `alpha_s_rlong` is S-3 |
| `tau_CIT_gap` → `uc_k` | `:2774` `alpha_CIT` | ⛔ NO — `uc_k` is spine-blocked |

⇒ **It IS the biggest block left, and it is NOT live.** The workflow's clause is **WITHDRAWN**
(§8). A sink block makes the transition matrix block-triangular, so the sharper prediction
follows: the existing legs should be **bit-identical**, not merely same-verdict.

⭐ **AND IT IS ONE STEP FROM BEING LIVE, MEASURED NOT GUESSED:** `beta_cl = 0.5135`,
`beta_ct = 0.2735`, `beta_cp = 0.0937` are all **live and substantial** in the compiled model.
§3.2's household chain plus a `c_hat` re-mint switches this block on — and `beta_ct` reads
`tr_H_fisc` **directly**. That is the next step, and it is a belief-core change with its own
pre-registration.

---

## §3 ⭐ §2 OF THE DRIVER, DISCHARGED — THE STAGE-7 COUNT, RE-RUN

The driver: *"THE STAGE-7 PORTABILITY COUNT (62 rows / 47 portable) WAS NOT RE-RUN … the answer
is wrong in a known direction."* Re-run with both fixes of `STAGE7_SCOPING.md` §1:

| | driver (08-28 vintage) | ⭐ **re-run** |
|---|---:|---:|
| rows left | 62 | **61** (`tau_GST_gap` landed at STEP D) |
| portable | 47 | ⭐ **53** |
| blocked | 15 | **8** |

⭐ **The 8 blocked are EXACTLY §3.3's two spine chains and nothing else** — `rp_k`←`p_IB_level`
⇒ `uc_k`/`cg_k`/`uc_k_gap`/`dln_uc_k`, and `dln_c_star_bar`←`pi_c` ⇒ `ln_C_star`/`ln_C`. §3.3's
blocked table is confirmed complete. ⚠ Two of the 53 (`pv_yh`, `pv_r_lh_gap`) clear only
mechanically — the 12 `b_*` belief-VAR rows read nothing but shocks and each other — and §3.3
defers them to STAGE 8a by ruling. ⇒ **51 in STAGE-7 scope.**

### ⛔⛔ THE INSTRUMENT NOTE IS UNDER-DESCRIBED IN A **THIRD** WAY, AND BOTH NEW ERRORS FAIL PESSIMISTIC

`STAGE7_SCOPING.md` §1 records two fixes and warns that the dangerous one *"fails OPTIMISTIC"*.
Reimplementing from that text I got **22**, not 53 — and both of my errors failed the **other**
way, reporting portable rows as blocked:

| my error | effect | why the text does not prevent it |
|---|---:|---|
| treated all **92 `eps_*` shocks** as unavailable exogenous names | 53 → **22** | §1 says *"measure twin availability for production-EXOGENOUS names"* then counts **8** — the non-shock ones. **A shock is DECLARED at port time, not found**; STEP D declared `res_pq_taugst` for exactly this reason. |
| matched `pi_w_gap` → `AU_PI_W_GAP` | dropped a **present** state | the twin's name is **`AU_PIW_GAP`** — the convention drops the underscore. Needs normalised matching. |

⭑ With both corrected the method reproduces §1's measured result exactly (7 deflator LEVELs
absent, `pi_w_gap` present). ⭑ **`iad` is a NINTH non-shock exogenous name, absent from §1's list
of 8, and it IS present (`AU_IAD`)** — the list has grown since it was measured.

---

## §4 ⭐⭐⭐ THE SESSION'S REAL FINDING: **THE BLOCKER COLUMN IS TEXT, AND READING IT AS TRUTH FAILED THREE TIMES TODAY — INCLUDING IN MY OWN PRE-REGISTRATION**

`STAGE7_SCOPING.md` §2 names this class once: *"The blocker column is parsed from equation TEXT
and does not read coefficient VALUES."* ⛔ **It fired three more times in this session, in both
directions, and one of them was mine, hours after I quoted the warning.**

| # | case | text says | the VALUE says | cost |
|---|---|---|---|---|
| 1 | ⛔ **MY OWN P1** — `b_N`, `w_N`, `yf_N` classed `PARTIAL` because they *read* `i_N` | blocked by `i_10y`'s closed ruling | **`w_N_ss = 0` exactly** ⇒ the `i_N` read is multiplied by zero ⇒ the twin's object **IS** production's | **P1's kill clause fired**: predicted `PORT` +7 (band 5–9), actual **+10** |
| 2 | ⛔ **DRIVER §3.3** — *"`nfa_gdp` blocks `wealth_gap` — STAGE 6"* | `wealth_gap` reads `nfa_gdp` | **`kappa_nfa = 0` exactly** — and it is a **CLOSED item in CLAUDE.md's own list** | a STAGE-7 row wrongly assigned to STAGE 6 |
| 3 | ⭑ `ph_eq`'s `beta_phy` leg (found while mapping §2's escape routes) | `tau_G` → `ph_eq` is a live route | `beta_phy = 0` exactly | would have over-stated this port's liveness |

⭐⭐⭐ **P1's KILL IS RECORDED AS A KILL, NOT SMOOTHED AWAY.** I pre-registered `PORT +7` with a
kill band of 5–9 and delivered **+10**. The adjudication was *not* tuned back to fit the
prediction — that would be tuning to the scoreboard, which this project forbids. `PORT` is
correct for `b_N`/`w_N`/`yf_N`: §6 trap 11's condition is **satisfied** for them (the
zero-weighted leg is WRITTEN OUT and `AU_I_N_GAP` **exists** in the twin), which is precisely
the contrast with `i_lh`, adjudicated `PARTIAL` because its `i_10y` LEVEL does **not** exist and
cannot. ⇒ **The prediction was wrong; the port is right.**

⭑ **The generalisation worth carrying:** the inventory's `blocker` column is a *hypothesis
generator*, never an answer, and it fails in **both** directions — optimistic when it treats an
unknown name as available, pessimistic when it treats a zero-weighted read as a dependency.
**Every use of it must be followed by reading the coefficient.**

---

## §5 UNITS — AND A **SECOND** G20-CLASS 100× CANDIDATE INSIDE PRODUCTION

**The rule applied throughout, G20's doctrine generalised:** each regressor is bridged into
**production's own class**, then production's coefficient is applied **verbatim**. That is
unit-covariant — correct whatever class production's object turns out to be, which is exactly
what lets G20 stand un-adjudicated.

⭐ **The `dln_*` class was MEASURED, not argued.** Production `yhat_dom` (`:3110`) is
`w_c*(dln_c − g_c) + …`; the twin's existing `AU_YHAT_DOM` is
`au_w_c*(diff(log(AU_HH_COR)) − au_g_c/100) + …` — **same coefficient, regressor /100**. ⇒
production's `ln_*_level` is `100·log` and its `dln_*` are `%/q`. [stated]

### ⛔⛔ `b_H` (`:3251`) SUBTRACTS A FRACTION FROM A PERCENT INSIDE ONE BRACKET

`b_H = w_c*(yhat_au − (dln_c − g_c)) − …`. By the two measured rows, **`yhat_au` is FRACTION**
(`:2948` bridges it with an explicit `100*`) and **`(dln_c − g_c)` is PERCENT**. ⇒ a +1 pp output
gap and a +1 pp consumption-growth deviation enter `b_H` **a factor of 100 apart**.

⭑ **Handled exactly as G20 directs and NOT resolved**: each leg bridged to its own production
class, so `AU_B_H` reproduces the bracket **including the seam**. Production is READ-ONLY and G5
forbids re-estimation. **Recorded for M8 beside G20.**

### ⛔⛔ AND ONE PLACE A NAME MATCH WOULD HAVE BEEN WRONG BY A FACTOR OF 400

Production's `pcom_level` has **SS = 0** (`:3770`) — a de-drifted real price. The twin's
`AU_PCOM_L` is **RAW `log(pcom)`** (`build_dbase.m:153`), mean **+3.984970**. Reading it directly
puts `100 × 3.98 = 398 pp of GDP` into `rev_res_gap` and thence straight into `b_G`.
⇒ two visible bridges: `×100` (FRACTION→PERCENT, the direction `financial.mod`'s `au_s_tot`
documents on the same series) **and** a **DECLARED NORMALISATION** `au_pcom_norm`, set from the
data — the `au_fisc_tar_const`/`au_ig_tar_const` idiom this block already used twice.

### ⚠ A CORRECTION TO THE DRIVER'S §3.1 — the one thing it told me to get right

Driver §3.1: *"`w_c`, `w_bG_payg` and `w_bG_cit` are **TAX-BASE SHARES OF GDP** — production says
so in its own comments at `:1243` and `:1244`."* ⛔ **Those two comments cover `w_bG_payg` and
`w_bG_cit` only.** `w_c` is declared at **`:1487`**, among the **EXPENDITURE** weights beside
`w_ib`/`w_ih`/`w_g`/`w_gc`, and carries no such comment — it is the consumption expenditure share
that `b_G` **reuses** as the GST base. ⇒ **The port is unaffected** (verbatim either way, and
G20's covariance does not depend on it); **the justification is**. The 0.55 reading survives as
an inference from the expenditure share, not as a quoted production comment — and nobody should
later lean on a comment that is not there.

---

## §6 THE PRE-REGISTERED PREDICTIONS, SCORED — ONE KILL

| # | prediction | outcome |
|---|---|---|
| **P1** | `PORT` +7 (kill band 5–9); the other 20 `PARTIAL` | ⛔ **KILLED — actual +10.** See §4. The adjudication was **not** adjusted to fit. |
| **P2** | Check B unchanged | ✅ **HELD** — 100.0 % / 99.9 % / 33-33 / missing 0 |
| **P3** | ⭐ `TOTALGAP` 100 and `INSIDE` 11 unchanged — the sink finding | ✅ **HELD, and in its sharpest form**: not one of the **136 legs** moved in verdict, peak quarter **or value** |
| **P4** | `pilot_gate` ALL PASS; endo +27 | ✅ **HELD** — 220 → 247, 82 → 83, `PILOT GATE: ALL PASS` |
| **P5** | the asserted zeros < 1e-12 | ✅ **HELD** — max \|dev\| **0.000e+00** |
| ⭐ **C1** (the control, must fail if the port is inert) | `std(AU_B_G) > 0` | ✅ **PASSED — 4.281e-01.** The block is not a dead channel. |

⭐ **P5 and C1 are the same measurement with opposite required outcomes**, which is what makes C1
a control in the strict sense: an implementation that trivially zeroed everything would pass P5
and fail C1. Trap 21's distinction, built into the assertions rather than checked by eye.

---

## §7 THE THREE STRUCTURAL ZEROS — PORTED, DISCLOSED, ASSERTED

The deviation form makes visible what production's level form hides:

| object | why identically zero | status |
|---|---|---|
| `tau_F`, `tau_N` | `(1−ρ)·lag + ρ·ss` — **no shock, no driver**. Zero in every IRF, **in production too**. So are their legs in `b_F`, `yf_F`, `yf_H`, `yf_N`. | ported; asserted |
| `b_N`, `w_N` | **`w_N_ss = 0`**, already an adjudicated zero in production's Check J ratchet (`zero_loaded_pin.txt:96`) | ported; asserted |
| `yf_N` | `= −tau_N`, hence zero | ported; asserted |

⭑ Ported **verbatim and written out** rather than dropped — §6 trap 11's condition is satisfied
(the objects exist twin-side) — with `fiscal.m` asserting against the **compiled production
model** that each is still zero, and asserting `tau_F`/`tau_N`'s driverless form against the
production `.mod` **text** rather than a number. A future production change fires a gate instead
of being carried silently.

---

## §8 ⚖ WHAT IS SCOPED FOR THE PRINCIPAL AND DELIBERATELY NOT TAKEN

**Wiring `cp_gap` into `AU_I10Y_GAP`.** Production's `i_10y_eh = pv_i + tp + cp_gap` (`:2833`);
the twin's `AU_I10Y_GAP` is documented (`financial.mod:252`) as the analogue of **`pv_i` alone**.
Now that `cp_gap` exists twin-side, adding it would be a **genuine fidelity gain** — and a **LIVE
change with IRF consequences**, because `AU_I10Y_GAP` feeds `s_gap` (via `au_s_uip`) and
`AU_RKB_GAP`. ⇒ **Not taken silently inside a port step.** It needs its own pre-registration.
⛔ It does **not** unblock `alpha_s_rlong` — `i_10y_eh` remains the closed R-B3 ruling.

---

## §9 ➡ WHAT THIS SETS UP

§3.2 (the household income/wealth chain) is the next step, and it is the one that **switches this
block on**: `tr_H_real_gap`/`wt_H_real_gap`/`prop_H_real_gap`/`yh_inc_agg` plus a `c_hat` re-mint
for the `beta_cl`/`beta_ct`/`beta_cp` legs. Those weights are **live and substantial**
(0.5135 / 0.2735 / 0.0937), and `beta_ct` reads `tr_H_fisc` directly. ⭑ Being a belief-core
change, it **will** move Check B — unlike this step, which could not.
⭐ **`wealth_gap` joins that step rather than STAGE 6** (§4 case 2).
