# §2A NARROWING — DOES PRODUCTION'S `yhat_nm_dem` PARK TOO? **YES, ON BOTH TESTS. THE GAP IS SHARED.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 3e2c4d50 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-31 -->

**Question (NEW_SESSION_PROMPT §2):** is production's `yhat_nm_dem` cointegrated with
`w_qn_nm*ln_QN_nm` **by construction**, or only by the `g_qnm` trend alignment? And is production
simply never asked, because nothing in its battery runs a long-horizon permanent-shock
deterministic solve?

**No production run was performed.** Everything below is read from production's committed source
and its committed artefacts (`dynare/` untouched, READ-ONLY honoured).

---

## VERDICT (evidence for the principal's ruling — the ruling itself is not made here)

1. **Cointegration by construction: NO.** `[stated]` The only error-correction of demand to
   potential in production is `-theta_dem*yhat_nm_dem(-1)` in the demand accumulator
   (`dynare/au_pac.mod:3150`), and **`theta_dem = 0` compiled** (`au_pac.mod:1367`,
   `model_facts.py` 2026-08-31). `kappa_mqc = 0` too (`:1364`, RETIRED). The gap definition
   `:3156` then binds `ln_Q_nm_dem` to `w_qn_nm*ln_QN_nm` **only through the `w_qn_nm*g_qnm`
   trend term** — exactly the twin's situation. Per the prompt's own test: *"the second does
   not close it."*

2. **Production IS asked — but the gap is never asserted on.** `[stated]` `dynare/pf/pf_gates.m`
   G4 runs a 400-quarter perfect-foresight solve of the permanent ToT shock `eps_tot_perm`
   (1 sd = 0.05 on `pcom_bar`, REGIME=1). Its revert wall (`jmax <= 1e-3`) covers **only the 11
   lead-carrying endos** — the six `pac_expectation_*` and five `pv_*`
   (`pf_phase0_report.txt`). `yhat_nm_dem` never appears with a lead anywhere in `au_pac.mod`
   (grep, 0 hits), so it is **outside `jump_idx`** and no production wall has ever asserted it
   reverts.

3. **Production's own saved path shows the gap NOT reverting.** `[stated]` From
   `dynare/pf/pf_phase0_results.mat` (`devP`, the committed G4 path, 433×400):

   | object | peak \|dev\| | @ | Q395 | park/peak |
   |---|---|---|---|---|
   | `yhat_nm_dem` | 5.753e-06 | Q9 | **+2.102e-06** | **0.365, and RISING** (Q380→Q400: 2.030e-06 → 2.182e-06) |
   | `pcom_gap` (control) | 5.000e-02 | Q1 | +8.66e-17 | 0 — machine-zero reversion IS observable in this artefact |
   | `dln_x_res_use` (control) | 3.551e-06 | Q30 | −2.79e-08 | 0.008 — a same-magnitude stationary object DOES revert |
   | `pcom_bar` | 5.000e-02 | — | +5.000e-02 | parks by design (the G4 wall itself) |
   | `ln_Q_m` | 2.537e-04 | Q400 | +2.537e-04 | still growing at horizon end |

   The two controls kill the solver-noise reading: stationary objects of the same and far larger
   magnitude revert to 1e-17–1e-8 in the same solve, while `yhat_nm_dem` holds 37 % of its peak
   at Q395 **and is still climbing** (tracking mining capital, which is still accumulating at
   Q400). Terminal-condition drag is ruled out by G4's own design (`pcom_bar` parks at 0.05
   against an SS terminal condition — the D5 argument; only lead-carriers feel the terminal
   condition).

**⇒ Both halves point the same way: the parked gap is a SHARED SPECIFICATION property of
production's demand block, not a twin porting error.** The twin's W3d9 chain (differenced
accelerator `:2231`/twin `:1902`, labour-anchored capital `:1914`, `dev(AU_ELS_L)=0`) is
production's own shape, and production's own 400-quarter permanent-shock path exhibits the same
non-reversion.

## CAVEATS — read before ruling

- **Regime:** production's artefact is REGIME=1 (full-MCE); the twin mirrors REGIME=0. The
  parking mechanism (no EC term; differenced accelerator; labour-anchored capital) is
  regime-independent, but the numerical path is not. `[inferred]`
- **Magnitude disparity, NOT explained here:** production's gap peaks at 5.8e-06 under a 5 %
  permanent shock (≈1.2e-04 per unit); the twin's parks at ≈1.7e-03 under 10 % (≈1.7e-02 per
  unit) — **the twin transmits commodity shocks into non-mining demand ~2 orders of magnitude
  more strongly.** Plausibly the insulated-satellite vs live-mining difference plus
  `beta_s_tot = 0.0003` (closed item), but this is `[unverified]` and is a separate question
  from parking. Do not read this table as a magnitude comparator for the twin's W3.
- Production's non-reversion is **non-monotone and small**; its half-life structure is not the
  twin's 74.7 q. The shared fact is qualitative: **no force in either model closes the gap.**

## THE FORK, restated for the ruling

Production parks too ⇒ per NEW_SESSION_PROMPT §2, **fixing the twin is a deliberate deviation
from production** — licensed by the principal's porting charter (*"we can deviate if we find
errors/discrepancies"*) but a large call, because the same specification gap sits in production
and any twin-side fix makes the two models differ by design. §1.-220/Check A still forbid
`theta_dem` as the remedy. The decision is the principal's; the diagnosis and this narrowing are
closed.
