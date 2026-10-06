# PRE-REGISTRATION — M6 STAGE 7 **STEP L1**: the four EXACT rows of the useful closure

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin BEFORE: `endo 285 (aux 64) | orig_endo 221 | exo 105 | param 648`, `mod_sha1 571953893316` | repo-head: e4cc5365 + DIRTY (105 paths) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

**Driver:** `research/sessions_archive/NEW_SESSION_PROMPT.md` §3.1 STEP 1 — "the eight useful rows".
**Tranche:** the first four of the suggested order (`cf_ibm_gap` → `x_gap` → `ln_IB_star` →
`dln_lfp_star`), taken together **because all four are numerically inert for a reason that is
stated in advance and is different in each case.** `dln_k` is deliberately held back to L2: it is
the only one of the five "small" rows whose port is not an identity (§5 below).

⭐ **THIS TRANCHE IS THE §2.2 INSTRUMENT, DELIBERATELY.** Four rows, four blocks, one battery, and
a prediction of **zero movement on 136 legs** with a kill clause. A useful row that moves legs says
nothing about whether it moved them *correctly*; a row predicted inert that moves *any* leg refutes
its stated reason outright.

---

## §1 STATE VERIFIED BEFORE EDITING (every line of driver §1 re-run, 2026-08-29)

| | measured | driver said |
|---|---|---|
| repo head | `e4cc5365`, 105 dirty paths | ✓ |
| twin dims | `endo 285 (aux 64) | exo 105 | param 648`, `mod_sha1 571953893316` | ✓ |
| Check C | COVERAGE **103**/377 = 27.3 %; SUBST 19, PARTIAL 55, DDFORM 13, MINT 11+1, UNADJ **175** | ✓ |
| Check B | MEAN(LIVE) **100.0 % / 99.9 % / sign 33-33 / missing 0** | ✓ |
| Check F | frozen **2** | ✓ |
| ratchets | TOTALGAP **99** (at pin), INSIDE **12** (at pin), DEFECT **33**, UNPORTED **66** | ✓ |
| guards | B/C/D/F/L/R/S/T/V/Y PASS; X 2 OPEN; Z(36)/U/W FAIL | ✓ |
| closure | **36 rows: 12 USEFUL / 24 INERT**, four of the twelve being §3.2's traps | ✓ (code re-run) |

---

## §2 THE FOUR ROWS

### L1 — `cf_ibm_gap` (`au_pac.mod:2387`) → `mining`

Production writes the mining cash-flow object in **two** equations and the twin folds them into one
compiled constant:

```
production   cf_ibm_gap = (1 - s_rent_m) * pcom_level                      s_rent_m     = 0.50
             ib_m_hat   = theta_ibm_cf*(cf_ibm_gap/100) - ... + ln_Leff_cyc  theta_ibm_cf = 1.9898
twin  (now)  AU_IB_M_tmp = au_mining_tar_const + theta_ibm*AU_PCOM_L + ...   theta_ibm    = 0.9949
```

`theta_ibm = theta_ibm_cf*(1 - s_rent_m) = 1.9898 × 0.5 = 0.9949`. The port is an **UNFOLD**: name
the intermediate and give the twin production's two parameters where it currently carries only
their product.

```
NEW   [name='AU_CF_IBM_GAP']  AU_CF_IBM_GAP = (1 - au_s_rent_m)*AU_PCOM_L;
EDIT  AU_IB_M_tmp = au_mining_tar_const + au_ibm_cf_load*AU_CF_IBM_GAP + au_ibm_leff*AU_ELS_L + res_AU_IB_M_O;
NEW   au_s_rent_m    = 0.50    (READ from production s_rent_m)
NEW   au_ibm_cf_load = 1.9898  (READ from production theta_ibm_cf)
```

⭐ **THE UNFOLD IS BIT-EXACT IN IEEE-754, NOT MERELY EQUAL TO TOLERANCE.** `(1 - au_s_rent_m)` is
`0.5`, exactly representable; multiplication by `0.5` is exact (a halving); and
`nearest(1.9898)/2 == nearest(0.9949)` because the rounding grid on `[1,2)` is exactly twice that
on `[0.5,1)`. So `au_ibm_cf_load*(0.5*P) == theta_ibm*P` for **every** double `P`. C1 asserts this
with `==`, not a tolerance.

⚠ **UNIT DISCLOSURE, and it is the same one `theta_ibm` already carries.** Production's
`cf_ibm_gap` is PERCENT (`pcom_level` is percent) and is divided by 100 at the point of use; the
twin's `AU_PCOM_L` is a **plain log (FRACTION)** so `AU_CF_IBM_GAP` is a fraction and there is **no
`/100`**. `au_ibm_cf_load` is therefore production's `theta_ibm_cf` **unchanged**, exactly as
`mining.mod:134` already documents for the folded constant. This is a re-statement of an existing
disclosure, not a new bridge.

⛔ **`theta_ibm` IS NOT REMOVED.** The *belief* law (`mining.mod:198`, the `esat_mining` eqtags
member `AU_IB_M_O`) reads `theta_ibm*(AU_PCOM_GAP(-1) + AU_PCOM_BAR(-1))` and is **untouched** —
production's `var_ib_m`, which is a different equation from the live target.

⛔⛔ **§2.6.1 READ BEFORE TOUCHING THIS BLOCK, AS IT REQUIRES.** `mining.mod` does *not* include
the belief core, so "the belief law is untouched" is not by itself the safety argument. The
argument is the one §2.6.1 states: **the companion matrix spans only the member states, so a
NON-MEMBER regressor contributes nothing to the mint.** `AU_CF_IBM_GAP` must stay OUT of
`eqtags = ['AU_IB_M_O','AU_PCOM_GAP','AU_PCOM_BAR','AU_DPCOM']`, and **C2 asserts it** — the same
control STEP J wrote for `AU_CN_GAP`.

**Relation: `PORT`.**

### L2 — `x_gap` (`au_pac.mod:2964`) → `exports`

```
production   x_gap = ln_x_eq - ln_x_level
             dln_x = g_x + b0_x*x_gap(-1) + ...
twin  (now)  diff(log(AU_X)) = au_g_x/100 + au_ecm_pac_x*(AU_X_O(-1) - log(AU_X(-1))) + ...
```

The twin carries production's gap **inline inside the ECM** and never names it. Port = name it.

```
NEW   [name='AU_X_GAP']  AU_X_GAP = AU_X_O - log(AU_X);
EDIT  ... + au_ecm_pac_x*AU_X_GAP(-1) + ...
```

⭐ **THE PAC-HOST GRAMMAR CONSTRAINT (rule 12 / §3.0.5) DOES NOT APPLY HERE, AND THAT WAS
CHECKED, NOT ASSUMED.** `AU_EXP_ECM` carries **no `pac_expectation` term and no growth-neutrality
correction** — `exports.mod:166` says so and the joint model's line 1978 confirms it: exports is a
plain ECM in *both* files, so replacing the inline EC difference with a named lagged state cannot
break a PAC additive-part parse. Had this been a PAC host, the substitution would have been
**refused**, because Dynare recognises the EC term structurally.

⚠ **THIS LANDS `PARTIAL`, NOT `PORT`, AND THE REASON IS UPSTREAM.** `ln_x_eq → AU_X_O` is pinned
**SUBST**: the twin's target substitutes `gamma_x_w*AU_S_GAP` for production's price-competitiveness
level `gamma_x*((pcm_aud_level − pQ_level_nm_cyc)/100)`. That difference is **non-zero**, so by §4's
rule (`PARTIAL` propagates only on a NON-ZERO upstream difference) it propagates. Naming the gap
does not close a substitution and is not scored as if it did.

### L3 — `ln_IB_star` (`au_pac.mod:2593`) → `business_inv`

```
production   ln_IB_star = ln_IB_star(-1) + dln_ib_star_bar + g_ib     (dln_ib_star_bar = lambda_hyst*kappa_ib_y*yhat_au)
twin  (now)  AU_DLN_IB_STAR_BAR = au_hyst_lam*au_kappa_ib_y*AU_Y_GAP   -- PORTED at STEP F
NEW          [name='AU_IB_STAR_L']  AU_IB_STAR_L = AU_IB_STAR_L(-1) + AU_DLN_IB_STAR_BAR + au_g_ib/100;
```

⭐⭐ **MEASURED, AND IT IS THE REASON THIS ROW IS WORTH TAKING AT ALL: `AU_DLN_IB_STAR_BAR` IS
READ BY NO EQUATION IN THE JOINT MODEL.** It occurs three times in `consumption_joint.mod` — the
`var` declaration, its own name tag, its own LHS — and **zero times as a regressor**. It is a live
declared state carrying production's own coefficients with no consumer: **Check J's class, one
level up, inside the twin, where neither Check J nor Check F looks.** Porting `ln_IB_star` gives it
its production reader.

⛔ **PORTED AND DELIBERATELY NOT WIRED** — the `AU_DLN_H_STAR` precedent (`supply.mod:551`).
Production's only reader is `ln_IB = ln_IB_star + ln_ib_level`, and the twin's counterpart `AU_IB`
is pinned **DDFORM**: `AU_IB = AU_IB_M + AU_IB_NM`, an identity over two investment components with
no star/level split to wire into. The equation lands; the wiring does not.

⚠ **AN OPEN UNIT QUESTION, DISCLOSED RATHER THAN GUESSED — the `ln_pot_trend` shape (§3.2).**
`AU_IB_STAR_L` is written as a **plain log** (twin convention, so the drift is `au_g_ib/100`).
`AU_DLN_IB_STAR_BAR`'s own unit class is **UNDETERMINED**, because `au_hyst_lam = 0` makes it
identically zero and there is nothing to check a 100× choice against. C5 asserts `au_hyst_lam == 0`
so that reopening `lambda_hyst` fires here rather than silently adding a mis-scaled channel.

**Relation: `PORT`, disclosed INERT.**

### L4 — `dln_lfp_star` (`au_pac.mod:2723`) → `supply`

```
production   dln_lfp_star = lfp_star_gap - lfp_star_gap(-1)
twin  (now)  AU_LFP_STAR_GAP = au_lfpstar_rho*AU_LFP_STAR_GAP(-1) + res_AU_LFP_STAR   -- PORTED at STEP I
NEW          [name='AU_DLN_LFP_STAR']  AU_DLN_LFP_STAR = AU_LFP_STAR_GAP - AU_LFP_STAR_GAP(-1);
```

⛔ **PORTED AND NOT WIRED, FOR THE REASON THE DRIVER TOLD ME TO READ FIRST.** §3.1 says "Read
`dln_h_star`'s disclosure first — the same double-count question applies", and it does, exactly:
`AU_ELS_L = AU_EFF_L + AU_LSUP_L + log(1 − AU_UBAR_EFF/100)` and **`AU_LSUP_L` is already trend
labour supply in hours**, which is participation × population × hours. Adding a trend-participation
growth term to `AU_ELS_L` or `AU_NSTAR_L` would **double-count participation**. Same verdict, same
reason, one row later.

⭐ This also retires a claim in `supply.mod:555` that STEP I wrote: *"its only production reader is
`dln_lfp_star`, which is UNADJUDICATED and belongs to STAGE 8b."* STEP I unblocked it; the sentence
is corrected in place rather than left to decay (rule 23).

**Relation: `PORT`, disclosed INERT.**

---

## §3 PREDICTIONS AND THE KILL CLAUSE

| # | prediction | how it is scored |
|---|---|---|
| **P1** ⭐ | **ZERO of 136 legs change verdict, sign or peak quarter.** L1 and L2 are bit-exact re-expressions; L3 and L4 are new states with zero history, zero live readers and (L3) a zero coefficient. | `diff_legs.py` against the pre-run snapshot |
| **P2** | dims move `endo 285 → 289`, `orig_endo 221 → 225`, `param 648 → 650`; **`exo 105` and `aux 64` UNCHANGED** (four one-period lags on states that already have one, or none); `mod_sha1` CHANGES | `build_joint` count line |
| **P3** | Check B **MEAN(LIVE) UNCHANGED at 100.0 % / 99.9 %, sign 33/33, missing 0** — no eqtags touched and `AU_CF_IBM_GAP` is a non-member regressor (§2.6.1) | `check_belief_fidelity.py` |
| **P4** | `au_mining_tar_const` re-estimates **BIT-IDENTICALLY** (the unfold is exact) | mining block report vs its committed value |
| **P5** | Check C: COVERAGE **103 → 106** (L1/L3/L4 PORT), PARTIAL **55 → 56** (L2), UNADJUDICATED **175 → 171** | `check_coverage.py` |
| **P6** | `TOTALGAP` stays **99**, `INSIDE` stays **12**, DEFECT **33**, UNPORTED **66** | `check_equivalence.py` |

⛔ **KILL CLAUSE.** If **any** leg moves verdict, sign or peak, P1's stated reason is false for at
least one row. **STOP; do not proceed to L2's tranche.** Re-run per row with the block-level switch
and attribute the movement before anything else lands. A moved leg here is not a result — it is a
refutation of the reader test that put these four rows in this tranche.

⛔ **SECOND KILL CLAUSE.** If P4 fails — `au_mining_tar_const` moves at all — the unfold is **not**
exact and C1's IEEE-754 argument is wrong. Revert L1 and record why.

---

## §4 CONTROLS — **each shown to fail for a STRUCTURAL reason, and each count MEASURED PRE-EDIT** (rule 26, trap 26)

Counts below were **run before the edit**, on **code lines only** (comment lines stripped —
trap 22/37, paid four times in one session):

| control | pre-edit measurement | what it asserts after |
|---|---|---|
| **C1** mining | `theta_ibm = 0.9949` compiled | `au_ibm_cf_load*(1 - au_s_rent_m) == theta_ibm` **with `==`**, plus both read from `model_object.json`. Fails structurally if either production value changes or is typed rather than read. |
| **C2** mining | `eqtags` list has 4 members, none named `AU_CF_IBM_GAP` | `AU_CF_IBM_GAP` is **not** an `esat_mining` member and has not reached `belief_core_eqns.inc`. §2.6.1's mechanism. |
| **C3** exports | `'AU_X_O(-1) - log(AU_X(-1))'` occurs **1**× on code lines; `'AU_X_GAP'` occurs **0**× | after: the inline form occurs **0**× and `au_ecm_pac_x*AU_X_GAP(-1)` occurs **exactly 1**×. Fails if the rewrite half-lands. |
| **C4** exports | — | `AU_X_GAP` history equals `AU_X_O − log(AU_X)` to 1e-12 **and has non-zero variance**. ⭐ This is the `> 0` form and that is deliberate: unlike L3/L4 this gap is a **live** object with data behind it, so a zero would be a dead channel (trap 29's boundary — the `== 0` form would pass on a broken port). |
| **C5** business_inv | `au_hyst_lam = 0`; `AU_DLN_IB_STAR_BAR` occurs **3**× in `business_inv.mod` code and **0**× as a regressor in the joint model | `au_hyst_lam == 0` still holds (so the undetermined unit class stays moot) and `AU_IB_STAR_L`'s history is the exact cumulative drift. |
| **C6** supply | `AU_LFP_STAR_GAP` occurs **4**× in `supply.mod` code; `AU_DLN_LFP_STAR` **0**× | `AU_DLN_LFP_STAR == 0` on history **and its premise asserted separately** — `AU_LFP_STAR_GAP` still zero. The STEP I C2 idiom: if the premise ever breaks, the premise assertion fires, not the conclusion. |

⭐ **WHY C4 IS `> 0` AND C6 IS `== 0`** — trap 29 and STEP I's lesson, applied in advance. A `> 0`
control on L4 would **abort the block on a correct port**; a `== 0` control on L2 would **pass on a
broken one**. The form follows from whether the zero is *derived from adjudicated upstream zeros*.

---

## §5 ⛔ WHAT IS DELIBERATELY **NOT** IN THIS TRANCHE

- **`dln_k` (`:2366`) is HELD BACK to L2.** It is the one "small" row that is **not** an identity.
  Production writes a **log-linearised** PIM recursion at BGP weights
  `(1 − delta_k − g_y/100)`; the twin writes the **exact level** PIM
  `AU_KB = (1 − au_delta_k)*AU_KB(-1) + (AU_IB_M + AU_IB_NM)`, two-stock, with a **state-dependent
  I/K ratio** where production fixes it at `delta_k + g_y/100`. That is **§2.5 / trap 39's exact
  shape** — production linearises, the twin is exact — and the driver's own generalisation says
  **measure whether the forms are equivalent before deciding which is the gap.** The measurement
  has not been done, so the row is not in a tranche whose headline prediction is "nothing moves".
- **The four traps of §3.2** (`ln_lambdaN_LR`, `dln_lambdaN`, `dln_wdr`, `dln_pop_bar`) are
  subtracted by hand, as §3.1 instructs — the closure code scores all four USEFUL.
- **No ratchet is re-pinned, in either direction** (G7). If a sub-ratchet moves it is reported and
  left failing.
- **No commit.** The tree already carries five sealed steps; this makes a sixth and the principal
  has been told before it was added.
