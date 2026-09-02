# FINDINGS — **STAGE 1 LANDED: PRODUCTION'S MINING VA DEFLATOR.** Two equations, inert by design, coverage 137 → 139.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: cea90047 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin AFTER: endo 348 (aux 68) | exo 119 | param 704 | mod_sha1 98cf4b46a72a | coverage 139/377 -->

**Prereg:** `PREREG_MINING_VA_DEFLATOR.md`. **Batteries:** `MQ1` (aborted on my own control) →
**`MQ2`** (the landing, 0 aborts) → `MQ3` (confirming).

---

## §1 WHAT LANDED

`au_pac.mod:2453` `pi_Q_m` and `:2405` `p_Qm_level` — the **mining VA deflator** and its level —
at `rho_pQm = 0.2226`, `alpha_pQm = 1.2194`, `alpha_pQm1 = −0.0265`, all PORTED via `pprod` and
asserted to 1e-12.

⭐⭐⭐ **WHY THIS OBJECT.** §1.-270 measured it as the twin's **missing ToT impact impulse**:
production's `pi_Q_m` reads **`eps_tot_perm` directly and contemporaneously**, and its own comment
says why — *"a permanent ToT shift durably lifts the mining VA deflator"*. The certified `piQ`
spikes **+1.1888 %/q @Q1** against the twin's non-mining substitute at **−0.0223**, because the
twin had **no mining VA deflator at all**.

| | result | prediction |
|---|---|---|
| dimension triple | `endo 348 (aux 68) \| exo 119 \| param 704` | **MQ-P1 exact on all four** |
| `PILOT GATE` | **ALL PASS** | MQ-P4 |
| legs | **136 IDENTICAL** | **MQ-P3 exact — inert by design** |
| Check **Z** | **28**, unchanged | MQ-P5 |
| Check **S** | **PASS** | MQ-P2 |
| coverage | **137 → 139/377 = 36.9 %** | MQ-P6 |
| `maximum_lag` / PF | **1**, PF variant still solves | MQ-P7 |
| controls | **MQ-C1..MQ-C8 ALL PASS** | — |

⭐ **The `+3` endogenous (not `+2`) was DERIVED AND PRE-REGISTERED, not discovered:** `pi_Q_m`
reads `AU_E_L(-2)`, a **second lag in a `maximum_lag 1` model**, so the preprocessor must mint one
auxiliary. It was the prediction I was least sure of and it landed exactly.

---

## §2 ⛔ INERT BY CONSTRUCTION — THE DESIGN, NOT A DISAPPOINTMENT

Nothing reads either object. The consumer is `pQ_level → piQ`, which needs **four ENDOGENOUS
VA-share equations** (`:2554-2557`) and collides with the standing **`pQ_level → AU_PQ` SUBST**
ruling — a scoping decision, not a port. This is §1.-251's idiom as PHASE C STEP 1 used it:
**land the family inert so the next stage's attribution is exact.**

⛔⛔ **AND `0 legs moved` IS ADMISSIBLE ONLY BECAUSE THE DIMENSION TRIPLE AND CHECK S SPOKE FIRST.**
On an inert stage the predicted result is **byte-identical to a dropped cherrypick** (§8.1). The
triple moved `345/67/119/701 → 348/68/119/704` exactly as predicted and Check S passed **before**
the legs were read.

⛔ **JUSTIFIED ON FIDELITY, NOT ON FIXING THE CPI LEG, AND THE PREREG SAID SO BEFORE THE BATTERY.**
§1.-270(6) records that production's CPI Q1 spike is **not** traced to this chain — the only Q1
route from `piQ` into `pi_c` is worth ≈ **2.5 %** of the +0.1965 spike. **Nothing here claims the
CPI leg improves, and nothing measured says it does.**

---

## §3 ⭐⭐ THE TWO BRIDGES — AND A DECLARATION COMMENT THAT IS WRONG

⭐ **`eps_tot_perm` has no carrier, and the substitution is an IDENTITY.** `mining.m:241-245`
established `eps_tot_perm == AU_PCOM_BAR − AU_PCOM_BAR(-1)` *"at every date, in every
simulation"*, forced by the container **forbidding one residual in two equations**. This stage
reuses it and deliberately does **not** read `res_AU_PCOM_BAR` — the forbidden second use.
**CONTROL MQ-C6** asserts the identity against `mining.m`'s own construction.

⚠⚠ **THE `100*` BRIDGE, AND THE COMMENT IT GUARDS IS WRONG ABOUT THE TWIN'S OBJECT.**
Production's `dln_pcom` / `pcom_bar` are **PERCENT**; the twin's `AU_DPCOM` / `AU_PCOM_BAR` are
**FRACTION** (`build_dbase.m:153` sets `AU_PCOM_L = log(pcom)`). ⛔ **But
`belief_core_decl.inc:38` annotates `AU_DPCOM // dln_pcom percent`** — that names **production's**
class, not the twin's. **A reader building a new equation from that declaration omits the bridge
and is 100× wrong.** `[stated]`

**Measured, so the bridge rests on a number rather than on either comment:**

| series | sd | class |
|---|---|---|
| `AU_DPCOM` | **0.0670** | **FRACTION** (percent would be ~6.7) |
| `AU_S_BAR` | 9.97545 | **PERCENT** — and `0.214 × 100 × 0.46614 = 9.975` **exactly**, which is that equation's own `100*` bridge reproduced |

**CONTROL MQ-C5** asserts `sd(AU_DPCOM) < 1.0` so that if the object is ever rebased to percent
this fires **before** the bridges silently become a 100× error. ⭐ **That is `CLAUDE.md`'s named
seam — *"implicit coefficient rescales are the seam that has caused repeated 100× errors"* —
caught by measurement rather than by reading a comment.**

⭐ **`AU_E_L` takes NO bridge:** the twin's `AU_E_L` equation already omits production's `100*` on
`s_gap` because `AU_S_GAP` is percent, so the two are the same class.

---

## §4 ⛔ BATTERY `MQ1` DIED ON MY OWN CONTROL, AND THE GUARD WAS RIGHT

```
prices STAGE 1: AU_PI_Q_M needs two lags of AU_E_L; first evaluable index is 2
```

I asserted the seed index satisfy `i0qm >= 3`. That is **neither necessary nor sufficient**: the
law needs `finqm(t) && finqm(t-1) && isfinite(eL(t-2))` — a **three-term condition** — and
demanding it of the *first-finite-input* index is the wrong instrument. **Fixed in the
CONSTRUCTION, not the assert** (§9): the launch index is now **derived from the law's own lag
depth**, and the seed is the quarter before the first evaluable one.

⭑ Cost one aborted battery, and caught a real defect in the seeding logic **before any wall was
tested**. ⚠ Per trap 63 the abort meant the restore could not be trusted to a `git checkout`, so
`MQ2` was a full battery from the fixed source.

---

## §5 ⭐ TWO SEEDING DECISIONS, BOTH AGAINST THE FAMILY'S DEFAULT

- **`AU_PI_Q_M` seeds at ZERO, not at `AU_PIBAR`.** `pi_Q_m` carries **no `pibar_au` anchor** — at
  rest its three drivers are zero and `pi_Q_m = rho*pi_Q_m(-1)`, so its SS is **0**. Seeding at
  `AU_PIBAR` (the `AU_PI_M_NE` / `AU_PI_IB` idiom) would inject a spurious **+0.63 %/q**.
- **`AU_P_QM_L` carries NO `(− AU_PIBAR + au_piss_au)` trending offset**, because `:2405` does
  not — unlike every other level in this family. Adding the family's usual one would inject a
  permanent **+0.625 %/q** drift into a level production leaves flat.
- ⇒ **launch-zero is correct here and §8.3's ECM-zero rule does NOT apply**: this level is not an
  error-correction target. **The rule was checked, not assumed to carry over.**

## §6 COVERAGE 137 → 139, DERIVED ROW BY ROW

Both rows are **PORT** on `coverage_map_pin.txt:102`'s **DIRECT-vs-INDIRECT** rule:
- `pi_Q_m`'s one PARTIAL input is `AU_E_L`, whose SUBST content is `AU_PQ_NM_CYC` — **which this
  equation does not read**, so the read is **INDIRECT** (the `p_fuel_aud_level` / `pcm_aud_level`
  precedent). Its other two inputs (`AU_DPCOM`, `AU_PCOM_BAR`) are **PORT** rows.
- `p_Qm_level` follows `p_M_ne_level` / `AU_P_M_L` / `AU_P_IB_L`, all pinned PORT while reading a
  non-PORT inflation rate — and **here the input IS PORT**, so the case is stronger than its
  precedent.

⭐ Derived from the rule **before** the battery, per §1.-264(7)'s lesson, not read off a summary.

## §7 POST-LANDING GUARDS — THREE FIRED, ALL ADJUDICATED

| guard | what it caught | resolution |
|---|---|---|
| **V** | *"2 LIVE parameters with NO provenance tag — a SILENT PORT until tagged"* | ⭐ **the guard was right.** My report printed all three on one line at 4 decimals; V requires **one tagged line per name at 10 decimals attached to the LIVE value**. STEP 1's idiom reused. |
| **T** | two new comment lines (`AU_E_L` run-order, `AU_PIBAR` absence) | both **TRUE**, adjudicated in `twin_claims_pin.txt` **with their reasons** |
| **U** | RDP dimension claim `quoted 345 vs live 348` | **exactly the D3 obligation the driver names.** `S02_overview.tex` → 348/280/119/704; Check **I** re-verified |

## §8 ⚠ A FLAKY GUARD, RECORDED RATHER THAN DISMISSED

`check_coverage.py` returned `CHECK C: FAIL (1 finding)` **twice today** — once inside `PC1R`'s
in-battery sweep **against a bit-identical model**, once immediately after a write to
`coverage_map_pin.txt` — and **PASSes on five consecutive re-runs** in both cases. **Both
occurrences were concurrent with a write to its own inputs.**

⇒ **A read race is the working hypothesis. The mechanism is NOT isolated and no pin was touched.**
⚠ A guard that fails intermittently can **mask a real failure or abort a good battery**, so this is
filed as an instrument defect to watch, not as noise. ⭑ It is the same class as §1.-244's Check H
(a guard whose behaviour nobody had characterised), reached from the opposite direction.
