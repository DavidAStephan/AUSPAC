<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a | repo-head: bf1ff92 | flags:  | written: 2026-12-03 -->
# RDP review rows — the batch from the external review of 2026-12-02 (register §1.-1236)

Principal, 2026-12-02: "implement your recommendations in full" — the recommendations of
`research/audits_reviews/rdp_feedback_2026-12-02/RULINGS_MEMO.md` (decisions D1–D22, sections 5.1–5.8). Record before the batch: joint
547db798bba7 (light IHEL1). Path: Tier D for each row against the cached record panel (null RVT0: 0 of 403 cells, LR 358 PASS / 15 FAIL),
a workspace pilot, ONE light battery for the batch with the forward walls and the 18 R0 long-run arms, then the tail. Paper prose waits
(principal 11-13), except generated tables and Check I counts.

## Rows (model)

| row | memo | what | where | Tier D |
|---|---|---|---|---|
| RV1 | D1 (26, 14) | price-demand slope 0.09 on the market gap's CONTRIBUTION (no /0.583): the read `evidence/D1_gap_read.txt` shows the contribution moves 0.85–0.94 × AU_Y_GAP on demand shocks (R0 and MCE), the unweighted gap 1.5–1.6 × | `blocks/prices.m:62` | RVT2 |
| RV2 | D2 (85, 111, 180) | history of AU_S_BAR on the model's own two-part law; AU_PCDV_L / AU_PCIB_L histories; au_sp_rho re-estimated by the pilot | `blocks/sbar_two_part.m` (new, the one copy), `data/build_dbase.m`, `blocks/financial_anchors.m`, `blocks/financial.m`, `model/apply_review_rows.m` | none possible (history): workspace pilot |
| RV3 | D3 (105) | household illiquid and housing stocks carry a deviation over at REAL trend growth (gap form, gate au_hh3_on) | `model/apply_review_rows.m` | RVT2 |
| RV4 | D4 (145) | READ, NOT ADOPTED: live elasticities give theta 0.6748, au_feer_qm by row FQ's rule 0.2881 (control NFA +0.0013); RVT4: 9 new long-run FAILs (real wage, AU_RW_L on every supply arm), unemployment gaps double, NFA residuals -57..-68 %; worse on balance -> option (b): 0.5895 recorded as a CALIBRATION (joint tag + assert) | `model/apply_review_rows.m` | FQ arm + RVT4 |
| RV5 | D5 (30) | full MCE's consumption labour leg reads the growth of effective labour with no reference (so MC7's GN coefficient holds on the no-shock path and the trend steps) | `model/build_joint_mce.m`, `model/pf_x_drop.m` | RVT2 |
| RV6 | D6 (47) | WITHDRAWN: the market-sector CES term (AU_KB_NM per market labour, new AU_KDNM_L) breaks the MCE terminal condition at Tier D (RVT3: pf_termpe REFUSED, the price target's trend drift is not sustained, spread 0.351 against the 0.30 wall; the record sits at 0.243-0.265). Row KD's aggregate form stays (option a); the patch is kept in patches/rv6_market_deepening.py | — | RVT3 (MCE refused) |
| RV15 | D15 (41) | visible /100 on the four fiscal property-income series (reporting only) | `blocks/fiscal.mod`, `blocks/fiscal.m` | 0 cells by construction |
| RV104 | 5.8 (104) | assert: the belief laws the AU_PV_FRB literals were minted on are the joint's | `aux/uf_belief_rows_pin.txt`, `model/apply_review_rows.m` | — |
| RV202 | 5.8 (202) | the R69 assert extended to au_g_g | `parity/auspac_baseline.m` | — |

## Instruments and records

| item | memo | what | when |
|---|---|---|---|
| RV18 | D18 (185) | the two unemployment-gap rows sign-only, so D2 scores the band once | now (`parity/class_bands.txt`) |
| RV22 | D22 | `run_dev.sh`: a failed DEV_SET stops the run | done |
| RV17 | D17 (215) | R0 scored on its own extremum; Q200 a separate long-run read; re-pin D3 | AFTER the landing, on the landed record (an instrument change must not ride in the model battery) |
| RV19 | D19 (274) | the band object D2 scores, rebuilt from one digitisation | after the landing |
| RV20 | D20 (10) | provenance classifier | agent; regenerate in the tail |
| 5.8 | text | disclosures 1, 9, 13, 33, 60, 98; mining.mod comment; wages.m print | agent |

## Decisions kept at the memo's option (a), with the reason

- D4 (145): read and not adopted (row RV4 above): option (b), 0.5895 recorded as a calibration.
- D6 (47): withdrawn after Tier D (row RV6 above): MCE has no terminal condition with it.

- D7 (255) public hiring: the memo's (c) "slack-dependent form" has no linear form that is not either the present gap form (a deviation of
  other-sector heads IS their part above trend) or a free share of hires drawn from unemployment, which is unidentified. Kept (a) with
  the disclosure that row GM carries a fifth of the eps_g CPI peak and a quarter of its rate peak; the share form is a question for the principal.
- D8 (98) the fuel tie: (a) disclose; (b) is the principal's design question.
- D9 (108, 270): (a) keep 0.0095, restate its basis (0.12 on log net worth); 0.0079 read at Tier D (RVT5) as sensitivity.
- D10 (19): keep 0.92; the smoothing table is the sensitivity (memo 3.1).
- D11 (206, 254): (a) now; the Tier D proxy (RVT6) sizes (b).
- D12 (99, 140): READ in the workspace with the pilot: native pq 0.0251 FAILS W3e (AU_PQ_NM E(L2) 1.30e-5 over the 9.53e-6 floor); native binv 0.052 passes; no change (R425's 0.05 keeps the wall).
- D13 (203), D14 (101): disclose. D14's (b) needs the NAIRU gap's own no-shock path as a new reference (AU_USTAR_GAP launches off zero), more than the memo's "one equation".
- D16 (116): no model change.
