# FINDINGS — M6 STAGE 8b TRANCHE 2: **THE `nmk` CYCLE DOES NOT EXIST**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1 81c2819b66fc -> 0633c0ed9193 | repo-head 7626fdb2 | flags REGIME=0 COMFX=0 OPS=0 | written 2026-08-30 -->

Pre-registration: `PREREG_M6_S8_NMK_DEMAND.md`.

## §0 ✅ SEALED

Two full batteries, `S8T2C` and `S8T2E`. **The token blocks are IDENTICAL apart from the tag**, and
that was verified the way trap 33 requires rather than taken at face value: every artefact's mtime
beats run 2's start (07:56:13), and the abort counters agree at **1** in both — the standing
`PF BATTERY: ABORTED`, which is one of Check W's three unattributed regressions and is **present
identically in the committed baseline `S7L4C`**. That makes it **twelve** consecutive confirmations,
which is itself the argument §6.2 of the driver makes for adjudicating them in STAGE 8d.

`diff_legs.py` reports **no leg changed — verdict, peak quarter or value** against run 1 **and**
against git HEAD. `TOTALGAP = 99 against a pin of 99`; `INSIDE 12 against a pin of 12` — the ninth
consecutive step at pin. Guards end exactly where the session started: **B/C/D/F/L/R/S/T/V/Y PASS,
X 2 OPEN by design, Z(36)/U/W FAIL**. `Check I` PASS with the RDP's twin counts updated to
297/233/64/105/659 in the same step.

## §1 ⛔⛔⛔ THE HEADLINE — THE DRIVER'S §3.2 PREMISE WAS FALSE

`NEW_SESSION_PROMPT.md` §3.2 is titled *"BREAK THE `nmk` CYCLE. It gates 11 of STAGE 8b's 14
blocked rows"* and instructs *"PORT IT AS A BLOCK, NOT ROW BY ROW — a macro model is not a DAG."*

**There is no cycle.** The only edge closing
`dln_Q_nmk_dem -> ln_Q_nmk_dem -> yhat_nmk_dem -> dln_Q_nmk_dem` is
`- theta_dem_nmk*yhat_nmk_dem(-1)`, and it fails to close the loop **twice over**:

1. **`theta_dem_nmk = 0`** — `au_pac.mod:1678`, commented *"CANDIDATE 2026-08-08"*, and **already
   carried in production's own ratcheted Check-J zero set**. This is §4's dominant error class (the
   `blocker` column is parsed from equation TEXT and does not read coefficient VALUES) — **case 7**.
2. **And it is a LAG.** `yhat_nmk_dem(-1)` is predetermined; it can never create a simultaneity.
   Reason 2 is the stronger one, because it holds *at any coefficient value*.

## §2 ⭐⭐⭐ THE TOOL DEFECT BEHIND IT — ONE LAG-BLIND EDGE REPORTED TWELVE ROWS BLOCKED

`make_coverage_inventory.py:178` builds the `reads` column with a plain token scan:

```python
reads = {t for t in re.findall(r'[A-Za-z_][A-Za-z0-9_]*', rhs) if t in names and t != lhs}
```

**No lag information survives it**, so `yhat_nmk_dem(-1)` is indistinguishable from a
contemporaneous read. Re-running the driver's own §3.3 closure with contemporaneous edges only:

| | driver §3.3 (lag-blind) | lag-aware | |
|---|---|---|---|
| unadjudicated in 8b | 39 | 39 | |
| **reachable** | 25 | **36** | **+11** |
| **blocked** | 14 | **3** | **−11** |

The three genuinely blocked rows are `dln_y_star_nm`, `ln_QN_nm_cyc`, `pi_Q_m`. The twelve that were
never blocked: `ln_Q_nmk_dem yhat_nmk_dem ln_Q_nmk dln_Q_nmk ln_N_nmk ln_Q_E yhat_E sd_gap ln_Q
ln_Q_nonfarm ln_N_nonfarm dln_prod_nf` — **the entire "tail of 8b" the driver said was gated**.

⚠⚠ **A COUNT I PUBLISHED MID-STEP AND MY OWN RE-MEASUREMENT REFUTED. WITHDRAWN.** I first reported
*"20 rows blocked only through lagged edges, 16 of them on their OWN lag"*. **That was wrong.** My
scan did not exclude the LHS, which the inventory already does (`t != lhs`, same line). Against the
inventory's own semantics the answer is **11**, and **none is a self-lag**. Of those 11, **five are
`pv_*` rows blocked on `b_*` belief-VAR states, which are correctly excluded regardless of lag**
because a MINT row is not available as a live read (driver §3.4). ⇒ **the genuinely affected set is
6**: `de_level`, `dln_Q_nmk_dem`, `dln_m_e`, `dln_m_ne`, `e_level`, `inc_out_gap`. Only
`dln_Q_nmk_dem` is inside 8b, and **it alone accounts for the whole 25 → 36 swing.**
⭐ The correction makes the finding *sharper*, not weaker: **one** edge, not twenty.

## §3 WHAT LANDED

`AU_Q_NMK_DEM_L` in `supply.mod` — production's `dln_Q_nmk_dem` (:3183) **and** `ln_Q_nmk_dem`
(:3185) **fused into one accumulator**, exactly as `AU_Q_NM_DEM_L` fuses their market siblings
(:3150/:3152). That precedent settled the design and is why the pin carries
`dln_Q_nmk_dem | PARTIAL` *and* `ln_Q_nmk_dem | DDFORM` against the one twin equation.

All twenty-one coefficients are production's, asserted to 1e-12. ⭐ **A second exact mining-capex
cancellation**: `n_ib == phi_mcapex_nmk == 0.021478928388`, so the two `dln_ib_m` legs annihilate
and `dln_ib_m` drops out of production's own equation. **Both legs are written anyway**, on the
`AU_Q_NM_DEM_L` / `chi_wdrcap` precedent, so Check J's class stays visible.

⛔ **WHY `PARTIAL` AND NOT `PORT`.** Production's `- theta_dem_nmk*yhat_nmk_dem(-1)` leg is
**dropped**, because `AU_YHAT_NMK_DEM` does not exist yet. Trap 11's boundary: write a structural
zero **out** when both objects exist, **drop** it only when one cannot — and a dropped leg makes the
row `PARTIAL`. Numerically the row is **identical** to production's, since the coefficient is zero.
⭐ **`supply.m`'s CONTROL 8b2-C3 is a self-asserting debt guard**: it asserts `AU_YHAT_NMK_DEM` is
still absent from `supply.mod`, so **the day that object is built the control fires** and names the
leg to restore and the row to re-pin. A dropped term that nothing watches is how a `PARTIAL`
outlives its cause.

## §4 PREDICTIONS vs RESULT

| # | predicted | actual | |
|---|---|---|---|
| **P1** | **0 of 136 parity legs move** | **0 moved** — verdict, peak quarter and value, against both a pre-run snapshot **and git HEAD** | ✅ |
| **P2** | endo **+1**, exo **+0**, param **+8**; `aux` explicitly NOT predicted | endo 296→**297** ✅, exo 105→**105** ✅, param 650→**659** = **+9** ❌, aux 64 unchanged | **partly wrong** |
| **P3** | COVERAGE **unmoved at 104**; PARTIAL 59→60, DDFORM 14→15, UNADJUDICATED 159→157 | exactly that | ✅ |
| **P4** | Check B unchanged, Check F frozen stays 2 | both unchanged | ✅ |
| **P5** | `TOTALGAP` 99, `INSIDE` 12, both AT pin | `TOTALGAP = 99 against a pin of 99`; `INSIDE 12 against a pin of 12` | ✅ |

⛔ **P2's PARAMETER CLAUSE WAS WRONG, AND THE MISSING PARAMETER IS THE ONE THAT COST A BLOCK CHECK.**
I predicted +8 because I had counted eight new declarations. The ninth is `au_n_gi` — see §5.

⭐ **`mod_sha1` moved `81c2819b66fc` → `0633c0ed9193` and the twin gained an equation, while not one
of 136 legs moved at all.** That is the seventh consecutive step to predict zero movement and get
it, and it is only a *falsifiable* prediction because the row is inert by construction (trap 25).

## §5 ⛔⛔ MY OWN FAILURE — TRAP 35, WALKED INTO WHILE HAVING READ IT

The first block check **aborted**: `ERROR: supply.mod: line 724: Unknown symbol: au_n_gi`.

My pre-flight (§3.0 item 3) checked every name I intended to introduce against
`auspac/aux/auspac_model_object.json` and reported `au_n_gi` as **"EXISTS"** at production's exact
`0.019174845957`. That was **true and useless**: `twin_model_object.json` is the **JOINT** namespace,
and **a block compiles against its OWN `.mod`** — trap 35, in the driver's own list. `au_n_gi` is
declared in `fiscal.mod:167`; `supply.mod` had never had a reader for it.

⭐⭐ **AND I DREW THE WRONG LESSON FIRST.** I wrote into both files that this was **trap 41** ("an
absence claim can be false because the object is ALREADY LIVE") and that `au_n_gi` was therefore
being *re-asserted rather than re-declared*. It is trap 41 **in the joint model** and trap 35 **in
the block** — and only the block one matters for compiling. Both comments are corrected in place.

⭐ **THE ABORT COUNTER WAS THE ONLY LINE THAT DID NOT LIE.** The block-check summary showed
`supply_block_report.txt  SUPPLY BLOCK: ESTIMATED` and `CHECK B: PASS` with a full green fidelity
table — **all of it the previous run's** (trap 34) — and `297 endo` was still `296`. Line 2 read
`auspac/S8T2A_block.log:1`. **Rule 21 is the entire reason this was caught in one minute.**

## §6 ⚠ THREE GUARDS BROKE, ALL MINE, ALL FIXED — AND ONE WAS A REAL DEFECT

| guard | what it caught | fix |
|---|---|---|
| **V** (provenance) | **4 SILENT PORTS** — `au_n_crent`, `au_n_xag`, `au_n_xres`, `au_phi_mcapex_nmk` live in the joint model with **no provenance tag anywhere**. ⭐ **A real defect, not a formality**: `check_provenance.py`'s `VALLINE` regex matches only the **first** `name = value` on a line, and my report packed two and three per line, so four ported coefficients were invisible. | one parameter per line, each with `<- production <name>` |
| **D** (shadowing) | `au_w_qn_nm` is a substring of the new `au_w_qn_nmk`. ⚠ **My pre-flight called this "the harmless direction" and was wrong** — `dyn_ols` resolves by substring, so the *short existing* name matching inside the *long new* one is exactly the direction that bites. | pinned `EXPECTED`, on ground **verified from code**: `supply.m` runs **no `dyn_ols` at all** (its own report says `estimated (dyn_ols): NOTHING`), and both names are read only by cherrypicked identities |
| **T** (twin claims) | 5 unpinned claim sites in the new comments | each adjudicated `TRUE` with the measurement behind it |

⭐ This is the fourth consecutive port step on which **V and T** broke. It is a **pattern, not a
coincidence**: any step that adds a parameter and a comment trips both by construction.

## §7 WHAT WAS DELIBERATELY NOT BUILT

The rest of the chain — `ln_nmk_resid`, `ln_QN_nmk`, `yhat_nmk_dem`, `ln_Q_nmk`, `dln_Q_nmk`,
`ln_N_nmk` — is **now known to be reachable** (§2), and three named obstacles are design questions
rather than ports:

1. ⭐⭐ **`ln_QN_nmk` is the pivot the whole tail hangs on, and the twin does not need `ln_pot_trend`
   to reach it.** Production writes `(1-kappa_qk_g)*(ln_pot_trend + ln_QN_cyc(-1))` — a *de-drifted*
   cycle with its trend added back. In the twin's raw-levels world that composite **is**
   `AU_YSTAR_L(-1) + au_g_y/100`, so `ln_pot_trend` has no separate work to do here. ⛔ But
   `AU_YSTAR_L` is **SUBST** for `ln_QN_cyc` (five-way vs two-way potential), so `ln_QN_nmk` inherits
   that and lands PARTIAL/SUBST — **an adjudication, not a port**.
2. ⛔⛔ **`yhat_nmk_dem` and `yhat_nmk_gap` SHARE production's `eps_nmk` shock** — `au_pac.mod:3187`
   says so in its own comment. **The twin's container forbids one shock in two equations** and needs
   a shared **carrier** (the `AU_EPS_Q` pattern from M5 STEP D). A known, named trap; it deserves its
   own step rather than being discovered inside a seven-equation edit.
3. **`ln_N_nmk` reads `dln_lambdaN`**, pinned SUBST, so it lands PARTIAL at best — and it is the
   **only IRF-moving row in the chain**, since it is what would give the twin's employment aggregate
   the non-market leg whose absence is a plausible cause of the twin's understated response.
   ⛔⛔ **AND THE MOTIVATION AS EVERY PREVIOUS DRIVER STATES IT IS FALSE — RE-MEASURED FROM `parity/equivalence_legs.csv` ON 2026-08-30.** They say *"a spending increase RAISES unemployment in the twin (certified −0.385, twin **+0.142**)"*; **`+0.142` appears nowhere in the artefact.** `eps_g/unemployment_gap_pp` is **certified −0.384994 @Q6 against a twin −0.117094 @Q5** — **the SIGN IS RIGHT.** The real defects are different and there are two: the magnitude is **~30 % of certified**, and the path is **biphasic**, carrying a late POSITIVE lobe `+0.108 @Q17` production does not have. ⭐ This SHARPENS the case for the row rather than weakening it — a missing non-market employment leg plausibly causes a too-small response and a spurious late lobe, and was never a plausible cause of a sign inversion that is not there. **Pre-register against −0.117 @Q5 and the +0.108 @Q17 lobe, not against a sign flip.** ⛔ G12 keeps its Tier C wiring out.

## §8 ⭐ RECOMMENDATION TO THE PRINCIPAL — FIX THE SCOPING INSTRUMENT

`make_coverage_inventory.py`'s `reads` column drives the `blocker` column, the `wave` column and
Check C's `PORTABLE NOW`. It is **lag-blind**, and the driver's own §3.2/§3.3 were wrong because of
it. The fix is additive and MATLAB-free: emit `reads_contemp` alongside `reads` and compute
`blocker`/`wave` from the former. ⛔ **Not done here** — it changes a tracked artefact that Check C's
S1 freshness leg compares, and doing it inside a port step is exactly the mixing §6 of this document
argues against. It is the highest-leverage MATLAB-free item left in the programme.
