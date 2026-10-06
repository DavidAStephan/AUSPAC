# FINDINGS — PHASE C STEP 2: BUILT, MEASURED, **REVERTED ON KILL CLAUSE 3**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin at C2B (the reverted state): endo 345 (aux 66) | exo 118 | param 703 | mod_sha1 1795e0ac365c -->
<!-- twin restored: endo 345 (aux 67) | exo 119 | param 701 | mod_sha1 8e8a1d545158 -->

**Prereg:** `PREREG_PHASE_C2_PI_M_FLIP.md` + `ADDENDUM_PHASE_C2_REORDERING.md`.
**Batteries:** `C2R` (restore of C2A, green) → **`C2B`** (this stage) → `C2BR` (restore).

---

## §1 THE HEADLINE

**The §3.3 reordering WORKED. The stage was then killed by three sign flips, on its own
pre-registered clause.**

| | |
|---|---|
| ✅ `PILOT GATE` | **ALL PASS** — WALL 1 worst **6.708e-09** on `AU_PI_GAP` (C2A: **2.941e-01**) |
| ✅ dimension triple | `endo 345 \| exo 118 \| param 703` — **prediction C2-P1 exact** |
| ✅ legs moved | **115 of 136** — C2-P3 confirmed; the cherrypick landed (RULE 15 held) |
| ✅ BGP walls / PF | all **unchanged**: `pf_phase0`, `pf_phase2`, `pf_monetary_irf` TIER-1, `pf_e2_e3` ALL WALLS |
| ⛔ **kill clause 3** | **3 legs SIGN-FLIP AWAY from certificate** ⇒ **REVERT** |
| ⛔ **kill clause 2** | Check **Z** 28 → **32**, with **5 UNPINNED DEFECTs** ⇒ **REVERT** |

⭐ **THE ORDERING DIAGNOSIS FROM §3.2/§3.3 WAS CORRECT AND IS NOW PROVEN.** C2A put the history
in `imports.m` (PILOT step 7e) and broke the replication identity at **2.941e-01**. Moving *only
the history* into `prices.m`, upstream of `AU_P_M_L` / the `AU_PI_IB` recursion / the
`res_AU_PQ_C` fit, put WALL 1 back at **6.708e-09** — solver-tolerance-sized. **The blocker the
driver diagnosed on paper was real, and the specified fix closed it.** `[stated]`

---

## §2 ⛔⛔⛔ THE KILL — AND WHY "NET POSITIVE" IS NOT A DEFENCE

Six legs flipped sign. **Three toward certificate, three away.**

| shock / leg | cert | before | after | \|err\| before → after | |
|---|---|---|---|---|---|
| `eps_pibar_au/policy_rate_ann_pp` | +0.1505 | −0.0552 | **+0.0731** | 0.2057 → **0.0773** | ✅ toward |
| `eps_pibar_au/policy_rate_qtr_pp` | +0.0376 | −0.0138 | **+0.0183** | 0.0514 → **0.0193** | ✅ toward |
| `eps_tot_perm/dwelling_investment_pct` | −0.4769 | +0.0681 | **−0.0688** | 0.5450 → **0.4081** | ✅ toward |
| `eps_pibar_au/real_exchange_rate_pct` | +0.9186 | +0.0082 | **−0.0102** | 0.9104 → 0.9288 | ⛔ **away** |
| `eps_tot_perm/cpi_inflation_qtr_pp` | +0.1965 | +0.0084 | **−0.0492** | 0.1882 → 0.2457 | ⛔ **away** |
| `eps_wdr/dwelling_investment_pct` | −0.0169 | −0.0186 | **+0.0180** | 0.0017 → 0.0349 | ⛔ **away** |

**Across all 136 legs: 60 moved CLOSER to cert, 55 moved FURTHER, 21 unchanged.** `[stated]`

⛔⛔ **THAT NEAR-BALANCE IS EXACTLY THE TEMPTATION THE CLAUSE EXISTS TO REFUSE.** A "net 60-55
improvement, ship it" reading is available, and taking it would be **adjudicating past a clause
written before the data** — §6's forbidden move, and the one §1.-263 was reverted to honour. The
clause says **any** leg flipping **away**, not a net count. **Three did. REVERTED.**

⚠ **AND MAGNITUDE DOES NOT RESCUE IT EITHER.** On `eps_tot_perm/cpi_inflation_qtr_pp` the twin
moved from **4.3 %** of certified to **25 %** of certified — *larger*, and in that narrow sense
"closer in size". **The sign is wrong, and §1.-263's caveat cuts both ways: do not call the new
state better on magnitude when the sign is what the clause tests.** `[stated]`

---

## §3 ⭐⭐⭐ THE FINDING WORTH MORE THAN THE CODE — `eps_tot_perm/cpi_inflation_qtr_pp` IS THE **SAME LEG THAT KILLED PHASE C0**, AND IT FAILS THE SAME WAY

§1.-263 reverted the price PAC's `theta_rer` leg because it sign-flipped
`eps_tot_perm/cpi_inflation_qtr_pp` **away from cert** (+0.0084 → −0.0096). Its diagnosis:
*"production's RER term sits beside an import-price channel (`pi_c`/`pi_m_ne`) and a `piQ` EC that
the twin lacks, so it enters with **no counterweight**."* Driver §4 concluded that STEP 1 + STEP 2
**supply that counterweight**, and named this leg as STEP 3's acceptance test.

⛔ **MEASURED: THE IMPORT-PRICE CHANNEL ALONE FLIPS THE SAME LEG THE SAME WAY.**

| stage | this leg, before → after | cert |
|---|---|---|
| §1.-263 `theta_rer` alone (C0A) | +0.0084 → **−0.0096** | +0.1965 |
| §1.-265/this stage, `pi_m` composite alone (C2B) | +0.0084 → **−0.0492** | +0.1965 |

⭐⭐ **⇒ THE COUNTERWEIGHT ARGUMENT IS SYMMETRIC, AND THAT REFRAMES THE LADDER.** It is not that
`theta_rer` lacked the import channel; **each of the two channels, landing alone, drives the twin's
ToT→CPI response negative.** Production carries **both**, plus the `piQ` EC the twin still lacks.
⇒ **STEP 2 and STEP 3 are not a sequence — they are candidates for ONE stage**, and the driver's
"land `theta_rer` INSIDE PHASE C, after STEP 2" is the right instinct with the wrong granularity.
`[inferred]` — the joint landing has **not** been measured, and this finding does **not** predict
it will pass. It says only that neither half passes alone, which is now measured **twice**.

⚠ **DO NOT READ THIS AS "THE TWIN'S ToT→CPI IS NEARLY RIGHT".** Both before and after are ~4 % and
~25 % of certified. The response is an order of magnitude too small in every state measured so far;
the sign is what moved. §1.-263 said the same and it is still true.

---

## §4 ⭐⭐ THE STANDING REGRESSION MOVED — REPORTED, **NOT CLAIMED**

`eps_pibar_au/policy_rate_ann_pp` is the standing **SIGN MISS** (cert **+0.1505 @Q25**, twin
**−0.0552 @Q38**, tiers 123). Prereg **C2-P7** recorded it as *"a measurement to report, not a
success criterion"*, precisely because the driver's §1.1 attributes it to the CPI/`AU_PI_M` chain
while the leg's **own** blocker text attributes it to *"the worse Taylor input
`unemployment_gap_pp` → employment"* — **different causes, neither measured.**

**Measured here: −0.0552 @Q38 → +0.0731 @Q19. The sign miss is GONE and the error falls 0.2057 →
0.0773.** `[stated]`

⛔ **AND IT IS STILL NOT A CLAIM.** This stage changed the `AU_PI_M` chain **and** re-minted the
price host's `h` (§5), so the two candidate causes are **still not separated**. Reporting this as
"STEP 2 fixed the regression" would be exactly the reasoning-from-the-driver's-summary error that
§1.-264(1) records. ⭐ What it *does* establish: **the CPI/`AU_PI_M` chain is sufficient to move
this leg**, which the earlier attribution debate had never tested. That is a real narrowing.

---

## §5 ⭐⭐ THE PILOT ORDERING SPLITS `AU_PI_M` ACROSS FIVE COMPANIONS — PRE-REGISTERED (§A9), CONFIRMED STRUCTURALLY

Pre-registered **before** the battery as C2-P11/C2-P12. `AU_PI_M` is a member of five belief
companions; four (`esat_c` step 3, `esat_binv` 6, `esat_ih` 7a, `esat_n` 7b) are minted **before**
`prices` at 7c, and one (`esat_pq`, re-minted at `prices.m:1270`) **after**. ⇒ after STEP 2 the twin
carries **two different `AU_PI_M` histories across its own companions**.

⛔ **§8.2's class in a new guise: all five companions *contain* `AU_PI_M`; they no longer contain
the SAME `AU_PI_M`. Nothing in the guard fleet compares one companion's input against another's.**

⚠ **This is a property of the pilot's block order, not of the equation**, and it cannot be fixed
inside this stage: the composite needs PHASE B and STEP 1, both of which need `prices` at 7c, so it
cannot exist at step 3. **It is a named blocker for any future joint STEP 2+3 landing** and should
be scoped before that attempt, not after. `[stated]` for the ordering; `[inferred]` for whether it
contributed to the three away-flips — **not separated, and I am not claiming it did.**

---

## §6 ⛔ CORRECTION — THE PREREG'S STATED MECHANISM FOR "MANY LEGS MOVE" WAS WRONG

Parent prereg §2 predicted many legs move *"because the `h_pac_*` vectors WILL change"*. **Four of
the five h-vectors cannot change** — their companions are minted before the composite exists (§5).
The prediction was right (**115 of 136**); **its stated mechanism was not.** The movement comes from
the **live joint-model channel** — `AU_PI_M` endogenous, `prices.mod:860`'s 21.62 % CPI import leg
live, `AU_P_M_L`/`AU_PI_IB` rebuilt — plus **one** re-minted h-vector. ⭐ Caught by tracing the
pilot **before** the battery (§A9), not after — which is the only reason "115 legs moved" is
attributable at all. **§6's rule paid: ask what else would produce this number.**

## §7 ⛔ CORRECTION — CONTROL C2-C3 WAS A CHERRY-PICKED WINDOW, WITHDRAWN BEFORE THE BATTERY

Parent §2 and driver §3.0(4) assert *"the composite's tail mean is **+0.6456** against
`pi_ss_au = 0.625`"*, and C2-C3 made it pass/fail. **The battery's own C2-C4 line reproduces the
window table and confirms the withdrawal:** tail means (8/20/40q) = **+0.8877 / +0.6456 / +0.2760**.
**+0.6456 exists at w=20 and nowhere near it elsewhere.** Replaced pre-battery by **C2-C3′**, an
exact structural test (each leg's weights sum to 1 ⇒ rest point *is* `pi_ss_au`; `w_m_ne + w_m_e =
1` verified `[1]`). ⇒ **the `consumption.mod:625` objection is answered STRUCTURALLY, which is a
stronger answer than the sample mean was** — but the `pv_yh` leg itself remains unmeasured and
unclaimed.

## §8 WHAT SURVIVES, AND WHAT THE NEXT ATTEMPT MUST NOT REDO

**SETTLED — do not re-derive:**
1. ⭐ **The §3.3 reordering is CORRECT and PROVEN** (WALL 1 6.708e-09). Any future STEP 2 builds
   the history in `prices.m` upstream of its consumers. The diff is recoverable from this battery.
2. ⭐ **The launch index shifts `i0c = 1 → i0p = 2`** (1-based) and `AU_P_IB_L` **must** be seeded
   **ECM-zero-at-launch**, not launch-zero. Controls C2-C8/A-C2 both passed on it.
3. ⭐ `res_AU_PQ_C`'s NaN footprint is **unchanged** by the flip (indices 1 and 133) — retired risk.
4. ⭐ The equation belongs in **`imports.mod`** (`belief_core_eqns.inc` collision; `AU_PIBAR` precedent).
5. ⭐ **`w_m_ne + w_m_e = 1`**, each leg's rest point is `pi_ss_au` structurally.

**OPEN — the next attempt's actual problem:**
6. ⛔ **STEP 2 alone and STEP 3 (`theta_rer`) alone BOTH flip `eps_tot_perm/cpi_inflation_qtr_pp`
   away from cert.** Scope them as **one** stage, and expect the `piQ` EC to be part of the answer.
7. ⛔ The five-companion `AU_PI_M` split (§5) is a **named blocker** for that joint stage.
8. ⚠ `eps_pibar_au/real_exchange_rate_pct` (cert **+0.9186**, twin ~**±0.01**) is ~1 % of certified
   in **both** states — a near-zero number whose sign flipped. It trips the clause and it should,
   **but do not treat restoring its sign as evidence of anything.**

---

# ADDENDUM (same day, post-commit `83cc8df3`) — ⛔⛔ **§5's BLOCKER IS REFUTED BY MEASUREMENT. I OVERSTATED IT.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 83cc8df3 | flags: REGIME=0 COMFX=0 OPS=0 -->

§5 above, driver §3.2 and register §1.-266(7) all record a **new named blocker**: that a live
`AU_PI_M` leaves the twin carrying *"two different `AU_PI_M` histories across its own companions"*,
because four belief companions are minted before `prices` at 7c and `esat_pq` after it.
**Scoped properly, that is wrong, and the error is mine.** `[stated]`

## A1 THE REFUTATION — THE h-VECTORS ARE DATA-INDEPENDENT

| evidence | source |
|---|---|
| `design2_mint.m` contains **zero** references to `dbase` or `load(` | `grep` over the file |
| it *"mints the per-component h-vectors on the **REAL PRODUCTION companion**"* and reconciles to `au_pac.mod`'s frozen literals | `design2_mint.m:5-8` |
| its **Wall B** asserts the minted vector reproduces the frozen `ll` vector as *"a BIJECTION at bit level"*, and the mint files show `|d| ~ 1e-17..1e-19` | `design2_mint.m:16`, `*_design2_mint.txt` |
| the mint runs at PILOT **step 2/2b**; `AU_PI_M` is not in `build_dbase.m` and is created only at **step 3** (`consumption.m:243` → `belief_core_dbase.m:112`) | `run_pilot.m`, `grep` |
| `AU_PI_M`'s **row** in every companion is the belief core's **ported** AR(1) stand-in (`rho_pm`, `b_pm_s_belief`), not an estimate | `belief_core_dbase.m:113`, `belief_core_eqns.inc:149` |
| the host's h is re-minted **at the PORTED speeds**, explicitly | `prices.m:1126-1133` |

⇒ **The h-vector is a function of PORTED PARAMETERS, not of the `AU_PI_M` history.** It could not
reproduce production's frozen literals to 1e-19 if twin data entered it, and it cannot read a
series that does not yet exist when it runs. **The flip changes no expectation vector.**

## A2 WHAT WAS ACTUALLY TRUE, AND IT IS BENIGN AND PRE-EXISTING

There **is** one `dbase.AU_PI_M` and `prices.m` overwrites it mid-pilot — but **no block running
before 7c reads it numerically.** (`grep dbase.AU_PI_M` across all blocks: `belief_core_dbase.m`
**writes** it, `prices.m` reads it, `consumption.m:974` is a comment.) The residual true statement
is only that **the twin's belief companion carries a ported AR(1) stand-in for `AU_PI_M` while the
joint model carries the live equation** — which is **exactly the `AU_PIBAR` dual-role pattern the
twin already uses deliberately** (`belief_core_eqns.inc:133` + `policy.mod:142`), is **unchanged by
STEP 2**, and is *not* a blocker. ⭐ My §5 hypothesis that `AU_PIBAR` "plausibly already has this
shape", filed `[inferred]`, was the right instinct — **the measurement promotes it and dissolves
the blocker rather than confirming one.**

## A3 ⭐ AND EVEN IF IT HAD MATTERED, IT WAS SMALL — MEASURED WITHIN ONE UNIT CLASS

Because a loading ratio is **not** a variance contribution (Check J's stated limit, `CLAUDE.md`),
this is `|loading| × sd(state)`, and **only against PERCENT-class rivals** — comparing against
`yhat_nm`/`u_gap` would be the 100× category error the conventions forbid:

| companion | step | `pi_m` contribution | largest pct-class rival | `pi_m` share |
|---|---|---|---|---|
| `esat_c` | 3 | 2.494e-05 | `i_gap` 9.171e-04 | **1.90 %** |
| `esat_binv` | 6 | 7.617e-06 | `i_gap` 3.448e-03 | **0.21 %** |
| `esat_ih` | 7a | 2.833e-05 | `i_gap` 1.324e-03 | **1.54 %** |
| `esat_n` | 7b | 1.987e-06 | `pi_au_gap` 1.845e-04 | **0.63 %** |
| `esat_pq` | 7c | 6.849e-04 | `pi_au_gap` 1.219e-02 | **4.30 %** |

⭐ **The stake is concentrated in `esat_pq` — the one companion on the *correct* side of the
ordering** — and `h_pac_ib_m_var_pi_m_lag_1` is **exactly 0**. So the split was immaterial as well
as absent. ⚠ Reported for completeness; **A1 is the finding, not this.**

## A4 THE LESSON, AND IT IS THE SESSION'S OWN TRAP TURNED ON ME

⛔⛔ **I INFERRED AN ARCHITECTURE FROM A MEMBERSHIP LIST.** `AU_PI_M` appears in five
`var_model(... eqtags=[...])` declarations, and I read "member of five companions estimated at
different pilot steps" ⇒ "five different inputs". **Membership is not provenance.** It is §8.2's
own rule — *set membership is not commensurability* — in a new costume, and I wrote it into a
register entry **on the same day I quoted that rule at myself twice.**

⭐ What would have caught it in one command, and what I should have run before writing the blocker:
`grep -n "dbase" dd_twin/blocks/design2_mint.m` → **no output.** ⇒ **Before claiming a data
dependence, grep the consumer for the data.**

⇒ **The joint STEP 2+3 stage has ONE FEWER BLOCKER TO SCOPE than §1.-266 claimed.**
