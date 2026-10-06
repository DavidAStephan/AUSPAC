# PRE-REGISTRATION — **D2: the mining-investment wage spillover into `AU_WAGE_PC`**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: d3b2bcfd (tree dirty, previous session's SCC0 work) | twin: endo 304 (aux 64) | orig_endo 240 | exo 108 | param 662 | mod_sha1 739c32df9895 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 -->

Driver: `research/sessions_archive/NEW_SESSION_PROMPT.md` §3 row **D2**. Method: `DEEP_PUSH_dd_twin_M6_STAGE8.md`
§5/§6/§10. Written **before** any edit to `dd_twin/`.

---

## §1 THE OBJECT

Production, `dynare/au_pac.mod:2707` (the wage Phillips curve, `pi_w`, **%/q**):

```
pi_w = lambda_w*pi_w(-1) + gamma_w*pi_c - kappa_w*pv_u_gap + (1-lambda_w-gamma_w)*pibar_au
     + (1-lambda_w)*dln_prod
     + kappa_spill * share_n_m * (100*(dln_ib_m - dln_k_m))            <-- THIS LEG
     - lambda_rw*rw_gap(-1) - lambda_rw_lvl*ln_rw_level(-1) + eps_w
```

`kappa_spill = 0.3908` (`:1692`, param #109) and `share_n_m = 0.02` (`:1587`, param #70), **both
compiled, neither zero** `[stated — model_facts.py, mod-sha1 8115287]`. Product **0.007816**.

The twin's `AU_WAGE_PC` (`dd_twin/blocks/wages.mod:117`) carries every other term and **not this
one**. `coverage_map_pin.txt:105` already names it as the reason `pi_w` is `PARTIAL` (M6 STAGE 8
STEP 1's audit). This is §6.1's **inverse error class**: a NON-ZERO production coefficient proving a
twin leg missing.

### §1.1 ⛔ THE ABSENCE IS ESTABLISHED ON **VALUES**, NOT NAMES (§6.2)
Searching all **662** compiled twin parameters (`twin_model_object.json`, `mod_sha1 739c32df9895`)
for `0.007816`, `0.3908` and `0.02` returns **nothing** `[stated]`. Name-absence alone would not have
settled it; the twin renames and pre-multiplies.

### §1.2 BOTH INPUTS ARE ALREADY LIVE ENDOGENOUS IN THE JOINT MODEL `[stated]`
`AU_IB_M` (`mining.mod:367`, the mining PAC host) and `AU_DLN_KM` (`mining.mod:329`) are both
`endo=True` in `twin_model_object.json`, and neither is one of Check F's two frozen states
(`AU_G_GAP`, `AU_PI_M`).

---

## §2 ⚖ TWO AMENDMENTS TO THE DRIVER, MADE **BEFORE** THE RESULT

**A1. THE DRIVER'S D2 TRAP IS FALSE. `AU_WAGE_PC` IS NOT A PAC HOST, SO RULE 14 DOES NOT BIND.**
`NEW_SESSION_PROMPT.md` §3 says *"⛔ `pi_w` **IS a PAC host** ⇒ rule 14: every new term must be
`param*var`. `p1*p2*A` and `p*(A−B)` are REJECTED"*, and `DEEP_PUSH…§4`'s D2 row says the same.
**Measured `[stated]`:**
* `wages.mod` contains **no** `pac_model` and no `pac_expectation`. Its only `var_model` is
  `eqtags = ['AU_W_O']`, which does **not** contain `AU_WAGE_PC`.
* The **whole joint model** `dd_twin/model/consumption_joint.mod` has exactly **one** PAC host,
  `pac_mining` (`:1745`/`:1749`). The wage equation at `:2040` is an ordinary equation.
* `wages.mod`'s own header states it: *"WHY THIS BLOCK IS NOT A PAC HOST ANY MORE"* (rule P58).

⇒ `param*(expr)` is legal here, and rule 14's own escape clause applies verbatim: *"Check whether
the equation IS a host."* I take the **direct, term-for-term** form rather than pre-multiplying.

**A2. D2 DOES *NOT* CLOSE `pi_w`'s `PARTIAL`, AND BOTH DRIVERS SAY IT DOES.**
`coverage_map_pin.txt:105` — written by the audit that created D2 — names **TWO** differences, and
D2 is only the first. The second is *"production's `-kappa_w*@{WAGE_PV}` (kappa_w = 289.8781) is
replaced by a one-lag `au_w_slack*AU_U_GAP(-1)`"*, the **belief-architecture row**, deliberately and
separately disclosed in `wages.mod`'s header. ⇒ **`pi_w` stays `PARTIAL` and COVERAGE does not
move.** D2's value is **fidelity in a live channel**, not coverage. Recorded here so the step is not
scored against a payoff it cannot deliver (`DEEP_PUSH…§10`: *"say which parts you are NOT
predicting"*).

---

## §3 THE EDIT

### §3.1 Unit algebra — **the ×100 and the ÷100 cancel exactly, so there is NO net bridge**
Production's `pi_w` is **percent**/q; the twin's LHS `diff(log(AU_W))` is a **fraction**, i.e.
`pi_w/100`. Production's leg is `0.007816 * 100 * (dln_ib_m - dln_k_m)` with the bracket in
fractions. Dividing by 100 for the twin's class leaves **`0.007816 * (dln_ib_m - dln_k_m)`**.
⇒ the twin's coefficient is `kappa_spill*share_n_m` **unrescaled**. A `/100` here would be a 100×
error and a `*100` a 10 000× one.

### §3.2 The de-drift — **required, and it is `mining.mod:329`'s own idiom**
Production's `dln_ib_m` has SS **0** (`:2401` puts the drift in the level, `ln_ib_m_level(-1) +
dln_ib_m + g_y`). The twin's `diff(log(AU_IB_M))` is the **trending** growth, SS `au_g_y/100`.
`mining.mod:329` already de-drifts it exactly this way inside the PIM:
`(au_delta_k_m + au_g_y/100)*(diff(log(AU_IB_M)) - au_g_y/100)`.
Omitting the `- au_g_y/100` would add a **constant `0.007816*0.0075` to steady-state wage
inflation** — a growth-neutrality break, not a rounding matter.

### §3.3 The term, as it will be written
```
+ au_wage_mspill*(diff(log(AU_IB_M)) - au_g_y/100 - AU_DLN_KM)
```
`au_wage_mspill = kappa_spill*share_n_m`, both READ from `model_object.json` (never typed);
`au_g_y = g_y`, read the same way (`mining.m:30` is the precedent). `AU_IB_M` and `AU_DLN_KM` are
declared **`varexo` in `wages.mod`** (trap 35 — a block compiles against its own `.mod`; `AU_PROD_TR`
and `AU_PQ` are already varexo here, and `supply.mod` already writes `diff(log(AU_IB_M))` against a
`varexo` `AU_IB_M`, so the construction is proven). ⭑ **No cherrypick change**: no new equation.

⚠ **THE NAME WAS CHANGED BEFORE THE FIRST RUN, ON CHECK D's DANGEROUS DIRECTION.** The obvious
`au_w_mspill` **contains the live parameter `au_w_m`** (`supply.mod:294`, 0.23) — short-inside-long,
which is the direction `dyn_ols` resolves by substring, and `wages.m` runs `dyn_ols`. Checked
against all 662 compiled twin parameter names before writing the equation; `au_wage_mspill` has **no
substring relation in either direction**. `au_g_y` likewise has none.

⚠ `wages.m` runs `dyn_ols` (trap 13). Both new varexo already carry full history in
`dbase_updated.mat` — `build_dbase.m` supplies `AU_DLN_KM` and `mining.m:143` reads it — and `mining`
runs at pilot step 5, `wages` at step 7d.

### §3.4 The false claim being retired
`wages.mod`'s header and `wages_block_report.txt` both assert
`kappa_spill*share_n_m … -> NOT PORTED: no mining capital stock in the twin (S-3(d))`.
**That is false**: `AU_DLN_KM`, `AU_DLN_KM_L1..L15` and `AU_KM_L` are all live in `mining.mod`, and
`mining.m:139` says in as many words *"which the twin already ports as production's `dln_k_m`"*.
Both sentences are rewritten, not merely supplemented.

---

## §4 PREDICTIONS — falsifiable, and what I am **not** predicting

| # | prediction | how it is killed |
|---|---|---|
| **P1** | The channel is **LIVE**: **≥ 1** of the 136 parity legs changes by more than the solver floor. | 0 legs move ⇒ the leg is inert; I must then explain why a 0.0819-sd driver on a 0.0078 coefficient mints nothing. |
| **P2** | The **largest** leg moves are on **`eps_tot_perm`** (the permanent terms-of-trade shock), because it is the shock that moves mining capex most. | the biggest movers are on a shock with no mining-capex channel. |
| **P3** | The effect is **SMALL**: on history the leg has sd **0.000640 fraction/q = 0.064 pp/q** of wage inflation `[stated, computed from dbase_updated.mat]`. No leg's `dq` should move by more than ~1 quarter and no verdict should flip from INSIDE to DEFECT. | a verdict flips INSIDE → DEFECT, or a gate wall fires. |
| **P4** | **COVERAGE stays 111** and `pi_w` stays `PARTIAL` (§2 A2). Check C's UNADJUDICATED stays 150. | either moves. |
| **P5** | `param` **662 → 664** (`au_wage_mspill`, `au_g_y`); `endo`/`exo`/`orig_endo` **unchanged**; `mod_sha1` changes. ⚠ **`aux` NOT predicted** — it is a preprocessor outcome (§1's standing warning). | any other count moves. |

**NOT predicted, deliberately:** the sign or size of `TOTALGAP` / `INSIDE` / `DEFECT` movement.
Six legs are attributed `unported:wages` today — all six `consumption_pct` — and I will not guess
which way they go. **Standing default 3.4 applies**: this is a **PORT**, so a ratchet regression is
**disclosed and kept**, never re-pinned (G7).

---

## §5 KILL CLAUSES
1. ⛔ **A gate wall fails** — `PILOT GATE`, BK determinacy, SANE magnitude (`|yhat_au|<2%`,
   `|s_gap|<5%`), the FX sign leg, or an identity residual ⇒ **REVERT** (default 3.6).
2. ⛔ **The port does not land**: `|pval('au_wage_mspill') - kappa_spill*share_n_m| > 1e-12` ⇒ revert.
3. ⛔ **Either production coefficient is zero** (C2 below) ⇒ the leg does not exist; revert and
   downgrade the pin note instead.
4. ⛔ **The block aborts** — `run_block_check.sh` summary **line 2 ≠ 0** (rule 21). Every token below
   an abort is the previous run's.

---

## §6 CONTROLS — **all four RUN BEFORE this document was written (rule 20)**

| | control | asserts | measured now |
|---|---|---|---|
| **C1** | production's `pi_w` still carries the leg | regex `kappa_spill\s*\*\s*share_n_m` in `au_pac.mod`'s `pi_w` equation, comments stripped | **found** ⇒ passes |
| **C2** | §6.1's inverse class, **asserted** | `kappa_spill != 0 && share_n_m != 0` in the compiled production object | 0.3908, 0.02 ⇒ passes |
| **C3** | **the PIM identity** — `AU_DLN_KM` really is production's `dln_k_m` | given `dln_k = (1-a)dln_k(-1) + a*dln_ib` with `a = delta_k_m + g_y/100`, the ported bracket is identically `((1-a)/a)*diff(dln_k)`. Checked on the twin's own 131 obs. | **max abs diff 2.2204e-16** ⇒ passes |
| **C4** | the leg can **move** (Check J's class) | sd of the constructed bracket on history > 1e-6 | **0.081941** ⇒ passes |
| **C5** | **the structural debt guard** — `mining.mod` must keep de-drifting by `au_g_y/100` | regex on `mining.mod`'s `AU_DLN_KM` equation, comments stripped | **found** ⇒ passes |

### §6.1 NEGATIVE CONTROLS — **RUN, and their output read, before being written down**
| | negative control | must FAIL | it did |
|---|---|---|---|
| **NC-1** | C3's identity fed the **un-de-drifted** growth `diff(log(AU_IB_M)) - AU_DLN_KM` | > 1e-12 | **7.5000e-03**, which is exactly `au_g_y/100`. ⭑ The mis-specification is detected **at exactly the size of the drift**, so C3 is a real test of §3.2 and not of arithmetic in general. |
| **NC-2** | C5's regex asked for `au_g_ib/100` instead of `au_g_y/100` | not found | **not found** ⇒ C5 discriminates. |

⭑ Rule 20's lesson from the previous session (`1 +++ pi_c` is valid Python) is why both were
executed rather than reasoned about.

---

## §7 THE SEQUENCE
1. edit `wages.mod` + `wages.m` together (rule 8 — two encodings of one equation set)
2. `zsh dd_twin/run_block_check.sh wages DQb1` → **read line 2 of the summary first**
3. `matlab -batch "run('dd_twin/run_pilot.m')"` (rule 12 — the block check runs on a WARM dbase)
4. `zsh dd_twin/run_step.sh DQB1` — the full battery
5. guard repairs V / T / D / C (§6 of the deep-push doc: expected, budget five minutes)
6. `zsh dd_twin/run_step.sh DQB2` — the seal; diff the whole token block
7. record in `DEEP_PUSH_LOG.md`, the register, and `coverage_map_pin.txt:105`
