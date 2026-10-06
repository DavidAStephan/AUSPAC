# ROW N2.2c — WHAT FORCES THE PARKED REAL WAGE, AND WHETHER THE REFERENCE CAN FIX IT. Measure only.
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-19
     ⚠ PRODUCTION's stamp. Claims are against the dd-form twin: dd_twin/model/consumption_joint.mod 8a0a94e621fc
     (the REVERTED, L106A state — N2.2b's change is not in the tree). -->

<!-- ⛔ MEASURE ONLY: no .mod edit, no recompile, no parameter change, nothing committed.
     Probe dd_twin/probes/n22c_wagepv_path.m; evidence research/model_build/programmes/dd_form_production_2026-09-16/ROW_N2_2c/. -->

## 1. Why

§1.-476 flagged `[unverified]` the quantitative link from the anchor to the parked real wage. §1.-477 measured a
faster anchor **adverse**, leaving one structural candidate in the wage block: re-specify the **reference**
`X_AU_UREF`. This row closes the first and tests the second.

## 2. ✅ SECTION 1 — the chain is CONFIRMED, and it explains N2.2b

At Q200, MCE, model units (⚠ `lr_probe` prints `AU_RW_L` ×100 — the 100× seam):

| arm | `rw·ecm` | `−κ·pv/100` | **ratio** |
|---|---|---|---|
| `eps_c` | −4.3257e−05 | −4.3572e−05 | **0.9928** |
| `eps_s` | +2.5560e−05 | +2.5582e−05 | **0.9991** |

**The ×52.70 gearing IS the operative mechanism** — §1.-476's `[unverified]` is now verified POSITIVE. And the PV's
own fixed point checks exactly: `pv* = slack* − anchor*` (`eps_c`: −2.895e−05 − (−4.398e−05) = **+1.503e−05**,
measured +1.503e−05; `eps_s`: −8.82e−06 vs −8.825e−06). Reproduced identically on **three** independent runs.

⭐⭐ **THE ANCHOR HAS OVERSHOT, NOT LAGGED.** At Q200 on `eps_c` the anchor (−4.398e−05) is *more negative* than the
current slack (−2.895e−05). The slack swung deeply negative early (−6.272e−04 at Q10), recovered and crossed sign;
the anchor is a 138-quarter average still carrying that excursion. ⇒ **N2.2b's adverse result is explained**: the
defect was never "the anchor is too slow to catch up", so speeding it up only re-weighted which history dominated.

## 3. ⛔ SECTION 2 — MY PRE-REGISTERED PREDICTION IS FALSIFIED

I predicted exact cancellation: `X_AU_UREF` is a varexo no arm shocks, `pf_solve_twin` feeds the *same* path to
both solves of a pair, and both equations are exactly linear in `(AU_U_GAP − X_AU_UREF)`. **It does not cancel.**

| quantity | +0.001 pp | +0.004 pp | ratio |
|---|---|---|---|
| \|Δ\| in `d AU_RW_L` @Q200 | 4.959e−06 | 1.938e−05 | **3.908** |
| max \|Δ\| in `d AU_RW_L` | 5.829e−06 | 2.305e−05 | **3.954** |
| \|Δ\| in `d AU_PV_U` @Q200 | 9.431e−08 | 3.684e−07 | **3.906** |

**Ratio ≈ 4 for a 4× offset on all three ⇒ the residual is FIRST-ORDER, not solver noise.** ⭐ Running two offsets
was what made this readable: a single offset against my original 1e−9 threshold would have said "does not cancel"
without distinguishing a real channel from noise.

**Why my reasoning was wrong.** The two solves are not one model evaluated at two points. Shifting the reference
shifts the *level* of `AU_PV_U`, hence of wage growth, hence the whole path; the deviation is then taken around a
**different base point**, and in a non-linear model the Jacobian is level-dependent. That difference is first-order
in the offset. Linearity of the two PV equations was never sufficient.

## 4. ⭐⭐⭐ THE BOUND — a CONSTANT reference shift cannot work, for two independent measured reasons

Measured sensitivity: **4.959e−03 per pp** of constant offset; a **positive** offset makes `rw` **more negative**.

| arm | `rw`@Q200 | needs | implied constant offset |
|---|---|---|---|
| `eps_c` | −7.865e−04 | a **positive** change | **−0.138 pp** |
| `eps_s` | +4.647e−04 | a **negative** change | **+0.074 pp** |

1. ⛔ **OPPOSITE SIGNS, ONE REFERENCE.** `eps_c` and `eps_s` need the offset to move in opposite directions, and
   `X_AU_UREF` is a **single path serving every arm**. No constant shift satisfies both. **This argument uses only
   directly measured Q200 levels and needs no extrapolation.**
2. ⛔ **THE MAGNITUDE IS OUTSIDE THE SOLVER'S BASIN.** `eps_c` alone needs \|0.138\| pp, and **+0.100 pp was
   measured to diverge** (pass 4: `err. = NaN` for 77+ iterations). A 0.10 pp offset moves wage growth
   +0.23 %/q sustained across the anchor's half-life — a ~32 % level move.

⇒ **The constant-shift form of the reference re-specification is RULED OUT.**

## 5. ⚠ What this row does NOT establish

- `[inferred]`, not measured: that the **sensitivity sign is common across arms**. It was measured on `eps_c` only.
  Argument 1 needs that; argument 2 does not. If the sensitivity were arm-signed, argument 1 would weaken —
  argument 2 would still stand.
- `[inferred]`: the −0.138 pp figure extrapolates a 4×-verified linear fit **~35× beyond its measured range**, into
  a region already known to be violently non-linear. Treat it as an order of magnitude, not a value.
- ⛔ **A SHAPE re-specification is NOT tested and remains OPEN.** This row perturbed the reference's *level* by a
  constant. A reference that changes *shape* — tracking the shocked path's own terminal rather than the no-shock
  path — is a different object, and nothing here bounds it.
- Only `eps_c` and `eps_s`. `eps_pQ_nm` (the one passing MCE arm) has **no `ARM` line in the class table** and was
  reported and skipped, never guessed.

## 6. ⚠ FOUR FAILED PASSES, ALL MINE, AND THE DIAGNOSTIC LESSON

Pass 1 `Index exceeds array bounds` (empty regexp indexed as `t{1}` on `eps_pQ_nm`); passes 2–3 `Unrecognized field
name "uref"` (`pf_exhibit_setup` never sets it — `pf_solve_twin` computes it lazily into its own copy); pass 4
diverged (offset 100× too large). ⚠⚠ **In every case MATLAB `-batch` then crashed INSIDE `mnPrintErrorMessage`
while printing the error, so the dump's stack read as a `_pthread_tsd_cleanup` teardown fault — and I twice
diagnosed "machine pressure", once quoting a swap figure, when the MATLAB error was eight lines above the stack
trace.** ⭐ **READ WHAT THE RUN PRINTED BEFORE READING THE CRASH DUMP.** Both bugs are now guarded: `UREF0` is
computed and asserted **before any solve is spent**, and an arm the class table does not carry is reported and
skipped rather than indexed.
