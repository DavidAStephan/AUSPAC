# PRE-REGISTERED DECISION RULE — what ends `T_valid`, and is the I/K closure the right first fix?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

**Written before `bgp_probe` was run.** Same discipline as
`research/model_build/dd_twin_port/dd_twin_pf_terminal_2026-08-21/DECISION_RULE.md`: a test whose interpretation is chosen
after the result is not a test. Not edited after the run; the outcome goes in `FINDINGS.md`.

## Why this is the question

§1.-81 measured that the twin's PAC targets have **no asymptotic drift** (mean ΔTARGET over four
disjoint 20-quarter windows, spread/|mean| up to 2.82), so no constant terminal condition is
correct and the forward regime cannot be made horizon-independent. That promoted ITEM 3 — extend
`T_valid` / give the twin a balanced growth path — from *one of two ways out* to **the only way
out**. §1.-77 named the **I/K stock–flow closure** as its first step.

⚠ **"It is the named debt" is not evidence that it is the binding one.** §1.-77 named it after
measuring that porting production's capital-inclusive investment driver without it made IB/Y reach
13× by Q520 — a *half-port* diagnosis, on a configuration the twin does not currently ship. The
twin today uses the exogenous labour trend instead. So whether the I/K loop is what ends `T_valid`
**on the shipped configuration** is untested, and this rule is written so the measurement can
**rule the closure out**.

## The mechanism that has to be explained

`AU_YER` is a genuine adding-up identity (`consumption_joint.mod:666`):
`AU_YER = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_X − AU_M + AU_G + AU_REST_DEM`, with
`AU_REST_DEM` **exogenous and held at its terminal value** by `twin_baseline`. Each behavioural
component drifts at its own estimated rate. **Nothing in the twin forces a common growth rate**,
which production supplies as a declared `g_y` that every trend keys off (`au_pac.mod:2364` writes
the capital closure around exactly that: `dln_k = (1−δ−g_y/100)·dln_k(-1) + (δ+g_y/100)·(dln_ib −
g_ib)`, i.e. **BGP I/K = g+δ imposed**). So the measurement to make is the **growth differential of
each component against GDP**, on the shipped no-shock baseline.

## Candidates and their pre-registered signatures

| # | candidate | signature | if it fires |
|---|---|---|---|
| **A** | **The I/K loop.** Investment drives capital; nothing ties capital back to the flow, so I/K drifts and investment compounds away from GDP | the largest \|growth differential vs GDP\| is `AU_IB_NM` and/or `AU_IH`, **and** the I/K ratio fails to settle | §1.-77's named debt is confirmed binding. Build the closure |
| **B** | **Imports.** §1.-77 measured M at 13× GDP by Q520 | the largest differential is `AU_M`, and M/Y is the first share to leave the band | **the I/K closure is NOT the first fix.** The import block is |
| **C** | **Mining.** §1.-72 measured the mining share 0.028 → 0.309 at Q240; §1.-81 measured its target drift constant to **0.00** across four windows — a *fixed* drift differing from GDP's is exactly this failure mode | the largest differential is `AU_IB_M` | **the I/K closure is NOT the first fix.** The mining target's drift is |
| **D** | **No single block — the twin has no common `g_y`.** Every block drifts at its own estimated rate against a fixed remainder | the top three differentials are within a factor of 2 of each other, and of both signs | **do not start a single-block fix.** Scope the common-trend job, which is bigger than the closure and is what "give the twin a BGP" actually means |

## The reading, committed in advance

* The largest \|growth differential vs GDP\| over the last 40 solvable quarters **names the binding
  block**.
* **A fires only if the named block is `AU_IB_NM` or `AU_IH` AND the I/K ratio fails to settle.**
  Both halves are required: an investment share that drifts while I/K is stable is not a
  stock–flow problem, it is a target-drift problem, and the closure would not touch it.
* If **B** or **C** fires, I say the I/K closure is not the first fix and do not build it merely
  because it is the named debt.
* If **D** fires, no single-block fix is started this session; the common-trend job is scoped
  instead. ⚠ This is the outcome that would cost the most and it is written down first precisely
  so it cannot be avoided by picking a block after the fact.
* ⚠ **A differential is only meaningful if it is stable.** Early-window and late-window growth are
  both reported, so an *accelerating* differential — §1.-81 measured exactly that on the nominal
  side, `AU_PQ` 2.27 → 4.11 %/q — is visible and is not read as a constant. An accelerating
  differential is a stronger finding than a constant one and reclassifies its block toward D.

## Negative control

`AU_REST_DEM` is exogenous and held constant by `twin_baseline`, so its log-growth must come out
**exactly 0** and its differential against GDP exactly **−(GDP growth)**. If it does not, the
measurement is wrong and nothing else in the report may be read. This control can be seen failing
and is not a formality: it tests the share arithmetic, the window slicing and the baseline
extraction in one number.

## What this probe may NOT do

It measures the shipped no-shock baseline and nothing else. It changes no equation, walls nothing,
and produces no parity evidence. R6 stands. Production stays untouched.
