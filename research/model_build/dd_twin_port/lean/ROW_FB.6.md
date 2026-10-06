# ROW FB.6 — THE BATTERY IS SLOW BECAUSE THE MACHINE IS SWAPPING, AND THE REQUIREMENT IS 3.3 GB PER SOLVE — MEASURED

Opened 2026-09-18 after FB.2 and FB.3 were refuted and FB.5's verification could not be trusted. The question the principal asked
is feasibility: *can this be fixed on this computer?* **Measured answer: partly, and the limit is hardware, not code.**

## The measurement (`fb6_mem.m` + `memprobe.sh`, both in `research/model_build/programmes/dd_form_production_2026-09-16/FB2_smoke/`)

One `pf_solve_ramp` at T = 400, RSS and swap sampled every 2 s for the life of the process:

```
FB6 T=400 ramp=284.45 s mode=STALLED relres=1.239e-15 endo=435 periods=400 unknowns=174000
FB6MEM T=400 peak_matlab_rss_MB=3290 peak_swap_used_MB=5902
```

- **Peak MATLAB RSS: 3,290 MB for ONE ramp** of 174,000 unknowns (435 endo × 400 periods).
- **Peak swap: 5,902 MB** — macOS *grew the swap file* from 5,120 MB to 6,144 MB during the run.
- The ramp took **284 s at T = 400 against 62.5 s at T = 200** — 4.6× for 2× the horizon. Sparse-LU cost is superlinear in the
  horizon, but not 4.6×; the excess is paging.

## The machine
`hw.memsize` **8 GB**. Uptime at the time of measurement **9 days 21 h**, swap already **4.06 GB used before MATLAB started**,
free pages ~64 MB, load average 24.26. RSS by application: VS Code 771 MB, Chrome 590 MB, Claude desktop 321 MB, `claude` CLI
305 MB, Spotlight (`mdworker_shared` + `mds_stores`) 313 MB ≈ **2.3 GB of apps**, against ~2.0 GB wired by the kernel.

8,192 − 2,000 wired − 2,300 apps = **~3.9 GB for a process that peaks at 3.3 GB.** It fits only with nothing to spare, and the
measured swap growth says that in practice it did not fit.

⭐ **Spotlight indexes the battery's own output** — confirmed with `mdfind -onlyin`, which returns `dd_twin/L104R_classtab.log`
and `dd_twin/model/consumption_joint.log`. Every battery writes megabytes of `.log` and `.mat`, and `mdworker_shared` re-indexes
them, competing for memory and disk in exactly the window MATLAB needs both.

## What this settles
1. ⭐⭐⭐ **The dominant cost of the development loop is paging, not solver design.** Five hypotheses were tested against the solver
   this session (FB.2, FB.3, the maxit-200 nulls, `pf_uref_twin` caching, FB.5's R1 step); four were refuted and one was
   unverifiable — **on a machine that was in swap the whole time.** Every wall-clock attribution made before this row is suspect.
2. **It is partly fixable here.** Freeing ~1.5 GB (reboot, Spotlight exclusion, closing Chrome and the Claude desktop app) moves
   a 3.3 GB requirement from "swapping" to "fits". That is worth more than anything FB.2/FB.3/FB.5 offered.
3. ⚠ **But 8 GB is marginal for this model, and the trend is the wrong way.** The requirement scales with `endo × periods`;
   N-phase rows add endogenous variables, and the forward builds carry more than this probe's 435. **This is the first row in the
   programme whose honest recommendation is hardware.**
4. ⛔ **Do not open another solver-performance row before re-baselining on a machine with headroom.** The correct next measurement
   is one battery, unswapped, against `L104R`'s 73 minutes. Until that exists there is no trustworthy denominator.
