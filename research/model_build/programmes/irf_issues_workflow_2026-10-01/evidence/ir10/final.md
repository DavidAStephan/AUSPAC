<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | written: 2026-10-07 (IR10.2 classification, final; numbers re-read from the IR10 comparator re-run, `disclosure_numbers.txt`) -->
# IR10.2 — the final classification of every FINDINGS item

**Classes:**
- **FIXED**: a built row removed it;
- **DISCLOSED**: a standing property, with a DISCLOSURES item;
- **RULED-AS-PROPERTY**: ruled a property, with no separate line needed;
- **GONE**: an instrument artefact, removed at IR1;
- **OPEN**: still to do.

Every row cites its ruling and evidence. Numbers are re-read from the IR10 comparator re-run (`research/comparators/comparator_overlays_2026-09-29/`,
suffix `ir10_`; 38 batches, 0 failed): `disclosure_numbers.txt`.

## M — model behaviour
| item | class | ruling / row | where it now lives |
|---|---|---|---|
| M1 productivity raises inflation after year 1 | DISCLOSED | R166 (price host's target-path price-level anchor, §1.-491/R85, inherited) | DISCLOSURES item 17 |
| M2 tightening's inflation boom-bust / price-level round trip | DISCLOSED | R166 (the same anchor) | item 17 |
| M3 forward-regime AUD jump and late depreciation | DISCLOSED | R167 (calibrated UIP 0.0185 + PPP cumulation) | item 18 |
| M4 term premium barely moves the AUD | DISCLOSED | R176 (no long-rate leg in the FX law; rlong port reverted §1.-417) | item 24 |
| M5 imported-fuel rise is expansionary | DISCLOSED; fix attempted and reverted | R174, R185, R187, R188; IR8.2 REVERTED (§1.-730); redesign parked at §4 item 4.12 | DISCLOSURES item 11 extended |
| M6 non-reversion / permanent effects | DISCLOSED | R172 (monetary plateau = the slow mode, item 13; sustained G = the N4.1 class) | items 13 and 7 extended |
| M7 two-lobed unemployment | DISCLOSED | R170 (the CES real-wage leg, N1.14b) | item 16 widened to every shock |
| M8 world demand: no impact-quarter export effect | DISCLOSED | R176 (inherited lagged timing; the contemporaneous coefficient insignificant) | item 25 |
| M9 dwelling spike on the fuel shock | DISCLOSED | R174/R188 (M5's family; IR8.1's (b) cut it 40 % in scratch, not built) | item 11 extended |
| M10 investment bottoms before an announced hike (MCE) | DISCLOSED | R172 (the user cost reads the forward 10-year) | item 21 |
| M11 long-rate anomalies in R0 | FIXED (instrument) + DISCLOSED | R169: C8 fixed at IR5.1 (§1.-721); the R0 10-year's impact zero and late flip are the insulated belief VAR's properties | item 20 |
| M12 VA price vs the GDP deflator | DISCLOSED | R177 (the nominal discrepancy absorbs ~half the VA rise on impact) | item 26 |
| M13 fiscal arms' first-quarter jumps | DISCLOSED | R177 (a deflator composition effect + the wage-bill and G-netting legs) | item 26 |
| M14 cost-push: other panels | DISCLOSED `[inferred]` | IR2.D4 placed the dwelling panel in M9's family (R174), the late business-investment rise under item 10 (UC1's trace) and the real-wage swing under M7 (R170). ⚠ No ruling names M14 explicitly. | items 10, 11, 16 |
| M15 a consumption shock lowers potential | DISCLOSED | R172 (transitory capital crowd-out) | item 22 |
| M16 the rule reacts a quarter late | DISCLOSED | R168 (the reference's MARTIN lagged rule) | item 19 |
| M17 consumption falls under a held-rate G expansion | DISCLOSED | R173 (`AU_HH_YPOT` nets G's non-market content, inherited) | item 23 |
| M18 the nominal-held FX arm does not revert | GONE | IR1.7: an instrument artefact (C1); window-held GDP @99 ≈ 0 | — |
| M19 real-gap state vs price-deflated RER under a long nominal hold | DISCLOSED | R175 (measured at IR2.D5) | item 14 extended |

## C — the comparison instrument
| item | class | ruling / row |
|---|---|---|
| C1 the nominal-held conditioning's permanent real gap | FIXED (instrument) | R160/R161/R164: window pins; the window arm is the main nominal-held line (IR1, §1.-719) |
| C2 `rulefix_fxfix` did not hold the fiscal rule | FIXED (instrument) | IR1 fiscal hold, FISC-HOLD token (§1.-719) |
| C3 shock sizing mismatches | FIXED (instrument) | IR1 re-sizing (§1.-719) |
| C4 variable definitions | FIXED (instrument) | IR1.4 variables (§1.-719) |
| C5 display and conditioning presentation | FIXED (instrument) | IR1 overlay redraw (§1.-719) |
| C6 README statements wrong or stale | FIXED | IR1 README section; superseded sentences marked (§1.-719) |
| C7 DISCLOSURES gaps | FIXED | IR10.4: items 7, 11, 14 and 16 extended; items 17–28 added (28 items, each owned, Check SCN S2 PASS) |
| C8 rule-off holds mirrored 1:1 into the belief partner | FIXED (instrument) | R169, IR5.1 (§1.-721); the scenario tool is not exposed (IR5.2) |

## F — forecast evaluation and tools
| item | class | ruling / row |
|---|---|---|
| F1 the unemployment launch dive | FIXED in part + DISCLOSED | R171 → R184/R186: IR6.2 LANDED (§1.-729); the T0 h1–h4 unemployment RMSE halves; the momentum effect and the Q8 re-timing are disclosed (item 6) |
| F2 backward-solver fragility | FIXED (tool) | R180, IR4.2 (§1.-727): `twin_simul_bw` fallback. The post-COVID T2 builds' own divergence is a new finding (§1.-727) |
| F3 `AU_REST_DEM` ≤ 0 | DISCLOSED | R178 (not built); item 27 |
| F4 `AU_IG` one quarter late | DISCLOSED | R178 (fix designed, `evidence/ir2/E3`; not built); item 27 |
| F5 the conditioning loop's unit step | FIXED (tool) | R181, IR4.3 (§1.-727) |
| F6 the masked Newton error | FIXED (tool) | R182, IR4.5 (§1.-727) |
| F7 WALL 1 on `AU_S_GAP` post-COVID | FIXED (gate instrument) | R183, IR4.5 (§1.-727) |
| F8 the nominal layer's reference year | DISCLOSED | R179; item 28 |
| F9 standing residual wedges | DISCLOSED + PARKED | R179; register §4 items 4.10 and 4.11 |
| F10 the forecast skill pattern | context | IR10.3 re-check (`T0_recheck.md`) |

**OPEN: none in this programme.** Parked: §4 items 4.10, 4.11 and 4.12.

**New finding outside the inventory** (§1.-727): six post-COVID T2 builds' own no-shock paths diverge under every solver. It is reported,
not built on.
