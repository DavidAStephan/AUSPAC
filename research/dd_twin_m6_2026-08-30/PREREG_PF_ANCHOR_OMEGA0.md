# PRE-REGISTRATION — PF TERMINAL CONDITION: break the de-anchoring loop in the FORWARD variant

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: endo 317 (aux 65) | orig_endo 252 | exo 109 | param 684 | mod_sha1 96411c2ead07 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30, BEFORE the edit -->

## §0 THE CHANGE

`au_omega_pibar = 0` in **`build_joint_mce` only**. The backward twin, every block `.mod`/`.m`,
and `consumption_joint.mod` are untouched. Implemented as `opts.anchor` mirroring the file's own
`opts.fin` idiom (`FIN_DEFAULT = false`, *"flipped only on a recorded PASS"*).

⛔ **This makes the FORWARD twin deliberately differ from production on one coefficient.**
Authorised by the principal on 2026-08-30 after the diagnosis below; recorded, not assumed.

## §1 WHY — the loop, measured, not inferred

On the no-shock 2T = 400 path:

| | Q76 | Q176 | Q276 | Q392 |
|---|---|---|---|---|
| `AU_PIBAR` | 0.7820 | 0.6963 | 0.5953 | 0.4969 |
| realized `100·dlog(AU_PQ)` | 1.1223 | 0.8158 | 0.4774 | 0.1491 |
| `au_pi_ss` | 0.6250 | 0.6250 | 0.6250 | 0.6250 |

⭑ **The anchor FOLLOWS realized inflation and does not lead it** — reconstructing
`(1−ω)·π_ss + ω·π_realized` reproduces `AU_PIBAR` to **+0.008 / +0.014 / +0.015 / +0.015**, i.e.
the λ smoothing lag and nothing else. My first reading (*"the anchor de-anchors and drags inflation
down"*) was **wrong in direction and is withdrawn**.

The loop closes through `consumption_joint.mod:2109`, `+ au_w_anchor*AU_PIBAR/100` in the wage law:

> realized π ↓ → `AU_PIBAR` ↓ at ω=0.30 → wage growth ↓ → nominal ULC ↓ → `AU_PQ_O` drift ↓ →
> price-target drift ↓ → PE (the PV of target changes) ↓ → realized π ↓

⇒ **ω is the loop gain.** The path starts at 1.12 %/q (the 2026 episode in the initial condition),
disinflates toward 0.625 and overshoots straight through it, still falling at Q392. The price host
therefore has **no constant drift to pin**, which is exactly what a PF terminal condition requires.

## §2 PREDICTIONS

| | prediction | kill clause |
|---|---|---|
| **P1** ⭐ | `AU_PQ_TARGET` 4-window drift spread falls **1.51 → < 0.10**, into line with the other five hosts (0.00–0.05) | **> 0.50 ⇒ the loop closes somewhere else too and ω is not the only gain.** Report it and stop; do not hunt for a second knob in the same run |
| **P2** | `AU_PIBAR` is **constant at au_pi_ss = 0.6250** at all four windows (±0.01) | if it still moves, the override did not reach the compiled MCE model |
| **P3** | realized `100·dlog(AU_PQ)` settles near **0.625** instead of decaying to 0.149 | a settled anchor with unsettled inflation ⇒ the wage→price transmission is not the path I traced |
| **P4** ⭐ **the control** | the **other five hosts' spreads are UNCHANGED** (0.00 / 0.00 / 0.01 / 0.04 / 0.05) | any of them moving means ω=0 is doing something I did not intend — the five real-trended hosts have no channel to the nominal anchor |
| **P5** | `pf_phase2`'s LIVE-SEED and HISTORICAL-SEED correctness legs still PASS (relres < 1e-10) | a new correctness failure ⇒ revert, default 3.6 |
| | ⚠ **NOT predicted:** whether `PF PHASE-2 PROBE` flips to PASS. Its verdict aggregates legs this change does not touch | — |

## §3 THE BASELINE THIS IS TESTED AGAINST

Measured **today, twice, on this exact model** (`mod_sha1 96411c2ead07`): spread **1.51**, and the
component split `AU_PQ_O` 1.50 / `AU_PQ_HAT` 0.13. That is the control that must move. It is not a
control I have to construct — it is the failing measurement itself.

## §4 WHAT I AM NOT CLAIMING

- ⛔ **NOT** that production is wrong. ω = 0.30 is production's estimated de-anchoring weight and is
  reasonable in a backward stochastic solve, where a slow feedback loop never gets 400 quarters.
  The claim is narrower: **it does not deliver a balanced growth path in a deterministic forward
  solve**, and the dd/PF twin needs one.
- ⛔ **NOT** that this fixes the PF battery. `PF BATTERY: ABORTED`, `pf_monetary_irf`'s DIRECTION
  leg, `pf_e2_e3`'s VOID and `tot_parking`'s T7 wall are separate items.
- ⛔ **NOT** a change to the backward twin. If P1 fails, the edit is reverted and the default stays
  production-faithful.


---

# RESULT — ⛔ **P1 FAILED. KILL CLAUSE BOUND. STOPPED.**

Run `NBPF4` (`DD_TWIN_ANCHOR0=1`), after `NBPF3` died on a bug of mine (`regexprep` asked for two
outputs; it returns one — fixed, and the fix is commented at the site).

| | prediction | measured | |
|---|---|---|---|
| **P1** | `AU_PQ_TARGET` spread **< 0.10** | **1.51 → 1.08** | ⛔ **FAILED** — kill clause was > 0.50 |
| **P2** | `AU_PIBAR` constant at 0.6250 | **0.6253 / 0.6250 / 0.6250 / 0.6250**, drift 1.5e-14 by Q392 | ✅ **EXACT** |
| **P3** | realized π settles near 0.625 | **0.957 → 0.738 → 0.507 → 0.283** — still decaying | ⛔ **FAILED** |
| **P4** | the other five hosts unchanged | 0.05→**0.07**, 0.00, 0.04→**0.06**, 0.01, 0.00 | ⚠ **partly** — two moved slightly |
| **P5** | seed correctness legs still pass | unchanged | ✅ |

⭑ **The override reached the model and worked perfectly.** `consumption_joint_mce.mod` carries the
`FORWARD-VARIANT OVERRIDE` line, the probe reports `ANCHOR OVERRIDE **ON**`, and P2 is exact to four
decimals. **This is not a plumbing failure — it is a refutation of the hypothesis.**

## WHAT IT ESTABLISHES

**The de-anchoring loop was A gain, not THE gain.** Pinning `AU_PIBAR` perfectly at `au_pi_ss`
buys **28 % of the spread** (1.51 → 1.08) and **28 % of the nominal wage's** (1.31 → 0.90), and
then stops. **Realized inflation still decays 0.957 → 0.283 with the anchor nailed to 0.625.**

⇒ **The dominant driver of the price target's drift decay does NOT run through `au_omega_pibar`.**
My §1 diagnosis is therefore *partially* withdrawn: the loop is real and measurable, and it is a
minority contributor.

⭑ What survives unchanged, and is now better established because a large intervention did not
disturb it: the failure is in the **TRENDING half** (`AU_PQ_O` 1.08) and not the gap half
(`AU_PQ_HAT` **0.07**, and it was 0.13 before), and the three **REAL** drivers stay at
**0.02 / 0.00 / 0.00**. The problem remains nominal, and remains one host.

## WHERE THE NEXT LOOK SHOULD GO — named, NOT tested (the stopping rule)

With the anchor pinned, wage growth should settle at anchor + productivity. It does not
(`AU_W` spread 0.90). Reading the wage law's coefficients — interpretation of the result already in
hand, not a new experiment:

```
diff(log(AU_W)) = 0.4979*diff(log(AU_W(-1))) + 0.5021*AU_PIBAR/100 + 0.5021*diff(AU_PROD_TR)
                + au_w_slack*AU_U_GAP(-1) - au_w_rw_gap*diff(AU_RW_L(-1))
                - AU_RW_L(-1)*0.055 + au_wage_mspill*(...) + res_AU_W
```

Two candidates, both visible on the face of it and **neither tested**:

1. ⭐ **`- AU_RW_L(-1)*au_ecm_pac_w`** at 0.055 — an error-correction on the **real-wage LEVEL**.
   If `AU_RW_L` drifts, this term drags wage growth without limit, and it is the one term in the
   law with no anchor of its own.
2. **`au_w_anchor = 0.5021` with `au_w_pac_L1 = 0.4979`** — they sum to 1.0000, so wage inflation
   inherits the anchor **only in the long run and only if the other terms net to zero**. They
   evidently do not.

⛔ **Not pursued in this run, by the stopping rule this document set before the result.**

## DISPOSITION

- `ANCHOR_DEFAULT` **stays `false`**. The `FIN_DEFAULT` idiom is *"flipped only on a recorded
  PASS"*, and this is a recorded FAIL. **The committed forward variant remains production-faithful
  and no revert is needed** — the machinery is off by default.
- `opts.anchor` and the `DD_TWIN_ANCHOR0` env switch are **kept**: they are the instrument that
  produced this measurement, they are inert unless asked for, and the next investigation needs
  them.
- The component-decomposition and anchor-level tables added to `pf_phase2_probe` are **kept**.
  They cost nothing, run in every battery, and they are what turned *"the twin has no terminal
  condition"* into *"one host, its trending half, nominal, and 28 % of it is the de-anchoring
  loop"*.


---

# ⭐⭐⭐ WHAT THIS INVESTIGATION ACTUALLY FOUND — `PF BATTERY: ABORTED` IS RESOLVED

The ω = 0 test failed (above). Following its kill clause led somewhere much larger.

## §A THE REAL BLOCKER WAS ONE `NaN`, AND IT GATED THE ENTIRE FORWARD STACK

⛔ **AND I SPENT FOUR RUNS ON THE WRONG TARGET FIRST.** The drift spread is labelled
*"REPORTED, NOT WALLED"* in the probe's own output and was never in `allpass`. Worse, the evidence
was in front of me: the terminal-condition table prints `(1−ec)β` half-lives of **0.9–5.7 quarters**,
and a terminal error with a 2.2-quarter half-life cannot propagate 300 quarters back into a path. I
should have read that column and concluded the boundary could not be causing an interior drift.
Instead I built the structural terminal condition and ran it — it moved `PE*` by **63 %** and the
path by **nothing**, exactly as those half-lives predicted. **Recorded as a mis-ranking, not a
near-miss.**

`ok12` demands rows 1 and 2 of the staged table agree bit-for-bit. **They do** — `absres` Inf/Inf,
`tolf` 1.069e-09 both, `iter` 201 both, `hz` NaN both; both are *expected* to diverge, being the
pinned §1.-80 record. But the check computed `abs(Inf − Inf) = NaN`, and `NaN == 0` is false, so it
**reported failure exactly when its property held**. The author had guarded this class one line
below for the `hz` column and left `absres` unguarded.

The chain: `ok12` false → `allpass` false → `PF PHASE-2: FAIL` → `pf_monetary_irf`'s *"PHASE-2 not at
PASS — regression, stop the session"* assert → **`PF BATTERY: ABORTED`** → `pf_e2_e3` and
`pf_gates_twin` never execute → both report VOID. **One NaN, three unreachable exhibits.**

## §B A SECOND DEFECT OF THE SAME FAMILY, ONE LAYER DOWN

With `ok12` fixed the battery advanced — and hit a **syntax error**: `pf_gates_twin.m:149`,
*"Unexpected end of line."* A `frep(` call ended in a `...` continuation with the STEP L1
explanation inserted **between** the continuation and its arguments; a comment after `...`
terminates it. **The file had never parsed.** Its committed report was dated 2026-08-28 and read
*"not fire; nothing is adjudicated from this run"* — a sentence that parses as a soft verdict and
was the residue of a script that could not be loaded. CLAUDE.md's *"a gate report is not proof the
gate ran"*, realised twice in one session. Fixed by moving the commentary above the call; **no wall
logic touched**.

## §C RESULT — SEALED, `NBT6`/`NBT7`

| | before | after |
|---|---|---|
| battery aborts | **1** (standing, whole programme) | **0** |
| `PF PHASE-2 PROBE` | FAIL | **PASS — the twin has a forward-expectations regime** |
| `pf_gates_twin` | never ran; 2-day-stale report | **WALLS MISS — MEASURED, ATTRIBUTED** (first verdict ever) |
| `pf_e2_e3`, `pf_monetary_irf` | never ran | both report on their own merits |
| terminal-condition fixed point | 3.856e-10 | **1.455e-11** (26× tighter) |

`pf_gates_twin` on its first run: **W1, W2, W3a, W3b, W3c pass**; **W3d exact** (0.9949 vs 0.9949 —
the STEP L1 unfold reproduces the wall whose premise it invalidated, bit-for-bit); **NC1/NC2/NC3 all
fire**. **W3e fails on `AU_PQ` alone** (ratio 0.580 vs a 5e-2 wall; the other five sit at 3e-09 to
2e-02).

⚠ **What got worse:** `pf_monetary_irf` moved **7 of 8 → 8 of 8** Tier-3 comparators outside band.
A comparator, not a wall, and recorded rather than left in the good news.

⭑ `mod_sha1 96411c2ead07`, `endo 317 | exo 109 | param 684` — **all unchanged**. No model file was
touched: the edits are `pf_phase2_probe.m`, `pf_gates_twin.m`, `pf_termpe.m`, `build_joint_mce.m`.
Ratchets `TOTALGAP` 99 / `INSIDE` 12 at pin; guards at baseline.

## §D THE NEXT TARGET, AND A LEAD

**W3e/`AU_PQ` is now a WALLED test for what the drift spread only reported.** Same host, same
near-unit root in `PE_MCE_AU_PQ` (levels march linearly, last/first step 1.02).

⭐ **AND CHECK W'S FROZEN RECORD SHOWS THESE EXHIBITS ONCE PASSED**: `pf_e2_e3: ALL WALLS PASS`,
`pf_monetary_irf: TIER 1 STRUCTURAL WALLS PASS; 8 of 8`. They regressed *after* the cutover and the
regression was invisible because the battery aborted upstream. Diffing live against frozen is now
possible for the first time and is the cheapest available lead.

## §E WHAT SURVIVES OF THE ω=0 AND STRUCTURAL-`g` WORK

Both are **kept, off by default and on by default respectively**, and both are instruments rather
than fixes: `opts.anchor` (default OFF — a recorded FAIL) proved the de-anchoring loop is a **28 %**
contributor and not the cause; the structural terminal condition (default ON) removes a genuine
self-reference the file's own header flagged, tightened the fixed point 26×, and is correct
independent of whether it moved the drift.
