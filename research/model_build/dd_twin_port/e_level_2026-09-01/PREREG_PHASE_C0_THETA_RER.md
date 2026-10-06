# PREREG — PHASE C0: the price PAC's dropped `theta_rer` leg

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 98f714a4 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->
<!-- twin: endo 338 (aux 67) | exo 117 | param 691 | mod_sha1 493fea9ad729 | coverage 134/377 -->

## §0 WHAT AND WHY

Production's price PAC host (`au_pac.mod:2211`) carries
`theta_rer*(pcm_aud_level(-1) - pQ_level_nm_cyc(-1))` at **`theta_rer = 0.0067`, LIVE**.
`AU_PRICE_PAC` carries **no such term** — a dropped leg whose **both inputs now exist**:
`AU_PQ_NM_CYC` (STAGE A) and `AU_PCM_AUD_L` (PHASE B). **One leg, one block, no new data.**

⭐ **THIS IS THE FIRST PHASE-B CONSUMER, AND IT IS THE POINT OF PHASE B.** §1.-262(8) said
plainly that nothing live read `AU_E_L`/`AU_PCM_AUD_L` yet. This makes that false, deliberately.

## §1 WHAT IS BUILT

```
[name='AU_RER_PQ_GAP']                                   // the fold; residual-free
AU_RER_PQ_GAP = (AU_PCM_AUD_L - AU_PQ_NM_CYC)/100;

AU_PRICE_PAC:  ... + au_pq_rer*AU_RER_PQ_GAP(-1)
```

⛔ **WHY A FOLD AND NOT THE EXPRESSION INLINE.** `AU_PRICE_PAC` is a `pac_expectation` equation,
and Dynare's PAC additive-part parser takes each non-EC term **only** as
`<one parameter>*<one variable>` (the `consumption.m` STEP G precedent, which folded three legs
for exactly this reason). `au_pq_rer*(AU_PCM_AUD_L(-1) - AU_PQ_NM_CYC(-1))/100` would be rejected.

⛔ **UNITS — THE `/100` IS THE WHOLE RISK AND IT IS VISIBLE, INSIDE THE FOLD.** Production's leg is
PERCENT inside a PERCENT equation. The twin's PAC is a **log difference (FRACTION)**, which is why
it already carries `- au_pq_ulc_sr*AU_PIBAR/100`. `AU_PCM_AUD_L` and `AU_PQ_NM_CYC` are both
PERCENT, so the gap divided by 100 is FRACTION and `au_pq_rer = theta_rer` carries over verbatim.

⚠ **NAMED `au_pq_rer`, NOT `au_theta_rer`:** the latter is a **substring of the existing
`au_theta_rer_com`** and `dyn_ols` resolves parameter names by substring (Check D). Renaming beats
pinning when a clean name exists (`prices.mod:395`'s own precedent, third use).

## §2 PREDICTIONS

| # | prediction | kill |
|---|---|---|
| C1 | `endo 339`, `exo 117`, `param 692` | a different triple ⇒ RULE 15 again |
| C2 | `CHECK S: PASS`, `CHECK F: PASS` | either fails ⇒ the cherrypick did not take |
| C3 | `AU_RER_PQ_GAP` satisfies its own residual-free law to 1e-12 | control CR-1 |
| C4 | ⭐ **LEGS MOVE — this is the FIRST stage today that should change IRFs** | ⚠ **0 legs moved would be a FAILURE here**, not a confirmation — the inverse of every prior stage |
| C5 | `PILOT ALL PASS`, three BGP walls, both PF wall sets hold | any wall ⇒ **REVERT** |
| C6 | TOTALGAP/INSIDE stay at **100/11** or better | worse **and unattributable** ⇒ revert |

⭐⭐ **C4 IS THE POINT AND IT REVERSES TODAY'S PATTERN.** Every stage so far predicted *0 legs
moved* and had to prove the equations were really in the model. **This one predicts movement**, so
a null result means the leg is inert — and `theta_rer = 0.0067` is small, so "inert" is a live
possibility. Control **CR-2** measures the leg's own contribution directly rather than inferring
it from the legs.

## §3 CONTROLS

- **CR-1** `AU_RER_PQ_GAP` is residual-free ⇒ its history satisfies `(AU_PCM_AUD_L - AU_PQ_NM_CYC)/100` to 1e-12.
- **CR-2** the gap **MOVES** (range > 1e-8) **and** its product with `au_pq_rer` is reported in the
  units of the PAC's LHS, so "inert" is measured, not inferred.
- **CR-3** (inverse class) `theta_rer` is **non-zero in production** — if it ever goes to zero the
  leg is a structural zero and should be written out (trap 11), not carried.
- **CR-4** `au_pq_rer` and `au_theta_rer_com` are **distinct** compiled parameters with distinct
  values, asserted — the Check D hazard, tested rather than trusted.

## §4 KILL CLAUSES
1. `PILOT GATE` not ALL PASS, any BGP wall, or a PF wall set regresses.
2. Check **Z**'s set grows **unadjudicated**, or TOTALGAP/INSIDE worsens **and** is unattributable.
3. Any guard fires and I cannot adjudicate it **with a reason**.

---

# OUTCOME — **BUILT, MEASURED, AND REVERTED ON MY OWN KILL CLAUSE.** Battery `C0A`, 0 aborts.

## §5 IT BUILT AND IT WORKED — THE PORT ITSELF IS SOUND

`endo 339 (aux 67) | exo 117 | param 692` — **exactly C1**. `PILOT ALL PASS`; all three BGP walls;
`pf_e2_e3 ALL WALLS PASS`; Checks **S, F, C, T, V** all PASS. **C2 ✅.**

**The fold works and the leg is NOT inert (C3, CR-1..CR-4 all PASS):**

| control | measured |
|---|---|
| CR-1 residual-free law | PASS to 1e-12 |
| **CR-2 the leg is not inert** | gap range **0.4322**, contribution **2.8955e-03 /q** (≈0.29 pp/q) |
| CR-3 `theta_rer` live in production | PASS |
| CR-4 `au_pq_rer` distinct from `au_theta_rer_com` | PASS |

⭐ **C4 CONFIRMED, AND IT WAS THE POINT: 114 of 136 legs MOVED.** Every prior stage today
predicted *zero* movement; this one predicted movement and got it. The PAC grammar accepted the
folded term — **no "Unsupported expression"** — so `au_pq_rer*AU_RER_PQ_GAP(-1)` is the right shape.

## §6 ⛔⛔ AND IT TRIPPED KILL CLAUSE 2 — A SIGN FLIP, AWAY FROM THE CERTIFICATE

```
eps_tot_perm/cpi_inflation_qtr_pp
   CERTIFIED  +0.196527 @Q1
   before     +0.008374 @Q15   ATTRIBUTED(unported:pQ)
   after      -0.009584 @Q32   DEFECT            ⛔ SIGN FLIP, away from cert
```

**Check Z 28 → 29** (`DEFECT 29 + UNPORTED 71`). Aggregates are **unchanged** — TOTALGAP **100**,
INSIDE **11** — and **only one verdict changed materially**, but it changed from *excused as
unported* to an outright **wrong-signed DEFECT**.

⛔ **REVERTED.** Prereg §4 clause 2 is *"Check Z's finding set grows unadjudicated"*, and it was
written **before the data**. Adjudicating past my own kill clause — on a **sign flip**, the class
`CLAUDE.md` and `diff_legs.py` both single out as the one a magnitude gate cannot see — is exactly
the move §G forbids. **A stage that trips a stopping condition is REVERTED, NOT SHIPPED, and the
ladder continues.**

## §7 ⭐⭐⭐ THE FINDING, AND IT IS WORTH MORE THAN THE LEG

**The port is faithful — sign, coefficient, order and units all verified against `au_pac.mod:2211`
— and adding it ALONE makes a leg wrong-signed.** That is not a defect in the port; it is a
measurement about the *twin's* price block:

⇒ **`theta_rer` CANNOT BE LANDED ON ITS OWN. It needs its companions.** In production the
commodity/RER term sits in a `pQ_level_nm` equation that *also* carries `pi_m_ne` through
`pi_c`, the trade-price family, and a `piQ`-based error correction. The twin has **none** of
those, so the new term enters a price block with no offsetting import-price channel and pushes
CPI the wrong way on a permanent ToT shock — **precisely the shock that moves `pcm_aud_level`
most**.

⚠ **AND THE MAGNITUDES SAY BE CAREFUL ABOUT THE WORD "REGRESSION":** both the before (`+0.0084`)
and after (`-0.0096`) are **~5 % of the certified `+0.1965`**. The twin barely responds either
way; the sign it had was a near-zero number's sign. **The honest statement is that the twin's CPI
response to a permanent ToT shock is ~20× too small in both configurations, and this leg changes
which side of zero that near-zero sits on.** It is still a sign flip, and it is still a kill.

## §8 WHAT THIS MEANS FOR PHASE C

⭐ **Do NOT re-land `theta_rer` as a standalone leg.** Land it **inside** PHASE C, once
`p_M_ne_level` / `pi_m_ne` exist, so the price block gains the RER term and its import-price
counterweight **together** — and re-check this exact leg
(`eps_tot_perm/cpi_inflation_qtr_pp`) as PHASE C's own acceptance test. The work is **not
wasted**: the fold, the parameter name, the `/100` bridge, the four controls and the PAC-grammar
proof are all recorded here and can be lifted verbatim.
