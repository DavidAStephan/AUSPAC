<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | written: 2026-10-05, MATLAB-free pre-read during IR1.7 (protocol step 2 + register check; NOT a measurement) -->
# IR2.A1 (M1) / IR2.A2 (M2) pre-read: the equations on the path, and the rulings that bound them

## Equations (compiled list, `consumption_joint/model/json/modfile-original.json`; `.mod` line = JSON line + 1) `[stated]`
- Price host `diff(log AU_PQ_NM) = pe_pq_o + au_ecm_pac_pq*(AU_PQ_TARGET(-1) − log AU_PQ_NM(-1)) + au_pq_pac_L1*diff(log AU_PQ_NM(-1)) + …
  + AU_PIW_GAP*au_pq_ulc_sr/100 + au_pq_rer*AU_RER_PQ_GAP(-1) + AU_YHAT_NM_DEM*au_pq_ygap_sr + au_pq_uck_sr*diff(AU_RKB_GAP) + res` (:2561).
- Its ECM target `AU_PQ_TARGET = AU_PQ_O + au_pq_hat_tw*AU_PQ_HAT` (:2567), `AU_PQ_O = log AU_PQ_NM + res_AU_PQ_O − AU_PQ_NM_CYC/100` (:2564),
  `AU_PQ_NM_CYC = 100*diff(log AU_PQ_NM) + AU_PQ_NM_CYC(-1) − au_piss_au − AU_PITAR_DEV` (:2654).
- ⇒ ALGEBRA (chooses what to measure, predicts nothing): `AU_PQ_O` = the price level on the inflation-target path. Its DEVIATION from
  the no-shock path is identically zero (d CYC = 100·d log PQ_NM), so the ECM term pulls the price LEVEL back to its no-shock path:
  a price-level anchor inside the price host. Candidate for H1-b (M1) and H2-b (M2). `AU_E_L`'s PPP term (H2-a) reads the same
  `AU_PQ_NM_CYC`, so the two anchors share one object.
- Wages `diff(log AU_W) = au_w_pac_L1*diff(log AU_W(-1)) + AU_PIBAR*au_w_anchor/100 + diff(AU_PROD_LAB)*au_w_prod_sr − au_w_kappa*AU_PV_U/100
  − au_w_rw_gap*diff(AU_RW_L(-1)) − au_ecm_pac_w*AU_RW_L(-1) + au_wage_mspill*(…mining…) + res` (:2729): a short-run productivity
  pass-through `au_w_prod_sr` (0.474; with `au_w_pac_L1` 0.526 they sum to 1), a growth correction AND a LEVEL ECM on the real-wage gap
  `AU_RW_L = log W − log PQ_NM − AU_PROD_LAB − const − AU_RW_REB` (:2732); `AU_W_O` (:2735) is the wage target.
  [corrected 2026-10-06: the first version of this line, read off a 420-character truncation, omitted the level ECM and the mining term]
- `AU_PIW_GAP = res + 100*(diff(log AU_W) − diff(AU_PROD_LAB)) − AU_PIBAR` (:2570): ULC growth less the anchor (H1-a).
- CPI `diff(log AU_PQ) = AU_PI_AU/100 + res_AU_PQ_C` (:2651), `AU_PI_AU` a weighted sum of food, energy, rent and core (:2723).

## Rulings that bound any fix (grep the OBJECT, not the topic — memory feedback_delegation_not_licence_to_reopen)
- **§1.-491 (N3.1, landed L110A):** `AU_PQ_NM_CYC` "sits inside the price ECM"; de-trending it by `AU_PIBAR` instead was measured WORSE —
  "the model loses its nominal anchor … *the constant-path price level IS the nominal anchor*". Production had the same form
  (`archive/au_pac.mod:2220`): the anchor is INHERITED.
- **R85 (§1.-567, the principal):** wall E2a reads CPI inflation's sign over the impact phase Q1–12 only, because the later sign flip
  "is the price-level catch-up neutrality implies" — the catch-up is an accepted model property at the wall level.
- **§1.-559/-561 (RW1, RW1c):** the launch inflation burst was "the price-level anchor's launch distance"; RW1c re-bases it at launch.
- ⇒ IR2.A1/A2 MEASURE how much of M1's positive lobe and M2's round trip the anchor term carries (ir_terms on AU_PQ_NM), beside H1-a
  (PIW netting), H2-a (PPP) and the rule. A fix that changes the anchor REOPENS §1.-491 / R85 and goes to the principal saying so;
  IR3 must offer it only with that line. The comparator's paper columns (no price-level catch-up in FR-BDF: hybrid +0.57 @25) are a
  band, i.e. a warning.
