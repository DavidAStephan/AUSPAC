#!/usr/bin/env python3
"""em_paperwork2.py -- ROW EM's landing paperwork, part 2 (2026-11-25), AFTER the EXAMPLE re-run: register entry 1.-1206 with RULINGS R471 to
R474, the CURRENT STATE header, and a note on register §5's closed kappa_nfa. The EXAMPLE re-run's result is passed in EM_TAIL (one sentence, read
off evidence/EML3_examples93.out). Run once: it stops if an anchor is missing or the entry is already there. The rulings index is regenerated
after it (make_rulings_index.py)."""
import os
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..'))
TAIL = os.environ.get('EM_TAIL', '').strip(); assert TAIL, 'EM_TAIL: the EXAMPLE re-run result sentence'
reg = os.path.join(ROOT, 'research', 'open project issues.md'); s = open(reg, encoding='utf-8').read(); assert '### 1.-1206 ' not in s
P = 'research/model_build/programmes/exchange_rate_closure_2026-11-24/'
EV = '`' + P + 'evidence/'
entry = (
"### 1.-1206 ⚖⭐⭐⭐ 2026-11-25: [dd-form production] ✅ **ROW EM LANDED PROVISIONAL on the LIGHT record EML3 (joint 426d9158728e): THE EXCHANGE-RATE "
"CLOSURE OF EMMA AND AUS-M. RULINGS R471 (the principal, 2026-11-25: \"Ok. Commit then undertake the landing\"), R472 (the cost-push real-exchange-rate "
"sign in MCE and HY accepted), R473 (W3e's level-fed control re-pointed) and R474 (imports read, not walled, in the cutover package's wall C1). The "
"equilibrium real exchange rate integrates the policy-rate spread; rows GA and AB go to zero; net foreign assets enter the consumption target inside one "
"private-net-worth aggregate. Monetary transmission about doubles; ⚠ after a permanent commodity rise net foreign assets reach -24.4 % of quarterly GDP "
"at Q400 and are still moving (-12.2 and settled on ABL1).**\n"
"<!-- model-sha1: 426d9158728e73004cb1ce29bceb30b0c3864f76 | repo-head: e560d73 | flags:  | written: 2026-11-25 -->\n"
"- **How it arose.** Programme SW (`" + P + "`, DESIGN.md, LOG.md, stages S0 to S3E): the principal judged the exchange-rate equation to \"sit weirdly\" "
"against AUS-M and asked for the closure options to be tested one at a time (2026-11-24), then: \"follow EMMA/AUS-M\". Stage S2N measured why the "
"equilibrium rate had become the only long-run clearing device (weak UIP, a rule that cannot deliver a permanent real-rate change, a wage law 0.72 on "
"target); stage S3E built the candidate. The principal REOPENED the closed `kappa_nfa = 0` (§5) for the test (2026-11-24, \"yes\"), asked to "
"\"implement your recommendations\", and after the walls failed on EML2 decided (2026-11-25): accept the cost-push sign (**R472**); test faster external "
"adjustment, then W2 at T = 400; NFA inside ONE private-net-worth aggregate at the household propensity, not a separate MPC (\"seems weird that consumers "
"would care about whether it was domestic or foreign wealth\"); \"Ok\" to re-point W3e's level-fed control (**R473**); \"Ok. Commit then undertake the "
"landing\" (**R471**); and, on wall C1, \"Do a)\" (**R474**).\n"
"- **The row** (values from `python3 auspac/aux/model_facts.py`; `auspac/model/apply_review_rows.m` ROW EM block, `auspac/blocks/financial.m`). (a) "
"`AU_S_BAR` gains `+au_em_on*AU_SEI_L`; `AU_SEI_L = AU_SEI_L(-1)-au_em_a*AU_SPR-au_em_b*(AU_SPR-AU_SPR(-1))`; `AU_SPR = AU_I_GAP-(AU_I_US-AU_IBAR_US)-X_AU_SPREF`; "
"`au_em_a` 1.0 and `au_em_b` 3.0, EMMA's coefficients in %/q units (CALIBRATED). The mining slot nets `AU_SEI_L`. `au_ga_theta` and `au_pcib_theta` are 0 "
"(rows GA and AB keep their code). (b) The consumption target gains `-au_nfw_on*au_c_nfa*AU_NFD_L/400`; `AU_NFD_L = AU_NFA_BAR(-1)-AU_NFA_GDP(-1)-X_AU_NFREF`; "
"`au_c_nfa` 0.0197, the household stocks' 0.0095 per unit of annual non-property income times nominal GDP over non-property income 2.076 (ABS 5206, "
"2026Q2; CALIBRATED). `au_theta_nfa` 0.0118, the accounting dilution (0.025 ported [superseded]). Gap form: the references are the spread and the "
"previous quarter's NFA gap on the all-terms-off no-shock path and the realised values on history, so `AU_SPR`, `AU_SEI_L` and `AU_NFD_L` are zero on "
"history and on the no-shock path.\n"
"- **The forward harness** (no model equation): `auspac/model/pf_emref_attach.m` (NEW) writes the two references from the FORWARD model's own no-shock "
"path with the row off, which is then an exact no-shock solution of the row-on model; wired into `pf_exhibit_setup.m` (both cache paths), "
"`pf_uref_auspac.m` (the drive-off reference has the row off too) and the five HY sites (`class_table_probe.m`, `lr_probe.m`, `scenario/fwd_setup.m`, "
"`hyb_class_shocks_probe.m`, `hyb_monetary_irf.m`). MEASURED need (EML1): with the R0 reference an integral turns the regime gap into unbounded drift "
"(the MCE drive-off reference reached `AU_U_GAP` -6.12 pp at Q400) and the terminal condition is refused. Inert in a build without the row.\n"
"- **Tests, in the house order.** Tier D and the dev workspace in stages S3E/S3V/S3W (programme LOG). Light battery EML1: MCE terminal refused (above). "
"EML2 (separate NFA MPC 0.10, `au_c_nfa` 0.20 [superseded]): converges; W2 FALSE (MCE jumpers 1.6 / 2.2 % of peak late, wall 1 %), W3e FALSE, D3 KILL. "
"EMB1 (0.20, faster external adjustment): walls still fail, so not the wealth channel's speed. EMC1 (0.0197): W1 and W2 pass at T = 200 (worst 8.6e-3); W2 "
"read at T = 400 (`tools/w2_t400_probe.m`) 5.5e-4 at production's window; W3e VOID (the level-fed control's premise broken by the row) -> R473. "
"Checkpoint commit e560d7348 (row EM applied, NOT landed). Then the live chain (`tools/em_landing_chain3.sh`, " + EV + "EML3_chain.out`): light battery "
"EML3, `LIGHT VERDICT: CONVERGES in R0, MCE and HY` (81 min; pilot reused from EMC1, joint 426d9158728e, Check RC PASS, both no-shock references "
"converged, D1 PASS, D2' PASS) -- BUT D3 KILL on exactly two cells, `eps_pQ_nm / real_exchange_rate_pct` MCE -0.5503 and HY -0.6521 (+0.14 / +0.15 on "
"ABL1), the cost-push sign of **R472**.\n"
"- **Class table against ABL1's: 46 sign changes, 126 moves, 0 lost, 0 gained of 624 cells** (" + EV + "EML3_class_table_record.txt` is ABL1's). Per "
"+100 bp (R0 / MCE / HY): the real exchange rate -2.32 / -1.92 / -2.17 % (-0.55 / -0.54 / -0.60), inside the class band -0.40..-2.4; GDP -0.52 / -0.42 / "
"-0.48 % (-0.27 / -0.27 / -0.28); business investment -1.54 / -0.97 / -1.33; exports -0.60 / -0.41 / -0.60 (-0.05 / -0.06 / -0.06); unemployment +0.18 / "
"+0.28 / +0.17 pp; CPI year-ended -0.35 / -0.40 / -0.33 pp (-0.15 / -0.21 / -0.16), OUTSIDE the RBA comparator band -0.10..-0.25 (a warning, disclosed); "
"IMPORTS RISE +0.26 / +0.24 / +0.29 % (-0.38 / -0.35 / -0.40). On the R0 policy-rate scenario (+100 bp for four quarters) the real exchange rate is -2.9 % "
"at its peak and -1.4 % ten years on, GDP -0.37 % ten years on (-0.16). After a permanent +10 % commodity rise: appreciation 3.82 / 4.15 / 3.83 % (4.25); "
"consumption +0.96 / +0.96 / +0.93 %; CPI year-ended +0.15 / +0.16 / +0.15 pp (it fell); the policy rate rises in MCE and HY. Parity-1 business-investment "
"share 74.07 % (59.41).\n"
"- **Long-run rows, R0, eighteen arms** (" + EV + "EML3_lr_R0_report.txt`, `EML3_q400_R0_report.txt` against ABL1's; `tools/a3/lr_diff.py`). 87 rows "
"not passing at Q200 (42), mostly NFA and the exchange rate still converging. At Q400 11 fail (5): the five standing `AU_KB_NM` rows; `AU_NFA_GDP` "
"decaying on the temporary arms (half-life about 100 quarters; after `eps_i` -8.84 % of quarterly GDP at Q200, -2.92 at Q400); after `eps_i` the real "
"exchange rate +0.017 % and imports -0.012 %, settled; `eps_eff_wdr` exports 1.050 (tolerance 0.05). After the permanent commodity rise at Q400: "
"unemployment gap +0.0002 pp, inflation -0.0003 pp a year, the real exchange rate -3.64 %; ⚠ `AU_NFA_GDP` **-24.38 % of quarterly GDP, still moving** "
"(-22.85 at Q360; -12.17 and converged on ABL1); after a permanent world-demand rise +3.16 (+0.31). Internal balance closes on every permanent arm; at "
"the coherent loading the wealth channel does NOT hold external balance on the commodity arm (stage S3E's own 2 %-of-quarterly-GDP criterion was "
"already missed at loadings five to ten times larger). A REPORT row, no wall reads it; disclosed (line 93), NOT ruled.\n"
"- **The forward walls** (run stamp 2026-11-25 10:00:57; " + EV + "EML3_pf_gates.txt`): **W1, W2 and W3e TRUE**. W3e WARN under R462: `AU_IB_M` "
"0.99752, `AU_PQ_NM` 0.99762. K5 PASS (0.90000 vs 0.90000); the level-fed control on the US$ commodity component (R473) FIRES at 1.00000.\n"
"- **⚖ R474 -- the cutover package's wall C1** (`auspac/parity/cutover_package.m`, §6.4, the ruled property of §1.-56). On the record of the pilot it "
"printed WALL FAILURE: imports +0.257 % at Q60 and still rising after +100 bp (-0.948 % at Q10 on ABL1); consumption, business and dwelling investment "
"fell and the 10-year rate rose. The guard sweep's Check W token compare found it; the light battery does not read the cutover package. Stopped and put "
"to the principal with three options (exclude imports; a decaying integral; revert); the principal: \"Do a)\". Imports are now printed as a READ beside "
"the wall, on the ground that the class is split on their sign (`class_bands.txt`: MARTIN's contribution has imports rising, DINGO's falling). "
"Re-run alone (" + EV + "EML3_cutover_R474.log`): WALL C1 true, `CUTOVER PACKAGE: ALL WALLS PASS`; every other line as before to the fifth decimal "
"(the fresh launch calibration).\n"
"- **The landing tail.** Checks SEC (adding-up 3.4e-13 $bn), IOA (6.3e-10 $bn) and CA (2.8e-14 / 3.8e-14) PASS. " + TAIL + " Guard pins that followed "
"the row: Check T SCOPED `AU_NFD_L`'s history comment; Check X S4 EXPECTED zeros `au_ga_theta`, `au_pcib_theta` (44 adjudicated); PV-TAB classes "
"`au_em_b` and `au_c_nfa` as CALIBRATED (the generator's list) and its unclassified pin shrinks 43 -> 42; Check DN's eleven pointers re-quoted to EML3. "
"Check W: drift saved (" + EV + "check_W_drift_before_refreeze_EML3.txt`), every verdict token compared before the re-freeze (" + EV + "check_W_tokens_EML3.txt`): "
"seven reports identical; the cutover package as above (and one comparator, dwelling investment after the permanent commodity rise, false -> true); the "
"monetary report's band comparator true -> false (seven of seven comparators outside) and its FX phase pin breached (R49: a disclosure); the forward-walls "
"report's host lines (`AU_IB_NM` WARN -> PASS); ⚠ the terms-of-trade parking wall T2 (mining investment parks) true -> false, |Q398 - Q378| 3.8e-05 "
"against 1e-6: the commodity arm is not settled at Q398 (NFA above); the report's token was WALL FAILURE before and after (T3, T4 and T5b standing), and "
"T2 was false on RVL1 too. Re-frozen citing this entry.\n"
"- **Paperwork** (`tools/em_paperwork1.py`, `tools/em_paperwork2.py`). Disclosures: line 93 added; notes on lines 70 and 92. The Check SCN allow row's "
"count (93 lines), the build history's parity-1 quote (74.07 %), the regenerated KL, DD-DESC, the paper's generated tables (TT, S10T) and the dd "
"appendices, Check I counts (562 / 463 / 238 / 863), the rulings index; register §5's kappa_nfa noted.\n"
"- **Not done, owed.** (i) A ruling on the external balance after a permanent commodity rise (NFA -24.4 % of quarterly GDP at Q400 and moving). (ii) "
"Owners for the 45 new Q200 long-run rows and the six new Q400 rows. (iii) A FULL battery (owed since §1.-1198; needs the R0 T = 800 baseline pass "
"first): the long-run probe in three regimes, the comparator, the forward exhibits, the sensitivity leg. (iv) The sector split of the foreign position "
"(the household-financed part of NFA is also in `AU_HH_NLA`, counted twice in the aggregate).\n"
"- **Way back.** Delete the ROW EM block of `auspac/model/apply_review_rows.m` (`au_ga_theta` 1.8 and `au_pcib_theta` 0.211 return) and row EM's "
"`au_theta_nfa` line in `auspac/blocks/financial.m` (0.025 returns), then a pilot, a launch recalibration and a light battery; R474's lines in "
"`cutover_package.m` and R473's in `pf_gates_auspac.m` revert with them; `pf_emref_attach.m` is inert without the row.\n"
"- **Stated limits.** One light battery: long-run rows in R0 only, on eighteen arms; the forward walls run alone; the forward references are exact at "
"the horizon they are solved at. EMB1 and EMC1 ran on a stale launch calibration (EML3 recalibrated). The coefficient pair is EMMA's, not estimated on "
"Australian data.\n\n")
anc = '### 1.-1205 ⚖⭐⭐⭐ 2026-11-24:'; assert s.count(anc) == 1; s = s.replace(anc, entry + anc)

h0 = '> ⭑⭑⭑ **CURRENT STATE (2026-11-24, §1.-1138..-1205).'; assert s.count(h0) == 1
i = s.index(h0); j = s.index('\n', i); oldh = s[i:j]; newh = oldh
rep = [("CURRENT STATE (2026-11-24, §1.-1138..-1205). AUSPAC has ONE model: the dd-form model in `auspac/`, joint blob d6723eef6c6a on the LIGHT record ABL1 "
        "(§1.-1205; converges in R0, MCE and HY; fresh launch calibration, Check RC PASS; forward walls W1, W2 and W3e TRUE). ROWS AB AND AB2",
        "CURRENT STATE (2026-11-25, §1.-1138..-1206). AUSPAC has ONE model: the dd-form model in `auspac/`, joint blob 426d9158728e on the LIGHT record EML3 "
        "(§1.-1206; converges in R0, MCE and HY; fresh launch calibration, Check RC PASS; forward walls W1, W2 and W3e TRUE). ROW EM (RULING R471, the "
        "principal: \"Ok. Commit then undertake the landing\"), PROVISIONAL: the exchange-rate closure of EMMA and AUS-M. The equilibrium real exchange rate "
        "integrates the policy-rate spread over the world rate (EMMA's coefficients), rows GA and AB go to zero, and net foreign assets enter the consumption "
        "target inside one private-net-worth aggregate (0.0197; the closed kappa_nfa = 0 reopened by the principal); the NFA dilution is the accounting "
        "0.0118; the forward regimes read the row's references off their own no-shock path (`pf_emref_attach.m`). Per +100 bp the real exchange rate "
        "-2.32 / -1.92 / -2.17 % and GDP -0.52 / -0.42 / -0.48 % (about twice ABL1's); CPI year-ended -0.35 / -0.40 / -0.33 pp, outside the RBA comparator "
        "band; imports RISE. RULINGS R472 (the cost-push shock appreciates the real exchange rate in MCE and HY, two class signs, accepted), R473 (W3e's "
        "level-fed control on the US$ commodity component) and R474 (imports read, not walled, in the cutover package's wall C1, the class being split on "
        "their sign). R0 long-run rows: 87 not passing at Q200 (42), 11 at Q400 (5). ⚠ After a permanent +10 % commodity rise internal balance closes but net "
        "foreign assets reach -24.4 % of quarterly GDP at Q400 and are still moving (-12.2 and settled on ABL1), disclosed (line 93), NOT ruled. BEFORE IT "
        "(the light record ABL1, joint d6723eef6c6a, §1.-1205), ROWS AB AND AB2"),
       ("the reads of §1.-1199 to §1.-1201, batch TR2 (§1.-1202) and batch RV (§1.-1203), §1.-1204 and rows AB and AB2 (§1.-1205) are NOT committed.",
        "the reads of §1.-1199 to §1.-1201, batch TR2 (§1.-1202) and batch RV (§1.-1203), §1.-1204, rows AB and AB2 (§1.-1205) and programme SW's records "
        "(row EM applied, not landed) are commit e560d7348, not pushed; row EM's landing (§1.-1206) is NOT committed."),
       ("WAYS BACK: rows AB and AB2 by deleting their blocks",
        "WAYS BACK: row EM by deleting its block and its financial.m line (§1.-1206) and a pilot; rows AB and AB2 by deleting their blocks"),
       ("Programme folder `research/model_build/programmes/close_out_2026-11-13/`.",
        "Programme folders `research/model_build/programmes/close_out_2026-11-13/` and `" + P[:-1] + "/`.")]
for a, b in rep:
    assert newh.count(a) == 1, a[:70]; newh = newh.replace(a, b)
oldmark = oldh.replace('> ⭑⭑⭑ **CURRENT STATE', '> ⚪ **[superseded 2026-11-25, §1.-1206]** ⭑⭑⭑ **CURRENT STATE', 1)
s = s[:i] + newh + '\n' + oldmark + s[j:]

k0 = '**Long-standing:** theta_cost, lambda_hyst, kappa_nfa, beta_s_tot, +1 PV restriction,'; assert s.count(k0) == 1
s = s.replace(k0, '**Long-standing:** theta_cost, lambda_hyst, kappa_nfa [REOPENED 2026-11-24 by the principal for programme SW: the dd model\'s row EM '
                  '(§1.-1206, R471) puts NFA in the consumption target, au_c_nfa 0.0197; the archived reference is unchanged], beta_s_tot, +1 PV restriction,')
open(reg, 'w', encoding='utf-8').write(s); print('1.-1206: register entry (R471-R474), header and the §5 kappa_nfa note written')
