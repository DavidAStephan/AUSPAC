<!-- model-sha1: 664db2d23bafd6fde66fcd6f23e7b97bff96e02c | repo-head: f00364f | flags:  | written: 2026-10-19 -->
# SCOPING — the W3e witness (R283: "Examine the W3e witness")

Written 2026-10-19. Touches a closed ruling: **R207** (§1.-795) kept CN1 parked and declined to re-judge "the T* vs T*+60 witness bar". Per the standing lesson
(a ruling question that touches a closed ruling must carry its test), the question below carries its control test. Nothing in the live gate is changed here.

## What the witness is (R109, §1.-641/-642; `auspac/gates/pf_gates_auspac.m:689-707`)
W3E-R passes a PAC host iff its target-growth deviation (permanent minus control) decays with max(ρ1, ρ2) ≤ ρ̄ = 0.99288, the roots read off the envelopes
E(w) = max|δg| from each window's start to Q205 (M Q96–105, L1 Q146–155, L2 Q196–205) at T* = 320. The WITNESS re-solves at T* + 60 = 380 and requires every
envelope to agree to 1 % (max over hosts and windows of |ΔE|/E(T*+60) < 1e-2). Its purpose: show T* = 320 is far enough from the terminal condition that
the ρ verdict is not a truncation artefact. At design the record read 1.5e-3, and G-B at (260, 320) was not invariant (3.7e-2), which is why T* = 320 was ruled.

## What the examination found (`tools/w3e_exam.py` → `evidence/sp_h2/w3e_exam/w3e_exam.txt`; per-host prints of 11 runs)
- **The record** (SPH2AL1): witness 9.08e-3 — ALL from the consumption host (E(L2) 4.38e-6 → 4.42e-6); its ρ 0.99076, margin +0.00212. The margin to the
  witness bar eroded from 1.5e-3 (2026-09-26) to 9.1e-3 across later landings.
- **In every failing variant** (H2a, its A/B/E variants, IB, M, IB-with-trend, H2a-R): the ρ VERDICT is identical at T* and T*+60 for every host; the largest
  root move is 1.4e-3 against margins ≥ 1.4e-3 (consumption 0.0014–0.017); the consumption host's ABSOLUTE horizon move is 5–7e-8 in every run; what moves the
  witness 0.009 → 0.12 is its DENOMINATOR, the deep-tail envelope E(L2), which these rows shrink (6e-7 … 3.6e-6 vs the record's 4.4e-6).
- So the witness, as defined, fires on the SIZE of the consumption host's late envelope, not on a change in the decay verdict it exists to protect.
- One real failure surfaced: in H2a-R (IB + M with trends) the DWELLING host's own ρ test fails (ρ2 = 1.000: a late hump, E(L1) = E(L2)) at both horizons —
  a genuine W3e failure that the witness's earlier failure had masked.

## Candidate (for the principal, with its control)
**Witness on the verdict:** the T*+60 re-solve must leave every host's verdict unchanged AND move each non-dust host's root by at most half its margin
(|ρ(T*+60) − ρ(T*)| ≤ (ρ̄ − ρ(T*))/2). It protects the decision itself, scales with the margin (a host at the bar is held tightly), and is blind to a tail
envelope's size. Offline on the 11 runs: the record passes, and every variant passes it EXCEPT where its ρ verdict already fails (H2a-R's dwelling host).
**Its control (pre-registered here):** the same record at T* = 260 (witness 320) — the horizon R109's design ruled too short — must make the candidate FIRE;
if it does not, the candidate measures nothing and is withdrawn (the calibrate-a-bar-on-its-control rule). Result: `record_pf_T260.log` (below).

## The control's result (`evidence/sp_h2/w3e_exam/record_pf_T260.log`; the record at T* = 260, witness 320) — THE CANDIDATE IS WITHDRAWN
The current witness FIRES on the truncated horizon, strongly and broadly: 0.151 — business investment 0.151, consumption 0.117, the VA price 0.074, employment
0.063 (four hosts over 1e-2). **The candidate does NOT fire:** every verdict is invariant at (260, 320) too and the largest root move (1.16e-3, employment) is
within half its margin. A witness that passes the very case it exists to catch measures nothing: by the rule fixed above, **the candidate is withdrawn.** The
current witness is the only measure here that sees the T* = 260 truncation; **it stands (consistent with R207).**
**Observed, NOT proposed (it was chosen after seeing these numbers, so it is unvalidated):** the truncation at 260 moves four hosts' envelopes; the failing
data rows at 320 move only the consumption host's deep tail, by ≈ 5–7e-8 absolute. A move normalised by the PEAK envelope E(M) reads 3.8e-2 on the control,
3.0e-3 on the record and 3.5e-3 … 1.8e-2 on the failing rows — it would split them only partly, at a bar picked post hoc. Any such redesign needs its own
pre-registered control set (more than one truncated horizon) before it is put to the principal.
**Consequence for H2 (§1.-917):** business investment and imports stay on their laws, disclosed with this attribution; H2a-R would also have failed W3e on the
dwelling host's own ρ (a late hump) — a real failure.
