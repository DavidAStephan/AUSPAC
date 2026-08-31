# PRE-REGISTRATION — impose the RBA's long-run productivity assumption (0.7 %/yr) on the twin's projection

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 3e1539ee | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-31 -->

**Principal's ruling (2026-08-31):**
> *"the RBA (where i work) has a long-run productivity assumption of 0.7 per cent per year, lets
> use that as our assumption"*

**0.7 %/yr = 0.175 %/q.** This is an **IMPOSED, DISCLOSED CALIBRATION with an institutional
citation**, replacing a rate the twin currently DERIVES from its own history.

## §1 WHY THIS IS AN IMPOSITION AND NOT AN ESTIMATE
CLAUDE.md's coefficient policy: *"impose theory targets, estimate speeds and short-run dynamics,
calibrate only where unidentified — and disclose when you calibrate."* A long-run productivity
growth rate is a **theory/assumption target**, not a speed. Precedent: §1.-219 imposed
`au_emp_scale = 1` on exactly this reasoning.

⛔ **This does NOT violate "never impose a stylised fact against a significant estimate."** The
imposed 0.175 sits **between** the twin's own derived candidates and is nearest the shipped one:

```
terminal (SHIPPED)   0.1491 %/q  (0.60 %/yr)   the post-GFC regime, 67 of the last 70 quarters
RBA (NEW)            0.1750 %/q  (0.70 %/yr)   <-- imposed, institutional
full                 0.3710 %/q  (1.48 %/yr)   contaminated by a 1993-2002 surge of 3.56 %/yr
production g_prod    0.4000 %/q  (1.60 %/yr)   production's BGP assumption
```

⭑ The move is **+0.0259 pp/q from the shipped rate** — small, and toward the institutional
assumption rather than away from the data.

## §2 WHAT CHANGES — the whole mechanism, traced
`parity/twin_baseline.m` derives per-series projection drifts into `gder`, then:
- `AU_EFF_L` is projected at `gder.AU_EFF_L` — **this is what the ruling changes**
- `g_y* = gder.AU_EFF_L + gder.AU_LSUP_L` sets `AU_WDR_L` under `wdr_window = 'bgp'` (default)
- the same `g_y*` grows `AU_REST_DEM` under `rest_growth = 'bgp'` (default)

So one imposed number propagates coherently to the twin's whole long-run path:

```
g_y* = 0.1750 + 0.3747 = 0.5497 %/q  (2.20 %/yr)     was 0.5238 %/q  (2.10 %/yr)
```

⛔ **HISTORY IS UNTOUCHED.** `AU_EFF_L`'s history is data (a broken deterministic trend) and stays
data. Only the PROJECTION drift changes. That is the same doctrine as `wdr_window = 'bgp'`:
history is data, the projection is the BGP.

⚠ **What is NOT changed here, deliberately:** `g_LSUP` stays DERIVED at 0.3747 (vs production's
`g_pop` 0.35, a +0.025 pp/q difference already adjudicated OK in the BGP audit). `AU_NSTAR_L` /
`AU_PROD_TR` are dbase HISTORY objects and are NOT touched. `AU_QNM_CYC`'s +0.2341 history trend is
a separate open defect. **One battery, one change.**

## §3 IMPLEMENTATION
A new `opts.eff_regime = 'rba'` case, made the **DEFAULT** (the principal's ruling is that this is
the assumption, so it is the shipped path; `'terminal'` and `'full'` stay as sensitivity modes).
⭑ The value **IS TYPED, and that is correct** — an imposed institutional assumption must be typed;
the surrounding code's "DERIVED never typed" discipline applies to *estimates*, not to impositions.
It is typed ONCE, with its citation, and asserted against the reported `desc.eff_regime`.

## §4 PREDICTIONS — falsifiable, written BEFORE the run
- **P1** `desc.eff_regime` resolves to `'rba'` in every exhibit report that prints it
  (`perm_closure_probe`, `epsc_sign_probe`, `trade_drift_probe`).
- **P2** The projection's `AU_EFF_L` drift is **exactly 0.00175** per quarter and `g_y*` is
  **exactly 0.0054970** (= 0.00175 + `gder.AU_LSUP_L`), asserted in-function.
- **P3 ⚠ THE RATCHETS WILL MOVE.** `TOTALGAP`, `INSIDE` and Check Z all read forward exhibits and
  this changes every forward path. ⛔ **G7: DISCLOSE, NEVER RE-PIN, in either direction.** I
  predict movement and I do **not** predict its sign — claiming a direction I have not measured
  would be the failure mode this register exists to prevent.
- **P4** The PF walls that are structural (W1, W2, W3a/b/c, BK determinacy, identity residuals)
  **still pass**. A trend-rate change must not break existence. ⛔ **If any structural wall breaks,
  that is a STOP and a revert, not a disclosure.**
- **P5** `pf_gates_twin`'s W3d7 split is **unchanged in character** — the parked gap is a
  DEVIATION result and trends cancel in deviations, so `AU_YHAT_NM_DEM`'s deviation ratio should
  stay near 1.277 and the demand/potential split near 96/4. ⭑ **This is the sharpest prediction
  here**: if the parked gap moves materially, my §2A analysis was wrong about trends cancelling.

## §5 CONTROL SHOWN TO FAIL
`eff_regime = 'terminal'` must still reproduce **0.1491** and `'full'` **0.3710** after the patch —
if the new default silently overrides the sensitivity modes, the option is broken. And a
**negative control**: an invalid `eff_regime` must still `assert`. Both run before the battery.

## §6 KILL CLAUSES
- **K1** Any structural PF wall (P4) breaks ⇒ **REVERT**, do not disclose past it.
- **K2** The sensitivity modes stop reproducing their own rates ⇒ the patch is wrong, fix before running.
- **K3** P5 fails materially ⇒ **STOP and re-open §2A's trend-cancellation claim** before
  interpreting anything else. A surprise there invalidates the W3d7/8/9 reading.

## §7 TRAPS
- ⛔⛔ **Never edit a `.m` while a battery runs** (rule 7). Patch, verify, THEN launch.
- ⛔ Fresh tag per launch; poll for the `.done` TOKEN, never the exit code (rules 1/5).
- ⛔ **Read line 2 of the block-check summary — the abort counter — first** (rule 2).
- ⛔ Snapshot `parity/equivalence_legs.csv` BEFORE launching; a diff against a stale artefact
  always passes (rule 3).
- ⚠ `documentation/rdp/sections/S02_overview.tex` — this changes **no** variable, shock or
  parameter count, so no S02 edit is due. Verified, not assumed.

---

# §5 CONTROLS — RUN BEFORE THE BATTERY, ALL PASS
`probes/eff_regime_probe.m`, generalised from a hardcoded 2-way to `numel(CFG)` so `'rba'` is
covered. ⭑ **§1.-107's rule, quoted in that file's own lineage: a pinned leg must pin every option
that gains a default.** `'rba'` is now the shipped default, so the sensitivity record had to cover
it or stop describing the shipped path.

```
AU_EFF_L drift, 'full'     = 0.305823 %/q   (full-sample mean, crosses two breaks)
AU_EFF_L drift, 'terminal' = 0.149149 %/q   (trailing constant segment, post-2008Q3)
AU_EFF_L drift, 'rba'      = 0.175000 %/q   IMPOSED  <-- SHIPPED
  rba reads back 0.175000 exactly ............................ true
  full/terminal distinct from rba and from each other ........ true
C1 INERTNESS (trend=false, 'full' vs 'terminal') max|diff| = 0.000e+00 .... true
all three configurations solve to Q400
EFF REGIME PROBE: MEASURED
```

⛔ **A NUMBER I GAVE THE PRINCIPAL WAS WRONG AND IS CORRECTED HERE.** I quoted `'full'` as
**0.3710 %/q** — computed from `dbase_updated.mat`'s full-sample mean. The probe reads
**0.305823 %/q** off `twin_baseline`'s own history window. The probe's is the operative number.
It does not change the ruling (the imposed 0.175 is what ships) but it means `'full'` was
**further** from production's 0.40 than I represented, so my "'full' lands at production's BGP"
remark was overstated on the operative window.

Late-window GDP growth, side by side: `terminal` 0.49254 → **`rba` 0.51620** %/q
(gap to production `g_y`: −0.25746 → **−0.23380**).

## ⛔ AND A PROCESS FAILURE, RECORDED
I launched the battery with `nohup ... &` inside a background task. The harness reported
**"completed (exit code 0)" after ~90 seconds** — that was the `nohup` wrapper forking and
returning, **not the battery finishing**. Only `RBA1_pilot.log` existed and there was no `.done`.
⭑ **This is EXACTLY rule 1** (*"NEVER LAUNCH A BATTERY DETACHED. Poll for `<TAG>.done` — the
token, not the exit code"*) **and following it is the only reason I did not read a stale tree as a
result.** The correct wait is an `until [ -f dd_twin/RBA1.done ]` loop; `run_step.sh` writes the
token as its LAST action, after every leg, so its existence is real evidence — and rule 4 still
applies: it must be newer than `RBA1_pilot.log`.

---

# RESULT — battery `RBA1`, 2026-08-31. Token fresh (10:28:58 vs pilot 10:09:51), **0 ABORTS**.

| | prediction | outcome |
|---|---|---|
| **P1** | `desc.eff_regime` resolves to `'rba'` | ✅ **HELD** — `shock_battery`, `pf_e2_e3`, `pf_monetary_irf` all report `eff_regime rba` |
| **P2** | drift exactly 0.00175 | ✅ **HELD** — probe reads back `0.175000` exactly |
| **P3** | the ratchets WILL move | ⛔ **FAILED AS STATED** — they did **not** |
| **P4** | structural walls still pass | ✅ **HELD** |
| **P5** | the parked gap barely moves | ✅ **HELD** — the sharpest one |

## ⛔⛔ P1 WAS NEARLY SCORED **FAIL** OFF TWO SIX-DAY-STALE REPORTS
`perm_closure_probe_report.txt` and `epsc_sign_probe_report.txt` both say `eff_regime terminal` —
and both are dated **08-25**. **Neither is in `run_step.sh`**, so neither re-ran.
⭐ **TRAP 18 EXACTLY — "a gate report is not proof the gate ran" — and checking mtimes is the only
thing that caught it.** The correct evidence is the reports RBA1 actually regenerated (31 of them).
➡ **Those two reports are now a standing staleness hazard**: they name a resolved option that is no
longer the default. Either add them to `run_step.sh` or stamp them.

## P5 — THE ONE THAT MATTERED (before → after)
```
AU_Q_NM_DEM_L (DEMAND)      1.222e-03 -> 1.223e-03    ratio 1.259 -> 1.258
- au_w_qn_nm*AU_QN_NM_L     -6.583e-05 -> -6.603e-05  ratio 0.940 -> 0.947
= AU_YHAT_NM_DEM (the gap)  1.156e-03 -> 1.157e-03    ratio 1.277 -> 1.276
```
⇒ **§2A's trend-cancellation claim is CONFIRMED against a real trend-rate change.** A +0.0259 pp/q
move in the projection's productivity rate shifted the deviation split by ~0.1 %. The W3d7/8/9
reading stands, and K3 does not fire.

## ⭐ P3's FAILURE IS INFORMATIVE, AND IT IS RECORDED AS A KILL
`TOTALGAP` **100 → 100** (pin 99) · `INSIDE` **11 → 11** (pin 12) · Check Z **39 → 39** ·
`ESCALATED` **4 → 4**. **115 of 136 legs changed in VALUE, 0 sign flips, and NOT ONE verdict moved.**
⇒ **The twin's equivalence diagnostics are DEVIATION-based and are insensitive to the long-run trend
rate.** That is the same fact as P5 seen from the other end, and it means **Check Z / TOTALGAP /
INSIDE cannot be used to validate or refute a BGP change.** A BGP change must be judged on the
projection's own growth rates and on the structural walls — never on the ratchets. ⛔ **Nothing was
re-pinned in either direction (G7); the ratchets simply did not move.**

## P4 — the walls, from the token block
`PILOT GATE: ALL PASS` · `PF PHASE-0: PASS` · `PF PHASE-2: PASS` · `CUTOVER PACKAGE: ALL WALLS PASS` ·
`STEP 5 BELIEF LAYER: ALL PASS` · **12 of 12 blocks PORTED** · `PARITY 3 (govt): WALLS PASS` ·
terminal-condition fixed point `1.455e-11`, CORRECTNESS relres **1.145e-15** (wall 1e-10).
**Pre-existing failures unchanged, none newly broken:** `tot_parking` T7, `pf_monetary_irf`
DIRECTION, `pf_e2_e3` k-leg VOID, `pf_gates_twin` W3e.
⇒ **K1 does not fire. The change ships.**

## STATE AFTER
`endo 317 (aux 65) | exo 109 | param 684 | mod_sha1 e678586a6339` — **unchanged**, so no
`S02_overview.tex` edit is due. Verified, not assumed.
