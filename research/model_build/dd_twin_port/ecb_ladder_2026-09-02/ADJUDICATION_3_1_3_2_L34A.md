<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 83a92299 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-05 -->
# ADJUDICATION — JOINT STAGE S7 (rows 3.1 + 3.2 + Part D = 1.3), landing battery **L34A**
<!-- inputs: DIGEST_3_1_3_2_L34A.md; STAGE_SPEC_3_1_3_2_JOINT_v2.md §2–§4 (+R13-P §(10)); PREREG_3_1_3_2_JOINT.md +A1/A2; biphasic_legs.csv vs _BEFORE_3_1_3_2.csv; R10-P §1.-319, R13-P §1.-320 ADOPTED -->

## §5 OUTCOME

| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | `endo 374 (aux 66) \| exo 122 \| param 736`; `mod_sha1` changes | exactly that; `6d584195df63 → 6ef474fb5a70` (`git hash-object` matches) | **HIT (exact)** |
| P2 | both literals compiled, `100*AU_PV_I_UIP` in `AU_S_GAP`, `au_i10y_i` 0, `au_s_uip` 0.0185 | `au_s_uip +0.0185000000`, `au_s_pi +1.0000000000` compiled (C14); C7 "five bridges visible" in both laws; 133 legs moved | **HIT** [compiled-grep line itself not quoted — *inferred*] |
| P3 | PILOT ALL PASS; ranges/OLS reproduce L33A to 1e-10; mints stamps-only | no ABORT in any `L34A_*` log (the one grep hit is prose); terminal fixed point relres 1.133e-15 (wall 1e-10) | **HIT with gaps** — `PILOT GATE: ALL PASS`, BGP triple, mint stamps and `rangeOLS` **not quoted**; owed at L34B |
| P4 ⭐ | 10y +0.206 pp @Q2, band [+0.185,+0.215] | **+0.051449 %/q @Q2 = +0.2058 pp** vs certified +0.2062 | **HIT** (0.2 % of certified) |
| P4a | `AU_I10Y_GAP(Q1) = AU_PV_I_UIP(Q1) = 0` exactly | not printed; implied exactly by `eps_i/RER twin_hump = +2.5065e-06 @Q1` (= `irf_s(1)`, the price leg alone) and by the 10y peak at Q2 | **HIT** [inferred] |
| P4b | fragile set ≥0.95 **before** = exactly `eps_g/unemployment_{rate,gap}` 0.9775 sign_ok 1 | BEFORE csv confirms exactly those two | **HIT on the pre-statement.** AFTER set is NEW and must be re-pinned: `eps_s/policy_{ann,qtr}` 0.977589 (sign_ok 1), `eps_ustar/consumption_pct` 0.960027 (sign_ok 1, **new entrant**), `eps_tot_perm/unemployment_{rate,gap}` 0.996494 (sign_ok 0, INVERTED); `eps_g/unemployment` **left** the set |
| P5 | `eps_i`/RER peak **−0.45 ± 0.25 @Q4–Q9** | **−0.596809 @Q8**, 45 % of certified −1.3202 (was 9.6 %) | **HIT** (inside band and window) |
| P6 (cl. 1) | `irf_s(1) = +4.43e-03`; wall TRUE; `fx_strict` FALSE | `irf_s(1) = +2.506e-06` (R0), `fx(1) = −1.503e-03` (PF); R10-P's five terms **TRUE** in both; `fx_strict` FALSE (R0) / TRUE (PF) | **MISS on the number (1770×), HIT on the wall.** ⭐ **THE FINDING:** M1's `a = +4.17e-03` was measured on the OLD model, whose **contemporaneous** `AU_I10Y_GAP(1) = +0.1214` fed Q1 prices; with the 10y now a lagged PV that channel is gone and the Q1 price response collapses — **the twin's "Q1 price puzzle" WAS the contemporaneous-10y artefact this stage removes** [stated by composition]. Ex post the Part-D decision was robust to the R10 branch: `+2.506e-06` also clears option (c)'s `tol = 1.12e-04` |
| P7 ⭐ | R8 leg stays NEGATIVE at Q16 (−0.05…−0.60), `t1b` 0→0 | **`twin_at_cert_peak +0.0515760`, sign CORRECT, `t1b` 0→1**, label INVERTED→LOBE-ORDER | **MISS — and F2 is FALSIFIED by its own pre-registered falsifier.** The UIP leg *does* carry the certified channel, at 5.6 % of it |
| P8 | row 1.3's five legs no worse | `pop_bar/RER` +0.0261→**+0.0765** (cert +0.0329, sign ok); `ustar/RER` +0.0266→**+0.0424** (cert +0.0378, ≈ on it); `eps_s/policy_{ann,qtr}` argmax **restored** to the sign-correct lobe −0.1884 @Q9 (cert −0.36149), `t1b` 1→1; `eps_g/exports_pct` cert-quarter +0.0042→**+0.0190** (4.5× further from cert −0.0578) and argmax flipped AWAY | **4 of 5 HIT, 1 MISS** (`eps_g/exports_pct`) |
| P9 | `eps_g/RER` `twin_at_cert_peak` → ≈ −0.2, `t1b` stays 1 | +0.0234635, `t1b` **1→0**; argmax −0.037921 @Q6 (sign-correct, 30 % of cert) | **MISS on both halves.** Its embedded clause claim is adjudicated below |
| P10 | `eps_i/business_investment_pct` back to 0.916× certified | **−2.153414 @Q10 vs cert −2.156765 @Q11 = 0.9984×, verdict INSIDE** | **HIT, better than predicted** (phase quarter Q10-vs-Q11 is a Tier-2 miss, non-blocking, already MISS at L34W) |
| P11 | ≥120 of 145 legs move | 133 | **HIT** |
| P12 (cl. 1) | PF every host OWN, in band | `AU_IB_NM` 0.036 of wall [band 0.005–0.09], `AU_IH` 0.175 [0.173±0.03], `AU_PQ_NM` 0.000 (own +1.5852e-2) — all **OWN** | **HIT**; no `AU_S_GAP` PF drift flagged |
| P13 | Check H two new clean rows; ZIMIC unchanged | Check H **absent from the guard-sweep DELTA list ⇒ unchanged/PASS** [inferred]; the two rows' residuals and ZIMIC **not quoted** | **HIT [inferred]** — explicit numbers owed at L34B |
| P14 | coverage 157→159 | 157 (pins not yet written — a docs step); `check_coverage` logged FAIL(1) but re-runs **PASS** (157/377, UNADJ 0, SUM 377) | **MISS (moot)**, as at L31B; the logged-vs-live discrepancy must be reconciled at L34B |
| P15 | Check BR +11 rows; T1 row OPEN→EXPECTED | `au_s_pi … live ratio 100 : OPEN — now satisfied: re-adjudicate the row` | **HIT on the measurement**; the registry note is the docs step (BR still FAIL(1) until written) |
| P16 | TOTALGAP 107 ± 6 / INSIDE 18 ± 4 | **107 / 18, both exactly at pin** | **HIT** |
| P17 | `FX_Q1_POS_PIN` written from the measured value | **no live pin row written**; reader parsed `#` history rows and reported BREACHED | **MISS — instrument defect, fixed; first-pin deferred to L34B (C-W3)** |

## CONTROLS

**NOT TRIPPED, with the deciding line:** **C1** ranges printed pre-build, launch 1993Q2, `AU_U_GAP`/`AU_PI_M` end 2025Q4 with every regressor at (−1), **`AU_I_US` carried-forward count = 0** — the disclosed inherited fill did not bite. **C3** `sd` 0.1301 / 0.2535 vs `AU_I10Y_GAP` 0.5173, all inside bounds. **C6** 14 and 15 term contributions printed at 2026Q1. **C7** "five bridges visible, none on the other nine" (3.1); "none on `AU_PI_US_GAP` or `(AU_I_US−AU_IBAR_US)`" (3.2). **C10** the three `pf_termpe` lines and the front-loading line quoted (0.000 / 0.000). **C11** `diff_legs.py` ran, 145→145, 7 flips, whole-table `t1b` sweep produced 3 transitions. **C13a/b** `au_i_ss==au_iss_dom`, `au_s_uip==alpha_s_uip` PASS. **C15** `irf_s(1:12)`, all five wall terms and `fx_strict` printed separately — this control is what made the pin artefact adjudicable rather than fatal. **C16** all four `au_s_*` resolve to one name, 0 substring collisions. **C-D1** `au_s_pi = 0.01 × S_BRIDGE(100) = 1.0000000000 == compiled`. **C-W1/W2** the wall landed alone at L34W with TIER 1 STRUCTURAL PASS in R0 and no `fragility_probe` count move reported.

**NOT REPORTED — no control declared a failure, so clause 4 does not trip, but these are not verified and are owed at L34B:** **C2** (whole-series law sweep, 1e-12, both laws), **C4** (the digest finds no labelled C4 line; `au_rkb_i10y`/`au_rkb_ar_L1` reproduction to 1e-10 is left ambiguous between +0.7208/+0.2327 and +0.6133/+0.3209 — **this one must be confirmed**: `AU_I10Y_GAP`'s *history* is still DATA, so the OLS must be byte-identical to L33A; a moved OLS would be a real finding), **C5** (the Φ/h recompute over all 29 coefficients incl. the `devss` pair — the control row 3.1's adjudication specifically owed forward; its absence leaves the literals verified only by text-parse for a second stage running), **C8**, **C9**, **C12**, **C14** (parameters printed, the Q1 decomposition summing to `irf_s(1)` to 1e-12 not shown), **C17**, **C18** (the §1.-320 register number and the R8 member count the battery read are **not printed** — required at L34B). **C-W3** deferred to L34B by design.

## CLAUSES

**1 — NOT TRIPPED, two artefacts adjudicated.**
*(a) The two `fx_ok = false` tokens are an instrument artefact of this stage's own new pin reader* [stated by the orchestrator; corroborated by the reports]: R10-P's predicate prints **true** in both regimes (R0 window form + peak + `pos = [1]`; PF `pos = []`), and `fx_q1_pos_pin.txt` contains **no live rows** — the reader parsed `# R0 | −4.124619e-02` history comments as pins. Note the failure direction: the artefact turned a wall **FALSE**, so it cannot have hidden a breach; and C15 prints the five terms independently, which is why it is adjudicable rather than fatal. §4's "an abort in the stage's own instrument code on a non-pinning call is diagnosed and re-run under an addendum" is the governing sentence → **ADDENDUM A3**, re-run at L34B.
*(b) `RB3A PROBE: KILL at K0` is K0a, the archived-file identity leg, FALSE BY CONSTRUCTION after any model change until `refresh_before.sh` runs.* **K0b is TRUE** — F3's re-applied regex works, the ON/OFF diff is exactly one line and the perceived weights are absent — and K1–K6 are true. §4 clause 1 names `K7-preview`, not K0. **NOT a kill.**
No own-rate REFUSAL (three hosts OWN); no BGP/PF wall set regression reported; no abort.

**2 — NOT TRIPPED, conditionally.** TOTALGAP **107** and INSIDE **18** both exactly at pin. Check Z 43 → 51 (+8). Attributed: **+2** retirement notes (`eps_c/RER`, `eps_g/RER` pinned DEFECT no longer appears — both re-classed to `ATTRIBUTED(unported:financial)` because the UIP leg gave the FX block a real response); **+3** UNPINNED DEFECT — `eps_i/gdp_pct` (the IB chain re-shaped: IB is now INSIDE at 0.998×, GDP −0.7303 vs cert −0.6359), `eps_tot_perm/unemployment_{rate,gap}` (the knife-edge pair's argmax crossed to the wrong lobe, re-classing `ATTRIBUTED(unported:employment)` → DEFECT); **+1** new knife-edge `eps_ustar/consumption_pct` 0.960027 (ratio rose from 0.914808); **+1** S6 regression-register entry `eps_i/consumption_pct` INSIDE→ATTRIBUTED(unported:wages), which is also the −1 that offsets IB's +1 and keeps INSIDE at 18. **7 of 8 attributed; 1 is UNRECONCILED because the byte-exact 43-item L34W list was not archived.** Both BEFORE csvs exist, so the list is regenerable: **L34B must print the 51-item list beside a regenerated 43-item L34W list with every delta named. An unattributable delta trips clause 2 at L34B.**

**3 — NOT TRIPPED. Seven flips, ruled one by one against the sentences as written.**
- `eps_c/RER` +0.0121→**−0.0877** (cert −0.023961 @Q12) and `eps_g/RER` +0.0094→**−0.0379** (cert −0.127553 @Q17): **TOWARD at argmax** — both were wrong-signed at argmax before and are sign-correct now, with troughs 7× and 4× larger. `t1b_sign_ok` **1→0**, label **LOBE-ORDER → (none)**, lobe ratio 0.683 (`eps_g`) — **not fragile**. *Ruling:* clause 3's head kills a flip **AWAY**; these flipped TOWARD. Clause 3(b)'s first sentence gates on a `T1:LOBE-ORDER` label; the §1.-299 refinement's kill trigger is "**a `T1:INVERTED` label** … when `t1b_sign_ok` CHANGES 1 → 0". **The AFTER label is `(none)`. No sentence in §4 makes a bare 1→0 transition a kill.** What broke is **PHASE**: the twin's FX response is now *faster* than production's (trough Q5–Q6 against certified Q12/Q17), so by the certified quarter it has already reverted and overshot. Phase is **Tier 2's** object and is non-blocking by ruling (`monetary_irf.m:63`; "TIER 2 PHASE MISS on 69" is standing). → **not a kill; DEFECT/ATTRIBUTED re-pinned with both numbers.**
- **Does P9 bind?** **No, and I own the error.** P9 is a §2 *prediction*; it asserted what clause 3(b) *would do* and was **wrong about clause 3(b)**, which gates on an INVERTED label that did not appear. §4 is the kill list "written before the battery"; a mis-reading of §4 inside §2 cannot enlarge §4. This is row 3.1's P5 lesson in mirror image — *a prediction about a CLAUSE must be derived from the clause's own words, never asserted beside a leg number.* P9 scores MISS and its embedded clause claim is **withdrawn as a mis-reading, disclosed, not silently dropped**.
- `eps_s/policy_rate_{ann,qtr}` +0.2060→**−0.1884** (cert −0.36149 @Q12), `t1b` 1→1, `at_cert_peak` −0.1322: **TOWARD** — row 1.3's leg **RESTORED**, the argmax now sits on the sign-correct lobe. Not a kill; a payment.
- `eps_tot_perm/unemployment_{rate,gap}` +0.0335→**−0.0389** (cert +0.0687 @Q11): **AWAY at argmax**, `t1b` **0→0**, label **INVERTED**, lobe ratio **0.996494 ≥ 0.95 FRAGILE**. *Does 3(a) bite when 3(b) covers the label?* **No — 3(b) is written as a qualification ON the head sentence ("with these pre-registered qualifications"), and its subject is "a flip"; without a flip there is nothing for it to exempt.** This is verbatim row 0.7's knife-edge class, the **fifth** crossing (§1.-301 recorded the fourth): **pinned OPEN with both lobes (+0.0388 @Q20 / −0.0389 @Q6), NOT a kill** — exactly as P4b pre-stated.
- `eps_g/exports_pct` −0.0173→**+0.0287** (cert −0.057784 @Q19): **AWAY at argmax**, `t1b` **0→0**, label **INVERTED**, lobe ratio **0.664520 — NOT fragile**. R8 does not cover it; 3(b)'s *second* sentence (the row-0.7 class) requires FRAGILE and does not reach it; but 3(b)'s **first** refined sentence does: "a `T1:INVERTED` label is a clause-3(b) kill **only when** `t1b_sign_ok` CHANGES 1 → 0". It did not change. → **NOT a kill under the sentences as written**, and the substance agrees: the leg's certified-quarter sign was already wrong before the stage, so re-ordering its lobes is not new sign evidence. ⚠ **But it is a REAL deterioration that no clause sees**: at the certified quarter the twin went +0.0042 → +0.0190, **4.5× further** from a −0.0578 certificate, while TOTALGAP stayed flat (DEFECT before and after). **Disclosed, re-pinned with both numbers, and filed as the second half of R14.**
- `eps_pibar_au/RER` (the R8 leg) — see the status statement below; **TOWARD** (`t1b` 0→1), so no exemption is load-bearing.

**4 — NOT TRIPPED.** No control reported a failure. Eleven controls are **not reported** (above) and are owed at L34B; C4 and C5 are the two that matter.

**5 — NOT TRIPPED.** Check H absent from the guard-sweep **delta** list ⇒ unchanged [inferred]; ZIMIC not reported. Explicit residuals for both new identities and the ZIMIC ceiling owed at L34B; if either row is non-clean, **fix the construction, never the pin**.

## THE R8 LEG — STATUS STATEMENT
`eps_pibar_au/real_exchange_rate_pct`: `twin_at_cert_peak` **−0.0041897 → +0.0515760** against certified **+0.918572 @Q16** — the sign at the certified quarter is now **CORRECT**, `t1b_sign_ok` **0 → 1**, label INVERTED → LOBE-ORDER, with a −0.499 @Q4 appreciation lobe as the reported argmax (lobe ratio 0.163). **|twin| = 0.0516 > 0.0459 = 5 % of certified ⇒ R8's own membership rationale ("a twin response under 5 % of certified in every state measured") has LAPSED**, exactly as R13-P pre-stated. Both membership conditions now fail: the channel landed (row 3.2), and the response is 5.6 % of certified with the right sign. R13-P kept the block IN FORCE for *this* adjudication and I apply it — the flip is TOWARD, so the exemption changed nothing. **The block must be EMPTIED by the register entry §1.-321, never by a pin edit** (§1.-288). My spec's F2 (the arithmetic predicting the wrong sign) is **falsified by its own pre-registered falsifier**; M2 is no longer needed to decide R13, though the `alpha_s_rlong` share of the remaining 18× gap is now row 3.3's measured object.

## VERDICT: **LAND** — rows **3.1**, **3.2** and **1.3** together (no split outcome, §1.-289 precedent)
Conditional on the closing battery **L34B**: (i) the fixed `FX_Q1_POS_PIN` reader printing `TIER 1 STRUCTURAL PASS` in R0 **and** PF and writing the first-pin rows from measured values (C-W3); (ii) `refresh_before.sh` run **after** this green landing, then `RB3A PROBE: PASS through K6`; (iii) controls C2, C4, C5, C8, C9, C12, C14, C17, C18 printed, with C4's OLS reproduction and C5's 29-coefficient recompute explicit; (iv) Check Z's 51-vs-43 diff itemised. Any of these failing at L34B re-opens the clause it belongs to.

## PINS TO WRITE
| row | old | new | reason |
|---|---|---|---|
| `coverage_map_pin.txt` `pv_i`, `pv_i_uip` | SUBST | **PORT** | both literals landed; `s_gap` → PARTIAL naming `alpha_s_rlong`, `alpha_s_nfa`; `i_10y_eh` stays SUBST, `i_10y` PARTIAL |
| `coverage_pin.txt` | 157 / 0 | **159 / 0** | +2 PORT rows; SUM control 377 |
| `unit_bridges_pin.txt` | — | **+11 rows** | 5 bridges in each literal + `100*AU_PV_I_UIP` |
| Check BR `au_s_pi` T1 row | OPEN (by design) | **EXPECTED** | live ratio 100 == expected 100; T1 CLOSED; the "runs at 1/100" note goes `[superseded 2026-09-05]` |
| `identity_history_pin.txt` | — | **+2 rows** (`AU_PV_I`, `AU_PV_I_UIP`) | two new residual-free identities |
| `equivalence_pin.txt` R8 block | 1 member | **0 members**, by the §1.-321 register entry | channel landed + rationale lapsed (0.0516 > 0.0459) |
| `equivalence_pin.txt` DEFECT rows | `eps_c/RER`, `eps_g/RER` | **RETIRED** into `#` history, replaced by ATTRIBUTED(unported:financial) notes carrying argmax **and** cert-quarter numbers | the two retirement findings |
| `equivalence_pin.txt` new DEFECT rows | — | `eps_i/gdp_pct`, `eps_tot_perm/unemployment_{rate,gap}` (both lobes), and **`eps_g/exports_pct` re-noted with +0.0042 → +0.0190 at Q19** | the 3 unpinned DEFECTs + the uncaught deterioration |
| `equivalence_pin.txt` FRAGILE block | `eps_g/unemployment_*` ACTIVE 0.9775; `eps_s/policy_*` DORMANT 0.9401 | `eps_s/policy_*` **0.977589 ACTIVE**; `eps_ustar/consumption_pct` **0.960027 ACTIVE (new)**; `eps_tot_perm/unemployment_*` **0.996494 ACTIVE (fifth crossing)**; `eps_g/unemployment_*` → **DORMANT** | the AFTER ≥0.95 set |
| `FX_Q1_POS_PIN.txt` | no live rows | **first-pin R0 +2.506459e-06 / PF −1.503005e-03, from measured values**, at L34B | P17 / C-W3 |
| TOTALGAP / INSIDE | 107 / 18 | **107 / 18 — UNCHANGED**, re-pinned with the offsetting reason (`eps_i/IB` **enters** INSIDE, `eps_i/consumption_pct` **leaves**) | clause 2 |
| `au_s_uip` | CALIBRATED (P64, 0.3400358480) | **PORTED 0.0185** | Part C |

## TEXT TO CARRY

**Register `§1.-321` headline.** `### 1.-321 ✅★★★ 2026-09-05: [dd-twin] ✅ THE JOINT PHASE-3 STAGE LANDED — ROWS 3.1 + 3.2 + 1.3 ON ONE BATTERY L34A (closing L34B), endo 372→374 (aux 66) | exo 122 | param 738→736 | mod_sha1 6d584195df63→6ef474fb5a70, 133 of 145 legs moved, TOTALGAP 107 / INSIDE 18 UNCHANGED at pin. Production's pv_i and pv_i_uip literals are LIVE (AU_PV_I, AU_PV_I_UIP; 29 coefficients, ten visible bridges), AU_I10Y_GAP is the lagged PV, AU_S_GAP takes −au_s_uip*(100*AU_PV_I_UIP) with au_s_uip RE-PORTED to alpha_s_uip = 0.0185 (the P64 calibration and the uip_free OLS RETIRED), and T1 IS PAID: au_s_pi = alpha_s_pi × S_BRIDGE = 1.00, Check BR's standing by-design failure now satisfied. THE STAGE PAYS ITS CENTRAL PREDICTIONS: the 10y +0.2058 pp @Q2 against a certified +0.2062; eps_i/business_investment_pct −2.1534 @Q10 against cert −2.1568 = 0.998× and verdict INSIDE (was 1.676×); eps_i/RER −0.5968 @Q8 = 45 % of certified (was 9.6 %), inside the pre-registered −0.45 ± 0.25 band; row 1.3's five legs restored, the eps_s/policy pair's argmax back on its sign-correct lobe. ⭐ THE R8 LEG'S SIGN IS RESTORED: eps_pibar_au/real_exchange_rate_pct twin_at_cert_peak −0.0042 → +0.0516 against cert +0.9186, t1b_sign_ok 0→1 — and 0.0516 > 5 % of certified, so R8's own membership rationale HAS LAPSED and THIS ENTRY EMPTIES THE BLOCK to zero members. THE SPEC'S F2 ARITHMETIC (predicting the wrong sign from ibar's absent pibar loading) IS FALSIFIED BY ITS OWN PRE-REGISTERED FALSIFIER; the residual 18× gap is row 3.3's alpha_s_rlong object. ⭐ M1's Q1 PRICE PUZZLE IS EXPLAINED AND GONE: the measured Q1 is +2.506e-06, not the +4.43e-03 M1's arithmetic predicted, because M1's `a` was measured on the OLD model whose CONTEMPORANEOUS 10y fed Q1 prices — the puzzle WAS the contemporaneous-10y artefact this stage removes, and the Part-D decision is robust to the R10 branch ex post. Clause 3 ruled on seven flips: five TOWARD (eps_c/RER, eps_g/RER, the eps_s/policy pair, the R8 leg) and two AWAY at argmax — eps_tot_perm/unemployment (ratio 0.996, INVERTED, t1b 0→0) is row 0.7's knife-edge class on its FIFTH crossing, pinned OPEN with both lobes; eps_g/exports_pct (ratio 0.665, INVERTED, t1b 0→0) is not a kill under the §1.-299-refined 3(b) as written, BUT ITS CERTIFIED-QUARTER VALUE WENT 4.5× FURTHER AWAY (+0.0042 → +0.0190 vs cert −0.0578) WITH NO CLAUSE SEEING IT — disclosed and filed. eps_c/RER and eps_g/RER carry t1b_sign_ok 1→0 with label (none) and a TOWARD argmax: a PHASE mismatch (Tier 2's class, the twin's FX now faster than production's), which no §4 sentence kills. ⚠ MY OWN P9 PRE-STATED "if t1b goes 1→0 the stage REVERTS on clause 3(b)"; THAT WAS A MIS-READING OF CLAUSE 3(b), WHICH GATES ON AN INVERTED LABEL THAT DID NOT APPEAR — a prediction cannot enlarge the kill list, and this is row 3.1's P5 lesson in mirror image. RULING CANDIDATE R14 FILED (the principal's), two halves: (i) is a bare t1b_sign_ok 1→0 with no label and a TOWARD argmax a kill, or Tier 2 phase? (ii) should clause 3 gain a certified-quarter MAGNITUDE leg for legs whose sign was already wrong? Two artefacts adjudicated, neither a kill: the two fx_ok=false tokens are this stage's own new FX_Q1_POS_PIN reader parsing #-commented history rows (R10-P's five terms print TRUE in both regimes; the artefact turned a wall FALSE, which cannot hide a breach) — ADDENDUM A3, fixed, re-run at L34B; and rb3a's KILL at K0 is K0a, the archived-file identity leg, false BY CONSTRUCTION after any model change until refresh_before.sh runs, with K0b (F3's re-applied regex) and K1–K6 all TRUE. PF every host OWN (0.036 / 0.175 / 0.000). Check Z 43→51, 7 of 8 attributed, 1 unreconciled because L34W's byte-exact list was not archived — L34B must itemise it. ELEVEN CONTROLS ARE NOT REPORTED AND ARE OWED AT L34B, C4 (the AU_RKB_GAP OLS reproduction) and C5 (the 29-coefficient Φ recompute, owed since row 3.1) FIRST.`

**Ledger notes** (`WORKFLOW_STATUS.md`, `LANDED | L34A | §1.-321 | 2026-09-05`):
- **3.1** — `AU_PV_I` live (14 terms, 5 bridges), `AU_I10Y_GAP = AU_PV_I + res_AU_I10Y`, `au_i10y_i0/i1` retired; 10y +0.2058 @Q2 = 0.998× certified; **T10 CLOSED**; A1's history placement carried (block after `dbase.AU_I_US`, `financial.m:310`), A2/F3's `build_joint_mce.m` regex re-applied and K0b true.
- **3.2** — `AU_PV_I_UIP` live (15 terms, 5 bridges, the −0.08 realised foreign term with **no** bridge asserted); `AU_S_GAP` takes `−au_s_uip*(100*AU_PV_I_UIP)`; `au_s_uip` PORTED 0.0185, the P64 override and `uip_free` OLS deleted; `eps_i`/RER 9.6 % → 45 % of certified; `eps_i`/IB **INSIDE**.
- **1.3** — **T1 PAID**: `au_s_pi = pprod('alpha_s_pi') × S_BRIDGE = 1.00`, `S_BRIDGE` READ from `financial.m:626`; Check BR's `au_s_pi` row OPEN → EXPECTED; the §1.-280(3) five-legs finding restated and **discharged** (4 of 5 improved, `eps_g/exports_pct` disclosed).
- **R8** — block **EMPTIED** at §1.-321: channel landed and rationale lapsed (`|twin| 0.0516 > 0.0459`); the leg stays an OPEN DEFECT in Check Z with a LOBE-ORDER note carrying both lobes (+0.0816 @Q23 / −0.4994 @Q4) and `twin_at_cert_peak +0.0516` vs cert +0.9186.
- **R14** — NEW ruling candidate, OPEN, the principal's (both halves above).

**SYNTHESIS `A1.23`.** > A1.23 (2026-09-05, `L34A`, §1.-321): the joint Phase-3 stage LANDED — **T10 CLOSED** (the twin's term structure is production's `pv_i`, +0.2058 pp @Q2 against a certified +0.2062) and **T1 PAID** (`au_s_pi` 0.01 → 1.00, the `×100` class bridge Check BR has flagged by design since row 1.3); `eps_i/business_investment_pct` is INSIDE at 0.998× of certified and `eps_i`/RER reaches 45 % of it; the R8 leg's sign is restored at the certified quarter and **the R8 block empties to zero members by this entry**. New ids named here: ruling candidate **R14** (clause 3's treatment of a bare `t1b_sign_ok` 1→0 with a TOWARD argmax, and a certified-quarter magnitude leg) and row **4a-B8** (the twin's missing `fx_phase` ratchet, filed at spec time).

**Check U — README §6.2 / RDP restatements (17 stale rows, S1).** README §6.2: business-inv peak `−1.9874 → −0.9546`; GDP peak `−0.3629 → −0.3714`; parity-1 business-inv `167.62 % → 99.84 %`; the PF pin triple; RDP: `endo`/`param` counts (374 / 736), the parity-tier line, the population multiplier, the coherence row, and the RBA year-ended-CPI row — each re-read from the live artefact, never carried from prose.

**Check T — `financial.mod:364` comment reword** (prose, not a model fact): the claim "STILL NOT WIRED: `AU_TP_GAP` / `AU_CP_GAP` into `AU_I10Y_GAP` (filed; would double-count)" is now read against `AU_I10Y_GAP`'s drivers `{AU_PV_I, res_AU_I10Y}`. Reword to name the new law explicitly — "`AU_I10Y_GAP = AU_PV_I + res_AU_I10Y` (row 3.1); `AU_TP_GAP` and `AU_CP_GAP` remain unwired into it, because `res_AU_I10Y` inverts on history to exactly `tp + cp_gap` and adding them would double-count — filed, unchanged" — which makes all three Check T candidates resolvable without touching a single equation.

**`refresh_before.sh`.** Run **after** this landing is green and **before** L34B, so `before/model/consumption_joint_mce.mod` is the post-3.1/3.2 archive; then L34B must print `RB3A PROBE: PASS through K6`. Do **not** refresh it before the landing is adjudicated — the stale archive is what makes K0a a *detector* rather than a formality.

---
## VERIFIER READ (b), 2026-09-05 (Fable, fresh context): **STOP** — (1) clause 3 IS TRIPPED as written on `eps_g/exports_pct`: flips are scored at ARGMAX (`diff_legs.py:66` on the `reported` column), −0.017324 → +0.028698 vs cert −0.057784 is AWAY, the leg is one of row 1.3's five where the prereg says "its sign IS licensed and a wrong sign kills" (PREREG:197-198) and spec v2 P8 says "Any AWAY ⇒ clause 3"; the exemption relied on (the §1.-299 refinement) conditions the non-kill on a FRAGILE path (ratio ≥ 0.95) and this leg is 0.6645; (2) the clause-2 attribution was wrong (INSIDE enters: eps_i/IB AND eps_i/dwelling; leaves: eps_pibar_au/gdp_pct and eps_tot_perm/cpi_inflation_qtr_pp — eps_i/consumption_pct was already ATTRIBUTED in both csvs); (3) emptying the R8 block at §1.-321 contradicts the adopted §1.-320 (the block empties at 3.3; the lapse is RECORDED, and the twin's +0.0516 via a leg production measures at −5e-06 is a fidelity discrepancy to file for row 3.3, not R13-P's falsifier). Agreed: eps_c/RER and eps_g/RER's bare 1→0 with label (none) is not killed by any §4 sentence (P9's withdrawal legitimate; but "phase non-blocking by ruling, monetary_irf.m:63" is false — :56,59 say TIER 2 BLOCKS / NOT DEMOTED; the non-kill rests on §4's text alone); the eps_tot_perm pair is exempt by the refinement's SECOND sentence (0.9965 ≥ 0.95), and P4b did NOT pre-state it (BEFORE ratio 0.884); both artefacts (pin reader, K0a) are non-kills; C4 PASS from the block report diff (au_rkb_i10y/ar_L1 unchanged; au_s_rho NATIVE 0.941993 → 0.941590 disclosed); C9/C12/C8 PASS; C2/C5/C14/C17/C18 not printed — the "29 coefficients verified" claim must not be written before C5 prints.
## ORCHESTRATOR: verifier and adjudicator disagree on LAND ⇒ **REVERT** (workflow §6). A provisional ruling to override a pre-registered kill clause after the measurement is the post-hoc move R13-P rejected; clause 3's exports-leg question is filed as **R14** for the principal. Restore from `snapshot_pre_3_1_3_2/` (17 files) with the R10-P wall (incl. the fixed FX_Q1_POS_PIN reader) RE-APPLIED on top; restore battery **L34R**. The stage's findings survive the revert and are recorded at §1.-321.


---
Everything I need is read. Here is the addendum.

---

```
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 83a92299 | flags: REGIME=0 | written: 2026-09-05 -->
```

## REVERT ADDENDUM — JOINT STAGE S7 (3.1 + 3.2 + Part D), L34A → **REVERTED**, restore battery **L34R**

I do not re-argue the verdict. Verifier read (b) is right on all three; I own them.

**Defect 1 — `eps_g/exports_pct` IS a clause-3 kill as written, and I exempted it.** I read the §1.-299
refinement's *first* sentence ("a `T1:INVERTED` label is a kill only when `t1b_sign_ok` CHANGES 1 → 0")
as a complete exemption and dropped the qualifier the refinement's *second* sentence carries — the
non-kill path is the **row 0.7 knife-edge class, "on a FRAGILE path (lobe ratio ≥ 0.95)"**
(`PREREG_3_1_3_2_JOINT.md:200-204`). This leg's ratio is **0.6645**: not fragile, so no exemption
reaches it. [stated] Flips are scored at ARGMAX (`diff_legs.py:66`, the `reported` column):
−0.017324 → +0.028698 against cert −0.057784 is **AWAY**, on a leg the prereg names as one of row 1.3's
five "where its sign IS licensed and a wrong sign kills" (`PREREG_3_1_3_2_JOINT.md:197-198`) and spec
v2 P8 says "Any AWAY ⇒ clause 3". **Clause 3 TRIPPED. REVERT.** Two consequential errors ride with it,
also mine: (i) I wrote the `eps_tot_perm/unemployment` pair was exempt "exactly as P4b pre-stated" — P4b
pre-stated the ≥0.95 set as *exactly* `eps_g/unemployment_{rate,gap}`; that pair's BEFORE ratio was
0.884, so it was **not** pre-stated and its exemption rests on the refinement's second sentence alone
(0.996494 ≥ 0.95 measured AFTER), not on my prediction [stated]; (ii) I cited "phase non-blocking by
ruling, `monetary_irf.m:63`" — `:56` reads `TIER 2 PHASE … BLOCKS (t2_ok)` and `:59` reads `TIER 2 IS
NOT DEMOTED`. The `eps_c/RER` / `eps_g/RER` non-kill stands on §4's text alone, with no phase ruling
behind it. [stated]

**Defect 2 — the clause-2 attribution was wrong.** I wrote INSIDE stayed 18 because `eps_i/IB` entered
and `eps_i/consumption_pct` left. Measured: INSIDE **enters** `eps_i/business_investment_pct` **and**
`eps_i/dwelling`; **leaves** `eps_pibar_au/gdp_pct` and `eps_tot_perm/cpi_inflation_qtr_pp`;
`eps_i/consumption_pct` was already ATTRIBUTED in **both** csvs. [stated, verifier read (b)] The net
18 → 18 was right for the wrong reason, so my "1 UNRECONCILED" count is unsafe and the whole 43 → 51
Check-Z diff must be regenerated byte-exactly, not reconstructed from notes, before any re-land.

**Defect 3 — I emptied the R8 block at §1.-321.** §1.-320 (ADOPTED, option (b)) says the block **stays
in force through the joint stage and empties at row 3.3**, the licence condition restated as "the block
that carries the MEASURED channel (`alpha_s_rlong` + `s_bar`)" [stated]. §1.-320 also pre-wrote what
this adjudication owed instead: **RECORD the lapse** (`|twin| 0.0516 > 0.0459 = 5 %` of certified) and
make row 3.3's acceptance test **sign AND magnitude with a pre-stated band**. I recorded the lapse and
then also emptied the block, which no register entry licensed. The block stays at **1 member**. And the
substance the emptying hid is a finding in its own right: the twin reaches **+0.0516** at Q16 through a
`uip` leg production measures at **−5.160e-06 (−0.1 % of `s_gap`, wrong-signed)** — the twin's port of
that leg carries ~10³× production's own. That is a **fidelity discrepancy, filed for row 3.3**, not
R13-P's falsifier.

### THE FINDING THAT SURVIVES THE REVERT

Nothing below is a model change — all of it is measurement a re-land can keep, and each is why the
re-land is worth building. [stated unless marked]

1. **T10's object is paid.** The 10y is `+0.051449 %/q @Q2 = +0.2058 pp` against a certified **+0.2062**
   — 0.2 % of certified, inside the pre-registered [+0.185, +0.215].
2. **`eps_i/business_investment_pct` −2.153414 @Q10 vs cert −2.156765 @Q11 = 0.998×, verdict INSIDE**
   (was 1.676×). The single largest certificate gap on the board closes on the term structure.
3. **`eps_i/RER` −0.596809 @Q8 = 45 % of certified −1.3202** (was 9.6 %), inside the −0.45 ± 0.25 band
   and window.
4. **Row 1.3's `eps_s/policy_rate_{ann,qtr}` pair is RESTORED**: +0.2060 → −0.1884 against cert −0.36149,
   argmax back on the sign-correct lobe, `t1b` 1→1.
5. **The R8 leg's certified-quarter sign is restored** (−0.0042 → +0.0516 vs cert +0.9186, `t1b` 0→1) —
   **with the lapse recorded and the block NOT emptied**, and with the carrier discrepancy at (3) above
   filed for 3.3.
6. **M1's Q1 price puzzle is explained and is an artefact this stage removes**: measured `irf_s(1) =
   +2.506e-06` against M1's predicted +4.43e-03, because M1's `a` was measured on the OLD model whose
   **contemporaneous** `AU_I10Y_GAP(1) = +0.1214` fed Q1 prices. The puzzle *was* the contemporaneous-10y
   artefact. [stated by composition]
7. **T1's bridge is measured satisfied**: Check BR reports `au_s_pi … live ratio 100 : now satisfied`
   (`au_s_pi = 0.01 × S_BRIDGE(100) = 1.0000000000 == compiled`, C-D1).
8. **Part D is robust to the R10 branch ex post**: `+2.506e-06` also clears option (c)'s `tol = 1.12e-04`.

### WHAT KILLED IT, AND WHERE THE OBJECT ACTUALLY IS

`eps_g/exports_pct`, argmax **AWAY** on a sign-licensed row-1.3 leg; at the certified quarter Q19 the
twin went **+0.0042 → +0.0190** against cert **−0.0578**, 4.5× further away. The bitter part is that
§1.-280(3)'s row-1.3 finding named this leg as one the FX channel was *supposed to* fix — this stage was
its counterweight and instead pushed it out.

The brief's hypothesis was the FX→exports pass-through's sign. **Measured, it is not a sign error, and
the twin has no RER regressor at all in that block** [stated, `dd_twin/blocks/exports.mod`]:

- `AU_EXP_ECM` (`exports.mod:182`): `+ au_x_fx*AU_S_GAP/100`, `au_x_fx = +0.1000000000` = production's
  `b3_x` (`dynare/au_pac.mod:1320`, `+ b3_x * s_gap` at `:2967`), bridge visible, class-correct
  (PERCENT → FRACTION).
- `AU_EXP_TARGET` (`exports.mod:209`): `+ gamma_x_w*AU_S_GAP`, `gamma_x_w = +0.0039280000 = gamma_x/100`.
- The reported leg `real_exchange_rate_pct` **is** `AU_S_GAP` (`trade_price_probe.m:165` asserts the map),
  so the −0.0379 @Q6 appreciation and the exports FX regressor are the **same state** — no second object.
- `s_gap < 0` = appreciation; both loadings are **positive**, so both push exports **down** on an
  appreciation. **Sign correct in both places.** Magnitude: ~1e-3 (ECM) and 3.9e-3 (target, LR) of a
  percent per percent of `s_gap` — at −0.038 that is order −0.015 %, i.e. **too small and wrong-signed to
  produce +0.019**.

So the object is elsewhere in the same equation. The candidate with the leverage is
`− au_x_xdd*AU_XDD` (`exports.mod:185`), **`au_x_xdd = +5.4417178415`** — three orders above the FX legs
— with `AU_XDD` (`:169-173`) loading the *crowded-out private* components (`au_xdd_c`, `au_xdd_ib`,
`au_xdd_ih`) far more heavily than government itself (`au_xdd_g = +0.0012340000`). Under `eps_g`, if
private demand growth falls, `AU_XDD` falls and the **minus** sign turns that into a **positive** export
response — sign-correct FX being simply outvoted 100:1. **[inferred until M3 measures it.]** The second,
structural candidate is upstream and already pinned: `ln_x_eq → AU_X_O` is **SUBST**, "`gamma_x_w`
multiplies `AU_S_GAP`, a stationary FX gap, where production multiplies a competitiveness LEVEL that
error-corrects to `s_bar`" (`dd_twin/aux/coverage_map_pin.txt:158`) — production's competitiveness term
does not revert to zero, the twin's does, so the twin loses the level effect exactly at long horizons
like Q19. **This is why an "exports-block fix" is not in 3.1+3.2's scope: the fix is `s_bar`, which is
row 3.3.** [inferred from the pin's own words; not a proposal to re-open the `s_bar` base ruling]

## R14 — RULING CANDIDATE FOR THE PRINCIPAL (three halves; I pose, I do not rule)

**R14(i) — should clause 3's argmax scoring carry a certified-quarter MAGNITUDE leg?** Evidence:
`eps_g/exports_pct` moved **+0.0042 → +0.0190** at cert Q19 against **−0.0578** — 4.5× further away —
while TOTALGAP stayed flat at 107 (DEFECT before and after) and, on my reading, no clause saw it. A leg
can deteriorate materially at the quarter the certificate is written for and leave every ratchet
unmoved.

**R14(ii) — is a bare `t1b_sign_ok` 1→0 with label `(none)` and a TOWARD argmax a kill?** Evidence:
`eps_c/RER` +0.0121 → −0.0877 (cert −0.023961 @Q12) and `eps_g/RER` +0.0094 → −0.0379 (cert −0.127553
@Q17): both wrong-signed at argmax before, sign-correct now, troughs 7× and 4× larger, ratio 0.683 — not
fragile, label after is `(none)`. No §4 sentence names this transition. What broke is **phase** (twin
trough Q5–Q6 vs certified Q12/Q17) — and phase **BLOCKS** in Tier 2 (`monetary_irf.m:56,59`), so the
"non-blocking" reading I used is withdrawn and the question is genuinely open.

**R14(iii) — the one this stage died on: should a sign-licensed leg's AWAY flip be scored against the
leg's OWN certified-quarter sign when that sign was already wrong before the stage?** Evidence:
`eps_g/exports_pct` `t1b_sign_ok` 0→0, label INVERTED both sides, ratio 0.6645 (not fragile), argmax
AWAY. The clause as written kills (verifier read (b)); my substantive objection — that re-ordering the
lobes of an already-wrong-signed leg is not *new* sign evidence — is exactly the post-hoc widening
R13-P rejected as option (c), so it belongs to the principal and not to an adjudication.

## THE NEXT STAGE, RECOMMENDED

**Recommend: ONE joint stage 3.1 + 3.2 + 3.3 (+ Part D = 1.3).** Derivation, not preference:

- **3.3 is where the R8 leg's channel is.** §1.-320 measured the carrier as `alpha_s_rlong` + `s_bar`
  (`uip` is −0.1 % of `s_gap(Q16)` and wrong-signed) and adopted "empties at 3.3". Landing 3.3 in the
  same battery makes the emptying **contemporaneous with its own licence** — no lapse to record, no
  provisional exemption in force during scoring, and the fidelity discrepancy (twin +0.0516 through a
  leg production measures at −5e-06) is adjudicable against the right carrier.
- **3.3 is also where the exports leg's channel plausibly is.** `coverage_map_pin.txt:158` blocks the
  `ln_x_eq` SUBST on the competitiveness level that error-corrects to `s_bar`. If M3 confirms it, the
  exports counterweight §1.-280(3) asked for arrives with 3.3 and the kill does not recur.
- **Rejected: re-land 3.1+3.2 after an "exports-block fix".** Any within-scope fix would be moving
  `au_x_fx` / `gamma_x_w` toward a leg whose sign is already correct — tuning toward a number, forbidden.
- **Rejected as sufficient: re-land after R14 alone.** R14 can change the *scoring*; it cannot supply the
  channel. If R14(iii) rules the flip non-killing, an identical re-land passes on a leg still 4.5× away —
  which is precisely what R14(i) exists to prevent. R14 runs in **parallel**; it does not gate the build.
- **Condition on M3.** If M3 shows the +0.019 is the `AU_XDD` crowd-out term and **not** FX, then 3.3
  does **not** supply the counterweight, and the joint stage must either carry a named exports row (file
  it as **3.5 — the `ln_x_eq` competitiveness-level closure**) or wait on R14(iii). Measure before
  committing the ordering.

**Pre-stage measurement owed — M3 (new row id).** Decompose the twin's `eps_g` exports response term by
term at Q19 and at argmax — `au_ecm_pac_x*AU_X_GAP(-1)` (split into its `gamma_x_w*AU_S_GAP`,
`au_x_wdr_eff*AU_WDR_L`, `au_w_x_res*(...)` components), `au_x_fx*AU_S_GAP/100`, `−au_x_xdd*AU_XDD`
(split by `au_xdd_c/ib/ih/g/x`), summing to the path to 1e-12 — **and the same decomposition of
production's `dln_x` on `eps_g`**, so the difference is attributed to a named term rather than inferred.
`phase_attribution.m:625,640` already carries the target-side machinery. Deliverable: which term owns the
sign, and whether `s_bar` changes it.

**Spec items to carry forward** (all measured-good at L34A, none re-derived): **A1** the `AU_PV_I` history
placement (block after `dbase.AU_I_US`, `financial.m:310`); **A2/F3** the `build_joint_mce.m` regex
re-applied, K0b true, ON/OFF diff exactly one line; **the FX_Q1_POS_PIN reader fix** (it parsed
`#`-commented history rows as pins and reported BREACHED — the fix is already written and must ship with
the wall); **A10–A12**; the **C5** Φ/h recompute over all 29 coefficients **owed twice now** (row 3.1's
adjudication owed it forward and L34A did not print it — until it prints, "29 coefficients verified" must
not be written); **C4** confirmed PASS from the block-report diff (`au_rkb_i10y`/`au_rkb_ar_L1` unchanged;
`au_s_rho` NATIVE 0.941993 → 0.941590 disclosed); and **C2 / C14 / C17 / C18 to be PRINTED**, not
inferred. Add: the Check-Z BEFORE list must be **archived byte-exact** at the pre-battery snapshot so
defect 2 cannot recur.

## TEXT TO CARRY

**Register `§1.-321` headline.** `### 1.-321 ⛔★★★ 2026-09-05: [dd-twin] ⛔ THE JOINT PHASE-3 STAGE
(ROWS 3.1 + 3.2 + PART D = 1.3) WAS BUILT CLEAN, MEASURED, AND REVERTED ON CLAUSE 3 AS WRITTEN —
L34A built (endo 372→374, param 738→736, mod_sha1 6d584195df63→6ef474fb5a70, 133 of 145 legs moved,
TOTALGAP 107 / INSIDE 18 at pin, PILOT ALL PASS, PF every host OWN), restored L34R from
snapshot_pre_3_1_3_2/ with the R10-P wall and the FIXED FX_Q1_POS_PIN reader re-applied on top; verifier
read (b) STOPPED the LAND and orchestrator applied workflow §6 (verifier/adjudicator disagreement ⇒
REVERT). THE KILL: eps_g/exports_pct, one of row 1.3's five sign-LICENSED legs, flipped AWAY at argmax
(−0.017324 → +0.028698 vs cert −0.057784) with lobe ratio 0.6645 — NOT FRAGILE, so the §1.-299
refinement's non-kill path (which conditions on ratio ≥ 0.95) does not reach it; the adjudication read
the refinement's FIRST sentence as a complete exemption and dropped its FRAGILE qualifier. At the
certified quarter Q19 the leg went +0.0042 → +0.0190, 4.5× further away, on the very leg §1.-280(3) said
this stage was meant to fix. THE FINDINGS SURVIVE AND A RE-LAND KEEPS THEM: the 10y +0.2058 pp @Q2 vs
cert +0.2062; eps_i/business_investment_pct −2.1534 @Q10 vs cert −2.1568 = 0.998×, INSIDE (was 1.676×);
eps_i/RER 9.6 % → 45 % of certified; the eps_s/policy pair's argmax restored to its sign-correct lobe;
T1 PAID (au_s_pi 0.01 → 1.00, Check BR's standing by-design failure measured satisfied); M1's Q1 PRICE
PUZZLE EXPLAINED as the CONTEMPORANEOUS-10y artefact this stage removes (measured irf_s(1) = +2.506e-06
vs M1's predicted +4.43e-03, M1's `a` having been measured on the old model whose contemporaneous
AU_I10Y_GAP(1) = +0.1214 fed Q1 prices); Part D robust to the R10 branch ex post. THE FX→EXPORTS
PASS-THROUGH IS NOT THE SIGN ERROR THE STOP HYPOTHESISED: the twin's exports block carries NO RER
regressor — the FX enters twice, both on AU_S_GAP (which IS the reported real_exchange_rate_pct leg),
au_x_fx = +0.10 on AU_S_GAP/100 (= production's b3_x) and gamma_x_w = +0.003928 in the target, BOTH
sign-correct (appreciation lowers exports) and both ~1e-3 per percent, three orders below
au_x_xdd = +5.4417 on the AU_XDD crowd-out term — so the positive eps_g response is [inferred] the
crowd-out term outvoting a correct FX leg, and [pinned, coverage_map_pin.txt:158] the target's
gamma_x_w*AU_S_GAP is a SUBST for a competitiveness LEVEL that error-corrects to s_bar, i.e. row 3.3's
object. NEW ROW M3 FILED: decompose the twin's AND production's eps_g exports/RER transmission term by
term before the next stage. TWO FURTHER ADJUDICATION DEFECTS OWNED: (1) the clause-2 attribution was
WRONG — INSIDE enters eps_i/business_investment_pct AND eps_i/dwelling and leaves eps_pibar_au/gdp_pct
and eps_tot_perm/cpi_inflation_qtr_pp (eps_i/consumption_pct was already ATTRIBUTED in both csvs), so
the 43→51 Check Z diff must be regenerated byte-exact from an ARCHIVED before-list, never reconstructed;
(2) THE R8 BLOCK WAS EMPTIED BY THE DRAFT ENTRY AGAINST THE ADOPTED §1.-320, WHICH SAYS IT STAYS IN
FORCE THROUGH THE JOINT STAGE AND EMPTIES AT ROW 3.3 (the block that carries the MEASURED channel,
alpha_s_rlong + s_bar) — THE BLOCK STAYS AT 1 MEMBER, and what §1.-320 actually owed is RECORDED here:
the admission rationale HAS LAPSED (|twin| 0.0516 > 0.0459 = 5 % of certified), so row 3.3's acceptance
test is thereafter SIGN AND MAGNITUDE with a band pre-stated before its battery. FILED FOR 3.3 as a
FIDELITY DISCREPANCY, not R13-P's falsifier: the twin reaches +0.0516 at Q16 through a uip leg
production measures at −5.160e-06 (−0.1 % of s_gap, wrong-signed) — ~10³× production's own loading.
Also withdrawn: P9's embedded clause claim (a §2 prediction cannot enlarge §4), and the citation
"phase non-blocking by ruling, monetary_irf.m:63" — :56 and :59 say TIER 2 BLOCKS and IS NOT DEMOTED, so
the eps_c/RER and eps_g/RER non-kill rests on §4's text alone; and P4b did NOT pre-state the
eps_tot_perm/unemployment pair (BEFORE ratio 0.884), whose exemption rests on the refinement's SECOND
sentence at a MEASURED 0.996494. RULING CANDIDATE R14 FILED (the principal's, three halves). NEXT: ONE
joint stage 3.1+3.2+3.3, conditional on M3. No model change survives; dynare/ untouched; no wall widened;
no closed item re-opened.`

**Ledger notes** (`WORKFLOW_STATUS.md`):
- **3.1** — `REVERTED | L34A/L34R | §1.-321 | BLOCKED on the 3.3-JOINT SPEC.` `AU_PV_I` built clean and
  measured good (10y +0.2058 @Q2 = 0.998× cert; A1/A2/F3 carried, K0b true); **T10 is
  MEASURED-PAYABLE, NOT PAID** — no model change survives. R14 runs in parallel and can change the
  scoring, not the channel.
- **3.2** — `REVERTED | L34A/L34R | §1.-321 | BLOCKED on the 3.3-JOINT SPEC.` `AU_PV_I_UIP` +
  `−au_s_uip*(100*AU_PV_I_UIP)` built clean; `au_s_uip` 0.0185; `eps_i`/RER 9.6 % → 45 %,
  `eps_i`/IB INSIDE at 0.998×. Killed by `eps_g/exports_pct`, whose channel is upstream of this row.
- **1.3** — `REVERTED | L34A/L34R | §1.-321 | BLOCKED on the 3.3-JOINT SPEC.` **T1 is
  MEASURED-PAYABLE, NOT PAID**: `au_s_pi = alpha_s_pi × S_BRIDGE = 1.00` measured and Check BR's row
  measured satisfied, but reverted with the battery; the BR row stays **OPEN (by design)**. §1.-280(3)'s
  five legs: 4 improved, `eps_g/exports_pct` is the kill.
- **R8** — **1 member, UNCHANGED**, on §1.-320 (empties at row 3.3, carrier `alpha_s_rlong` + `s_bar`).
  **LAPSE RECORDED**: the admission rationale "under 5 % of certified in every state measured" was broken
  at L34A (`|twin| 0.0516 > 0.0459`); row 3.3's acceptance test is **sign AND magnitude, band pre-stated
  before the battery**. The `−5e-06`-vs-`+0.0516` carrier discrepancy is filed for 3.3.
- **§8 new row R14** — `R14 | OPEN | the principal's | filed §1.-321 | clause 3's scoring: (i) a
  certified-quarter MAGNITUDE leg; (ii) a bare t1b_sign_ok 1→0 with label (none) and a TOWARD argmax;
  (iii) an AWAY flip on a sign-licensed leg whose certified-quarter sign was already wrong. Blocks
  nothing; runs parallel to the 3.3-joint spec.`
- **New row M3** — `M3 | OPEN | pre-stage measurement for the 3.3-joint stage | decompose the twin's and
  production's eps_g exports/RER transmission term by term (AU_XDD split by component vs the two
  AU_S_GAP legs), summing to the path to 1e-12; deliverable = which term owns the exports sign and
  whether s_bar changes it.`

**SYNTHESIS `A1.23`.** > A1.23 (2026-09-05, `L34A` → `L34R`, §1.-321): the joint Phase-3 stage was
built clean and **REVERTED on clause 3 as written**. **T10 and T1 are MEASURED-PAYABLE, NOT PAID** — the
twin's term structure reproduced production's 10y to 0.2 % of certified (+0.2058 vs +0.2062) and
`au_s_pi`'s ×100 class bridge measured 1.00, but no model change survives, so both stay OPEN and Check
BR's `au_s_pi` row stays OPEN by design. The kill is `eps_g/exports_pct` — an argmax AWAY flip on a
sign-licensed row-1.3 leg at lobe ratio 0.6645, outside the §1.-299 refinement's FRAGILE path, which the
adjudication wrongly exempted. The R8 block **stays at one member** on §1.-320 with its admission-rationale
lapse recorded; row 3.3's acceptance test becomes sign **and** magnitude. New ids named here: ruling
candidate **R14** (three halves, the principal's) and measurement row **M3** (the `eps_g` exports/RER
decomposition, twin and production), plus row **4a-B8** (the twin's missing `fx_phase` ratchet, filed at
spec time). Recommended next: **ONE stage 3.1 + 3.2 + 3.3 + Part D**, conditional on M3.

**Driver lesson line** (`research/sessions_archive/workflow_sep2.md` §6, beside row 2.5's "INVERTED kills only on a CHANGE
in `t1b_sign_ok`"): *A §2 prediction about a clause must QUOTE the clause, whole. Row 2.5's refinement is
TWO sentences and the second one is a qualifier, not a gloss: the non-kill path requires `t1b_sign_ok`
already 0 **AND a FRAGILE lobe ratio ≥ 0.95**. Quoting half a refinement is how a kill clause gets
narrowed after the measurement — the exact post-hoc move R13-P rejected. Paste the sentences into §4
verbatim, then score each flip against the pasted text with the ratio printed beside it.*

---

Files that matter for the re-land: `/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ADJUDICATION_3_1_3_2_L34A.md` (the STOP block is now answered here), `/Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/exports.mod` (`:182` `au_x_fx*AU_S_GAP/100`, `:185` `−au_x_xdd*AU_XDD`, `:209` `gamma_x_w*AU_S_GAP`), `/Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/exports_block_report.txt` (`au_x_fx +0.10`, `au_x_xdd +5.4417178415`, `gamma_x_w +0.003928`, `au_xdd_g +0.001234`), `/Users/davidstephan/Documents/AUSPAC/dd_twin/aux/coverage_map_pin.txt:158` (the `ln_x_eq` SUBST blocked on `s_bar`), `/Users/davidstephan/Documents/AUSPAC/dd_twin/parity/monetary_irf.m:56,59`, `/Users/davidstephan/Documents/AUSPAC/research/open project issues.md:467` (§1.-320), `/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_3_1_3_2_JOINT.md:185-215`.
