# PRE-REGISTRATION — S2: THE IAD LEVEL SEAM (Stage 2; the principal's same-day ruling)

<!-- repo-head: 0ab7a0dd | twin: endo 317 | exo 110 | param 684 | mod_sha1 6bb6a5414cf8 |
     written: 2026-08-31, AFTER the S2 scope and the principal's ruling, BEFORE any edit -->

**The rulings consumed (2026-08-31, in-session):** (1) the S1A PF abort — *"S2 first, abort
stands"*: S2 executes with the disclosed acceptance that `S2A`'s battery reads "PF ABORTED,
attributed" (§1.-228's standing state); the pf_termpe gObs success-print landed under the
same ruling. (2) the S2 fork — *"IAD repair now, disclose rise"*: the honest repair is
executed knowing the walled VA pair RISES (two compensating errors currently net); the
remaining wedge is then attributed cleanly to the g_qnm/g_j constant class, whose one-rate
design goes to the principal as its own packet (the fenced §1.-227(4) item's arithmetic
premise is dead post-S1 — reopening it is NOT done here).

## §1 THE SCOPED MECHANISM — [stated] from code read this session

1. Production's `iad`/`iad_e` (`au_pac.mod:2993/:2996`) de-drift each component with its own
   `g_j` (all 0.75) ⇒ both ≡ 0 absent shocks. The twin's level-form port (`AU_IAD_L` =
   weighted component logs + residual; `AU_IAD = diff(AU_IAD_L) − au_g_iad_s`) is
   algebraically identical GIVEN one rate — both weight sets sum to 1 (asserted,
   `iad_weights.m`).
2. The twin's projection grows every component at g* ≈ 0.556 while the three constants carry
   production's 0.75 (`au_g_iad_s`/`au_g_iad_e` = pprod g_y/100, `supply.m:99-100`;
   `au_g_iad` = Σw·g_i/100 DERIVED, `imports.m:104` — numerically 0.0075):
   `AU_IAD ≡ −0.194 %/q` and — `AU_IAD_E_L` being a varexo held FLAT — `AU_IAD_E ≡ −0.75 %/q`
   on the projection. The S1 class: one constant cannot serve a 0.75-history and a 0.556
   projection.
3. **The post-S1 net**: the IMPT leg nets to −0.0029 (IAD deduction −0.051 vs the seam-slowed
   imports +0.048) — the same `diff(AU_IAD_L) − const` object drives both sides. The VA pair
   (0.0342) currently nets the READD non-homogeneity (+0.038: Σw·m = 0.4693 ≠ w_qn_nm =
   0.5830 with `g_qnm` hardcoded 0.75) against the IAD drag. **Repairing IAD exposes the
   g_qnm object: the pair RISES ≈ 0.047 — ruled, disclosed.**

## §2 THE DESIGN — the S1/`AU_G_WORLD` worked pattern, second application

**`AU_G_IAD`** — ONE new varexo, **FRACTION/q** (the 0.0075 unit class; these equations carry
NO /100 bridge and must not gain one — trap 40, units stated):
- `blocks/supply.mod`: `AU_IAD = diff(AU_IAD_L) − AU_G_IAD`; `AU_IAD_E = diff(AU_IAD_E_L) −
  AU_G_IAD`; params `au_g_iad_s`/`au_g_iad_e` retired.
- `blocks/imports.mod`: the M host's flow leg `diff(AU_IAD_L) − AU_G_IAD`; param `au_g_iad`
  retired. `imports.m`'s Σw·g_i/100 derivation is KEPT and re-pointed as a seam check
  against the dbase series.
- `data/build_dbase.m`: HISTORY `AU_G_IAD ≡ g_iad_s` (= m5.g_y/100, the SAME constant the
  IADv/IADE history recursion uses, in the same scope — the paired treatment; history
  bit-identical). `supply.m` seam-asserts the dbase series (1e-12).
- `parity/twin_baseline.m`: `opts.iad_dedrift_mode`, **DEFAULT 'bgp'** (INERT unless trend;
  registered in Check U S2 same edit): the projection sets `AU_G_IAD` = gder.AU_EFF_L +
  gder.AU_LSUP_L (FRACTION — no ×100) **and extends `AU_IAD_E_L` at the same rate** (the
  paired half: the level grows at exactly the rate the de-drift subtracts ⇒ `AU_IAD_E` ≡ 0).
  `'sample'` holds both at terminal — the pre-S2 behaviour, the failing control.
- Dims: **exo 110 → 111, param 684 → 681** (three constants, one reader each — verified);
  S02 same-session.

## §3 PREDICTIONS — written before any edit ran. Battery tag `S2A`.

| # | prediction | band | kill clause |
|---|---|---|---|
| P1 | projection `AU_IAD_E` = 0 EXACTLY (paired construction); `AU_IAD` = component dispersion only | IAD_E \|.\| < 1e-6; IAD \|.\| < 0.02 %/q | IAD_E ≠ 0 ⇒ the pairing broke — **REVERT**; IAD ≥ 0.05 ⇒ stop |
| P2 | g(AU_M) rises toward the target's own drift | 0.554 ± 0.02 (from 0.5405) | — |
| P3 | IMPT leg −0.0029 → **+0.045 ± 0.012** (the deduction gone, the imports drag gone) | — | — |
| P4 | **THE RULED DISCLOSURE**: VA drift ≈ +0.351 ± 0.012 ⇒ g(VA) ≈ 0.602; \|g(POT)−g(VA)\| **0.0342 → ≈ 0.047 ± 0.015** — RISES, attributed to the exposed g_qnm/non-homogeneity object; transition pair ≈ 0.051 ± 0.015 | wedge ≤ 0.08 | wedge > 0.08 ⇒ my attribution is wrong — stop and re-attribute; **wall (0.20) FAIL ⇒ REVERT** |
| P5 | economy pair moves < 0.01 from 0.0040 | stays < 0.05 wall | wall FAIL ⇒ **REVERT** |
| P6 | history/trend-OFF bit-identical (exo histories ≡ the retired constants); ratchets EXACT at pin (99/12/36); RBA1 leg class (values only, **0 flips, 0 verdict moves**); PILOT ALL PASS; **PF battery still ABORTS at AU_PQ** (the ruled standing state; the new gObs print records the five successful hosts' margins for the first time) | — | flip/verdict move ⇒ STOP; ratchet off pin ⇒ REVERT; a NEW abort (different host/leg) ⇒ stop and attribute |

**Controls:** NC-S2 — the seam probe under `iad_dedrift_mode='sample'` reproduces
`AU_IAD = −0.194` and `AU_IAD_E = −0.750 %/q` (± 0.02; the pre-S2 reads — the control
FIRES). C1 — the paired seam asserts (dbase exo ≡ m5.g_y/100; imports.m's derived
Σw·g_i/100 equals the same). C2 — the IAD_E exact zero (P1's first leg IS the
cancellation check). C3 — dims endo 317 | exo 111 | param 681; Check U PASS after the
same-session S02/tally updates.

**After (the ladder's hand-off, executed on success):** re-arm the sector wall TIGHTER at
new-measured×3 (predicted ≈ 0.14–0.15 < 0.20 — a tightening, session-executable with
disclosure) and re-measure the transition pair. **The one-rate demand-identity design
(g_c…g_m, g_qnm on the exogenized rate; delivers objective 3's ≈0.00) is written up as the
principal's next packet — NOT executed here.**

## §4 NON-NEGOTIABLES CARRIED
`dynare/` READ-ONLY. `theta_dem` LOCKED. Kills recorded as fully as landings. Units: every
row states its class (`AU_G_IAD` fraction/q — NO /100 bridge in its equations; `AU_G_WORLD`
%/q — /100 visible; the two exos are DIFFERENT unit classes and the declarations say so).

---

# RESULTS — battery `S2A` (2026-08-31), scored against the table above

| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | IAD_E 0 exact; IAD dispersion-only | **AU_IAD_E = −0.0000** (< 1e-4, the paired construction exact); **AU_IAD = +0.0012 %/q** (< 0.02) | **HELD** |
| P2 | g(AU_M) 0.554 ± 0.02 | **+0.5743 — the band's upper edge missed by 0.0003.** The content held (imports joined the g* cluster from 0.5405); the edge overshoot is the M_O target's own drift legs (its IAD_L leg drifts at Σw·g_j ≈ 0.558, plus the gap/S_GAP legs) — my band centred on au_m_abs·g* alone. Approximation error, attributed. | **HELD in substance; edge-missed** |
| P3 | IMPT leg → +0.045 ± 0.012 | **+0.0407** | **HELD** |
| P4 | THE RULED DISCLOSURE: wedge → 0.047 ± 0.015; transition ≈ 0.051 ± 0.015 | VA drift **+0.3479** (band 0.351 ± 0.012 ✓); wedge **0.0342 → 0.0386** (in band, better than centre); transition **0.0309 → 0.0351** (0.0009 below the band's lower edge — favourable). ⭐ **Dispersion D collapsed −0.0428 → +0.0017**: the remaining wedge is PURELY the READD non-homogeneity — predicted +0.0378 by desk arithmetic, measured +0.0386. **The attribution is confirmed to 0.001, and the one-rate packet now owns the whole residual.** | **HELD; attribution confirmed** |
| P5 | economy pair moves < 0.01 | 0.0040 → **0.0043** | **HELD** |
| P6 | history/trend-OFF bit-identical; ratchets at pin; RBA1 class; **PF still ABORTS** | Ratchets **EXACT** (99/12/36); **115 value moves, 0 flips, 0 verdict transitions**; PILOT ALL PASS; sweep 11 PASS + A GREEN + U (after the three Check-U-named prose updates), X 2 by design, W standing. ⛔⭐ **THE ABORT PREDICTION MISSED — FAVOURABLY: the PF battery ran to completion with ZERO aborts for the first time since S1A**, `PF PHASE-2: PASS`, all three PF reports FRESH (mtime-verified 17:29–17:30). The gObs instrumentation (landed this session under the same ruling) shows why: **AU_PQ's PF-path drift 1.4639e-02 → 1.2826e-02, wall distance 1.006 → 0.361** — S2's imports repair cooled the wage/price path and the S1A standing regression is HEALED, measured not asserted. ⚠ New thinnest-margin host: **AU_N at 0.622 of the wall** (target drift 3.81e-03 vs real 5.56e-03) — a LEAD, recorded not chased. | **HELD except the abort leg — missed favourably, attributed** |

**Controls:** C1 both paired seams asserted in-battery (`S2A_pilot.log:1446` supply g_y/100;
`:4874` imports Σw·g_i/100). C2 = P1's IAD_E exact zero. C3 dims **endo 317 | exo 111 |
param 681 | mod_sha1 6caf7d01fbcb** exactly as pre-registered; S02 + the Check-U-named
prose sites updated in-session. NC-S2 **fired to the digit** (−0.1945 / −0.7500).

**The hand-off executed:** both coherence walls RE-ARMED at new-measured×3 — economy
**0.05 → 0.013** (measured 0.0043), sector **0.20 → 0.116** (measured 0.0386) — tightening,
session-executable with disclosure; the probe re-run passes both.

**Disposition:** S2 **LANDED**. Objective 3 status: the triple reads **0.0043 / 0.0386 /
0.0351** with dispersion ≈ 0 — every remaining gap is the ONE named object (the READD
non-homogeneity: Σw·m = 0.4693 ≠ w_qn_nm = 0.5830 with `g_qnm` and the demand `g_j`
hardcoded at production's 0.75). Reaching the economy pair's ~0.005 class on the sector
legs requires the one-rate demand-identity design — **the principal's packet, drafted in
the next-session driver; the fenced §1.-227(4) ruling-out is premise-dead post-S1 but is
NOT re-opened without the ruling.**
