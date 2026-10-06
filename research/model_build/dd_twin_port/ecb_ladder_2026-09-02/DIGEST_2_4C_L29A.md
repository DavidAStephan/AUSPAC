<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-04 -->
# DIGEST — battery L29A (row 2.4c), coder (Sonnet), 2026-09-04

## DIGEST — Battery L29A (ROW 2.4c `cg_k`) vs last green L28B

### (1) Token diff L28B.done vs L29A.done (stamps normalised)
```
1c1
< == L28B TOKENS ==
---
> == L29A TOKENS ==
27,28c27,28
< probes/rb3a_probe_report.txt   [S] RB3A PROBE: PASS through K6 — the financial/FX extension survives the harness; K7/K8 next
< parity/shock_battery_report.txt [S] SHOCK BATTERY: TIER 1 STRUCTURAL MISS on 14 leg(s); TIER 2 PHASE MISS on 70; 88/92 TIER-3 OUTSIDE BAND; 5 UNATTRIBUTED
---
> probes/rb3a_probe_report.txt   [S] RB3A PROBE: KILL at K0 — option (b) becomes the recorded permanent stance (DECISION_RULE §4)
> parity/shock_battery_report.txt [S] SHOCK BATTERY: TIER 1 STRUCTURAL MISS on 15 leg(s); TIER 2 PHASE MISS on 68; 88/92 TIER-3 OUTSIDE BAND; 5 UNATTRIBUTED
33,35c33,35
< terminal-condition fixed point: absolute 2.328e-10, CORRECTNESS relres=1.248e-15 : true
< endo 371 (aux 66) | exo 122 | param 736 | mod_sha1 b5371d97a5d3
---
> terminal-condition fixed point: absolute 2.328e-10, CORRECTNESS relres=1.241e-15 : true
> endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63
38c38
< check_coverage    CHECK C: PASS               -->  CHECK C: FAIL (1 finding(s))
41c41
< check_twin_claims CHECK T: PASS               -->  CHECK T: FAIL
47,48c47,48
< check_equivalence CHECK Z: FAIL (45 finding(s)) --> CHECK Z: FAIL (44 finding(s))
< check_twin_irf    Check U PASS.               --> Check U FAIL.
54c54
< check_pin_freshness CHECK Q: PASS (0 hard-stale, 34 drift-only, 0 not-in-leg-set)
---
> check_pin_freshness CHECK Q: FAIL (18 hard-stale, 19 drift-only, 0 not-in-leg-set)
```

### (2) ABORTED/UNREGENERATED
(none)

### (3) endo/exo/param + mod_sha1
`  endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63` (L29A_export.log)
`check_repoint_readiness.py`: `twin object : endo 372 (aux 66) | exo 122 | param 738   [6d584195df63]`

### (4) pf_termpe, last occurrence each
`pf_termpe: AU_PQ_NM (AU_PQ_TARGET) gObs +1.5734e-02 own +1.5734e-02 [AU_PQ_O] -> OWN (gap-drift 0.000 of the wall, spread 0.034/0.30; typed p +1.62778, nearest typed NOMINAL at 1.395 of the wall)`
`pf_termpe: AU_IH (AU_IH_TARGET) gObs +5.0738e-03 own +5.5602e-03 [AU_IH_O] -> OWN (gap-drift 0.173 of the wall, spread 0.000/0.30; typed p -0.07782, nearest typed REAL at 0.173 of the wall)`
`pf_termpe: AU_IB_NM (AU_IB_NM_TARGET) gObs +5.6178e-03 own +5.5602e-03 [AU_IB_NM_O] -> OWN (gap-drift 0.020 of the wall, spread 0.000/0.30; typed p +0.00922, nearest typed REAL at 0.020 of the wall)`

### (5) Check S + consumption_joint.mod C8 control
`check_cherrypick   CHECK S: PASS`
`consumption_joint.mod:662  au_rkb_cgk` (declaration)
`consumption_joint.mod:1309 au_rkb_cgk = 0.6699554276780605;`
`consumption_joint.mod:2116 AU_RKB_GAP =  AU_I10Y_GAP*au_rkb_i10y+au_rkb_ar_L1*AU_RKB_GAP(-1)-au_rkb_fisher*(AU_PIBAR-au_pi_ss)+au_rkb_rpk*AU_RP_K/100-au_rkb_cgk*AU_CG_K+au_rkb_cit*AU_TAU_CIT_GAP+res_AU_RKB_GAP;`
`consumption_joint.mod:2173 AU_CG_K =  au_rho_cg*AU_CG_K(-1)+(1-au_rho_cg)*(AU_RP_K-AU_RP_K(-1));`

### (6) financial_block_report.txt / L29A_pilot.log
```
au_rkb_fisher = +0.6790547615 <- PORTED
au_rkb_rpk    = +1.6799190069 <- DERIVED
au_rkb_cit    = +2.3998842955 <- DERIVED
OLS fixed point on ar: 13 pass(es). Pass 0: au_rkb_i10y +0.7208421546, au_rkb_ar_L1 +0.2327334602; one-pass ar +0.3302021817; converged ar +0.3209452385
=== LADDER ROW 2.4c (cg_k) ===
au_rho_cg  = +0.8500000000 <- READ
au_rkb_cgk = +0.6699554277 <- DERIVED = (1-ar)*(1-delta_k); LR check = 0.9866000000 (should equal 1-delta_k = 0.9866000000)
sd(AU_CG_K) = 0.208813 (PERCENT/q); au_rkb_cgk*sd(AU_CG_K)=0.139895 vs au_rkb_rpk*sd(AU_RP_K)/100=0.042937
estimated (dyn_ols): au_rkb_i10y = +0.6133093029 ; au_rkb_ar_L1 = +0.3209452385
P67E: au_rkb_i10y t +4.32 SIGNIFICANT; au_rkb_ar_L1 t +3.48 SIGNIFICANT; LR gain au_rkb_i10y/(1-ar) = 0.903181
```
`L29A_pilot.log:4630` `[superseded 2026-09-04, row 2.4c]: NOT carried: cg_k (row 2.4c, constructible from AU_RP_K); the credit chain wacc/i_LB_firms/i_BBB (CLOSED ruling R-B3).`
`L29A_pilot.log:4631` `carried: cg_k at its long-run gain -(1-delta_k) (row 2.4c). NOT carried: the credit chain wacc/i_LB_firms/i_BBB (CLOSED R-B3) -- the ONLY remainder of uc_k.`

### (7) diff_legs.py — legs moved
`145 leg(s) before, 145 after; 133 leg(s) changed, 4 SIGN FLIP(S)`

biphasic_legs.csv header: `shock,leg,verdict,tiers_missed,level_at_horizon,reported,reported_q,cert,cert_q,twin_hump,twin_hump_q,twin_tail,twin_tail_q,twin_lobe_ratio,cert_lobe_ratio,alt_lobe,alt_lobe_q,alt_gain,biphasic,flag,twin_at_cert_peak,t1b_sign_ok,t1_label`

The 4 SIGN FLIPS (from diff_legs, `twin before -> twin after @Q`):
- `eps_c/business_investment_pct  +0.658068 -> -0.938691  @3->15`
- `eps_g/imports_pct  -0.377064 -> +0.375405  @23->4`
- `eps_tot_perm/unemployment_gap_pp  -0.035079 -> +0.033496  @7->21`
- `eps_tot_perm/unemployment_rate_pp  -0.035079 -> +0.033496  @7->21`

Named legs, BEFORE (biphasic_legs_BEFORE_2_4C.csv) → AFTER (parity/biphasic_legs.csv): `reported@Q | lobe_ratio | hump@q | tail@q | sign_ok | t1_label`
- `eps_s/business_investment_pct`: `+1.275902@18 | 0.764781 | +1.275902@18 | -0.975786@5 | 1 | LOBE-ORDER` → `+3.187685@18 | 0.654226 | +3.187685@18 | -2.085466@6 | 1 | LOBE-ORDER`
- `eps_i/business_investment_pct`: `-3.831677@11 | 0.050381 | +0.193045@70 | -3.831677@11 | 1 | (none)` → `-3.615289@10 | 0.071715 | +0.259271@61 | -3.615289@10 | 1 | (none)`
- `eps_g/business_investment_pct`: `-0.580337@17 | 0.527168 | +0.305935@33 | -0.580337@17 | 1 | (none)` → `-0.733838@16 | 0.856433 | +0.628484@29 | -0.733838@16 | 1 | (none)`
- `eps_c/business_investment_pct`: `+0.658068@3 | 0.955234 | -0.628609@16 | +0.658068@3 | 1 | (none, FRAGILE)` → `-0.938691@15 | 0.774983 | +0.727470@29 | -0.938691@15 | 1 | LOBE-ORDER`
- `eps_tot_perm/unemployment_rate_pp`: `-0.035079@7 | 0.993390 | +0.034847@26 | -0.035079@7 | 0 | T1:INVERTED` → `+0.033496@21 | 0.883797 | -0.029603@7 | +0.033496@21 | 0 | (none)`
- `eps_tot_perm/unemployment_gap_pp`: `-0.035079@7 | 0.993390 | +0.034847@26 | -0.035079@7 | 0 | T1:INVERTED` → `+0.033496@21 | 0.883797 | -0.029603@7 | +0.033496@21 | 0 | (none)`
- `eps_g/imports_pct`: `-0.377064@23 | 0.995159 | +0.375238@4 | -0.377064@23 | 1 | LOBE-ORDER` → `+0.375405@4 | 0.899308 | -0.337605@22 | +0.375405@4 | 1 | LOBE-ORDER`
- `eps_s/policy_rate_ann_pp`: `+0.189092@30 | 0.954796 | -0.180544@9 | +0.189092@30 | 1 | LOBE-ORDER` → `+0.205976@29 | 0.940128 | -0.193644@9 | +0.205976@29 | 1 | LOBE-ORDER`
- `eps_s/policy_rate_qtr_pp`: `+0.047273@30 | 0.954796 | -0.045136@9 | +0.047273@30 | 1 | LOBE-ORDER` → `+0.051494@29 | 0.940128 | -0.048411@9 | +0.051494@29 | 1 | LOBE-ORDER`
- `eps_wdr/dwelling_investment_pct`: `+0.023452@5 | 0.942425 | -0.022101@26 | +0.023452@5 | 1 | LOBE-ORDER` → `+0.023482@5 | 0.894794 | -0.021011@26 | +0.023482@5 | 1 | LOBE-ORDER`
- `eps_c/real_exchange_rate_pct`: `+0.012894@30 | 0.830835 | -0.010713@9 | +0.012894@30 | 1 | LOBE-ORDER` → `+0.012138@29 | 0.882043 | -0.010706@9 | +0.012138@29 | 1 | LOBE-ORDER`
- `eps_pibar_au/real_exchange_rate_pct`: `-0.014210@24 | NaN | +0.002250@44 | -0.014210@24 | 0 | T1:INVERTED` → `-0.008967@23 | NaN | +0.002275@9 | -0.008967@23 | 0 | T1:INVERTED`

### (8) Check H
`AU_CG_K`, `AU_RP_K`: no row printed in H1's flagged-residual list (all evaluated identities satisfied; not among the 7 named residuals) → CLEAN.
`ZIMIC AU_IB_NM_TARGET  max 4.708e-01  rel 1.03e-01  (line 2086, n=123)`
`H2: AU_IB_NM_TARGET  ZIMIC  4.708e-01 vs pinned ceiling 4.708e-01  ok`
`CHECK H: PASS`

### (9) Check Z / coverage / B / BR
`check_equivalence.py` tail: `S4 TOTAL GAP (DEFECT 43 + UNPORTED 64) = 107 against a pin of 110`; `S5 INSIDE ratchet (monotone UPWARD): 18 against a pin of 15`
New Check Z lines: `S3 note: pinned DEFECT eps_tot_perm/unemployment_rate_pp no longer appears -- retire its pin line`; `S3 note: pinned DEFECT eps_tot_perm/unemployment_gap_pp no longer appears -- retire its pin line`; `S3 note: pinned DEFECT eps_pibar_au/imports_pct no longer appears -- retire its pin line`; `✗ S3: UNPINNED DEFECT eps_c/business_investment_pct -- adjudicate it in equivalence_pin.txt`; `✗ S3: unported:employment ROSE 15 -> 16 (the ratchet is monotone downward)`; plus 39 `✗ S3: OPEN DEFECT <leg> -- the ratchet is at ZERO; fix or rule it` lines (pre-existing legs). `CHECK Z: FAIL (44 finding(s))`.
`check_coverage.py` tail: `S4 COVERAGE = 156/377 = 41.4 %`; `UNADJUDICATED 1`; `SUM CONTROL 377 of 377 : True`; `S3 ratchet: COVERAGE >= 156 : True ; UNADJUDICATED <= 1 : True`; `CHECK C: PASS` (standalone re-run; guards.log recorded `CHECK C: FAIL (1 finding(s))` at battery time).
`check_belief_fidelity        CHECK B: PASS`
`check_unit_bridges           CHECK BR: FAIL (1 finding(s))` — `✗ S2 OPEN bridge defect au_s_pi (live ratio 1, expected 100)`; `S3 BACKLOG: 317 PORTED-tagged live coefficients not in the registry (pin 317)`.

### (10) Guards — one line each (L29A_guards.log, verbatim)
```
check_belief_fidelity        CHECK B: PASS
check_frozen_states          CHECK F: PASS
check_coverage               CHECK C: FAIL (1 finding(s))
check_provenance             CHECK V: PASS
check_claim_names            CHECK R: PASS
check_twin_claims            CHECK T: FAIL
check_cherrypick             CHECK S: PASS
check_ledger_freshness       CHECK L: PASS
check_twin_structure         CHECK X: 1 OPEN/FAIL item(s) — S4:beta_ct
check_twin_alignment         CHECK Y: PASS — no length-aligned artefact pairing found
check_param_shadowing        CHECK D: PASS
check_equivalence            CHECK Z: FAIL (44 finding(s))
check_twin_irf                [twin-irf] Check U FAIL.
check_frozen_parity          [frozen-parity] Check W FAIL.
check_zero_lock               CHECK A: GREEN
check_identity_histories      CHECK H: PASS
check_workflow_status         CHECK O (workflow ledger): PASS -- 18/59 rows LANDED/RULED, 26 OPEN, 11 BLOCKED
check_unit_bridges             CHECK BR: FAIL (1 finding(s))
check_pin_freshness            CHECK Q: FAIL (18 hard-stale, 19 drift-only, 0 not-in-leg-set)
```

### (11) `twin_at_cert_peak` (col 21) — the 4 flipped legs + eps_s/business_investment_pct

biphasic_legs_BEFORE_2_4C.csv (BEFORE) → dd_twin/parity/biphasic_legs.csv (AFTER)

- `eps_c/business_investment_pct`: BEFORE `0.658067995426936` → AFTER `0.658151190100664`
- `eps_g/imports_pct`: BEFORE `-0.136590421982596` → AFTER `-0.17792552987963`
- `eps_tot_perm/unemployment_gap_pp`: BEFORE `-0.0125276975327552` → AFTER `-0.00420168626030798`
- `eps_tot_perm/unemployment_rate_pp`: BEFORE `-0.0156862894240675` → AFTER `-0.00804408182015592`
- `eps_s/business_investment_pct`: BEFORE `-0.831475911306701` → AFTER `-2.0854662669481`

### (12) Check Q's 18 hard-stale rows (`python3 dd_twin/aux/check_pin_freshness.py`, verbatim)

```
⛔ STALE eps_tot_perm/unemployment_rate_pp
     live   cert +0.068700 @Q11   twin +0.033496 @Q21   tiers 23
     quoted -0.035079 @Q7   [STALE]
⛔ STALE eps_tot_perm/unemployment_gap_pp
     live   cert +0.088930 @Q13   twin +0.033496 @Q21   tiers 23
     quoted -0.035079 @Q7   [STALE]
⛔ STALE eps_pibar_au/imports_pct
     live   cert +1.070425 @Q14   twin +1.110649 @Q14   tiers -
     quoted +1.511145 @Q16   [STALE]
⛔ STALE eps_s/imports_pct
     live   cert +0.703869 @Q14   twin +1.366463 @Q24   tiers 23
     quoted +1.173853 @Q25   [STALE]
⛔ STALE eps_wdr/business_investment_pct
     live   cert +0.145443 @Q41   twin -0.248962 @Q20   tiers 123
     quoted -0.184708 @Q27   [STALE]
⛔ STALE eps_tot_perm/business_investment_pct
     live   cert +2.670277 @Q55   twin +2.536108 @Q39   tiers 2
     quoted +2.278550 @Q46   [STALE]
⛔ STALE eps_c/real_exchange_rate_pct
     live   cert -0.023961 @Q12   twin +0.012138 @Q29   tiers 123
     quoted +0.012844 @Q30   [STALE]
⛔ STALE eps_pibar_au/policy_rate_ann_pp
     live   cert +0.150478 @Q25   twin +0.067149 @Q20   tiers 23
     quoted +0.098523 @Q20   [STALE]
⛔ STALE eps_i/imports_pct
     live   cert -0.947979 @Q10   twin -1.405982 @Q14   tiers 23
     quoted -1.477200 @Q14   [STALE]
⛔ STALE eps_c/govt_investment_pct
     live   cert -0.014465 @Q58   twin -0.027421 @Q27   tiers 23
     quoted -0.023211 @Q31   [STALE]
⛔ STALE eps_s/govt_investment_pct
     live   cert +0.089961 @Q32   twin +0.103147 @Q31   tiers 3
     quoted +0.058325 @Q34   [STALE]
⛔ STALE eps_pibar_au/govt_investment_pct
     live   cert +0.505338 @Q31   twin +0.304953 @Q51   tiers 23
     quoted +0.376971 @Q30   [STALE]
⛔ STALE eps_i/govt_investment_pct
     live   cert -0.202244 @Q29   twin -0.207772 @Q51   tiers 2
     quoted -0.225767 @Q29   [STALE]
⛔ STALE eps_g/govt_investment_pct
     live   cert -0.029517 @Q26   twin -0.023516 @Q28   tiers 23
     quoted -0.023064 @Q30   [STALE]
⛔ STALE eps_s/business_investment_pct
     live   cert -2.120138 @Q6   twin +3.187685 @Q18   tiers 123
     quoted +1.267381 @Q18   [STALE]
⛔ STALE eps_s/policy_rate_ann_pp
     live   cert -0.361490 @Q12   twin +0.205976 @Q29   tiers 123
     quoted +0.184844 @Q30   [STALE]
⛔ STALE eps_s/policy_rate_qtr_pp
     live   cert -0.090373 @Q12   twin +0.051494 @Q29   tiers 123
     quoted +0.046211 @Q30   [STALE]
⛔ STALE eps_pibar_au/real_exchange_rate_pct
     live   cert +0.918572 @Q16   twin -0.008967 @Q23   tiers 123
     quoted -0.014010 @Q23   [STALE]
```
