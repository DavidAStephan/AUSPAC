# DECISION RULE P52 — PORT #1: the consumption INCOME OBJECT (production's live `c_hat` income leg)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: fd1ba3158293ea70de260c09a5f3b1e51848f4df (verified = `git hash-object dd_twin/model/consumption_joint.mod` at session start) | repo-head: 0f27270f (§1.-136..-140 committed and pushed at session start on the principal's instruction) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

**PRE-REGISTERED BEFORE ANY EDIT OR RUN.** Driver `research/sessions_archive/NEXT_SESSION_dd_twin_PORT_ORDER.md`
§1 row 1; §1.-140(3) is the finding it pays. Numbering continues from P51.

## §0 THE OBJECT — derived from the compiled model, not restated from prose

Production's LIVE target (`au_pac.mod:2140`):

```
c_hat = … + a_c_y * (ln_QN_cyc(-1) − ln_QN_g(-1) − phi_fo*w_qn_m*ln_QN_m_cyc(-1)) / norm_c_inc + …
ln_QN_cyc = ln_QN_cyc(-1) + (dln_y_star − g_y)                                  (:2371, de-drifted potential, SS 0)
ln_QN_g   = ln_QN_g(-1) + w_gc*w_nm_g*(dln_g − g_g) + w_gi*n_gi*(dln_ig − g_g)   (:2435, tax-financed govt OUTPUT)
norm_c_inc = 1 − (w_gc*w_nm_g + w_gi*n_gi) − phi_fo*w_qn_m = 0.80121340616172    (:1685–1687, chi_inc_norm = 1)
```
(`model_facts.py`: `a_c_y` 1, `w_gc` 0.2, `w_nm_g` 0.577098, `w_gi` 0.04, `n_gi` 0.019174845957,
`phi_fo` 0.7, `w_qn_m` 0.118.)

**What it IS** (the reason, not the shape): the log-linearisation, at production's steady-state
shares, of *private domestic potential income* = aggregate potential − government own-production
output − the foreign-owned slice of mining potential, normalised so a 1 % rise in the private base
moves the target 1 % (`a_c_y = 1`, `/norm_c_inc`). The twin is a LEVELS model, so the faithful
port is the LEVEL object whose log-linearisation production carries:

```
AU_HH_YPOT = exp(AU_YSTAR_L) − w_nm_g*AU_G                  (new identity, consumption unit; w_nm_g READ from model_object.json)
AU_HH_OCOR_L = au_consumption_tar_const + au_hh_ypot*log(AU_HH_YPOT(-1)) + res_AU_HH_OCOR   (au_hh_ypot = 1 IMPOSED, the a_c_y = 1 / norm_c_inc content)
```
replacing `au_hh_dir*log(AU_HH_DIR)` (real labour income `COE/PQ`) — the object §1.-140(3) found
sign-relevant on `eps_g`. The lag is production's (`ln_QN_cyc(-1)`), and the twin has a precedent
for a lagged supply object in an O-target (`AU_IB_NM_O` reads `AU_ELS_L(-1)`).

Measured on the twin's own dbase before any edit: `AU_G/exp(AU_YSTAR_L)` mean 0.1896 (1993Q1–2025Q4),
so the own-production share `w_nm_g·G/Y*` ≈ 0.109 and the private base ≈ 0.89 of potential — next to
production's `1 − w_gc·w_nm_g − w_gi·n_gi` = 0.884 ex-mining. The elasticities production fixes by
`/norm_c_inc` are therefore reproduced by the level form at the twin's own shares (a 1 % rise of
potential with G fixed lifts the base ≈ 1/0.89 %; a 1 % rise of everything lifts it exactly 1 %).

**Deliberately NOT ported here, disclosed (S-3, size-record-move-on):** the `phi_fo·w_qn_m·ln_QN_m_cyc`
slice (weight 0.0826 of the base). It needs a MINING CAPACITY state (production: time-to-build
capital chain, `:2416`) the twin does not carry; that state is natural to **port #2 (mining)** and is
owed there. On `eps_g` it is irrelevant; on `eps_tot_perm` it is part of mining's own ratchet.
Government INVESTMENT (`w_gi·n_gi` = 0.00077) has no twin counterpart (the twin carries no public
GFCF, `build_dbase.m:560`) — dropped, disclosed, three orders below the G leg.

`AU_HH_DIR = AU_COE/AU_PQ` stays in the joint (identities): WALL 1 replication, `brake_loop_probe`,
`scale_map_check` read it. It is no longer read by any target.

## §1 PREDICTIONS

- **P52-A (the acceptance wall).** `eps_g`/`consumption_pct` turns NEGATIVE (production −0.604 @Q13):
  a 1 %-of-GDP G impulse (≈ +5 % of G) moves the base ≈ −0.577·0.19·5/0.89 ≈ −0.6 %, so the target
  falls by about production's own peak, and the DEFECT line retires (verdict becomes INSIDE, NEAR or
  ATTRIBUTED). `DEFECT 14 → ≤ 13`; `consumption-remainder 2 → ≤ 1`; **no unported count rises**.
- **P52-B.** TIER-1 walls hold on every battery item. PARITY 2 WALL T4 is **RESTATED** (not widened):
  it asserted `dlog C_T = dlog AU_HH_DIR_T` because the target was unit-elastic in labour income;
  the target is now unit-elastic in `AU_HH_YPOT(-1)`, so the exact statement is
  `|dlog C_T − dlog AU_HH_YPOT_T| < 5e-3` (same wall, same tolerance, the new object) — the T6
  precedent (§1.-76: a wall written against a superseded target spec keeps passing vacuously).
  T7 (level, 0.01) may MOVE (the OLS fit's end-of-sample residual changes); genuinely unknown.
- **P52-C.** The mint: `h_pac_consumption_component2..7_*` BYTE-IDENTICAL (the companion is
  block-diagonal between the dd trend growth and the gap states, and no gap law changes);
  `component1_*` (the trend) MOVES with the re-estimated `au_hh_ocor_drift`/`au_hh_ocor_ar_L1`.
  WALL 6 verdict unchanged; pv-anchor weights `au_c_tw_*` byte-identical.
- **P52-D ⭑ (genuinely unknown).** The monetary consumption peak (PARITY 1 −0.986 @Q18 vs certified
  −0.728 @Q10) and `eps_pop_bar`/`consumption_pct` (+0.899 vs +1.017, NEAR). The new base rises 1:1
  with potential on a population shock, so P52-D(ii) is expected to move TOWARD certified; direction
  on the monetary peak not predicted.
- **P52-E.** Tokens: PF PHASE-0/2, PF PARITY, PF E2/E3, PF GATES, PILOT GATE, PARITY 2 (`ALL WALLS
  PASS`), PARITY 3 (`WALLS PASS`), CUTOVER PACKAGE, RB3A (`KILL at K0`) — **retained**. PARITY 1 and
  the two stage-1 tokens (SHOCK BATTERY, PHASE ATTRIBUTION) may move in their counts.
- **P52-F.** Twin dims 132/82/50/48/265 → **133/83/50/48/266** (`AU_HH_YPOT`; `w_nm_g`; `au_hh_dir`
  renamed `au_hh_ypot`). Check V: `w_nm_g` PORTED, `au_hh_ypot` IMPOSED, no OPEN.

## §2 KILL CLAUSES — symptom only

- **K1.** Any TIER-1 wall fails (PILOT GATE, PARITY 2 incl. the restated T4 and T7, PARITY 3,
  CUTOVER) → stop and diagnose; no wall touched.
- **K2.** A nominal path fails SANE/nominal bounds or non-reversion appears → stop and diagnose.
- **K3 (driver §1 criterion 2).** The equivalence run RAISES any unported count or CREATES a DEFECT
  → the port is killed at this clause, not explained.
- **K4.** A token outside P52-E's set moves → S-1.
- **K5.** The stage fails twice with different approaches → S-4.

## §3 SEAL

P48 §3 protocol + §1.-139's addition: unseal (reason in MANIFEST) → chain (`run_pilot.m`, never a
block driver) → PF battery → RB3A → shock battery → phase attribution → **re-export the twin object**
→ re-freeze → re-seal → Check W → guards T/U/V/X/Y → equivalence battery → pin DOWNWARD only →
Check Z → RDP S02 dims via Check U → register entry naming every changed token.

Also in this cycle (driver §3): `monetary_irf.m:460`'s stale `b2_c = −0.0137` claim corrected
(live 0, CLOSED NEG 2026-08-18) — a sealed generator, named in the register.
