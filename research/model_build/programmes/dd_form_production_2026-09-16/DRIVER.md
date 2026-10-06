# DRIVER — the dd-form production model (Phases N0 · N1 · N2 · N3 · F · E · D), 2026-09-16

> ⚠ **SUPERSEDED FOR PHASES, SEQUENCE AND EXITS — 2026-09-19, register §1.-468 (R70: T = 200).** The driver is now `research/model_build/programmes/dd_form_production_2026-09-16/WORKFLOW_TO_DECLARATION_2026-09-19.md` (phases W0 · N2 · N1r · N3 · F · E · D). This file's **Instruments** table stands; its phase table's T = 400 and exits are history. R68's order (N2 before N1.1) carries.


<!-- ledger: research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md, phase "N0–D" (Check O). Charter ruling: register §1.-452.
     Supersedes research/model_build/dd_twin_port/WORKFLOW_dd_twin_THREE_REGIME_PRODUCTION_2026-09-12.md for PHASES AND EXITS; that file's §3
     (the three-regime architecture and the three bounding devices) stays authoritative for architecture. -->

**The charter** is `prompt.md` in this folder (the principal's brief verbatim, §0) and the ruling that adopted it is register
**§1.-452**. This file is the ledger's authority for what a phase must show to exit. The prompt is the authority for *why*.

## The standard (three tiers, not the same kind of test)

| tier | line | blocks how |
|---|---|---|
| EXACT | **D0** long-run neutrality — LR1 population, LR2 participation / hours / NAIRU / efficiency, LR3 temporary shocks, LR4 permanent target | wall in every regime; a NEW failure kills; standing failures OPEN with an owner in `dd_twin/aux/lr_pin.txt` |
| BALLPARK | **D2′** plausibility (R58), **D3** class sign (clause 3′ + R50/R54/R59), **D4** anticipation (HY/MCE) | walls; the inside-band count and D2c are printed disclosures with no target |
| FEATURES | the §6 feature list (Phase F), Check C re-based to features | an ABSENT-live feature needs a DATA-BLOCKED or OUT-OF-CHARTER ground |

Harness walls (W1/W2/W3a–e, E2/E3, TIER-1 monetary sign, BGP, PILOT, identity residuals) are unchanged and stay walls (D1, D5).

## Instruments

- `dd_twin/probes/run_lr_probe.m` → `lr_probe.m` → `dd_twin/probes/lr_neutrality_report.txt` (14 arms × R0/MCE/HY at T = 400,
  deviations at T/2 and T). Runs after the class table in `run_step.sh` (it parses the class table's normalised impulses).
- `dd_twin/aux/check_lr_neutrality.py` (self-test 10/10) — D0; recomputes every verdict from the printed numbers.
- `dd_twin/aux/check_three_regime.py` (self-test 22/22) — calls D0; exit token `EXIT CONDITION MET (charter §13) -- D0-D5 PASS`.

## Phases and exits

| phase | object | exit |
|---|---|---|
| **N0** | measure the exact tier on the `L96B` model; no model change | the first `lr_pin.txt` from a battery token, every LR wall's state per regime |
| **N1** | LR1/LR2: **GDP rebuilt as production's supply-built object (R66, §1.-453)** first; then MCE settling, capital overshoot, and whatever remains (the `theta_dem` reopening of §1.-452 item 3 is measured, not presumed — production itself runs `theta_dem = 0`) | LR1 and LR2 PASS at ±0.05 (R67) in all three regimes; D2′/D3 not degraded; harness walls green |
| **N2** | LR3: NFA stock with a stabilising RER response (row 8.1 in ECB-MC/FR-BDF form), fiscal debt rule, anything N0 shows parked | LR3 PASS on every temporary arm in all three regimes |
| **N3** | LR4: the ECB-BASE eq.(48) Fisher intercept, anchoring under three regimes | LR4 PASS; D2′/D3, E2/E3, D4 hold |
| **F** | the feature port (external block, spreads, energy imports, per-industry template, Check C's ABSENT-live list) | no ABSENT-live feature without a ground; every feature row scored on D0 first |
| **E** | re-estimation on the final structure; re-mint companions; class bands for the new arms | D0 PASS; D2′ and D3 PASS in all three regimes; OUTSIDE causes disclosed; guard sweep PASS or by-design |
| **D** | declaration from a battery token; RDP §11 regenerated; cutover ruling; `au_pac.mod` banner-marked | charter §13 |

Working rules: prompt §9, verbatim, every row. Row ids: `N0.x`, `N1.x`, `N2.x`, `N3.x`, `F.x`, `E.x`, `D.x`, each named in
`SYNTHESIS_AND_WORKFLOW.md` Addendum A5 when opened.
