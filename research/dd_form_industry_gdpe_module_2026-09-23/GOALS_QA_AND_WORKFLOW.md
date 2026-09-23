<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-23 -->
# The industry / GDP(E) module — the principal's goals, their QA, the current model against them, and a build workflow (register §1.-525)
<!-- ⚠ the stamp above is PRODUCTION's. The twin read here is consumption_joint.mod md5 1b33f84ecf77 (the L116B model). Every "today" claim below
     is a file:line or a measured number; every design claim about what the goals IMPLY is marked [inferred]. Nothing is built by this document. -->

## 0. The goals, restated as testable statements (the principal's words paraphrased; G7 quotes them)
| id | goal |
|---|---|
| G1 | behavioural equations for C, G, X, M (the expenditure side) |
| G2 | employment and investment decisions come FROM the industries |
| G3 | under solve/simulation, **d(GVA) = d(GDP(E))** — at all times |
| G4 | market non-mining fully derived from the FOC of profit maximisation |
| G5 | mining and agriculture supply-driven: world commodity prices → mining investment → capital and employment → mining exports |
| G6 | non-market fairly exogenous but tied to public demand in GDP(E): set G/IG, they determine non-market GVA |
| G7 | ownership of dwellings: no labour, only dwelling capital — "entirely driven by dwelling investment → dwelling capital stock → OD GVA" |
| G8 | the IO tables give the exact GVA↔GDP(E) mapping; taxes less subsidies a constant share; "a 1 % increase in mining GVA → 1 % increase in mining exports"; **no money/income flows disappear between the GDP accounts** |

## 1. QA of the goals as a design — five things to settle before a build

**Q1. Which side is the residual?** A demand-side GDP(E) with C, G, X, M (G1) and a supply side with mining, agriculture and dwellings fixed by
their own laws (G5, G7) cannot both be fully specified unless ONE component of GVA is the residual. The only coherent reading `[inferred]`:
**market non-mining GVA is the residual of demand** — GVA_nm = Σ_j (market VA content of final-demand item j) × D_j — and its employment and
investment then follow from the FOC given that output (G4). That is production's `yhat_nm_dem` device made exact, and it is what G3 requires.
The design is coherent with this reading and incoherent without it.

**Q2. "At all times" means contemporaneous delivery legs, not PAC targets.** Exports are a PAC host adjusting to a target. If mining capacity
enters only the export TARGET, actual exports lag and the wedge absorbs the difference for several quarters; d(GVA) = d(GDP(E)) then holds
only in the long run. The twin already has the right device once — `AU_X_RES_USE` (ROW N1.10c) is a **use-side** leg, contemporaneous in
growth. G3 "at all times" therefore means: every supply-driven sector delivers through a use-side leg at its IO coefficient (mining → X_res,
agriculture → X_ag and inventories, dwellings → the RENT component of C), with the market sector absorbing the remainder by construction.

**Q3. The "1 % → 1 %" claim is approximately, not exactly, an identity.** The IO bridge (`data/io_bridge_coefficients.csv`, row `mn_xres`)
gives mining VA content per $ of resource exports = 0.735. With `w_qn_m` = 0.118 and resource exports = `w_x·w_x_res` = 0.129 of GDP, 80 % of
mining VA (0.095 of GDP) is in exports and 20 % (0.023) in domestic use (`mn_c`, `mn_ib`, `mn_g`, `mn_xoth`). So +1 % mining GVA → +1 % resource
exports **only if domestic mining use scales pro rata**; delivered through exports alone it is +1.24 %. The bridge gives the exact number
either way — the point is that the mapping must be WRITTEN from those rows, not asserted as 1:1. ⭐ Those rows exist and are labelled
"identity-closure row 2026-08-04; currently UNROUTED in au_pac.mod": the exact GVA↔GDP(E) mapping G8 asks for is already in the repo and is used
by neither model.

**Q4. Two goals contradict production as ported.** (a) G7 says OD has NO labour; production's `dln_y_star_dw` (au_pac.mod:2437) and the
twin's `AU_Q_DW` (:3109) carry a `(1 − kappa_qh)` = 0.05 labour-supply leg (`kappa_qh = 0.95`, production's own comment: "~1"). Meeting G7 is
`kappa_qh = 1`, a disclosed departure. (b) G4 "fully derived from FOC" includes the price FOC P = μ·MC(W, r); the twin's price target is
deliberately its own de-drifted path, NOT unit labour cost (ROW 11.14, which fixed the CPI-persistence defect), and ECB-MC's price equation is
likewise a Phillips curve on gaps with no ULC level. The FOC is carried instead by the WAGE side: `AU_RW_L = log W − log PQ_NM − PROD − const`
error-corrects the real wage to marginal product. That is one equation for one FOC and is consistent — but it means G4 is met through the
wage equation, and re-opening 11.14 to put ULC back in the price target would re-open a landed defect. Recommend: G4 is satisfied as is; say so.

**Q5. G8's last clause is the largest gap, and it is not an industry question.** "No money/income flows disappearing between the GDP accounts"
needs the THIRD account. The twin has GDP(P) (M1: five VA levels + wedge, exact to 3e-13) and GDP(E) (M2: nominal components, `AU_YEN`), and on
the income side only `AU_COE = AU_W·AU_N` (:3094). There is no GOS, no GDP(I) identity, and household/corporate income reach demand through
production's GAP-based proxies (`AU_YH_INC_AGG`, `AU_CF_IBM_GAP`), not through accounting flows. So today nothing CAN check that flows do not
disappear, because the account they would disappear from is not written. Production has the same gap. **G8's closure is a GDP(I) account:
GOS_i = VN_i − COE_i − TLS_i by sector, GDP(I) = ΣCOE + ΣGOS + TLS, walled equal to GDP(P) and GDP(E); then household income = COE + distributed
GOS + transfers − taxes and corporate cash flow = retained GOS, replacing the proxies.** That is a rewrite of the income side of the
consumption and investment blocks, and it is the one item here that goes beyond both production and ECB-MC.

⚠ **On the 2026-07-23 IO scoping ("do NOT do the big rewrite; Option C never").** That verdict was about PRODUCTION at order 1, where fixed-
coefficient IO is a linear re-expression of the live bridge with zero marginal IRF content. The twin is solved nonlinearly in LEVELS with exact
identities, and today its wedge absorbs 61 % / 83 % / 100 % of a farm / dwelling / non-market supply gap (§1.-524) — the case the 07-23 verdict
explicitly excluded. Its "Option C never" concerned re-estimating division-level PAC speeds, which nothing here proposes. The verdict stands for
what it ruled on and does not bar this module.

## 2. The current model against each goal `[stated]` unless marked

| goal | status | evidence |
|---|---|---|
| G1 C, G, X, M | **MET** (plus IB_M, IB_NM, IH, IG, IV) | one PAC host each; G/IG from the fiscal block |
| G2 investment from industries | **MET** for mining (`AU_IB_M` chain), non-mining (`AU_IB_NM`), dwellings (`AU_IH`), public (`AU_IG`) | :2261 target with the user-cost gap; mining P63 chain |
| G2 employment from industries | **PARTIAL** — ONE aggregate PAC host (`AU_N`) with three Leontief leaves (M3) and market as the RESIDUAL; production is identical | :2321, :3053-3062 |
| G3 d(GVA) = d(GDP(E)) | **NOT MET, measured** — wedge share drifts +0.59 pp of GDP over the no-shock path; a +1 % farm/dwelling/non-market gap delivers 39 % / 17 % / 0 % to GDP | §1.-524 and its evidence |
| G4 market from the FOC | **MET in the PAC sense** — employment target carries the CES real-wage leg −σ(1−ρ) (N1.14b/N1.15), investment target the user-cost gap at `sigma_nm_w`, the real-wage ECM is the labour FOC; output is demand-determined | :2333 (MCE) / base :2456, :2261, :2618-2621 |
| G5 mining supply chain | **MET in structure**: PCOM → `AU_CF_IBM_GAP` → `AU_IB_M` → `AU_KM_L` → time-to-build capacity `AU_QNM_CYC` (+ labour leg, MI8) → `AU_X_O` target and `AU_X_RES_USE` use leg → `AU_NLEAF_M`. **Delivery coefficient not IO-exact** (`au_eta_xm`, `au_x_qm_leff`, not `mn_xres`) | :2191, :2246, :2651, :2924, :3053 |
| G5 agriculture | **PARTIAL** — exogenous AR gap; capacity is `AU_ELS_L` (a SUBST for production's ag potential); delivered via `AU_X_AG_USE`, `AU_IV_AG` at 39 % | :2947, :2933, :2963 |
| G6 non-market ← G/IG | **MET in direction** — `AU_Q_NMK_DEM_L` cumulates G/IG at the `n_*` intensities, `AU_Q_NMK` follows; **but `eps_nmk` is a GVA residual that raises non-market output with G fixed** — under G6 that shock has no meaning and should be a leaf-productivity shock; and the GVA it creates never reaches GDP (§1.-524's Okun incoherence is THIS) | :2878, :2884, :3106 |
| G7 OD pure capital | **NOT MET** — `kappa_qh = 0.95`: a 5 % labour-supply leg in dwelling potential (production's too) | :3109; au_pac.mod:2437 |
| G7 OD → C_rent | **PARTIAL** — one consumption host; the dwelling-services leg `au_chi_csup·s_crent·Δ(dw gap)` carries a fraction (delivery 17 %, wrong sign on impact) | :2125 |
| G8 IO exact mapping | **NOT MET, but the data is in hand** — 133 bridge coefficients incl. the unrouted `mn_*`, `n_*`, `dw_*`, `ag_*` identity-closure rows; the twin routes only the import-content (`w_iad_*`) and the within-market (`m_*`, `n_*`) intensities | `data/io_bridge_coefficients.csv` |
| G8 constant TLS share | **NOT MET on the projection** (the +0.59 pp drift IS the wedge share moving); ⚠ on HISTORY the share is not constant either (the GST, 2000Q3) — the identity can only be imposed on the projection, with history carrying the data | `sector_layer_report.txt` |
| G8 no flows disappear | **NOT CHECKABLE** — no GDP(I) account exists (Q5) | :3094 is the only income-side identity |

## 3. Build workflow — eight rows, in dependency order, each with a Tier 0/1 check and a landing battery; exit test named before the build
| row | build | exit test | departs from |
|---|---|---|---|
| **IG0** instrument first | the THREE-ACCOUNT WALL: `GDP(P) = GDP(E) = GDP(I)` to 1e-12 on every solve, with GOS_i = VN_i − COE_i − TLS_i as identities; a LEAK report printing the wedge share and each sector's delivery ratio every battery; the projection wedge-drift wall (MI7a's exit) | the wall exists and FAILS today (drift +0.59 pp; delivery 39/17/0) — a wall the control already passes measures nothing | nothing |
| **IG1** = MI7a | make the sector layer's projection add up (first suspect: the dwellings capacity leg growing slower than potential) | wedge share flat on the no-shock path to 0.01 pp | nothing |
| **IG2** the exact IO mapping | route the identity-closure rows: GVA_nm and GVA_nmk from final demand by IO; wedge = TLS share × GDP with SD ≡ 0; market GVA the residual (Q1) | d(GVA) = d(GDP(E)) exact on every arm; M1's `AU_Q_NM`/`AU_Q_NMK` become IO-derived | production (which uses `yhat_nm_dem` + a diagnostic `ln_Q_E` at θ_E = 0.1) |
| **IG3** supply pass-through | use-side legs at IO coefficients: mining → X_res (`mn_xres`), agriculture → X_ag + IV_ag, dwellings → C_rent (`s_crent_val`) — contemporaneous (Q2) | +1 % mining GVA moves resource exports by the bridge's number IN THE SAME QUARTER; wedge share unchanged | production's target-side legs |
| **IG4** OD pure capital | `kappa_qh = 1`; C split into rent (← `AU_KDW_L`) and non-rent (the PAC host) | a dwelling-investment shock moves OD GVA and C_rent one-for-one, employment not at all | production (0.95) |
| **IG5** industry employment | N = Σ N_i; market N from the CES FOC (the current host, restricted to market output); leaves become the sector hosts; the M4 composite becomes exact | u-gap = f(Σ N_i) with no residual sector; Okun on every sector shock right-signed | production (one host + leaves) |
| **IG6** non-market shock re-cast | retire `eps_nmk` as a GVA residual; a productivity shock in `AU_NLEAF_NMK` instead | a non-market shock moves employment, not GVA, with G fixed | production |
| **IG7** the income account into behaviour | household income = COE + distributed GOS + transfers − taxes; corporate cash flow = retained GOS; the gap-based proxies retired | the LEAK report reads zero on every arm; the consumption and investment IRFs re-adjudicated (they WILL move) | production and ECB-MC |

Order matters: IG0 before anything (it is the exit test of the rest); IG1 before IG2 (the θ device or the exact mapping against a drifting
wedge breaks goal 1); IG2–IG4 are the G3/G8 core and can land one battery each; IG5 and IG7 are the two re-architectures and should each be a
phase with its own spec, control model and class-table adjudication — IG7 will move the consumption and investment IRFs and is the row most
likely to need the principal's re-adjudication of the class bands.

## 4. What I would rule now, if asked
1. Adopt reading Q1 (market non-mining GVA is the demand residual) explicitly, in the register; every later row leans on it.
2. Adopt Q2 (use-side legs) as the meaning of "at all times".
3. Do NOT re-open ROW 11.14 for the price FOC (Q4b); record that G4 is met through the wage equation.
4. Build IG0 immediately — it is MATLAB-cheap, changes no behaviour, and turns G3/G8 from prose into a number the battery prints.


## 5. AMENDMENT 2026-09-23 (the principal: "i don't want/need GVA = GDPE at all times, that was a mistake … d(GVA) = d(GDPE) for a simulation")
**G3 is restated.** GDP(E) = GVA + taxes less subsidies on products + the statistical discrepancy, so levels never coincide. The corrected
invariant, and the one the QA's "no flows disappearing" (Q5) actually needs, is:

> **In any simulation, GDP(E) − GVA is exactly the taxes-less-subsidies implied by the IO tax coefficients on final demand, and the
> statistical discrepancy is identically zero.** d(GDP(E)) = d(GVA) + d(TLS), with d(TLS) fully accounted.

Three things follow, and two of them change rows:
1. **It holds every quarter by ACCOUNTING without contemporaneous export delivery.** Supply-driven output not yet exported is INVENTORY
   investment — a GDP(E) component, not a wedge. The twin already carries the buffer: `AU_IV_M`'s coefficient is `w_qn_m − mn_xres_c·w_x_res·w_x·
   eta_xm·chi_xsup` (mining's VA share minus its exported share) and `AU_IV_AG` is the farm counterpart (:2983, :2986). PEER-A does the same
   (stock changes `snn`/`sfm` as buffers; `xmin` lagging capacity six quarters). **IG3 is re-scoped:** from "contemporaneous use-side export
   legs" to "inventory buffers and delivery legs at IO coefficients; export ECMs keep their own speeds". Smaller, and now PEER-A-like rather
   than stricter than PEER-A (§3 item 2 of the cross-check is resolved in PEER-A's favour).
2. **Taxes less subsidies are IO-weighted on final demand, not a constant share of GDP.** The bridge carries twelve `tax_*` rows
   (`tax_c` 0.0136, `tax_ib` 0.0099, `tax_x` 0.0104, `tax_xres` 0.0063, `tax_xag` 0.0227, …: net product-tax content per $ of each
   final-demand category); PEER-A's `gits = xrgits·egits` is the same device. So the wedge moves with the COMPOSITION of demand, exactly. Under a
   composition shock d(GVA) ≠ d(GDP(E)) in percent terms, and should not be — the tax content differs by component. What is invariant is
   **discrepancy ≡ 0**. **IG2 is amended:** the wedge is `Σⱼ tax_j·D_j` (IO), not "TLS share × GDP".
3. **IG0's wall is sharpened:** `GDP(E) − ΣGVA − Σⱼ tax_j·D_j = 0` to 1e-12 on every solve (the discrepancy), plus the leak report. On HISTORY
   the discrepancy is the ABS data (non-zero, and the GST step in 2000Q3 sits in `tax_*`'s history); the wall applies to the projection.
The rest of the order is unchanged. G8's "1 % mining GVA → 1 % mining exports" is now read as "→ 1 % of mining gross output across exports,
domestic use AND inventories in the same quarter, with exports converging at the export ECM's speed".
