<!-- twin mod_sha1: 5c9fa636ec65 (record, battery L141A) | written 2026-09-25 | register §1.-599 (pre-registration of E1-pol before its build) -->
# Phase P6 (E1) — estimation under R89, block by block

## E1.0 — the inventory (the twin's own fits on its history; `[stated]` from the block reports and the pilot's NLS tables)
| block | live (ported) | twin fit | t | R89 consequence | row |
|---|---|---|---|---|---|
| employment | — | L1 0.537, dy 0.603 (conditional) | 4.56 / 3.77 | adopted | L1, LANDED L140A |
| policy | ρ 0.9576, π 0.0127, u −0.0273 | u −0.011 (t −1.02) unidentified; ρ, π significant | — | ρ, π conditional on the imposed u | **E1-pol** |
| prices | EC 0.2577, lag 0.3037, ULC 0.3488 | EC 0.0028 (t 0.45), lag 0.491 (t 3.20), ULC −0.071 (t −1.03) | | lag conditional | E1-pq |
| dwellings | EC 0.5397, lag 0.291, dy 0 | EC 0.065 (t 1.41), lag 0.243 (t 3.37), dy 0.405 (t 1.39) | | lag conditional | E1-ih |
| mining investment | EC 0.1269, lag 0.0742, pcom 0.0986 | EC 0.0135 (t 3.47), lag 0.283 (t 3.25), pcom 0.032 (t 0.33) | | EC and lag | E1-ibm (⚠ the MCE reversion wall W2 killed IG7b twice on slow mining expectations) |
| business investment | EC 0.096, L1 0.33 | EC 0.025 (t 1.07), L1 −0.17 (t −1.85), ygap −0.07 (t −0.16) | | nothing | closed, no change |
| government consumption | EC 0.05 | EC −0.005 (t −0.44), momentum −0.15 (t −1.44) | | nothing (F1 imposed momentum 0) | closed |
| consumption, wages, imports, non-resource exports | ported | **no native fit exists** — the builders never estimate the host | | an estimation instrument must be built first | E1-inst |
Order: policy (F3's deferred half) → prices → dwellings → mining (last: highest wall risk) → the instrument for the four unfitted hosts.

## E1-pol — the policy block
- **Change** (`tools/apply_E1pol.py`, `blocks/policy.m`): OLS of `AU_I_GAP − u_fix·AU_U_GAP(−1)` on `AU_I_GAP(−1)`, `AU_PI_GAP(−1)` over the
  block's own range, the u-weight fixed at its imposed value; ρ and π adopted iff |t| ≥ 1.96. Preview (Python, 1993Q3–, T 131):
  ρ 0.9504 (t 55), π 0.0349 (t 2.45). The block range starts 1995Q1, so the built numbers will differ slightly; the rule decides.
- **Reach:** the rule is read by every arm; `financial.m` derives the R0 10-y EH weights from ρ. Tier 0 override (F3, `evidence/f3_t0.txt`):
  eps_g rate +0.397 → +0.387, eps_i GDP −0.546 → −0.535; LR arms unchanged.
- **Bars:** the standard kill clauses (a new D0 beyond R96's family cap, a lost D3 sign, a D5 wall, a D2′ implausible cell). No IRF aim —
  it is an R89 estimate, adopted by rule; effects disclosed.
