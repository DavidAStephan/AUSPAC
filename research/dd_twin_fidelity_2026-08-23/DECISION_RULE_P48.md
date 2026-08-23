# DECISION RULE P48 — STAGE 3: the consumption fidelity port, under the §1.-136 ruling

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: e74c964f62c3 | repo-head: c81d1a27 (CLEAN, working tree carries §1.-136 prose + P47 deliverables) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

**PRE-REGISTERED BEFORE ANY EDIT OR RUN.** Successor to `DECISION_RULE_P47` (scored in its §5 /
register §1.-136(5); **not** edited). Governing rulings: **§1.-136** (full fidelity first; build
both blocked states) and the seal protocol (driver §5).

## §0 WHAT THIS RULE GOVERNS — one block, every fidelity dimension, measured

Port the **consumption** block to production fidelity and measure the battery. Five edits, one
block, in one pass (they are one economic object — production's consumption block — and
per-edit battery runs would burn the seal protocol five times for readings the attribution
harness can decompose anyway):

- **E1 — the companion (the centrepiece).** Replace the perceived diagonal AR(1) laws in
  `blocks/consumption.mod`'s `var_model` with **production's belief-VAR laws, state-mapped**
  (source: the live `b_*` block, `au_pac.mod:2075/:2097/:2106/:2103` + belief `tau_PAYG` AR;
  values READ from `model_object.json`, never typed):
  - `AU_Y_GAP` ← `b_yhat_nm` law: `lambda_q`, `−sigma_q*(AU_I_GAP(-1) − AU_PI_GAP(-1))`;
    the `delta*b_yhat_us` and `phi_g_belief*b_g_gap` legs are **DROPPED, disclosed** (no
    companion counterparts; their production h-shares are 0.6 %/0.4 %).
  - `AU_I_GAP` ← `b_i_gap` law: `a1_i`, `a2_i*AU_I_GAP_LAG(-1)`, `alpha_i_belief*AU_PI_GAP(-1)`,
    `−beta_u_belief*AU_U_GAP` (production writes `100*b_u_gap`, fraction; twin `AU_U_GAP` is
    already percent — the visible bridge is **no** ×100, and the script asserts the algebra).
  - `AU_I_GAP_LAG` ← identity member `AU_I_GAP(-1)`.
  - `AU_PI_GAP` ← `b_pi_au_gap` law: `lambda_pi_belief`, `kappa_pi_belief*AU_Y_GAP(-1)` (the
    four-sector combo is the aggregate gap by `def_yhat_au` — exact in the aggregate, industry
    distribution lost, disclosed); `alpha_pc/beta_pc_m/gamma_oil` legs DROPPED, disclosed.
  - `AU_U_GAP` ← `b_u_gap` law: `rho_u_gap`, `okun_coeff*(w_okun_m+w_okun_nm+w_okun_nmk)*100*AU_Y_GAP`
    contemporaneous (×100 = fraction→percent bridge, visible).
  - `AU_YH_RATIO` — already production's law (§1.-51); unchanged.
  - **`AU_TAU_PAYG_GAP` — NEW state** (ruled): belief law `rho_tau_PAYG*(-1)` + `res_c_taupayg`.
- **E2 — the target gains production's missing legs** (`au_pac.mod:2140`, `rho_c_aux = 0`):
  the direct cyclical-income leg `a_c_y` mapped onto `AU_Y_GAP` with a factor **derived from
  compiled production weights** (formula recorded in the script beside the read), and
  `a_c_PAYG*AU_TAU_PAYG_GAP`. Both become `pac_target_info` components (ll). The wealth/HtM
  legs (`a_c_w` 0.119, `beta_cl` 0.513, `beta_ct` 0.273, `beta_cp` 0.094) read states the twin
  does not carry — **NOT ported, recorded for stage 5**.
- **E3 — host speeds ported** (§1.-136 strikes the bar): `au_ecm_pac_consumption` ← `b0_c`
  0.2006 (was 0.1293 native), `au_hh_cor_pac_L1` ← `b1_c` 0.01 (was −0.0985 native); short-run
  legs: `b3_c*AU_Y_GAP` ADDED (0.0265); **`b2_c` NOT added — it is 0, CLOSED NEGATIVE
  2026-08-18, principal-directed**. Native values archived in the block report (`ARCHIVED
  NATIVE:` lines) before overwrite.
- **E4 — the pv-anchor weights re-derived** from the **ported** companion's F matrix (same
  `w' = (1−β)e'(I−βF)^{-1}` machinery, now over the full mapped state vector).
- **E5 — the driver** `blocks/consumption.m`: companion `sur` estimation of gap-state AR(1)s
  **replaced by ported set_param_value** (tagged PORTED for Check V); host NLS replaced by
  ported values; trend drift/AR and target constant **stay natively estimated** (form-required
  objects with no production counterpart — the disclosed exception); `AU_TAU_PAYG_GAP` series
  built recursively on the dbase like `AU_YH_RATIO`; cherrypick set gains the new state's law.

**Then**: rebuild joint (`build_joint.m`), re-export `twin_model_object.json`, run the battery
(**`rb3a_probe` FIRST**, then PF battery, gates, parity, shock battery, attribution), under the
seal protocol (§3 below). Production is **not** edited, **not** re-run (anchor verified this
session). One stage, one rule, every number read before re-freezing.

## §1 PREDICTIONS

- **P48-A.** The minted `h_pac_consumption_*` parameters gain **nonzero cross-state entries**
  (e.g. the `AU_I_GAP` component loads `AU_PI_GAP`/`AU_U_GAP`), killing §1.-97's "every
  cross-state h exactly zero" **for this block**.
- **P48-B ⭑ (the one I genuinely do not know).** Whether parity-1's consumption **phase**
  verdict moves at all. §1.-125 measured it class (C) — *unreachable at any EC speed in
  range* — with the diagonal companion; the ported companion + ported b0_c is exactly the
  configuration never yet measured. A null result stands as a finding either way.
- **P48-C.** Parity-1 consumption **magnitude** moves toward certified (the |twin ÷ certified|
  ratio on the consumption leg falls). Direction predicted, size not.
- **P48-D.** Every **TIER-1 structural wall holds**: SANE, nominal, reversion, `fx_ok`,
  WALL T7, PF `relres` walls at unchanged `TOL_REL` — the port raises the EC speed toward a
  value production itself runs stably.
- **P48-E.** Check V: ESTIMATED count falls, PORTED count rises, UNTAGGED stays 0. Check X
  gains **no new OPEN** — `AU_TAU_PAYG_GAP` ships with its driver (`res_c_taupayg` exo).
- **P48-F.** Check U / Check I will fire on the RDP's twin dimension claims (129/47/240 moves)
  until the paper's §2.7 numbers are refreshed — **expected, and the fix is the paper, not
  the guard.**

## §2 KILL CLAUSES — symptom only

- **K1.** Preprocessor or mint failure on the ported companion, twice with different
  approaches → **S-4** (a third attempt needs a ruling).
- **K2.** Any TIER-1 structural wall fails post-port → **stop and diagnose. No wall is
  widened, re-scoped or deleted** (driver non-negotiable 1).
- **K3.** The minted h comes out with **all cross-state entries still zero** → stop and
  diagnose (the port did not take; do not proceed to the battery).
- **K4.** A PF solve fails its per-equation stopping rule or `relres` wall → stop and
  diagnose; **`TOL_REL` is not touched** (§1.-112 pinned it).
- **K5.** Any battery token moves that §3 did not pre-register → **S-1**.
- **K6.** `freeze_parity_record.py` accepting a write **while `SEALED: yes`** → stop: the
  guard itself is broken (its refusal is the working state).

## §3 SEAL PROTOCOL — pre-registered expected effect on every token

Worth breaking the seal for: §1.-136 is the ruling this experiment executes, and criterion 2
of the driver cannot be met without moving battery numbers. Unsealing is a deliberate edit to
`MANIFEST.txt`'s flag, made only after the block rebuild succeeds and before re-freezing.

| token | expected |
|---|---|
| PF PHASE-0 PROBE | **PASS retained** (numbers inside may move) |
| PF PHASE-2 PROBE | **PASS retained** |
| PF PARITY (monetary) | **MOVES** — Tier-1 walls PASS retained; Tier-3 comparator count may improve |
| PF E2/E3 | **ALL WALLS PASS retained** |
| PF GATES | **may move**; any change attributed |
| PILOT GATE | **UNCHANGED** (design2 mint units untouched) |
| PARITY 1 | **MOVES — the primary readout** (consumption legs) |
| PARITY 2 | **ALL WALLS PASS retained** (T7 untouched) |
| PARITY 3 | **WALLS PASS retained** |
| CUTOVER PACKAGE | **ALL WALLS PASS retained**, contents updated |
| RB3A PROBE | **UNCHANGED — KILL at K2** |
| SHOCK BATTERY (stage-1 token) | **MOVES** (counts re-measured) |
| PHASE ATTRIBUTION (stage-1 token) | **MOVES** (re-run; consumption chains re-attributed) |

Guards: T PASS retained (claims re-verified against the new compiled twin) · U — may fire on
stale exhibit numbers, refreshed not silenced · V PASS with class shift (E5) · W — FAILS
between unseal and re-freeze **by design**, PASS after · X — `AU_PIW_GAP` 2 OPEN retained
(untouched, stage 4), no new OPEN · Y PASS retained.

Any deviation from this table is K5 → S-1.
