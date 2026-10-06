# DECISION RULE — the dd-twin SCALE-HYGIENE pass (S1–S4)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: efd99de3 (clean at writing) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**PRE-REGISTERED. Written after S1's inventory ran and BEFORE any model, bridge or
block change. Not edited after the first S2 run** (register §1.-78's staging
discipline; the §1.-93 pattern). Executes the principal's ruling **S** on
`research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/FINDINGS_AB.md` §4. Driver:
`research/sessions_archive/NEXT_SESSION_dd_twin_scale_hygiene.md`.

Production (`dynare/`) is untouched and authoritative. R6 holds. Nothing is
committed, branched or stashed.

---

## §0 — Why, in one paragraph, with the measurement attached

`options_.dynatol.f` is an **ABSOLUTE** ∞-norm residual tolerance (`sim1.m:151/158`).
The typed 1e-9 is only a meaningful wall while every equation's own variables are
small enough that 1e-9 sits **above** the double-precision floor `8·eps(S)` of the
scale `S` they are written on. S1 measured that it does not
(`dd_twin/probes/scale_inventory_report.txt`, run 2026-08-22, trend-ON baseline,
T = T_ec = 346 derived from `au_ecm_pac_mining` = 0.034715):

| variable | S_hist | S at Q346 | 8·eps(S) | above the typed 1e-9? |
|---|---|---|---|---|
| `AU_COE` | 3.5158e+05 | **2.7285e+08** | **4.768e-07** | yes |
| `AU_N`   | 1.4642e+07 | 7.1361e+07 | 1.192e-07 | yes |
| `AU_YER` | 6.9404e+05 | 4.8530e+06 | 7.451e-09 | yes |
| `AU_ABS` | 6.8493e+05 | 4.6642e+06 | 7.451e-09 | yes |
| `AU_HH_COR` | 3.5598e+05 | 2.5467e+06 | 3.725e-09 | yes |
| `AU_X` | 1.7361e+05 | 1.2831e+06 | 1.863e-09 | yes |
| `AU_M` | 1.6449e+05 | 1.0942e+06 | 1.863e-09 | yes |

**7 of 162 scaled variables**; span `S_max/S_min` = **12.4 orders of magnitude**
(`AU_COE` 2.73e+08 down to `pe_pq_piw` 1.01e-04). §1.-93's B1 — a derived absolute
wall — was refuted by its own correctness test precisely because no single absolute
tolerance serves that span. The pay is therefore to **shrink the span**, not to move
the wall.

⚠ **One prediction in the driver is corrected by the measurement and is recorded, not
quietly re-scored**: the driver named `AU_N` (~1.2e8 persons) as the largest scale.
It is not — `AU_N` peaks at **7.14e+07** and the largest is **`AU_COE` at 2.73e+08**,
because `AU_COE` is a NOMINAL flow that carries the price level as well as the real
trend and grows **776×** over the horizon against `AU_N`'s 4.9×. The equation that
actually floors the Newton is the level identity `AU_COE = AU_W*AU_N + res_AU_COE`
(`simulation/identities/model.inc`). This changes nothing about the pass — `AU_COE`
was already on the list — but it changes which number the success criterion is read
off, and it is why §5's horizon disclosure exists.

---

## §1 — THE UNITS MAP (what rescales, by what, and where the visible bridge is)

Two bridges, each named, each applied **ONCE per series at the point the raw series is
read in `dd_twin/data/build_dbase.m`**, each carrying a one-line comment naming the
unit class (the two-unit-class doctrine; the §1.-76 `/1000` precedent).

### Bridge 1 — `$m → $bn`, divide by 1000

Every ABS chain-volume flow and the nominal wage bill:

`AU_YER`, `AU_HH_COR`, `AU_IB_M`, `AU_IB_NM`, `AU_IH`, `AU_X`, `AU_M`, `AU_G`,
`AU_COE`, and the ABS capital anchor `capital_nonfarm_cvm_annual_interp`.

Derived and therefore automatic (no separate bridge, and writing one would be the
double-bridge error): `AU_ABS` (= `AU_YER − AU_X + AU_M`), `AU_REST_DEM` (the demand
remainder), `AU_HH_DIR` (= `AU_COE/AU_PQ`).

### Bridge 2 — `persons → millions`, divide by 1e6

`AU_N`, and — **for coherence, not for the floor** — the head-count trend objects it
is compared against, so that every error correction and every ratio it appears in
keeps its meaning: `AU_NSUP_L`, `AU_NSTAR_L`, `AU_LSUP_L` (log levels, so the bridge
is written inside the `log()` and shows up as `−log(1e6)`), and `L_act` in the CES
inversion.

### Untouched, and the reason stated

`AU_K`/`AU_KB`/`AU_KH` are ALREADY `$bn` (§1.-76). `AU_PQ` is an index. Every
percent-class gap (`AU_I_GAP`, `AU_PI_GAP`, `AU_PIW_GAP`, `AU_I10Y_GAP`, `AU_S_GAP`,
`AU_RKB_GAP`, `AU_U`, `AU_UBAR`, `AU_U_GAP`, `AU_YHAT_US`) and every fraction-class
gap (`AU_Y_GAP`) is untouched — these are **unit-class** bridges (`/100`), not scale
bridges, and confusing the two is the 100× error class this repo has been bitten by
repeatedly.

### ⚠⚠⚠ THE DOUBLE-BRIDGE 1000×, which is the error class waiting here

`blocks/supply.mod:121/124` carries `(AU_IB_M + AU_IB_NM)/1000` and `AU_IH/1000`
inside the perpetual-inventory identities **because the stocks were `$bn` and the
flows were `$m`**. Once the flows are `$bn` that bridge is `/1` and **must be
removed**. The `pim_stock` helper in `build_dbase.m` carries the same two `/1000`s
and gets the same treatment (its anchor stays a separate, explicitly-named
conversion). Every one of these is asserted, not inspected:

* WALL 7 (capital accumulation identity) must invert to machine zero;
* WALL 2 (demand identity), WALL 8 (CES), WALL 10 (`AU_IAD_L`) likewise;
* the §1.-84 `ik_closure_probe` was **VOID** on exactly this missing bridge — the
  standing precedent that a `/1000` audit is done by measurement.

---

## §2 — PREDICTED MOVERS (each must move, by exactly this, or the pass STOPS)

Let `L3 = log(1000) = 6.907755278982137` and `L6 = log(1e6) = 13.815510557964274`.

| object | predicted move | why |
|---|---|---|
| `AU_YER`, `AU_HH_COR`, `AU_IB_M`, `AU_IB_NM`, `AU_IH`, `AU_X`, `AU_M`, `AU_G`, `AU_ABS`, `AU_REST_DEM`, `AU_COE`, `AU_HH_DIR` | level ÷ 1000 | bridge 1 |
| `AU_N` | level ÷ 1e6 | bridge 2 |
| `AU_W` (= `AU_COE`/`AU_N`) | level **× 1000** | (÷1e3)/(÷1e6); the unit becomes **$'000 per employee per quarter** (≈ 24 at launch — readable, and the arithmetic check that the two bridges compose) |
| `AU_NSUP_L`, `AU_NSTAR_L`, `AU_LSUP_L`, `AU_N_O`, `AU_N_TARGET` | **− L6** | log head counts |
| `au_ces_gamma_l` (= log `AU_YER(ibase)/AU_K(ibase)`) | **− L3** | `AU_YER` moves, `AU_K` does not |
| `AU_YSTAR_L` | **− L3** | carries `log(gamma)` |
| `AU_IAD_L` (= Σ wᵢ log Xᵢ, Σwᵢ = 1 exactly) | **− L3** | every component is a bridge-1 flow |
| `AU_PROD_TR` (= `AU_YSTAR_L − AU_NSTAR_L`) | **+ L3** (= −L3 + L6) | the unit becomes log($'000 per person) |
| every O-target / `_TARGET` variable on a rescaled log level | the same shift as its own level | definitional |
| every O-target CONSTANT (`au_price_tar_const`, `au_fisc_tar_const`, `au_imp_tar_const`, `au_n_tar_const`, and their kin) | a free constant re-estimated on shifted data | the estimator absorbs the shift; the value is not predicted analytically, only its being the ONLY thing that moves in its equation |

### The two composition checks that make the map self-consistent (predicted INVARIANT)

These are the reason the map is written this way rather than as a list of divisions,
and each is a falsifiable prediction:

1. **`AU_ELS_L` is INVARIANT.** `AU_ELS_L = lEbar + lstar_l`. `lstar_l` moves by −L6
   (bridge 2); the CES efficiency inversion `lE = log(el^{1/ξ}/L_act)` moves by **+L6**
   because `L_act = AU_N·hrs` moves by −L6, and `el` is invariant (`AU_YER/gamma` is
   invariant since both move by −L3, and `AU_K` does not move). Net: zero.
2. **The price target's ULC object `log(AU_W(-1)) − AU_PROD_TR(-1)` is INVARIANT**:
   `log AU_W` moves **+L3** and `AU_PROD_TR` moves **+L3**. This is the check that
   bridge 1 and bridge 2 compose correctly through the wage/price loop — if the two
   bridges disagreed, this object would move and the §1.-75/§1.-76 price-sign result
   would be silently re-based.

Also predicted invariant by construction, and read as such: `AU_Y_GAP`
(= `log AU_YER − AU_YSTAR_L`, both −L3), every ratio, every share, every
log-difference.

---

## §3 — INVARIANTS (tiered, because floating point is not free)

Re-dividing a series before taking its log re-rounds every log in the last ULPs, so
**bit-identity is NOT the criterion for anything estimated**. Three tiers, all
pre-registered:

* **Tier A — analytic invariants: ≤ 1e-10 relative.** Gaps, ratios, shares, growth
  rates; the frozen `h_pac_*` literal bijections (`pilot_gate` WALL 5 / 5b); the
  growth-neutrality scalars; the Design II per-component mint (WALL 4); the
  `AU_IAD_L` weight reconstruction against production (WALL 10 and `imports.m`
  CHECK A, which is a `|diff| = 0` claim against production's compiled
  `w_iad_ne_*` and must stay exactly 0 — it reads production, which does not move).
* **Tier B — estimated coefficients: ≤ 1e-6 relative.** Every elasticity, EC speed
  (`au_ecm_pac_*`), AR lag, Taylor-rule estimate, PAC host NLS estimate. A larger
  move must be attributed to the optimiser path (seeded annealing) **and** shown to
  leave Tier A intact; it is a disclosure, not a pass.
* **Tier C — the movers of §2: ≤ 1e-10 relative on the predicted shift**, except the
  free target constants, where the requirement is that the constant is the **only**
  thing that moved in its equation.

**Every report line that is none of these is expected content-identical to
`before/` except its run stamp**, and is diff-verified, not token-verified (§1.-90's
restore discipline).

---

## §4 — SUCCESS CRITERION, stated before the runs

**S2/S3 (the rescale itself) passes iff:**

1. `scale_inventory` re-run reads `S_max ≤ 5.6e5` and **0 variables** with
   `8·eps(S) > 1e-9` at T = 346;
2. `pilot_gate` reads `PILOT GATE: ALL PASS` with WALL 2 / 7 / 8 / 10 / 11 all at
   machine zero and every negative control still firing;
3. `tot_parking` reads `ALL WALLS PASS` with `T_shk = 346`, T2/T3 **EVALUATED**, and
   the §1.-82 drift re-injection control still firing;
4. `monetary_irf`, `govt_shock`, `cutover_package` reproduce their `before/` numbers
   within Tier B, with every sign leg and `fx_ok` holding;
5. the PF battery (`PF0` / `PF2` / §6.2 / §6.3 / §6.5) re-reads green-or-attributed,
   LEG C under its **unwidened** 1e-3 wall;
6. every mover in §2 moved by exactly its predicted amount, and nothing else moved
   outside its tier.

**Any unexplained mover is a STOP** — the change is reverted and the finding written
up, exactly as §1.-90 did.

**S4 (the re-applied port) passes iff:** with `dd_twin/probes/scale_inventory.m`'s
wall UNCHANGED at the typed 1e-9 and `dynatol.f` UNCHANGED at 1e-9,

7. `nairu_probe_A` LEG A1 reads **D ≥ 347** (the full T_ec) — the §1.-93 measurement
   said this is what scale hygiene buys, and it is the single number the pass is
   judged on;
8. `tot_parking` under the port reads `T_shk = 346` with T2/T3 **EVALUATED** and
   inside their walls, and `PILOT GATE: ALL PASS`;
9. K7: `run_pf_battery` completes and §6.2's twin-PF consumption share is scored
   against §1.-90's prediction **P-B (direction only: it rises from ~37.5%)**.

If 7–9 are green the deliverable is a **⛔ memo and a STOP** for the principal to lift
the §1.-90 kill. **The delegate does not lift it.**

**Kill clause for S4**: if D < 347 with the units map correctly applied (§2 verified),
the port is reverted, the twin is left at its post-S3 state, and the finding is that
scale hygiene was necessary and not sufficient — the §1.-93 attribution is then
partially refuted and says so.

---

## §5 — STATED LIMIT, disclosed before it is measured rather than after

**The fix is horizon-bounded, and the bound is arithmetic, not a hope.** `AU_COE` is
nominal and the twin's price level has a **unit root** (§1.-74; adjudicated
**DISCLOSE** at §1.-91, debt D3), so `AU_COE` grows at ≈1.93 %/q forever. Post-rescale:

| horizon | `AU_COE` | 8·eps | typed 1e-9 valid? |
|---|---|---|---|
| launch | 3.52e+02 | 5.7e-14 | yes |
| Q346 (`T_ec`) | 2.73e+05 | 4.66e-10 | **yes** (margin 2.1×) |
| Q400 (the ladder's working horizon) | ≈7.7e+05 | ≈9.3e-10 | **yes** (margin 1.07×) |
| Q520 (the ladder's first rung) | ≈7.7e+06 | ≈7.5e-09 | **no** |

So the pass makes the typed wall valid **across the horizons every twin wall is
actually read at** and not beyond ~Q460. That is not a defect of the units map: no
absolute tolerance can be valid at every horizon against a nominal unit root. The
standing answers to the unbounded case already exist and are unchanged — the PF side's
**relative** residual (`pf_resid_twin`, §1.-81) and paying D3 — and neither is in this
pass's scope. Choosing an unnatural unit (`$tn`) to buy horizon the unit root will eat
anyway would be scale hygiene as cosmetics.

**A second stated limit**: `pilot_gate` WALL 2's threshold is written
`1e-9*1e5` — a wall DERIVED from "1e-9 relative on cvm levels ~1e5". Left as a
literal it would become **100× looser in relative terms** after the rescale, which is
a silent weakening. It is therefore **RESTATED, NOT WIDENED** (the tenth instance of
that class in this migration): the scale is measured from the data the wall is read
on, so the wall means the same thing before and after. The restated form must be
shown to be TIGHTER than the literal it replaces, and its negative control must
still fire.
