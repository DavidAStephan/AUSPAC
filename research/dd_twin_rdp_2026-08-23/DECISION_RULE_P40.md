# DECISION RULE P40 — STAGE 1: the six IRF comparisons and the one null-port verdict

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: e74c964f62c3 | repo-head: 2a1429b3 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**PRE-REGISTERED BEFORE ANY EDIT OR RUN**, per driver `NEXT_SESSION_dd_twin_RDP.md` §5 step 2.
Successor to `DECISION_RULE_P39`. **This file is not edited after its run** (§4 non-negotiable 6);
anything it gets wrong is recorded in **P41**.

Scope: driver §3 **STAGE 1** only — the six certified shocks the §2 table marks ⬜ COMPARE, plus the
`eps_ibar_us` **NULL-PORT VERDICT**. Stage 2 (the Check P analogue) and Stage 3 (the paper) are
separate rules.

---

## §0 THE BASELINE, VERIFIED BEFORE THIS RULE WAS WRITTEN

Eleven battery tokens read from their live reports and **all eleven match** §6's list.
Six guards: `CHECK T: PASS` · `Check U PASS` · `CHECK V: PASS` · `Check W PASS` ·
`CHECK X: 2 OPEN/FAIL (S1:AU_PIW_GAP, S3:AU_PIW_GAP — by design)` · `CHECK Y: PASS`.
Check W's S2 compared all eleven frozen reports with their live counterparts and found **no drift**,
so the seal is intact and the tokens are current, not merely present. **No S-1.**

**THE CERTIFIED ANCHOR IS VERIFIED, NOT ASSUMED** (driver §2): `git hash-object dynare/au_pac.mod`
= `81152876c356c591092d579de017fe671ace2b20`, equal to the archived reference vintage. The CSVs are
therefore that vintage's output and **production is not re-run** (§4 non-negotiable 4).

## §1 WHAT THIS PASS BUILDS

One new parity artefact, `dd_twin/parity/shock_battery.m` (+ `run_shock_battery.m`), writing
`dd_twin/parity/shock_battery_report.txt`. It is a **new report, not an edit to a frozen one** —
none of the eleven sealed reports is written by it, so **the seal is not touched and no battery
token moves.** If any sealed report changes, that is **S-1** and this pass stops.

It compares the twin against the certified regime-0 CSVs for six shocks, and records the
`eps_ibar_us` null-port verdict in the same report.

## §2 THE RULES OF CONSTRUCTION, FIXED HERE

1. **BOTH certified artefacts are read and cross-checked** where both carry the quantity
   (driver §2). The CSVs are the primary (they carry full 200q paths); `CURRENT_IRF_PINS.txt` is
   the cross-check where a matching line exists. **A disagreement is a finding, not a choice of
   source.** ⚠ Only `eps_g` / `eps_wdr` / `eps_ustar`-class lines exist in the pin file for these
   shocks; where no pin line exists the cross-check is reported as a **visible registry gap**, never
   silently skipped.
2. **The normalisation is DERIVED from `shock_index.csv`, never typed**, and it reproduces
   `make_shock_csvs.m`'s own `base` definition per shock, restated in the twin's objects:

   | shock | certified `normalised_to` | target | twin base (DERIVED) |
   |---|---|---|---|
   | `eps_c` | `c_gdp_pk` = peak over Q1:40 of `100*ln_C*w_c` | 1.00 | peak over Q1:40 of `100*dlog(AU_HH_COR)*share_c`, `share_c` = `AU_HH_COR/AU_YER` **at the launch quarter** |
   | `eps_s` | `rer_q1` | −10.00 | `dAU_S_GAP(1)` |
   | `eps_pibar_au` | `pibar_q1` | 0.25 | `dAU_PIBAR(1)` |
   | `eps_ustar` | `ustar_q1` | −1.00 | `dAU_UBAR(1)` |
   | `eps_pop_bar` | `pop_lr` = `ln_Leff_cyc` @Q399 | 0.01 | `dAU_ELS_L` at the terminal quarter |
   | `eps_wdr` | `wdr_lr` = `ln_wdr_dd` @Q399 | 0.01 | `dAU_WDR_L` at the terminal quarter |

   ⚠ `share_c` at the LAUNCH quarter is the twin's analogue of production's steady-state `w_c`,
   because **the twin has no steady state** (§1.-72). It is `govt_shock.m`'s own choice for `w_gc`,
   reused rather than reinvented, and disclosed at the site.
   ⚠ The twin is NONLINEAR, so scaling an impulse does not scale the response. Every shock is run
   **twice**: once at a trial size to measure `base`, once at `target/base`. The **ACHIEVED**
   normalisation is recomputed after the second run and **printed**; a residual normalisation error
   above 1 % is reported as a leg of its own.
3. **THE THREE TIERS, §1.-120's, UNCHANGED.** TIER 1 STRUCTURAL (sign) **BLOCKS**; TIER 2 PHASE
   (peak quarter) **BLOCKS**; TIER 3 MAGNITUDE is a **printed comparator with no flag**, against the
   RETAINED `1e-2` reference band. **No fourth tier is invented and the demotion is not
   re-litigated.**
4. **THE HORIZON IS 200 QUARTERS**, matching the certified CSVs exactly so quarter *k* means the
   same thing on both sides. ⚠ This is longer than any existing parity exercise (T = 60) and
   longer than the §1.-77 baseline-share validity note (~Q137). It is legitimate **only** because
   every leg here is a DIFFERENCE of two simulations from the same baseline. **A K-clause below
   kills the horizon if that turns out to matter.**

## §3 THE FIVE LEG-LEVEL CONVENTIONS, EACH WITH ITS REASON

These are the judgement calls. Each is stated **before** the run so it cannot be chosen to make a
result look better.

* **C1 — NULL LEGS.** Two certified columns have **no twin counterpart at all**:
  `govt_investment_pct` (the twin's fiscal block carries `AU_G` only, no public investment) and
  `gdp_deflator_inflation_qtr_pp` (the twin's price host is the **CPI**; the manual panel carries no
  VA deflator — parity 1's standing disclosure). They are **NAMED AND PRINTED AS NULL**, never
  silently dropped. 13 comparable legs remain per shock.
* **C2 — PHASE IS UNAVAILABLE ON A MONOTONE PERMANENT RESPONSE.** ⛔ **A peak-quarter test on a
  response still rising at the horizon measures the HORIZON, not the model.** Criterion, fixed here:
  a leg whose **certified** peak quarter falls in the last 5 % of the certified horizon
  (`q >= 191` of 200) is **PHASE-UNAVAILABLE** — reported as a visible gap, **neither a pass nor a
  fail**, and counted in its own tally. This fires on `eps_pop_bar` (gdp, consumption, govt cons,
  exports, imports) and `eps_wdr` (gdp, consumption, govt cons, imports) and **nowhere else** —
  derived from the certified side alone, so the twin cannot move a leg into or out of it.
  ⭑ For those legs the **long-run LEVEL** is compared instead (TIER 3, comparator), which is what a
  permanent shock is actually about.
* **C3 — CERT-NEGLIGIBLE LEGS.** A TIER-1 sign test is only decidable if the certified model says
  something. Criterion: `|certified peak| < 0.01` in the column's own units (one hundredth of a
  percent, or one basis point of a rate) ⇒ the leg is **CERT-NEGLIGIBLE**: both numbers printed,
  **no sign flag computed**, counted in its own tally. Applied to the **CERTIFIED** side only, so it
  cannot be gamed by the twin. ⚠ **AND ITS FAILURE MODE IS GUARDED**: a CERT-NEGLIGIBLE leg on
  which the **twin** peaks above `0.05` is **ESCALATED to a NAMED FINDING** and printed as such —
  "production says nothing happens and the twin says something does" is exactly the result a
  threshold must not hide.
* **C4 — THE UNEMPLOYMENT PAIR, AND ITS ONE SHOCK-SPECIFIC BREAK.** `unemployment_gap_pp`
  (100*`u_gap`) maps to the twin's `AU_U_GAP` (pp) — parity 1's own mapping. `unemployment_rate_pp`
  is production's `u_meas_rep` = `100*(-ln_n_level + lfp_gap)`, a **CYCLICAL deviation that does NOT
  carry the NAIRU level** (`au_pac.mod:2739`), and it carries a **participation leg the twin has
  no counterpart for**. The twin's `AU_U = AU_UBAR + AU_U_GAP` is a **LEVEL**. For five of the six
  shocks `AU_UBAR` does not move, so `dAU_U == dAU_U_GAP` exactly and the mapping is sound with the
  participation absence disclosed. ⛔ **On `eps_ustar` it breaks**: the certified column excludes the
  −1pp NAIRU shift and the twin's includes it. That leg is declared **OBJECT-MISMATCH /
  UNAVAILABLE for `eps_ustar` only**, printed as a visible gap. Derived from the two definitions,
  fixed before the run.
* **C5 — `eps_pop_bar` AND `eps_ustar` EACH GET TWO ARMS, AND THE PRIMARY IS NAMED IN ADVANCE.**
  - `eps_pop_bar`: **ARM A** is the driver §2 table's named counterpart, `AU_POP_L` alone.
    **ARM B** is the full population perturbation `AU_POP_L` + `AU_NSUP_L` + `AU_LSUP_L`, which is
    what production's `ln_Leff_cyc` normalisation actually measures. **ARM B IS THE PRIMARY**,
    because the certified `pop_lr` base is defined on effective labour and `AU_POP_L` does not enter
    `AU_ELS_L` at all (`consumption_joint.mod:837`). Arm A is run and reported as the measured cost
    of §1.-96's **disclosed double-carry**.
  - `eps_ustar`: **ARM A** is a PERMANENT −1pp level shift in `AU_UBAR` — the twin's own convention
    for an exogenous level, and the only one available without importing a production parameter.
    **ARM A IS THE PRIMARY.** **ARM B** decays the shift at production's `rho_ustar = 0.97`
    (`au_pac.mod:1220`), read from the compiled production model, as the measured size of the
    **convention mismatch** — production's NAIRU shock is AR(0.97) and **stationary**, the twin's
    exogenous level has no law at all. Arm B is a SENSITIVITY and **is not a wall**.
* **C6 — EVERY LEG CARRIES AN ATTRIBUTION OR IS PRINTED AS UNATTRIBUTED.** Driver criterion 1 is
  *"a measured attribution for every leg"*. An explicit **ATTRIBUTION REGISTRY** names, per shock,
  the twin absences that can account for a miss (Check P's registry doctrine). A leg that misses
  TIER 1 or TIER 2 and matches **no** registry entry is printed as
  **`UNATTRIBUTED — NEW FINDING`** and counted. ⭑ **That count is the pass's headline number**:
  the driver says a miss that traces to a named absence is attributed and *"a miss that does not is
  a new finding and matters more"*.

## §4 THE PREDICTIONS

Scored verbatim after the run. **Refuted predictions are recorded, never edited.**

| # | prediction | band |
|---|---|---|
| **P-A** | `eps_c`: TIER 1 sign passes on gdp, consumption, imports, unemployment_gap. The twin's demand identity carries it. | 4 of 4 |
| **P-B** | `eps_c`: the twin's **govt_consumption** leg misses sign. Certified is **−0.0133 @Q59** (crowding out via the policy rule); the twin's `AU_G_O = ... + au_g_share*log(AU_YER(-1))` makes G *rise* with GDP mechanically. | sign miss |
| **P-C** | `eps_pop_bar` ARM A (`AU_POP_L` alone): the certified normalisation is **UNDEFINED** — `dAU_ELS_L` at the terminal quarter is **exactly 0** — because `AU_POP_L` reaches `AU_ELS_L` through no path. Reported as a base below the `1e-12` floor, `make_shock_csvs.m`'s own criterion. | exactly 0 |
| **P-D** | `eps_pop_bar` ARM A additionally delivers only a **transitory** dwelling response, because `AU_HD_GAP` reads `diff(AU_POP_L - log(AU_KH))` — a **GROWTH rate** — so a permanent LEVEL shift is a one-quarter impulse decaying at `au_rho_hd`. | \|Q200\| < 5 % of peak |
| **P-E** | `eps_wdr`: TIER 1 sign passes on exports. It is the twin's only `AU_WDR_L` channel (`AU_X_O`, at `au_x_wdr`) and the sign is imposed by the target. | pass |
| **P-F** ⭑ | **OPEN — I DO NOT KNOW THE ANSWER AND I AM SAYING SO.** `eps_ustar` ARM A: the sign of the twin's **GDP** peak. A NAIRU cut raises `AU_ELS_L` → potential output → `AU_Y_GAP` falls, *and* raises the three investment targets and the employment target through the same state. Demand up, gap down: the two run opposite and I cannot sign the net from reading the equations. §1.-77 measured a GDP **sign flip** on this shock in an earlier twin vintage and the driver flags it as *"most likely to produce a result that looks like a bug and is not"*. **No band is offered.** Whatever it is, it is reported and attributed, not fixed (driver §6: *"Report what you see; do not fix D1 here."*). |
| **P-G** ⭑ | **OPEN, second one.** The count of `UNATTRIBUTED — NEW FINDING` legs across all six shocks. I predict **between 2 and 12** of ~78, and I hold that band loosely — it is the number I most want measured and least able to derive. |

⭑ **P-F and P-G are the two withheld/open ones**, named as §5 step 2 requires. The last chain's most
productive passes were the ones where a withheld prediction did the work.

## §5 THE KILL CLAUSES

Any K firing **stops the pass at that point**, and the result is recorded before anything is retried.

* **K1** — any of the **eleven battery tokens** moves, or **Check W** reports drift. That is **S-1**:
  this pass writes a NEW report and touches no sealed one, so a moved token means I changed
  something I did not intend to. **Revert, record, stop.**
* **K2** — the twin's 200-quarter no-shock baseline **fails to solve**, or a shocked path diverges.
  Then §2(4)'s horizon is wrong: fall back to the **largest T** at which both solve, **report the
  reduction and every leg it makes unavailable**, and do **not** quietly compare Q60 against a
  certified Q200 peak.
* **K3** — a normalisation cannot be achieved to within **1 %** after the two-pass rescale (twin
  nonlinearity). Report the achieved size **beside every leg of that shock** and mark the shock's
  TIER 3 comparators **NOT LIKE-FOR-LIKE**. TIER 1 and TIER 2 survive (sign and phase are
  scale-invariant for a monotone rescale).
* **K4** — a certified cross-check between the CSV and the pin file **disagrees**. Driver §2:
  *"two independently generated certified artefacts must agree; if they ever stop, that is itself a
  finding."* Stop and record it as the pass's result.
* **K5** — I find myself wanting to **edit `dd_twin/parity/twin_baseline.m`**, any block, or any
  shipped `.mod`. That is a **model change** wearing a measurement's clothes (driver §0's warning).
  **Stop.** A comparison is read-only with respect to the twin.
* **K6** — the ATTRIBUTION REGISTRY grows an entry **after** seeing a miss it would excuse. ⛔ The
  registry is written from the **named, already-measured** absences (`yh_ratio_hat`, `ih`'s
  house-price legs, `n_nm`'s population leg, exports' `w_x_res`/`w_x_ag`, D1, D2, D3, `AU_PIW_GAP`,
  the double-carried population, the participation gap, the absent world rate) **before the first
  run**. Adding one afterwards to convert a NEW FINDING into an attributed miss is the
  laundering §1.-125 refused, and it is forbidden here for the same reason. A genuinely new
  attribution is recorded as a **NEW FINDING with a proposed attribution**, which is a different
  and honest thing.
* **K7** — the same stage fails **twice with different approaches**. That is **S-4** and needs a
  ruling, not a third try.

## §6 WHAT "DONE" MEANS FOR THIS RULE

All of:
1. Six shocks compared, each leg carrying TIER 1 / TIER 2 / TIER 3 and an attribution **or** a
   printed `UNATTRIBUTED — NEW FINDING`.
2. `eps_ibar_us` carries a written **null-port verdict** naming what the twin does not have, whether
   the question survives, and a **falsifier** — the §1.-100 / §1.-127 form.
3. The eleven tokens and six guards **unchanged**, re-verified after the run.
4. Every prediction in §4 **scored verbatim**, refutations included.
5. Nothing committed. Production untouched. No wall widened.
