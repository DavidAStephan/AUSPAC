# PRE-REGISTRATION — M6 STAGE 7 STEP D: `tau_GST_gap`

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 6928a6c0 | twin: endo 219 (aux 62) / exo 81 / param 547 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 | MATLAB-free at time of writing -->

Driver: `research/sessions_archive/NEXT_SESSION_PROMPT.md` §3.1. Scoping: `dd_twin_m6_2026-08-28/STAGE7_SCOPING.md` §6.
**Written before any edit** (P3.a). §0 of the driver was verified line by line first; every row held.

---

## §1 ⛔⛔⛔ TWO THINGS THE DRIVER PUBLISHES ABOUT THIS ROW ARE WRONG, AND I MEASURED BOTH BEFORE EDITING

The driver §3.1 and scoping §6 agree on an instruction: *"PRE-REGISTER PERCENT … predict a Check B
ratio in `(0.5, 2.0)` against the frozen literal, and let the run refute it."* ⛔ **Neither half
survives.** Both are withdrawn here under §8 (*"when a measurement refutes something published —
including in this document — WITHDRAW IT IN THE RECORD"*).

### 1.1 ⛔⛔⛔ THE PROPOSED TEST IS INERT. IT IS ALREADY PASSING AT EXACTLY 1.000 AND THIS ROW CANNOT MOVE IT.

Three independent mechanical legs, each `[stated]`:

| # | measurement | source |
|---|---|---|
| 1 | The twin's **mint already reproduces the frozen literal**: `h_pac_pQ_nm_var_tau_GST_gap_lag_1  mint +0.0144757242650596  frozen +0.0144757242650596  |d| 3.123e-17` — and *"matched 23 of 23 frozen literals"* | `dd_twin/blocks/pQ_nm_design2_mint.txt:44` |
| 2 | The mint file is a **generated clone of production's read-only satellite**, carrying `rho_tau_GST = 0.90` and `a_pQ_GST = 0.05` verbatim. It never reads the twin's live block or the twin's data. | `pQ_nm_design2.mod:1-2, 103, 137, 231-236` |
| 3 | `build_joint` copies mint h-values into the joint **verbatim** — verified on the neighbouring slot: mint `pi_m +0.0003193509168675` vs joint `h_pac_pq_component2_var_AU_PI_M_lag_1 = 0.0003193509168674915`, identical to 16 s.f. | `consumption_joint_pf.mod:1115` |

and a fourth leg on the comparison itself: Check B's `BRIDGE_CONST` has **no entry** for
`tau_GST_gap`, so `comparable_twin_h = h_eff × 1.0` (`check_belief_fidelity.py:219-226`).

⇒ ⭐⭐⭐ **The moment the state exists in the twin, the joint slot receives `0.0144757242650596`
and the ratio is 1.000 — for ANY unit class I choose for the state's history.** The h-loading is a
function of the companion's **coefficient matrix**, not its data. A prediction of "ratio in
(0.5, 2.0)" is therefore **unfalsifiable by this row**, which is exactly what §8's *"a control shown
to FAIL"* clause exists to prevent.

⭐ **This is Check F's founding lesson arriving one level up** (§1.-190: *"Check B compares
COEFFICIENTS, never asked what the model can MOVE"*). The driver proposed to settle a **units**
question with an instrument that reads **coefficients**. It cannot.

### 1.2 ⛔⛔ AND THE CLASS ITSELF IS **FRACTION**, NOT PERCENT — FIVE READINGS TO TWO, AND PRODUCTION SAYS SO IN ITS OWN COMMENTS

The scoping tallied *"two of three readings say PERCENT"*. It counted only `tau_GST_gap`'s own two
readers plus its shock. ⭐ **It missed the tax-gap FAMILY** — three sibling rate-gaps sharing the
same `alpha_tau`, the same law shape and the same `b_G` term list.

| reader | leg | implies | strength |
|---|---|---|---|
| `b_G` `w_c = 0.55` | GST base ≈ **consumption/GDP**; `w_c` is the same parameter `b_H` uses as the consumption share | **FRACTION** | strong — an identified national-accounts share |
| `b_G` `w_bG_payg = 0.47` | production's own comment: *"PAYG **revenue base share** ~ compensation-of-employees/GDP (ABS 5206 income side)"* (`au_pac.mod:1243`) | **FRACTION** | ⭐ **`[stated]`, not inferred** |
| `b_G` `w_bG_cit = 0.20` | production's own comment: *"CIT **revenue base share** ~ corporate GOS/GDP"* (`:1244`) | **FRACTION** | ⭐ **`[stated]`** |
| `c_hat` `a_c_PAYG = −0.2387` | 1pp payroll-tax rise ⇒ −0.24 % consumption (FRACTION) vs **−24 %** (PERCENT) | **FRACTION** | strong |
| `to_gap` `a_to_stamp = 1.50` | 1pp stamp duty ⇒ −1.5 % turnover (FRACTION) vs **−150 %** (PERCENT). ⭐ A **CLOSED register item** | **FRACTION** | strong |
| `pi_c` `alpha_GST = 0.05` | cumulative CPI level effect of +1pp GST: **0.015 pp** (FRACTION) vs **1.47 pp** (PERCENT) | PERCENT | moderate |
| `eps_tau_GST` stderr 0.10 | 1sd = 10 pp (FRACTION) vs 0.1 pp (PERCENT) | PERCENT | moderate |

⇒ **Revenue/GDP = rate × base/GDP is dimensionally coherent only if the rate gap is a FRACTION**,
and production labels three of those bases as revenue base shares in its own source. **The driver's
`b_G`-is-the-odd-one-out reading is backwards: `b_G` is three of the five votes.**

⛔ **The residual tension is REAL and is NOT mine to resolve.** `pi_c`'s `alpha_GST` and the
satellite's `eps_tau_GST` stderr do fit PERCENT and do not fit FRACTION. That is a **candidate
100× defect inside production**, of the §1.-163/-164 derived-coefficient class. **Production is
READ-ONLY (§7); G5 forbids re-estimation.** It is recorded for the principal in §5 and is **not
acted on**.

### 1.3 ⭐⭐⭐ AND NONE OF IT GATES THE WORK — THE CONSTRUCTION IS UNIT-CLASS-**COVARIANT**

The reason the 100× question turns out not to block this row is structural, not lucky:

- **The history** is generated by iterating **production's own live law** on `AU_Y_GAP`, zero
  innovations — the idiom already in the repo for the sibling (`consumption.m:196-200`). Because
  `AU_Y_GAP` is FRACTION (`build_dbase.m:663`, `[stated]`) and production's `yhat_au` is FRACTION,
  the recursion `τ(t) = rho_tau_GST·τ(t−1) + alpha_tau·ygap(t−1)` emits a series in **exactly
  production's units for `tau_GST_gap`, whatever those units are.** Bridge = 1.0, derived not assumed.
- **The readers** are ported verbatim. A faithful port reproduces production including any latent
  100×; it is not this stage's business to correct production.
- **The one PERCENT-flavoured input is structurally excluded**: `eps_tau_GST` never enters, because
  the construction sets innovations to zero.

⇒ **I never have to decide the class to build a faithful twin.** That is a better answer than
picking a side, and it is why the driver's instruction is withdrawn rather than merely corrected.

### 1.4 ⛔ THE BLOCKER TEXT IN THREE PLACES IS ALSO REFUTED — *"no GST series"* WAS NEVER THE BINDING CONSTRAINT

`prices.mod:470`, `prices.m:412` and `prices_block_report.txt:126` all say
*"a_pQ_GST*tau_GST_gap is DATA (no GST series exists) … Do NOT substitute for it."*
⭐ **The sibling needs no series either.** `tau_PAYG_gap` is adjudicated `PORT` in
`coverage_inventory.csv:351` with a dependency set **identical** to `tau_GST_gap`'s
(`eps_* , yhat_au`), and its twin history is *constructed*, not sourced. This is **not** a
substitution — it is the same construction, from production's own law.

⚠ **This is the fourth absence-claim in three sessions dissolved without new data**, after the
house-price index, `q_market_exag`, and government investment. The pattern is now explicit enough
to state as a rule: *an "absence" recorded against ONE object must not be carried to a SECOND
without re-testing it against that object's own dependency set.*

---

## §2 WHAT I WILL DO — the Zimic split, to its two homes

| # | file | change |
|---|---|---|
| 1 | `dd_twin/blocks/prices.mod` | declare `AU_TAU_GST_GAP` + `AU_TAU_GST_tmp`, `res_pq_taugst` |
| 2 | " | `[name='AU_TAU_GST_GAP']  AU_TAU_GST_GAP = au_tau_gst_rho*AU_TAU_GST_GAP(-1) + res_pq_taugst;` — the **BELIEF** AR(1) the mint sees (`aux_pQ_nm.mod:208`) |
| 3 | " | `[name='AU_TAU_GST_LIVE', rename='AU_TAU_GST_tmp->AU_TAU_GST_GAP']  AU_TAU_GST_tmp = au_tau_gst_rho*AU_TAU_GST_tmp(-1) + au_tau_gst_y*AU_Y_GAP(-1) + res_pq_taugst;` — the **LIVE** law (`au_pac.mod:3345`) |
| 4 | " | add `'AU_TAU_GST_GAP'` to `var_model(esat_pq)` eqtags |
| 5 | " | add `+ au_pq_hat_gst*AU_TAU_GST_GAP(-1)` to `AU_PQ_HAT` — production's `a_pQ_GST` leg, **NO bridge** (percent-on-percent, as `a_pQ_w`) |
| 6 | `dd_twin/blocks/prices.m` | build `dbase.AU_TAU_GST_GAP` by the sibling recursion, **ABOVE** the `AU_PQ_HAT` loop and above every `dyn_ols` (traps 11, 17); add the leg to that loop; port the three params; update the report |
| 7 | `dd_twin/aux/check_belief_fidelity.py` | `'AU_TAU_GST_GAP': 'tau_GST_gap'` in the name map |
| 8 | `dd_twin/aux/coverage_inventory.csv` | regenerate; `tau_GST_gap` → `PORT` |

⚠ **Trap 18 discharged before the battery:** the only names introduced are new
(`AU_TAU_GST_GAP`, `AU_TAU_GST_tmp`, `res_pq_taugst`, `au_tau_gst_rho`, `au_tau_gst_y`,
`au_pq_hat_gst`). **Nothing is renamed or retired**, so no instrument/prose/pin can be orphaned.
Re-grepped after editing regardless.

---

## §3 PREDICTIONS

**P1 — WIRING (a confirmation, NOT a discriminator; §1.1 says so).**
Check B `pQ_nm`: states-present **95.2 % → 100.0 %**, missing **1 → 0**, REPRODUCED
**95.13 % → ≥ 99.9 %**, MEAN(LIVE) **98.3 % → ≥ 99.5 %**, and the `tau_GST_gap` slot within
`|d| < 1e-12` of `0.0144757242650596`.
⛔ **KILL:** states-present short of 100 %, or slot ratio outside `(0.99, 1.01)` ⇒ the mint→joint
mapping is not what §1.1 measured. **STOP and re-measure; do not tune.**

**P2 — IRF COST (the genuinely refutable prediction).**
The live leg `+alpha_tau*AU_Y_GAP(-1)` opens a **new** output→GST→`piQ_hat`→`pQ_nm` price channel
the twin did not have. Arithmetic bound, pre-computed: a sustained 1 % gap drives
`τ → alpha_tau·0.01/(1−rho_tau_GST) = 0.005`, contributing `a_pQ_GST·0.005 = 2.5e-4` to `AU_PQ_HAT`
against `a_pQ_w·AU_PIW_GAP ≈ 2e-1` — **a ratio of ~1e-3**.
⇒ **PREDICT: `TOTALGAP` moves by ≤ 3 and NO leg changes sign verdict.**
⛔ **KILL:** any TIER-1 sign inversion ⇒ record, stop for adjudication, **do not tune** (§1.-164).

**P3 — WALL 6 / CHECK F CLASS: the state must be able to MOVE, and its scale is the DISCLOSURE.**
`std(AU_TAU_GST_GAP) > 0` (asserted in code; a zero series mints an exactly-zero loading — Check J's
wired-and-weightless class). Predicted `std ≈ alpha_tau·std(AU_Y_GAP)/(1−rho_tau_GST)`.
⭐ **The measured std against production's own `eps_tau_GST` stderr 0.10 is what makes §1.2's
tension VISIBLE to the principal.** It is recorded, not acted on.

---

## §4 CONTROLS — each must FAIL, and one is free

**C0 (free, already observed).** The **pre-change** Check B state *is* the negative control:
`pQ_nm` states-present 95.2 %, **missing 1: `tau_GST_gap` (4.84 %)**. It **FAILS** P1. ⇒ P1's
instrument demonstrably detects this state's absence.

**C1 (one block-check, ~1 min) — the coefficient has teeth.** Set `au_pq_hat_gst = 0.5` (≠
`a_pQ_GST = 0.05`) and confirm the minted slot does **NOT** match `0.0144757242650596`.
⛔ If it matches anyway, the comparison is not reading what §1.1 measured ⇒ **STOP.**
⚠ Trap 19: C1 must be shown to **FIND** its target, not only to miss it — C0 supplies the
must-find half.

**C2 (free, in-code).** `assert(std(...) > 0)` on the constructed history — the idiom
`prices.m:140` already applies to `AU_PQ_HAT`.

---

## §5 ⚖ FOR THE PRINCIPAL — one new item, and it is about PRODUCTION, not the twin

⭐ **`tau_GST_gap` carries an internal unit inconsistency in production.** Five readers
(`b_G`×3, `c_hat`, `to_gap`) are coherent only under FRACTION — and three of those are labelled
*revenue base shares* in production's own comments. Two (`pi_c`'s `alpha_GST`, and
`eps_tau_GST`'s `stderr 0.10`) are coherent only under PERCENT. **One of them hides a 100.**
Under FRACTION, `pi_c` prices a +1pp GST rise at **0.015 pp** of cumulative CPI level where the
1999 GST introduction moved the CPI by order **3 pp**.

⛔ **Not acted on**: production is READ-ONLY, G5 forbids re-estimation, and the twin's port is
covariant to the answer (§1.3). Recorded so a later M8 re-estimation has it. **The twin does not
inherit the defect through this row**, because the constructed history excludes `eps_tau_GST`.

---

## §6 WHAT THIS STEP IS **NOT**
⛔ No re-estimation. ⛔ No ratchet re-pinned. ⛔ No production file touched. ⛔ No substitution for
a missing object. ⛔ `b_G` is **NOT** ported here — it is §3.2 of the driver and it is the other half
of the compensating pair §1.2 names; it gets its own step with §1.2 on the record first.
