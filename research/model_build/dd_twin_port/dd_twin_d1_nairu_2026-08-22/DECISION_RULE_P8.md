# DECISION RULE P8 — PASS 8: is the fixed point's `relres` a TRUNCATION statistic?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 009b4b95 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-109 clause 5, pre-registered in `FINDINGS_P67.md` §"PASS 8" and carried into
`research/sessions_archive/NEXT_SESSION_dd_twin_pf_truncation.md` §2. Probe: **a successor**,
`dd_twin/probes/pf_horizon_probe.m` — `pf_fixedpoint_probe.m` is NOT extended in place, because its
report is §1.-109's tracked record and re-running it would overwrite the evidence for a closed pass
(the §1.-107 "pinning is not a one-time act" class, applied to a *report* rather than an option).
**Report-only; `res_carry` default stays `'none'`; no battery re-run; nothing shipped.**

## What PASS 6 and PASS 7 settled, and what they left open

Two of my own hypotheses died with their thresholds: the **normalisation artefact** (P-R4, scale
falls 1.91× while `|R|` rises 5.5e4×) and **D3, the nominal unit root** (P-S1, `hosts_real` reads
2.204e-10, *worse*, with 39 equation-periods over the wall against 0). What survives is `[stated]`
from the top-5 tables: the degradation is **localised in the wage–price block at the terminal
boundary**, a monotone ramp into Q400 of 400 under both carries against a control scattered at
1e-16.

The open question is **how far back that ramp reaches**, and it is decision-relevant in a way the
summary `relres` cannot be: if the interior is clean, `relres` is a **truncation** statistic and the
object is the terminal condition's consistency with a permanent forcing; if the interior is
contaminated, the object is the propagation channel instead.

## The measurement

At the fixed point (`pf_solve_fp`, **`termPE` in the loop**, 2T = 400), for each of `none`,
`hosts`/12, `hosts_real`/12, re-derive the residual field the way `pf_resid_twin` does and reduce it
to a **worst-per-quarter profile** `q(t) = max_e |R(e,t)| / S(e,t)`, then report:

| statistic | window |
|---|---|
| `WHOLE` | Q1…Q400 — must reproduce PASS 6/7's `relres` |
| `INT` | **interior**, Q1…Q380 (= Q1…T−20) |
| `TERM` | **terminal band**, Q381…Q400 (= T−19…T) |
| `LEGC` | Q1…Q100 — the window LEG C actually reports |
| `XC1` | **crossover** against `CLEAN1` = the control's whole-field worst |
| `XC10` | **crossover** against `CLEAN10` = 10 × `CLEAN1` |

**Crossover is defined as a contiguous terminal run**, not a first-exceedance:
`XC = min{ t : q(s) > CLEAN for every s in t…400 }`, undefined if `q(400) ≤ CLEAN`. Reported
alongside it is `NOVER` = `#{t : q(t) > CLEAN}`. **`NOVER == 400 − XC + 1` is the contiguity test**
and it is what separates "one source at the boundary reaching back" from "degraded everywhere,
worst at the end". The full profile is printed on a coarse grid plus every quarter of the last 25,
so the reader sees where it turns up instead of trusting two summary numbers.

## Predictions — stated before the run, with numbers

**P-T0 — REPRODUCTION (the §1.-107 standing clause: a diagnostic must reproduce the failure before
it may explain it).** `WHOLE` reproduces PASS 6/7 within a factor of 2 in all three legs: `none`
6.621e-16, `hosts` 6.945e-11, `hosts_real` 2.204e-10. Without this nothing below is read.

**P-T1 — the ramp is geometric backward, at the rate PASS 6's own table already measured.** Under
`hosts` the top-5 rows run Q400 → Q397 at 6.945 / 6.658 / 6.383 / 6.120 e-11, successive ratios
**0.9587 / 0.9587 / 0.9588**. Prediction: the fitted backward decay rate over the terminal run lies
in **[0.950, 0.968]**.

**P-T2 — and therefore the crossover is DEEP, not shallow.** At r = 0.9587 the ramp falls from
6.945e-11 to the control's 6.621e-16 in ln(9.53e-6)/ln(0.9587) = **274 quarters**. Predictions:
* `XC1` under `hosts` lands in **Q100…Q155** (point prediction **Q126**);
* `XC10` lands in **Q155…Q210** (point prediction **Q180**);
* in particular `XC1 < 381` — the degradation is **not** confined to the terminal band.

**P-T3 — so the interior is NOT clean.** `INT` under `hosts` = the profile at Q380 =
6.945e-11 × 0.9587²⁰ = **2.99e-11**. Prediction: `INT` ∈ **[1e-11, 6e-11]**, hence ≥ 1e-12.
⚠ **This contradicts the driver's own leading reading** ("if the interior sits at 1e-15/1e-16 …
`relres` is a truncation statistic"). It is written down as the prediction anyway, because that is
what PASS 6's four measured points extrapolate to, and a pass that only pre-registers the
hypothesis it likes is not a test.

**P-T4 — but LEG C's own window IS clean, which makes §1.-108's 8× a DIFFERENT channel.** At
r = 0.9587 the ramp is at 6.945e-11 × 0.9587³⁰⁰ = 2.2e-16 by Q100, below the ambient floor.
Prediction: `LEGC` under `hosts` < **1e-14**. If it holds, §1.-108's LEG C degradation
(1.510e-03 → 1.240e-02) is **not** residual-field contamination inside LEG C's window — it
propagates through the terminal condition's **value** (`PESTAR`), which is a distinct object and a
distinct debt.

**P-T5 — the negative control shows no ramp.** Under `none`, `q(400) ≤ CLEAN10`, so `XC10` is
**undefined** and the terminal run has length **0**. The control's field must stay scattered
(PASS 6 measured Q400/248/330/67/299), and if it shows a terminal run of its own the instrument is
measuring the harness, not the convention.

## The rule — clauses on `INT`, and the list is exhaustive

1. **`INT` < 1e-14** → **TRUNCATION.** The fixed point's `relres` is a truncation statistic; the
   solve is accurate over everything anyone reports, and the object becomes the terminal condition's
   consistency with a permanent forcing. **P-T3 refuted.** The named remedy "a longer horizon with
   the same report window" is then the live one — and it is **not built in this pass**.
2. **1e-14 ≤ `INT` < 1e-12** → **ATTENUATING.** The terminal error reaches the interior but dies
   before it matters. `XC1`/`XC10` are the finding; the same remedy is live and the probe's fitted
   rate says how much longer the horizon must be. No ship verdict.
3. **`INT` ≥ 1e-12 AND contiguous** (`NOVER == 400 − XC1 + 1` at `CLEAN1`) → **BACKWARD PROPAGATION
   FROM THE BOUNDARY.** One source at T, reaching `XC1`. §1.-109's localisation stands; "truncation
   statistic" does not. The horizon remedy is still live but must clear `XC1`, not the report window.
4. **`INT` ≥ 1e-12 AND NOT contiguous** → **GLOBAL.** §1.-109's "localised at the terminal boundary"
   reading is then incomplete — the ramp is real but it is not the whole field — and the object is
   not the terminal condition. Record the refutation; the horizon remedy is dead.
5. **P-T0 fails in any leg** → **VOID.** Nothing is concluded, and the discrepancy with §1.-109 is
   itself the finding.

⚠ **No clause ships anything, and no clause re-scopes WALL T7.** The coupled ruling reserved by
`DECISION_RULE_H.md` clause 1 stays with the principal (driver §3). This pass can only change *what
the PF blocker is*, never *what is adopted*.

## Hard rules carried in

Production untouched and authoritative. `res_carry` default `'none'`. `pf_resid_twin` not touched —
this probe re-derives the field by the same rule and cross-checks its `WHOLE` against
`pf_solve_fp`'s own `d.relres`, which is the guard that the re-derivation is faithful. No battery
re-run, no default flipped, nothing committed. **A prediction here that turns out wrong is recorded
in the SUCCESSOR rule, never edited in this file.**
