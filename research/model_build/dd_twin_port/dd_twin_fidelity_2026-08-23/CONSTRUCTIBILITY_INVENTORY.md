# STAGE 1 — THE CONSTRUCTIBILITY INVENTORY (rule P47)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: e74c964f62c3 | repo-head: c81d1a27 (CLEAN) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**Question answered** (driver §3): *which of production's companion states can the twin construct
at all?* — per companion, per state, **weighted by the state's frozen h-loading**, because a
state nothing loads is not an obstacle.

**Derivation, not typing** (`derive_inventory.py`, raw listing
`derive_inventory_output.txt`): production side = the compiled model object's frozen
`h_pac_<blk>_var_<state>_lag*_1` literals (`dynare/aux/model_object.json`, FRESH at
`81152876…`); twin side = `auspac/aux/auspac_model_object.json` (current at `e74c964f62c3…`)
plus the defining equations in `auspac/model/consumption_joint.mod` cited per row.
**Cross-check PASS**: every h-loaded production state is declared in its `_design2` mint unit
(P47-A holds; K3 not fired).

## §0 THE STRUCTURAL SIMPLIFICATION THAT FALLS OUT OF THE DERIVATION FIRST

⭑⭑⭑ **Only states with NONZERO h-loading need twin counterparts.** The expectation term is
`h′x_t`; a zero-loaded state's current value never enters the host equation, and the mint's
need for the *full* companion is already proven satisfied (`pilot_gate` WALL 5/5b, bit-for-bit).
So `ibar`, `pi_us_gap`, `pibar_us`, `wt_H_real_gap` — zero in **every** vector they appear in —
impose **no constructibility requirement at all**. The inventory below covers nonzero rows only;
the raw listing has all rows.

⚠⚠ **The converse trap is the AU_PIW_GAP failure mode**: a state ported with **live weight**
whose twin counterpart has **no driver** contributes exactly zero on every shock and no gate
sees it (Check J's named blind spot, live at §1.-125). Every NAMED-WORK / SUBSTITUTE verdict
below is therefore also a list of **debts stage 3 must not silently create**.

## §1 VERDICT KEY

| verdict | meaning |
|---|---|
| **TODAY** | the compiled twin carries the state, or an exact deterministic transform of objects it carries (transform cited) |
| **TODAY\*** | carries the state **under a different law** — readable now, production-equivalence is separate named work |
| **NW-s / NW-m / NW-L** | constructible with named work, small / medium / large (sized in §4) |
| **SUB** | the honest cheap alternative is substitution by a coarser twin object, **disclosed** |

Unit classes matter per state: production `u_gap` is *fraction*, twin `AU_U_GAP` is *percent*
(measured: the `/100` bridge at `consumption_joint.mod:657`); production `pi` objects are %/q as
is twin `AU_PI_GAP` (the `×100` at `:669`). **A verbatim h-port must carry a visible per-state
unit bridge — the audit of all bridges is part of the stage-3 protocol, not assumed here.**

## §2 PER-COMPANION INVENTORY (nonzero-h states, ordered by loading share)

### esat_consumption → `h_pac_c` (16 nonzero of 21) — **the centrepiece block**

| state | share of Σ\|h\| | verdict | twin object / gap (evidence) |
|---|---|---|---|
| `yh_ratio_hat` | **61.8 %** | **TODAY\*** | `AU_YH_RATIO` exists **with the §1.-51 reduced-form law** (`:657`, ρ=0.7837, loads `AU_Y_GAP`, `AU_U_GAP/100`) — production's is the identity-driven income ratio through COE/transfers/taxes. Readable now; production-equivalent law = NW-m (twin has `AU_COE` but no transfer/tax chain) |
| `tau_PAYG_gap` | **20.4 %** | **NW-m** | no tax object anywhere in the twin (129 endo, 47 exo — none) |
| `yhat_nm` | 8.9 % | **NW-m / SUB** | twin has only the total gap `AU_Y_GAP = log(AU_YER) − AU_YSTAR_L` (`:861`); no industry VA split. SUB = total gap, disclosed |
| `yhat_dw_gap` | 2.6 % | **NW-L / SUB** | industry VA gaps — no twin decomposition |
| `q_m_gap` | 1.7 % | **NW-L / SUB** | 〃 |
| `yhat_nmk_gap` | 1.6 % | **NW-L / SUB** | 〃 |
| `i_gap` | 1.1 % | **TODAY** | `AU_I_GAP` (`:660`; unit bridge to verify) |
| `yhat_us` | 0.6 % | **TODAY** | `AU_YHAT_US` — twin **exogenous** forcing (readable; carries no belief law) |
| `g_gap` | 0.4 % | **TODAY** | transform `log(AU_G) − AU_G_O` (`:822`) |
| `s_gap` | 0.4 % | **TODAY** | `AU_S_GAP` (`:702`) |
| `pi_au_gap` | 0.3 % | **TODAY** | `AU_PI_GAP` (`:669`) |
| `u_gap` | 0.1 % | **TODAY** | `AU_U_GAP` (`:846`; percent-vs-fraction bridge, measured) |
| `pibar_au`, `dln_pcom`, `piQ` | ≈0.0 % | **TODAY** | `AU_PIBAR` (`:666`), `diff(AU_PCOM_L)` (`:681`), `100·diff(log(AU_PQ))` |
| `pi_m` | 0.006 % | **NW-s / drop** | no import-price object; loading negligible |

**Consumption headline: ~64 % of Σ|h| readable today (61.8 pp of it under a different law),
~20 % blocked on tax objects, ~15 % blocked on the industry VA split or substituted.**

### esat_housing_inv → `h_pac_ih` (15 nonzero of 18)

| state | share | verdict | evidence |
|---|---|---|---|
| `ih_hat` | **49.3 %** | **TODAY** | transform `log(AU_IH) − AU_IH_TARGET` (both carried; `:720` anchors the target). ⚠ §1.-99 caveat: production's `*_hat` is the companion's **perceived** gap — persistence ceiling applies |
| `yhat_nm` | 25.0 % | **NW-m / SUB** | as above |
| `u_gap` | 6.7 % | **TODAY** | bridge |
| `yhat_dw_gap` + `yhat_nmk_gap` + `q_m_gap` | 15.2 % | **NW-L / SUB** | industry VA |
| `yhat_us`, `i_gap`, `g_gap`, `pi_au_gap`, `s_gap`, rest | 3.8 % | **TODAY** | as above |

**~60 % today; the miss is concentrated in the output-gap decomposition.**
(Twin also carries `AU_HD_GAP` (`:852`) though production's `h_pac_ih` does not load `hd_gap` —
the twin's own mint does, `h_pac_ih_component3`.)

### esat_employment → `h_pac_n_nm` (16 nonzero of 19)

| state | share | verdict | evidence |
|---|---|---|---|
| `dln_pop_bar` | **54.7 %** | **TODAY** | transform `diff(AU_POP_L)` — exogenous path (⚠ §1.-133: `AU_POP_L` reaches effective labour through no live path; as a *read* state it is fine, and it moves under `eps_pop_bar`-style paths only) |
| `n_hat` | 30.0 % | **TODAY** | transform `log(AU_N) − AU_N_TARGET` (`:735`); §1.-99 perceived-persistence ceiling **measured on exactly this block** (0.9775 ok, 0.9863 not) |
| `yhat_nm` | 14.9 % | **NW-m / SUB** | |
| rest | 0.4 % | **TODAY** | |

**~85 % today. Best-covered companion after mining.**

### esat_business_inv (nm) → `h_pac_ib_nm` (17 nonzero of 20)

| state | share | verdict | evidence |
|---|---|---|---|
| `u_gap` | **57.3 %** | **TODAY** | bridge |
| `ib_hat` | 18.4 % | **TODAY** | `log(AU_IB_NM) − AU_IB_NM_TARGET` (`:693`) |
| `yhat_nm` | 10.7 % | **NW-m / SUB** | |
| `i_gap` | 5.9 % | **TODAY** | |
| `rKB_hat` | 5.3 % | **TODAY** | `AU_RKB_GAP` (`:705`) |
| `tau_CIT_gap` | 0.5 % | **NW-m** | no tax objects |
| rest | 1.9 % | mixed | as above |

**~87 % today.**

### esat_business_inv_m (mining) → `h_pac_ib_m` (4 nonzero of 20)

| state | share | verdict | evidence |
|---|---|---|---|
| `ib_m_hat` | **97.6 %** | **TODAY** | `log(AU_IB_M) − AU_IB_M_O`-anchored target (`:678`) |
| `pcom_bar` + `pcom_gap` | 1.6 % | **NW-s** | twin `AU_PCOM_L` is an undecomposed RW (`:681`) — a bar/gap split is a two-equation addition |
| `dln_pcom` | 0.8 % | **TODAY** | `diff(AU_PCOM_L)` |

**98.4 % today — the closest to fully-constructible, but NOT 100 % (P47-D refuted on its
strict reading: the pcom bar/gap split is missing).**

### esat_pQ → `h_pac_pQ_nm` (17 nonzero of 20) — **the worst-covered, and the §1.-134 worst block**

| state | share | verdict | evidence |
|---|---|---|---|
| `yhat_nm` | **26.3 %** | **NW-m / SUB** | |
| `pi_w_gap` | **17.8 %** | **TODAY, INERT** | `AU_PIW_GAP` exists (`:768`) **with no driver — the Check X OPEN debt.** Porting this companion before stage 4 pays the driver would put production's dominant price loading on a state that never moves: the exact known failure mode |
| `piQ_hat` | 11.1 % | **TODAY** | `log(AU_PQ) − AU_PQ_TARGET` (`:762`) |
| `u_gap` | 8.3 % | **TODAY** | |
| `pi_au_gap` | 7.0 % | **TODAY** | |
| `s_gap` | 6.3 % | **TODAY** | |
| `yhat_nmk_gap` + `yhat_dw_gap` + `q_m_gap` | 14.4 % | **NW-L / SUB** | |
| `tau_GST_gap` | 4.8 % | **NW-m** | no tax objects |
| `i_gap`, `yhat_us`, `g_gap`, rest | 4.0 % | **TODAY** | |

**~54 % today (and 17.8 pp of that is the inert state), ~46 % blocked. Stage-4 (`AU_PIW_GAP`)
is a precondition for ever porting this companion — the driver's ordering intuition is now a
measured dependency.**

## §3 THE CROSS-COMPANION ANSWER, IN ONE TABLE

| companion | Σ\|h\| readable **today** | of which under a different law / inert | blocked on |
|---|---|---|---|
| mining | **98.4 %** | — | pcom bar/gap split (NW-s) |
| business_inv nm | **~87 %** | — | `yhat_nm` (10.7), `tau_CIT` (0.5) |
| employment | **~85 %** | — | `yhat_nm` (14.9) |
| **consumption** | **~64 %** | `yh_ratio_hat` 61.8 pp (law differs) | `tau_PAYG` (20.4), industry gaps (15) |
| housing | **~60 %** | — | `yhat_nm` (25), industry gaps (15) |
| pQ | **~54 %** | `pi_w_gap` 17.8 pp (inert) | `yhat_nm` (26), industry gaps (14), `tau_GST` (4.8) |

**Three named objects account for nearly every blocked percentage point across all six
companions:** (1) the **non-mining output gap** `yhat_nm` (in five companions, 9–26 %);
(2) the **tax gaps** `tau_PAYG/CIT/GST` (in three, 0.5–20 %); (3) the **industry VA gaps**
(dwelling / non-market / q_m; 1.6–15 %). Build those three and every companion clears ~95 %.

## §4 SIZING THE THREE NAMED OBJECTS (for the §2 ruling and stage 5)

1. **`yhat_nm` (non-mining output gap) — NW-m.** Twin carries total `AU_YER` and the mining
   block's investment but no mining **VA**. Named work: a mining-VA object + ex-mining
   aggregate + its trend (≈3–4 equations + one trend exo). Alternative **SUB**: read
   `AU_Y_GAP` where production reads `yhat_nm` — a *disclosed approximation* whose error is
   the mining share of the gap. Cheapest first experiment: SUB, because it keeps stage 3 a
   one-block change.
2. **Tax gaps — NW-m.** Production's `tau_*_gap` are fiscal-satellite states. Named work: port
   the three tax-rate laws (≈2 equations each + exo). Without them the consumption port
   leaves 20.4 % of the expectation on a dropped or autonomous state — **a new AU_PIW_GAP
   unless explicitly ruled and pinned EXPECTED**.
3. **Industry VA gaps — NW-L.** The full 5-way split is the one genuinely large item (the
   twin was deliberately built without it). Loadings are individually ≤5.8 % — a candidate
   for a **permanent recorded difference** (SUB or drop, disclosed) rather than a port.

## §5 PREDICTION SCORING AGAINST P47 (formal scoring in P48 §0)

- **P47-A** ✅ holds — cross-check PASS, six of six.
- **P47-B** ⚠ **REFUTED IN THE USEFUL DIRECTION**: `yh_ratio_hat` is neither NOT-CONSTRUCTIBLE
  nor large — the twin **already carries `AU_YH_RATIO`**, h-loaded, under the §1.-51
  reduced-form law. §1.-134(5)'s "no constructible twin counterpart" is true of the
  *production law*, not the *state*. The experiment's consumption port is **more feasible
  than the driver assumed**.
- **P47-C** ⭑ answered: `u_gap` **IS constructible today** (`AU_U_GAP`, percent class,
  measured bridge at `:657`) — and it is the **dominant** state (57.3 %) of the
  business-investment companion, which materially improves that block's portability too.
- **P47-D** ⛔ refuted on its strict reading: mining is 98.4 %, not 100 % — the pcom bar/gap
  split is missing. No companion is fully constructible today.
- **P47-E** ✅ read-only held (verified at close of stage: tokens unmoved).
