# FINDINGS P60 — STEP 4 under R3 (employment host speeds + legs, `a_n_y_w` corrected): ✅ LANDED — and it is nearly INERT on Check Z, for a structural reason worth recording

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1 (P60): 3194212163ef… | repo-head: d1e7a1f3 | written: 2026-08-24, before P61 launched -->

Rule `DECISION_RULE_P60.md`; evidence `p60_step/` (reports, legs CSV, twin object 138/82/52/48/274,
logs of both passes, `p60_nan_probe_pass1.out`, `p60_code.patch` cumulative).

## §1 SCORED

| | outcome |
|---|---|
| P60-A chain walls | ✅ all PASS; `EMPLOYMENT BLOCK: PORTED`, `PORT LANDED : true`; `au_ecm_pac_n` native 0.0897 → 0.5034 (5.61×); WALL 6 `employment` rows moved with the re-mint (component2 ratio 14.1), verdict identical |
| P60-B PF PHASE-2 | ✅ PASS, 4.630e-14 |
| P60-C Check Z | **`DEFECT 19`, counts UNCHANGED** (`employment` 13 → 13); one NEAR flag moved. The unemployment legs moved in the third digit (`eps_i`: +0.2258 → +0.2296 @Q15). See §2. |
| P60-D dims | ✅ 138 endo (+2: `AU_DLN_N1/N2`), 274 params (+3) |
| PARITY 1 | consumption −0.6314 @Q10, WALL P3 true |

⚠ **Pass 1 was killed at `calibrateresiduals`** ("each residual should appear in only one
equation"): the inline `diff(log(AU_N(-2)))`/`(-3)` legs create lag auxiliaries that the inversion
harness cannot build — it truncates the dbase to the window BEFORE `checkdatabase` calls
`dynamic_set_auxiliary_series`, so any lag deeper than two quarters is NaN at the window's first
rows (`p60_nan_probe`: 39 NaN equations vs 38 residuals; the odd one an unnamed aux equation;
`AUX_DIFF_LAG_622/629` NaN in rows 1–2). Fixed on the MODEL side, not the harness: `AU_DLN_N1 =
diff(log(AU_N(-1)))` (needs t−2, the `business_inv` precedent) and `AU_DLN_N2 = AU_DLN_N1(-1)`, a
declared state with observed history on the dbase. **Standing rule for every remaining step: no
inline lag deeper than two quarters in a host; declare the state and put its history on the dbase.**

## §2 WHY CHECK Z BARELY MOVED — the twin's unemployment is not employment

`employment_pct` is not a certified leg (0 occurrences). The `employment`-attributed legs are
`unemployment_rate_pp`/`unemployment_gap_pp` and `gdp_pct`, and in the twin **`AU_U_GAP` is the
supply block's Okun identity on `AU_Y_GAP`** (`AU_U_GAP = ρ·AU_U_GAP(-1) − okun·AU_Y_GAP`), which
does not read `AU_N` at all. Employment reaches Check Z only through `AU_COE = W·N` → the consumption
wage-bill leg and ULC → prices — a third-digit effect on the unemployment legs. So the block is now
production's, and the unemployment legs' 13 attributions are really about **the Okun/participation
object** (`UP-employment`'s "participation leg (C-6)") and about the GDP decomposition upstream, not
about the host speeds. Recorded so the ratchet is read correctly: the `employment` count will move
when the supply block's unemployment law is ported (production's `u_gap` is built from `ln_N` and the
labour force), which is an S-3 item on `UP-supply`, not on this row.

## §3 THE CORRECTION

`a_n_y_w` was typed 0.257 at §1.-75 with "no unit bridge"; production loads `a_n_y` on
`yhat_nm_dem / w_qn_nm`. Now READ: 0.4408. A 1.7× under-loading of the employment target's gap
content, live for nine sessions, invisible to every guard (Check V saw a tagged value equal to the
live one; nothing compares a twin weight to production's *bridge*).
