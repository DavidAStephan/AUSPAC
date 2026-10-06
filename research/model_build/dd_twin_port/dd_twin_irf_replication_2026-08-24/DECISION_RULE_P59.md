# DECISION RULE P59 — STEP 3 under REORDER_RULE_R3: the POLICY speeds (P54's port, re-applied on a tree that now carries the price block it reads)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: d1e7a1f3 | written: 2026-08-24, drafted while P58 ran; §0 finalised from P58's result BEFORE the P59 run -->

**PRE-REGISTERED BEFORE THE RUN.** Protocol `REORDER_RULE_R3.md` §2 (K1/K2/K4/K6; Check Z recorded,
DEFECT set explainable by unlanded blocks; pin frozen; nothing sealed; nothing committed).

## §0 BASELINE = THE P58 TREE — see `FINDINGS_P58.md` §1 (written before this run)

## §1 THE OBJECT — `p54_code.patch`'s SOURCE hunks only (`policy.m`, `policy.mod`, `financial.m`,
`run_pilot.m`; the `monetary_irf.m` hunk hand-merged with P58's Taylor bullet). ⛔ Its
`MANIFEST.txt` hunk (P54's unseal) is NOT applied — R3 seals once, at the end.

Production's Taylor rule (`au_pac.mod:2291`), READ: `au_taylor_rho` = `lambda_i` 0.9576;
`au_taylor_pi_r` = `(1 − lambda_i)·alpha_i_live` (0.3001 long-run); `au_taylor_u_r` =
`−(1 − lambda_i)·beta_u`; the anchor law's `lambda_pibar`/`omega_pibar` already ported (§1.-79).
R1's pre-registered prediction is SCORED here: with the price block carrying production's speeds, the
policy port's PF PHASE-2 terminal fixed point lands **inside 1e-10** (P54 alone: 1.384e-10).

## §2 PREDICTIONS

- **P59-A** chain walls all PASS; `POLICY BLOCK: PORTED`.
- **P59-B ⭑ PF PHASE-2 PASS** (R1's prediction). If it fails → the K1 ladder: `au_taylor_pi_r` alone,
  `au_taylor_u_r` alone, `au_taylor_rho` alone, on `pf_phase2_probe` editing BOTH sources. A2's
  half-port (rho + beta_u, alpha native) is REFUSED as a shipping configuration (R1 §3).
- **P59-C** Check Z diagnostic: the `eps_pibar_au` policy-rate DEFECTs (pinned, C-3) and the
  `eps_s`/`eps_wdr` consumption legs (the 4–6× rate response, P52 §2) move toward certified;
  `policy` count falls. Every remaining DEFECT names an unlanded block (employment, housing, ib_nm,
  trade, mining, financial, fiscal, belief).
- **P59-D** dims unchanged from P58 (speeds only).

## §3 KILL CLAUSES (R3 §2): K1, K2, K4, K6. K3 recorded.
