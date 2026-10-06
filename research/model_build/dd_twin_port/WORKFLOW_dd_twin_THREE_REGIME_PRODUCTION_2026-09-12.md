# WORKFLOW — dd-twin THREE-REGIME PRODUCTION MODEL (backward · hybrid · MCE), 2026-09-12

> ⚠ **SUPERSEDED FOR PHASES AND EXITS — 2026-09-16, register §1.-452.** The driver is now `research/model_build/programmes/dd_form_production_2026-09-16/DRIVER.md` (the dd-form production charter). This file's §3 — the three-regime architecture and the three bounding devices — remains authoritative for ARCHITECTURE. Its exit test (R58, D1–D5) is replaced by D0–D5 with D0 the long-run neutrality tier.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 3f741049191c | repo-head: adb82db6 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-12 -->
<!-- ledger: research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md, Phases 7-12 (Check O). SYNTHESIS §7 is SUPERSEDED for sequencing by this file (SYNTHESIS Addendum A4 names the new row ids). -->
<!-- entry point: research/sessions_archive/workflow_sep2.md now points here. This file is the ONE driver for the programme. -->

**THE GOAL (the principal, 2026-09-12).** A production-ready dd-form twin of AUSPAC that solves under
**backward** (VAR / ECB-MC form), **hybrid** (backward + model-consistent financial block, ECB-(RE)BASE's
reference setting) and **full MCE** expectations, whose impulse responses to the standard shock set sit
**inside the broad range spanned by the comparator models** (FR-BDF, ECB-BASE, ECB-(RE)BASE, ECB-MC,
MARTIN, DINGO, RSH, and production AUSPAC as one comparator among them).

**WHAT THIS FILE CHANGES.** One thing, and it is the thing that has been costing the programme its
time: the acceptance criterion. Since Phase 1 every landing has been scored against **production's
145 certified legs with a sign-flip kill** (clause 3) and two **count ratchets against production**
(clause 2). Under those clauses three ports that measured *sound* were reverted — 3.7 (§1.-396: the
NFA leg carries 50–63 % of the certified depreciation, right-signed, and reverts on an already-inverted
labour leg plus the ratchets), 3.8C (§1.-369: "a sound port that the ledger refuses"), 3.2b (§1.-394)
— and Phase 3 has been parked three times. The goal above is **class conformance**, not leg-by-leg
replication of production. Those are different objectives, and the second is unattainable by a model
whose upstream blocks legitimately differ from production's. §2 makes class conformance the criterion
and keeps every wall that tests correctness rather than resemblance.

---

## §0 WHY IT HAS BEEN SLOW — and why "we have the ECB-MC code" does not make it fast

Three causes, all measured in the register, none of them the toolchain.

1. **The wrong objective function.** The equivalence battery (`dd_twin/parity/equivalence_battery.m`)
   scores every leg on sign, phase and magnitude against `dynare/pins/CURRENT_IRF_PINS.txt`, and
   `STANDING_CLAUSES.md` clause 3 kills a stage on any sign flip away from that certificate. Production
   is itself a model with disclosed defects on exactly the legs that keep flipping (its 10y operator,
   its FX chain, its employment basing — SYNTHESIS §4, C §5 P1–P4). A port that fixes an upstream
   defect *must* flip some leg away from production. The clause set cannot tell that from a regression.
   Rows 3.1, 3.2, 3.2b, 3.7, 3.8C and 2.5 all died this way; every one was economically sound by its
   own evidence.
2. **Process weight.** Since 2026-09-02 the ledger has gained ~110 rows and the register ~130 entries
   (§1.-275 → §1.-403); about a third are rulings about rulings (DR1–DR6, PP1–PP2, R1–R42). A battery
   costs ~12 minutes; the prose around one has been costing hours. §6 cuts that back to what the
   evidence discipline actually needs.
3. **The ECB-MC "code" is a printed equation listing** (`references/ecb-mc.pdf` Appendix E, one country
   block, no repository; `research/comparators/ecbmc_code_comparison_2026-08-13/`). The twin *already runs on the real
   ECB toolchain* — dseries bridge, `dyn_ols` / `pac.estimate.nls` blocks, `cherrypick` / `aggregate`,
   `calibrateresiduals` + `simul_backward_model`, and native `pac_model` mints. Nothing left to do is a
   syntax port. What remains is **specification** (a financial block and two forward regimes ECB-MC
   never published: ECB-MC ships zero forward leads, `reference_ecbmc_appendixE_no_leads`), and that is
   why the reference for the forward regimes is ECB-(RE)BASE (WP 2965) and FR-BDF §6, not ECB-MC.

What is *not* slow: the machinery. The PF solver is at the double-precision floor on every solve
(`pf_phase2_report.txt` LEG B 6.8e-16), the three-regime class table exists (`probes/class_table_probe.m`),
the hybrid generator exists (`build_joint_mce(struct('mode','hybrid'))`), the class-band table exists
(`parity/class_bands.txt`), and every reverted Phase-3 port has its `apply_<row>.py` and snapshot on disk
(`research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_3_1.py`, `apply_3_2b.py`, `apply_3_3_rlong.py`, `apply_3_7.py`).
Phases 8–10 below are mostly re-landing measured work under the right criterion.

---

## §1 DEFINITION OF DONE — one machine-checked scoreboard, `dd_twin/aux/check_three_regime.py`

Built in Phase 7 (row 7.2). It reads the artefacts the battery already writes and prints one
scoreboard per regime. **The programme is finished when all six read PASS on one battery.**

| # | criterion | reads | pass rule |
|---|---|---|---|
| **D1 solves** | R0, HY and MCE each solve the full shock set (§1.1) | `pf_*_report.txt`, `hyb_*_report.txt`, `class_table_report.txt` | every solve `relres < 1e-10`; no `pf_termpe` REFUSAL; PESTAR fixed point converged; no `ABSENT (… REFUSED)` cell |
| **D2 class conformance** | every banded (shock, leg) cell in every regime | `class_table_report.txt` vs `class_bands.txt` v2 | **≥ 80 % of banded cells INSIDE per regime**; **no cell beyond 2× the nearer band edge**; every OUTSIDE cell carries a CAUSE (row 5.2's column) |
| **D3 class sign** | sign against the *class consensus* (band table's SIGN column, Phase 7.1) | same | where the class agrees on sign, the twin agrees in every regime; where the class is SPLIT, reported only |
| **D4 regime ordering** | the ECB-(RE)BASE fan on `eps_i` | `pf_monetary_irf`, `hyb_monetary_irf`, `monetary_irf` | MCE GDP trough shallower than R0 (dampening, WP2965 Figs 1–3); HY between or within 10 % of either; forward regimes anticipate a dated shock (E3a/E3c walls); 10y and FX impact under HY/MCE decline with the announcement horizon k |
| **D5 correctness walls (unchanged)** | solver, identities, sign/phase of FX, BGP, zero-loaded | the existing gate tokens | `fx_ok`, `fx_phase` ratchets, Check H, Check J-analogue (MJ), BGP walls, PILOT gate, PF gates W1/W2/W3a-c all PASS; W3e PASS or its cause fixed by a Phase-11 row |
| **D6 disclosure** | production parity and the paper | `equivalence_report.txt`, Check U/T registry | equivalence battery prints (TOTALGAP/INSIDE/median as **disclosure ratchets**, R41's form); the RDP's twin chapter quotes the three-regime table through Check U; no number typed |

### §1.1 The standard shock set (12 arms; the ten certified plus two class shocks)

`eps_i` (100 bp, 1q) · `eps_g` (G +1 % of GDP) · `eps_c` · `eps_s` (10 % appreciation) · `eps_pibar_au`
(+1 pp target) · `eps_tot_perm` (+10 % permanent commodity) · `eps_wdr` (+1 % permanent) · `eps_ustar`
(−1 pp NAIRU, arms A/B) · `eps_pop_bar` (+1 % permanent) · `eps_ibar_us` (NULL port, stays NULL) ·
**`eps_tp`** (100 bp term premium — needs row 5.5's `+ tp` term) · **`eps_pQ_nm`** (1 pp cost push).
Normalisations are `shock_defs.m`'s, read from `shock_index.csv`, never typed.

### §1.2 What D2 is and is not

The 2026-08-18 ruling ("comparator bands are WARNINGS, not blockers") stands **per leg**: no coefficient
is ever moved to put one leg inside its band, and an estimate is never overridden by a band. D2 is a
**portfolio exit test** — how many cells sit inside once the specification is faithful. That is the only
way "IRFs in the broad range of comparator models" can be an acceptance criterion at all without becoming
a tuning target. ⚠ **This reading is the principal's to veto**; it is recorded in the register at Phase 7.3
with this paragraph as its ground.

---

## §2 THE ACCEPTANCE RESET (Phase 7.3) — what each standing clause becomes

| clause | today (`STANDING_CLAUSES.md`) | from Phase 7.3 | why |
|---|---|---|---|
| **1** solver / gate walls | REVERT on any PILOT, BGP, `fx_ok`, `fx_phase`, PF solvability, identity, `pf_termpe` refusal | **unchanged** | these test correctness, not resemblance |
| **2** Check Z / TOTALGAP / INSIDE count ratchets vs production | REVERT if the count grows | **DISCLOSURE ratchet** (R41's form: pinned, printed, adjudicated in the landing verdict, never a kill) | the counts are parity-to-production; the goal is not parity-to-production |
| **3** sign flip away from production's certificate | REVERT (with R8 and the §1.-299 refinement) | **3′: sign against the CLASS consensus.** Kill only where the class agrees on a sign and the twin loses it; SPLIT or unbanded legs report production's sign as a WARNING. `clause3_scan.py` gains the class column; the R8 block and the FRAGILE/lobe machinery are retired with it | this is the clause that reverted every sound port |
| **4** any control fails ⇒ STOP | unchanged | **unchanged** | |
| **5** Check H / residual-free identities | unchanged | **unchanged** | |
| **new 6** D2's 2× edge | — | a cell moving from inside to **beyond 2× the nearer band edge** on a stage is a kill; a cell moving OUTSIDE but within 2× is a disclosure with a CAUSE | the one economics wall, banded, portfolio-level, not tunable per leg |

Also retired at 7.3: the three-revert park rule for a phase (a phase parks only on a principal ruling),
the DR/PP "rulings about rulings" row class, and the per-dry-run register entry (§6).

---

## §3 THE THREE REGIMES — target architecture, with the ECB-(RE)BASE and FR-BDF anchors

ECB-(RE)BASE (WP 2965, Table 1) selects expectations per block across four settings; FR-BDF wp736 §6
publishes the same three-way comparison (VAR / hybrid / MCE). The twin adopts the same block map. The
three **bounding devices** that keep their `(I − βΦ)⁻¹` finite are constraints on every row below:
**(A)** trend pulled out of every PV sum — the PV operators act on stationary gaps only (the twin's
own-rate terminal condition, row 4b-M5, is this device applied to a boundary condition); **(B)** no
real-rate Euler channel in consumption (`alpha_c_r = 0` is load-bearing, CLAUDE.md); **(C)** the term
premium stays VAR-based and the foreign block exogenous, even under full MCE.

| object | R0 backward (ECB-MC form) | HY hybrid (WP2965 "backward + financial/UIP MCE", their reference) | MCE full | twin today |
|---|---|---|---|---|
| six PAC hosts (C, IB_M, IB_NM, IH, N, PQ_NM) | minted `h_pac_*` companions (bit-exact to production) | backward | forward m=1 recursion on Δtarget (`build_joint_mce`) | R0 ✅ · MCE ✅ · HY ✅ (mode 'hybrid') |
| 10-year rate | perceived-AR 40q average (`au_i10y_i0`) → **Phase 8.2: geometric PV over the belief core** (production's `pv_i`, row 3.1) | model-consistent 40q EH average of `AU_I_GAP(+h)` (Form A, `FIN`) | as HY | Form A built, `FIN_DEFAULT=false` (§1.-366); 3.1 REVERTED on clause 3 |
| UIP / exchange rate | belief-state PV (`AU_PV_I_UIP` on `AU_BS_*`, row 3.2b) + NFA/FEER leg (3.7) + rlong (3.3) | **one-period UIP jumper** on the policy differential, premium VAR, foreign exogenous (WP2965 Eq 10) | as HY | shortcut `−au_s_uip·AU_I10Y_GAP` is 100 % of Q1 FX (§1.-382); 3.2b/3.7/3.3 REVERTED |
| permanent income (consumption target) | belief-VAR literal `AU_PV_YH` on `AU_BS_*` (B2a ✅) | backward | forward recursion `EY = (1−β)Y + β·EY(+1)` (WP2965 Eq 16) | R0 ✅ · MCE ✗ (still the literal) |
| wage / price expectations | `AU_PV_U` literal (4a-B3 ✅), adaptive `PIBAR` at `omega_pibar = 0.30` | backward | forward analogue of `pv_u_gap` (4b-M6 re-scoped); anchor decision measured | MCE ✗ (4b-M6 REVERTED on the old own-rate refusal) |
| term premium, foreign block | VAR / exogenous | VAR / exogenous | VAR / exogenous (device C) | ✅ |
| terminal conditions (PF) | — | lead auxiliaries: **explicit pin** (Phase 7.5) | own-rate PE* per host (✅) + 7.5 | 7.5 owed |

Production's REGIME=2 corresponds to HY (its `pv_i` and `pv_i_uip` forward, `pv_r_lh_gap` inert, C §3.1);
production's REGIME=1 to MCE.

---

## §4 THE PHASES — ledger rows 7.x–12.x (`WORKFLOW_STATUS.md`)

Each row: one prereg (§6's short form), one `apply_<row>.py` where a `.mod` moves, **one battery**,
one register entry. Batteries are `zsh dd_twin/run_step.sh <TAG>` (~12–15 min including the PF half and
the class table). A row that runs no battery reports clause 1 and D1 **NOT MEASURED**.

### Phase 7 — reset the acceptance and pay the harness debts (no model change; 2 sessions)

| row | what | acceptance |
|---|---|---|
| **7.1** | `class_bands.txt` **v2**: bands for all 12 arms × the 16 scored legs where any comparator publishes one, a **SIGN column** (AGREE+/AGREE−/SPLIT/NA), and **regime-specific rows** where the class publishes a fan (WP2965 backward/hybrid/MCE on `eps_i`; FR-BDF wp736 §6 three regimes; production R0/R2/R1 pins). Every cell cites its source page. Reads `D_cross_model_irf_comparison.md` §2 plus the two PDFs; nothing typed from memory | the file parses; Check U registers it; a control row with a deliberately wrong sign is caught by 7.2 |
| **7.2** | `dd_twin/aux/check_three_regime.py` — the §1 scoreboard, MATLAB-free, run at the end of every battery and printed into the `.done` token. Ratchets: D2's INSIDE count per regime (no-shrink, disclosure), D3 (kill), D5 (kill) | self-test: a perturbed class table fails D2/D3 on cue; the live table prints the current counts |
| **7.3** | **the ruling**: `STANDING_CLAUSES.md` v2 per §2 (append-only, register entry with §1.2 as ground), `clause3_scan.py` reads the SIGN column, the R8 block / FRAGILE lobe machinery retired, Phase 3 **un-parked**, the three-revert rule retired | register entry; `check_stage.py` accepts the new clause sha |
| **7.4** | `class_table_probe.m` promoted into `run_step.sh` (it is the D2 instrument and today runs only by hand); its HY column must not read ABSENT (`eps_c` HY ramp death, row 5.6i's object, is fixed here or the arm is marked NOT MEASURED) | every battery writes `class_table_report.txt` |
| **7.5** | PF harness repairs from the 2026-09-12 review: (i) lead-auxiliary terminal pin made explicit in `pf_solve_twin.m` (`AU_I_GAP(T+1)` from a one-step fixed point on the solved `AU_I_GAP(T)`, or a stated 0 gap — measured on the HY Q200 hump, which today classifies TERMINAL-ARTEFACT); (ii) `pf_solve_fp.m` header aligned to the held-fixed PESTAR doctrine; (iii) `build_joint_mce.m` anchor-override comment restated to the live spread (0.108); (iv) `pf_own_rate.m` spread wall guarded at zero drift (a driftless trend half is a legitimate REAL host, not a refusal); (v) the native cross-check Leg B harness (377-vs-376 map) repaired and run once | PF gates and both exhibits byte-identical where the pin is a no-op; the HY hump moves off Q200 or is attributed |
| **7.6** | row 5.5: the `+ tp` term into `AU_I10Y_GAP` so `eps_tp` reaches the economy; `eps_pQ_nm` arm confirmed in `shock_defs.m` | 12 arms score |

### Phase 8 — the financial / FX block, re-landed under §2 (the largest class miss; 5 batteries)

Order is the NFA-first sequence R32 named, because the NFA/FEER leg is the only right-signed carrier
for the two permanent-supply RER legs (EXIT memo §2). Each row re-applies its surviving script to HEAD.

| row | what | from | class exit |
|---|---|---|---|
| **8.1** | NFA stock + FEER leg `alpha_s_nfa` (production's, not the closed `kappa_nfa`) | `apply_3_7.py`, `snap_3.7` | `eps_ustar` / `eps_pop_bar` RER class-signed; `eps_wdr` RER inside |
| **8.2** | 10y as a geometric PV over the belief core (`AU_PV_I`, κ₁₀ = 0.97), retiring the perceived-AR weights | `apply_3_1.py`, `snapshot_pre_3_1` | `eps_i` 10y inside 0.108..0.275 (AU band 0.20..0.40 reported) |
| **8.3** | `alpha_s_rlong · AU_RLONG_DIFF(-1)` | `apply_3_3_rlong.py` | RER phase on `eps_i` inside band; `fx_phase` holds |
| **8.4** | UIP on the insulated belief states (`AU_PV_I_UIP` reads `AU_BS_*`), `au_s_uip` ported onto `100·AU_PV_I_UIP`, the shortcut retired | `apply_3_2b.py`, `snap_3.2b`, `w32b_uip_probe.m` | `eps_i` RER inside −2.4..−0.4 (today −0.13, 19× below); `fx_q1_pos_pin` re-pinned under R25/R25a/R30 |
| **8.5** | `au_s_pi × S_BRIDGE` unit fact (T1) | `PREREG_1_3_AU_S_PI_BRIDGE.md` | no leg beyond 2× edge |

Stop rule: a row whose class exit is not met after one build and one adjudicated fix is **disclosed
OUTSIDE with cause** and the phase continues; it does not park.

> ⛔⛔ **AMENDED 2026-09-13 (register §1.-414, ledger row 11.9) — 8.1's CLASS EXIT AS WRITTEN CANNOT BE
> SCORED, AND THE SAME MAY BE TRUE OF 8.2–8.4.** This table was written on 2026-09-12; `class_bands.txt`
> **v2 was built later the same day** (row 7.1) and found the class publishes nothing on the cells named
> here. **There is no `eps_ustar` band row, no `eps_pop_bar` band row, and none of `eps_wdr`'s five banded
> legs is the RER** — all three cells print `(no band) … NA` in all three regimes. Row 8.1's payload is
> real and right-signed (`eps_ustarA/RER` R0 **+0.0596**, `eps_wdr/RER` R0 **+0.0204**) but enters
> **neither D2 nor D3**, so it is scored only against **production's certificate — the criterion §2 just
> replaced**. ⇒ the NFA-first ordering is a **production-parity** argument. **Check each row's class exit
> against `class_bands.txt` before spending a battery on it.** Whether Phase 8 keeps this order is filed
> for the principal at row 11.9; nothing here is decided by a row.

### Phase 9 — the hybrid regime of record (3 batteries)

| row | what | acceptance |
|---|---|---|
| **9.1** | `FIN_DEFAULT` decision retired: the HY build is `mode='hybrid', fin=true` **by construction** and `consumption_joint_hyb.mod` is the HY regime-of-record; the MCE-of-record keeps FIN per row 10.4's measurement; 7.5(i)'s terminal pin live | HY exhibit walls + D4's HY clause |
| **9.2** | the **one-period UIP jumper** under HY/MCE: `AU_S_GAP = AU_S_GAP(+1) − (AU_I_GAP − AU_I_US_GAP)·bridge + premium` (WP2965 Eq 10; premium VAR, foreign exogenous), written by `build_joint_mce` for modes 'hybrid'/'mce' only, R0 keeping 8.4's belief-state form. Terminal: `AU_S_GAP(T+1)` from its own PV fixed point (7.5's device) | E3: 10y and FX impact decline with k; `fx_ok` HY; RER inside band |
| **9.3** | HY class table on 12 arms; D2/D3 for HY; the HY `fx_phase`/`fx_q1` pins re-pinned once under the new clauses | scoreboard HY ≥ 80 % |

### Phase 10 — full MCE (4 batteries)

| row | what | acceptance |
|---|---|---|
| **10.1** | permanent income forward under 'mce': `AU_PV_YH` replaced by the recursion `EY = (1−β)·Y + β·EY(+1)` on the consumption target's income object (β READ from the belief core's discount, never typed); terminal from the own-rate device | D4 dampening: MCE consumption/GDP trough ≤ R0's (WP2965's "most significant difference") |
| **10.2** | wage/price expectations forward under 'mce': the `AU_PV_U` forward analogue (4b-M6 re-scoped; its old kill was an own-rate refusal the 4b-M5 classifier already retired) and the anchor: `omega_pibar` measured at 0.30 and 0 under MCE, the ECB-(RE)BASE choice (adaptive EHIC retained) taken unless the 0.30 path fails D1 | `pf_termpe` classifies all hosts; inflation bounded (nominal gate walls) |
| **10.3** | growth neutrality under MCE, decided by measurement: keep deletion (4b-M4: GN a minority addend, AR-lag larger) vs restore ECB-MC's multiplicative correction on the PE term. One probe, both arms, choose on D2 + terminal spread | the chosen arm recorded with both numbers |
| **10.4** | MCE class table, the W3 permanent-shock gates (W3e's `AU_PQ_NM` non-reversion attributed to the wage law — feeds 11.2), FIN inside the MCE-of-record | scoreboard MCE ≥ 80 %; D4 PASS |

### Phase 11 — the remaining OUTSIDE clusters by block (4–6 batteries)

Rows are opened **from the class table's CAUSE column**, one per cluster, only after Phases 8–10 have
moved what they move. Known today:

| row | cluster | what |
|---|---|---|
| **11.1** | labour: `eps_g`/`eps_tot_perm` unemployment, `eps_ustar`/`eps_pop_bar` AU_U_GAP (+1.026 vs cert +0.278) | production's employment architecture `log(AU_N) = AU_NSTAR_L + AU_N_LEVEL` (3.8C, `snap_3.8C`) re-landed under §2; its seven legs were right-signed |
| **11.2** | nominal non-neutrality: a permanent real shock permanently changes wage growth (`pf_gates_twin_report.txt` W3d4: `AU_RW_L` level term 0.92 persistent) | the wage law's real-wage ECM target made growth-neutral to a permanent ToT/commodity level shift; W3e PASS |
| **11.3** | consumption on `eps_s` (TWIN-OWN, −1.79 vs class −0.9..0.3) and the other OUTSIDE cells the table attributes TWIN-OWN | one row per cause, measured |

### Phase 12 — production readiness (2 batteries)

| row | what |
|---|---|
| **12.1** | the RDP twin chapter's **three-regime standard-shock table** (D-style, 12 arms × legs × R0/HY/MCE with bands), every number through Check U; the regime fan figure on `eps_i` |
| **12.2** | the forecasting mode: the backward twin's add-factored projection (`twin_baseline` `res_carry='hosts'`, ECB-MC's operational mode) documented and smoke-tested with one conditional path; PF baseline exhibits stay differenced (R9-P) |
| **12.3** | guard re-freeze (Check W sealed record versioned at this state), `PRODUCTION_READY_DECLARATION.md` v2 with the six D-lines as its checklist, cutover memo updated |
| **12.4** | Phase 6 estimation stays **RULED** (R-CUT-1/2/3): speeds are production's, AU rejections disclosed |

---

## §5 SEQUENCE, EFFORT, DEPENDENCIES

```
7.1 ─┬─ 7.2 ─ 7.3 ─ 7.4 ─ 7.6 ─────────────────┐
     └─ 7.5 ───────────────┐                    │
                           ▼                    ▼
                8.1 ─ 8.2 ─ 8.3 ─ 8.4 ─ 8.5 ─► 9.1 ─ 9.2 ─ 9.3 ─► 10.1 ─ 10.2 ─ 10.3 ─ 10.4
                                                                       │
                                                        11.1 / 11.2 / 11.3 (from the CAUSE column)
                                                                       ▼
                                                             12.1 ─ 12.2 ─ 12.3 (12.4 ruled)
```

| phase | batteries | sessions | what ends it |
|---|---|---|---|
| 7 | 2 | 2 | scoreboard prints on a green battery; clauses v2 in force |
| 8 | 5 | 2–3 | FX and 10y inside band on `eps_i`; permanent-supply RER class-signed |
| 9 | 3 | 1–2 | HY scoreboard ≥ 80 %; anticipation walls |
| 10 | 4 | 2 | MCE scoreboard ≥ 80 %; dampening ordering |
| 11 | 4–6 | 2–3 | no OUTSIDE cell beyond 2× edge; W3e PASS |
| 12 | 2 | 1 | six D-lines PASS on one battery |
| **total** | **~22** | **~10–13** | |

That is the honest estimate *if* Phase 7.3 holds. Under today's clauses the same rows cost three sessions
per revert loop and land nothing; that is the whole difference.

---

## §6 PROCESS — what stays, what is cut

**Stays (the evidence discipline; it is why the numbers can be trusted).** Prereg before any edit with
predictions in the instrument's units and a control that can be seen to fail; every `.mod` edit through
an `apply_<row>.py` with anchors asserted once; one battery per row; tokens read, never exit codes;
`dynare/` read-only; the human commits; closed items stay closed; every number in prose from an artefact.

**Cut.**
- The **DR / PP / KE row class** (rulings about rulings, pin-provenance census rows). A ruling is one
  register paragraph with its ground and its reversal path, taken by the principal or under the standing
  §5(4) delegation; it gets no ledger row and no battery.
- **One register entry per landing or revert**, ≤ 40 lines, with the scoreboard delta and the pin edits.
  Dry runs, aborted batteries and controls live in `research/model_build/dd_twin_port/lean/ROW_<id>.md`, not in the register.
- **Verifier reads only on LIVE `.mod` rows** (Phases 8–11), one read at adjudication; instrument rows
  (Phase 7, 12) get the orchestrator's V-gates only.
- **The equivalence battery keeps running** but its TOTALGAP/INSIDE/median are printed beside the
  scoreboard as disclosure, never adjudicated as a stop.
- Tiered roles as in `WORKFLOW_dd_twin_ECB_LADDER_TIERED.md` §2 (Opus spec/adjudication, Sonnet
  build/digest, Fable orchestrator/verifier) are unchanged; the stage pipeline drops V5/V6 for
  instrument rows.

---

## §7 WHAT NOT TO DO

1. **Do not tune a coefficient into a band.** D2 is a portfolio exit test (§1.2). A leg outside its band
   is a disclosure with a cause, or a specification row in Phase 11, never a retune.
2. **Do not re-estimate the ported speeds** (R-CUT-1/2/3, §1.-357) and do not re-open the closed items in
   CLAUDE.md (`theta_cost`, `lambda_hyst`, `kappa_nfa` — note 8.1 ports `alpha_s_nfa`, a different object —
   `beta_s_tot`, the m=1 recursion, the insulated belief VAR, `alpha_c_r = 0`).
3. **Do not attempt the native `pac_model` MCE in the joint** as the regime mechanism: blocked upstream on
   composite targets (2026-06-09 series; 4b-M7 certified the hand recursion as native-at-`ar=0`). Row
   7.5(v) runs it once as a cross-check only.
4. **Do not score against production leg by leg.** Production is a comparator row in `class_bands.txt` v2.
5. **Do not park a phase on a revert count.** A phase parks on a principal ruling only.
6. **Do not add a fourth driver.** `workflow_sep2.md` points here; rewrite this file at budget end.

---

## §8 THE PRINCIPAL'S DECISIONS IN THIS FILE (each reversible by a register entry)

| # | decision | where | ground |
|---|---|---|---|
| 1 | class conformance replaces production parity as the acceptance criterion (clauses 2′, 3′, 6) | §2, row 7.3 | the principal's stated goal, 2026-09-12; six sound ports reverted under the old criterion |
| 2 | D2's thresholds: ≥ 80 % INSIDE per regime, 2× edge kill | §1 | portfolio test, not per-leg tuning (§1.2); the 80 % is a first setting and is printed, never silent |
| 3 | HY = ECB-(RE)BASE's "backward + financial/UIP MCE"; MCE = HY + PAC + permanent income + wage/price forward; term premium and foreign block VAR/exogenous in all three | §3 | WP2965 Table 1 and its three bounding devices |
| 4 | `FIN_DEFAULT` retired as a switch: FIN is a property of the HY/MCE build, R0 never reads it | row 9.1 | supersedes 4b-M2 (§1.-366), which ruled on the old clause set |
| 5 | Phase 6 stays RULED; no re-estimation | row 12.4 | R-CUT, unchanged |
