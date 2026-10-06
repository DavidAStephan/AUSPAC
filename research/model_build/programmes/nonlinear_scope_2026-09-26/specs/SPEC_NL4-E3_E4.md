# SPEC NL4-E3 and SPEC NL4-E4 (two specs, ladder-analyst; edit nothing; ≤ 350 lines)

The record is L159A (mod_sha1 ebd983ad09be, commit 066a18c1). The R102 calibration hold is in force. Joint line numbers are `dd_twin/model/consumption_joint.mod` on the record.
Marks: [S] = read in code at the cited line; [I] = inferred; [A] = assumed absent or unverified, and the builder must verify.

---
## SPEC NL4-E3: the domestic-demand proxy `AU_YHAT_DOM` → `AU_YHAT_NM` at launch expenditure shares (R114)

**The ruling is already on the register.** R101(d) (§1.-620:513) reads: "The domestic-demand proxy `AU_YHAT_DOM`: treated as accounting, with launch shares." R114 restates it and is not new. It is taken PROVISIONAL, under the delegation.

### §0 The object

**Current form** [S] (supply.mod:1335-1353; joint :3067-3071)
- `AU_YHAT_DOM = Σ_j w_j·(dlog X_j − AU_G_QNM/100) + Δ(IV_GAP + IV_AG + IV_M)`, where:
  - the C leg is `AU_DLN_C` (rent-inclusive, joint :2177);
  - G enters at `(1−au_w_nm_g)·au_w_gc`;
  - M enters with a minus sign.
- `AU_YHAT_NM = 0.3·AU_YHAT_NM(−1) + AU_YHAT_DOM − au_w_ib·au_w_ib_m·dlog(AU_IB_M) + AU_EPS_Q`.
- Weights (supply parameter-values.inc:96-110) [S]: c 0.55, ib 0.13, ih 0.06, gc 0.20, gi 0.04, x 0.25, m 0.23; w_nm_g 0.577098; the IB_M netting is 0.13·0.21 = 0.0273.

**Units.** Every term is FRACTION. The one bridge is `AU_G_QNM/100`, which stays visible. There are no percent terms.

**Base.** The object is a GAP with steady state 0. Every leg is de-drifted, except that the IB_M netting is not. That leaves a production-inherited BGP bias in YHAT_NM of −w·g/(1−0.3) [I].

**What is linear, and what the ruling asks for.** The fixed weights are production's sample shares. The inventory's launch shares are [S at bd5a45a, dbase]: C 0.514, IB 0.148, IH 0.053, G 0.229, IG 0.039, X 0.247, M 0.241. The first-order mis-weighting per leg is C −6.5 %, IB +13.8 %, IH −11.7 %, G +14.5 %, IG −2.5 %, X −1.2 %, M +4.8 %.
- Under R114 the form stays share-weighted growth. Only the **weights become launch-quarter REAL shares** D_j/AU_YER. This matches the twin's additive volume GDP(E) identity, whose exact contribution weights are D_j(−1)/YER(−1) [I, algebra].
- The IB_M netting becomes the launch IB_M/YER (one derived coefficient). This is needed for consistency: s_ib·dlog IB − s_ibm·dlog IB_M ≈ s_ibnm·dlog IB_NM only if both shares are measured on the same base [I].
- The market-slice factor (1−w_nm_g) is kept, because it is an IO/behavioural coefficient.
- This is a **coefficient change**, not an exactness swap. Under R105, `yhat_dom` and `yhat_nm` go PORT → **PARTIAL** (coverage_map_pin:223-224), so COVERAGE falls by 2 (§5).

**Readers** [S, grep of the joint]:
- 13 h-vector PV terms:
  - `pe_ocor/pe_i_gap/pe_pi_gap/pe_yh/pe_c_tau` (:2141-2153);
  - `pe_ibnm_o/pe_ibhat` (:2327/:2330);
  - `pe_ih_o/pe_ih_hat` (:2453/:2456);
  - `pe_n_o/pe_n_hat` (:2501/:2504);
  - `pe_pq_o/pe_pq_hat` (:2531/:2534).
- The three HAT companion laws: `AU_IB_NM_HAT` (:2348), `AU_IH_HAT` (:2468), `AU_PQ_HAT` (:2549).
- NOT read by: `AU_PV_U` (joint :2714 is the ECB-MC slack form; wages.mod:228's literal is overwritten), `AU_BS_YHAT_NM` (insulated; its history is ZERO, consumption.m:498-502), or `AU_N_HAT` (reads YHAT_NM_DEM under apply_live_n_target).

**The orchestrator's question: is the proxy a belief-companion state, and does E3 need a re-mint?**
- **Yes, it is a companion member.** `AU_YHAT_NM` is production's `b_yhat_nm` slot in every block's var_model:
  - belief_core_eqns.inc:39-40;
  - eqtags at business_inv.mod:192, dwelling.mod:295, employment.mod:179, prices.mod:788, consumption.mod:392;
  - coverage_map_pin:505 `b_yhat_nm | AU_YHAT_NM | MINT`.
- **Its LAW is production's ported belief VAR.** The values are bc_lambda_q 0.6769 etc. (belief_core_vals.inc:25-65, generated from model_object.json), and the HAT coefficients are ported too (business_inv.m:49, dwelling.m:56-57, prices.m:125-126, employment.m:68).
- **The h-vectors are minted by `pac.update.expectation` from the companion COEFFICIENTS** (business_inv.m:264-283: NLS on history, then the PORT overwrites the speeds, then the re-mint). The AU_YHAT_NM *history* enters only the native NLS comparators, which are overwritten, and the HAT histories, which run the ported law [S].
- **So E3 changes the VALUE fed to 13 unchanged h-literals.** It does not change the literals, which the pilot re-mints byte-identically [I; measured by C-PV].
  - The inventory's "h-literals were minted on the fixed-weight history, so this needs a re-mint" (inventory_supply…:221) is contradicted by that code path [I].
- **What E3 does NOT do:** re-estimate the belief law. Production fitted it on production's fixed-weight yhat_nm, so after E3 the twin's realised series and the ported belief law differ slightly in weighting. Re-fitting the law would **re-open the insulated belief VAR (a CLOSED item)**. It is not proposed and is outside any row; this is disclosure only.
- **The other guards are unaffected:**
  - Check B (check_belief_fidelity.py:141 maps AU_YHAT_NM→yhat_nm; it compares the h values);
  - Check F (check_frozen_states.py:126-139; AU_YHAT_NM stays endogenous);
  - Check J/MJ (check_minted_loadings.py:78; unit class 'f');
  - frozen_states_pin and minted_loadings_pin;
  - AU_PV_YH's literals (:2180; they read AU_BS_* only; C-T16b consumption.m:456-465).
- **No Tier-3-style obligation arises.** If C-PV shows any `h_pac_*` value moving, that premise is false: STOP and re-spec (§4-4).

**Re-derivers and history** [S]:
- build_dbase.m:1183-1205 (`YDOM`/`YNM` at `m5.w_*`, `m5.w_ib*m5.w_ib_m`) and :1252.
- The saves at :939/:1385 and the supply.m:1348 cherrypick keep the same names.
- business_inv.m:148, dwelling.m:93, prices.m:217, employment.m:114 build HAT histories from `dbase.AU_YHAT_NM`. They consume the new history by their own ported laws, so they need no edit.
- wages.m:54/200 (a list and a print).
- belief_core_dbase.m:67 (a dead branch).
- Check H evaluates `AU_YHAT_DOM`/`AU_YHAT_NM` (residual-free) against the joint parameters. This is the lockstep wall, and the stage owns these two rows.
- No builder anchors on this text:
  - build_joint_mce.m:360 and apply_live_n_target.m:83 anchor on `AU_YHAT_NM(-1)*au_n_hat_y` (the N target), which is untouched;
  - build_joint/_pf carry no anchor [S grep].
- Stale prose (F2 class, hand act): fiscal.m:1194 and fiscal.mod:479-480 say production and twin yhat_dom "share the coefficient"; mark them [superseded NL4-E3].

**OLS range.** No estimator in a LIVE block fits on AU_YHAT_NM after the port overwrite [I]. R101(c): nothing needs re-estimating, and C-PV proves it.

**Not changed:** `au_w_*` (still read by AU_Q_DIV_L, AU_Q_NM_DEM_L, the IV legs, the tilts and fiscal), `au_rho_ynm`, the de-drift, AU_EPS_Q, the belief core, YUP/NADD/MUP (R102) and production.

### §1 The edit list

Every anchor is asserted to occur once. There are no new variables, so no cherrypick edits.

**E0 (Tier 0, no model change).** New script `nl4_e3_t0.m` → `nl4_e3_t0.txt`, in the nl4_e1_t0.m idiom (CWD dd_twin/model, R0, arms read from lr_probe's addA).
- Inputs:
  - history (dbase_updated);
  - no-shock at T = 200 and 400;
  - the 15 LR arms and eps_tot_perm.
- Per path, compute YNM_A (production weights) and YNM_B (launch shares) from the same component paths. Print, per arm:
  - max|ΔYNM|;
  - max|YNM|;
  - ΔYNM at the launch quarter and at T;
  - the direct PAC-term move Σ_slot h·ΔYNM(−1) against max|Δ target|, for each of the 5 hosts.
- Controls (§3):
  - **K-HIST:** YNM_A from the paths reproduces the model's AU_YHAT_NM to 1e-12.
  - **K-ID:** with shares := production weights, ΔYNM ≡ 0 to 1e-15.
  - **NEG:** dropping the IB_M netting must break K-HIST.
- **Rule (fixed now):** CLOSE-LOW iff no-shock max|ΔYNM| < 1e-4 **and** on every arm max|ΔYNM| < 0.01·max|YNM|. Otherwise BUILD.
- It also prints ε for C-W3 (below) and the history max|ΔYNM| (this calibrates C-E3's arm L at 0.5×).

**E1 new helper `dd_twin/ydom_launch_shares.m`.** It goes in the dd_twin root, which is on the pilot path (NL5-D1 lesson).
- Signature: `s = ydom_launch_shares(L)`, where L has numeric column fields HH_COR, IB, IH, G, IG, X, M, IB_M, YER.
- Launch index: `k = find(all finite,1,'last')`. Assert that k equals `find(isfinite(L.IB_M),1,'last')`, the twin_baseline launch per §1.-628.
- Returns `s.c=HH_COR/YER`, `s.ibt=IB/YER`, `s.ih`, `s.gc=G/YER`, `s.gi`, `s.x`, `s.m`, `s.ibm=IB_M/YER` (all at k), and `s.k`.
- Asserts every share is in (0,1).

**E2 `supply.mod` parameter declarations.**
- Anchor (:340): `au_w_qn_ag au_ag_xag_c au_w_qn_m au_w_nm_g au_rho_ynm`
- Insert a NEW line after it: `au_ldsh_c au_ldsh_ibt au_ldsh_ih au_ldsh_gc au_ldsh_gi au_ldsh_x au_ldsh_m au_ldsh_ibm`
- Substring check: `ldsh_ib` is deliberately absent, so that `ibt`/`ibm` do not collide. The builder greps both ways against the live parameter list. supply.m calls no `dyn_ols` [S: only a comment at :201].

**E3 `supply.mod` placeholder values.**
- Anchor (:422): `au_rho_ynm = 0.3;`
- Insert a NEW line after it: `au_ldsh_c = 0.55; au_ldsh_ibt = 0.13; au_ldsh_ih = 0.06; au_ldsh_gc = 0.2; au_ldsh_gi = 0.04; au_ldsh_x = 0.25; au_ldsh_m = 0.23; au_ldsh_ibm = 0.0273;   // NL4-E3 placeholders; supply.m sets the DERIVED launch shares`
- C-E3 arm L makes a surviving placeholder visible.

**E4 `supply.mod` equation.** The anchor is lines :1336-1342 verbatim (`  AU_YHAT_DOM = au_w_c*(AU_DLN_C - AU_G_QNM/100)` … `              - au_w_m*(diff(log(AU_M)) - AU_G_QNM/100)`). It becomes:
```
  AU_YHAT_DOM = au_ldsh_c*(AU_DLN_C - AU_G_QNM/100)
              + au_ldsh_ibt*(diff(log(AU_IB)) - AU_G_QNM/100)
              + au_ldsh_ih*(diff(log(AU_IH)) - AU_G_QNM/100)
              + (1 - au_w_nm_g)*au_ldsh_gc*(diff(log(AU_G)) - AU_G_QNM/100)
              + au_ldsh_gi*(diff(log(AU_IG)) - AU_G_QNM/100)
              + au_ldsh_x*(diff(log(AU_X)) - AU_G_QNM/100)
              - au_ldsh_m*(diff(log(AU_M)) - AU_G_QNM/100)
```
The IV lines stay. Add a comment line: `// ROW NL4-E3 (R101(d)/R114): LAUNCH real expenditure shares (accounting); ydom_launch_shares.m`.

**E5 `supply.mod` netting.**
- Anchor (:1353): `             + (AU_YHAT_DOM - au_w_ib*au_w_ib_m*diff(log(AU_IB_M)) + AU_EPS_Q);`
- Becomes: `             + (AU_YHAT_DOM - au_ldsh_ibm*diff(log(AU_IB_M)) + AU_EPS_Q);`

**E6 `supply.m`.** Insert before the anchor (:652) `% ⭐⭐⭐ CONTROL 8b-C3 -- AU_Q_DIV_L MUST NOT HAVE SILENTLY BECOME AU_YHAT_DOM. Production's`:
- the call `e3 = ydom_launch_shares(struct('HH_COR',dbase.AU_HH_COR.data, …,'YER',dbase.AU_YER.data));`
- `set_param_value` for the 8 names, each asserted < 1e-15;
- print `dbase.dates(e3.k)` and Σ signed shares (the expected 0.857 [I] against production's 0.8846);
- a DERIVED report line per parameter, written AFTER the set (the Check V lesson, §1.-632);
- **C-E3 (whole series).** Rebuild YDOM/YNM from dbase series with `e3`, and with `pval('au_w_*')`:
  - (i) the NaN mask equals dbase's, and |law_B − dbase.AU_YHAT_NM| ≤ 1e-12 on every finite quarter;
  - (ii) **arm L:** max|law_A − law_B| ≥ 0.5 × T0's history max (a bar fixed from nl4_e3_t0.txt before the build);
  - (iii) K-ID: shares := production weights reproduces law_A to 1e-15.
  - Also print the line to supply_block_report.txt.

**E7 `build_dbase.m`.**
- Before :1183 (`IVS = zz(); IVG = zz(); …`), insert `e3 = ydom_launch_shares(struct('HH_COR',AU_HH_COR,…,'YER',AU_YER));`. The builder verifies [A] that the nine arrays exist in the workspace at that point.
- At :1196-1202 replace `m5.w_c`→`e3.c`, `m5.w_ib`→`e3.ibt`, `m5.w_ih`→`e3.ih`, `m5.w_gc`→`e3.gc`, `m5.w_gi`→`e3.gi`, `m5.w_x`→`e3.x`, `m5.w_m`→`e3.m`. Keep `(1 - d5.w_nm_g)` and the `m5.g_*` de-drift (the history seam).
- At :1204 replace `m5.w_ib*m5.w_ib_m` with `e3.ibm`.

**E8 evidence.** Before the pilot:
- snapshot every `simulation/estimation/*/parameter-values.inc` and block report into `evidence_E3/pre/`;
- run `nl_baseline_snap`;
- save the joint's `h_pac_*_var_AU_YHAT_NM_lag_1` values.

**Checked unchanged** [S]: build_joint/_pf/_mce; the cherrypick lists; wages.mod:228; AU_Q_DIV_L (supply.m:652-667 C3 still asserts that it is not written via AU_YHAT_DOM); every `au_w_*` reader.

### §2 Predictions

mod_sha1 changes. Every parameter-values.inc is byte-identical except supply.inc, which gains 8 lines.

| # | prediction | what else would produce it |
|---|---|---|
| P0 | T0: K-HIST/K-ID pass and NEG fires. **BUILD** [I]: the eps_g G leg is +14.5 %, so ratio ≫ 1 %. Launch |ΔYNM| ≤ 1e-3 [I] | a CLOSE-LOW is possible; the rule decides |
| P1 | Pilot ALL PASS by its log. C-E3 (i) passes, (ii) prints about the T0 history max, (iii) passes | arm L failing = the placeholders survived or the history stayed at production weights |
| P2 | C-PV: every `h_pac_*` and every LIVE block's inc byte-identical. The dormant employment block may move (the B1 precedent) → disclose | a hidden estimator on AU_YHAT_NM; an h move is a STOP |
| P3 | Check H owned rows AU_YHAT_DOM and AU_YHAT_NM CLEAN; every other row unchanged | a tail breach = history ≠ law (E4 vs E7 mismatch) |
| P4 | **HY-S (pre-mini): `HY NO-SHOCK REFERENCE … : true`** | a false = the §1.-648 class; STOP, no mini |
| P5 | 16-arm mini (15 LR + eps_tot_perm): 0 new unpinned FAIL/MOVING; walled dev@T moves ≤ 1e-4 (YHAT_NM is a growth gap) [I]. **Named risk:** `LR2/eps_ustar_A/HY/AU_KB_NM` +1.081 against an edge of 1.0887 (§1.-649); predicted |Δ| ≤ 0.003 [I, weak] | "0 new" is also the not-compiled failure; C-LIVE separates the two |
| P6 | No-shock, calibration held (`nl_snap_E3_vs_L159A`): GDP ≤ 0.02 %, u-gap ≤ 0.01 pp, rate ≤ 2 bp, terminal |ΔY_GAP| ≤ 2e-4. Signs are measured disclosures. Q1 |ΔYER| ≤ 0.005 % | GE amplification of the early-momentum reweighting (real growth 1.02 against 0.55 at Q1, §1.-635) |
| P7 | A2's closure finding is unreachable: no supply level changes [I] | — |

**D-lines at risk**
- **D3:** the known knife-edge lobe pairs:
  - R0 eps_g dwelling investment (+0.3015/−0.3014, §1.-626);
  - HY eps_s dwelling investment (±1.384, §1.-633);
  - MCE eps_c business investment (±0.704).
  - E3 rescales slot inputs by up to 14 %. Whether any is a D3 class cell is [A]; the builder lists them from the class table before the build.
- **D0:** the R96 family; none new predicted.
- **LR1/LR2:** EXACT (no level channel) [I].

**P4b.** `biphasic_legs.csv` belongs to the parity battery, retired at §1.-580 (D6). No T1 label is scored, so no fragile pair is pre-registered. Under the refined 3(b) an `INVERTED` label kills only if `t1b_sign_ok` changes 1 → 0.

**W3E-R pre-registration** (ρ̄ 0.99288; record L159A).
- Direct bound [I]: ε ≤ (slot share of |h|) × (max leg reweight 0.145), and |Δρ| ≤ (1/50)·ln((1+ε)/(1−ε)). The slot shares are from coverage_map_pin:224.

| host | slot | ε bound | Δρ bound | margin |
|---|---|---|---|---|
| HH_COR | 8.94 % | 1.30 % | ≤ 5.2e-4 | **0.0009** |
| IB_NM | 10.71 % | 1.55 % | ≤ 6.2e-4 | 0.0109 |
| N_MKT | 14.92 % | 2.2 % | ≤ 8.7e-4 | 0.0090 |
| IH | 24.95 % | 3.6 % | ≤ 1.45e-3 | 0.0071 |
| PQ_NM | 26.34 % | 3.8 % | ≤ 1.53e-3 | 0.0066 |
| IB_M | — | — | DUST, unchanged | K5: its target reads only PCOM_L/ELS_L |

- A share of |h| is not a share of δg, so **C-W3 measures ε** (growth over growth, Amendment-1 definition). If the measured ε > 1.3 % on HH_COR, there is no prediction and the gate decides.

**Coverage.** yhat_dom and yhat_nm go PORT → PARTIAL (R105), COVERAGE 154 → 152. This is the principal's re-pin script (the NL5 precedent).

### §3 Controls (each can be seen to fail)
1. **K-HIST / K-ID / NEG** (T0).
2. **C-E3** (i)-(iii), whole series (E6). Arm L fires on the placeholders.
3. **Check H PASS**, with `--negative` still firing.
4. **C-PV:** a diff against `evidence_E3/pre`, with a perturbed-file negative. Any `h_pac_*` move is a STOP.
5. **C-LIVE:** on the joint `[name='AU_YHAT_DOM']` line, `au_ldsh_c` appears once and `au_w_c` 0 times (1 today). On the `[name='AU_YHAT_NM']` line, `au_ldsh_ibm` appears once and `au_w_ib_m` 0 times (1 today).
6. **HY-S** (pre-mini, P4).
   - Run: `LR_REGIMES=HY LR_ARMS=eps_pop_bar_B` `run('dd_twin/probes/run_lr_probe.m')`; read the line from lr_probe.m:334 (pf_solve_ramp on build_joint_mce hybrid, :319-333).
   - Calibration: first on L159A, where it must read true. Its false branch was observed on the E1 build (§1.-648, `evidence_E1_reverted/` mini log).
   - If `LR_REGIMES` does not skip R0/MCE [A], run the one-arm probe in full.
7. **C-Q1:** the P6 Q1 bounds.
8. **C-W3:** ε per window on the build's permanent-pcom PF paths. Disclosure only; the gate is the wall.

### §4 Kill clauses
1. PILOT ABORTED (by the log), HY-S false, a PF own-rate REFUSAL on any host, or Check H FAIL on AU_YHAT_DOM/AU_YHAT_NM → STOP (fix the construction).
2. Mini: a new unpinned LR FAIL/MOVING, or an arm NOT SOLVED/ABSENT → REVERT. Check Z growing unadjudicated also falls here.
3. NL4 phase battery: any of the following → REVERT:
   - a new D0 outside R96/R99;
   - a lost D3 sign;
   - any D5 wall (W3E-R FAIL or VOID);
   - a D2′ implausible cell;
   - LR1/LR2 not exact.

   The R8 block holds 0 members (emptied by §1.-323, standing per §1.-324) and exempts nothing at this row; its instrument (the D6 parity battery) is retired (§1.-580). [Corrected 2026-09-27 per verifier (a) on E4b: earlier text said the block was "in force but inert" with "no register entry" emptying it, which misstated §1.-323/-324; no kill changes.]
   - **R8 (§1.-288):** "a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit."
   - **§1.-299 clause 3(b):** "from the next prereg, clause 3(b) reads `T1:INVERTED` as a kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class, pinned OPEN with both lobes' numbers."
4. Any §3 control fails → STOP. An `h_pac_*` move under C-PV is a STOP and a re-spec.
5. Check H breaks an identity this row does not own → fix the construction, never the pin.

Also: a T0 CLOSE-LOW is a protocol outcome, not a kill. Comparator bands are warnings.

### §5 Decisions
- **D1: the share concept.** Recommend **real** launch shares (the volume GDP(E) identity). The nominal `AU_SHE_*` shares are the alternative. R114's recorded text should name "real"; otherwise this needs a ruling.
- **D2: the IB_M netting at launch share, in this row.** Recommend yes (it is the consistency requirement).
- **D3: COVERAGE.** 154 → 152 under R105; the relabel script is the principal's act.
- **D4: the belief law.** It stays production's (closed). The weighting mismatch is disclosed. No re-mint, and none is proposed.
- **D5: sequencing.** Run the T0 now. Build only with HY-S as a pre-mini gate, because E1's HY failure is undiagnosed and E3 moves a history-fed launch state.

---
## SPEC NL4-E4: second-order path-independent objects (split, ranked, Tier-0 gated)

**Common T0.** A new script `nl4_e4_t0.m` → `nl4_e4_t0.txt`, in the nl4_e1_t0.m idiom (R0 ex post; history; no-shock T = 200/400; the 15 LR arms and eps_tot_perm). It gives one wedge block per sub-row.
- **Rule for every sub-row (fixed now):** CLOSE-LOW iff (a) no-shock max|W| < 1e-4 in the reader's units **and** (b) on every arm max|ΔW| < 0.01·max|Δ reader|. Otherwise BUILD, subject to its own §5 status.
- Each block carries three controls:
  - K-REP: the linear object recomputed from the paths equals the model's to 1e-12;
  - K-HOM: a common move gives a wedge of 0 to 1e-14;
  - NEG: a perturbed share must move W.
- **Blocked, not specified:** `AU_PI_M` 0.95/0.05 (joint :2777) is BLOCKED on an energy-import VOLUME series (imports.mod:241-245, the SCOPE row).

| rank | sub-row | object (current, joint line) | exact | live reach | expect |
|---|---|---|---|---|---|
| 1 | **E4a IAD** | `AU_IAD_L = Σ w_iad_j log D_j` (:2765; imports.mod:235-239) | `log(Σ μ_j D_j) + au_iad_lvl0` | AU_M SR `diff(AU_IAD_L)` and LR target at au_m_abs = 1 (:2759/:2762) → AU_YER | **BUILD** [I]: launch content shares differ at first order, as in E3 |
| 2 | E4b CPI | `AU_PI_AU = Σ w π_j` (:2699) → `AU_PQ` (:2627) → AU_PI_GAP → Taylor | Lowe level `log Σ w e^{p_j−p_j0}` | the policy rate | CLOSE-LOW [I]: level Jensen ≈ 0.07 % for a 15 % relative-price move, spread over quarters |
| 3 | E4c IV_L | `IV_GAP·exp(YSTAR_L) + BUF_M` (:3065) | `IV_STOCK·e^{YSTAR_L} − IV_STOCK(−1)·e^{YSTAR_L(−1)} + BUF_M` | AU_YER, ABS, TLS | CLOSE-LOW [I]: the gap×growth term ~1e-5 of GDP |
| 4 | E4d DSR | `AU_DSR_GAP` (:2936), no cross term | add (1−ρ)·d2y_ss·(e^{D2Y_GAP}−1)·(I_LH−anchor−PITAR_EFF); the unit class of D2Y_GAP is [A] | HH_COR (au_c_dsr −0.001 on ΔDSR) | CLOSE-LOW [I]: D2Y_GAP −0.8…+1.5 % on history |
| 5 | E4e spill | `au_wage_mspill` 0.007816 (:1721), fixed share_n_m (:2705) | κ_spill·N_M/N (time-varying) | AU_W (AU_PI_W_M is unread) | CLOSE-LOW [I]. If built it is PARTIAL (coefficient); it also sits on A2's K (reverted) |
| 6 | E4f RKB | (i) the rp_k leg additive in `AU_RKB_GAP` (:2369); (ii) `RKB/uc_ss` in `AU_Q_GAP` (:2345) | (i) the product `e^{RP_K/100}(r+uc)−uc`; (ii) `log(1+RKB/uc)` | IB_NM target/host, the HAT state | **needs a ruling** (§5): (i) is a var_model companion member (business_inv.mod:192) and the companion is linear [I]; (ii) alone creates two disagreeing user-cost objects (the A1 anti-pattern) |
| — | E4g X_RES_USE/XDD | :3023/:2756 | — | **none live**: X_RES_USE → AU_Q_NM_DEM_L (:3041) → TILTs → `_REP` sinks; XDD → X_RES_USE only [S]; A3 removed the Q_NMK reader (:3122) | **CLOSE-DEAD → NL7-F1** (retire); no T0 |
| — | E4h YHAT_NM_DEM share | `au_w_qn_nm·(…)` (:3188), 0.583 against a launch 0.540 | — | 16 readers ported/estimated on this scaling | **CLOSE-CONVENTION** (a units convention; changing it rescales ported coefficients); T0 prints the launch ratio only |
| — | E4i price-target composites and `AU_PI_C` (:2693) | behavioural pass-through ECM targets | — | — | **OUT OF SCOPE** (SCOPE "What counts": behavioural) |

So only E4a is expected to BUILD. E4b-e are expected to CLOSE-LOW by their T0 blocks. E4f waits on a ruling. E4g-i close without a T0 wedge.

### E4a (the one expected BUILD): `AU_IAD_L` as the exact import-content sum

**§0 The object.**
- **Primitives exist** [S]: imports.mod:146-154 `mu_iad_c/ib/ih/g/x/ig`, `om_iad_ibm` (production's io_bridge). `w_iad_j = μ_j·w_j^prod/N` (imports.mod:200-206; iad_weights.m:90-96), a geometric index at production's shares. Values are in joint :1760-1773.
- **Exact:** `log(Σ μ_j D_j)`. It is homogeneous, so a common move passes 1:1, LR1/LR2 are untouched [I] and the BGP de-drift `AU_G_IAD` holds (all components at g).
- **Units:** FRACTION log level; no bridge.
- **Launch:** `au_iad_lvl0` makes AU_IAD_L(k) equal to the geometric value at the E3 launch index (R101(e)).
- **Estimates (R101(c)):** `au_imp_tar_const` (imports.m dyn_ols) re-estimates in the pilot. The host speeds and gammas are ported/derived (imports.m:105-114).
  - Q1 move = `au_ecm_pac_m·Δconst`: the constant absorbs lvl0, so only the history wedge's OLS-mean matters. T0 computes Δconst = −mean_OLS(IAD_ex − IAD_geo) exactly.
  - If |ecm·Δconst| ≥ 1e-4, apply an RW1c launch rebase on the target (§5 D6).
- **Re-derivers** [S]:
  - build_dbase.m:893-896 (history) and **:1060 `dIADL` feeding the M5 demand fixed point (:1130-1131), which seeds AU_YHAT_NM_DEM's history** [A: the builder traces whether the final identities history, model.inc:23, inherits it];
  - imports.m:65-72 (CHECK B/C), :121-123 (g_iad_val seam), :206, :231, :291 (report);
  - pilot_gate.m WALL 10 (:515-539: res_AU_IAD_L to machine zero, the owned lockstep wall);
  - probes/bgp_probe.m:193 (hand-run; disclose).
  - `AU_IAD_E_L` (:2768) reaches only reporting (AU_IAD_E → Q_NM_DEM_L, D_IAD_E); it is left geometric and disclosed.
- **Coverage:** `ln_d_iad_ne | AU_IAD_L | PARTIAL` stays PARTIAL (no count move).

**§1 The edit list** (anchors asserted to occur once).
1. **`imports.mod` :236-239** (verbatim, from `  AU_IAD_L = w_iad_c*log(AU_HH_COR)` through `           + res_AU_IAD_L;`) becomes:
   `  AU_IAD_L = log(mu_iad_c*AU_HH_COR + mu_iad_ib*AU_IB_NM + om_iad_ibm*AU_IB_M + mu_iad_ih*AU_IH + mu_iad_g*AU_G + mu_iad_x*AU_X + mu_iad_ig*AU_IG) + au_iad_lvl0 + res_AU_IAD_L;   // ROW NL4-E4a`
   - Declare `au_iad_lvl0` on a NEW line after :122.
   - Placeholder: `au_iad_lvl0 = 0;` after :206.
   - Grep `au_iad_lvl0` both ways against the live list (imports.m calls dyn_ols).
2. **`imports.mod` :122 and :200-206.** Remove the 7 `w_iad_*` declarations and assignments, since they are now unread (Check X S2 would otherwise gain 7; the NL5-D3 precedent). `N_iad_tw` stays if it is read [A].
3. **New helper `dd_twin/iad_exact_level.m`:** `[x, c0] = iad_exact_level(L, k)` returns `log(Σ μ D)` using μ read from `iad_weights()`, which is extended to export `w.mu` (a one-line struct; its asserts are unchanged), plus `c0 = Σ w_j log D_j(k) − log(Σ μ D)(k)`.
4. **`build_dbase.m` :894-896** (the three `AU_IAD_L = iadw.c…` lines) become `[AU_IAD_L, iad_c0] = iad_exact_level(struct(...), e3.k); AU_IAD_L = AU_IAD_L + iad_c0;`. This comes after E3's E7 (e3.k); if E3 is not landed, use the helper's own k.
5. **`imports.m`:**
   - `set_param_value('au_iad_lvl0', c0)` from the same helper on dbase, asserted to 1e-15;
   - CHECK B/C rewritten on `iw` (weights sum to 1; the `.mod` μ equal `iw.mu` to 1e-15);
   - g_iad_val reads `iw.*`;
   - the report lines and a DERIVED line for `au_iad_lvl0`;
   - **C-IAD** (whole series): history = law to 1e-12, with an identical NaN mask; arm L: max|IAD_ex − IAD_geo| on history ≥ 0.5 × T0's max; K-HOM to 1e-14; launch equality to 1e-12.
6. **Evidence:** snapshot `evidence_E4a/pre/`; save the pre-row `AU_YHAT_NM_DEM` and `AU_Q_NM_DEM_L` histories.

**§2 Predictions.** mod_sha1 changes.

| # | prediction | what else would produce it |
|---|---|---|
| P0 | T0 BUILD; Δconst and Q1 ecm·Δconst printed | CLOSE-LOW is possible |
| P1 | Pilot ALL PASS, WALL 10 PASS, C-IAD pass | a WALL 10 failure = history ≠ law |
| P2 | C-PV: only imports.inc moves (au_imp_tar_const, lvl0, w_iad_* gone) | a hidden estimator |
| P3 | C-YNMD: pre/post `AU_YHAT_NM_DEM` history max|Δ| ≤ 1e-3; above that → STOP (the row leaked into the market gap's history) | — |
| P4 | HY-S true (**mandatory**: a log of a sum, the E1 class) | a false = the §1.-648 class |
| P5 | 16-arm mini: 0 new unpinned; LR1/LR2 exact (homogeneity) | a byte-identical mini = not compiled; C-LIVE separates the two (the token `log(mu_iad_c*AU_HH_COR` once on the `AU_IAD_L` line; `w_iad_c*log(` 0 times) |
| P6 | No-shock (hold): |ΔYER| ≤ 0.05 %, |ΔM| ≤ 0.3 %, u-gap ≤ 0.02 pp. Signs measured. A permanent composition level wedge is possible, so terminal gaps may open (disclosed) | GE; the PE prediction is T0's level wedge |

- W3E-R: no host target reads AU_IAD_L/AU_M [S], so the channel is GE only and **there is no bound**. The GE moves from D1/C1b reached 0.6–0.8e-3, and **HH_COR's margin is 0.0009: at risk**. The gate decides.
- D3: the same knife-edge list as E3.
- P4b: as E3 (parity retired; no T1 label).

**§3 Controls:** T0 K-REP/K-HOM/NEG; C-IAD; WALL 10; Check H (`--negative` fires); C-PV; C-YNMD; C-LIVE; HY-S (as E3 §3.6, with the same calibration); C-Q1.

**§4 Kill clauses:** as E3 §4 clauses 1-5, with "Check H/WALL 10 on AU_IAD_L" owned and C-YNMD added to clause 4. Clause 3 carries, verbatim:
- **R8 (§1.-288):** "a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit."
- **§1.-299 clause 3(b):** "from the next prereg, clause 3(b) reads `T1:INVERTED` as a kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class, pinned OPEN with both lobes' numbers."

The R8 block is in force but inert (D6 retired at §1.-580; no register entry empties it).

**E4b-e if their T0 says BUILD.** Each gets its own spec amendment before any build: its edit list, a C-LIVE token, a history lockstep and HY-S. E4b and E4c add exp/log, so HY-S is mandatory for them. Only the T0 blocks are specified now.

### §5 Decisions (E4)
- **D1: E4f RKB.** This **needs a ruling**. (i) cannot enter the linear companion. (ii) alone creates a second user-cost object. Recommend CLOSE with the T0 wedge disclosed.
- **D2: E4g.** Recommend routing to NL7-F1: retire XDD, X_RES_USE, X_AG_USE and the IAD_E_L reporting chain together with AU_Q_NM_DEM_L.
- **D3: E4h.** Recommend CLOSE-CONVENTION.
- **D4: E4i.** Recommend out of scope.
- **D5: removing the w_iad_* declarations (E4a).** Recommend removal. The alternative is a Check X S2 re-pin of +7, which is the principal's act.
- **D6: E4a launch rebase.** If |ecm·Δconst| ≥ 1e-4, apply the RW1c constant (R101(e)). Recommend yes.
- **D7: order.** E3 then E4a, each with its own mini, then the NL4 phase battery. Both are gated on HY-S until §1.-648's HY cause is diagnosed.

**Files:**
- /Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/supply.mod
- /Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/supply.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/data/build_dbase.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/imports.mod
- /Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/imports.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/iad_weights.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/gates/pilot_gate.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/probes/lr_probe.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/aux/coverage_map_pin.txt
- /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e1_t0.m (template)



---

## Amendments for NL4-E4b and NL4-E4e (append to `/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/nonlinear_scope_2026-09-26/specs/SPEC_NL4-E3_E4.md`)

I edited nothing and ran nothing. Three premises in the brief are wrong or sharper than stated, and they drive the recommendations:
- **The E4b BUILD comes from a unit-class bar.** "1e-4 in the reader's units" is 1e-6 in fraction terms when the reader is AU_PI_GAP (percent). Measured against the bar the fraction readers faced, E4b would be CLOSE-LOW.
- **About 98 % of the E4e wedge is a constant coefficient gap, not a linearisation.** Production's 0.02 sits against the twin's own ABS share 0.0152.
- **E4e cannot move COVERAGE.** `pi_w | AU_W` is already PARTIAL (coverage_map_pin.txt:165).

**Recommendation: build neither in the NL4 phase.** Both need rulings first, and both would share HH_COR's 0.00078 margin with E3 and E4a.

```
## Amendment 2 — rows E4b and E4e (T0 = BUILD, nl4_e4_t0.txt). Anchors avoid E3/E2a/E2d/E4a text. [S] read/measured, [I] inferred, [A] assumed.

### A2.0 What the T0 decided, read exactly
- E4b [S nl4_e4_t0.txt:44,142]: J_max 1.0105e-5 (fraction); growth wedge 100·ΔJ max 2.290e-4 %/q > bar 1e-4; max arm ratio 0.910 % (eps_tot_perm, <1 %). BUILD on (a) only.
  ⚠ The bar (nl4_e4_t0.m:233) is 1e-4 "in the reader's units". AU_PI_GAP is PERCENT, so the bar is 1e-6 in fraction — 100× tighter than the bar E4a/E4e met. In fraction the wedge is 2.29e-6, 44× under.
  This row's BUILD rests on the unit class alone [S :233, :298]. Restating the bar after the result is the principal's act → §5 D-b1.
- E4e [S :49,135,146]: no-shock 1.2909e-5 < 1e-4; arm eps_tot_perm 7.119 % > 1 %; BUILD on (b). N_M/N ∈ [0.015227, 0.015384].
  ⚠ Arithmetic [I]: κ·s̄ − 0.007816 = 0.3908·0.0153055 − 0.007816 = −1.835e-3, a CONSTANT coefficient gap. The time variation κ·(half-range 7.85e-5) = 3.1e-5 is 1.7 % of it.
  The no-shock wedge is therefore ~98 % a first-order coefficient change (−23.5 %), not a second-order object. The arm split is [A] (not measured).

### A2.1 E4b — the CPI aggregate as a Lowe level index
**§0 Object.** prices.mod:1692-1695 = joint :2699 [S]: `AU_PI_AU = Σ w_j π_j` (PERCENT, residual-free).
- Weights: au_cpi_w_food 0.17, _en 0.07, _rent 0.065 on (AU_PIBAR+AU_PI_Q_DW), core 0.695.
- Readers [S joint grep]: AU_CPI `diff(log(AU_PQ)) = AU_PI_AU/100 + res_AU_PQ_C` (:2627); AU_PI_AU_NONTRAD (:2609, reporting).
- AU_PQ is read by AU_PIBAR (:2225, lagged) and AU_PI_GAP (:2228). AU_PI_GAP is read by the Taylor rule (:2219), directly by **AU_HH_TARGET (:2168, au_c_tw_pi_live 0.01146 and via I_GAP −0.01146)**, by every pe_* h-literal (IB_NM :2327/2330, IH :2453/2456, N :2501/2504, PQ :2531/2534), and by S_GAP, IH_HAT, UC_TREND, DLN_PH, UC_H_GAP and PQ_HAT.
- Production :2295 is the same linear form. `pi_au | AU_PI_AU | PORT` (coverage_map_pin:161) [S].
**Exact form** (launch base k = the last history quarter, T0: 2025Q4):
- r_j = x_j − L, with x_j = p_j − p_j(k) and L = log Σ w e^{x}. The identity Σ w e^{r_j} ≡ 1 holds by construction.
- Law: AU_PI_AU/100 = log Σ w_j e^{r_j(−1)+π_j/100}; r_j = r_j(−1) + (π_j − AU_PI_AU)/100.
- Units: r_j are FRACTION; AU_PI_AU stays PERCENT. The bridges are the visible `100*log(...)` and `/100` on every rate inside exp/r laws.
- SS: if all π_j = π̄ then AU_PI_AU = π̄ exactly (algebra) [S]. First order: Σ w r_j ≡ 0, so the rate is identical to Σ w π_j at the base [S algebra]. J ≥ 0 (Jensen).
- Stationarity of r_j needs equal component SS rates. T0's J_max is identical at T=200 and T=400 [S], so they are equal on no-shock [I].
**Coverage (R105)** [I]: Production's fixed-weight rate sum is the first-order approximation of the headline Lowe CPI it is scored against (make_shock_csvs `cpi_inflation` = pi_au).
- At the launch base the shares are production's w exactly, so no coefficient changes → **PORT-EXACT, count unchanged**.
- Any other base changes the launch shares at first order → PARTIAL, −1. The label is the principal's pin act (§5 D-b4).
**Not changed:** AU_PQ data, res carry doctrine, h-vectors/belief layer (closed), Taylor coefficients. No parameter is added, so there is no dyn_ols substring risk. `AU_LOWE` occurs 0 times in dd_twin [S grep].

**§1 Edits** (each anchor asserted once; inserts on NEW lines):
1. prices.mod var list — after the whole-line `^AU_PI_AU_NONTRAD$` (:302) insert 4 lines: `AU_LOWE_R_FOOD` / `AU_LOWE_R_EN` / `AU_LOWE_R_RENT` / `AU_LOWE_R_CORE`. No `;` or brackets in any comment.
2. prices.mod:1693-1695, the 3 lines verbatim, from `  AU_PI_AU = au_cpi_w_food*AU_PI_AU_FOOD + au_cpi_w_en*AU_PI_AU_EN` to `...*AU_PI_AU_CORE;`. Replace with:
   `  AU_PI_AU = 100*log( au_cpi_w_food*exp(AU_LOWE_R_FOOD(-1) + AU_PI_AU_FOOD/100)`
   `                    + au_cpi_w_en*exp(AU_LOWE_R_EN(-1) + AU_PI_AU_EN/100)`
   `                    + au_cpi_w_rent*exp(AU_LOWE_R_RENT(-1) + (AU_PIBAR + AU_PI_Q_DW)/100)`
   `                    + (1 - au_cpi_w_food - au_cpi_w_en - au_cpi_w_rent)*exp(AU_LOWE_R_CORE(-1) + AU_PI_AU_CORE/100) );   // ROW NL4-E4b Lowe`
   Then 4 new tagged equations: `[name='AU_LOWE_R_FOOD']` `AU_LOWE_R_FOOD = AU_LOWE_R_FOOD(-1) + (AU_PI_AU_FOOD - AU_PI_AU)/100;`, and likewise _EN (AU_PI_AU_EN), _RENT ((AU_PIBAR + AU_PI_Q_DW - AU_PI_AU)/100) and _CORE (AU_PI_AU_CORE).
   Add one new comment line above :1686's block: `// [superseded] NL4-E4b 2026-09-27: the linear aggregate is now the Lowe level form below` (Check T).
3. prices.m:1634-1635 (`piau   = port_ag.au_cpi_w_food*pifd ...` two lines, verbatim) → the history BY THE LAW:
   - PJ = [pifd, pien, Bq+AU_PI_Q_DW, picore]; WJ = the four weights; k = last all-finite quarter; s0 = start of the contiguous all-finite block ending at k (assert contiguous).
   - X0 = −sum(PJ(s0:k,:))/100 (p_j=0 at s0−1, the T0's convention); R(s0−1,:) = X0 − log(WJ·e^{X0}).
   - For t = s0..k: piau(t) = 100·log(WJ·e^{R(t−1,:)+PJ(t,:)/100}); R(t,:) = R(t−1,:) + (PJ(t,:) − piau(t))/100.
   - R is NaN before s0−1. piau's finite mask is unchanged (s0..k). Write dbase.AU_LOWE_R_* from R.
4. prices.m:1794-1798 (AG-C3, `ag3 = piau - (port_ag...` through its assert, verbatim) → **C-E4b**, whole series:
   (i) max|R(k,:)| ≤ 1e-12 (base reached);
   (ii) max|WJ·e^{R} − 1| ≤ 1e-12 on every finite quarter;
   (iii) law re-evaluation ≤ 1e-12;
   (iv) K-HOM: +c on all four rates moves piau by exactly c, to 1e-12;
   (v) Jensen: J ≥ −1e-15;
   (vi) arm L: max|piau − Σ WJ·PJ| on history ≥ 1.145e-4 %/q (half T0's no-shock max; history is larger [I]). It fires on an unpatched build (0).
   :2564's report line → the C-E4b print.
5. prices.m cherrypick: new line before `     'AU_RER_PQ_GAP'}, false);` (:2867): `     'AU_LOWE_R_FOOD', 'AU_LOWE_R_EN', 'AU_LOWE_R_RENT', 'AU_LOWE_R_CORE', ...`. Same 4 names on a new line before `                'AU_XN_L', 'AU_CN_L', ...'AU_PI_AU_NONTRAD'};` (:2892, A-C7 guard).
6. New `research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e4b_controls.m`: C-LIVE, C-NS, C-CARRY, C-W3 (§3). Evidence snapshot `evidence_E4b/pre/` (all *.inc, joint, dbase).
History consequences [S prices.m:2764; twin_baseline:538]:
- res_AU_PQ_C = Δlog CPI − AU_PI_AU/100 moves by −ΔJ(t), and it is CARRIED (trailing-window mean). Near k, ΔJ → 0 [I]. C-CARRY prints the carried value's move.
- AU_PI_AU_NONTRAD is rebuilt from dbase.AU_PI_AU (R26-C2 holds). No estimator reads AU_PI_AU [I].
- Check H OWNS AU_PI_AU, AU_LOWE_R_×4 and AU_PI_AU_NONTRAD. The evaluator has exp/log (check_identity_histories.py:65).

**§2 Predictions.** mod_sha1 changes; every parameter-values.inc byte-identical (no params, nothing estimated) [I].
| # | prediction | what else would produce it |
|---|---|---|
| P0 | Pilot ALL PASS by its log; C-E4b (i)-(vi) pass; arm L prints its history max | arm L at 0 = history stayed linear |
| P1 | Check H PASS; the 6 owned rows clean; H3 unchanged (no NOEVAL) | a NOEVAL = R not written to dbase |
| P2 | C-HY true (MCE and HY references), pre-mini | false = the §1.-648 class → STOP |
| P3 | Mini: 0 new unpinned; LR1/LR2 exact (K-HOM); LR4 AU_PI_AU 1.00 wall exact (SS algebra) [I] | byte-identical mini = not compiled; C-LIVE separates |
| P4 | No-shock vs pre: max|ΔAU_PI_AU| ≤ 5e-4 %/q, policy rate ≤ 0.1 bp, GDP ≤ 0.002 %. Sign of 100ΔJ is a MEASURED disclosure (J≥0 fixes level, not growth) | GE feedback via PIBAR; the res_AU_PQ_C carry move |
| P5 | Arms: |ΔAU_PI_GAP| ≤ 1.5 % of each arm's own response (T0 0.91 % + GE) | — |
- W3E-R: all five non-dust hosts read AU_PI_GAP. HH_COR's reach is direct (:2168) and via the Taylor rate, so **E4b CAN move HH_COR's δg root**.
  - Direct bound [I], worst case (every bit of δg through PI_GAP, T0 max ratio): ε ≤ 0.91 % → |Δρ| ≤ (1/50)·ln(1.0091/0.9909) = **3.6e-4 on every host**.
  - Margins: HH_COR 0.00078 (post-E1); L159A: IB_NM 0.0109, IH 0.0069, N_MKT 0.0090, PQ_NM 0.0067; IB_M DUST (K5).
  - Only HH_COR is at risk. E3's bound alone is 7.8e-4, and E3 + E4b > margin. The late-window wedge decays at the component-ECM roots [A]; C-W3 measures ε.
- D3: CPI class cells move by ≤ 1 %. The builder lists CPI cells with lobe ratio ≥ 0.95 from the class table before the build [A].
- P4b: biphasic_legs.csv belongs to the retired parity battery (D6, §1.-580); no T1 label is scored, so no fragile pair is pre-registered. Under the refined 3(b), INVERTED kills only if t1b_sign_ok changes 1 → 0.

### A2.2 E4e — the mining wage-spill share, time-varying
**§0 Object.** wages.mod:248 = joint :2705 [S]: `+ au_wage_mspill*(diff(log(AU_IB_M)) - au_g_km/100 - AU_DLN_KM)`.
- au_wage_mspill = κ_spill·share_n_m = 0.3908·0.02 (wages.m:139), in FRACTION/q. There is no net bridge (production's *100 cancels the PERCENT LHS, wages.mod:56-58).
- The twin's own mining employment identity uses **au_share_n_m = 0.015201** (joint :1957, :3293 `AU_N_M = au_share_n_m*exp(AU_NSTAR_L+AU_NLEAF_M)`; ABS data, IG5-D, build_sector_layer.m:205) [S].
  The twin therefore carries two mining-employment shares, 0.02 and 0.0152 [S]: the A1 two-objects pattern [I].
**Exact form (E4e-T, the T0's object):** κ·(N_M/N)_t, written as `au_wage_mspill*AU_WSPILL_X*(bracket)` with `AU_WSPILL_X = (AU_N_M/AU_N)/au_wspill_sh0` and au_wspill_sh0 = share_n_m = 0.02. Then au_wage_mspill·X ≡ κ·N_M/N [S algebra].
- X is unit-free, so there is no bridge. Launch X ≈ 0.76, a **first-order −24 % cut in the spill coefficient** [I].
- The single-parameter variant E4e-N (au_wspill_sh0 = the launch data share) keeps X(k)=1 and carries only the time variation.
- Keeping au_wage_mspill READ avoids two principal's acts:
  - a Check X S2 re-pin;
  - a gate crash. pf_gates_twin.m:297 reads it in the REPORTED W3d4 row; with it removed, `v4(min(50,0))` → index 0 error [I].
**Coverage:** `pi_w | AU_W` is already PARTIAL (:165) → **no count move** under any variant [S]. The brief's "−1" does not apply. The note gains a third ground.
**Not changed:** κ, the bracket and its C5/C5b lockstep (C5b's regex still matches `au_wage_mspill*`), AU_N_M's law, the insulated belief VAR.
**Data regressor:** wages.m's ROW E1-w OLS (:318-332) reads the leg over rangeOLS. AU_N/AU_N_M end dates against rangeOLS are [A]; print both. Its adopt rule |t| ≥ 1.96 is a knife edge (C-TW).

**§1 Edits:**
1. wages.mod: after the whole-line `^AU_DLN_KM$` (:110) insert `AU_N_M`, `AU_N`, `AU_WSPILL_X`. After the whole-line `^au_g_km$` (:133) insert `au_wspill_sh0`. After `au_g_km      = 0.556;` (:153) insert `au_wspill_sh0 = 0.02;   // ROW NL4-E4e placeholder, OVERWRITTEN by wages.m`.
2. wages.mod:248 verbatim → `  + au_wage_mspill*AU_WSPILL_X*(diff(log(AU_IB_M)) - au_g_km/100 - AU_DLN_KM)   // ROW NL4-E4e`. After `  + res_AU_W;` (:249) insert: `  [name='AU_WSPILL_X']` / `  AU_WSPILL_X = (AU_N_M/AU_N)/au_wspill_sh0;`.
3. wages.m: after the line `    'au_wage_mspill',  kappa_spill * share_n_m);          % D2 — 1:1, NO net bridge (see below)` (:139) insert:
   - `set_param_value('au_wspill_sh0', share_n_m)`, asserted to 1e-15;
   - `dbase.AU_WSPILL_X` = (AU_N_M./AU_N)/au_wspill_sh0 over the whole finite range (a static identity of existing histories; NaN where an input is NaN);
   - assert both inputs exist in dbase.
4. wages.m:299 `d2_leg  = pval('au_wage_mspill') * d2_sd;` → sd of `mspill·X·bracket` on the joint finite mask. wages.m:322 (`       + pval('au_wage_mspill')*(log(dbase.AU_IB_M(rangeOLS).data) ...`) → the same term times `dbase.AU_WSPILL_X(rangeOLS).data`.
5. wages.m:497 `           {'AU_WAGE_PC', 'AU_RW_L', 'AU_WAGE_TARGET', 'AU_W_O', 'AU_PV_U'}, false);` → the same with `, 'AU_WSPILL_X'` appended.
6. Check both ways that `au_wspill_sh0` and every live parameter name are not substrings of each other (wages.m calls dyn_ols at :252/:256).
7. Evidence `evidence_E4e/pre/`; print the E1-w t before and after.
History: res_AU_W is CARRIED (twin_baseline:501); its history moves by −(X−1)·m·bracket, so C-CARRY prints the carried move. Check H OWNS AU_WSPILL_X.

**§2 Predictions** (E4e-T). mod_sha1 changes; C-PV: only wages.inc moves, +1 line (au_wspill_sh0); au_w_pac_L1 unchanged unless C-TW flips.
| # | prediction | what else |
|---|---|---|
| P0 | Pilot ALL PASS; Check H AU_WSPILL_X clean; C-TW: E1-w |t| stays < 1.96 (adoption unchanged) | a flip = a first-order wage-lag change → STOP, re-spec |
| P1 | C-HY true (MCE, HY) | false → STOP |
| P2 | Spill leg scaled by X≈0.76 at launch (algebra). eps_tot_perm wage growth in the build phase: sign MEASURED (T0 |Δ| 1.16e-5) | — |
| P3 | Mini: 0 new unpinned; LR1/LR2 exact (share invariant to common N scaling [I]; bracket SS 0 [S C5]) | not compiled; C-LIVE separates |
| P4 | No-shock: max|Δ dlog W| ≤ 5e-5 fraction/q incl. carry; GDP ≤ 0.005 %; u-gap ≤ 0.005 pp | carry move dominates [I] |
- W3E-R: E4e sits on the W3E scenario's own channel (a commodity-driven mining build: W → wage income → HH target; RW_L → PQ_NM).
  - Worst-case direct bound from the 7.12 % arm ratio: |Δρ| ≤ (1/50)·ln(1.0712/0.9288) = 2.85e-3 — **no useful bound on HH_COR** (margin 0.00078); the others clear. The gate decides.
  - Leg roots IB_M 0.9 (K5) and RW ~0.95 [A] suggest window-dust [I, weak, not a prediction].

### A2.3 §3 Controls (both rows; each can be seen to fail)
1. T0 K-REP/K-HOM (done). C-E4b (i)-(vi); the linear-form arm fires on an unpatched build.
2. Check H PASS with `--negative` firing; the owned rows are listed above.
3. **C-LIVE** (joint, order-independent; each negative arm is 1 today [S]):
   - E4b, `[name='AU_PI_AU']` line: `log(` 1, `exp(` 4, each `AU_LOWE_R_<j>(-1)` 1; `AU_PI_AU_FOOD*au_cpi_w_food` must be 0.
   - E4e, `[name='AU_WAGE_PC']` line: `AU_WSPILL_X` 1; `au_wage_mspill*(diff(` must be 0. `[name='AU_WSPILL_X']` line: `au_wspill_sh0` 1, `AU_N_M` 1.
4. **C-HY (mandatory, pre-mini):** `LR_REGIMES=MCE,HY LR_ARMS=eps_c`, `run('dd_twin/probes/run_lr_probe.m')`. Read lr_probe.m:244 and :334; both must end `: true`. Calibrate on the current tree first (must read true). Its false branch is on record (§1.-648).
5. C-PV (diff vs pre, with a perturbed-file negative); any h_pac_* move → STOP.
6. C-NS arm L on the no-shock R0 path: E4b max|AU_PI_AU − ΣWJ·π_j| ≥ 1.145e-4 %/q; E4e-T max|m(X−1)·bracket| ≥ 6.45e-6 (half of T0).
7. C-CARRY: carried res_AU_PQ_C / res_AU_W, before and after. C-TW (E4e). C-W3: ε per window, disclosure only.

### A2.4 §4 Kill clauses (as E3 §4, owned rows substituted)
1. PILOT ABORTED by the log, C-HY false, a PF own-rate REFUSAL on any host, or Check H FAIL on an owned row → STOP (fix the construction).
2. Mini: a new unpinned LR FAIL/MOVING or an arm NOT SOLVED/ABSENT → REVERT. Check Z growing unadjudicated falls here.
3. Own battery: a new D0 outside R96/R99; a lost D3 sign; any D5 wall (W3E-R FAIL/VOID); a D2′ implausible cell; LR1/LR2 not exact; (E4b) the LR4 AU_PI_AU wall → REVERT.
   The R8 block holds 0 members (emptied by §1.-323, standing per §1.-324) and exempts nothing at this row; its instrument (the D6 parity battery) is retired (§1.-580). [Corrected 2026-09-27 per verifier (a) on E4b: earlier text said the block was "in force but inert" with "no register entry" emptying it, which misstated §1.-323/-324; no kill changes.]
   - **R8 (§1.-288):** "a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit."
   - **§1.-299 clause 3(b):** "from the next prereg, clause 3(b) reads `T1:INVERTED` as a kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class, pinned OPEN with both lobes' numbers."
4. Any §3 control fails → STOP. An h_pac_* move, or (E4e) an E1-w adoption flip → STOP and re-spec.
5. Check H breaks an identity the row does not own → fix the construction, never the pin.
Comparator bands are warnings.

### A2.5 §5 Decisions
- **D-b1 (needs a ruling).** E4b's BUILD rests only on a percent-class bar that is 100× tighter than the others (CLAUDE.md's category-error class). Recommend the principal restate it in fraction units → E4b CLOSE-LOW, with the Jensen wedge disclosed. It is a bar change after the result, so the delegation cannot take it.
- **D-b2 / D-e4 (sequencing).** Recommend **DEFER both beyond the NL4 phase battery.** HH_COR's margin 0.00078 is already about the size of E3's own bound (7.8e-4), and E4a has no bound. Adding E4b's 3.6e-4 or E4e's unbounded channel makes a D5 kill unattributable. If built later: each goes after E3/E4a land and the margin is re-read, with its own mini and battery (the C1b precedent).
- **D-b3 (the base, a spec choice).** Launch base k with the whole-sample backcast by the law (§1 item 3). The literal "NaN before launch" alternative leaves 5 new Check H NOEVAL rows (H3 FAIL, a pin act) and a lockstep no history quarter can test. A sample-start base changes the launch shares at first order (PARTIAL; not what T0 measured).
- **D-b4.** Coverage: recommend PORT-EXACT (R105), no count move; the principal's relabel.
- **D-e1 (needs a ruling).** E4e-T is a −24 % recalibration of a ported production coefficient, which unifies the spill share with the twin's ABS share. Recommend CLOSE E4e as an NL row: "not a linearisation", the E2c/R115 precedent.
  - File the share unification as its own calibration row. It changes a PORT coefficient, so it needs a ruling (R117 candidate).
  - E4e-N (pure time variation) needs its own T0 wedge block before any build; its no-shock wedge is ≈1.7 % of T0's [I].
- **D-e2.** pf_gates_twin.m:297 (REPORTED W3d4 row) omits X after E4e. It does not crash; an optional label fix is the principal's (D0 instrument).
```

Files the amendment anchors on:
- /Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/prices.mod
- /Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/prices.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/wages.mod
- /Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/wages.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/gates/pf_gates_twin.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/parity/twin_baseline.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/aux/check_identity_histories.py
- /Users/davidstephan/Documents/AUSPAC/dd_twin/aux/coverage_map_pin.txt
- /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e4_t0.m
- /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e4_t0.txt
