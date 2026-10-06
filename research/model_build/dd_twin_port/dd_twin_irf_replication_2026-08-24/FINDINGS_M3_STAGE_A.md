# FINDINGS — M3 §1 RULED (RESYNC), §2 ADJUDICATED, STAGE A COMPLETE ON ALL THREE DORMANT BLOCKS

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 20aebcba | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-26 -->

Executes `research/model_build/dd_twin_port/WORKFLOW_dd_twin_M3_DORMANT_COMPARATOR.md` under the standing programme
`research/model_build/dd_twin_port/WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md`. **Production (`dynare/`) was READ-ONLY and was
never run. Nothing is committed; the tree is left dirty.**

---

## §0 THE HEADLINE, AND WHAT IT IS NOT

| | before | after |
|---|---|---|
| **MEAN(LIVE) — the fidelity number** | **85.6 %** | **85.6 % — UNCHANGED** |
| MEAN(RESYNC) — the three DORMANT blocks | 7.0 % | **94.6 %** |
| `ib_nm` / `ih` / `n_nm` REPRODUCED | 5.29 / 0.67 / 14.92 % | **97.85 / 86.04 / 99.99 %** |
| right-signed loadings, those three | 1 / 1 / 1 | **7 / 7 / 8** |
| Check B | PASS (3 blocks unratcheted) | **PASS (all six ratcheted)** |

⛔⛔ **THE HEADLINE FIDELITY NUMBER DID NOT MOVE, AND THAT IS THE HONEST READING.** MEAN(LIVE) is
`c`/`pQ_nm`/`ib_m` — the three blocks whose comparator production actually runs in REGIME=0. The
three blocks this session ported are **DORMANT**: production runs the analytical `kappa_pac_*`
form for them (`au_pac.mod:2226` / `:2181` / `:2250`), not these literals. **A 94.6 % score on a
dormant comparator is not evidence that production's live expectation is reproduced**, and Check B
now prints that sentence under every run rather than leaving it to a reader.

---

## §1 ⚖ THE RULING: OPTION (a) RESYNC — AND IT BOUGHT LESS THAN THE DRIVER PREDICTED

The principal ruled §1(a): recompute the comparator from production's compiled values at the
**live** `b0_*`, read-only. **`dd_twin/aux/regen_prod_h.py` is that instrument** — a MATLAB-free
reimplementation of Dynare 7.0's `hVectors.m` / `buildGmatrixWithAlphaAndBeta.m` / `a2alpha.m` /
`iota.m`, which parses each satellite `.mod`, builds the companion `H = A0⁻¹A1`, and evaluates
Brayton–Tinsley's h.

**IT IS VALIDATED BEFORE IT IS USED, and that is the whole point** (`--validate`):

```
c       n=23  kind=ll (default)          matched 23/23  worst |diff| 4.716e-17  OK
ih      n=20  kind=ll (default)          matched 20/20  worst |diff| 4.667e-17  OK
ib_nm   n=22  kind=ll (default)          matched 22/22  worst |diff| 8.327e-17  OK
n_nm    n=21  kind=ll (default)          matched 21/21  worst |diff| 4.705e-17  OK
pQ_nm   n=22  kind=ll (default)          matched 22/22  worst |diff| 5.551e-17  OK
ib_m    n=22  kind=dl (forced by pac_ib_m) matched 22/22 worst |diff| 4.445e-17  OK
```
⭑ `c`'s **4.716e-17 is exactly the number `pilot_gate` WALL 5 reports**, from a completely
independent implementation. ⭑ The `kind` control reproduces `PORT_SPEC_ih.md`'s finding exactly:
`ll` matches at 4.7e-17, `dl` and `dd` are off by **2.7e-01**.

### 1.1 ⛔ THE RESYNC IS A **NO-OP FOR FIVE OF SIX BLOCKS**, AND THIS CORRECTS THE DRIVER

Only `ih` has any satellite-vs-live PAC-coefficient drift:

| block | drift | consequence |
|---|---|---|
| **`ih`** | `b0_ih` 0.2974 → **0.5397**, `b1_ih` 0.0609 → **0.2910** | `h(ih_hat)` **0.12757480 → 0.32951324** |
| `ib_nm` | **NONE** | resync changes nothing |
| `n_nm` | **NONE** | resync changes nothing |
| `c`, `pQ_nm`, `ib_m` | NONE | (LIVE comparators anyway) |

⭑ **So the claim that all three dormant blocks lacked a valid comparator is CORRECTED: only
`ih`'s was mis-minted.** `ib_nm`'s 5.3 % and `n_nm`'s 14.9 % were **real measurements** all along,
not artefacts. What the ruling bought for those two is that their comparator is now **verified
correct** rather than assumed — "we cannot score this block" became "this block is scored against
an arithmetically correct, dormant object". That is worth having, and it is less than was claimed.

### 1.2 THE RULING'S OWN TEST, AND IT PASSED

`ih`'s port was **reverted on 2026-08-26 at "REPRODUCED 1.13 → 0.00 %"**. Re-landed against the
resynced comparator, the *same* port scores **86.04 %**, and `PORT_SPEC_ih.md`'s prediction that
`h(ih_hat) = 0.32951324` is met at **ratio 1.00**. **Nothing about the port got better; the
scoreboard got correct.** That is §5.2 of the driver, demonstrated rather than restated.

---

## §2 ⛔ THE TWO RATCHETS M2 LEFT FAILING — ADJUDICATED WITH THE ARITHMETIC, AND ONE WAS A REGRESSION

All **ten** leg movements between `70cbc41a` (M1) and `55bb1d08` (M2) were recovered by diffing
`equivalence_legs.csv` across the two commits — not inferred from the counts:

- **IMPROVEMENTS** (a TIER-1 sign miss was PAID; §1.-167(1) rules the per-block rise EXPECTED):
  `eps_c/business_investment_pct` DEFECT→UP:ib_nm; `eps_s/consumption_pct` DEFECT→UP:wages;
  `eps_pibar_au/unemployment_gap_pp` UP:employment→**INSIDE**.
- **TIGHTENINGS** (an excuse was lost; a worse score is CORRECT): `eps_pibar_au/gdp_pct`,
  `eps_tot_perm/govt_consumption_pct`, `eps_wdr/gdp_pct` — all UP:*→DEFECT.
- **RE-ATTRIBUTIONS** (block-to-block, net zero): `eps_i/gdp_pct`, `eps_tot_perm/gdp_pct`,
  `eps_ustar/consumption_pct`.
- ⛔ **ONE REGRESSION:** `eps_i/consumption_pct` **INSIDE → ATTRIBUTED(unported:wages)**.

⇒ `unported:ib_nm` 7→8 reconciles exactly (+1 improvement, +1 re-attribution, −1 tightening) and
is **EXPECTED**. `unported:wages` 2→5 is **two-thirds legitimate and one-third a leg that left the
certificate band**. The principal ruled: re-pin both, record the regression as OPEN in its own
right. It is now a `REGRESSION` row in `equivalence_pin.txt` and prints every run (Check Z S6).

### 2.1 ⛔⛔ A GUARD DEFECT FOUND BY DOING THAT ARITHMETIC — **TOTALGAP IS NOT INJECTIVE**

`equivalence_pin.txt` claimed TOTALGAP "fires on an INSIDE → DEFECT regression that no per-block
count would show." **It does not.** `TOTALGAP = DEFECT + UNPORTED` nets an INSIDE **loss** against
an INSIDE **gain**: `eps_i/consumption_pct` left INSIDE (+1) in the *same pass* as
`eps_pibar_au/unemployment_gap_pp` reached INSIDE (−1), so **TOTALGAP stayed 99 BY CANCELLATION,
NOT BY STASIS.** A pass that churns five legs out of the band and five in reads as *no change* on
every quantity Check Z pinned.

✅ **FIXED: Check Z gains S5, an INSIDE ratchet (monotone UPWARD), pinned at 12**, plus S6 (the
regression register) and **two new negative controls C6/C7 that both fire**. The claim in the pin
is corrected, not deleted. ⭑ **The quantity was already being computed and simply was not
ratcheted** — which is how it survived.

---

## §3 STAGE A — THE THREE DORMANT BLOCKS

### 3.1 `ih` — 0.67 → 86.04 %, sign 1/1 → 7/7
Ported from `CORE_proof/*.ported` as **V2**, `PORT_SPEC_ih.md`'s recommended form: production's
`var_ih` **whole**, including the rate/inflation pair the `.ported` build deleted.
- ⭑ **The deletion was a PORT ERROR, and its justification was the wrong reading.** The comment
  claimed `a_ih_i = a_ih_pi = 0` "in the compiled model" — true, but that is the **live** model's
  value for a **belief** equation. Check N adjudicates the divergence DELIBERATE
  (`satellite_fidelity_pin.txt:57-58`): the live target routes the rate through `uc_h_gap`, which
  the companion does not carry, so the companion carries `a_ih_i = −0.004966` instead.
- ✅ **`dd_twin/psat.m`** now reads such coefficients **from the satellite**; `pprod()` would
  return 0 and silently re-create the defect. A live cross-check asserts `a_ih_uc_w` and the
  satellite's `a_ih_i` are the same object.
- ✅ **`AU_U_GAP`'s sign flip — the thing that reverted the original port — IS REPAIRED** by the
  restored leg (now +0.001404 vs production +0.001879, ratio 0.75).
- ⛔ **The best-scoring variant stays REFUSED.** `a_ih_y*w_qn_nm` scores 26.08 % on the frozen
  comparator, discards 40 % of production's income elasticity and breaks the unit-LR restriction
  `a_ih_y = 1 − rho_ih_aux`. Its only argument was the score. ⭑ It is now moot: **the faithful
  form scores 86 %.**

### 3.2 `n_nm` — 14.92 → 99.99 %, sign 1/1 → 8/8, MISSING 7 → 0
**Every scored state lands at ratio 1.00**: `dln_pop_bar` 0.585687 vs 0.588090, `n_hat` 0.321866
vs 0.322458, `yhat_nm` 0.159692 vs 0.160350.
- ⭑⭑ **KILL-1 was pre-registered and did not trigger.** `PORT_SPEC_n_nm.md` §9 **refused to
  predict `AU_U_GAP`'s sign** because its own instrument returned the wrong sign for production's
  `u_gap`. Measured: **−0.000428 vs production's −0.000654 — right-signed.** An honest "I cannot
  predict this" is what made the port safe to run.
- ⭑ **§1.-99's kill is VOID by structure, not luck**: it regressed a NON-demeaned population
  series and got ρ = 0.9863. Here `rho_pop = 0.5579` is a ported literal and the mint reads the
  companion matrix, not the history.
- ⚠ **A CONVENTION CHANGE, disclosed:** the gap coefficient moves `a_n_y/w_qn_nm = 0.4408` →
  `a_n_y = 0.257`. The divisor was right while `AU_Y_GAP` stood in for the **live** `yhat_nm_dem`
  (a VA-weighted contribution); the mint sees the **belief** form, which writes `a_n_y*yhat_nm`
  directly. Applying both is a double bridge of 1.715×.
- ⚠ **"100.0 %" in the summary table is ROUNDING.** The true figure is **99.9857 %**; the residual
  is nine states below `H_FLOOR`. Quote 99.99 %, never 100 %.

### 3.3 `ib_nm` — 5.29 → 97.85 %, sign 1/1 → 7/7, PRESENT 5.29 → 98.6 %
Two changes, **named separately because they were measured separately**:
- **THE PORT** (run `M3IB1`): shared core + production's `var_ib` as one `ll` component, plus the
  `au_rkb_i_belief*AU_I_GAP(-1)` cross-link without which a diagonal companion mints every added
  state at zero. **5.29 → 87.06 %.**
- **AMENDMENT A2** (run `M3IB2`): `au_rkb_ar_L1` **removed from the SUR and ported** at
  `rho_rKB_aux = 0.162` (it was ESTIMATED at 0.2946, 1.8×). **87.06 → 97.85 %.** The reason is
  prior to the score: `AU_RKB_GAP`'s law now carries a **ported** term, so estimating its own lag
  on top is the §1.-136 violation. It also pays the S-3 debt Amendment 3 disclosed.

⭑ **P4 IS REFUTED, AND THE SPEC SAID THAT WOULD BE WORTH MORE THAN THE PORT.** It predicted
`ib_hat` would land **HIGH (1.0–2.5×)**; measured **0.97×**. `var_ib` carries no `w_qn_*` split at
all, so the `w_qn_*` hypothesis in `CORE_proof/README.txt` could never have explained an overshoot
here — **a second, independent refutation** of a hypothesis already withdrawn for `ih`.

---

## §4 ⚖ THE SECOND RULING — CHECK B'S ADJUDICATION EXTENDED TO **BELOW-FLOOR**

`ib_nm` left **one** wrong-signed state, `AU_G_GAP`: twin **−0.000048** vs production
**+0.000615**, 0.48 % of the block. That tripped `PORT_SPEC_ib_nm.md`'s pre-registered P3/KILL.

⛔⛔ **TWO CANDIDATE CAUSES WERE TESTED INSIDE PRODUCTION'S OWN COMPANION AND BOTH ARE REFUTED**
(via `regen_prod_h.py`, which reproduces production's literals to 8.3e-17):

| hypothesis | `h(g_gap)` | flips? |
|---|---|---|
| production, as-is | +0.00061523 | — |
| the unported `rho_rKB_aux` (0.162 → the twin's 0.2946) | +0.00044308 | ⛔ **NO** (erodes 28 %) |
| the four-sector `AU_Y_GAP` collapse (`w_qn_nm = w_okun_nm = 1`) | +0.00044014 | ⛔ **NO** |

⭑ The collapse **does** flip `h(yhat_us)` (−0.00029720 → +0.00008761), so the mechanism is real
and present — **it is simply not sufficient for `g_gap`. The residual ≈5e-4 is UNEXPLAINED and is
recorded as unexplained.**

**The principal then ruled** that Check B's `INERT` adjudication extends to a twin loading **below
`H_FLOOR`** — the very threshold Check B already uses to decide a *production* loading is too small
to score. Applying the floor to only one side of the comparison was the asymmetry; a loading of
−4.8e-5 is **wired-but-weightless (Check J's class), not inverted**.

⚠ **THIS IS A WIDENING OF WHAT THE TIER SCORES ON, AND IT IS RECORDED AS ONE.** Its guardrails:
it fires only on an explicit `EXPECTED` row naming the milestone that pays it; it does **not**
extend to `scale` or to a REPRODUCED fall; an excluded state is removed from the denominator, not
added to the numerator; and **NC6/NC7 both fire** (no row ⇒ still counted; above the floor ⇒ never
excused). ⭑ **Measured scope at the moment of the ruling: exactly TWO states in all six blocks are
eligible, both in `ib_nm`.** M3 STAGE B must **retire** the row, not restate it.

---

## §4b ⛔⛔ WHAT GOT WORSE — THE BATTERY, AND IT IS REPORTED AS PROMINENTLY AS THE GAINS

Full battery `M3A`, **zero aborts**, twin `f2f994491e73` → **`a88a837bf64d`** (endo 149→153,
exo 52→57, param 271→354). `PILOT GATE: ALL PASS`. **WALL 6 confirms all three new channels are
strongly loaded** — `AU_IB_NM_HAT` ratio **1.951e+01**, `AU_IH_HAT` **6.070e+00**, `AU_N_HAT`
**2.337e+01** (`PORT_SPEC_n_nm.md` P5 predicted a rise above 1.409e+01 inside [5, 60]).

**AND THE IRFs GOT WORSE:**

| | M2 | M3 STAGE A |
|---|---|---|
| **TOTALGAP** | 99 | **103** |
| DEFECT | 26 | **31** |
| **INSIDE** (legs in the certificate band) | 12 | **8** |
| shock-battery TIER-1 misses | 11 | **14** |

⚠ **PRE-REGISTERED, AND NOT A KILL CLAUSE.** `PORT_SPEC_ib_nm.md` §8 P6 and `PORT_SPEC_n_nm.md`
§7 P7 both predict this and both state it does not gate (workflow R2); P6 adds *"⛔ It is NOT a
kill clause and must not be used as one."* **Nothing was tuned to recover the number and no
ratchet was raised to hide it.** Both are left **FAILING for the principal**, exactly as M2 left
two failing for this session.

### ⭑⭑⭑ THE PATTERN IS THE OPPOSITE OF M2's, AND IT IS THE MOST INFORMATIVE RESULT HERE

§1.-173(6) recorded of the M2 amendments: *"ACROSS BOTH AMENDMENTS AND THREE DISTINCT BELIEF
VECTORS, **NOT ONE NEW DEFECT WAS A BUSINESS-INVESTMENT LEG** — the ported block's own four legs
never moved."* Here **five of the six new DEFECTs are `dwelling_investment_pct`, and the sixth is
`eps_c/business_investment_pct`** — they land **squarely on the two blocks that were ported**.

⇒ **§1.-136's thesis has stopped being a hypothesis and become a measurement**: the twin's LIVE
speeds were estimated against a weightless companion, so correcting the companion breaks a
compensation that was doing real work — **on that block's own legs**. Under the principal's own
ruling that recovery waits for M8's re-estimation, this is the expected shape, and it is now
visible per-block rather than diffuse.

### ⭑ THE INSIDE RATCHET BUILT IN §2.1 FIRED ON ITS FIRST REAL USE
Four legs left the band: `eps_c/dwelling_investment_pct`, `eps_pibar_au/unemployment_gap_pp`,
`eps_pop_bar/gdp_pct`, `eps_pop_bar/imports_pct`. TOTALGAP rose too, so S5 was not strictly
needed *this* time — but **S5 is what names which legs left**, and at M2 the same four-in/four-out
churn was invisible. ⚠ `eps_pop_bar` is the shock whose belief channel this port changed most:
`a_n_pop = 1` is the largest loading in `var_n` and was previously **absent from the twin entirely**.

## §4c GUARD STATE, ON ONE TREE
**V / T / L / R / S / C / B all PASS** (C rose: **COVERAGE 26 → 27 of 377, 6.9 → 7.2 %**, the new
`PORT` being `ib_hat`). **Y: 1 hit, PRE-EXISTING** in `fiscal.m:36`, untouched by this session.
**Z: FAIL(33)** — 26 OPEN DEFECTs by design, plus the two ratchets above left failing deliberately.
⭑ **CONTROL: after the report-only edits the three blocks were re-run and Check B reproduced
BIT-IDENTICALLY** (83.30 / 97.85 / 86.04 / 99.99 / 73.51 / 100.00), so the battery numbers above
still describe the tree as it stands.

Paying the port's own guard debts required: `coverage_map_pin.txt` updated for four retired twin
equations (§1.-173(11) warned that it must follow `pe_eval_names.m`, and it did not), eight new
parameters given provenance in their block reports (Check V), and eight Check T claim candidates
adjudicated — **all eight SCOPED**, every one a heuristic hit on a sentence containing "no …" that
is not a claim about drivers (an assert message on a constructed *history series*, a unit-bridge
note, a report label matched by proximity).

---

## §5 WHAT GOT WORSE, AND WHAT IS STILL WRONG

1. ⛔ **`eps_i/consumption_pct` left the certificate band at M2** and is now an OPEN regression
   with no diagnosis. Its cause may be M3 content rather than a repairable defect.
2. ⛔ **`AU_G_GAP` in `ib_nm` is adjudicated, not reproduced**, on an unexplained residual.
3. ⛔ **`tau_CIT_gap`** (0.49 % of `ib_nm`) is a genuine **`DATA:`** blocker — no corporate-income-tax
   gap series exists in the twin. Nothing in M3–M7 pays it.
4. ⚠ **`ih` still misses 4 states worth 13.7 %** (`yhat_nmk_gap`, `q_m_gap`, `yhat_dw_gap`,
   `s_gap`) and `AU_YHAT_US` is `scale` at 0.12×.
5. ⚠ **`AU_Y_GAP` reads 1.63× against `yhat_nm` alone in `ih`.** Against what it actually stands
   for — the four-sector sum, which by `def_yhat_au` **is** the aggregate gap — `PORT_SPEC_ih.md`
   §A.3 measures **1.02×**. The 1.63 is Check B's one-of-four STATE map. **Do not "fix" it by
   reweighting the equation.**

---

## §6 THE TRAPS THIS SESSION PAID FOR, so the next one does not

1. ⛔⛔ **`.ported` / `.amendment3` SOURCES PREDATE M2 AND WOULD HAVE REVERTED IT.**
   `pe_eval_names.m` and `pilot_gate.m` are **shared by all six blocks**; the preserved copies
   carry the *pre-M2* consumption and prices tables. **They are RECIPES, not drop-ins** — every
   change to a shared file must be a targeted diff.
2. ⛔ **`pilot_gate.m`'s `llblocks` cell array is TERMINATED BY ITS LAST ROW (`}} };`).** Replacing
   that row with a `; ...` continuation silently swallows the next statement into the array.
   Caught by reading the file after the edit, not by any guard.
3. ⛔ **A VERIFICATION STEP THAT FAILS FOR ITS OWN REASONS.** My own new cherrypick assertion read
   `../simulation/estimation/employment.inc`; `cherrypick` writes a **directory** of `.inc`
   fragments. It aborted the block **after** the port had landed and the report token was written,
   and it skipped `dbase.save`. §5.4 of the driver, committed by the person quoting it.
4. ⛔ **A LINE-ANCHORED PARAMETER SCAN LOSES CO-LOCATED ASSIGNMENTS.** The satellites pack several
   onto one line (`rho_ih_aux = 0.699;  a_ih_y = 0.3010;  a_ih_i = -0.004966;`) [superseded] — that
   is `aux_housing_inv.mod:110` verbatim, the SATELLITE's text, quoted deliberately because the
   satellite-vs-compiled divergence IS the subject; the compiled model carries `a_ih_i = 0`. The first draft
   of `regen_prod_h.py` lost `sigma_q` this way — and it surfaced **only because `parse_linear`
   RAISES on an unknown symbol instead of treating it as zero.** `psat.m` carries the same warning.
5. ⛔ **`kind` MUST BE READ, NOT ASSUMED.** `ib_m` is `dl`, forced by `M_.pac.pac_ib_m.kind` under a
   comment reading "THIS LINE IS LOAD-BEARING". A hardcoded `ll` reproduced it to only **1.269e-01**
   — and 0.1269 is precisely the `ib_m_hat` loading Check B scores.
6. ⛔ **THE AR LIST IS ONLY THE TERMS ON `diff(<host>(-k))`.** PAC equations carry other regressors
   sharing the `b`-naming (`b2_c*i_gap`, `b2_pQ*yhat_au`, `b3_ih*yhat_au`). Treating `b2_c`/`b2_pQ`
   as AR terms reproduced the literals to 4e-04 / 6e-03 instead of 1e-16.
7. ⚠ **`phase_probe.m`'s perceived-law table was 3/5 stale before this session** and printed
   "NOT FOUND" silently, because it is report-only and sets no fail flag. Refreshed; named rather
   than quietly swapped.

## §7 NON-NEGOTIABLES OBSERVED
Production READ-ONLY and never run. No re-estimation (A2 **removes** an estimate in favour of
production's compiled value — the opposite direction). No object substituted for a missing one
(`tau_CIT_gap` stops as a `DATA:` blocker). Nothing committed; tree left dirty.
