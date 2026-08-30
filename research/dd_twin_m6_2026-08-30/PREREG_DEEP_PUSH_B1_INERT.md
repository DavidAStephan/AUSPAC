# PRE-REGISTRATION — DEEP PUSH PHASE B, TRANCHE B1: **THE INERT TRANCHE, 7 ROWS**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin BEFORE this step: `endo 297 (aux 64) | orig_endo 233 | exo 105 | param 659`, `mod_sha1 0633c0ed9193`; AFTER (sealed): `endo 304 | orig_endo 240 | exo 108 | param 662`, `mod_sha1 b4951bd33991` | repo-head: 2383a4d6 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 -->

Written **before** any `.mod`/`.m` edit. Driver §4 Phase B. Scoped with the **fixed** inventory
(Checkpoint 1), not the stale one.

## THE SEVEN ROWS AND THE EXACT TWIN FORM

| production | au_pac.mod | twin | block | unit class and why |
|---|---|---|---|---|
| `ln_pot_trend` | :2476 | `AU_POT_TREND = AU_POT_TREND(-1) + au_g_y/100` | fiscal | **FRACTION** — driver §3.8's pre-authorised form, and fiscal.mod's own idiom (`au_g_g/100` at :263/:335/:478) |
| `ln_nmk_resid` | :2479 | `AU_NMK_RESID = AU_NMK_RESID(-1) + AU_NMK_TREND + res_AU_NMK_RESID` | fiscal | **INHERITED** from `AU_NMK_TREND`, which is production's `nmk_trend` ported exactly (`au_rho_nt = rho_nt = 0.95`). No bridge, so no class choice is being made. |
| `dln_G_rep` | :2643 | `AU_DLN_G_REP = 100*diff(log(AU_G))` | fiscal | **PERCENT** — production's `(dln_g - g_g) + g_g` is `dln_g` identically, and `dln_g` is percent. The `AU_DLN_IH_L1` precedent (pin L406/407). |
| `g_dem_gap` | :2645 | `AU_G_DEM_GAP = AU_G_DEM_GAP(-1) + 100*(diff(log(AU_G)) - au_g_g/100)` | fiscal | **PERCENT**, production's own class, ×100 bridge visible on the twin's fraction-class `diff(log(AU_G))` |
| `p_oil_usd_level` | :2651 | `AU_P_OIL_USD_L = AU_P_OIL_USD_L(-1) + 100*AU_DPCOM + 100*(AU_PCOM_BAR - AU_PCOM_BAR(-1))` | mining | **PERCENT**, matching the twin's only existing member of production's `var(log_deflator=LT_RW)` family, `AU_P_QDW_LEVEL` (percent — its input `AU_PI_Q_DW` is pinned *"no bridge, percent on percent"*) |
| `p_fuel_usd_level` | :2657 | `AU_P_FUEL_USD_L = AU_P_FUEL_USD_L(-1) + au_beta_fp*(100*AU_DPCOM + 100*(AU_PCOM_BAR - AU_PCOM_BAR(-1))) + res_AU_P_FUEL_USD_L` | mining | as above |
| `pcm_f_level` | :2620 | `AU_PCM_F_L = AU_PCM_F_L(-1) + au_beta_pcmf_us*(AU_PIBAR_US(-1) - au_piss_us)/100 + au_beta_pcmf_com*100*AU_DPCOM(-1) + res_AU_PCM_F_L` | mining | as above |

### ⭐⭐⭐ THE SHARED SHOCK IS SOLVED WITHOUT A CARRIER, AND EXACTLY
`p_oil_usd_level` and `p_fuel_usd_level` both read production's `eps_tot_perm`, and the twin's
container forbids one residual in two equations. The driver expects a **carrier** (the `AU_EPS_Q`
pattern). ⭐ **It is not needed here.** The pin already records `pcom_bar | AU_PCOM_BAR | PORT |
driftless RW; the eps_tot_perm carrier`, and the twin's law is
`AU_PCOM_BAR = AU_PCOM_BAR(-1) + res_AU_PCOM_BAR`. So

> `eps_tot_perm` ≡ `AU_PCOM_BAR − AU_PCOM_BAR(-1)` **identically**, at every date and in every
> simulation.

Reading the difference is **strictly better than a carrier**: a carrier introduces a *new* residual
that must then be tied to `res_AU_PCOM_BAR` by hand, whereas this cannot drift apart. It also keeps
production's structure — one permanent ToT innovation driving `pcom_bar`, the oil level and the fuel
level together. ⚠ **This is written as an explicit lag difference, not `diff(...)`,** so it creates
no auxiliary variable and the identity is visible at the point of use.

### ⚠ AN OBSERVATION ABOUT PRODUCTION I AM RECORDING AND NOT ACTING ON
`pcm_f_level` adds `beta_pcmf_us*(pibar_us(-1) - pi_ss_us)/100` — a **fraction-scaled** term — to a
**percent-class** level, while its neighbouring term `beta_pcmf_com*dln_pcom(-1)` is percent. On a
units reading the US-inflation leg is 100× smaller than the commodity leg's scale. **`dynare/` is
READ-ONLY (§8) and I port it verbatim, `/100` included.** Recorded because a visible `/100` on
production's side is exactly the disclosure CLAUDE.md's unit rule asks for, and because if it is a
latent 100× it is production's to decide, not the twin's to silently "fix".

### ⛔ FOUR CANDIDATES THE DRIVER LISTED ARE **NOT** IN THIS TRANCHE, AND WHY
- **`ln_d_iad_e` — REFUSED FOR THIS TRANCHE, and the reason is a finding.** Its twin counterpart
  `AU_IAD_E_L` **already exists and is `varexo`** — a log-level index built in `build_dbase.m` from
  the same I-O primitives. The twin runs the identity *backwards*
  (`AU_IAD_E = diff(AU_IAD_E_L) - au_g_iad_e`, `supply.mod:824`), so porting production's
  `ln_d_iad_e = ln_d_iad_e(-1) + iad_e` would require making `AU_IAD_E_L` endogenous, which
  **orphans `AU_IAD_E`'s own definition** (trap 22) and changes a **live** import channel. Not inert,
  not a one-line port. See the finding recorded in the log.
- **`sup_rec_E`** shares production's `eps_nmk` with Phase C's `yhat_nmk_dem`/`yhat_nmk_gap`; it
  belongs in Phase C's tranche so the carrier is built once (driver §4 Phase C(2)).
- **`tilt_cst`/`tilt_gds`/`tilt_svc`** need ~15 new `o_*` I-O parameters each. Portable, but a
  different-sized job; deferred to B2 with the reason stated, not refused.
- **`dln_wdr`/`ln_wdr`** are on the **STOP LIST** (§3.9(4), register §1.-190).

## PREDICTIONS

| # | prediction | kill clause |
|---|---|---|
| **P1** | ⭐ **0 of 136 parity legs move** — verdict, sign, peak and value — while `mod_sha1` and the counts line both change. The seven rows are unwired: nothing live reads any of them. | any leg moves ⇒ P1 killed; run `diff_legs.py`, name the legs, and find the live reader I missed |
| **P2** | counts go `endo 297 -> 304`, `orig_endo 233 -> 240`, `exo 105 -> 108`, `param 659 -> 662`. ⚠ **`aux` NOT PREDICTED** — it is a preprocessor outcome and has been the only wrong number in a pre-registration three times. | any of the four differs ⇒ report it as a miss and explain the arithmetic |
| **P3** | `COVERAGE 104 -> 111`; `UNADJUDICATED 157 -> 150`. All seven land **PORT**, not PARTIAL: every coefficient is production's and no leg is dropped. | any row that cannot be argued as PORT is landed honestly as PARTIAL/SUBST (default 3.2) and P3 misses by that many |
| **P4** | `TOTALGAP` stays **99** and `INSIDE` stays **12** — both AT pin, tenth consecutive step. | a regression ⇒ default 3.4 (port step: DISCLOSE and keep), and name the legs |
| **P5** | Check F frozen stays **2** (`AU_G_GAP`, `AU_PI_M`). ⛔ **`AU_G_DEM_GAP` is a NEW object and deliberately does NOT repoint the frozen `AU_G_GAP`** — that is the settled 100× question between two production objects (`b_g_gap` FRACTION vs `g_dem_gap` PERCENT) and is not being reopened here. | frozen ≠ 2 ⇒ I have touched the frozen set, which this tranche must not |
| **P6** | Guards return to baseline `B/C/D/F/L/R/S/T/V/Y` PASS, `X` 2 OPEN, `Z`(36)/`U`/`W` FAIL — after the **expected** V/T/D repairs (§6: they break on every port step). | any *other* guard moves ⇒ investigate before sealing |

## CONTROLS — each shown able to FAIL, and STRUCTURAL rather than counted (rule 19)

- **C1 (structural, in `mining.m`): the `eps_tot_perm` identity must stay an identity.** Assert that
  `mining.mod` contains `AU_PCOM_BAR = AU_PCOM_BAR(-1) + res_AU_PCOM_BAR` with **no other term**. If
  a future step gives `AU_PCOM_BAR` a drift or a second driver, `AU_P_OIL_USD_L`'s reading of the
  lag difference **silently stops being production's `eps_tot_perm`** and this control fires.
  ⭐ It fails today if the equation is edited — that is exactly its job, and it is a *debt guard* of
  the `supply.m` 8b2-C3 kind rather than a numeric threshold.
- **C2 (structural, in `fiscal.m`): `AU_G_DEM_GAP` must not become a reader of the frozen
  `AU_G_GAP`.** Assert `AU_G_GAP` does not occur in `fiscal.mod`. Fires the day someone repoints
  the frozen state through this object without re-adjudicating the 100×.
- **C3 (measured, both blocks): the ported coefficients must equal production's to 1e-12**, read
  from `model_object.json`, never typed — `au_beta_fp`, `au_beta_pcmf_us`, `au_beta_pcmf_com`,
  and the reused `au_g_y`, `au_g_g`, `au_piss_us`, `au_rho_nt`.
- **NC-A** re-run after the pin edit: no twin equation holds both `PORT` and `SUBST`. Must stay **0**.

## WHAT I AM NOT PREDICTING
- ⚠ **`aux`.** Stated as unknown, deliberately.
- I am not predicting anything about Phase C or D, and I am **not** touching the NAIRU shock arms
  (§3.9(1)), `shock_defs.m` (§3.9(2)) or `dynare/` (§3.9(3)).

---

## ⚖ AMENDMENT TO C1/C2, MADE BEFORE THE RUN, WITH THE MEASUREMENT THAT FORCED IT

Both structural controls were first written with MATLAB's `contains`. **Run before being trusted
(rule 20), both were wrong, and one of them would have aborted a correct port:**

| control | `contains` | word-boundary | what `contains` was matching |
|---|---|---|---|
| **fiscal C2** — `AU_G_GAP` absent from `fiscal.mod` | **7 hits ⇒ FIRES** | **0** | `AU_TAU_G_GAP`, a live tax-gap state, seven times |
| **mining C2** — the three levels are UNWIRED | **5 lines each ⇒ FIRES** | **3** | `res_AU_P_FUEL_USD_L` / `res_AU_PCM_F_L` — **the equations' own residuals** |

⇒ both now match with an explicit non-word lookaround
`(?<![A-Za-z0-9_])NAME(?![A-Za-z0-9_])`, never `contains`.

⭐ **This is trap 22's class caught one step earlier than usual.** The recorded history of this
programme has a control aborting its own block **three times** — twice on a comment, once on a
knife-edge count — and each time it was found *by the abort*. Here it was found by running the count
first, which is what rule 20 exists for. **The cost of checking was one command; the cost of not
checking was a wasted block check and a false "my port is broken" conclusion.**
