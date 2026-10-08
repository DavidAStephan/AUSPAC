<!-- model-sha1: 8234b53d3a9392df8ef3697b71ffbb3510f90bbf | repo-head: 2e55f7e | flags:  | written: 2026-10-08 | written 2026-10-08 BEFORE apply_DB5_6.py ran anywhere | R198 (§1.-749) R198a (§1.-755) | STANDING_CLAUSES sha 1b94706e7502 -->
# Pre-registration: DB5.6 — the real wage moves from the employment belief hat's live law to the employment TARGET (class form, R198/R198a)

## §0 The object
Today (`consumption_joint.mod:2549`) the product real wage `AU_RW_L` reaches employment only through the live law of the belief hat,
`AU_N_HAT = 0.743·AU_N_HAT(−1) + nlive·[(1−θ_h)·0.257·AU_Y_GAP(−1) + au_n_rw·AU_RW_L(−1)] + …`, `au_n_rw = −σ(1−ρ) = −0.1379` (N1.14b/N1.15,
R92), written at the joint level by `apply_live_n_target.m`. The class puts the real wage in the TARGET LEVEL, contemporaneously, at −σ
(FR-BDF wp736 eq. 55, σ = 0.53; ECB-MC eq. 34). **This row writes** `AU_N_TARGET = AU_N_O + au_n_hat_w·AU_N_HAT − au_nlive·au_ces_sigma·AU_RW_L`
(σ = 0.5366, the model's own CES elasticity, DERIVED) and removes the hat's `au_n_rw` leg; the gap and population legs of the hat stay. The
long-run elasticity of the target to the real wage is −σ in both forms; the row changes WHEN it arrives (at once, not through an AR(0.743)
state lagged a quarter). The belief companion (`employment.mod:255`) never carried the leg, so **nothing is re-minted or re-estimated**;
`HOLD_N` (DB1.4) stays and is inert. In MCE the hat's form loses the rw leg and the target term is referenced to the no-shock path
contemporaneously (`X_AU_RWREF0`, the 10.2r/N4.3 pattern); HY inherits the base. The target term has no expectation component (`AU_RW_L`
is not a companion member): the EC acts on it, the expectation does not forecast it — the (2c) pairing class, DISCLOSED, not this row's to
change (adding the real wage to `esat_n` would change what AUSPAC's expectations ARE, `employment.mod:248-254`).

## §0b Construction note, after the first clone (2026-10-08 12:56–13:09; BEFORE read (a); the row's own normalisation, not a result)
The first clone built and passed its pilot, and the Tier-0 no-shock read showed the DP2c class the memory warns of (IR8.2): the baseline's
launch-gap D_n = AU_N_TARGET − log N at the launch quarter evaluates the new target term on the RAW launch real wage (+0.0672, RW1c's
Drw) while the projection reads it REBASED to zero (rwshift), so D_n read −0.0403 against the record's −0.0042 (the difference −σ·Drw =
−0.0361 exactly), the launch state and add-factor shifted the target +3.6 % above launch employment, and unemployment dove −2.4 pp by h3
and overshot +0.9 pp by h8 (`evidence/db5/clone_chain_db56.log`, `evidence/probe/db56clone_eps_i`; the 8-quarter Tier-0 grid had hidden it
— the T0 tool now prints h1..h12). **Fix, part of the build:** `apply_live_n_target.m` declares `au_n_rwT = 1` in the T form, and
`auspac_baseline.m` adds `+σ·Drw` to D_n when that flag is set (a NEW LEVEL TERM IS NORMALISED ON THE PROJECTION so it cannot move the launch
gap). **Its control:** the clone's baseline must print `D_n raw −0.0403 → −0.0042`, the record's own D_n to print precision (the dbase
target at launch differs from the record's by exactly the term). The first clone's dumps are kept as the before-normalisation record; every
Tier-0 number below is re-read on the normalised clone.
**Second clone (13:19–13:33), the D_n normalisation alone:** C-Q1 now reads 0.000 / −0.0004 % / +0.0003 % (inside the old bars), but the
first twelve quarters still swing: unemployment +1.4 pp above the record at h2 and −0.8 pp at h6, because the init HISTORY of `AU_N_TARGET`
(the live equation evaluated on the dbase) carries the RAW launch real wage while the rwshift block rebases the real-wage STATE by −Drw on the
whole history — the host reads a −3.6 % gap at Q1 (`AU_N_TARGET(h0)` 2.2191 against log N 2.2552). **Second part of the fix:** the target's
init history is shifted by +σ·Drw with the real-wage state (BL1b's whole-history pattern), so Q1 reads the record's launch gap. Control: the
clone's `AU_N_TARGET(h0)` must equal the record's to 1e-3 and the h1..h12 unemployment path must sit within ±0.1 pp of the record's. The
second clone's R198a ratio read 0.507 (the first 0.489): the purpose test is read only on the normalised clone.

## Build
`apply_DB5_6.py [--root <auspac dir>] [--dry]` (15 anchors, each asserted once; sentinel `ROW DB5.6`; six files, the fifth and sixth being `auspac_baseline.m` and the flag): `apply_live_n_target.m` legs
`ygap_rwT`; `build_joint.m` / `build_joint_pf.m` default `ygap_rwT` (`AUSPAC_NLEG=ygap_rw` recovers the control); `build_joint_mce.m`
recognises the T base; `pf_solve_auspac.m` fills `X_AU_RWREF0`. First in a scratch clone (`tools/db5_6_clone.sh`: clone + `data/`, apply,
pilot, T0 vs the live tree, recalibration, T0 re-read, the four R0 dumps, `tools/db5_6_lobes.py`, mini), then verifier read (a), then live.

## What this row touches (the battery key)
`auspac/model/{apply_live_n_target,build_joint,build_joint_pf,build_joint_mce,pf_solve_auspac}.m`, `auspac/parity/auspac_baseline.m` (the D_n normalisation); through the pilot the three joints
(`AU_N_TARGET`, `AU_N_HAT` live laws; `au_n_rw` leaves the parameter set — Check MJ/J zero-set ratchets will show a REMOVED name, adjudicated
here as the row's own act), the model object, the calibration file after recalibration. No block file, no `.inc`, no data.

## Reachable shocks (§0 0.4): every arm that moves the product real wage
All of them: eps_pQ_nm (the price shock LOWERS the real wage → the target RISES at once; row 12.7's kill ran through this leg, §1.-450: five
D3 signs lost, four on eps_pQ_nm — named first), eps_s, eps_g, eps_i, eps_wdr, eps_eff_bar, eps_tp, eps_c, eps_pibar_*, the cost-push and
productivity comparator families. Nothing is local; every class-table cell and every LR arm is reachable.

## STOPs (a failed NAMED STOP reverts the row; clauses by reference, STANDING_CLAUSES.md sha 1b94706e7502)
1. **STOP P1:** `PILOT: ABORTED` or PILOT GATE not ALL PASS (clone or live). **STOP B:** the MCE or HY joint fails to build or to solve the
   mini's arms (the T-base recognition in `build_joint_mce.m` is new code; its control: `AUSPAC_NLEG=ygap_rw` must still build the record's
   MCE form byte-identically on the record tree — printed in the clone log).
2. **STOP HOLD:** any ESTIMATED line in any block report moves against the record (no block file changes, so none may).
3. **STOP P2 / P4:** Check H FAIL after the pilot; recalibration then Check RC not PASS.
4. **STOP P6 (mini `run_mini.sh DB5_6`, clone and live):** a NEW kill-class LR row, or any arm not SOLVED, in any regime.
5. **The landing battery `run_step_fast.sh DB5L1`:** D0 (new kill-class row), D1, D3 and D5 by reference. **D3 named:** eps_pQ_nm GDP (AGREE−),
   dwelling (AGREE−), policy rate (AGREE+), RER (AGREE+), unemployment (SPLIT, reported); eps_s unemployment (AGREE+, all three regimes —
   R198a: MCE/HY must KEEP the class sign); eps_g and eps_i unemployment (R198's side condition: no D3 loss). **D2:** no NEW OUTSIDE on any
   banded cell (R198's side condition; a NEW outside is a STOP for this row, stricter than the standing disclosure ratchet). D4 ordering a
   disclosure. **STOP P7:** `pf_phase2` not PASS or the PF gates not ALL WALLS PASS.
6. **The purpose test (R198a):** on the landed model's R0 eps_s dump (`db5_6_lobes.py`, the dump's h1..h40), the opposed-lobe ratio
   |min dU| / max dU must read **≤ 0.50**; the control reads 0.729 on blob 8234b53d3a93 (`evidence/probe/db1_4blive_eps_s`). Read in the clone
   first (a clone reading above 0.50 STOPS the row before any live apply).
7. **Clause 4 (controls):** the T0 script's two models compile and every peak is finite; the lobe tool prints both records; the MCE control
   of item 1.
8. **C-EQ / C-CT:** the six landing examples after the battery.

## REPORTED (not STOPs)
- **C-Q1 (Tier 0 in the clone, before and after recalibration; R198a as R195):** the no-shock path to Q200 (GDP, consumption, investment,
  employment, prices, unemployment) clone − record, with the C-Q1 numbers printed; the launch unemployment swing (now +0.78 pp) re-read.
- The four named arms' R0 peaks (GDP, consumption, business investment, dwellings, VA price, real wage, market employment, unemployment).
- The HY and MCE eps_s unemployment peaks from the class table.

## What the row may not do
Change any block file, estimate, mint, or value; alter the EC form (§1.-74) or the belief VAR's membership; touch the hat's gap or population
legs; type a coefficient (σ is read from the supply block); land outside the T form if the contemporaneous term fails the backward solve — the
lagged fallback is a NEW row with its own prereg, not a silent edit.

## Hand acts if it lands
re-pins (lr, three-regime); class table (battery); regime and R89 tables; DISCLOSURES line 1 (unemployment), a new line for the pairing
(target term without an expectation component) and the launch move; KNOWN_LIMITATIONS §3 line 4 (the opposed lobe) restated; the model
description (employment row); diary pin and parity re-freeze; Check MJ/J ratchets for the removed `au_n_rw`; declaration Amendment 8 note;
register entry (heading cites R198a, R92/N1.15 as the superseded placement, §1.-450 as the named risk); REVIEW §3.4 labour finding marked;
ledger DB5.6 LANDED; then ONE T3 phase close for DB1.4 + DB5.6.

## If it fails
A STOP reverts the clone (nothing on the live tree) or the live apply (`git checkout` of the five builders and the calibration file, the pilot
re-run to blob 8234b53d3a93), and DB5.6 ends DISCLOSED with the test and the numbers (the opposed lobe −0.26 pp at h15 stays disclosed).

## §5 Adjudication (2026-10-08 13:50, three clones; register §1.-756)
P1 PASS; STOP-B control PASS (the record form rebuilds the record blob exactly); the two normalisation controls PASS (D_n −0.0042, the launch
target equal to the record's); HOLD trivially PASS (no block changed); P6 PASS (one standing FAIL, none new); C-Q1 reported (inside even the
old bars). **Item 6, the purpose test, FAILS: 0.511 > 0.50.** By the prereg's own words a clone reading above 0.50 STOPS the row before any
live apply. **Verdict: STOP.** Nothing on the live tree; DB5.6 ends DISCLOSED unless the principal rules otherwise (the bar is the
principal's, R198a; the agent does not re-judge it). Findings carried into the register: the launch-normalisation class (two fixes, both
exact-controlled), the price-shock employment amplification (2.5×), monetary unemployment moving toward its band.

