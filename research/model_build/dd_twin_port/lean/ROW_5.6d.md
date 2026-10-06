<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-07 -->
# ROW 8 (ledger 5.6d) — DOES THE NO-SHOCK TERMINAL DISTORT A PERMANENT ARM INSIDE THE WINDOW?
Tag: L47P (PROBE-ONLY — no `.mod` change, no battery owed; the 4c-H1/L36P precedent)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/probes/pf_terminal_window_probe.m, dd_twin/probes/pf_terminal_window_report.txt, research/model_build/dd_twin_port/lean/ROW_5.6d.md
Snapshot: research/model_build/dd_twin_port/lean/snap_5.6d/

## Object — the last thing between here and row 5.2
§1.-348 established that PESTAR pins `PE_{T+1}` at the **no-shock** value while a PERMANENT arm's host
target drifts differently at T — and that **convergence says nothing about it**, since a PF solve
converges to whatever terminal it is given. This row measures it: **solve at T and 2T, compare the SAME
1..T window.** ⭐ `pf_termpe.m:21-27` makes it a **STRUCTURAL** test: a wrong terminal decays backward
at `(1−ec)·β`, so a real artefact is largest at the window's end and decays at a rate **the model
supplies**. ⚠ One no-shock solve per horizon, one shocked per arm (≈12). ⛔ **Nothing is cured** — a
distortion constrains what 5.2 may quote; the remedy is 5.2's call.

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | ⭐⭐ **THE DISCRIMINATING CONTROL**: a `res` arm's T-vs-2T difference is **an order of magnitude smaller** than a `level` arm's (res < 10 % of level) | ⚠ **THIS PREMISE IS THE ROW'S OWN FAILURE POINT:** it assumes a `res` shock "has decayed to nothing by T, so its terminal state IS the no-shock one" — **unverified when written, and false** (finding 1). If the res arm shows the same difference, every other reading here is void; the control must be able to fail |
| P2+P3 | the `level` arms' difference **peaks in the last 20 quarters**, not early, and ⭐ **decays backward** at `(1−ec)·β` with `ec`/`β` **DERIVED from the compiled model per host**, never typed | a difference peaking early is not a terminal artefact but the ramp/solver path (§1.-349's `5.6e` confound); a decay rate outside the derived band means the mechanism is not `pf_termpe`'s, whatever the magnitude looks like (trap 3) |
| P4+P5+P6 | ⚠ **MEASURED**: `max\|diff\|` over the **inner window Q1..Q160** per arm and leg; do the 2T solves converge; and no pin/wall/ratchet, `mod_sha1` `737d70bf9331`, `dynare/` clean, 0 of 145 legs | P4 is the number 5.2 needs — whether an inner window is quotable when the tail is not. A 2T refusal is the finding, **filed never cured** (clause 4) |## VERDICT — 2026-09-07 (numbers from `dd_twin/probes/pf_terminal_window_report.txt`)
| # | MET? | evidence |
|---|---|---|
| P1 | ⛔⛔ **FAILED — AND THE CONTROL'S OWN PREMISE IS FALSE**, so the failure licenses nothing (finding 1) | res `eps_i` `max\|diff\|` **8.384e-04** against the worst level/decay arm's **1.902e-03**, ratio **0.4409** |
| P2+P3 | **MET for the level/decay arms; the derivation is itself the finding** | every arm peaks at **Q200**, inside the last-20 band — including the control. Measured half-lives **4.80–5.85 q**; derived `(1−ec)·β` per host **[0.871, 5.722] q** (AU_IH 0.871, AU_N 0.962, AU_PQ_NM 2.178, AU_HH_COR 2.840, AU_IB_M 4.446, AU_IB_NM 5.722). The measured value is a **max-envelope dominated by `ln_IB` ↔ the slowest host**, so ~5.6 q at the band top is what the mechanism predicts. ⚠ the `res` control's **5.845 q sits OUTSIDE** the band and the report prints `false` |
| P4+P5+P6 | **MET / MEASURED** | inner window Q1–160: worst across ALL arms and legs **1.326e-05** (`ln_IB`), most 1e-8–1e-9; all 12 solves CONVERGED (relres ≤ 2e-13); no pin/wall; `mod_sha1` `737d70bf9331`; `dynare/` clean; 0 of 145 legs move |

**Clause line:** clauses 1–5 **NOT MEASURED** (probe-only). ⚖ **LAND as a MEASUREMENT.** Pins: none. **Settles — the two halves must NOT be run together:**
1. ⛔⛔ **THE CONTROL FAILED BECAUSE ITS OWN PREMISE WAS FALSE — I DID NOT CHECK IT, THE VERIFIER DID.**
   P1 assumed a `res` arm is settled by T so its terminal state **is** the no-shock one. **It is not:**
   re-run on this row's setup, `eps_i`'s `ln_IB` is **−1.71 % at Q40** (80 % of its Q28 peak) and still
   **+0.038 % at Q200**, and its host PE deviates at Q200 by **+2.5e-7 (IB_NM) / +1.2e-6 (PQ_NM) —
   LARGER than the level arm `eps_wdr`'s** (−6.7e-8 / −4.3e-7). ⇒ **P1 was never discriminating**, and
   its failure is what the PESTAR mechanism *predicts* (`PE* = ec·g/(1−aa)` depends only on residual
   drift at T, which a slow `res` arm has as much of as a permanent one). ⛔ **The causal question is
   NOT answered and no alternative cause is established** — my first draft read the failure as evidence
   *against* the terminal mechanism and named a substitute as fact. **The row has no discriminating
   control: one needs an arm genuinely settled by T, and the sweep has none.** ⚠ A second terminal also
   binds, unmentioned by the probe: the lead-auxiliary flat condition (`pf_solve_twin.m:163-177`).
2. ✅ **THE MAGNITUDE STANDS — AND I AM EXPLICITLY OVERRIDING A PRE-REGISTERED VOID CLAUSE TO SAY SO.**
   My prereg's P1 said a failure makes "every other reading here void", and the probe prints the same.
   **I override it with the reason stated rather than slipped in:** the clause was written against a
   control that turned out **not to discriminate at all**, and the magnitude never depended on the
   control — it is a direct T-vs-2T comparison, independently
   corroborated by the derived decay (`ln_IB` Q160/Q200 = **0.00697** against `2^(−40/5.61)` = **0.00714**).
   ⇒ contamination is **confined to the tail**: inner window **Q1–160 max 1.326e-05**, so **5.2 may quote
   inner-window numbers** (the tail it already could not, trap 4). ⚠ **What the evidence shows and what it
   explains are different claims** — the magnitude is shown, the mechanism is not.
3. ⭐⭐ **`pf_termpe.m`'s OWN PROSE IS FALSE AGAINST THE COMPILED MODEL — AND IT MOTIVATED THIS ROW.**
   `:21-27` asserts *"half-lives of 4 to 14 quarters, so at the slow end a terminal error is still 13 %
   of itself 40 quarters earlier"*. Derived per host: **only 2 of 6 reach 4 q, none approaches 14**; the
   slowest, 5.722 q, leaves **0.79 % after 40 quarters, not 13 % — 17.5× over-stated**. (The 13 % is
   internally consistent with *its own* 14 q: the arithmetic is right, the half-life is wrong.) §1.-348
   and this row's prereg both cited that sentence as grounds to expect visible in-window distortion, and
   **the short derived half-lives are exactly why finding 2 comes out clean.** ⚠ CLAUDE.md's doctrine,
   inside `dd_twin`: **prose is never authoritative for model state.** Filed **`5.6f`**, outside this
   row's declared files.
4. ⭐⭐⭐ **SIXTH FRAMING OVER-CLAIM, AND THE SHARPEST: A CONTROL READ AS ATTRIBUTION WITH ITS PREMISE UNCHECKED.** The verifier, pre-tasked to hunt one, **re-ran the model** to find it. ⇒ **a control's premise is a claim about the model and must be verified like any other.**
**Next:** `5.2` (unblocked, inner window only), `5.6e`, `5.6f`, `4b-M1`, `3.8C`, `M10`.
