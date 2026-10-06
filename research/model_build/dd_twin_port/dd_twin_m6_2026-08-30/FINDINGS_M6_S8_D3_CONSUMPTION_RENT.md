# FINDINGS — **D3: REVERTED on a gate wall. `AU_DLN_C` is read by SIX residual-free identities whose histories are hand-built in THREE files, one of them the data builder.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin AFTER REVERT: endo 304 (aux 64) | orig_endo 240 | exo 108 | param 663 | mod_sha1 23a8a7a13680 (= D2 sealed) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 -->

Pre-registration: `PREREG_M6_S8_D3_CONSUMPTION_RENT.md`, with **two amendments written before the
result**, both of which are also recorded here — the first was right and insufficient, **the second
was WRONG and is withdrawn below.**

**OUTCOME: REVERTED under kill clause 1 / default 3.6.** `git checkout --` on
`consumption.mod`, `consumption.m`, `supply.m`, `fiscal.m`. The tree is back at D2's sealed state
(`mod_sha1 23a8a7a13680`, `param 663`) and a restoring battery `DQB3` was run on it.

⭑ **The revert is the pre-registration working, not the step failing.** §6.6 said in writing *"this
is the second and last amendment: if `PILOT GATE` is not `ALL PASS` after C7's fix, D3 is reverted
and the failure is the result."* It was not, so it is.

---

## §1 ⭐⭐⭐ THE FINDING — and it is worth more than the coverage point D3 would have earned

The edit itself is **one term**, and it compiled, minted and passed Check B first time:
```
AU_DLN_C = diff(log(AU_HH_COR)) + au_chi_csup*au_s_crent*(AU_YHAT_DW_GAP - AU_YHAT_DW_GAP(-1));
```
All seven controls fired `true`. **`PILOT GATE: FAIL`, `WALL 1 replication worst = 2.265e-02 on
AU_U_GAP` against a wall of `1e-6` — and 46 of the 58 walled series went from ~1e-10 to ~1e-4 at
once.**

**Cause, measured rather than inferred.** `AU_DLN_C` is read by **six equations, and every one of
them is a RESIDUAL-FREE IDENTITY** — no `res_` term anywhere in `consumption_joint.mod`:

| # | identity | line in `consumption_joint.mod` | where its HISTORY is hand-built |
|---|---|---|---|
| 1 | `AU_XDD` | 2066 | **`data/build_dbase.m:881`** |
| 2 | `AU_B_H` | 2135 | `blocks/fiscal.m` (`bH`, ~:168) |
| 3 | `AU_Q_NM_DEM_L` | 2318 | `blocks/supply.m` |
| 4 | `AU_YHAT_DOM` | 2345 | **`data/build_dbase.m`** (the `YDOM` loop, ~:1025) |
| 5 | `AU_Q_DIV_L` | 2396 | `blocks/supply.m:535` |
| 6 | `AU_Q_NMK_DEM_L` | 2399 | `blocks/supply.m:632` |

⛔ **A residual-free identity has nothing to absorb a history that disagrees with its equation.**
`pilot_gate.m` says so in its own comments — *"their replication gap is the ONLY thing that can catch
a history disagreeing with its equation: there is no residual to absorb the error (§6 trap 2, which
broke WALL 1 twice)"*. Every one of the six rebuilds production's `dln_c` **inline from
`AU_HH_COR`** rather than reading `AU_DLN_C`, so adding a term to `AU_DLN_C` silently made six
histories encode a different equation from the model.

**Measured directly on the final `dbase`, evaluating each identity by hand** (the instrument that
ended the guessing — grep found only three of the sites, arithmetic found all of them):

| identity | max abs residual after the partial repair |
|---|---|
| `AU_Q_DIV_L` | **5.38e-17** ✓ repaired |
| `AU_XDD` | **3.31e-06** ✗ still stale |
| `AU_YHAT_DOM` | **2.68e-04** ✗ still stale — and `AU_N_LEVEL`'s wall breach is 2.671e-04 |
| `AU_B_H` | **4.70e-03** ✗ still stale |

⇒ ⭐⭐⭐ **`D3` IS NOT A ONE-LINE PORT. It is a change to the DATA LAYER**, because two of the six
histories live in `build_dbase.m`, which runs before every block and therefore cannot read
`dbase.AU_DLN_C` at all. That is the honest scope, and it is why this is being handed on rather
than forced through in the last hour of a session.

---

## §2 ⚖ THE TWO AMENDMENTS — one right, **one wrong and hereby withdrawn**

**AMENDMENT 1 (§6.5) — RIGHT, AND INSUFFICIENT.** `supply.m:628` carried the premise in writing:
*"`AU_DLN_C = diff(log(AU_HH_COR))` EXACTLY (consumption.mod:706), so the consumption leg is built
from `AU_HH_COR`"*. D3 falsifies that sentence. Three sites were re-pointed to read `AU_DLN_C`
(`supply.m:535`, `supply.m:632`, `fiscal.m:127`) — which fixed `AU_Q_DIV_L` to machine zero and left
the wall **bit-identical at 2.265e-02**.

⭑ **A number unchanged to four significant figures across a change that should have moved it is a
diagnosis, not a coincidence.** That is what said amendment 1 was not the whole cause.

**AMENDMENT 2 (§6.6) — ⛔ WRONG. WITHDRAWN.** I attributed the uniform degradation to an
**initial-condition shift**: the rent difference needs `AU_YHAT_DW_GAP` at `t` and `t−1`, and
measurably took `AU_DLN_C`'s first finite index from **1 to 2**. I zero-padded the one uncomputable
period, verified the index returned to 1 — **and the wall stayed at 2.265e-02**. Then:

```
DQB2 (baseline)  derived sample: inversion 1996Q4..2025Q4
DQc2 / DQc3 / DQc4                          1996Q4..2025Q4   (unchanged)
```
The panel starts in 1993 and `firstinv = max(1995Q1, …)`, so **one index at the head of the sample
could never have been binding.** The hypothesis was plausible, testable, tested and false.
⭑ **Control D3-C7, written for the wrong reason, is still a good control** and is recorded here for
whoever finishes D3: a leg that shortens `AU_DLN_C`'s panel would be a real defect, just not this one.

⚠ **A THIRD amendment was NOT written.** The cause is now fully known and the repair is mechanical,
so it was tempting. §6.6 had committed in writing to revert instead, and re-amending a stopping rule
the moment it binds is how a stopping rule stops meaning anything.

---

## §3 WHAT WAS MEASURED BEFORE THE WALL, AND STANDS

* ⭐ **The unit question is SETTLED, and the answer is NO BRIDGE.** Four independent lines, all
  recorded in the pre-registration §2: `check_belief_fidelity.py`'s `BRIDGE` dict has **no entry for
  `yhat_dw_gap`** (missing = same class) with a **measured state ratio of exactly 1.00** in the `ih`,
  `n_nm` and `pQ_nm` blocks; `belief_core_decl.inc:33` annotates it `fraction` and is **generated**
  from the compiled production model; the same file's `HOST_BRIDGE` comment names `ln_c_level` a
  log/fraction host; and `supply.mod:783` already ports the identical bracket unbridged into
  `AU_K_DW_USE`, whose `AU_K_DW_G` is unambiguously fraction. **Whoever finishes D3 does not have to
  re-open this.**
* ⭐ **The loose unit sentence in `consumption.mod` is tightened** (in the reverted text, repeated
  here so it is not lost): production's `dln_c` is **not** uniformly `%/q`. It is a **fraction**
  growth plus the **percent** constant `g_y = 0.75`, and it is only ever read as `(dln_c − g_c)`,
  where that constant cancels identically. **The `/100` every twin consumer carries is on the DRIFT
  CONSTANT, not on the growth rate.**
* **Size:** the rent leg has sd **0.000216 fraction/q**, **1.28 %** of consumption-growth sd
  `[stated, control D3-C4]` — close to the 0.000215 / 1.3 % pre-registered.
* **The Zimic split is fine here:** `AU_YHAT_DW_GAP` is not declared in `consumption.mod`; it arrives
  via `belief_core_decl.inc`, so inside the block its law is the core AR(1) and in the joint model it
  is `supply.mod:898`'s live law — which is what production reads too (`:2353` reads the live
  `yhat_dw_gap`, `:2288`). Confirmed in `consumption_joint.mod:1733`/`:2330`.
* **P3 held**: `param` would have stayed **663** — both coefficients already exist in the joint
  model. ⭑ That prediction was written the way it was *because* D2's P5 got exactly this wrong, and
  it is the one place this session did not repeat itself.
* **The history satisfies the equation exactly**: `max|AU_DLN_C − (dlogC + 0.217552·Δdw)| = 0.000e+00`
  over 131 obs. The defect was never in `AU_DLN_C`; it was in everything that had already copied it.

---

## §4 ➡ WHAT D3 ACTUALLY COSTS — the map, so the next attempt starts from it

1. **`data/build_dbase.m:881`** — `AU_XDD` must add
   `pprod('w_c')*pprod('mn_iad_cnr')*chi_csup*s_crent*[NaN;diff(AU_YHAT_DW_GAP)]` inside its
   consumption leg. ⚠ `AU_YHAT_DW_GAP` is built **later in the same file** (~:1112), so this needs a
   re-order or a second pass — run-rule 29 inside the data builder.
2. **`data/build_dbase.m` `YDOM` loop (~:1025)** — same, on `AU_YHAT_DOM`'s consumption leg.
3. **`blocks/fiscal.m` `bH`** — `AU_B_H`'s consumption leg; it can read `dbase.AU_DLN_C` directly.
4. **`blocks/supply.m:535`, `:632` and `AU_Q_NM_DEM_L`** — read `dbase.AU_DLN_C` (two of the three
   were done and verified in this attempt; `AU_Q_NM_DEM_L`'s residual was never separately measured
   and must be).
5. ⭐ **THE ACCEPTANCE TEST IS CHEAP AND DOES NOT NEED A PILOT.** Evaluate all six identities on the
   final `dbase` and require **every residual < 1e-12**. That converts a 20-minute wall failure into
   a 2-second check, and it is the instrument that found the three stale sites here after grep had
   found only three of six.
6. ⭐⭐ **A general guard is worth more than the port.** Nothing in the battery asserts that a
   residual-free identity's hand-built history satisfies its own compiled equation. `pilot_gate.m`'s
   WALL 1 catches it only *indirectly*, as a uniform degradation with no attribution — it took three
   pilot runs and a hand-written evaluator to name the cause. **A Check that evaluates every
   residual-free equation of the joint model against the `dbase` and ratchets the set would have
   printed `AU_YHAT_DOM 2.68e-04` in one line.** That is the highest-value thing this session found
   and did not build.

⭐ **And when D3 does land it pays twice:** `coverage_map_pin.txt:44` records that
`yhat_dom | AU_YHAT_DOM | PORT` *"may be overstated"* because production's `yhat_dom` reads the full
`dln_c` including the rent leg while the twin's reads the rent-free growth. Fixing `AU_YHAT_DOM`'s
history is item 2 above, so **D3 closes that flagged row as a side-effect** — but only if the data
layer is done, which is precisely why the shortcut did not work.
