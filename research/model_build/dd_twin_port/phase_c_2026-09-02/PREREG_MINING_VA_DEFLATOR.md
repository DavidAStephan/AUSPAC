# PREREG — **STAGE 1: THE MINING VA DEFLATOR.** `pi_Q_m` + `p_Qm_level`, INERT BY CONSTRUCTION.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: cea90047 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin BEFORE (battery PC1R): endo 345 (aux 67) | exo 119 | param 701 | mod_sha1 8e8a1d545158 | coverage 137/377 -->

## §0 WHAT AND WHY

§1.-270 located the twin's missing ToT impact impulse: production's `pi_Q_m` (`au_pac.mod:2453`)
reads **`eps_tot_perm` directly and contemporaneously**, and production's own comment says so —
*"a permanent ToT shift durably lifts the mining VA deflator"*. The twin has **no mining VA
deflator at all**, so a commodity boom reaches its price system only through the exchange rate.

```
au_pac.mod:2453  pi_Q_m = rho_pQm*pi_Q_m(-1)
                        + alpha_pQm *(dln_pcom     + e_level     - e_level(-1) + eps_tot_perm)
                        + alpha_pQm1*(dln_pcom(-1) + e_level(-1) - e_level(-2));
au_pac.mod:2405  p_Qm_level = p_Qm_level(-1) + pi_Q_m;
```

**Both are UNADJUDICATED; `pi_Q_m`'s inventory blocker is `NONE` and `p_Qm_level`'s is only
`pi_Q_m`.** `rho_pQm = 0.2226`, `alpha_pQm = 1.2194`, `alpha_pQm1 = −0.0265` — all non-zero.

⛔⛔ **THIS STAGE IS INERT BY CONSTRUCTION AND THAT IS THE DESIGN.** Nothing in the twin reads
either object: the consumer is `pQ_level` → `piQ`, which needs four **endogenous** VA-share
equations and collides with the standing `pQ_level → AU_PQ` SUBST ruling (§1.-270(5)). This is the
§1.-251 idiom PHASE C STEP 1 used: **land the family inert so the next stage's attribution is
exact.** ⛔ **It is justified on FIDELITY, not on fixing the CPI leg** — §1.-270(6) states plainly
that production's CPI Q1 spike has **not** been traced to this chain.

## §1 HOME, AND WHY IT IS `prices` AND NOT `mining`

`pi_Q_m` reads `e_level`. `AU_E_L` is built by PHASE B in **`prices.m`** at PILOT step **7c**;
`mining` runs at step **5**, where `AU_E_L` does not yet exist. **`prices` is the first block where
all three inputs are live** — the same reason PHASE B and PHASE C STEP 1 live there.

**All three inputs verified ENDOGENOUS in the joint model** (`consumption_joint.mod`: each has one
equation, none in the `varexo` block): `AU_DPCOM`, `AU_PCOM_BAR`, `AU_E_L`.

## §2 ⭐⭐ THE TWO UNIT BRIDGES, AND BOTH ARE THE TWIN'S OWN EXISTING IDIOM

⛔ **`eps_tot_perm` HAS NO CARRIER IN THE TWIN, AND THE SUBSTITUTION IS AN IDENTITY.**
`mining.m:241-245` already established it, forced by the container forbidding one residual in two
equations:
```
AU_PCOM_BAR = AU_PCOM_BAR(-1) + res_AU_PCOM_BAR   ⇒   eps_tot_perm == AU_PCOM_BAR - AU_PCOM_BAR(-1)
```
**at every date, in every simulation.** This stage reuses that verbatim — it does **not** read
`res_AU_PCOM_BAR`, which would be the forbidden second use.

⛔ **`100*` ON THE COMMODITY TERMS, AND IT IS MEASURED, NOT ASSUMED.** `mining.m:248-250` states it:
*"production's `dln_pcom` and these price levels are PERCENT; the twin's `AU_DPCOM` and
`AU_PCOM_BAR` are FRACTION (`build_dbase.m:153` sets `AU_PCOM_L = log(pcom)`). The bridge is here
and in `mining.mod`, at the point of use, never inside a coefficient."*

**Measured on the live dbase, confirming it independently:**

| series | mean | sd | class |
|---|---|---|---|
| `AU_DPCOM` | +0.00945 | **0.06698** | **FRACTION** (percent would be ~6.7) |
| `AU_PCOM_BAR` | +3.98497 | 0.46614 | **FRACTION** log level |
| `AU_S_BAR` | 0.00000 | **9.97545** | **PERCENT** — and `0.214 × 100 × 0.46614 = 9.975` **exactly**, which is `AU_S_BAR`'s own `100*` bridge reproduced |
| `AU_E_L` | −12.3166 | 16.7736 | **PERCENT** |

⇒ `100*AU_DPCOM ≡ dln_pcom`, `100*(AU_PCOM_BAR − AU_PCOM_BAR(-1)) ≡ eps_tot_perm`, and **`AU_E_L`
takes NO bridge** (the twin's `AU_E_L` equation already omits production's `100*` on `s_gap`
because `AU_S_GAP` is percent — so `AU_E_L` and `e_level` are the same class).

⚠⚠ **AND A HAZARD FOUND ON THE WAY, REPORTED NOT SILENTLY AVOIDED:** `belief_core_decl.inc:38`
annotates `AU_DPCOM // dln_pcom percent`. **The twin's `AU_DPCOM` is FRACTION** (sd 0.067). The
annotation names production's class, not the twin's, and a reader building a new equation from
that declaration would omit the `100*` and be **100× wrong**. **That is exactly the seam
`CLAUDE.md` names as the cause of repeated 100× errors.** Control **MQ-C5** asserts the class.

## §3 WHAT IS BUILT

```
[name='AU_PI_Q_M']            // au_pac.mod:2453
AU_PI_Q_M = au_pqm_rho*AU_PI_Q_M(-1)
          + au_pqm_alpha0*(100*AU_DPCOM     + AU_E_L     - AU_E_L(-1)
                           + 100*(AU_PCOM_BAR - AU_PCOM_BAR(-1)))
          + au_pqm_alpha1*(100*AU_DPCOM(-1) + AU_E_L(-1) - AU_E_L(-2));

[name='AU_P_QM_L']            // au_pac.mod:2405
AU_P_QM_L = AU_P_QM_L(-1) + AU_PI_Q_M;
```

⚠ **NAMES.** Production's own `alpha_pQm` is a **SUBSTRING of `alpha_pQm1`**, so a verbatim port
would leave the second coefficient unreachable under `dyn_ols`'s substring resolution (Check D) —
**the `b_sr_pm`/`b_sr_pm_e` class STEP 1 hit, in the same family.** Renamed to `au_pqm_alpha0` /
`au_pqm_alpha1` / `au_pqm_rho`, and **swept mechanically in both directions** (MQ-C4).

⭐ **SEED: `AU_PI_Q_M` SEEDS AT ZERO, NOT AT `AU_PIBAR`** — and that is a real difference from every
other inflation rate in this block. `pi_Q_m` carries **no `pibar_au` anchor**: at rest `dln_pcom`,
`Δe_level` and `eps_tot_perm` are all zero, so `pi_Q_m = rho*pi_Q_m(-1)` ⇒ **SS = 0**. Seeding it
at `AU_PIBAR` (the `AU_PI_M_NE` / `AU_PI_IB` idiom) would inject a spurious +0.63 %/q. `AU_P_QM_L`
takes **launch-zero** — it carries **no ECM**, so §8.3's ECM-zero rule does not apply.

## §4 PREDICTIONS

| # | prediction | kill |
|---|---|---|
| **MQ-P1** | `endo 348`, `aux 68`, `exo 119`, `param 704`. ⚠ **+3 endo, not +2:** `AU_E_L(-2)` is a **second lag** in a `maximum_lag 1` model, so Dynare must create ONE auxiliary | a different triple ⇒ read Check S **before anything else** (§8.1) |
| **MQ-P2** | `CHECK S: PASS`; both names cherrypicked | S failing ⇒ the equations did not reach the joint model |
| **MQ-P3** | ⭐ **`0 of 136 legs move` — INERT BY DESIGN** | ⚠ **any leg moving is a FAILURE here** and means something reads these objects that should not |
| **MQ-P4** | `PILOT ALL PASS`; three BGP walls; both PF wall sets | any wall ⇒ **REVERT** |
| **MQ-P5** | Check **Z** stays at **28**; TOTALGAP 100, INSIDE 11 | growth ⇒ **REVERT** |
| **MQ-P6** | coverage **137 → 139** (`pi_Q_m`, `p_Qm_level`) | ⚠ adjudicate **row by row** against `coverage_map_pin.txt:102`, not from this number (§1.-264(7)) |
| **MQ-P7** | `maximum_lag` stays **1** and the PF variant still solves | PF phase-0/2 failing ⇒ the second lag broke the backward structure |

⛔⛔ **MQ-P3 IS THE DANGEROUS PREDICTION AND §8.1 IS WHY.** An inert stage's predicted result is
**byte-identical to a dropped cherrypick**. ⇒ **read the dimension triple and Check S BEFORE the
legs**, and treat `0 legs moved` as evidence **only** after MQ-P1 and MQ-P2 have passed.

## §5 CONTROLS — all in the block, before a battery

- **MQ-C1** `AU_PI_Q_M`'s history satisfies its own written law to 1e-10, **swept over the FULL
  series** (§6's sharpened form — STEP 1's first `C1-C2` was vacuous for want of this).
- **MQ-C2** `AU_P_QM_L` satisfies its accumulator law to 1e-10, full series.
- **MQ-C3** ⭐ both series **MOVE** (range > 1e-8). *"Inert in the model"* and *"flat"* are
  different claims and conflating them is how a dead channel passes for a deliberate one.
- **MQ-C4** Check D substring sweep for all three new names, **both directions**, over the live
  list — and **against each other**, which is the case production's own names fail.
- **MQ-C5** ⭐⭐ **THE UNIT CONTROL.** `sd(AU_DPCOM) < 1.0` — asserting it is FRACTION, against
  `belief_core_decl.inc:38`'s *"percent"* annotation. *Can be seen to fail:* if `AU_DPCOM` were
  ever rebased to percent, the `100*` bridges here become a 100× error and this fires first.
- **MQ-C6** ⭐ **THE `eps_tot_perm` IDENTITY.** `AU_PCOM_BAR − AU_PCOM_BAR(-1)` reproduces
  `mining.m`'s own `b1_eps` construction to 1e-12 — the substitution is an identity, asserted.
- **MQ-C7** **RULE 15**: both names in `prices.mod` **and** in the cherrypick list, asserted in the
  block (the existing A-C7 two-way guard, extended). **Matters MOST on an inert stage.**
- **MQ-C8** all three ported coefficients **non-zero** in production (trap 11 / §6.1's inverse).

## §6 KILL CLAUSES

1. `PILOT GATE` not ALL PASS, any BGP wall, or a PF wall set regresses ⇒ **REVERT**.
2. Check **Z** grows, or TOTALGAP/INSIDE worsens ⇒ **REVERT**.
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT.** §1.-263's clause, unchanged.
   ⚠ On an inert stage **no leg should move at all**, so any flip is doubly disqualifying.
4. Any control MQ-C1..MQ-C8 fails ⇒ **STOP**.
5. Check **H** disagrees with either joint equation ⇒ fix the **construction**, not a pin.
