# PRE-REGISTRATION — S1: THE WDR CAPACITY SEAM (Stage 2, WORKFLOW_dd_twin_PRODUCTION_READY)

<!-- repo-head: 19a136a6 + the §1.-226/-227 session (uncommitted) | twin: endo 317 | exo 109 |
     param 685 | mod_sha1 15cf71c83371 | written: 2026-08-31, BEFORE any S1 edit ran -->

**The standing authorization**: the Stage-2 ladder (`WORKFLOW_dd_twin_PRODUCTION_READY.md` S1,
carried from the principal's M8A ruling *"implement your recommendation"* and the BGP mandate
*"everything growing at our assumed pop+prody rates … to a very small degree of precision"*).
No ratchet pin authorization stands; none is needed — the prediction is ratchets AT pin.

## §1 THE SCOPED MECHANISM — every claim [stated] from code read this session

1. `blocks/supply.mod:477`: `AU_WDR_DD = AU_WDR_DD(-1) + (diff(AU_WDR_L) - au_g_world/100)` —
   au_pac.mod:2470 ported with the constant `au_g_world = 1.299392` (the twin's sample mean of
   dlog(AU_WDR_L), a DECLARED NORMALISATION, `build_dbase.m:591`, one-source via
   `supply_calib.mat`). `AU_WDR_CAP` (AR 0.9, LR gain 1) inherits; `AU_QN_NM_L` reads the blend
   at `au_kappa_xq = 0.24`, `au_chi_wdrcap = 1`.
2. The projection (`twin_baseline.m`, `wdr_window='bgp'` DEFAULT, ruled §1.-84) grows `AU_WDR_L`
   at g_y* = g_EFF('rba') + g_LSUP ≈ 0.556 %/q. So on the projection
   diff(AU_WDR_L) − au_g_world/100 = (0.556 − 1.2994)/100 = **−0.00743/q**: the DD state ramps
   at −0.743 %/q forever, CAP follows, and κ·(−0.743) = **−0.178 %/q** on sector potential —
   the seam probe's measured −0.74 blend drift and −0.178 drag, reproduced by arithmetic.
3. PRODUCTION's analogue is FLAT on the projection: `g_world = g_y` (`au_pac.mod:1198`),
   `dln_wdr = g_world + eps_wdr` (`:2956`), so `ln_wdr_dd` (`:2470`) moves only on shocks.
   Production's potential DOES read the wdr term (`:2482`, `:2425`) — flat absent shocks.
   ⇒ **the twin's drift is a PORTING seam of the F1b/BGP2 class, and the repair is a
   fidelity REPAIR, not a deviation.**
4. The fenced dead ends honoured: `au_g_world` is NOT moved (the §3 28×-harm fence,
   `research/model_build/numerics_bgp/bgp_audit_2026-08-31/FINDINGS_BGP_TRENDS.md` — the history constant is doing a
   job and keeps history potential aligned 0.7549 vs 0.75); the projection of `AU_WDR_L` is
   NOT slowed to 1.2994 (breaks the export share, the very thing §1.-84 fixed); R2-class
   demand closures NOT touched.

## §2 THE DESIGN — §1.-224's lesson executed: one constant cannot serve two regimes

The de-drift RATE becomes the exogenous series **`AU_G_WORLD`** (%/q, the /100 bridge stays
visible in the equation — two-unit-class doctrine):

- `blocks/supply.mod`: `AU_WDR_DD = AU_WDR_DD(-1) + (diff(AU_WDR_L) - AU_G_WORLD/100)`;
  varexo `AU_G_WORLD` added; the parameter `au_g_world` RETIRED from the .mod (its one reader
  is this equation). **exo 109 → 110, param 685 → 684** (S02 dims move in the same session).
- `data/build_dbase.m`: HISTORY `AU_G_WORLD ≡ au_g_world` (the SAME derived constant `wdrdev`
  is built with, in the same scope — the PAIRED history treatment; DD history bit-identical
  by construction).
- `blocks/supply.m`: the `assignp('au_g_world')` replaced by the SEAM ASSERT (dbase
  `AU_G_WORLD` == `C.au_g_world` to 1e-12 at every quarter — BGP2's C1 class); the Check V
  provenance block rewritten for the exo.
- `parity/twin_baseline.m`: new `opts.wdr_dedrift_mode`, **DEFAULT 'bgp'** — on the projection
  the exo carries 100·(gder.AU_EFF_L + gder.AU_LSUP_L), production's g_world = g_y restriction
  on the twin's own derived rate, the SAME sum `AU_WDR_L`'s 'bgp' projection uses, so the
  cancellation is exact by construction. `'sample'` holds the exo at its history constant
  (terminal value — the pre-S1 behaviour, kept as the failing control). INERT unless
  opts.trend (trend-OFF holds every exo at terminal ⇒ bit-identical for free).
  Registered in Check U S2 (`aux/check_twin_irf.py` DEFAULTS + CANDIDATE) in the SAME edit.
- Probes' `resolved:` lines extended to print the new mode.

## §3 PREDICTIONS — written before any edit ran. Battery tag `S1A`.

| # | prediction | band | kill clause |
|---|---|---|---|
| P1 | projection late drift of the CAP blend = 0 (exact cancellation) | \|drift\| < 0.01 %/q | ≥ 0.01 ⇒ the cancellation failed — **REVERT** |
| P2 | g(AU_QN_NM_L) late = the CES-only rate ≈ +0.572; sector-potential wedge \|g − 0.556\| ≈ 0.016 | g in 0.572 ± 0.02; wedge ≤ 0.05 | wedge > 0.05 ⇒ the acceptance failed — stop, report |
| P3 | the seam probe's PB-4 CES arithmetic still closes | gap < 0.01 | ≥ 0.01 ⇒ **REVERT** (the probe's own kill) |
| P4 | coherence walls BOTH still PASS; economy pair moves < 0.02 from 0.0143; honest-VA pair moves \|Δ\| ≤ 0.05 from 0.0644; transition pair \|g(VA)−g(QN)\| SHRINKS from 0.1041 | walls: economy < 0.05, sector < 0.20 | either wall FAILS ⇒ **REVERT** |
| P5 | the parked-gap drift (PB-7) flips sign: +0.0607 → ≈ −0.045 ± 0.035 (first-order −0.043 minus demand feedback) | REPORTED, feeds S7's packet | none — a consequence, disclosed |
| P6 | history + trend-OFF BIT-IDENTICAL (exo ≡ old constant there): pilot WALL 1 PASS; pinned trend-OFF PF rows unchanged; ratchets EXACTLY at pin (TOTALGAP 99, INSIDE 12, Z 36); `diff_legs`: the RBA1 class — value-only moves in trend-ON-derived legs, **0 sign flips, 0 verdict changes** | — | any flip/verdict move ⇒ **STOP-AND-REPORT** (no re-pin; none authorized). Any wall break ⇒ REVERT |

**Controls:**
- **NC-S1 (the control shown to FAIL)**: the seam probe under `wdr_dedrift_mode='sample'`
  reproduces the old blend drift **−0.743 ± 0.02 %/q** — the NC2 pattern.
- **C1**: the paired seam assert (supply.m, dbase exo vs calib constant, 1e-12).
- **C2**: twin_baseline asserts, under trend+bgp, |X0(AU_G_WORLD)/100 − gder.AU_WDR_L| < 1e-15.
- **C3**: recompiled dims exo 110 / param 684 / endo 317; `S02_overview.tex` updated in the
  same session; `twin_model_object.json` regenerated by the battery.

**Predicted leg-move CLASS for the battery** (adjudicate every exception individually): legs
computed off trend-ON baselines move in VALUE at trailing decimals; history-anchored and
trend-OFF legs bit-identical; 0 sign flips; 0 verdict changes; every wall that passed before
passes after; the standing failures (T7 by design, pf_monetary DIRECTION, pf_e2_e3 VOID,
W3e 2 hosts, Check W, Check Z 36, Check X 2) stay exactly as they stand — any of them
IMPROVING is reported, none is claimed.

## §4 NON-NEGOTIABLES CARRIED
`dynare/` READ-ONLY (read only, never run). `theta_dem` LOCKED. The human commits. Kills
recorded as fully as landings; reverts verified bit-identically. Units: every new row states
its unit class (`AU_G_WORLD` %/q; gder.* fraction/q; the /100 bridge visible in the equation).

---

# RESULTS — battery `S1A` (2026-08-31), scored against the table above

| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | blend drift 0, \|.\| < 0.01 | **+0.0000 %/q** (seam probe S1 row) | **HELD EXACTLY** |
| P2 | g(QN_NM_L) 0.572 ± 0.02; wedge ≤ 0.05 | **g = +0.5513 — the point band EDGE-MISSED by 0.0007**; wedge \|0.5513 − 0.5560\| = **0.0048**, from 0.163 — far under the acceptance and 3× better than the predicted 0.016. ⚠ The point miss is MY approximation error, the BGP2-P3 class: I held g(KB_NM) at its pre-S1 0.589 (capital deepening), but S1's collapse of the boom-gap baseline removed exactly that transient — PB-5 now reads 0.5495/0.5576/0.5484/0.5466, "RISING: false", so the CES-only rate fell to ≈ 0.551. The acceptance held; the arithmetic that predicted the point ignored the feedback it was repairing. | **HELD on the acceptance; point MISSED, attributed** |
| P3 | CES gap < 0.01 | **0.0000** | **HELD** |
| P4 | walls PASS; economy Δ < 0.02; VA \|Δ\| ≤ 0.05; transition SHRINKS | **BOTH WALLS PASS.** Economy 0.0143 → **0.0040** (Δ 0.0103, improved 3.6×); honest-VA 0.0644 → **0.0342**; transition 0.1041 → **0.0309**. Every coherence-probe component now sits within 0.036 %/q of g_y* = 0.5560 | **HELD** |
| P5 | gap drift flips, ≈ −0.045 ± 0.035 | **−0.0180 %/q** (in band). And the LEVEL measurement (s1_pq_drift_attribution): mean(AU_YHAT_NM_DEM) over the path **+15.18 % ('sample') → −0.26 % ('bgp')** — the §1.-103 boom-ramp baseline is REPAIRED, not merely tilted. S7's packet input. | **HELD** |
| P6 | history/trend-OFF bit-identical; ratchets at pin; 0 flips/verdict moves; every prior-passing wall passes | Ratchets **EXACT** (TOTALGAP 99 = pin, INSIDE 12 = pin, Check Z 36 standing, same finding classes); `diff_legs` **114 value moves, 0 sign flips, 0 verdict transitions** (the RBA1 class); PILOT GATE ALL PASS; guard sweep 11 PASS + A GREEN + U PASS (after the two Check-U-named prose updates), X 2 by design, W standing. ⛔ **MISSED on one wall: PF PHASE-2 ABORTED** — see below. | **HELD except the PF abort — stop-and-report invoked** |

**The PF abort, measured and attributed (the beyond-predicted-set finding):**
`pf_termpe/pf_bgp_drift` refused to pin `PE*` for host `AU_PQ`: early-window drift
**1.4639e-02** vs gR = 5.5602e-03 (g_y*) and gN = 1.1810e-02 — distance to gN **2.83e-03
against the 0.45·gap wall of 2.81e-03: failed by 0.8 % of the gap.** Consequence: the PF
battery aborted at `pf_phase2_probe:274`, so `pf_monetary_irf` / `pf_e2_e3` / `pf_gates_twin`
did **NOT** regenerate — their `S1A.done` token lines quote 14:57–14:58 STALE files (trap 18,
caught by mtime; the tokens must not be read as this battery's verdicts).
Attribution (`s1_pq_drift_attribution_report.txt`, the classifier's own absolute window
Q200–400, backward path — the T=800 backward solve does not exist, disclosed in the
instrument): S1 moved drift(AU_PQ_TARGET) **+4.86e-03 %/q** (2.68e-03 → 7.54e-03) through
the wage system's response to the repaired baseline (dlog W 0.449 → 0.929 %/q on the
window), NOT through `AU_PROD_TR` (0.181 → 0.174, and `AU_YSTAR_L` reads no WDR term).
⚠ The backward and PF paths are DIFFERENT objects for this drift (0.75e-02 vs 1.46e-02) —
the PE machinery runs the wage side hotter; §1.-218's drift-spread/W3d3-W3d4 wage-level
class, already the standing record.
**The lead, [stated] as arithmetic and NOT ruled here:** `AU_PQ_TARGET = au_pq_ulc·(log W −
AU_PROD_TR)` with `au_pq_ulc = 1` is a ULC level; its BGP-coherent drift is
`au_pi_ss/100 = 6.25e-03` — a rate the classifier's {gR, gN} menu does not contain. Pre-S1
it classified as "nominal" only because the hot PF wage path sat near gN. Whether to give
`pf_termpe` the ULC-class rate is a change to P1-SEALED machinery ⇒ **the principal's, filed
under S3** (which already owns pf_monetary DIRECTION and the W3d wage chain).

**Controls:** NC-S1 **FIRED at −0.7434** (the exact pre-S1 read; band −0.743 ± 0.02);
C1 seam assert PASS (`S1A_pilot.log:1445`); C2 exact-cancel assert held in every solve;
C3 dims **endo 317 | exo 110 | param 684 | mod_sha1 6bb6a5414cf8**, `S02_overview.tex`
updated in-session, Check U PASS.

**Disposition:** S1 STANDS (P1/P3/P4 kills all held; no revert clause fired). The PF
phase-2 abort is recorded as a STANDING regression with the attribution above, and the
stop-and-report clause is honoured: no further Stage-2 milestone (S2) is started on top of
an unadjudicated abort without the principal seeing this record.
