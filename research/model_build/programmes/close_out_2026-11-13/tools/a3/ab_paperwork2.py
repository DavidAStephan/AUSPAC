#!/usr/bin/env python3
"""ab_paperwork2.py -- ROWS AB + AB2's landing paperwork, part 2 (2026-11-24), AFTER the landing tail: register entry 1.-1205 with RULING R470,
and the CURRENT STATE header. The landing tail's result is passed in AB_TAIL (one sentence, read off evidence/t3_close/landing_tail.log).
Run once: it stops if an anchor is missing or the entry is already there. The rulings index is regenerated after it (make_rulings_index.py)."""
import os
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..', '..'))
TAIL = os.environ.get('AB_TAIL', '').strip(); assert TAIL, 'AB_TAIL: the landing tail result sentence'
reg = os.path.join(ROOT, 'research', 'open project issues.md'); s = open(reg, encoding='utf-8').read(); assert '### 1.-1205 ' not in s
EV = '`research/model_build/programmes/close_out_2026-11-13/evidence/a3/rv/'
entry = (
"### 1.-1205 ⚖⭐⭐⭐ 2026-11-24: [dd-form production] ✅ **ROWS AB AND AB2 LANDED PROVISIONAL on the LIGHT record ABL1 (joint d6723eef6c6a). RULING R470 (the principal, "
"2026-11-24: \"land\"). The equilibrium real exchange rate gets a second, slower commodity part calibrated by the solved long-run level; the inflation-differential and "
"foreign-asset legs of the exchange-rate gap law are set to zero. Forward wall W3e is TRUE again. ⚠ After a permanent commodity rise net foreign assets now settle at "
"-12.2 % of GDP (+2.0 on RVL1).**\n"
"<!-- model-sha1: d6723eef6c6a9686033baa162f24b3ec1385ffdc | repo-head: 33b76c4 | flags:  | written: 2026-11-24 -->\n"
"- **How it arose.** R468 (§1.-1203) asked for the cause of W3e's failure on RVL1. The reads of §1.-1204 traced it to the standing unemployment gap after a permanent "
"commodity rise (-0.061 pp at 100 years in R0), which the target-anchored wage law turns into standing inflation. The principal then asked for a step back on the "
"exchange-rate equation and how it closes the model (review `research/model_build/programmes/close_out_2026-11-13/ROW_AB_EXCHANGE_RATE_REVIEW_2026-11-24.md`: the "
"closure, the industry table, ECB-BASE and ECB-(RE)BASE, RBA RDP 2000-05, RDP 2005-11 and the December 2018 Bulletin), asked whether to try a free long-run level "
"(\"prototype it\"), raised the use of a run-time solve in the backward regime (agreed: a calibration device only, not solved in simulation), asked whether row AB "
"works without the additional legs (\"test removing those three additional legs\"; then \"yes\" to dev loop RVAB5), and then: \"land\" (**R470**).\n"
"- **The two rows** (values from `python3 auspac/aux/model_facts.py`; `tools/a3/apply_AB.py`). (i) ROW AB, `auspac/model/apply_review_rows.m`: `AU_S_BAR` gains "
"`-100*au_pcib_theta*AU_PCIB_L`; `AU_PCIB_L = au_pcib_rho*AU_PCIB_L(-1)+(1-au_pcib_rho)*AU_PCDV_L`; `AU_PCDV_L = AU_PCDV_L(-1)+AU_PCOM_BAR-AU_PCOM_BAR(-1)+res_AU_PCDV_L`. "
"`au_pcib_rho` 0.944 (a three-year half-life, CALIBRATED: at seven years W3e fails on the price host, RVIW2/RVIW3). `au_pcib_theta` 0.211, CALIBRATED by the solved "
"long-run level (`tools/a3/solved_level_probe.m`, a secant search on a generic shift written by `tools/a3/rv_slv_patch.py`; the R0 unemployment gap's deviation after a "
"permanent +10 % commodity rise is zero over Q361 to Q400; " + EV + "slv_S2.txt`). Both states are zero on history and on the no-shock path; the mining slot is not netted. "
"(ii) ROW AB2, `auspac/blocks/financial.m`: `au_s_pi` = 0 and `ri_j_alpha_s_nfa` = 0 (so `au_s_nfa` = 0); `auspac/aux/unit_bridges_pin.txt` follows. Row GA is kept "
"(without it the gap after sustained public spending doubles, -0.079 against -0.033 pp, RVAB4). The momentum term re-estimates at 0.2093 (t 2.85).\n"
"- **Tests, in the house order.** Wall runs alone in the dev workspace at the 0.273 loading with the foreign-asset leg (RVIW4: W1, W2, W3e true). Dev loops RVAB2 to "
"RVAB5 (RVAB5, the landed form: 18 sign changes of 403 cells, 12 of them the commodity arm's own). The workspace landing test (`tools/a3/ab_ws_test.sh`, "
+ EV + "ab_ws_test.out`): PILOT GATE ALL PASS, joint d6723eef6c6a; R0 long-run rows on eighteen arms 46 -> 42 not passing. Then the live chain "
"(`tools/a3/ab_landing_chain.sh`, " + EV + "ab_landing_chain.out`): light battery ABL1, `LIGHT VERDICT: CONVERGES in R0, MCE and HY` (92 min; pilot PASS, joint "
"d6723eef6c6a, Check RC PASS, both no-shock references converged, D1 PASS, D2' PASS, D3 PASS with 21 standing and 5 regained).\n"
"- **Class table against RVL1's: 29 sign changes, 59 moves, 0 lost, 0 gained of 624 cells** (the same signs as RVAB5). Per +100 bp (R0 / MCE / HY): GDP -0.27 / -0.27 / "
"-0.28 %, unchanged to 0.003; the real exchange rate -0.55 / -0.54 / -0.60 %. After a permanent +10 % commodity rise: real appreciation 4.25 % in all three regimes "
"(2.36 / 2.89 / 2.59); consumption +1.10 / +1.07 / +1.10 % (under R469's 2 %); exports +0.93 / +0.93 / +1.17 % (+1.72 / +1.77 / +1.89); unemployment RISES first, "
"+0.100 / +0.080 / +0.087 pp at Q11 / Q6 / Q9, then closes (it fell before); CPI year-ended +0.14 pp at Q1, then -0.22 / -0.15 / -0.20 pp at about Q10 (D3 reads the "
"lead lobe, R58b, which keeps the class sign); the policy rate falls (-0.088 MCE, -0.144 HY; it rose). After a consumption shock the real exchange rate now appreciates "
"in R0 (-0.21 %, +0.11 before); after an inflation-target shock it appreciates in R0 and HY (-0.10, -0.16; +0.23, +0.26 before). Parity-1 business-investment share "
"59.41 % (59.70).\n"
"- **Long-run rows, R0, eighteen arms** (" + EV + "ABL1_lr_R0_report.txt`, `ABL1_q400_R0_report.txt` against RVL1's; `tools/a3/lr_diff.py`). At 200 quarters 42 rows "
"do not pass (46). Two NEW failures, both passing at 400: `eps_g / AU_IB` -0.0109 (tolerance 0.01; -0.00006 at Q400) and `eps_g / AU_NFA_GDP` -0.081 MOVING "
"(tolerance 0.05; -0.008 at Q400). At 400 quarters five fail, the same five (`AU_KB_NM` on five supply arms). Permanent commodity rise at Q400: unemployment gap "
"+0.0002 pp (-0.061), inflation -0.0001 pp a year (+0.057), output gap +0.15 % (+0.38), real wage +0.16 % (-0.48). ⚠ `AU_NFA_GDP` -12.17 % of GDP, converged "
"(+2.00): the trade-balance gap +0.45 (+0.62) and income paid abroad +0.55 (+0.60); [inferred] from the NFA law at dilution 0.025 the standing current-account flow "
"is about -0.30 % of GDP a quarter. The slower part is calibrated on internal balance alone and external balance is the residual: the foreign-asset leg AB2 removed "
"would have leaned against it. A REPORT row, no wall reads it; disclosed (line 92), NOT ruled.\n"
"- **The forward walls, alone, on the landed model** (run stamp 2026-11-24 12:09:04; " + EV + "ABL1_pf_gates.txt`): **W1, W2 and W3e TRUE**. W2 at most 0.0038 "
"(employment). W3e WARN under R462 on three hosts: `AU_HH_COR` 0.99495, `AU_IB_NM` 0.99369, `AU_PQ_NM` 0.99672; the witness 7.4e-05, INVARIANT. Screen reader S6 PASS.\n"
"- **The landing tail** (`tools/co_landing_tail.sh`, `evidence/t3_close/landing_tail.log`): " + TAIL + "\n"
"- **Paperwork** (`tools/a3/ab_paperwork1.py`, `tools/a3/ab_paperwork2.py`). Disclosures: line 92 added; notes on lines 4, 7, 14, 32, 51 and 91. The Check SCN allow "
"row's count (92 lines), the build history's parity-1 quote (59.41 %), the rulings index.\n"
"- **Not done, owed.** (i) A ruling on the external balance after a permanent commodity rise (net foreign assets -12.2 % of GDP at 100 years). (ii) Owners for the two "
"new Q200 rows after public spending. (iii) A FULL battery (owed since §1.-1198): the long-run probe in three regimes, so the long-run pin and Check RP stand on "
"HHF2's report; the comparator; the forward exhibits; the sensitivity leg. (iv) CPI indexation 0.25 in the wage law (tested with the 0.273 form) is NOT part of "
"these rows.\n"
"- **Way back.** Delete the ROW AB block of `auspac/model/apply_review_rows.m` and the two ROW AB2 lines of `auspac/blocks/financial.m` (and the unit-bridge row), "
"then a pilot, a launch recalibration and a light battery.\n"
"- **Stated limits.** One light battery: long-run rows in R0 only, on eighteen arms; the forward walls run alone. The calibration rule closes the gap after ONE "
"shock, the permanent commodity rise; a permanent private-demand shift has no equilibrium-rate part. History keeps the ported 0.214 alone.\n\n")
anc = '### 1.-1204 ⚖⭐⭐⭐ 2026-11-24:'; assert s.count(anc) == 1; s = s.replace(anc, entry + anc)
h0 = '> ⭑⭑⭑ **CURRENT STATE (2026-11-24, §1.-1138..-1204).'; assert s.count(h0) == 1
i = s.index(h0); j = s.index('\n', i); oldh = s[i:j]; newh = oldh
rep = [("CURRENT STATE (2026-11-24, §1.-1138..-1204). RULING R469 (§1.-1204, the principal): consumption after a permanent commodity rise is implausible only above "
        "2 % (the scoreboard's D2' now prints PASS on the record); R468's investigation is done and a candidate row AB (a slower second commodity part in the equilibrium "
        "exchange rate, with CPI indexation 0.25) passes the forward walls in the dev workspace, NOT landed. AUSPAC has ONE model: the dd-form model in `auspac/`, joint "
        "blob 9d23c01c7b5d on the LIGHT record RVL1 (§1.-1203; converges in R0, MCE and HY; fresh launch calibration, Check RC PASS). ⚠ FORWARD WALL W3e IS OPEN ON THIS "
        "RECORD BY RULING R468. BATCH RV",
        "CURRENT STATE (2026-11-24, §1.-1138..-1205). AUSPAC has ONE model: the dd-form model in `auspac/`, joint blob d6723eef6c6a on the LIGHT record ABL1 (§1.-1205; "
        "converges in R0, MCE and HY; fresh launch calibration, Check RC PASS; forward walls W1, W2 and W3e TRUE). ROWS AB AND AB2 (RULING R470, the principal: \"land\"), "
        "PROVISIONAL: the equilibrium real exchange rate gets a second, slower commodity part (0.211 on the change of the commodity trend, three-year half-life, calibrated "
        "by the solved long-run level so the R0 unemployment gap closes after a permanent commodity rise), and the inflation-differential and foreign-asset legs of its "
        "gap law are zero. Real appreciation after a permanent +10 % commodity rise 4.25 % (2.36 to 2.89 before); ⚠ net foreign assets then settle at -12.2 % of GDP "
        "(+2.0 before), disclosed (line 92), not ruled. RULING R469 (§1.-1204): consumption after a permanent commodity rise is implausible only above 2 %. "
        "BEFORE IT (the light record RVL1, joint 9d23c01c7b5d, §1.-1203, where W3e was open by R468), BATCH RV"),
       ("batch RV (§1.-1203) are NOT committed.", "batch RV (§1.-1203), §1.-1204 and rows AB and AB2 (§1.-1205) are NOT committed."),
       ("WAYS BACK: batch RV row by row", "WAYS BACK: rows AB and AB2 by deleting their blocks (`tools/a3/apply_AB.py`) and a pilot; batch RV row by row")]
for a, b in rep:
    assert newh.count(a) == 1, a[:70]; newh = newh.replace(a, b)
oldmark = oldh.replace('> ⭑⭑⭑ **CURRENT STATE', '> ⚪ **[superseded 2026-11-24, §1.-1205]** ⭑⭑⭑ **CURRENT STATE', 1)
s = s[:i] + newh + '\n' + oldmark + s[j:]
open(reg, 'w', encoding='utf-8').write(s); print('1.-1205: register entry (R470) and header written')
