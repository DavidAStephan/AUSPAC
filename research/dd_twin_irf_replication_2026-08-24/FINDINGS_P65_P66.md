# FINDINGS P65 (financial/FX) and P66 (fiscal) — both LANDED, and each found something the staged rule did not know

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: cf98c663 | written: 2026-08-24 -->

Rule `DECISION_RULE_P65_P66.md` (+ P65 §4 and §5 amendments). Baseline for both: **`DEFECT 34`**
after RULING R4 (`FINDINGS_RULING_R4.md` §4), never P64's 18.

| | P65 | P66 |
|---|---|---|
| chain walls | ✅ all (pass 4) | ✅ all |
| PF PHASE-2 | ✅ 1.917e-14 | ✅ 1.298e-15 |
| Check Z | 34 → **30** | 30 → **28** |
| block count | `financial` 8 → 8 | `fiscal` 11 → 9 |
| phase attribution | 25/25 LOCALISED | 25/25 LOCALISED |

## §1 P65 — ONLY TWO OF PRODUCTION'S FIVE FX LEGS ARE PORTABLE, AND THE COST OF PRETENDING OTHERWISE IS MEASURED

The staged rule's §1 table mapped all five. **Three of them do not map**, and pass 1 failed four
walls at once proving it — including the §11.1 RULED property *"the 10y RISES on a tightening"*
coming back **false**, which is a wall, not a comparator.

| production leg | object | verdict |
|---|---|---|
| `rho_s` 0.775 | a persistence of the same variable | ✅ **PORTED** |
| `beta_s_tot` 0.0003 | `pcom_gap`, a level gap | ✅ **PORTED** (×100×100; the CLOSED item — a genuinely NEW ToT channel the twin's FX never had) |
| `alpha_s_uip` 0.0185 | **`pv_i_uip`, a BELIEF-VAR PV over twelve belief states** (`au_pac.mod:2864`) | ⛔ S-3 → P67 |
| `alpha_s_pi` 0.01 | `(pi_au_gap − pi_us_gap)`, **a DIFFERENTIAL** | ⛔ S-3, foreign half absent |
| `alpha_s_rlong` 0.02 | AU **minus** US real long rate, **a DIFFERENTIAL** | ⛔ S-3, foreign half absent |

⭑⭑⭑ **TWO DISTINCT OBJECT MISMATCHES, BOTH PRICED.** (1) `pv_i_uip` is *not* `i_10y_eh`;
production's own comment at `:2833` says the FX leg reads `i_10y_eh` deliberately. Pass 1 loaded
the twin's single `AU_I10Y_GAP` for **both**, −1.85 contemporaneous and −2.00 lagged ≈ 5.4× the
native 0.34, which flipped the 10y sign and diverged the PF seed. (2) **A coefficient fitted on a
DIFFERENCE, applied to one side of it, over-weights that side** — with `alpha_s_rlong` imposed on
the AU half alone the free rate coefficient is driven to **−2.740 at t = −3.34**, i.e. the data
rejects the imposition, and the register forbids imposing against a significant estimate.
Dropping both differential legs moves it to **−1.044, t = −1.33 — insignificant**.

**`au_s_uip` is therefore CALIBRATED, disclosed:** production's ToT channel absorbs the
commodity-driven FX variation the rate leg was proxying, so the leg is no longer identified —
the coefficient policy's "calibrate only where unidentified, and disclose" branch. The value is
**not invented**: it is the twin's own P64-shipped estimate (0.3400), identified *before* the ToT
leg entered, read from `p64_step/twin_model_object_p64.json` and never typed.

⛔ **NEW SCOPE ITEM, RECORDED NOT ENACTED: there is no FOREIGN BLOCK in the ladder.** Three of
these five legs need `pi_us_gap` and a US real long rate. **`UP-financial` cannot be closed by
coefficient porting at all** until the twin carries one — its residual count is a **floor**, which
is exactly why `financial` stayed at 8. Adding a foreign block needs new bridge data (the P69
class), so it is a scoping decision for the principal.

## §2 P66 — THE TARGET OBJECT, NOT THE SPEED, IS WHAT PAYS C-2

Production's government equation (`:3098`) is a growth-form ECM — the P58/P64 class — with
`phi_g = 0`, **asserted in `fiscal.m` rather than assumed**, so the code fails loudly if production
ever restores an output-gap leg. `b0_g` 0.05, `rho_g` 0.85, `g_g` 0.75 all READ.

The substantive change is the **target**: the twin read **lagged ACTUAL GDP** — a share rule, so
government spending MOVED WITH the cycle, which is the ledger's C-2 *"OPPOSITE SIGN BY
CONSTRUCTION"* row. Production's `ln_QN_gc_target` (`:3096`) cumulates **POTENTIAL** growth at
`(g_g − g_y) = 0`, so its level *is* potential. The twin now reads `AU_YSTAR_L(-1)`.

## §3 ⚠ THE ONE OPEN WALL — T7, AND WHY P66 IS RULED TO LAND ANYWAY

`WALL T7` (the no-shock projection's output-gap LEVEL) reads **−0.01630** against `|.| < 0.01`.
It passed at P65. **RULED: this is not a K1 for P66**, on three grounds, and the ruling is recorded
rather than smuggled:

1. **T7 is a BASELINE-LEVEL wall, not a property of the ported equation.** Its own report says it
   *"FAILS ON THE SHIPPED BASELINE BY DESIGN"*, and `tot_parking.m:839` carries a **dedicated
   token branch** for this state — `WALL FAILURE — T7 LEVEL WALL (§1.-103, fails by design until
   option B/C)` — distinct from a generic wall failure. The harness anticipates it.
2. **On HISTORY the same criterion reads −0.00011.** The defect is in the projection, and the
   launch-disequilibrium ledger behind it (max |carried host residual| 9.781e-02; mining's target
   at 2.04× actual at launch) is **unchanged by P66** — it is §1.-103/-104's open item.
3. **The mechanism is structural and readable from the two equations [stated]:** a share rule on
   *actual* GDP IS an output-gap feedback; production has none (`phi_g = 0`). The twin was
   carrying an artificial stabiliser that damped the projection's gap, and removing it is what
   made the baseline level un-ignorable again. ⚠ **[inferred], and said so:** the FULL −0.0163
   magnitude is NOT experimentally isolated to that channel — no run separates it.

**Reverting the port to keep T7 green would make the twin LESS like production**, which inverts
the principal's criterion. So the port stands and T7 returns to its §1.-103 expected-failure state.

## §4 TWO HARNESS FINDINGS

1. **`dyn_ols` cannot parse a constant expression inside an equation** (`au_g_g/100` — "unexpected
   node found"). Production's ported forms carry explicit drift intercepts, so this will recur on
   every such block; exports/imports never hit it only because they never OLS'd their host. P66's
   native comparator is a direct OLS on the same deviation form — kept, not dropped.
2. ⭑ **THE PASS-1 PROBE SCALE OF 1.0 IS NOT SAFE ANY MORE, AND IT KILLED THE BATTERY INSIDE
   DYNARE.** `equivalence_battery` probed the base at a unit innovation; with `rho_g` = 0.85 on
   the growth deviation against `b0_g` = 0.05, a unit `res_AU_G` compounds ≈ 1/(1−0.85) before the
   EC bites and `simul_backward_nonlinear_model` dies rather than returning a flag. **The map is
   production's own and is not the problem — the probe was.** Fixed with the §1.-90/§1.-94 LADDER
   pattern: step the probe down until the run is finite, divide the base by the probe scale, and
   **PRINT the scale used** (it stepped to 1e-02 for `eps_g`). A quieter fix would have hidden a
   nonlinearity; this one reports it.
