# DECISION RULE — step (ii) step 1: the structural +0.049 Y_GAP drift (written BEFORE the run)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c (WORKING TREE DIRTY — §1.-81/§1.-82/§1.-83/§1.-84-in-progress uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

After the §1.-84 window ruling the trend-ON shipped baseline carries d(AU_Y_GAP) =
**+0.0489 %/q** (`trade_drift_probe`, 2026-08-21 18:40). The prompt's step 1: targets do
not inherit a common trend; the derivable common rate is g_y* = g_EFF(terminal) +
g_LSUP ≈ 0.524 %/q. Probe: `probes/ygap_carrier_probe.m`, written after this file.

## The production authority, READ this session (changes the shape of the fix)

`dynare/au_pac.mod:1194-1201`: production **IMPOSES** `g_c = g_ib = g_ih = g_world =
g_x = g_m = g_g = g_y` — including **`g_world = g_y` ("world-demand /
non-resource-export drift = BGP", `:1198`)**, with `dln_wdr = g_world + eps_wdr`
(`:2956`) so history's faster world-trade growth rides SHOCKS, exactly §1.-82's
`pcom_bar` device. So the export block's trend inheritance is not an open design
question: **production's own choice is that the world-demand trend carries the common
rate on the BGP**, and the register's §1.-81(16) generalisation ("give the trend
objects those targets are built from a common growth rate") covers it verbatim. This
supersedes the window calibration: 'full'/'half2' are measured-history windows; 'bgp'
is the theory rate, imposed per the coefficient policy with the imposition disclosed.

The twin's exogenous carry exactly TWO common-trend violators on the projection
(`consumption_joint.mod` varexo, each adjudicated): `AU_WDR_L` (extrapolated at a
measured window ≫ g_y*) and `AU_REST_DEM` (held FLAT, so its share decays and it drags
actual GDP below potential — the offsetting violator). `AU_UBAR` excluded (a rate),
`AU_YHAT_US` a gap, `AU_EFF_L`/`AU_LSUP_L`/`AU_NSUP_L` already extrapolated,
`AU_PCOM_L` endogenous driftless (§1.-82).

## STAGE 1 (attribution on the shipped baseline) — candidate signatures

Decompose d(Y_GAP) = gY − gYstar late-window by demand component: c_i =
mean_t[ SIGN_i·(X_i/Y)·(dlog X_i − dYSTAR) ]; Σc_i must reproduce d(Y_GAP) (control,
wall 5e-4 — the §1.-81 restated adding-up device). Carriers (exogenous-keyed): X
(WDR), IB_M/IB_NM/IH (ELS-keyed), REST (flat). Followers (self-referential): HH_COR
(permanent income), M (absorption index), G (GDP key).

* **W fires**: X's contribution is the largest positive carrier contribution AND
  ≥ half the total positive carrier contribution. → the WDR trend is the wedge's
  entry; the fix is the 'bgp' mode.
* **R fires**: REST's contribution is the largest-magnitude NEGATIVE carrier
  contribution. → the flat REST is a real, offsetting violator; the fix is growing it
  at g_y* (geometric — it is a raw cvm level, not a log level).
* **E fires**: any ELS-keyed block's |contribution| ≥ half of |d(Y_GAP)| → the
  potential-keyed targets do NOT in fact inherit potential; attribute before touching
  W/R.
* **NONE**: report as such, do not improvise.

**Predictions**: W and R both fire; E does not (the ELS-keyed targets grow at ~g_y* by
construction, bgp_probe STAGE 5 differentials ≈ −0.05 = g_y* − gY). Followers' summed
contribution carries the sign of d(Y_GAP) (they amplify, and cannot be the root).

## THE CHANGES (each inert under trend=false, asserted exactly; measured side by side)

* **1a** `opts.wdr_window` gains `'bgp'`: AU_WDR_L extrapolated at g_y* = the
  in-function derived g_EFF(effreg) + g_LSUP — production's `g_world = g_y` ported
  into the twin's own derivation doctrine (never typed, never read from production's
  numbers; the RATE is the twin's own, the RESTRICTION is production's and cited).
* **1b** `opts.rest_growth` ∈ {'flat','bgp'}: AU_REST_DEM extrapolated geometrically
  at the same g_y* under 'bgp'.

**P-1a** (wdr 'bgp', rest 'flat'): d(AU_Y_GAP) strictly below half2's +0.0489 AND in
(−0.045, +0.015) — the X wedge is removed, the REST drag (crudely s·g ≈ −0.017,
follower-amplified) remains and may push it negative.
**P-1b** (both 'bgp'): |d(AU_Y_GAP)| ≤ 0.015 %/q AND worst trade differential vs GDP
< 0.08 %/q AND |inflation acceleration| < 0.003 %/q per q (the nominal spiral defused
by the real-side coherence, per the §1.-83 chain — the Phillips leg itself untouched).
**C0** (both options): trend=false innov0 bit-identical across all option values —
EXACTLY 0, asserted.

## THE FLIP RULE, pre-registered

If C0, P-1a and P-1b all hold: the shipped defaults become `wdr_window='bgp'`,
`rest_growth='bgp'`, disclosed at the point of default (an IMPOSED THEORY RATE — the
export share stops drifting BY CONSTRUCTION, which is the imposition's visible cost;
'half2'/'full' stay as sensitivity modes and STAGE-3-class tables remain the record).
Then `trade_drift_probe` and `bgp_probe` re-run as the shipped-default record.
If P-1b fails its band: defaults stay ('half2','flat'); attribute the residual, and
nothing else moves this session. If E fires at STAGE 1: stop, attribute, no flip.

## NOT in scope

The I/K closure (step 2 — after this lands, MEASURE whether the exact-PIM ratios
settle at δ + g on their own before writing any production log-linearised form);
`T_valid` re-partition (step 3, its own staged change); PF probes (step 4, last);
the Phillips wage leg (named NAIRU debt, do not touch).
