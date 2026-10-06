# DECISION RULE P57 — STEP 1 under REORDER_RULE_R3: the consumption INCOME OBJECT + host wage-bill leg, `AU_WB_L` RE-CENTRED

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1 (baseline): fd1ba3158293ea70de260c09a5f3b1e51848f4df | repo-head: d1e7a1f3 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24, before the run -->

**PRE-REGISTERED BEFORE THE RUN** (the code edit — a constant — was written in the same pass; nothing
was run first). Protocol: `REORDER_RULE_R3.md` §2 — kill clauses **K1, K2, K4, K6**; Check Z is
recorded as a diagnostic and its DEFECT set must be explainable by blocks not yet landed; the pin does
not move; nothing sealed is touched; nothing committed.

## §1 THE OBJECT

`research/model_build/dd_twin_port/dd_twin_port_order_2026-08-24/p52_p53_code.patch` verbatim (P52's income object
`AU_HH_YPOT = exp(AU_YSTAR_L) − w_nm_g·AU_G` read lagged as the O-target base, `au_hh_ypot = 1`
imposed; P53's host leg `alpha_c_wb·diff(AU_WB_L(-1))` at production's 0.18, READ; the T4 restatement;
the ledger row text change P52 made — a wording change to `UP-consumption-remainder` that P52 already
carried and which this rule inherits as-is) **plus one constant**:

```
AU_WB_L = log(AU_HH_DIR) − AU_YSTAR_L − au_wb_l_launch
```

`au_wb_l_launch` = the dbase's launch-quarter value of `log(AU_HH_DIR) − AU_YSTAR_L` (≈ −5.7), set by
`consumption.m`, asserted so the level reads 0 at launch, tagged DERIVED for Check V. `diff()` of the
object is unchanged, so the economics is P53's exactly. It targets P53's K1 (`FINDINGS_P53.md` §2: the
PF cold path zero-initialises the level's lag auxiliary, so `diff(AU_WB_L(-1))` read +5.7 and kicked the
host by 0.18 × 5.7).

## §2 PREDICTIONS

- **P57-A** every chain wall as at P53 (PILOT GATE ALL PASS; PARITY 2 ALL WALLS PASS with the RESTATED
  T4 ≈ 3e-04 and T7 ≈ −0.008; PARITY 3 WALLS PASS with `ln_C` sign true; CUTOVER ALL WALLS PASS).
- **P57-B** monetary consumption peak ≈ **−0.62 % @Q10** vs certified −0.728 @Q10 (P53 measured
  −0.622216 @Q10) — **WALL P3 (phase) PASSES, Q10 = Q10**.
- **P57-C ⭑ PF PHASE-2 PASSES** — the cold flat-aux-init rows converge (P53: 201 iterations, `Inf`).
  Terminal fixed point: PASS, no number predicted (P52's sealed-class value was 1.871e-11 at P53).
- **P57-D** dims **136 endo** (P53 measured 136: the lag-difference auxiliaries), 48 exo, 268 param
  (P53's 266 + `au_wb_l_launch`… P53 had 267 with `alpha_c_wb`; predicted **268**).
- **P57-E** Check Z diagnostic: the P52 pattern — `eps_g`/C, `eps_s`/IH, `eps_ustar`/M retire;
  `eps_s`/C, `eps_pibar_au`/C+M, `eps_wdr`/C+IH appear. **Every appearing DEFECT is attributable to a
  block not yet landed** (P52 §2: the unported policy/pQ rate response, 4–6× production's on those
  shocks; R3 lands pQ+wages at P58 and policy at P59). If a DEFECT appears that P52 did not have and
  that no unlanded block explains, it is this step's own and is chased before P58.
- **P57-F** tokens: `CONSUMPTION BLOCK: PORTED + MINTED` unchanged; all eleven battery tokens as sealed
  (RB3A `KILL at K0`).

## §3 KILL CLAUSES (R3 §2)

K1 any TIER-1 wall; K2 SANE/nominal/reversion; K4 an unregistered token move; K6 the netted wage-bill
object's dbase mean > 1e-3 (asserted in `consumption.m`; unchanged by a constant). **K3 is a recorded
diagnostic under R3, not a kill.**
