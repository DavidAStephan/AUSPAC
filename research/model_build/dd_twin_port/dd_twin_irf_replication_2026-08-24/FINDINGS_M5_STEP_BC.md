# FINDINGS — M5 STEP B+C: `yhat_nm_dem` LANDED, THE FROZEN SET 4 → 2, AND A 100× CLAIM I WITHDREW BEFORE BUILDING IT

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: f291f1c96d92 | repo-head: 886f1b98 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Executes `WORKFLOW_dd_twin_M5B_DEMAND_AGGREGATE.md` under `DECISION_RULE_M5BC.md` (P3.a,
pre-registered before any edit). Production READ-ONLY, never run, never written.
**Nothing committed; the tree is left dirty.**

---

## §0 THE HEADLINE

| | before | after |
|---|---|---|
| ⭑⭑⭑ **Check F frozen states** | **4** | **2** (`AU_G_GAP`, `AU_PI_M`) |
| ⭑ Check F INERT `ih` · `pQ_nm` · `c` · `ib_nm` | 11.52 · 10.58 · 4.59 · 1.03 % | **0.91 · 0.75 · 0.45 · 0.48 %** |
| ⭑ **Check C COVERAGE** | 27/377 = 7.2 % | **41/377 = 10.9 %** |
| joint model | `endo 162 (aux 55) \| exo 60` | **`endo 189 \| exo 65`** |
| Check B MEAN(LIVE) / sign | 98.4 % / 98.3 % / 32-32 | **unchanged** |
| `pilot_gate` | ALL PASS | **ALL PASS** (twice) |
| ⚠ TOTALGAP / INSIDE | 103 / 8 | **102 / 9** — both **improved**, ⛔ **neither re-pinned** |
| ⚠ DEFECT / ATTRIBUTED-UNPORTED | 30 / 73 | **31 / 71** |
| legs moved | — | **114 of 136, ZERO sign flips** |

**Every P3 SHARE prediction hit its pre-registered value to two decimals** (predicted `ih` ≈0.91,
`pQ_nm` ≈0.75, `c` ≈0.45, `ib_nm` ≈0.48, `n_nm` ≈0.20). Run **twice**: identical, `114 changed /
0 sign flips` both passes.

⭑ **The two gates were ruled by the principal, and the first one was about the wrong object.**
⛔⛔ **And the decision rule's own §2 — a 100× unit finding — was WRONG and is withdrawn. §3 is
that in full, because it is the most instructive thing in this step.**

---

## §1 THE GATES

### 1.1 ⭑⭑⭑ GATE 1 — the `iad_e` residue was never a `DATA:` row. **RULED: port it exactly.**

The driver held 1.1 % open as *"the one place a `DATA:` row might genuinely be earned"*, on the
ground that **the energy-import VOLUME series is not in the repo**. I re-ran that search and **the
driver is right about the series**: `data/abs_6457_mpi_fuels.csv` is `ABS:ITPI_IMP`, an import
**price** index, and no `data/*.csv` carries a fuel or petroleum import volume column `[stated]`.

⛔ **But `iad_e` reads no volume.** `au_pac.mod:2996` is an **equation** — an I-O-weighted sum of
exactly the final-demand growth rates this step already ports — and every weight is a compiled
parameter. **The twin's own `AU_IAD_L` is built the identical way** (`iad_weights.m` →
`Σ w_iad_i·log(X_i)`), with no import volume anywhere.

⭑ **Verified before writing a line of MATLAB: both weight sets reproduce production's compiled
values at `0.000e+00`** — `w_iad_ne_*` and `N_iad_ne = 0.23029817000002925`, `w_iad_e_*` and
`N_iad_e = 0.020838313513003026`. Ported, asserted to 1e-14 in `imports.m` as new **CHECK E**.

⇒ **The import term now collapses onto aggregate `AU_M` by production's own identity `:2988` with
NO residue. The 1.1 % is 0 %.**

⚠ **THE LESSON IS A NEW ONE, AND IT IS NOT THE DRIVER'S §6 TRAP 1.** That trap covers *absence
claims that dissolve under a search* — three in two sessions. This is the opposite shape: **a
correct absence about an object nothing needed.** The search was done and its answer was true; the
error was one level up, in which object the equation reads. ⭑ *`SCOPING_M5_STEP_B.md` §3.2's own
rule — "read the estimator, not the equation" — needed its twin: **read the equation, not the
series name.***

### 1.2 ⚖ GATE 2 — the non-market block. **RULED: TIER B.**

⭑ **A correction shrank the question before it was put.** `yhat_nmk_gap` (`:2285`) reads **only**
`yhat_us`, `yhat_nm_dem(-1)` and itself — it does **not** read `ln_K_g` `[stated]`. So the
milestone's headline lands at the smallest tier regardless; `ln_K_g` is public GFCF's routes 2+3,
extra fidelity rather than a prerequisite.

**Tier B delivered** (8 equations, no new data beyond `AU_IG`): `AU_QN_G_TARGET`, `AU_IG`
behavioural, `AU_K_G_G`, `AU_K_G_L`, `AU_NMK_TREND`, `AU_YSTAR_NMK_G`, `AU_QN_G_L`,
`AU_QN_GC_TARGET`. **Measured wedge: non-market potential grows +0.0332 pp/q faster than aggregate**,
which is the `kappa_qk_g = 0.1079` public-capital channel arriving.
⭑ **It closes `SCOPING_M5_STEP_B.md` §4.3**: the twin's fiscal target read the AGGREGATE
`AU_YSTAR_L` where production reads NON-MARKET potential at `chi_gnmk = 1` — the ~11 % that §4.3
measured as *"exactly the `ln_K_g` channel"*. **Tier C stays out of scope** by the ruling.

### 1.3 ⚖ A THIRD RULING — the `iad` `ig`-fold rested on a refuted premise. **RULED: un-fold.**

`iad_weights.m` folded the government-investment import weight into **non-mining business
investment**, on the stated ground that *"public investment must already sit inside one of the
twin's investment series, because the demand remainder is −0.16 % of GDP"*. ⛔ That is the
hardcoded literal `FINDINGS_M5_GOVT_INVESTMENT.md` §2 refuted: the remainder is **+4.25 %**, and
the twin's investment series **are private GFCF** (−20.21 $bn against all sectors). So
`mu_iad_ig = 0.263295` — the **highest** import content of the seven legs — was loaded onto a
series that does not contain those dollars. **Un-folded onto the real `AU_IG`**; `w.ig` now equals
production's `w_iad_ne_ig` exactly, and new **CHECK D** asserts what the fold was hiding
(`w.ibnm + w.ibm == w_iad_ne_ib`), which a folded weight could never satisfy.

**`AU_IG` provenance, identified by weight rather than assumed**: ABS 5206 `A2304108K`, *General
government ; Gross fixed capital formation*, SA / $m / Quarter, **267 obs to 2026Q1**; share of GDP
at 2026Q1 = **0.0396** against production's `w_gi = 0.04`. `Public` (`A2304109L`, 0.0558) rejected.
⚠ **Two corrections to `SCOPING_M5_STEP_B.md` §4.1, both silent-failure-shaped:** it says *"276
obs"* (the file's header says **267**), and its *"column 114"* is a **0-based Python index** — in
MATLAB it is **115**. Column 114 in MATLAB is `A2304107J`, *General government - State and local*,
share **0.0298**. Both are SA, both are $m/quarter; **only the weight test separates them.**

---

## §2 WHAT LANDED

**21 production equations**, every coefficient READ from `dynare/aux/model_object.json` and
asserted equal to production's **to 1e-12** (51 in `supply.m`, 11 in `fiscal.m`). No re-estimation.

⭑ **Three of production's structural zeros are written out and zero-weighted rather than dropped**
— `b_xres`, `kappa_mqc`, `theta_dem` — each with a live assertion that it is *still* zero, so if
production ever moves one the twin **stops** instead of carrying an untested term. Check X's S4
correctly detected all three as new exactly-zero parameters; they are adjudicated `EXPECTED` with
that reasoning, and X returns to its pre-existing 2.

⛔ **One leg is OMITTED, not silently dropped, and the distinction is the point.**
`yhat_dw_gap`'s `psi_dw*ph_gap(-1)` leg is identically zero (`psi_dw = 0`) **and its right-hand
object has no twin counterpart.** Writing a name for an object that does not exist is what Check R
exists to catch (driver §6 trap 7), so the leg is omitted with the absence stated in the equation's
own comment. The other zero-weighted legs are written because **both** their objects exist.

⭑ **The mining-capex pair is written out and cancels**: `phi_mcapex_dom == m_ib = 0.625309159306`,
byte-equal, so the C4 add-back annihilates the subtraction it offsets. Present and self-cancelling,
with `supply.m` asserting the equality — Check J's class made visible inside an equation.

---

## §3 ⛔⛔⛔ THE FINDING I PUBLISHED IN THE DECISION RULE AND THEN REFUTED — IN FULL

**`DECISION_RULE_M5BC.md` §2.3 claimed the twin's `AU_YHAT_NMK_GAP` / `AU_YHAT_DW_GAP` belief
channels were ~100× too weak. THAT CLAIM IS WITHDRAWN.**

**What was right, and remains right.** §2.1's derivation holds: production's `yhat_dw_gap` is
PERCENT on two independent confirmations — `:2353`'s `dln_c` (SS `= g_c = 0.75`) and `:2590`'s
`ln_C` (trending at `+g_c`) both add `chi_csup*s_crent*yhat_dw_gap` — hence `yhat_nm_dem`,
`ln_Q_nm_dem`, `ln_QN_nm` and `yhat_nmk_gap` are all PERCENT. §2.2 holds too: the twin declares and
builds both states as FRACTION.

**What did not follow.** From *"the state is 100× smaller than production's"* I concluded *"the
channel is 100× too weak"*. **I read the STATE and never checked the CONSUMERS.**
`belief_core_eqns.inc:67-68` sums `bc_w_qn_nmk*AU_YHAT_NMK_GAP(-1)` **inside the same weighted
average** as `(bc_w_qn_nm + bc_w_qn_ag)*AU_Y_GAP(-1)`, and `AU_Y_GAP` is FRACTION `[stated]`. The
twin is production divided by 100 **consistently**; production's equations are linear and
homogeneous of degree one in that scaling, so every ported coefficient carries over **1:1 with no
bridge**. Check B's host-unit ×100 for `pQ_nm` *is* this factor, already handled.

⭑⭑⭑ **THIS IS THE DRIVER'S OWN §6 TRAP 6, AND I WALKED INTO IT WHILE QUOTING IT** — *a block-wide
common factor looks exactly like a per-state signal*. Had §2.3 been implemented it would have
multiplied two live belief channels by 100 **and manufactured a compensating pair to fix the
damage**, which is precisely the failure the trap describes.

⭑ **What saved it was checking the consumer before writing an equation**, not a guard: no guard in
the set reads a history's scale. That is worth recording as a gap.

⚠ **P6's THRESHOLD IS THEREFORE MIS-SPECIFIED, AND IS NOT SILENTLY RESTATED.** It was written to
test the PERCENT hypothesis (*"within a factor of 3 of `100*sd(AU_Y_GAP)`"*). The measurement:
`sd(AU_YHAT_NM_DEM) = 0.034307` against `sd(AU_Y_GAP) = 0.010046`, a ratio of **3.4**. The
substantive question — fraction or percent, a factor of **100** apart — is answered decisively;
the literal factor-of-3 wording fails by 0.4. **Reported as written, not re-worded after the fact.**

---

## §4 WHAT WENT WRONG, AND WHAT GOT WORSE

### 4.1 ⛔⛔ I SHIPPED NEW LAWS WITH THE OLD PROXY HISTORIES, AND WALL 1 CAUGHT IT

The first full battery returned **`PILOT GATE: FAIL`** — WALL 1 replication worst **1.969e-04** on
`AU_U_GAP` (wall 1e-6), with a **−2.6e-04** residual on `AU_K_DW_USE`. Cause: I gave
`AU_YHAT_NMK_GAP` / `AU_YHAT_DW_GAP` their real laws but left `belief_core_dbase.m`'s **stand-in
histories** in the dbase, so the equations read a `yhat_dw_gap` the data did not contain and the
model could not invert its own identity on history. Fixed by shipping both histories from
`build_dbase.m` (the core's `need()` guard then stands down automatically). Re-run: **ALL PASS**.
⭑ *Same class as M5 STEP A's `au_g_world` lesson — **the equation and the history must agree** —
and the gate caught it, which is the gate working.*

⭑ **A retirement that came free with the fix.** `AU_YHAT_DW_GAP`'s history was an explicit
**stand-in**: production's law is a pure AR(1) on `eps_q_dw`, so running it on observed forcing
would have given an identically-zero series, and the core substituted the twin's dwelling-investment
cyclical deviation *"as the NLS auxiliary"*. **That stand-in is now retired** — both histories are
production's own equations run on real forcing, because `yhat_nm_dem` finally exists.

### 4.2 ⛔ FOUR GUARDS I BROKE, ALL FIXED

`V` (55 unpinned parameters), `C` (new mappings unadjudicated), `R`, `T`. All now PASS.
⭑ **Check R earned its keep**: it caught that my decision rule's §3 table named a
government-investment growth/level pair — objects I **never built**, having made the existing
`AU_IG` itself behavioural instead. Per §6 trap
7 the fix is to **rephrase, not to pin**, and the rule is corrected in place with the drift noted.

### 4.3 ⚠ THE `AU_QN_NM_L` PIN EXPIRED EXACTLY AS IT SAID IT WOULD

`twin_claims_pin.txt` carried `TRUE` on *"nothing reads `AU_QN_NM_L` yet"* with a written expiry at
this step. It is now **FALSE** — `AU_YHAT_NM_DEM` reads it at `−w_qn_nm` — and is **re-adjudicated
`SUPERSEDED`, not carried.** Its M5A measurement remains true *about M5 STEP A*.

### 4.4 ⚠⚠ WHAT GOT WORSE — reported as prominently as what improved

- **DEFECT 30 → 31.** `eps_i/imports_pct` moved `ATTRIBUTED(unported:imports)` → **DEFECT**.
  ⭑ *Most likely the `ig` un-fold* (§1.3): the import index's weights genuinely changed, which is
  what the ruling bought. **Not verified leg-by-leg here** — stated as `[inferred]`.
- **`policy` UNPORTED 2 → 4**, against `pQ` 8 → 6 and `imports` 4 → 2.
- **`INSIDE` ratchet still fails its pin (9 against 12)** and **`TOTALGAP` still fails (102 against
  99)** — ⛔ **both pre-existing, both moved in the RIGHT direction, and NEITHER RE-PINNED**, per
  the driver §4 and the rule's §5.
- **Check C reports 1 finding**: `coverage_inventory.csv` regenerated and *"commit it"*. That is a
  commit request, and **the human commits** — it stands until the principal does.
- **Check Z (34) and Check X (2) remain**, at their pre-existing baseline. **Checks U and W remain
  unaddressed** — driver §3.1's carried job, still nobody's.

---

## §5 WHAT THIS STEP DOES **NOT** CLAIM
1. ⛔ It does **not** claim `AU_YHAT_NM_DEM` reproduces production's `yhat_nm_dem` **path**. The
   inputs are the twin's own and no production run exists to compare against.
2. ⛔ It does **not** claim the demand aggregate is a complete port: `AU_IAD`/`AU_IAD_E` are
   `PARTIAL` (the `q_iad_*` within-leg intensities are absent — each is a DERIVED residual pinned
   so the value-weighted average is exactly 1, so they carry **zero aggregate elasticity**), and
   `AU_X_RES_USE` inherits `AU_XDD`'s disclosed `PARTIAL`.
3. ⛔ It does **not** attribute the 114 moved legs to individual causes. Three live changes landed
   together — the two gaps going endogenous, the `ig` un-fold, and the fiscal target repoint — and
   separating them would need three more batteries.
4. ⛔ It does **not** touch `AU_G_GAP`, `AU_PI_M`, `tau_GST_gap`, or `UP-yhat_nm` — though
   `yhat_nm_dem` now **exists**, which is what `UP-yhat_nm`'s eventual deletion needs.
5. ⛔ It does **not** re-estimate anything (M8), re-pin any ratchet, or commit.

## §6 NON-NEGOTIABLES OBSERVED
Production **READ-ONLY, never run, never written**. **No re-estimation** (§1.-136). **No object
substituted for a missing one** — §1.1 is that rule *not* firing, because nothing was missing.
Comparator bands are WARNINGS; gate walls BLOCK, and the one that blocked (WALL 1) stopped the step
until it was fixed. Claims marked `[stated]` / `[inferred]`. **A claim I published was refuted by my
own check and is withdrawn in full (§3). What got worse is reported beside what improved (§4.4).**
**Nothing committed; the tree is left dirty.**
