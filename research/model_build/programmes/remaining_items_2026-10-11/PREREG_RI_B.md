<!-- model-sha1: 56c8b9d48061c84f53dbf2abc77d57aa986effd7 | repo-head: c415a4dc | flags:  | written: 2026-10-11, BEFORE apply_RI_B.py ran on any tree -->
# PREREG RI.B — the forward UIP present value without its slow anchor (MCE and HY)

## §0 What the diagnosis measured (evidence `evidence/ri_b/`, all on the record 56c8b9d48061)

- **R0** (`ri_b_rer_legs_T200.txt`, reproduces the LR3 eps_pibar_au RER row exactly: −0.07010/−0.05498/−0.02757 at Q100/160/200): the
  late RER of every transitory arm is 94–100 % the S_GAP law's **NFA leg** (`au_s_nfa`·100·NFA gap through the AR(0.775) filter); the NFA
  stock's own persistence is 1 − θ + χ(i+tp)/100 = 0.98175. `au_s_nfa` is UNIDENTIFIED in the dd model's own data (the NFA gap is
  identically 0 on history, financial.m C-37c, R36); the reference's direct comparator puts the long-run loading at +0.050 (se 0.050)
  against the model's 100α = 0.084 (§5.36) — neither the value nor zero is rejected. **This row does not touch it**: the R0 tail is the
  NFA stock's own slow mode, whose long-horizon paths are R205's RULED use limit (matrix row 6). That ruling is not re-opened.
- **MCE** (`ri_b_mce_legs_mce_eps_i.txt`, W2's own experiment — the transitory +100 bp of `pf_gates_auspac.m:97-125`): the late RER is
  **126–153 % the forward UIP PV's anchor leg** (`AU_PV_ANCHOR_UIP = 0.995·anchor(−1) + 0.005·diff`, ported from the reference's
  `rho_pv_anchor`, "calibrated, disclosed"); the NFA leg offsets −14 to −50 %. RER late/peak (W2's statistic) **4.827e-02**. This is the
  carrier of CN1 v3's W2 kill (`PE_MCE_AU_IB_M` 2.49e-02, §1.-786): any host that reads the RER inherits it.
- **Tier 0, scratch clone, a diagnostic knob on the UIP anchor's ρ only** (`anchor_variants_chain.log`; the clone control reproduces the
  live report line for line): ρ = 1 (anchor inert) RER late/peak **2.544e-03**, NFA late/peak 0.031 (record 0.268), the cyclical FX
  response STRONGER (RER −0.880 @Q8, −0.352 @Q20; record −0.801, −0.245); ρ = 0.98 late/peak 1.246e-02 (still above 1e-2), the cyclical
  response WEAKER (−0.609 @Q8) with a +0.19 depreciation lobe @Q60. These were measured BEFORE this prereg; the exact build is measured
  again below and only its numbers decide.
- **Why the anchor can go on this model:** it was built (reference, §1.-46-era entry at register line ~5760) to stop PARKED components of
  the priced argument becoming permanent wedges under permanent shocks. On the dd model the UIP differential is already net of the
  inflation target (`AU_I_AU = AU_I_GAP + AU_IBAR + AU_PITAR_EFF`) and parks at ≤ 0.003 pp_ann on every walled permanent arm (LR1/LR2/LR4,
  `lr_neutrality_report.txt`); it parks materially only on the REPORT-only LR5 arms (eps_tot_perm MCE +0.17 pp_ann). That LR5 case is the
  reference's own defect class (its eps_tot_perm R1−R0 GDP wedge was −0.78 before the anchors) and is a side test below.

## §1 The build (`apply_RI_B.py`, one anchor in `auspac/model/build_joint_mce.m`)

`AU_PV_I_UIP = (1−b)·(diff − AU_PV_ANCHOR_UIP) + b·AU_PV_I_UIP(+1)` → `(1−b)·diff + b·AU_PV_I_UIP(+1)` in every FIN-ON forward build (MCE and
HY). `AU_PV_ANCHOR_UIP` stays declared and defined, unread by the PV (the `AU_PV_ANCHOR_U` precedent): the forward variable sets and every
solver map are unchanged. **Battery key:** `consumption_joint_mce.mod`, `consumption_joint_hyb.mod` (one line each); `consumption_joint.mod`
(R0) must stay byte-identical (blob 56c8b9d48061). No estimate, residual, history or launch normalisation moves.

## §2 The statistics, computed exactly as named

- **PURPOSE P1:** the RER's W2 ratio under W2's experiment in MCE = mean |dRER| over Q186–190 / max |dRER| over Q1–200 (dRER = shocked −
  no-shock of AU_S_GAP + AU_S_BAR), from `tools/ri_b_mce_legs.m` on the built clone. **Control (measured): 4.827e-02. Bar: ≤ 1.0e-2**
  (W2's own wall; the control fails it by 4.8×).
- **CONSTRUCTION C1:** the clone's R0 joint blob = 56c8b9d48061; `diff` of the clone's MCE and HY files against the record's shows the
  AU_PV_I_UIP line only. Fail = STOP.
- **SIDE S1 (W2 on the existing hosts):** every walled PE state's late/peak ≤ 1e-2 in the battery's `pf_gates_auspac` (record: all ten
  pass, largest 2.58e-03). A failure is a KILL (D5).
- **SIDE S2 (the LR rows):** the mini (default four arms + eps_pibar_au + eps_i) with no new kill-class row; then the clone's landing
  battery D0: no NEW failure in any regime. The LR3 eps_pibar_au MCE/HY RER and NFA rows and the eps_i MCE/HY NFA rows (pinned, FAIL
  MOVING) are REPORTED before/after; a row that worsens beyond the R96/R99 caps is a KILL (the scoreboard's own rule).
- **SIDE S3 (the reference's defect class):** LR5 eps_tot_perm, MCE and HY, `AU_YER` and `AU_NFA_GDP` dev@T against the record
  (record MCE/HY GDP dev@T read from the record battery's report at the run). A move of |ΔGDP dev@T| > 0.05 (R67's tolerance) in either
  regime is a **STOP for adjudication** (not landed without the principal), whatever D0 says (LR5 rows are REPORT, so D0 cannot see it).
- **SIDE S4 (the rest of the battery):** D1 solves, D3 class signs (no loss), D5 every PF wall; D2/D2′ cells and the comparator sentinel
  REPORTED (the forward monetary FX cells will move: Tier 0 says the cyclical response strengthens — direction stated, magnitude not
  predicted).
- **Not predicted:** the HY numbers (measured only in the battery); the size of any LR row move; the eps_tot_perm long-run moves.

## §3 Chain

Clone (`tools/ri_b_clone.sh`): rsync clone (auspac, data, the whole archive, the comparator folder and the research folders the pilot
reads) → `apply_RI_B.py --root` → pilot (gate ALL PASS) → C1 → P1 (`ri_b_mce_legs` in the clone) → mini → the full landing battery in the
clone (`run_step_fast.sh RIBC1`). Live (`tools/ri_b_live.sh`) only on clone NO KILL and S3 inside: apply, pilot (blobs equal the clone's),
Check RC, mini, landing battery (R97: cite the clone's verdict when the battery key is identical), guard sweep, the landing examples,
the comparator sentinel; then the hand acts. On a KILL or STOP: nothing on the live tree changes; the clone evidence is recorded.

## §4 What this row is NOT

Not a change to the R0 model, the NFA leg, `au_s_nfa`, θ_nfa, the NFA stock's dynamics, or R205's ruled limit; not a change to the other
forward-PV anchors (`AU_PV_ANCHOR_U` is already unread; the term-structure PV is the 40-q EH average); not CN1 (RI.C runs only if this lands).
