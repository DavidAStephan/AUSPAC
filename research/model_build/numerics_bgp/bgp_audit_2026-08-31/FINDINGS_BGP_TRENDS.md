# BGP AUDIT — world demand, labour, and labour-augmenting technical change

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 5e1834ad | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-31 -->

**Principal's instruction (2026-08-31):**
> *"make sure that you are modelling world demand properly in line with production. we need world
> variables to also grow at the potential rate of the domestic economy (population + productivity)
> for a balanced growth path. also labour should be growing at population, and then total labour
> inputs (incorporating labour-augmenting technical change) should grow at pop + productivity"*

⚠ **FIRST, A DISTINCTION THE W3d9 RESULT DOES NOT SUPPORT.** W3d9 reports `dev(AU_ELS_L)` and
`dev(AU_WDR_CAP)` as **exactly 0.000e+00**. Those are **DEVIATIONS in a shock experiment** — "does
not respond to *this* shock" — **not growth rates**. Nothing in W3d9 says these objects do not
grow. The BGP question is separate and is audited here on its own terms.

## §1 PRODUCTION'S CONVENTION — the principal's statement, verified

| | production | citation |
|---|---|---|
| `g_y = g_prod + g_pop` | 0.40 + 0.35 = **0.75** | `au_pac.mod:1195` region |
| `g_world = g_y` | **0.75** | *"world-demand / non-resource-export drift = BGP"* |
| effective labour in the CES | `(ln_N_eff + ln_lambdaN)`, **in both slots** | `au_pac.mod:2482` |
| world demand de-drift | `ln_wdr_dd = ln_wdr_dd(-1) + (dln_wdr - g_world)` | `:2470` |
| export target | `ln_x_eq = (1-w_x_res-w_x_ag)*beta_x*ln_wdr + w_x_res*ln_QN_m + w_x_ag*ln_Q_ag + ...` | `:2961` |

**Production's BGP closes because `g_world = g_y` AND the export target's weights sum to 1**, so
every component trends at 0.75 and so does the target. `[stated]`

## §2 THE THREE CONDITIONS, MEASURED ON THE TWIN'S OWN dbase

### ⛔ CONDITION 1 — world variables grow at domestic potential: **VIOLATED**

`au_g_world = 1.299392424242424` **LIVE** (`simulation/estimation/supply/parameter-values.inc:32`,
the authoritative cherrypick per Check V) against `au_g_y = 0.75`. **Wedge 0.5494 pp/q.**
⚠ `blocks/supply.mod:281` still reads `au_g_world = 0.75` — the block placeholder is NOT what
compiles, which is Check V's whole point.

The data agrees with the parameter and not with the BGP: `AU_WDR_L` grows **+1.2994 %/q**.

### ✅ CONDITION 3 — total labour inputs grow at pop + productivity: **HOLDS**

`AU_ELS_L = lEbar + lstar_l` (`build_dbase.m:660`, *"log effective trend labour"*) — trend
efficiency plus trend labour. **The twin DOES carry labour-augmenting technical change**; it is
folded into `AU_ELS_L`, which is production's `(ln_N_eff + ln_lambdaN)` under another name, and it
sits in **both** CES slots exactly as production's does. ⭑ This corrects a standing note that *"the
twin's CES has no labour-augmenting term"* — the term is present, it is `lEbar`.

### ⛔ CONDITION 2 — labour grows at population: **SPLIT IS WRONG, SUM IS RIGHT**

```
series        measured   BGP     wedge     what it is
AU_EFF_L       +0.3710   0.40    -0.029    labour-augmenting efficiency   OK
AU_LSUP_L      +0.3747   0.35    +0.025    trend hours (the CES input)    OK
AU_ELS_L       +0.7823   0.75    +0.032    EFFECTIVE labour               OK
AU_NSUP_L      +0.4384   0.35    +0.088    trend heads                    OFF
AU_NSTAR_L     +0.4733   0.35    +0.123    trend EMPLOYMENT               OFF
AU_PROD_TR     +0.2657   0.40    -0.134    trend PRODUCTIVITY             OFF
```

⭑ **`AU_NSTAR_L` and `AU_PROD_TR` are EXACTLY OFFSETTING** — 0.4733 + 0.2657 = 0.7390 =
`AU_YSTAR_L`. The *sum* is nearly right; the *split* is wrong by ±0.13 pp/q. The sample cause is
real (Australian participation rose 1993–2026), but **projecting +0.123 pp/q of participation
growth forward for 190 quarters is not defensible — participation is bounded above.**

⚠ **AND `AU_PROD_TR` FEEDS THE PRICE TARGET.** `AU_PQ_O = au_pq_ulc*(log AU_W - AU_PROD_TR)`. A
trend productivity of 0.2657 instead of 0.40 biases the price target's trend **+0.134 pp/q
upward, forever.** ⚠ `[inferred]` that this contributes to the W3d3/W3d4 nominal chain — measured
attribution NOT done, and it must not be asserted without one.

## §3 ⛔⛔ THE NAIVE FIX IS MEASURABLY HARMFUL — THIS IS THE MAIN RESULT

`AU_WDR_DD` feeds `AU_WDR_CAP` feeds `AU_QN_NM_L` at `au_kappa_xq = 0.24`. Setting
`au_g_world = 1.299392 -> 0.75`:

```
AU_WDR_DD gains a trend of            +0.5494 %/q
AU_WDR_CAP inherits it (LR gain 1)    +0.5494 %/q
x au_kappa_xq = 0.24  => AU_QN_NM_L   +0.1319 %/q
AU_QN_NM_L: 0.7549 -> 0.8868   against au_g_qnm = 0.75
potential/demand trend wedge: -0.0049 -> -0.1368 pp/q      A 28x WORSENING
```

⇒ **The `au_g_world = 1.2994` normalisation is what currently KEEPS `AU_QN_NM_L` aligned with
`au_g_qnm`** — the alignment §1.-220 measured as nearly correct (0.7549 vs 0.75). Imposing
production's constant WITHOUT re-anchoring the world-demand series would break the one trend
alignment the twin currently has. **Do not do it as a one-liner.**

## §4 THE LIVE BGP VIOLATION IN EXPORTS — measured

`consumption_joint_pf.mod:2121`:
`AU_X_O = const + au_x_wdr_eff*AU_WDR_L + au_w_x_res*(AU_QNM_CYC + AU_QM_TREND) + gamma_x_w*AU_S_GAP`

⭑ **The weights DO sum to 1** — `au_x_wdr_eff + au_w_x_res = 0.484212 + 0.515788 = 1.000000`, the
same structure as production's. **The violation is that the COMPONENTS trend differently:**

```
au_x_wdr_eff*AU_WDR_L         = 0.484212 x 1.2994 = +0.6292 %/q   (AU_WDR_L should be 0.75)
au_w_x_res*(QNM_CYC+QM_TREND) = 0.515788 x 0.9841 = +0.5076 %/q   (AU_QNM_CYC is a CYCLE
                                                                   and trends +0.2341!)
IMPLIED AU_X_O trend  = +1.1368 %/q     BGP requires +0.7500     WEDGE +0.3868 pp/q
measured AU_X_O       = +1.0182 %/q
measured log(AU_X)    = +0.9503 %/q
```

⇒ **Exports grow ~0.95–1.02 %/q against a domestic economy at 0.75 %/q. The export share rises
~0.20–0.27 pp/q FOREVER** — over a 190q PF solve, +38–51 % in logs. **A genuine, live BGP
violation, and not confined to a normalisation.** It is also a contributor to §1.-220's history
drift, where EXPORTS scored **+4.34 pp**.

⚠⚠ **AND `au_x_wdr_eff = 0.484212` IS ESTIMATED — AGAINST A REGRESSOR TRENDING AT 1.2994.** An
estimated coefficient on a mis-trended regressor is **not a structural elasticity**; it is part
elasticity and part trend correction. To reproduce today's export trend with `AU_WDR_L` at 0.75 it
would have to be **0.323183 (×0.667)**. So `au_g_world` and `au_x_wdr_eff` **cannot be moved
independently** — they are one bundle.

## §5 THE CLASS — this is §1.-220's finding, three equations over
Production assumes each growth rate equals its BGP constant **by construction of the steady
state**, and never runs these equations on raw data. The twin does, so the assumption becomes
testable — and it fails in **both directions**:
- **demand components**: constant kept at production's 0.75, data disagrees ⇒ history drift (§1.-220)
- **world demand**: constant CHANGED to the data's 1.2994 ⇒ BGP broken (here)

**Neither choice is safe on its own. The object that has to change is the SERIES' trend, not the
constant** — which is a data-layer decision, and the reason this stops here for a ruling.

## §6 NOT CLAIMED
- No model file edited. No rebuild. Nothing re-pinned.
- `[unverified]`: whether production's own `dln_wdr` data grows at 0.75. Production is READ-ONLY
  from here and its steady state makes the question invisible to its own battery.
- `[inferred]`, NOT measured: that `AU_PROD_TR`'s 0.134 pp/q shortfall contributes to the W3d3/W3d4
  nominal chain. It is a plausible route and it is NOT evidence until attributed.

---

# ⛔⛔⛔ CORRECTION — §2 CONDITION 1's VERDICT IS WITHDRAWN. I MEASURED THE WRONG OBJECT.

**I read `au_g_world = 1.2994` and the history drift, called Condition 1 VIOLATED, and committed
it. That verdict is WRONG and is withdrawn.** `au_g_world` is the **history de-drifting constant**
in `AU_WDR_DD`. It is **not** the object that sets the forward projection, and BGP is a statement
about the projection.

## THE TWIN ALREADY IMPLEMENTS THE PRINCIPAL'S CONDITION 1, AND CITES PRODUCTION FOR IT

`parity/twin_baseline.m` — `opts.wdr_window`, **DEFAULT `'bgp'`**, ruled §1.-84 and shipped:

> *"production IMPOSES `g_world = g_y` (`au_pac.mod:1198`); `dln_wdr = g_world + eps_wdr` (`:2956`),
> so history's faster world-trade growth rides SHOCKS. Under `'bgp'` the projection's `AU_WDR_L`
> carries the twin's OWN derived common rate `g_y* = g_EFF(effreg) + g_LSUP`. DISCLOSED
> IMPOSITION: the export share stops drifting BY CONSTRUCTION, which is what a BGP requires."*

`opts.rest_growth = 'bgp'` (default) grows `AU_REST_DEM` at the same `g_y*`. `AU_WDR_L` is
**`varexo`** — it has no law; the projection is where its growth rate is set. ⇒ **The export share
does NOT drift in the forward solve.** §4's +0.3868 pp/q wedge is a **HISTORY** measurement and
does not carry to the projection, which is what I failed to distinguish.

⭑ And production handles history the same way — the excess **rides shocks** (`eps_wdr`). The twin
putting it in the CONSTANT instead is a real representation difference from production, but it is
a **history** choice, not a BGP violation.

## ⭐⭐⭐ THE REAL DISCREPANCY WITH PRODUCTION, NOW SHARP

The twin imposes a BGP; it **derives the RATE from its own history** where production imposes 0.75:

```
g_EFF terminal   +0.1491 %/q   (the SHIPPED default; trailing constant run = 16 q)
g_EFF full       +0.3710 %/q
g_LSUP           +0.3747 %/q
g_NSUP           +0.4384 %/q

g_y* = g_EFF(terminal) + g_LSUP = +0.5239 %/q   <-- AU_WDR_L is projected at THIS
production g_y   = g_prod + g_pop = 0.40 + 0.35 = +0.7500 %/q
DISCREPANCY                                       -0.2261 pp/q
  of which productivity: 0.1491 vs 0.40  =>  -0.2509
           labour      : 0.3747 vs 0.35  =>  +0.0247   (fine — the principal's condition 2
                                                        HOLDS for the CES labour input)
```

⇒ **The whole gap is the PRODUCTIVITY trend, and it is one already-supported option.**

⭐⭐ **`opts.eff_regime = 'full'` gives `g_y* = 0.3710 + 0.3747 = 0.7457 %/q` — production's 0.75
to within 0.004 pp/q.** `'full'` is already implemented and already kept "as an option for
sensitivity". The shipped `'terminal'` was ruled at §1.-83 on a real argument: `AU_EFF_L` is the
wp1044 Eq-7 **broken** deterministic trend (breaks 2002Q2 / 2008Q3 + COVID), so the full-sample
mean "averages ACROSS the breaks and describes no regime the economy was ever in".

**So this is a genuine, live tension and it is the principal's to settle:**
- `'terminal'` (0.1491): the current regime, econometrically defensible — but **a 16-quarter
  trailing run as a PERMANENT growth rate**, and it puts the twin's BGP 0.23 pp/q under production.
- `'full'` (0.3710): averages across structural breaks — but lands `g_y*` at **0.7457 ≈ production's
  0.75**, which is exactly the principal's stated requirement.

## WHAT SURVIVES THE CORRECTION, UNCHANGED
- **Condition 3 HOLDS** — `AU_ELS_L` +0.7823, and the twin does carry labour-augmenting technical
  change (`lEbar`), in both CES slots as production's is.
- **Condition 2 HOLDS for the CES input** (`g_LSUP` 0.3747 vs `g_pop` 0.35) but **`AU_NSTAR_L`
  +0.4733 vs 0.35 and `AU_PROD_TR` +0.2657 vs 0.40 remain OFF**, exactly offsetting. That is a
  DIFFERENT object — the employment target's trend anchor — and the price-target trend bias noted
  in §2 stands.
- **`AU_QNM_CYC` trends +0.2341 in history where a CYCLE should be SS = 0** — untouched by any of
  the above and still an open oddity.
- **§3's 28× coupling stands** and is now *reinforced*: `au_g_world` must NOT be moved to 0.75 as a
  one-liner. It is the history constant, it is doing a job, and the BGP question was never its.

---

# ⭐⭐⭐ MEASUREMENT UPDATE (2026-08-31, later session) — THE TWO OPEN ITEMS ARE MEASURED ON THE SHIPPED PROJECTION. BOTH ARE LIVE, AND NEITHER IS WHAT THE PROSE ABOVE GUESSED.

Instrument: `dd_twin/probes/bgp_split_probe.m` (pre-registered predictions in its header;
report `probes/bgp_split_probe_report.txt`, controls P3/NC1/NC2 all held, run on the shipped
`eff_regime='rba'` baseline, solves to Q400). `[stated]` throughout unless marked.

## 1. The `AU_PROD_TR` price-target claim — SPLIT INTO A REFUTED HALF AND A MEASURED HALF

- **The `[inferred]` W3d3/W3d4 route above is REFUTED, from evidence already on disk**:
  `pf_gates_twin_report.txt` W3d3's own factor table shows `d(dAU_PROD_TR)` DECAYING
  (1.877e-05 → 1.857e-06, Q190/Q50 ratio **0.099**) while the growing factor is the WAGE level.
  A trend constant cancels in a deviation experiment (§1.-220's rule) — the history bias
  cannot feed a deviation-based chain, and measured, it does not.
- **But the split error IS live in the projection's own trend**: measured
  `g(AU_PROD_TR) = +0.0958 %/q` against the RBA-implied 0.175 — because the projection extends
  `AU_NSUP_L` (heads) at its full-sample mean **+0.4485** while `AU_EFF_L + AU_LSUP_L` carries
  0.175 + 0.3810. P1's identity held (`g_EFF + g_LSUP − g_NSUP` = 0.1075, measured 0.0958,
  within tolerance). **The per-head trend productivity the price/wage system sees is 0.096 %/q,
  not the imposed 0.175 — the heads-vs-hours split error propagates forward through `g_NSUP`,
  the same +0.123 pp/q participation drift §2 called indefensible over 190 quarters.**

## 2. `AU_QNM_CYC` — NOT a plain defect. A false embedded assumption, live in BOTH directions

- HISTORY (+0.2341 %/q): mining capex grew **+1.0489 %/q** in-sample against the de-drift
  constant `au_g_y = 0.75` — the mining boom through production's own construction
  (`build_dbase.m:866`, every constant READ). Not a coding error.
- PROJECTION (**−0.3820 %/q, forever**): measured `g(dln AU_IB_M)` late = **+0.0000** — mining
  capex is FLAT — so the de-drift reads 0 − 0.75 and the "cycle" drifts at
  `au_kappa_qk_m × (0 − 0.0075)` = −0.3825 predicted, −0.3820 measured (P2 held).
- **Why capex is flat is structural, not numerical**: the mining PAC's target-LEVEL forcing
  cancels EXACTLY — `au_ecm_pac_mining = +0.1269` against the frozen
  `h_pac_mining_var_AU_IB_M_O_lag_1 = −0.1269` (both production's own literals,
  `consumption_joint.mod:1085/:1114`) — so `AU_IB_M` error-corrects to a CONSTANT while its
  O-target grows with `AU_ELS_L` at unit elasticity (`au_ibm_leff = 1`). The GN correction
  (0.1011) would give at most ~0.06 %/q growth; measured is 0.
- ⇒ **The defect is the assumption `dln(AU_IB_M) = au_g_y` embedded in the de-drift — false in
  history (faster) and in the projection (flat, structurally).** Any fix chooses what mining
  capex should grow at in the twin's long run — a specification RULING (adjacent to the §2A
  fork), not a mechanical repair. It enters the export target at `au_w_x_res = 0.5158`, so the
  −0.38 %/q drift feeds a −0.197 %/q export-target trend leg. `[stated]` for the numbers;
  the export-consequence arithmetic is composition, not a new run.

