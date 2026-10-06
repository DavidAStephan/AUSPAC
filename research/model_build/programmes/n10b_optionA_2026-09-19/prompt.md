# NEXT-SESSION PROMPT — ROW N1.0b OPTION (A): the typed growth constants follow the twin's own BGP

**Invoke** in a new Claude Code session opened at `/Users/davidstephan/Documents/AUSPAC` with:

> *read and implement research/model_build/programmes/n10b_optionA_2026-09-19/prompt.md*

Written 2026-09-19 at the end of the session that diagnosed the defect, ruled it, and measured both candidate fixes.

---

## 0. Read first, in this order
1. `CLAUDE.md` — toolchain, unit classes, closed items, walls-block-bands-don't, **never commit unless asked**.
2. **`research/model_build/dd_twin_port/lean/ROW_N1.5.md`** — the whole diagnosis, every measurement, and three reverted attempts. It is the authority for
   what is already known. Do not re-derive it.
3. Register **§1.-464** (ruling R69) and **§1.-462** (row N1.3, with its 2026-09-19 correction).
4. `dd_twin/aux/STANDING_CLAUSES.md` **v8** (R69).
5. Ledger `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md`, rows **N1.0b**, N1.5, N1.6.

## 1. The task, in one paragraph
The twin's unconditional baseline does not close: `AU_U_GAP` parks at +0.43 pp and climbs toward +0.58. **Cause, measured and
confirmed end to end:** `AU_K_DW_G`'s fixed point is `growth(AU_IH) − au_g_ih/100`. `AU_IH` grows at 0.55886 %/q on the projection
but `au_g_ih` is typed at 0.75 — **production's** BGP, never re-derived for the twin — so it parks at −0.0019114 (measured
`AU_K_DW_USE` −0.001869), and that CONSTANT is then added to the *accumulating* `AU_Q_NM_DEM_L` every quarter. **A non-zero constant
in an accumulation is a linear drift by construction.** Attribution reaches 94 %. **Your job is to make `au_g_c/g/ib/ih/m/x/y`
follow the twin's own derived BGP rate instead of production's.**

## 2. The ruling you are implementing
**R69 (§1.-464, principal):** the productivity slowdown is the twin's BGP; `au_g_*` take the rate the projection actually uses.
⚠ **DERIVE, NEVER TYPE** — typing 0.556 re-creates the defect at the next window revision.
**Confirmed 2026-09-19 (principal, after option (B) was built and measured):** *"ok do full (A)"*. The RBA-vs-history assumption
itself is explicitly **set aside** — *"that's something to worry about when we have a fully built model"*.

## 3. What already exists, verified — do not rebuild it
- **`dd_twin/blocks/twin_bgp_rate.m`** — COMMITTED AND VERIFIED. The single source of truth. Reproduces `twin_baseline`'s `gder`
  recipe exactly (same `mean(diff(finite(h)))`, same 1994Q1 slice, same `G_PROD_RBA` literal). Returns %/q:
  ```
  g_EFF  0.175000  IMPOSED (RBA, eff_regime 'rba' = twin_baseline's default)
  g_LSUP 0.377618  derived
  g_bgp  0.552618  <- the twin's own BGP
  ```
- **`research/model_build/programmes/dd_form_production_2026-09-16/apply_N1_0b_wire.py`** — 8 anchors across 5 builders, round-trips byte-exactly.
  **INCOMPLETE** (see §4) but the right shape: it already does business_inv, exports ×5, fiscal `port_g`, imports, and gives
  `b1map`/`d8map`/`l2map` a third column naming each entry's source so their faithfulness asserts stay meaningful.
- Snapshots in `research/model_build/dd_twin_port/lean/snap_N1.0b/` (five builders, `.orig`).

## 4. WHY THE LAST ATTEMPT FAILED, and the complete site list
`aggregate()` aborted the pilot:
```
More than one assigment for parameter au_g_ih with different values
(cherrypicked files in .../estimation/fiscal and .../estimation/exports)
```
⭐ **That guard is your friend — it verifies completeness every iteration.** It refuses a parameter two blocks assign differently, so
it will keep firing until *every* assigner agrees. Run the pilot, read the name it gives you, patch that site, repeat.

**Which blocks assign what** (from `dd_twin/simulation/estimation/*/parameter-values.inc`, which `aggregate()` writes):

| constant | assigned by |
|---|---|
| `au_g_c` | exports, supply |
| `au_g_g` | exports, supply, fiscal |
| `au_g_ib` | business_inv, exports, supply |
| `au_g_ih` | exports, fiscal, supply |
| `au_g_m` | imports, supply |
| `au_g_x` | exports, supply |
| `au_g_y` | fiscal, supply |

⚠ **The ports are BULK LOOPS over name lists, not direct calls** — which is why the first pass missed them:
- `supply.m:83` `m5names` — 50+ parameters **including all seven `g_*`**
- `fiscal.m:36-37`, `fiscal.m:241`, `fiscal.m:719` (`f5names`)
- `mining.m:30`
- plus the five already patched by `apply_N1_0b_wire.py`

Each closes with a **worst-diff faithfulness assert** that the twin landed production's value. Every one needs a per-name exception
and a re-based assert. The `b1map`/`l2map` third-column idiom in the existing script is the pattern to follow.

⛔ **Leave alone**: `supply.m:110-113` (asserts the `AU_G_IAD` *history* equals production's `g_y` — history is data),
`supply.m:126` (`gjall`, the one-rate premise over production's own rates), `wages.m:97`, `belief_core_dbase.m:40`,
`imports.m:117-119` (`g_iad_val`, a different object). These READ production deliberately.

## 5. HOW TO VALIDATE — the minimal check, NOT a battery
The battery is retired for this stage by the principal: *"i thought you had retired batteries and we focussed on 1 unconditional
forecast and 1 scenario?"* Use:
```
LR_ARMS=eps_eff_bar TWIN_RES_DECAY=0.95 LR_REGIMES=R0 LR_T=800 PF_SETUP_CACHE=1 \
  /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_lr_probe.m')"
grep LRBASE dd_twin/probes/lr_neutrality_report.txt
```
~2 min. Drop `LR_REGIMES`/`LR_T` for all three regimes at T=400 (~4 min). ⚠ **Env vars do not persist between tool calls — put them
in the same command as the `matlab` call.**

Every knob (`LR_ARMS`, `LR_T`, `TWIN_RES_CARRY`, `TWIN_RES_DECAY`) **downgrades the report token**, so a filtered run can never be
scored as D0. `TWIN_RES_DECAY=0.95` decays the add-factors so the long run is the pure model — the principal's instruction, and the
only setting under which the forward regimes solve at all (`res_carry='none'` will not).

**Target (option (A) measured at runtime, R0, T=800, decay 0.95):**
| | control (now) | **what you should reproduce** |
|---|---|---|
| `AU_K_DW_USE` | −0.001869 | **+0.000004** |
| `AU_YHAT_NM_DEM` | +0.041 → +0.059 rising | **+0.029 → +0.023 falling** |
| `AU_U_GAP` | +0.333 → +0.425 | **−0.045 → −0.072** |
| `AU_Y_GAP` | +0.033 → +0.032 | +0.034 → +0.036 (stays settled) |

Then run all three regimes and check MCE/HY still solve.

## 6. TRAPS — each one cost this session real time
1. ⛔ **`.gitignore:309` ignores `dd_twin/**/*.mat`, so `dbase_updated.mat` is NOT in git.** An aborted pilot rewrites it and
   `git checkout` cannot restore it — Check H and Check U fail on the inconsistency. Recovery is re-running the pilot on a clean
   tree. **Do not run the pilot with a half-mapped change.**
2. ⛔ **A runtime `M_.params` mutation survives only until the next `dynare()` call.** `pf_exhibit_setup:80` compiles, `:81` calls
   `twin_baseline`, `:125` RECOMPILES and replaces `M_`. That is why the fix must be at BUILD time. Attempt 1 died here.
3. ⛔ **Stopping a battery leaves truncated reports that look like evidence.** One was committed this session.
4. ⚠ **Check G (pre-commit) blocks a commit whose ADDED prose quotes a value the compiled model does not have.** Phrase
   counterfactuals so they cannot read as live claims.
5. ⚠ The pilot is ~13 min; `aggregate()` runs at its step 7, so a site you missed costs a full pilot to discover.

## 7. Exit
- The minimal check reproduces §5's targets in R0, and MCE/HY still solve at T=400.
- `bash dd_twin/aux/run_guard_sweep.sh` back at the session baseline: **Check Z 55 and Check Q 30/3/0 are PRE-EXISTING disclosures**;
  H / O / MF / U / W must be PASS.
- Register entry for the landing; ledger row N1.0b updated; `ROW_N1.5.md` appended.
- ⛔ **Do not commit or push unless the principal asks.**

## 8. State at handover
Branch `dd-twin/three-regime-declared-2026-09-15`, HEAD `3f777e3c`, **tree clean, everything pushed**.
N1.4 (the consol 10-y) is REVERTED and waiting behind N1.0b — re-apply with
`research/model_build/programmes/dd_form_production_2026-09-16/apply_N1_4.py --root .` after N1.0b lands.
Option (B) was built, measured and reverted: it closes only ¾ of the gap (projection reaches 0.687, not 0.75) **and destabilises
`AU_Y_GAP` and `AU_H_GAP`, which were settled**. Do not retry it.
