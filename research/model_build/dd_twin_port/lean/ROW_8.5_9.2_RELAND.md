<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4875e556 | base twin: L86R (landed) + 11.12/R58 instruments | written: 2026-09-14 -->
# ROWS 8.5 + 9.2 RE-LAND under R58/R59 — battery `L90A` (joint; bisect on a kill)
Scripts `apply_8_5.py` (the ×100 bridge on `au_s_pi`; applies by default) and `apply_9_2.py` (production REGIME=2 forward UIP PV in FIN-ON builds).
Snapshot `research/model_build/dd_twin_port/lean/snap_8.5_9.2_L90/`. Row 11.22 reverted first (consumption.m == HEAD; L89A: beta_ct live makes consumption non-reverting).
**Why now:** both measured sound alone (8.5 L79A: fx_ok TRUE, RER inside all regimes; 9.2 L81A: HY impact appreciation −0.27, trough inside,
fx_ok) and each died ONLY on `eps_g/exports_pct` (+0.023 / +0.034 against a nearer edge of 0.28, lead lobe class-signed) — immaterial under R59.
| # | prediction | a miss means |
|---|---|---|
| J1 | D1/D5 walls hold (PF phase 2, W3e, E2/E3, TIER 1 all regimes, fx_ok) | a wall ⇒ bisect (8.5 alone was L79A-clean on walls) |
| J2 | `eps_i` RER magnitude rises in all regimes (8.5) with an HY impact appreciation (9.2); every RER cell plausible (< 3× far edge 2.4) | implausible ⇒ kill |
| J3 | `eps_g/exports_pct` lost sign scored R59 IMMATERIAL, not a kill | a kill ⇒ R59 mis-wired |
| J4 | D2′ implausible set = {R0, HY eps_i consumption} unchanged or smaller; no new implausible cell | a new one ⇒ kill |

## ✅ ADJUDICATION `L90A` — BOTH LAND (register §1.-434). Evidence `ROW_8_5_9_2_L90A/`.
J1 MET: D1/D3/D4/D5 PASS; PF phase 2 PASS; walls hold. J2 MET: `eps_i` RER R0 −0.6460, MCE −0.6260, HY −0.9341 (all inside −2.4..−0.4;
HY lead lobe −0.2816 @Q1 = the forward-UIP impact). J3 MET: R0 `eps_g/exports_pct` +0.0231 scored **R59 IMMATERIAL**. J4 MET: implausible set
unchanged at {R0, HY `eps_i` consumption} (−1.2934 / −1.5844, a little larger than L86R's −1.2558 / −1.4592), no new implausible cell.
D2 disclosure R0 16, **MCE 17**, HY 15 of 40. Re-pins paid: Check U (4 prose claims + README §6.2 by hand), Check BR (the `au_s_pi` founding row
CLOSED — BR PASS for the first time), scoreboard, the RDP table (CHECK TT PASS).
