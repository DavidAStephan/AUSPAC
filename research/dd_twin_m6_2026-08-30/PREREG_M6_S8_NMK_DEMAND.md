# PRE-REGISTRATION — M6 STAGE 8 STEP 2: **THE `nmk` "CYCLE" — AND THE ROW THAT UNBLOCKS TWELVE**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1 81c2819b66fc | repo-head 7626fdb2 | flags REGIME=0 COMFX=0 OPS=0 | written 2026-08-30 -->

## §0 ⛔⛔⛔ THE DRIVER'S §3.2 PREMISE IS FALSE — **THERE IS NO CYCLE**

`NEW_SESSION_PROMPT.md` §3.2 says the `nmk` rows form a simultaneous cycle gating 11 of 14 blocked
rows, and instructs *"PORT IT AS A BLOCK, NOT ROW BY ROW — a macro model is not a DAG."*
**Measured, two independent ways, and both say there is no cycle:**

1. ⭐⭐⭐ **THE LOOP-CLOSING EDGE IS MULTIPLIED BY ZERO.** The only edge that closes
   `dln_Q_nmk_dem -> ln_Q_nmk_dem -> yhat_nmk_dem -> dln_Q_nmk_dem` is
   `- theta_dem_nmk*yhat_nmk_dem(-1)`, and **`theta_dem_nmk = 0`** (`au_pac.mod:1678`, commented
   *"CANDIDATE 2026-08-08"*, and **already in production's own ratcheted Check-J zero set**).
   This is §4's dominant error class — the `blocker` column is TEXT, not VALUES — **case 7**.
2. ⭐⭐⭐ **AND EVEN AT A NON-ZERO COEFFICIENT IT WOULD NOT BE A CYCLE, BECAUSE IT IS A LAG.**
   The edge is `yhat_nmk_dem(-1)`. A lagged reference is predetermined; it can never create a
   simultaneity. **`make_coverage_inventory.py:178` builds `reads` with a plain token scan
   (`re.findall(r'[A-Za-z_][A-Za-z0-9_]*', rhs)`) that records NO lag information**, so
   `yhat_nmk_dem(-1)` is indistinguishable from a contemporaneous read.

⭐ **MEASURED CONSEQUENCE — ONE LAG-BLIND EDGE WAS REPORTING TWELVE ROWS BLOCKED.** Re-running the
driver's own §3.3 closure with contemporaneous edges only:

| | driver §3.3 (lag-blind) | lag-aware |
|---|---|---|
| unadjudicated in 8b | 39 | 39 |
| **reachable** | 25 | **36** |
| **blocked** | 14 | **3** |

The 3 genuinely blocked are `dln_y_star_nm`, `ln_QN_nm_cyc`, `pi_Q_m`. The 12 that were not blocked
at all: `ln_Q_nmk_dem yhat_nmk_dem ln_Q_nmk dln_Q_nmk ln_N_nmk ln_Q_E yhat_E sd_gap ln_Q
ln_Q_nonfarm ln_N_nonfarm dln_prod_nf`.

⚠ **A COUNT I PUBLISHED MID-STEP AND THEN REFUTED MYSELF.** I first measured "20 rows blocked only
through lagged edges, 16 of them on their OWN lag". **That was wrong** — my scan did not exclude the
LHS, which `make_coverage_inventory.py` already does (`t != lhs`, line 179). Re-measured against the
inventory's own semantics the answer is **11**, of which **5 are `pv_*` rows blocked on `b_*`
belief-VAR states — correctly excluded regardless of lag**, since a MINT row is not available as a
live read (driver §3.4). **The genuinely affected set is 6**: `de_level`, `dln_Q_nmk_dem`,
`dln_m_e`, `dln_m_ne`, `e_level`, `inc_out_gap`. Only `dln_Q_nmk_dem` is in 8b — and it alone
accounts for the whole 24 -> 36 swing.

## §1 SCOPE — **ONE EQUATION, TWO PIN ROWS, DELIBERATELY UNWIRED**

`dln_Q_nmk_dem` is **portable now: zero contemporaneous blocking reads.** All ten demand growth
rates it reads are adjudicated. It is the single highest-leverage row in STAGE 8b.

⭐ **THE TWIN'S OWN IDIOM FOR THIS EXACT EQUATION FAMILY ALREADY EXISTS** and settles the design.
`supply.mod:773` carries `AU_Q_NM_DEM_L`, the **market sibling** — production's `dln_Q_nm_dem` and
`ln_Q_nm_dem` **fused into one accumulator**, which is why the pin carries `dln_Q_nm_dem | PORT`
*and* `ln_Q_nm_dem | DDFORM` against it. The non-market row is written the same way:

```
[name='AU_Q_NMK_DEM_L']
AU_Q_NMK_DEM_L = AU_Q_NMK_DEM_L(-1)
  + au_w_c*( au_n_cnr*(AU_DLN_C - au_g_c/100)
           + au_s_crent*(au_n_crent - au_n_cnr)*AU_K_DW_USE )
  + au_w_ib*au_n_ib*( (diff(log(AU_IB)) - au_g_ib/100) - au_w_ib_m*diff(log(AU_IB_M)) )
  + au_w_ib*au_phi_mcapex_nmk*au_w_ib_m*diff(log(AU_IB_M))
  + au_w_ih*au_n_ih*(diff(log(AU_IH)) - au_g_ih/100)
  + au_w_gc*au_w_nm_g*(diff(log(AU_G)) - au_g_g/100)
  + au_w_gi*au_n_gi*(diff(log(AU_IG)) - au_g_g/100)
  + au_w_x*( au_n_xoth*(diff(log(AU_X)) - au_g_x/100)
           + au_w_x_res*(au_n_xres - au_n_xoth)*AU_X_RES_USE
           + au_w_x_ag_val*(au_n_xag - au_n_xoth)*AU_X_AG_USE )
  + au_w_qn_nmk*au_g_y/100;
```

⭐ **A SECOND EXACT MINING-CAPEX CANCELLATION, AND IT IS WRITTEN OUT ANYWAY.**
`n_ib == phi_mcapex_nmk == 0.021478928388` to every digit, so the two `dln_ib_m` legs **annihilate
exactly** and `dln_ib_m` drops out of production's own equation. This is the same structure the
market sibling records for `phi_mcapex_dom == m_ib`. **Both legs are written, present and
self-cancelling**, so Check J's class stays visible and the equation is already right if production
ever separates the two values.

⛔ **THE `theta_dem_nmk` LEG IS DROPPED, NOT WRITTEN OUT, AND THAT COSTS THE ROW ITS `PORT`.**
The market sibling *writes* its `- au_theta_dem*AU_YHAT_NM_DEM(-1)` because `AU_YHAT_NM_DEM` exists.
`AU_YHAT_NMK_DEM` **does not exist yet**, so the leg cannot be written. **Trap 11's boundary:
write a structural zero OUT when both objects exist; DROP it only when one cannot — and a dropped
leg makes the row `PARTIAL`.** Followed exactly.

## §2 PREDICTIONS

| # | prediction | kill clause |
|---|---|---|
| **P1** | **ZERO of 136 parity legs moves** — no verdict, no sign, no peak. The equation is a pure accumulator that **nothing reads**. | If ANY leg moves, the row is wired and the port is wrong — revert. |
| **P2** | `mod_sha1` **changes** and the joint-model counts move by **+1 endo** (`AU_Q_NMK_DEM_L`), **+0 exo**, **+8 param**. ⭐ **`aux` NOT PREDICTED** — it is a preprocessor outcome and guessing it has been the only wrong number in a pre-registration twice. | If endo moves by anything but +1, a name leaked. |
| **P3** | ⚠ **CLAUSE AMENDED BEFORE THE RESULT** — as first drafted this read "COVERAGE 104 -> 105" and then contradicted itself in its own next sentence. The correct prediction: **COVERAGE DOES NOT MOVE, 104 -> 104.** Neither row is coverage — `dln_Q_nmk_dem` lands `PARTIAL` (the dropped `theta_dem_nmk` leg, plus PARTIAL inputs) and `ln_Q_nmk_dem` lands `DDFORM` (the accumulation half, on the market sibling's precedent). PARTIAL **59 -> 60**, DDFORM **14 -> 15**, UNADJUDICATED **159 -> 157**. | If COVERAGE moves at all, I have mis-stated a class. |
| **P4** | Check B **unchanged** (100.0 / 99.9 / sign 33-33 / missing 0) — no belief vector is touched. Check F frozen stays **2**. | |
| **P5** | `TOTALGAP` **99** and `INSIDE` **12**, both AT pin, for the ninth consecutive step. | |

⭐ **P1 IS THE POINT OF TAKING AN UNWIRED ROW** (trap 25): "no leg moves" is only a *falsifiable*
prediction when the row is inert by construction, and it has now been predicted and confirmed six
times running while `mod_sha1` changed each time.

## §3 CONTROLS — **run before written down (rule 26), structural (trap 40)**

- **C1 — the eight new coefficients land production's values.** `assert(abs(pval(x) - pprod(y)) < 1e-12)`
  for each. ⭐ `au_n_gi` is **NOT** among them: it **already exists at production's exact
  `0.019174845957`** (trap 41 — an absence claim that would have been false), so it is *re-asserted*,
  not set.
- **C2 — UNWIRED, asserted STRUCTURALLY.** Every non-comment line of `supply.mod` mentioning
  `AU_Q_NMK_DEM_L` must be its declaration, its `[name=...]` tag, its own LHS, or one of its
  continuation lines. Measured on **code lines only** (trap 22: `splitlines` + strip `//`).
- **C3 — THE SELF-ASSERTING DEBT GUARD.** ⭐ The dropped `theta_dem_nmk` leg must not be forgotten:
  **assert `AU_YHAT_NMK_DEM` does NOT yet appear in `supply.mod`.** The day it is built this control
  **FIRES**, and its message says to restore the leg. A dropped term that nothing watches is exactly
  how a `PARTIAL` silently outlives its cause.
- **C4 — the cancellation is REAL and both legs are PRESENT.** Assert
  `pprod('n_ib') == pprod('phi_mcapex_nmk')` **and** that the equation text contains both
  `au_n_ib*(` and `au_phi_mcapex_nmk*`. ⚠ If production ever separates the two values this control
  still passes and the equation is still right — it guards the *writing-out*, not the equality.
- **C5 — the accumulator accumulates.** `std(AU_Q_NMK_DEM_L) > 1e-8` on history (the `> 0` form:
  this is a LIVE object with data behind it, so a zero would be a dead channel, not a derived zero —
  trap 29's boundary).

**NEGATIVE CONTROL, MEASURED FIRST:** C3 was run against the current `supply.mod` before being
written here — `AU_YHAT_NMK_DEM` occurs **0 times**, so C3 passes now and is armed for the future.
C4's equality was run: `n_ib == phi_mcapex_nmk` returns **True**.

## §4 WHAT THIS STEP DOES NOT DO

⛔ **The rest of the chain is NOT built** — `ln_nmk_resid`, `ln_QN_nmk`, `yhat_nmk_dem`, `ln_Q_nmk`,
`dln_Q_nmk`, `ln_N_nmk`. Reasons, stated rather than implied:
- `ln_QN_nmk` reads `ln_QN_cyc`, which is **SUBST** (`AU_YSTAR_L`, five-way vs two-way potential), so
  it is a **design question, not a port** — and it is the pivot the whole tail hangs on.
- `yhat_nmk_dem` and `yhat_nmk_gap` **share production's `eps_nmk` shock** (`au_pac.mod:3187-3188`
  says so explicitly). The twin's container **forbids one shock in two equations** and needs a
  **shared carrier** (the `AU_EPS_Q` pattern from M5 STEP D). That is a known, named trap and it
  deserves its own step rather than being discovered inside a seven-equation edit.
- `ln_N_nmk` reads `dln_lambdaN`, pinned **SUBST** — so it lands `PARTIAL` at best, and it is the
  **only IRF-moving row in the chain** (G12 keeps its Tier C wiring out).
⛔ No ratchet re-pinned (G7). ⛔ Production READ-ONLY.
