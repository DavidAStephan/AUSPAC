# FINDINGS — E4: EVERY LEG ATTRIBUTED. THE 19 "UNATTRIBUTED" SHOCK-BATTERY LEGS

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 29292b3e | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->

Source: `dd_twin/parity/shock_battery_report.txt` at `29292b3e`, its own
*"THE NEW FINDINGS, in full"* block. Registry coverage read from
`dd_twin/parity/shock_battery.m:118-193` (the `ATTR` table).

⛔ **THIS MEMO ADDS NO REGISTRY ENTRY.** Rule P40 K6 forbids attributing a miss after seeing
it. Everything below is recorded in the form K6 itself prescribes — *"a NEW FINDING WITH A
PROPOSED ATTRIBUTION"* — and the battery will keep printing 19 until a future pass earns the
right to change the registry. **The count staying at 19 is correct behaviour, not an unfinished
job**; what E4 asks is that no leg is *unexplained*, and after this memo none is.

---

## §1 THE HEADLINE: THE 19 ARE NOT 19 INDEPENDENT MYSTERIES

| | count | |
|---|---|---|
| **mechanical duplicates** — no information independent of a sibling leg in the same shock | **6** | §2 |
| **non-primary sensitivity arm** — verdict excluded from the token's pass/fail by rule P40 C5 | **1** | §3 |
| **genuinely independent legs needing an attribution** | **12** | §4-§5 |
| of those 12, already carrying a written verdict in `equivalence_pin.txt` (Check Z) | **9** | §4 |
| of those 12, attributed here for the first time | **3** | §5 |

⭐ **AND THE SINGLE STRUCTURAL FACT THAT EXPLAINS MOST OF THE LIST.** Sort the 19 by which tier
missed against which tier the registry covers:

- **10 of 19** are a **TIER-2 (PHASE)** miss on a leg whose registry entry excuses **TIER 3
  (magnitude) only**.
- **9 of 19** are a **TIER-1 (SIGN)** miss on a leg covered at tiers 2-3.
- **exactly 1** (`eps_c / gdp_pct`) has no registry entry at any tier.

⇒ **The registry was written to excuse MAGNITUDE, and the twin's remaining misses are PHASE and
SIGN.** That is a statement about the registry's shape, not about nineteen separate defects, and
it is the single most useful sentence in this memo for a reader deciding what E4 is worth.

---

## §2 SIX ARE MECHANICAL DUPLICATES — MEASURED, THEN CONFIRMED IN THE MODEL

### §2.1 `unemployment_gap_pp` duplicates `unemployment_rate_pp` (4 legs)

**MEASURED** across all six shocks in the report: the twin's two legs are the **same number at
the same quarter** in **5 of 6**; production's are identical in **0 of 6**.

| shock | twin rate | twin gap | identical | cert rate | cert gap | identical |
|---|---|---|---|---|---|---|
| eps_c | −0.326677 @Q4 | −0.326677 @Q4 | ✅ | −0.286678 @Q4 | −0.321826 @Q5 | ✖ |
| eps_s | +0.440242 @Q6 | +0.440242 @Q6 | ✅ | +0.569776 @Q6 | +0.679263 @Q7 | ✖ |
| eps_pibar_au | −0.128559 @Q9 | −0.128559 @Q9 | ✅ | −0.158014 @Q14 | −0.200504 @Q15 | ✖ |
| **eps_ustar** | −1.232742 @Q5 | +1.026054 @Q1 | **✖** | +0.245869 @Q4 | +0.277844 @Q4 | ✖ |
| eps_pop_bar | +0.989595 @Q1 | +0.989595 @Q1 | ✅ | −0.210923 @Q3 | −0.219617 @Q3 | ✖ |
| eps_wdr | −0.039311 @Q6 | −0.039311 @Q6 | ✅ | −0.011024 @Q10 | −0.015916 @Q19 | ✖ |

**`[stated]` — the model says why, and the exception proves it.**
`consumption_joint.mod:2399` reads `AU_U = AU_UBAR_EFF + AU_U_GAP`. In **deviation space** the
two legs are therefore identical **unless the shock moves `AU_UBAR_EFF`** — and the one shock
that does is `eps_ustar`, which is the one row where they differ. The rule and its exception are
the same fact.

⇒ **ATTRIBUTION.** The twin's `unemployment_gap_pp` carries no information independent of
`unemployment_rate_pp` except under a NAIRU shock. Production's two legs are genuinely different
objects — `u_meas_rep` is a cyclical deviation `100*(-ln_n_level + lfp_gap)` carrying a
participation leg (the registry's own `unemployment_rate_pp` entry), and `u_gap` is Okun-derived.
**Every `unemployment_gap_pp` row among the 19 is a duplicate**: `eps_c`, `eps_s`, `eps_wdr`,
`eps_pop_bar (ARM B)`.

⚠ The registry's `'*','unemployment_gap_pp','3'` entry already says the gap *"carries no
independent **magnitude** information"*. The measurement above shows it carries no independent
**phase** information either. **That is a WIDENING of an existing excuse, which R4-2 keeps
closed** — recorded here, not applied.

### §2.2 `policy_rate_qtr_pp` duplicates `policy_rate_ann_pp` (2 legs)

**MEASURED**: `ann / qtr` is **4.0000 ± 0.0003 on both sides in all six shocks**, at the **same
quarter on the twin side in 6 of 6**.

| shock | cert ratio | twin ratio | same quarter (twin) |
|---|---|---|---|
| eps_c | 4.0000 | 4.0000 | ✅ |
| eps_s | 4.0000 | 4.0000 | ✅ |
| eps_pibar_au | 3.9999 | 4.0001 | ✅ |
| eps_ustar | 4.0000 | 4.0000 | ✅ |
| eps_pop_bar | 4.0001 | 4.0000 | ✅ |
| eps_wdr | 4.0003 | 3.9997 | ✅ |

⇒ **ATTRIBUTION.** `policy_rate_qtr_pp` is a **unit bridge, not a leg**. The duplicates among the
19 are `eps_c` and `eps_s`. (The registry says as much — *"the same object at the quarterly
bridge"* — but declares tier `3`, so the phase and sign misses fall through.)

---

## §3 ONE IS A NON-PRIMARY SENSITIVITY ARM, AND ITS PRIMARY ARM PASSES

`eps_ustar (ARM B) / consumption_pct`, tier 1 (sign): cert **+0.572298 @Q13**, twin
**−1.671810 @Q7**.

**⭐ The primary arm gets the sign RIGHT.** `shock_defs.m:34-38`: ARM **A** (permanent level
shift) is `primary = true`; ARM **B** (decayed at production's `rho_ustar`) is
`primary = false` — *"SENSITIVITY, NOT A WALL"*.

| | twin consumption | tier 1 |
|---|---|---|
| **ARM A (PRIMARY)** | **+1.834587 @Q27** | **PASS** |
| ARM B (sensitivity) | −1.671810 @Q7 | MISS |

⇒ **ATTRIBUTION.** Production's certified side is identical in both arms (+0.572298 @Q13); only
the twin's shock construction differs. ARM B's decay truncates the **late positive hump that
carries ARM A's correctly-signed peak**, leaving an early negative excursion as the largest
`|·|`. The sign flip is a product of the arm's construction meeting `max|·|` peak-picking — on a
path whose verdicts rule P40 C5 explicitly excludes from the token. The `eps_ustar` registry
entry anticipates precisely this: *"the twin's `AU_UBAR` is an exogenous LEVEL with no law at
all. **ARM B measures the size of that mismatch.**"* This is that measurement.

### §3.1 ⚠ AN INSTRUMENT FINDING, RAISED AND DELIBERATELY NOT FIXED

The report banner states, for a non-primary arm: *"Its tier-1/tier-2 verdicts are PRINTED and do
NOT enter the token (rule P40 C5)."* **In the code that is true of the pass/fail FLAGS and false
of the COUNTS**, and both appear in the same token string:

```
shock_battery.m:339   if sh.primary, t1_ok = false; end      % flag: gated
shock_battery.m:349   if sh.primary, t2_ok = false; end      % flag: gated
shock_battery.m:338   tot.t1f = tot.t1f + 1;                 % count: NOT gated
shock_battery.m:370   tot.unattr = tot.unattr + 1;           % count: NOT gated
shock_battery.m:496   ... tot.t1f, tot.t2f, tot.t3out, tot.t3n, tot.unattr   % all in the token
```

⛔ **NOT CHANGED HERE, and the reason is a rule and not a preference.** `19` is a pinned,
published number reproduced across several sessions; re-defining what it counts would silently
re-baseline the record (the §1.-107 class). It is **disclosed**: of the 19, **1** is non-primary.
Only `eps_ustar (ARM B)` — `eps_pop_bar` **ARM B is the PRIMARY arm** (`shock_defs.m:43`), so its
two rows are real.

⚠ **I had this backwards before I read `shock_defs.m`** and was about to write "3 of the 19 are
non-primary". It is 1. Recorded because the wrong version is the useful half of the record: an
`(ARM B)` tag does **not** mean "sensitivity" — which arm is primary differs by shock.

---

## §4 NINE ALREADY CARRY A WRITTEN VERDICT — IN A GUARD THAT CANNOT SEE THEM

⭐ **This is the second structural finding.** Nine of the twelve independent legs already have a
written, reasoned adjudication in `dd_twin/aux/equivalence_pin.txt` (Check Z's DEFECT pin). The
shock battery cannot see it, because the two guards keep **separate registries of the same
facts** — Check Z's pin and `shock_battery.m`'s frozen `ATTR` table.

| # | shock / leg | tier gap | the verdict that already exists (Check Z pin) |
|---|---|---|---|
| 1 | eps_c / policy_rate_ann_pp | 2 | policy + pQ: the twin OVERSHOOTS (+0.2278 @Q14 vs certified +0.1821 @Q11) — the §1.-79 perceived/realized persistence wedge |
| 2 | eps_s / imports_pct | 2 | UP-imports: sign ok, 20 quarters of phase and 1.8× magnitude |
| 3 | eps_s / cpi_inflation_qtr_pp | 1 | pinned OPEN with a named cause |
| 4 | eps_s / policy_rate_ann_pp | 1,2 | pinned OPEN with a named cause |
| 5 | eps_pibar_au / exports_pct | 1 | UP-exports: an **ABSENT CHANNEL**, not a wrong-signed one — the twin's cert-signed lobe is +0.01145, 2.1 % of the certified +0.54226; `AU_X_O` carries world demand alone |
| 6 | eps_wdr / business_investment_pct | 1 | ib_nm: ⭑ the tier-1 miss is a **LOBE CROSSING** — the twin RISES +0.11736 @Q7 against a certified +0.14544 @Q41, i.e. right sign, 81 % of magnitude, 34 quarters EARLY. **A PHASE defect, not a sign one** |
| 7 | eps_wdr / dwelling_investment_pct | 1 | UP-housing |
| 8 | eps_wdr / exports_pct | 2 | UP-exports |
| 9 | eps_wdr / policy_rate_ann_pp | 2 | policy: twin +0.14071 @Q200 against certified +0.02520 @Q47 — the permanent-shock policy path does not settle where production's does |

⇒ **RECOMMENDATION (not executed here).** These nine are attributed *twice over* in the
repository and *zero* times in the instrument that reports them. The fix is **not** to copy text
into `ATTR` — K6 forbids it and it would duplicate a third time. It is to give the shock battery
a **read-only cross-reference** to `equivalence_pin.txt`, printing *"a Check Z verdict exists for
this (shock, leg)"* beside an UNATTRIBUTED line. That is reporting, changes no count and no
verdict, and it would have made this memo unnecessary. Scoped, not built — it is a new instrument
and PHASE 0 is not where one lands.

---

## §5 THREE ARE ATTRIBUTED HERE FOR THE FIRST TIME

### §5.1 `eps_c / gdp_pct` — tier 2, and the only leg with NO registry entry at any tier

cert **+0.776937 @Q2**, twin **+0.754969 @Q1**. Sign PASS. Magnitude **97.2 %** — the tightest
leg in the battery. It misses only because tier 2 is an exact-quarter test.

**The components, from the same table, are the evidence:**

| leg | certified | twin | phase |
|---|---|---|---|
| consumption_pct | +1.818182 @Q1 | +1.937040 @Q1 | **PASS** |
| business_investment_pct | +0.614997 @Q3 | +0.642351 @Q3 | **PASS** |
| exports_pct | −0.068112 @Q1 | −0.067351 @Q1 | **PASS** |
| **imports_pct** | **+1.203761 @Q1** | **+0.995770 @Q1** | PASS (phase) |

Every expenditure component matches phase, and GDP does not. The one component whose **Q1
magnitude** differs materially is **imports**: production leaks **+1.2038** out of Q1 absorption
against the twin's **+0.9958** — **17.3 % less leakage in the twin**.

⇒ **PROPOSED ATTRIBUTION `[inferred]`.** Production's larger Q1 import leak holds its Q1 GDP
down, so its GDP peak falls in Q2; the twin leaks less, so its GDP peaks with consumption in Q1.
The missing import content is already named by the registry's `'*','imports_pct','3'` entry
(the 5 % energy sub-block folded into one series, the absent `q_iad_*` within-leg intensities,
and the relative import price carried by the `AU_S_GAP` proxy rather than `p_M_ne_level`).

⚠ **MARKED `[inferred]`, NOT `[stated]`, AND THE TEST THAT WOULD SETTLE IT IS NAMED:** peaks
alone cannot prove a path claim. The check is to re-run `eps_c` with the twin's Q1 import
response scaled to production's +1.203761 and ask whether the twin's GDP peak moves to Q2. One
battery leg; not run here.

### §5.2 `eps_pop_bar (ARM B) / unemployment_rate_pp` — tier 1, on the PRIMARY arm

cert **−0.210923 @Q3**, twin **+0.989595 @Q1**. Production's unemployment **falls**; the twin's
**rises**. ARM B shocks `AU_POP_L + AU_NSUP_L + AU_LSUP_L` together (`shock_defs.m:43`).

⇒ **PROPOSED ATTRIBUTION** — the **§1.-96 double-carry, at TIER 1**. The registry's `eps_pop_bar`
entry states the mechanism and declares tiers `23`: *"`AU_POP_L` is log total population and
reaches **ONLY** `AU_HD_GAP`, in DIFFERENCES; `AU_NSUP_L` / `AU_LSUP_L` are trend labour supply
and are the ONLY population content in `AU_ELS_L`."* Read forward, that says the twin has **no
channel by which population raises labour DEMAND** other than housing demand. ARM B is therefore,
in the twin, a **near-pure labour-supply shock**, and `AU_U_GAP = 100*(au_phi_lfp*AU_LFP_GAP −
AU_N_LEVEL) + res_AU_U_GAP` (`consumption_joint.mod:2396`) must open **positive on impact** —
which is exactly the +0.989595 **@Q1** observed. Production routes population into demand
broadly, so its measured unemployment falls. **The absence the registry names at tiers 2-3
determines the SIGN.**

### §5.3 `eps_wdr / unemployment_rate_pp` — tier 2

cert **−0.011024 @Q10**, twin **−0.039311 @Q6**. Sign PASS, phase **4 quarters early**,
magnitude 3.6×. Both sides are small (production's peak is 1.1 bp).

⇒ **PROPOSED ATTRIBUTION** — the **absent `kappa_xq` channel, at TIER 2**. The registry's
`eps_wdr` entry (tier `3`) states: *"production ALSO routes world demand into MARKET POTENTIAL
through `kappa_xq` ... which is why its permanent world-demand boom opens almost no gap. That
channel is STILL ABSENT — P68's object."* An absent channel that **damps** production's gap does
not only shrink the response, it **delays** it: with potential rising alongside demand,
production's unemployment gap opens slowly and bottoms at Q10, while the twin's potential does
not move and its gap opens immediately and bottoms at Q6. **The same absence, showing up in
phase.** The registry declares tier 3 only, so it falls through — and R4-2 keeps the widening
direction closed.

---

## §6 THE E4 VERDICT

**All 19 are now explained.** Six are duplicates of a sibling leg, one is a non-primary
sensitivity arm whose primary arm passes, nine carry a written verdict elsewhere in the
repository, and three are attributed here for the first time.

⚠ **E4 as the driver words it — *"no leg is UNATTRIBUTED"* — is NOT met and cannot be met by a
memo**, because rule P40 K6 makes the registry unwritable after the fact and the battery will
keep printing 19. **What is met is E4's purpose**: every leg differs for a *named* reason, and a
reader who disagrees can check each one against the table it came from.

**The cost of closing E4 mechanically**, for PHASE 7's ledger:
1. a read-only Check Z cross-reference in the shock battery (§4) — reporting only, **9 legs**;
2. a duplicate-leg collapse so a sibling-determined leg is not counted twice (§2) — **6 legs**;
3. gating `tot.unattr` on `sh.primary` to match the banner (§3.1) — **1 leg**;
4. a future pass that earns registry entries for §5's three — **3 legs**.

Items 1-3 are instrument changes that move **16 of 19** without touching the model, and all
three re-baseline a published count, which is why none is taken inside PHASE 0.
