<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-07 -->
# ROW 2 (ledger 3.3b) — THE R8 ADMISSION MEASUREMENT (no battery, no MATLAB, no model change)
Tag: (none — measured from artefacts already on disk)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/probes/r8_admission_probe.py, dd_twin/probes/r8_admission_report.txt, research/model_build/dd_twin_port/lean/ROW_3.3b.md
Snapshot: research/model_build/dd_twin_port/lean/snap_3.3b/

## Object — what §1.-343 left unmeasured
§1.-343 refused R18(a) because the only relief is an **R8-block entry**, whose rationale is *"a twin
response under 5 % of certified in every state measured"* (`STANDING_CLAUSES.md:16`) — **UNMEASURED** for
`eps_ustar/RER` and `eps_pop_bar/RER`. Measured here from four archived states; no run needed. ⚠ **The
object is `twin_at_cert_peak / cert`, NOT the argmax** — validated at P4 against §1.-321's `+0.0516`.
⚠ **Read before this prereg** (declared, not hidden): every argmax, and L34A's three cert-peak values;
**unread — the cert-peak ratios for L35B, pre_4c_H3 and shipped**, which P1/P2/P3 predict.

## Edits
1. `dd_twin/probes/r8_admission_probe.py` (NEW) — per leg × state prints cert, `twin_at_cert_peak`, the
   ratio, BOTH lobes and `t1b_sign_ok`, and localises the flip by ported-row count; the 0.05 wall is
   **PARSED from STANDING_CLAUSES.md**, never typed. 2. `r8_admission_report.txt` (NEW) — the evidence.

## Predictions
| # | prediction (band) | what else would produce this number |
|---|---|---|
| P1+P2 | both `eps_ustar/RER` and `eps_pop_bar/RER` cert-peak ratio ≥ 0.05 in **every** state; min ≥ 0.20 | a ratio < 0.05 in some state ⇒ the twin genuinely does not carry the channel there, and R8 membership is arguable for that state |
| P3+P4 | ⭐ CONTROLS on `eps_pibar_au/RER`, the historical R8 member: it measures **≤ 0.05** in the SHIPPED state, and **0.0561 ± 0.002** at L34A | P3: if nothing passes the wall it is not a wall and P1/P2 prove nothing. P4: a different number ⇒ WRONG OBJECT, and P1/P2 measure something else |
| P5 | `cert` and `cert_q` identical across all four states, per leg | a moving certificate makes the cross-state comparison meaningless |
| P6 | the 0.05 wall is parsed from `STANDING_CLAUSES.md`; probe FAILS if the parse misses | a typed wall is trap 3 — derive it from the source it compares against |
| P7 | both lobes printed for every leg × state | trap 1: a decomposition printing two halves gets read as one half |
| P8 | shipped state: both legs `t1b_sign_ok = 1` (sign CORRECT); L35B: both `0` | if the shipped legs were already wrong-signed, the "the port breaks a working leg" reading is false and R18's upstream-prices attribution survives |

## VERDICT — 2026-09-07 (every number from `dd_twin/probes/r8_admission_report.txt`)
| # | MET? | evidence |
|---|---|---|
| P1+P2 | **MET** | `eps_ustar` min **0.7043** (14.1× the wall), `eps_pop_bar` min **0.7908** (15.8×); every state above the wall, both legs |
| P3 | **MET** | control passes the wall: `eps_pibar_au` SHIPPED **0.0046** < 0.05 — the wall is passable, so REFUSED carries information (report:C3) |
| P4 | **MET** | object ID: `eps_pibar_au` @L34A **0.051576** vs §1.-321's +0.0516 — MATCH (report:C4) |
| P5+P6 | **MET** | cert constant in all 4 states for all 3 legs (C5 ×3); wall **parsed** "5 %" from `STANDING_CLAUSES.md`, not typed (C6) |
| P7+P8 | **MET** | both lobes printed every leg × state; SHIPPED `t1b_sign_ok` **1/1**, L35B **0/0** |

**Clause line:** clauses 1–5 **NOT MEASURED** (no battery, no MATLAB, no model file). ⚖ **LAND as a
MEASUREMENT. R8 ADMISSION REFUSED, 0 of 2 legs eligible — INDEPENDENT of the mechanism question.**
Pins moved: none. 4 states measured, **3 distinct** (C7: pre_4c_H3 == SHIPPED). **What it settles:**
1. ⛔ **R18(a) is now REFUSED ON A MEASUREMENT, not on an absence of one.** §1.-343 refused it because
   the 5 % share was unmeasured; the *smallest* value anywhere is **14× the wall**, and the verdict is
   unchanged under the ARGMAX reading of the object too (0.77/6.7/13.8 and 0.82/7.3/15.4).
2. ⭐⭐ **THE FLIP IS LOCALISED TO ROW 3.3 ALONE — and that does NOT falsify R18.** Both legs are
   **sign-CORRECT at 70–79 % of certified on the shipped twin**; the ratio rises 0.70→1.12→10.68 and
   0.79→2.32→7.30 at 0, **3** and 4 ported rows (L34A carried 3.1+3.2+**1.3**, not 3.1+3.2), so the
   single row between the two ported states is **3.3, the `alpha_s_rlong` real long-rate differential**.
   ⚠ **An earlier draft read this as "the port creates the defect, so R18's premise is false". That was
   wrong and the verifier stopped it:** 3.3 is the one ported row that READS the twin's inflation
   response, so a flip arriving there is equally the signature R18's own prices mechanism predicts.
   The measurement localises the flip; it does **not** adjudicate whose defect it is.
3. ⭐ **The historical R8 member fails its own rationale too** — `eps_pibar_au` is under the wall in only
   **2 of 4** states (0.0046, 0.0046, 0.0561, 1.3821), supporting §1.-323's emptying and R16's default.

**Phase 3.** The park is NOT liftable by an R8 entry. The FX port must land **without** flipping these two
legs, or be **closed negative with this measurement as the reason** — a measured gate, not an unruled
question. R18's mechanism question (prices vs port) stays **OPEN and is the principal's**; row 3.3 is now
named as where to test it. **Next:** `5.1`, `4b-M1`, `3.8C`.
