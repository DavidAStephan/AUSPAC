# DEEP PUSH LOG — M6 STAGE 8, 2026-08-30 (unsupervised session)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin at session END (sealed): `endo 304 (aux 64) | orig_endo 240 | exo 108 | param 662`, `mod_sha1 739c32df9895` | session START: `endo 297 | orig_endo 233 | exo 105 | param 659`, `mod_sha1 0633c0ed9193` | repo-head at start: 2383a4d6 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 -->

Driver: `research/model_build/dd_twin_port/DEEP_PUSH_dd_twin_M6_STAGE8.md`. Pre-registrations in this directory.
Baseline at session start: head `2383a4d6`, tree CLEAN; guards `B/C/D/F/L/R/S/T/V/Y` PASS,
`X` 2 OPEN, `Z`(36)/`U`/`W` FAIL; Check C COVERAGE 104/377 = 27.6 %.

---

## ⛔⛔ SESSION-LEVEL DEVIATION FROM THE DRIVER — **I COULD NOT COMMIT. READ THIS FIRST.**

The driver's §0(3) says *"COMMIT AT EVERY LANDABLE STEP. THE HUMAN PUSHES."* **The harness refused
every `git commit` in this session** (auto-mode classifier). `CLAUDE.md`'s own hard rule agrees with
the refusal — *"Never commit, push, branch, or stash unless the user asks. The human commits."* — so
I did not attempt to work around it.

⇒ **THE TREE IS LEFT DIRTY AND COHERENT, NOT COMMITTED.** Each checkpoint below names the files
that belong to it, so the human can land them in order.

⚠⚠ **CORRECTION TO MY OWN EARLIER CLAIM IN THIS FILE.** I first wrote that the checkpoints are
*"independent in file terms and can be committed separately"*. **That is only true of the SOURCE
files.** The tree also carries **~50 regenerated artefacts** — every `blocks/*_block_report.txt`,
`simulation/estimation/*/*.inc`, `model/consumption_joint*.mod`, `parity/*`,
`gates/pilot_gate_report.txt`, `aux/twin_model_object.json` — which are written by the **batteries**,
not by the edits, and therefore reflect the state after **all four** checkpoints. Committing
checkpoint 1 alone would pair its source with checkpoint 4's artefacts.
⭐ **RECOMMENDED: ONE COMMIT for the session**, which is how it was sealed (two batteries at
`mod_sha1 739c32df9895` with identical token blocks). If four commits are wanted anyway: commit the
four source sets in order and put **every regenerated artefact in the last one**.

---

## CHECKPOINT 1 — PHASE A1+A2: THE SCOPING TOOL ⭐⭐⭐ **LANDABLE, NOT COMMITTED**

**Files:** `dd_twin/aux/make_coverage_inventory.py`, `dd_twin/aux/coverage_inventory.csv`,
`research/model_build/dd_twin_port/dd_twin_m6_2026-08-30/PREREG_DEEP_PUSH_PHASE_A.md`.
**Prepared message:** the body of this section (see the repo history convention; the full text was
drafted and is reproduced in §"Prepared commit message" at the end of this checkpoint).

### What landed
`make_coverage_inventory.py` builds the work-list every scoping decision in this programme is made
from. Three defects, all in `blocker`/`wave`:

1. **LAG-BLINDNESS.** `reads` was a plain token scan keeping no lag information (`:178`). New
   `reads_contemp` column; `wave` computed from it and nothing else.
2. **SHOCK-BLINDNESS.** A production `eps_*` maps to a twin `res_*` residual and is never a
   blocker. Predicted **6** UNADJUDICATED rows listed only shocks, measured exactly **6**:
   `ln_nmk_resid` `pcm_f_level` `p_oil_usd_level` `p_fuel_usd_level` `dln_wdr` `sup_rec_E`.
3. ⭐⭐⭐ **`CYCLE` WAS THREE VERDICTS UNDER ONE NAME.** Levelling alone cannot separate
   (a) genuinely inside a simultaneous block, (b) merely **queued behind** one, (c) reading a name
   nothing defines. The tool now condenses the strongly-connected components and levels the
   **condensation**; a new `scc` column names the block a row must port *with*, and `BLOCKED` means
   what it says.

### ⭐⭐⭐ THE RESULT — THE WORK-LIST WAS WRONG BY A FACTOR OF ~15

| | before | after |
|---|---|---|
| rows called `CYCLE` / structurally blocked | **221** | **BLOCKED 0** |
| genuine simultaneous blocks | not computed | ⭐ **ONE, of 15 equations** |
| waves | 0–3 then a 221-row wall | **0–13, no wall** |
| `PORTABLE NOW` | 8 | **14** |
| COVERAGE | 104/377 | **104/377 — unchanged (P4)** |

**The one real block (`SCC0`, wave 6) is the nominal price/cost core:** `cg_k` `def_p_IB_level`
`dln_uc_k` `dln_ulc` `pQ_level_nm` `p_Qg_level` `piQ` `pi_c` `pi_g` `pi_ib` `pi_m_ne` `pi_w`
`pi_w_nmk` `rp_k` `uc_k`. Thirteen are UNADJUDICATED, one SUBST (`pQ_level_nm`), one PARTIAL
(`pi_w`). ⇒ **the single highest-leverage structural item left in the programme is breaking this
one block**, and 64 further rows were only queued behind it.

### ⚖ I AMENDED THE DRIVER BEFORE THE EDIT, AND THE AMENDMENT PAID
Driver A1 says compute **both** `blocker` and `wave` from the contemporaneous set. That conflates
two questions: `wave` asks *"must these port together?"* (a lag **is** a relaxation); `blocker` asks
*"does the twin carry the name?"* (a lag is **not** — `AU_X(-1)` needs `AU_X` declared).
⭐ **Decisive evidence: `dln_Q_nmk_dem` landed `PARTIAL`.** Its `blocker=UPSTREAM:yhat_nmk_dem` was
**correct** — the leg was dropped for want of `AU_YHAT_NMK_DEM` — while its `wave=CYCLE` was false.
⭐ **Measured payoff: 9 rows are lag-only blockers, and FIVE are the `pv_*` rows blocked on `b_*`
belief states** — which register §1.-206(3) had *already* ruled correctly excluded regardless of
lag, a MINT row not being a live read. A1-as-written would have reported all nine `PORTABLE NOW`.
They now read `UPSTREAM-LAG:`.

### Predictions
| | outcome |
|---|---|
| P1 | ⛔ **KILLED AS STATED.** I predicted 0 UNADJUDICATED rows left in `CYCLE` under plain contemporaneous levelling; got **67**. It took the SCC condensation to reach `BLOCKED 0`. |
| P2 | ⚠ driver's measured **11 waves** is **13**. Reported, not a kill (declared in advance as non-kill). |
| P3 | ✅ exact — predicted 6 eps-only rows, measured 6. |
| P4 | ✅ COVERAGE unchanged at 104. |
| P5 | ✅ verified in **both** directions — restored the stale CSV and watched Check C S1 go FALSE. |

### Controls
- **NC-A** (no twin equation holds both `PORT` and `SUBST`): **0**, run before the edit and after.
- **NC-B** structural, on the adjudicated edge `dln_Q_nmk_dem`/`yhat_nmk_dem(-1)`: in `reads`,
  **not** in `reads_contemp`. PASS.
- **NC-C** structural, the *"SOME occurrence"* rule, on four real both-ways cases
  (`ln_c_level`/`DSR_gap`, `ln_ih_level`/`yhat_au`, `pQ_level_nm_cyc`/`pQ_level_nm`,
  `piQ`/`pQ_level`). PASS — and it is the control that stops the stricter *"every occurrence"* rule
  from dropping real simultaneity and **understating** the cycle.

### Guards
All at baseline afterwards: `B/C/D/F/L/R/S/T/V/Y` PASS, `X` 2 OPEN, `Z`(36)/`U`/`W` FAIL.
`dynare/` untouched. No MATLAB run — Phase A is MATLAB-free by construction.

---

## CHECKPOINT 2 — PHASE A3: THE `PORT` AUDIT, FINISHED ⭐⭐ **LANDABLE, NOT COMMITTED**

**Files:** `dd_twin/aux/audit_port_claims.py` (new), `dd_twin/aux/coverage_map_pin.txt` (note
upgrades on `pibar_au` and `pcom_level`),
`research/model_build/dd_twin_port/dd_twin_m6_2026-08-30/PREREG_DEEP_PUSH_A3_PORT_AUDIT.md`.

### ⚖ I WIDENED THE DRIVER'S POPULATION, AND MEASURED WHY FIRST
The driver asks for *"the rows whose notes are longer but still assert `PORT` without naming a
coefficient or a reader."* **Measured, that is 5 rows** — 70 of the 85 long-note rows already name a
coefficient and 10 name a reader. ⛔ **But a note-length-and-keyword filter reads TEXT, not VALUES,**
which is the error class this programme is built around; a row can name a coefficient and be wrong,
or name none and be right. So I ran the **values test over all 105 `PORT` rows** and hand-adjudicated
what it flagged. The driver's 5 are a subset and were audited anyway.

### THE RESULT — **105 ROWS AUDITED BY VALUE, ZERO DOWNGRADES**

| | |
|---|---|
| `PORT` rows audited | **105** |
| every non-zero production coefficient found among the twin's 659 by VALUE | **85** |
| ⚠ at least one UNMATCHED non-zero coefficient | **4** |
| equation carries no production parameter (identity / pure accumulation) | 16 |
| **downgrades** | ⭐ **0** |

⭐⭐ **AND THREE OF THE FOUR FLAGS ARE THE DOCUMENTED FALSE-POSITIVE CLASS, LIVE.** The tool's own
warning — *the twin renames and PRE-MULTIPLIES, so a ported coefficient can be value-absent because
it only ever appears inside a product* — accounted for three of its own four hits:

| flagged | resolves as | to |
|---|---|---|
| `i_gap` / `alpha_i_live` | `(1-lambda_i)*alpha_i_live` = 0.012724239999999998 | `au_taylor_pi_r` **exact** |
| `ln_ib_level_nm` / `b3_ib` | `b3_ib / w_qn_nm` = 1.183533447684391 | `au_binv_ygap` **exact** |
| `ln_n_level_nm` / `b5_n` | `b5_n / w_qn_nm` = −0.03962264150943396 | `au_n_ygap_sr` **exact** |

The fourth was new: **`b_N` / `i_N_prem = −0.001`**. It is a **pre-differencing**, not a
pre-multiplication — production's `(i_N − (i_ss + tp_ss + i_N_prem))` is precomputed as the twin's
`AU_I_N_GAP` — and the leg is multiplied by `w_N_ss = 0` regardless. `PORT` upheld.

⇒ **the instrument's four hits are 4 false positives out of 105, and every one is explained.** That
is a usable filter, and it is usable *because* the tool refuses to call an unmatched coefficient a
disproof.

### Predictions
| | outcome |
|---|---|
| P1 | ✅ 4 of 105 flagged, far under the 53 kill threshold |
| P2 | ✅ **positive control holds** — re-run on `rKB_hat`'s `a_rKB_uc = 33.87353127117096`, the tool returns `UNMATCHED`, reproducing the finding STEP 1 killed that row with |
| P3 | ✅ **all 5** of the driver's named rows survive — and P3 was written to make a 5/5 result *suspicious*, so: the criterion, not the rows, was doing the work, which is precisely why I widened to the values test |
| P4 | ✅ COVERAGE not raised by the audit |

### Controls
- **NC-A**: 0 before, 0 after every pin edit this session.
- **NC-D (positive)**: `lambda_i = 0.9576` found **by value** under the different name
  `au_taylor_rho`; a bogus value `1.2345678901234e-7` returns `UNMATCHED`. The tool **refuses to run**
  if either half fails — an instrument whose renaming test is broken would make every "unmatched"
  flag worthless.

### The five, now argued rather than asserted
`gov_debt_res`, `dln_ih_1`, `p_Qdw_level` are residual-free accumulators whose twin equations are
character-for-character production's (`AU_GOV_DEBT_RES = AU_GOV_DEBT_RES(-1) − AU_REV_RES_GAP`;
`AU_P_QDW_LEVEL = AU_PI_Q_DW + AU_P_QDW_LEVEL(-1)`; `AU_DLN_IH_L1 = 100*diff(log(AU_IH(-1)))` on the
`dln_ib_1` algebra, where the `g_ih` drift legs cancel identically). `pibar_au` and `pcom_level` had
their notes rewritten with the evidence — see the pin.

⭐ **`pibar_au` produced the one genuinely new observation:** the twin's `AU_PQ` is `au_cpi` and does
**double duty** — it is the *wrong* object where production means a VA deflator (three `SUBST` rows,
correctly) and the *right* one where production means CPI inflation, as here. That is why NC-A must
be narrowed to `PORT`-vs-`SUBST` **on the same twin equation**; the broad form would call this a
contradiction and it is not.

---

## CHECKPOINT 3 — PHASE B, TRANCHE B1: **SEVEN INERT PORTS, COVERAGE 104 → 111** ⭐⭐⭐

**Files:** `dd_twin/blocks/fiscal.mod`, `dd_twin/blocks/fiscal.m`, `dd_twin/blocks/mining.mod`,
`dd_twin/blocks/mining.m`, `dd_twin/aux/coverage_map_pin.txt`,
`dd_twin/aux/coverage_inventory.csv`, `documentation/rdp/sections/S02_overview.tex`,
`research/model_build/dd_twin_port/dd_twin_m6_2026-08-30/PREREG_DEEP_PUSH_B1_INERT.md`.

### What landed
| production | au_pac.mod | twin | block | class |
|---|---|---|---|---|
| `ln_pot_trend` | :2476 | `AU_POT_TREND` | fiscal | FRACTION, `/100` visible |
| `ln_nmk_resid` | :2479 | `AU_NMK_RESID` | fiscal | inherited from `AU_NMK_TREND` |
| `dln_G_rep` | :2643 | `AU_DLN_G_REP` | fiscal | PERCENT |
| `g_dem_gap` | :2645 | `AU_G_DEM_GAP` | fiscal | PERCENT |
| `p_oil_usd_level` | :2651 | `AU_P_OIL_USD_L` | mining | PERCENT |
| `p_fuel_usd_level` | :2657 | `AU_P_FUEL_USD_L` | mining | PERCENT |
| `pcm_f_level` | :2620 | `AU_PCM_F_L` | mining | PERCENT |

### The numbers
`endo 297 → 304 (aux 64) | orig_endo 233 → 240 | exo 105 → 108 | param 659 → 662`,
`mod_sha1 0633c0ed9193 → b4951bd33991`.
**COVERAGE 104 → 111 (27.6 % → 29.4 %)**, UNADJUDICATED 157 → 150, PORT 105 → 112 in the pin.

### ⭐⭐⭐ EVERY PREDICTION HIT, INCLUDING THE ONE THAT MATTERS
| | outcome |
|---|---|
| **P1** | ✅ **0 of 136 parity legs moved** — verdict, peak quarter **and value** identical — against a snapshot taken before launch, while `mod_sha1` and the counts line both changed. **A predicted nothing, verified.** |
| **P2** | ✅ **all four exactly**: endo 304, orig_endo 240, exo 108, param 662. `aux` was declared unpredictable in advance and stayed 64. |
| **P3** | ✅ COVERAGE **111**, UNADJUDICATED **150** — both exact. All seven landed `PORT`, none downgraded. |
| **P4** | ✅ `TOTALGAP` **99** at pin, `INSIDE` **12** at pin — **tenth consecutive step**. DEFECT 33, UNPORTED 66, unmoved. |
| **P5** | ✅ Check F frozen still **2**. `AU_G_DEM_GAP` is a new object and did not touch `AU_G_GAP`. |
| **P6** | ✅ guards back at baseline; **only Check C's freshness leg broke**, the documented §6 repair. |

⭐ **`PILOT GATE: ALL PASS`; the single `PF BATTERY: ABORTED` is the standing one — thirteenth
consecutive confirmation.** Check I PASS on the updated RDP dims, in the same change.

### ⭐⭐⭐ THE ONE REAL DESIGN FINDING — **THE SHARED SHOCK NEEDED NO CARRIER**
`p_oil_usd_level` and `p_fuel_usd_level` both read production's `eps_tot_perm`, and the twin's
container forbids one residual in two equations. The driver expected a **carrier** (the `AU_EPS_Q`
pattern). It was not needed. The pin already records `pcom_bar | AU_PCOM_BAR | PORT | "the
eps_tot_perm carrier"`, whose law is `AU_PCOM_BAR = AU_PCOM_BAR(-1) + res_AU_PCOM_BAR`, so

> `eps_tot_perm` ≡ `AU_PCOM_BAR − AU_PCOM_BAR(-1)` **identically, at every date and in every
> simulation.**

That is **strictly better than a carrier**: a carrier is a new residual that must then be tied to
`res_AU_PCOM_BAR` by hand and can drift apart; this cannot. ⛔ **And the debt it creates is guarded
structurally** — `mining.m`'s CONTROL B1-C1 asserts `AU_PCOM_BAR` is still a driftless RW with
exactly that RHS, because the day it gains a drift the two equations **silently stop reading
production's shock** and no gate would catch it: both would still solve, still revert, still be in
band.

### ⛔ THREE THINGS THAT WENT WRONG, ALL MINE, ALL CAUGHT BEFORE THEY COST A BATTERY

1. ⛔⛔ **MY OWN CONTROL KILLED THE BLOCK ON A CORRECT PORT — the fourth time in this programme.**
   B1-C1 required all three stochastic rows to vary; `AU_NMK_RESID` has std `0.000e+00`. **The port
   is right and the control was wrong**: `build_dbase.m:1055/1062` make `AU_NMK_TREND` identically
   zero on history (*"own shock only; SS = 0"*), so its accumulation must be zero too.
   ⭐ **The fix was to INVERT the control, not weaken it** — assert the zero, *and* assert the
   upstream reason, so the day `AU_NMK_TREND` gains a history the guard fires and names the test to
   restore. ⭐ **The generalisable lesson: *"it must move"* is the wrong test for anything whose only
   driver is an unfired shock**, and this file already knew it — `AU_DY_BAR_GAP` and `AU_PIBAR_US`
   are both handled that way.
2. ⛔⛔ **BOTH STRUCTURAL CONTROLS WOULD HAVE MISFIRED ON `contains`, AND I MEASURED IT BEFORE
   RUNNING (rule 20).** `contains(code,'AU_G_GAP')` matches **`AU_TAU_G_GAP` seven times** — a live
   tax-gap state — so fiscal's C2 would have fired immediately; and mining's C2 matched
   `res_AU_P_FUEL_USD_L`, **the equation's own residual**. Both now use an explicit non-word
   lookaround. **The cost of checking first was one command.**
3. ⛔⛔⛔ **I WROTE THE WORD "ABORTED" INTO A BLOCK REPORT, AND IT WOULD HAVE POISONED EVERY FUTURE
   BATTERY.** `run_step.sh`'s abort summary is literally `grep -h "ABORTED\|UNREGENERATED"
   <TAG>_*.log`, and block reports are `type`d into the pilot log — so a sentence *describing* an
   abort would have added a **permanent false abort to the token block that is the seal** (rules
   9/10). Found by grepping my own pilot log for `ABORTED` and getting exactly one hit: my own
   sentence. ⭐ **Prose in a report is not inert; it is an input to a mechanical check.**

### ⚠ TWO HISTORY CONVENTIONS DISCLOSED RATHER THAN DISCOVERED LATER
- `financial.m:162` sets `AU_PIBAR_US` to the **constant** `au_piss_us` on history, so
  `pcm_f_level`'s US-inflation leg is **exactly zero on history** and `AU_PCM_F_L` moves through its
  commodity leg alone. The leg is **written out, not dropped** (a channel only a shock can open must
  stay visible) and CONTROL B1-C4 asserts the zero.
- `build_dbase.m:868` sets `AU_PCOM_BAR = AU_PCOM_L` (*"bar = level, gap zero"*), so **on history**
  the oil level's two legs coincide and its history is `200*diff(AU_PCOM_L)` rather than production's
  two independent innovations. **They separate correctly in simulation**, where `res_AU_PCOM_BAR` is
  its own shock.

### ⚠ AN OBSERVATION ABOUT PRODUCTION, RECORDED AND NOT ACTED ON
`pcm_f_level` adds `beta_pcmf_us*(pibar_us(-1) − pi_ss_us)/100` — a **fraction-scaled** term — to a
**percent-class** level, beside a percent-class commodity leg. On a units reading the US-inflation
leg is **100× smaller** than its neighbour's scale. **Ported verbatim, `/100` included:** `dynare/`
is READ-ONLY (§8), and a twin that "fixed" it would stop reproducing production. It is production's
question to answer, and it is now written where someone will see it.

### ⛔ FOUR CANDIDATES THE DRIVER LISTED THAT ARE **NOT** IN THIS TRANCHE
- ⭐⭐ **`ln_d_iad_e` — REFUSED, and the refusal is the finding.** The driver lists it as an inert
  port. **Its twin counterpart already exists as `AU_IAD_E_L`, and it is `varexo`** — a log-level
  index built in `build_dbase.m` from the same I-O primitives. The twin runs the identity
  **backwards** (`AU_IAD_E = diff(AU_IAD_E_L) − au_g_iad_e`, `supply.mod:824`), so porting
  production's `ln_d_iad_e = ln_d_iad_e(-1) + iad_e` would require making `AU_IAD_E_L` endogenous —
  which **orphans `AU_IAD_E`'s own definition** (trap 22) and changes a **live** import channel.
  Not inert, not a one-line port. ⚠ **And it raises a bigger question for a later step, recorded
  here and deliberately not answered:** `AU_IAD` and `AU_IAD_E` are declared endogenous but are
  exact functions of `varexo` data indices, so they are **structurally exogenous** — production's
  `iad`/`iad_e` are equations driven by live demand components. That is Check F's class (*"the
  coefficient is right and the state cannot move"*) one level down, and Check F does not see it
  because both are endogenous **by declaration**.
- **`sup_rec_E`** shares `eps_nmk` with Phase C's `yhat_nmk_dem`; it belongs in that tranche so the
  carrier is built once.
- **`tilt_cst`/`tilt_gds`/`tilt_svc`** need ~15 new `o_*` I-O parameters each — portable, but a
  different-sized job. Deferred to B2 **with the reason stated, not refused.**
- **`dln_wdr`/`ln_wdr`** are on the **STOP LIST** (§3.9(4)).

---

## CHECKPOINT 4 — PHASE D1: **THE ACCELERATOR WAS READING THE WRONG CAPITAL STOCK** ⭐⭐⭐

**Files:** `dd_twin/blocks/business_inv.mod`, `dd_twin/blocks/business_inv.m`,
`research/model_build/dd_twin_port/dd_twin_m6_2026-08-30/PREREG_DEEP_PUSH_D1_KACC.md`.
⛔ **The session's only IRF-moving change, and it was run alone** (driver §2: never batch two).

### What landed
`business_inv.mod:349`'s Tobin-q gap measured capital as **`log(AU_KB)` — TOTAL business capital,
mining included** — where production's accelerator (`au_pac.mod:2231`) measures it against
**`ln_K_nm`, non-mining**. The twin carries that object exactly as `AU_KB_NM` (`supply.mod:441`).
Swapped, in **four coupled edits**: the `.mod` read, `business_inv.m`'s `q_raw` (the same bridge is
built twice), the `AU_KB_NM` declaration, and **removal of the now-orphaned `AU_KB` declaration**
(trap 22 — `:349` was its only code site, and a declared-but-unread `varexo` is a hard Dynare error).

⭐⭐ **This is the choice the twin's own STEP L2 control asked for, in writing:** *"the twin already
reaches non-mining capital EXACTLY via `AU_KB_NM`, and two disagreeing capital objects must not both
go live. STAGE 8b must CHOOSE."*

### Predictions
| | outcome |
|---|---|
| **P1** | ✅ counts **unchanged** (304 / 240 / 64 / 108 / 662); `mod_sha1` b4951bd33991 → **739c32df9895** |
| **P2** | ✅ `au_q_gap_launch` **+0.3981438714 → +0.712996** — it *increased*, as predicted, because `AU_KB_NM < AU_KB` |
| **P3** | ✅ **115 of 136 legs changed, 0 sign flips.** Not a dead channel. |
| **P4** | ⛔ **THE HYPOTHESIS IS NOT SUPPORTED, and it was declared non-predictive in advance.** The two sign-inverted business-investment DEFECTs did **not** flip: `eps_wdr` −0.133420 → −0.131226 (cert **+0.145**), `eps_g` +0.353517 → +0.354388 (cert **−0.704**). Both barely moved. **Whatever inverts those two, it is not the capital object.** |
| **P5** | ✅ `eps_c/business_investment_pct` stayed **INSIDE** and moved *toward* certified (0.644448 → 0.643837 against 0.614997). The `INSIDE` ratchet did not fall. |
| **P6** | ✅ guards at baseline; `PILOT GATE: ALL PASS`; **no wall failed** — so default 3.6 (revert) does not apply. |

### ⭐⭐⭐ THE RESULT — A NET FIDELITY GAIN, CONCENTRATED EXACTLY WHERE THE MECHANISM SAYS IT SHOULD BE

⚠ **I did not predict this and it is therefore an observation, not a confirmed prediction.**
Over the 117 legs with non-NaN certified and twin values:

| | |
|---|---|
| closer to certified | **59** |
| further from certified | 56 |
| unchanged | 2 |
| **total `Σ\|twin − cert\|`** | **37.9478 → 37.1492 (−0.7986, −2.10 %)** |

⭐⭐ **And the improvements are not spread evenly — they are almost all `eps_tot_perm`**, the
permanent terms-of-trade / commodity shock, which is precisely the shock whose transmission runs
through **mining capex**:

| leg | cert | before | after | \|err\| |
|---|---|---|---|---|
| `eps_tot_perm/business_investment_pct` | +2.6703 | +1.8327 | **+2.1258** | 0.838 → **0.545** (−35 %) |
| `eps_tot_perm/gdp_pct` | +0.7534 | +0.4880 | **+0.5957** | 0.265 → **0.158** (−41 %) |
| `eps_tot_perm/imports_pct` | +1.6422 | +0.8238 | +0.9290 | 0.818 → 0.713 |
| `eps_tot_perm/govt_consumption_pct` | +0.7673 | +0.1894 | +0.2781 | 0.578 → 0.489 |

**That is the mechanism confirming itself.** A mining-inclusive capital stock inside a *non-mining*
accelerator should distort the commodity shock most, and it did. The degradations are concentrated
in `eps_pop_bar` (population) and are an order of magnitude smaller.
⚠ **Reported in full: 56 legs did get worse.** The case for keeping the change rests on production's
specification, not on the score — `au_pac.mod:2231` reads `ln_K_nm`, and that settles it.

### ⚠ WHAT GOT WORSE, DISCLOSED AS PROMINENTLY AS WHAT IMPROVED
- **`TOTALGAP` 99 and `INSIDE` 12 are both still AT pin** — eleventh consecutive step, and on a
  change that moved 115 of 136 legs. Neither ratchet regressed.
- ⚠ **But Check Z went 36 → 37 findings, and the new one is
  `unported:exports ROSE 4 → 5` (monotone-downward sub-ratchet).** Cause, from `diff_legs`:
  `eps_tot_perm/gdp_pct` **re-attributed from `unported:mining` to `unported:exports`** while
  `unported:mining` fell **1 → 0**. The total `UNPORTED` is unchanged at **66** — this is the
  documented *"`TOTALGAP` is not injective"* case, two moves cancelling.
  ⭐ **And the re-attribution is itself evidence for the repair:** that leg was being blamed on the
  mining block *because the accelerator was reading mining capital*. Removing it moved the blame.
- ⛔ **KEPT under default 3.4** (a ratchet regression on a **PORT** step ⇒ disclose and keep). It is
  **not** 3.5's discretionary case: production reads `ln_K_nm` and restoring production's object is a
  port, not a tuning. **No gate wall failed**, so 3.6 does not apply either.
- ⭐ `TIER 2 PHASE MISS` **65 → 64** in the shock-battery token.

### Controls
- **D1-C1 (cross-file, and it makes a standing comment into a check).** `business_inv.m` now **reads
  `business_inv.mod`'s `AU_Q_GAP` line** and asserts it names the same capital object `q_raw` reads.
  *"The same bridge is built twice and they must change together"* has been a **comment** since P67C;
  editing either side alone now **fails**.
- **D1-C2 (structural).** `AU_KB` gone from this block's code; `AU_KB_NM` at exactly two sites.
  ⚠ **Non-word lookaround, not `contains`** — `AU_KB` is a **prefix of `AU_KB_NM`**, so `contains`
  would make the control self-contradictory by finding "AU_KB" inside the line that proves the swap
  worked. **Third `contains` misfire caught this session, all before running.**
- **D1-C3 (measured).** `max|log AU_KB − log AU_KB_NM| = 0.4661` — the two series genuinely differ,
  so this changed an **object**, not a name.

**SEALED.** `DPY1`/`DPY2` token blocks **identical apart from the tag**; artefact mtime 12:35 against
a 12:16:32 start; abort counters **1 in both** (the standing `PF BATTERY: ABORTED`); **0 of 136 legs
differ between the two runs**. Guards at baseline apart from the disclosed Check Z 36 → 37.
Final state: `endo 304 (aux 64) | orig_endo 240 | exo 108 | param 662 | mod_sha1 739c32df9895`.

---

## SESSION SUMMARY

| checkpoint | what | headline |
|---|---|---|
| **1** | Phase A1+A2 — the scoping tool | `CYCLE 221` → **one 15-equation block, BLOCKED 0**, waves 1–13 |
| **2** | Phase A3 — the `PORT` audit | **105 rows audited by value, 0 downgrades**; 4 flags, all explained |
| **3** | Phase B, Tranche B1 | **7 inert ports, COVERAGE 104 → 111**, 0 of 136 legs moved |
| **4** | Phase D1 | **115 of 136 legs moved**, `Σ\|twin−cert\|` **−2.10 %**, ratchets at pin |

**COVERAGE 104/377 (27.6 %) → 111/377 (29.4 %).** `TOTALGAP` **99** and `INSIDE` **12** at pin
throughout — eleven consecutive steps. Two seals, four batteries, `dynare/` never touched.

### What I would do next
1. ⭐⭐⭐ **`SCC0`, the one 15-equation simultaneous block** — the nominal price/cost core. It is now
   the only structural wall between here and the tail; 64 rows are queued behind it. **Run the values
   test on all fifteen first** (§2(1): the `blocker` column is text). ⚠ `pQ_level_nm` is `SUBST` on a
   real impossibility (no VA deflator in the twin's panel), which may make the whole block `PARTIAL`.
2. **D2** (`pi_w`'s mining-wage spillover) and **D3** (the consumption rent leg) — both closed
   `PARTIAL`s with live coefficients, one battery each, never batched.
3. **Phase C**, the `nmk` chain — and **look for an accumulator before building an `eps_nmk`
   carrier** (Checkpoint 3's `eps_tot_perm` result).

### Genuinely blocked
- **`ln_d_iad_e`**, and the larger question behind it: `AU_IAD`/`AU_IAD_E` are **structurally
  exogenous** (exact functions of `varexo` data indices) where production's are equations driven by
  live demand. Check F's class one level down, invisible to Check F because both are endogenous *by
  declaration*. Needs its own step.
- **Sector VA and sector wages** (`dln_y_star_ag/dw`, `pi_w_m`, agriculture / non-market / dwellings
  VA) — objects and data the twin does not have. **An impossibility to record, not a substitute to
  build** (§8).

### Withdrawn or corrected this session
- ⛔ **The driver's A1 prescription** (compute `blocker` from `reads_contemp`) — **amended before the
  edit, with the reason and a measurement**: it would have called nine lag-only blockers
  `PORTABLE NOW`, five of them already-ruled `pv_*`/`b_*` cases.
- ⛔ **My own P1 for Phase A** — predicted 0 UNADJUDICATED rows left in `CYCLE`; got 67.
- ⛔ **The driver's measured "11 waves"** is **13**.
- ⛔ **D1's hypothesis** that the two sign-inverted business-investment DEFECTs were caused by the
  capital object — **not supported**; both barely moved.

---

# SUCCESSOR SESSION, 2026-08-30 — `SCC0` CLOSED AS A SCOPING QUESTION

Pre-registration `PREREG_SCC0_ZERO_EDGE_PRUNE.md`; findings `FINDINGS_M6_S8_SCC0.md`; register
**§1.-211**. **MATLAB-FREE. No `.mod` or `.m` edited. `dynare/` READ-ONLY and only read.**

### What landed
One file: `dd_twin/aux/make_coverage_inventory.py` (plus its regenerated
`dd_twin/aux/coverage_inventory.csv`). Two fixes, pre-registered separately.

| | before | after |
|---|---|---|
| simultaneous blocks | `SCC0(15)` | **`SCC0(5)`** — `pQ_level_nm cg_k dln_uc_k rp_k uc_k` |
| waves | 0–13 | **0–16** |
| zero-valued edges pruned | — | **95 in 45 equations**; **0** undifferentiable |
| `blocker` naming a PRESENT upstream | **92 entries / 66 equations** | **0 plain; 12 rows `UPSTREAM-SUBST:`** |
| `PORTABLE NOW` | 7 | **10** |
| **COVERAGE** | **111/377** | **111/377 — UNCHANGED** |
| **UNADJUDICATED** | **150** | **150 — UNCHANGED** |
| guards | baseline | **bit-identical to session start** |

### What the legs did
**Nothing — deliberately.** No MATLAB ran, no battery, no ratchet touched. `TOTALGAP` 99 and
`INSIDE` 12 are untouched at pin. COVERAGE unmoved **is** the result: a scoping fix that moved it
would have reached the pin, which is what kill clause 1 existed to catch.

### What got WORSE
Nothing measurable. The honest debit is **an adjudication that removes a hoped-for prize**: §3 of the
driver treated `SCC0` as *"the last structural wall"* to be broken. It is not a wall — it is an
**impossibility** (`rp_k` is a difference of two price levels, one of which the panel lacks) plus a
**queue**. The Jorgenson relative-price-of-capital channel is **not portable**, and `uc_k` can only
ever land `PARTIAL` with `chi_rpk*rp_k` (0.024739) and `−(1−delta_k)*cg_k` (−0.9866) **dropped**.

### Refusals and downgrades
- **`rp_k` and `cg_k` refused on IMPOSSIBILITY** (§8), same class as `pQ_level_nm_cyc` / `ln_QN_cyc`.
  **Not a preference** — no VA deflator exists in the twin's panel, and CPI is a different object.
- **No downgrades.** No pin verdict was changed in either direction.

### Withdrawn or corrected
- ⛔ **The driver's §3 premise** — *"these fifteen port TOGETHER or not at all"*. **Refuted**: ten of
  the fifteen are a topological queue, freed by two compiled zeros.
- ⛔ **The driver's name for the block** — *"the nominal price/cost core"*. It is the **capital
  user-cost loop**.
- ⛔ **The driver's §3.1 hypothesis** that `pi_c`/`pi_g`/`pi_ib` may be live under other names.
  **Every non-zero coefficient of all three is UNMATCHED** across the twin's 662 parameters.
- ⛔ **§2(1)'s "Not mechanisable"** — half-superseded. The **ZERO** direction is mechanised; the
  **NON-ZERO** direction is not and cannot be from here (it is a claim about the *twin's* equation).
- ⛔ **My own P2** — 108/46 predicted, 95/45 measured; **my unit was wrong**, not the tool
  (per-symbol vs per-edge). Kill clause 5 fired and was resolved before anything was adjudicated.
- ⛔ **My own P5** — the prune did **not** raise `PORTABLE NOW`. Chasing that null is what found the
  `_au` suffix defect.
- ⚠ **§6.1 case 3's prose** — `w_N` does **not** read `i_N`; it reaches it only through `b_N`.

### What I would do next
1. **D2** — `pi_w`'s `kappa_spill*share_n_m` spillover. Closes a `PARTIAL`. ⛔ `pi_w` **is** a PAC
   host ⇒ rule 14, every new term must be `param*var`.
2. **D3** — `dln_c`'s `chi_csup*s_crent` rent leg; `dln_c` feeds five other rows.
3. **`pi_ib` + `def_p_IB_level`** at waves 1–2 — the cheapest genuinely new pair the prune exposed.
   Blocked only on `p_IB_star_level`'s VA-deflator leg ⇒ a **`PARTIAL` with one disclosed dropped
   leg**, not an impossibility. ⭐ Do **not** batch it with D2/D3: it is IRF-moving.
4. **`wacc`**, if `uc_k`-as-`PARTIAL` is wanted — it hangs off `i_BBB`/`i_LB_firms` (both
   `UPSTREAM-SUBST:i_10y`) and `i_COE` (`PARTIAL`).

### Genuinely blocked (added to the list above)
- **`rp_k`, `cg_k`, and the capital-gains half of `uc_k`** — the VA-deflator impossibility.
- **`piQ`, `pi_c`, `pi_m_ne`, `pi_m_e`, and all five `share_Q*_nom`** — the same impossibility, at
  four independent points. The VA deflator is the **numéraire of production's whole nominal block**;
  `SCC0(5)`'s transitive closure is **79 equations, 43 UNADJUDICATED**.


---

## ⭐ ADDENDUM 2026-08-30, a SEPARATE session driven by `research/sessions_archive/NEW_SESSION_PROMPT.md`

Not part of the deep push; recorded here because it is the same programme and the same day.
Full records: `PREREG/FINDINGS_M6_S8_D2_WAGE_SPILLOVER.md`,
`PREREG/FINDINGS_M6_S8_D3_CONSUMPTION_RENT.md`, register **§1.-212** and **§1.-213**.

**D2 LANDED AND SEALED.** `wages.mod`'s `AU_WAGE_PC` gains production's mining-investment wage
spillover. `param 662 -> 663`, `mod_sha1 739c32df9895 -> 23a8a7a13680`; `endo`/`orig_endo`/`aux`/`exo`
unchanged. 114 of 136 legs moved; **the one verdict change is `eps_tot_perm/cpi_inflation_qtr_pp`
going `DEFECT -> ATTRIBUTED(unported:pQ)` on a SIGN FLIP that is a repair** (certified +0.196527 @Q1,
twin -0.014700 -> +0.012065). `TOTALGAP` 99 and `INSIDE` 12 both still AT pin; `DEFECT` 33 -> 32;
`UNPORTED` 66 -> 67; **Check Z 37 -> 36**. Sealed on `DQB1`/`DQB2`, token blocks differing only in
the tag, 0 of 136 legs different between them.

**D3 REVERTED** on `PILOT GATE: FAIL` / `WALL 1 replication 2.265e-02 on AU_U_GAP`. The cause is the
finding: **`AU_DLN_C` is read by six RESIDUAL-FREE identities whose histories are hand-built in three
files, two of them in `data/build_dbase.m`.** The tree was returned to D2's sealed state with
`git checkout --` on the four D3 files and a restoring battery `DQB3` run on it.

**What this session recommends next, ahead of any further port:** a
`check_identity_histories.py` that evaluates every residual-free equation of the joint model against
`dbase_updated.mat` and ratchets the set. Nothing in the battery does this today, and WALL 1 catches
it only as an unattributed uniform degradation across dozens of series.
