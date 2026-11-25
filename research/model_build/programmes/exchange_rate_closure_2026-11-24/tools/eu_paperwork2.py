#!/usr/bin/env python3
"""eu_paperwork2.py -- ROW EU's landing paperwork, part 2 (2026-11-25/26), AFTER the landing tail: register entry 1.-1208 with RULINGS R475 and R476,
and the CURRENT STATE header. The tail's result is passed in EU_TAIL (read off evidence/EUL1_tail.out). Run once: it stops if an anchor is missing or
the entry is already there. The rulings index is regenerated after it (make_rulings_index.py)."""
import os
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..'))
TAIL = os.environ.get('EU_TAIL', '').strip(); assert TAIL, 'EU_TAIL: the landing tail result sentence'
reg = os.path.join(ROOT, 'research', 'open project issues.md'); s = open(reg, encoding='utf-8').read(); assert '### 1.-1208 ' not in s
P = 'research/model_build/programmes/exchange_rate_closure_2026-11-24/'
EV = '`' + P + 'evidence/'
entry = (
"### 1.-1208 ⚖⭐⭐⭐ 2026-11-25: [dd-form production] ✅ **ROW EU LANDED PROVISIONAL on the LIGHT record EUL1 (joint 23fbb13836c9): THE EXCHANGE RATE's "
"EXPECTATION IS EXPLICIT AND THE CLOSURE READS THE RULE's RATE. RULINGS R475 (the principal, 2026-11-25: \"1. use 1.0; 2. real spread for a real exchange "
"rate (unless you disagree), 3. once 1, 2 done move onto landing\") and R476 (the same night: \"im going to bed, push through all remaining batteries and "
"do the full landing when ready. only pause if there is a very large concern/fail/wall hit, it needs to be really bad to pause the workflow\"). Per "
"+100 bp the real exchange rate -0.88 / -0.96 / -1.08 % (R0 / MCE / HY; -2.32 / -1.92 / -2.17 on EML3), GDP -0.31 / -0.35 / -0.34 %, imports fall again, "
"CPI back inside the RBA band; the decade-long tail after a policy shock is gone; the permanent-shock closure is unchanged.**\n"
"<!-- model-sha1: 23fbb13836c9802a108b070ed46b3f98ac13ec56 | repo-head: 882e8c1 | flags:  | written: 2026-11-25 -->\n"
"- **How it arose.** The deep read of §1.-1207 found that row EM's integral forced a policy shock to be repaid by an equal cumulated easing, and that it used "
"no expectation in any regime. The principal liked the candidate (the level term on the rule's rate) and asked for more: \"given we are building a PAC model "
"precisely because we want a way to incorporate expectations in a semi-structural model, we need a better formed UIP type equation than the candidate, ie. "
"we need an explicit expectations term (i gap, i level gap?) in the equation\". Three settings of the expectations form were run in Tier D, R0 and MCE "
"(`" + P + "stages/S4.md` section 8), and the principal chose (**R475**): the loading at 1.0 of the discounted expected sum, the REAL spread, then the landing. "
"The agent did not disagree with the real spread and said so.\n"
"- **The row** (values from `python3 auspac/aux/model_facts.py`; `auspac/model/apply_review_rows.m` ROW EU block and its history lines). (a) "
"`AU_I_SYS` is the policy rule's own line without its residual (written FROM the rule's line and asserted against it); `AU_SPR = "
"au_em_s*AU_I_SYS+(1-au_em_s)*AU_I_GAP-(AU_I_US-AU_IBAR_US)-X_AU_SPREF`, `au_em_s` 1. (b) `au_em_b` 0 (3.0 before [superseded]). (c) "
"`AU_RUX = (au_ru_k-au_s_uip)*AU_PV_I_UIP-au_ru_k*AU_PV_PID`; the gap law gains `-au_ru_on*100*(AU_RUX-X_AU_RUREF)`; `au_ru_k = (1-au_s_rho)/(1-0.92)/100` "
"(DERIVED; compiled 0.028125). `AU_PV_PID` is the discounted expected inflation-gap differential, ex-ante. R0: a belief literal on the lagged belief states, "
"its fourteen coefficients from the reference's belief companion by `archive/aux/build_pv_var.m`'s own construction with one more power of the transition "
"matrix, run in a SCRATCH copy of `archive/aux/aux_consumption.mod` (nothing under `archive/` changed; Check FZ untouched). CONTROL: the same script "
"recomputed the stored `AU_PV_I_UIP` literal and matched all fifteen coefficients to 12 digits. MCE and HY: `build_joint_mce.m` replaces the law by "
"`0.08*(AU_PI_GAP_TAR(+1)-AU_PI_US_GAP(+1))+0.92*AU_PV_PID(+1)`. Gap form throughout: `X_AU_RUREF` is `AU_RUX` on the all-terms-off no-shock path (and on "
"history), so history, the gap law's estimate (`au_s_mom` 0.2093, t 2.85, unchanged) and the no-shock path are unchanged. Compiled size 565 endogenous "
"(466 declared), 239 exogenous, 866 parameters.\n"
"- **The harness** (inert without the row): `auspac_baseline.m` (the gate off on the reference pass; the spread on the rule's rate; the increment's "
"reference), `pf_emref_attach.m` (the same for the forward regimes' own no-shock path), `pf_uref_auspac.m` and `pf_exhibit_setup.m` (the gate list), "
"`build_joint_mce.m` (the forward recursion). Checkcode: 0 parse-class on all six files.\n"
"- **Tests, in the house order.** Tier D prototypes in the dev workspace (`tools/sw_N_patch.py`, `sw_S_patch.py`, `sw_U_patch.py`; " + EV + "td_U.out`, "
"`td_EU.out`): three slips caught there and fixed before the live edit -- a reference without a history is read by the residual inversion as a second "
"residual of the gap law; a comment appended to a mid-statement list cut the statement; and the forward recursion first used the inflation gap to the "
"trend BELIEF, under which a trend-belief shock read as a real-rate rise (MCE real rate -1.05 % against +0.41; " + EV + "td_EU_pibar_gap.out`), corrected to "
"the gap to the TARGET. Then the live chain (`tools/eu_landing_chain.sh`, " + EV + "EUL1_chain.out`). Its FIRST pilot failed the replication wall, 2.2 on "
"`AU_S_BAR` against 1e-6 (" + EV + "EUL1_chain_try1.out`): the shadow rate's history had been set to the realised rate, the replication simulates it by "
"its law, the spread opened on history and the integral cumulated it. Fixed: the history is the law's own, and `X_AU_SPREF` is written on it. Second "
"pilot: PILOT GATE ALL PASS, the cutover package ALL WALLS PASS (read BEFORE the battery this time). Light battery EUL1: `LIGHT VERDICT: CONVERGES in R0, "
"MCE and HY` (Check RC PASS, both no-shock references converged, D1 PASS, D2' PASS) -- with the D3 line on exactly the two cells of ruling R472, "
"`eps_pQ_nm / real_exchange_rate_pct` in MCE (-0.92) and HY (-1.05), the cost-push sign the principal accepted, LARGER than on EML3 (-0.55 / -0.65).\n"
"- **Class table against EML3's: 16 sign changes, 61 moves, 0 lost, 0 gained of 624 cells** (" + EV + "EUL1_class_table_record.txt` is EML3's). Per "
"+100 bp (R0 / MCE / HY): the real exchange rate -0.88 / -0.96 / -1.08 % (-2.32 / -1.92 / -2.17; -0.55 / -0.54 / -0.60 on ABL1); GDP -0.31 / -0.35 / "
"-0.34 % (-0.52 / -0.42 / -0.48); business investment -1.22 / -1.33 / -1.40; imports -0.44 / -0.51 / -0.56 % (+0.26 / +0.24 / +0.29); exports -0.09 / "
"+0.09 / -0.11 (MCE: a late rise at Q29, under the class band's nearer edge 0.16, not a kill); unemployment +0.10 / +0.21 / +0.12 pp; CPI year-ended "
"-0.18 / -0.23 / -0.20 pp (-0.35 / -0.40 / -0.33), inside the RBA comparator band -0.10..-0.25; the 10-year yield +0.21 / +0.26 / +0.26 pp (+0.21 / +0.09 / "
"+0.12). After a consumption shock the real rate -0.90 / -0.96 / -0.95 % (-0.87 / -0.76 / -0.77); after public spending -1.54 / -1.24 / -1.58 % (-1.47 / "
"-1.03 / -1.32). The permanent commodity arm unchanged to 0.02 (HY CPI year-ended -0.148 for +0.147, two lobes of equal size). Parity-1 "
"business-investment share 58.41 % (74.07).\n"
"- **Long-run rows, R0, eighteen arms** (" + EV + "EUL1_lr_R0_report.txt`, `EUL1_q400_R0_report.txt`). 77 rows not passing at Q200 (87 on EML3, 42 on "
"ABL1). At Q400 nine fail (11; 5): the five standing `AU_KB_NM` rows; `eps_eff_wdr` exports 1.050 (tolerance 0.05); `AU_NFA_GDP` after `eps_s` +0.22, "
"`eps_ustar_B` -0.30 and `eps_tp` -0.13 (tolerance 0.05). After `eps_i` NFA is +0.71 % of quarterly GDP at Q200 and +0.21 at Q400 (-8.84 and -2.92 on "
"EML3). After the permanent commodity rise at Q400: unemployment gap +0.0002 pp, the real rate -3.64 %, ⚠ `AU_NFA_GDP` -24.41 % of quarterly GDP, still "
"moving, as on EML3 (not ruled; §1.-1206).\n"
"- **The forward walls** (run stamp 2026-11-25 22:59:15; " + EV + "EUL1_pf_gates.txt`): **W1, W2 and W3e TRUE**. W3e WARN under R462: `AU_IB_M` 0.99617, "
"`AU_PQ_NM` 0.99762. K5 PASS; the level-fed control FIRES.\n"
"- **The landing tail** (`tools/eu_landing_tail.sh`, " + EV + "EUL1_tail.out`). " + TAIL + " Guard pins that followed the row: Check X S4 EXPECTED zero "
"`au_em_b` (45 adjudicated); PV-TAB classes `au_ru_k` as CALIBRATED (derived, imposed). Check DN's eight failing pointers re-quoted. Check W: drift saved "
"(" + EV + "check_W_drift_before_refreeze_EUL1.txt`), every verdict token compared before the re-freeze (" + EV + "check_W_tokens_EUL1.txt`): eight "
"reports identical; the cutover package's two import lines false -> true; the monetary report's band comparator false -> true (six of seven comparators "
"outside, as on ABL1) and its FX phase pin no longer breached. Re-frozen citing this entry.\n"
"- **Paperwork** (`tools/eu_paperwork1.py`, `tools/eu_paperwork2.py`). Disclosures: line 94 added; notes on lines 18 and 93. The Check SCN allow row's "
"count (94 lines), the build history's parity-1 quote (58.41 %), the regenerated KL, DD-DESC, the paper's generated tables and the dd appendices, Check "
"I counts (565 / 466 / 239 / 866), the rulings index.\n"
"- **For the principal.** (i) Ruling R474 (imports read, not walled, in wall C1) no longer binds: imports fall. It is left in place; restoring the wall "
"is one edit in `auspac/parity/cutover_package.m`. (ii) R472's two cost-push cells are larger (-0.92 / -1.05 %). (iii) The D3 pin still prints those two "
"cells as newly lost at every light battery; pinning them open under R472 is a pin edit not made. (iv) The external balance after a permanent commodity "
"rise is as on EML3 (not ruled). (v) NOT committed.\n"
"- **Not done, owed.** A FULL battery (owed since §1.-1198; needs the R0 T = 800 baseline pass first). A block-level re-estimation of the gap law's "
"momentum at the new loading, if the form is kept. The US inflation leg of the R0 literal on the live US law (row UIP's kind of correction). HY's "
"forward walls separately.\n"
"- **Way back.** Delete the ROW EU block and its history lines in `auspac/model/apply_review_rows.m`; the harness lines are inert without the row. "
"Then a pilot, a launch recalibration and a light battery: the model is row EM as landed on EML3.\n"
"- **Stated limits.** One light battery: long-run rows in R0 only, on eighteen arms; the forward walls run alone. The momentum estimate is conditional "
"on the ported loading. The discount 0.92 and the belief companion are the reference's.\n\n")
anc = '### 1.-1207 📐⭐⭐⭐ 2026-11-25:'; assert s.count(anc) == 1; s = s.replace(anc, entry + anc)

h0 = '> ⭑⭑⭑ **CURRENT STATE (2026-11-25, §1.-1138..-1207).'; assert s.count(h0) == 1
i = s.index(h0); j = s.index('\n', i); oldh = s[i:j]; newh = oldh
rep = [("CURRENT STATE (2026-11-25, §1.-1138..-1207). AUSPAC has ONE model: the dd-form model in `auspac/`, joint blob 426d9158728e on the LIGHT record EML3 "
        "(§1.-1206; converges in R0, MCE and HY; fresh launch calibration, Check RC PASS; forward walls W1, W2 and W3e TRUE). ROW EM (RULING R471,",
        "CURRENT STATE (2026-11-26, §1.-1138..-1208). AUSPAC has ONE model: the dd-form model in `auspac/`, joint blob 23fbb13836c9 on the LIGHT record EUL1 "
        "(§1.-1208; converges in R0, MCE and HY; fresh launch calibration, Check RC PASS; forward walls W1, W2 and W3e TRUE). ROW EU (RULINGS R475, the "
        "principal: \"1. use 1.0; 2. real spread for a real exchange rate (unless you disagree), 3. once 1, 2 done move onto landing\", and R476, the overnight "
        "go-ahead), PROVISIONAL: the exchange rate's expectation is explicit and the closure reads the rule's rate. The integral of row EM reads the policy "
        "rule's rate without its residual, its hard-coded jump is zero, and the gap law carries an explicit expectation of the REAL rate-gap spread at 1.0 of "
        "its discounted expected sum (the belief layer's forecast in R0, model-consistent in MCE and HY), in gap form. Per +100 bp the real exchange rate "
        "-0.88 / -0.96 / -1.08 % and GDP -0.31 / -0.35 / -0.34 % (R0 / MCE / HY); CPI year-ended -0.18 / -0.23 / -0.20 pp, inside the RBA comparator band; "
        "imports FALL again (R474's exclusion no longer binds, kept until ruled); the decade-long tail after a policy shock is gone; the permanent-shock "
        "closure is unchanged. D3 prints R472's two cost-push cells only, now -0.92 / -1.05 % in MCE / HY. R0 long-run rows: 77 not passing at Q200, 9 "
        "failing at Q400. BEFORE IT (the light record EML3, joint 426d9158728e, §1.-1206, where a policy shock left a real appreciation of 1.1 % at ten "
        "years and imports rose), ROW EM (RULING R471,"),
       ("the read of §1.-1207 is NOT committed.", "the read of §1.-1207 and row EU (§1.-1208) are NOT committed."),
       ("WAYS BACK: row EM by deleting its block", "WAYS BACK: row EU by deleting its block and history lines in `apply_review_rows.m` (§1.-1208) and a pilot; row EM by deleting its block")]
for a, b in rep:
    assert newh.count(a) == 1, a[:70]; newh = newh.replace(a, b)
oldmark = oldh.replace('> ⭑⭑⭑ **CURRENT STATE', '> ⚪ **[superseded 2026-11-26, §1.-1208]** ⭑⭑⭑ **CURRENT STATE', 1)
s = s[:i] + newh + '\n' + oldmark + s[j:]
open(reg, 'w', encoding='utf-8').write(s); print('1.-1208: register entry (R475, R476) and header written')
