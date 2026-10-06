<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: c869f8f5 | twin mod_sha1 (pre-row, clean base): 8f25e86b9284 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-13 -->
# ROW 8.4 — UIP on the insulated belief states; the Q1 shortcut retired
Tag: L71A · Clauses: `dd_twin/aux/STANDING_CLAUSES.md` @ `888e3fbdd1` (v3)
Script: `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_3_2b.py`, **unchanged** — 6 anchors in `financial.mod`,
8 in `financial.m`, **all 14 dry-run against HEAD and matched** before `--apply`.
Files: `dd_twin/blocks/financial.mod`, `dd_twin/blocks/financial.m` (+ the generated joints).
Snapshot: `research/model_build/dd_twin_port/lean/snap_8.4/` — **bytes**, not just hashes (row 8.1's lesson 2).

## ⭐⭐⭐ WHY THIS ROW IS UNBLOCKED TODAY, AND IT IS MEASURED, NOT ARGUED
The ledger blocks 8.4 "on 8.1, by `ROW_3.2b.md`'s OWN verdict". That verdict's kill list has
**exactly two entries**, and both are production-certificate sign flips (`t1b_sign_ok` 1 → 0):

| leg | before | after |
|---|---|---|
| `eps_ustar / real_exchange_rate_pct` @Q10 | +0.02676 | **−0.00061** |
| `eps_pop_bar / real_exchange_rate_pct` @Q11 | +0.02615 | **−0.000083** |

**`class_bands.txt` v2 declares both arms out of scope, explicitly and by name:**
```
#NOBAND eps_ustar   | ALL | no class source publishes a NAIRU shock; D §1 has no table for it
#NOBAND eps_pop_bar | ALL | no class source publishes a population shock; D §1 has no table for it
```
`ALL` — every leg of both arms. And **neither arm appears anywhere in the `L70R` scoreboard**
(grep count **0** across the whole `.done`), so neither enters D3's 120 sign tests.
⇒ **clause 3′ does not test the legs that killed 3.2b.** This is not a waiver and not a new ruling:
it is the acceptance reset working exactly as designed — driver §0 cause 1 names **3.2b** as one of
the six economically sound ports the old clause set reverted, and §2 replaced production's
certificate with the class consensus precisely so that a leg no comparator publishes cannot kill.
⚠ **The two flips are still PRINTED** as clause-3′ warnings with `#NOBAND` as the stated reason, and
they remain real movements away from production's certificate. Nothing here says they are good.

**Two further obstacles are already gone, neither by anything done today:**
- `fx_q1_pos_pin` — §1.-384 called the re-pin "the principal's" and §1.-403 confirmed R25/R25a/R30
  grant it, UNSPENT. **R49 has since made that pin a DISCLOSURE ratchet**, so no re-pin is needed.
- the `apply_3_7.py` / `apply_3_2b.py` **anchor conflict** (3.7 inserts its exogenous block where
  3.2b expects `AU_TAU_CIT_GAP\n;\n`) arises only in a JOINT build. **8.1 is reverted, so 8.4 builds
  SOLO and the conflict does not exist.** All 14 anchors verified against HEAD.

## ⭐ AND UNLIKE ROW 8.1, THIS ROW'S CLASS EXIT CAN ACTUALLY BE SCORED
8.4's exit is `eps_i / real_exchange_rate_pct`, **band −2.4..−0.4** — a banded, class-signed cell.
Today (L70R clean base): R0 **−0.1270** / MCE **−0.1282** / HY **−0.1047**, all **OUTSIDE**, about
**3× below the floor**. §1.-414 found 8.1's three named exit cells carry no band at all (row 11.9);
this one does, so the row can pass or fail its own exit on the criterion the programme actually uses.

## Predictions
| # | prediction (falsifiable, in the instrument's units) | what a miss means |
|---|---|---|
| **P1** | the build reproduces 3.2b's measured payload: R0 `eps_i/RER` at the certified quarter moves **−0.127 → ≈ −0.48** (3.2b measured −0.481, 36 % of certified). 14 anchors matched; `dynare/` clean | a different number means this is not 3.2b's port and none of its evidence transfers |
| **P2** | ⭐ **THE CLASS EXIT: −0.48 lands INSIDE the −2.4..−0.4 band**, so D2 INSIDE **rises** in at least R0 | if it lands at −0.39 or shallower the payload is real but the exit is missed — **disclosed OUTSIDE with cause**, driver §4's Phase-8 stop rule, the phase continues |
| **P3** | clause 3′ reports **no NEWLY LOST class sign** from the two permanent-supply RER legs; they print as WARNINGs with `#NOBAND` as the stated reason | if 3′ kills them anyway, the `#NOBAND … ALL` rows are not being read and the clause is still production's |
| **P4** | ⛔ **THE REAL RISK, AND IT IS A CLAUSE-1 WALL.** §1.-382 measured the retired shortcut `−au_s_uip·AU_I10Y_GAP` as **100 % of Q1 FX**, and row 8.2's own kill is `fx_ok` false in both regimes because a *lagged* 10y empties Q1. 3.2b replaces the shortcut with a **contemporaneous** PV literal, so Q1 FX should survive — **predicted `fx_ok` true in all three regimes**. **A miss here is a REVERT and this row says so in advance**; no window, tolerance or pin is touched on either branch |
| **P5** | ⭐ **THIS IS THE FIRST LIVE `.mod` ROW SINCE ROW 11.7 LANDED, SO IT TESTS 11.7's FIX.** `class_table_probe` P5 must read **PASS** while its own printed `[tree state] … clean vs HEAD` reads **0** — i.e. the retired conjunct is exercised and the control no longer fails by construction | if P5 still FAILs, 11.7's repair is incomplete and its landing verdict was wrong |
| **P6** | clause 1's other walls hold: PILOT, BGP all three pairs, PF E2/E3, D1, the three monetary exhibits' TIER 1; clause 6 no NEW 2×-edge cell | |

## VERDICT — battery `L71A` (2026-09-13)
| # | MET? | evidence |
|---|---|---|
| P1 | **MET** | 14/14 anchors; R0 exchange-rate peak **−0.493134 % @Q7** (3.2b measured −0.481) against certified −1.3200 @Q8. `dynare/` clean |
| P2 | ⭐⭐⭐ **MET IN ALL THREE REGIMES — THE CLASS EXIT** | `eps_i/real_exchange_rate_pct`, band **−2.4..−0.4**: R0 **−0.4931 @Q8 INSIDE** · MCE **−0.4951 @Q7 INSIDE** · HY **−0.4931 @Q7 INSIDE**, from −0.127/−0.128/−0.105 all OUTSIDE. **D2 rises +2 / +2 / +2** (12→14, 13→15, 15→17) — the programme's largest class-conformance gain, and the first in all three regimes at once |
| P3 | **MET** | **D3 PASS**, no newly lost class sign. The two `#NOBAND … ALL` arms did not kill, exactly as the unblocking argument predicted |
| P4 | **MET** | `fx_ok` **true in all three regimes** (R0, PF, HY). ⚠ **Disclosed:** the non-gating diagnostic `strict all(irf_s(1:12)<=0)` is now **false** — Q1 is `+4.171e-05` (R0) / `+3.511e-05` (HY), positive dust confined to Q1, which R10-P's form licenses. ⭐ **Production's own `s_gap(Q1)` is +3.735e-05**: the twin's Q1 was ~1000× production's and is now **production's own value** |
| P5 | ⭐⭐ **MET — AND IT IS ROW 11.7's LIVE TEST** | `P5 PASS` with its own `[tree state, PRINTED not walled] those csvs clean vs HEAD: **0**`. The retired conjunct is **exercised** and the control passes; under the old form it would have read FAIL and tripped clause 4. **11.7's landing verdict is confirmed by the first live `.mod` row after it, as pre-registered (Q4).** |
| P6 | **MET except the HY exhibit** | PILOT ALL PASS · BGP all three pairs · PF E2/E3 ALL WALLS PASS · D1 PASS · Check H PASS · clause 6 **NEW 0** · R0 TIER 1 **true** · PF TIER 1 **true**. ⛔ **HY monetary exhibit VOID** — below |

**Clause line (v3):** 1 **clean** · 2 disclosure, and it **IMPROVED** (Check Z 41 → **40**; the
production-parity ratchet fell) · 3′ **PASS** · 4 ⛔ **TRIPPED** · 5 clean (Check H PASS) · 6 clean.
⚖ **STOP** — clause 4's own written consequence is STOP, not REVERT (§1.-374). **The row is reverted
anyway**, bit-identical, so that the guard repair below cannot be said to have rescued it.

### ⛔ CLAUSE 4: TWO CONTROLS FAILED, AND NEITHER INDICTS THE MODEL
The HY exhibit **completed** — it ends with its own Q200 line, no abort anywhere — so this is **not**
§1.-414's truncation. Its own printed legs: `WALL fx_ok … : true`, `fx_phase_ok (HY) = true`,
`employment FALLS : true`, `C-H4 … real t1_ok = true`, `C-H9 : true`. **No economics leg failed.**

**(a) C-H1 — a negative control whose PREMISE this row falsifies.** Its two clauses:
```
independent recomputation = 0.038652049799 vs script's 0.038652049799 |diff| = 0.000e+00 : true
SEEN TO FAIL on the printed W=1:60 sub-path: ratio_W = 0.038652049799, differs from the
   full-path ratio by 0.000e+00 (must exceed 1e-12)                                    : false
```
The real test **passes**. The "seen to fail" clause demands the `W=1:60` sub-path ratio **differ**
from the whole-path ratio — which is only true while the hump lies **beyond Q60**. Row 8.4 moves the
HY hump to **Q36**, inside the window, so the two ratios are identical **by construction** and the
control can no longer fire. ⛔ **Its pass condition encodes an incidental property of yesterday's
model, not a property of the instrument** — the third instance of that exact pattern today, after
row 7.4's frozen model hash and row 11.7's parity-to-HEAD conjunct.
⚠ **And the direction is the point:** the control reads as a failure the fact that the FX reversal
moved from the deep tail into the near term. The same movement flips the exhibit's own Q200
classification TERMINAL-ARTEFACT → **PHASE-PROPERTY**.

**(b) C-H2 ×2 — ⛔⛔ MY FIRST READING OF THIS WAS WRONG AND IS CORRECTED HERE BEFORE ANYTHING WAS
SPENT ON IT.** I wrote that C-H2 was a second blocker payable by R25/R25a/R30, and set out to arm
that licence. **`ch2` never sets `void`.** It is computed at `hyb_monetary_irf.m:744` and appears in
none of the twelve `if ~chX, void = true` lines — it is a **pure disclosure**. The committed
clean-base report settles it from the other side: there `C-H2 (fx_q1_pos_pin.txt) : false` **while**
`HYB PARITY … : TIER 1 STRUCTURAL WALLS PASS` — **already false, exhibit not void.**
⇒ **C-H1 was the SOLE cause of the VOID**, and **R25/R25a/R30 stay UNSPENT**. I read a control's
prose and inferred a gate instead of checking which controls set the flag — the mechanism a claim
must rule out, again. Kept in full because it was nearly acted on.
⚠ **What survives of it, as a filed observation and not a blocker:** R49 demoted these two pins from
gating ratchets to disclosures, and `C-H2` reads the same pin files and still demands
**pin == measurement**. On this row `fx_phase`'s HY measurement *shrinks* 0.2434 → 0.0387 — which the
no-grow ratchet welcomes — and C-H2 still reads false. It costs nothing today because C-H2 does not
gate. **Filed as row 11.11**, not ruled.

**(b-superseded) the original paragraph, kept as the record —** Both demand the pinned
field **equal** the printed measurement to 1e-12; this row moves both measurements, which is its
payload. ⚠ **R49 demoted these two pins from gating ratchets to DISCLOSURE ratchets — and the report
shows that working** (`⚖ R49 DISCLOSURE RATCHETS … NEVER gating`). **But C-H2 is a CONTROL reading
the same pin files, and R49 did not reach it**, so the pin no longer gates through the ratchet and
still gates through the control. The run can pay it: `DD_TWIN_REPIN="fx_q1_pos_pin.txt"` has **the
run** write the row (`repin_ruled_row.m`, §1.-375's machinery).
⚖ **The licence exists, is scope-matched and is UNSPENT:** **R25** grants one adjudicated
`FX_Q1_POS_PIN` re-pin for row 3.2 *"extended to the stage that replaces the UIP term"* (R0+PF),
**R25a** is its machine token, **R30** grants the HY row on M0's own ground — *100.0427 % of HY's
`irf.S(1)` sits on `−au_s_uip*AU_I10Y_GAP`*, **the very term this row retires**. **R42's own
falsifier is met**: *"a 3.2-shaped stage whose clause 3 PASSES, leaving the FX-Q1 pin as the only
obstacle — R25's one-shot then decides it and this ruling is silent."* Clause 3′ **passes** here.
⛔ **NOT SPENT ON THIS BATTERY.** R25's text scopes it to *"3.2's **landing** battery only"*, and
C-H1 would have voided the exhibit regardless — arming it here would spend a one-shot licence into a
run that still cannot adjudicate.

### ⚖ DISPOSITION, in the order §1.-374 requires
1. **Row 8.4 REVERTED** and verified bit-identical (bytes in `research/model_build/dd_twin_port/lean/snap_8.4/`).
2. **Then** C-H1 repaired as its own instrument row **11.10** — after the revert, so it cannot have
   rescued this row. Its fix is **not** exercisable on the clean base (there the hump *is* beyond
   Q60 and the control passes), exactly as row 11.7's was not; the re-run is what tests it.
3. **Then** 8.4 re-applied and re-run as **`L72A`**. ⛔ **NO re-pin armed and NO licence spent** —
   R25/R25a/R30 remain UNSPENT, per the correction in (b). If C-H1 was the sole cause, the HY
   exhibit adjudicates and every clause is then clean; if it was not, the re-run says so.

---

## ⚖ LANDING VERDICT — battery `L72A`, 2026-09-13. **ROW 8.4 LANDS.**
The C-H1 attribution was **correct and is now confirmed by the run**: with row 11.10's repair and
**nothing else changed** — no re-pin armed, no licence spent, the port byte-identical to `L71A`'s —
the HY exhibit **adjudicates**:
```
[live path, PRINTED not walled] W=1:60 ratio = 0.038652049799 vs full-path 0.038652049799
   -> this path is VACUOUS (hump inside W -- EXPECTED, not a fault)
C-H1 : true
HYB PARITY (§6.3 monetary, hybrid-PF vs certified R1/R2): TIER 1 STRUCTURAL WALLS PASS
```
The re-apply reproduced `L71A` **to the digit** (R0 peak −0.493134 @Q7), so the revert/re-apply
cycle moved nothing.

**Clause line (v3): 1 clean · 2 disclosure, IMPROVED · 3′ PASS · 4 clean · 5 clean · 6 clean.**
`THREE-REGIME SCOREBOARD: NO KILL.`

| D-line | result |
|---|---|
| D1 solves | **PASS** |
| D2 class conformance | **DISCLOSED — 14/39 R0 (+2) · 15/39 MCE (+2) · 17/39 HY (+2)**; 2×-edge NEW **0**; every OUTSIDE cell carries a CAUSE |
| D3 class sign | **PASS** |
| D4 regime ordering | **PASS** |
| D5 walls | **PASS** — all three monetary exhibits TIER 1 True; only W3e open, ratcheted and pre-existing |
| D6 disclosure | DISCLOSED |

⭐ **THE CLASS EXIT, MET IN ALL THREE REGIMES** — `eps_i/real_exchange_rate_pct`, band −2.4..−0.4:
`−0.4931 @Q8 INSIDE · −0.4951 @Q7 INSIDE · −0.4931 @Q7 INSIDE`, from −0.127 / −0.128 / −0.105 all
OUTSIDE. **D2 rises by 2 in every regime at once — the first time in the programme.**

⭐ **Production parity IMPROVED as a by-product**, which is worth recording because the acceptance
reset stopped scoring it: **Check Z 41 → 40** and **Check C FAIL(1) → PASS**.

**Disclosures carried into the landing, none of them a wall:**
- the non-gating diagnostic `strict all(irf_s(1:12)<=0)` is now **false**: Q1 is `+4.171e-05` (R0) /
  `+3.511e-05` (HY), positive dust confined to Q1, which R10-P's form licenses. ⭐ **Production's own
  `s_gap(Q1)` is +3.735e-05** — the twin's Q1 was ~1000× production's and is now production's value.
- the R0 exhibit's TIER-3 comparator count goes **6 of 7 → 7 of 7 outside band**: dwelling investment
  crossed its reference band (relative peak miss 0.0036 → 0.0539, peak −0.9086 → −0.9541 against a
  certified −0.9053). **TIER 3 blocks nothing since §1.-120.**
- `C-H2` reads false on both pin files (it did on the clean base too) — a **pure disclosure**, filed
  as row **11.11**; **R25/R25a/R30 remain UNSPENT.**
- the HY Q200 classification is **PHASE-PROPERTY** (the hump moves to Q36), a second regime
  corroborating §1.-407.
- **OWED, as every landing owes:** Check U FAIL and Check Q 5 → 10 hard-stale are the standard
  between-landing-and-re-pin state; the D2 INSIDE ratchet is re-pinned to 14/15/17 by hand
  (`check_three_regime.py --repin`, which the battery never does).
