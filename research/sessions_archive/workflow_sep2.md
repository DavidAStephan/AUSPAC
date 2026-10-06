# workflow_sep2.md — THE AUSPAC ENTRY POINT. **2026-09-05 (fourth session, tiered workflow `research/model_build/dd_twin_port/WORKFLOW_dd_twin_ECB_LADDER_TIERED.md`): ROWS 4a-B4b / 4a-B7 LANDED and ROW 1.8 CLOSED BY DISCLOSURE (§1.-317); RULINGS R3 / R7 / R9 / R11 / R12 ADOPTED PROVISIONAL (§1.-312..-316), then R10-P (§1.-319) and R13-P (§1.-320) ADOPTED; M1 and M2 MEASURED (§1.-318, and R13-P's own memo); the R10-P `fx_ok` WALL LANDED `L34W`; the JOINT PHASE-3 STAGE (rows 3.1+3.2+1.3) BUILT, MEASURED, AND REVERTED on clause 3 (`eps_g/exports_pct`, §1.-321), restored `L34R`; RULING CANDIDATE R14, MEASUREMENT ROW M3 (the exports/RER decomposition) and ROW 4a-B8 (the missing `fx_phase` ratchet) FILED, none blocking. Model state UNCHANGED since row 2.4c: `endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63`.**

<!-- repo-head: (the commit carrying this rewrite; previous 8b0c62c6 = §1.-305..-307), tree DIRTY at write time — the human commits | written: 2026-09-04 evening (rewritten after L32B, the closing pass of rows 0.7 / 4a-B1/B4/B5 (§1.-308/-309), row 4b-M4 RULED (§1.-310, probe runs 2–5 on the L32B model))
     twin: endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63
     REGIME=0 | COVERAGE 157/377 = 41.6 % | UNADJUDICATED 0 | register §1.-311
     ⚠ Check W FAILS BY DESIGN — the SEALED record, REFERRED UP. Not a defect to fix. -->

<!-- PRODUCTION model stamp (model_facts.py --stamp; its `repo-head` is the vintage of the
     EXPORTED MODEL OBJECT, not this file's head):
     model-sha1: 81152876c356c591092d579de017fe671ace2b20 | flags: REGIME=0 COMFX=0 OPS=0 -->

> ⭐⭐⭐ **2026-09-19 — THE DRIVER IS NOW `research/model_build/programmes/dd_form_production_2026-09-16/WORKFLOW_TO_DECLARATION_2026-09-19.md`** (register §1.-468, ruling R70: LR horizon T = 200; phases W0 · N2 · N1r · N3 · F · E · D to the declaration). Invoke in a NEW session: *"read and implement research/model_build/programmes/dd_form_production_2026-09-16/WORKFLOW_TO_DECLARATION_2026-09-19.md, starting at row W0.1"* — plain `claude` or `claude --agent ladder-orchestrator` (the §3 pipeline of `WORKFLOW_dd_twin_ECB_LADDER_TIERED.md` is unchanged; that file's V0 is the new workflow's §1 table). `DRIVER.md` (09-16) and the 09-12 driver below are superseded for phases and exits.

> ⭐⭐⭐ **2026-09-12 — THE DRIVER IS NOW `research/model_build/dd_twin_port/WORKFLOW_dd_twin_THREE_REGIME_PRODUCTION_2026-09-12.md`** (backward · hybrid · MCE, class-conformance acceptance, ledger Phases 7–12). Invoke: *"read and implement research/model_build/dd_twin_port/WORKFLOW_dd_twin_THREE_REGIME_PRODUCTION_2026-09-12.md"*. This file stays as the state record for the Phase 0–6 ladder and is not a second driver.

**Invoke in a NEW session:** *"read and implement research/sessions_archive/workflow_sep2.md"*

> ⭐ **2026-09-04 night — the ECB dd-form ladder now runs AUTONOMOUSLY:** launch `claude --agent ladder-orchestrator` with `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/NEXT_SESSION_PROMPT_AUTONOMOUS_PHASES_3_6.md` (re-entrant; Phases 3–6; provisional rulings under its §B; commits authorised by its §D.4). This file stays the state record (§1) and the rules (§5–§9).

> ⛔ **THIS IS THE ONE DRIVER.** `research/sessions_archive/next_session_2sept.md`, `research/sessions_archive/next_session.md` and
> `research/sessions_archive/NEW_SESSION_PROMPT.md` are **pointers to this file**. There is exactly one, because
> **two prose drivers is how a ruling silently disappears** (§1.-244). **Do not create a fourth;
> rewrite THIS file at the end of your budget**, and if you rename it, reduce the old name to a
> pointer **in the same commit**.

---

# §0 ORIENTATION — READ IF YOU ARE NEW TO THIS REPO

**AUSPAC** is an Australian replication of the **FR-BDF / ECB-MC** family of semi-structural
**polynomial adjustment cost (PAC)** macro models, multi-industry, with a belief/expectations
layer. **MATLAB R2026a + Dynare 7.0. There is no R here.** Full conventions: `CLAUDE.md`.

| | what it is | status |
|---|---|---|
| `dynare/` | **PRODUCTION.** The monolith `au_pac.mod`, three regimes, the RDP | ⛔ **READ-ONLY.** A finding *about* it is a finding; an edit is out of scope |
| `dd_twin/` | the **TWIN** — production ported into an ECB-familiar `dd`/perfect-foresight structure | the active programme |

**Where truth lives:** model state ⇒ the **compiled model** (`python3 dynare/aux/model_facts.py`);
measurements ⇒ **the artefact the claim cites**; rulings ⇒ **`research/open project issues.md`**.
⚠ **Staleness is this project's dominant failure mode.** Every trap in §8 is a variant of it.

---

# §1 WHERE THINGS STAND — VERIFY BEFORE YOU TOUCH ANYTHING

⭐ **CHECK THIS TABLE FIRST. It costs ten minutes and it IS the work.** On 2026-09-01 a driver
shipped with a false §2 that a ten-minute measurement refuted (§1.-258(5)); on 2026-09-02 the
driver's own §3.1 **inference** was refuted by one line of the repo's own source (§1.-264(1)).
**Both were caught by reading the artefact instead of the summary. Do that.**

| | value | re-verify with |
|---|---|---|
| head | the commit carrying this rewrite (after `83a92299`); if the tree is dirty at read time, the human commits first — this session's outcome: the JOINT PHASE-3 STAGE (3.1+3.2+3.3+1.3) BUILT/MEASURED/REVERTED on clause 3 as written (§1.-324, `L35B`→`L35R`); PHASE 3 IS PARKED on the three-consecutive-revert rule (L31B, L34A, L35B); R13-P EXECUTED §1.-323 and CONFIRMED (rlong 21.8 % twin vs 24.0 % production, falsifier did not fire); new row 3.6 and measurement M4 filed; R14/R16/R17 with the principal. | `git status && git log --oneline -3` |
| twin | `endo 373 (aux 66) \| exo 122 \| param 738 \| mod_sha1 737d70bf9331` — CHANGED at row 4a-B3 (L37C, §1.-331): `AU_PV_U` (production's full 14-term `pv_u_gap` wage-curve literal, 13 loadings live) minted, `au_w_slack` retired bit-preserved inside it, `au_pi_ss` deduped so param is unchanged. Was `endo 372 \| param 738 \| mod_sha1 6d584195df63` UNCHANGED since row 2.4c (§1.-302); rows 0.7/4a-B1/B4/B5/4a-B8/4c-H1/M4/P4B3/4b-M7 were instruments/probes/measurements (0 legs, no model change). ⛔ Row 3.1's `AU_PV_I` (endo 373 / param 736 / `0d4e0a83efe9`) stays REVERTED (§1.-306), restored at `L31R` — anything quoting 373/736 there is the reverted build, a DIFFERENT 373 from this row's. | `python3 dd_twin/aux/check_repoint_readiness.py` |
| coverage | **157/377 = 41.6 %** UNCHANGED, UNADJUDICATED 0, ABSENT 62, SUM 377; `coverage_pin` 157 / 0. `pv_i`/`pv_i_uip` stay SUBST — the JOINT stage measured them PORT-ready (§1.-321) but reverted, so `coverage_map_pin.txt`'s 159/0 move did NOT ship. | `python3 dd_twin/aux/check_coverage.py` |
| guards | **21 guards** (Check MF added at row 4a-B7, §1.-317). `X` now **PASS** (`S4:beta_ct` EXPECTED, R3-P §1.-312); `Z` FAIL **43** all pinned OPEN (UNCHANGED — the JOINT stage's revert restores the pin byte-for-byte); **`BR` FAIL BY DESIGN on T1** (backlog 317, still OPEN — T1 MEASURED-PAYABLE, NOT PAID at §1.-321); ⚠ **`W` FAIL — SEALED, REFERRED UP**; C, T, U, Q, H, MJ, MF, O, B, F, S, L, D, V, R, A, Y PASS at `L35R`. Check O now passes with rows 3.6/M4/R16/R17 added (§1.-324); PHASE 3 is PARKED. | `zsh dd_twin/aux/run_guard_sweep.sh` |
| battery | **`L38C`** = the battery of record — ladder row **4c-H3** (the HYBRID exhibit walled: eight sign legs true vs certified R1 AND R2 at their first run, `fx_ok` TRUE at the hybrid site, `FX_Q1_POS_PIN \| HY` WRITTEN, `FX_PHASE_PIN \| HY` DEFERRED under UNDECIDED) LANDED on it (§1.-333): twin state unchanged `endo 373 \| exo 122 \| param 738 \| mod_sha1 737d70bf9331`; `L38A`/`L38B` ABORTED in the new leg's OWN code on the backward-baseline/`Binit` compile ordering, untracked; 0 of 145 legs moved, Check Z 41 unchanged, Check H PASS; eleven controls printed, seven fired real negative controls. R19 (the HY `fx_phase` row's three options) FILED for the principal, not ruled. Closing pass **`L38D`** owed next. `L37C` (the prior record, ladder row **4a-B3**, production's full 14-term `pv_u_gap` wage-curve literal AS `AU_PV_U`, LANDED on it, §1.-331) stands behind it: `endo 372→373`, `mod_sha1 6d584195df63→737d70bf9331`; L37A/L37B ABORTED on the stage's own C-EQ/C-EQ2 wall, untracked; 132 of 145 legs moved, TOTALGAP 107→103, INSIDE 18→22 (4 entrants, 0 leavers, all toward the certificate); Check Z 43→44 (−2 S3 / +3 S7, net +1, per the adjudication's verifier-(b) ADDENDUM); every wall PASS. `L36A` (ladder row **4a-B8**, the `fx_phase` ratchet, an INSTRUMENT, LANDED on it, §1.-326) stands behind that, and `L35R` (§1.-324's restore of the reverted JOINT 3.1+3.2+3.3(+1.3) stage) behind that. PHASE 3 IS STILL PARKED — Phase 4's ladder continues, row 5.1 now UNBLOCKED. | `dd_twin/L38C.done` |
| PF | UNCHANGED. PHASE-0 and PHASE-2 **PASS**; `pf_e2_e3` ALL WALLS PASS. **THREE lines in every `<TAG>_pf.log`:** `AU_PQ_NM … own +1.5734e-02 -> OWN`; `AU_IH … gap-drift 0.173` (4b-M8: 99 % the `pnew` leg = R9's object, wall 5.8× away); `AU_IB_NM … gap-drift 0.020`. Row 4b-M4 (§1.-310): GN under PF is zero BY ABSENCE on the MCE clone (max\|ΔY\| = 0.000000e+00); restoring it makes the wedge ≥ 7.4 % WORSE — do not restore it. R9 OPEN, unmoved by M4 except one named unresolved quantity (the price host's in-vivo ×30.8 GN move). | `grep 'pf_termpe: AU_PQ_NM\|pf_termpe: AU_IH \|pf_termpe: AU_IB_NM' dd_twin/L32B_pf.log` |
| ratchets | **TOTALGAP 107, INSIDE 18** UNCHANGED at `L38C` (0 legs moved). FRAGILE pairs **PINNED informationally** (row 0.7, §1.-308): 2 **ACTIVE** (`eps_g/unemployment_{rate,gap}_pp`, ratio 0.977521, HELD) and 7 **DORMANT**. **NEW (row 4c-H3, §1.-333): `dd_twin/aux/fx_q1_pos_pin.txt` `HY`** — `HY \| -3.452700764920e-02 \| 1.594e-09 \| 3.735000e-05`, WRITTEN from the run's own measurement, first HY write on this pin (R0/PF rows byte-identical). `dd_twin/aux/fx_phase_pin.txt` `HY` **DEFERRED, still absent** — the pre-registered four-run terminal sweep returned classification UNDECIDED (§0's pre-declared fallback), `fx_phase_ok(HY)` forced true and disclosed; ratio 0.261725 PRINTED only; R19 filed for the principal (three options: TERMINAL-ARTEFACT at T=200, amend the rule, or ship unpinned). **(row 4a-B8, §1.-326): `dd_twin/aux/fx_phase_pin.txt`** (R0/PF rows, unrelated to the new HY row above) — `R0 \| 0.000000000000e+00 \| 2.000e-02 \| 9.294770e-01` and `PF \| 0.000000000000e+00 \| 2.000e-02 \| 9.294770e-01` (field 4 = production's REGIME=0 gate value as fixed context on both rows, no per-regime map claimed for PF). | `python3 dd_twin/aux/check_equivalence.py` |
| register | latest **§1.-342** (row 4c-H6 LANDED, L42A — R19(b′)'s second conjunct DISCHARGED: the middle column renamed to what it is, a STATIONARY OBJECT column added at a fixed quarter DERIVED from the longest run, and the object measured T-INVARIANT for the first time at +0.000811/+0.000789/+0.000789/+0.000792 % across the four runs; the HY ratchet HOLDS at its second run) — then **§1.-341** (row 4c-H5 LANDED, L41A — R19 option (b′) IMPLEMENTED: the §0 terminal rule amended in the live parity leg with the floor READ from the pin, classification TERMINAL-ARTEFACT, and `FX_PHASE_PIN | HY` WRITTEN by the run at 2.617245605436e-01 so the hybrid exhibit is no longer a wall short of R0/PF; PARTIAL on (b′)'s second half — the split is cut at the T−2 BOUNDARY, not by object, and the row's own P3 falsifier fired; 4c-H6 filed) — then **§1.-340** (row 3.8's LIVE port REFUSED AT SCOPE — R20(b)'s premise falsified: production's netting terms are one half of a cancelling pair, ported alone they move the leg AWAY, and production's retention is biphasic and shock-specific, not the 0.090006 constant three documents had quoted; `L40A` UNSPENT, R22 filed, §1.-336's mechanism claim SUPERSEDED with the measured paths standing) — then **§1.-337** (row 4c-H4 MEASURED, H4A — the §0 terminal rule conflates a decaying terminal excursion with a FIXED interior feature at Q135 (+0.000789 %, ratio 0.007421, identical at T = 250/400/600); the CURRENT rule reproduces UNDECIDED and the AMENDED rule returns TERMINAL-ARTEFACT invariantly over tol/2..2·tol with the floor READ from the pin; C-H8 given its first negative arm; R19 option (b) evidenced, new option (b′) recommended) — then **§1.-336** (row 3.8 MEASURED, 3.8A, two arms, no model change, no battery — the twin's Q1 defect is a MISSING TREND-NETTING measured at 11.110×: production nets the labour-supply trend to 0.090006 per unit of shift, the twin passes it whole, and that alone is 95.05 % of the `eps_pop_bar` Q1 gap; the Q6 reversal is EMPLOYMENT not participation; `AU_DPOP_BAR` is exactly 0 yet WIRED AND LIVE, which is R20's object; P8's arithmetic holds to 2dp once re-done, so repairing `AU_U_GAP` would RAISE the twin's wages early) — then **§1.-334** (row 4b-M6 BUILT CLEAN, MEASURED, REVERTED on clause 1 — `pf_termpe` REFUSED `AU_PQ_NM` on the SPREAD wall at spread 0.851 vs 0.30, the forward slack PV's 139-quarter anchor against a 400-quarter window; ARM Y killed the terminal-zero hypothesis and named the twin baseline's parked `AU_U_GAP` as the object; ARM W showed a decaying residual carry does not solve at all; R21 filed, four files reverted with printed hash-equality) — then **§1.-335** (row M6 MEASURED, M6A, no model change, no battery, `dynare/` untouched — OUTCOME U: the twin's PAC target is owned by the ULC LEVEL `AU_PQ_O`, `share_O(Q6)` = 92.50 % (`eps_ustar`) / 92.83 % (`eps_pop_bar`) RAW level, 71.5 % @Q4 rising to 107–109 % @Q8; the residual `0.01·AU_PQ_HAT` part is itself 94–99 % `AU_PIW_GAP` at Q4–Q6, and `dv(AU_PQ_O)` is 157 % wageIn against −57 % prodIn with an exactly-zero residual — the target is wage-driven twice over; `AU_U_GAP`'s own `AU_PQ_HAT` leg is 0.09 %, reaching prices as leg #1 of `AU_PV_U` (57.8 %/59.8 % @Q6) instead; FX through the wage curve is DEAD (`AU_S_GAP` term of `AU_PV_U` 0.0007 %/0.0013 %); P5 sizes the missing `/w_qn_nm` port difference at 0.17 % — no new row; 14/14 controls PASS, 7 identities under derived floors, Check Z printed at 41 (`L38D.done`), `M6A.done` NOT minted, hash START==END; P4 and P6 miss and are disclosed; NEXT: row 3.8 re-scoped to `AU_W`/`AU_PV_U` on the principal's ruling, 3.3b stays BLOCKED on R18); §1.-334 reserved (row 4b-M6, in flight); **§1.-333** (row 4c-H3 LANDED on `L38C`: the HYBRID exhibit is WALLED — eight sign legs true vs certified R1 AND R2 at their first run + employment falls + `fx_ok` TRUE at the hybrid site (Q1..Q12 all ≤0, pos quarters []); `FX_Q1_POS_PIN \| HY` WRITTEN from the run's own measurement −3.452700764920e-02 (tol 1.594e-09); `FX_PHASE_PIN \| HY` DEFERRED — the pre-registered four-run terminal sweep returned classification UNDECIDED because the boundary hump decays with T rather than tracking the last column (TERMINAL-1 does not admit it) and near-zero ratios make PHASE-2 degenerate; the FX phase question goes to the principal as **R19** (three options: TERMINAL-ARTEFACT at T=200, amend the rule as a new instrument row 4c-H4, or ship unpinned), not to a widened tolerance; Check MF S4 promoted (FAIL ⇒ exit 1); eleven controls printed, seven fired real negative controls; 0 of 145 legs moved, biphasic byte-identical, Check Z 41 unchanged, Check H PASS; twin state unchanged 373 \| 122 \| 738 \| 737d70bf9331; `L38A`/`L38B` aborted in the new leg's OWN code on the backward-baseline/`Binit` compile ordering, untracked; disclosed: the report's typed `Battery tag L38A` header removed, the `.done` token being the tag of record; NEXT: row 5.1 UNBLOCKED, closing pass `L38D`); **§1.-332** (row M5 MEASURED, M5A, no model change, no battery, `dynare/` untouched — OUTCOME A with P3 AMENDED: the twin's CPI fall on permanent supply shocks is owned at LEVEL 1 by the VA deflator (88 %/73 % @Q6, S/L) and at LEVEL 2 by the `AU_PQ_TARGET` leg (148–164 % of the VA fall), split between its ULC-level term `AU_PQ_O` and the belief-gap term `0.01*AU_PQ_HAT` — the split UNMEASURED per the verifier-(b) addendum, both candidates labour-side; the short-run ULC leg is a +51…+69 % OFFSET because `AU_U_GAP` has overshot to −0.31 by Q6 while wages RISE there, so §0 F(2)'s pre-data arithmetic is right on magnitude and WRONG ON SIGN; M4's recommendation is REFUTED — ARM CF1 installs production's `b_ECM_pc` leg and the trough gets DEEPER (Δ(AU_PI_C)@Q8 −1.491e-02/−1.421e-02, Q10–Q11 recovery erased, P7 falsified); CLAUSE 4 TRIPPED on ARM CF (six unprinted items) ⇒ CF DISCLOSED, NOT CERTIFIED, ARMs S/L carry eight PASSing controls and the letter; R8 block EMPTY, clause 3 INAPPLICABLE BY CONSTRUCTION, zero legs moved; NEXT: labour-side row 3.8 (renumbered off a colliding "5.1", verifier-(b) correction) before any prices row, then M6 (re-pointed: split `dv(AU_PQ_TARGET)` into `dv(AU_PQ_O)` vs `0.01*dv(AU_PQ_HAT)` first, then decompose HAT + the `AU_PV_U` FX leg); 3.3b stays BLOCKED on R18); **§1.-331** (row 4a-B3 LANDED on `L37C`: the twin's wage curve carries production's full 14-term `pv_u_gap` as `AU_PV_U`, `endo 372→373`, `mod_sha1 6d584195df63→737d70bf9331`, `au_w_slack` retired bit-preserved (C-EQ/C-EQ2 1e-14); C5's Φ/h scratch recompute — owed since PREREG_3_1, unprinted for three stages — PRINTED at `max\|diff\| 4.527e-13`, C5b at `0.000e+00`; 132 of 145 legs moved, TOTALGAP 107→103, INSIDE 18→22 with four entrants and zero leavers, all toward the certificate; one argmax sign flip (`eps_wdr/dwelling_investment_pct`) TOWARD the certificate, clause 3 NOT tripped; Check Z 43→44 ADJUDICATED (−2 S3 / +3 S7 net +1 per the verifier-(b) ADDENDUM), the `eps_c/cpi_inflation_yy_pp` knife-edge pinned OPEN and the `eps_s/policy_rate_{ann,qtr}_pp` FRAGILE pair re-pinned DORMANT→ACTIVE at 0.952047; PF price-host no-shock drift fell +1.5734e-02→+6.6452e-03 /q (typed class NOMINAL→REAL, the R9-P excess largely gone); twin RBA year-ended CPI leg deepened to −0.5143, now outside the comparator band, disclosed not tuned; Check Q/U/T FAILs are the expected post-LIVE re-pin/docs state, not walls; rb3a's "KILL at K0" is the stale-archive mode, not clause 1; R15 named for the principal; NEXT: closing battery `L37D`, 4b-M6 UNBLOCKED); **§1.-330** (row 4b-M7 (M7A) LANDED AS A CERTIFICATE ON RUN 4: prediction 1 MET 0.000e+00 both paths under gating control C-P (unit-pulse synthetic, peak date 40=t*, floor 3.236e-15) — the hand-rolled m=1 recursion is the native MCE form at `ar=0`, exactly; WEDGE 1.313e-02/1.312e-02, additive to 1.735e-18: S1 GN 0.54 %, S2 AR-in-α 11.5 %, S4 component decomposition 88 % (premise unasserted: `AU_IH_TARGET ≡ AU_IH_O + AU_IH_HAT`); `gOwn` 0.5560 vs 0.557 MET; leg B REFUSED (377 vs 376); C2's `1.0423` reclassified a spec error (Dynare's double flip vs the spec's single flip), re-posed as an instrument item; PINS: none move, `mod_sha1` unchanged, 0 of 145 legs, no battery; ticket P15 named, not fixed); **§1.-329** (row 4c-H1 LANDED, probe-only tag `L36P`: the twin has a HYBRID generator mode, `build_joint_mce(struct('mode','hybrid','fin',true))`; eight legs sign-correct vs R1 and R2, 10y +0.4437 pp ann = 1.7005× R2's +0.2609, `fx_ok` TRUE, `fx_phase` 0.338312 PRINTED ONLY; three run-1 instrument defects fixed in code before the run of record; no battery, no pin, no mint, `mod_sha1` unchanged; NEXT: 4c-H3 UNBLOCKED); **§1.-328** (row M4 MEASURED, OUTCOME A — the L35B RER flip on both permanent supply shocks is owned by the ported rlong leg through the twin's CPI bracket input, not by the absent FX NFA leg; recommends M5 → 3.3b, 3.7, R18 filed for the principal); **§1.-327** (probe P4B3 MEASURED — row 4a-B3's wage-curve omission is LIVE, not immaterial; the twin's `pv_u_gap` carries 1 of 14 loadings and the missing set is 80.7× the carried term at `eps_i`'s Q3 argmax; read-only, no model change; next: LIVE stage `L37A`); **§1.-326** (ladder row 4a-B8, the `fx_phase` ratchet, LANDED on `L36A`; instrument only, no new row id filed); **§1.-325** (rows 4d and 4a-B2 closed by docs); **§1.-324** (the JOINT 3.1+3.2+3.3+1.3 stage BUILT/MEASURED/REVERTED on clause 3, `L35B`→`L35R`; PHASE 3 PARKED on the three-revert rule; row 3.6 and M4 filed; R14/R16/R17 to the principal); **§1.-323** (the R8 block empties at row 3.3 by register entry, R13-P executed; STANDS on the revert); **§1.-322** (M3 measured); **§1.-321** (the earlier JOINT 3.1+3.2+1.3 stage REVERTED, `L34A`→`L34R`); **§1.-320** (R13-P ADOPTED: the R8 leg's certified channel is `alpha_s_rlong`, not `alpha_s_uip·pv_i_uip`; CONFIRMED at L35B, rlong 21.8 % twin vs 24.0 % production); **§1.-319** (R10-P ADOPTED: `fx_ok`'s Q1 leg relaxed AT Q1 ONLY, wall LANDED `L34W`). | `research/open project issues.md` |
| Phase 3 | PARKED; M4 MEASURED (OUTCOME A: rlong leg via the twin's CPI); M5 MEASURED (OUTCOME A, P3 amended: VA/AU_PQ_TARGET own the CPI fall, ULC offsets, the absent `b_ECM_pc` leg makes it WORSE — recommends row 3.8 (labour-side) before any prices row, then M6, with 3.3b/3.7 staying BLOCKED); M6 MEASURED (M6A, OUTCOME U: the ULC LEVEL `AU_PQ_O` owns `share_O(Q6)` 92.50 %/92.83 %, wage-driven twice over — recommends row 3.8 re-scope from `AU_U_GAP` to `AU_W`/`AU_PV_U` on the principal's ruling, with 3.3b/3.7 staying BLOCKED) | `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ADJUDICATION_M4_SGAP_LEGS_M4A.md`, `ADJUDICATION_M5_TWIN_CPI_M5A.md`, `ADJUDICATION_M6_TARGET_SPLIT_M6A.md` |
| rulings | queue for the principal: **R18** (M4's re-scope: may a faithful rlong port land on top of a known upstream prices defect, and the RER legs' "SIGN NOT LICENSED" why-note vs the L35B prereg's sign-LICENSED treatment); **R14** (clause 3's scoring, three halves — now the SECOND kill decided by clause 3 as written); **R16** (does a REVERT that removes the carrier re-open R8 membership? default requiring no ruling: stands, block stays empty); **R17** (the `FX_Q1_POS_PIN`'s first re-pin on a lagged-10y battery — inside R10-P's scope, blocks Q1 measurability on 3.1/3.2 only); **R7** (SYNTHESIS §7 as the driver's ladder, referred); **R9** (nominal side under PF); **R11** (row 0.7's ratchet waiver); **R12** (rewriting the sealed WALL 5b report line). | `research/open project issues.md` §8 |
| next | **PHASE 3 IS PARKED.** **4a-B3 LANDED** (§1.-331, `L37C`) — the closing battery **`L37D`** is owed next. **4b-M6** (`pv_u_gap_mce` analogue for the wage curve) is now **UNBLOCKED by §1.-331**. **4c-H3** (its own HYBRID pin rows, sign legs walled, C1 re-posed, S4-SKIP hazard made explicit; spec filed, build pending). **M5** (twin CPI on permanent supply shocks, prices-side measurement; spec filed, build in flight). Phase 4 rows already done: **4c-H1 LANDED** (§1.-329, probe-only `L36P`); **4a-B8 LANDED** (§1.-326, `L36A`); **4d** and **4a-B2 LANDED** (§1.-325, by docs/no-op); **4b-M7 LANDED** (§1.-330, certificate on run 4). **M4** (the `eps_ustar`/`eps_pop_bar` `AU_S_GAP` six-leg decomposition) MEASURED (§1.-328) and gates any Phase-3 re-land. | `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md` |

## 1.1 ⛔⛔ THE SENTENCES MOST LIKELY TO BE COPIED WRONG

- ⛔⭐⭐⭐ **THE JOINT PHASE-3 STAGE (3.1+3.2+1.3) WAS BUILT CLEAN, MEASURED, AND REVERTED (§1.-321, `L34A`→`L34R`).** The kill is `eps_g/exports_pct` — an argmax AWAY flip on a row-1.3 sign-licensed leg at lobe ratio 0.6645 (below the §1.-299 refinement's FRAGILE 0.95 threshold). The twin's exports block carries NO RER regressor error — both FX legs (`au_x_fx*AU_S_GAP/100`, `gamma_x_w*AU_S_GAP`) are sign-correct and three orders of magnitude below `au_x_xdd*AU_XDD`, the crowd-out term; under `eps_g` falling private demand [inferred] outvotes the correct FX leg 100:1. The structural candidate is `coverage_map_pin.txt:158`'s `ln_x_eq` SUBST: production's competitiveness term error-corrects to `s_bar`, the twin's stationary `AU_S_GAP` does not — **`s_bar` is row 3.3's object and is plausibly the exports fix too.** T10 and T1 are MEASURED-PAYABLE, NOT PAID (no model change survives). New row **M3** (the exports/RER decomposition, twin and production) and ruling candidate **R14** (three halves) filed; recommended next: ONE joint stage 3.1+3.2+3.3(+1.3), conditional on M3.
- ⚠⚠ **TRAP: `FX_Q1_POS_PIN`'s READER PARSES ONLY NON-`#` LINES.** A ratchet file with its live rows deleted and only `#`-commented history left reads as **BREACHED**, not as an empty/no-pin state — the reader must be told the difference between "no live pin yet" and "the pin failed" (§1.-321, ADDENDUM A3).
- ⚠⚠⚠ **TRAP: AN APPLY SCRIPT'S ANCHOR TALLY IS NOT EVIDENCE AN EDIT LANDED.** `apply_3_1_3_2_joint.py`'s idempotency guard (`if new in s: return s`) treated an EMPTY replacement (a deletion) as "already applied" and silently skipped it while still counting the anchor as matched — two LIVE parameter lines survived a diff that was supposed to delete them, and the anchor count said nothing was wrong. **Grep the anchors themselves after the apply; a tally is not a diff** (§1.-321, PREREG_3_1_3_2_JOINT.md ADDENDUM A2).

- ✅⭐⭐ **ROW 4c-H3 LANDED (`L38C`, §1.-333): the HYBRID exhibit is WALLED, `FX_Q1_POS_PIN \| HY` written, `FX_PHASE_PIN \| HY` DEFERRED (classification UNDECIDED — R19 filed for the principal, not ruled).** Driver lesson: *When a spec says "built from its construction" and cites line ranges, it has specified the CONTENT and not the ORDER — and here the order was the load-bearing part: two batteries died in the new leg's own code because the backward baseline must be built, and `Binit`/`Xall` taken, before the hybrid is compiled. A spec that transcribes an existing probe must name its sequence constraints explicitly, in words, beside the line numbers.*

- ✅⭐⭐ **ROW 4a-B3 LANDED (`L37C`, §1.-331): the twin's wage curve carries production's full 14-term `pv_u_gap` as `AU_PV_U`.** Driver lesson: *a guard that grades a pin's numbers (Check Q), a doc's numbers (Check U), or an archive's bytes (rb3a K0) fails BY CONSTRUCTION on any stage that moves the model — read such a FAIL as an unpaid refresh obligation, and only call it a wall if a kill clause names it.*

- ✅⭐⭐ **ROW 2.7 (T19) IS LANDED BY DISCLOSURE (§1.-307, probe run 6, ALL CONTROLS PASS; the twin state L31R = row 2.4c's model).** Cutting ONLY the housing content of `AU_PROD_TR`'s capital argument (all five reader sites, `AU_YSTAR_L`'s seven other readers and `AU_HD_GAP` left alive; the cut exact to 1e-11, calibrated against closed form to 0.3 %) changes the floor-passing scored legs by at most **0.30 %** of their peaks under permanent `eps_pop_bar` and **0.27 %** under `eps_i`; no verdict moves, no argmax moves; the WIDE cut at `AU_K` (the whole housing→potential substitution) is 30–50× larger and decides nothing. Mechanism: housing is 38 % of K, the CES capital elasticity 0.33, the stock moves at 1.5 %/q, and the loop is long-run neutral (`au_w_prod_tr = 1`, `au_pq_ulc = 1`). T19 → MEASURED; the substitution stays closed (§1.-200(5)); no equation moves. Six runs, five instrument lessons, all in the register entry.
- ⛔⭐⭐⭐ **ROW 3.1 (`AU_PV_I`) IS REVERTED (§1.-306, `L31A`/`L31B`/`L31C`/`L31R`) — AND THE FINDING IS PHASE 3's SHAPE.** The `pv_i` literal is CORRECT (14 coefficients digit-for-digit, 5 visible bridges, C5/C6/C7 exact) and put the 10y ON the certificate (+0.2058 vs +0.2080, INSIDE both class bands, peak Q2) and IB's monetary leg at 0.92× of certified (was 1.67×), INSIDE 20 / TOTALGAP 105 — killed by `fx_ok` FALSE in R0 (every regressor at (−1) ⇒ `AU_I10Y_GAP(Q1) = 0`, and `−au_s_uip*AU_I10Y_GAP` is the twin's ONLY impact FX channel) and by the first NEW `t1b_sign_ok` 1 → 0 inversion since the refinement (`eps_g/real_exchange_rate_pct`). ⇒ **Rows 3.1 and 3.2 land as ONE JOINT stage** (the row 2.1 precedent; the R8 block empties there by register entry). ⚠ Production's own `s_gap(Q1)` on `eps_i` is ≈ 0 [inferred] (`pv_i_uip`'s only contemporaneous term is FOREIGN), so 3.2 restores the Q2-onward hump, not an impact appreciation — **the joint stage is BLOCKED on R10** (does the `fx_ok` Q1 leg accept an analytic zero, or does it need a tolerance? a WALL question, the principal's). Its second pre-registration is derivable now: `alpha_s_uip = 0.0185` on a PERCENT object into production's FRACTION `s_gap` vs the twin's PERCENT `AU_S_GAP` — verbatim ~26× too small, with the visible ×100 bridge ~2× too large. **Lesson (driver §6): a prediction about a WALL is derived from the same arithmetic as the leg predictions, never asserted beside them — the kill was derivable before the battery.** Two instrument lessons: a history block sits AFTER every series the same block constructs (`dbase.AU_IBAR`, `financial.m:422`); a branch is dead only if no battery leg calls it (`rb3a_probe.m:52`).
- ✅⭐⭐ **ROW 4b-M4 IS RULED-BY-DEFAULT (§1.-310, GN probe runs 2/3/4 on `L32B`): GN under PF is zero BY ABSENCE, and the wedge SYNTHESIS §7 attributed to it is mostly the m=1 recursion's AR-lag omission.** The shipped MCE model declares all six GN parameters and reads none (zeroed on the MCE clone, max|ΔY| = 0.000000e+00, relres 1.241e-15, reproduced twice); per-host κ = +0.176 / +0.205 / −1.630 / −0.283 / −0.178 / −1.522 %, splitting into a β<1 term and an AR-lag term LARGER than κ itself on 5 of 6 hosts. Restoring GN at the backward coefficient makes the aggregate wedge WORSE (3.993 → at least 4.287 %, +7.4 %; six-together in vivo 2.808 pp against 1.071 pp of closed form). **Do not "fix" the GN strip.** Three gates were mis-specified and the probe's own data corrected them (an identity wall typed below the solver's own `dynatol.f`; a rung exemption written by NAME instead of by the derived criterion; a single-equation closed form tested by a six-host joint re-solve) — derive every wall/gate from the solver, never type one by name. Row **4a-B7** filed (the `consumption_joint_mce.mod` two-producer defect, below).
- ✅ **CLOSING PASS `L32B` LANDED (§1.-311): the token diff vs `L32A` is Check O 22/60 → 26/63 ONLY** (the four rows LANDED at L32A + row 4a-B4b + rulings R11/R12 named) — everything else byte-identical with stamps stripped. `L32B` is the battery of record for rows 0.7 / 4a-B1 / 4a-B4 / 4a-B5; the GN probe (row 4b-M4) then ran ON it, no battery of its own.
- ⚠ **NEW instrument row `4a-B7` (filed at §1.-310): `consumption_joint_mce.mod` has TWO PRODUCERS and the committed file is the WRONG one.** The PF battery/`pf_exhibit_setup` builds it with R-B3(a) OFF (perceived-law backward `AU_I10Y_GAP`); `rb3a_probe` builds it OFF then ON and leaves Form A (the 40-q forward EH average) on disk — **that leftover is what HEAD has committed**, not the PF-of-record form. The probe's working model in every GN-probe run is the PF-of-record fin-OFF form (the orchestrator restored the disk file to HEAD by `git checkout` of that one generated file). A probe reading the file's sha BEFORE its own setup sees a spurious "change". Status OPEN, no battery: make the file self-identifying (print form + producer) or give it one producer.
- ⚠⚠ **Four traps from row 4b-M4, carried forward:** (i) GN under PF is zero BY ABSENCE; the wedge is the AR-lag omission (a CLOSED m=1 item) — restoring GN is at least 7.4 % WORSE, do not "fix" the GN strip; (ii) the two-producer MCE `.mod`: the committed `consumption_joint_mce.mod` is `rb3a`'s Form-A leftover, the PF battery of record runs fin-OFF — a probe reading its sha BEFORE its own setup sees a spurious change (row 4a-B7); (iii) derive every wall/gate from the solver (`dynatol.f`) — never type a tolerance or an exemption by NAME (three gates fell to exactly this in one row); (iv) `dynare()` resets `options_` to 1e-5/1e-5/50 — re-assert `twin_baseline`'s solver triple after EVERY compile, including mid-probe recompiles (row 2.7's run-2 tables were an artefact of exactly this).

- ✅⭐⭐ **THE LADDER NOW RUNS TIERED (2026-09-04): `research/model_build/dd_twin_port/WORKFLOW_dd_twin_ECB_LADDER_TIERED.md`** — Fable orchestrates and gates (V0–V6), Opus writes the STAGE SPEC and the ADJUDICATION, Sonnet builds/digests/documents, a fresh-context Fable verifier reads twice per LIVE stage; agent files `.claude/agents/ladder-{orchestrator,analyst,coder,verifier}.md`; kickoff `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/NEXT_SESSION_PROMPT_TIERED.md`. Its first day: V1 caught a `pprod`-ordering bug in a spec before any battery; the verifier corrected four note facts before they reached the register; every stop was the probe's own control, never a re-roll.
- ✅⭐⭐ **ROW 2.4c IS LANDED (§1.-302, `L29A`/`L29B`): `cg_k` PAID.** UNADJUDICATED 1 → 0; coverage 157; TOTALGAP 110 → 107, INSIDE 15 → 18. ⚠ The smoothed capital-gain term AMPLIFIED BOTH lobes of `eps_s/business_investment_pct` (the sign-correct Q6 lobe is now 98.4 % of the certificate, the wrong-signed late lobe grew 2.5×): **predict the PHASE of a difference term, not its envelope**; a band on a derived coefficient containing a jointly re-estimated `ar` is a forecast, not a control.
- ✅⭐⭐ **PROBES 4b-M8 (§1.-303) AND 4b-M9 (§1.-304) MEASURED, nothing ruled.** The dwelling regressor's PF drift is R9's object (99 % one term, +0.2776 %/q differential, wall 5.8× away). The PF no-shock inflation excess is 70.6 % the carried WAGE residual alone, masked by `res_AU_PQ_NM`'s −64.4 % offset; the decomposition is additive to 0.55 pp. Anything saying 'the carried residuals as a set' or 'the nominal pair 7.7 %' is `[superseded]` by the per-constant table.
- ⚠⭐⭐ **ROW 2.7 (T19) IS IN-PROGRESS (§1.-305). ⛔ THE 'COMPILE-TO-COMPILE REPRODUCIBILITY FLOOR' RECORDED THAT MORNING IS RETRACTED (§1.-305's evening addendum): a bare `dynare()` resets `options_` to 1e-5/1e-5/50, so the clone sims ran at a looser solver target than the shipped model's 1e-9/1e-12/200; with the triple re-asserted, two compiles are BIT-IDENTICAL (I-A 0.000e+00) and a 2× tolerance jitter moves `AU_E_L` by 2e-5 at Q200. The parity instrument is reproducible; re-assert `twin_baseline.m:70-72`'s triple after EVERY compile in a probe.** [the paragraph below records the morning's reading, kept as history] Two compiles of the byte-identical `consumption_joint.mod`, same baseline and options, diverge to 0.4603 (100·log) on `AU_E_L` at Q200 (1e-4 relative within four quarters; `rel = |a−b|/(1+|b|)` inflates it to 0.2048 at a zero crossing — print absolutes). Phase-unbound legs read at Q200 sit inside it. REFERRED (a scoring-rule question, row 0.7's class), not R9's, no new row. T19's counterfactual is built and verified exact; its size is read next session WITHIN one compile (spec A2 §2: base = clone (0,0), cf = clone (1,0); C9 NULL-CUT; C10 noise curve → QSTAR). ⛔ Never compare a clone to the shipped compile.

- ✅⭐⭐ **ROW 1.9 IS LANDED (§1.-301, `L28A`/`L28B`): T20 PAID.** Both live targets read their gap legs at (−1), production's timing; the FORM (static composite vs AR) is T2's question and stays; the belief forms are untouched (mint files stamps-only). 133 of 145 legs moved: `eps_i/IB`'s peak now sits AT the certified quarter (Q11), `eps_pop_bar/IH` entered INSIDE, `eps_g/imports_pct` flipped TOWARD; `eps_c/IB` and `eps_i/IH` left INSIDE on magnitude (0.05 % and 9 % outside), `eps_pibar_au/imports_pct` entered DEFECT on a one-quarter phase move — all attributed. ⚠ **The `eps_tot_perm` unemployment pair crossed its 0.993-ratio razor edge AGAIN (`T1:INVERTED`, `t1b_sign_ok` 0 before AND after) — the fourth crossing; under the refined 3(b) it is NOT a kill and is pinned OPEN with both lobes.** Both Check H ZIMIC wedges FELL (0.678 → 0.471; 0.034 → 0.023): production's timing brings the live law closer to the belief-form history. Anything saying the twin's targets read their gap legs contemporaneously is STALE.
- ✅⭐⭐ **ROW 2.6 IS LANDED (§1.-300, `L27A`/`L27B`): UNADJUDICATED 94 → 1.** 88 rows adjudicated by reading both equations; a NEW inventory class **`ABSENT`** (no twin equation; ground RULED/DESIGN/DEFERRED, the first word of the note, asserted by Check C) holds 62 of them — it counts toward NOTHING and is not an escape hatch (sum control, NC5, both ratchets untouched). Five reporting-only equations landed INERT (`AU_XN_L`, `AU_CN_L`, `AU_IHN_L`, `AU_PI_AU_TRAD`, `AU_PI_AU_NONTRAD`; 0 of 145 legs). ⛔ **The 'cheap PORTs' §7.3 named are SUBST**: the capital chain's FORM difference (production's BGP-loaded `dln_k_nm` vs the twin's exact `AU_KB_NM`) IS the T15 object (§1.-77(4)); **`sup_rec_E` is a PROBE-wall deferral** (`fiscal.mod` [D5], built and reverted at NBT1), not a build-order one — the T9 pin note saying 'Next.' is `[superseded]`; `dln_wdr`/`ln_wdr` stay data. **Filed with its recipe, not built:** the star-trend quartet `dln_c_star_bar`/`ln_C_star`/`dln_ih_star_bar`/`ln_IH_star` — a reachable PORT whose home must run after prices and financial. `coverage_pin.txt` re-pinned to 156 / 1. The hard bracket is `[41.4 %, 91.2 %]`.
- ⚠ **Traps paid at 2.6:** Check C's S2 refuses a PORT pin row until the joint model carries the name — pin new PORT rows AFTER the battery (`--ports`); a pin note may not contain `|`; a new equation count fires Check U on `S02_overview.tex:359` (four L25C-dated comment sites exist in that file — anchor by line, not by text); a `once()` anchor on a comment can match 0 or 4 times where the equation text matches once.
- ⛔⭐⭐ **ROW 2.5 (T15) WAS BUILT, MEASURED AND REVERTED (§1.-299, L26A/L26R).** The disclosed rescale (the LIVE target's loading at `−theta_kq/uc_k_ss`, the CES fixed point's value) is NOT T15's fix: `eps_i`/IB went −3.84 → −4.50 against −2.16 certified (the twin already OVER-responds with the weaker loading), `eps_c`/IB left the certificate band on a lobe-order switch, and the `eps_tot_perm` unemployment pair flipped back onto its 0.996-ratio razor edge with the label `T1:INVERTED` — a kill as clause 3(b) was written. **The object is the deepening DYNAMICS = the I/K closure the principal holds (§1.-77(4)); option (a) stays a measured half-port. T15 OPEN.** The clause lesson is carried forward (§6): INVERTED kills only on a CHANGE in `t1b_sign_ok`.

- ⭐⭐⭐ **THE AUDIT WAS RE-READ AGAINST ITS TERRITORY (§1.-297, SYNTHESIS ADDENDUM A1): the body of `SYNTHESIS_AND_WORKFLOW.md` is NEVER rewritten — a review is a dated, head-signed ADDENDUM.** T1–T20 carry a dated status there (PAID T3/T5/T6/T7/T9/T14/T16/T17/T18; PARTLY T2/T4/T20; OPEN T1/T10/T11/T12/T13/T15/T19; BLOCKED T8); R8 RULED, R9 OPEN, R7 referred up with the fact that every stage has run off §7; per-phase acceptance distances (Phase 3: the 10-y 2.8× the 36 % band, the RER 7.6×; Phase 4a magnitude 2 of 8). **New ledger row ids must be NAMED in the SYNTHESIS from `## §7` onward (an addendum counts) or Check O S1 fails.** Rows added: 0.7, 1.9, 2.7, 4b-M8, 4b-M9, and 2.4c (A1.6).
- ✅✅ **ROW 2.4b IS LANDED ON ITS THIRD BUILD (§1.-298): `AU_RP_K` exists, `AU_RKB_GAP` carries production's `rp_k` and CIT legs at their long-run gains (impact `(1 − ar)` of production's, DISCLOSED — the P67D doctrine), the OLS is CONDITIONAL on them and run to a FIXED POINT on `ar` (0.2328 → 0.2084; `i10y` 0.7209 → 0.7439), and the FINANCIAL BLOCK RUNS AT PILOT 7c-ii.** Anything saying financial runs at 4b, or that `AU_RKB_GAP` carries the 10-y + AR + Fisher only, is STALE. `eps_g/business_investment_pct`'s crowding-out SIGN IS PAID (+0.347 → −0.575 vs −0.704, predicted). `eps_s/business_investment_pct` is a `T1:LOBE-ORDER` OPEN pin (+1.267 @Q18 wins the argmax; the sign-correct lobe −0.954 @Q5 remains).
- ⛔⛔ **TWO BUILDS ABORTED IN THE STAGE's OWN CONTROLS BEFORE ANY MODEL RAN, AND BOTH ARE THE §8.2/§8.3 CLASS:** (a) `AU_P_IB_L` is on the ECM-ZERO-AT-LAUNCH base (= its star), `AU_P_QNM_L` launch-zero a quarter EARLIER, so a raw `p_IB − pQ_nm` carries a base offset (−0.1293) that production's `rp_k` (SS 0) does not — the prereg cited §8.3 and still misread it; fixed by the NAMED constant `au_rpk_launch` with its algebra `−(1 − omega_pib)·(pqnml − pml)(i0n)` ASSERTED; (b) the price levels and the CIT gap END AT 2025Q4 while the block's OLS range reaches 2026Q1 — a regressor's END date is a sample fact to check before the battery; the user-cost OLS runs one quarter shorter (this equation only), sample effect −9e-5 measured. **`dyn_ols` refuses a product of two parameters in a fixed term** (`parse_ols_style_equation.m:267`): fold constants into one coefficient, keep the `/100` visible on the variable.
- ⚠ **Three PF margin lines now, not two:** `AU_PQ_NM` own 1.5769e-2 (rose 3.6 % at 2.4b — `diff(AU_RKB_GAP)` in the price host now carries a level that drifts under PF; R9's class), `AU_IH` 0.174, `AU_IB_NM` 0.009. Every CPI-chain or user-cost stage reads all three as clause 1.
- ⚠ **Traps paid at 2.4b:** a prereg's "0 at launch" must be read off the BASE convention (three, §8.3); Check Q's row list prints as `⛔ STALE <leg>` blocks (grep `STALE`, not `HARD`); a control that fails on data before `dynare()` costs a battery each time — put the base and end-date facts in the prereg's §0, not in the control.

- [kept, still true] ⭐⭐⭐ **ROW 4b-M5 IS LANDED (§1.-292/-293). p = 1.27 WAS EXPLAINED BY MEASUREMENT: the price host's PF drift is the JOINT MODEL's on the SHIPPED BASELINE — instrument share 0.00 % (moving the terminal pin moved the classified drift by 1e-17), PF transform 54 %, the carried residuals AS A SET 83 % (the nominal pair only 7.7 %: it is the real side, a labour market 0.89 pp below the NAIRU for 400 quarters), the `omega_pibar` loop 19 %, 17 % model-own on a residual-free path.** `pf_termpe` now pins each host to the drift of the trend half its GN term names (`AU_HH_OCOR_L`, `AU_IB_M_O`, `AU_IB_NM_O`, `AU_IH_O`, `AU_N_O`, `AU_PQ_O`), with the OLD wall's width as the gap-half test and a new sustained-drift wall. ⚖ §1.-248(4)'s "do not touch the classifier" was that stage's boundary; superseded on the principal's instruction, said plainly. **The nominal side under PF is R9 (ledger §8), OPEN — the instrument change did NOT resolve it.** Next measurement named: a leave-one-out over the `'hosts'` carry set.
- ✅✅ **ROW 2.2 (STAGE 3b) IS LANDED ON ITS THIRD BUILD (§1.-294): the twin's CPI IS production's headline `pi_au`.** `eps_tot_perm/cpi` +0.1979 @Q1 vs +0.1965 INSIDE, `eps_s/cpi` −0.586 vs −0.582 INSIDE; the PF half COMPLETED at 1.518e-2 (4b-M5's in-vivo control paid). Anything saying `AU_CPI` reads `diff(log(AU_PQ(-1)))` or is CORE-shaped is STALE. The `AU_PI_C` shadow beside the CPI legs is the CORE, reported never scored.
- ✅ **ROW 2.3b IS LANDED (§1.-295), ROW 2.3 CLOSED: the `a_ih_pnew` leg is live and the DWELLING BLOCK RUNS AT PILOT 7d, AFTER PRICES**, with its deflator history hoisted to 7a (`dwelling_deflator.m`). The route was fixed by three read facts (prices reads only `AU_PI_Q_DW` from dwelling; nothing else upstream reads dwelling; the deflator history needs no model). Anything saying "dwelling runs at 7a before prices" is STALE. The database history stays the BELIEF-form target (Zimic); the live law with the leg is evaluated as a control (wedge 3.43e-2, inside Check H's ZIMIC ceiling).
- ⚠ **`eps_tot_perm/dwelling_investment_pct` is +0.236 at Q4 (cert −0.477 @Q8), `T1:LOBE-ORDER` with `t1b_sign_ok 1`, pinned OPEN and DISCLOSED**: row 2.2 created the wrong-signed early lobe (+0.252) and row 2.3b's leg shrank it 6 %. It is row 1.4's dwelling-target FORM question (§1.-281), not a leg of either row. `eps_s/policy_rate_{ann,qtr}` sits on its late lobe again (the THIRD crossing of a 0.98-ratio path; a knife-edge argmax, not a sign result).
- [partly superseded 2026-09-03 night — 2.4b LANDED (§1.-298), see above; row 2.4 CLOSED, `cg_k` → row 2.4c] ✅ **ROW 2.4a IS LANDED (§1.-296): the export-deflator family [X] is in `prices.mod`, INERT BY DESIGN** (production's readers are the reporting identities `share_x_nom`/`ln_XN`). **ROW 2.4b (T14) IS OPEN AND SCOPED**: `rp_k = AU_P_IB_L − AU_P_QNM_L` and `alpha_CIT·AU_TAU_CIT_GAP` are constructible on `AU_RKB_GAP`; `cg_k` is not carried; `100·delta_k` drops in gap form — a LIVE change to business investment, own prereg, the two PF margin lines as clause 1. Then 2.5 (T15), then 2.6.
- ⚠ **Traps paid this evening:** write UTF-8 adjudication scripts to a FILE with a coding line (a heredoc to `python3 -` died on `\xe2`); the coverage pin key is production's TAG (`p_X_level`, not `def_p_X_level`); Check C fails once after any pin change; Check BR's backlog rises by EVERY ported coefficient, inert or not; a prereg's leg-count prediction is not a substance prediction (row 2.3b moved 132 legs by ≤ 0.017 outside the dwelling chain).

- ⚖⚖⚖ **R8 IS RULED (a), §1.-288, 2026-09-03.** A sign flip on a leg in the pin's **R8 block** (`eps_pibar_au/real_exchange_rate_pct`, certified +0.92 through the UIP PV the twin lacks; twin ±0.01) is scored SIGN-NOT-LICENSED and is NOT a clause-3 kill until Phase 3 lands; it stays an OPEN DEFECT in Check Z. **Every prereg's clause 3 carries the §6 sentence verbatim.** Membership by register entry only.
- ✅✅ **ROW 2.1 IS LANDED (§1.-289): `AU_PI_M` IS THE LIVE COMPOSITE IN `imports.mod` AND THE PRICE HOST CARRIES `theta_rer`.** Frozen belief-core set EMPTY; coverage 147; the `eps_pibar_au/policy_rate` sign miss CLOSED. Anything saying `AU_PI_M` is a frozen varexo, or Check F lists it, is STALE. The archived build reproduced BIT-FOR-BIT (hash exact, 0 of 145 legs moved) — lift archives, do not re-derive.
- [superseded 2026-09-03 evening — row 4b-M5 LANDED (§1.-293) and row 2.2 LANDED on its third build (§1.-294); see the bullets above] ⛔⛔⛔ **ROW 2.2 (STAGE 3b) WAS BUILT ON TOP OF 2.1 AND REVERTED ON CLAUSE 1 (§1.-290) — NOT ON A LEG.** Its own legs were INSIDE (`eps_tot_perm/cpi` +0.1979 @Q1 vs +0.1965; `eps_s/cpi` −0.586 vs −0.582; TOTALGAP 109, INSIDE 16). The PF battery and R-B3(a) ABORTED: `pf_termpe/pf_bgp_drift` refused to classify `AU_PQ_NM`'s terminal drift (1.518e-02 vs real 5.56e-03 / nominal 1.181e-02, wall 0.45·gap). ⭐ **A KNIFE-EDGE TWO CLEAN STAGES WALKED OFF TOGETHER** — row 2.1 alone sat at 0.60 of the wall (p 1.27, already ABOVE nominal), L22A alone at 0.89, and each battery printed the margin without gating on it. **Row 2.2 is BLOCKED on row 4b-M5 (T18: a price-level host's own rate is `pi_ss`, the third BGP rate the classifier lacks) and on EXPLAINING p = 1.27 at row 2.1** — under PF the twin's price host trends at ~1.35 %/q against a `pi_ss` of 0.625 %/q, the P1/`omega_pibar`/GN-on-trending-target class. `apply_2_2R.py` re-lands the stage in one command once that is done. **Rows 2.3b–2.5 touch the same margin; 2.6 does not.**
- [superseded 2026-09-03 evening — it came back at row 2.2 (+0.252) and row 2.3b judged with it (+0.236); see above] ⚠ **ON L22B `eps_tot_perm/dwelling_investment_pct` went −0.068 → +0.252 @Q4 (cert −0.477 @Q8), `T1:LOBE-ORDER` with `t1b_sign_ok 1`** — not a kill by clause 3(b) as written, but a large wrong-signed early lobe (ratio 0.334): row 1.4's dwelling-target FORM question arriving through the headline CPI. It will be back when 2.2 re-lands; 2.3b should be judged with it in view.
- [partly superseded 2026-09-03 evening — 2.3b LANDED (§1.-295) and the ordering was settled by moving the dwelling block after prices; the [IH] family is no longer inert] ✅ **ROW 2.3a IS LANDED (§1.-291): `AU_PI_IH`, `AU_P_IH_L`, `AU_P_IH_STAR_L`, `AU_P_C_L` in `prices.mod` [IH], INERT BY DESIGN and measured so** (0 of 145 legs, triple +4/+1/+5, Check S PASS, the `pf_termpe` line byte-identical). ⭐ **ROW 2.3 SPLIT ON A MEASURED FACT: `run_pilot.m` runs dwelling at step 7a and prices at 7c**, so the `a_ih_pnew` leg (2.3b) needs those two histories BEFORE 7a — 2.3b's prereg is the ordering decision, and it is NOT inert (it moves the dwelling host), so the §1.-290 PF wall is its clause 1. `a_ih_ph`/`c_eg` were ported at M6 STAGE 7 B/C — do not re-port them.
- ⚠ **Traps paid 2026-09-03:** a Check Q note quoting a production or lobe number with `@Q` fires the guard — write 'at Qn' or bracket it; a battery launched from a shell whose cwd had moved died with exit 127 — use the absolute path; a truncated guard listing hides candidates — parse the guard's full output before adjudicating.

- [superseded 2026-09-03 afternoon — R8 RULED (a) at §1.-288; row 2.1 LANDED (§1.-289); row 2.2 re-built and reverted on CLAUSE 1 (§1.-290) — see the bullets above] ⛔⛔⛔ **2026-09-03: THREE CLEAN BUILDS WERE REVERTED ON ONE LEG, AND THE LEG IS PHASE 3's.** The row 2.1
  JOINT stage (`L21B`, §1.-285), the fold alone (`L21C`, §1.-286) and STAGE 3b (`L22A`, §1.-287) each passed every
  wall and control and each was reverted on clause 3 — twice on `eps_pibar_au/real_exchange_rate_pct` inverting
  (+0.0086 → −0.010 against **+0.9186**, `T1:INVERTED`), once on a lobe-order switch 0.015 inside a hand ratio.
  That RER leg is **±0.01 in EVERY state measured** because production's +0.92 is `alpha_s_uip·pv_i_uip`, the UIP
  present value the twin lacks (rows 3.1/3.2). ⇒ **RULING R8 IS FILED** (ledger §8): clause 3's scope for a leg
  whose certified channel is absent. **Under R8(a) both archived builds land as measured; under R8(b) Phase 3 comes
  before the rest of Phase 2.** Do NOT re-build either stage before R8 is ruled — the builds are archived and
  reproduce (`research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_2_1_PI_M_THETA_RER_JOINT.md`, `PREREG_2_2_STAGE_3B_AU_PQ_REPOINT.md`).
- [superseded 2026-09-03 afternoon — measured a second time on top of row 2.1 at §1.-290 (INSIDE on both CPI legs) and reverted on the PF knife-edge, not on a leg] ⭐⭐⭐ **STAGE 3b WORKS. IT WAS MEASURED AND THEN REVERTED (§1.-287).** With `diff(log(AU_PQ)) = AU_PI_AU/100 +
  res_AU_PQ_C` the ToT→CPI leg goes **+0.0100 @Q12 → +0.2317 @Q1 against +0.1965 @Q1** — sign, impact quarter, 118 %
  of magnitude — and `eps_s/cpi` −0.058 @Q10 → −0.300 @Q1 (cert −0.582 @Q1). §3.2a below is therefore CONFIRMED,
  not pending: the object was the defect. It is one line and it is archived.
- [superseded 2026-09-03 afternoon — it LANDED at §1.-289; AU_PI_M is no longer frozen and Check F's set is EMPTY] ⭐⭐ **THE JOINT COMPOSITE WORKS TOO (§1.-285):** frozen set EMPTY, coverage 147, TOTALGAP 112, INSIDE 13, the
  standing `eps_pibar_au/policy_rate` sign miss CLOSED — reverted on the same RER leg. **T5 is re-sequenced to
  land WITH row 3.2**; the §1.-266(11) reorder is re-proven on today's layout (WALL 1 6.5e-08) and the recipe in
  the prereg's §1.1 is the one to lift. ⛔ `AU_PI_M` is STILL the frozen varexo; Check F still lists it EXPECTED.
- ⭐ **BOTH BATTERIES NOW PRINT A SHADOW READ OF `AU_PI_C` BESIDE THE CPI LEGS** (REPORTED, NOT SCORED). Before 3b it
  equals the scored leg to six decimals on every shock — that is the mechanical proof the twin's CPI IS the core,
  not a defect in the instrument. After 3b it is the core beside the headline.
- ⛔ **A CONTROL MAY NOT `pval()` A PARAMETER ANOTHER BLOCK COMPILES** (`L21A` died on `au_theta_rer_com` from
  prices' `M_`). **Snapshot the exact pre-stage files before the first edit, and never launch a battery in the same
  command as a guarded edit** — two restore batteries were mis-launched on a half-reverted tree and killed.
- ✅ **PHASE C STEP 1 IS LANDED** (§1.-264): production's **seven-equation import-price block** is
  live — `AU_P_FUEL_AUD_L`, `AU_P_M_NE_STAR_L`, `AU_PI_M_NE`, `AU_P_M_NE_L`, `AU_P_M_E_STAR_L`,
  `AU_PI_M_E`, `AU_P_M_E_L`. Anything saying the twin has no import-price block is **stale**.
- [superseded 2026-09-03 afternoon — FALSE since §1.-289: AU_PI_M is the live composite and 133 of 145 legs moved on it] ⛔ **IT IS STILL INERT.** `AU_PI_M` is **still a frozen varexo** — STEP 2 was reverted, so
  nothing outside the family reads it and **0 of 136 legs move** on it. That is the current state.
- [superseded 2026-09-03 afternoon — STEP 2 = the composite, LANDED at §1.-289 on its fourth build] ⛔⛔ **PHASE C STEP 2 HAS NOW BEEN BUILT AND REVERTED TWICE, FOR TWO DIFFERENT REASONS**
  (§1.-265 ORDERING, §1.-266 SIGN FLIPS). ⭐ **THE ORDERING HALF IS SOLVED AND PROVEN** — do NOT
  re-derive it, lift it from §3. **The second kill is a MODELLING result, and it changes the plan.**
- ⭐⭐⭐ **THE ONE SENTENCE THAT MATTERS: THREE FAITHFUL PRICE-BLOCK PORTS EACH MADE
  `eps_tot_perm/cpi_inflation_qtr_pp` WORSE, MONOTONICALLY** — `theta_rer` (§1.-263), the
  `AU_PI_M` composite (§1.-266), and the `pi_c` full port with production's own `b_ECM_pc`
  (§1.-268): `+0.0084 → −0.0096 → −0.0492 → −0.0747` against cert **+0.1965**.
  ⛔ **The "missing counterweight" hypothesis is REFUTED in all three forms, and an earlier
  version of §3 that told you to build a JOINT STEP 2+3 is WITHDRAWN.**
- ✅ **STAGE 3a IS LANDED** (§1.-274): `AU_PI_C`, `AU_PI_AU_CORE`, `AU_PI_AU` — **the twin now HAS
  production's `pi_au`**. `endo 358 (aux 68) | exo 121 | param 713`, **COVERAGE 144 → 146**,
  **136 legs IDENTICAL**. ⛔ **PURELY ADDITIVE — `AU_CPI` is untouched, and CONTROL AG-C9 ASSERTS
  it.** ⭐ **STAGE 3b is ONE LINE** (`diff(log(AU_PQ)) = AU_PI_AU/100 + res_AU_PQ_C`) and is the
  first NON-INERT stage since §1.-268 — see §3.2a for what it must and must not promise.
- ✅ **STAGE 2 IS LANDED** (§1.-273): the CPI's **FOOD and ENERGY components**, seven equations.
  `endo 355 (aux 68) | exo 119 | param 710`, **COVERAGE 139 → 144**, `PILOT ALL PASS`, **136 legs
  IDENTICAL**, guards 16/17. ⛔ **INERT BY DESIGN** — **STAGE 3** (the `pi_au` aggregate + the
  `AU_PQ` repoint) is the live flip, and §3.2a prices it.
- ⛔⛔ **SEEDS HAVE NO FAMILY DEFAULT, AND TWO STAGES WRITTEN IN ONE SESSION DISAGREE ON PURPOSE:**
  STAGE 1's `AU_PI_Q_M` seeds at **0** (no `pibar` anchor) and `AU_P_QM_L` is **launch-zero** (no
  ECM); STAGE 2's rates seed at **`AU_PIBAR`** and its levels take **ECM-ZERO-AT-LAUNCH**.
  **Read each equation's own algebra; do not inherit the neighbour's seed.**
- ⛔ **A FLAT-FILLED PRE-LAUNCH REGION IS A DEFECT WHEREVER THE LAW CARRIES A CONSTANT.** Check H
  caught it on STAGE 2 at exactly **6.250e-01 = `au_piss_au`**. ⚠ **STAGE 1's `AU_P_QM_L` carries
  the IDENTICAL pattern and passed only because `au_pac.mod:2405` has no constant — LUCK, not a
  convention. Do not copy it.**
- ✅ **STAGE 1 IS LANDED** (§1.-271): production's **mining VA deflator** — `pi_Q_m` (`:2453`) and
  `p_Qm_level` (`:2405`) — is live. `endo 348 (aux 68) | exo 119 | param 704`, **COVERAGE 137 →
  139**, `PILOT ALL PASS`, **136 legs IDENTICAL**. ⛔ **INERT BY DESIGN** — nothing reads it yet;
  its consumer is `piQ`, which is §3.2a's open scoping question. ⛔ It is justified on **fidelity**,
  and **does NOT claim to fix the CPI leg** (§1.-270(6)).
- ⭐⭐⭐ **THE TWIN'S CPI IS NOT WRONG-SIGNED** (§1.-272, measured on a production run): the
  certified leg is `pi_au`, a **four-component aggregate**, whose whole +0.1965 Q1 spike is
  **food +0.1055 and energy +0.1335** against **core −0.0424**. And `pi_au_core` **IS** `pi_c`,
  the equation the twin models — both **−0.0610 at Q1**. ⇒ **the parity leg has been comparing
  the twin's CORE-shaped CPI against production's HEADLINE.** ⭐ The fix is priced in §3.2a and
  two prior stages already paid for its inputs. ⛔ **Do NOT add more legs to the blended `AU_CPI`.**
- ⛔ **§1.-270's "the missing impulse is the mining VA deflator" is CORRECT FOR `piQ` AND WRONG
  FOR THE CPI LEG** (§1.-272(3)): `piQ` @Q1 = +1.1888 reproduces the certified GDP-deflator leg
  exactly, but production routes mining prices **away** from the CPI on purpose (`piQ_dom`,
  `:2347`). **STAGE 1 is a sound port whose stated motivation named the wrong leg.**
- ⛔ **`check_coverage.py` IS NOT FLAKY — §1.-271(10) is WITHDRAWN** (§1.-272(6)): it regenerates
  the inventory and fails once if it was stale, saying so. ⚠ But it **rewrites a tracked file as a
  side effect**: after any guard sweep, `git diff dd_twin/aux/coverage_inventory.csv` before staging.
- ⭐⭐⭐ **THE MISSING IMPULSE IS THE MINING VA DEFLATOR** (§1.-270): `gdp_deflator_inflation_qtr_pp`
  spikes **+1.1888 @Q1** — six times the CPI leg — and **the battery scores it `NULL`** on a ground
  the AU_PQ split falsified. `pi_Q_m` (`au_pac.mod:2453`) reads **`eps_tot_perm` directly**, and
  production's own comment says so. **Its blocker is `NONE`: one equation, unblocked by PHASE B.**
  ⛔ But it does **not** follow that it fixes the CPI leg — §3.2a says what is and is not proved.
- ⭐⭐⭐ **AND IT WAS NEVER A SIGN DEFECT** (§1.-269, measured): production is **+0.1965 @Q1,
  +0.0381 @Q2, then NEGATIVE from Q3 onward**. **The persistent disinflation is production's own
  behaviour and the twin already reproduces it** — what the twin lacks is a **one-quarter impact
  spike**, and the battery scores this leg by its **PEAK**, so a missing transient reads as a
  persistent sign error. ⭐⭐ **A peak-and-quarter statistic cannot tell "wrong sign" from
  "missing transient": when a leg resists three faithful ports, READ ITS PATH.**
- ⛔ **PHASE C NEEDED NO DATA AND STILL NEEDS NONE.** `pi_m_ne`/`pi_m_e` are model-determined.
- ⛔ **DO NOT RE-QUOTE "the composite's tail mean is +0.6456 vs pi_ss_au 0.625"** (§1.-265(7)).
  **It is a w=20 window and nowhere near it elsewhere** — 8/20/40q = **+0.8877 / +0.6456 / +0.2760**
  (§1.-266(8)). The SS claim is right for a **structural** reason instead: each leg puts
  `(1 − rho − alpha)` on `pibar_au`, and `w_m_ne + w_m_e = 1`.
- **R6 stands:** a PF path certifies **EXISTENCE only**, never parity or uniqueness.
- ⚠ **Check W is FAILING ON PURPOSE.** Do **not** "fix" it and do **not** unseal on your own
  initiative — §1.-257's protocol, driver §9. It is the principal's call.
- ⛔ **§1.-266(7)'s "five-companion `AU_PI_M` split" BLOCKER IS REFUTED** (§1.-267): the
  h-vectors are **data-independent** — `design2_mint.m` reads no `dbase`, runs before `AU_PI_M`
  exists, and reconciles to production's frozen literals at ~1e-19. **Do not re-scope it.**
  ⭐ The lesson: **membership is not provenance** — one `grep` of the consumer would have caught it.
- ⚠ **A `.done` row in a table is not a measurement.** §1's own `C2R` row was written while the
  battery was still running (§1.-266(10)). **`stat` the token before you quote it.**

## 1.2 ⚖ WHAT IS WAITING ON THE PRINCIPAL — FIVE RULINGS AND CHECK W (do NOT rule on any of them)

| ruling | question (ledger §8 of `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md`) | unblocks |
|---|---|---|
| R3 | PROVISIONAL R3-P §1.-312 (`beta_ct` is a MEASURED OMISSION, disclosed; renormalisation DECLINED — same aggregate move §1.-246 already measured as a kill) | row 1.8 (T8) as DISCLOSURE |
| R7 | PROVISIONAL R7-P §1.-313 (MOOT as a supersession question — discharged by one annex line in `workflow_sep2.md` §1; SYNTHESIS §7 stays the ladder's acceptance + row-id namespace) | — |
| R9 | PROVISIONAL R9-P §1.-314 (PF exhibits publish as DIFFERENCES against a disclosed baseline and gate no build; level/level-decomposition exhibits stay BLOCKED — a named row-5.2 acceptance line) | 4b-M-series price rows; rows 5.1-5.3 as DIFFERENCE exhibits only |
| R10 | PROVISIONAL R10-P §1.-319 (Q1-ONLY relaxation of `fx_ok` to production's own window form, `min`/`mean`/trough<=`FX_WIN`; Q2-Q12 kept as a wall; `twin_s_peak < 0` load-bearing and untouched — production's own `s_gap(Q1)` on `eps_i` measures `+3.735e-05`, falsifying the strict form, M1 §1.-318) | the JOINT 3.1+3.2 build |
| R11 | PROVISIONAL R11-P §1.-315 (NO WAIVER — a FRAGILE-pinned crossing still re-pins TOTALGAP/INSIDE with its reason; row 0.7 CONFINED is final) | row 0.7's stronger form |
| R12 | PROVISIONAL R12-P §1.-316 (sealed line LEFT; `wall5b_claim_split.txt` is the record; E6-b named in R6-P's re-freeze scope) | row 4a-B5 E6-b (DEFERRED, not unblocked) |
| R13 | PROVISIONAL R13-P §1.-320 (R8 block stays IN FORCE at the JOINT 3.1+3.2 stage, EMPTIES at row 3.3 — M2 measured `alpha_s_rlong` as the certified channel, not `alpha_s_uip·pv_i_uip`) | row 3.3's acceptance test (sign AND magnitude) |
| R14 | NOT PROVISIONAL — filed for the principal, three halves (§1.-321): (i) should a certified-quarter MAGNITUDE leg be scored; (ii) is a bare `t1b_sign_ok` 1→0 with label `(none)` and a TOWARD argmax a kill; (iii) should an AWAY flip on a sign-licensed leg be scored against its OWN certified-quarter sign when that sign was already wrong before the stage | none — runs PARALLEL, blocks nothing |
| Check W | the sealed frozen-parity record (§1.-245) | — |

⚖ **R7-P (§1.-313):** SYNTHESIS §7 is the ladder's acceptance + row-id namespace (Check O S1), `WORKFLOW_STATUS.md` its status record, the autonomous prompt §C its order; this file's §3 is superseded in practice `[superseded]` — historical text kept.

Every other blocker is a scoping question you may answer yourself. A session that rules on one of these rows has overstepped (driver rule: never rule for the principal).

---

# §2 THE CEILING — A BRACKET, NOT A NUMBER

`research/model_build/dd_twin_port/coverage_ceiling_2026-09-01/FINDINGS_D3_THE_HONEST_CEILING.md`. **Do not restore the
"packet ceiling" framing.** An earlier driver conflated the **packet's yield** (which collapses)
with the **port's ceiling** (which does not); strict contamination is **refuted by 82 rows already
pinned PORT**.

- **floor — reached today: `137/377 = 36.3 %`**
- **HARD CEILING: `344/377 = 91.2 %`** — 33 rows can never be PORT by an existing written ruling
  (6 ruled seeds + 12 MINT + 15 DDFORM), with **no** propagation assumption.
- the realistic ceiling sits below that and **is not computable** — ~120 unadjudicated
  **per-equation** judgements.

⭐ **THE ADJUDICATION RULE** (`coverage_map_pin.txt:102`): a **DIRECT** read of a ruled substitute
demotes; an **INDIRECT** one does not. ⚠ **APPLY IT ROW BY ROW, NOT FROM A SUMMARY.** On
2026-09-02 a prereg predicted "coverage unchanged" from the driver's phrase *"PARTIAL at best"*;
the rule applied properly gave **+3**, and the wrong prediction would have made a correct result
look like a failure (§1.-264(7)).

## 2.1 FINAL SHAPE, AND THE EXIT TEST

**FINAL SHAPE = every remaining disclosed defect is CLOSED or RULED, and every frozen state is
LIVE or RULED PERMANENT — with coverage reported as whatever it happens to be.**

**Judge a stage by what it closes, not by the count**, and by **what it measures**: three reverted
stages (§1.-259, §1.-263, §1.-265/-266) each produced a finding worth more than the code.

**The exit test — eight parts, all mechanically checkable:**
1. `PILOT GATE: ALL PASS` and all three BGP walls pass.
2. Guard sweep: every failure **adjudicated in its pin with a reason**; none silenced.
3. Check **F**: every frozen state is LIVE or carries an EXPECTED verdict naming its milestone.
4. Check **X**: zero OPEN, or each OPEN carries a ruling.
5. Check **Z**: every DEFECT row carries a written, **true** verdict.
6. `pf_monetary_irf` / `pf_e2_e3` / `pf_gates_twin` tokens each PASS or carry a named miss.
7. The RDP's twin sections quote live numbers (Check U green).
8. `research/open project issues.md` has an entry for every ruling the session made.

---

# §2A ⭐⭐⭐ THE ECB-MECHANICS AUDIT AND ITS LADDER (added 2026-09-02, after §1.-274)

> **A five-audit assessment of the twin against ECB-BASE / FR-BDF / the AU models now exists at
> `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/`.** Its `SYNTHESIS_AND_WORKFLOW.md` §7 is a seven-phase
> ladder that CONTAINS this file's §3.2a (as stage 2.2) and §3.5 (as stage 2.1), and adds the
> mechanical defects it verified (T1–T4: the `au_s_pi` ×100 bridge, the dwelling target's
> `1/(1−rho)` factor, the `AU_G` double lag, the GDP identity), the financial/FX block, and the
> three expectation regimes. **Its checklist is `WORKFLOW_STATUS.md` in the same folder, guarded by
> Check O (`dd_twin/aux/check_workflow_status.py`, in the sweep).**
>
> **HOW TO RUN IT.** In a new session: *"read research/sessions_archive/workflow_sep2.md §2A, then
> research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/SYNTHESIS_AND_WORKFLOW.md §7 and WORKFLOW_STATUS.md;
> execute the lowest-numbered OPEN row whose dependencies are LANDED or RULED, under §6's prereg
> discipline; update that row (status, battery tag, register §, date) in the SAME commit as the
> register entry."* Phase 0 needs no battery; Phase 1 starts at 1.1.
>
> ⚠ **Ruling R7 in that ledger is open:** whether §7 SUPERSEDES this file's §3 ladder or annexes it.
> Until ruled, the two agree on the next model stage (2.1 `AU_PI_M`+`theta_rer` jointly, then 2.2 =
> STAGE 3b), so there is no conflict to resolve — but Phase 0 and Phase 1 of the audit ladder come
> FIRST because they are cheaper and T1/T2 move the same legs 3b will be judged on.
> ⛔ The SYNTHESIS is a dated finding and is never rewritten; the LEDGER is what gets updated.
>
> ✅ **PHASE 0 IS COMPLETE (2026-09-02, §1.-275..-277; batteries `L01A`/`L01B`).** Rows 0.1–0.6 all
> LANDED: the leg map scores `AU_IG` and a year-ended CPI leg (12 new OPEN defects, 0 existing legs
> moved); the class-band block prints at every battery (twin outside 20 of 36, production 17); six
> stale disclosures restated; Check E gained a positive-liveness grammar (fired on both P12 sites);
> **Check BR** (unit-class bridges) FAILS BY DESIGN on T1 until row 1.3; **R-B3(a) PASSES K0–K6 on a
> correctly dated archive** (its 08-22 kill was on a stale archive — ruling R1 now has its evidence,
> `FIN_DEFAULT` untouched); the shock matrix re-run at the pinned vintage closes P15 and carries a
> sustained-G arm (GDP peak +1.137, INSIDE ECB-(RE)BASE's 1.15–1.24; inflation POSITIVE but ~7× too
> small); the RDP has a Check-U-guarded class note. ✅ **Rows 1.1 (§1.-278, `L11A`) and 1.2a (§1.-279, `L12C`) LANDED; 1.2b (inventories) is a filed design. ⛔ **Row 1.3 BUILT, MEASURED, REVERTED (§1.-280, `L13A`): the ×100 bridge is right but the leg cannot land without the UIP PV counterweight — re-sequenced to Phase 3.** ⛔ **Row 1.4 also REVERTED (§1.-281, `L14A`): the ÷(1−ρ) factor on a STATIC target overshoots; T2 is a FORM question for row 2.3.** ✅ **Row 1.5 LANDED (§1.-282, `L15A`).** ✅ **Rows 1.6 (§1.-283, `L16B`) and 1.7 (§1.-284, `L17A`) LANDED — PHASE 1 CLOSED OUT (1.2b designed, 1.3/1.4 reverted with findings, 1.8 on R3).** **2026-09-03 (§1.-285..-287): row 2.1 BUILT TWICE AND REVERTED TWICE, row 2.2 BUILT AND REVERTED — every build clean, every revert on clause 3, every restore bit-identical. The one recurring kill is `eps_pibar_au/real_exchange_rate_pct` (±0.01 vs +0.92, channel absent until Phase 3) ⇒ RULING R8 filed. NEXT: rule R8 first. Under (a) land §1.-285's joint build then §1.-287's STAGE 3b, in that order, from their archives; under (b) go to Phase 3 rows 3.1/3.2 before any further Phase 2 CPI-chain stage (2.3–2.5 all touch it); row 2.6 (adjudications, supply-side cheap PORTs) is the one Phase 2 row that does not.** **2026-09-03 afternoon (§1.-288..-291): R8 RULED (a); row 2.1 LANDED from its archive (bit-for-bit); row 2.2 re-built on top and REVERTED ON CLAUSE 1 — the PF harness cannot classify the price host's terminal drift (`pf_termpe`, p = 1.27 at row 2.1 already) ⇒ row 2.2 BLOCKED on row 4b-M5 (T18) and on explaining that p; row 2.3 SPLIT on the pilot's block order, 2.3a (the `pi_ih` family + `AU_P_C_L`, inert) LANDED, 2.3b (the `a_ih_pnew` leg, the ordering decision) OPEN. NEXT: either 2.3b's prereg (not inert; the PF wall is its clause 1) or row 4b-M5 first, which unblocks 2.2 — the CPI object is the ladder's most valuable measured result and it is one command away (`apply_2_2R.py`).** **2026-09-03 evening (§1.-292..-296): row 4b-M5 LANDED (the drift is the model's, 0 % the instrument's; `pf_termpe` pins each host to its own trend-half drift; R9 filed for the nominal side under PF); row 2.2 LANDED on its third build (the CPI is headline `pi_au`, both impact legs INSIDE, the PF half completed at 1.518e-2); row 2.3b LANDED (the `a_ih_pnew` leg, dwelling after prices), row 2.3 CLOSED; row 2.4a LANDED (the export-deflator family, inert), 2.4b (T14) OPEN and scoped. NEXT: row 2.4b under its own prereg, reading BOTH PF margin lines (`AU_PQ_NM`, `AU_IH`) as clause 1; then 2.5, then 2.6.** **2026-09-03 night (§1.-297/-298): the audit REVIEWED against L24B (ADDENDUM A1: T1–T20 status, R8/R9 reconciled, per-phase acceptance distances, five ledger rows added); row 2.4b LANDED on its third build (T14: `AU_RP_K`, the `rp_k`/CIT legs at LR gains, financial after prices on two hoists; two aborts in the stage's own controls on the levels' bases and the regressors' end date, both addenda); row 2.4 CLOSED, `cg_k` filed as 2.4c. NEXT: row 2.5 (T15, the business-investment scale object — read `consumption_joint.mod`'s `AU_IB_NM_O` and `au_pac.mod:2147` first; decide on the CES fixed point, not on the leg; `eps_i/IB` at 1.78× certified is the comparator to disclose) or 2.6 (adjudications, cheap PORTs — the one Phase 2 row that does not touch the PF margins); 2.4c (`cg_k`) when the user cost is next opened, all three PF lines as clause 1.** **Later the same night (§1.-299): row 2.5 BUILT as the disclosed rescale and REVERTED on clause 3(b) — T15 is a closure question, not a coefficient; the clause lesson (INVERTED kills only on a CHANGE in `t1b_sign_ok`) is in §6. NEXT: row 2.6 under a prereg carrying the refined 3(b); then the lowest OPEN row whose dependencies are LANDED or RULED (2.4c `cg_k`; 1.9 T20's lag; 2.7 T19's probe; 4b-M8/M9 probes).** **Later still (§1.-300): row 2.6 LANDED — 88 adjudications, the `ABSENT` class (62 rows, asserted by Check C), five inert reporting-only PORTs (0 of 145 legs), UNADJUDICATED 94 → 1, coverage 156. NEXT: the lowest OPEN row whose dependencies are LANDED or RULED — 1.9 (T20's lag, both PF margin lines as clause 1), 2.4c (`cg_k`, all three PF lines), 2.7 (T19's probe), 4b-M8/M9 (probes); Phase 3 (3.1/3.2) once Phase 2's open rows are landed or filed.** **Later still (§1.-301): row 1.9 LANDED — T20's lag on both live targets, 133 legs moved, INSIDE 16 → 15 / TOTALGAP 109 → 110 attributed, both ZIMIC wedges down. NEXT: row 2.4c (`cg_k`, the last non-credit user-cost term, all three PF lines as clause 1 — it takes UNADJUDICATED to 0), then 2.7 (T19's probe), 4b-M8/M9; then Phase 3.**

# §3 ⭐⭐⭐ DIAGNOSED, AND THE NEXT STAGE IS PRICED. **START AT §3.2a.**

## 3.0 ⭐⭐⭐ THE ANSWER — MEASURED ON A PRODUCTION RUN (§1.-272). **START HERE.**

`eps_tot_perm`, the certified `cpi_inflation_qtr_pp` leg. ⛔ **That leg is production's `pi_au`**
(`make_shock_csvs.m:22`), which `au_pac.mod:2293` builds as a **FOUR-COMPONENT aggregate**.
Decomposed on a production run (**residual ~1e-17 — this IS production's equation**):

| term | Q1 | Q2 | Q3 | Q4 |
|---|---|---|---|---|
| **food** (w 0.17) | **+0.1055** | +0.0426 | +0.0153 | +0.0040 |
| **energy** (w 0.07) | **+0.1335** | +0.0347 | +0.0040 | −0.0025 |
| rent (w 0.065) | −0.0000 | +0.0003 | +0.0003 | +0.0003 |
| **core** (w 0.695) | **−0.0424** | −0.0394 | −0.0325 | −0.0264 |
| **`pi_au` = the certified leg** | **+0.1965** | +0.0381 | −0.0130 | −0.0246 |

⭐⭐⭐ **THE ENTIRE Q1 SPIKE IS FOOD AND ENERGY. CORE IS NEGATIVE AT IMPACT.**

⭐⭐⭐ **AND `pi_au_core` IS `pi_c` — THE EQUATION THE TWIN MODELS** (identical at Q1-Q4:
−0.0610, −0.0568, −0.0468, −0.0380). The twin's `AU_CPI` (`prices.mod:915`) is `pi_c`-shaped and
has **no food, energy or rent component at all** (`AU_PI_AU*`: **zero occurrences** in
`consumption_joint.mod`).

⇒ **THE TWIN IS NOT WRONG-SIGNED ON THE OBJECT IT MODELS. THE PARITY LEG HAS BEEN COMPARING THE
TWIN'S CORE-SHAPED CPI AGAINST PRODUCTION'S HEADLINE.**

## 3.1 ⭐ WHY THREE STAGES FAILED — ONE SENTENCE

`theta_rer` (§1.-263), the `AU_PI_M` composite (§1.-266) and the `pi_c` full port (§1.-268) each
added legs to the twin's **single blended CPI**, i.e. to **CORE**. Production's core is **negative
at impact and stays negative**. ⇒ **THEY REFINED THE CORE WHEN THE GAP WAS IN THE COMPONENTS**,
and the peak statistic could not improve whatever they did to it.

## 3.2 ⛔ THIS CORRECTS §1.-270, AND THE CORRECTION IS NARROW

§1.-270 named the **mining VA deflator** as the missing impulse. The probe separates the legs:
- ✅ **`piQ` @Q1 = +1.1888**, reproducing the certified `gdp_deflator_inflation_qtr_pp` **exactly**
  (`d(p_Qm_level)` @Q1 = **+10.19**). **§1.-270 HOLDS for the GDP-deflator leg.**
- ⛔ **`pi_c` @Q1 = −0.0610**, dominated by the **import** leg at **−0.0612**, and the mining
  deflator **never reaches the CPI** — production ensures it: `piQ_dom` (`:2347`) is *"pQ_level
  EXCLUDING the mining slice (export prices households never pay)"*.

⇒ **STAGE 1 (§1.-271) is a faithful, clean port that explains `piQ` — but its stated MOTIVATION
named the wrong leg.** The port is sound; the story attached to it was not.

## 3.2a ⭐⭐⭐ **STAGE 3b IS THE HEAD OF THE LADDER, AND IT IS ONE LINE.**

> ⛔ **2026-09-03: BUILT, MEASURED (+0.2317 @Q1 against +0.1965 @Q1 on the acceptance leg), AND REVERTED on the
> `eps_pibar_au/RER` clause-3 kill (§1.-287). Everything below is CONFIRMED by that battery; it lands on ruling R8.**

✅ **STAGE 2 (§1.-273)** built the FOOD and ENERGY components. ✅ **STAGE 3a (§1.-274, battery
AG2)** built `AU_PI_C`, `AU_PI_AU_CORE` and `AU_PI_AU` — **the whole aggregate** — `endo 358
(aux 68) | exo 121 | param 713`, **coverage 144 → 146**, `PILOT ALL PASS`, **136 legs IDENTICAL**,
guards 16/17. **The twin now HAS production's `pi_au`.**

### THE REMAINING STEP

```
  [name='AU_CPI']
  diff(log(AU_PQ)) = AU_PI_AU/100 + res_AU_PQ_C;     // was the pi_c-shaped RHS
```

⭐ **That is STAGE 3b.** It makes the twin's CPI **the same object** as the certified
`cpi_inflation_qtr_pp` leg for the first time in the programme.

⚠⚠ **IT CARRIES *TWO* REPAIRS, NOT ONE, AND ITS ATTRIBUTION MUST SAY SO.** Besides the aggregate,
`AU_PI_C` fixed a **second object mismatch**: the twin's `AU_CPI` wrote its AR term as
`au_pc_rho*diff(log(AU_PQ(-1)))` — **lagged HEADLINE** — where production's `pi_c` writes
`rho_pc*pi_c(-1)`, **lagged CORE**. That repair is built and inert; **it lands with 3b.**

⛔⛔ **WHAT TO PRE-REGISTER, AND WHAT NOT TO PROMISE.**
- It is the **first NON-INERT stage since §1.-268** and **should move legs**. `0 legs moved` would
  mean the repoint did not take.
- ⛔ **It makes the OBJECTS MATCH; it does NOT promise the MAGNITUDE.** The components carry their
  own coefficients and `AU_P_QNM_L` remains a ruled SUBST. **Pre-register it as an OBJECT REPAIR**,
  report `eps_tot_perm/cpi_inflation_qtr_pp` as **a measurement, not a success criterion**, and
  expect the verdict **re-adjudicated** rather than automatically won.
- ⛔ **Kill clause 3 stands unchanged.** **Budget for a revert:** three of this session's five
  stages reverted, and each produced a finding worth more than the code (§6).
- ⚠ `res_AU_PQ_C` **refits** against the new law — expected, and `PQ1-F` re-derives it.
- ⚠ The `b_ECM_pc` CPI-level leg stays **absent** (§1.-268 built and reverted it). `pi_c` is
  pinned **PARTIAL** with that debt named; **3b is not the place to re-open it.**

## 3.3 ⚠ THE TRADE-OFF ANY FUTURE STAGE MUST DECLARE

The same three changes that ruin the ToT→CPI leg **monotonically repair** the standing
`eps_pibar_au/policy_rate_ann_pp` sign miss: baseline **−0.055211** (37 % of cert) → §1.-266
**+0.073137** (49 %) → §1.-268 **+0.137017**, error **0.0135**, **91 % of certified**.
⇒ **the twin's CPI chain binds both, and they pull in OPPOSITE directions.** A stage must say
which side it is buying. ⛔ Not a claim of cause — each stage changed three things at once.

## 3.4 ✅ WHAT IS BUILT, VERIFIED AND LIFTABLE — DO NOT RE-DERIVE ANY OF IT

- ⭐ **The STEP 2 reordering** (equation in `imports.mod`, history in `prices.m` upstream of its
  consumers): `WALL 1` `2.941e-01 → 6.708e-09`. Recipe in §1.-266(11) and §1.-268.
- ⭐ **The `pi_c` construction**: `p_C_star_level`, `p_C_level`, the `b_ECM_pc` leg, the
  `AU_PI_M` → `AU_PI_M_NE` repoint, with **CC-1..CC-9 ALL PASS** and the EC disequilibrium exactly
  **0.000e+00** at launch. **The construction is sound; the economics refused it.**
- ⭐ **`AU_P_C_L` takes the ECM-ZERO-AT-LAUNCH base**, not the family launch-zero (§8.3).
- ⭐ **The `theta_rer` fold** (`AU_RER_PQ_GAP`, `au_pq_rer`, the `/100` bridge, the PAC-grammar
  proof) in `research/model_build/dd_twin_port/e_level_2026-09-01/PREREG_PHASE_C0_THETA_RER.md` §5-§8.

## 3.5 ⭐ A STANDING FIDELITY FINDING, INDEPENDENT OF ALL OF THE ABOVE

**The twin's CPI reads the WRONG IMPORT OBJECT.** Production's `pi_c` (`au_pac.mod:3063`)
multiplies `omega_pc` by **`pi_m_ne`**; the twin's `AU_CPI` multiplies `au_pc_omega` by the
**composite `AU_PI_M`**, still a frozen varexo — so 21.62 % of the twin's core CPI weight moves on
nothing. **The mismatch is NARROW and that is why it reads as an error, not a convention:**
production's `pi_ib` (`:3067`) and `pi_ih` (`:3070`) *do* read the composite and the twin's
`AU_PI_IB` correctly follows them. ⛔ **Real, and it must NOT be landed alone** — §1.-268 measured
that it moves the acceptance leg the wrong way.

---

# §4 THE REST OF THE LADDER

## ⛔ PHASE C STEP 3 (`theta_rer`) HAS MOVED — IT IS NOW PART OF §3's JOINT STAGE

It is **no longer a separate rung**. §1.-263 and §1.-266 measured that `theta_rer` alone and
`pi_m` alone flip the same leg the same way, so they are scoped together in §3. The lift-verbatim
material stays in `research/model_build/dd_twin_port/e_level_2026-09-01/PREREG_PHASE_C0_THETA_RER.md` §5-§8.

## PHASE E — `pi_ih`. ⛔ **A FULL PORT, NOT A "DROPPED LEG"**

There is no `AU_PI_IH` at all; `pi_ih` is `UNADJUDICATED`, blocker
`UPSTREAM:p_IH_level,p_IH_star_level,piQ`. Needs `AU_PI_IH`, `AU_P_IH_L`, `AU_P_IH_STAR_L` at
`rho_pih = 0.356`, `beta_pih_m = −0.0318` (**negative** — a sign no magnitude gate catches),
`omega_pih = 0.9626`, `b_ECM_pih = 0.07`. ⭐ STAGE A's `AU_P_QNM_L` is exactly what
`AU_P_IH_STAR_L` needs, so the marginal cost is **one equation plus one accumulator**.
⭐⭐ **AND STEP 1 SETTLED ITS OPEN DECISION:** `alpha_pih = 0.256` is live and material, and PHASE C
STEP 1 already ruled the `piQ` substitution — **`100*diff(log(AU_PQ_NM))`, non-mining VA inflation,
the narrower of the two** (§1.-264(4)). **Reuse that ruling; do not reopen it.**

## PHASE F — THE REST OF THE TRADE-PRICE FAMILY

`p_X_star_level` (`au_pac.mod:3074`), `p_X_level` (`:3077`) and `pi_x` (`:3080`) read `piQ` and `p_oil_aud_level`.
⭐ `p_oil_aud_level = p_oil_usd_level + e_level` (`:2653`) — **the twin has `AU_P_OIL_USD_L`
(`mining.mod:445`) and `AU_E_L`**, so this is the same shape as STEP 1's `AU_P_FUEL_AUD_L` and
should be cheap. Regenerate the inventory and **read the blocker column** before scoping.

## PHASE D — STANDING WORK, NO PERMISSION NEEDED

- **D1. `S4:beta_ct` — scoped and MAPPED, not executed.** ⚠⚠ Read `twin_structure_pin.txt` first:
  `AU_HH_YPOT` is built from **potential output, a capacity trend and `AU_G`** — **none of them
  consumption** — and `AU_G` error-corrects to a **supply-side** target, so it sits **outside** the
  fiscal loop. ⇒ **the only feedback path is the long, slow capital chain.** A de-drift probe
  perturbs a channel reaching the 15.4× fiscal amplifier only via the capital stock: **a null is
  weak evidence and a positive needs its transmission shown. Design it to discriminate or it costs
  two batteries and settles nothing.** ⭑ One mechanism is largely refuted (`w_nm_g = 0.577098`
  leaves `AU_HH_YPOT` comfortably positive). ⛔ **`beta_ct` stays ZERO and Check X stays OPEN until
  measured.**
- **D2. The 28 Check Z DEFECTs — EIGHT corrected, SIX of them FALSE about the live model.**
  ⭐ **THE PATTERN TO GREP FOR IN THE REMAINING TWENTY: a verdict saying *ABSENT* where the truth is
  *DOMINATED*, *SUBSTITUTED* or *WEAK*.** The model to copy is `eps_g/business_investment_pct` —
  *"the accelerator DOMINATES its weak rate channel"*, a relative-strength claim **citing a
  measurement**. ⚠ Where no measurement exists, **say so** rather than inventing a cause.
- **D3. The RDP.** Check U is green; keep it that way — the dimension triple appears in
  `documentation/rdp/sections/S02_overview.tex` and **goes stale on every stage that lands.**

---

# §5 PROTOCOL

**One stage at a time. ONE MATLAB AT A TIME.** Batteries in the background, polling the `.done`
token — **ABORT lines first, then the `[mm-dd HH:MM]` STAMPS.**

⚠⚠ **A `.done` FILE IS NOT PROOF THIS RUN PRODUCED IT.** `stat` the token against `date`.
⚠ **`pgrep -f "run_step.sh <TAG>"` MATCHES YOUR OWN MONITOR SHELL.** Poll the `.done` mtime.
⚠ **A REPORT OLDER THAN THE BATTERY DID NOT RUN IN IT.** Check every stamp.
⭐ **AND THE FASTEST REAL CHECK IS A TOKEN DIFF AGAINST THE LAST GREEN BATTERY:**
```
diff <(sed -E 's/\[[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}\]/[S]/' dd_twin/C2R.done) \
     <(sed -E 's/\[[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}\]/[S]/' dd_twin/<NEW>.done)
```
On 2026-09-02 this reduced a whole landing battery to **two lines** — the dimension triple and
Check W — which is what made "nothing else regressed" a **measurement** rather than an impression.

**Any edit to `blocks/`, `data/`, `simulation/` or `twin_baseline`** ⇒ **full battery + coherence
probe + `diff_legs` against a BEFORE snapshot + the full guard sweep.** A `run_step.sh` is
**~12 min**; **budget for three** — the first two find your own mistakes. (2026-09-02 spent four
across two stages, one of which reverted.)

⭐ **BEFORE SPENDING A BATTERY — COMPILE-CHECK THE BLOCK AND SYNTAX-CHECK THE `.m`:**
```
cd dd_twin/blocks && matlab -batch "addpath('<dynare>/matlab'); dynare('prices','nopreprocessoroutput','notime')"
matlab -batch "r=checkcode('dd_twin/blocks/prices.m','-string'); disp(r)"
```
⭐ **AND READ THE PREPROCESSOR'S "not used in the model" WARNING** — a new parameter appearing
there means no equation reads it. On 2026-09-02 its **absence** was the first evidence STEP 1's
ten parameters were live.
⛔⛔ **NEITHER PROVES THE EQUATION REACHED THE JOINT MODEL — see §8.1.** `build_joint` reads the
**cherrypicked artefact**, which only the block's `.m` regenerates.

⚠ **Trap 63:** `dd_twin/data/dbase_updated.mat` can be TRUNCATED by a single-block check **and by
a mid-pilot abort**, and it is **gitignored**, so `git status` stays clean. ⇒ **after any
single-block check OR any aborted/killed battery, a `git checkout` is NOT enough — run a full
battery.** (Paid again on 2026-09-02 when `C2A` was killed mid-run.)

**Preserve at every landed commit:** PILOT ALL PASS · the three BGP walls · the guard sweep with
every failure adjudicated · `Z`'s set not growing unadjudicated · `X` justified · **TOTALGAP/INSIDE
at 100/11**.

**Every new document** opens with `python3 dynare/aux/model_facts.py --stamp`.

**At budget end:** rewrite **this file** from the state you actually leave, update evidence packs
**by ADDENDUM not by edit**, update MEMORY, and **commit + push per LANDED stage, on the green
state, with the register entry in the same commit.** ⭐ **Leave the next session a file whose §1 is
true.**

---

# §6 HOW TO RUN A STAGE — THE PREREG DISCIPLINE

⭐ **PREREG FIRST, BEFORE ANY EDIT** — `research/<topic>_<date>/PREREG_*.md` with a `model-sha1`
stamp, **predictions with bands in the units the instrument reports**, explicit **kill clauses**,
and **at least one control that can be SEEN TO FAIL**.

⚠⚠ **CHECK YOUR CONTROL CAN ACTUALLY SEE THE THING IT TESTS.** Trace it to the line that computes
its verdict. ⭐⭐ **2026-09-02 gave this a sharper form:** STEP 1's `C1-C2` checked an accumulator
law **only over the range its own loop had just written**, so it was **silent at exactly the two
indices that were wrong** — it PASSED while **Check H FAILED on the same two objects**.
⇒ **A CONTROL THAT CAN ONLY SEE THE REGION IT WROTE IS NOT A CONTROL.** Sweep the whole series.

⚠⚠⚠ **AND CHECK THAT A CONFIRMED PREDICTION HAS ONLY ONE EXPLANATION.** A control once predicted
*"0 of 136 legs move"* and **got exactly that, for the wrong reason** — the equations were **absent
from the joint model** (§1.-258(3)). **Ask what else would produce this number.**

⛔⛔⛔ **AND HONOUR YOUR OWN KILL CLAUSE.** §1.-263 built a faithful port, measured it working, and
**reverted it** on a clause written before the data. §1.-265 reverted on `PILOT GATE: FAIL` without
argument. ⭐⭐ **§1.-266 IS THE SHARPEST CASE YET, BECAUSE THE ESCAPE HATCH WAS OPEN:** the stage
moved **60 legs CLOSER to certificate and 55 further**, and flipped **three** signs toward cert as
well as three away — a "net positive, ship it" reading was genuinely available. **The clause says
ANY leg flipping AWAY, not a net count.** ⇒ **A NEAR-BALANCED RESULT IS NOT A LICENCE TO
ADJUDICATE; it is exactly the case the clause was written for.** **Adjudicating past your own kill clause — especially on a SIGN FLIP — is the move §G
forbids.** A stage that trips a stopping condition is **REVERTED, NOT SHIPPED, and the ladder
CONTINUES.** The one case that ends the session: **the revert does not restore the green state.**

⚖⚖ **CLAUSE 3 OF EVERY PREREG FROM 2026-09-03 CARRIES THIS SENTENCE VERBATIM (RULING R8, §1.-288):** ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills. ⚠ Everything else in clause 3 is unchanged and absolute: any sign-licensed leg flipping AWAY kills; a `T1:LOBE-ORDER` flip with `t1b_sign_ok = 1` is pinned OPEN, a `T1:INVERTED` flip kills (§1.-286's lesson, clause 3(b)). ⚖ **Refined at §1.-299 (2026-09-03, carried FORWARD from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a clause-3(b) kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers, not a kill. Every prereg from row 2.6 carries this sentence in its clause 3(b).**

⚖⚖⚖ **DRIVER LESSON (§1.-321, 2026-09-05, beside row 2.5's refinement above):** *A §2 prediction about a clause must QUOTE the clause, whole. Row 2.5's refinement is TWO sentences and the second one is a qualifier, not a gloss: the non-kill path requires `t1b_sign_ok` already 0 **AND a FRAGILE lobe ratio ≥ 0.95**. Quoting half a refinement is how a kill clause gets narrowed after the measurement — the exact post-hoc move R13-P rejected. Paste the sentences into §4 verbatim, then score each flip against the pasted text with the ratio printed beside it.*

⭐⭐⭐ **M3 LESSON, NORMALISATION (§1.-322, 2026-09-05, beside the two lessons above):** *Normalisation of record is per-battery, not per-repo: `shock_battery.m`'s fixed +1.0 pass-1 trial is the wrong idiom for `eps_g`, whose arm is normalised by `equivalence_battery.m:110-155`'s step-down ladder (the host is nonlinear at 1.0; P66) — re-implementing the first cost two probe runs, and the tell that you have the right one is the pass-2 scale reproducing the battery's logged +0.0145819 to ratio 1.0000.*

⭐⭐⭐ **M3 LESSON, MATLAB TEXT CONTROLS (§1.-322, 2026-09-05):** *In MATLAB `regexp`, `.` matches newline, and `strsplit` collapses an EMPTY field by default: a control that greps a multi-line report with `.` silently spans lines, and one that splits a csv row with `strsplit` drops an empty column and shifts every later one — two runs lost to false FAILs; anchor patterns with `[^\n]`, split with `split`, and assert the field count against the header.*

⚖⚖⚖ **DRIVER LESSON (§1.-324, 2026-09-05, beside row 2.5's / L34A's / M3's lesson lines above):** *A stage that pays its own acceptance test can still be killed by legs it never named. Two rules follow. (i) A new channel with a large LR gain must have its decomposition PRE-STATED on every shock class it can reach — this one was measured on the two shocks the stage's findings lived on (`eps_pibar_au`, `eps_g`) and killed on two it never decomposed (`eps_ustar`, `eps_pop_bar`), both PERMANENT, the very class the spec's own history-base disclosure said the 8.889× gain would amplify. (ii) A §2 prediction that embeds a clause reading is scored against §4's text applied to the MEASURED numbers, never the predicted ones: P8 pre-committed "REVERT (ratio 0.66 ≪ 0.95)" and the ratio measured 0.9967 — the same asymmetry as L34A's P9, in the opposite direction. Quote the clause, then print the ratio beside the flip and read them together. (iii) Read the instrument's own log for a verdict transition. A `diff_legs` ratio tells you a leg moved, not which class it left; the INSIDE roster is printed in `*_equiv.log` and diffing it takes one pass. Twice now an adjudication has inferred the INSIDE deltas and been wrong both times.*

⭐⭐ **M4 LESSON (§1.-328, 2026-09-06):** *When two candidate owners are fed by the same upstream object, the cumulated (ρ-weighted) decomposition plus a leg-removal arithmetic separates them and the flow shares do not — at Q8 both rlong and pi_dom look decisive, and only removing rlong at the certified quarter shows it alone restores the sign.*

⭐⭐ **4c-H5 LESSON, THE BOUNDARY-vs-OBJECT CLASS (§1.-341, 2026-09-07):** *Splitting a statistic at a boundary is not splitting it into its objects.* The row was told to report two objects and reported two windows; because the boundary was chosen to match the rule (T−2) rather than the object, the "interior" window kept catching the terminal object's shoulder and showed the object of interest at one horizon in four. When a decomposition is meant to name objects, print each object at its own identifying coordinate — here a fixed quarter, stationary in T — beside the window maxima, and check the decomposition at the horizon where the two objects are furthest apart, not at the one where the answer looks tidy. Corollary: a prereg's "what else would produce this number" line is not decoration — this row's fired, and it is the only thing that turned a clean-looking table into a disclosed partial delivery.

⭐⭐⭐ **3.8B LESSON, THE HALF-PAIR CLASS (§1.-340, 2026-09-07):** *A decomposition table that prints a term's two halves side by side will be read as one half if the reader is looking for a single number.* ARM P printed `own*` beside `net*`; they cancel; and three documents in a row — a register entry, an adjudication and an adopted ruling — quoted the `net*` coefficient as production's behaviour and built a repair on it that would have moved the leg AWAY. **When a printed pair cancels, print the RESIDUE too**: the number a reader wants is almost never one column of a pair. The save came from briefing the analyst that "(C) NOT PORTABLE is an acceptable answer and I will act on it" — an out that costs nothing to offer and here cost a wrong stage.

⭐⭐ **4c-H4 LESSON, THE WANDERING-ARGMAX CLASS (§1.-337, 2026-09-06):** *A statistic that takes a max over a path can silently change which OBJECT it is reporting.* The hybrid's hump is the max of a decaying terminal excursion and a fixed interior feature at Q135; nothing in the rule, the report or the pin said which one any given number was, so a whole classification hinged on their crossing point (about T = 250). When a summary statistic is an argmax, print its argument's IDENTITY, not only its value and quarter — and when two candidate objects exist, report them separately rather than letting the max choose. Corollary, twice in one day: derive a comparison wall from the PRECISION OF THE SOURCE you compare against, never type one.

⭐⭐ **3.8 LESSON, THE DEGENERATE-COMPARATOR CLASS (§1.-336, 2026-09-06):** *A probe that prints a comparison must be made to prove it is comparing two DIFFERENT objects.* Row 3.8A's P8 line read the twin's own C5 reproduction target as the certificate, so it printed `twin − cert = −0.000000` on both shocks — which reads as a perfect match, not as an instrument failure. A zero difference is the same string whether the model is right or the comparison is degenerate. Every comparator line needs a printed provenance for EACH side (the file and column each number came from) and a control that fails when both sides resolve to the same source.

⭐⭐ **4b-M6 LESSON, THE SLOW-ANCHOR CLASS (§1.-334, 2026-09-06):** *A forward PV with a slow anchor is a 400-quarter object, not an equation. Test its BASELINE, no-shock fixed point in a standalone probe before the landing battery — this stage did, and spent one probe instead of one battery to learn that the horizon, not the port, is the binding constraint. Corollary: a probe that aborts before its own controls has bought a failure but not a diagnosis — build the report-only path in from the start, and restore any file the probe rewrites in an `onCleanup`, because MATLAB segfaults at teardown after a PF abort and the end-of-script restore never runs.*

⭐⭐ **M6 LESSON, THE LOCAL-FUNCTION/SENTINEL CLASS (§1.-335, 2026-09-06):** *A probe built from a template must carry the template's LOCAL functions and must list only names the dbase actually stores. Run 2 died because `cq_run_norm_arm` was called but never copied across from `m5_twin_cpi_perm_probe.m:562-607`; run 1 died because the sentinel list named two endogenous variables and two `varexo` that the 369-column dbase does not carry. Both are one-line template-transfer defects that cost a full compile-and-solve each, and both are detectable before the run — grep the probe for every function it calls, and intersect the sentinel list with the dbase's stored names, rather than with the equation's variable list.*

⭐⭐ **4c-H1 DRIVER LESSON (§1.-329, 2026-09-06):** *Three instrument traps in one week, all cheap to test and all fatal to a control's meaning: (i) a MATLAB `.*$` regexp matches **across newlines** — the third occurrence since M3 §1.-322; use `[^\n]*`; (ii) a negative control seeded from a previous solve's guess is not cold and can never fire — build it from the guess-free base options (`pf_monetary_irf.m:184`); (iii) `isequal(NaN,NaN)` is **false**, so a struct-identity control over a field that is legitimately NaN reports a difference that does not exist — use `isequaln`. Corollary from C2: a spec can predict a number the object cannot produce; when a control fails, ask whether the predicate is well-posed before touching the code.*

⭐⭐ **4b-M7 LESSON (§1.-330, 2026-09-06):** *A control that can only be passed is not a control: the drift synthetic passed under BOTH index conventions and hid a one-quarter error for three runs, while a single pulse — whose closed form has a DATE — caught it at machine precision; when you build a negative control, ask what path would make it fire.*

⭐⭐ **M5 LESSON (§1.-332, 2026-09-06):** *A printed comparator with no PASS flag is not a control, and it will print the wrong object for as long as you let it.* ARM L's `(AU_PI_C − au_piss_au)` line survived ten instrument amendments and a full digest because nothing computed a verdict from it — the same probe's `AU_S_GAP+AU_S_BAR` line, which did carry a flag, was correct to 3e-16. Every comparator a report prints gets a flag and a floor, or it is deleted; and the same defect then silently set P7's denominator, which is how one unflagged print becomes a falsified prediction you nearly believe for the wrong reason.

⭐ **A REVERT IS NOT A DEAD END — IT IS A DIAGNOSIS.** PHASE B aborted (`PHB1`), was diagnosed, and
landed next battery (`PHB2`). STEP 2 died on an **ordering** defect that is now fully specified in
§3.3. **Diagnose, then rebuild; do not abandon.**

**Snapshot `dd_twin/parity/equivalence_legs.csv` before any edit** and `diff_legs.py` against it.
⛔ **Expect guards to fire. Each is right to.** Across 2026-09-01/02, Checks **S, F, T, V, U, C, H**
and **Z** each caught a real defect in a stage's own work. **Adjudicate in the pin with a reason —
and where the guard is right, FIX THE CONSTRUCTION, NOT THE PIN** (§1.-264(5)).

---

# §7 COMMANDS

```
zsh dd_twin/aux/run_guard_sweep.sh                        # 17 guards, the list is in CODE
zsh dd_twin/run_step.sh <TAG>                             # full battery + coherence + sweep (~12 min)
matlab -batch "run('dd_twin/probes/run_pf_battery.m')"    # the PF half alone
zsh dd_twin/run_block_check.sh <block> <TAG>              # ⚠ then a full run_pilot (trap 63)
python3 dd_twin/aux/diff_legs.py <before.csv>             # snapshot equivalence_legs.csv FIRST
python3 dd_twin/aux/make_coverage_inventory.py            # regenerate; then read the blocker column
python3 dd_twin/aux/check_cherrypick.py --negative        # replays the real A1A2 defect
python3 dynare/aux/model_facts.py --stamp                 # front matter for a new doc
python3 dynare/aux/model_facts.py <param>                 # PRODUCTION values — never grep the .mod
```

⚠ **MATLAB is not on PATH:** `/Applications/MATLAB_R2026a.app/bin/matlab`.
⚠ **Dynare:** `addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab')`.
⚠ **MATLAB segfaults at TEARDOWN after a PF run** (§1.-66) — **the exit code is not the verdict;
the report token is.**

---

# §8 TRAPS — `research/model_build/dd_twin_port/TRAPS_dd_twin.md` 1-66, PLUS THESE

**§8.1 ⭐⭐⭐ RULE 15: A NEW EQUATION'S NAME MUST GO IN THE BLOCK'S CHERRYPICK LIST IN THE SAME
EDIT.** Paid **three** times in `prices.m` alone. Omitted, `aggregate()` resolves the name
**EXOGENOUS-FROM-DBASE** — or drops it **entirely** if nothing reads it — and **every wall passes**
while `diff_legs` reports the *expected* `0 legs moved`. ⇒ **after adding any equation, read the
dimension triple and Check S BEFORE you read the legs.** ⭑ `prices.m`'s **CONTROL A-C7 / C1-C7** is
the local pattern: assert the name is in the `.mod` **and** in the cherrypick list, in the block,
before a battery is spent. ⭐ **This matters MOST for a deliberately inert stage**, whose predicted
result is byte-identical to the failure mode.

**§8.2 ⭐⭐⭐ CHECK THE BASE, NOT JUST THE NAME — SET MEMBERSHIP IS NOT COMMENSURABILITY.** PHASE B
was scoped by verifying every object `e_level` reads **exists**. All did. The port still aborted,
because `AU_S_BAR` sat on a **raw-log base 72.69 pp** off production's SS. ⭐⭐ **STEP 1 hit the same
class from a new angle:** production's SS sets `p_M_ne_star_level = p_M_ne_level = 0`, but PHASE B's
anchor error-corrects `AU_PCM_AUD_L − AU_PQ_NM_CYC` to **`AU_S_BAR`, not zero** — so a launch-zero
seed would have injected a **constant into an ECM**. ⛔ **A base error is invisible to every
DIFFERENCE-reading consumer**, so it sits for months and surfaces at the first **level**-reader.

**§8.3 ⭐⭐ THE TWIN HAS *THREE* LEVEL CONVENTIONS, NOT TWO.** **Launch-zero** for price-level
accumulators (`AU_P_M_L`, `AU_P_IB_L`, `AU_P_QNM_L`); **`au_pcom_norm`** for commodity levels
(`AU_S_BAR`, `AU_NFA_BAR`, `AU_REV_RES_GAP`); and ⭐ **ECM-ZERO-AT-LAUNCH** for a level that is an
error-correction **target** (`AU_E_L`, and now `AU_P_M_NE_L` / `AU_P_M_E_L`). ⛔ **An equation
carrying an ECM term needs the base that puts its TARGET right, which is not its family's.**

**§8.4 ⭐⭐⭐ A RESIDUAL-FREE IDENTITY HAS NOTHING TO ABSORB A FABRICATED QUARTER.** Where a law
cannot be evaluated, the history must be **NaN — never a carried-forward or flat-filled value**.
STEP 1 shipped both and Check H caught them at **exactly two indices** (a pre-launch flat-fill and a
carried terminal NaN). ⭑ `AU_P_M_L`/`AU_P_IB_L` look like a counter-example and are not: their
driver is finite in every quarter, so their carry branch never runs.

**§8.5 ⭐⭐⭐ MECHANICAL ORDERING — AND IT KILLED A STAGE ON 2026-09-02.** A `set_param_value` loop
runs **after** `dynare()`; a report block sits **inside** its `fopen`/`fclose` window.
⭐⭐ **THE EXPENSIVE FORM: a variable captured ONCE into a local (`Mp = dbase.AU_PI_M.data`, line
328) does not see a later `dbase` write.** Any stage that **replaces a series another block already
consumed** must move the *write* **upstream of every consumer**, not merely add it somewhere. **Map
the consumers by grepping `dbase.<NAME>` across all blocks before you write.**

**§8.6 ⭐⭐⭐ THE LHS OF ANY EQUATION BOUND FOR THE JOINT MODEL MUST BE A BARE VARIABLE OR A BARE
`diff`/`log` OF ONE.** `aggregate.m:348` splits on `{'diff','log','(',')','+','-','*','/'}` and
demands one token, so `100*diff(log(X))` yields `{'100','X'}`. **Scale factors go on the RHS.**

**§8.7 ⭐⭐⭐ A PAC EQUATION'S ADDITIVE PART TAKES ONLY `<one parameter>*<one variable>`.** Anything
else is *"Unsupported expression in PAC equation"*. **Fold it into its own variable** and put the
bridge inside the fold's definition. ⭑ Ordinary (non-PAC) equations are **exempt** — STEP 1's seven
carry multi-term RHS legs freely.

**§8.8 ⭐⭐ RENAMING BEATS PINNING WHEN A CLEAN NAME EXISTS.** `dyn_ols` resolves parameter names by
**substring** (Check D). ⛔⛔ **PRODUCTION'S OWN NAMES CAN COLLIDE WITH EACH OTHER:** `b_sr_pm` is a
substring of `b_sr_pm_e`, and `beta0_pm` of `beta0_pm_e` — ported verbatim, the energy leg's
constants would be unreachable. ⭐ **Sweep the LIVE parameter list in BOTH directions
mechanically** (STEP 1's `C1-C6`), never by eye.

**§8.9 ⭐⭐ A NEW LEG CAN BE LIVE IN ITS EQUATION AND MOVE NO IRF — DIFFERENT CLAIMS.** And an
INERT-BY-DESIGN stage is a legitimate design (§1.-251): it makes the *next* stage's attribution
exact. **But never let "0 legs moved" stand as evidence without first proving the equation is in
the model** (§8.1).

**§8.10 ⭐⭐ A PIN THAT OUTLIVES ITS CLAIM IS THE §1.-166 DECAY THE GUARDS EXIST TO CATCH.** ⚠ And
**verify before pruning**. ⭐ **Prose in a block REPORT decays the same way** — `imports.m` carried
*"no ENERGY import twin ... one aggregate twin series"* which STEP 1 made false. **Grep your own
block reports for claims your stage just falsified.**

**§8.11 ⚠ THE OLD ONES THAT STILL BITE.** **56** build regexes by concatenation, never `sprintf`;
write MATLAB through a *quoted* shell heredoc. **35/41** a block compiles against its OWN `.mod` —
a foreign read needs a `varexo` declaration in the reading block **even though its owner
cherrypicks it**. **40** two unit classes (percent vs fraction), every bridge **visible**.
**58** a guard that refuses your port **is the finding**.

---

# §9 NON-NEGOTIABLES

Mark every claim `[stated]` / `[inferred]` / `[assumed-absent]`, and **do not let an inference wear
a measurement's confidence.**

⛔ **`dynare/` IS READ-ONLY.** ⛔ **Closed items stay closed** (register §5): `theta_cost=0`,
`lambda_hyst=0`, `kappa_nfa=0`, `theta_dem` LOCKED, `alpha_c_r=0` **load-bearing**, the imposed +1
PV restriction, the insulated belief VAR, the hand-rolled m=1 MCE recursion.
⛔ **`ln_Leff_cyc` IS REFUSED** (§1.-254(3)). **The refusal is the deliverable.**
⛔ **NEVER TUNE INTO A COMPARATOR BAND.** **Test: does a gate script compute a pass/fail flag from
it?** If it is only *printed beside* a number, it is a comparator.
⛔ **Never impose a stylised fact against a significant estimate** — and never the reverse.
⛔ **Do NOT unseal the parity record on your own initiative** — a register decision (§1.-257).
**Check W is currently FAILING BY DESIGN.**
⛔ **The human commits** unless asked otherwise; subagents leave the tree dirty and report.

⭐ **A guard firing on your change is the guard WORKING.** Adjudicate it in the pin **with a
reason**; never silence one. **And where it is right, fix the construction.**

⭐ **Correct your own errors in place and keep the wrong version visible.** The most useful records
of 2026-09-01/02 are a **refuted driver claim** (§1.-264(1)), a **prediction confirmed for the wrong
reason** (§8.1), a **recommendation killed by its own control** (§1.-259), a **faithful port
reverted on its own kill clause** (§1.-263), a **vacuous control exposed by a guard** (§1.-264(6))
and a **prereg prediction corrected before its own battery** (§1.-264(7)).

⭐⭐ **PREFER A PROBE SWITCH TO AN EDIT — AND A CLONE TO A PROBE SWITCH.**

**The one thing that would waste the next session:** re-opening PHASE B, the `s_bar` base, the
PHASE C data question, STEP 2's two scoping questions, **the §3.3 reordering** (proven, `WALL 1`
`6.708e-09`), or **`theta_rer` as a standalone leg** (killed twice over, §1.-263 and now §1.-266
from the other side). **All settled — §3 carries every one of them.**

⭐ **Read §3. The measurements are DONE (§1.-269/-270); §3.2a carries the priced next stage.** Pre-register
it with the same kill clause, and **be willing to lose it**: if the joint stage also flips
`eps_tot_perm/cpi_inflation_qtr_pp`, the `piQ` EC is the missing third term and that is a scoping
result worth having, not a failure.
