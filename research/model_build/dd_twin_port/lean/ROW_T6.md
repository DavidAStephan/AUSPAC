<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: f0d889d0778b (UNCHANGED — no model edit) | repo-head: a678a4a3 | written: 2026-09-11 -->
# ROW T6 — MAGNITUDE: THE SCOPING ROW THE WORKFLOW SAYS MUST COME BEFORE ANY TARGET DATE
Tag: T6P (documentary + one generator; no MATLAB, no battery)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: dd_twin/aux/magnitude_scope.py, dd_twin/aux/magnitude_scope_report.txt
Snapshot: research/model_build/dd_twin_port/lean/snap_T6/
## Object
§G Tier 6: the twin ships with **no blocking test that its responses are the right size** (§1.-120), and
89 of 92 shock-battery comparators sit outside their band. **Two rulings fence the workstream:** R14(i)
(§1.-343) — certified-quarter magnitude is a **printed diagnostic, not a kill**; R-CUT (§1.-357) — the twin
**stays a port**, so size may not be bought by re-estimating away from production. ⇒ this row **measures**
and **proposes**; it tunes nothing, wires nothing, and sets no date.
## Predictions (from the equivalence CSV as committed; the generator re-derives them)
| # | prediction |
|---|---|
| G1 | median \|ln(twin/cert)\| over sign-correct scored legs ≈ **0.35** (×1.4); ≈ **22 %** within the 7 % certificate band, ≈ **45 %** within 36 % |
| G2 | the shock battery's own TIER 3 line parses to **89 of 92** outside its 1 % relative band |
| G3 | ⚠ can fail: the typical miss is **not one-signed** — both LARGER and SMALLER legs number ≥ 25 % of the sign-correct set ⇒ one-signed would point to a common scale factor (e.g. a units bridge), which is a DEFECT hunt, not an estimation workstream |
## VERDICT — every number is `magnitude_scope_report.txt`'s own line
| # | MET? + evidence |
|---|---|
| G1 | **MET WITHIN ITS "≈", DIFFERENCE STATED** — median **0.323** (×1.38) over **103** sign-correct legs; **23.3 %** within 7 %, **46.6 %** within 36 %, 79.6 % within ×2. My 0.35/22 %/45 % came from a quick read that kept the CERT-NEGLIGIBLE legs in; the generator excludes them, as the harness does |
| G2 | **MET** — the shock battery's TIER 3 line parses to **89 of 92** outside its 1 % relative band |
| G3 | **MET** — twin **larger** on 55, **smaller** on 48 ⇒ **not one-signed**: no common scale factor; a seam confined to a few legs is not excluded (max ×10.3, `eps_i/RER`) |
**Settles.** (1) The size problem is **broad, two-signed and shock-specific** — worst `eps_wdr` ×2.13 and `eps_ustar`
×1.70, best `eps_s` ×1.10 — and **22 of 125 scored legs are sign-wrong at their extremum**, which no magnitude
workstream fixes. (2) Under R-CUT, magnitude can only move through **fidelity** (Tiers 3–5), never estimation toward the
certificate; so no target date is credible until those tiers move. (3) **Proposed for the principal, not wired:** a
**no-grow ratchet on the median |ln ratio| (0.3229 today)** beside TOTALGAP/INSIDE — it forbids a stage from making the
typical leg worse without making magnitude a per-leg kill (R14(i) intact). ⚖ **LAND (documentary).**
