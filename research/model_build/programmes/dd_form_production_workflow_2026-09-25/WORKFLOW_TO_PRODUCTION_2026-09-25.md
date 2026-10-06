<!-- twin mod_sha1: 12468d041339 (consumption_joint.mod, battery L135A) | repo-head: 95e69a38 | written: 2026-09-25 | rulings R88–R95 taken 2026-09-25 (§1.-579), §5 rewritten -->
# WORKFLOW — from the L135A dd-form twin to a production model whose IRFs sit in the class ballpark

**Written for:** the principal (David) deciding what to do next, and the sessions that will run the rows. Every number below is
read from a battery artefact or a register entry named beside it; nothing is typed from memory. Where a claim is my reading of the
evidence rather than a printed fact it is marked `[inferred]`.

**Read this beside:** the charter `research/model_build/programmes/dd_form_production_2026-09-16/prompt.md` (§13 "done means"), the declaration workflow
`WORKFLOW_TO_DECLARATION_2026-09-19.md` (§2 "finished state"), the scoreboard `dd_twin/L135A.done`, the class table
`dd_twin/probes/class_table_report.txt`, the ledger `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md`, and the register.
The eight rulings it needed were taken under the principal's delegation on 2026-09-25 (R88–R95, register §1.-579; STANDING_CLAUSES v21); §5 records them. The ledger carries the rows (phases P0–P7, SYNTHESIS A44); `PROMPT_NEXT_SESSION.md` beside this file starts a session on them.

---

## 0. The one-paragraph answer

The model is structurally complete and correct on its own walls. It compiles and solves in all three regimes (R0 backward, HY, full
MCE), the pilot gate and every PF correctness wall pass, permanent supply and nominal shocks are exactly neutral (LR1, LR2, LR4 PASS in
all regimes), the income account is closed (IG0–IG7), and the sector layer adds up. **What it is not yet is a model whose impulse
responses sit in the class ballpark.** Of the 40 banded cells per regime, 16 / 21 / 15 (R0 / MCE / HY) are inside their class band;
13 (cell, regime) pairs carry the *wrong sign* against a class consensus; 21 LR3 rows (temporary shocks leaving a level trace in the
forward regimes) are pinned open; and every PAC speed is still production's (R-CUT). The gaps cluster into **six** blocks of work, and
the biggest single one is the **fiscal shock**, where the twin has the wrong sign on CPI, imports and business investment in every
regime. The workflow below orders them: retire the production-parity instruments first (they are noise in every battery), then the
three IRF clusters (fiscal, external/FX, labour), then the LR3 slow mode, then aggregation, then estimation, then declaration. Rough
size: 30–40 rows, 12–18 full batteries, the rest mini runs.

---

## 1. Where the model stands — measured on L135A (2026-09-25)

| dimension | state | evidence |
|---|---|---|
| model | 479 endogenous (407 declared + 72 aux), 163 exogenous, 770 parameters, 13 blocks, 7 PAC hosts; `mod_sha1 12468d041339` | `L135A.done`; `twin_model_object.json` |
| regimes | R0 backward (forecast mode), HY (`consumption_joint_hyb.mod`, regime of record row 9.1), full MCE (`_mce.mod`, L96B); all three solve at T = 200; HY 400-q drive-off reference solves (relres 1.5e-15) | D1 PASS, `pf_phase2_report.txt` |
| **D0 exact tier** | LR1, LR2, LR4 PASS in all regimes. **LR3: 4 / 6 / 11 rows failing (R0 / MCE / HY), 21 pinned OPEN**, owner Phase N2; 78 rows CONVERGING under R75; none new at L135A | `lr_neutrality_report.txt`, `lr_pin.txt` |
| **D2 class bands** | inside 16/40 R0, 21/40 MCE, 15/40 HY; twin-own (production not outside the same side) 16/25, 21/30, 15/25; 8 cells beyond 2× the nearer edge (all pinned) | scoreboard D2 |
| **D2′ plausibility** | PASS, 0 implausible | scoreboard |
| **D3 class sign** | 110 agree, **13 DISAGREE** (all ratcheted OPEN): eps_g CPI ×3 regimes, eps_g imports R0/HY, eps_g … see §2.2; 1 regained at L135A | scoreboard D3 |
| D4 | anticipation PASS; regime ordering: twin dampens toward MCE (agrees ECB-(RE)BASE); **HY (−0.68) outside the R0/MCE bracket (−0.56, −0.46)** — disclosed, not a wall | scoreboard D4 |
| D5 walls | PASS (W2, W3a–e, E2/E3, TIER 1 ×3) | scoreboard D5 |
| no-shock baseline (R0, launch 2026Q1) | inflation Q4–Q8 2.33–2.47 %; **u-gap hump +0.87 pp @Q3** (EMP1 ruled: a wage-block property); GDP Q1 +1.11 %; property-income gap +6.5 % @Q200 (R86 disclosed); wedge share drift −0.10 pp over 200 q | `ig7c2_built_t0.txt`, `sector_layer_report.txt` |
| coverage (Check C) | 377 production equations: 47 DDFORM, 158 PORT, 76 PARTIAL, 58 SUBST, 11 MINT, 29 ABSENT (every ABSENT has a final ground: DATA-BLOCKED / OUT-OF-CHARTER / DESIGN / RULED) | `coverage_map_pin.txt` |
| estimation | **R-CUT-1/2/3 (§1.-357): PAC speeds are production's**; natively estimated: the resource-export host (IG3), the supply CES, a few dyn_ols targets. IG7e (§1.-576): no consumption income tilt identified on the ABS flows | row 12.4, `exports_block_report.txt` |
| forecast mode | R0 add-factored projection with `res_carry='hosts'`, one conditional-path smoke test (row 12.2); **known artefact**: the demand gap parks at −12 % of capacity and the u-gap below NAIRU under the carry (§1.-428) | `FORECASTING_MODE.md` |
| data | `manual_data_quarterly.csv` to 2026Q1; launch 2026Q1; ABS series throughout | `build_dbase.m` |
| guards | 25 PASS; **Z FAIL (48 DEFECT legs) and Q FAIL (41 stale pin notes) standing for weeks; PHASE ATTRIBUTION: ABORTED in every battery** — all three belong to the retired production-parity object (row N0.3, never executed) | `L135A.done` guard sweep |
| documents | RDP §2.7 dimensions and §11 twin table current (Checks I/TT/U PASS); `PRODUCTION_READY_DECLARATION_v2.md` (2026-09-14) is the twin's, pre-charter — v3 not written | rows 12.1–12.3, D.1 |
| ledger | 235/273 rows LANDED/RULED, 17 OPEN, 2 BLOCKED | Check O |

**What "in line with its class" is measured against.** `class_bands.txt` v2: FR-BDF 2019/2026, ECB-BASE, ECB-(RE)BASE, MARTIN, DINGO,
RSH, on **five shocks** (eps_i 100 bp, eps_g +1 % of GDP, eps_s 10 % appreciation, eps_tot_perm +10 % permanent, eps_wdr +1 %
permanent) — 40 banded legs, 10 sign-only. The other five arms the class table runs (eps_c, eps_pibar_au, eps_ustar A/B, eps_pop_bar)
have **no bands** and are unscored. Bands are warnings; the SIGN column is the wall (clause 3′).

---

## 2. The gaps, by kind

### 2.1 Gaps that are the charter's own exit conditions (charter §13 / workflow §2)

| # | gap | evidence | status |
|---|---|---|---|
| A1 | **D0 not PASS**: 21 LR3 rows open — `LR3/eps_pibar_au` slow-mode family (17, R83) in all regimes on `AU_G`, `AU_HH_COR`, `AU_IG`, `AU_K`, `AU_KB_NM`, `AU_Q_NMK_L`, `AU_YER`, `AU_YSTAR_L`, `K_over_YSTAR`; `LR3/eps_i` NFA/GDP and exports in HY and MCE (the NFA stock does not return after a monetary shock: +0.13 / +0.17); `LR3/eps_pibar_au/R0/AU_IB` | `lr_pin.txt`; §1.-462, §1.-567 | Phase N2 owner; **N2.2 OPEN** (ten measurement sub-rows N2.2a–j RULED; the fix row never landed) |
| A2 | **13 D3 sign disagreements** (a production model in the class ballpark has none; the charter keeps D3 a wall on *loss*, so these are carried debts, not kills) | scoreboard D3 | rows 11.19 / 11.21 OPEN; the fiscal cluster has **no row** |
| A3 | **E.1 estimation**: speeds are production's; the charter (§11.7) says re-estimate speeds and short-run dynamics, re-mint companions | row 12.4 RULED, E.1 OPEN | needs the principal to lift R-CUT |
| A4 | E.2 class bands v3 for the LR arms' transitions; E.3 the ballpark disclosure | OPEN | instrument rows |
| A5 | D.1 declaration v3, D.2 cutover (banner, `model_facts`/exporter re-pointed, forecast mode verified, register §3 rewritten) | OPEN | end state |
| A6 | Feature list: closed on grounds (Check C PASS, ABSENT-without-ground = 0). Two BLOCKED rows remain as *features*: 5.5 the term-premium shock is **inert** (res_AU_TP moves one variable, itself) and 3.6 the eps_g policy-rate sign object | ledger 3.6, 5.5 | 5.5 is a live-feature gap (a class model has a term-premium shock) |

### 2.2 The IRF clusters — where the twin is outside the class and why (twin-own first)

Read from `class_table_report.txt` (R0 / MCE / HY; bands in the leg's units).

**Cluster F — the fiscal shock (eps_g, +1 % of GDP, transitory).** The largest and least-owned. Five legs wrong or far out in every
regime, and a coherent story `[inferred]`: the twin's spending shock raises the policy rate too much (through an over-responding
unemployment gap), appreciates the currency, and the appreciation drives CPI *down*; the rate rise crowds out business investment (−1.8 %)
far more than any class model, and because the import absorption index carries C and IB at higher import contents than G
(`imports.mod:237-238` — G and IG ARE in the index, `[stated]`), the crowded-out private demand takes imports *down* with it. So the
import sign is downstream of the investment sign, and the CPI sign downstream of the rate.

| leg | class band / sign | twin R0 / MCE / HY | cause class |
|---|---|---|---|
| cpi_inflation_yy_pp | +0.147..+0.445, AGREE+ | **−0.10 / −0.03 / −0.08** (D3 DISAGREE ×3) | INHERITED (production −0.025) — but production is no longer the benchmark |
| imports_pct | +0.41..+1.13, AGREE+ | **−0.56 / +0.36 / −0.64** (D3 DISAGREE R0, HY) | INHERITED R0/HY; PF OPPOSED |
| business_investment_pct | +0.58..+1.32, AGREE+ | **−1.77 / −1.10 / −2.30** (3.06×/3.97× the edge, pinned) | INHERITED (production −0.70) |
| unemployment_rate_pp | −0.44..−0.19 | −0.57 / −0.33 / −0.54 | TWIN-OWN (Okun: GDP inside, labour over-responds) |
| policy_rate_ann_pp | +0.22..+0.28 | +0.41 / +0.23 / +0.37 | TWIN-OWN (the Taylor input; row 3.6 BLOCKED) |
| gdp_pct | +0.855..+1.24 | +1.04 / +0.95 / +0.99 inside | — |

**Cluster X — the external shocks.**

| shock / leg | class | twin R0 / MCE / HY | cause |
|---|---|---|---|
| eps_s consumption_pct | −0.9..+0.3 | +0.36 / +0.15 / +0.37 (R0, HY outside) | TWIN-OWN — row 11.19 OPEN |
| eps_s business_investment_pct | −2.6..+1.7 | **+2.78 / +1.72 / +2.95** | TWIN-OWN — an appreciation *raises* business investment by 3 % `[inferred: the imported-capital-goods relative price via the user cost]` |
| eps_s dwelling_investment_pct | −0.65..+3 | −1.12 / −0.70 / −1.11 | INHERITED (production −1.17) |
| eps_wdr gdp_pct (permanent +1 % world demand) | +0.105..+0.21 | **+0.012 / +0.07 / +0.07** | TWIN-OWN — at Q200 the fiscal/consumption offsets eat the export gain (UP-fiscal) |
| eps_wdr business_investment_pct | +0.165..+0.55, AGREE+ | **−0.31 / −0.31 / −0.44** (D3 DISAGREE ×3) | **OPPOSED** (production +0.15) — row 11.21 OPEN |
| eps_wdr exports_pct | +0.34..+0.95 | +0.32 / +0.32 / +0.32 (just under) | TWIN-OWN |
| eps_wdr imports_pct | +0.43..+0.565 | +0.20 / +0.21 / +0.20 | INHERITED |
| eps_tot_perm consumption HY | AGREE+ | −0.18 @Q160 (D3 DISAGREE HY; R0 regained at L135A) | slow HY mode |
| eps_tot_perm dwelling_investment | AGREE− | +0.21 / — / +0.22 (D3 DISAGREE R0, HY) | sign-only row; also eps_pQ_nm dwelling +0.48 (AGREE−) |
| eps_i i10y_ann_pp | +0.108..+0.275 | +0.21 / **+0.40 / +0.31** | forward regimes over-shoot the 10-y impact; band split unknown |

**Cluster L — labour.** Unemployment over-responds on every demand shock: eps_i +0.63 / +0.31 / +0.62 pp against a class point 0.353
(n = 1); eps_g −0.57 / −0.33 / −0.54 against −0.44..−0.19; the u-gap and u-rate legs move together. GDP is inside on both shocks, so
this is the Okun coefficient — the employment host's response to the output gap — not demand. Related open objects: N1.14 (the
ECB-MC real-wage leg in the employment target, built as a switch, strength is the principal's choice; −1.0 gives an undamped cycle),
the no-shock u-gap hump +0.87 pp (EMP1), and the MCE labour split (N2.2j: MCE puts a permanent supply gain into participation and
unemployment instead of employment).

**Cluster M — monetary transmission (mostly in band).** GDP −0.56 / −0.46 / −0.68 inside (−0.68..−0.147; HY at the edge);
consumption −0.65 / −0.43 / −0.70 against −0.3..−0.12 (INHERITED, production −0.73; the R58-implausible overshoot was fixed by
11.23 but the level is still 2× the class edge); dwelling investment PF −0.52 outside a −2.5..−0.64 band; policy rate R0/HY −0.36
vs −0.28..0 (INHERITED). D4: HY amplifies beyond R0 where the class has HY between R0 and MCE — disclosed.

**The INHERITED doctrine is now a gap in itself.** 15 / 10 / 15 cells per regime are excluded from D2c because production misses the
same side. The charter retired production as the benchmark (§1, §5): *those cells are the twin's to fix*, and the fiscal cluster is
almost entirely made of them. E.3 already says "the INHERITED split is moot once production is not the benchmark". §5 asks for the
ruling that makes it so.

### 2.3 Structural questions still open (each changes IRFs when built)

| id | object | evidence | why it matters for production |
|---|---|---|---|
| MI7 | **GDP aggregation direction**: the twin's GDP is the exact expenditure identity with an exogenous remainder; a +1 % farm / dwelling / non-market supply gap reaches GDP 39 % / 17 % / ≈0 % (production 100 %), and since M4 a non-market boom moves the u-gap −0.079 pp with GDP flat (an Okun incoherence) | §1.-524 scope, `MI7_SCOPE.md` | supply-side shocks and the forecast decomposition are wrong by construction until MI7b (production's `theta_E` device, θ READ) lands; its precondition (the wedge drift) is now −0.10 pp over 200 q — met by the IG module |
| θ_dem lock | `au_theta_dem = 0` locked (R60); the demand gap is a pure integrator and **parks** at −12 % of capacity in the forecast baseline (§1.-428); charter §11.3 recommends reopening under this charter | §1.-428, prompt §11.3 | the forecast product's slack reading is an artefact; LR1 "requires the demand gap to close" per the charter |
| N1.14 | the wage-employment leg's strength (−0.06 production / −0.54 CES / −1.0 ECB-MC) | §1.-500 | the Okun cluster and the HY amplification |
| N2.2 | the slow forward-regime mode (policy rate × user cost × capital × unemployment): named, measured ten ways, not fixed; the ECB-MC wage-slack form (N2.2g) fixed the reference baseline but failed 11 supply arms alone | §1.-474..-486 | the 21 open D0 rows and the eps_tot_perm HY sign |
| N1.6e | population extrapolated on the projection at `au_g_pop` — built and measured (house-price gap −5.9 % → −0.17 %), **awaiting its landing battery** | §1.-492 | a cheap landing that removes a no-shock housing artefact |
| IG1 | the wedge-share drift (was +0.59 pp; now −0.10 pp after IG2–IG7) — close by measurement | `sector_layer_report.txt` | precondition of MI7b |
| CPI1 | headline CPI under a permanent target shift — LR4 passes in all regimes since PC0′/N3.x; the row is OPEN by history, not by measurement | §1.-558, L135A LR4 PASS | close by measurement or state what is still owed |
| 5.5 | the term-premium shock is inert (`res_AU_TP` reaches nothing); the `+tp` term in `AU_I10Y_GAP` was never ported | §1.-345 | a class model has a term-premium shock; blocks the eps_tp class row |
| 8.1 | the FEER re-land row is OPEN at L55A, but N2.1 (L106A) landed the NFA closure and the `au_s_nfa` FEER leg in production's form | §1.-472/-473 | supersede 8.1 by N2.1, in writing |
| R86 | the no-shock property-income gap sits +6.5 % above launch at Q200 (the market profit share's slow path) | §1.-575 | disclosed; a forecast user sees a rising household property income for a decade `[stated in the T0 evidence]` |

### 2.4 Production-use gaps (not in the charter, needed to *run* the model)

| id | gap | evidence |
|---|---|---|
| P1 | **The standing battery carries three permanently failing/aborting instruments** (Check Z 48 DEFECT, Check Q 41 stale, PHASE ATTRIBUTION ABORTED) — all production-parity. Staleness is this project's dominant failure mode: a guard that always fails is not a guard | `L135A.done`; row N0.3 OPEN since 2026-09-16 |
| P2 | Forecast mode is smoke-tested on R0 only (one conditional path, policy rate); no conditional-path test on an external path (commodity price, world demand), no vintage-update rehearsal (build_dbase → pilot → calibration → projection on a new quarter of data) | `FORECASTING_MODE.md`, row 12.2 |
| P3 | The forecast baseline's slack reading (demand gap −12 %, u-gap below NAIRU) is a documented artefact of `res_carry='hosts'`; a user cannot read slack off the projection | §1.-428 |
| P4 | Harness debts FB.4 (pereq iteration count under-reported ~2×) and FB.5 (the R1 Newton device runs on every terminal pass, 56 % of a ramp's wall clock) — cost, not correctness | ledger FB.4/FB.5 |
| P5 | `model_facts.py` / `export_model_object` / the pre-commit checks G, I, P read production's `model_object.json`; the twin has its own exporter and Check I is twin-scoped by a text window — the cutover has to re-point them (D.2) | CLAUDE.md, `check_paper_dims.py` |
| P6 | The RDP describes the twin as "the second form" (§2.7, §11); after cutover the whole RDP changes its subject — that is a documentation programme of its own, not a hand act | `documentation/rdp/` |

---

## 3. The workflow

**Standing rules (unchanged):** one build, one adjudicated fix, land or revert; every row pre-registers its bars and every shock its
change can reach; scored on D0 first; the mini battery (`run_mini.sh`, ~10 min) on every iteration, the full battery (`run_step_fast.sh`,
~65 min) at a landing or a re-pin only (R71/R73); a NEW D0 failure, a LOST class sign, any D5 wall, a shrinking row set, or an
unadjudicated D2′ implausible cell kills; comparator bands warn, walls block; never impose against a significant estimate; read every
D-row and every guard before adjudicating; no `dynare/` edits before D.2. ⚠ After a mini-only run, restore the landed
`lr_neutrality_report.txt` (`git checkout`), or D0 reads the mini's 4-arm report.

**Ordering principle.** Instruments first (so every later battery is readable), then the IRF clusters in the order of *how many wrong
signs each removes per battery*, then the LR3 slow mode (which the cluster work will move anyway), then aggregation (which changes the
supply side every cluster was tuned on — so it goes after them, or before all of them; not in the middle), then estimation on the final
structure, then declaration.

### Phase P0 — instruments and bookkeeping (no model change; 3–4 sessions, 0 full batteries)

| row | object | acceptance |
|---|---|---|
| **P0.1 = N0.3** | Retire the production-parity object: drop `run_shock_battery.m`, `run_equivalence_battery.m`, `phase_attribution`, Check Z and Check Q from `run_step_fast.sh` and `run_guard_sweep.sh`; keep the scripts runnable by hand; one measured last run against L135A's token so the retirement is recorded, then the ruling | the next battery's guard sweep has **no standing FAIL and no ABORTED**; `check_three_regime.py` no longer prints D6's equivalence line as if it scored anything |
| **P0.2** | Close by measurement: IG1 (wedge drift −0.10 pp, state the bar it now meets), CPI1 (LR4 PASS in all regimes — say what, if anything, is still owed on *headline* CPI), 8.1 (superseded by N2.1, cite L106A), N1.14 (R92: the CES leg is the default since R79) | four ledger rows RULED with the measurement cited |
| **P0.3 = N1.6e** | Land the built population extrapolation (mini → full battery) | NO KILL; house-price gap no-shock artefact gone |
| **P0.4 = E.2** | Class bands v3 under R93 (new rows disclosure-first for one battery): (a) the LR arms' transitions (`eps_pop_bar`, `eps_eff_bar`, permanent `eps_pibar_au`) from FR-BDF/ECB-MC/PEER-A with `[vec]/[read]/[stated]` provenance, NA where unpublished; (b) **eps_c and eps_tp rows** from the same sources (the class table already runs eps_c; eps_tp waits on 5.5); (c) the 10-y leg for eps_i scored (row 11.12: a band with no cell) | `check_three_regime.py` reads them; a new "banded" count printed and pinned; no existing cell's band changes without a source line |
| **P0.5** | **Implement R88**: `check_three_regime.py` scores D2 on all 40 cells per regime, the production column printed as a comparator only; the R64 branch (D2c) REMOVED, not bypassed; ratchet re-based on 16/21/15 | the scoreboard prints one D2 count per regime, ratcheted from L135A's numbers |
| **P0.6** | The fiscal-cluster instrument: an R0 decomposition probe for eps_g (GDP components, imports by absorption component, CPI by import-price / domestic / exchange-rate leg, the Taylor inputs) — the 11.17 idiom, 22 s per run | `evidence/eps_g_decomp_L135A.txt` on the record, with the class signs beside each leg |

### Phase P1 — the fiscal cluster (eps_g): 3 wrong signs ×3 regimes, 2 twin-own magnitudes (4–6 rows, 2–3 full batteries)

Pre-registration for the phase, before any build: the class says a transitory spending shock raises GDP ~1, CPI +0.15..+0.45 pp,
imports +0.4..+1.1 %, business investment +0.6..+1.3 %, the policy rate +0.22..+0.28 pp, unemployment −0.2..−0.4 pp. The twin's
CPI, imports and business investment carry the opposite sign. Use P0.6's decomposition to choose *which* leg to measure; predict nothing
from one equation.

| row | object (ECB-MC form) | bars |
|---|---|---|
| **F1** | **Business investment on eps_g** (−1.8 vs +0.6..+1.3) — FIRST, because imports follow it. The import absorption already carries G and IG at their import contents (`imports.mod:237-238`, `[stated]`), so the import sign is the composition of crowded-out C/IB against added G. Decompose the investment response (P0.6): the accelerator leg vs the user-cost leg of the business-investment target; class models get the accelerator first and crowding-out later. Re-derive the target's weights from FR-BDF §4 / ECB-MC App. E with the line cited; if the user-cost leg is right and the *rate* is the driver, F1 waits on F3 | eps_g business_investment AGREE+ regained in ≥ 2 regimes; eps_i business investment stays inside (−3.3..−0.67); imports_pct re-read after |
| **F2** | **The CPI leg on eps_g.** Decompose: if the sign comes from the exchange-rate appreciation via import prices, the object is the FX response to a fiscal shock (the twin's UIP jumper reads the policy-rate path; class models appreciate mildly). If it comes from the domestic price PAC reading the gap with a lag longer than the shock, the object is the price target's gap leg | eps_g CPI AGREE+ regained in ≥ 2 regimes; eps_i CPI stays inside |
| **F3 = 3.6** | **The Taylor input.** The policy rate over-responds because the rule reads an unemployment gap that over-responds (Cluster L) — F3 is scored *after* L1; if the rate is still > 0.28 pp, the rule's weights (`au_taylor_u_r`, smoothing) are re-derived from the class (ECB-MC: inflation 1.5, gap 0.5, smoothing 0.85-class) with the source cited | eps_g policy_rate inside +0.22..+0.28 in ≥ 2 regimes; eps_i policy rate not worse |
| **F4** | **Imports on eps_g** (−0.56 / +0.36 / −0.64 vs +0.41..+1.13). Re-measure after F1–F3; if still negative with investment fixed, the object is the import-content weights `w_iad_*` (READ from the IO tables) or the price elasticity on the appreciation, both measurable in R0 in 22 s | eps_g imports AGREE+ regained in R0/HY; eps_i imports stays inside |

**Phase P1 exit:** D3 disagreements ≤ 4 (from 13), no new D0 row, D2 count up in every regime, everything disclosed.

### Phase P2 — the external cluster (eps_s, eps_wdr, the 10-y): 3 wrong signs ×3 regimes, 5 twin-own magnitudes (4–6 rows, 2–3 full batteries)

| row | object | bars |
|---|---|---|
| **X1 = 11.19** | eps_s → consumption +0.36 (R0/HY) and business investment +2.8 (all regimes): measure the appreciation's route into the two targets (the imported-goods relative price in the consumption deflator, the imported-capital price in the user cost). The class has an appreciation *lowering* both through demand; the twin's income/price effect dominates `[inferred]`. Object: the user-cost's import-price weight and the consumption target's relative-price term | eps_s business_investment inside −2.6..+1.7; consumption inside −0.9..+0.3 in R0/HY; eps_i user-cost legs unchanged (D3) |
| **X2 = 11.21** | eps_wdr → business investment OPPOSED (−0.31 vs +0.17..+0.55): a permanent world-demand rise should raise investment through the accelerator; the twin's RER depreciation (charter §11.8(b)) raises the user cost of imported capital `[inferred]`. Same object as X1, the other sign | eps_wdr business_investment AGREE+ regained in all regimes |
| **X3** | eps_wdr → GDP +0.01 at Q200 (class +0.1..+0.2): the UP-fiscal decomposition says consumption (−0.11) and government (−0.05) offset exports. Read whether the fiscal rule tightens on the higher output (a debt/tax rule reacting to the level) and whether exports scale with world demand at unit elasticity (FR-BDF form). Row may close as a *transition-vs-long-run* band question (the class quotes peaks, the twin's argmax is Q200) | eps_wdr GDP inside or the band re-read as a peak with source; exports ≥ +0.34 |
| **X4 = 5.5** | Port the `+tp` term into `AU_I10Y_GAP` so `res_AU_TP` reaches the economy; then the eps_tp class row (P0.4b) | eps_tp moves GDP/CPI with class signs; D4 anticipation unchanged |
| **X5** | eps_i 10-y impact in HY/MCE (+0.40/+0.31 vs +0.11..+0.28): the forward EH 10-y reads the full expected path; class models apply a term-premium VAR that damps the impact (device C). Measure whether the twin's premium VAR is live in the forward regimes | i10y inside in ≥ 2 regimes; E3 anticipation still declines with k |

### Phase P3 — the labour cluster (2–3 rows, 1–2 full batteries)

| row | object | bars |
|---|---|---|
| **L1** | **Okun over-response** (estimated under R89): the employment host's gap elasticity / speed against the class (unemployment on eps_i: 0.35 pp class n=1 vs 0.63; on eps_g 0.19–0.44 vs 0.57). Decompose employment vs participation vs hours on the two shocks in R0; the object is the employment target's gap weight (production's `a_n_y`-class) or the host's speed — **estimate it** (this is a speed; R-CUT lift needed, §5.2) | eps_i and eps_g unemployment inside in ≥ 2 regimes; GDP cells unchanged; no D0 loss |
| **L3 = EMP1′** | The no-shock u-gap hump (+0.87 @Q3): after L1 re-measure; if it persists, the launch real-wage state (EMP1's object, reverted once because it moved the hump to Q10 at +0.72) is re-tried on the new labour block | hump < 0.5 pp or disclosed with its mechanism |

### Phase P4 — LR3: the slow forward-regime mode (N2.2; 2–4 rows, 2 full batteries)

The 21 open D0 rows have one owner and one named loop (N2.2a). P1–P3 will move them (the policy-rate response and the labour
elasticity are two of the loop's four legs); re-measure first. Then:

| row | object | bars |
|---|---|---|
| **N2.2k** | Re-attribute after P1–P3: the four-switch decomposition of N2.2a re-run; which of the 21 rows remain and which leg carries them | evidence file; the row set named |
| **N2.2l** | The remaining leg shortened in ECB-MC form (the candidates N2.2a named: the wage-slack anchor's ρ — N2.2b's object, killed at 0.9885 on the mini; the CES capital response; the Taylor u-weight — done in F3; participation ρ). One switch per row, pre-registered on the eps_s ratio (R68: it must FALL) | Q400/Q200 ratio on eps_s < 0.86; no new D0 row; D3 holds |
| **N2.2m** | The `LR3/eps_i` NFA rows (HY/MCE NFA/GDP +0.13/+0.17): the FEER leg `au_s_nfa` is live (N2.1) but the stock does not return in 200 q in the forward regimes — measure the half-life implied by `au_s_nfa` and compare the class's (FR-BDF: the RER closes the NFA gap within ~50 q) | NFA/GDP under the R76 stock-ratio band in all regimes |

**Phase P4 exit = D0 PASS in all three regimes at T = 200** (the charter's exit condition 1). If rows remain that P1–P4 cannot move,
they go to the principal as an R83-style pin **with a stated mechanism**, not silently.

### Phase P5 — aggregation and closure (2–3 rows, 2 full batteries; R90 and R91 taken)

| row | object | bars |
|---|---|---|
| **MI7b** | Production's `theta_E` device on the twin's remainder: `AU_REST_DEM = R̄ − θ·(wedge share(−1) − w̄)·AU_YER(−1)`, θ READ from production (0.1), the wedge share reference the launch value (IG1's drift now −0.10 pp). Predictions P1–P6 in `MI7_SCOPE.md` | a +1 % farm / dwelling / non-market supply gap reaches GDP > 60 % by Q8 (production 100 %); no non-market Okun incoherence (u-gap moves with GDP); LR1/LR2 exact; no-shock GDP within 0.1 % of the L135A path over 200 q |
| **TD1** | Under R91, reopen the `theta_dem = 0` lock: the demand gap error-corrects toward zero at a class rate (ECB-MC's gap closes; FR-BDF's `yhat` is stationary), so the forecast baseline's slack reading is a forecast, not a park. Predict the baseline's u-gap and demand-gap path at Q40/Q200 before building | the demand gap returns toward 0 on the no-shock path (−12 % → within ±2 % by Q80); LR1 holds in all regimes; the eps_i GDP cell moves < 0.05; D3 holds |
| **R86p** | The property-income level (+6.5 % at Q200): once MI7b/θ_dem move the market profit share's no-shock path, re-measure; if still > 3 %, a Lintner payout (ECB-MC's dividend smoothing) on the same base | no-shock property gap < 3 % at Q200, or disclosed |

### Phase P6 — estimation on the final structure (E.1; 6–8 rows, one per block, mini each, 1 full battery at the end)

Under R89 (R-CUT lifted for the dd-form model). Ledger row E1.0 carries the order; one row per block is opened when reached. Order: hosts whose speeds the clusters touched first (employment, business investment, imports), then
consumption, dwellings, mining, prices, wages. For each block: `pac.estimate.nls` on the twin's own composite target, companions
re-minted; **AU rejections disclosed and the imposed family value kept where the estimate is insignificant** (IG7e's rule); a
significant estimate is never overridden. Re-run IG7e last (the income tilts, on the final consumption host).
Exit: each block's D0 unchanged or improved; D2′/D3 hold; the class-table count not lower than the phase-P5 pin.

### Phase P7 — declaration, cutover and production hardening (D.1, D.2 + P2–P6 of §2.4; 3–4 sessions)

| row | object |
|---|---|
| **D.1** | `PRODUCTION_READY_DECLARATION_v3.md` from the exit battery token: six D-lines per regime, the D0 table at T = 200 with Q100 beside Q200, the class table with every OUTSIDE cell's mechanism, the feature ledger closed; RDP §11 table regenerated; Check W refrozen |
| **D.2** | The cutover ruling; `au_pac.mod` banner-marked as the feature reference; `export_model_object`/`model_facts.py` re-pointed (or the twin exporter promoted and Checks G/I/P re-pointed); register §3's standing battery rewritten for the dd-form model |
| **FC1** | Forecast mode on the final model: conditional paths on the policy rate **and** on an external path (commodity price, world demand) — S1–S4 walls; the slack reading of the baseline documented after θ_dem |
| **FC2** | A **vintage-update rehearsal**: add one quarter to `manual_data_quarterly.csv` (or roll the launch back one quarter as a dry run), run build_dbase → pilot → calibration → projection, and record wall-clock, the changed add-factors and every hand act — this is what a production forecaster does each quarter and it has never been rehearsed |
| **FC3** | FB.4/FB.5 harness cost rows (optional; cost only) |
| **RDP** | Re-subject the RDP to the dd-form model: §2 dimensions and equations, §11 the three-regime IRF chapter, appendices from the twin exporter — a documentation programme, scheduled after D.2, not folded into it |

---

## 4. Size and sequence

| phase | rows | full batteries | notes |
|---|---|---|---|
| P0 instruments | 6 | 1 (N1.6e) | unblocks readable batteries; the INHERITED ruling changes the D2 numbers everywhere |
| P1 fiscal | 4 | 2–3 | removes up to 9 of 13 wrong signs |
| P2 external | 5 | 2–3 | removes 3 wrong signs, 5 magnitudes |
| P3 labour | 2 | 1–2 | L1 estimated under R89; N1.14 closed by R92 |
| P4 LR3 | 3 | 2 | D0 PASS is the exit |
| P5 aggregation | 3 | 2 | R90, R91 |
| P6 estimation | 7 | 1 | mini per block |
| P7 declaration | 6 | 1 (exit) | + the RDP programme |
| **total** | **~37** | **12–15** | at the current cadence (a landing battery ~65 min, a mini ~10 min) this is 8–12 working sessions plus reverts |

The previous programme estimated 25–35 landing batteries to declaration on 2026-09-19 and has since spent 40 (L96B → L135A) landing
the exact tier and the income account. The cluster phases are the part not yet started.

---

## 5. The rulings — TAKEN 2026-09-25 (R88–R95, register §1.-579; provisional, reversible by a register entry)

| ruling | decision | where it bites |
|---|---|---|
| **R88** | **INHERITED cells are the twin's to fix.** D2 is scored on all 40 banded cells per regime; production is printed as a comparator; D2c (R64) is retired; the ratchet re-bases on L135A's 16 / 21 / 15. Not an exit test (the charter retired the 80 % count). | P0.5 builds it; the fiscal cluster becomes visible to D2 |
| **R89** | **R-CUT lifted for the dd-form model** (it stands for `dynare/au_pac.mod`). Speeds, lags and companions re-estimated block by block on the twin's own targets; targets stay imposed with source; insignificant → imposed family value kept and disclosed; significant → never overridden. | L1 first; Phase P6 |
| **R90** | **MI7b adopted**: production's `theta_E` device on the remainder, θ READ (0.1), launch wedge reference; precondition met (−0.10 pp). | Phase P5, after the clusters |
| **R91** | **`theta_dem = 0` reopened under charter §11.3, in Phase P5 only**; R60 stands until TD1 builds. | TD1 |
| **R92** | **N1.14 closed by measurement**: the CES real-wage leg (`DD_TWIN_NLEG` default `ygap_rw`) has been the model of record since N1.15/R79 (`build_joint.m:27`); the row was stale. The Okun over-response is L1's object. | P0.2 closes the row; L2 is dropped from Phase P3 |
| **R93** | **Class-band set**: v2's five shocks stay the exit set; v3 adds the LR-arm transitions, eps_c, eps_tp and the eps_i 10-y leg with provenance; a new row is disclosure-first for one landing battery (calibrated on the control) before clause 3′ can kill on it. | P0.4 |
| **R94** | **D4's HY bracket stays a disclosure** (the class is split); anticipation stays a wall. | scoreboard unchanged |
| **R95** | **Forecast residual carry**: `res_carry='hosts'` (R9-P) remains the default through P7; FC1 re-measures against `'none'` on the final model after TD1, and the declaration states the default and the baseline's slack reading. | FC1 |

Nothing closed in CLAUDE.md or by R87 is reopened.

---

## 6. What this document does not claim

- No IRF is predicted here. Each cluster names the *legs to decompose* and the class sign to regain; the mechanism sentences marked
  `[inferred]` are hypotheses for the decomposition probe, not results (three wrong pre-registrations in one session came from
  partial-equilibrium reasoning in a GE model).
- The row counts are a plan, not a budget. Every previous estimate of batteries-to-declaration was low by ~1.5×.
- Nothing here re-opens a closed item: `alpha_c_r = 0`, the insulated belief VAR, the m = 1 recursion, the +1 PV restriction,
  `lambda_hyst = 0`, and IG7b (R87) stand. The `theta_dem` lock is the one closed item the charter itself (§11.3) asked to reopen.

---

## 7. How to run it

From the repo root, in a new session:

```
cd /Users/davidstephan/Documents/AUSPAC && claude "Read research/model_build/programmes/dd_form_production_workflow_2026-09-25/PROMPT_NEXT_SESSION.md and follow it. Start at P0.1."
```

The prompt file carries V0 (what to verify before trusting anything), the standing rules, the phase order and the stop rule. Every
row is pre-registered in `research/model_build/programmes/dd_form_production_workflow_2026-09-25/rows/ROW_<id>.md` before it is built.

