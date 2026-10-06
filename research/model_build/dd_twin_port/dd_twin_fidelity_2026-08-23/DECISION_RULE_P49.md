# DECISION RULE P49 — P48's K2 fired: the belief-form income leg does NOT belong in the LIVE target

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: post-port in flight | repo-head: c81d1a27 (WORKING TREE DIRTY, deliberate) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

**PRE-REGISTERED BEFORE THE CORRECTING EDIT.** Successor to `DECISION_RULE_P48` (not edited).

## §0 WHAT HAPPENED — K2, on P48-E2's own clause

First full parity pass after the port: **PARITY 1 TIER-1 STRUCTURAL MISS** (consumption sign
P1 false — the path falls to −2.4 % @Q20 then explodes to **+3.35 % @Q60, non-reverting**;
P4/P6 signs dragged false with it), **PARITY 2 WALL FAILURE**, **PARITY 3 WALL FAILURE**
(GDP **falls −6.96 % @Q56 on a spending increase**), **CUTOVER WALL FAILURE**. One root:

⛔ **P48-E2 mapped the BELIEF `c_hat` income combo (`a_c_y`·gap-combo ≈ 0.896·AU_Y_GAP + pv
→ 0.926) into the LIVE target.** Production's **live** `c_hat` income leg reads a **de-drifted
POTENTIAL level** (`ln_QN_cyc` …), not the output gap — F2 in the findings memo said so
*before the run* and the implementation still put the belief object in the live equation.
The result is a live demand feedback (target ↑ ≈0.93·gap, C ≈51 % of demand) production does
not have. **No wall is touched; the specification was wrong, the walls were right.**

## §1 THE CORRECTION — production's own live/belief split, by the Zimic idiom

- The **mint** keeps the belief-form target weights (`au_c_tw_*`, incl. the 0.926 y-weight):
  the h expectation legs must carry production's belief gap loadings (that is the port).
- The **joint model's live target** comes from a second equation
  `[name='AU_HH_TARGET_LIVE', rename='AU_HH_TARGET_tmp->AU_HH_TARGET']` — identical except
  the y leg carries `au_c_tw_y_live = a_c_yh·wpv(Y)` (the pv chain only, ≈0.030): the live
  income-level content stays in the dd trend, exactly the F2 reading. Cherrypick takes
  `AU_HH_TARGET_LIVE`; i/pi/yh/u/tau legs are IDENTICAL in production's live and belief
  `c_hat`, so only the y leg differs.
- Production's live potential-level income leg (`ln_QN_cyc` mapped onto de-drifted
  `AU_YSTAR_L`) is **recorded as stage-5 named work**, not smuggled in here.

## §2 PREDICTIONS

- **P49-A.** PARITY 1 TIER-1 signs return to PASS (P1/P4/P6 true); consumption reverts.
- **P49-B.** PARITY 2 and 3 and the CUTOVER package walls return to PASS.
- **P49-C.** The minted h and WALL 6 verdicts are UNCHANGED (the mint never sees the live
  equation).
- **P49-D ⭑ (genuinely unknown).** Whether the consumption phase (peak quarter) improves on
  §1.-125's class (C) once the instability is gone — the ported companion + ported b0_c is
  still the never-measured configuration.

## §3 KILL CLAUSES

- **K1.** Any TIER-1 wall still failing after the correction → this approach has failed once;
  a second distinct failure of the stage → **S-4** (driver §6: same stage failing twice with
  different approaches needs a ruling).
- **K2.** The minted h moves (it must not — the mint sees the same belief target) → stop and
  diagnose.
