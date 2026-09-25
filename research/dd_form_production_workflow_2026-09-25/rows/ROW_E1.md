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

### E1-pol RESULT — built (ρ 0.9516 t 57.96, π 0.0360 t 2.64, T 124), mini 288/0/0; KILLED ON L142A BY R96's 3× CAP; REVERTED (register §1.-599)
L142A: D0 KILL — `LR3/eps_pibar_au/MCE/AU_K` and `AU_KB_NM` NEW, at 4.1× and 8.3× tol (beyond R96's 3× cap, so not disclosed);
four more family rows disclosed under R96 (MCE/HY AU_X 0.02–0.03×, MCE AU_YSTAR_L 1.40×, K_over_YSTAR 2.72×). D1, D2′, D4 anticipation,
D5 PASS; D3 REGAINED R0 eps_tot_perm/dwelling investment; D2 18/21/17 (+1/0/+1; eps_s consumption INSIDE in R0 and HY); the forward
10-y impact eases (MCE +0.394 → +0.369, HY +0.313 → +0.296); eps_g rate −0.007.
**The two rows, measured** (Q100 / Q160 / Q200): MCE AU_K record −0.105 / −0.088 / **−0.0485** (R75 CONVERGING) → −0.067 / −0.073 /
**−0.0412**; MCE AU_KB_NM record −0.210 / −0.175 / **−0.0963** (CONVERGING, 9.6× tol) → −0.135 / −0.148 / **−0.0828**. Both IMPROVED at
Q200; their Q100 improved more, the path turned non-monotone, and R75's test no longer accepts them — L1's pattern (§1.-588). R75
accepted the record's row at 9.6× tol while R96's cap (the agent's own safeguard) kills the improved one at 8.3×.
**Not done:** widening the cap after seeing the result (a bar re-set; the principal's). **For the principal:** re-base R96's cap on the
record's own |dev@T| (a family row that does not get worse is disclosed), or keep it.

### E1-pq RESULT — the conditional estimate is NOT significant; the live lag stays production's; LANDED ON L143A as an instrument change (register §1.-600)
`tools/apply_E1pq.py` (5 anchors): `prices.m` re-estimates the price host's lag by `pac.estimate.nls` with the EC speed (0.2577) and the ULC
leg (0.3488) held at their imposed values. **Result: au_pq_pac_L1 0.651, t 0.81** — the unconditional significance (0.491, t 3.20) came
with the jointly misfit EC (0.0028) and ULC (−0.071) legs; conditional on the imposed ones the lag is unidentified, so the rule keeps
b1_pQ 0.3037 and **the compiled model is unchanged** (5c9fa636ec65). L143A: NO KILL, class table 0 cells moved; D0 29 standing, none new;
every guard PASS after the regime-table stamp. The block now reports the conditional fit every build (the R89 record stays live).

### E1-ih RESULT — LANDED ON L144A (register §1.-601)
`tools/apply_E1ih.py`: the dwelling host's lag re-estimated with the EC speed (0.5397) and the GDP-growth leg (0) held at their imposed
values: **au_ih_pac_L1 0.568 (t 4.52)**, adopted (production's 0.291). Pilot PASS (model 655c0781a598); calibration fresh; mini 288/0/0.
**L144A:** NO KILL — D0 29 standing, none new; D1, D2′, D4 anticipation, D5 PASS; **D3 REGAINED 4** (eps_pQ_nm and eps_tot_perm
dwelling investment, R0 and HY — the cost-push dwelling sign production itself had wrong); D2 17/21/16; two new beyond-2× cells
(eps_s dwelling R0/HY −1.42 vs −0.65..+3; not implausible; disclosed); eps_i dwelling moves toward its band (MCE −0.52 → −0.62, edge
−0.64). **Hand acts:** Check B `ih` re-based on L144A (99.96 → 99.14 % reproduced, 10 → 7 signs; the comparator is production's h at
production's coefficients); re-pins; README §6.2 −1.8449 / −0.4542, parity-1 101.63 %; regime table; parity record; sector probe.
Every guard PASS.

### E1-ibm — pre-registration (written before the build)
- **Change** (`tools/apply_E1ibm.py`, 7 anchors): the mining-investment host's EC speed and lag re-estimated by `pac.estimate.nls` with the
  commodity leg held at production's b3_ibm (unidentified, t 0.33); each adopted iff |t| ≥ 1.96. Unconditional preview: EC 0.0135 (t 3.47,
  production 0.1269 — 9× slower), lag 0.283 (t 3.25, production 0.0742).
- **Reach:** mining investment responds to the commodity price and to mining capacity; through the mining capital stock it reaches mining
  VA, exports (resource capacity) and GDP on eps_tot_perm and every arm that moves them; the forward regimes' mining PAC expectation.
- **Named risk:** the PF wall **W2** (MCE jumper reversion) on `PE_MCE_AU_IB_M` killed IG7b twice (§1.-573/-574) when mining expectations
  slowed; W2 is a correctness wall, NOT covered by R96. A W2 or D5 failure kills.
- **Bars:** the standard kill clauses. No IRF aim; adopted by rule, effects disclosed.
