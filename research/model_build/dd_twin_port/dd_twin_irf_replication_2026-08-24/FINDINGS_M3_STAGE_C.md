# FINDINGS — M3 STAGE C: CONSUMPTION ONTO THE SHARED CORE, AND THE LAST LIVE BLOCK BELOW 90 %

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 5b3065d7 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Executes `research/model_build/dd_twin_port/WORKFLOW_dd_twin_M3C_CONSUMPTION_CORE.md` under
`WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md`. Pre-registered in `DECISION_RULE_M3C.md` **before any
edit**, with its control run and shown to fail on a negative control before the first line
changed. Production READ-ONLY, never run.

---

## §0 THE HEADLINE

| | M3 STAGE B | **STAGE C · C1–C5** | **STAGE C · +C6** |
|---|---:|---:|---:|
| ⭑ **MEAN(LIVE) — the fidelity number** | 90.6 % | 93.7 % | **95.9 %** |
| `c` (LIVE) | **83.30 %** · sign 6/6 | 92.70 % · 11/11 | **99.20 % · 11/11** |
| `c` STATES PRESENT | 92.7 % | 99.6 % | **99.6 %** |
| `c` MISSING states | 7 (7.3 % of \|h\|) | 2 (0.42 %) | **2 (0.42 %)** |
| `pQ_nm` (LIVE) | 88.55 % | 88.55 % | 88.55 % |
| `ib_m` (LIVE) | 100.00 % | 100.00 % | 100.00 % |
| MEAN(RESYNC) — the DORMANT three | 99.6 % | 99.6 % | 99.6 % |

⭑⭑⭑ **`c` IS NO LONGER THE BLOCK HOLDING THE HEADLINE DOWN.** It went from the only LIVE block
below 90 % to the **highest-scoring** of the three, and **99.20 % is its exact arithmetic
ceiling** given what remains (§4). The only LIVE block below 90 % is now `pQ_nm`, at 88.55 %, and
the driver's §3.1 names the change that moves it.

⛔⛔ **AND IT INVERTED ONE IRF LEG.** `eps_s/consumption_pct` went from −0.660 @Q10 (right-signed)
to **+0.650 @Q32** — a **tier-1 sign inversion on the ported block's own leg** — and the cause is
measured to be **C1–C5, the core migration itself** (§7.5), not either amendment. It is **exactly
one leg of 136**; `TOTALGAP` and `INSIDE` are both **unchanged**. **This is the principal's
adjudication and it is stated here rather than left to the tier counts.**

⚠ **Nothing else moved, and that was pre-registered (P7).** `pQ_nm`, `ib_m`, `ib_nm`, `ih` and
`n_nm` are bit-unchanged: no shared file's *content* changed, only `consumption`'s membership of
it.

---

## §1 ⭑⭑⭑ THE FINDING THE DRIVER STOPPED ONE EQUATION SHORT OF — `var_yh` IS THE C7 CLASS

The driver's §2.1 is right that **no `AU_C_HAT` state may be built**: `rho_c_aux = 0` and
`h_pac_c_var_c_hat_lag_1 = 0.0000000000000000` exactly `[stated: au_pac.mod:988]`. That ruling
stands and was obeyed — no component was added.

But the driver's §2.2 table lists `yh_ratio_hat` at **61.82 % of \|h\|** with twin ratio
"0.78 `ok`" and marks it as *not* the prize. **The prize was inside its LAW.** Production's
`var_yh` carries the SAME four-sector VA-weighted combination that STAGE B's amendment C7 fixed
for `ih` `[stated: dynare/aux/aux_consumption.mod:227-228]`:

```
yh_ratio_hat = rho_yh_aux*yh_ratio_hat(-1)
             + a_yh_y*( w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1)
                      + w_qn_nmk*yhat_nmk_gap(-1) + w_qn_dw*yhat_dw_gap(-1) )
             + a_yh_u*u_gap(-1) + eps_var_yh;
```

The twin collapsed all four onto `AU_Y_GAP` at `w_qn_c_sum`. **Three defects in one line**, all
`[stated]`:

1. the four-sector distribution collapsed — the C7 class, one law removed;
2. **agriculture dropped.** The satellite writes `w_qn_nm = 0.6043`
   `[aux_consumption.mod:135]`, which is the compiled `w_qn_nm + w_qn_ag = 0.5830 + 0.0213`
   **exactly**; `w_qn_c_sum` used the compiled `w_qn_nm` alone and summed to **0.9787, not 1**;
3. so `AU_Y_GAP` was loaded at `0.12 × 0.9787 = 0.117444` where production loads
   `0.12 × 0.6043 = 0.072516` — an over-load of **1.6195×**.

⇒ the residual `2.06 / 1.6195 = 1.27×` was the core's own un-collapse. **Two halves, two
equations, two files** — so they were measured separately, exactly as STAGE B measured C1–C6 and
C7 separately. **That split is what makes §0's two columns attributable.**

## §2 ⛔ THE SECOND FINDING — THREE CORE STATES ARE INERT BY CONSTRUCTION, AND THE MILESTONE IS M4

`AU_S_GAP`, `AU_S_GAP_LAG` and `AU_PIBAR` mint **EXACTLY 0.000000** in all three blocks that
carry them `[stated: Check B, ib_nm / ih / n_nm]`. The mechanism is now established rather than
assumed: **their only route to any target in production runs through `var_pi_m`**
`[stated: aux_consumption.mod:216]`, reaching `pi_au_gap` via
`beta_pc_m*(pi_m(-1) - pibar_au(-1))` `[:192]` — and **the core does not emit `pi_m`; it is named
M4 in `belief_core_decl.inc:11`.**

⇒ `c`'s `var_model` carries **ELEVEN** core states, not fourteen. ⚠ **THIS DEPARTS FROM THE
DRIVER'S §2.3 S1** (*"the full core list the generator prints"*), and the departure was recorded
in `DECISION_RULE_M3C.md` §2 **before** the run, with its ground: `blocks/prices.mod:341-345`
already made exactly this call for exactly these states, and the driver's own §3.1 instructs this
session to **measure** the `AU_S_GAP` question rather than assume it. It is **score-neutral** —
Check B has no `STATE` entry for any of the three — and what it buys is that the twin does not
ship three more wired-and-weightless channels, which is STAGE B's own KILL-4.

## §3 ⛔ A THIRD FINDING, DELIBERATELY NOT FIXED HERE — CHECK B HAS THE `AU_QM_GAP` DEFECT IN THREE MORE PLACES

`check_belief_fidelity.py`'s `STATE` map has **no entry** for `AU_S_GAP`, `AU_S_GAP_LAG` or
`AU_PIBAR`, so each is counted **twice, in opposite directions** — `EXTRA` on the twin side and
`s_gap` / `s_gap_lag` / `pibar_au` `MISSING` on production's. **That is precisely the instrument
defect STAGE B corrected for `AU_QM_GAP`** (`DECISION_RULE_M3B.md` C4), still live for three
states. `[stated]`

⛔ **Not fixed here, and the cost of fixing it is measured so the refusal is not a dodge.** Adding
the three entries turns those rows from `EXTRA` (excluded) into `INERT` (scored, sign-disagreeing)
wherever production's `|h| ≥ H_FLOOR`: `ih` `s_gap` +3.35e-4 and `s_gap_lag` −4.81e-4, `ib_nm`
`s_gap_lag` +1.46e-4 `[stated: au_pac.mod]`. Each pushes `disagree` up and fails the Check B
ratchet on a DORMANT-RESYNC block, and each needs an `EXPECTED` verdicts row naming M4. **That is
a second change with its own measurement; bundling it would make this step's number
unattributable.** It is the next instrument item.

---

## §4 THE ARITHMETIC OF 99.20 %, SO THE CEILING IS VISIBLE RATHER THAN CLAIMED

`Σ|h_pac_c| = 0.18272246`, recomputed from the compiled literals this session `[stated]`:

| state | production h | share | verdict after C6 |
|---|---:|---:|---|
| `yh_ratio_hat` | +0.11296626 | 61.824 % | `ok` 0.78 |
| `tau_PAYG_gap` | −0.03721601 | 20.368 % | `ok` 0.92 |
| `yhat_nm` | +0.01634398 | 8.945 % | `ok` **1.28** |
| `yhat_dw_gap` | +0.00467417 | 2.558 % | `ok` 1.28 |
| `q_m_gap` | +0.00305868 | 1.674 % | `ok` 1.28 |
| `yhat_nmk_gap` | +0.00290361 | 1.589 % | `ok` 1.27 |
| `i_gap` | −0.00202134 | 1.106 % | `ok` 0.96 |
| `yhat_us` | +0.00107905 | 0.591 % | `ok` 1.28 |
| `g_gap` | +0.00080576 | 0.441 % | `ok` 1.28 |
| **`pi_au_gap`** | +0.00062926 | **0.344 %** | ⛔ **`scale` 0.27** |
| **`s_gap_lag`** | −0.00049858 | **0.273 %** | ⛔ **MISSING (M4)** |
| **`s_gap`** | +0.00027668 | **0.151 %** | ⛔ **MISSING (M4)** |
| `u_gap` | +0.00019902 | 0.109 % | `ok` 1.37 |
| `pibar_au` | −0.00003472 | 0.019 % | below floor |

**100 − 0.344 − 0.273 − 0.151 = 99.23 %**, and Check B reports **99.20 %**. ⇒ **`c` is at its
exact ceiling**: every remaining point is one of the three rows in bold, two of which are M4 and
the third is 0.34 % of the block.

### 4.1 ⭑ AN OBSERVATION WORTH RECORDING — NINE ROWS LAND AT THE SAME 1.27–1.28×
`yhat_nm`, `yhat_dw_gap`, `q_m_gap`, `yhat_nmk_gap`, `yhat_us` and `g_gap` all land at
**1.27–1.28×** after C6, not scattered. A uniform factor across the whole gap block is not what a
per-leg coefficient error looks like. `[inferred]` **The obvious candidate is the substitution
this stage did NOT retire** — the core's disclosed `b_yhat_nm → AU_Y_GAP` (production's is the
NON-MINING MARKET gap, the twin's is the AGGREGATE gap; `belief_core_decl.inc:19-21`). ⛔ **It is
marked `[inferred]` and is NOT claimed:** no test here separates it from a discount or host-chain
difference, and inventing one is the next question, not this session's result.

---

## §5 RESULT AGAINST THE PRE-REGISTRATION — INCLUDING THE TWO PREDICTIONS THAT FAILED

| # | prediction | outcome |
|---|---|---|
| **NC-M3C** | equal-gaps agreement < 1e-12, negative control visibly fails | ✅ **PASS** — worst \|core − block\| **3.6e-15** over 200 draws; the ten coefficients agree to **0.00e+00**; the weights sum to 1 exactly. Negative control (bc_w_qn_nmk +1e-6) **FAILS on two independent legs**. Run BEFORE the first edit |
| **P1** | MISSING 7 → 2, PRESENT ≥ 99.5 % | ✅ **exactly**: 2 (s_gap_lag, s_gap), PRESENT **99.6 %** |
| **P2** | `AU_Y_GAP` 2.06 → **≈1.62** on C1–C5, crossing the 2.0 band edge | ⚠ **HALF-FAILED.** It crossed (2.06 → **1.90**, `ok`), but the arithmetic prediction of 1.62 was **too optimistic** and is recorded as wrong, not rounded away |
| **P3** ⭑ | on C1–C5 alone: `c` ≥ 92 %, MEAN(LIVE) ≥ 93 % | ✅ **92.70 %** and **93.7 %** |
| **P4** | C1–C5 will NOT reach 99 % — the three new sector gaps arrive PRESENT but UNDER-LOADED and score `scale` | ✅ **exactly, and predicted in advance**: `q_m_gap` 0.25, `yhat_nmk_gap` 0.25, `yhat_dw_gap` 0.26 — all `scale`. This is why C6 exists |
| **P5** | after C6: `c` ≥ 97 % **and** `AU_Y_GAP` in **[0.8, 1.25]** | ⚠ **HALF-FAILED.** `c` **99.20 %** ✅; `AU_Y_GAP` **1.28**, which is **OUTSIDE the [0.8, 1.25] band I registered**. Recorded as a failed prediction, not back-fitted — and §4.1 is what it points at |
| **P6** | `AU_YH_RATIO`, `AU_TAU_PAYG_GAP`, `AU_I_GAP` stay `ok` at every stage | ✅ 0.78 / 0.92 / 0.96 |
| **P7** | the other five blocks BIT-UNCHANGED | ✅ every ratchet line reads `x.xx% -> x.xx%` unchanged |
| **P8** | TOTALGAP / INSIDE move; non-gating | see §7 |

**KILL CLAUSES: none fired.** No REPRODUCED fell; no wrong-signed state rose (`c` went 6/6 →
**11/11**, five new right-signed states); MEAN(LIVE) rose at both stages; no state added to `c`'s
companion minted exactly zero. **KILL-5** (C6 must not make anything worse) did not fire — see
§6, which reports the one thing that did get worse.

### 5.1 ⭑⭑ AND ONE DRIVER ITEM RESOLVED THAT WAS FILED AS UNEXPLAINED
Driver §3.2: *"`c`'s `AU_U_GAP` at 7.89× is the largest surviving ratio anywhere … a sign-correct
8× miss and **nobody has explained it**."* It is now **1.37, `ok`** — 7.89 → 6.66 (C1–C5) →
**1.37** (C6). ⭑ **The explanation is that it was never a separate defect:** `u_gap`'s effective
loading in this block runs through `var_yh`'s own `a_yh_u` leg and through the `AU_Y_GAP` route
into it, and the same 1.6195× over-load that inflated `AU_Y_GAP` inflated this. **One cause, two
symptoms** — which is why it did not need its own hypothesis.

---

## §6 ⛔ WHAT GOT WORSE, REPORTED AS PROMINENTLY AS WHAT IMPROVED

1. **`AU_PI_GAP` 0.34× → 0.33× (C1–C5) → 0.27× (C6).** It is the ONLY `scale` row left in `c`, it
   moved the WRONG WAY at both stages, and it is **0.344 % of the block** — the whole remaining
   gap besides the two M4 states. ⚠ **It did NOT trip KILL-5**: it was `scale` before and `scale`
   after, so no `ok` row was lost and REPRODUCED rose at both stages. **It is unexplained and is
   not claimed to be understood.** ⭑ Note it is the mirror of §4.1: everything else is ~1.28× too
   STRONG while this is ~3.7× too WEAK, so the two are unlikely to share a cause.
2. **`AU_G_GAP` 1.94 (C1–C5) → 1.28 (C6)** — an improvement, but at C1–C5 it sat at **1.94**,
   inside the band by 0.06. Had C6 not landed, that row was one small perturbation from `scale`.
3. **The first pilot run of this step ABORTED**, at `parity/monetary_irf.m:491`, on
   `pval_block(root, 'consumption_block_report.txt', 'a1_i')`. `a1_i` is one of the ten parameters
   C2 retired, and the block report no longer prints it. ⭑ **That is the README's P49 trap (3)
   firing exactly as written** — *"monetary_irf.m, phase_probe, brake_* and fragility_probe read
   the consumption weight NAMES; they are consumers to update"* — and I did not check the
   consumers before running. Both were repaired to `bc_a1_i` (same number, same object, new
   owner). ⚠ **`probes/phase_probe.m` carried the SAME stale name and would have printed
   `NOT FOUND` SILENTLY** — that table is report-only and sets no fail flag, which is the hazard
   its own comment names. **Only `monetary_irf` failed loudly; the second one was found by
   grepping for the other nine names, not by any run.**

### 6.1 ⚠ A MISTAKE I MADE INSIDE THE FIX, CAUGHT BY READING THE OUTPUT
The `phase_probe.m` edit first placed the explanatory comment as a `... %` **continuation line**
immediately before `want = { … }`. That is **the exact trap `pe_eval_names.m` documents in
capitals** — a `...` continues a statement, and a comment placed there changes what the next line
parses as. It was caught by re-reading the edited region, before any run. **Comments go ABOVE the
assignment.**

### 6.2 ⚠ AN INSTRUMENT AMENDMENT, RECORDED AS ONE RATHER THAN PRESENTED AS THE ORIGINAL
`nc_m3c_control.py`'s **L4** leg checks that every core term surviving the equal-gaps nulling is
DISCLOSED in `consumption.mod`. Its PASS was taken on the **pre-edit** file, where each such term
was disclosed by the duplicate law it replaces. The migration deletes those five laws, so the
pre-edit phrasing is gone **by design** and L4 would then have failed **for its own reasons** —
the driver's §6.3 trap. Each row now accepts **either** wording, so the control stays
**re-runnable** with its obligation unchanged. **The amendment is after the authorising PASS and
is recorded here rather than folded in silently.**

---

## §7 ⛔⛔⛔ THE BATTERY FOUND A TIER-1 SIGN INVERSION — AND THE ATTRIBUTION IS **C1–C5**, NOT EITHER AMENDMENT

The M3C battery moved **exactly one leg of 136**, and it was **consumption's own**:

| | `eps_s / consumption_pct` |
|---|---|
| certificate | **−0.29537 @Q6** |
| baseline (`5b3065d7`) | −0.659989 @Q10 · tiers `23` · `ATTRIBUTED(unported:wages)` |
| after C6 | ⛔ **+0.580200 @Q31** · tiers `123` · **`DEFECT`** |

⛔ **A right-signed leg went WRONG-SIGNED, on the FX shock, on the block being ported.** Check Z
`FAIL(31) → FAIL(32)`; `DEFECT 29 → 30`, `UNPORTED 74 → 73`; **TOTALGAP unchanged at 103** and
**INSIDE unchanged at 8**. ⚠ It did not trip a pre-registered KILL — those are written on Check
B's ratchet, and Check B rose at every stage. **The pre-registration did not anticipate this, and
that is a gap in the pre-registration, not a licence.**

### 7.1 THE MECHANISM I FIRST PUBLISHED — PRODUCTION HAS **TWO** `yh_ratio_hat` LAWS AND C6 PUT THE WRONG ONE IN THE JOINT MODEL
⛔ **READ §7.1a BEFORE QUOTING ANY OF THIS: the defect below is real and the CAUSAL claim is WITHDRAWN.**

| | equation | reads |
|---|---|---|
| **BELIEF** (`var_yh`, `aux_consumption.mod:227-228`) | the companion's | the **four-sector combination**, written out by hand |
| **LIVE** (`au_pac.mod:2137`) | the model's | **`yhat_au(-1)*a_yh_y`** — ONE AGGREGATE VARIABLE |

`[stated]` And `def_yhat_au` (`aux_consumption.mod:180`) *is* that combination — the belief VAR
simply has no `yhat_au` state, so the companion writes it out. **Two forms of the same object.**

⛔ **`AU_YH_RATIO` IS CHERRYPICKED** (`consumption.m`: its companion law used to be its only law),
so C6's four-sector BELIEF form went into the **joint model** as the live law as well. In the
joint model **`AU_YHAT_NMK_GAP` and `AU_YHAT_DW_GAP` are `varexo` — FROZEN under a shock**
`[stated: consumption_joint.mod varexo block]`. ⇒ C6 routed
**`w_qn_nmk + w_qn_dw = 0.2777` of the LIVE income channel through states that do not move**, and
cut the moving part to 0.7223. **That is Check J's class — a coefficient multiplying a state that
never moves — created by a change made to fix Check J's class in the belief layer.**

### 7.1a ⛔⛔⛔ **THAT ATTRIBUTION IS WITHDRAWN. THE REPAIR DID NOT FIX THE LEG.**

§7.1 above named the frozen-state routing as **the mechanism of the sign inversion**. C6b removed
that routing entirely — the joint model's `AU_YH_RATIO` now reads only `AU_Y_GAP`, which moves —
and the leg **did not come back**:

| | `eps_s / consumption_pct` |
|---|---|
| certificate | −0.29537 @Q6 |
| after C6 (frozen states in the live law) | +0.580200 @Q31 |
| after C6b (frozen states removed) | ⛔ **+0.615133 @Q32** |

⇒ **the routing was a REAL DEFECT and NOT the cause of the inversion.** ⚠ I published the
mechanism before testing it, and the test I then ran refuted it. **The sentence "measured
consequence: eps_s/consumption_pct went from −0.660 to +0.580" in `consumption.mod`'s C6b comment
asserts a causal link the repair itself disproves, and it is corrected there.**
⭑ **The lesson is the one this project keeps paying for**: *a mechanism that explains the
direction of a number is not the same as the cause of it*, and the only way to tell is to remove
the mechanism and look. §7.5 carries the attribution that was actually measured.

### 7.2 ✅ C6b — STILL A PORT, ON GROUNDS THAT DO NOT DEPEND ON THE LEG
The twin now carries **both** of production's forms, each where production puts it — the Zimic
split this block **already makes twice** (`AU_TAU_PAYG_LIVE`, `AU_HH_TARGET_LIVE`):

* **belief** `AU_YH_RATIO` — production's four-sector `var_yh`; the mint sees this;
* **live** `AU_YH_RATIO_LIVE` (Zimic-renamed, cherrypicked) — production's `:2137`,
  `rho_yh_aux*AU_YH_RATIO(-1) + a_yh_y*AU_Y_GAP(-1) + a_yh_u*(AU_U_GAP(-1)/100)`. The twin's
  `AU_Y_GAP` **IS** the aggregate gap, so this is production's live leg **exactly**;
* the NLS/inversion history follows the **LIVE** law, at weight **1.0** — the `AU_TAU_PAYG_GAP`
  precedent, and `res_AU_YH_RATIO` is zero by construction.

⭑⭑ **AND C6b IS STRICTLY MORE FAITHFUL THAN WHAT STOOD BEFORE C6 EVER RAN.** The pre-C6 live
weight was `w_qn_c_sum = 0.9787`, which **dropped agriculture**; production's live leg is
`a_yh_y*yhat_au` at **1.0**. That 2.13 % under-load is paid here.

✅ **CONTROL: Check B is BIT-IDENTICAL after C6b** — `c` **99.20 %**, every row unchanged to the
printed precision. That is the proof the split is a **live-side-only** repair: the mint still sees
the four-sector belief law.

⭑ **C6b LANDS ON FIDELITY, NOT ON THE SCOREBOARD, AND THAT DISTINCTION IS THE POINT.** Its case is
that production has two laws and the twin now carries both, each where production puts it, with
the live weight at production's exact 1.0 instead of an agriculture-dropping 0.9787. **That case
is unaffected by §7.1a.** Keeping a change that pays a coefficient and buys no score is the
`P67D` ruling (§1.-164) applied again; reverting it because the leg did not move would be tuning
to a scoreboard.

### 7.3 BATTERY AND GUARD STATE — the whole IRF-side cost is ONE LEG

Full battery `M3D`, run on the landed (C1–C5 + C6 + C6b) tree, **zero aborts**:

| | baseline `5b3065d7` | **M3 STAGE C** |
|---|---|---|
| `PILOT GATE` | ALL PASS | **ALL PASS** |
| block report tokens | 12 × `PORTED` | **12 × `PORTED`** |
| `SHOCK BATTERY` tier-1 structural miss | 13 legs | ⛔ **14 legs** |
| `SHOCK BATTERY` tier-2 phase miss | 65 | 65 |
| `SHOCK BATTERY` tier-3 outside band | 81 of 83 | 81 of 83 |
| `SHOCK BATTERY` UNATTRIBUTED | 25 | ⛔ **26** |
| `PHASE ATTRIBUTION` | 25/25 LOCALISED, 0 OPEN | **25/25 LOCALISED, 0 OPEN** |
| `TOTALGAP` | 103 | **103 — UNCHANGED** |
| `INSIDE` | 8 | **8 — UNCHANGED** |
| `DEFECT` / `UNPORTED` | 29 / 74 | **30 / 73** |
| `CHECK Z` | FAIL (31) | FAIL (32) |
| leg verdicts changed, of 136 | — | ⭑ **exactly 1** |
| `PARITY 1/2/3`, `CUTOVER`, `PF PHASE-0/2`, `PF E2/E3` | as recorded | **unchanged** |

⭑ **`+1` tier-1 miss and `+1` UNATTRIBUTED are the SAME leg** — `eps_s/consumption_pct`. Every
other number in the battery is unchanged. **The IRF-side cost of this stage is one leg, and it is
the ported block's own.**

⚠ ⭑ **AND THAT IS THE §1.-136 THESIS INVERTED, WHICH IS WORTH SAYING PLAINLY.** §1.-140's
complaint about M2 was that *"across three distinct belief vectors NOT ONE new DEFECT was a leg of
the block being ported"* — the belief work and the IRF score were disconnected. Here the belief
work moved **exactly one leg**, and it is **consumption's**. The localisation is now total. That
is a better diagnostic position than a small net improvement scattered across other blocks, even
though the number got worse.

### 7.3a ⛔ CHECK X WAS **ALREADY FAILING** AT `5b3065d7`, AND THE LAST TWO SESSIONS DID NOT REPORT IT
`FINDINGS_M3_STAGE_A/B.md` and the M3C driver's §0 all list the guard set as
*"V / T / L / R / S / C / B"* plus Y and Z. **Check X is in none of them.** Run this session it
returns **2 OPEN/FAIL items**, and **both predate this step** `[stated]`:

* **`X-S3 AU_DPOP_BAR`** — `employment.mod`'s, and `git diff` on that file is **empty**.
* **`X-S4 structural-zero count`** — the pin says `n=100`. Replicating S4's own computation on
  `git show HEAD:dd_twin/model/consumption_joint.mod` gives **113 at HEAD**. ⇒ **the ratchet was
  already breached by 13 before this step touched anything.**

**This step took it 113 → 125, and every one of the 12 is accounted for** `[stated]`:

```
+12 zeros, ALL in consumption, ALL six new core states x exactly TWO components:
   component1 = pe_ocor   the dd TREND component  - autonomous AR(1) in its own growth
   component5 = pe_c_tau  the tau component       - production's belief tau law is an autonomous AR
   (AU_QM_GAP, AU_YHAT_NMK_GAP, AU_YHAT_DW_GAP, AU_G_GAP, AU_YHAT_US, AU_DPCOM) x {c1, c5}
```

**No gap state forecasts either of those two components**, so their whole gap rows are zero —
which is **exactly the class the pin's own reason already names** (*"TAU row/col, autonomous
belief AR"*). The other three components (`pe_i_gap`, `pe_pi_gap`, `pe_yh`) load all six new
states non-zero.

⛔ **THE PIN IS DELIBERATELY NOT RAISED.** Raising a monotone ratchet is a loosening, the debt
predates this step, and the driver's §1 rule against re-pinning as a side effect applies in
spirit. **It is left FAILING, with the arithmetic above, for the principal.**

**GUARDS on one tree:** `B` PASS · `S` PASS · `V` PASS · `C` PASS · `L` PASS · `R` PASS (after
adjudicating 4 names this step retired) · `T` PASS (after rewriting 4 of its 5 new candidates and
adjudicating 1) · `Z` FAIL(32) = the DEFECT ratchet by design, **plus TOTALGAP and INSIDE still
left failing for the principal from §1.-176 — neither re-pinned here.** `Y`: **1 hit,
PRE-EXISTING** (`fiscal.m:36`, untouched since before §1.-176). `X` **FAIL(2), BOTH PRE-EXISTING**
— see §7.3a. `CONTROLS: ALL FIRE`.
Twin object after the run: `endo 155 (aux 53) | exo 59 | param 406`.

✅ **REPRODUCTION CONTROL: the full battery was run TWICE on the landed tree** (`M3D`, then `M3E`
after the sources were restored from the attribution revert) and **reproduced bit-identically** —
`mod_sha1 f899da8bd40d` both times, every token identical, the same single leg moving with the
same value. That is STAGE B's own control, repeated.

### 7.4 ⚠⚠ THE SAME DEFECT IS LIVE IN STAGE B's C7, AND IT IS **NOT** FIXED HERE
`dwelling.mod`'s `AU_IH_HAT` is **also cherrypicked**, and after STAGE B's C7 the **joint model's**
copy reads `bc_w_qn_nmk*AU_YHAT_NMK_GAP(-1) + bc_w_qn_dw*AU_YHAT_DW_GAP(-1)` — **both frozen**
`[stated: consumption_joint.mod:1167]`. So **27.8 % of dwelling's live income elasticity is
multiplied by states that do not move.** ⚠ And production's LIVE `ih_hat` (`au_pac.mod:2192`) does
not read the combination at all — it reads `ln_Leff_cyc(-1)*a_ih_y`, the exogenous trend labour
supply — so the twin's live `AU_IH_HAT` is the *belief* law doing double duty, which is the shape
C6b just retired for `c`.

⭑ **It did not surface at STAGE B because that battery moved DEFECT 31 → 29** — improving — so no
guard and no score pointed at it. **A regression that arrives inside a net improvement is
invisible to a ratchet.**

⭑ **The other three ported target laws are CLEAN**, checked rather than assumed: `AU_N_HAT`,
`AU_IB_NM_HAT` and `AU_PQ_HAT` read only states that are endogenous in the joint
`[stated: consumption_joint.mod]`. **The finding is confined to `ih`.** It is a `dwelling` change
with its own measurement and is **named, not bundled**.

---

### 7.5 ⭑⭑⭑ THE ATTRIBUTION, MEASURED — IT IS **C1–C5**, THE MIGRATION ITSELF

C6 and C6b were reverted, the chain + shock battery + equivalence battery re-run end to end
(**zero aborts on all three legs**), and the leg read:

| tree | `eps_s / consumption_pct` | verdict |
|---|---|---|
| baseline `5b3065d7` | −0.659989 @Q10 | `ATTRIBUTED(unported:wages)` |
| ⛔ **C1–C5 alone** | **+0.649680 @Q32** | **`DEFECT`** |
| C1–C5 + C6 | +0.580200 @Q31 | `DEFECT` |
| C1–C5 + C6 + C6b | +0.615133 @Q32 | `DEFECT` |

⇒ **the inversion is the SHARED-CORE MIGRATION's, not the `var_yh` amendment's.** C6 moves the leg
slightly *toward* zero and C6b slightly back; **neither causes it and neither fixes it.** In each
of the four trees **exactly one leg of 136 changes verdict**, and it is always this one.

⭑⭑⭑ **SO THE PLAIN STATEMENT OF THIS STAGE IS:** replacing the twin's hand-rolled collapsed
duplicates with production's own belief laws took `c` from **83.30 % to 92.70 %** (and to
**99.20 %** with `var_yh`), and **inverted the sign of consumption's response to the FX shock.**
A large, verified fidelity gain and a tier-1 sign regression, in the same change.

⚖ **THE ADJUDICATION IS THE PRINCIPAL'S, AND THIS IS THE CASE FOR LANDING IT ANYWAY.** C1–C5 is an
unambiguous port: production's own equations, weight-preserving to 3.6e-15 (NC-M3C), replacing a
collapse that had no counterpart in production. Reverting a verified port to protect one IRF leg
is **tuning to a scoreboard** — the §1.-164 / P67D ruling, and CLAUDE.md's *"never impose a
stylised fact against a significant estimate"*. ⛔ **But a wrong SIGN is not a magnitude miss**,
and CLAUDE.md is explicit that a sign passes every magnitude gate — so this is disclosed at the
top of the record, not buried in a tier count.

⭑ **LEADS FOR THE PROBE, none of them claimed** `[inferred]`: four of the six states `c`'s
expectation newly loads (`AU_YHAT_NMK_GAP`, `AU_YHAT_DW_GAP`, `AU_G_GAP`, `AU_S_GAP_LAG`) are
**`varexo` in the joint model**, so they are identical in the shocked and unshocked runs and
**cannot contribute to an IRF difference at all** — they are excluded by construction. That leaves
`AU_QM_GAP`, `AU_YHAT_US` and `AU_DPCOM` as the only newly-loaded states that move, plus the
changed loadings on `AU_Y_GAP`, `AU_U_GAP`, `AU_PI_GAP` and `AU_I_GAP`. **A leg-by-leg zero-out of
those seven inside the host's expectation is a cheap, decisive probe** and is the first thing M4
should run.

### 7.6 ⚠⚠⚠ A NEAR-MISS ON THIS PROJECT'S OWN DOMINANT FAILURE MODE, RECORDED
The first attribution run **ABORTED at the consumption block** — the revert left a dangling
`bel.w_qn_c_sum` in a `fprintf`, so the chain never ran. **`equivalence_legs.csv` was therefore
untouched, and reading it returned the PREVIOUS run's numbers.** They looked like a result: the
leg read `+0.615133 @Q32`, bit-identical to the C6b measurement, which is exactly what a genuine
"C6 is not the cause" finding would look like. ⛔ **I would have published a stale artefact as a
measurement.**

It was caught by **checking the log SIZES and the abort count before reading the number**
(`M3ATTR_pilot.log` 42 KB against a normal 297 KB), not by anything in the output itself. ⭑ **The
artefact carries no stamp tying it to the run that produced it** — the same class as §8, one
directory over. ⚠ **A `.csv` that a failed run leaves untouched is indistinguishable from one a
successful run reproduced.** The cheap fix is the project's own convention, applied here: **judge
by the run's own token first, then read the artefact.**

## §8 ⭑ A SEPARATE STALENESS DEFECT FOUND WHILE VERIFYING §0'S STARTING POINT

The driver's §0 cites the twin as **`e7700e966cde`**. That is the `mod_sha1` inside
`dd_twin/aux/twin_model_object.json`'s stamp. **At `HEAD` (`5b3065d7`) the committed
`dd_twin/model/consumption_joint.mod` hashes to `c0e0cd694358…`.** `[stated]` Reproduce:

```
git show HEAD:dd_twin/model/consumption_joint.mod | shasum
python3 -c "import json,subprocess; print(json.loads(subprocess.check_output(
  ['git','show','HEAD:dd_twin/aux/twin_model_object.json']))['stamp']['mod_sha1'])"
```

⇒ **the tracked twin model object was committed ONE BUILD STALE** — STAGE B ran
`export_twin_model_object` inside its battery and then rebuilt the joint model for the C7
amendment and the Check-V control re-run, so the stamp records the pre-amendment file. **Nothing
checks a stamp against the file it stamps**, which is why the staleness propagated into the
driver's §0 as the twin's identity. ⚠ This is NOT the `.mod`-byte-hash-vs-model-object confusion
the driver's §6.8 warns about: `mod_sha1` **is** the sha1 of that `.mod`, so the two are the same
artefact and simply disagree. **Its natural home is a `--check` leg on
`export_twin_model_object` or a Check V section; it is recorded, not built, because building it
mid-step is a second change.**

## §9 WHAT IS **NOT** DONE
1. ⛔ **The `AU_Y_GAP → yhat_nm` SUBSTITUTION REMAINS.** This stage fixed the *distribution* in
   `var_yh`, exactly as STAGE B fixed it in the core. Retiring the substitution needs a genuine
   non-mining market VA series and is a `DATA:` question nobody has scoped. **Not claimed.**
   §4.1 records the 1.28× as a possible signature of it and marks that `[inferred]`.
2. ⛔ **The SEVEN-STATE pv chain in `consumption.m` still collapses the combo AND still drops
   agriculture** (`w_qn_c_sum = 0.9787`). It was left untouched **deliberately** so that the LIVE
   target weights `au_c_tw_*_live` are bit-unchanged and this step stays single-variable on the
   belief side — verified: `au_c_tw_yh_live` is `+0.0862165587522740` before and after. Its whole
   effect is on four live weights; a separate change with its own measurement.
3. ⛔ **`prices`' eqtags still omit `AU_S_GAP`, `AU_S_GAP_LAG`, `AU_PIBAR`** (driver §3.1). ⭑ **§2
   of this document is the measurement the driver asked for, and it says the change would buy
   NOTHING**: those three states have no reader in the core, so they would mint exactly zero in
   `prices` too. The ~6 pp the driver hoped for is **M4 work, not a one-line change.**
4. ⛔ **Check Y's `fiscal.m:36` hit** (driver §3.3) is untouched, still unadjudicated, still
   pre-existing.
5. ⛔ **Neither the TOTALGAP nor the INSIDE ratchet was re-pinned**, per the driver's §1.
6. ⛔ **`dwelling.mod`'s frozen-state routing (§7.4) is NAMED, NOT FIXED** — a `dwelling` change
   with its own measurement, and harder than `c`'s because production's live `ih_hat` reads
   `ln_Leff_cyc`, which the twin already uses as `AU_DWL_TARGET`'s driver.
7. ⛔ **The `eps_s/consumption_pct` inversion is NOT diagnosed** — only attributed to C1–C5 and
   bounded to seven candidate states (§7.5). Diagnosing it is M4's first act, not this stage's
   result, and no mechanism for it is claimed.

## §10 WHAT THIS DOCUMENT WITHDRAWS
1. **§7.1's causal claim** that the frozen-state routing was the mechanism of the
   `eps_s/consumption_pct` inversion — **refuted by C6b, which removed the routing and left the
   leg wrong-signed** (§7.1a). Corrected in `consumption.mod` as well as here.
2. **`DECISION_RULE_M3C.md` P2's arithmetic** (`AU_Y_GAP` ≈1.62 on C1–C5): measured **1.90**.
3. **`DECISION_RULE_M3C.md` P5's band** (`AU_Y_GAP` in [0.8, 1.25]): measured **1.28**.
4. **The M3C driver's §3.1 expectation** of *"~6 pp of `pQ_nm` for a one-line change"* by adding
   `AU_S_GAP`/`AU_S_GAP_LAG`/`AU_PIBAR` to `prices`' eqtags — §2 measures those states to have no
   reader in the core at all, so the change would buy nothing. **It is M4 work.**
