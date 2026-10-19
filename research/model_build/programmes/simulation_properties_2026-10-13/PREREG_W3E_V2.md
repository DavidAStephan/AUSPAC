<!-- model-sha1: 664db2d23bafd6fde66fcd6f23e7b97bff96e02c | repo-head: f00364f | flags:  | written: 2026-10-19 -->
# PREREG W3E_V2 — a peak-normalised W3e witness, pre-registered with its controls (R286: "Design a pre-registered witness v2")

Written 2026-10-19 BEFORE the fresh control below is run. Antecedents: R109 (§1.-641, the witness), R207 (§1.-795, not re-judged), R283 (§1.-919,
`SCOPING_W3E_WITNESS.md`: the verdict-based candidate failed its control and was withdrawn; the peak-normalised form was OBSERVED post hoc and not proposed).
This prereg makes that form a proposal only through controls fixed now. **No bar or gate changes here; the principal rules on the result.**

## The witness's purpose (unchanged)
Show that T* = 320 is far enough from the terminal condition that each host's target-growth response on the fixed windows (M Q96–105, L1 Q146–155,
L2 Q196–205) does not depend on where the horizon is cut.

## v1 (live) and v2 (candidate)
- v1: max over hosts and windows of |E_{T*+60}(w) − E_{T*}(w)| / E_{T*+60}(w), bar 1e-2 — each window against ITSELF, so the deep tail E(L2) (6e-7 … 4e-6)
  is the binding denominator.
- **v2: max over non-dust hosts and windows of |E_{T*+60}(w) − E_{T*}(w)| / E_{T*}(M), bar 1e-2** — the horizon's effect as a fraction of the host's PEAK
  response (the M window); dust hosts as today.
**Rationale (stated now):** a horizon effect worth 1 % of the response's peak is material at any window; 1 % of a tail that has already decayed by a factor
3–20 below the peak is not. The v2 bar is the SAME number as v1 (no tuning).

## Controls (fixed now) — v2 is withdrawn if ANY fails
- **C-V1 (record passes):** the record at T* = 320 (`w3e_exam/witness_prints.txt` ## RECORD): v2 < 1e-2. [already printed: computed, not re-run]
- **C-V2 (record truncation fires):** the record at T* = 260 (## RECORD_T260): v2 ≥ 1e-2. [already printed]
- **C-V3 (FRESH — not yet run): the SP.H5 clone at T* = 260 (witness 320), gates alone: v2 ≥ 1e-2.** A second model's truncation must also fire.
- **C-V4 (margin):** both truncation controls fire by at least 2× the bar (≥ 2e-2) — a witness that fires only marginally on the case it exists for is not
  adopted.
Only if C-V1..4 pass: v2 is evaluated on every logged run (H2a variants, families, IB-with-trend, H2a-R, H5) and the table goes to the principal with a
recommendation; R207/R283 stand until the principal rules.

## Result (2026-10-19; `evidence/sp_h2/w3e_exam/witness_prints.txt`, `w3e_exam.txt`) — EVERY CONTROL PASSES
C-V1 record T* 320: v2 **2.99e-3** (pass). C-V2 record T* 260: v2 **3.84e-2** (fires, ≥ 2e-2). **C-V3 (fresh) SP.H5 clone T* 260: v2 1.06e-1** (fires: mining
0.106, consumption 0.074, business investment 0.053; `evidence/lean_screen/h5_gates_T260.log`). C-V4 margins: 3.8× and 10.6× the bar. **v2 qualifies to be put to
the principal.** On the logged runs (v1 → v2): H5 0.036 → **5.6e-3 pass**; IB alone 0.044 → **9.0e-3 pass (narrow)**; M alone 0.0175 → **4.6e-3 pass**; IH, X
alone 9.1e-3 → 3.0e-3 pass; B/E variants 0.013 → 3.6e-3 pass; H2a full 0.107 → 1.18e-2 FIRES; A 0.123 → 1.18e-2 FIRES; IB-with-trend 0.048 → 1.72e-2 FIRES;
H2a-R 0.088 → 1.76e-2 FIRES (and its dwelling host's own ρ fails regardless). R207/R283 stand until the principal rules.
