# NEXT SESSION — dd-twin: the LONG-RUN IMPORT ELASTICITY IS 1, and what that unlocks

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 0ccffa2e | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

Takes up from register **§1.-77**, whose open list ended with the one question it refused to
settle on its own. **The principal has now ruled: the twin's long-run import elasticity is
1.** This prompt executes that ruling — and the first item is how to execute it so that it is a
*restriction on the right object* rather than an override of an estimate.

**Read first, in order:** register §1.-68 → §1.-77; `dd_twin/README.md` (every measured trap —
read it *before* writing anything); then the §1.-76 and §1.-77 memos under
`research/model_build/dd_twin_port/dd_twin_supply_2026-08-20/`. Memory: `project_dd_twin_supply_to_demand_2026_08_20`,
`project_dd_twin_structural_supply_2026_08_20`, `project_iad_two_basis_candidate_2026_08_07`,
`project_w_iad_audit_2026_08_04`, `project_residual_worklist_legs_2026_08_07`.

---

## THE RULING, and the one thing that has to be got right about it

§1.-74 estimated the twin's absorption elasticity rather than imposing it, and gave a reason:
*"production imposes 1 on an ALREADY import-content-weighted index; the twin's absorption is
not, so the same number would be a different restriction."* §1.-77 then measured what that
costs — `au_m_abs = 1.731` is the single largest contributor to a no-shock baseline that
**degenerates from Q137**, which invalidated the long-run parity walls — and flagged that
imposing 1 would collide with the standing rule *never impose a stylised fact against a
significant estimate*. **The principal has ruled that the elasticity is 1. That ruling stands
and this session implements it.**

⚠⚠⚠ **BUT DO NOT START BY SETTING `au_m_abs = 1`.** There is a strong reading in which the
ruling and the estimate do not conflict at all, and it is the first thing to test:

> **1.731 and 1 may not be estimates of the same thing.** Production imposes `beta_m_ne = 1.00`
> — its own comment says *"theory unit demand elasticity (imposed)"* — on `ln_d_iad_ne`, an
> **I-O import-content-weighted** index of final demand (`au_pac.mod:2992-3008`). The twin
> estimates 1.731 on `AU_ABS = AU_YER − AU_X + AU_M` (`dd_twin/data/build_dbase.m:179`), raw and
> unweighted. Production's weights carry import INTENSITIES above one — `q_iad_cnr` = 1.251,
> `q_iad_xoth` = 1.411 — so the weighted index grows FASTER than raw absorption by construction.
> **An elasticity above one on the unweighted object is what rising import content looks like
> when the weighting is missing.**

**This session already has the precedent, and it is exact.** §1.-77 moved the employment target
from observed GDP to trend employment and left the elasticity FREE: it went **0.6661 → 0.9969**
against a theory value of 1. Same data, right object, restriction not rejected. Do the same
thing here before touching a coefficient.

---

## ITEM 1 — build the import-content-weighted demand index, THEN impose 1

### 1.1 What to port, and it is production's own

* `au_pac.mod:2992` `iad_ne` — the non-energy import-demand index: an I-O-weighted sum of final
  demand GROWTH rates, `w_iad_ne_{c,ib,ih,g,x,ig}` plus the mining-capex slot `s_iad_ne_ibm`,
  with the `q_iad_*` intensity ratios applying inside the consumption and export legs.
* `au_pac.mod:3003` `ln_d_iad_ne` — the level accumulator.
* `au_pac.mod:3008` `ln_m_ne_eq = beta_m_ne*ln_d_iad_ne + gamma_m_pne*(relative import price) +
  chi_m_cyc*(output gap)` — **`beta_m_ne` = 1.00 IMPOSED**, and note the twin already carries
  the other two legs (`gamma_m_w`, `chi_m_cyc_w`).
* the weights and intensities are in the compiled model (`model_facts.py --like w_iad`,
  `--like q_iad`) and the source data is `data/io_bridge_coefficients.csv` /
  `data/build_io_bridge.m` — **read them, do not re-derive them**, and cite `file:line`.

### 1.2 ⚠ TWO object mismatches, not one — the second is easy to miss

1. **Weighting.** Covered above.
2. **EXPORTS.** Production's index INCLUDES exports at their import content (`w_iad_ne_x`, with
   `q_iad_xoth` = 1.411 — Australian exports are import-intensive). The twin's `AU_ABS`
   **excludes exports entirely** (`AU_YER − AU_X + AU_M`). A weighted index that still drops the
   export leg is only half the fix, and exports are the leg with the highest intensity ratio.

Both must be closed before the elasticity means what production's means.

### 1.3 The decision rule — write it down BEFORE running the regression

Estimate the elasticity freely on the new weighted index first, then:

| free estimate on the weighted index | what to do |
|---|---|
| close to 1 | **impose 1** and report the free estimate beside it. The ruling and the data agree; say so, and say by how much — that is the §1.-77 employment result repeating and it is worth more than either alone. |
| still materially above 1 | **impose 1 anyway — the ruling is the principal's** — and report the free estimate, the gap, and what is still unweighted. Do NOT quietly widen the index until the number comes out right. |

⚠ **Do not tune the weighting to hit 1.** The index is ported from production's I-O bridge and
its construction is settled by that, not by the elasticity it produces. If the residual gap is
large, that is a finding about AU import content, not a licence to keep adjusting.

### 1.4 THE PAYOFF, and it is the reason this item is first

**Re-measure the baseline validity horizon.** `parity/tot_parking.m` already computes it in
place — `T_valid`, the last quarter at which every demand share stays inside `[0.5×, 2×]` of its
launch value — and §1.-77 measured it at **Q137**, with imports reaching 13× GDP by Q520 and the
backward Newton failing around **Q558**. A unit elasticity should push `T_valid` out a long way.

Report `T_valid` before and after as the headline number of this item.

---

## ITEM 2 — what a longer baseline unlocks (do it in the same session)

`tot_parking`'s horizon is `min(T_ec, T_valid)`, and §1.-77 had to declare two walls
**UNAVAILABLE rather than false** because the baseline ran out before the mining error
correction did (`T_ec` = 346 against `T_valid` = 137):

* **WALL T2** mining investment PARKS;
* **WALL T3** the long-run elasticity equals the imposed `theta_ibm`.

If `T_valid` now exceeds `T_ec`, **both become evaluable for the first time since §1.-77** and
the script will evaluate them automatically — no code change needed, which is the point of
having derived the horizon rather than hardcoded it. Report them either way.

Then re-run everything: the four blocks that load the gaps re-estimate, WALL 6's ratios move,
and all four parity exercises change. **Report the price sign first** (§1.-76's headline:
−0.0029 %/q @Q22 against a certified −0.0748 %/q @Q5, sign correct) and say plainly if it moves.

---

## ITEM 3 — the I/K stock–flow closure, if there is time

§1.-77's other named debt, and the one that would let the twin adopt production's *compiled*
business-investment target instead of the form its comment describes. Measured there: with
`AU_YSTAR_L` as the driver, IB/Y passes 2× launch by **Q128** and reaches **12.98** by Q520,
because production ties the investment FLOW to the capital STOCK through
`dln_k = (1−δ−g)dln_k(-1) + (δ+g)(dln_ib − g_ib)` (`au_pac.mod:2364`) and the twin has no I/K
restriction anywhere. The twin now has a capital stock (`AU_KB`/`AU_KH`/`AU_K`, gate WALL 7), so
the closure is constructible.

⚠ **This is third for a reason.** It interacts with ITEM 1 — both change the long-run
composition — so do not run them together and then try to attribute the result.

---

## STANDING ITEM FOR THE PRINCIPAL, not for this session to act on

⚠⚠ **A production comment contradicts its own equation, and it is unguarded.**
`au_pac.mod:2489` says of `ln_Leff_cyc`: *"ib_hat keys off THIS (exogenous) instead of
potential, so capital can't chase its own output contribution → the deepening loop is broken
(k\*→0)"*. The equation at `:2147` keys off `ln_QN_nm_cyc`, which IS capital-inclusive
(`dln_y_star_nm` carries `alpha_nm*dln_k_nm`, `:2425`), and the loop closes through
`dln_k_nm ← dln_k ← dln_ib`. `ib_hat` is the live `pac_ib_nm` target in both regimes (`:2224`,
`:2226`). The FR-BDF anti-deepening fix WAS applied to `ih_hat` (`:2192`) and `ib_m_hat`
(`:2389`) but not to `ib_hat`. Consequence, arithmetic: the long-run user-cost elasticity is
**0.8255 rather than `sigma_nm` = 0.5366, a 53.8 % amplification**; the labour-supply elasticity
is 1 either way, so the BGP is unaffected. **Check E only tests "feeds nothing live" /
"reporting-only" claims, so this class of comment is unguarded.** Production stays untouched
until the principal rules.

---

## Everything already measured — do not rediscover it

Beyond `dd_twin/README.md`, which carries the full list:

- **The long-horizon baseline is DEGENERATE from Q137 and the Newton fails around Q558.**
  §1.-72's rule "read shares at the launch point" was applied to the REPORTING; the walls read
  the TERMINAL quarter. That is what §1.-77's `T_valid` machinery exists for.
- **A wall can fail for a reason that has nothing to do with what it tests.** T6 read 1.09e-02
  at Q346 purely because the path was degenerate; bounded to Q137 it reads 2.657e-03. Twice now
  (§1.-76 restated T6 for a different reason). Before diagnosing a wall failure, ask what
  horizon and what baseline it was read on.
- **Trend in the target, actual in the short-run leg** — in the wage block, the price block and
  now the business-investment host (§1.-76, §1.-77). The demand accelerator belongs in the HOST
  (`b3_ib*yhat_au`), not in the O-target.
- **Porting a target driver without its stock–flow closure is a HALF-PORT and it destabilises.**
- **A declared-but-unread `varexo` is a HARD preprocessor error in Dynare 7** — a free liveness
  check. An unused *parameter* is only a warning, so the check is one-sided.
- **The minted h-vector is INVARIANT to the host's error-correction expression** (§1.-76 Step 5,
  six companions), so the §1.-74 ×8 defect was a SIMULATION defect only.
- **Growth neutrality is COMPANION-INDEPENDENT** — mint WALL D, six companions.
- **The NAIRU is not structural and the circularity is general**: a NAIRU identified FROM the
  output gap has no independent content in any model whose potential needs employment at the
  NAIRU. Do not re-attempt without a new identifying restriction.
- **Judge by the report FILE's final token, never the exit code**; reports are self-dated, and
  §1.-77 caught a stale-token run that way.

---

## Hard rules

- **Production untouched**: `au_pac.mod`, `dynare/` gates, pins, the RDP. Both certified
  artefacts — `dynare/pins/CURRENT_IRF_PINS.txt` and `research/comparators/standard_shocks_2026-08-19/` —
  are **read**, never regenerated. R6 holds.
- **NEVER commit/push/branch/stash unless the principal asks.** Leave the tree dirty and report.
  ⚠ §1.-76 and §1.-77 are both **uncommitted** — check `git status` before assuming a clean base.
- Coefficient policy: impose theory targets, estimate speeds, disclose calibrations. The import
  elasticity is now an IMPOSED THEORY TARGET by principal ruling; record it as such in the
  register's closed list so it is not re-litigated.
- Every new wall needs a negative control that can be seen failing.
- Register: one entry per session under §1, `[dd-twin]`-flagged, evidence beside it; memory
  updated; claims marked `[stated]` / `[inferred]` / `[assumed-absent]`.

## Reproduce the current state

```
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/run_pilot.m')"        # everything
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/run_design2_mint.m')" # the six mints
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/gates/run_gate_only.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/parity/run_parity.m')"
```

Current tokens, all from one run: 13 blocks `ESTIMATED`; `PILOT GATE: ALL PASS` (9 walls +
WALL 5b); `STEP 5 BELIEF LAYER: ALL PASS`; `PARITY 2 … ALL WALLS PASS`;
`CUTOVER PACKAGE (§6 items 1, 4, part 5): ALL WALLS PASS`; monetary parity signs on all eight.
