# FINDINGS — M5 STEP A: THE NON-MINING-MARKET SECTOR POTENTIAL IS LIVE, AND ONE PREDICTION FAILED FIRST

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: f291f1c96d92 | repo-head: ceddde15 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Executes `DECISION_RULE_M5A.md`, pre-registered **before any edit**, itself executing
`FINDINGS_M5_SCOPING.md` §5 item 1 — the standing programme's §6 item 1 arriving as M5's
prerequisite. Production READ-ONLY, never run, never written. **Tree dirty.**

---

## §0 THE HEADLINE

⭑⭑⭑ **`AU_QN_NM_L` — production's `ln_QN_nm` (`au_pac.mod:2482`) — IS IN THE JOINT MODEL, AND IT
COST NOTHING.** Across all **136** certified legs: **0 verdict changes, 0 sign flips, 0
peak-quarter changes**, worst absolute move **2.700e-13** — **2.8 × 10¹⁰ times smaller than the
MEDIAN solver floor** of 0.00768. The appendage is disconnected exactly as `DECISION_RULE_M5A.md`
§3 claimed, and P4 is a **positive** test of that, not a "nothing broke" shrug.

⛔⛔ **AND P2 FAILED ON THE FIRST BUILD — THE FULL DIAGNOSIS IS §2, AND IT IS THE MOST USEFUL
THING IN THIS DOCUMENT.** Built with production's ported `g_world = 0.75 %/q`, the new sector
potential grew **0.1401 pp/q** faster than `AU_YSTAR_L` against a predicted **0.02**. The
decomposition put **the entire miss in one leg** and **+0.0183 pp — inside tolerance — in the
capital split, which is this step's actual content.**

| # | prediction | outcome |
|---|---|---|
| **P1** | +4 endo, +1 exo | ⚠ **PARTIAL, and my count was on the wrong basis** — 4 *declared* endo landed, but the compiled total went **156 → 162**: Dynare adds **2 auxiliaries** for `diff(AU_WDR_L)`. exo **59 → 60** ✅, param **440 → 444** ✅ |
| **P2** | \|Δ growth\| ≤ 0.02 pp/q over the OLS range | ⛔ **FAILED at 0.1401**, repaired, **re-measured 0.0256 — STILL A MISS by 0.0056.** §2 and §2.2 |
| **P3** | positive, slow-moving level wedge | ✅ mean **+0.3905**, min **+0.3600**, max **+0.4374** |
| **P4** ⭑⭑⭑ | every existing leg inside its solver floor; 0 verdict / sign / peak changes | ✅ **worst move 2.700e-13**; 0/0/0 |
| **P5** | Check B unchanged | ✅ **PASS** |
| **P6** | Check F frozen set 4, every SHARE unchanged | ✅ **PASS** |
| **P7** | `TOTALGAP`/`INSIDE` non-gating, neither re-pinned | ✅ **103 / 8**, unchanged, not re-pinned |
| **P8** | guards end where `FINDINGS_M5_SCOPING.md` §5 left them | ⚠ **three went RED first — C, T, V — all three MINE.** Fixed and re-run: **P8 now HOLDS.** §4 |

**KILL CLAUSES: none fired.** KILL-1 (P4) clear by 10 orders of magnitude. KILL-2 — the three
ported constants land at production's to 1e-12. KILL-3 — the data-side CES re-derivation is
**0.000e+00**. KILL-4 — zero sign flips. KILL-5 — Check B and Check F both PASS. KILL-6 —
`PILOT GATE: ALL PASS`, PF phase-0 and phase-2 PASS.

---

## §1 WHAT LANDED

Four equations in `dd_twin/blocks/supply.mod`, four histories in `dd_twin/data/build_dbase.m`,
verbatim from production and **additive only** — no existing equation, parameter or series was
modified:

```
[name='AU_KB_NM']    AU_KB_NM   = (1-au_delta_k)*AU_KB_NM(-1) + AU_IB_NM + res_AU_KB_NM;   // :2465
[name='AU_WDR_DD']   AU_WDR_DD  = AU_WDR_DD(-1) + (diff(AU_WDR_L) - au_g_world/100);        // :2470
[name='AU_WDR_CAP']  AU_WDR_CAP = au_rho_wdrcap*AU_WDR_CAP(-1) + (1-au_rho_wdrcap)*AU_WDR_DD; // :2472
[name='AU_QN_NM_L']  AU_QN_NM_L = au_ces_gamma_l + AU_ELS_L + CES(log(AU_KB_NM), AU_ELS_L)
                                + au_kappa_xq*((1-au_chi_wdrcap)*AU_WDR_DD + au_chi_wdrcap*AU_WDR_CAP);  // :2482
```
Compiled joint model `[stated]`: `endo 162 (aux 55) | exo 60 | param 444 | mod_sha1 f291f1c96d92`.

### 1.1 ⭑⭑ THE CAPITAL SPLIT NEEDED NO NEW DATA AND NO CHOSEN CONSTANT

`data/market_sector_capital.csv` carries **`k_nonmining_market`**, and the partition is verified
additive `[stated]`: `k_market + k_dwellings + k_pubadm + k_edu + k_health = k_all` (2025,
exactly), with `k_nonmining_market = k_market − k_mining` — **market, ex-mining, ex-dwellings,
production's own `nm` partition.** It is the **same file and the same 2025 row** `build_dbase.m`
already reads for `sh_dw = 3113167/8888463`. ⭑ *One more column in a file the twin already opens*
— the `q_market_exag` lesson (driver §6.1) applied **before** it bit rather than after.

`AU_KB_NM` is `AU_KH`'s line with a different share and flow: `pim_stock(AU_IB_NM, delta_k,
sh_nm*kabs_q)`. **Copied, not reinvented** — the M4 STEP C doctrine.

### 1.2 ⭑ AND ONLY THE CAPITAL NEEDED SPLITTING — THAT IS PRODUCTION'S OWN CHOICE

`ln_N_eff` (`:2468`) is `pop × partrate × hours × (1−u*)` and `ln_lambdaN` (`:2670`) is
labour-augmenting technology — **both aggregate** `[stated]`. **Production feeds AGGREGATE labour
and SECTORAL capital into `ln_QN_nm`.** So `AU_ELS_L` is the right input, unchanged, and the step
is a split rather than a supply-block rebuild. ⭑ `au_ces_sigma`/`au_ces_alpha` are already
production's `sigma_nm`/`alpha_nm` **exactly** (`supply.m:33-34` reads them), so this CES and
`AU_YSTAR_L`'s are the **same function** — which is why the wedge in P3 is interpretable as the
capital narrowing and nothing else.

⛔ **`AU_YSTAR_L` IS DELIBERATELY UNTOUCHED.** It is the AGGREGATE potential and must keep
aggregate capital; swapping its input would be a category error dressed as a fidelity gain.

---

## §2 ⛔⛔ THE PREDICTION THAT FAILED, AND WHY THE FAILURE WAS WORTH MORE THAN THE PASS

**Built exactly as pre-registered — production's `g_world = 0.75 %/q` ported into `au_g_world` —
P2 failed at 0.1401 pp/q against a 0.02 tolerance.** The decomposition, run before anything was
changed:

| leg | growth contribution |
|---|---:|
| `AU_YSTAR_L` (baseline) | +0.7378 %/q |
| CES on `AU_KB_NM`, **no capacity leg** | +0.7561 %/q ⇒ ⭑ **capital-split effect +0.0183 pp — INSIDE tolerance** |
| ⛔ `kappa_xq*AU_WDR_CAP` alone | ⛔ **+0.1218 pp/q** |
| `AU_QN_NM_L` (both) | +0.8779 %/q |

⇒ ⭑⭑⭑ **THE WHOLE MISS WAS ONE LEG, AND IT WAS NOT THE ONE THE STEP IS ABOUT.** The twin's
`AU_WDR_L` grows **+1.2994 %/q** on 1993Q1–2026Q1 against the ported **0.75**, so **0.5494 pp/q of
pure drift survived the de-drifting**, and `kappa_xq = 0.24` carried `0.24 × 0.5494 = 0.1319 pp`
of it straight into sector potential growth — matching the measured 0.1218 `[stated]`.

### 2.1 ⭑ WHY THE PORTED VALUE WAS THE WRONG ONE, AND THE FIX IS A DECLARED NORMALISATION

Production **defines** `ln_wdr_dd` (`:2470`) as de-drifted world demand with **SS = 0**, and it
*is* that in production because `dln_wdr = g_world + eps_wdr + eps_gprod` (`:2956`) makes world
demand grow at exactly `g_world` **by construction**. `g_world = g_y` (`:1198`) is production's
**assumption that world demand grows at the domestic BGP** — and the twin's observed series says
5.3 %/yr, not 3 %.

⇒ **De-drifting at 0.75 ships a TRENDING "gap" — not production's object** — and pushes a spurious
**+0.49 pp/yr** into non-mining-market potential, which would corrupt M5 STEP B's `yhat_nm_dem`
**at the root**, before a single equation of it was written.

**The repair:** `au_g_world` is the twin's own sample mean of `dlog(AU_WDR_L)` = **1.299392 %/q**,
so `AU_WDR_DD` is **stationary by construction**. Measured after: the capacity leg's drift falls
to **−0.0009 pp/q** and `AU_WDR_DD`'s sd falls **0.206 → 0.097** — the trend, removed.

⛔⛔ **IT IS A DECLARED NORMALISATION, NOT A PORT, AND IT IS TAGGED AS ONE.** It ships from
`supply_calib.mat` — the **same one source** the other five calibrated constants use — because
`supply.mod`'s `AU_WDR_DD` carries **no residual**, so a divergence between the history and the
equation would be a hard inconsistency rather than a drift. Production's own 0.75 is recorded at
both sites as the value it replaces, and why.

⚠ **DECLARED AS AN AMENDMENT.** This change was made **in response to a measurement**, after the
pre-registration. It is not a rewritten prediction: **P2's failure stands in the record above**,
and the M4 STEP A §4.2 precedent is the one being followed.

### 2.2 ⚠ AND P2 STILL MISSES — MY TWO PREDICTIONS WERE IN TENSION

Re-measured on the block's own OLS range (1995Q1–2025Q4): **0.0256 pp**, against the 0.02
tolerance. **P2 is a MISS, marginally, and is recorded as one.**

⭑ **The flaw is in the pre-registration, not the model, and it is mine:** **P3 predicts a wedge
that OPENS** — `AU_KB_NM/AU_K` rises **0.4077 → 0.4521** over the sample, because non-mining
business capital grew faster than mining-plus-dwellings. A widening wedge **necessarily** means
the sector potential grows faster. **P2's 0.02 pp tolerance and P3's opening wedge cannot both be
tight**, and I wrote them as if they could. The measured +0.0183 pp full-sample capital effect is
the honest number for "how much faster", and it is a **result**, not an error.

---

## §3 ⭑⭑⭑ P4 — THE ACCEPTANCE TEST, AND WHY THIS FORM OF IT IS STRONG

| | measured |
|---|---|
| legs compared | **136** |
| verdict changes | **0** |
| sign flips | **0** |
| peak-quarter changes | **0** |
| worst ABSOLUTE move | **2.700e-13** (`eps_pop_bar/imports_pct`) |
| worst RELATIVE move | **1.092e-11** (`eps_tot_perm/gdp_pct`) |
| median solver floor | 0.00768 ⇒ **the worst move is 2.8e+10× smaller** |

⭑ **NOT predicted bit-identical, and that was right.** `DECISION_RULE_M5A.md` P4 says so
explicitly, citing M4 STEP A's KILL-2 — *bit-identity is a LINEAR control and this model is
nonlinear*. The residual **is** the nonlinear solver re-converging on 162 variables instead of
156, and predicting it as noise-inside-the-floor rather than as zero is what let the prediction be
both true and informative.

### 3.1 ⭑ AND THE WHOLE STEP RE-RUNS BIT-IDENTICALLY
The tree was run twice end to end (`M5A`, then `M5A2` after the §4 report-text fixes). Same
`mod_sha1 f291f1c96d92`, same `endo 162 (aux 55) | exo 60 | param 444`, and across all 136 legs
**worst |Δ| = 0.000e+00, 0 verdict changes** `[stated]`. ⭑ So the 2.7e-13 in the table above is
**not run-to-run jitter** — it is the one-off cost of solving a 162-variable system instead of a
156-variable one, and it does not recur. **Zero aborts on all seven logs of BOTH runs**, counted
per-log.

⭑ **An additive one-directional block has a falsifiable IRF signature: none.** If anything in the
twin already read a name I introduced, or if `cherrypick` had closed a loop, **P4 fails and says
which leg**. That is the strongest form of P3.f available to a step that builds an object for a
later one.

Battery unchanged against M4 STEP C `[stated]`: tier-1 **14**, tier-2 **65**, tier-3 **81 of 83**,
UNATTRIBUTED **26**, phase attribution **25/25 LOCALISED, 0 OPEN**, `PILOT GATE: ALL PASS`, 12 ×
`PORTED`. **Zero aborts on all seven battery logs**, counted per-log (driver §3.5 — the shared
tag-prefix grep cries wolf).

---

## §4 ⛔ WHAT I BROKE, AND IT WAS THREE GUARDS

**P8 predicted the guard set would end where it started. It did not — three went RED, all three
mine, and all three were the guards doing exactly their job on new objects.**

1. ⛔ **Check V FAIL — `au_g_world` was a SILENT PORT.** A live parameter reaching the joint model
   with **no provenance tag in any block report**. ⭑ It is the one parameter in the section that
   is *not* ported, and Check V reads the class from the nearest header above the value line, so
   it inherited nothing. **Fixed** with its own `ESTIMATED (native to the twin, disclosed —
   deliberately NOT production's value)` header. ⭑ *A guard whose whole purpose is to catch an
   untagged port caught mine, on the first run.*
2. ⛔ **Check T FAIL — `AU_QN_NM_L` had an unadjudicated structural claim.** My own report line
   *"NOTHING READS AU_QN_NM_L YET"* is a falsifiable claim about the reference graph, and Check T
   correctly refused to let it stand unpinned. **Adjudicated `TRUE` — by measurement, not
   inspection**: it is precisely what P4 tested. ⚠ **The pin line carries its own expiry**: the
   verdict becomes FALSE at M5 STEP B, which is the step that makes `yhat_nm_dem` read it, and the
   line says so rather than being left to be carried.
3. ⚠ **Check C FAIL on its first invocation only** — it regenerates `coverage_inventory.csv` and
   compares against the pre-regeneration state. Stable **PASS** on every subsequent run.
   **Recorded, not fixed**: it is a pre-existing property of the guard, not of this step, and
   changing when it regenerates is a guard change needing its own control.

### 4.1 ⚠ AND A FOURTH DEFECT, IN MY OWN REPORT, CAUGHT BY READING THE TOKEN LINE
I appended the M5A section to `supply_block_report.txt` **after** its `SUPPLY BLOCK: ESTIMATED`
verdict token, **burying it** — `run_pilot.m`'s header and every token summary read these reports
with `tail -1`. ⭑ *This is driver §6.2's family: an artefact whose token no longer reads where the
harness looks.* Fixed by moving the section before the token, with a comment saying why. **Caught
by running the battery and reading the token line, not by inspection.**

---

## §5 GUARDS ON ONE TREE
`B` PASS · `S` PASS · `V` PASS · `C` PASS · `L` PASS · `R` PASS · `T` PASS · `F` PASS ·
⛔ `U` FAIL · ⛔ `W` FAIL · ⛔ `X` FAIL(2) · `Y` 1 hit · ⛔ `Z` FAIL(32).
**Measured on the final tree, after the §4 fixes and a full re-run.** **Every remaining failure
PRE-EXISTING and unchanged** — `U`/`W` are the stale-prose pair
(driver §3.1), `X` S3/S4 the carried debts, `Y` the `fiscal.m:36` hit, `Z` the `TOTALGAP` 103 /
`INSIDE` 8 pair **left failing for the principal and re-pinned by nobody, including this step**.

## §6 WHAT THIS STEP DOES **NOT** DO
⛔ It does **not** build `ln_Q_nm_dem` (STEP B) or write `:2285`/`:2288` (STEP C) — the two
quasi-industries are **still frozen**, Check F still reports **4**, and that is the design.
⛔ It does **not** claim `AU_QN_NM_L` reproduces production's `ln_QN_nm` **path**: the inputs are
the twin's own and **no production run exists to compare against**.
⛔ It does **not** re-open `AU_G_GAP` (closed pending a ruling about production) or `AU_PI_M`.
⛔ It does **not** re-pin `TOTALGAP`, `INSIDE`, Check F's SHARE lines, or Check X's S4.

## §7 NON-NEGOTIABLES OBSERVED
Production **READ-ONLY, never run, never written**. **No re-estimation.** **No object substituted
for a missing one.** Neither ratchet re-pinned. Claims marked `[stated]` / `[inferred]`. **A
failed prediction is reported above the passes, an amendment made after seeing a result is
declared as one, and four defects of my own are recorded as prominently as the result.** Nothing
committed; tree left dirty for the principal.
