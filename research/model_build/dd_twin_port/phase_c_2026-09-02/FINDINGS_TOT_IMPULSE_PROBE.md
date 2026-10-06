# FINDINGS — THE ToT IMPULSE PROBE. ⭐⭐⭐ **THE TWIN'S ToT→CPI SIGN WAS NEVER THE DEFECT.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: bbaf5ed9 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin: endo 345 (aux 67) | exo 119 | param 701 | mod_sha1 8e8a1d545158 -- UNCHANGED, this is a read-only probe -->

**Instrument:** `dd_twin/probes/tot_impulse_probe.m` + `run_tot_impulse_probe.m`.
**Report:** `dd_twin/probes/tot_impulse_probe_report.txt`. **No model change; no battery.**
Specified in advance by `workflow_sep2.md` §3.2 with three pre-registered outcomes.

---

## §1 ⭐⭐⭐ THE HEADLINE — READ THE CERTIFIED **PATH**, NOT ITS PEAK

`eps_tot_perm`, `cpi_inflation_qtr_pp`, REGIME 0, straight from
`research/comparators/standard_shocks_2026-08-19/csv/eps_tot_perm.csv`:

| | Q1 | Q2 | Q3 | Q4 | Q5 | Q6 | Q7 | Q8 | Q12 | Q16 | Q20 | Q40 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| **CERT %/q** | **+0.1965** | +0.0381 | **−0.0130** | −0.0246 | −0.0245 | −0.0212 | −0.0173 | −0.0140 | −0.0068 | −0.0048 | −0.0030 | +0.0014 |
| **TWIN %/q** | −0.0050 | −0.0254 | −0.0443 | −0.0459 | −0.0286 | −0.0007 | +0.0272 | +0.0480 | +0.0734 | +0.0899 | +0.0542 | −0.0230 |

⭐⭐⭐ **PRODUCTION'S RESPONSE IS A ONE-QUARTER POSITIVE SPIKE AND IS NEGATIVE FROM Q3 ONWARD.**
It is **disinflationary** for the whole of Q3–Q20, decaying to zero. `[stated]`

⇒ ⛔⛔ **THE PERSISTENT DISINFLATION THAT THREE STAGES WERE SPENT TRYING TO ELIMINATE IS
PRODUCTION'S OWN BEHAVIOUR, AND THE TWIN ALREADY REPRODUCES IT.** What the twin lacks is the
**transient Q1–Q2 impact spike**, and what it *adds* is a spurious positive hump at Q7–Q20.

⛔ **The battery scores this leg by its PEAK and PEAK QUARTER** (`+0.196527 @Q1` vs
`+0.008374 @Q15`). A twin that misses a **one-quarter spike** therefore reads as a **sign error on
a persistent response**. **It is not one.** `[stated]` ⚠ Nothing in the battery compares the two
**paths** for this leg, which is why the shape sat unread across three reverts.

⚠ **The twin column is UNNORMALISED** (trial impulse 1.0), so **magnitudes are not comparable**;
signs and turning points are. The normalised battery run agrees on shape: `+0.008374 @Q15`.

---

## §2 THE PRE-REGISTERED DISCRIMINATION FIRED ITS **FOURTH** BRANCH

§3.2 pre-registered three outcomes for `AU_PCM_AUD_L` at impact. The probe's own
"neither pre-registered case" branch fired instead, and it is sharper than any of them:

```
AU_PCM_F_L   @Q1 = +0.000000   ... and +0.000000 at Q2..Q40, EXACTLY
AU_E_L       @Q1 = -18.400050
AU_PCM_AUD_L @Q1 = -18.400050   == AU_E_L to the last digit, at every horizon
AU_PI_M_NE   @Q1 = -10.110300
```

⇒ **the twin's commodity-price-in-AUD is *only the exchange rate wearing a commodity price's
name*** under this shock, so a commodity boom enters every leg that reads it as a **price fall** —
which is exactly why `AU_PI_M_NE` collapses **−10.11 at impact** and why making the CPI read it
(§1.-268) drove CPI down. `[stated]`

## §3 ⛔ **BUT THE TWIN IS FAITHFUL HERE — MY OWN OUTCOME (a) IS REFUTED**

The obvious reading is a broken link, and it is **wrong**:

| | equation |
|---|---|
| twin `AU_DPCOM` (`mining.mod:324`) | `au_rho_pcom*AU_DPCOM(-1) + au_b_us_pcom*AU_YHAT_US/100 + au_b_cn_pcom*AU_CN_GAP(-1)/100 + res_AU_PCOM` |
| **production `dln_pcom` (`au_pac.mod:3083`)** | `rho_pcom*dln_pcom(-1) + b_us_pcom*(100*yhat_us) + b_cn_pcom*cn_gap(-1) + eps_pcom` |

**Neither reads `pcom_bar` or its shock.** Production's `pcm_f_level` reads `dln_pcom(-1)`
(`:2620`) exactly as the twin's `AU_PCM_F_L` reads `AU_DPCOM(-1)` (`mining.mod:467`). ⇒
**`pcm_f_level` is inert to `eps_tot_perm` in PRODUCTION TOO.** The shock reaches `pcom_level`
only through `pcom_level`'s own EC to the trend at `lambda_pcom = 0.10` — a slow channel that
`pcm_f_level` does not read. **The twin reproduces this.** `[stated]`

⇒ **There is no single broken object.** Outcome (a) — the cheap fix I hoped for — **is refuted.**

---

## §4 WHAT THIS MEANS FOR THE LADDER

1. ⛔ **STOP TREATING `eps_tot_perm/cpi_inflation_qtr_pp` AS A SIGN DEFECT.** It is a **missing
   one-quarter impulse** plus a **spurious Q7–Q20 hump**. Any stage aimed at "fixing the sign" is
   aimed at a target that does not exist.
2. ⛔ **AND IT RETROSPECTIVELY EXPLAINS THREE REVERTS.** `theta_rer`, the `AU_PI_M` composite and
   the `pi_c` full port each deepened the *early* disinflation. Against a **peak statistic** that
   is a Q1 spike, deepening the early path can only move the number the wrong way — **whatever it
   does to the rest of the path.** ⚠ **I am NOT claiming those stages improved the path**; nothing
   has compared paths. I am claiming the **statistic could not have improved**, which is a
   different and weaker thing, and it is enough to explain the monotone ladder in §1.-268.
3. ⭐ **THE REAL QUESTION IS NOW NARROW AND NEW:** what in production produces a **+0.1965 spike at
   Q1 that is gone by Q3**? It must be **contemporaneous and non-persistent**. Candidates worth
   reading (production, read-only): `pi_c`'s own `(1−rho_pc)` impact weight; `pi_m_ne`'s
   `b_sr_pm*(pcm_aud_level − pcm_aud_level(-1))` **difference** leg, which spikes and dies by
   construction; and `s_bar = −theta_rer_com*pcom_bar` (`:2381`), the only object measured here
   that **jumps at impact**. `[inferred]`
4. ⚠ **DO NOT ADD MORE LEVEL/ANCHOR MACHINERY.** §1.-268 established that; this explains why.

## §5 A MEASUREMENT-METHOD FINDING WORTH KEEPING

⭐⭐ **A PEAK-AND-QUARTER STATISTIC CANNOT DISTINGUISH "WRONG SIGN" FROM "MISSING TRANSIENT".**
This leg has been read as a sign defect since at least §1.-211, and the certified path that settles
it has been on disk in `research/comparators/standard_shocks_2026-08-19/csv/` the whole time. ⇒ **when a leg
resists three faithful ports, read its PATH before porting a fourth thing.** The probe that did so
cost one MATLAB run and no battery.

⚠ **This is not a criticism of the battery's design** — one number per leg is what makes 136 legs
tractable, and `diff_legs` says so. It is an argument for reading the CSV when a single leg becomes
the reason a ladder has stalled.

---

# PART II — ⭐⭐⭐ **THE MISSING Q1 IMPULSE IS LOCATED: THE MINING VA DEFLATOR.** And the biggest certified impulse in this shock is a leg the battery scores as NULL.

## §6 THE LEG NOBODY SCORES

Reading **every** certified leg at impact — not just the one the ladder stalled on:

| leg | Q1 | Q2 | Q3 | Q4 | Q20 |
|---|---|---|---|---|---|
| `cpi_inflation_qtr_pp` | +0.1965 | +0.0381 | −0.0130 | −0.0246 | −0.0030 |
| ⭐ **`gdp_deflator_inflation_qtr_pp`** | **+1.1888** | +0.2688 | +0.0465 | −0.0028 | −0.0043 |
| `real_exchange_rate_pct` | −1.6435 | −1.5740 | −1.5878 | −1.6115 | −1.8899 |

⭐⭐⭐ **The GDP-deflator leg spikes `+1.1888` at Q1 — SIX TIMES the CPI leg every stage has been
staring at — and decays to zero by Q4. Same transient shape, much larger.** `[stated]`

⛔ **`shock_legs.m` scores it as `{'gdp_deflator_inflation_qtr_pp', '<NULL>', []}`**, on the stated
ground *"the twin's price host is the CPI (no VA deflator in the panel)"*. **Both clauses are now
false:** the AU_PQ SPLIT (§1.-256) made `AU_PQ_NM` the PAC host — `prices.mod`'s `AU_PRICE_PAC` is
literally `diff(log(AU_PQ_NM)) = …` — and put `AU_PQ_NM` in the panel. **§8.10's class: a
disclosure that a landed stage falsified.** `[stated]`

**Measured, with the twin's own ruled `piQ` substitute** (`100*diff(log(AU_PQ_NM))`, §1.-264(4)):

| | Q1 | Q2 | Q3 | Q4 | Q8 | Q16 |
|---|---|---|---|---|---|---|
| **CERT piQ** | **+1.1888** | +0.2688 | +0.0465 | −0.0028 | −0.0083 | −0.0064 |
| **TWIN subst** | **−0.0223** | −0.1011 | −0.1280 | −0.0802 | +0.1173 | +0.1140 |

## §7 ⭐⭐⭐ THE CAUSE, IN PRODUCTION'S OWN WORDS

```
au_pac.mod:2453   pi_Q_m = rho_pQm*pi_Q_m(-1)
                         + alpha_pQm*(dln_pcom + e_level - e_level(-1) + eps_tot_perm)
                         + alpha_pQm1*(dln_pcom(-1) + e_level(-1) - e_level(-2));
   // + eps_tot_perm: a permanent ToT shift durably lifts the mining VA deflator
```

⭐⭐⭐ **`pi_Q_m` READS `eps_tot_perm` DIRECTLY AND CONTEMPORANEOUSLY, AND PRODUCTION'S OWN COMMENT
SAYS SO.** That is exactly the shape of a Q1 spike that dies. The chain:

```
eps_tot_perm --> pi_Q_m (:2453) --> p_Qm_level (:2405, pure accumulator)
             --> pQ_level (:2115, the CES VA composite -- MINING slice) --> piQ (:2340)
```

⛔ **THE TWIN HAS NONE OF IT.** `pi_Q_m`, `p_Qm_level` and `piQ` are all **UNADJUDICATED**, and
`pQ_level` is pinned **SUBST → `AU_PQ`** — *the twin substitutes the CPI for the GDP deflator*.
Its `piQ` substitute is the **NON-MINING** deflator, which **cannot carry a mining price shock at
impact — by construction, not by calibration.** `[stated]`

## §8 PRICED — AND THE TWO HALVES COST VERY DIFFERENT AMOUNTS

| production eq | relation | blocker | cost |
|---|---|---|---|
| `pi_Q_m` (`:2453`) | UNADJUDICATED | **`NONE`** | ⭐ **one equation.** All three reads live: `AU_DPCOM`, **`AU_E_L` (since PHASE B)**, the shock |
| `p_Qm_level` (`:2405`) | UNADJUDICATED | `UPSTREAM:pi_Q_m` | ⭐ **one accumulator**, once the above lands |
| `piQ` (`:2340`) | UNADJUDICATED | `UPSTREAM:…share_Qag_nom,share_Qdw_nom,share_Qm_nom,share_Qnm_nom` | ⛔ **four ENDOGENOUS share equations** (`:2554-2557`), each reading sectoral output and `pQ_level` |
| `pQ_level` (`:2115`) | **SUBST → `AU_PQ`** | — | ⛔ **a standing ruling** — the twin uses the CPI |

New parameters `rho_pQm`, `alpha_pQm`, `alpha_pQm1`: **zero references in the twin**, so three
clean ports.

⇒ **STAGE 1 — `pi_Q_m` + `p_Qm_level` — IS TWO EQUATIONS AND FULLY UNBLOCKED**, and would be
**INERT by construction** (nothing reads them yet), which is the §1.-251 idiom PHASE C STEP 1 used.
⇒ **STAGE 2 — a live `piQ` — IS A REAL PROJECT** and collides with the `pQ_level → AU_PQ` SUBST
ruling. **It is a scoping decision, not a port.**

## §9 ⛔ WHAT I HAVE **NOT** ESTABLISHED — STATED PLAINLY

**I have not traced production's CPI Q1 spike to this chain, and I am not claiming it.** Production's
`pi_c` reads `pQ_level_nm` (**non-mining**) and `pi_m_ne`, not the mining deflator. The only route
from `piQ` into `pi_c` at Q1 is `pi_m_ne`'s `alpha_pm_ne*piQ`, worth roughly
`(1−rho_pc)·omega_pc·alpha_pm_ne × 1.1888 ≈ +0.005` — **about 2.5 % of the +0.1965 spike.**
`[inferred, arithmetic]` ⇒ **the CPI's own Q1 route is STILL OPEN.** Remaining contemporaneous
candidates inside `pQ_level_nm` (`:2211`): `(yhat_nm_dem/w_qn_nm)*b2_pQ`,
`gamma_ulc_nm*(dln_ulc − pibar_au)` and `gamma_uck_nm*dln_uc_k`.

⚠ **And a CORRECT ground for the NULL still exists, different from the stated one:** the twin has a
**non-mining VA deflator**, not a **GDP deflator**. ⇒ **fixing the disclosure is not the same as
scoring the leg**, and un-NULLing it would score a knowingly narrower object, add a 137th leg and
move every ratchet. **That is a decision for the principal, not a repair.**

## §10 WHAT THIS CHANGES

1. ⭐ **The largest certified impulse in this shock has never been scored**, and its NULL rests on
   a ground two landed stages falsified. **Even if the leg stays NULL, the disclosure must be
   corrected** — a false ground is how §1.-166 decay starts.
2. ⭐ **The ToT impulse's entry point into production's price system is now named**: `pi_Q_m`, one
   equation, blocker `NONE`, unblocked by PHASE B.
3. ⛔ **It does not follow that porting it fixes the CPI leg** (§9). Anyone who lands STAGE 1 should
   pre-register it as **INERT** and expect `0 legs moved`, exactly as PHASE C STEP 1 did.
