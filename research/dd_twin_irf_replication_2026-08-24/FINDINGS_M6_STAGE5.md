# FINDINGS — M6 STAGE 5: THE FOREIGN BLOCK LANDS, AND A DYNARE PARSER TRAP THAT CORRUPTS PARAMETERS SILENTLY

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1(joint): 5c129dba52b4 | repo-head: be22c2a9 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-28 -->

Pre-registered in `DECISION_RULE_M6S5.md` **before any edit**. Driver §3.3. Production READ-ONLY.
**Verdict: LANDED** — 7 equations + one `s_gap` leg + 1 adjudication, **COVERAGE 57 → 64 (17.0 %)**,
and a new guard.

---

## §1 ⭑⭑⭑ THE FINDING THAT WAS NOT IN THE PLAN: DYNARE RESOLVES OLS PARAMETERS BY **SUBSTRING**

The stage aborted the whole pilot **three times** before anything could be measured. The third
abort is the one worth the session:

    matlab/ols/parse_ols_style_equation.m:322
    X = M_.params(not(cellfun('isempty', strfind(M_.param_names, node.name))));

⛔⛔ **`strfind` is a SUBSTRING match, not an exact one.** Adding `au_pi_ss_us` alongside the
existing `au_pi_ss` therefore made **every OLS equation that reads the SHORTER name** receive a
**2-vector where it expects a scalar**. The next line is `if isnan(X) || isinf(X)`, which dies with
*"Operands to the short-circuit AND (&&) … must be convertible to logical scalars"* — an error that
names **neither parameter** and points at `isnan`.

⭑⭑⭑ **THE CRASH IS THE LUCKY CASE.** It fired only because the shadowed parameter (`au_pi_ss`) is
read by a `dyn_ols`-estimated equation (`AU_RKB_GAP`). **A shadowed parameter read only by the
`.mod` is resolved correctly by the preprocessor and sits there silently** until somebody writes an
OLS equation over the shorter name — possibly years later.

⚠⚠ **AND M6 STAGE 3 HAD ALREADY DONE IT.** `au_rho_hstar` shadows `au_rho_h`, landed last stage,
and did **not** fire — **only because that stage retired the block's last `dyn_ols` call.** I
shipped a latent corruption two stages ago and it was invisible.

### 1.1 ⭑ CHECK D, AND IT IS A RATCHET WITH A FIRING CONTROL

`dd_twin/aux/check_param_shadowing.py` enumerates every ordered pair of compiled twin parameters
where one contains the other. **21 pairs exist** — `au_delta_k` ⊂ `au_delta_k_m`, `au_w_m` ⊂
`au_w_m_ne`, `bc_w_qn_nm` ⊂ `bc_w_qn_nmk` and so on — all pre-existing, all pinned once in
`param_shadow_pin.txt` so the guard fires on the **next** one. Controls: NC1 a synthetic pair is
detected, NC2 two non-overlapping names are not. Both fire.

⛔ **STATED LIMIT, and it is the honest one:** the guard reports a **LATENT** hazard. It cannot tell
whether a shadowed parameter is *currently* read by an OLS equation — that depends on which
`dyn_ols` calls exist. **A pair on the list is not a bug today; it is a bug the day someone writes
an OLS equation over the shorter name.** ⭑ **The remedy for a NEW pair is to RENAME, not to pin** —
which is what this stage did to five of its own names, including STAGE 3's.

### 1.2 THE OTHER TWO ABORTS, BOTH MINE

* **`dyn_ols` parses the `.mod` equation**, so the moment `AU_S_GAP` gained a regressor it demanded
  `AU_PI_US_GAP` from the database — and I had built that history *forty lines below* the call.
  ⭑ **A new regressor in a host equation is a new `dyn_ols` dependency, even when the estimate is
  only a comparator.**
* Written as `au_s_pi*(AU_PI_GAP - AU_PI_US_GAP)` the parser died the same way. Split into **two
  additive regressors sharing one parameter** — `prices.mod:508`'s recorded idiom for the mirror
  case. ⚠ **It did not fix this abort** (the cause was §1), but it is the documented safe form and
  is kept; the two writings are algebraically identical and only the parser can tell them apart.

---

## §2 ⭐ WHAT LANDED, AND WHY THE SEVEN AND THE LEG ARE ONE STEP

`equivalence_ledger.txt:65` carries **`UP-financial-null | 123 legs`** with the ground *"the whole
shock is a NULL PORT until the UIP foreign leg ports (ex PD-8)"*, and row `UP-financial`'s item (c)
is *"the FOREIGN BLOCK absent (`pibar_us`, `ibar_us`, `ustp_gap`, `pi_us`, `cp_gap`)"*.

**Seven equations, every constant READ from `model_object.json` and asserted to 1e-12 (worst
`0.000e+00`):** `pibar_us`, `ibar`, `ibar_us`, `ustp_gap`, `pi_us_gap`, `pi_us`, `i_us`. Plus
production's **`alpha_s_pi` differential leg** of `s_gap`.

⛔ **THEY LAND TOGETHER BECAUSE NEITHER IS WORTH ANYTHING ALONE.** Reader closure: the foreign
block's only live twin reader is `AU_S_GAP`, and only through a leg the twin did not carry.
**Control C1 measured that instead of asserting it:**

| arm | `au_s_pi` | result |
|---|---|---|
| **A** | `0` | ⭑ **all 136 legs IDENTICAL** — verdict, peak quarter and value |
| **B** | production's `0.01` | ⭑ **115 legs moved, ZERO sign flips** |

One construction, opposite outcomes on the two arms. Both diffs were checked for after-image
freshness first (§4.2: *a diff against a stale artefact always passes* — and it did exactly that on
the first, aborted attempt, reporting IDENTICAL against a file the aborted run never wrote).

⛔ **THE ONE BRIDGE, AND KILL-2 PROVES ITS DIRECTION FROM THE SERIES.** `kappa_pi_us` and
`beta_i_us` multiply `yhat_us`, production's **FRACTION** state; `AU_YHAT_US` is the twin's
**PERCENT** copy. `financial.m` asserts `sd(AU_YHAT_US)` is percent-scaled and `sd(/100)`
fraction-scaled **on data, before the model runs** — a comment would not have caught a missing `/100`.

---

## §3 ⚠ THE PAYOFF I EXPECTED WAS HALF-REFUTED, AND THE RULE SAID SO BEFORE THE EDIT

`financial.mod`'s header recorded `alpha_s_rlong` as **NOT PORTED** because *"P65 pass 2 PRICED the
error — imposing it on the AU half alone drove the free contemporaneous rate coefficient to −2.74 at
t = −3.34, i.e. the data rejects the imposition."* I expected the foreign block to unblock it.

**It does not, and checking before acting is why that is in the pre-registration rather than here.**
The **US half becomes exact** (`ibar_us`, `ustp_gap`, `pi_us` all land). **The AU half does not:**
`i_10y_eh` is a **CLOSED RULING** — R-B3 (§1.-89) and the RB3A probe **KILLED at K6** (§1.-101);
option (b), the perceived-AR sum, is the recorded **permanent** stance — plus `cp_gap` (STAGE 7)
and `pi_c` (spine-blocked, §1.-193).

⭑ **So the refusal survives, but its GROUND HAS CHANGED and that is the result**: it is carried on
a **closed ruling**, not on P65's statistic. **P65's `t = −3.34` was measured on the AU half alone
and does not bound a genuine differential** — it never applied to `alpha_s_pi`, which is why that
leg *is* ported here, on an exact differential with no substitution anywhere in it.

### 3.1 ⛔ TWO COMMENTS MY OWN CHANGE FALSIFIED, FOUND BY GREPPING FOR THEM

`financial.mod:220` — *"ABSENT AND DISCLOSED, all foreign: `pi_us_gap`, the US real-long leg
(`ibar_us`, `ustp_gap`, `pi_us`) … The twin's legs are the DOMESTIC halves of production's
differentials"* — and `financial.m:214` — *"Only TWO of production's five FX legs are portable …
whose foreign half the twin does not carry"*. **Six of those seven objects now exist.** Both marked
`[superseded]` in place with the correction beside them. ⭑ **This is the third stage running that a
sentence beside a number went false; the `govt_shock` fix at STAGE 3 was to DERIVE it, and where a
sentence cannot be derived the discipline is to grep for it before the battery does.**

---

## §4 ⚖ PREDICTIONS, SCORED

| | prediction | outcome |
|---|---|---|
| **P1** | seven equations, constants at `0.000e+00`, with a visible `/100` on `yhat_us` | ✅ worst \|diff\| `0.000e+00`; KILL-2's data assert confirms the bridge direction |
| **P2** | RER legs move on ≥ 4 of the shocks; `fx_ok` still PASSES | ✅ **9 of 9 RER legs moved**; `PARITY 1 … TIER 1 STRUCTURAL PASS`, `WALL P15 fx_ok` true |
| **P3** | the monetary FX response changes by **< 10 %** | ✅ **0.35 %** — `−0.127093 → −0.127532` |
| **P4** | Check B unchanged | ✅ 98.4 / 98.3, sign 32-32 |
| **P5** | COVERAGE **57 → 64**, `UNADJUDICATED` −8 | ✅ **64/377 = 17.0 %**, 268 → 260 |
| **P6** | `endo` not predicted (trap 12) | `endo` 202 → **209** (+7, no auxiliary), `exo` 70 → **76** (+6 — `AU_PI_US` is residual-free), `param` 517 → **529** (+12) |

**Ratchets unmoved and not re-pinned (G7):** `TOTALGAP` **100**, `INSIDE` **11**, DEFECT 36.
`pilot_gate` **ALL PASS**. Phase attribution **25 of 25 LOCALISED, 0 OPEN**. Shock battery unchanged.

⚠ **115 legs moved with a leg whose coefficient is 0.01 against `au_s_uip = 0.34` and
`au_s_tot = 3`.** The moves are small — the largest RER change is 11.9 % and the monetary one 0.35 %
— but they are pervasive, because the FX gap feeds the belief h-vectors of every block. **Zero sign
flips**, which is what P2 asked for and what §1.-192's 30 flips make worth stating.

---

## §5 ➡ WHAT STAGE 5 HANDS FORWARD

* ⭑ **`s_bar` is HELD, deliberately.** §1.-169 measured it takes `eps_tot_perm`/RER from lr −3.086
  to **−0.0019, INSIDE**, and that it moves `TOTALGAP` the wrong way. **Landing it here would have
  confounded the foreign block's own effect**, which control C1 exists to isolate. It is the
  obvious next step and it is a step, not a footnote.
* **Blocked and named:** `tp`/`pv_i`/`i_10y_eh` (the **closed** R-B3 ruling — not re-litigated);
  `e_level` and the AUD commodity chain (spine-tainted, §1.-193); the credit chain
  `i_au`/`lev_nfc_gap`/`s_COE`/spreads/`wacc` (its external reader is `uc_k`, STAGE 7, **and** it
  reads `i_10y`, a LEVEL where the twin has only a gap — inert twice over); `i_lh` (STAGE 7).
* **Re-sequenced with the spine:** `p_oil_usd_level`, `p_fuel_usd_level`, `pcm_f_level`, `cn_gap` —
  each portable today, each with a spine-tainted only-reader. ⭑ `cn_gap` is a **pure AR(0.365) on
  `eps_cn`**, so the driver's *"likely `DATA:` — check `fred_china_ip_yoy.csv`"* is **wrong about the
  blocker**: it needs no data at all, only a reader.
* ⚠ **Check D's 21 pinned pairs are a standing hazard, not a closed item.** Every one becomes live
  the day an OLS equation reads the shorter name.
