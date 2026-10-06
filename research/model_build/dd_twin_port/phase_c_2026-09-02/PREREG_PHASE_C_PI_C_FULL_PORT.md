# PREREG — PHASE C: **PORT `pi_c` IN FULL.** The CPI's object mismatch and its missing level anchor.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: eb05be33 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin BEFORE (battery C2BR): endo 345 (aux 67) | exo 119 | param 701 | mod_sha1 8e8a1d545158 | coverage 137/377 -->

## §0 WHY THIS STAGE AND NOT THE JOINT STEP 2+3 THE DRIVER NAMES

`workflow_sep2.md` §3 (which I wrote this morning) says the head of the ladder is a **joint
STEP 2+3**, on §1.-263's reasoning that `theta_rer` failed for want of an **import-price
counterweight**. ⛔ **§1.-266 refuted that specific hypothesis by measurement:** STEP 2 *supplied*
the import channel and drove the same leg **further** negative (`+0.0084 → −0.0492`, worse than
`theta_rer`'s `−0.0096`). **Two negatives do not make a counterweight**, so a joint stage of the
two is, on the only evidence there is, a bigger version of the same failure. `[stated]`

⭐⭐⭐ **Reading production's own CPI equation instead of the summary gives a different and better
candidate.** `au_pac.mod:3063`:

```
pi_c = rho_pc*pi_c(-1)
     + (1-rho_pc)*( (1-omega_pc)*( w_c_nm_core*(pQ_level_nm - pQ_level_nm(-1)) + w_c_nmk_core*pi_g )
                    + omega_pc*pi_m_ne )                      <-- pi_m_ne, NOT pi_m
     + b_ECM_pc*(p_C_star_level(-1) - p_C_level(-1))           <-- ABSENT FROM THE TWIN
     + alpha_GST*tau_GST_gap + eps_pc;
```

against the twin's `AU_CPI` (`prices.mod:915-921`), which differs in **exactly two** ways:

| # | production | twin | class |
|---|---|---|---|
| 1 | `omega_pc * pi_m_ne` | `au_pc_omega * AU_PI_M` | ⛔ **OBJECT MISMATCH** — the twin multiplies the 21.62 % import weight by the **composite**, and by a **frozen varexo** |
| 2 | `b_ECM_pc*(p_C_star_level(-1) − p_C_level(-1))`, `b_ECM_pc = 0.03` | **nothing** | ⛔ **THE CPI HAS NO LEVEL ANCHOR AT ALL** |

⇒ **THE MISSING COUNTERWEIGHT CANDIDATE IS THE CPI-LEVEL ERROR CORRECTION, NOT THE IMPORT
CHANNEL.** Without it the twin's CPI is a pure distributed lag with nothing pulling it back to a
level, so **every** price-block leg added so far has pushed it monotonically — which is exactly the
pattern §1.-263 and §1.-266 measured. `[inferred]` — this is a hypothesis, and §4's kill clause
tests it rather than assuming it.

⭐⭐ **AND STEP 1 IS WHAT UNBLOCKED IT.** `coverage_inventory.csv` gives `pi_c` blocker
`UPSTREAM:pQ_level_nm,p_C_level,p_C_star_level`. `p_C_star_level = (1−omega_pc)*pQ_level_nm +
omega_pc*p_M_ne_level` (`:2306`), and **both** twin objects now exist — `AU_P_QNM_L` (STAGE A) and
`AU_P_M_NE_L` (**PHASE C STEP 1**). `p_C_level` is a residual-free accumulator on the twin's own
CPI. ⇒ **`pi_c` became fully portable when STEP 1 landed, and nothing noticed.** `[stated]`

⭐ **THE OBJECT MISMATCH IS NARROW AND THAT IS EVIDENCE IT IS AN ERROR, NOT A CONVENTION.**
Production's `pi_ib` (`:3067`) and `pi_ih` (`:3070`) both read `beta_p*_m * pi_m`, the **composite**,
and the twin's `AU_PI_IB` correctly reads `AU_PI_M`. **Only `pi_c` reads `pi_m_ne`, and only `pi_c`
is mismatched in the twin.** The likely history: before STEP 1 the twin had exactly one import
price series, so it used it. **STEP 1 removed that constraint.** `[inferred]`

## §1 WHAT IS BUILT — THREE CHANGES IN `prices.mod`, ALL FROM PRODUCTION'S OWN LINES

```
// [1] au_pac.mod:2306 — the CPI star level. RESIDUAL-FREE identity.
[name='AU_P_C_STAR_L']
AU_P_C_STAR_L = (1 - au_pc_omega)*AU_P_QNM_L + au_pc_omega*AU_P_M_NE_L;

// [2] au_pac.mod:2299 — the CPI level accumulator. RESIDUAL-FREE.
[name='AU_P_C_L']
AU_P_C_L = AU_P_C_L(-1) + (100*diff(log(AU_PQ)) - AU_PIBAR) + au_piss_au;

// [3] AU_CPI gains the EC leg and REPOINTS its import object
  ... + au_pc_omega*AU_PI_M_NE/100 ...          // was AU_PI_M
  + au_pc_ecm*(AU_P_C_STAR_L(-1) - AU_P_C_L(-1))/100
```

⛔ **UNITS (trap 40 / §8.11).** `AU_CPI`'s LHS is `diff(log(AU_PQ))` = **FRACTION**; production's
`pi_c` is **PERCENT**. The equation already carries `/100` on `AU_PI_G`, on the import leg and on
`AU_TAU_GST_GAP`. Both level accumulators are **PERCENT-class** (`AU_P_QNM_L` accumulates
`100*diff(log(AU_PQ_NM))`), so the EC term takes **one visible `/100`**, in the same place and for
the same reason as its three neighbours. **No coefficient is rescaled:** `au_pc_ecm = b_ECM_pc`.

⛔ **§8.6 — the LHS of every new equation is a BARE variable.** `AU_P_C_STAR_L` and `AU_P_C_L` both
are; the `100*diff(log(AU_PQ))` sits on the **RHS**, where `aggregate.m:348` does not parse it.

⛔ **§8.7 does not apply:** `AU_CPI` is not a PAC host (no `pac_expectation`), so its additive part
takes multi-term legs freely — STEP 1's seven equations are the precedent.

⛔⛔ **§8.3 — THE BASE, AND IT IS THE ONE THING THAT KILLED PHB1.** `AU_P_C_L` carries an **ECM
target**, so it takes the **ECM-ZERO-AT-LAUNCH** base, not the family's launch-zero:
`AU_P_C_L(1:i0) = AU_P_C_STAR_L(i0)`. A launch-zero seed would inject
`(1−omega_pc)*AU_P_QNM_L(i0) + omega_pc*AU_P_M_NE_L(i0)` — a **constant into an error-correction
term**. Control **CC-3** asserts the disequilibrium is exactly zero at launch.

## §2 PREDICTIONS

| # | prediction | kill |
|---|---|---|
| **CP-1** | `endo 347` (+2), `exo 119` (unchanged), `param 702` (+1). `aux 67` — `diff(log(AU_PQ))` is already instantiated by `AU_CPI`'s own LHS | a different triple ⇒ read Check S **before anything else** (§8.1) |
| **CP-2** | `CHECK S: PASS`; both new names cherrypicked | S failing ⇒ the equations did not reach the joint model |
| **CP-3** | ⭐ **MANY legs move.** The CPI's 21.62 % import weight goes from a **frozen varexo** to a **live endogenous**, and a new EC leg lands | ⚠ **`0 legs moved` is a FAILURE** and is what a dropped cherrypick looks like |
| **CP-4** | `PILOT ALL PASS`; three BGP walls; both PF wall sets hold | any wall ⇒ **REVERT** |
| **CP-5** | Check **Z** does not grow unadjudicated; TOTALGAP ≤ 100, INSIDE ≥ 11 | grows **and** unattributable ⇒ **REVERT** |
| **CP-6** | coverage **137 → 139-140**: `pi_c`, `p_C_level`, `p_C_star_level` all become portable | ⚠ **ADJUDICATE ROW BY ROW against `coverage_map_pin.txt:102`'s DIRECT-vs-INDIRECT rule, NOT from this number** — §1.-264(7) is exactly the error of predicting coverage from a summary |
| **CP-7** | ⭐ **THE ACCEPTANCE TEST.** `eps_tot_perm/cpi_inflation_qtr_pp`, cert **+0.196527**, twin now **+0.008374**. **It must not sign-flip away.** | a flip away ⇒ **REVERT** (clause 3) |
| **CP-8** | `res_AU_PQ_C`'s NaN footprint is **unchanged** (indices 1 and 133): `AU_PI_M_NE` shares the composite's finiteness mask, and both are already NaN there | a wider footprint ⇒ the EC leg introduced a hole; fix the construction |

⚠⚠ **CP-7 IS A HYPOTHESIS TEST AND I EXPECT IT MAY FAIL.** §0's counterweight argument is
`[inferred]`. The two prior stages both drove this leg negative, and the import repoint alone
plausibly does so again; the EC leg is the only reason to expect otherwise. **If it flips, the
stage is REVERTED and the finding is that the CPI-level EC is NOT the counterweight either** —
which narrows production's remaining candidates to `theta_rer`'s own equation and the `piQ` EC.
**That is a result worth a battery.** ⛔ **It is NOT a licence to adjudicate past clause 3.**

## §3 CONTROLS — every one in the block, before a battery

- **CC-1** `AU_P_C_STAR_L` satisfies its identity to 1e-12, **swept over the FULL series** (§6's
  sharpened form — STEP 1's `C1-C2` was vacuous because it checked only what its loop wrote).
- **CC-2** `AU_P_C_L` satisfies its accumulator law to 1e-12, **full series**.
- **CC-3** ⭐⭐ **BASE CONTROL** — the EC disequilibrium is **exactly 0** at launch. *Can be seen to
  fail:* on a wrong base this is O(1-100), which is battery PHB1's abort verbatim.
- **CC-4** the EC gap **MOVES** (range > 1e-8) — a leg multiplied by a constant is Check J's
  wired-and-weightless class wearing a name.
- **CC-5** `b_ECM_pc != 0` in production (§6.1's INVERSE error class / trap 11): a zero would mean
  the leg is a structural zero that should be written OUT, not carried.
- **CC-6** Check D substring sweep for `au_pc_ecm`, **both directions**, over the LIVE list.
- **CC-7** ⭐⭐⭐ **RULE 15** — both new names are in `prices.mod` **and** in the cherrypick list,
  asserted **in the block** (the existing A-C7 guard, extended).
- **CC-8** ⭐⭐ **THE OBJECT CONTROL, AND IT IS THE POINT OF THE STAGE.** Assert from
  `au_pac.mod`'s own text that production's `pi_c` reads **`pi_m_ne`** and **not** ` pi_m ` — so a
  future edit cannot silently regress the repoint. *Can be seen to fail:* it is a grep of
  production's source, not an assumption.
- **CC-9** unit class — `AU_P_QNM_L` and `AU_P_M_NE_L` are PERCENT-class, so the single `/100` is
  the right bridge and there is not a second one hiding.

## §4 KILL CLAUSES

1. `PILOT GATE` not ALL PASS, any BGP wall, or a PF wall set regresses ⇒ **REVERT**.
2. Check **Z**'s set grows **unadjudicated**, or TOTALGAP/INSIDE worsens **and** is unattributable
   ⇒ **REVERT**.
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT.** §1.-263's clause, unchanged and
   **deliberately not weakened after §1.-266 fired it on me**. ⚠ If it fires again on the same
   near-zero legs (`eps_pibar_au/real_exchange_rate_pct` ~±0.01 against cert +0.92), **revert and
   REFER THE QUESTION UP** — whether the clause should be scoped by magnitude is a **ruling**, and
   changing it myself immediately after it killed my own stage is the move §G forbids.
4. Any control CC-1..CC-9 fails ⇒ **STOP** (CC-5, CC-6, CC-7, CC-8 are pre-battery).
5. Check **H** reports either new history disagreeing with its joint equation ⇒ fix the
   **construction**, not a pin (§1.-264(5)).
