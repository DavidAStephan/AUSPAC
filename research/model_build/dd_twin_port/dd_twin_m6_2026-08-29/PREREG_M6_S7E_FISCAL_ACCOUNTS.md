# PRE-REGISTRATION — M6 STAGE 7 STEP E: THE FISCAL SECTOR ACCOUNTS

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: endo 220 (aux 62) / exo 82 / param 552 | mod_sha1 640cde2247a1 | repo-head: 6928a6c0 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

**Driver:** `research/sessions_archive/NEXT_SESSION_PROMPT.md` §3.1. **Written BEFORE any edit** (§8, P3.a).

---

## §0 WHAT §2's RE-RUN ACTUALLY RETURNED — the driver's blocker, discharged first

The driver §2 said the STAGE-7 count *"(62 rows / 47 portable) WAS NOT RE-RUN … the answer is
wrong in a known direction."* It has now been re-run with **both** fixes of `STAGE7_SCOPING.md` §1.

| | driver (2026-08-28 vintage) | ⭐ **re-run, 2026-08-29** |
|---|---:|---:|
| STAGE 7 rows left | 62 | **61** (`tau_GST_gap` landed at STEP D) |
| portable | 47 | ⭐ **53** |
| blocked | 15 | **8** |

⭐ **The 8 blocked are EXACTLY §3.3's two spine chains, and nothing else:**
`rp_k`←`p_IB_level` ⇒ `uc_k`, `cg_k`, `uc_k_gap`, `dln_uc_k`; and `dln_c_star_bar`←`pi_c` ⇒
`ln_C_star`, `ln_C`. ⇒ **§3.3's blocked table is confirmed complete and no row was mis-filed.**

⚠ **Two of the 53 are portable only MECHANICALLY:** `pv_yh` and `pv_r_lh_gap` clear because the
12 `b_*` belief-VAR rows read nothing but shocks and each other, so the closure admits the whole
block. **§3.3 defers them to STAGE 8a by ruling.** ⇒ **51 rows are in STAGE-7 scope.**

### ⛔⛔ AND THE INSTRUMENT NOTE IS UNDER-DESCRIBED IN A **THIRD** WAY

`STAGE7_SCOPING.md` §1 records two fixes. Reimplementing from that text I got **22**, not 53,
and both extra errors fail **PESSIMISTIC** (they report portable rows as blocked — the opposite
direction to the one §1 warns about):

| my error | effect | why the text does not prevent it |
|---|---:|---|
| treated all **92 `eps_*` shocks** as unavailable exogenous names | 53 → **22** | §1 says *"measure twin availability for production-EXOGENOUS names"* and then counts **8**. The 8 are the non-shock names. **A shock is DECLARED at port time, not found** — STEP D declared `res_pq_taugst` for exactly this reason. |
| matched `pi_w_gap` → `AU_PI_W_GAP` | dropped a **present** state | the twin's name is **`AU_PIW_GAP`** — the convention drops the underscore. Needs normalised matching. |

⭑ With both corrected the method reproduces §1's own measured result exactly: **7 deflator LEVELs
absent, `pi_w_gap` present**. ⭑ **`iad` is a NINTH non-shock exogenous name, not in §1's list of 8,
and it IS present (`AU_IAD`)** — the list has grown since it was measured.

---

## §1 SCOPE — 27 rows, the whole sector-account system

**Two SCC blocks** (`STAGE7_SCOPING.md` §1, re-confirmed by §0's run):
`b_G · tau_G · w_G` and `tau_G_res · w_G_res`. Plus, from the driver's §3.1 list and the
`au_pac.mod:3212–3281` system they close over:

`i_F i_G i_H i_N` · `yf_F yf_G yf_H yf_N` · `tau_F tau_N tau_G` · `b_F b_G b_H b_N` ·
`w_F w_G w_H w_N` · `w_G_res tau_G_res tr_H_fisc b_ROW` · `rev_res_gap gov_debt_res
tau_CIT_gap cp_gap`.

**Home:** `dd_twin/blocks/fiscal.{mod,m}`. ⭐ That block's own report ends *"NAMED DEBT:
production's fiscal RULE is not ported. The twin has no debt, no deficit and no tax block, so a
rule reacting to any of them would be reacting to nothing."* **This step pays that named debt.**

---

## §2 ⭐⭐⭐ THE FINDING THAT SETS THE PREDICTIONS: THIS BLOCK IS A **DYNAMIC SINK**

**Measured, not assumed** — none of the 27 names exists twin-side, and **no existing twin equation
reads any of them** (grep over `dd_twin/blocks/*.mod`, all 27 uppercased: zero hits).

In **production** the block is very live — it escapes through four routes:

| route | production site | is the twin's reader present? |
|---|---|---|
| `tr_H_fisc`, `tau_G` → `tr_H_real_gap` → `c_hat` | `:2140` `beta_ct`/`beta_cl` | ⛔ **NO** — `consumption.mod:19` says the `beta_cl/ct/cp` legs *"read states the twin lacks — NOT ported"* |
| `tau_G` → `ph_eq` | `beta_phy` | ⛔ NO — `ph_eq` landed but reads the twin's own target |
| `cp_gap` → `i_10y_eh` → `s_gap` | `:2833`/`:2878` | ⛔ NO — the twin's `AU_I10Y_GAP` reads `AU_I_GAP` only; `alpha_s_rlong` is **S-3, not ported** |
| `tau_CIT_gap` → `uc_k` | `:2774` `alpha_CIT` | ⛔ NO — `uc_k` is spine-blocked (§3.3) |

⇒ ⭐ **In the twin the block READS live objects and WRITES to nothing live.** It is a dynamic
sink — precisely production's own status for `rev_res_gap`/`gov_debt_res` (*"reporting in
substance, but NOT tagged report-only: `gov_debt_res` carries a self-lag"*), generalised.

⛔⛔ **THIS REFUTES THE ACCEPTANCE CLAUSE OF `M6_STAGES_6_TO_8.md` §3.1**, which says
*"**Expect `TOTALGAP` to move** — this is the biggest live block left."* It is the biggest block
left; it is **not live in the twin**, and it cannot move `TOTALGAP` in isolation. The workflow's
expectation is **withdrawn here** (§8) and P3 below is the test that decides it.

⭑ **What would make it live is §3.2 plus a `c_hat` re-mint** (the `beta_cl/ct/cp` legs), which is a
belief-core change and therefore a **separate step with its own pre-registration**. Named so the
next reader does not expect it here.

---

## §3 UNITS — every regressor bridged into **PRODUCTION's own class**, then production's coefficient verbatim

⭐ **The rule, and it is G20's doctrine generalised:** a faithful port reproduces production's
object *in production's units*, so each twin regressor is bridged to its production counterpart's
class and the coefficient is then applied **unchanged**. This is unit-covariant: it is correct
whatever class production's own object turns out to be, which is what lets G20 stand un-adjudicated.

| production read | class | twin object | class | bridge |
|---|---|---|---|---|
| `yhat_au` | FRACTION | `AU_Y_GAP` | FRACTION | ⭐ **none** (`build_dbase.m:663`; STEP D's finding) |
| `tau_GST_gap`, `tau_PAYG_gap` | (G20, unresolved) | `AU_TAU_GST_GAP`, `AU_TAU_PAYG_GAP` | same by construction | ⭐ **none** |
| `dln_c/ib/ih/g/ig − g_*` | **PERCENT** | `diff(log(AU_·)) − au_g_·/100` | FRACTION | ⭐ **×100** |
| `pcom_level` | **PERCENT** | `AU_PCOM_L` | FRACTION (`build_dbase.m:153` `log(pcom)`) | ⭐ **×100** |
| `i_10y` | PERCENT **LEVEL** | `AU_I10Y_GAP` | PERCENT **GAP** | deviation form — see §4 |

⭐ **The `dln_*` class is MEASURED, not argued:** production `yhat_dom = w_c*(dln_c − g_c) + …`
(`:3110`) against the twin's existing `AU_YHAT_DOM = au_w_c*(diff(log(AU_HH_COR)) − au_g_c/100) + …`
— **same coefficient, regressor /100.** ⇒ production's `ln_*_level` is `100·log` and its `dln_*`
are `%/q`. [stated]

### ⛔⛔ A **SECOND** G20-CLASS 100× CANDIDATE, INSIDE A ROW THIS STEP PORTS — NOT ACTED ON

`b_H` (`:3251`) is `w_c * (yhat_au − (dln_c − g_c)) − …`. By the two measured rows above,
**`yhat_au` is FRACTION and `(dln_c − g_c)` is PERCENT, and they are subtracted inside one
bracket.** A +1 pp output gap and a +1 pp consumption-growth deviation therefore enter `b_H` a
factor of 100 apart.

⭑ **Handled exactly as G20 directs and NOT resolved:** each leg is bridged to its own production
class, so the twin's `AU_B_H` reproduces production's bracket **including the seam**. Production is
READ-ONLY, G5 forbids re-estimation. ⇒ **Recorded for M8 alongside G20**, not fixed here.

---

## §4 THE DEVIATION-FORM DECISION, AND WHAT IT MAKES VISIBLE

The twin is a deviation model. Production carries `tau_*`, `w_*`, `i_*` as LEVELS with non-zero
steady states, so they port as deviations (`AU_TAU_G_GAP` = `tau_G − tau_G_ss`, etc.). ⭑ The
`i_*_prem` constants are **pure level shifts and cancel**, so `i_F/i_G/i_H/i_N` collapse to **one
identical law** in deviation form — disclosed rather than four copies pretending to differ.

⭐ **The product `(i_G − (i_ss+tp_ss))/100 · w_G(-1)` is written OUT IN FULL** as
`AU_I_G_GAP/100 * (au_w_G_ss + AU_W_G_GAP(-1))`, not collapsed to its first-order term. Production
solves at `order=1` where the cross-product vanishes, but the twin also runs a **perfect-foresight**
leg where it does not; writing it in full is exact in both.

### ⭐⭐⭐ THREE STRUCTURAL ZEROS THE DEVIATION FORM MAKES UNMISSABLE — PORTED, DISCLOSED, ASSERTED

| object | why it is identically zero | status |
|---|---|---|
| `tau_F`, `tau_N` | `tau_· = (1−ρ)·tau_·(-1) + ρ·tau_·_ss`. **No shock, no driver.** From SS the deviation is 0 forever — in production's IRFs too. | port; assert 0 |
| `b_N` | `b_N = (i_N − …)/100 · w_N_ss` and **`w_N_ss = 0`** | port; assert 0 |
| `w_N` | `w_N = ρ·w_N(-1) + (1−ρ)·w_N_ss + b_N`, both legs 0 | port; assert 0 |

⭑ `w_N_ss = 0` is **already in production's Check J zero ratchet** (`zero_loaded_pin.txt:96`) — an
adjudicated zero, not a new defect. What is new is its *consequence*: `b_N`, `w_N` and the
`tau_F`/`tau_N` legs of `b_F`, `yf_F`, `yf_H`, `yf_N` are inert channels. ⛔ **Ported verbatim with a
LIVE assertion that each is still zero** — the `uc_h_gap` precedent (*"port it zero-weighted with a
live assertion that it is still zero"*), so a future production change fires the gate instead of
being carried silently.

---

## §5 PREDICTIONS — falsifiable, with kill clauses

| # | prediction | kill clause |
|---|---|---|
| **P1** | **COVERAGE `PORT` rises 70 → 77 (+7)**: only `tau_F`, `tau_N`, `tau_CIT_gap`, `rev_res_gap`, `gov_debt_res`, `tau_G_res`, `w_G_res` are `PORT`. The other **20 are `PARTIAL`**, all inheriting `i_10y`'s closed ruling through `i_*`. `PARTIAL` 26 → 46. | `PORT` gain outside **5–9**, or any of the 20 claimed `PORT` |
| **P2** | **Check B UNCHANGED** — MEAN(LIVE) 100.0 % / 99.9 %, sign 33/33, missing 0. None of the 27 is a belief state of the six PAC blocks. | any movement |
| **P3** | ⭐ **`TOTALGAP` UNCHANGED at 100 and `INSIDE` at 11** — the §2 sink finding. **This is the prediction that decides §2 against the workflow's stated acceptance.** | any movement ⇒ §2 is wrong and something live was wired; STOP and attribute before landing |
| **P4** | `pilot_gate` **ALL PASS**; joint model solves; `endo` rises by **27** | any gate token regression |
| **P5** | `AU_TAU_F_GAP`, `AU_TAU_N_GAP`, `AU_B_N`, `AU_W_N` are **< 1e-12 in absolute value at every simulated date** | any non-zero ⇒ a driver leaked in; the port is wrong |

### ⭐ THE CONTROL, AND IT MUST **FAIL** (§8) — trap 21, applied

**C1: `AU_B_G` must NOT be identically zero.** It reads `AU_Y_GAP`, `AU_G`, `AU_IG`,
`AU_TAU_GST_GAP` and `AU_TAU_CIT_GAP`, every one of which moves. ⛔ **If `AU_B_G` comes back
`0.000e+00` the joint model is REPLAYING it from the dbase because its equation was not
cherrypicked** — which is exactly trap 21/22, the defect STEP D shipped and Check S caught.
⭑ **A zero here is a failed port, not a perfect one.** Required: `std(AU_B_G) > 0` **and** the
solved residual non-zero.

⭑ C1 is a control in the strict sense: **P5 and C1 are the same measurement with opposite required
outcomes**, so an implementation that trivially zeroed everything would pass P5 and fail C1.

---

## §6 WHAT THIS STEP DOES **NOT** DO
⛔ Does not adjudicate G20, nor the new `b_H` 100× candidate (§3) — both are **M8**.
⛔ Does not wire `cp_gap` into `AU_I10Y_GAP`. Production's `i_10y_eh = pv_i + tp + cp_gap`, and the
twin's `AU_I10Y_GAP` is documented as the analogue of **`pv_i`** only. Adding `cp_gap` would be a
real fidelity gain **and a LIVE change with IRF consequences** (it feeds `s_gap` and `AU_RKB_GAP`).
⭐ **Scoped and left for the principal**, not taken silently inside a port step.
⛔ Does not touch `dynare/` (READ-ONLY), re-estimate (G5), or re-pin a ratchet (G7).
