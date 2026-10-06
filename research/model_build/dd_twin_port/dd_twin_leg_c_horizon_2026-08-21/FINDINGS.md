# dd-twin §1.-85 — LEG C at a reachable horizon: the blip attributed, the horizon raised, `PF PHASE-2 PROBE: PASS`

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 20b4c6e6 (tree CLEAN at session start; §1.-81..84 committed at cdcb0908) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

Session prompt `research/sessions_archive/NEXT_SESSION_dd_twin_leg_c_horizon.md`; principal instruction
**"read and implement"** (the §1.-83/§1.-84 delegation continued). Decision rule
pre-registered beside this file (`DECISION_RULE.md`) before either run and not edited
after. Production untouched; R6 holds. Changed files this session:
`dd_twin/probes/pf_blip_probe.m` + `pf_blip_report.txt` (new),
`dd_twin/probes/pf_phase2_probe.m` + `pf_phase2_report.txt` (horizon raise). No model,
baseline, gate or parity artefact was touched, so the committed battery tokens stand
`[stated: the tree was clean at 20b4c6e6 and only the two probes changed]`.

---

## 1. The 80→100 blip is ATTRIBUTED — verdict M, the model's own mixed-sign mode superposition

`pf_blip_probe` (new; adds NO wall — token `PF BLIP PROBE: MEASURED — M`) reproduced the
shipped ladder **bit-for-bit** (steps 4.3406e-04 / 8.1529e-04, identical to §1.-84's
report) and confirmed both pre-registered arithmetic facts **signed**:

* **The worst-quarter error changes SIGN between rungs 60 and 80**: E60 = −4.501e-03,
  E80 = +1.643e-03 (every rung's argmax is Q40, so the maxima align and
  step(60→80) = |E60| + |E80| exactly — the published table implied this and the
  measurement confirms it).
* **The |error| decay STALLS at rung 100**: ratios 0.365 | **0.736** | 0.325. The step
  blip is exactly this stall — e(100) sits above the geometric line.

The two harness candidates are **acquitted by measurement**:

* **G (warm-start chain)**: the same rung (T = 100) solved cold vs warm-chained agrees to
  **3.553e-13 pp** against a 1e-6 signature. The converged path does not depend on the
  guess.
* **P (fixed terminal PE)**: the identical ladder under termPE = 0 (row-4 config)
  **reproduces the blip** (4.0110e-04 < 7.9586e-04). The terminal machinery is not the
  carrier. (This control visibly reaches the object under test: §1.-84's staged table
  already moved LEG C 7.980e-03 → 8.369e-03 on the same switch.)

**M fires**: the per-host PE truncation loadings carry **both signs** across hosts
(AU_PQ/AU_W/AU_G/AU_X/AU_IB_NM negative; AU_HH_COR/AU_M/AU_IH/AU_N positive; magnitudes
never compared across hosts, signs only). The consumption IRF's horizon error is a
superposition of the ten hosts' ((1−ec)β)^T modes, aₖ ∈ [0.85, 0.952], with mixed-sign
loadings — a sign crossing near T ≈ 70 and a decay stall near 100 are what such a mixture
does. That is consistent with the blip being identical at §1.-81 and §1.-84 under two
different baselines: **a property of the solves, not of the baseline, the guess, or the
terminal condition.**

## 2. The horizon raise: T = 80/160 → 200/400 — LEG C PASSES its ORIGINAL form

`pf_phase2_probe` changes (all pre-registered): T = 200, 2T = 400 (inside `T_valid` = 520
coarse trend-OFF, §1.-84(5); the fine-partition Q59 caveat is disclosed in-probe, not
adjudicated); the staged attribution **pinned at its historical 80/160** (it is the
§1.-80/§1.-84 record); PESTAR derived ONCE at 2T = 400 per its own stated doctrine; the
walled ladder untouched (rungs 40..160, criterion verbatim); a REPORT-ONLY continuation
to 400; the stale `T_valid = 168` comment corrected. Wall stays 1e-3.

**Results** (`pf_phase2_report.txt`, run stamp 2026-08-21 22:24:30):

* **LEG C, production's own G3 form, T = 200 vs 400 over the first 100 quarters:
  1.183e-04 against the 1e-3 wall — PASS with ~8× margin**, worst at the window edge
  Q100, profile growing smoothly from Q5 (5.1e-07) exactly as forward-sum truncation
  arithmetic says it should. Over the 40-quarter parity window: **3.540e-05** (report-only
  context). §1.-84(6)'s "the required horizon and the usable horizon are almost the same
  number" was a T = 80 fact and is now removed: the window edge keeps 100 quarters of
  horizon beyond it, covering the ~141-quarter AU_G sum inside T.
* **Token: `PF PHASE-2 PROBE: PASS` — the twin has a forward-expectations regime, for the
  first time.** LEG A unchanged; LEG B at 200 quarters converges in 5 iterations,
  relative residual 3.220e-14 (wall 1e-10), negative control fires at 6.301e-03.
* **Staged attribution rows 1–4 reproduce §1.-84 exactly** (same residuals, same LEG C
  column); row 5 moved 8.369e-03 → 8.137e-03 **solely** through PESTAR now being derived
  at 400 — the only permitted difference, disclosed in the report text.
* The PESTAR fixed point at 400 converges in 12 iterations, modulus ~0.56 unchanged.
  Trend-OFF the drifts keep decaying through the windows (worst spread 3.37), so PE* stays
  near-zero and small — §1.-84's dissolution re-confirmed at the longer reach.
* **The walled ladder still fails its criterion at the same 80→100 rung** (steps
  4.1433e-04 then 8.0365e-04 under the 400-derived PESTAR; ρ = 0.2900; okLAD false), as
  predicted. The wall was not widened; the pass comes through LEG C's own form, which is
  how the probe's verdict logic (okC OR okLAD) was always written.
* **The disclosure travels**: extrapolated residual beyond T = 160 is 1.201e-04 relative;
  the LEG C read itself is 1.183e-04 relative at 200/400. Every forward number quotes it.

## 3. The scored predictions — three landed, one FAILED and is recorded, not re-scored

| pre-registered prediction | measured | verdict |
|---|---|---|
| P1: LEG C (100q window) ≈ 4e-4, < 1e-3 | 1.183e-04 | **PASS** (better than point estimate, same arithmetic) |
| P2: 40q parity window ≲ 1e-4 | 3.540e-05 | **PASS** |
| P4: the 80→100 blip reproduces in the walled ladder | 4.1433e-04 < 8.0365e-04 | **PASS** (property of those solves) |
| P3: continuation steps monotone beyond the crossing, ratios 0.15..0.55/20q | **FAILED** — see below | **FAILED, recorded** |

**P3's failure, in full.** The report-only continuation shows a **second decay stall at
rung 180**: step(160→180) = 1.0205e-05, step(180→200) = 1.2321e-05 (ratio **1.207**),
with error-vs-400 ratios 0.654 then 0.361 — the same aligned-signs-plus-stall arithmetic
signature as rung 100, at magnitudes ~1e-5 pp, **well above** the ~1e-8 arithmetic-dust
floor the report stated in advance. Later wobbles (rungs 280–340, ratios up to 1.269) sit
AT that floor and are dust, disclosed as such. Per the pre-registered clause, the
**single-crossing reading is REFUTED**: the mixture does not produce one crossing and
then clean geometry — it stalls wherever adjacent mode pairs trade magnitude, and it did
so again at 180.

What stands and what falls, marked:

* The **M attribution stands** — the harness acquittals (G at 3.6e-13, P by control
  ladder) are `[stated]` measurements at rung 100, and a multi-mode mixed-sign mixture
  *generically* produces repeated stalls; the failed prediction over-committed to the
  single-crossing special case, which M never entailed.
* The 180 stall sharing the same cause is `[inferred]` — its arithmetic signature matches,
  but no fresh G/P control was run at rung 180. If anyone needs it `[stated]`,
  `pf_blip_probe` runs unchanged with its rungs extended.
* **Sharpened for the principal** (stated, not taken): the walled ladder's monotone-steps
  criterion tests |·| of a signed, multi-mode, repeatedly-stalling object. LEG C's own
  G3 form at an adequate horizon does not have this defect — it passed while the ladder
  criterion, applied to the continuation, would keep failing at every stall. Whether the
  restatement should be redesigned (e.g. on the signed error, or on the error-vs-reference
  envelope) is a wall redesign and stays the principal's.

## 4. What unblocks, and under what caveats

Per the pre-registered reading: **§6.2/§6.3 and the PF half of §6.5 unblock.** Every
forward number carries: (i) **R6** — PF certifies EXISTENCE only, never parity; no pin,
battery item or conformance verdict may cite a PF path where a stochastic object exists;
(ii) the **horizon disclosure** — 1.183e-04 relative (LEG C, 100q window) / 1.201e-04
(ladder extrapolation beyond 160). Reference point, unchanged in kind: consumption
−0.5260% @Q26 backward vs −0.1970% @Q19 forward, ratio 0.374 (was 0.373 — moved by the
PESTAR-400 derivation only).

## 5. Standing debts and stacked principal decisions — unchanged, restated so the PASS cannot hide them

* **Stacked for the principal**: the `opts.trend` default flip (blocker gone, re-baselines
  every wall at once); the fine-partition wall redesign (§1.-84(5)); the ladder-criterion
  restatement question (**newly sharpened by P3's failure**, §3 above).
* **Debts unpaid**: the non-structural NAIRU (§1.-76; T6's ToT slack divergence its live
  symptom); weak rate channels (§1.-79); the nominal-level unit root; the EH
  joint-expectation debt; `AU_COE` scale hygiene (§1.-81); `au_pac.mod:2489` vs `:2147`
  comment contradiction (production).
* The forward/backward ratio 0.374 is a **comparator-class** observation (a big
  attenuation vs the backward twin), not a wall; nothing in this session tunes it.
