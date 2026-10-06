# FINDINGS — T17: THE NLS INFERENCE STEP

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 04b25960 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->

<!-- written 2026-09-01 | source: dd_twin/T15A_pilot.log (the CURRENT-state battery, 01:08)
     script: research/model_build/dd_twin_port/t16_2026-09-01/t17_extract_nls_se.py -->

## §1 ⭐⭐⭐ THE BLOCKER DOES NOT EXIST

The session driver's §0 carries, as the one thing standing between S9 and R2:

> ⛔ **R2's blocker** — `pac.estimate.nls` returns **NO standard errors** ⇒ no significance
> evidence on ANY adjustment-cost speed, and both governing doctrines are tests *on*
> significance. **R2 cannot begin on the PAC hosts.** T17 is the fix.

**That is false.** `+pac/+estimate/nls.m` (Dynare 7.0, the installed copy) computes standard
errors and t-statistics for every NLS estimation and always has:

| line | what it does |
|---|---|
| 224 | `[r, J] = jacobian(resfun, params1, 1e-6);` |
| 226-236 | builds a **White–Domowitz HAC** covariance (*Econometrica* 1984, thm 3.2), Bartlett lag `l = round(T^0.25)` = **3** at T = 119 |
| 237-238 | `C = inv(A)*B*inv(A); C = C/T;` |
| 247 | `oo_.pac.(pacmodl).covariance = C;` |
| 248 | `oo_.pac.(pacmodl).student = params1./(sqrt(diag(C)));` |
| 266-268 | `dyn_table(... {'Estimates','t-statistic','Std. Error'} ...)` — it **prints** them |

Three facts make this decisive rather than a reading:
1. The covariance block sits **after** the optimiser `if/elseif/else`, so it runs on **all three**
   branches — including the twin's `'annealing'`.
2. `nls.m` declares `global M_ oo_ options_` (line 62), so the results **persist** to the caller.
3. ⭐ **The numbers are already on disk.** `dd_twin/T15A_pilot.log` — last session's own battery,
   the current model state — carries a printed table with t-statistics and standard errors for
   **all five** PAC hosts.

⚠ **How the error was made, because it is instructive.** The driver cites *"line 244 stores
`oo_.pac.<model>.residual`"*. That line is real. `.covariance` and `.student` are **five and six
lines below it**. The scoping read the right function, stopped one screen too early, and the
conclusion propagated into the driver, into `MEMORY.md`, and into R1's four BLOCKED verdicts.
**Nothing was built for T17 and nothing needed to be** — neither the numerical-Hessian route (A)
nor the residual bootstrap (B). The recommended route (A) would in fact have been a *downgrade*:
it produces `s²(J'J)^{-1}`, while Dynare already returns the HAC-corrected form.

---

## §2 THE NUMBERS

`native` = the twin's own NLS fit; `ported` = the value the joint model actually runs (§1.-136
FULL FIDELITY FIRST); `z = (ported − native)/se`.

| host | parameter | native | se | t_nat | ported | z | reject ported? |
|---|---|---|---|---|---|---|---|
| MINING | `au_ecm_pac_mining` | 0.013531 | 0.003905 | **3.465** | 0.1269 | **+29.03** | YES |
| MINING | `au_ib_m_pac_L1` | 0.282640 | 0.086909 | 3.252 | 0.0742 | −2.398 | YES |
| MINING | `au_ib_m_pcom_sr` | 0.032335 | 0.097074 | 0.333 | *not ported* | | |
| BINV | `au_ecm_pac_binv` | 0.024752 | 0.023164 | 1.069 | 0.0960 | +3.076 | YES |
| BINV | `au_ib_nm_pac_L1` | −0.173960 | 0.089693 | −1.940 | 0.3300 | +5.619 | YES |
| BINV | `au_binv_ygap` | 0.045793 | 0.400400 | 0.114 | *not ported* | | |
| DWELLING | `au_ecm_pac_ih` | 0.069316 | 0.047502 | 1.459 | 0.5397 | +9.902 | YES |
| DWELLING | `au_ih_pac_L1` | 0.245480 | 0.071986 | 3.410 | 0.2910 | +0.632 | no |
| DWELLING | `au_ih_dy` | 0.422010 | 0.289140 | 1.460 | *not ported* | | |
| EMPLOYMENT | `au_ecm_pac_n` | 0.046719 | 0.031151 | 1.500 | 0.5034 | +14.660 | YES |
| EMPLOYMENT | `au_n_pac_L1` | 0.158880 | 0.061615 | 2.579 | 0.2391 | +1.302 | no |
| EMPLOYMENT | `au_n_dy` | 0.376870 | 0.167540 | 2.249 | *not ported* | | |
| PRICES | `au_ecm_pac_pq` | 0.054912 | 0.020258 | **2.711** | 0.2577 | +10.010 | YES |
| PRICES | `au_pq_pac_L1` | 0.188630 | 0.139650 | 1.351 | 0.3037 | +0.824 | no |
| PRICES | `au_pq_ulc_sr` | −0.023177 | 0.160290 | −0.145 | *not ported* | | |

⭐ **THE PATTERN, AND IT IS SHARPER THAN ANY SINGLE ROW.** The twin's data **rejects production's
error-correction SPEED in 5 hosts out of 5**, and **accepts production's short-run PERSISTENCE in
3 of 5**. The disagreement is concentrated in one structural place, not spread across the block.

---

## §3 WHAT THIS DECIDES OF R1's FOUR BLOCKED ROWS

R1 could not decide `mining`, `employment`, `business_inv` and `dwelling` for want of these
numbers. **Three now decide; one escalates.** The operative test is the 2026-06-14 doctrine's own
antecedent — *is the twin's native estimate significant?* — because an estimate that cannot be
told from zero cannot bind against anything.

| row | native EC speed significant? | verdict now | why |
|---|---|---|---|
| **business_inv** | **no**, t = 1.07 | **KEEP PORTED** — decided | the twin's own data cannot distinguish this speed from zero, so it cannot support overriding production's. R1's BLOCKED becomes a measured KEEP. |
| **dwelling** | **no**, t = 1.46 | **KEEP PORTED** — decided | as above. |
| **employment** | **no**, t = 1.50 | **KEEP PORTED** — decided | as above. |
| **mining** | **YES**, t = 3.47 | ⚖ **ESCALATE — the principal's** | the only one of the four where the twin's data is informative *and* rejects the ported value (z = +29). It is a genuine re-estimation candidate and §1.-136 is a standing ruling, so nothing moves without one line. |

**Not one of R1's four, but surfaced by the same run:** `prices` (`au_ecm_pac_pq`) has a
**significant** native estimate (t = 2.71) and rejects its ported value at z = +10.0. It belongs
beside `mining` in the packet. ⇒ the re-estimation candidate set is **`policy`'s inflation leg
(R1's pick) + `mining` + `prices`**, not one leg.

---

## §4 ⚠ WHAT THESE NUMBERS DO **NOT** SETTLE — four limits, each load-bearing

1. **`z` is a ONE-SAMPLE test.** It divides by the *native* estimator's standard error only.
   Production's ported value is itself an estimate with its own sampling error, so `z` **overstates**
   the evidence against it. A two-sample statistic needs production's covariance, which is not in
   `model_object.json`. Every `z` above should be read as an upper bound on the disagreement.
2. **NATIVE AND PORTED ARE NOT ESTIMATES OF THE SAME OBJECT.** The twin is a `dd`-form model with
   re-minted targets; production's speeds were estimated on its own `ll` specification. A gap is
   therefore *not automatically an error in either* — it is exactly the question R1 exists to
   adjudicate, and this table is an input to that, not a substitute for it.
3. **`'annealing'` is stochastic.** It is seeded (`rng(20260820,'twister')` at every block head),
   so these numbers are reproducible; they are not thereby global optima. A local optimum with a
   small gradient produces a small SE and a large `|z|` for the wrong reason.
4. ⭐ **A CLOSER FIT IS NOT FIDELITY** — §1.-237's own finding, and it applies directly here:
   `business_inv` reached 91.3 % by cutting its accelerator 26×. Re-estimating `mining`'s speed
   from 0.1269 to 0.0135 is a **9.4× slower** error correction; that it fits better is not, on its
   own, a reason to take it.

---

## §5 ACCEPTANCE, AGAINST §C'S OWN CRITERIA

| §C asked for | delivered |
|---|---|
| standard errors for all four PAC hosts' EC speeds | ✅ §2 — and for a fifth host besides |
| the linear-host validation reproducing `dyn_ols` to a stated tolerance | **not needed and not run.** That control existed to validate a *hand-built* Hessian route. No route was built: the numbers are Dynare's own, HAC-corrected, printed by `dyn_table`. Validating Dynare's estimator against Dynare's other estimator would test nothing this stage relies on. |
| which of R1's four BLOCKED rows the numbers decide, and in which direction | ✅ §3 — three KEEP-PORTED, one escalated |

⛔ **The verdicts in `FINDINGS_S9_R1_DECISION_TABLE.md` are NOT rewritten.** They were correct on
the evidence available when they were made. A dated section is appended there instead, per §C.
