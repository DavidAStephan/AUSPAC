<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-06 (IR1.7) -->
# IR1.7 — re-score of every finding on the IR1 instrument

**Numbers:** `rescore_numbers.md` (tools/rescore_ir1.py; `L169A | IR1` per regime and per FX convention: the arm as named, `_neer` =
the full-horizon nominal pin, R161 (b); `_neerw` = the window pin, R161 (a)). The IR1 CSV is
`research/comparators/comparator_overlays_2026-09-29/auspac_ddform.csv` (merged FRESH from the `ir1_*` batches, 84 arms, 242 arm × regime cells:
R0 80, MCE 83, HY 79; every forward cell's solver residual ≤ 1.95e-13 against the 1e-10 wall; nominal pins ≤ 9.9e-07 and G pins
≤ 9.5e-07 against 1e-06; the fiscal hold leaves every held instrument at 0.0; two MCE joint-pin arms needed a cap of 16 forward
iterations and were re-run in `ir1_mce_REP`). The L169A CSV is `asis_L169A/auspac_ddform_L169A_asis.csv`. Every number below is
`[stated]` from those files; h = 0 at impact.

**Verdicts.** SURVIVES = the finding holds on the IR1 instrument (numbers unchanged or in the same direction); CHANGED = holds, with new
numbers the IR2 row must use; GONE = an artefact of the instrument. Only SURVIVES and CHANGED go to IR2.

| id | verdict | on the IR1 instrument | IR2 row |
|---|---|---|---|
| M1 | **CHANGED (larger)** | Re-sized to potential +1 % on impact (C3, scale 1.517), the CPI y/y path is −0.22 @2 then **+0.21 @7** (R0), −0.22 / +0.22 (HY), −0.16 @1 / +0.17 @6 (MCE); the same on the nominal- and window-held arms (+0.22..+0.23). Linear in the size: the sign pattern is unchanged in every regime and every FX convention. The paper's own lobe at this size: −0.19..−0.21 at h = 5–7. FR-BDF 5.2.7's phased arm: +0.04 @11 (unchanged). | IR2.A1 |
| M2 | SURVIVES | Endogenous arm, untouched by IR1: CPI y/y overshoot +0.156 @20 (R0) / +0.177 (HY) / +0.107 @17 (MCE); price level +0.091 @30 (R0). | IR2.A2 |
| M3 | SURVIVES | Untouched: nominal FX +0.244 (HY) / +0.267 (MCE) at h = 0, trough −0.085 / −0.123 at h ≈ 37–40. | IR2.A3 |
| M4 | SURVIVES | With the ECB-BASE fiscal hold: nominal FX max +0.073 (R0) / +0.041 / +0.029; TOTAL investment −1.435 / −1.412 / −0.760 (paper total −0.60); business investment −2.32 / −2.26 / −1.27. | IR2.D2 |
| M5 | SURVIVES | Fuel 8q: consumption +0.048 @2 (R0/HY), +0.013 (MCE); GDP +0.040 @3; identical under every FX convention. Sustained: consumption −0.017..−0.028 @99. | IR2.D1 |
| M6 | **CHANGED (slightly larger)** | With G now PINNED at +4.373 in every regime (it had drifted to 3.88–4.21), sustained G at h = 99: output gap +0.56 / +0.55 / +0.73, potential −0.20 / −0.65 / −0.41, policy rate +0.45 / +0.43 / +0.36. The window-held arm gives the same. The G drift was not the cause; the property is the model's. `mon_100bp` consumption @40 −0.297 / −0.348 / −0.239 (untouched). | IR2.C1 |
| M7 | SURVIVES (productivity row CHANGED by C3) | Cost-push u −0.40 @5 → +0.30 @10 (R0); investment u −0.44 → +0.49..+0.52 @14; fiscal ρ0.9 +0.18..+0.20 @13; ECB-MC TP employment −0.52 @12 → +0.39..+0.42 @29 (fiscal hold: second lobe −0.03); productivity employment −0.47 @7 → +0.24 @12 (×1.52 by C3). | IR2.B1 |
| M8 | SURVIVES | Exports at h = 0: 0.000 (real-held), +0.005..+0.045 (nominal-held), every regime. | IR2.D3 |
| M9 | SURVIVES | Fuel 8q dwelling +0.322 @3 (R0/HY), +0.228 (MCE). | IR2.D4 |
| M10 | SURVIVES | Anticipated rate, business investment before the move: −2.12 @15 (MCE) / −2.06 @18 (HY); nominal-held −2.19 / −2.23; window-held −2.17 / −2.21. Against the paper's own Full-MCE line −1.18: ≈ 1.8×. | IR2.C2 |
| M11 | SURVIVES | R0 10-year +1.41 @16 on every FX convention (rate held 16 q, fiscal hold now on); HY/MCE 0.000 @16. | IR2.A5 |
| M12 | **CHANGED (re-framed)** | FR-BDF 5.2.6 is now read on the like-for-like object, the VA price (FR-BDF's "GDP deflator" is its value-added price): VA inflation +1.00 @0, peak +1.07 @1 against the paper's +1.02 / +1.59 — the "≈ 3.8× understated" reading for 5.2.6 was the wrong object (GONE as a magnitude finding). The ACCOUNTING question survives: sizing ECB-BASE D.9 on its stated GDP-deflator +1 pp needs VA inflation **+3.58 pp ann.** (R0; +3.58 HY, +3.60 MCE), i.e. the expenditure-side GDP deflator passes through 0.28 of a VA-price move. | IR2.E1 |
| M13 | SURVIVES | Fiscal ρ0.9: GDP-deflator −0.074 @0 / +0.175 @1 (R0/HY); consumption +0.118 @1 / −0.055 @2 (R0/HY); MCE has no consumption jump (−0.012 @1). | IR2.E2 |
| M14 | SURVIVES | Cost-push: business investment +0.24 @14 (R0/HY), +0.12 (MCE); dwelling +0.56 @3 → −0.50..−0.55 @8; wage/productivity +0.40..+0.43 @9. | IR2.D4 |
| M15 | SURVIVES | Potential @40 −0.016 / −0.026 / −0.012. | IR2.C3 |
| M16 | SURVIVES | Policy rate 0.000 at h = 0 in every regime (both rule feedback terms are lagged, IR0.4); investment-shock peak +0.33 @10 (R0/HY), +0.21 @5 (MCE). | IR2.A4 |
| M17 | **CHANGED (smaller; survives)** | With ECB-MC's fiscal rule now held (C2): consumption trough −0.26 @15 (R0/HY; was −0.38), −0.30 (MCE); total investment −0.19 @11 (was −0.39), −0.07 (MCE); price level +0.31 @8 → +0.24 @15 with the gap at +0.74..+0.77. About a third of the consumption shortfall and half of the investment shortfall were the live stabilisers; consumption and investment still move against the papers (+0.94..+1.55, +3.4..+5.6) and prices still fall from h = 8 to 15 with a positive gap. | IR2.C1 (with M6) |
| M18 | **GONE (instrument, C1)** under R161 (a) | Window-held: GDP @99 −0.012 / −0.010 / +0.005, real-gap state −0.45..−0.48, exports revert. It persists only under the 100-quarter nominal pin (b): GDP @99 −0.46 / −0.41 / −0.50, gap state +10.8..+11.05. | none |
| C1 | **tail GONE** under (a) | World demand (REBASE Fig 14): real-gap state @99 −4.25 (b) → +0.10..+0.12 (a); output gap @99 +0.16..+0.20 → 0.00; cost-push gap state +0.25 → −0.01. The in-window effect of holding the nominal rate stays (GDP peak +0.89..+0.96 window-held, +0.91..+0.98 full-held, +0.67..+0.69 real-held): that difference is the papers' convention, not an artefact. | — |

## New finding from the IR1.4 objects (M19, MEDIUM) `[stated]`

Under the 100-quarter nominal pin (b), the twin's real-exchange-rate gap STATE `−(AU_S_GAP + AU_S_BAR)` and the price-deflated real
exchange rate `−(AU_PCM_AUD_L − AU_PQ_NM_CYC)` (the PPP object of `AU_E_L`, new in IR1.4) DIVERGE: on the 8-quarter FX arm at h = 99
the state is **+11.04 / +11.05 / +10.82** (R0/HY/MCE) while the price-deflated rate is **−0.28 / −0.29 / −0.31**. Holding `dE_L` forces
`ΔS_GAP` to absorb the PPP correction every quarter (README "Re-run with the NOMINAL exchange rate held"), so the state accumulates
while relative prices have already adjusted; exports read the STATE (`AU_X_NR` :2741, `AU_S_GAP*au_x_fx`), which is why GDP stays
−0.46 at h = 99. In normal operation (the law live) the two agree to 0.1 (real-held arm: −0.07 vs +0.04). Relevance: any scenario that
holds the NOMINAL rate for long (DISCLOSURES line 14, R150's "real-gap meaning of a scenario exchange-rate path"). Classification
(instrument-only / disclosure / specification) is put to the principal with R161's (a)/(b) choice; FINDINGS.md gains M19.

## What goes to IR2

All M findings except **M18** (GONE). Changed numbers for **M1, M6, M7 (productivity row), M12, M17** above replace FINDINGS' L169A
numbers in the IR2 memos. M17 joins IR2.C1 (consumption and investment under a held-rate G shock). M19 waits on the principal.
