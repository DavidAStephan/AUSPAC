# The five OPEN belief-companion divergences — adjudicated

<!-- model-sha1: 93ed879f6dc8eb98b9476e8f92a18ebcf28c5cce | repo-head: d90f2fd9 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-18 -->

Closes the five `/!\ OPEN` entries left in `dynare/aux/satellite_fidelity_pin.txt` by register
§1.-54, and re-adjudicates the employment expectation gap that motivated them.

**`au_pac.mod` UNTOUCHED.** One satellite edited (`dynare/aux/aux_consumption.mod`: the B9 sync
plus two annotations), and the resulting `h_pac_c` is **bit-identical** to both the pre-edit
companion output and to `au_pac.mod` — verified, all 24 coefficients, so Tier-3 Leg A is
unaffected. Tree left dirty; nothing committed.

Artefacts: `hvec_decomp.m` / `results_hvec_decomp_R0.txt`; `remint_cf.sh` + `diff_inc.py` /
`results_hvec_counterfactuals.txt`; `pop_shock_test.m` / `results_pop_shock_R0.txt`;
`pop_shock_R1.m` / `results_pop_shock_R1.txt`; `c_base_object.m` /
`results_c_base_object_R0.txt`; raw `inc/*.inc`.

---

## Verdicts

| # | divergence | verdict |
|---|---|---|
| 1 | `w_qn_nm` 0.6043 vs 0.583 (all six) | **RESOLVED — VERIFIED BENIGN.** Exactly the live `(w_qn_nm + w_qn_ag)` |
| 2 | `a_c_y` 0.0 vs 1.0 | **RESOLVED — COMPANION CORRECT.** Different objects; must stay 0 |
| 3 | `rho_pop` 0.95 vs 0.5579 | **RESOLVED — REAL DEFECT**, but on the population shock, not the monetary one. Sync recommended, gated |
| 4 | `rho_wtH` 0.50 vs 0.766 | **RESOLVED — STALE, INERT. SYNCED** (h-vector bit-identical) |
| 5 | `alpha_wtH_u` +0.30 vs 0.0 | **RESOLVED — STALE WRONG-SIGNED, INERT. SYNCED** |

And separately: **the employment 2.1× / 7-quarter gap is explained, and none of the three causes
§1.-54 named is responsible.**

---

## Method note — the counterfactual baseline is exact

Every measurement below re-mints a companion h-vector by editing the satellite, running its own
Dynare generator, and reading `aux_*/model/pac-expectations/pac_*-parameters.inc` (then restoring
from git). Before trusting any counterfactual, the **base** re-mint was checked against the
committed vector:

```
METHOD CHECK -- base re-mint of aux_consumption    vs au_pac.mod : IDENTICAL (24/24)
METHOD CHECK -- base re-mint of aux_employment_nm  vs au_pac.mod : IDENTICAL (22/22)
```

That is Tier-3 Leg A passing, and it means each counterfactual delta below is measured against an
exact baseline rather than a drifting one.

---

## 1. `w_qn_nm` — VERIFIED BENIGN, not staleness  ✅

The suspicion was staleness against the 2026-08-03 weight-closure rescale. It is not. Live carries
a **five**-way GVA partition, the satellites a **four**-way one:

```
live       w_qn_m 0.1180 + w_qn_nm 0.5830 + w_qn_nmk 0.1849 + w_qn_dw 0.0928 + w_qn_ag 0.0213 = 1.0000
satellite  w_qn_m 0.1180 + w_qn_nm 0.6043 + w_qn_nmk 0.1849 + w_qn_dw 0.0928                   = 1.0000
                           ^^^^^^^^^^^^^^ = 0.5830 + 0.0213 EXACTLY
```

`w_qn_ag = 0.0213` and `au_pac.mod:1552` records it as "carved from `w_qn_nm`" — so 0.6043 is the
pre-carve share. **No satellite carries any agriculture state** (0 references in all six).

The decisive evidence is that this is not even an independent satellite convention — it is the
**live belief block's own aggregation**. `au_pac.mod:2048`:

```
b_pi_au_gap = lambda_pi_belief*b_pi_au_gap(-1)
            + kappa_pi_belief*( w_qn_m*b_q_m_gap(-1) + (w_qn_nm + w_qn_ag)*b_yhat_nm(-1)
                              + w_qn_nmk*b_yhat_nmk_gap(-1) + w_qn_dw*b_yhat_dw_gap(-1) ) + ...
```

term-for-term identical to the satellite's `pi_au_gap`, with the satellite folding
`(w_qn_nm + w_qn_ag)` into a single coefficient. The live belief VAR carries no agriculture gap
state either, which is *why* it writes the sum. Nothing to fix; the pin note's own escape clause
("unless the satellite deliberately aggregates differently") is the correct reading.

## 2. `a_c_y` — the companion is right, and the §1.-54 framing is refuted  ✅

§1.-54 read the companion's `a_c_y` of 0 against a live 1.0 as wired-but-weightless — "dropping a
unit-loaded income driver … exactly the IH shape". Two findings, in order.

**(a) The zero is deliberate, and its recorded rationale has lapsed.** Set at commit `1c966689`
(2026-06-06, the DL-Phase-4 ECB-BASE rewrite) with an explicit inline note that the 2026-08-12
narrative lift (`39991e0c`) stripped, leaving the bare zero assignment §1.-54 found:

> `a_c_y = 0` (drop current income; PIH tracks permanent — HtM current-income is in the host `b_HtM`). [superseded]

(`[superseded]` marks the quotation, not the value: this is the 2026-06-06 *companion* note verbatim.
The companion still holds 0 and should; live holds 1.0, and the two are different objects — that is
the whole finding. The marker keeps Check G from reading a historical quote as a new claim.)

Both legs of that note have since lapsed: **`b_HtM` was retired to 0** on 2026-08-09 (`04886fea`),
and the companion note's other argument — that a unit elasticity "BREAKS Blanchard-Kahn (edim
5→7)" — was **explicitly refuted** on 2026-06-23 for `a_c_yh` ("re-tested on the current model:
VAR max|eig| = 1.000, all 3 regimes PASS"). So the historical justification no longer supports the
zero.

**(b) The zero is nevertheless correct, for a stronger reason: the two sides are different
objects.** Live's income base is

```
(ln_QN_cyc - ln_QN_g - phi_fo*w_qn_m*ln_QN_m_cyc) / norm_c_inc
```

and `ln_QN_cyc = ln_QN_cyc(-1) + (dln_y_star - g_y)` (`:2300`) accumulates **de-drifted potential
output** — `dln_y_star_nm` (`:2354`) is a production function in capital, population, TFP,
participation and hours. Pure supply side. The aggregation the companion writes and zeroes
(`aux_consumption.mod` eq `var_c`) is a VA-weighted sum of output **gaps**. Measured
(`results_c_base_object_R0.txt`):

| shock | live base peak | companion agg peak | ratio | correlation of paths |
|---|---|---|---|---|
| `eps_i` (demand) | −0.188 @Q15 | −0.077 @Q5 | 2.42 | **−0.684** |
| `eps_pop_bar` (supply) | **+47.7 @Q60, still rising** | +4.06 @Q5, →0 | 11.74 | **−0.408** |

The live base does not revert; the companion's aggregation does. The paths are **negatively**
correlated on both shocks. Activating `a_c_y` would therefore not restore the live channel — it
would wire a mean-reverting demand gap where the live model has a permanent supply-side income
level. And it would not be small: **16 of 24 `h_pac_c` coefficients move**, `yhat_nm` by **6.1×**
(0.01415 → 0.08576).

The companion structurally *cannot* carry the live base: it is a gap-space belief VAR with no
potential-output state. That is the same class as the already-pinned `MISSING-OK c_hat:pv_yh` (a
forward object) and `ib_m_hat:ln_Leff_cyc` — an absent **state class**, not a weightless live
driver. Income still reaches `c_hat` through `yh_ratio_hat`, which carries **54.6%** of the
expectation against ~4% for `yhat_nm`.

**Action taken:** `a_c_y` left at 0 and the reasoning written into the satellite at the assignment
site, because the dead aggregation is a trap — it *looks* like the live channel and invites exactly
the reflex sync the pinning doctrine warns against.

## 3. `rho_pop` — a real defect, on a different shock class than the one that surfaced it  ⚠

Same equation on both sides (`dln_pop_bar = rho_pop*dln_pop_bar(-1) + eps_pop_bar`, live `:3236`,
satellite `:181`), same unit loading `a_n_pop = 1.0`, only the persistence differs. No bridge, no
`_belief` twin, no object question — unambiguous staleness against the 2026-07-23 fix-fleet
promotion.

**It cannot explain the monetary gap it was filed under.** `eps_i` never moves `dln_pop_bar`, so
that state contributes **exactly 0** to the monetary IRF despite the largest loading in the vector
(`h_k = 0.694422`). Confirmed end-to-end: re-solving with the synced coefficient leaves the
monetary expectation and employment level deltas at **0.000000 across all 60 quarters**.

**On a population shock it bites, and the sync is an improvement against the exact benchmark.**
CF-B moved exactly one of 22 coefficients (`h_pac_n_nm_var_dln_pop_bar_lag_1` 0.694422 → 0.588090):

| `eps_pop_bar` | committed (ρ=0.95) | synced (ρ=0.5579) | R1 EXACT |
|---|---|---|---|
| `pac_expectation_pac_n_nm` | +17.657 @Q2 | +15.021 @Q3 | **+11.135 @Q2** |
| `ln_n_level_nm` | +51.471 @Q4 | +48.748 @Q4 | +22.130 @Q4 |
| error vs exact | 6.522 | **3.886** | — |

The sync cuts the error against REGIME=1's exact forward solution by **40%**, and lowers the
employment level response by 5.3% at peak. Australia's 2022–24 migration surge makes this a live
shock class — it is the same population channel §1.-53 found driving house prices.

**PROMOTED** (user-approved, same day). `regen_hpac` → `patch_hpac('--write')` (136/136 matched,
**exactly one coefficient moved**) → `export_model_object` (`mod_sha1` now `02d76468`). Full §3
battery below — every item PASS.

### The battery

| item | result |
|---|---|
| `check_bk_var` (R0) | **PASS**, report **bit-identical** to committed |
| `check_bk` HYBRID (R2, explicit) | **PASS**, report **bit-identical** |
| `check_bk` full-MCE (R1, explicit) | **PASS**, report **bit-identical** |
| C21 fragility register | unchanged (one stale header baseline refreshed, −0.320 → −0.336) |
| `check_gn_residuals` | identity max dev **2.22e-16** |
| `repin_irf` + `derive_nominal_pins` / `derive_supply_pins` | 4/4 and OK; **one pin line moved** |
| `irf_uncertainty_bands` | pin INSIDE 16–84 band at **p52.5** |
| `check_appendix_tables` | 4.4 **correctly failed** on the stale sidecar → regenerated → **9/9** |
| `check_appendix_b` / I / J / M / N | **PASS** (6/6, 36 claims, guard, bijection, 66 pins) |
| Tier-3 Leg A | verified as a dry run: 136/136, **empty change table** |

The three stability-gate reports coming back **bit-identical** is the strongest available
confirmation of the zero-effect measurement: a monetary IRF cannot move when `eps_i` never touches
`dln_pop_bar`. And the **only** line that changed in `CURRENT_IRF_PINS.txt` is the +1% population
multiplier — `ln_Q` LR ratio **0.993 → 0.994**, marginally *closer* to growth-neutral 1.0.

⚠ **The full four-leg `check_tier3_sync.sh` was NOT run.** It requires a clean `au_pac.mod` and does
`git checkout -- dynare/au_pac.mod` on a dirty one, which would have destroyed the uncommitted
splice. Leg A's substance was verified the safe way (above); **run the full gate after committing.**

### Two pre-existing problems the battery surfaced — neither caused by this change

1. **`repin_irf`'s regime-ordering guard FIRES.** It asserts §11.1's "MCE deepest", but the model
   gives `ln_Q` VAR −0.3619 / MCE −0.3535 / **HYBRID −0.3757 (deepest)**. Proven pre-existing: the
   **committed** gate reports already carry `yhat_au` VAR −0.3361, HYBRID −0.3419, MCE −0.3246 —
   HYBRID deepest — and all three reruns were bit-identical to them. §11.1 and the §1.-48
   re-adjudication are **stale and owed a decision**; nothing caught it because `repin_irf` had not
   been re-run since. This is the hardcoded-baseline decoupling CLAUDE.md warns about.
2. **Check J advisory: the `pibar_au` verdict line is stale.** Also pre-existing — its controlling
   ratio comes from `h_pac_c` (2.94e-04), a vector this change leaves bit-identical; within
   `h_pac_n_nm` it moved only 1.05e-06 → 1.23e-06 against `REL_THRESH = 1e-3`.

## 4–5. `rho_wtH` / `alpha_wtH_u` — stale, wrong-signed, inert. SYNCED  ✅

Commit `50651067` (2026-07-24, B9) promoted `rho_wtH` 0.50 → **0.766** (t_NW = +13.98, stable
across three specs) and zeroed `alpha_wtH_u` from +0.30 because it was **"economically
wrong-signed"** — higher unemployment cannot raise the real wage bill. That commit touched only
`au_pac.mod` and the gate reports; **the companion was never synced** and kept both pre-B9 values
for 25 days.

Measured (CF-A): syncing both leaves `h_pac_c` **bit-identical, all 24 coefficients**, because
`wt_H_real_gap` is a pure **sink** in the companion — no equation reads it, so it carries zero
predictive weight on future `c_hat`. That matches Check J's existing `EXPECTED` verdict for the
state, which records the reason the *live* loading (`beta_cl = 0.5135`) cannot cross the seam:
live loads `beta_cl*(wt_H_real_gap − yh_inc_agg)` and `yh_inc_agg` is host-only.

**Applied** — the `b0_ih` class: free to fix, and latent rather than benign. If `wt_H_real_gap` is
ever wired into the companion's `c_hat`, the vector would otherwise be minted off a wrong-signed
`u_gap` channel. Verified after the edit: `h_pac_c` bit-identical to the committed vector, so Leg A
still passes.

---

## 6. The employment 2.1× / 7-quarter gap — explained; all three named causes refuted

§1.-54 called employment "the standout" because its target paths are 13% apart across regimes while
its expectation is 2.1× too large and peaks 7 quarters late — so almost nothing is inherited. That
framing is right; the three candidate causes are not.

**Cause (1), "income object AND scale differ — 1.72× smaller": REFUTED, a units bridge.** Live
`n_hat` reads `(yhat_nm_dem(-1)/w_qn_nm)*a_n_y`. `yhat_nm_dem` is a **VA-weighted** gap — it enters
`ln_Q` already weighted (`:2481`) and is defined net of `w_qn_nm*ln_QN_nm` (`:3059`). The division
un-weights it, exactly as the live model does in reporting at `:2208`
(`ln_q_nm_real = ln_QN_nm + yhat_nm_dem/w_qn_nm`), and the same `/w_qn_nm` bridge appears in five
live equations. So the live loading on the *un-weighted* gap is `a_n_y = 0.257` — and the
satellite's loading on `yhat_nm` is `a_n_y = **0.257**`. They agree exactly. This is precisely the
"verify before alarming" case the next-session note warned about.

**Cause (2), `rho_pop`: REFUTED for this shock** — exactly 0 contribution, measured (§3).

**Cause (3), `ln_rw_level` absent:** `a_n_rw = −0.0159`, already `MISSING-OK`. Small.

**The actual cause is the frozen h-vector itself.** The decomposition
(`results_hvec_decomp_R0.txt`, reconstruction exact to 2.8e-17) shows the expectation is almost
entirely its own target's lag:

```
EMPLOYMENT  expectation peak -0.1203 @Q12
  state              h_k        peak contrib   @Q    share
  n_hat(-1)       0.322458        -0.12406     12    100.0%
  yhat_nm(-1)     0.160460        -0.01987      6     16.0%
  i_gap(-1)      -0.000299        -0.00747      2      6.0%
  ... all others <= 1.2%
```

A frozen rule that is linear in *current* states, dominated by the target's own lag, necessarily
peaks when the target peaks — `n_hat` peaks Q11, the expectation Q12. The exact forward solution
does the opposite: it peaks early (Q5), when the anticipated future *change* is largest, and turns
positive by Q12 as the target begins reverting. The 4–7 quarter lag §1.-54 saw in all three
h-vector blocks is that structural difference, not a companion mis-parameterisation.

This does not make the gap harmless — it is a real cost of the REGIME=0 approximation, and worth
recording as such. But it is not adjudicable as a companion defect, and no parameter sync will
close it.

---

## 7. Recommendations

**All four are now done.**

1. ✅ **`rho_pop` promoted** — satellite 0.95 → 0.5579, re-minted, spliced, full §3 battery PASS
   (table above).
2. ✅ **B9 `wt_H` sync** and the two annotations in `aux_consumption.mod`, h-vector verified
   bit-identical.
3. ✅ **§1.-54 corrected** on three points via a forward-pointing note in the register (the entry
   itself is left as the record of the audit that found them): the `w_qn_nm` staleness suspicion
   (benign), the employment "1.72× smaller" scale claim (a units bridge; the loadings are equal), and
   the `a_c_y` "wired-but-weightless" framing (different objects; the companion is right).
4. ✅ **Guard gap documented** — `check_satellite_fidelity.py`'s docstring now records that S1
   compares against the **bare** live scalar and names the three shapes that defeat it (derived sum,
   units bridge, object difference), with the instruction to record the live **expression** in the
   pin note rather than just the number.

### Still owed (not this session's scope)

- **§11.1's regime ordering is stale** and needs a decision — see the pre-existing findings above.
- The **Δ4 mortgage-rate leg** and its 2022–24 episode backtest, still outstanding from §1.-53.
- The full **`check_tier3_sync.sh`** run, once the tree is committed.
