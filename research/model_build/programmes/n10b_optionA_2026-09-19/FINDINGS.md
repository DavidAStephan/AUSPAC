<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-19 -->
<!-- ⚠ The stamp above is PRODUCTION's model (dynare/au_pac.mod), which this document does
     not change. The object under test here is the TWIN; its landed build is
     consumption_joint.mod sha256 b155b150be8462bd4df6a212843446fbb6e1d4556903cdaad45657f38a9a1a9d,
     recorded in dd_twin/parity/frozen_parity_record/MANIFEST.txt. -->

# ROW N1.0b OPTION (A) — BUILT, MEASURED, **REVERTED**. THE SITE MAP IS NOW COMPLETE AND VERIFIED; THE PARAMETER ROUTE IS NOT.

2026-09-19, the session opened by `research/model_build/programmes/n10b_optionA_2026-09-19/prompt.md`. Implements R69 (§1.-464, principal:
*"ok do full (A)"*). Nothing committed; the tree is restored and the guard sweep is back at the session baseline.

**In one paragraph.** The prompt's §4 said option (A) is twelve parameter-assignment sites and that `aggregate()`'s
duplicate-assignment guard would verify completeness. Both are true, and I closed them: **eighteen anchors across seven
files, `aggregate()` accepted the build, the joint model compiled (391 endo / 134 exo), and the derived rate landed in every
block.** But the pilot then failed two walls, and the reason is structural rather than a missed site: **`au_g_*` do two jobs
at once.** They are the PROJECTION's de-drift rate — where R69 is right that they must be the twin's own forward BGP — and
they are also the de-drift rate that built the twin's HISTORY gap objects, where production's 0.75 is right, **measured**.
Nine residual-free identities broke by exactly that difference. This is the condition the twin's own source already names:
*"one constant cannot serve a 0.75-history and a ~0.556 projection"* (`supply.mod:262`, `imports.mod:62`) — the sentence
that retired `g_world`, `g_iad` and `g_qnm` to **varexos** at S1/S2/S10. The seven `g_j` were left as parameters because at
0.75 they served both jobs correctly. R69 makes them serve only one, so they must follow the same retirement.

---

## 1. WHAT LANDED AND WORKS — do not rebuild this

`research/model_build/programmes/n10b_optionA_2026-09-19/apply_N1_0b_A.py`, 18 anchors, each asserted to match **exactly once**, `--revert`
round-trips **byte-exactly** (verified twice against `git diff`), `checkcode` clean on all seven files.

### 1.1 The site set, and the only test of completeness that is authoritative
⛔ **The assigner list is not the site list.** `build_joint.m` hands `aggregate()` the directories
`dd_twin/simulation/estimation/<block>/`, so **only a block that CHERRYPICKS one of the seven can collide.** Measured
2026-09-19 by reading the `parameter-values.inc` files themselves:

| block | cherrypicks |
|---|---|
| `business_inv` | `au_g_ib` |
| `exports` | `au_g_c au_g_g au_g_ib au_g_ih au_g_x` |
| `fiscal` | `au_g_g au_g_ih au_g_y` |
| `imports` | `au_g_m` |
| `supply` | **all seven** |
| `mining` | **none** |

⭐ **`mining.m:30` is NOT a site**, against the prompt's §4. It assigns `au_g_y`, but `mining.mod` reads it in no equation
(its chain runs on `au_g_km`, BGP2), so it is not cherrypicked and cannot reach the joint model. `mining.mod:127` reserves
it deliberately. Left alone; `aggregate()` confirmed the judgement by accepting the build.

The twelve assigning sites, all patched: `business_inv.m:204`; `exports.m:41,46-49`; `imports.m:104`; `fiscal.m` e7map,
f7map, b1map, d8map, `port_g`, f5names; `supply.m` m5names, l2map. Four are bulk loops over cell arrays, which is why the
earlier 7-site map missed them.

### 1.2 The idiom, so the set cannot drift again
`twin_bgp_rate` gained one field — `det.names = {'g_y','g_c','g_ib','g_ih','g_g','g_x','g_m'}` — and every site reads it
instead of keeping a copy. Each bulk loop branches on membership and asserts against **the source it was supposed to land**,
so the worst-diff control keeps its meaning instead of being weakened to a tolerance.

### 1.3 ⭐ A REAL SEAM FIX THAT SURVIVES WHICHEVER ROUTE IS TAKEN — `fiscal.m` T4
The pilot aborted first at `fiscal.m:132`: *"dbase AU_G_QNM/100 does not equal the g_j constants — the T4 paired seam
broke"*. The `B_F`/`B_G`/`B_H` **equations** de-drift their flows by the varexo `AU_G_QNM`; the **history recursion** used
the `au_g_*` constants and asserted the two were equal. Its own comment said that holds *"ONLY while the one-rate premise
holds"*. **The recursion now reads the series the equation reads**, and what is asserted is what is actually assumed — that
the `AU_G_QNM` history is a single rate. The seam then holds by construction at any value of `au_g_*`. ⛔ `ero` is
deliberately untouched: `AU_W_G_GAP`/`AU_W_G_RES` discount by the **parameter** `exp(-(au_g_y+au_pi_ss)/100)` in the `.mod`,
so that leg must follow `au_g_y`, and does.

---

## 2. ⛔ WHY IT CANNOT LAND AS A PARAMETER CHANGE — MEASURED, NOT ARGUED

`PILOT GATE: FAIL`. Dynare's launch consistency check named **eight residual-free identities**, and `WALL 12` failed on a
ninth that carries a residual:

| # | identity | residual | predicted | history built by |
|---|---|---|---|---|
| 203 | `AU_K_G_L` | **+1.9738e-03** | `Δg/100` = +1.97382e-03 ✓ | `build_dbase.m:1188` |
| 294 | `AU_YHAT_DOM` | **−1.7460e-03** | `−Σw·Δg/100` = −1.74603e-03 ✓ | `build_dbase.m:1139-1145` |
| — | `AU_HD_GAP` (WALL 12) | **1.974e-03** | `Δg/100` = +1.97382e-03 ✓ | `build_dbase.m:670` |
| 191 | `AU_XDD` | **−5.4019e-05** | `−Σau_xdd·Δg/100` = −5.4019e-05 ✓ | `build_dbase.m:966-968` |
| 206 | `AU_QN_G_L` | −2.2933e-04 | | `build_dbase.m:1192-1193` |
| 202 | `AU_K_G_G` | −1.3008e-04 | | `build_dbase.m:1186-1187` |
| 220 | `AU_W_G_GAP` | +1.5841e-04 | | `fiscal.m` (via `ero`) |
| 223 | `AU_W_G_RES` | +1.0840e-04 | | `fiscal.m` (via `ero`) |
| 276 | `AU_K_DW_G` | +7.1233e-05 | | `build_dbase.m:1056-1057` |

with `Δg = 0.75 − 0.552618 = 0.197382 %/q`. **Four of the nine reproduce the predicted value exactly**, which identifies the
mechanism beyond doubt: these histories are built at production's 0.75 while the compiled law now runs at the twin's BGP.

⭐ **The breach set is exactly the NON-ESTIMATED identities.** Every PAC/ECM host anchor that reads `au_g_*` —
`diff(log(AU_X)) = au_g_x/100 + …`, `AU_M`, `AU_G`, `AU_IG` — carries a `res_*` and appears nowhere in the list. That split
is the whole answer: **the parameter is fine as an estimated equation's drift and wrong as a history de-drift.**

### 2.1 And the history de-drift at 0.75 is not an accident — it is what centres the gaps
Measured on the twin's own history, 1994Q1–2026Q1, fraction units:

| series | mean under 0.75 (today) | under 0.5526 |
|---|---|---|
| `AU_YHAT_NM` | **−0.000986** | +0.001508 |
| `AU_YHAT_DOM` | **−0.000453** | +0.001293 |
| `AU_Y_GAP` | **+0.000098** | — |
| `AU_XDD` | **+0.000041** | +0.000095 |
| `AU_K_DW_G` | **−0.000853** | ≈ −0.000200 |

Every one of them is a mean-zero gap object **under 0.75**, and only `AU_K_DW_G` improves under 0.5526 (because `AU_IH`'s
realised history growth is 0.49287 %/q, much nearer 0.553 than 0.75). ⇒ **Re-pointing `build_dbase.m` at the twin BGP would
put +0.175 pp into `AU_YHAT_DOM` and +0.249 pp into `AU_YHAT_NM` for the whole sample** — a systematic bias in a core gap
that is also a PAC regressor and a belief-VAR state. `[stated]` on the measured means; `[inferred]` on the second column,
which is arithmetic on them (the `AU_YHAT_DOM` figure is independently confirmed by residual 294 above).

⛔ **And §1.-464 forecloses it in its own last sentence:** *"it does not by itself authorise any re-estimation its blast
radius may imply."* Re-levelling the historical panel is exactly that. So the history stays at 0.75 and the projection takes
the BGP — which is a **varexo**, not a parameter.

---

## 3. ⭐⭐ SECOND FINDING — `twin_bgp_rate` IS NOT THE RATE THE PROJECTION USES

The `twin_baseline` guard this session added (build time vs baseline time, the thing that nothing checked) **fired on its
first run**, and it was right.

```
AU_LSUP_L drift, %/q       AU_EFF_L drift, %/q
1993Q1+   0.374743053      0.370990224
1994Q1+   0.377617509      0.354779209   <- twin_bgp_rate's window
1996Q4+   0.381015724      0.304483496   <- gder's ACTUAL window
```

`twin_bgp_rate`'s docstring claims it reproduces `gder` *"same 1994Q1 slice"*. It does not. `twin_baseline.m:107` re-binds
`dbase = dbase(firstinv:last)` with `firstinv = max(1995Q1, first all-finite obs)`, `:108` builds the residuals from
`firstinv+2`, and `:110` `merge`s them — so **`dbase_full` starts at 1996Q4 and `gder` derives every trend drift there.**

| | %/q |
|---|---|
| `twin_bgp_rate()` (1994Q1 window) | **0.552618** |
| the projection's own rate (1996Q4 window) | **0.556016** |
| ⭐ `ROW_N1.5.md`'s recorded simulated `AU_ELS_L` growth | **0.556020** |

⇒ The 0.003 %/q "gap" `twin_bgp_rate.m`'s header records as a rounding remark is **this window difference**, and it means
R69's *"DERIVE, NEVER TYPE"* is **not yet satisfied**: setting the constants to 0.552618 leaves `AU_K_DW_G`'s fixed point at
≈ −3.4e-5 rather than the `+0.000004` the prompt's §5 targets. Those targets were measured by attempt 1, which used
`gder`'s **own** sum (0.556016) — not `twin_bgp_rate`.

⛔ **And a build-time function cannot compute the projection's window**, because that window is the joint model's inversion
window and a block builder only has its own block's `M_`. ⇒ the fix belongs on the other side: `twin_baseline`'s `gder`
should derive the **trend** drifts from the trends' own history rather than from `dbase_full`, whose start date is set by
when the residuals begin and has nothing to do with trends. That is independently the right construction, and it costs a
disclosed −0.0034 %/q on the projection's BGP.

---

## 4. ⇒ THE CORRECT DESIGN, SCOPED

Not a parameter change. **Give the nine identity de-drifts a varexo carrying production's rate on HISTORY and the twin's BGP
on the PROJECTION**, exactly as S1/S2/S10 did for `g_world`/`g_iad`/`g_qnm`, and leave `au_g_*` as the estimated hosts'
drift constants. ⭐ **`AU_G_QNM` is already that object** — *"%/q; History ≡ production's g_qnm = 0.75; the projection
carries g_y\* under twin_baseline's qnm_dedrift_mode"* (`supply.mod:172-179`) — already declared, already in the dbase,
already extended correctly, so **no new series and no new projection machinery are needed**; what is needed is a declaration
in `fiscal.mod` and `exports.mod`, the nine equation edits, the matching builder recursions, and the cherrypick entries.

Order of work:
1. **Fix finding §3 first** (`gder`'s trend window), or every later measurement is against the wrong target rate.
2. Land the §1.3 `fiscal` T4 seam fix on its own — it is correct independently and costs nothing.
3. Then the nine identities, one `.mod` at a time, with the breach list above as the acceptance test: Check H clean and
   `WALL 12` green.

⚠ **The §5 targets in the prompt remain the right acceptance test for the baseline**, but they were measured at
0.556016, so reproduce them against the projection's rate, not against 0.552618.

---

## 5. STATE AT HANDOVER
- Source reverted; `apply_N1_0b_A.py` kept (18 anchors, byte-exact round trip) — it is the complete, verified wiring and
  should be re-used, not rebuilt.
- `dbase_updated.mat` and every generated artefact restored by a clean pilot re-run on the reverted tree (⚠ trap 1: the
  `.mat` is gitignored and a `git checkout` cannot restore it).
- Guard sweep back at the session baseline: Check Z 55 and Check Q 30/3/0 pre-existing, **H / O / MF / U / W PASS**.
- **Nothing committed. N1.0b is NOT landed.**

## 6. ⚠ TWO OPERATING NOTES, FILED NOT FIXED
1. **The sealed parity record is order-dependent.** The restore pilot reproduced HEAD **bit-identically apart from run
   stamps** in all 27 generated artefacts — strong evidence the tree is genuinely restored — **except**
   `dd_twin/parity/cutover_package_report.txt`, where three `§6 COVERAGE` lines flip `OWED → DELIVERED`. The report reads
   whether the PF report FILES exist on disk at pilot time, and they do now; the sealed version was written when they did
   not. ⇒ the SEALED record understates coverage, and a clean pilot at HEAD does not reproduce it. Restored from git so
   Check W stays green. **Filed, not fixed.**
2. **Trap 1 confirmed the hard way.** The first pilot aborted at `fiscal` and left the gitignored `dbase_updated.mat`
   half-written; `git checkout` restored every tracked file and could not touch it. Only a clean pilot re-run restores it,
   and that is what was done.


---

# ⭐⭐⭐ PART II (2026-09-19, later the same day) — THE RECOMMENDED DESIGN IS IMPLEMENTED AND IT WORKS IN R0

Principal: *"Ok implement what you recommend."* Script `apply_N1_0b_A2.py` — **36 anchors / 10 files**, each asserted to
match exactly once, `--revert` round-trips byte-exactly on every source file, `checkcode` clean. ⭐ It SUPERSEDES
`apply_N1_0b_A.py`, which it contains; apply one of the two, never both.

## 1. What was built
| part | change |
|---|---|
| **A** | `twin_baseline`: the TREND drifts derive from `dbase_trend` (the trends' own history), not `dbase_full`; plus the build-time-vs-baseline-time R69 guard, and `blocks/` self-located onto the path so every launcher gets `twin_bgp_rate` |
| **B** | `twin_bgp_rate`: `det.names` (R69's scope, in one place) and a clamped slice; the "reproduces exactly" claim is now true and checked |
| **C** | the twelve assigning sites take the derived BGP (R69 proper) |
| **D** | `fiscal.m`: the T4 recursion **and** `ero` read the `AU_G_QNM` series their equations read |
| **E** | the **nine identity de-drifts** move to the varexo `AU_G_QNM` |

## 2. ✅ THE NINE BREACHES ARE GONE AND THE GATE IS GREEN
```
build_joint: consumption_joint compiled (391 endo, 134 exo)
PILOT GATE: ALL PASS          (0 aborts, 0 errors, no "not consistent in equations")
WALL 12 the scarcity identity inverts to machine zero : true
CHECK H: PASS
au_g_c = au_g_g = au_g_ib = au_g_ih = au_g_m = au_g_x = au_g_y = 0.5526175089122511
```
⭐ **The R69 guard did not fire**, which is the point of it: the compiled constants and the projection's own trend
extrapolation are now the same number by construction, not by coincidence.

⭐ A visible confirmation in the generated model: `au_g_c`/`au_g_g`/`au_g_ih` moved from the `exports` section of
`consumption_joint.mod` to the `fiscal` section, because `AU_XDD` stopped reading them and `exports` stopped cherrypicking
them. The cherrypick followed the equation change exactly as it should.

## 3. ✅ THE §5 TARGETS ARE REPRODUCED (R0, T = 800, decay 0.95)
| | control | prompt §5 target | **measured** |
|---|---|---|---|
| `AU_K_DW_USE` | −0.001869 | **+0.000004** | **+0.000008 → +0.000003** ✅ |
| `AU_YHAT_NM_DEM` | +0.041 → +0.059 **rising** | **+0.029 → +0.023 falling** | **+0.028445 → +0.022933 falling** ✅ |
| `AU_U_GAP` | +0.333 → +0.425 (→ +0.58) | **−0.045 → −0.072** | **−0.050192 → −0.078044** ✅ |
| `AU_Y_GAP` | +0.033 → +0.032 | +0.034 → +0.036 settled | **+0.032670 → +0.034063 settled** ✅ |

and alongside them `AU_YHAT_DW_GAP` +0.027630 → +0.022343 (**falling**, was +0.039 → +0.056 rising), `AU_YHAT_NMK_DEM`
+0.000890 → −0.000758 (was −0.013 → −0.024), `AU_H_GAP` +0.0408 → +0.0426 and `AU_S_GAP` +0.0343 → +0.0346 both settled,
`AU_UBAR_EFF` exactly constant. **The drifting gaps decay and the unemployment gap is negative and small.**

⚠ `AU_U_GAP` is **−0.078 at Q800 and still easing** — the same standing caveat the diagnostic run carried (*"3.7× smaller
than before and near R67's ±0.05, but not settled"*). Not closed by this row.

⚠ The small differences from the §5 targets (e.g. −0.050/−0.078 against −0.045/−0.072) are expected and attributed: those
targets were measured at the projection's OLD rate 0.556016, and Part A's `gder` window fix moves it to 0.552618.

## 4. ⚠ WHAT IS NOT YET MEASURED — the three-regime run
The T = 400 three-regime check is **still running** and is NOT yet evidence either way. `pf_exhibit_setup` reported
`CACHE MISS ... computing step 5`: the `PF_SETUP_CACHE` key hashes `M_.params`, so a constants change is always a miss, and
step 5 is a `pf_solve_fp` of up to **40** ramped 2T solves. The prompt's "~4 min" assumed the previous session's warm cache.
Progress is clean — 1037 PF solves, 227 `maxit` hits (a 27 % ratio against the recorded control's ~4.5k/16k ≈ 28 %),
`pf_uref_twin` relres 4.59e-15, and **no new failures accumulating** — but the machine is swapping (3.6 GB of 4 GB), which
is the paging constraint already on the record. ⛔ **Do not read a truncated `lr_neutrality_report.txt` as a result.**

## 5. Two defects fixed on the way, both found by instruments added this session
1. **`gder`'s trend window** (§3 above) — found by the new `twin_baseline` guard on its first run.
2. **`fiscal.m`'s `ero` ordering** — `ero` is computed at `:121` but `au_g_y` is not ported until `b1map` ~300 lines below,
   so it had always used `fiscal.mod`'s literal 0.75. Invisible while the ported value was also 0.75; R69 exposed it. It
   now reads the `AU_G_QNM` series, which is what its equations read.
3. **`twin_bgp_rate` was not on the path outside the builders** — only `run_pilot` adds `blocks/`. Fixed in
   `twin_baseline` by self-location rather than by editing every launcher, which is the move CLAUDE.md names as wrong.


---

# PART III — THE FORWARD-REGIME INVESTIGATION. R0 IS SETTLED; MCE/HY IS NOT, AND THE CONTROL WAS NEVER RUN COLD.

## 1. What is settled
| | |
|---|---|
| `PILOT GATE` | **ALL PASS** on every variant built (A2, A3, A4) |
| `CHECK H` | **PASS** — the nine identity breaches stay closed |
| `WALL 12` | inverts to machine zero |
| R0 §5 targets | **reproduced, and byte-identical across all three variants** |

⭐ That last point is itself a result: `AU_K_DW_USE` +0.000003, `AU_U_GAP` −0.050192 → −0.078044, `AU_YHAT_NM_DEM`
+0.028445 → +0.022933, `AU_Y_GAP` +0.032670 → +0.034063 came out **identical** whether the `AU_W_G_GAP`/`AU_W_G_RES`
discount sat on `AU_G_QNM` or on `au_g_y`, and whether PART A was on or off. The backward regime is insensitive to both.

## 2. ⛔ The forward regimes did not set up, on any variant
`run_lr_probe: ABORTED -- pf_exhibit_setup: the seed solve for the terminal condition did not converge` (A2, ~50 min,
1979 PF solves, no cache written). The same slow `maxit`-dominated pattern appeared on:

| build | solves / maxit at ~10 min |
|---|---|
| A3 — `AU_W_G_GAP`/`AU_W_G_RES` back on `au_g_y` | 36 / 68 |
| A4 — PART A scoped to the two BGP trends | 33 / 64 |
| DIAG — PART A off entirely | 33 / 64 |
| **CONTROL — HEAD, `au_g_y = 0.75`, cold** | **29 / 51** |

⇒ **The control does it too.** The slow cold `pf_exhibit_setup` step-5 grind is PRE-EXISTING on the model of record, and
the prompt's "~4 min for all three regimes" is a WARM-CACHE figure. `PF_SETUP_CACHE`'s key hashes `M_.params`, so **any**
constants change is a guaranteed miss; the previous session never paid it.

## 2a. THE COLD CONTROL ABORTED WITH THE IDENTICAL MESSAGE -- SO THIS IS **NOT A REGRESSION**
```
run_lr_probe: ABORTED -- pf_exhibit_setup: the seed solve for the terminal condition did not converge
   HEAD, au_g_y = 0.75, cold cache, ~4.5 h, 2205 PF solves, 288 maxit, no cache written
```
Byte-for-byte the failure A2 gave. => **the three-regime T=400 run is not achievable on a COLD `pf_setup_cache` on this
machine, on the model of record**, and section 7's forward-regime exit was never runnable in this configuration. The
previous session's MCE/HY numbers came from a warm cache it inherited and never had to rebuild.

WARNING -- **I over-read one interim reading.** At ~4 h the control had passed A2's 1979-solve mark without failing and I
called that "the one piece of evidence that A2 hit a genuinely failing rung". It was not evidence of anything: the control
failed at the same rung ten minutes later. A partial run is not a measurement -- the same lesson this repo already files
as "an incomplete artefact is not a measurement".

=> **Consequence for attempt 1.** ROW_N1.5 attributes attempt 1's MCE/HY failure to the runtime `M_.params` mutation being
wiped by `pf_exhibit_setup`'s recompile. That attribution is now **unsafe**: the same message appears on a cold cache with
NO mutation at all, on the untouched model. The wipe is real; that it CAUSED the observed failure is not established.

## 3. Three latent defects found and fixed, each by an instrument added this session
1. **`twin_bgp_rate` was not the rate the projection used** — 0.552618 against 0.556016. Caught by the new
   `twin_baseline` build-time-vs-baseline-time guard on its FIRST run. `twin_baseline.m:107-110` re-binds `dbase`,
   calibrates residuals from `firstinv+2` and merges, so `dbase_full` began 1996Q4 and every trend drift derived there.
2. **`fiscal.m`'s `ero` read an unported parameter** — computed at `:121`, ~300 lines above `b1map`, so it had always
   used `fiscal.mod`'s literal 0.75. Invisible while the ported value was also 0.75; R69 exposed it.
3. **`twin_bgp_rate` was not on the path outside the block builders** — only `run_pilot` adds `blocks/`. Fixed by
   self-location in `twin_baseline`, not by editing every launcher.

## 4. ⛔ TWO ERRORS OF MY OWN, RECORDED
1. **I widened the `gder` trend window for ALL FIVE trends when only two feed the BGP.** `AU_WDR_L` under
   `wdr_window` 'half2'/'full' takes `h(floor(end/2):end)`, so a wider `h` re-bases what "trailing half" means —
   measured 0.818388 → 1.012762 %/q, a 24 % rise. Now scoped to `AU_EFF_L`/`AU_LSUP_L`.
2. **And I then blamed the MCE failure on it, from a STALE COMMENT rather than the code.** `twin_baseline.m:443` says
   `wdr_window` DEFAULTS to 'half2'; `:471` sets `wdrwin = 'bgp'`. Under 'bgp' `AU_WDR_L` reads
   `gder.AU_EFF_L + gder.AU_LSUP_L` and the half2 path never runs — so the 24 % figure, while real, was IRRELEVANT, and
   my scoping fix was a no-op. The identical `pf_setup_cache` key (`8567ca1930fce692` for both A3 and A4) and the
   identical R0 numbers had both been telling me so before I read the code. ⇒ **The stale prose at `:443` is a defect in
   its own right** and is exactly this repo's named dominant failure mode, caught operating on me.

## 5. What is owed
- The cold control's verdict. If it SUCCEEDS, the change is a regression and PART C (`au_g_*` → BGP) must be bisected
  against PART E (the seven identity de-drifts) — 2 pilots plus 2 multi-hour forward runs.
- If it ABORTS, the cold three-regime T=400 run is not achievable on this machine and §7's forward exit must be met
  another way (warm cache / `run_step_fast.sh`), with the row landing on R0 plus a disclosure.
- ⚠ Either way, **the previous session's attribution of attempt 1's MCE failure purely to the runtime `M_.params` wipe is
  insufficient**: a BUILD-time implementation fails the same way.

---

# PART IV — THE TWO OPEN ITEMS, BOTH CLOSED (principal: *"do both"*)

## 1. The sealed parity record is RE-FROZEN and RE-SEALED — Check W PASS
⛔ `freeze_parity_record.py`'s own stated limit is *"Re-freezing is how a record silently loses the vintage it was meant
to anchor."* So **what moved was captured in full FIRST**, at
`research/model_build/programmes/n10b_optionA_2026-09-19/parity_reseal_diff_2026-09-19.txt`, and only then re-frozen with the tool's
audited verb — `--refreeze --register=...`, which copies fresh AND re-seals in one step and REFUSES without a citation.

**What moved, and it is small:**
| report | non-stamp lines | magnitude |
|---|---|---|
| `pilot_gate_report` | 1 | `1.898e-02 → 1.899e-02` |
| `monetary_irf_report` | 24 | 4th–6th decimal (`gdp_pct −0.540607 → −0.540424`) |
| `tot_parking_report` | 47 | residuals ~1e-5…1e-6 |

⭐ **All three verdict tokens UNCHANGED**; both FX pins keep their R49 DISCLOSURE status; the TIER-3 comparator
multiples are unchanged (P2 8×, P5 15×, P18 52×). ⭐⭐ And the **ToT parking residuals IMPROVED 2–5×** (`M`
4.564e-05 → 1.795e-05, `X` 2.068e-05 → 6.661e-06, `IB_M` 4.192e-06 → 8.902e-07) — R69 making the long-run parking
cleaner, which is what fixing a de-drift inconsistency should do.

`MANIFEST.txt` now carries `SEALED: yes`, the versioned-re-freeze note, `taken: 2026-09-19`, the model sha256
`b155b150…` and the register citation. **`Check W: PASS` — "no drift: the frozen record matches the live reports line
for line."** ⇒ **the full guard sweep is now IDENTICAL to the session baseline** (Z 55, Q 30/3/0 pre-existing;
**H / O / MF / U / W PASS**), so §7's guard-sweep exit is MET.

## 2. ✅ THE FORWARD REGIMES DO SET UP AND SOLVE ON THE LANDED BUILD
```
R0  solved (10 s)
MCE NO-SHOCK REFERENCE at T=100: ok 1 relres 1.399e-15   -> MCE solved (65 s)
HY  NO-SHOCK REFERENCE at T=100: ok 1 relres 8.016e-16   -> HY  solved (85 s)
LRARM | eps_eff_bar | MCE | SOLVED | pf_solve_twin relres 1.52e-15
pf_exhibit_setup: CACHE STORED caa97aebe9d4c48c
WALLS OPEN -- 40 PASS, 35 FAIL, 0 ABSENT arm-regimes over 1 arms x 3 regimes
```
**All three regimes, zero ABSENT, residuals at machine precision**, and the warm cache
(`dd_twin/model/pf_setup_cache/setup_caa97aebe9d4c48c.mat`) is stored so repeat runs at this horizon are fast.
Report kept at `research/model_build/programmes/n10b_optionA_2026-09-19/lr_three_regime_T100_landed.txt`.

⛔ **THIS IS A SOLVABILITY RESULT, NOT A LONG-RUN ONE, AND MUST NOT BE READ AS ONE.** It is `LR_T=100`
(setup T=50). A hundred quarters is far too short for long-run neutrality, so the 35 FAIL rows and the baseline levels
below are *horizon artefacts* — `AU_U_GAP` reads −0.190 here against −0.078 at T=800 in R0. The probe's own token says
`DIAGNOSTIC -- NOT SCOREABLE`.

| LRBASE @T | R0 | MCE | HY |
|---|---|---|---|
| `AU_Y_GAP` | +0.020710 | +0.026840 | +0.020610 |
| `AU_U_GAP` | −0.190135 | −0.122688 | −0.179621 |
| `AU_K_DW_USE` | +0.000340 | +0.000360 | +0.000407 |

### The horizon ladder, measured
| horizon (setup T) | outcome |
|---|---|
| `LR_T=100` (T=50) | ✅ **all three regimes solve, cache stored** — ~25 min cold |
| `LR_T=200` (T=100) | ⏱ ran **160 min / 1225 solves** without completing step 5; stopped (its report is TRUNCATED and is not evidence) |
| `LR_T=400` (T=200) | ⛔ ABORTS — **and so does the cold CONTROL at HEAD** (4.5 h, 2205 solves) |

⇒ **§7's forward-regime exit is met in substance** — MCE and HY set up and solve on the landed model, to machine
precision, in all three regimes — **but NOT at the charter T=400**, which is control-confirmed unreachable on a cold
cache on this machine. Closing it at T=400 needs either a pre-seeded `pf_setup_cache` or a machine that is not paging.

⚠ **Disclosed: MATLAB crashed on EXIT** at the end of this run (`fatal error`, crash dump written) — **after** the report
and the cache were written, both of which are complete (235 lines, 189 rows, completion token; 556 KB cache). The machine
has been swapping for hours (memory pressure is already on the record as this harness's constraint), so this reads as a
teardown-time resource failure rather than a model one. Recorded rather than dismissed.
