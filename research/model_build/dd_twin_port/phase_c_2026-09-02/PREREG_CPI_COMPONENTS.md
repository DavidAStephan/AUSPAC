# PREREG — **STAGE 2: THE CPI's FOOD AND ENERGY COMPONENTS.** Seven equations, INERT BY CONSTRUCTION.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 00db3057 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin BEFORE (battery MQ3): endo 348 (aux 68) | exo 119 | param 704 | mod_sha1 98cf4b46a72a | coverage 139/377 -->

## §0 WHAT AND WHY

§1.-272 measured that the certified `cpi_inflation_qtr_pp` leg is production's **`pi_au`**, a
four-component aggregate, and that **its entire +0.1965 Q1 spike is food (+0.1055) and energy
(+0.1335)** while **core is −0.0424**. It also measured that `pi_au_core` **is** `pi_c`, the
equation the twin's `AU_CPI` models — so **the twin is not wrong-signed on the object it models;
it simply has no food or energy component at all.**

⇒ **This stage builds those two components.** It is the first half of making the twin's CPI *the
same object* as the certified leg.

⛔ **INERT BY CONSTRUCTION.** Nothing reads `AU_PI_AU_EN` or `AU_PI_AU_FOOD` yet — the aggregate
`pi_au` and the `AU_PQ` repoint are **STAGE 3**. This is §1.-251's idiom, as PHASE C STEP 1 and
STAGE 1 used it: **land the components inert so STAGE 3's attribution is exact.**

⛔⛔ **AND IT DOES NOT PROMISE THE MAGNITUDE.** Landing the components changes no leg. Even STAGE 3
will only make the objects **match**; the components carry their own coefficients and
`AU_P_QNM_L` remains a ruled SUBST. **This is an OBJECT REPAIR, and the leg's verdict is to be
re-adjudicated, not assumed won.**

## §1 HOME — `prices`, for the fourth time and the same reason

The seven equations read `AU_P_QNM_L` / `AU_PQ_NM_CYC` (STAGE A), `AU_P_M_E_L` (PHASE C STEP 1),
`AU_E_L` (PHASE B), `AU_P_OIL_USD_L` (mining) and `AU_PIBAR`. **`AU_E_L` is built in `prices.m` at
PILOT step 7c and `mining` runs at step 5**, so `prices` is again the first block where all of
them are live. **All six inputs verified ENDOGENOUS in `consumption_joint.mod`** (one equation
each, none in the `varexo` block); `AU_P_OIL_USD_L` needs a `varexo` declaration in `prices.mod`
(trap 35/41 — mining owns and cherrypicks it).

## §2 WHAT IS BUILT — SEVEN EQUATIONS, ALL FROM PRODUCTION'S OWN LINES

```
[name='AU_P_OIL_AUD_L']      // au_pac.mod:2653 -- pure identity
AU_P_OIL_AUD_L = AU_P_OIL_USD_L + AU_E_L;

[name='AU_P_EN_STAR_L']      // :3302
AU_P_EN_STAR_L = (1 - au_en_omega)*AU_P_QNM_L + au_en_omega*AU_P_M_E_L;

[name='AU_PI_AU_EN']         // :3308
AU_PI_AU_EN = AU_PIBAR + au_en_rho*(AU_PI_AU_EN(-1) - AU_PIBAR)
            + (1 - au_en_rho)*((AU_P_EN_STAR_L - AU_P_EN_STAR_L(-1)) - AU_PIBAR)
            + au_en_ecm*(AU_P_EN_STAR_L(-1) - AU_P_EN_L(-1));

[name='AU_P_EN_L']           // :3305
AU_P_EN_L = AU_P_EN_L(-1) + (AU_PI_AU_EN - AU_PIBAR) + au_piss_au;

[name='AU_P_FOOD_STAR_L']    // :3290
AU_P_FOOD_STAR_L = AU_P_QNM_L + au_food_omega*(AU_P_OIL_AUD_L - AU_PQ_NM_CYC);

[name='AU_PI_AU_FOOD']       // :3296
AU_PI_AU_FOOD = AU_PIBAR + au_food_rho*(AU_PI_AU_FOOD(-1) - AU_PIBAR)
              + (1 - au_food_rho)*((AU_P_FOOD_STAR_L - AU_P_FOOD_STAR_L(-1)) - AU_PIBAR)
              + au_food_ecm*(AU_P_FOOD_STAR_L(-1) - AU_P_FOOD_L(-1));

[name='AU_P_FOOD_L']         // :3293
AU_P_FOOD_L = AU_P_FOOD_L(-1) + (AU_PI_AU_FOOD - AU_PIBAR) + au_piss_au;
```

Six new parameters: `au_en_omega` 0.3656, `au_en_rho` 0.1518, `au_en_ecm` 0.0317,
`au_food_omega` 0.1171, `au_food_rho` 0.3667, `au_food_ecm` 0.0695 — all PORTED via `pprod`.

⛔⛔ **ONE LEG IS DELIBERATELY OMITTED FROM EACH INFLATION EQUATION, AND IT IS A STRUCTURAL ZERO.**
Production writes `+ delta_energy_pcom*(dln_pcom + e_level − e_level(-1))` and the food twin of
it. **`delta_energy_pcom = 0` and `delta_food_pcom = 0`**, and production's own comment on both
lines says *"SHIPS 0: see the parameter block"*. ⇒ carrying them would ship a **dead channel
wearing a live leg's name** — trap 11, and the `alpha_pib = 0` precedent this file already
follows. **CONTROL EF-C6 asserts both are still zero**, so the day production makes one non-zero
this decision is re-adjudicated rather than silently wrong.

⭐ **NO UNIT BRIDGE ANYWHERE, AND THAT IS MEASURED.** Every object is PERCENT-class:
`AU_P_OIL_USD_L` (sd 93.2), `AU_P_M_E_L` (79.4), `AU_P_QNM_L` (21.8), `AU_E_L` (16.8),
`AU_PIBAR` (0.039, a %/q rate). Production's equations are PERCENT throughout. **CONTROL EF-C5
asserts the level inputs are PERCENT-sized** so a future rebase cannot silently make this a 100×
error — the `AU_DPCOM` lesson from STAGE 1.

## §3 ⭐⭐ THE TWO SEEDING DECISIONS, BOTH CHECKED RATHER THAN INHERITED

- **`AU_PI_AU_EN` / `AU_PI_AU_FOOD` seed at `AU_PIBAR`, not at 0.** Production writes
  `pi_au_x = pibar_au + rho*(pi_au_x(-1) − pibar_au) + …`, so at rest **the rate IS `pibar_au`**.
  ⚠ This is the **opposite** of STAGE 1's `AU_PI_Q_M`, which seeds at **0** because `pi_Q_m` has
  no `pibar` anchor. **The family has no default; each equation's own algebra decides.**
- **`AU_P_EN_L` / `AU_P_FOOD_L` take ECM-ZERO-AT-LAUNCH** (§8.3), seeded so the disequilibrium
  against their star levels is **exactly 0** at launch. Both carry an ECM term, so launch-zero
  would inject a constant into an error-correction term — battery `PHB1`'s abort verbatim.
  ⚠ Again the opposite of STAGE 1's `AU_P_QM_L`, which is launch-zero **because it carries no ECM**.

## §4 PREDICTIONS

| # | prediction | kill |
|---|---|---|
| **EF-P1** | `endo 355` (+7), `aux 68` (**unchanged** — every lag is (-1), no second lag anywhere), `exo 119`, `param 710` (+6) | a different triple ⇒ read Check S **before anything else** (§8.1) |
| **EF-P2** | `CHECK S: PASS`; all seven names cherrypicked | S failing ⇒ the equations did not reach the joint model |
| **EF-P3** | ⭐ **`0 of 136 legs move` — INERT BY DESIGN** | ⚠ **any leg moving is a FAILURE** — something reads these that should not |
| **EF-P4** | `PILOT ALL PASS`; three BGP walls; both PF wall sets | any wall ⇒ **REVERT** |
| **EF-P5** | Check **Z** stays at **28**; TOTALGAP 100, INSIDE 11 | growth ⇒ **REVERT** |
| **EF-P6** | coverage **139 → 144** (+5): `p_oil_aud_level`, `p_energy_level`, `pi_au_energy`, `p_food_level`, `pi_au_food` **PORT**; `p_energy_star_level` and `p_food_star_level` **SUBST** (both read `AU_P_QNM_L` **directly**) | ⚠ adjudicate **row by row** against `coverage_map_pin.txt:102`, never from this number (§1.-264(7)) |

⛔⛔ **EF-P3 IS THE DANGEROUS ONE AND §8.1 IS WHY.** An inert stage's predicted result is
**byte-identical to a dropped cherrypick**. ⇒ **read the dimension triple and Check S BEFORE the
legs**, and treat `0 legs moved` as evidence only after EF-P1 and EF-P2 have passed.

## §5 CONTROLS — all in the block, before a battery

- **EF-C1** `AU_P_OIL_AUD_L` satisfies `AU_P_OIL_USD_L + AU_E_L` to 1e-12, **full series**.
- **EF-C2** both star levels satisfy their blends to 1e-12, **full series**.
- **EF-C3** both inflation rates and both accumulators satisfy their own written laws to 1e-10,
  **swept over the FULL series, not the range the loop wrote** (§6's sharpened form).
- **EF-C4** ⭐⭐ **THE BASE CONTROL** — each ECM disequilibrium is **exactly 0** at launch. On a
  wrong base this is O(1-100): battery `PHB1`'s abort, and STAGE 1's `C1-C3` idiom.
- **EF-C5** unit class — every level input is PERCENT-sized (`sd > 1.0`), so the **absence** of a
  bridge is asserted rather than assumed (the `AU_DPCOM` lesson).
- **EF-C6** ⭐ `delta_energy_pcom` and `delta_food_pcom` are **still exactly 0** in production
  (trap 11 / §6.1's inverse) — the omitted legs are structural zeros, and this re-opens the
  decision if production ever changes them.
- **EF-C7** Check D substring sweep over all six new names, **both directions**, over the live
  list **and against each other**.
- **EF-C8** **RULE 15**: all seven names in `prices.mod` **and** in the cherrypick list, asserted
  in the block. **Matters MOST on an inert stage.**
- **EF-C9** ⭐ all seven series **MOVE** — "inert in the model" and "flat" are different claims.

## §6 KILL CLAUSES

1. `PILOT GATE` not ALL PASS, any BGP wall, or a PF wall set regresses ⇒ **REVERT**.
2. Check **Z** grows, or TOTALGAP/INSIDE worsens ⇒ **REVERT**.
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT.** §1.-263's clause, unchanged.
   ⚠ On an inert stage **no leg should move at all**, so any flip is doubly disqualifying.
4. Any control EF-C1..EF-C9 fails ⇒ **STOP**.
5. Check **H** disagrees with any of the seven joint equations ⇒ fix the **construction**, not a pin.
