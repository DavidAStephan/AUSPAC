# SCOPING — P70, the `eps_tot_perm` consumption leg (driver `NEXT_SESSION_dd_twin_INVERTED.md` §3.3)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-25 -->
<!-- twin-mod-sha1: 6bedf259de8e10aab131498e7b8f3a2168f56c52 -->

**Verdict: the object the driver names is REAL and correctly identified, and porting it CANNOT
close the leg. Scoped, not run. No rule pre-registered.**

Reached under §3.3 after §3.2's stop condition was met (see `FINDINGS_PERM_CLOSURE.md` §6).

## §1 THE CLAIM BEING SCOPED

Driver §3.3: *"`eps_tot_perm` is INVERTED at Q91 (−0.371 vs +0.274) — **P63 §5(2)'s ToT real-income
object**, and a permanent terms-of-trade gain must raise permanent real income."*

⚠ **The citation is dangling and is corrected here:** `FINDINGS_P63.md` has no §5 — it ends at §3.
The text resolves to **`DECISION_RULE_P63.md` §5(2)**, an amendment written between passes:
*"Production closes that gap with consumption RISING +0.34 % — the ToT real-income object
(`consumption-remainder` NW-L legs / belief anticipation), unlanded."* That was an **attribution
with two candidates joined by a slash**, not a measurement, and it was never narrowed.

## §2 THE OBJECT, FOUND AND NAMED `[stated]`

Production has **exactly one direct terms-of-trade income leg**, and its own comment states the
purpose in the driver's words:

```
au_pac.mod:3385
prop_H_real_gap = rho_prop*prop_H_real_gap(-1) + alpha_prop_y*yhat_au(-1) + alpha_prop_ph*ph_gap(-1)
                + alpha_prop_i*(i_gap(-1)/100) + alpha_prop_com*(pcom_level(-1)/100) + eps_prop;
  // P2 (2026-06-25): household property income reads the OBSERVED price level -> permanent ToT
  // windfall durably lifts dividends/consumption
```

It reaches consumption through `beta_cp*(prop_H_real_gap(-1) - yh_inc_agg(-1))` in `c_hat`
(`au_pac.mod:2140`). The twin has **no property-income object at all**: `AU_HH_TARGET`
(joint :809) has seven terms — `AU_TAU_PAYG_GAP`, `AU_U_GAP`, `AU_HH_OCOR_L`, `AU_I_GAP`,
`AU_PI_GAP`, `AU_YH_RATIO`, `AU_Y_GAP` — and none of them is one. This is `UP-consumption-remainder`'s
listed content (*"wealth/HtM/DSR/deposit/wage-bill legs (NW-L)"*), and that row licenses **tier 3
only**, which is why the leg scores DEFECT.

⭑ **§2(A) CHECK PERFORMED — does the coefficient cancel the `/100`?** **No.**
`alpha_prop_com = 0.01` is a **literal calibration** (`au_pac.mod:4117`), not a derived expression,
so `alpha_prop_com*(pcom_level/100)` is a genuine 0.01× on a percent level divided by 100. This is
the check that the 28× `a_rKB_uc` miss (§1.-163) exists to force, and it is recorded because it was
run, not because it fired.

## §3 ⛔ WHY IT CANNOT CLOSE THE LEG — the arithmetic, before the port

`[inferred — coefficient arithmetic on production's own compiled equations, not a re-solve]`

The gap: cert **+0.27378** @Q91 against twin **−0.37096** — **0.645 pp**.

| step | value |
|---|---|
| `rho_prop` = 0.644, so `prop_H_real_gap` LR gain = 1/(1−0.644) | 2.809 |
| permanent +10 % ToT ⇒ `alpha_prop_com*(pcom_level/100)` = 0.01 × 0.10 | 1.000e−3 |
| ⇒ `prop_H_real_gap` long run | 2.809e−3 |
| netting: `w_sav_P/(w_sav_L+w_sav_T+w_sav_P)` = 0.132/1.182 ⇒ ×(1 − 0.1117) | 2.495e−3 |
| into `c_hat` at `beta_cp` = 0.09371 | 2.338e−4 |
| ⭑ `rho_c_aux` = **0**, so `c_hat` has **NO amplification** — LR gain is exactly 1 | — |
| **⇒ consumption, long run** | **+0.023 %** |

**+0.023 pp against a 0.645 pp gap = 3.6 %.** By Q91 the horizon is effectively long-run for both
speeds (`rho_prop` half-life ≈ 1.6 q; `pcom_level` error-corrects to `pcom_bar` at
`lambda_pcom` = 0.1, so it is at +10 % well before Q91), so the long-run number is the right
comparison at the certified peak quarter.

⭑ **AND THE REST OF THE NW-L SET CARRIES NO TERMS-OF-TRADE TERM AT ALL** `[stated]`:
`wt_H_real_gap` (:3375) reads `yhat_au`, `u_gap`, `tau_PAYG_gap`; `wealth_gap` (:3392) reads
`ph_gap`, `ln_ih_level`, `d2y_gap`, `fwstock_gap`, `nfa_gdp`. Neither has a commodity leg.
**So the NW-L set's terms-of-trade content is overwhelmingly INDIRECT — through the output gap —
and the twin already carries an output-gap leg into its consumption target
(`AU_Y_GAP*au_c_tw_y_live`, joint :809).** `beta_cl` = 0.513 is 5.5× `beta_cp`, and it loads
`alpha_wtH_y*yhat_au` = 0.5: production's household real income is driven by its OUTPUT GAP far
more than by any commodity windfall.

## §4 RULING — SCOPED, NOT RUN, AND THE REASON IS THE POINT

**No `DECISION_RULE_P70` is pre-registered and no port is attempted.** The driver's §3.3 sentence is
correct as an *identification* — that object exists, it is the only direct one, and the twin lacks
it — and **wrong as a target**: a port of it closes ≈ 3.6 % of the leg and cannot change the sign.

⭑ This is §3.4's own warning applied one section earlier: *"Aiming a port at 'why is it
wrong-signed' would be aiming at nothing."* The T1b label exists to stop a port aimed at a sign that
is not there; **this is the mirror case — a port aimed at an object that is there and is too small.**
Measuring the coefficient chain before writing the rule cost one read; the P67E kill (§1.-166) is
what it cost when that was skipped.

⚠ **What is NOT claimed.** That the `eps_tot_perm` consumption leg is unpayable — only that *this*
object does not pay it. The remaining candidate named by `DECISION_RULE_P63.md` §5(2) is the other
half of its slash, **belief anticipation** (`UP-belief`, tier 3), which is unmeasured here.
`FINDINGS_PERM_CLOSURE.md` §5 identifies a third: the aggregate-for-non-mining substitution
(`UP-yhat_nm` / `PD-1`), which is upstream of both and is a principal's call.

## §5 §3.4 — THE `LOBE-ORDER` LEGS, STATED (driver: "cheap to state")

These four are **magnitude/shape work, not sign work**. `equivalence_report.txt` §3.1's T1b table
gives the twin's value at production's OWN peak quarter, which is the number a port must move:

| shock / leg | cert @ its peak | twin AT THAT QUARTER | reading |
|---|---|---|---|
| `eps_c` / business investment | +0.61500 @Q3 | +0.79203 | **exact quarter**, 1.29× hot |
| `eps_s` / business investment | −2.12014 @Q6 | −1.28363 | 39 % short |
| `eps_s` / dwelling investment | −1.16842 @Q4 | −0.10958 | **9 % of certified** — the absent `a_ih_ph`/`a_ih_pnew` legs (P69, blocked on the deflator, §3.5) |
| `eps_pibar_au` / exports | +0.54226 @Q17 | +0.00351 | **0.6 %** — an absent channel, not a wrong one |
| `eps_s` / consumption | −0.29537 @Q6 | −0.42316 | 1.4× hot (driver §3.3) |

⭑ None needs a sign fix. The two extreme ones (`eps_s`/dwelling at 9 %, `eps_pibar_au`/exports at
0.6 %) are **absent channels**, so they are port-shaped; the three near-unity ones are coefficient
work against ported speeds and should not be tuned against an estimate (Hard rules).
