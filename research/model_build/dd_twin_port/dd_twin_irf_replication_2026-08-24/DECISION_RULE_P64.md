# DECISION RULE P64 — STEP 8 under REORDER_RULE_R3 (§5 order): EXPORTS and IMPORTS RE-SPECIFIED as PRODUCTION'S growth-form ECMs (not PAC hosts)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: d1e7a1f3 | written: 2026-08-24, drafted while P61 ran; §0 finalised from P63's result BEFORE the P64 run -->

**PRE-REGISTERED BEFORE THE RUN.** Protocol `REORDER_RULE_R3.md` §2; R3 §5: production's trade
equations (`au_pac.mod:2967`, `:3016`, `:3036`) carry no forward expectation and no growth-neutrality
term — the P58 class — so the twin's PAC encodings are replaced by production's own ECMs.

## §0 BASELINE = THE P63 TREE — see `FINDINGS_P63.md` §1

## §1 THE OBJECT

### Exports (`:2961`–`:2967`), in the twin's variables (`AU_S_GAP`/`AU_YHAT_US` PERCENT → `/100`)

```
AU_X_O  = c + (1 − w_x_res − w_x_ag)·beta_x·AU_WDR_L + w_x_res·(AU_QNM_CYC + AU_QM_TREND) + w_x_ag·AU_WDR_L + gamma_x_w·AU_S_GAP
dlog X  = g_x/100 + b0_x·(AU_X_O(-1) − log X(-1)) + b1_x·(dlog X(-1) − g_x/100) + b2_x·AU_YHAT_US/100 + b3_x·AU_S_GAP/100
        + chi_xsup·w_x_res·eta_xm·diff(AU_QM_GAP) − chi_xdd·AU_XDD/(mn_xres_c·w_x) + res_AU_X
AU_QM_GAP = rho_qm·AU_QM_GAP(-1) + psi_qm·(AU_PCOM_L − AU_PCOM_BAR) + psi_qm_wd·AU_YHAT_US(-1)/100       [psi_qm = 0]
AU_XDD  = w_c·mn_iad_cnr·(dlog C − g_c/100) + w_ib·mn_iad_ib·(dlog AU_IB − g_ib/100) + w_ih·mn_iad_ih·(dlog IH − g_ih/100)
        + w_gc·mn_iad_g·(dlog G − g_g/100) + chi_xddx·mn_iad_xoth·w_x·(dlog X − g_x/100)
```

Every constant READ (`b0_x` 0.3749, `b1_x` 0.0979, `b2_x` 0.022, `b3_x` 0.1, `g_x` 0.75, `w_x_res`
0.5158, `w_x_ag` 0.1, `chi_xsup`/`eta_xm`/`chi_xdd`/`chi_xddx` 1, `mn_iad_*`, `w_*`, `rho_qm` 0.6352,
`psi_qm_wd` 0.1987). **Disclosed substitutions:** `ln_Q_ag` (farm capacity) → the world-demand
trend at the same weight (no farm block, PD-1 class); `gamma_x`'s price competitiveness → the twin's
existing `AU_S_GAP` proxy at `gamma_x/100` (unchanged convention); the IG, `k_dw_use`, `x_res_use`
and `x_ag` sub-terms of `xdd_absm` absent (no series). `AU_QM_TREND` = a deterministic `g_qm/100`
trend state, zero at launch (the levels constant absorbs it); `AU_IB = AU_IB_M + AU_IB_NM` declared
(the P53 unary-op-auxiliary trap). The `AU_X_O` OLS constant is the only estimated object.

### Imports (`:3008`–`:3016`; the 5 % energy sub-block folded — one series)

```
AU_M_O  = c + AU_IAD_L + chi_m_cyc_w·AU_Y_GAP + gamma_m_w·AU_S_GAP          [gamma_m_pne's relative price: the S_GAP proxy, unchanged]
dlog M  = g_m/100 + b0_m_ne·(AU_M_O(-1) − log M(-1)) + b1_m_ne·(dlog M(-1) − g_m/100) + (diff(AU_IAD_L) − g_iad) + res_AU_M
```

`b0_m_ne` 0.048, `b1_m_ne` 0.0804, `g_m` 0.75; `iad` = the import-content-weighted absorption growth
deviation = `diff(AU_IAD_L) − Σw_iad·g/100` (the twin's `AU_IAD_L` IS that weighted log absorption,
weights derived from `mu_iad·iad_w`). `au_m_abs` (the imposed unit elasticity) stays; the energy
block's `b0_m_e`/`b1_m_e` are not carried (5 %, no series — disclosed).

### Blast radius
`pe_eval_names` drops `pe_x_o`, `pe_x_s`, `AU_X_TARGET`, `pe_m_o`, `pe_m_s`, `pe_m_ygap`, `AU_M_TARGET`;
Check X S5 sees two `_O` targets with 0 expectation terms (SIMPLE — fine); `twin_baseline`'s host
residual list keeps `res_AU_X`/`res_AU_M`; `build_joint_mce` parses ≥ 8 hosts (7 remain after P58 and
this step — the assertion is LOWERED to ≥ 6 with the reason: three of production's ten "hosts" were
never PAC blocks); the PF exhibits that enumerate `PE_MCE_*` states read the model, not a list.

## §2 PREDICTIONS
- **P64-A** chain walls PASS; `EXPORTS BLOCK: PORTED`, `IMPORTS BLOCK: PORTED`; WALL 6 loses the
  `exports`/`imports` mint rows.
- **P64-B** PF PHASE-2 PASS (no number; two forward `PE` states fewer).
- **P64-C** Check Z: the `eps_tot_perm/exports_pct` DEFECT (resource exports +1.73 Q200 vs the twin's
  −0.03) is the `w_x_res·ln_QN_m` leg — **predicted to RETIRE** now the capacity state exists; the
  `eps_g/imports` DEFECT (production's import content excludes G — but `mu_iad_g` = 0.096 ≠ 0, so the
  content is NOT zero: the certified fall is the crowd-out, `AU_XDD`) — direction not predicted;
  `exports` 12 and `imports` 9 fall.
- **P64-D** dims: −2 `pac_expectation` endo, + `AU_QM_GAP`, `AU_QM_TREND`, `AU_XDD`, `AU_IB`; params
  −8 (h/GN/discount ×2) +≈16.

## §3 KILL CLAUSES (R3 §2): K1, K2, K4, K6.

## §4 AMENDMENT — written after pass 1 and BEFORE pass 2

Pass 1 (`p64_step/pass1/`): the CHAIN landed — `PILOT GATE: ALL PASS`, `EXPORTS BLOCK: PORTED`,
`IMPORTS BLOCK: PORTED`, PARITY 1 / PARITY 3 / CUTOVER unchanged, and the PF PHASE-2 **LIVE**
legs came in at **1.181e-15** (P63: 3.566e-14, an order and a half better). Four symptoms, none
of them the ported economics; each is a harness object the rename or the new contemporaneous
wiring moved out from under.

1. **THE INSTALL WAS PARTIAL — the P63 pass-1 class, met again.** Three harness sites read names
   P64 retired, and each ABORTED its stage: `shock_base_of.m:30` divides the `lr_AU_WDR_L`
   normalisation base by `pval('au_x_wdr')` (now `au_x_wdr_eff`) — this killed BOTH the shock
   battery and the equivalence battery; `phase_attribution.m:592–605` decomposes `AU_X_TARGET` /
   `AU_M_TARGET`, the composite targets P64 dissolved into the O-objects. Two further sites are
   broken but not in the step chain (`target_level_probe.m:40–41`, `trade_drift_probe.m:133`) and
   are fixed with them rather than left stale. **Restatements, all of them:** the `lr_AU_WDR_L`
   base still measures the instrument THROUGH the compiled export target (that is the point of it
   — never trust the innovation matrix), now netting the two other legs the O-object gained:
   `b = (ΔAU_X_O − au_w_x_res·ΔAU_QNM_CYC − gamma_x_w·ΔAU_S_GAP) / au_x_wdr_eff`
   (`AU_QM_TREND` is deterministic and cancels). `phase_attribution` keeps SHAPE 3 and points at
   `AU_X_O` / `AU_M_O`, whose structural legs ARE the decomposition production wrote.
2. **`AU_QM_TREND` MUST BE EXOGENOUS — the §1.-82/§1.-84 common-trend class.** Pass 1 declared it
   an ENDOGENOUS deterministic state (`AU_QM_TREND = AU_QM_TREND(-1) + au_g_qm/100`), so it grows
   at 0.75 %/q **regardless of the trend switch**. Under trend-ON that is consistent; under
   trend-OFF every other trend driver is held flat while this one keeps climbing, and the export
   target inherits a 0.5158 × 0.75 = 0.387 %/q drift with no counterpart. That is what broke the
   PF PHASE-2 **HISTORICAL** leg (relres 2.048e-03 against a 1e-10 wall) while the LIVE legs
   passed five orders inside it — the trend-OFF leg is a PINNED record (§1.-85 row 5) and §1.-107
   is explicit that such a leg must pin every option that later gains a default. Fixed at the
   source: `AU_QM_TREND` becomes an EXOGENOUS trend driver in `twin_baseline`'s `TRENDS` list
   beside `AU_WDR_L`, its drift DERIVED from its own history (`mean(diff(h))` = `g_qm/100`
   exactly, never typed), held flat under trend-OFF like every other. Production's structure is
   preserved — capacity still carries its own trend at `g_qm` — on the twin's trend-switch
   architecture.
3. **PARITY 2 T5b RESTATED — the T4/T6 class, tolerance untouched.** T5b solves the impact GDP
   identity exactly for one unknown, and its reference carried the mining, dwelling and
   consumption terms only. P64 puts **exports and imports into the identity contemporaneously**:
   the export ECM's `− au_x_xdd·AU_XDD` reads `diff(log(AU_IB))` and `diff(log(AU_HH_COR))` in the
   same quarter, and the import ECM's `diff(AU_IAD_L)` leg reads `log(AU_IB_M)`, `log(AU_HH_COR)`,
   `log(AU_X)` in the same quarter. Pass 1 measured simulated `0.00001792` against a reference
   `0.00002730` — the simulated value is **lower**, which is the direction the omitted terms
   imply (a mining jump raises `AU_XDD`, which crowds exports DOWN, and raises `AU_IAD_L`, which
   pulls imports UP; both subtract from GDP). The model is doing what production's equations say;
   the wall's reference is a vintage behind. Restated: `d_X` and `d_M` enter the identity read
   from the simulations as SOLVED OBJECTS — exactly as `d_ibm` and `dystar1` already are, keeping
   the one-unknown structure — so the wall continues to test the identity and the contemporaneous
   C/IH accelerators at the same **1e-9**. ⚠ **Stated narrowing:** T5b no longer tests the export
   and import wiring itself; that is `AU_XDD`/`AU_IAD_L`'s own object and Check Z's business.
4. ⛔ **THREE `shock_battery.m` ATTRIBUTION ENTRIES ARE NOW FALSE, AND ARE DELIBERATELY LEFT
   FROZEN.** That registry is "WRITTEN BEFORE THE FIRST RUN AND FROZEN BY KILL CLAUSE K6"
   (`shock_battery.m:100`), and **K6 is live under R3**. The entries — `*/exports_pct` ("the
   twin's `AU_X_O` carries world demand alone"), `*/imports_pct` ("`AU_M_O` reads absorption
   `AU_IAD_L` alone"), `eps_wdr/*` ("the twin has ONE world-demand channel") — all describe
   absences **this port has just paid**. Correcting them would make the battery STRICTER (the
   safe direction), but the registry's own rule is that a post-hoc edit is laundering, so they
   stay and this is recorded as a **NEW FINDING WITH A PROPOSED ATTRIBUTION**, which is what that
   rule prescribes. Withdrawing them is the principal's call — the §1.-142(4) posture on ledger
   C-3, unchanged. `equivalence_ledger.txt` (Check Z's RULED source) is untouched and unread by
   this amendment.

Pass 2 re-runs the whole step on this code. Predictions §2 stand as written; P64-C additionally
predicts the PF PHASE-2 HISTORICAL leg returns inside 1e-10 and PARITY 2 returns to `ALL WALLS
PASS`.

## §5 AMENDMENT — written after pass 2 and BEFORE pass 3

Pass 2 (`p64_step/pass2/`) landed three of §4's four items and **falsified the fourth's diagnosis**:
`PARITY 2: ALL WALLS PASS` (the T5b restatement), the shock and equivalence batteries both RAN,
`PHASE ATTRIBUTION: 25 of 25 LOCALISED / 0 MULTI-SOURCE / 0 OPEN` (P63: 20 of 25, 5 MULTI-SOURCE),
Check Z **`DEFECT 23 → 18`** with INSIDE 4 → 8 and NEAR 13 → 17, PF PHASE-2 LIVE **1.335e-15**,
dims 155/50/300. The PF battery still ABORTED, and the HISTORICAL leg went **2.048e-03 → Inf** —
*worse*, so §4(2)'s "`AU_QM_TREND` as an endogenous drift" was not the operative cause.

**MEASURED, not guessed a second time** (`p64_step/p64_hist_probe.m`, report beside it):

1. **§4(2)'s fix DID do what it claimed** — every trend driver is now exactly flat under
   trend-OFF, `AU_QM_TREND` included (0.000e+00). That change stands on its own merits (an
   endogenous deterministic drift that ignores the trend switch is the §1.-82/§1.-84 defect
   whether or not it was this symptom's cause) and is NOT reverted.
2. ⭑ **THE HISTORICAL SEED SOLVE PASSES: relres 3.882e-14, `ok = true`, 8 iterations, worst
   equation `AU_PQ_O` @Q200.** The trend-OFF model is solvable and well-conditioned at T = 200.
   The `Inf` is at the **2T = 400 terminal-condition fixed point**, reached from a single
   `pf_grow_continue` guess — so this is a SEED-QUALITY failure, not a model failure. (The LIVE
   leg is *worse*-conditioned by this metric — relres 9.794e-13, 201 iterations — and passes,
   because it is seeded by `pf_solve_ramp`.)
3. **The carrier is `AU_QNM_CYC`, and P64 did not build it — P63 did.** On the historical solve
   the export target `AU_X_O` swings **+4.149 → +5.628 → +4.255** log points across the horizon
   while every one of its other drivers is flat, so the movement is the capacity accumulator at
   `au_w_x_res` = 0.5158. P63's §5 measured that this chain PARKS — on the trend-ON BACKWARD
   model — and at P63 its only consumer was consumption's φ_fo slice at weight 0.0826. P64 gives
   it **6× that weight** in a target an ECM error-corrects to, and a constant-growth extrapolation
   over 200 further quarters is then too coarse a guess. This is R3's own pattern: each port
   exposes what the previous one's weight was hiding.

**THE FIX — the seed, not the wall.** The HISTORICAL leg gets the ramped seed the LIVE leg has
used since §1.-88, whose comment already records the general finding ("a single T → 2T
grow-continuation is too far", measured under trend-ON): `pf_solve_ramp(2T, aH, …)` replaces
`pf_solve_twin(T, aH, …)` + `pf_grow_continue`. ⚠ **No wall moves** — `RELWALL` stays 1e-10 and
every assertion stays where it is; only how the solver *reaches* the solution changes.
⚠ **§1.-107 applies and is honoured explicitly:** this leg reproduces a PINNED record, so
re-baselining it silently is the failure mode. `PESTARH` is therefore PRINTED before and after,
and if the ramped fixed point differs from the grow-continued one the pinned record has moved and
that is a FINDING for the principal, not a fix to keep.

**If the ramp does not close it, the step is KILLED at K1 and goes to the principal**, because
the only remaining moves — retiring or widening a pinned trend-OFF assertion, or dropping
production's explicit `g_x`/`g_m` drift constants — are respectively a wall change (R3 §2 forbids
it here) and a fidelity change (the §1.-136 ruling forbids it). Predictions §2 and §4 stand;
pass 3 re-runs the whole step.
