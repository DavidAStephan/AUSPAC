# FINDINGS — **STAGE 2 LANDED: THE CPI's FOOD AND ENERGY COMPONENTS.** Seven equations, inert by design, coverage 139 → 144.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 00db3057 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin AFTER: endo 355 (aux 68) | exo 119 | param 710 | mod_sha1 ec38fc7814af | coverage 144/377 -->

**Prereg:** `PREREG_CPI_COMPONENTS.md`. **Batteries:** `EF1` (Check H caught a real construction
defect) → **`EF2`** (the landing, 0 aborts).

---

## §1 WHAT LANDED, AND EVERY PREDICTION HIT

Seven equations from `au_pac.mod:2653, :3290, :3293, :3296, :3302, :3305, :3308` — oil-in-AUD,
and the **food** and **energy** CPI components with their star levels and level accumulators — at
`omega_en 0.3656`, `rho_en 0.1518`, `b_ECM_en 0.0317`, `omega_food 0.1171`, `rho_food 0.3667`,
`b_ECM_food 0.0695`, all PORTED via `pprod` and asserted to 1e-12.

| | result | prediction |
|---|---|---|
| dimension triple | `endo 355 (aux 68) \| exo 119 \| param 710` | **EF-P1 exact on all four** |
| `PILOT GATE` | **ALL PASS** | EF-P4 |
| legs | **136 IDENTICAL** | **EF-P3 exact — inert by design** |
| Check **Z** / walls / PF | **unchanged** (absent from the token diff) | EF-P5 |
| coverage | **139 → 144/377 = 38.2 %** | **EF-P6 exact** |
| controls | **EF-C1..EF-C9 ALL PASS** | — |

⭐ **The `aux 68` prediction was derived, not guessed:** every lag here is `(-1)`, so the
preprocessor mints none — unlike STAGE 1, whose `AU_E_L(-2)` forced exactly one. **Two stages,
two different aux predictions, both stated in advance and both exact.**

⭐ The `EF2` token diff against `MQ3` is **the tag, the dimension triple, one solver-noise digit**
(`1.144e-15 → 1.143e-15`, far inside the `1e-10` wall) **and nothing else** — no guard line
differs.

---

## §2 ⛔⛔ CHECK H CAUGHT A REAL DEFECT IN MY CONSTRUCTION, AND THE SIGNATURE NAMED IT

Battery `EF1` returned:

```
UNPINNED  AU_P_FOOD_L     max 6.250e-01
UNPINNED  AU_P_EN_L       max 6.250e-01
UNPINNED  AU_PI_AU_FOOD   max 2.854e-01
```

⭐⭐⭐ **`6.250e-01` IS `pi_ss_au` EXACTLY**, and that is the whole diagnosis. I had written
`nonef(1:i0ef) = false`, **excluding the pre-launch region from the NaN mask and leaving it
flat-filled at the seed**. These accumulators carry a **constant** (`+ au_piss_au`), and a flat
step cannot satisfy a law with a constant — so every pre-launch step was off by exactly it.

⇒ **THE CONSTRUCTION WAS FIXED, NOT PINNED** (§9): the whole non-evaluable region is now NaN,
which is STEP 1's `pmne(~finpm) = NaN` verbatim. `EF2` returns **Check H: PASS** with all three
gone from the breach list.

⭐⭐ **AND IT EXPOSES SOMETHING ABOUT STAGE 1.** `AU_P_QM_L` (§1.-271) carries the **identical**
`nonev(1:i0qm) = false` pattern and **passed Check H** — because `au_pac.mod:2405` carries **no
constant**, so a flat zero region happens to satisfy it. **That was luck, not a different
convention**, and it is recorded here so the next reader does not mistake it for one.

⛔ **This is the third time in one session that a guard or control caught my own defect** — STEP 1's
vacuous control, STAGE 1's over-strict assert, and now this. Each time the guard was right.

---

## §3 ⭐⭐ TWO SEEDING DECISIONS, BOTH THE **OPPOSITE** OF STAGE 1's

- **The rates seed at `AU_PIBAR`, not at 0.** Production writes
  `pi_au_x = pibar_au + rho*(pi_au_x(-1) − pibar_au) + …`, so **at rest the rate IS `pibar_au`**.
  STAGE 1's `AU_PI_Q_M` seeds at **0** because `pi_Q_m` has no `pibar` anchor at all.
- **The levels take ECM-ZERO-AT-LAUNCH** (§8.3), measured at **0.000e+00** by EF-C4. STAGE 1's
  `AU_P_QM_L` is **launch-zero** precisely because it carries no ECM.

⇒ ⭐ **THE FAMILY HAS NO DEFAULT; EACH EQUATION'S OWN ALGEBRA DECIDES.** Both stages were written
in the same session and land on opposite conventions **for stated reasons**, which is the point.

## §4 ⛔ TWO LEGS DELIBERATELY OMITTED — STRUCTURAL ZEROS, NOT SIMPLIFICATIONS

Production writes `+ delta_energy_pcom*(dln_pcom + e_level − e_level(-1))` on both inflation
equations. **`delta_energy_pcom = 0` and `delta_food_pcom = 0`**, and production's own comment on
each line reads *"SHIPS 0: see the parameter block"*. Carrying them would ship a **dead channel
wearing a live leg's name** — trap 11, and the `alpha_pib = 0` precedent. **CONTROL EF-C6 asserts
both are still zero**, so the day production changes either, the decision is re-opened rather than
silently wrong.

## §5 COVERAGE 139 → 144, DERIVED ROW BY ROW

**5 PORT / 2 SUBST**, from `coverage_map_pin.txt:102`'s DIRECT-vs-INDIRECT rule:
- **SUBST**: `p_energy_star_level`, `p_food_star_level` — both read `AU_P_QNM_L` (and the food one
  also `AU_PQ_NM_CYC`) **directly**, inheriting the §1.-245(7) PERMANENT ruling.
- **PORT**: `p_oil_aud_level` (a pure identity, structurally identical to `p_fuel_aud_level`),
  `pi_au_energy`, `pi_au_food` (every production term present; their read of the SUBST star is
  **indirect** — they read the star, not `AU_P_QNM_L`), `p_energy_level`, `p_food_level` (the
  `AU_P_M_L` / `AU_P_IB_L` accumulator family).

## §6 POST-LANDING GUARDS — THREE FIRED, ALL ADJUDICATED

Check **C** (the inventory regenerated — the **self-healing** behaviour §1.-272(6) documents, not a
flake), Check **T** (nine claim sites across `prices.mod` and `prices.m`, all **TRUE**, adjudicated
with their evidence), Check **U** (the RDP dimension triple → 355/287/119/710; Check **I**
re-verified). **Final sweep: 16 of 17 clean**, `X` and `Z` in their pinned states, `W` failing by
design.

## §7 ⛔ WHAT THIS DOES **NOT** CLAIM

**No leg moved, and none was meant to.** This stage builds the components; **STAGE 3** is the
aggregate `pi_au` plus the `AU_PQ` repoint, and only then does the twin's CPI become **the same
object** as the certified leg. ⚠ **Even then the magnitude is not promised** — the components
carry their own coefficients and `AU_P_QNM_L` remains a ruled SUBST. **Pre-register STAGE 3 as an
object repair and expect the leg's verdict re-adjudicated, not automatically won.**
