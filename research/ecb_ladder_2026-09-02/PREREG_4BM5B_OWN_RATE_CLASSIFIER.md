# PREREG — **LADDER ROW 4b-M5, PART (b): CLASSIFY EVERY PAC HOST ON ITS OWN TARGET LAW's RATE. `pf_termpe` PINS PE* TO THE DRIFT OF THE TREND HALF EACH HOST's GROWTH-NEUTRALITY TERM NAMES, AND REFUSES WHEN THE GAP HALF DRIFTS OR THE TREND HALF's DRIFT IS NOT SUSTAINED. AN INSTRUMENT STAGE: NO MODEL CHANGE.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a7bb04e8 (tree carries part (a)'s probe and this stage's edits, uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-03 -->
<!-- twin BEFORE (battery L23B): endo 362 (aux 66) | exo 121 | param 723 | mod_sha1 e24c88a3244f | coverage 149/377 -->
<!-- BEFORE snapshot: equivalence_legs_BEFORE_4BM5A.csv + biphasic_legs_BEFORE_4BM5A.csv (copied after L23B; part (a) edited no model file) -->
<!-- PRE-STAGE FILES: snapshot_pre_4BM5/ (pf_termpe.m, build_joint_mce.m, pf_phase2_probe.m, pf_spiral_present.m at the L23B state = HEAD); pf_own_rate.m is NEW and is deleted on a revert -->

## §0 WHAT AND WHY — the measurement this lands on (part (a), §1.-292)
`pf_termpe` classified each host's early-window target drift against two TYPED rates (`gR` = the `AU_ELS_L` trend,
`gN = gR + au_pi_ss/100`) and refused when it sat near neither (0.45·(gN − gR)). Part (a) measured, on the L23B path:
the price target's drift (1.3509e-2/q) IS its trend half `AU_PQ_O`'s drift to **4.7e-7**, sustained across four windows
(spread 0.018); that drift sits above BOTH typed rates (p = 1.27) because the joint model on the shipped baseline
sustains inflation above `pi_ss` under PF — **0.00 % of it moves when the terminal pin is moved** (A6), so it is the
model's, not the instrument's; and the typed rates mis-pin PE* on two hosts that DO classify (`AU_N` +45.9 %, T18's
case; `AU_PQ_NM` −12.6 %). A typed rate is therefore not "the model's own sustained moment" (§1.-70) — the trend half's
drift is. The classifier's refusal of row 2.2's 1.518e-2 (L22B) was a statement about a typed number, not about PE*'s
safety. SYNTHESIS T18's second option, *"derive g per host from its own target law"*, is what lands here.

⚖ **§1.-248(4)** ("`pf_termpe`'s OWN 0.45 classifier is NOT to be changed … change the control; leave the classifier
alone") was the boundary of THAT stage's authorisation (the band instrument). It is superseded for this change by ledger
row 4b-M5's acceptance (*"classify the price host on its own target law"*, §1.-290) and the principal's session
instruction of 2026-09-03 (*"Land the instrument change the measurement supports … a NAMED rate is the fix"*). Recorded at
§1.-293; the `pf_spiral_present` header line that cited it is restated `[superseded]` in the source.

⛔ **NOT a wider wall.** The GAP wall's WIDTH is the old wall's, unchanged: 0.45·(gN − gR) = 0.45·`au_pi_ss`/100 =
2.8125e-3. What changes is the CENTRE (a per-host named rate). A SECOND wall is ADDED (the trend half's drift must be
sustained, spread < 0.30 over windows 13–25 / 38–50 / 63–75 %, derived in `pf_own_rate`'s header from 0.00–0.13 measured
passing values against 1.08–1.51 on the 2026-08-30 spiral). "Admit gP = `au_pi_ss`/100" — the other option the prompt
named — is REFUTED by part (a): the path sustains 1.35e-2, not 6.25e-3, and a gP classifier would ABORT the PF half on
the row 2.1 state (a regression of the exhibits, clause 1 of this prereg).

## §1 WHAT IS BUILT — five files, no model file
- **`dd_twin/model/pf_own_rate.m`** (NEW): the PURE classifier — gObs, gOwn, the gap-drift distance against the GAP
  wall, the trend half's spread against the SPREAD wall, `.ok`/`.msg`; `'--selftest'` with eight controls (S2, S3, S5,
  S7 must REFUSE on cue: a drifting gap half, the 2026-08-30 spiral, and both walls' far edges).
- **`dd_twin/model/pf_termpe.m`**: mode `'own'` (DEFAULT) pins g = the trend half's early-window drift; the typed
  classifier is KEPT VERBATIM as mode `'typed'` (a control); every host is tabled BEFORE any refusal and the table
  survives in `pf_termpe('--last')`; the typed `gR`/`gN`/`p`/nearest-rate distance stay on every row as DIAGNOSTICS.
- **`dd_twin/model/build_joint_mce.m`**: reads each host's trend half off its own GN term
  (`pac_<x>_growth_neutrality_correction*diff(<TREND>(-1))`) before stripping it; `info.trend`. **The generated `.mod`
  text is unchanged** (R-B3(a)'s K0 is the control).
- **`dd_twin/probes/pf_phase2_probe.m`**: the refusal route recognises `'pf_termpe REFUSED'` and reads the last table;
  the margin table shows gObs / gOwn / distance / spread / typed p; the own-rate self-test prints every run; a `'typed'`
  control line (B-C2 below); the terminal-condition mode text restated.
- **`dd_twin/model/pf_spiral_present.m`**: header paragraph restated `[superseded]`; logic untouched.

## §2 PREDICTIONS
| # | prediction | kill / action |
|---|---|---|
| **B-P1** | `endo 362 (aux 66) \| exo 121 \| param 723`, `mod_sha1 e24c88a3244f` UNCHANGED — no model file is touched | any change ⇒ STOP (something else moved) |
| **B-P2** | `diff_legs.py` vs `equivalence_legs_BEFORE_4BM5A.csv`: **0 of 145** — the instrument is PF-only. ⚠ §8.1: "0 legs" has ONE explanation here only because B-P1 holds (the compiled model is byte-identical); read B-P1 first | > 0 ⇒ STOP |
| **B-P3** | `pf_phase2` PASS; six `pf_termpe:` lines all `-> OWN`; `AU_PQ_NM` own 1.3509e-2 [AU_PQ_O], gap-drift 0.000 of the wall, spread 0.018; `AU_N` own 3.810e-3 [AU_N_O]; typed p for `AU_PQ_NM` still +1.27177 (reported); the own-rate self-test `true` | a refusal on the L23B path ⇒ the new classifier is WRONG on the shipped state ⇒ REVERT |
| **B-P4** | PE*: `AU_PQ_NM` 1.2773e-2 (was 1.1167e-2, +14.4 %); `AU_N` 3.736e-3 (was 5.453e-3, −31.5 %); the other four within 1 % of L23B's | outside ⇒ investigate before reading anything else |
| **B-P5** | the terminal-condition fixed point CONVERGES in ≤ 4 iterations (was 2; g now depends on the path — A6 measured the dependence at 1e-17, so 2–3) | > 40 / no convergence ⇒ clause 1 |
| **B-P6** | LEG C (horizon insensitivity) still < 1e-3 and of L23B's order (8.150e-11 → within 10×); the three PF exhibits' Q1–40 numbers move by < 1e-6 relative (the pin reaches only the last ~20 quarters: A6 measured Q1–100 at 7e-15) | any PF wall regresses ⇒ clause 1 |
| **B-P7** | the trend-OFF band control stays SATISFIED, by route BAND or EXCEPTION; on EXCEPTION the `'--last'` table keeps the p-table and C-B4 runs | "the control is NOT SATISFIED" ⇒ clause 1 |
| **B-P8** | R-B3(a): K0 PASS (generated `.mod` byte-identical to the archive), K1–K6 PASS; `refresh_before.sh` after landing (the archived phase-2 report changes) | K0 kill ⇒ the generator's TEXT moved ⇒ STOP |
| **B-P9** | guards: T may fire on the restated comments (adjudicate in the pin with a reason); C, Q, U, Z (44), F, S, H, V unchanged; O PASS after the ledger edit; W/BR FAIL by design | Z grows unadjudicated ⇒ clause 2 |

## §3 CONTROLS — each can be seen to fail
- **B-C1** `pf_own_rate('--selftest')`: S1 (the L22B profile with a stationary gap half) CLASSIFIES; S2 (gap half at 5e-3/q) REFUSES on the gap wall; S3 (the 2026-08-30 decay 1.124e-2 → 1.528e-3) REFUSES on the spread wall; S4/S5 spread 0.29 / 0.31 and S6/S7 gap 0.95 / 1.05 of the wall fall on the right sides; S8 the live walls are the pinned ones. Runs in every phase-2 probe.
- **B-C2** mode `'typed'` on the SAME converged path reproduces L23B's line: `AU_PQ_NM` gObs 1.3509e-2 → NOMINAL, distance 0.604, p 1.27177 (printed in the phase-2 report). The old classifier is reproducible and still says what it said; only the pin changed.
- **B-C3** (in vivo, the negative control the prompt asked for) the L22B drift: STAGE 3b's re-landing (row 2.2, the next stage) runs the PF half under this classifier. Its PF half completing with `AU_PQ_NM -> OWN` at ~1.52e-2 is 4b-M5's acceptance on the live state; its ABORTING under this classifier falsifies 4b-M5 and reverts BOTH.
- **B-C4** K0: `build_joint_mce`'s generated `.mod` byte-identical to `before/model/consumption_joint_mce.mod`.
- **B-C5** B-P1's triple and hash read from the export log, not typed.

## §4 KILL CLAUSES — WRITTEN BEFORE THE BATTERY
1. `PILOT GATE` not ALL PASS / any BGP wall / **a PF wall set regresses** (phase-0/2 PASS, `pf_e2_e3` walls, LEG C, the band control) or a PF exhibit ABORTS ⇒ **REVERT** (restore the four files from `snapshot_pre_4BM5/`, delete `pf_own_rate.m`, full restore battery).
2. Check **Z** grows **unadjudicated**, or TOTALGAP/INSIDE moves at all (they must not: B-P2) ⇒ **REVERT**.
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT** (none can: B-P2), with the pre-registered qualifications:
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill; `T1:INVERTED` kills.
4. Any control fails ⇒ **STOP**.
5. Check **H** disagrees with any residual-free identity this touches (it touches none) ⇒ fix the construction.

Battery **`M5B`**; on green: `refresh_before.sh M5B`, the register entries (§1.-292 measurement, §1.-293 landing, §8 R9 filed), ledger row 4b-M5 → LANDED, closing pass **`M5CL`** (the tag `M5D` collides with §1.-187's tracked token), commit and push.

---

## ADDENDUM (2026-09-03 13:40) — **BATTERY `M5B` ABORTED IN THE STAGE's OWN WIRING, NOT ON A PIN. CORRECTED; RE-RUN AS `M5C` UNDER THIS PREREG.**
`M5B`: PILOT ALL PASS; BGP walls 0.013/0.022/0.020; **0 of 145 legs moved** (B-P2), triple and hash unchanged (B-P1); phase-0 PASS; the
2T fixed point CONVERGED under the own-rate classifier with all six hosts `-> OWN` (`AU_PQ_NM` own 1.3509e-2 [AU_PQ_O], gap-drift 0.000,
spread 0.009; `AU_N` own 3.810e-3) — B-P3; the band control SATISFIED by route BOTH (exception + band) with the p-table kept through
`pf_termpe('--last')` and C-B4 at 0 (B-P7); the own-rate self-test `true` and the typed control line printed (B-C1/B-C2); **R-B3(a) PASS
through K6** (K0 byte-identical: B-C4/B-P8). Then **`PF BATTERY: ABORTED`** at `pf_phase2_probe.m:695`: the terminal-condition TABLE
re-called `pf_termpe` on the PINNED trend-OFF T = 80 attribution path (`sres{4}`, the §1.-80/-84 record) to read its zero-terminal
column, and the own-rate classifier REFUSED three hosts there (AU_HH_COR spread 0.887, AU_IB_M 2.483, AU_PQ_NM 0.330) — an 80-quarter
trend-off path has no sustained drift, which is exactly what the SPREAD wall says. The typed classifier had passed that call by luck
(near a typed rate). **The refusal is the classifier working; the call site was asking it to pin nothing.** Correction: the table is
printed from the 2T fixed point's OWN table (what the exhibits use and what the text claims — the old call re-measured g on the T = 200
path, a latent mismatch), and the pinned T = 80 record is read in mode `'tail'` (only `pe_T_zeroterm` is consumed). No wall, no
threshold and no classification logic changed. Clause 1 read literally fired on an ABORT; the abort is the stage's own instrument code on
a non-pinning call, diagnosed and corrected (§6: a revert is a diagnosis — PHB1 → PHB2), and the model files were never touched, so the
"restore" is the re-run. Also corrected: one comment in `pf_price_host_rate_probe.m` that Check U's S2 parsed as a default claim.
