# WORKFLOW_STATUS.md — the LIVING ledger for SYNTHESIS_AND_WORKFLOW.md §7

<!-- Read by dd_twin/aux/check_workflow_status.py (CHECK O). The SYNTHESIS is a dated finding and
     is never rewritten (repo doctrine: history is not edited). THIS file is the checklist. Every
     session that lands, reverts or rules a stage updates its row IN THE SAME COMMIT as the
     register entry and the battery token it cites. -->

FORMAT   | id | stage (short) | status | battery | register | date | note |
STATUS   OPEN         not started
         IN-PROGRESS  prereg written, battery not yet green (name the prereg in note)
         LANDED       green battery, register entry, committed
         REVERTED     built, measured, reverted on a kill clause (finding recorded in note)
         RULED        the principal ruled it (cite the register §; no battery needed)
         BLOCKED      waiting on a named row (name it in note)
RULES    a LANDED / REVERTED row MUST cite a battery tag whose dd_twin/<TAG>.done exists and a
         register entry `§1.-N` that exists in research/open project issues.md; a RULED row must
         cite a register entry. Check O fails otherwise. Never delete a row; supersede in note.

## Phase 0 — instruments and disclosures (no model change)
| id | stage | status | battery | register | date | note |
|---|---|---|---|---|---|---|
| 0.1 | shock_legs: govt_investment on AU_IG; gdp_deflator leg ruling; y/y CPI leg | LANDED | L01B | §1.-275 | 2026-09-02 | prereg research/ecb_ladder_2026-09-02/PREREG_0_1_SHOCK_LEGS.md; govt_investment SCORED, y/y CPI ADDED, gdp_deflator STAYS NULL with a SHADOW read (R2 still the principal's); pins re-based 100->113 / 11->12, 12 new OPEN DEFECTs; 0 of 127 existing legs moved |
| 0.2 | class-band comparator block in equivalence/monetary reports (warnings only) | LANDED | L01B | §1.-276 | 2026-09-02 | parity/class_bands.txt (D §2, 36 leg-bands) printed in equivalence_report.txt and the 10-y band in monetary_irf_report.txt; NO flag computed; first read TWIN outside 20 / PRODUCTION outside 17 |
| 0.3 | re-run ecb_shock_matrix.m (ln_IB conflict, P15); sustained-G eps_g variant | LANDED | L01B | §1.-277 | 2026-09-02 | production-side; artefact research/standard_shocks_2026-08-19/auspac_shock_matrix.txt (2026-09-02 22:31) -- ln_IB now matches the pins on all four shocks (P15 closed: the 08-19 matrix was a pre-promotion vintage); sustained-G arm added, control 2.8e-17; L01B is the twin state it was written against (no twin battery is involved in a production-side instrument) |
| 0.4 | stale disclosures (§2.2, B F-10); Check E positive-liveness grammar; LHS unit-class bridge guard | LANDED | L01B | §1.-276 | 2026-09-02 | six sites restated (withdrawn text kept); Check E §2 built + liveness_claims_pin.txt (2 TICKETED P12, 1 TRUE); CHECK BR built (unit_bridges_pin.txt, 3 rows, backlog 317) and FAILS BY DESIGN on T1 until 1.3 |
| 0.5 | R-B3(a) K0 leg repair; re-run read-only; FILE FOR RULING (do not flip FIN_DEFAULT) | LANDED | L01B | §1.-276 | 2026-09-02 | before/ archive refreshed per vintage (MANIFEST printed by the probe; 08-22 originals kept); probe PASSES K0-K6 on the OFF-generated archive; FIN_DEFAULT NOT flipped; K7/K8 are R1's to authorise -- gates Phase 4 |
| 0.6 | RDP twin class-comparison note | LANDED | L01B | §1.-277 | 2026-09-02 | S02_overview.tex paragraph 'The twin against the reference class', five numbers registered in check_twin_irf.py ('cb' source from equivalence_report.txt's CLASS BANDS block); Check U PASS |
| 0.7 | knife-edge argmax on eps_s/policy_rate_{ann,qtr}: lobe ratio + FRAGILE label printed BESIDE the verdict, the pair pinned FRAGILE so a crossing does not re-pin TOTALGAP/INSIDE (rule P51 unchanged) | OPEN | | | | added 2026-09-03 by SYNTHESIS ADDENDUM A1.5 (§1.-297): the pair crossed at rows 1.6, 2.1 and 2.2 on a 0.985-ratio biphasic path (§1.-294(3)); instrument/disclosure only, no model change; any change to the scoring rule is a ruling, not this row |

## Phase 1 — mechanical defects, one stage each
| id | stage | status | battery | register | date | note |
|---|---|---|---|---|---|---|
| 1.1 | T3 AU_G target lag | LANDED | L11A | §1.-278 | 2026-09-02 | fiscal.mod:318 AU_QN_GC_TARGET(-1) -> bare; 133 legs moved < 0.005, 0 verdicts, 0 flips; govt_consumption peaks one quarter earlier; mod_sha1 214d916bfd3c |
| 1.2 | T4 GDP identity (+AU_IG, inventories) | IN-PROGRESS | L12C | §1.-279 | 2026-09-02 | 1.2a (AU_IG into AU_YER/AU_ABS, remainder netted in data, WALL 2 1.1e-13) LANDED on L12C; 1.2b (inventory terms) DESIGN FILED in PREREG_1_2A_GDP_IDENTITY_IG.md §0 -- a level bridge + a WALL 2 decision, not built |
| 1.3 | T1 au_s_pi × S_BRIDGE | REVERTED | L13A | §1.-280 | 2026-09-02 | bridge unit-correct, fx_ok held, but 5 legs flipped AWAY (RER on eps_pibar_au/pop_bar/ustar, eps_s policy x2): the leg cannot land without the UIP PV counterweight -- RE-SEQUENCED to land with Phase 3 (3.1/3.2); Check BR row stays OPEN by design |
| 1.4 | T2 dwelling target ÷(1−rho_ih_aux) | REVERTED | L14A | §1.-281 | 2026-09-02 | eps_s/dwellings flipped AWAY; the 3.32x overshoots on 5 of 9 dwelling legs and Check H fired on AU_IH_TARGET: a STATIC target x LR factor double-counts the host's persistence -- re-filed as a FORM question (AR target read by the host) for row 2.3 |
| 1.5 | T9 AU_HD_GAP on deviations | LANDED | L15A | §1.-282 | 2026-09-03 | supply.mod:410 + build_dbase.m:663 net g_pop/g_ih; new param au_g_pop (714); 132 legs moved < 0.001, 0 verdicts; Check V tag added for the next battery |
| 1.6 | T6 ULC regressor → AU_PIW_GAP | LANDED | L16B | §1.-283 | 2026-09-03 | prices.mod host reads au_pq_ulc_sr*AU_PIW_GAP/100; CPI phase Q15->Q13 (q/q), Q17->Q15 (y/y); 3 argmax LOBE-ORDER switches pinned OPEN (not inversions, §7.0(3)); endo 357/aux 67 |
| 1.7 | T16 farm-capacity export leg; T20 target gap-leg timing or disclose | LANDED | L17A | §1.-284 | 2026-09-03 | T16: + au_x_ag_val*AU_X_AG_USE in the export host (param 715), LIVE and weightless on the ten shocks (moves <= 1e-6); T20 DISCLOSED in coverage_map_pin (ib_hat/ih_hat rows), the lag filed as a separate candidate |
| 1.8 | T8 beta_ct re-try on the joint restriction, else renormalise | BLOCKED | | | | on R3: the joint-restriction retry is ALREADY RECORDED (§1.-246, 2026-09-01: beta_ct at production's value with the other three live does NOT explode and is STILL a full-battery kill, +10 sign misses); the remaining branch, renormalise beta_cl/beta_cp/a_c_w to sum to 1, is a calibration against ported values and is R3's to rule (trap 64) |
| 1.9 | T20 the lag itself: AU_IB_NM_TARGET / AU_IH_TARGET gap legs contemporaneous where production reads them at (-1) | OPEN | | | | added 2026-09-03 by ADDENDUM A1.5 (§1.-297): row 1.7 DISCLOSED T20 in coverage_map_pin (ib_hat/ih_hat rows) and filed the lag as a separate candidate with no id (§1.-284(3)); one stage, attribution kept separate from T16; expect ib_nm/ih legs to re-time by one quarter |

## Phase 2 — priced object repairs
| id | stage | status | battery | register | date | note |
|---|---|---|---|---|---|---|
| 2.1 | T5 AU_PI_M identity + theta_rer, ONE stage, kill clause on AU_PI_C | LANDED | L21D | §1.-289 | 2026-09-03 | LANDED UNDER R8 (§1.-288) from archive_row21_joint_L21B/ byte-for-byte (PREREG_2_1R_JOINT_RELAND_UNDER_R8.md): hash 0827f5120a5a EXACT, 0 of 145 legs moved vs L21B; endo 358 (aux 66) / exo 120 / param 718; coverage 147; frozen set EMPTY; TOTALGAP 112 / INSIDE 13 re-pinned; eps_pibar_au policy sign miss CLOSED; the R8 leg inverted (+0.0086 -> -0.0105 vs +0.9186, T1:INVERTED) and is pinned OPEN under the pin's R8 block, not killed; closing pass L21E after refresh_before.sh L21D. HISTORY: JOINT build L21B (§1.-285) reverted on that leg; fold-alone 2.1a L21C (§1.-286) reverted on a hand ratio 0.015 inside; restores L21R/L21S bit-identical |
| 2.2 | T7 STAGE 3b AU_PQ repoint (object repair) | LANDED | L22D | §1.-294 | 2026-09-03 | THIRD BUILD, LANDED under the own-rate terminal classifier (row 4b-M5, §1.-293): eps_tot_perm/cpi +0.1979 @Q1 vs cert +0.1965 INSIDE, eps_s/cpi -0.586 @Q1 vs -0.582 INSIDE, TOTALGAP 112->109, INSIDE 13->16; the PF half COMPLETED with AU_PQ_NM -> OWN at 1.518e-2 (the drift the typed classifier refused on L22B) -- 4b-M5's in-vivo control paid. Five flips, none T1:INVERTED: CPI legs TOWARD; eps_s/policy_rate LOBE-ORDER (third crossing of a 0.98-ratio path); eps_tot_perm/dwelling_investment_pct +0.252 at Q4 LOBE-ORDER t1b_sign_ok 1, DISCLOSED in a new OPEN pin row -- row 2.3b must be judged with it. Closing pass L22E. Earlier builds: L22A (§1.-287, reverted on the R8 leg), L22B (§1.-290, reverted on clause 1: PF ABORT at pf_termpe) |
| 2.3 | PHASE E pi_ih + dwelling price legs a_ih_ph/a_ih_pnew/c_eg | LANDED | L23C | §1.-295 | 2026-09-03 | 2.3a LANDED on L23A (§1.-291): the pi_ih family + AU_P_C_L in prices.mod [IH], inert. 2.3b LANDED on L23C (§1.-295): the a_ih_pnew leg -au_ih_pnew*((AU_P_IH_L(-1) - AU_P_C_L(-1))/100) on the LIVE dwelling target, a_ih_pnew READ; the ORDERING settled by three read facts (prices reads only AU_PI_Q_DW from dwelling; nothing else upstream reads dwelling; the deflator history needs no model) -> dwelling_deflator.m at PILOT 7a, dwelling after prices at 7d. C3 live-law wedge 3.61e-2 -> 3.43e-2 (Check H ZIMIC, inside its ceiling); CPI legs byte-identical; eps_tot_perm/dwelling +0.252 -> +0.236 at Q4 (the disclosed early lobe shrinks 6 %, still LOBE-ORDER: row 1.4's FORM question stands); eps_s/dwelling -> INSIDE (TOTALGAP 108, INSIDE 17); 132 legs moved, 0 sign flips; PF: AU_IH gap-drift 0.165 of the wall (the new regressor drifts under PF, R9's class) -- the margin to read next. param 724. a_ih_ph and c_eg were ported at M6 STAGE 7 B/C. Closing pass L23D |
| 2.4 | PHASE F trade prices; T14 non-credit uc_k terms | IN-PROGRESS | L24A | §1.-296 | 2026-09-03 | 2.4a LANDED on L24A (§1.-296): production's export-deflator family (p_X_star_level SUBST, pi_x PARTIAL, p_X_level PORT) in prices.mod [X], INERT BY DESIGN and measured so (0 of 145 legs, triple +3/+1/+5, Check S PASS, pf_termpe lines byte-identical); endo 365 / exo 122 / param 729; coverage 149 -> 150; closing pass L24B. 2.4b OPEN: T14, the non-credit uc_k terms on AU_RKB_GAP (rp_k = AU_P_IB_L - AU_P_QNM_L and alpha_CIT*AU_TAU_CIT_GAP constructible; cg_k not carried; 100*delta_k drops in gap form) -- a LIVE change to the business-investment user cost, its own prereg with the PF margin (AU_PQ_NM and AU_IH lines) as clause 1 |
| 2.5 | T15 business-investment scale object or disclosed rescale | OPEN | | | | |
| 2.6 | adjudicate the 104 UNADJUDICATED rows; land cheap PORTs | OPEN | | | | |
| 2.7 | T19 AU_PROD_TR housing->productivity->wage->price loop: zeroed-weight counterfactual on au_w_prod_sr / au_pq_ulc under eps_ih, size recorded, then decide | OPEN | | | | added 2026-09-03 by ADDENDUM A1.5 (§1.-297): T19 (SYNTHESIS §3) had no row in §7.2/§7.3; a PROBE (no landed model change) -- the object substitution itself is closed (§1.-200(5)), only the loop's size is open |

## Phase 3 — financial / FX
| id | stage | status | battery | register | date | note |
|---|---|---|---|---|---|---|
| 3.1 | AU_PV_I geometric PV over the belief core (replaces perceived-AR average) | OPEN | | | | |
| 3.2 | AU_PV_I_UIP on (AU_I_GAP − AU_I_US_GAP); retire au_s_uip | OPEN | | | | [superseded 2026-09-03: T5 LANDED at row 2.1 under R8 (§1.-289), it no longer waits here] acceptance = eps_pibar_au/real_exchange_rate_pct (cert +0.9186; twin -0.0105 after row 2.1, pinned OPEN under the R8 block) beside row 1.3's five legs -- at this row the leg's sign IS licensed and a wrong sign kills |
| 3.3 | alpha_s_rlong leg; s_bar = −theta_rer_com·pcom_bar | OPEN | | | | needs 3.1 |
| 3.4 | full battery; attribute exports/imports/RER/A7 movements | OPEN | | | | |

## Phase 4 — expectation regimes
| id | stage | status | battery | register | date | note |
|---|---|---|---|---|---|---|
| 4a-B1 | live kappa_pac_* comparator for ib_nm/ih/n_nm | OPEN | | | | |
| 4a-B2 | re-mint ih at live b0_ih | OPEN | | | | |
| 4a-B3 | pv_u_gap loadings into the wage curve, or measured omission | OPEN | | | | |
| 4a-B4 | Check-J analogue over minted h-vectors | OPEN | | | | |
| 4a-B5 | split WALL 5b headline | OPEN | | | | |
| 4b-M1 | R-B3(a) re-adjudication | BLOCKED | | | | on R1 (the K0 repair LANDED 2026-09-02 and filed its evidence at §1.-276(3); the ruling is R1's) |
| 4b-M2 | FIN_DEFAULT = true (if ruled) | BLOCKED | | | | on M1 |
| 4b-M3 | UIP object under PF (= 3.2) | BLOCKED | | | | on 3.2 |
| 4b-M4 | GN-on-a-trending-target decision (keep / detrend / publish wedge) | OPEN | | | | the one open design question |
| 4b-M5 | pf_termpe third BGP rate (T18) | LANDED | M5C | §1.-293 | 2026-09-03 | (a) MEASURED (§1.-292, probe pf_price_host_rate_probe.m): the price host's PF drift 1.35 %/q is the joint model's on the shipped baseline, NOT the instrument's (moving the terminal pin moves it by 1e-17); 54 % of its excess over pi_ss is the PF transform on that baseline, 83 % goes with the carried residuals as a set (nominal pair 7.7 %), 19 % with the omega_pibar loop, 17 % survives a residual-free path; the target's drift IS its trend half's (4.7e-7). (b) LANDED on M5C (§1.-293; M5B aborted in the stage's own reporting call, corrected): pf_termpe pins each host to its OWN trend half's drift (pf_own_rate; GAP wall = the old 0.45*au_pi_ss/100 WIDTH, centre named per host; SPREAD wall 0.30 added), typed rates kept as reported diagnostics + mode 'typed' control; PE* AU_PQ_NM +14.4 %, AU_N -31.5 % (T18 paid); LEG C 8.15e-11 -> 8.47e-12; 0 of 145 legs. Supersedes §1.-248(4)'s boundary on the principal's instruction. The nominal side under PF is R9 (§8). Row 2.2 UNBLOCKED on the instrument side; its re-landing is this row's in-vivo control (B-C3) |
| 4b-M6 | pv_u_gap_mce analogue for the wage curve | OPEN | | | | |
| 4b-M7 | native model_consistent_expectations cross-check on one block | OPEN | | | | certificate, not migration |
| 4b-M8 | the PF drift of the dwelling target's new regressor (AU_P_IH_L - AU_P_C_L): attribute AU_IH's gap-drift (0.165 of the wall at 2.3b) to the rates pi_ih and pi_c sustain on the no-shock PF path; say whether the term needs its own anchor before the margin is reached | OPEN | | | | added 2026-09-03 by ADDENDUM A1.5 (§1.-297): §1.-295(5) named this 'the margin the next CPI-chain stage must read' and no row owned the measurement; R9's class; read the AU_IH pf_termpe line at every CPI-chain stage (2.4b, 2.5) |
| 4b-M9 | R9's next measurement: leave-one-out over the res_carry='hosts' set (each constant printed in pf_price_host_rate_probe_report.txt A3) -- which carried residual sustains the PF no-shock drift; probe only, no model change | OPEN | | | | added 2026-09-03 by ADDENDUM A1.5 (§1.-297): named at §1.-292(4) as 'the next measurement, not this one'; feeds R9, does not rule it |
| 4c-H1 | hybrid generator mode (opts.fin, PAC rewrite skipped) | BLOCKED | | | | on M1–M3 |
| 4c-H3 | hybrid walls (sign ×8, fx_ok, R2 pin comparator) | BLOCKED | | | | on H1 |
| 4d | omega_pibar / Taylor principle — PRODUCTION decision (P1) | OPEN | | | | referred |

## Phase 5 — class-conformance pass
| id | stage | status | battery | register | date | note |
|---|---|---|---|---|---|---|
| 5.1 | eight shocks × three regimes (build cost-push and term-premium instruments) | BLOCKED | | | | on 4c-H3 (all three regimes must exist) |
| 5.2 | twin D-style table with class bands; every OUTSIDE carries a cause | BLOCKED | | | | on 5.1 |
| 5.3 | split inherited vs own; file production tickets P1–P7, P14 | BLOCKED | | | | on 5.2 |
| 5.4 | walls + guard sweep; Check W re-freeze only on ruling | BLOCKED | | | | on 5.3 and R6 |

## Phase 6 — dd estimation (post-cutover)
| id | stage | status | battery | register | date | note |
|---|---|---|---|---|---|---|
| 6 | re-estimate speeds/short-run by pac.estimate.nls; companion VAR on AU data; re-mint | BLOCKED | | | | on 5.4 and the cutover decision (a principal ruling, not a row) |

## §8 rulings referred to the principal
| id | stage | status | battery | register | date | note |
|---|---|---|---|---|---|---|
| R1 | R-B3(a) re-adjudication | OPEN | | | | evidence filed 2026-09-02 (§1.-276(3)): the 08-22 KILL was on a stale archive; on a correctly dated one the extension PASSES K0-K6 (dd_twin/probes/rb3a_probe_report.txt). The ruling: authorise K7/K8 with FIN on, or keep option (b) [2026-09-03 ADDENDUM A1.3: still OPEN; L24B RB3A PROBE PASS through K6 on the per-vintage archive (refresh_before.sh after every landing)] |
| R2 | gdp_deflator NULL and pi_c-vs-pi_au scoring | OPEN | | | | |
| R3 | beta_ct: re-try or renormalise | OPEN | | | | evidence: §1.-246 (joint retry, still a kill); ledger row 1.8 BLOCKED on this ruling (2026-09-02) |
| R4 | alpha_ph_y = 0 re-test in the twin | OPEN | | | | |
| R5 | P1 Taylor principle in production | OPEN | | | | |
| R6 | Check W seal | OPEN | | | | unchanged, failing by design |
| R7 | make SYNTHESIS §7 the driver's ladder (annex to workflow_sep2.md) | OPEN | | | | pointer inserted 2026-09-02; the ruling is whether it supersedes §3 [2026-09-03 ADDENDUM A1.3: still OPEN, referred up not ruled -- in practice every stage since Phase 0 has run off §7 through this ledger (21 register entries §1.-275..-296, 15 rows LANDED/RULED, 2 REVERTED, every prereg citing §7); the driver's §3 head (3.2a) landed AS row 2.2; the driver's §2A points here] |
| R8 | scope of kill clause 3 for a leg whose certified CHANNEL the twin does not carry: eps_pibar_au/real_exchange_rate_pct (cert +0.9186 via alpha_s_uip*pv_i_uip; twin +/-0.01 in EVERY state, verdict ATTRIBUTED(unported:financial) SIGN NOT LICENSED) | RULED | | §1.-288 | 2026-09-03 | RULED (a) 2026-09-03 on the principal's instruction (session prompt: 'rule R8 by implementing the recommendation'): a sign flip on a leg listed in the R8 block of dd_twin/aux/equivalence_pin.txt is scored SIGN-NOT-LICENSED and is NOT a clause-3 kill until the block carrying its channel lands; the leg stays an OPEN DEFECT in Check Z (exemption from a prereg's clause 3, not from the ratchet); membership by register entry only; the leg is Phase 3's acceptance test. Consequence: rows 2.1 JOINT then 2.2 land from their archives. Was filed 2026-09-03 after THREE clean builds were reverted on it: the row 2.1 JOINT composite (L21B, §1.-285: frozen set empty, coverage 147, TOTALGAP 112, INSIDE 13, the standing eps_pibar_au policy sign miss closed) and STAGE 3b (L22A, §1.-287: eps_tot_perm/cpi +0.2317 @Q1 vs cert +0.1965 @Q1; eps_s/cpi -0.300 @Q1 vs -0.582 @Q1). The ruling: (a) a ~1 %-of-certified sign flip on such a leg is scored SIGN-NOT-LICENSED until its block lands (both archived builds then land as measured, with the leg as Phase 3's acceptance test, the row 1.3 precedent), or (b) clause 3 stays literal and rows 2.1/2.2 wait behind 3.1/3.2. §1.-266(8) took reading (b) for one battery; the cost of (b) is now three proven stages |
| R9 | the twin's NOMINAL SIDE UNDER PERFECT FORESIGHT on the shipped baseline: the no-shock PF path sustains CPI inflation 1.08 %/q, VA-deflator 1.35, anchor 0.76, inflation gap +0.32 pp, policy gap +0.66 pp, unemployment gap -0.89 pp for 400 quarters (backward path on the same baseline 0.67 / 0.96 / 0.64 / +0.03 / +0.46 / -0.72); on a residual-free path PF 0.75 vs backward 0.60 %/q | OPEN | | §1.-292 | 2026-09-03 | filed 2026-09-03 from row 4b-M5(a): instrument share 0 %, PF-transform share 54 %, carried residuals as a set 83 % (nominal pair 7.7 %), omega_pibar loop 19 %, model-own 17 %. The ruling: is a PF no-shock path that sustains inflation above pi_ss acceptable for exhibits that DIFFERENCE two paths (the drift cancels in every IRF; it does not cancel in a level exhibit), or must 4b-M4 (GN on a trending target) / 4d (P1 Taylor principle) / a res_carry decision for the PF baseline land first? Next measurement named, not done: a leave-one-out over the 'hosts' carry set (each constant is printed in the probe's A3) [2026-09-03 ADDENDUM A1.3: still OPEN; the leave-one-out is now ledger row 4b-M9; the dwelling regressor's PF drift (same class) is row 4b-M8] |
