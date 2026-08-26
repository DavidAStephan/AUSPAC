# DECISION RULE — M3 STAGE B: THE FOUR-SECTOR GAP DISTRIBUTION

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: a88a837bf64d | repo-head: f5d393ee | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Pre-registered under `WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` **P3.a**, before any edit.
Executes `WORKFLOW_dd_twin_M3_DORMANT_COMPARATOR.md` §3 STAGE B. Production READ-ONLY.

---

## §1 ⛔⛔ THE FINDING THAT RESCOPES THIS STAGE — TWO "M3-BLOCKED" STATES ARE NOT BLOCKED

`dd_twin/aux/make_belief_core.py`'s `BLOCKED` list says `[stated]`:
```
yhat_nmk_gap   M3   non-market public VA; reaches M3 via yhat_nm_dem (au_pac.mod:3156)
yhat_dw_gap    M3   dwellings VA; reaches M3 via ph_gap and yhat_nm_dem
```
**Both cite the LIVE laws' dependencies. The core is generated from the `b_*` BELIEF block, and
the belief laws read NEITHER object** `[stated]`:

| | `au_pac.mod` | reads |
|---|---|---|
| `b_yhat_nmk_gap` | **`:2090`** | `rho_nmk*lag + beta_nmk_xed*b_yhat_us(-1) + beta_nmk_c*b_yhat_nm(-1)` |
| `b_yhat_dw_gap` | **`:2093`** | `rho_dw*lag + eps_q_dw` — **a PURE AR(1)** |

⇒ **`AU_YHAT_US` and `AU_Y_GAP` are already core states, so BOTH are constructible TODAY with
ZERO new data and ZERO `DATA:` blockers.** This is §1.-173(3)'s error repeating in a new shape —
*classified from the name and the LIVE law rather than from the BELIEF equation the mint reads.*
**The two `BLOCKED` rows are WITHDRAWN, not restated.**

## §2 ⛔ THE SECOND FINDING — THE CORE USES `AU_Y_GAP` AS **TWO DIFFERENT OBJECTS**

- `[name='AU_Y_GAP']` carries **`b_yhat_nm`'s law** (`au_pac.mod:2075`) ⇒ here it *is* `yhat_nm`.
- `[name='AU_PI_GAP']` and `[name='AU_U_GAP']` load it at the **FULL** `kappa_pi_belief` /
  `okun_map` ⇒ here it *is* the four-sector **AGGREGATE**.

Production writes those two legs as **weighted sums over four sector gaps** `[stated]`:
```
b_pi_au_gap : kappa_pi_belief*( w_qn_m*b_q_m_gap(-1) + (w_qn_nm+w_qn_ag)*b_yhat_nm(-1)
                              + w_qn_nmk*b_yhat_nmk_gap(-1) + w_qn_dw*b_yhat_dw_gap(-1) )   (:2103)
b_u_gap     : okun_coeff*( w_okun_m*b_q_m_gap + w_okun_nm*b_yhat_nm + w_okun_nmk*b_yhat_nmk_gap ) (:2106)
```
⇒ **the twin gives `AU_Y_GAP` a component's law and an aggregate's weight.** That is the
mechanical reason `AU_Y_GAP` reads **2.06×** in `c`, **1.63×** in `ih`, **1.58×** in `pQ_nm`.

⭑ **AND IT IS WHY `AU_QM_GAP` IS DEAD.** `AU_QM_GAP` appears in the core **only as an LHS** — no
equation reads it — so it mints **exactly 0.000000 in every block**. That is **Check J's class
living in the twin's own shared core**, the same defect Check B found in mining.

## §3 ⭑ A RECORDED "SATELLITE-VS-LIVE DRIFT" THAT IS NOT ONE — CORRECTED
`FINDINGS_BELIEF_CORE_FANOUT.md` §5.3 records *"`w_qn_nm` 0.6043 sat / 0.583 compiled"* as a
Check N-class divergence. **It is not.** `w_qn_nm + w_qn_ag = 0.5830 + 0.0213 = 0.6043` exactly,
and production's own `b_pi_au_gap` writes **`(w_qn_nm + w_qn_ag)`** for the same reason: the
satellites fold agriculture into non-mining. **A deliberate simplification, not a drift.**

---

## §4 THE CHANGE, IN FULL

**C1** — add to `CORE`: `b_yhat_nmk_gap → AU_YHAT_NMK_GAP` and `b_yhat_dw_gap → AU_YHAT_DW_GAP`,
both **FRACTION** (siblings of `b_yhat_nm`/`b_q_m_gap`). Withdraw their `BLOCKED` rows.
**C2** — emit their laws verbatim from `:2090` / `:2093`.
**C3** — **un-collapse** `AU_PI_GAP` and `AU_U_GAP` to production's weighted sums above.
**C4** — Check B `STATE` map gains `AU_YHAT_NMK_GAP`, `AU_YHAT_DW_GAP` **and `AU_QM_GAP`**.
⚠ **`AU_QM_GAP` HAS NO MAP ENTRY TODAY**, so the same state is counted **twice, in opposite
directions**: `EXTRA` on the twin side and `q_m_gap` `MISSING` on production's. **Adding it is an
INSTRUMENT correction and must be reported as one, never as a gain.**
**C5** — `belief_core_dbase.m` builds histories for the two new states and **asserts they vary**.
**C6** — every block's `var_model` eqtags gains the two states.
⛔ **NO BRIDGE CHANGES.** The weights are dimensionless and **sum to exactly 1.0** on both legs
(`w_qn` with `ag` folded: 1.000000; `w_okun`: 1.000000), so `kappa_pi_belief` and the `×100` in
`okun_map` are untouched. **A `/100` or `*100` anywhere in C3 is an error.**

---

## §5 ⭑⭑⭑ THE CONTROL THAT MAKES THIS FALSIFIABLE — EXACT WEIGHT PRESERVATION
Because both weight sets sum to **exactly 1**, the un-collapsed core is **algebraically identical
to the collapsed one when all four sector gaps are equal.** So:

> **NC-M3B: with `AU_QM_GAP = AU_YHAT_NMK_GAP = AU_YHAT_DW_GAP = AU_Y_GAP` imposed, the minted
> h-vectors must reproduce today's BIT-FOR-BIT (< 1e-12).** If they do not, C3 has a weight or a
> bridge wrong, and the step stops before anything is scored.

This is checked **offline with `regen_prod_h.py`'s machinery**, before MATLAB runs.

---

## §6 NUMBERED PREDICTIONS
### §6.0 ⚠ SCOPE MEASURED BEFORE RUNNING, AND IT NARROWS P4 — recorded here, not after the result
Only **four** blocks include the shared core: `dwelling`, `business_inv`, `employment`, `prices`.
⛔ **`consumption` does NOT** — it still carries its own hand-rolled 8-state companion
(`consumption.mod:184`). And `prices` included the core but declared only a **SUBSET** in its
`eqtags` (no `AU_QM_GAP`, `AU_S_GAP`, `AU_S_GAP_LAG`, `AU_PIBAR`), which is exactly why `pQ_nm`
reports `q_m_gap` 4.51 %, `s_gap_lag` 3.46 % and `s_gap` 2.84 % as MISSING.
⇒ **C6 reaches `pQ_nm` but NOT `c`.** Of the two LIVE blocks, only `pQ_nm` can gain this pass, so
**P4's MEAN(LIVE) rise rests on `pQ_nm` alone** (+14.3 pp of missing weight is in play; `c`'s
+5.8 pp is not). Migrating `consumption` onto the core is a **separate, unregistered step** and is
NOT attempted here — bundling it would be the §5 mistake of two changes in one measurement.
⚠ `AU_S_GAP`/`AU_S_GAP_LAG`/`AU_PIBAR` are likewise left out of `prices` eqtags: they are not
states C3 touches, and adding them is a different change.


| # | prediction | instrument |
|---|---|---|
| **P1** | `AU_QM_GAP` stops minting exactly zero in **at least one** block | Check B, `AU_QM_GAP` row |
| **P2** | the `MISSING` lists lose `q_m_gap`, `yhat_nmk_gap`, `yhat_dw_gap` in all six blocks | Check B `MISSING` |
| **P3** | `AU_Y_GAP`'s ratio **FALLS toward 1** in `c` (2.06), `ih` (1.63), `pQ_nm` (1.58) — the component now carries `w_qn_nm+w_qn_ag = 0.6043` of the pi/u routes, not 1.0 | Check B ratios |
| **P4** ⭑ | **`MEAN(LIVE)` RISES from 85.6 %** — the first stage that can move the headline. `c` +5.8 pp and `pQ_nm` +14.3 pp of `MISSING` weight are in play, plus `c`'s `AU_Y_GAP` leaving `scale` | Check B `MEAN(LIVE)` |
| **P5** | `ih` 86.04 → **≥ 95 %**, `pQ_nm` 73.5 → **≥ 85 %** | Check B |
| **P6** | **TOTALGAP gets WORSE again**, and `dwelling`/`business_investment` legs stay the ones that move | Check Z |

### ⛔ KILL CLAUSES — pre-registered, not editable after the result
1. **KILL-1 — NC-M3B fails.** Any minted h moves by > 1e-12 under the equal-gaps control ⇒ the
   un-collapse is wrong; **revert before scoring anything.**
2. **KILL-2 — the ratchet.** Any block's **REPRODUCED falls** or **wrong-signed rises**, on a LIVE
   comparator, unadjudicated ⇒ revert. ⛔ **The below-`H_FLOOR` adjudication ruled at §1.-176 may
   NOT be widened further to save this step.**
3. **KILL-3 — `MEAN(LIVE)` falls below 85.6 %** ⇒ revert. P4 says it must rise; a fall means the
   distribution was wrong, not merely incomplete.
4. **KILL-4 — a new state mints exactly zero in EVERY block** ⇒ it is wired-but-weightless, the
   M2a failure, and it is **not** to be shipped inert.

### ⚠ WHAT WOULD **NOT** BE A KILL
**TOTALGAP / INSIDE rising** (P6) — pre-registered, non-gating (workflow R2, §1.-176(9)).
`ib_nm/g_gap` **not** resolving: it is adjudicated to STAGE B, and if it survives, the verdicts row
stays and the residual is reported as still unexplained. ⭑ **`c`'s `AU_Y_GAP` at 2.06× is NOT to
be tuned** — the driver says *"Do not nudge it — fix the object"*, and C3 is the object fix.

## §7 NON-NEGOTIABLES
Production READ-ONLY, never run. No re-estimation. No object substituted for a missing one.
The `AU_Y_GAP → yhat_nm` substitution **REMAINS** and stays disclosed — this stage fixes the
*distribution*, not that substitution; retiring it needs a genuine non-mining VA series and is
**not** claimed here. Record a kill as fully as a landing.

---

## §8 ⭑ AMENDMENT C7 — ADDED AFTER C1–C6 WAS MEASURED, AND RECORDED AS AN AMENDMENT

**C1–C6 left `ih` at REPRODUCED 86.04 % with STATES PRESENT at 100.0 %** — the three new states
were *present but inert*, minting at **0.01–0.03×**, while `AU_Y_GAP` still read **1.62×**.

**THE CAUSE, checked in all five satellites `[stated]`:** production's `var_ih` loads `a_ih_y` on
the **same four-sector VA-weighted combination** the core's `AU_PI_GAP`/`AU_U_GAP` carry — so the
collapse existed a second time, **inside the block's own target law**. Only two target laws do
this:

| satellite | target law reads |
|---|---|
| `aux_consumption` (`var_c`) | **the four-sector COMBO** |
| `aux_housing_inv` (`var_ih`) | **the four-sector COMBO** |
| `aux_employment_nm` (`var_n`), `aux_business_inv_nm` (`var_ib`), `aux_pQ_nm` (`var_piQ_hat`) | `yhat_nm` **alone** |

⭑ That is exactly why `n_nm`, `ib_nm` and `pQ_nm` needed no C7 and reached 100.0 / 98.8 / 88.5 %
on C1–C6 alone.

**C7 = split the combo in `dwelling.mod`'s `AU_IH_HAT` law** (and match the NLS history to it).
**MEASURED SEPARATELY, as the `ib_nm` A2 precedent requires:**

| | `ih` REPRODUCED | `MEAN(RESYNC)` |
|---|---|---|
| after C1–C6 | 86.04 % | 94.6 % |
| after **C7** | **99.96 %** | **99.6 %** |

⛔ **C7 IS NOT THE VARIANT `PORT_SPEC_ih.md` §B.1 REFUSED, and the distinction is the whole
point.** That variant put `a_ih_y*w_qn_nm` on `AU_Y_GAP` **alone**, **discarding 40 % of
production's income elasticity** and breaking `a_ih_y = 1 − rho_ih_aux`. C7 **redistributes the
same elasticity** across the four states production splits it over; the weights sum to **exactly
1.0**, so the unit-LR restriction is untouched and `dwelling.m`'s assert still holds. **The
refusal's premise — that the other three sectors did not exist — is gone.**

⚠ **`c` HAS THE SAME COMBO AND DID NOT GET C7**, because `consumption.mod` does not include the
core at all (§6.0). Its `AU_Y_GAP` stays at **2.06×** and its REPRODUCED at **83.30 %**. Fixing it
is the consumption-migration step, deliberately not bundled here.

## §9 RESULT AGAINST THE PRE-REGISTRATION

| # | prediction | outcome |
|---|---|---|
| NC-M3B | equal-gaps weight preservation < 1e-12 | ✅ **PASS** (0.0 and 1.8e-15) — run BEFORE any scoring |
| P1 | `AU_QM_GAP` stops minting exactly zero somewhere | ✅ `ib_nm` **1.21×**, `ih`, `pQ_nm` all live |
| P2 | the three states leave every `MISSING` list | ✅ in the four core blocks; ⛔ **not in `c`**, which has no core |
| P3 | `AU_Y_GAP`'s ratio falls toward 1 | ✅ `ib_nm` 0.76, `ih` → in-band after C7; ⛔ `c` unchanged at 2.06 |
| **P4** ⭑ | **`MEAN(LIVE)` RISES from 85.6 %** | ✅ **90.6 %** — the headline moved for the first time |
| P5 | `ih` ≥ 95 %, `pQ_nm` ≥ 85 % | ⚠ `pQ_nm` **88.5 %** ✅; `ih` **86.0 % FAILED on C1–C6** and reached **99.96 %** only via C7 |
| P6 | TOTALGAP gets worse again | see the battery record |

**KILL CLAUSES: none fired.** No REPRODUCED fell; no wrong-signed rose; `MEAN(LIVE)` rose;
no new state is zero in every block.
⭑ **AND THE §1.-176 ADJUDICATION WAS RETIRED, NOT RESTATED:** `ib_nm/g_gap` is now **+0.000171,
right-signed**, sign 7/7 → 11/11. The below-`H_FLOOR` widening the principal ruled now licenses
**nothing** — its only verdict line is deleted.
