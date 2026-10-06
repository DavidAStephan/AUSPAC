<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-04 -->
# ADJUDICATION — ladder row 2.4c (`cg_k`), battery L29A — analyst (Opus), 2026-09-04; V4-checked by the orchestrator
<!-- inputs: PREREG_2_4C_CG_K.md §2–§4; DIGEST_2_4C_L29A.md; diff_legs_2_4C_L29A.txt -->

## §5 OUTCOME

| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | endo 372 (aux 66) \| exo 122 \| param 738; `mod_sha1` changes | 372 (aux 66) \| 122 \| 738; `b5371d97a5d3 → 6d584195df63` | HIT (exact) |
| P2 | compiled `consumption_joint.mod` carries `-au_rkb_cgk*AU_CG_K` and the `AU_CG_K` law | `:2116` term present, `:2173` law present | HIT — §8.1 control discharged |
| P3 | PILOT ALL PASS; BGP walls unchanged; mints stamps-only; `rangeRKB` 1995Q1..2025Q4; pass 0 reproduces `+0.7208421546 / +0.2327334602` | ALL PASS; token block otherwise identical; Check B PASS; C4b passed; pass 0 exact | HIT |
| P4 | ≥ 120 of 145 legs move; IB moves > 0.01 on ≥ 9/10 shocks; `cgk*sd(CG_K) ∈ 0.08..0.23` | 133 of 145; every shock's IB leg moved (min `eps_wdr` 0.064); 0.139895 | HIT |
| P4a | `eps_s/IB`: ratio rises into [0.85,1.30]; late lobe falls to [+0.85,+1.20]; possible crossing TOWARD | ratio FELL 0.765→0.654; late lobe GREW +1.276→+3.188 (2.5×); early lobe −0.976@Q5 → −2.0855@Q6 = cert −2.1201 to 1.6 %; no crossing | MISS on both bands, mechanism half-right |
| P4b | `eps_i/IB` move ∈ [0.02,0.80]; `eps_g/IB` ∈ [0.01,0.35]; `eps_c/IB` moves > 0.002, may re-enter INSIDE | 0.216 (−3.832→−3.615, toward cert −2.157); 0.154 (−0.580→−0.734, cert −0.704, now 4.2 %); `eps_c/IB` reported value moved 1.60 but at the certified quarter moved 0.0001 and went DEFECT | 2 HITS, 1 MISS |
| P4b-frag | any flips come from the pre-stated fragile list | all 4 flips are the top-4 ratios on the list (0.9952, 0.9934×2, 0.9552); zero off-list; `eps_s/policy_rate` 0.955→0.940, `eps_wdr/dwelling` 0.942→0.895, `eps_c/RER` 0.831→0.882 held | HIT |
| P5 | ≤ 15 passes; \|Δar\| < 0.10; \|Δi10y\| < 0.20; ar ∈ (0,0.95); `cgk ≈ 0.781 ± 0.05` | 13 passes; Δar +0.1125; Δi10y −0.1306; ar 0.3209; `cgk` 0.6700 | 3 HITS, 2 MISSES (one miss twice) |
| P6 ⭐ | every host OWN; IB_NM drift ∈ [0.003,0.05]; IH 0.173±0.02; PQ_NM own 1.5739e-2±1e-3 | all three OWN; 0.020; 0.173; 1.5734e-2 (PQ gap-drift 0.000) | HIT, clause 1 inside |
| P7 | `AU_CG_K` clean, `AU_RP_K` clean, ZIMIC 4.708e-01 unchanged, no pin row | H PASS, both clean, ZIMIC 4.708e-01 = ceiling | HIT |
| P8 | coverage 157, UNADJ 0, SUM 377, BR 317, `uc_k` stays PARTIAL | 156/1 at battery time (pin row not yet added), C standalone PASS, BR 317 | PENDING-PIN |
| P9 | TOTALGAP 110±2 / INSIDE 15±2, all moves attributed | TOTALGAP 107 / INSIDE 18, no INSIDE lost | MISS on band, on the good side; all moves attributed |

## Kill clauses

**Clause 1 — NOT TRIPPED.** PILOT GATE ALL PASS, 0 aborts; all three hosts OWN (AU_PQ_NM 1.5734e-2, AU_IH 0.173, AU_IB_NM 0.020 of the wall).
**Clause 2 — NOT TRIPPED.** TOTALGAP 110 → 107, INSIDE 15 → 18, Check Z 45 → 44; every new Z line adjudicated below.
**Clause 3 — NOT TRIPPED.** Four flips:

| leg | before → after | label after | `t1b_sign_ok` | ratio | at cert peak | direction | R8 |
|---|---|---|---|---|---|---|---|
| `eps_c/business_investment_pct` | +0.6581@3 → −0.9387@15 | `T1:LOBE-ORDER` | 1 → 1 | 0.955 → 0.775 | +0.6581 → +0.6582 (cert +0.6150@Q3) | neither — the certified quarter is UNCHANGED; a NEW late negative lobe (hump +0.7275 at Q29 / tail −0.9387 at Q15) won the argmax | not in block |
| `eps_g/imports_pct` | −0.3771@23 → +0.3754@4 | `T1:LOBE-ORDER` | 1 → 1 | 0.995 → 0.899 | −0.1366 → −0.1779 (cert −0.5332@Q15) | TOWARD at the cert quarter | not in block |
| `eps_tot_perm/unemployment_gap_pp` | −0.0351@7 → +0.0335@21 | `T1:INVERTED` → none | 0 → 0 | 0.993 → 0.884 | −0.0157 → −0.0080 (cert +0.0687@Q11) | TOWARD — argmax onto the cert-signed lobe | not in block |
| `eps_tot_perm/unemployment_rate_pp` | same | same | 0 → 0 | same | same (cert +0.0889@Q13) | TOWARD | not in block |

`T1:LOBE-ORDER` with `t1b_sign_ok 1` is pinned OPEN (first two); the pair's INVERTED → none involves no 1 → 0 change (the fifth crossing of that razor edge), and is TOWARD. R8 IS IN FORCE: `eps_pibar_au/real_exchange_rate_pct` did not flip (−0.01421@24 → −0.008967@23, `T1:INVERTED`, sign_ok 0 before and after). No sign-licensed leg flipped AWAY. Orchestrator V4 sweep over the whole biphasic table: see the V4 note appended below.
**Clause 4 — NOT TRIPPED.** Every `financial.m` assert passed (C1c, C2, C3b, C4b, C7); C1c in numbers 0.6699554277/(1−0.3209452385) = 0.9866 = 1−δ_k; C5 = Check D PASS; C6 pass-0 pair exact; C8 compiled grep; C11 Check B PASS; C3b sd 0.208813 ∈ (0.01, 2). Check C's battery-time FAIL(1) is the coverage-pin lag (standalone PASS).
**Clause 5 — NOT TRIPPED.** Check H PASS; `AU_CG_K`, `AU_RP_K` clean; ZIMIC `AU_IB_NM_TARGET` 4.708e-01 = ceiling.

## Attribution of every INSIDE / TOTALGAP move
- `eps_pibar_au/gdp_pct` +0.8047@16 → +0.5814@15, unported:exports → INSIDE. Host AU_IB_NM: the anchor shock moves `AU_P_M_L` and `AU_P_QNM_L` at different speeds, Δ(P_IB − P_QNM) ≠ 0, `AU_CG_K` ≠ 0; the term damped IB's overshoot (+6.06 → +4.99 vs cert +5.12) and GDP followed into the band. ATTRIBUTED.
- `eps_pibar_au/imports_pct` +1.5111@16 → +1.1106@14, DEFECT → INSIDE. Same host, one hop (imports track the import-intensive investment component; IB −18 %, imports −26 %). ATTRIBUTED.
- `eps_s/gdp_pct` −1.2050 → −1.2712@4, unported:imports → INSIDE. Host AU_IB_NM by P4a's chain: appreciation → `AU_P_M_L` ↓ → `AU_P_IB_L` ↓ vs `AU_P_QNM_L` → Δ`AU_RP_K` < 0 → `AU_CG_K` < 0 → user cost up early → early IB lobe −0.976@Q5 → −2.0855@Q6 (= cert) → GDP's Q4 trough deepens into the band. ATTRIBUTED.
- `eps_c/IB` unported:ib_nm → DEFECT (+1 DEFECT, −1 UNPORTED). ATTRIBUTED: not a deterioration at the certified quarter; a new late lobe with no certified counterpart.
- `eps_tot_perm/u` pair DEFECT → ATTRIBUTED(unported:employment) (−2 DEFECT, +2 UNPORTED). ATTRIBUTED: the twin carries no employment block; the seven sibling `unemployment_*` legs already carry that tag.
- Net DEFECT −1, UNPORTED −2 ⇒ TOTALGAP −3 = 110 → 107. Arithmetic closes.
- `unported:employment ROSE 15 → 16`: NOT a ratchet violation — a re-pin with reason (the parent bucket fell; a pre-existing DEFECT reclassified into its siblings' class on an argmax crossing onto the cert-signed lobe). Reconcile the +1-vs-+2 count against what `check_equivalence` prints before pinning.
- Disclosed, no verdict change: `eps_pop_bar/IB` +2.252 → +3.083, `eps_ustar/IB` +2.361 → +3.274 (AWAY in magnitude, classes unchanged — the derivative amplification below); `eps_i/govt_*`, `eps_pibar_au/govt_*` peaks Q29–32 → Q51–52 (flat late tail's argmax migrating as `ar` 0.208 → 0.321); SHOCK BATTERY TIER 1 miss 14 → 15 / TIER 2 70 → 68 (comparator-class, likely `eps_c/IB` [inferred]).
- UNATTRIBUTABLE: none.

## The misses, scored honestly
**P4a.** The late positive lobe of `eps_s/IB` was predicted to DAMP; it GREW 2.5×, and the ratio fell. The mechanism written was a level-term argument; `cg_k` is a smoothed first difference — a phase-shifted derivative with zero long-run gain whose sign reverses at each turning point of `rp_k`. Fed back into a gap with its own AR, derivative feedback steepens the rise AND the fall, adding energy at both turning points and shortening the half-cycle; the joint re-estimation (`ar` 0.208 → 0.321) compounded it. The half that was right: the sign-correct Q6 lobe went from 46 % of the certificate to 98.4 % of it. Lesson: never predict the amplitude effect of a difference term with a level term's sign argument — predict the phase, not the envelope.
**P5.** Δar +0.1125 vs < 0.10, hence `au_rkb_cgk` 0.6700 vs 0.781 ± 0.05 (implied: `cgk = (1−ar)(1−δ_k)` held to 1e-12). The difference term absorbed high-frequency variance; `i10y` 0.744 → 0.613, `ar` rose to claim the low-frequency variance; LR gain 0.940 → 0.903. Lesson: a band on a derived coefficient whose formula contains a jointly re-estimated parameter is a forecast of the estimator, not a control — band the IDENTITY, leave the value unpredicted. 13 passes vs 10 is the same fact.
**P4b `eps_c/IB`.** Hoped to re-enter INSIDE; went DEFECT with the certified quarter unmoved (0.0001). Lesson: a verdict prediction must be written about the argmax's owner, not the certified quarter's value.

## Pin edits required
| row | old | new | reason |
|---|---|---|---|
| `equivalence_pin` TOTALGAP | 110 | 107 | 3 legs entered INSIDE, none left; DEFECT 43 + UNPORTED 64 |
| `equivalence_pin` INSIDE | 15 | 18 | monotone UPWARD re-pin: `eps_pibar_au/gdp_pct`, `eps_pibar_au/imports_pct`, `eps_s/gdp_pct`, each with its mechanism |
| `equivalence_pin` NEW `eps_c/business_investment_pct` | unpinned | pinned OPEN DEFECT | row 2.4c: reported −0.9387 @Q15; hump +0.7275 at Q29; tail −0.9387 at Q15; ratio 0.775; `t1b_sign_ok` 1; `T1:LOBE-ORDER`; at the certified quarter Q3 +0.6582 vs cert +0.6150, unchanged from +0.6581; a new late negative lobe won the argmax; clause 3(b), pinned OPEN |
| `equivalence_pin` `eps_g/imports_pct` | 1.9 crossing note | restated | crossed a second time at 2.4c: +0.3754 @Q4, ratio 0.899, sign_ok 1, `T1:LOBE-ORDER`; at Q15 −0.1779 (was −0.1366) vs cert −0.5332 — TOWARD; stays DEFECT |
| `equivalence_pin` ×3 retire | pinned DEFECT `eps_tot_perm/unemployment_rate_pp`, `_gap_pp`, `eps_pibar_au/imports_pct` | removed / restated | no longer appear (2 reclassified, 1 INSIDE) |
| `equivalence_pin` `unported:employment` | 15 | the count `check_equivalence` prints | reclassification with reason; reconcile first |
| `coverage_map_pin` NEW | — | `cg_k \| AU_CG_K \| PORT` | `au_pac.mod:2780` → `financial.mod`, LR gain −(1−δ_k) = −0.9866 |
| `coverage_map_pin:86` `uc_k` | "NOT carried: cg_k …" | `[superseded 2026-09-04, row 2.4c]` + "NOT carried: the credit chain only (CLOSED R-B3)" | stays PARTIAL; coverage 157, never 158 |
| `coverage_map_pin:85 / :763 / :701 / :764` | as at L28B | restated | `rp_k`, `uc_k_gap`, row-2.6 header; `:764` adds "the cg_k leg reaches AU_PQ_NM as Δ`AU_CG_K` and vanishes on a constant-drift path — measured PF gap-drift 0.000" |
| `coverage_pin` | 156 / 1 | 157 / 0 | the `cg_k` PORT row; UNADJUDICATED closes |
| `identity_history_pin` | — | NO CHANGE | P7 held |
| `unit_bridges_pin` | 317 | NO CHANGE | percent-on-percent, no bridge |
| `twin_claims_pin` (Check T) | "NOT carried: cg_k (row 2.4c, constructible from AU_RP_K)" | `[superseded 2026-09-04, row 2.4c]` + "carried: cg_k at its long-run gain −(1−δ_k)" | the sentence that went false |
| Check Q | 18 hard-stale rows | re-pinned to L29A | 133 legs moved |
| Check U README §6.2 / RDP | L28B triple/PF | `AU_PQ_NM +1.5734e-02`, `AU_IH +5.0738e-03 / own +5.5602e-03`, `AU_IB_NM +5.6178e-03`; triple endo 372 (aux 66) \| exo 122 \| param 738 \| `6d584195df63` | the stale dimension sentence |

Check W FAIL and Check BR FAIL(1) by design; Check X's `beta_ct` standing; RB3A K0 KILL = the per-vintage archive until `refresh_before.sh`.

## VERDICT: LAND.
No clause tripped. The row closes its own criterion (UNADJUDICATED 1 → 0) on the pin edits above, then battery L29B.

## V4 NOTE (orchestrator + verifier read (b), 2026-09-04) — LAND CONFIRMED, with corrections to the record
- Orchestrator sweep of the whole biphasic table (`t1b_sign_ok` before vs after, all 135 rows): **zero legs changed 1 → 0**; three changed 0 → 1 (`eps_c/govt_consumption_pct`, `eps_c/govt_investment_pct`, `eps_pibar_au/exports_pct` INVERTED → LOBE-ORDER) — improvements. Label changes: exactly the four flips above plus `eps_pibar_au/exports_pct`. Clause 3 NOT TRIPPED, independently.
- Verifier corrections carried into the pins: (a) `eps_g/imports_pct`: the crossing is **AWAY by argmax** (back onto the wrong-signed +0.3754 at Q4 lobe, reversing row 1.9's TOWARD crossing) and **TOWARD at the certified quarter** (Q15 −0.1366 → −0.1779 vs −0.5332) — the note must say both; (b) `eps_c/business_investment_pct`: the certificate HAS a negative tail (`cert_lobe_ratio` 0.619, ≈ −0.38), so the twin's −0.9387 tail is ~2.5× the certified one — "no certified counterpart" is false and is not written; (c) the split is DEFECT 45 → 43 (−2), UNPORTED 65 → 64 (−1), total −3; (d) `unported:employment`: BEFORE csv had 14 under a pin of 15 (slack), AFTER 16 (+2 legs, +1 over the pin) — re-pin 16 with the reclassification reason (precedent: the identical DEFECT → unported:employment move at row 2.4b, `equivalence_pin.txt:93,95`).
- Disclosures (not this stage's, recorded): `L29A_pf.log:998-1003` carries a REFUSED block for AU_HH_COR / AU_IB_M / AU_PQ_NM in a non-pinning exhibit — the same block exists at `L28B_pf.log:1025-1030` (last green); Check H's `AU_HH_TARGET` reads 1.064e-01 against a ceiling 1.054e-01 (pinned 2026-08-30), "ok" under `CEIL_SLACK = 2.0`; its live law (`consumption_joint.mod:1954`) reads no financial state [inferred: pre-existing]. Check C's battery-time FAIL(1) is S1 inventory freshness (`coverage_inventory.csv` gained `AU_CG_K`), cleared by the pin row.
- Remaining fragile pairs (ratio ≥ 0.95) after L29A: only `eps_g/unemployment_{rate,gap}_pp` at 0.978, sign_ok 1.
