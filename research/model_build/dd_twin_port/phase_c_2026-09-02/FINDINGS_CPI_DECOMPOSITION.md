# FINDINGS — ⭐⭐⭐ **THE TWIN'S CPI IS NOT WRONG-SIGNED. THE PARITY LEG HAS BEEN COMPARING CORE AGAINST HEADLINE.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 5612f7be | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->

**Instrument:** `research/model_build/dd_twin_port/phase_c_2026-09-02/prod_cpi_q1_probe.m` — a **production** run
(REGIME=0), normalisation copied from `standard_shocks_run.m` (`pcombar → +10.00 @Q399`) so every
number is directly comparable with the certified CSV. **Read-only w.r.t. `dynare/`: it compiles
and simulates `au_pac.mod`, as the gates do, and edits no production file.**

---

## §1 THE DECOMPOSITION — EXACT, AND IT ANSWERS THE QUESTION

`eps_tot_perm`, `pi_au` (**the certified `cpi_inflation_qtr_pp` leg**, `make_shock_csvs.m:22`),
decomposed against `au_pac.mod:2293`:

| term | Q1 | Q2 | Q3 | Q4 |
|---|---|---|---|---|
| **food** `w_cpi_food=0.17 × pi_au_food` | **+0.1055** | +0.0426 | +0.0153 | +0.0040 |
| **energy** `w_cpi_energy=0.07 × pi_au_energy` | **+0.1335** | +0.0347 | +0.0040 | −0.0025 |
| rent `w_cpi_rent=0.065 × (pibar_au + pi_Q_dw)` | −0.0000 | +0.0003 | +0.0003 | +0.0003 |
| **core** `0.695 × pi_au_core` | **−0.0424** | −0.0394 | −0.0325 | −0.0264 |
| **SUM** | **+0.1965** | +0.0381 | −0.0130 | −0.0246 |
| `pi_au` actual | **+0.1965** | +0.0381 | −0.0130 | −0.0246 |
| residual | 2.8e-17 | −4.2e-17 | −3.1e-17 | 0 |

**Residual ~1e-17 ⇒ this IS production's equation, not a reconstruction.** `[stated]`

⭐⭐⭐ **THE ENTIRE +0.1965 Q1 SPIKE IS FOOD (+0.1055) AND ENERGY (+0.1335). CORE CONTRIBUTES
−0.0424 — IT IS NEGATIVE AT IMPACT.**

## §2 ⭐⭐⭐ AND `pi_au_core` **IS** `pi_c` — THE EQUATION THE TWIN MODELS

| | Q1 | Q2 | Q3 | Q4 |
|---|---|---|---|---|
| `pi_au_core` | −0.0610 | −0.0568 | −0.0468 | −0.0380 |
| `pi_c` | −0.0610 | −0.0568 | −0.0468 | −0.0380 |

Identical (`pi_au_core` reads `pi_c` + `eps_pi`, `:3316`). And the twin's `AU_CPI`
(`prices.mod:915`) is **modelled on `pi_c`** — `rho`, an `omega` import weight, VA and govt
weights, plus GST — with **no food, energy or rent component at all**
(`AU_PI_AU`, `AU_PI_AU_FOOD`, `AU_PI_AU_ENERGY`: **zero occurrences** in `consumption_joint.mod`).

⇒ ⭐⭐⭐ **THE TWIN'S CPI TRACKS PRODUCTION'S CORE, AND PRODUCTION'S CORE IS *ALSO* NEGATIVE AT
IMPACT.** The twin is **not wrong-signed on the object it actually models.** **The parity leg has
been comparing the twin's core-shaped CPI against production's HEADLINE all along.** `[stated]`

---

## §3 ⛔⛔ THIS CORRECTS §1.-270 — THE MISSING IMPULSE IS **NOT** THE MINING VA DEFLATOR

§1.-270 concluded the twin's missing ToT impact impulse was the **mining VA deflator**. **That is
right about the GDP-deflator leg and wrong about the CPI leg**, and the probe separates them:

- ✅ **`piQ` @Q1 = +1.1888**, reproducing the certified `gdp_deflator_inflation_qtr_pp` **exactly** —
  and `d(p_Qm_level)` @Q1 = **+10.19**, so the mining slice *is* that leg's impulse. **§1.-270 holds
  for `piQ`.**
- ⛔ **But `pi_c` @Q1 = −0.0610, and its dominant term is the IMPORT leg at −0.0612** —
  `pi_m_ne` @Q1 = **−0.8354**, because `pcm_aud_level` falls **−1.6435** on the appreciation.
  **The mining deflator does not reach the CPI**, and production makes sure of it: `piQ_dom`
  (`:2347`) is defined as *"pQ_level EXCLUDING the mining slice (export prices households never
  pay)"*.

⇒ **STAGE 1 (§1.-271) remains a faithful, clean port that explains the `piQ` leg — but its stated
MOTIVATION named the wrong leg.** The port is sound; the story attached to it was not. `[stated]`

---

## §4 ⭐ WHY THREE STAGES FAILED — THEY REFINED THE CORE WHEN THE GAP WAS IN THE COMPONENTS

`theta_rer` (§1.-263), the `AU_PI_M` composite (§1.-266) and the `pi_c` full port (§1.-268) all
added legs to the twin's **single blended CPI** — i.e. to **core**. Production's core is
**negative at impact and stays negative**, so every one of them made the *core* more negative
while the certified leg's spike lives entirely in **food and energy**, which the twin does not
model. **The peak statistic could not improve, whatever those stages did to the core.** `[inferred]`
— the arithmetic in §1 is `[stated]`; the attribution of the three failures to it is the inference.

---

## §5 ⭐⭐⭐ THE STAGE THIS NAMES, AND IT IS PRICED

**Port production's CPI decomposition.** Every terminal input already exists in the twin:

| production eq | blocker | twin status |
|---|---|---|
| `p_oil_aud_level` (`:2654`) | **NONE** | ⭐ one identity; `AU_P_OIL_USD_L` and `AU_E_L` both live |
| `p_energy_star_level` (`:3303`) | `UPSTREAM-SUBST:pQ_level_nm` | ⭐ **`p_M_e_level` = `AU_P_M_E_L` is PORT — PHASE C STEP 1 built it**; only a SUBST, not an absence |
| `p_energy_level` (`:3306`) | `pi_au_energy` | accumulator |
| `pi_au_energy` (`:3312`) | its own level + star | — |
| `p_food_star_level` (`:3291`) | `pQ_level_nm`, `pQ_level_nm_cyc` (both SUBST), `p_oil_aud_level` | needs row 1 |
| `p_food_level` (`:3294`) | `pi_au_food` | accumulator |
| `pi_au_food` (`:3300`) | its own level + star | — |
| `pi_au_core` (`:3316`) | `UPSTREAM:pi_c` | reads `pi_c` + `eps_pi` **only** |
| `pi_au` (`:2295`) | the three components | `pi_Q_dw` → `AU_PI_Q_DW` is **PORT** |

⭐⭐ **THE ENERGY HALF IS THE LARGEST Q1 CONTRIBUTOR (+0.1335) AND IS FULLY UNBLOCKED TODAY** —
its driver `p_fuel_aud_level` is **+7.6095 @Q1** in production and is **already `PORT` in the twin
as `AU_P_FUEL_AUD_L`**, built by PHASE C STEP 1. ⭑ The food half needs **one** further identity
(`p_oil_aud_level`, blocker `NONE`; production's is **+8.3565 @Q1**).

⇒ **~8-9 equations, no new data, and two prior stages already paid for its inputs.**

⚠ **WHAT THIS DOES NOT PROMISE.** Landing the decomposition makes the twin's CPI *the same object*
as the certified leg. It does **not** guarantee the leg's magnitude matches — the components carry
their own coefficients and the twin's `pQ_level_nm` substitute is SUBST. **Pre-register it as an
object repair, and expect the verdict to be re-adjudicated, not automatically won.**

## §6 ⚠ AND AN INSTRUMENT QUESTION FOR THE PRINCIPAL

The certified leg is `pi_au`; the twin's counterpart is a `pi_c`-shaped equation. **Whether the
parity battery should keep scoring them against each other is a ruling, not a repair** — the same
class as the `gdp_deflator_inflation_qtr_pp` NULL (§1.-270). Landing §5 dissolves the question by
making the objects match; until then, **the leg's verdict should be read as an object mismatch
rather than as a twin defect.**
