# SCOPING — P69's OBJECT precondition (driver `NEXT_SESSION_dd_twin_RATE_LEG.md` §3.5)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 6bedf259de8e | repo-head: 976c1ede | flags: REGIME=0 | written: 2026-08-25 -->

The DATA precondition was scoped and cleared in `SCOPING_P69_DATA.md`. The driver §3.5 left this
open: *"whether the twin can build the OBJECTS the legs multiply — `ph_gap`, the new-dwelling
relative price `(p_IH_level − p_C_level)/100`, and `c_eg`. A price LEVEL clearing is not its GAP
clearing."* **It does not clear, and P69 is bigger than its framing.** Nothing was changed.

## §1 WHAT PRODUCTION'S THREE LEGS ACTUALLY MULTIPLY

`ih_hat` (`au_pac.mod:2192`) and its PAC expectation (`:2181`) carry
`+ a_ih_ph*ph_gap(-1) − a_ih_pnew*((p_IH_level(-1) − p_C_level(-1))/100)`, and the host (`:2186`)
carries `+ c_eg*dln_ph(-1)`. So the three legs need **three** objects, not one:

| object | production | in the twin? |
|---|---|---|
| `ph_gap` | RW accumulator of `dln_ph` | ⛔ **ABSENT** |
| `dln_ph` | own law, `au_pac.mod:3204` — `rho_ph*dln_ph(-1) + alpha_ph_y*yhat_au(-1) + alpha_ph_r*((i_gap−pi_au_gap)/100) − lambda_ph*(ph_gap(-1)−ph_eq(-1)) + alpha_ph_hd*hd_gap(-1)` | ⛔ **ABSENT** |
| `p_IH_level − p_C_level` | dwelling-investment deflator relative to the consumption deflator | ⛔ **ABSENT — and so is any data path** |

**The twin's only price level is `AU_PQ` (the CPI).** The complete `AU_P*` name set in
`consumption_joint.mod` is `AU_PAYG_*`, `AU_PCOM*`, `AU_PIBAR`, `AU_PIW_*`, `AU_PI_GAP*`, `AU_POP_L`,
`AU_PQ*`, `AU_PROD_TR`. There is **no dwelling-investment deflator and no second expenditure
deflator of any kind**. `[stated]`

## §2 THE SPLIT — P69a IS BUILDABLE, P69b IS NOT

**P69a — `ph_gap` / `dln_ph` / `a_ih_ph` / `c_eg`. BUILDABLE, and its own preconditions clear:**
- data: `data/house_price_spliced_ext.csv`, **267 obs, 1959Q3 → 2026Q1, zero blanks**
  (`SCOPING_P69_DATA.md`). `build_dbase.m` is a *builder* and builders read raw files.
- `alpha_ph_hd*hd_gap` → the twin **has** `AU_HD_GAP` (14 references in the joint model). ✅
- `alpha_ph_r*((i_gap − pi_au_gap)/100)` → the twin **has** `AU_I_GAP` and `AU_PI_GAP`. ✅
- `alpha_ph_y = 0` in production (a declared BK exception), so that leg ports as a zero. ✅
- `lambda_ph*(ph_gap(-1) − ph_eq(-1))`: `ph_eq` is **inert** in production
  (`beta_phy = beta_phuc = 0`, `au_pac.mod:2024` — *"ph_eq inert → reverts to TREND"*), so the term
  reduces to `−lambda_ph*ph_gap(-1)`, a plain mean reversion. ✅
- `c_eg*dln_ph(-1)` comes **free** once `dln_ph` exists. ✅
- ⚠ but it is a **BLOCK BUILD**, not a coefficient port: a new dbase series, a new endogenous pair
  (`AU_PH_GAP`, `AU_DLN_PH`), a cherrypick entry (**or Check S fires and the channel is dead**), and
  the `a_ih_ph` leg into `AU_IH_TARGET` (currently `AU_IH_O + AU_I_GAP*a_ih_uc_w + AU_HD_GAP*a_ih_hd_w`).

**P69b — `a_ih_pnew`'s relative price. ⛔ BLOCKED, AND THE OMISSION IS NAMED.** It needs a dwelling
-investment deflator the twin has neither as an object nor as a series, plus its own law. It is
**not** a scoping detail: `a_ih_pnew = 0.1736` is **4.0×** `a_ih_ph = 0.0434` (`au_pac.mod:4010-4011`,
FR-BDF 2.2/0.55), so it is the **larger** of the two relative-price legs and it enters with a MINUS.
Landing P69a alone ports the smaller leg and leaves the larger one absent — that is a **partial port
whose sign consequence is knowable in advance**, and §1.-77's standing result is that *a HALF-PORT
destabilises*.

## §3 ⚠ WHAT THIS DOES NOT SETTLE

`eps_s`/dwelling investment is a live DEFECT at **14 % of certified magnitude** with sign and phase
already correct (`FINDINGS_BIPHASIC_SWEEP.md` §4 — the pinned note claiming the twin's IH *rises* on
an appreciation is measurably wrong and is corrected in `equivalence_pin.txt`). Whether P69a alone
closes a 7× magnitude gap is **`[assumed-absent]`** — no counterfactual has been run, and the
half-port hazard above says it could move it the wrong way. **Recommendation: P69a and P69b are
scoped as ONE step or neither**, which makes the dwelling deflator a **data question for the
principal** (§7.4's class: new bridge data, a scoping call) rather than something a session decides.
