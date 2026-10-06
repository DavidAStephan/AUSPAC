# DECISION RULE — step (ii) step 2: the I/K closure, measured not written (BEFORE the run)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c (WORKING TREE DIRTY — §1.-81..§1.-84 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

The prompt's step 2: the I/K closure (§1.-77's named debt), production's form at
`au_pac.mod:2364` — `dln_k = (1−δ−g/100)·dln_k(-1) + (δ+g/100)·(dln_i − g_i)` — "its
`g` exists now", with the warning: **do not replace the twin's EXACT PIM identities
with production's log-linearised form without measuring what that changes.**

## The hypothesis, stated so it can fail

Production's `:2364` is the log-linearisation of a PIM around a BGP. The twin carries
the EXACT PIM (`AU_KB`/`AU_KH` accumulation identities, §1.-76). An exact PIM fed by
an investment flow that grows at a settled rate g **self-closes**: K → I/(g_lvl + δ)
asymptotically, so I/K → g_lvl + δ with no extra equation. What the twin lacked was
never the closure equation — it was the settled g, which step 1 just supplied.
**Prediction: under the shipped (bgp,bgp) trend-ON baseline the exact-PIM ratios
settle at δ + g_lvl, and the closure debt is paid by MEASUREMENT, with production's
log-linearised form NOT ported** (porting it would replace an exact identity with its
own approximation — §1.-77's half-port lesson pointed the other way).

## The measurements (probe `probes/ik_closure_probe.m`, trend-ON shipped defaults)

g_lvl = exp(g*) − 1 read off the projection's own AU_ELS_L increment (never typed);
δ_k, δ_h READ from the compiled model via `pval` (`au_delta_k`/`au_delta_h` — the
probe reads whatever the params are named, asserting they exist).

* **P-2a (business)**: late-window (IB_M+IB_NM)/KB within ±10% of δ_k + g_lvl.
* **P-2b (dwelling)**: late-window IH/KH within ±10% of δ_h + g_lvl.
* **P-2c (settledness)**: each ratio's movement over the last 100q < ¼ of its first
  100q (the bgp_probe STAGE 3 device, reused verbatim).
* **Control (can visibly fail)**: the same ratios on the trend-OFF baseline must
  settle at ≈ δ alone (g ≈ 0 there, §1.-82 measured both settling at δ) — the probe
  re-derives that and it must hold, or the probe's own arithmetic is suspect.

## The verdict rule

* All of P-2a/b/c hold → **the I/K closure is CLOSED BY MEASUREMENT**: the exact PIM
  + the common trend ARE production's closure, `:2364` is not ported, and the §1.-77
  debt is recorded paid. No code change at all.
* P-2c holds but a level misses its ±10% band → the ratio settles somewhere OTHER
  than δ + g_lvl: attribute (the candidate is a block-internal constant drifting the
  investment flow off g*), do NOT port `:2364` as a patch.
* P-2c fails → the ratio has not settled by Q400: report the trajectory, no verdict,
  no port.

## NOT in scope

No model equation moves this step under any branch. `T_valid` re-partition is step 3;
PF probes step 4.
