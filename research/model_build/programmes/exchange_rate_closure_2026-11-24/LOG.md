# Programme SW — log

Design `DESIGN.md`; stages pre-registered in `stages/`; tools in `tools/`; evidence in `evidence/`. Record: ABL1, joint d6723eef6c6a.
Nothing under `auspac/` is edited by this programme before S7.

- 2026-11-24, the principal: "start". S0 pre-registered (`stages/S0.md`).
  - Two corrections to the design. (i) A permanent private-demand shock already exists: `perm:res_AU_HH_OCOR` (consumption target +1 %),
    built for the row AB tests (`slv_S3`). (ii) S0.5 answered by reading: `kappa_nfa` is the foreign-asset weight in the archived model's
    household WEALTH gap (`archive/au_pac.mod:3392`, `:4120`, `:4124`), not an exchange-rate parameter; no SW option touches it.
  - Tools:
    - `tools/sw_solve.m`: close_out's `solved_level_probe.m` plus a target switch (`SL_TARGET` = ugap | nfa | none) and a SCORE line
      per block;
    - `tools/sw_slv_patch.py`: `rv_slv_patch.py` re-anchored after row AB;
    - `tools/sw_run.sh`: the runner;
    - `tools/sw_null_patch.py`;
    - `tools/sw_s0.sh`: the S0 chain.
  - Checkcode on `sw_solve.m`: 4 style notes, no parse-class message. The patch dry-run is clean on a scratch copy.
  - The S0 chain started (`evidence/S0_chain.out`).
- 16:05-16:30, **S0 done, gate PASS** (`stages/S0.md` results).
  - Null exact (0 of 403 cells). B0 reproduces drop3 to 0.0001 pp.
  - **Conflict:** internal balance needs 1.7 to 2.8 % more appreciation than external on TOT, GOV and HH; on HH the signs are opposite
    (+1.65 against -1.19).
  - Closing internal alone leaves NFA -12.7 / -18.6 / -21.5 % of quarterly GDP (-3.2 / -4.6 / -5.4 annual). Closing external alone leaves
    unemployment gaps -0.055 / -0.069 / -0.087 pp.
  - GOV prediction missed: without row GA, sustained public spending RAISES NFA (+2.7), so its external shift is a small appreciation.
  - On ABL1, HH is uncovered: -0.050 pp, NFA -9.0.
- S1 pre-registered (`stages/S1.md`).
  - One change from the design: the anchor reads NFA's shortfall NET of its own no-shock path, a gap-form reference
    `X_SW_NFREF` filled by the baseline's all-terms-off pass, as rows GA and TB.
  - Why: on ABL1's no-shock path the NFA gap is -20 % of quarterly GDP at launch, decaying over 200 quarters
    (`evidence/S1_0_base_nfa.txt`), so an anchor on the raw gap would rewrite the launch path.
  - Patch `tools/sw_A_patch.py`: three gated forms (A1 gap-law premium, A2 proportional level anchor, A3 integral level anchor), plus the
    workspace baseline's reference fill, R0 and forward. Dry-run clean, composed with the solve patch; the baseline's checkcode shows 0 parse
    messages.
  - The S1 panel started: 13 variants × 10 shocks (`evidence/S1_chain.out`, `S1_panel.txt`).
- 16:50-16:58, **S1 R0 panel done** (`stages/S1.md`). A1 and A2 proportional, as predicted; A1e (0.5) closes NFA to 0.5 % of quarterly GDP on
  every demand arm. **A3 (the integral) KILLED**: a double integrator on a stock that integrates the trade balance, it rings at every k.
- S2 prepared while Tier D ran: `tools/sw_B_patch.py` (B1 price-level term, B2 moving neutral rate, B3 neutral rate on the fundamentals),
  `sw_slv_patch.py` SLV_WHERE=rule, `sw_solve.m` SL_K0, `tools/sw_patch_set.py` (DEV_SET runs before DEV_PATCH, so the sw parameters are set
  by a wrapper patch), `tools/sw_tierd.sh`. **Bug fixed before any run:** inline `% PROGRAMME SW` comments on the baseline insertions would have
  commented out the other patch's code when the two compose; removed from both; A + B + solve(rule) dry-run clean. `stages/S2.md` pre-registered.
- 17:09-18:29, **S1 Tier D done** (`stages/S1.md`). Every A variant fails on its transient path: the anchor makes the economy repay a
  temporary shock's foreign debt through a 40-80 quarter real-rate swing (A1e 4-5 %, A1c/A2d about 1 %), and 120-156 R0 LR rows are
  still moving at T=200 (control 38). A1e KILLED; A1c, A2d survive as costly. Smaller coefficients swing less but more slowly; no
  proportional form passes R70. Open for the principal: does R70's T=200 settlement apply to NFA repayment? S3 carries A1c (and A1b).
- 18:25-18:39, **S2.0 done**: an A+B closure EXISTS (B0 + A1e: both balances within 0.6 % of quarterly GDP on every demand arm). It
  needs a permanent policy-rate shift of 0.23-0.68 %/q (1-2.7 pp a year; prediction 0.02-0.2 MISSED). Policy alone on B0 sends NFA to
  +20 % of quarterly GDP on TOT and GOV. The anchor halves the shift.
- 18:48-19:20, **S2.1 panel done** (`stages/S2.md`). B1 and B2 (rho 1) KILLED, unsettled at Q400 (NFA moving 0.16-0.39); B2f KILLED
  (marginal). B2d/B2e survive and close 12-25 %. B3 closes TOT and GOV exactly with no memory, but NFA +20 %: B3 needs A. The GDP-overshoot
  clause fails its own control (CTL GOV 0.49), read as the increment over CTL. Tier D on B3 and B2e started (`evidence/S2b_chain.out`).
- 19:00-19:16, **S2 Tier D**: B3 KILLED. A permanent neutral-rate shift is a supply shock here (the user cost reads the rate gap,
  `:2804`): on B0 the commodity arm's GDP turns to -3.8 % in MCE. B2e: MCE did not converge; `sw_tierd.sh` had taken run_dev's DONE as
  the token (fixed: it now stops on "did not finish"). The B patch's forward reference was zeroed past the R0 horizon (fixed: held).
- **The principal: "why are you changing the neutral rate?"** Answered: a solved neutral rate is the exchange-rate legs moved into the rule,
  and in a small open economy r* is the world rate plus a premium. The principal approved a natural-rate diagnosis first, then A′.
- 19:20-19:40, **S2N done** (`stages/S2N.md`). The model has a straight long-run Phillips curve, slope -0.234 %/q per pp on four arms,
  from the wage law's 0.72 weight on the target (row WT, R401); the rule's long-run coefficient on inflation (1.019) cannot deliver a
  permanent real-rate change with a vertical curve. So the long-run assignment is the textbook SOE one: the exchange rate does INTERNAL
  balance (what the legs do), the premium on the domestic real rate does EXTERNAL. **A1 had it backwards.** A′ = the premium in the rule's
  neutral rate, netted out of UIP, on the record ABL1 with legs on. B2e re-run: MCE still fails, B2e KILLED. S3.0 recorded, not used.
- **The principal: "shouldn't we address [the permanent trade-off]? how can it exist in an inflation targeting central bank".** Answered
  (S2N §7): it cannot; the rule does not return inflation to target. B1 + A1c proposed; the principal: "yes, we want the most coherent
  type model for a small open economy that is a commodity exporter, following the approaches of EMMA/AUS-M seems sensible".
- 20:00-20:25, **EMMA and AUS-M read** (`stages/S3E.md`): both pin the real rate to the world rate through UIP (exogenous risk premium)
  and close external balance through WEALTH IN CONSUMPTION (AUS-M's VMZ nets foreign liabilities; EMMA's household budget constraint). EMMA:
  "the unemployment rate is driven to the NAIRU by the wage equation". Neither uses an NFA premium, a moved neutral rate or demand legs in
  the equilibrium exchange rate. **B1 + A1c not run.** AUSPAC's differences: weak UIP (0.0185) and `kappa_nfa = 0` (CLOSED, §5).
- Stage EM1 pre-registered (EMMA's backward exchange rate: an integral of the policy-rate spread over the world rate, on B0 without legs);
  `tools/sw_E_patch.py` (dry-run composed with A and B clean; baseline checkcode 4 notes, no parse class). Panel started
  (`evidence/S3E_chain.out`). EM2 (NFA in consumption wealth) waits for the principal's word on `kappa_nfa`.
- **The principal's word on `kappa_nfa` (2026-11-24 evening): "yes"**, on the question in S3E: reopen the closed `kappa_nfa = 0` (register §5)
  for stage EM2, carrying its test (NFA within 2 % of quarterly GDP on every permanent arm; no repayment cycle in the R70 rows; consumption's
  estimated dynamics intact). A workspace test only; the register entry is owed with the programme's adjudication (S7), citing §5.
- EM2 patch `tools/sw_W_patch.py`: `- sw_c_nfa*AU_NFD_L/400` in the household consumption target (AUS-M's VMZ; reads S1's gap-form NFA
  shortfall; /400 = % of quarterly GDP to a fraction of annual). Dry-run with E and A clean. Grid and predictions written into S3E.md
  once EM1 picks its base.
- 20:30-21:05, **EM1 done** (`stages/S3E.md`). EMMA's integral at EMMA's calibration closes internal balance on every demand arm, HH
  included, inflation to target, with NO calibrated legs; its NFA equals S0.4's internal-closed column. No memory at Q400; slow in R0
  (TOT gap halves by about Q100); the monetary shock appreciates 2.3 % (4.6 x CTL). Legs redundant in the long run. E3 too slow. EM2
  pre-registered on E1; panel started (`evidence/S3W_chain.out`).
- 21:10-21:45, **EM2 done** (`stages/S3E.md`). The wealth channel narrows NFA only slowly (W3 0.10: -8 / -12 / -14 % of quarterly GDP);
  internal balance stays closed; no memory. Read: the 2 % bar is not the peer criterion (AUS-M/EMMA settle NFA at a new level through
  wealth), and `au_theta_nfa` 0.025 is about twice the accounting dilution (nominal growth 0.0118), a stand-in for the wealth channel.
  EM2b pre-registered (θ 0.0118) and started (`evidence/S3V_chain.out`).
- 21:50-22:25, **EM2b done** (`stages/S3E.md`). Accounting dilution 0.0118: without the wealth channel NFA goes 2.6-3 x further, unsettled
  (the 0.025 was the external closure); with it NFA settles at MPC 0.10 (V4), converges slowly at 0.05 (V3). Internal balance closed
  throughout; the consumption-preference shock is mostly undone in the long run (budget constraint). Tier D on E1, V3, V4 started.
- **Tier D on E1, V3, V4 done** (`stages/S3E.md`). MCE converges (S10 wall passes). Monetary transmission about doubles (GDP -0.27 ->
  -0.52 R0, CPI y/y -0.15 -> -0.35, outside the RBA band: a warning). Three MCE class signs change for economic reasons. R0 LR rows not
  passing at T=200: 85 / 99 / 109 against 38, nearly all NFA repayment tails after temporary shocks: S1's R70 question again. Programme
  paused for the principal's rulings (R70 on stock-flow tails; the transmission; the forward walls next).
- **The principal (2026-11-24 night): "yes implement your recommendations, we can live with the larger GDP/CPI responses for now"** (to be
  R471, register §1.-1206). Taken as: (1) ADOPT the EMMA/AUS-M closure, MPC 0.10 (au_c_nfa 0.20), legs to zero, au_theta_nfa 0.0118;
  (2) R70 on NFA repayment tails: read them as converging and disclosed, with a Q400 R0 read that they settle (the agent's lean, now
  provisional under this word); (3) the larger monetary transmission (CPI y/y outside the RBA band) ACCEPTED and disclosed.
- ROW EM built as `tools/apply_EM.py` (sources only: apply_review_rows.m ROW EM block + histories, legs GA/AB at zero; financial.m
  au_theta_nfa 0.0118 after the STEP H port; auspac_baseline.m references + gates, row GA's form). One change from the tested patches:
  the mining slot NETS AU_SEI_L (row AU2.G3's doctrine). Forward models need no branch: MCE and HY both build their baseline on the
  backward model (pf_exhibit_setup.m:85, class_table_probe.m:402). Workspace test `tools/em_ws_test.sh` started.
- 20:30-21:17, **workspace test of ROW EM PASS** (`evidence/em_ws_test.out`): checkcode 0 parse-class on the three files; pilot gate ALL
  PASS; joint diff exactly the row (candidate joint 6e93902e21b5); R0 panel on the built joint: u ≤ 0.0001 pp every arm, NFA -9.0 / -13.0
  / -15.8 settled (V4 -9.6 / -13.7 / -15.9; the mining netting and the full record base); R0 LR rows not passing 115 against ABL1's 42,
  all on temporary arms (eps_i 18, eps_pibar_au 17, eps_ustar_B 14, eps_tp 12, ...). **Live landing chain started** (`tools/em_landing_chain.sh`,
  tag EML1, `evidence/EML1_chain.out`).
- 2026-11-24 21:17 - 11-25 00:xx, **EML1 light battery: DOES NOT CONVERGE (NOT MEASURED on any shock arm)** (`evidence/EML1_chain.out`,
  `auspac/ledger/logs/EML1_classtab.log`). L1 pilot PASS, joint 6e93902e21b5 (= the workspace test); L3 Check RC PASS. L4: the class table
  aborted in the MCE setup, before any arm: `pf_termpe` REFUSED the terminal condition on the no-shock 2T path (AU_PQ_NM drift spread
  0.406 against the 0.30 wall, inflation drift rising 0.77 -> 1.50 %/q across the windows; AU_IB_M gap drift 1.226 of the wall). The MCE
  drive-off reference (`pf_uref_auspac`) printed AU_U_GAP Q400 **-6.12 pp** (ABL1 +0.0006, TR2L1 -0.008, PGL1 -0.010). Walls and LR not run.
  **Cause [inferred from the mechanism, confirmed by the printed reference]:** the row's two gap-form references are filled from the R0
  all-terms-off pass, which is the R0 no-shock path, not the MCE or HY one. For a level term a regime gap is a bounded offset; for the
  integral AU_SEI_L it accumulates without bound. Tier D's MCE read (S3E) did not see it: it does not re-derive the terminal condition.
  **Fix (harness only, the .mod and the joint unchanged):** new `auspac/model/pf_emref_attach.m` writes the forward model's OWN EM-off
  no-shock spread and NFA shortfall into the map's X_AU_SPREF / X_AU_NFREF columns, so along that path AU_SPR = AU_NFD_L = 0, AU_SEI_L
  stays 0 and the path solves the EM-on model exactly ("net of its own no-shock path", the row's definition). MCE: `pf_exhibit_setup`
  solves step 5 with the two EM gates switched off (temporarily, restored after) and attaches from its 2T fixed-point path (also on a cache hit); `pf_uref_auspac` switches
  the two gates off on its drive-off path. HY: attached before the no-shock ramp at the solve's own horizon in `class_table_probe`,
  `lr_probe`, `scenario/fwd_setup`, `hyb_class_shocks_probe` and per run in `parity/hyb_monetary_irf`. Stated limit: exact at the horizon
  the reference was solved at; a shorter solve differs near its own terminal (pf_uref's §1.-480 class), shared by shocked and no-shock.
  checkcode: 0 parse-class on the eight files. The record class table restored from `evidence/EML1_class_table_record.txt`.
  **EML2 started** (`tools/em_landing_chain2.sh`, pilot reused from EML1, `evidence/EML2_chain.out`).
- 11-25 01:37-03:21, **EML2** (`evidence/EML2_chain.out`, `EML2_pf_gates.txt`, `EML2_lr_R0_report.txt`, `EML2_q400_R0_report.txt`) [stated]:
  - light battery **CONVERGES in R0, MCE and HY** (PF and HY no-shock references at 8.2e-15 / 2.0e-14; D1 PASS; joint 6e93902e21b5): the
    harness fix works. Class table: inside bands R0 21/40, MCE 18/40, HY 21/40; D2' PASS; **D3 KILL, 2 newly lost signs**: eps_pQ_nm real
    exchange rate in MCE (+0.098 @Q22 -> -0.543 @Q6) and HY (+0.092 @Q23 -> -0.649 @Q6), class AGREE+ (the mechanism disclosed in S3E:
    the rule tightens on a cost-push shock and the spread integrates into an appreciation). 57 sign / 150 move cells in all.
  - forward walls: **W1 true; W2 FALSE** (transitory +100 bp, MCE jumpers' late/peak ratio: PE_MCE_AU_IB_M 1.62e-2, PE_MCE_AU_PQ_NM
    2.18e-2 against the 1e-2 wall; record 1.2e-4 / 2.4e-3); **W3e FALSE** (permanent commodity level: AU_IB_M rho1 0.99909, AU_IB_NM rho2
    0.99983, over R462's 0.999 FAIL line; late-window E(L2) 1.7e-5 / 1.8e-5, flagged ill-conditioned; AU_IH 0.99720, AU_PQ_NM 0.99549
    WARN). Report token: VOID. **WALLS BLOCK: the row does NOT land; stopped for the principal.**
  - R0 LR, eighteen arms: Q200 not passing 115 (record 42); **Q400 5 FAIL**, all AU_KB_NM on supply arms, the R430 OPEN-KNOWN family:
    the R0 repayment tails converge by Q400 (R70 read as R471 proposed).
  - Live tree state: row EM sources + the harness fix applied, NOT committed; `class_table_report.txt` and `pf_gates_auspac_report.txt` on
    disk are EML2's (the candidate's); the record's copies are `evidence/EML2_class_table_record.txt` and `EML2_pf_gates_record.txt`; the
    record's LR report restored.
- 11-25, **the principal's rulings on EML2** [stated, their words "decisions, 1: accept, 2) try a simple test for b) first, then a)"]:
  (1) D3: the cost-push real-exchange-rate sign in MCE and HY (appreciation; class AGREE+) is ACCEPTED as an owned economic result (to be
  entered in the register with row EM's paperwork). (2) the W2 / W3e failures: first a simple test of option (b), faster external adjustment
  (a higher wealth MPC); then (a), W2 measured at T = 400.
- 11-25 05:xx-06:47, **option (b) test EMB1** (au_c_nfa 0.2 -> 0.4, wealth MPC 0.20; pilot + forward walls alone; launch calibration STALE,
  disclosed) (`evidence/EMB1_chain.out`, `EMB1_pf_gates.txt`) [stated]: W1 true, **W2 false** (HH_COR 1.33e-2, IB_NM 1.30e-2, PQ_NM
  1.08e-2; IB_M now 6.4e-3 passes), **W3e false** (IB_NM rho2 0.99910, IH 0.99918; IB_M 0.99683 WARN). A faster wealth channel moves the
  failing hosts, it does not clear the walls: **the slow tail is not mainly the wealth channel** [inferred]. Test value reverted to 0.2 in
  the source (the live joint is the 0.4 build until the next pilot).
  The principal's question the same morning: "is it an MPC on NFA or on net wealth? ... seems weird that consumers would care whether it
  was domestic or foreign wealth." Answer: a separate MPC on NFA (about 10 cents) beside HH3's household stocks (au_hh_gn = gi = gh =
  0.0095, about 1 cent [inferred]): a split, not coherent. The principal: "yes" to replacing it with NFA inside one private-net-worth
  aggregate at the household MPC (AUS-M VMZ), then (a) W2 at T = 400.
- 11-25 06:49-07:24, **Tier D sweep EMW** (`evidence/td_EMW.out`; R0 + MCE, 18-arm R0 LR at T = 200; record panel = the live 0.4 build)
  [stated]: R0 LR rows failing: au_c_nfa 0.2 -> **87**, **0.0197 (the coherent loading) -> 40**, 0 -> 37 (record ABL1 42). The large NFA
  MPC made the long repayment cycles. At 0.0197 NFA barely repays: eps_i AU_NFA_GDP -8.9 / -9.9 / -8.8 % of quarterly GDP at Q100 / Q160
  / Q200 (monotone, near unit root; only nominal-growth dilution 1.18 %/q pulls it back) [inferred].
  **au_c_nfa set to 0.0197 in the source** (AUS-M VMZ: NFA in one private-net-worth aggregate at HH3's loading 0.0095 x GDP / non-property
  income 2.076, ABS 2026Q2 743.7 / 358.2 $bn). New probe `tools/w2_t400_probe.m` (W2's construction read at T = 400 off the setup's own
  2T path; a measurement, the wall untouched). **Chain EMC1 started** (`tools/emc_chain.sh`: pilot, walls at T = 200, W2 at T = 400).
- 11-25 07:24-08:14, **EMC1** (au_c_nfa 0.0197; pilot PASS, joint 426d9158728e; walls alone; NO recalibration, disclosed)
  (`evidence/EMC1_chain.out`, `EMC1_pf_gates.txt`, `w2_t400_report.txt`) [stated]:
  - **W1 true. W2 TRUE at T = 200** (worst late/peak 8.6e-3, AU_PQ_NM 6.1e-3, HH_COR 5.0e-3; wall 1e-2).
  - **Option (a), W2 read at T = 400** (a measurement): worst ratio Q186-190 8.6e-3 | Q386-390 7.0e-4 | **Q391-395 (production's window) 5.5e-4**.
    The reversion tail converges.
  - **W3e: every host PASS or WARN** (IB_M 0.99752, PQ_NM 0.99761 WARN under R462; HH_COR, IB_NM, IH, L_MKT PASS), **but the wall is
    VOID**: the K5 "level-fed (arithmetic sanity)" control did not fire (root 0.99797, needs > 0.999; record 0.99974;
    `pf_gates_auspac.m:815`). It reads AU_IB_M's target LEVEL after a permanent commodity rise, which now includes the A$ term
    (S_GAP + S_BAR, R368): the integral appreciates the RER over Q21-60, so the A$ commodity price falls back and the level is no longer
    flat. The control's premise (a level that stays put) is model-dependent [inferred]; the commodity component alone (w3cP, K5's own
    object) would stay flat. A control change is a verdict-machinery change: **for the principal**.
- 11-25 ~08:50, the principal: "Ok. Commit then undertake the landing". **Checkpoint committed e560d7348** (not pushed): rows TR2/AB/AB2
  (light ABL1) and programme SW with row EM applied, not landed. Three pre-commit blocks fixed, none bypassed: Check I (the paper's counts
  to the live model, 562 / 463 / 238 / 863, after a re-export on 426d9158728e); Check TT (the record's ABL1 class table restored, the
  candidate's kept as `evidence/EML2_class_table.txt`); Check U (`README_BUILD_HISTORY.md`'s parity-1 59.41 % marked [superseded] by the
  candidate's 74.07 %). A Check G false positive in this LOG reworded.
  **R473** (the principal's "Ok"): W3e's level-fed sanity control reads the US$ commodity component (`pf_gates_auspac.m`), checkcode clean.
  **Landing chain EML3 started** (`tools/em_landing_chain3.sh`, `evidence/EML3_chain.out`).

## 2026-11-25 midday -- EML3: walls W1/W2/W3e TRUE, but the cutover package's WALL C1 FAILS; landing STOPPED for the principal
- Light battery EML3 (`auspac/ledger/logs/EML3.light.txt`): `CONVERGES in R0, MCE and HY` (joint 426d9158728e, Check RC PASS, D1 PASS,
  D2' PASS). D3 KILL on exactly two cells, `eps_pQ_nm / real_exchange_rate_pct` in MCE (-0.5503) and HY (-0.6521): the cost-push RER
  sign the principal ACCEPTED on 2026-11-25 (decision 1, to be ruled R472). Class table against ABL1: 46 sign, 126 move, 0 lost, 0 gained of 624.
- Forward walls (run stamp 2026-11-25 10:00:57, `evidence/EML3_pf_gates.txt`): W1, W2, W3e TRUE. W3e WARN (R462) AU_IB_M 0.99752,
  AU_PQ_NM 0.99762. K5 PASS; the level-fed control on the US$ commodity component (R473) FIRES at 1.00000.
- R0 long-run rows, eighteen arms: 42 (ABL1) -> 87 not passing at T=200; at T=400 11 fail (5 the record's AU_KB_NM rows). The six new
  Q400 rows: AU_NFA_GDP still decaying on eps_s/eps_ustar_B/eps_tp (half-life ~100 q; eps_i -2.92 % of quarterly GDP at Q400, -8.84 at
  Q200); eps_i RER +0.017 % and imports -0.012 % SETTLED (a small permanent offset from the integral); eps_eff_wdr exports +1.050
  (tolerance edge 0.05).
- Landing tail: the eight EXAMPLE reports carry 92 lines; Check SCN only the allowed S8 rows; SEC, IOA, CA PASS.
- ⛔ **Guard sweep: Check W's token compare shows the cutover package's verdict ALL WALLS PASS -> WALL FAILURE.** WALL C1 (§6.4, the
  §11.1 ruled property of register §1.-56: on +100 bp the demand components fall and the 10-year rate rises): **imports +0.257 % at
  Q60 and still rising** (the record fell, -0.948 % at Q10); consumption, business and dwelling investment fall, the 10-year rate
  rises. The class table agrees in all three regimes: eps_i imports +0.261 / +0.241 / +0.292 (R0 / MCE / HY; -0.375 / -0.346 / -0.398
  on ABL1). The report (`auspac/parity/cutover_package_report.txt`, 07:30, from the EMC1 pilot EML3 reused) was already in the
  checkpoint commit e560d7348, which says row EM is not landed.
- Mechanism [stated, EXAMPLE_policy_rate deviations, +100 bp held four quarters]: the spread integral holds the real exchange rate
  appreciated long after the spread closes, -2.90 % at 2028Q3 and still -1.38 % at 2036Q2 (ABL1: -0.63 peak, -0.19 at 2036Q2);
  expenditure switching outweighs the demand fall in imports; GDP -0.37 % after ten years (ABL1 -0.16); exports -0.71 % (-0.08).
- Walls block, and a verdict change after a result is the principal's, so the landing is STOPPED: no register entry, no disclosure line
  93, no Check W refreeze, no generators. Guard pins already written for row EM (uncommitted; revert them if the row is reverted):
  Check T `auspac_claims_pin.txt` (SCOPED AU_NFD_L), Check X `auspac_structure_pin.txt` (S4 au_ga_theta, au_pcib_theta EXPECTED),
  PV-TAB (`make_provenance_table.py` CALIB_NAMES + au_em_b, au_c_nfa; `provenance_table_pin.txt` 43 -> 42). Check DN's 11 re-quotes
  are NOT written.

## 2026-11-25 evening -- ROW EM LANDED PROVISIONAL on EML3 (§1.-1206, R471-R474)
- R474 (the principal: "Do a)"): `cutover_package.m` wall C1 reads imports, does not wall them; re-run alone, ALL WALLS PASS (`evidence/EML3_cutover_R474.log`).
- Paperwork: `tools/em_paperwork1.py` (Check DN re-quotes, notes on lines 70 and 92, line 93, allow row 93), the eight EXAMPLE reports re-run with 93
  lines (`tools/em_examples_rerun.sh`, `evidence/EML3_examples93.out`), KL / DD-DESC / TT / S10T / dd appendices regenerated, Check W tokens compared
  (`evidence/check_W_tokens_EML3.txt`; T2 mining-parks true -> false disclosed) and re-frozen, `tools/em_paperwork2.py` (register §1.-1206, header,
  §5 kappa_nfa note), rulings index (R474). Final guard sweep 44 PASS / 1 allowed, VERDICT PASS (`evidence/EML3_sweep_final.txt`). Glance v47.
- NOT committed. Owed: a ruling on NFA after the permanent commodity rise (-24.4 % of quarterly GDP at Q400, moving); the full battery.

## 2026-11-25 night -- stage S4, a deep read of the landed equation (the principal's request; no model change)
- `stages/S4.md`. R0 panels in the dev workspace: `evidence/S4_coef_panel.txt`, `S4_nominal_null.txt`, `S4_nominal_panel.txt`,
  `S4_rule_panel.txt`, `S4_gap_panel.txt`, `S4_shadow_panel.txt`; test patches `tools/sw_N_patch.py`, `tools/sw_S_patch.py` (workspace only;
  both null controls reproduce the landed panel exactly). `tools/sw_run.sh`: the difference list is overridable.
- Reads: the integral uses no expectations in any regime; EMMA's backward equation is on the NOMINAL TWI and the ONE-YEAR rate, under a
  rule with smoothing 0.7 (ours 0.92), so per policy shock ours accumulates 5.8 times the spread; scaling the coefficients shrinks the peak
  and stretches the tail (the final price level after +100 bp is -1.27 % at full, 0.65 and half size); the tail is the level term's.
- Candidate (R0 only, not landed, not ruled): the level term reads the rule's rate without its residual. Identical to the landed model on
  every non-policy shock; on the policy shock peak appreciation 1.13 %, GDP trough -0.32 %, imports fall, no tail.
- Owed if the principal wants it: Tier D with MCE, the forward reference for the shadow rate, a light battery.
- **Later, 2026-11-25** (the principal: an explicit expectations term is needed). `stages/S4.md` section 8. R0 panel `evidence/S5_uip_panel.txt`
  (shadow closure, no hard-coded jump, the UIP leg at three loadings); Tier D R0 + MCE `evidence/td_U.out` (three variants, all converge;
  the S patch now also writes the forward references in the workspace copy of `pf_emref_attach.m`). The expectations form at 1.0 of the
  discounted expected sum: real rate -0.82 / -0.79 % per +100 bp (R0 / MCE), GDP -0.30 / -0.32 %, imports fall. HY, walls, LR rows not run.

## 2026-11-25 night -- ROW EU (R475: "1. use 1.0; 2. real spread ...; 3. once 1, 2 done move onto landing")
- Belief literal for the expected inflation differential built in a scratch copy of the reference satellite; control exact (S4.md section 9).
- Tier D prototype `tools/sw_U_patch.py`: two prototype slips fixed (a reference without a history is read as a second residual; a
  trailing comment cut a statement), one definitional (the forward recursion on the gap to target, not to the trend belief). Converges.
- Row EU written LIVE (apply_review_rows.m, build_joint_mce.m, auspac_baseline.m, pf_emref_attach.m, pf_uref_auspac.m,
  pf_exhibit_setup.m); checkcode clean. **Landing chain part A started** (`tools/eu_landing_chain.sh`, `evidence/EUL1_chain.out`).

## 2026-11-26 00:45 -- ROW EU LANDED PROVISIONAL on EUL1 (register §1.-1208, R475, R476); NOT committed
- First pilot: replication wall failed (2.2 on AU_S_BAR): the shadow rate's history must be its own law. Fixed; second pilot ALL PASS, cutover
  package ALL WALLS PASS (read before the battery).
- Light battery EUL1 (joint 23fbb13836c9): CONVERGES in R0, MCE, HY; D1, D2' PASS; D3 prints R472's two cost-push cells only (-0.92 / -1.05 %).
  Forward walls W1, W2, W3e TRUE (run stamp 2026-11-25 22:59:15). R0 LR: 77 not passing at Q200 (87 EML3), 9 failing at Q400 (11).
- Per +100 bp (R0 / MCE / HY): real rate -0.88 / -0.96 / -1.08 %; GDP -0.31 / -0.35 / -0.34 %; CPI y/y -0.18 / -0.23 / -0.20 pp; imports
  -0.44 / -0.51 / -0.56 %.
- Tail (`tools/eu_landing_tail.sh`): eight EXAMPLE reports with 94 lines; SEC, IOA, CA PASS. Paperwork `tools/eu_paperwork1.py`, `eu_paperwork2.py`;
  Check W tokens compared (all changes improvements) and re-frozen; generators; final guard sweep 44 PASS / 1 allowed, VERDICT PASS
  (`evidence/EUL1_sweep_final.txt`).
- For the principal: R474 no longer binds (imports fall), kept; R472's cells larger; the D3 pin not re-pinned; external balance after a permanent
  commodity rise unchanged (-24.4 % of quarterly GDP at Q400, moving); the full battery owed.
