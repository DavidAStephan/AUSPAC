<!-- twin mod_sha1: 5c9fa636ec65 (record, battery L141A) | written 2026-09-25 | register §1.-599 (pre-registration of E1-pol before its build) -->
# Phase P6 (E1) — estimation under R89, block by block

## E1.0 — the inventory (the twin's own fits on its history; `[stated]` from the block reports and the pilot's NLS tables)
| block | live (ported) | twin fit | t | R89 consequence | row |
|---|---|---|---|---|---|
| employment | — | L1 0.537, dy 0.603 (conditional) | 4.56 / 3.77 | adopted | L1, LANDED L140A |
| policy | ρ 0.9576, π 0.0127, u −0.0273 | u −0.011 (t −1.02) unidentified; ρ, π significant | — | ρ, π conditional on the imposed u | **E1-pol** |
| prices | EC 0.2577, lag 0.3037, ULC 0.3488 | EC 0.0028 (t 0.45), lag 0.491 (t 3.20), ULC −0.071 (t −1.03) | | lag conditional | E1-pq |
| dwellings | EC 0.5397, lag 0.291, dy 0 | EC 0.065 (t 1.41), lag 0.243 (t 3.37), dy 0.405 (t 1.39) | | lag conditional | E1-ih |
| mining investment | EC 0.1269, lag 0.0742, pcom 0.0986 | EC 0.0135 (t 3.47), lag 0.283 (t 3.25), pcom 0.032 (t 0.33) | | EC and lag | E1-ibm (⚠ the MCE reversion wall W2 killed IG7b twice on slow mining expectations) |
| business investment | EC 0.096, L1 0.33 | EC 0.025 (t 1.07), L1 −0.17 (t −1.85), ygap −0.07 (t −0.16) | | nothing | closed, no change |
| government consumption | EC 0.05 | EC −0.005 (t −0.44), momentum −0.15 (t −1.44) | | nothing (F1 imposed momentum 0) | closed |
| consumption, wages, imports, non-resource exports | ported | **no native fit exists** — the builders never estimate the host | | an estimation instrument must be built first | E1-inst |
Order: policy (F3's deferred half) → prices → dwellings → mining (last: highest wall risk) → the instrument for the four unfitted hosts.

## E1-pol — the policy block
- **Change** (`tools/apply_E1pol.py`, `blocks/policy.m`): OLS of `AU_I_GAP − u_fix·AU_U_GAP(−1)` on `AU_I_GAP(−1)`, `AU_PI_GAP(−1)` over the
  block's own range, the u-weight fixed at its imposed value; ρ and π adopted iff |t| ≥ 1.96. Preview (Python, 1993Q3–, T 131):
  ρ 0.9504 (t 55), π 0.0349 (t 2.45). The block range starts 1995Q1, so the built numbers will differ slightly; the rule decides.
- **Reach:** the rule is read by every arm; `financial.m` derives the R0 10-y EH weights from ρ. Tier 0 override (F3, `evidence/f3_t0.txt`):
  eps_g rate +0.397 → +0.387, eps_i GDP −0.546 → −0.535; LR arms unchanged.
- **Bars:** the standard kill clauses (a new D0 beyond R96's family cap, a lost D3 sign, a D5 wall, a D2′ implausible cell). No IRF aim —
  it is an R89 estimate, adopted by rule; effects disclosed.

### E1-pol RESULT — built (ρ 0.9516 t 57.96, π 0.0360 t 2.64, T 124), mini 288/0/0; KILLED ON L142A BY R96's 3× CAP; REVERTED (register §1.-599)
L142A: D0 KILL — `LR3/eps_pibar_au/MCE/AU_K` and `AU_KB_NM` NEW, at 4.1× and 8.3× tol (beyond R96's 3× cap, so not disclosed);
four more family rows disclosed under R96 (MCE/HY AU_X 0.02–0.03×, MCE AU_YSTAR_L 1.40×, K_over_YSTAR 2.72×). D1, D2′, D4 anticipation,
D5 PASS; D3 REGAINED R0 eps_tot_perm/dwelling investment; D2 18/21/17 (+1/0/+1; eps_s consumption INSIDE in R0 and HY); the forward
10-y impact eases (MCE +0.394 → +0.369, HY +0.313 → +0.296); eps_g rate −0.007.
**The two rows, measured** (Q100 / Q160 / Q200): MCE AU_K record −0.105 / −0.088 / **−0.0485** (R75 CONVERGING) → −0.067 / −0.073 /
**−0.0412**; MCE AU_KB_NM record −0.210 / −0.175 / **−0.0963** (CONVERGING, 9.6× tol) → −0.135 / −0.148 / **−0.0828**. Both IMPROVED at
Q200; their Q100 improved more, the path turned non-monotone, and R75's test no longer accepts them — L1's pattern (§1.-588). R75
accepted the record's row at 9.6× tol while R96's cap (the agent's own safeguard) kills the improved one at 8.3×.
**Not done:** widening the cap after seeing the result (a bar re-set; the principal's). **For the principal:** re-base R96's cap on the
record's own |dev@T| (a family row that does not get worse is disclosed), or keep it.

### E1-pq RESULT — the conditional estimate is NOT significant; the live lag stays production's; LANDED ON L143A as an instrument change (register §1.-600)
`tools/apply_E1pq.py` (5 anchors): `prices.m` re-estimates the price host's lag by `pac.estimate.nls` with the EC speed (0.2577) and the ULC
leg (0.3488) held at their imposed values. **Result: au_pq_pac_L1 0.651, t 0.81** — the unconditional significance (0.491, t 3.20) came
with the jointly misfit EC (0.0028) and ULC (−0.071) legs; conditional on the imposed ones the lag is unidentified, so the rule keeps
b1_pQ 0.3037 and **the compiled model is unchanged** (5c9fa636ec65). L143A: NO KILL, class table 0 cells moved; D0 29 standing, none new;
every guard PASS after the regime-table stamp. The block now reports the conditional fit every build (the R89 record stays live).

### E1-ih RESULT — LANDED ON L144A (register §1.-601)
`tools/apply_E1ih.py`: the dwelling host's lag re-estimated with the EC speed (0.5397) and the GDP-growth leg (0) held at their imposed
values: **au_ih_pac_L1 0.568 (t 4.52)**, adopted (production's 0.291). Pilot PASS (model 655c0781a598); calibration fresh; mini 288/0/0.
**L144A:** NO KILL — D0 29 standing, none new; D1, D2′, D4 anticipation, D5 PASS; **D3 REGAINED 4** (eps_pQ_nm and eps_tot_perm
dwelling investment, R0 and HY — the cost-push dwelling sign production itself had wrong); D2 17/21/16; two new beyond-2× cells
(eps_s dwelling R0/HY −1.42 vs −0.65..+3; not implausible; disclosed); eps_i dwelling moves toward its band (MCE −0.52 → −0.62, edge
−0.64). **Hand acts:** Check B `ih` re-based on L144A (99.96 → 99.14 % reproduced, 10 → 7 signs; the comparator is production's h at
production's coefficients); re-pins; README §6.2 −1.8449 / −0.4542, parity-1 101.63 %; regime table; parity record; sector probe.
Every guard PASS.

### E1-ibm — pre-registration (written before the build)
- **Change** (`tools/apply_E1ibm.py`, 7 anchors): the mining-investment host's EC speed and lag re-estimated by `pac.estimate.nls` with the
  commodity leg held at production's b3_ibm (unidentified, t 0.33); each adopted iff |t| ≥ 1.96. Unconditional preview: EC 0.0135 (t 3.47,
  production 0.1269 — 9× slower), lag 0.283 (t 3.25, production 0.0742).
- **Reach:** mining investment responds to the commodity price and to mining capacity; through the mining capital stock it reaches mining
  VA, exports (resource capacity) and GDP on eps_tot_perm and every arm that moves them; the forward regimes' mining PAC expectation.
- **Named risk:** the PF wall **W2** (MCE jumper reversion) on `PE_MCE_AU_IB_M` killed IG7b twice (§1.-573/-574) when mining expectations
  slowed; W2 is a correctness wall, NOT covered by R96. A W2 or D5 failure kills.
- **Bars:** the standard kill clauses. No IRF aim; adopted by rule, effects disclosed.

### E1-ibm — result: ⛔ REVERTED (register §1.-602)
- **Build:** model 31a64f36066f. The conditional NLS returned EC **0.01361 (t 3.51)** and lag **0.2934 (t 3.41)**; both adopted by rule. The rebase
  calibration moved YUP from −0.00728 to +0.00198.
- **Kill (mini, before the battery):** 284 PASS / **4 FAIL**. LR1 eps_pop_bar_B and LR2 eps_eff_bar, **AU_KB_NM**, req +1.000 tol 0.05, Q(T=200):
  MCE +1.0508 / +1.0509, HY +1.0583 / +1.0586 (record +1.0193 / +1.0194 / +1.0370 / +1.0373). These are LR1/LR2 rows. R96 covers only the LR3
  family, so no ruling reaches them and they are **new D0 kills**. Battery L145A was stopped in its PF leg. A mini D0 kill is decisive, and the
  battery cannot un-kill it.
- **Measured cause (one diagnostic pass, `evidence/e1ibm_reverted_L145A/`, the two arms re-probed with the full report kept):** the 9× slower
  mining EC (half-life ~51 q against ~5 q) leaves the mining capacity build still travelling at T = 200.
  - Exports lag: MCE AU_X is +0.863 at T100 against the record's +0.949.
  - The external position builds: cum_B_ROW is +3.87 against +2.55 at T200 (MCE eps_pop_bar_B).
  - Non-mining business capital overshoots and is not monotone. Its distance from the requirement at T100/T160/T200 is +0.046 / +0.062 / +0.051
    in MCE, so the R75 CONVERGING test fails on d160 > d100.
  - The overshoot is largest in the forward regimes. R0 passes.
  - [stated] for the co-movement and timing. [inferred] for the channel from exports and NFA into the non-mining capital target, which has not
    been decomposed term by term.
- **Not done:** the cap is not widened, R96 is not extended to LR1/LR2 after the result, and the EC is not re-imposed at a value chosen to pass.
  The estimate is significant, and the rule "never impose a stylised fact against a significant estimate" means the principal decides how to
  proceed. The options are (a) estimate the EC jointly with the mining-capacity target that production pairs with it, or (b) score LR at a
  horizon consistent with a half-life of ~51 q. Either is a ruling, not a row.

## E1-inst — the instrument for the unfitted backward hosts (a measurement; the model is untouched)
`tools/e1_inst_fits.m` → `evidence/e1_inst_fits.txt`. Imports, non-resource exports and wages are growth-form ECMs with no PAC expectation,
so production has none either. OLS in each compiled equation's own form: no constant the equation lacks, every other leg held at its live
value (`aux/twin_model_object.json`, mod 655c0781a598), fitted on the pilot's history from 1995Q1, with classical s.e.
| host | live | fit (t) | R89 consequence | row |
|---|---|---|---|---|
| imports | EC 0.048, lag 0.0804 | EC 0.0229 (1.89), lag 0.146 (2.09); SSR 0.962× | EC held; the lag re-fitted conditional on it | **E1-m** |
| non-resource exports | EC 0.3749, lag 0.0979 | EC 0.0887 (2.56), lag −0.282 (−3.12); SSR 0.621× | both | E1-x |
| wages | lag 0.4979 (under dynamic homogeneity) | 0.5314 (6.16); SSR 0.999× | the lag, with anchor = prod = 1 − lag | E1-w |
The wage EC speed is `lambda_rw_lvl`, a **closed item** (register §5). It is held and never fitted. Consumption is a PAC host, so its fit
needs the block's `pac.estimate.nls` (row E1-c).

### E1-m — pre-registration (written before the build)
- **Change** (`tools/apply_E1m.py`, `blocks/imports.m`, 4 anchors): OLS of both speeds in the equation's form over the block's rangeOLS. An
  insignificant speed keeps its ported value, the other is re-fitted conditional on it, and each is adopted iff |t| ≥ 1.96. The instrument's
  preview holds the EC (t 1.89) and adopts a lag of about 0.15 against 0.0804. The block's own range decides.
- **Reach:** imports enter GDP with a minus sign, so every arm that moves domestic demand. The import lag shapes the short-run leakage, which
  touches D2 cells on eps_g, eps_i and eps_c (GDP and imports), and the external balance (cum_B_ROW, NFA).
- **Bars:** the standard kill clauses. There is no IRF aim: the speed is an R89 estimate adopted by rule, and its effects are disclosed.

### E1-m RESULT — the conditional lag is not significant; the model is unchanged; LANDED as an instrument change (register §1.-603)
`tools/apply_E1m.py`, `blocks/imports.m`. Block range, T 122. Joint OLS: EC 0.0229 (t 1.89, **held** at 0.048) and lag 0.146 (t 2.09).
Refitted **conditional on the held EC**, the lag is **0.124 (t 1.77)**, which is not significant, so production's 0.0804 stays. The joint t
is significant only while the EC is free, the same pattern as E1-pq. **The compiled model is unchanged (655c0781a598)**, and the block now
reports the fit on every build.
**Cadence (the principal asked for shorter batteries, 2026-09-25):** a row whose compiled model is byte-identical to the record is not
re-scored. Every D-row is deterministic in the model, and L144A already scored this one. The check is pilot ALL PASS plus the guard sweep:
20 PASS, and Check TT passes once the stamp-only class-table report is restored. The regenerated artefacts differed only in stamps and wall
times and were restored. Battery L146A was stopped in its LR leg, unscored.

## ⚖ R97 — the P6 landing cadence (principal ruling, 2026-09-25, in answer to "can we make the batteries shorter")
- **Model-changing rows:** Tier 0, then the mini (the default four LR arms plus any the prereg names; stops on any FAIL, which reverts the
  row), then commit and push as **PROVISIONAL**.
- **One full battery at the end of P6** scores every provisional row together. If it kills, the rows are bisected, reverting the most recent
  first.
- **A row whose compiled model is byte-identical to the record** gets no battery: pilot ALL PASS plus the guard sweep (E1-m, §1.-603).
- **Named cost:** the mini sees D0 only on four arms. D2, D3, D4 and D5 and the PF walls are read at the phase battery, and a kill there must
  be attributed by bisection.

### E1-x — pre-registration (written before the build)
- **Change** (`tools/apply_E1x.py`, `blocks/exports.m`, 4 anchors): OLS of the non-resource export host's EC and lag in the equation's form,
  with the foreign-demand, FX and farm legs held live. The two-step applies if exactly one speed is significant, and each is adopted iff
  |t| ≥ 1.96. Instrument preview: EC 0.0887 (t 2.56) against 0.3749, and lag −0.282 (t −3.12) against 0.0979.
- **Reach:** non-resource exports, and through them GDP, the external balance and NFA on every arm that moves foreign demand, the exchange
  rate or farm capacity. The mini adds **eps_wdr_perm** (permanent world demand) to its four default arms, because it is the LR arm that moves X directly. (Corrected before the build: eps_tot_perm is not an LR-probe arm.)
- **Bars:** under R97, any new mini LR FAIL reverts the row. Everything else is read at the P6 battery.

### E1-x RESULT — ⛔ REVERTED on its mini (R97; register §1.-604)
Build 38d3c75c3fb8: EC **0.0885 (t 2.57)**, lag **−0.272 (t −3.02)**, both adopted by rule. The mini gave 287 PASS / **1 FAIL**:
**LR3 eps_s HY AU_NFA_GDP**, req 0 ± 0.05, T100/160/200 −0.128 / −0.122 / **−0.074** against the record's −0.139 / −0.063 / −0.034. That is
not R75-CONVERGING (|d200| > 0.5·|d100|), and eps_s is outside R96's family arms, so it is a new D0 kill.
**Measured cause** (`evidence/e1x_reverted_mini/`): with the slower export EC, exports take about 7.5 q to close their gap instead of about
1.5 q. On the FX shock the cumulated external flow cum_B_ROW is **+1.63 against +0.56**, and AU_X at T100 is −0.0075 against −0.0012. The
larger accumulated position then decays at the NFA's own slow rate. All other eps_s HY rows PASS.
**Not done:** eps_s is not added to R96, and the EC is not re-imposed at a value chosen to pass. The estimate is significant, so this goes to
the principal together with E1-ibm (§1.-602). Both are the same class: a significant slower speed that the T = 200 LR walls cannot absorb.

### E1-w — pre-registration (written before the build)
- **Change** (`tools/apply_E1w.py`, `blocks/wages.m`, 5 anchors): OLS of the wage lag in the equation's form under dynamic homogeneity
  (anchor = prod = 1 − lag). λ_rw_lvl is **closed** and held, as are κ_w, the rw-gap and the spill legs. Adopted iff |t| ≥ 1.96.
  Instrument preview: 0.531 (t 6.16) against 0.4979.
- **Reach:** wage inflation, and through it every nominal and labour object on every arm. The mini's four default arms include LR4
  eps_pibar_perm (the nominal wall) and LR2 eps_eff_bar (the productivity pass-through the homogeneity leg carries).
- **Bars (R97):** any new mini LR FAIL reverts the row. Everything else is read at the P6 battery.

### E1-w RESULT — ✅ LANDED PROVISIONAL (R97; register §1.-605)
Build **16dac6acf252**. The wage lag was estimated under dynamic homogeneity at **0.5174 (t 6.30, T 124)** against production's 0.4979 and
adopted; au_w_anchor and au_w_prod_sr move with it to 0.4826. λ_rw_lvl 0.055 is held (closed). Pilot ALL PASS; calibration fresh
(YUP −0.007275); **mini 288 PASS / 0 FAIL** over 4 arms × 3 regimes (`evidence/MINI_E1w_*.log`). D1–D5, the PF walls and the re-pins wait
for the P6 battery.

### E1-c — pre-registration (written before the build)
- **Change** (`tools/apply_E1c.py`, `blocks/consumption.m`, 2 anchors): `pac.estimate.nls` on the consumption host's EC and lag, over the
  contiguous span where every host regressor is finite (from 1996Q2 or later, as the old retired call did). Every other leg is held live:
  b3_c, α_c_wb, the cash-flow legs, and the composite target's components. The two-step applies if exactly one is significant, adoption is
  iff |t| ≥ 1.96, and the PAC expectation is re-updated at the final values. α_c_r = 0 (load-bearing) is not touched. There is no preview:
  the block has not run an NLS since §1.-136, and the old archived native coincided with the port (0.2006 / 0.01).
- **Reach:** household consumption, and through it demand and GDP on every arm. The PAC expectation's h-vector moves with the speeds, so
  the forward regimes are also reached. The mini adds **eps_c** to its four default arms.
- **Bars (R97):** a pilot failure (the NLS not returning) stops the row. Any new mini LR FAIL reverts it. Everything else is read at the P6
  battery.

### E1-c RESULT — NOT BUILDABLE IN-BLOCK; nothing landed (register §1.-606)
The pilot aborted in `consumption.m`: the host's cash-flow regressors **AU_DSR_GAP, AU_DEP_INC_GAP and AU_TR_H_REAL_GAP are built by
`fiscal.m`** (fiscal.m:435-438). `run_pilot.m` runs consumption first (:123) and fiscal last (:195), so at estimation time the host's
history does not exist. Reading the warm `dbase_updated.mat` instead is the documented sequential-residue hazard (run_block_check.sh
header), so it was not done. **The host cannot be fitted where the other hosts are.** It needs a post-pilot estimation stage that fits after
fiscal and re-mints consumption. That is a pipeline-design item for the principal, not a row. The tree is restored. The model stays the
E1-w record 16dac6acf252.
(Chain defect found and fixed on the way: `reland_mini.sh` judged the pilot by the tracked gate report, which a checkout leaves at ALL PASS,
so an aborted pilot read as a pass. The chain now greps the pilot log for `PILOT: ABORTED` first. The earlier rows are unaffected: E1-w and
E1-x changed the model hash, which only a completed pilot writes, and E1-m's pilot gate was read fresh.)

### IG7e re-run (last, per the plan) — on the record 16dac6acf252
`research/blocks/industry/dd_form_industry_gdpe_module_2026-09-23/ig7e_tilt_estimation.m`, re-run: labour **t 1.51**, property **t 1.87**, wealth **t 0.19**.
This is byte-identical to §1.-576. The consumption host is unchanged (E1-c not built), and the residual inversion is equation by equation,
so E1-w cannot move it. **Nothing is significant, and the imposed family tilts stand.**

### P6 phase battery L147A (R97) — E1-w CONFIRMED; E1-c measured post-pilot (register §1.-607)
**L147A: NO KILL.**
- **D0:** 28 standing failures, each with an owner, and none new. One row healed (LR3 eps_pibar_au MCE AU_IG).
- **D1** PASS. **D2′** PASS (0 implausible). **D3** PASS (16 standing, none lost). **D4** anticipation PASS. **D5** PASS (every wall).
- **D2** is 17/21/16, unchanged. The 2×-edge count is 11, none new.

**Guards:** every one passes after the hand acts.
- The LR and three-regime pins were re-pinned.
- The parity record was re-frozen (§1.-607).
- The RDP §11 twin table was regenerated (Check TT).
- README §6.2 now reads −1.8456 / −0.4544 and parity-1 101.62 % (Check U).
- The sector probe was re-run (Check SEC PASS).
- The PF variant `consumption_joint_pf.mod` now carries the E1-w wage values. The mini-only provisional commit ab05dec5 had left the old
  ones there, because only the battery's PF leg regenerates it.

**E1-c, measured post-pilot** (`tools/e1c_host_fit.m` → `evidence/e1c_host_fit.txt`, IG7e's residual method on the record 16dac6acf252,
1997Q3–2025Q4, T 114, Newey-West):
- The deviations from the live speeds are **EC −0.076 (t −1.71)** and **lag −0.048 (t −0.79)**, with a constant variant of t −1.67 / −1.02.
- **Neither is significant.** Production's EC 0.2006 and lag 0.01 are not rejected on the twin's history and stand. The post-pilot
  estimation stage is therefore not needed for this host.
- Named limit: the PAC expectation's h-vector is held at the live speeds.

### E1-pol RE-LAND under R99 — pre-registration (written before the build; register §1.-616)
- **Change:** unchanged from E1-pol (`tools/apply_E1pol.py`). The policy rule's smoothing and inflation weight are re-estimated by OLS
  conditional on the imposed u-weight and adopted iff |t| ≥ 1.96. At L142A: ρ 0.9516 (t 57.96), π 0.0360 (t 2.64).
- **Why now:** the principal's R99 (§1.-614). A new R96-family failure no worse at T than the record's own dev@T (LR_REF) is disclosed,
  not killed. L142A's two killing rows (MCE eps_pibar_au AU_K / AU_KB_NM) IMPROVED at T.
- **Record:** model 16dac6acf252 (E1-w), pin re-based 2026-09-26 08:24.
- **Bars:** the standard kill clauses, with R99's no-worse cap on family rows. Any new failure outside the family, or a family row worse
  than its LR_REF beyond 3× tol, kills. A lost D3 sign, a D5 wall or a D2′ implausible cell kills. Mini first (stop on any LR FAIL, R97),
  then the full battery L148A. That battery also serves as the post-declaration exit battery.

### E1-pol RE-LAND RESULT — ✅ LANDED ON L148A under R99 (register §1.-616)
Build **bd5a45a58922**. The re-estimated rule: ρ 0.9516 (t 57.96) and π 0.0360 (t 2.64), adopted by R89 (production 0.9576 / 0.0127).
Mini 288/0/0.
**L148A: NO KILL.**
- **D0:** 33 standing, none new. 7 R96 family rows disclosed:
  - MCE AU_K −0.0417 and AU_KB_NM −0.0837, **disclosed by R99** as no worse than the record (−0.0490 / −0.0974). These were the two rows
    that killed L142A.
  - MCE AU_IG, AU_YSTAR_L and K_over_YSTAR, inside 3× tol.
  - MCE and HY AU_X, still moving but already inside tol at T.
- **Healed:** 2 (LR3 eps_pibar_au MCE and R0 AU_YER).
- **D1, D2′ (0 implausible), D4 anticipation and D5** all PASS.
- **D2 improves: 18 / 21 / 19 of 40** (R0 +1, HY +3); the 2×-edge count falls to 10 (1 cleared).
- **D3 PASS**, 17 standing. The new row is MCE eps_pQ_nm → GDP: the argmax lobe is +0.091 @Q14, but the lead lobe (−0.028) keeps the class
  sign, so under R77 it is **disclosed, not a kill**. [inferred] With a threefold larger inflation weight, the rule tightens harder on the
  cost-push shock, then eases, and GDP rebounds; not decomposed.
- **README §6.2** moves to −1.6925 / −0.4247 and parity-1 to 100.08 %.

**Hand acts:**
- Check PP adjudicated (the principal's R99 re-pin, commit 23d62722).
- lr and three-regime re-pins, and the parity record re-frozen (§1.-616).
- The §11 table regenerated, README §6.2 updated, sector probe re-run (SEC PASS).
- Every guard PASS.

**The declaration's LR3 evidence was re-measured on this record** (`evidence/lr_T400_diag/lr_neutrality_report_T400_bd5a45a58922.txt`).
Of L148A's 33 open or disclosed rows, 30 PASS and 3 are CONVERGING at T = 400, and **0 FAIL** in the whole run.
