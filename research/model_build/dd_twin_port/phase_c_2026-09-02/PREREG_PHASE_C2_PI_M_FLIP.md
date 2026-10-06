# PREREG — PHASE C STEP 2: `AU_PI_M` frozen varexo ⇒ live composite

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b3f98b4e | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin BEFORE: endo 345 (aux 67) | exo 119 | param 701 | mod_sha1 8e8a1d545158 | coverage 137/377 -->

## §0 WHAT AND WHY

`au_pac.mod:3056` — `pi_m = w_m_ne*pi_m_ne + w_m_e*pi_m_e`, at `w_m_ne = 0.95` / `w_m_e = 0.05`.
STEP 1 built both inputs. This makes the twin's `AU_PI_M` **live**.

**It closes three named things:** Check F's remaining frozen `AU_PI_M`; the CPI's dead import leg
(`prices.mod:860`, `au_pc_omega = 0.2162` multiplying a frozen varexo); and — **not on the
driver's list** — `consumption.mod:625`'s refusal of the `pv_yh` `pi_m` leg, which was declined
because *"the joint model's `AU_PI_M` is a varexo whose zero is NOT `pi_ss_au`"*. That ceases to
be true here.

## §1 ⭐⭐⭐ TWO SCOPING QUESTIONS, BOTH SETTLED BY MEASUREMENT, BOTH THE OPPOSITE OF MY FIRST READ

### 1.1 "Does this break the belief insulation?" — **NO. IT REPAIRS IT.**

`AU_PI_M` is read at lag −1 by **ten `pe_*` PAC expectation components**. My first reading was
that flipping it to endogenous would let live values into an insulated belief layer.
**Measured against production, that is backwards:** `au_pac.mod:2103` has
`b_pi_au_gap = ... + beta_pc_m_belief*(pi_m(-1) - pibar_au(-1))`, and the PV literals at `:2691`,
`:2753`, `:2761` all read `(pi_m(-1) - pi_ss_au)`. **There is no `b_pi_m` in production at all**
(grep: zero hits). Production's belief VAR is insulated in its **own `b_*` states** and reads
**three live outside variables** — `piQ`, `pi_m`, `dln_pcom`. ⇒ a **live** `AU_PI_M` is
production's structure; the frozen varexo is the deviation.

### 1.2 "Where can the equation live?" — **`imports.mod`, and `AU_PIBAR` is the exact precedent**

It cannot live in `prices.mod`: that file includes `belief_core_eqns.inc` (`:668`), which already
carries `[name='AU_PI_M']` (`:149`). ⭐ **But `AU_PIBAR` has the identical dual role and the twin
already solved it**: a belief-core AR stand-in at `belief_core_eqns.inc:133`, **and** a live
equation in belief-core-free `policy.mod:142` — and `AU_PIBAR` is **endogenous** in the joint
model. `AU_PI_M` follows it verbatim. `imports.mod` is belief-core-free, runs at **PILOT step 7e**
(after `prices` at 7c, so both inputs are in `dbase`), and `pi_m` is an imports object.

## §2 ⛔⛔ THE MEASUREMENT THAT SETS THE PREDICTIONS — THIS IS NOT A ONE-LINE FLIP

`AU_PI_M` is endogenous ⇒ its **history** must satisfy the composite, so `imports.m` regenerates
it, **and the belief mint's input changes with it**. Measured on the live `dbase`:

| | mean %/q | sd |
|---|---|---|
| `AU_PI_M` (belief-law, current) | +0.5416 | 2.1447 |
| `0.95*AU_PI_M_NE + 0.05*AU_PI_M_E` | +0.4912 | 2.2521 |

**`corr = +0.2995`. `mean|diff| = 1.878 %/q`, `max|diff| = 9.880 %/q`.** ⇒ **the two series are
only weakly related, so the `h_pac_*` vectors WILL change and MANY LEGS WILL MOVE.** ⭑ The
composite's tail mean is **+0.6456** against `pi_ss_au = 0.625` — the SS is right, which is the
half that makes `consumption.mod:625`'s objection go away.

⚠ **THIS STAGE CANNOT BE MADE INERT.** STEP 1 was deliberately inert so this one's attribution
would be exact; there is no smaller coherent decomposition here, because an object's history and
its equation must agree or Check H fails by construction.

## §3 WHAT IS BUILT — `imports.mod` + `imports.m`

```
var      AU_PI_M
varexo   AU_PI_M_NE  AU_PI_M_E     // foreign reads; prices cherrypicks both (trap 35/41)
params   au_wm_ne = 0.95   au_wm_e = 0.05    // = w_m_ne / w_m_e, PORTED via pprod

[name='AU_PI_M']
AU_PI_M = au_wm_ne*AU_PI_M_NE + au_wm_e*AU_PI_M_E;      // au_pac.mod:3056, RESIDUAL-FREE
```
`imports.m` regenerates `dbase.AU_PI_M` from the same expression and cherrypicks `'AU_PI_M'`.
⛔ Every term PERCENT; no bridge. §7.3: LHS bare. Not a PAC host, so §7.4 does not apply.

## §4 PREDICTIONS

| # | prediction | kill |
|---|---|---|
| **C2-P1** | `endo 345` (unchanged — `AU_PI_M` moves varexo→endo), `exo 118` (−1), `param 703` (+2) | a different triple ⇒ read Check S before anything else |
| **C2-P2** | `CHECK S: PASS`; ⭐ **`CHECK F` loses its `AU_PI_M` frozen row** | F still listing it ⇒ the flip did not reach the joint model |
| **C2-P3** | ⭐ **MANY legs move** (§2: corr 0.30) | ⚠ **0 legs moved is a FAILURE here**, and is what a dropped cherrypick looks like — read P1/P2 first |
| **C2-P4** | `PILOT ALL PASS`; three BGP walls; both PF wall sets hold | any wall ⇒ **REVERT** |
| **C2-P5** | Check **Z** does **not grow**: `DEFECT ≤ 28`, TOTALGAP `≤ 100`, INSIDE `≥ 11` | grows **and unattributable** ⇒ **REVERT** |
| **C2-P6** | coverage **137 → 138** (`pi_m` PORT: a pure two-term identity, both inputs live, no substitute read **directly**) | a different number ⇒ re-argue the adjudication |
| **C2-P7** | ⭐ the standing regression `eps_pibar_au/policy_rate_ann_pp` (cert **+0.1505 @Q25**, twin **−0.0552 @Q38**, tiers **123**, a **SIGN MISS**) **improves or is unchanged** | ⚠ **not a kill on its own** — see below |

⚠⚠ **C2-P7 IS DISCLOSED, NOT WALLED, AND THE REASON IS EVIDENTIAL.** The driver's §1.1 attributes
this row to the CPI/`AU_PI_M` chain; the leg's **own** blocker text attributes it to
*"the worse Taylor input unemployment_gap_pp → employment"*. **Those are different causes**, and I
have not measured which dominates. Predicting improvement and then claiming credit for it would be
reasoning from the driver's summary — the §3.1 error class. It is recorded as a **measurement to
report**, not a success criterion.

## §5 CONTROLS

- **C2-C1** `dbase.AU_PI_M` satisfies `au_wm_ne*AU_PI_M_NE + au_wm_e*AU_PI_M_E` to 1e-12 (residual-free).
- **C2-C2** ⭐ **the weights sum to 1 in production** (`w_m_ne + w_m_e = 1` to 1e-12). A composite
  whose weights do not sum to one changes the SS, and the SS is the whole reason this flip is worth
  making. *Can be seen to fail: it is production's arithmetic, not an assumption.*
- **C2-C3** the new history's tail mean is within `0.10` of `pi_ss_au = 0.625` — the
  `consumption.mod:625` objection, tested rather than asserted.
- **C2-C4** ⭐ **BEFORE/AFTER on the belief input, recorded not asserted**: `corr`, `mean|diff|`
  and `max|diff|` between the retired belief-law series and the composite, written to the report.
  This is what makes C2-P3's "many legs moved" attributable to a *named* magnitude.
- **C2-C5** no new parameter name is a substring of any other compiled parameter, both directions
  (Check D / §7.8), swept over the live list.
- **C2-C6** **RULE 15 / A-C7**: `AU_PI_M` is in `imports.mod` **and** in `imports.m`'s cherrypick
  list, asserted **in the block, before the battery**.
- **C2-C7** ⚠ **Check C's NC4 will change** (`AU_PI_M` is currently `core-only`). Predicted, and to
  be **adjudicated in the pin with a reason — never by weakening NC4**.

## §6 KILL CLAUSES

1. `PILOT GATE` not ALL PASS, any BGP wall, or a PF wall set regresses ⇒ **REVERT**.
2. Check **Z**'s set grows **unadjudicated**, or TOTALGAP/INSIDE worsens **and** is unattributable
   ⇒ **REVERT**.
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate** ⇒ **REVERT.** §1.-263's exact clause, and
   the one I must not adjudicate past. A sign flip *toward* cert is a gain, not a trip.
4. Any control C2-C1..C7 fails ⇒ **STOP** (C2-C2, C2-C5, C2-C6 are pre-battery).
5. Check **H** reports the new `AU_PI_M` history disagreeing with its joint equation ⇒ fix the
   **construction**, not a pin (STEP 1's lesson).
