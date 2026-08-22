# DECISION RULE — stage 3, session 2: the `ih` (dwelling) state port

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 9e749a35 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**PRE-REGISTERED before any change.** Stage 3's rollout under R-B2 (§1.-89), the §1.-90 kill
having been lifted at §1.-95. Production untouched; R6 holds; one change, measured.

---

## §1 — The precondition, READ FROM THE COMPILED MODEL (never the aux spec — §1.-90/§1.-93)

`au_pac.mod:2192`:

```
ih_hat = rho_ih_aux*ih_hat(-1) + ln_Leff_cyc(-1)*a_ih_y
       + (i_gap(-1)/100)*a_ih_i + (pi_au_gap(-1)/100)*a_ih_pi + u_gap(-1)*a_ih_u
       + a_ih_uc*uc_h_gap(-1) + a_ih_hd*hd_gap(-1) + a_ih_ph*ph_gap(-1)
       - a_ih_pnew*((p_IH_level(-1)-p_C_level(-1))/100) + eps_var_ih
```

with, from `model_object.json`:

| loading | value | twin status |
|---|---|---|
| `a_ih_i`, `a_ih_pi`, `a_ih_u` | **0 / 0 / 0** | **DEAD — must never be declared.** Wiring any of them is the Check-J invented-weight failure mode |
| `a_ih_y` | 0.301 = 1 − `rho_ih_aux` exactly | **already ported** (unit LR elasticity on `AU_ELS_L`, §1.-77) |
| `a_ih_uc` | −0.4966 on `uc_h_gap` | **already ported as a PROXY** (`AU_I_GAP` at `a_ih_uc_w` = −0.004966, the /100 bridge visible) |
| **`a_ih_hd`** | **0.301 on `hd_gap`** | **THE PORT. Newly constructible — see §2** |
| `a_ih_ph` | 0.0434 on `ph_gap` | **NOT constructible** — no house-price index anywhere in `data/` (checked: `manual_data_quarterly.csv`, `model_data_quarterly.csv`, `dwelling_data_quarterly.csv`). Disclosed absence, unchanged |
| `a_ih_pnew` | 0.1736 on `(p_IH_level−p_C_level)/100` | **NOT constructible** — no IH deflator (`dwelling_data_quarterly.csv` carries `rent_defl`, a different object). Disclosed absence, unchanged |

**So this block's port is ONE component, and it is the second-largest live loading in the
target — equal to the income loading itself.** Note the shape, because it is the ruling's own
point: the three rate/inflation/slack legs a block like consumption loads are all **zero** here,
and a composite built by analogy with consumption would have declared exactly the wrong states.

⚠ **`hd_gap` enters the live target RAW and LAGGED — `a_ih_hd*hd_gap(-1)` — with NO forward PV
anchor** (contrast consumption, where the live model carries `a_c_yh*pv_yh`, `au_pac.mod:2140`).
The port therefore uses production's raw loading. **Inventing a PV anchor here would be the exact
mirror of §1.-90's error**, which was reading a companion-space encoding where the live model has
a PV. The compiled model is authoritative in both directions.

## §2 — Why `hd_gap` is constructible NOW and was not before

`au_pac.mod:2533`: `hd_gap = rho_hd*hd_gap(-1) + (dln_pop_bar − dln_k_dw)`, `rho_hd` = 0.714 —
dwellings-per-capita scarcity, rising when population outgrows the dwelling stock.

Both inputs now exist in the twin and **neither did when the block was written** (§1.-73):

* `dln_k_dw` → **`AU_KH`**, the twin's OWN dwelling capital stock, built at §1.-76 as an exact
  perpetual inventory of the twin's own `AU_IH` at production's `delta_h`, walled by
  `pilot_gate` WALL 7 and settled at δ_h+g to −0.37 % relative (§1.-84 `ik_closure_probe`).
  It is **endogenous**, so the port makes `hd_gap` an endogenous state, not a bridge filter.
* `dln_pop_bar` → **`AU_POP_L`** (new), population = labour force / participation rate, both on
  `data/labour_macro_series.csv`. Exact, not a proxy — the same two columns `build_dbase.m`
  already divides for `NSTARl`.

⚠ **Two disclosures, stated before the run:** production's is `pop_bar`, a TREND population; the
twin's is measured population from the labour survey (already smooth, and only its **growth**
enters). And the twin's `AU_KH` is anchored on the nonfarm capital stock times a dwelling share,
where `data/dwelling_data_quarterly.csv` carries `K_dw_cvm_annual_june`, a direct dwelling
benchmark — **a better anchor exists and is NOT taken in this pass** (one change at a time,
§1.-78); it is recorded as a named follow-up.

## §3 — THE CHANGE (one component, and the machinery it needs)

1. **Bridge**: `AU_POP_L` (log population, millions, the `PER_MILLION` bridge) and `AU_HD_GAP`
   (production's law evaluated on data, so the inversion has something to match).
2. **`blocks/supply.mod`** — the REALIZED law, where `AU_KH` lives:
   `AU_HD_GAP = au_rho_hd*AU_HD_GAP(-1) + diff(AU_POP_L − log(AU_KH)) + res_AU_HD_GAP;`
   with `au_rho_hd` = 0.714 **ported, not estimated** (a theory-side persistence, coefficient
   policy). ⚠ Written as a SINGLE `diff()` of a difference, never as two `diff()` terms combined
   — the §1.-73/§1.-78 preprocessor-abort shape.
3. **`blocks/dwelling.mod`** — `AU_HD_GAP` joins the `esat_ih` companion as a member with a
   PERCEIVED AR(1) law, and is declared a **kind ll** component at `a_ih_hd_w`. ⚠ It is
   **deliberately NOT cherrypicked**, exactly as `AU_I_GAP` is not: the perceived law is the
   companion's, the realized law is the supply block's. That is the twin's established
   perceived/realized convention (§1.-72), not an oversight.
4. ⚠⚠ **UNITS: `a_ih_hd_w` = 0.301 with NO bridge.** Production's `hd_gap` is FRACTION class
   (accumulated log differences) and `a_ih_hd` multiplies it directly. The block's other ll
   component `AU_I_GAP` is PERCENT class and carries its `/100` inside `a_ih_uc_w`. **Two
   components, two unit classes, each bridge visible at its own weight** — the two-unit-class
   doctrine, and the place this block could silently acquire a 100× error.
5. **New `pilot_gate` WALL 12**: `res_AU_HD_GAP` inverts to machine zero — the bridge and the
   compiled model must be the same object (the WALL 10/11 pattern), with a negative control that
   can be seen failing (a `rho_hd` wrong by 1e-6).
6. `pe_eval_names.m` gains `pe_ih_hd`; `pilot_gate` WALL 6 gains the dwelling component-3 row.

**Nothing else moves.** No wall is widened. `dynatol.f` stays typed at 1e-9.

## §4 — THE K-LADDER (pre-registered; the first failure kills and reverts)

| | test | criterion |
|---|---|---|
| **K0** | the new identity | `res_AU_HD_GAP` inverts to machine zero (WALL 12) **and** its negative control fires |
| **K1** | compile | `dwelling.mod` + `supply.mod` compile; the joint model aggregates |
| **K2** | mint | Design II per-component h finite over every member; the dd GN scalar finite and nonzero |
| **K3** | host NLS | non-degenerate — `au_ecm_pac_ih` in (0,1), and the estimate does not collapse to a bound |
| **K4** | WALL 6 | the NEW kind-ll component is MATERIALLY loaded (contribution `|h|`×std, not a raw coefficient) |
| **K5** | pilot gate | `PILOT GATE: ALL PASS` |
| **K6** | `tot_parking` | `ALL WALLS PASS`, `T_shk` = `T_ec` = 346, **T2/T3 EVALUATED** |
| **K7** | PF battery | `PF PHASE-2: PASS`, LEG C under the unwidened 1e-3, §6.3 `ALL WALLS PASS` |

**Kill clauses** (any one fires ⇒ revert to §1.-95 and write up):
* any `pilot_gate` wall fails, or a negative control stops firing;
* `tot_parking` loses `T_shk` = 346 or T2/T3 become unevaluable;
* **downstream contamination**: any non-dwelling, non-supply block estimate moves outside
  1e-6 relative;
* the **§11.1 ruled property breaks** — the 10y must RISE on a tightening (`cutover_package` C1);
* `fx_ok` or any parity-1 sign leg flips.

## §5 — PREDICTIONS, stated before the run

* **P-A (direction only, a comparator not a wall)**: parity 1's dwelling leg moves TOWARD
  certified. It currently reads −0.282775 % @Q11 against a certified −0.9053 % = **31.2 %**.
  A scarcity channel that damps investment when the stock catches up should ADD persistence and
  magnitude, as consumption's income channel did (71.55 → 84.79 %). **Direction only** — a
  magnitude target would be tuning.
* **P-B**: the new loop `AU_IH → AU_KH → AU_HD_GAP → AU_IH_TARGET(-1) → AU_IH` is **negative
  feedback** (more building ⇒ bigger stock ⇒ less scarcity ⇒ lower target), so it should be
  STABILISING. `T_valid` must not fall. ⚠ If it does, that is a finding, not a tuning target.
* **P-C**: the loop is broken by TWO lags (the target reads `AU_HD_GAP(-1)`, the host reads
  `AU_IH_TARGET(-1)`), so the backward Newton stays well-posed and K6 should not be at risk in
  the way §1.-90's contemporaneous income loop was.

**If P-A fails (the leg moves AWAY from certified) the port is NOT killed** — it is production's
own live loading at production's own value, and a wrong-direction result is a disclosed finding
about the twin, not a licence to retune. Only the K-ladder kills.
