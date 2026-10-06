# PREREG — **M2: THE R8 LEG'S CERTIFIED CHANNEL — which of production's five `s_gap` legs (`au_pac.mod:2878`) carries the certified `eps_pibar_au/real_exchange_rate_pct` +0.918572 @Q16. A MEASUREMENT, not a build; gates ruling R13 (does the R8 block empty at rows 3.1+3.2, or defer to 3.3?), no model change.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-05 -->
<!-- twin BEFORE (unchanged by this stage — production-side probe only, no twin compile): endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63 | TOTALGAP 107 / INSIDE 18 | coverage 157/377 | Check Z 43 (STAGE_SPEC_3_1_3_2_JOINT_v2.md header) -->
<!-- inputs: STAGE_SPEC_3_1_3_2_JOINT_v2.md Sec-1(F2), Sec0 Part E, Sec0b (M2); repin_irf.m:73-90; research/comparators/standard_shocks_2026-08-19/make_shock_csvs.m:56-118 -->
<!-- writes: dd_twin/probes/m2_r8_channel_probe.m, run_m2_r8_channel_probe.m, m2_r8_channel_report.txt; reads dynare/ (compile only, gitignored artefacts) -->

## §0 THE OBJECT

**Production's `s_gap` law (`au_pac.mod:2878`, `PVMODE_iuip==0`, `COMFX==0` — the compiled default):**
`s_gap = rho_s·s_gap(-1) - alpha_s_uip·pv_i_uip + alpha_s_pi·(pi_au_gap - pi_us_gap) - beta_s_tot·pcom_gap - alpha_s_rlong·( (i_10y_eh(-1)-cp_gap(-1)-i_ss-tp_ss-(pi_c(-1)-pi_ss_au)) - (ibar_us(-1)-i_ss_us+ustp_gap(-1)-(pi_us(-1)-pi_ss_us)) ) - (1-rho_s)·alpha_s_nfa·(nfa_gdp(-1)-nfa_bar(-1)) + eps_s`.
Five legs (`uip`, `pi`, `tot`, `rlong`, `nfa`) plus the AR term `rho_s·s_gap(-1)`; `eps_s` is the model's own exogenous residual, zero under `eps_pibar_au`.

**`ibar`'s law (`au_pac.mod:2329`):** `ibar = lambda_ibar·ibar(-1) + (1-lambda_ibar)·i_ss + eps_ibar` — **no `pibar_au` term** [stated, grepped]. `i_gap` (`au_pac.mod:2290`) is its own Taylor AR on `pi_au_gap(-1)` and `u_gap(-1)`; `i_au = i_gap + ibar` (`au_pac.mod:2260`). **F2's finding:** a target shock (`eps_pibar_au`) does not move `ibar`, so `i_gap = i_au - ibar` is driven only by `i_gap`'s own law responding to the (eventual) inflation-gap and unemployment-gap effects of the target change, and is POSITIVE on this shock — the OPPOSITE of the mechanism v1 of this stage spec assumed ("`ibar` rises faster than `i_au`" ⇒ `pv_i_uip` negative). With `i_gap > 0` and `pv_i_uip`'s dominant belief-VAR loading `b_i_gap(-1)` at `+0.432` (`au_pac.mod:2864`), `pv_i_uip` is expected **positive**, so `-alpha_s_uip·pv_i_uip` is expected **negative** (appreciation) — the wrong sign against the certified `+0.9186` (depreciation).

**The certified object:** `real_exchange_rate_pct = 100*s_gap + s_bar` (`research/comparators/standard_shocks_2026-08-19/make_shock_csvs.m:56,105-106,128`; `dd_twin/parity/shock_legs.m:86` is the twin-side mirror of the same construction). This probe decomposes `s_gap` alone (`au_pac.mod:2878`); `s_bar` is a separate law (row 3.3's object, not built here) and is not split by this measurement. Because `s_bar` does not read `eps_pibar_au` at all [to be confirmed by the probe printing it: expected ≈ 0 throughout], `100*s_gap(16)` alone is expected to reproduce the certified `+0.918572`, i.e. `s_gap(16) ≈ +0.009186` in production's FRACTION-class units.

**Shock size** (`research/comparators/standard_shocks_2026-08-19/make_shock_csvs.m:63,105`): `eps_pibar_au` "inflation target +1pp", normalised so `pibar_au(Q1) = 0.25` — the same 100bp/0.25-per-quarter class as `eps_i`/`eps_tp` (`repin_irf.m:67`), not a raw unit shock.

## §1 THE CHANGE — none to the model; the probe is built and (by the orchestrator) run

`dd_twin/probes/m2_r8_channel_probe.m` — a production-side-only script (`repin_irf.m:73-90`'s own `T,R`/`g1` Jacobian replication, REGIME=0, one compile). It prints the two equations verbatim with compiled coefficient values, computes the unit-shock IRF paths (`Q1..Q40`) of every regressor of the five legs, applies the `pibar_q1=0.25` scale, forms the five legs + `rho_s`·lag, and asserts they sum to `s_gap` at every quarter to `1e-10`. `dd_twin/probes/run_m2_r8_channel_probe.m` is its runner. No model file, pin, or ledger entry is touched. The deliverable is the report `dd_twin/probes/m2_r8_channel_report.txt` and its terminal token, which is the evidence ruling **R13** is written against — R13 itself is the principal's, not this prereg's.

## §2 PREDICTIONS (each with "what else would produce this number")

| # | prediction | what else would produce this number |
|---|---|---|
| **P1 (the UIP leg, F2's falsifier test)** | `uip` leg @Q16 is **NEGATIVE** (appreciation direction) and **not the dominant leg**: `\|uip(16)\| < 0.5 × \|s_gap(16)\|` | a **POSITIVE** `uip(16)` would mean the belief-VAR's other loadings (`b_yhat_nm +2.049`, `b_u_gap -7.893`, `b_g_gap +0.254`, …) overwhelm `b_i_gap`'s sign inside `pv_i_uip` and F2's hand arithmetic is wrong — the falsifier the stage spec names |
| **P2 (the rlong leg, the R8 candidate)** | `rlong` leg @Q16 is **POSITIVE** and the **dominant** leg, order-of-magnitude comparable to `s_gap(16)` itself (band: `0.5 ≤ rlong(16)/s_gap(16) ≤ 1.5`) — F2's steady-state approximation (`s_gap_ss = leg/(1-rho_s)`) implies a per-period `rlong` contribution near `+0.009186 × (1-rho_s) ≈ +2.07e-3` if `rlong` alone sustained the response; the true Q16 point value is a genuinely dynamic number and may differ, but the SIGN and the "carries most of it" ranking are the load-bearing claims | if `rlong(16)` is small, the certified leg is carried by some combination of `pi`/`tot`/`nfa` despite their tiny coefficients (`alpha_s_pi=0.01`, `beta_s_tot=0.0003`, `alpha_s_nfa=0.000844`) — an unexpected NFA/CA channel would be the surprise finding, and R13 would need a different named row than 3.3 |
| **P3 (the identity)** | the five legs + `rho_s`·lag SUM to `s_gap` at every quarter `Q1..Q40`, `max\|resid\| < 1e-10` | a failure here means the deviation-form cancellation of the `rlong` bracket's four steady-state constants (`i_ss, tp_ss, pi_ss_au, i_ss_us, pi_ss_us`) is wrong, or a regressor was misread — either is a construction bug in the probe, not a model finding |
| **P4 (`i_gap` sign, F2's mechanical claim)** | `i_gap(Q1..Q25) ≥ 0` throughout (certified `policy_rate_qtr_pp = i_au` `+0.03762 @Q25`, and `i_au = i_gap + ibar` with `ibar` unmoved) | any negative quarter would mean `i_gap`'s own Taylor law responds to the target shock's disinflationary/contractionary side effects strongly enough to reverse sign before Q25 — possible in principle (the shock's general-equilibrium effects are not read off in isolation here) but not what F2's arithmetic assumes |
| **P5 (`ibar`'s law, mechanical)** | `au_pac.mod:2329`'s block, grepped, contains no `pibar_au` substring | if it does, F2 itself is stale and the whole v1-mechanism question re-opens — a probe-breaking finding, not a measurement result |

## §3 CONTROLS (each traceable to the line that computes its verdict; each able to be SEEN TO FAIL)

**C0** compile clean (`assert_ss_resid`, tol `1e-6`) AND the compiled flags read back from `au_pac.mod`'s own source text confirm `PVMODE_iuip==0` and `COMFX==0` — the branch this probe's algebra assumes; a mismatch would mean the probe's equation transcription is reading the wrong `@#if` branch.
**C1** the five legs + `rho_s`·lag SUM to `s_gap` at EVERY quarter `Q1..Q40`, `max|resid| < 1e-10` (P3, restated as a control).
**C2** SELF-TEST: dropping the `rlong` leg from the reconstruction at Q16 breaks C1's identity by EXACTLY `rlong(16)`'s own value — proves C1 is not a tautology that would pass even with a leg miscomputed.
**C3** `i_gap(Q1..Q25)` sign, printed and swept over the WHOLE named range, not a single quarter.
**C4** `ibar`'s law block (`au_pac.mod:2329`), grepped for the substring `pibar_au` — asserted ABSENT.

## §4 KILL CLAUSES — WRITTEN BEFORE THE RUN

This is a **measurement**, not a build: no model file, pin, or ledger entry is edited by it, so there is no revert mechanism and no clause-3 sign-flip kill (there is no certificate leg *of the twin's* being scored here — the object under test is production's own decomposition). The only failure mode is a control failing:

1. Any of **C0–C4** fails ⇒ **STOP** — report the failing control and its number; do not adjudicate R13 off a broken decomposition.
2. A control passing is not itself a verdict on R13: R13 is written by the principal from this probe's printed leg shares, not derived automatically here.

No battery, no pin, no ledger row. The report's terminal token is the artefact R13 cites.
