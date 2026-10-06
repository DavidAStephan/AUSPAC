# PREREG — **LADDER ROW 1.3 (T1): THE FX INFLATION-DIFFERENTIAL LEG GETS ITS ×100 BRIDGE.** One factor.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4489075d (dirty) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin BEFORE (battery L12B/L12C): endo 358 (aux 68) | exo 121 | param 713 | legs 145 -->

## §0 THE DEFECT (SYNTHESIS §3 T1, verified; Check BR row `au_s_pi` OPEN since row 0.4)
Production: `s_gap = … + alpha_s_pi*(pi_au_gap − pi_us_gap) …` (au_pac.mod:2895) with `s_gap`
FRACTION and both inflation gaps PERCENT; `alpha_s_pi = 0.01`. Twin: `AU_S_GAP` is PERCENT
(financial.m:494 `S_BRIDGE = 100`, applied to `au_s_tot` at :519) and `AU_PI_GAP`/`AU_PI_US_GAP` are
PERCENT, so the coefficient must be `alpha_s_pi × 100 = 1.0`. financial.m:131 ports it RAW
(`'au_s_pi', pprod('alpha_s_pi')` → 0.01): the leg runs at 1/100 of production's strength. Audited
twice as "bit-equal" — the right test for a persistence, the wrong one for a scale coefficient.

## §1 THE CHANGE
financial.m:131 → `pprod('alpha_s_pi') * 100` with the bridge NAMED at the site (the `S_BRIDGE`
literal is defined later in the file, at :494; the same constant is written here with a comment
pointing there, and control C1 asserts the two agree). `unit_bridges_pin.txt`: the `au_s_pi` row
OPEN → EXPECTED in the SAME edit (Check BR must then PASS). Nothing else.

## §2 PREDICTIONS (baseline from L12B's equivalence report)
| # | prediction | kill |
|---|---|---|
| L13-P1 | dimension triple identical; `mod_sha1` changes; PILOT ALL PASS; BGP walls unchanged; **fx_ok holds** (monetary_irf WALL P15: `AU_S_GAP ≤ 0` over Q1–12 on the tightening) | fx_ok or any wall ⇒ REVERT |
| L13-P2 | `eps_i/real_exchange_rate_pct` −0.1267 @Q7 (cert −1.3202 @Q8) moves TOWARD cert — the tightening lowers the domestic inflation gap, the leg now contributes O(0.1–0.3 %) of appreciation | moving AWAY ⇒ REVERT (clause 3 territory on a sign-correct leg) |
| L13-P3 | `eps_pibar_au/real_exchange_rate_pct` +0.0082 @Q42 (cert +0.9186 @Q16, a 113× miss) **closes substantially** — a +1 pp target raises the domestic inflation gap and the leg now depreciates the AUD at production's strength | no movement ⇒ the leg is not live ⇒ STOP |
| L13-P4 | `eps_s` RER stays INSIDE (Q1-normalised); `eps_tot_perm` RER level stays INSIDE (anchored by `s_bar`); every export/import leg moves through the RER, small | an INSIDE leg lost ⇒ REVERT |
| L13-P5 | 0 sign flips away; DEFECT 40 does not rise; INSIDE 12 does not fall; TOTALGAP 113 does not rise. ⚠ `eps_c`, `eps_g`, `eps_wdr` RER are DEFECT sign misses today; a stronger inflation leg may FIX one of them (a sign flip TOWARD cert is allowed and would be the first RER sign repair) | any flip AWAY ⇒ REVERT |
| L13-P6 | Check BR: PASS (the OPEN row becomes EXPECTED and the live ratio is exactly 100); Check V: the block report's `au_s_pi = +1.0000000000` tag matches the live value | BR or V failing ⇒ STOP |

## §3 CONTROLS
- L13-C1 (in financial.m, can be seen to fail): the bridge written at :131 equals `S_BRIDGE` at :494 to 1e-12.
- L13-C2 the leg's contribution on `eps_i` — `au_s_pi × (AU_PI_GAP − AU_PI_US_GAP)` cumulated at `au_s_rho` — is O(0.1–0.3 %) at its peak (read off the simulation in the prereg's follow-up, printed in the register).
- L13-C3 `diff_legs.py` against `equivalence_legs_BEFORE_1_3.csv`.
## §4 KILL CLAUSES — PREREG_CPI_AGGREGATE §4 verbatim. Battery `L13A`.
