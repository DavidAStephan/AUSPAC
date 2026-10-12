<!-- model-sha1: ddd53e54144de07c02c723da1dbbe45bac030e3e | repo-head: 44295a13 | flags:  | written: 2026-10-12 | R208 (§1.-799) | written BEFORE apply_RI_J.py ran anywhere -->
# PREREG RI.J — the real exchange rate's NFA loading at the reference comparator's point estimate (R205's domain reopened by R208), and CN1 v5 on top (RI.K)

## §0 What is measured already

- The record's RER late tail: in the forward regimes the UIP anchor is gone since RI.B (§1.-793); what remains in R0, MCE and HY is the S_GAP
  law's NFA leg `−au_s_nfa·100·(NFA − NFA_BAR)(−1)` (§1.-790). CN1 v4 (the mining cash flow read through the RER) then failed PF W3e only
  through two controls: the T* vs T*+60 witness 1.04e-2 vs 1e-2 (record 7.46e-3) and K5 (the mining target's known root 0.864 vs 0.90; CN1
  breaks K5's premise by construction) (§1.-794); R207 kept CN1 parked; R208 reopens the NFA leg's domain for a test.
- `au_s_nfa` = (1 − ρ)·α = 0.225 × 8.44e-4 = 1.899e-4 (long-run loading 100α = 0.084 % RER per %GDP NFA), ported; UNIDENTIFIED on the dd data
  (the NFA gap is identically 0 on history, R36); the reference's direct comparator gives the long-run loading +0.050 (s.e. 0.050), neither
  the ported value (t +0.69) nor zero rejected (§5.36, §1.-790).
- **Tier 0 (R0, eps_pibar_au, `evidence/ri_b/ri_b_rer_legs_T200_snfa_*.txt`, measured before this prereg):** record RER Q100/160/200
  −0.070/−0.055/−0.028, NFA +0.87/+0.60/+0.30; at the point estimate (α 5.0e-4, `au_s_nfa` 1.125e-4) −0.039/−0.035/−0.019 and
  +0.79/+0.66/+0.34 (monotone, halving: R75 CONVERGING); at zero −0.005/−0.001/−0.000 but NFA +0.64/+0.74/+0.43, not monotone and above the
  family's no-worse cap (0.297) — a D0 kill by the scoreboard's own rule, so zero is not the candidate.

## §1 The candidate RI.J (`apply_RI_J.py`, `auspac/blocks/financial.m` only)

α = **5.0e-4**, the reference comparator's point estimate (long-run loading 0.050), CALIBRATED and disclosed (the coefficient policy:
calibrate only where unidentified; this is a calibration changed within the data's interval, not an estimate). `au_s_nfa` = 0.225 × 5.0e-4 =
1.125e-4. The block report tags it IMPOSED (RI.J). No other coefficient, history or launch normalisation moves.

## §2 Statistics

- **RI.J side tests (its own landing battery, clone RIJC1):** D0 no new failure (in particular the LR3 eps_pibar_au R0/MCE/HY AU_NFA_GDP and
  RER rows, family caps R96/R99); D1, D3, D5 (W2 on every PE state, W3e) unchanged rules; D2/D2′ reported; C-Q1 REPORTED (the NFA leg is
  live on the no-shock path, so the baseline moves; recalibration then Check RC).
- **RI.K purpose (CN1 v5 = v3's build on RI.J, clone CN1C5):** PF W3e TRUE with every control: the witness envelope move < 1e-2 (CN1 v4:
  1.04e-2) and K5; W2 every PE state ≤ 1e-2; the CN1 purpose as pre-registered (eps_s mining investment < 0; control 0.0000) and its sides.
  If W3e fails ONLY on K5 (its premise: the mining target reads the commodity price alone), the question goes to the principal with the
  measured root — K5 is not changed here.
- **Not predicted:** whether the witness falls below 1e-2; the NFA rows' size under the point estimate in the forward regimes; any class cell.

## §3 Chain

`tools/ri_jk_clone.sh`: clone (register, .gitignore, whole archive) → apply_RI_J → pilot → recalibration + Check RC → commit → mini →
battery RIJC1 → only on NO KILL: apply_CN1 (v3) → pilot → T0B (CN1's own C-Q1/construction/purpose/sides) → recalibration → commit → mini →
battery CN1C5. Live chains only after the clone verdicts; a re-judgement of any kill is the principal's.
