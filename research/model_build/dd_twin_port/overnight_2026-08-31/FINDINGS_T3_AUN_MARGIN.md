# T3 — THE AU_N TERMINAL-PE MARGIN (0.622): RESOLVED COHERENT AT THE DESK; THE LEAD RETIRES

<!-- repo-head: cbad22d6 | twin mod_sha1 53eca10626e7 | written 2026-08-31 (overnight ladder
     T3, measurement-only; the §A delegation quoted in the driver). No model file moves. -->

**The question (the recorded lead, §1.-229(3)/§1.-230):** AU_N's `pf_termpe` gObs margin
has sat at 0.622 of the 0.45 wall through S2A/S10A/S12A — target drift 3.8120e-03 vs the
REAL-class rate 5.560e-03. Why does the employment target drift BELOW g_y*?

**The answer, exact and [stated] from code + on-record numbers — no solve needed:**

1. The target's law: `AU_N_TARGET = AU_N_O + AU_N_HAT·au_n_hat_w` (joint :2047);
   `AU_N_O = res + au_emp_tar_const + au_emp_scale·AU_NSTAR_L(−1)` (:2044) with
   `au_emp_scale = 1` IMPOSED (§1.-218 — the twin's only un-imposed long-run elasticity,
   fixed there); `AU_NSTAR_L = AU_NSUP_L + log(1 − AU_UBAR_EFF/100)` (:2338).
2. On the projection `AU_NSUP_L` extends at **g_LSUP** (nsup_mode 'bgp': "heads track
   hours — the SAME derived g_LSUP, never a typed number", twin_baseline.m; the BGP1
   heads=hours ruling) and `AU_UBAR_EFF` is flat ⇒ **the employment target drifts at
   g_LSUP — a HEADS-units rate.**
3. The classifier's REAL menu rate gR = drift(AU_ELS_L) = **g_LSUP + g_EFF** — an
   EFFICIENCY-units rate (ELS is efficiency-augmented labour). So the "shortfall" is
   exactly the productivity rate:
   **5.560e-03 − 3.812e-03 = 1.748e-03 ≈ g_EFF = 1.75e-03/q** (the RBA's imposed
   0.175 %/q, §1.-221) — matching to the third digit; and the printed margin reconstructs
   exactly: wall = 0.45·(gN−gR) = 0.45·6.25e-03 = 2.8125e-03; 1.748/2.8125 = **0.6215 =
   the printed 0.622**.

**Verdict (a) of the T3 spec — COHERENT, the margin is CORRECT:** employment SHOULD grow
slower than output by the productivity rate; a heads-units host measured against an
efficiency-units gR sits below it by exactly g_EFF, forever, by construction. This is the
ULC lead's FAMILY (a {gR, gN} menu without the host's own unit-class rate — AU_PQ wants
gN′ = π_ss alone, AU_N wants gR′ = gR − g_EFF) but, unlike AU_PQ's 0.683, it is HARMLESS
and STABLE: the margin is a constant of the imposed rates, not a path property, and
nothing gates. **The lead is RETIRED as a defect candidate.** The classifier-menu design
question (add per-class rates {heads, efficiency, ULC}) remains the single NOT-TAKEN
packet it already was (§1.-232: nothing gates; sealed machinery; re-opens only if a
battery gates on it) — this finding SHARPENS that packet's content (two of six hosts sit
on menu-class mismatches, both currently classified correctly anyway) without changing
its disposition.

**Residual check (the spec's ≤10 %):** |1.748e-03 − 1.750e-03| / 1.750e-03 = **0.1 %**.
Attribution closed. Predictions: the T3 spec named verdict (a) as "likely" — held.
