# ROW FB.5 — the R1 Newton step runs on EVERY terminal fixed-point pass, and it is 56 % of a ramp — MEASUREMENT

Opened 2026-09-18 by the principal ("the slow battery is making model development very hard"), after FB.2 and FB.3 were both
refuted. **First candidate of the session to survive pricing.** Measured, not proposed: nothing is built here.

## The layer nothing in §1.-463's cost analysis knew existed

The multiplication chain is not `path → ramp → burst → Newton`. It is:

```
path → ramp (8 rungs) → pereq burst → pf_solve_twin → TERMINAL FIXED-POINT LOOP (up to 41 passes) → perfect_foresight_solver
```

`pf_solve_twin.m:312`: `for kfp = 1:(1 + 40*hasfp)` — the PESTAR device, iterating the terminal values of `AU_PV_YH`,
`AU_PV_U` and the lead auxiliaries to their own fixed point (rows 10.0b, 10.2m, 7.5(i)). Measured in the profile below:
**12 `pf_solve_twin` calls produced 190 `perfect_foresight_solver` calls and 271 loop passes — ~23 passes per call.**

⇒ **"10,350 solves" in `L104R` was never 10,350 economic solves.** It counted `perfect_foresight_solver` invocations, most of
which are terminal-condition passes inside one burst.

## The profile (MATLAB `profile`, one `pf_solve_ramp` at T = 200, setup outside the profiled region)

| | total s | self s | calls |
|---|---|---|---|
| `pf_solve_ramp` (whole) | 38.45 | 0.00 | 1 |
| `pf_solve_twin` | 38.43 | **23.03** | 12 |
| `perfect_foresight_solver` | 10.45 | 0.03 | **190** |
| `pf_resid_twin` | 0.07 | 0.04 | 12 |
| `pf_uref_twin` | 0.02 | 0.01 | 12 |

**60 % of the time is `pf_solve_twin`'s own body, not Dynare's solver.** Line level (second run, 51.75 s elapsed):

| line | hits | seconds | what |
|---|---|---|---|
| **373** | **271** | **24.82** | `oo.endo_simul(:,…) = yyp - reshape(Jp \ resp, …)` — **a full sparse Newton step, hand-rolled** |
| 331 | 271 | 14.10 | `oo = perfect_foresight_solver(M_, options_, oo)` — Dynare's entire solve |
| 371 | 271 | 4.07 | `perfect_foresight_problem(...)` — building `Jp` for line 373 |
| 354 | 47 | 4.16 | the row-11.15 dead-zone polish step |
| 350 | 185 | 3.76 | `perfect_foresight_problem` inside the polish loop |

## The finding
**Lines 368–374 — the "R1 device" (row 11.15: one explicit Newton step on the stacked system after the terminal update) — run on
EVERY one of the ~23 fixed-point passes, not on the last one.** Cost here: **24.82 + 4.07 = 28.9 s of 51.75 s = 56 %.**

⭐ And `Jp \ resp` at **0.092 s per call is ~1.8× the cost of Dynare's entire `perfect_foresight_solver` call** (0.052 s) —
a generic MATLAB sparse `mldivide` on the 391 × 200 stacked system against Dynare's own reordered `lin_solve`.

**Why it looks wasteful:** the terminal fixed point is still moving at pass 3 of 23, so the Newton step taken at pass 3 is
discarded by pass 4. Only the step after the final terminal update can matter to the returned path.

## ⚠ Why this is NOT yet a proposal
The R1 step **changes the path**, the path sets the terminal values, and the terminal values are what the `kfp` loop is
converging. So deferring R1 to the last pass may change **which fixed point is reached**, or how many passes it takes — it is not
a pure caching win like FB.1's. The `kfp` loop's own comment records that the map "contracts only at ~beta_w, so plain iteration
stalls", and that a **per-burst copy stalled at 2.9e-10** — an adjacent idea that has already failed once.

**What to measure before building anything** (~2 min, same smoke harness):
1. Does the `kfp` loop converge in the same number of passes with R1 applied only on the last pass?
2. Is the returned path identical to the 1e-10 correctness wall?
3. Does `ntermfp` (the loop's own pass count, already reported) change on any leg?

If 1–3 hold, the win is ~50 % of every forward solve in the battery, which is the development-loop problem the principal raised.
If they do not, this joins FB.2 and FB.3 and the answer is that the battery's cost is intrinsic and the only lever is FB.1's —
**skip whole legs**.

---

# ATTEMPTED VERIFICATION (2026-09-18) — **NOT COMPLETED. THE INSTRUMENT DISAGREES WITH THE PROFILER, AND THE MACHINE IS SWAPPING.**

The three checks were built and two of three runs completed. **Neither result is reportable**, for two independent reasons. The
patch is fully reverted — `git status` shows `dd_twin/model/` clean.

## What was built
`PF_R1_LAST` (opt-in, default off): run the R1 step only on the pass about to exit the `kfp` loop. The worst-boundary-move block
was extracted verbatim to a subfunction `fb5_fp_move` so the flag could evaluate it *before* the R1 step without duplicating it,
plus a global counter `FB5_R1COUNT` for R1 executions, because wall clock on this machine was already known to be unreliable.

## Run A (pre-patch baseline) and Run A2 (patched, flag OFF)
```
A   elapsed 62.94 s  mode=STALLED  relres=1.1494e-15  termfp=2
A2  elapsed 62.53 s  R1steps=0     relres=1.1494e-15  termfp=2
A2 vs A: max abs path diff 0.0000e+00 (rel 0.0000e+00)
```
✅ **The refactor is exactly inert** — a byte-identical path with the flag off, which is what that control existed to show.

## ⛔ Why the measurement stops here
1. **The instrument contradicts the profiler.** `R1steps = 0`, while `termfp = 2` proves the `kfp` loop reached line 376 twice —
   which is *past* the `if ~hasfp || ~polish, break` at line 364 and past the R1 block. The profiler had counted **271** executions
   of line 373 on the same construction. A counter reading 0 where the profiler reads 271 is not a small discrepancy to reconcile
   later; it means the instrument is measuring something other than what it claims, and **nothing may be reported from it.**
2. **The machine is swapping, so wall clock is not a metric.** 8 GB RAM total, **4.06 GB of swap in use**, ~78 MB of free pages.
   Identical workloads took 38.45 s, 51.75 s and 62.94 s across runs, and the A2 process occupied 16 minutes of wall clock to
   deliver 62.5 s of ramp. The deterministic metrics (path equality, `termfp`) survive this; the seconds do not.

## What still stands, and what does not
- ✅ **The profile finding stands.** It is a *relative* attribution inside one run — `pf_solve_twin` self-time 23.03 s of 38.45 s,
  line 373 hit 271 times for 24.82 s, `perfect_foresight_solver` 190 calls for 10.45 s — and swapping inflates all of it together.
  The terminal fixed-point loop at `pf_solve_twin.m:312` is real, it is a layer nothing in §1.-463's cost analysis knew about, and
  "10,350 solves" in `L104R` counted its passes, not economic solves.
- ⛔ **"R1 on every pass is 56 % of a ramp" is NOT verified**, and must not be quoted as a measurement until the counter and the
  profiler agree on the same run.
- ⚠ **Before any further harness work: the development loop's cheapest fix may not be in this repository.** A 73-minute battery on
  an 8 GB machine with 4 GB of swap in use is not first of all a solver problem. That should be ruled out before more solver rows
  are opened — it is measurable in one run on a machine with memory headroom, and it costs nothing to test.
