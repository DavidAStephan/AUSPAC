<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4875e556 | base twin: L90A | written: 2026-09-15 -->
# ROW 11.23 (RE-SCOPED BY MEASUREMENT) — the 100× unit seam on the transfers gap's slack leg. Tag `L91A`
Script `apply_11_23.py` (5 anchors). Snapshot `research/model_build/dd_twin_port/lean/snap_11.23/`. Base `L90A` (8.5 + 9.2 landed).
**Filed as** "re-base the consumption host on a stationary target". **Measured instead** (three probes):
- M1 `p1123_cons`: the twin's R0 `eps_i` trough −1.29 % @Q15 has no single twin-own HOST leg.
- M2 `p1123_prod`: production's host legs match the twin's within ~10 % (PE −0.73 vs −0.68; YGAP, WB, DSR, DEP equal) EXCEPT the error
  correction (+0.67 vs −0.26 @Q15), because the TARGET differs: twin −1.17 % @Q10 vs production −0.17 %; the gap sits in the composition tilts
  (labour tilt −0.63 vs −0.04).
- M3 `p1123_m3`: wage/property/wealth gaps match production; **`AU_TR_H_REAL_GAP` +8.77 % @Q10 vs `tr_H_real_gap` +0.05 %.**
**Cause:** production `alpha_tr_u*u_gap(-1)` (FRACTION); twin `au_alpha_tr_u*AU_U_GAP(-1)` (PERCENT), coefficient 1:1, no bridge. 0.3 × 0.16 pp
× 1/(1−0.5) ≈ 9.6 % reproduces the spike. The latent twin `au_alpha_wth_u` (0 both sides) is bridged too. History recursion (fiscal.m) bridged.
| # | prediction | a miss means |
|---|---|---|
| T1 | PILOT ALL PASS; compiled `consumption_joint.mod` reads `AU_U_GAP(-1)/100` in both laws (checked in the compiled file, not the gate); Check BR PASS; Check H holds | a build/port defect |
| T2 | ⭐ `eps_i` transfers gap ~production (≤ 0.2 %); consumption target and response fall toward production: R0/HY consumption ≤ 0.9 % ⇒ **D2′ implausible set EMPTY** | still > 0.9 ⇒ another leg; decompose again |
| T3 | D1/D3/D4/D5 hold; no new implausible cell (every shock that moves u_gap moves transfers ~100× less: eps_g/eps_s/eps_tot_perm consumption cells will move) | a new implausible ⇒ adjudicate |

## ✅ ADJUDICATION `L91A` — ROW 11.23 LANDS, AND THE PROGRAMME's EXIT CONDITION (R58) IS MET (register §1.-435). Evidence `ROW_11_23/L91A/`.
| # | MET? | evidence |
|---|---|---|
| T1 | **MET** | PILOT ALL PASS; compiled `consumption_joint.mod` reads `AU_U_GAP(-1)*au_alpha_tr_u/100` and `au_alpha_wth_u*AU_U_GAP(-1)/100` (read from the compiled file); Checks BR and H PASS |
| T2 | ⭐ **MET** | `eps_i` consumption R0 **−0.6929** @Q10 (production **−0.7276** @Q10), HY **−0.7642**, MCE −0.4330 — all within 3× the far edge; **D2′ 0 implausible** |
| T3 | **MET** | D1/D3/D4/D5 PASS; PF gates ALL WALLS PASS (W3e True); E2/E3 ALL WALLS PASS; TIER 1 true in R0/PF/HY; PILOT, BGP walls PASS. Disclosed under R59 (immaterial, lead lobe class-signed): R0/HY `eps_g` unemployment late lobe +0.16 @Q13 (was −0.13 @Q5); HY `eps_g` exports +0.04 |
**Scoreboard:** `EXIT CONDITION MET (R58) -- D1-D5 PASS`. Class count (disclosure): R0 **20**, MCE 17, HY 15 of 40. Parity-to-production (disclosure):
TIER-1 sign passes 75 → **81**, misses 17 → 11. Re-pins: Check U (6 prose claims + README §6.2), scoreboard, RDP table (Check TT PASS). Guards U, TT, T,
MF, BR, MJ, X, H all PASS; W/Z/Q remain by-design disclosure failures.
