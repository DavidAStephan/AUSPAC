# workflow_sep2.md — THE AUSPAC ENTRY POINT. **THE MINING VA DEFLATOR IS LANDED. THE OPEN QUESTION IS ITS CONSUMER.**

<!-- repo-head: b3f98b4e, tree DIRTY and UNCOMMITTED | written: 2026-09-02 (rewritten after C2B/C2BR)
     twin: endo 348 (aux 68) | exo 119 | param 704 | mod_sha1 98cf4b46a72a
     REGIME=0 | COVERAGE 139/377 = 36.9 % | register §1.-271
     ⚠ Check W FAILS BY DESIGN — the SEALED record, REFERRED UP. Not a defect to fix. -->

<!-- PRODUCTION model stamp (model_facts.py --stamp; its `repo-head` is the vintage of the
     EXPORTED MODEL OBJECT, not this file's head):
     model-sha1: 81152876c356c591092d579de017fe671ace2b20 | flags: REGIME=0 COMFX=0 OPS=0 -->

**Invoke in a NEW session:** *"read and implement research/workflow_sep2.md"*

> ⛔ **THIS IS THE ONE DRIVER.** `research/next_session_2sept.md`, `research/next_session.md` and
> `research/NEW_SESSION_PROMPT.md` are **pointers to this file**. There is exactly one, because
> **two prose drivers is how a ruling silently disappears** (§1.-244). **Do not create a fourth;
> rewrite THIS file at the end of your budget**, and if you rename it, reduce the old name to a
> pointer **in the same commit**.

---

# §0 ORIENTATION — READ IF YOU ARE NEW TO THIS REPO

**AUSPAC** is an Australian replication of the **FR-BDF / ECB-MC** family of semi-structural
**polynomial adjustment cost (PAC)** macro models, multi-industry, with a belief/expectations
layer. **MATLAB R2026a + Dynare 7.0. There is no R here.** Full conventions: `CLAUDE.md`.

| | what it is | status |
|---|---|---|
| `dynare/` | **PRODUCTION.** The monolith `au_pac.mod`, three regimes, the RDP | ⛔ **READ-ONLY.** A finding *about* it is a finding; an edit is out of scope |
| `dd_twin/` | the **TWIN** — production ported into an ECB-familiar `dd`/perfect-foresight structure | the active programme |

**Where truth lives:** model state ⇒ the **compiled model** (`python3 dynare/aux/model_facts.py`);
measurements ⇒ **the artefact the claim cites**; rulings ⇒ **`research/open project issues.md`**.
⚠ **Staleness is this project's dominant failure mode.** Every trap in §8 is a variant of it.

---

# §1 WHERE THINGS STAND — VERIFY BEFORE YOU TOUCH ANYTHING

⭐ **CHECK THIS TABLE FIRST. It costs ten minutes and it IS the work.** On 2026-09-01 a driver
shipped with a false §2 that a ten-minute measurement refuted (§1.-258(5)); on 2026-09-02 the
driver's own §3.1 **inference** was refuted by one line of the repo's own source (§1.-264(1)).
**Both were caught by reading the artefact instead of the summary. Do that.**

| | value | re-verify with |
|---|---|---|
| head | `b3f98b4e`. ⚠⚠ **TREE IS DIRTY AND NOTHING IS COMMITTED** — reports, register, driver and the `phase_c_2026-09-02/` deliverables. **The human commits.** | `git status && git log --oneline -5` |
| twin | `endo 348 (aux 68) \| exo 119 \| param 704 \| mod_sha1 98cf4b46a72a` | `python3 dd_twin/aux/check_repoint_readiness.py` |
| coverage | **139/377 = 36.9 %** | `python3 dd_twin/aux/check_coverage.py` |
| guards | **17 guards.** `X` 1 OPEN (`S4:beta_ct`, the CORRECT state); `Z` FAIL **28** (pinned by design); ⚠ **`W` FAIL — SEALED record, REFERRED UP, NOT A DEFECT** | `zsh dd_twin/aux/run_guard_sweep.sh` |
| battery | **`MQ3`, 0 ABORTS** (the confirming pass after STAGE 1 landed at `MQ2`). PILOT ALL PASS; BGP walls **0.013 / 0.022 / 0.020** | `dd_twin/MQ3.done` |
| PF | PHASE-0 and PHASE-2 **PASS**; `pf_monetary_irf` TIER-1 **PASS**; `pf_e2_e3` **ALL WALLS PASS** | `dd_twin/parity/pf_*_report.txt` |
| ratchets | **TOTALGAP 100, INSIDE 11** | `python3 dd_twin/aux/check_equivalence.py` |
| register | latest **§1.-271** | `research/open project issues.md` |

## 1.1 ⛔⛔ THE SENTENCES MOST LIKELY TO BE COPIED WRONG

- ✅ **PHASE C STEP 1 IS LANDED** (§1.-264): production's **seven-equation import-price block** is
  live — `AU_P_FUEL_AUD_L`, `AU_P_M_NE_STAR_L`, `AU_PI_M_NE`, `AU_P_M_NE_L`, `AU_P_M_E_STAR_L`,
  `AU_PI_M_E`, `AU_P_M_E_L`. Anything saying the twin has no import-price block is **stale**.
- ⛔ **IT IS STILL INERT.** `AU_PI_M` is **still a frozen varexo** — STEP 2 was reverted, so
  nothing outside the family reads it and **0 of 136 legs move** on it. That is the current state.
- ⛔⛔ **PHASE C STEP 2 HAS NOW BEEN BUILT AND REVERTED TWICE, FOR TWO DIFFERENT REASONS**
  (§1.-265 ORDERING, §1.-266 SIGN FLIPS). ⭐ **THE ORDERING HALF IS SOLVED AND PROVEN** — do NOT
  re-derive it, lift it from §3. **The second kill is a MODELLING result, and it changes the plan.**
- ⭐⭐⭐ **THE ONE SENTENCE THAT MATTERS: THREE FAITHFUL PRICE-BLOCK PORTS EACH MADE
  `eps_tot_perm/cpi_inflation_qtr_pp` WORSE, MONOTONICALLY** — `theta_rer` (§1.-263), the
  `AU_PI_M` composite (§1.-266), and the `pi_c` full port with production's own `b_ECM_pc`
  (§1.-268): `+0.0084 → −0.0096 → −0.0492 → −0.0747` against cert **+0.1965**.
  ⛔ **The "missing counterweight" hypothesis is REFUTED in all three forms, and an earlier
  version of §3 that told you to build a JOINT STEP 2+3 is WITHDRAWN.**
- ✅ **STAGE 1 IS LANDED** (§1.-271): production's **mining VA deflator** — `pi_Q_m` (`:2453`) and
  `p_Qm_level` (`:2405`) — is live. `endo 348 (aux 68) | exo 119 | param 704`, **COVERAGE 137 →
  139**, `PILOT ALL PASS`, **136 legs IDENTICAL**. ⛔ **INERT BY DESIGN** — nothing reads it yet;
  its consumer is `piQ`, which is §3.2a's open scoping question. ⛔ It is justified on **fidelity**,
  and **does NOT claim to fix the CPI leg** (§1.-270(6)).
- ⭐⭐⭐ **THE MISSING IMPULSE IS THE MINING VA DEFLATOR** (§1.-270): `gdp_deflator_inflation_qtr_pp`
  spikes **+1.1888 @Q1** — six times the CPI leg — and **the battery scores it `NULL`** on a ground
  the AU_PQ split falsified. `pi_Q_m` (`au_pac.mod:2453`) reads **`eps_tot_perm` directly**, and
  production's own comment says so. **Its blocker is `NONE`: one equation, unblocked by PHASE B.**
  ⛔ But it does **not** follow that it fixes the CPI leg — §3.2a says what is and is not proved.
- ⭐⭐⭐ **AND IT WAS NEVER A SIGN DEFECT** (§1.-269, measured): production is **+0.1965 @Q1,
  +0.0381 @Q2, then NEGATIVE from Q3 onward**. **The persistent disinflation is production's own
  behaviour and the twin already reproduces it** — what the twin lacks is a **one-quarter impact
  spike**, and the battery scores this leg by its **PEAK**, so a missing transient reads as a
  persistent sign error. ⭐⭐ **A peak-and-quarter statistic cannot tell "wrong sign" from
  "missing transient": when a leg resists three faithful ports, READ ITS PATH.**
- ⛔ **PHASE C NEEDED NO DATA AND STILL NEEDS NONE.** `pi_m_ne`/`pi_m_e` are model-determined.
- ⛔ **DO NOT RE-QUOTE "the composite's tail mean is +0.6456 vs pi_ss_au 0.625"** (§1.-265(7)).
  **It is a w=20 window and nowhere near it elsewhere** — 8/20/40q = **+0.8877 / +0.6456 / +0.2760**
  (§1.-266(8)). The SS claim is right for a **structural** reason instead: each leg puts
  `(1 − rho − alpha)` on `pibar_au`, and `w_m_ne + w_m_e = 1`.
- **R6 stands:** a PF path certifies **EXISTENCE only**, never parity or uniqueness.
- ⚠ **Check W is FAILING ON PURPOSE.** Do **not** "fix" it and do **not** unseal on your own
  initiative — §1.-257's protocol, driver §9. It is the principal's call.
- ⛔ **§1.-266(7)'s "five-companion `AU_PI_M` split" BLOCKER IS REFUTED** (§1.-267): the
  h-vectors are **data-independent** — `design2_mint.m` reads no `dbase`, runs before `AU_PI_M`
  exists, and reconciles to production's frozen literals at ~1e-19. **Do not re-scope it.**
  ⭐ The lesson: **membership is not provenance** — one `grep` of the consumer would have caught it.
- ⚠ **A `.done` row in a table is not a measurement.** §1's own `C2R` row was written while the
  battery was still running (§1.-266(10)). **`stat` the token before you quote it.**

## 1.2 ✅ NOTHING IS WAITING ON THE PRINCIPAL EXCEPT CHECK W

Every other blocker below is a scoping question you may answer yourself.

---

# §2 THE CEILING — A BRACKET, NOT A NUMBER

`research/coverage_ceiling_2026-09-01/FINDINGS_D3_THE_HONEST_CEILING.md`. **Do not restore the
"packet ceiling" framing.** An earlier driver conflated the **packet's yield** (which collapses)
with the **port's ceiling** (which does not); strict contamination is **refuted by 82 rows already
pinned PORT**.

- **floor — reached today: `137/377 = 36.3 %`**
- **HARD CEILING: `344/377 = 91.2 %`** — 33 rows can never be PORT by an existing written ruling
  (6 ruled seeds + 12 MINT + 15 DDFORM), with **no** propagation assumption.
- the realistic ceiling sits below that and **is not computable** — ~120 unadjudicated
  **per-equation** judgements.

⭐ **THE ADJUDICATION RULE** (`coverage_map_pin.txt:102`): a **DIRECT** read of a ruled substitute
demotes; an **INDIRECT** one does not. ⚠ **APPLY IT ROW BY ROW, NOT FROM A SUMMARY.** On
2026-09-02 a prereg predicted "coverage unchanged" from the driver's phrase *"PARTIAL at best"*;
the rule applied properly gave **+3**, and the wrong prediction would have made a correct result
look like a failure (§1.-264(7)).

## 2.1 FINAL SHAPE, AND THE EXIT TEST

**FINAL SHAPE = every remaining disclosed defect is CLOSED or RULED, and every frozen state is
LIVE or RULED PERMANENT — with coverage reported as whatever it happens to be.**

**Judge a stage by what it closes, not by the count**, and by **what it measures**: three reverted
stages (§1.-259, §1.-263, §1.-265/-266) each produced a finding worth more than the code.

**The exit test — eight parts, all mechanically checkable:**
1. `PILOT GATE: ALL PASS` and all three BGP walls pass.
2. Guard sweep: every failure **adjudicated in its pin with a reason**; none silenced.
3. Check **F**: every frozen state is LIVE or carries an EXPECTED verdict naming its milestone.
4. Check **X**: zero OPEN, or each OPEN carries a ruling.
5. Check **Z**: every DEFECT row carries a written, **true** verdict.
6. `pf_monetary_irf` / `pf_e2_e3` / `pf_gates_twin` tokens each PASS or carry a named miss.
7. The RDP's twin sections quote live numbers (Check U green).
8. `research/open project issues.md` has an entry for every ruling the session made.

---

# §3 ⭐⭐⭐ DIAGNOSED, AND THE NEXT STAGE IS PRICED. **START AT §3.2a.**

## 3.0 ⭐⭐⭐ THE RESULT THAT INVALIDATED THE PREVIOUS PLAN — READ THIS BEFORE ANYTHING ELSE

An earlier version of this very section told you to build a **joint STEP 2+3**, on §1.-263's
reasoning that `theta_rer` failed for want of an **import-price counterweight**. ⛔ **That premise
is refuted. Three independently faithful ports of production's own price block each made the
acceptance leg WORSE, monotonically in how much of the block is present:**

`eps_tot_perm/cpi_inflation_qtr_pp`, certified **+0.196527 @Q1**:

| state | twin | \|err\| | register |
|---|---|---|---|
| baseline | **+0.008374** | 0.1882 | — |
| `theta_rer` alone | **−0.009584** | 0.2061 | §1.-263 |
| `AU_PI_M` composite alone | **−0.049199** | 0.2457 | §1.-266 |
| `pi_c` full port (EC + object repoint) | **−0.074653** | **0.2712** | §1.-268 |

⇒ **THE "MISSING COUNTERWEIGHT" HYPOTHESIS IS REFUTED IN ALL THREE OF ITS FORMS.** The third
attempt used production's **own** `b_ECM_pc` on production's **own** star level and still made it
worse. **Adding more of production's price block does not converge on production's answer.**
⛔ **A fourth port chosen without §3.2's measurement is a fourth revert.**

## 3.1 ⭐⭐⭐ THE ANSWER — MEASURED 2026-09-02 BY THE ToT IMPULSE PROBE (§1.-269)

**§3.2 used to specify a measurement. It has been RUN. This is what it found.**

`eps_tot_perm/cpi_inflation_qtr_pp`, certified, REGIME 0, from
`research/standard_shocks_2026-08-19/csv/eps_tot_perm.csv`:

| | Q1 | Q2 | Q3 | Q4 | Q5 | Q8 | Q16 | Q20 | Q40 |
|---|---|---|---|---|---|---|---|---|---|
| **CERT %/q** | **+0.1965** | +0.0381 | **−0.0130** | −0.0246 | −0.0245 | −0.0140 | −0.0048 | −0.0030 | +0.0014 |
| **TWIN %/q** | −0.0050 | −0.0254 | −0.0443 | −0.0459 | −0.0286 | +0.0480 | +0.0899 | +0.0542 | −0.0230 |

⭐⭐⭐ **PRODUCTION'S RESPONSE IS A ONE-QUARTER POSITIVE SPIKE AND IS NEGATIVE FROM Q3 ONWARD.**
⇒ **THE PERSISTENT DISINFLATION THREE STAGES TRIED TO ELIMINATE IS PRODUCTION'S OWN BEHAVIOUR,
AND THE TWIN ALREADY REPRODUCES IT.** The twin lacks the **transient Q1-Q2 spike** and adds a
**spurious positive hump at Q7-Q20**. ⚠ The twin row is UNNORMALISED — signs and turning points
only; the normalised battery run agrees on shape (`+0.008374 @Q15`).

⛔⛔ **WHY IT READ AS A SIGN DEFECT FOR THREE STAGES.** The battery scores each leg by its **PEAK
and PEAK QUARTER** (`+0.196527 @Q1` vs `+0.008374 @Q15`), so a twin missing a **one-quarter
spike** reads as a **sign error on a persistent response**. **It is not one**, and **nothing in
the battery compares the two PATHS for this leg.**

⭐⭐ **THE METHOD RULE THAT FALLS OUT OF IT: A PEAK-AND-QUARTER STATISTIC CANNOT DISTINGUISH
"WRONG SIGN" FROM "MISSING TRANSIENT". WHEN A LEG RESISTS THREE FAITHFUL PORTS, READ ITS PATH
BEFORE PORTING A FOURTH THING.** The CSV that settles this has been on disk since 2026-08-19; the
probe cost one MATLAB run and no battery.

## 3.2 ⛔ WHAT THE PROBE ALSO REFUTED — THERE IS NO SINGLE BROKEN OBJECT

The probe's headline measurement looks like a smoking gun and **is not one**:

```
AU_PCM_F_L   @Q1 = +0.000000   ... and +0.000000 at Q2..Q40, EXACTLY
AU_E_L       @Q1 = -18.400050
AU_PCM_AUD_L @Q1 = -18.400050   == AU_E_L to the last digit, at every horizon
AU_PI_M_NE   @Q1 = -10.110300
```

The twin's commodity-price-in-AUD is **only the exchange rate wearing a commodity price's name**
under this shock, so a commodity boom enters every leg reading it as a **price FALL** — which is
why `AU_PI_M_NE` collapses **−10.11 at impact** and why §1.-268's CPI repoint drove CPI down.

⛔ **BUT THE TWIN IS FAITHFUL THERE.** The twin's `AU_DPCOM` (`mining.mod:324`) and production's
`dln_pcom` (`au_pac.mod:3083`) are **the same autonomous AR(1)** in the US output gap and China IP
gap — **neither reads `pcom_bar` or its shock** — and production's `pcm_f_level` (`:2620`) reads
`dln_pcom(-1)` exactly as `AU_PCM_F_L` (`mining.mod:467`) reads `AU_DPCOM(-1)`. ⇒ **`pcm_f_level`
is INERT to `eps_tot_perm` IN PRODUCTION TOO.** **No cheap fix exists. Do not go looking for one.**

## 3.2a ⭐⭐⭐ **ANSWERED (§1.-270): THE MISSING Q1 IMPULSE IS THE MINING VA DEFLATOR**

§3.2a used to ask *"what in production produces a +0.1965 spike at Q1 that is gone by Q3?"*
**It has been answered by reading EVERY certified leg at impact instead of the one that stalled.**

| leg (`eps_tot_perm`) | Q1 | Q2 | Q3 | Q4 |
|---|---|---|---|---|
| `cpi_inflation_qtr_pp` | +0.1965 | +0.0381 | −0.0130 | −0.0246 |
| ⭐ **`gdp_deflator_inflation_qtr_pp`** | **+1.1888** | +0.2688 | +0.0465 | −0.0028 |
| twin's ruled `piQ` substitute | **−0.0223** | −0.1011 | −0.1280 | −0.0802 |

⛔⛔ **AND THE BATTERY SCORES THAT LEG AS `NULL`.** `shock_legs.m` has
`{'gdp_deflator_inflation_qtr_pp', '<NULL>', []}` on the ground *"the twin's price host is the CPI
(no VA deflator in the panel)"* — **both clauses falsified by the AU_PQ SPLIT** (§1.-256):
`AU_PRICE_PAC` **is** `diff(log(AU_PQ_NM))` and `AU_PQ_NM` **is** in the panel. **§8.10's class,
sitting in the INSTRUMENT where no prose sweep reaches it.**

### THE CAUSE, IN PRODUCTION'S OWN COMMENT

```
au_pac.mod:2453  pi_Q_m = rho_pQm*pi_Q_m(-1)
                        + alpha_pQm*(dln_pcom + e_level - e_level(-1) + eps_tot_perm) + ...
   // + eps_tot_perm: a permanent ToT shift durably lifts the mining VA deflator
```

⭐⭐⭐ **The shock enters the mining VA deflator DIRECTLY AND CONTEMPORANEOUSLY** — exactly the
shape of a Q1 spike that dies. Chain: `pi_Q_m` → `p_Qm_level` (`:2405`, pure accumulator) →
`pQ_level` (`:2115`, the CES VA composite's **mining** slice) → `piQ` (`:2340`).

⛔ **The twin has none of it.** `pi_Q_m`, `p_Qm_level`, `piQ` are all **UNADJUDICATED**;
`pQ_level` is pinned **SUBST → `AU_PQ`** (the twin substitutes the **CPI** for the GDP deflator).
Its `piQ` substitute is the **NON-MINING** deflator, so it **cannot carry a mining price shock at
impact — by construction, not calibration.** ⇒ this sits **upstream of every leg** §1.-263/-266/-268
tried to port, which is why all three failed.

### ⭐ PRICED — AND THE HALVES COST VERY DIFFERENTLY

| | relation | blocker | cost |
|---|---|---|---|
| `pi_Q_m` | UNADJUDICATED | **`NONE`** | ⭐ **one equation**; reads `AU_DPCOM`, **`AU_E_L` (PHASE B)**, the shock — all live |
| `p_Qm_level` | UNADJUDICATED | `UPSTREAM:pi_Q_m` | ⭐ **one accumulator** once the above lands |
| `piQ` | UNADJUDICATED | the four `share_Q*_nom` | ⛔ **four ENDOGENOUS share equations** (`:2554-2557`) |
| `pQ_level` | **SUBST → `AU_PQ`** | — | ⛔ **a standing ruling** |

`rho_pQm` / `alpha_pQm` / `alpha_pQm1`: **zero twin references** — three clean ports.

⇒ ✅ **STAGE 1 IS LANDED (§1.-271, battery MQ2/MQ3)** — `pi_Q_m` + `p_Qm_level`, INERT BY
CONSTRUCTION** (nothing reads them yet) — the §1.-251 idiom PHASE C STEP 1 used. **Pre-register it
as inert, expect `0 legs moved`, and read the dimension triple and Check S BEFORE the legs**
(§8.1): on an inert stage the predicted result is byte-identical to a dropped cherrypick.

⛔ **STAGE 2 = a live `piQ` is a REAL PROJECT** and collides with the `pQ_level → AU_PQ` SUBST
ruling. **A scoping decision for the principal, not a port.**

### ⛔ WHAT IS *NOT* ESTABLISHED — DO NOT OVER-CLAIM THIS

**Production's CPI Q1 spike has NOT been traced to this chain.** `pi_c` reads `pQ_level_nm`
(**non-mining**) and `pi_m_ne`, not the mining deflator; the only Q1 route from `piQ` into `pi_c`
is `pi_m_ne`'s `alpha_pm_ne*piQ`, worth ≈ **+0.005**, about **2.5 %** of the +0.1965 spike.
⇒ **the CPI's own Q1 route is STILL OPEN.** Remaining contemporaneous candidates inside
`pQ_level_nm` (`:2211`): `(yhat_nm_dem/w_qn_nm)*b2_pQ`, `gamma_ulc_nm*(dln_ulc − pibar_au)`,
`gamma_uck_nm*dln_uc_k`. **Landing STAGE 1 is justified on fidelity, NOT on fixing the CPI leg.**

⚠ **And a CORRECT ground for the NULL still exists**, different from the stated one: the twin has a
**non-mining VA deflator**, not a **GDP deflator**. **Correcting the false ground is required
either way**; un-NULLing the leg would score a knowingly narrower object, add a **137th leg** and
move every ratchet — **the principal's call.**

## 3.3 ⚠ THE TRADE-OFF ANY FUTURE STAGE MUST DECLARE

The same three changes that ruin the ToT→CPI leg **monotonically repair** the standing
`eps_pibar_au/policy_rate_ann_pp` sign miss: baseline **−0.055211** (37 % of cert) → §1.-266
**+0.073137** (49 %) → §1.-268 **+0.137017**, error **0.0135**, **91 % of certified**.
⇒ **the twin's CPI chain binds both, and they pull in OPPOSITE directions.** A stage must say
which side it is buying. ⛔ Not a claim of cause — each stage changed three things at once.

## 3.4 ✅ WHAT IS BUILT, VERIFIED AND LIFTABLE — DO NOT RE-DERIVE ANY OF IT

- ⭐ **The STEP 2 reordering** (equation in `imports.mod`, history in `prices.m` upstream of its
  consumers): `WALL 1` `2.941e-01 → 6.708e-09`. Recipe in §1.-266(11) and §1.-268.
- ⭐ **The `pi_c` construction**: `p_C_star_level`, `p_C_level`, the `b_ECM_pc` leg, the
  `AU_PI_M` → `AU_PI_M_NE` repoint, with **CC-1..CC-9 ALL PASS** and the EC disequilibrium exactly
  **0.000e+00** at launch. **The construction is sound; the economics refused it.**
- ⭐ **`AU_P_C_L` takes the ECM-ZERO-AT-LAUNCH base**, not the family launch-zero (§8.3).
- ⭐ **The `theta_rer` fold** (`AU_RER_PQ_GAP`, `au_pq_rer`, the `/100` bridge, the PAC-grammar
  proof) in `research/e_level_2026-09-01/PREREG_PHASE_C0_THETA_RER.md` §5-§8.

## 3.5 ⭐ A STANDING FIDELITY FINDING, INDEPENDENT OF ALL OF THE ABOVE

**The twin's CPI reads the WRONG IMPORT OBJECT.** Production's `pi_c` (`au_pac.mod:3063`)
multiplies `omega_pc` by **`pi_m_ne`**; the twin's `AU_CPI` multiplies `au_pc_omega` by the
**composite `AU_PI_M`**, still a frozen varexo — so 21.62 % of the twin's core CPI weight moves on
nothing. **The mismatch is NARROW and that is why it reads as an error, not a convention:**
production's `pi_ib` (`:3067`) and `pi_ih` (`:3070`) *do* read the composite and the twin's
`AU_PI_IB` correctly follows them. ⛔ **Real, and it must NOT be landed alone** — §1.-268 measured
that it moves the acceptance leg the wrong way.

---

# §4 THE REST OF THE LADDER

## ⛔ PHASE C STEP 3 (`theta_rer`) HAS MOVED — IT IS NOW PART OF §3's JOINT STAGE

It is **no longer a separate rung**. §1.-263 and §1.-266 measured that `theta_rer` alone and
`pi_m` alone flip the same leg the same way, so they are scoped together in §3. The lift-verbatim
material stays in `research/e_level_2026-09-01/PREREG_PHASE_C0_THETA_RER.md` §5-§8.

## PHASE E — `pi_ih`. ⛔ **A FULL PORT, NOT A "DROPPED LEG"**

There is no `AU_PI_IH` at all; `pi_ih` is `UNADJUDICATED`, blocker
`UPSTREAM:p_IH_level,p_IH_star_level,piQ`. Needs `AU_PI_IH`, `AU_P_IH_L`, `AU_P_IH_STAR_L` at
`rho_pih = 0.356`, `beta_pih_m = −0.0318` (**negative** — a sign no magnitude gate catches),
`omega_pih = 0.9626`, `b_ECM_pih = 0.07`. ⭐ STAGE A's `AU_P_QNM_L` is exactly what
`AU_P_IH_STAR_L` needs, so the marginal cost is **one equation plus one accumulator**.
⭐⭐ **AND STEP 1 SETTLED ITS OPEN DECISION:** `alpha_pih = 0.256` is live and material, and PHASE C
STEP 1 already ruled the `piQ` substitution — **`100*diff(log(AU_PQ_NM))`, non-mining VA inflation,
the narrower of the two** (§1.-264(4)). **Reuse that ruling; do not reopen it.**

## PHASE F — THE REST OF THE TRADE-PRICE FAMILY

`p_X_star_level` (`au_pac.mod:3074`), `p_X_level` (`:3077`) and `pi_x` (`:3080`) read `piQ` and `p_oil_aud_level`.
⭐ `p_oil_aud_level = p_oil_usd_level + e_level` (`:2653`) — **the twin has `AU_P_OIL_USD_L`
(`mining.mod:445`) and `AU_E_L`**, so this is the same shape as STEP 1's `AU_P_FUEL_AUD_L` and
should be cheap. Regenerate the inventory and **read the blocker column** before scoping.

## PHASE D — STANDING WORK, NO PERMISSION NEEDED

- **D1. `S4:beta_ct` — scoped and MAPPED, not executed.** ⚠⚠ Read `twin_structure_pin.txt` first:
  `AU_HH_YPOT` is built from **potential output, a capacity trend and `AU_G`** — **none of them
  consumption** — and `AU_G` error-corrects to a **supply-side** target, so it sits **outside** the
  fiscal loop. ⇒ **the only feedback path is the long, slow capital chain.** A de-drift probe
  perturbs a channel reaching the 15.4× fiscal amplifier only via the capital stock: **a null is
  weak evidence and a positive needs its transmission shown. Design it to discriminate or it costs
  two batteries and settles nothing.** ⭑ One mechanism is largely refuted (`w_nm_g = 0.577098`
  leaves `AU_HH_YPOT` comfortably positive). ⛔ **`beta_ct` stays ZERO and Check X stays OPEN until
  measured.**
- **D2. The 28 Check Z DEFECTs — EIGHT corrected, SIX of them FALSE about the live model.**
  ⭐ **THE PATTERN TO GREP FOR IN THE REMAINING TWENTY: a verdict saying *ABSENT* where the truth is
  *DOMINATED*, *SUBSTITUTED* or *WEAK*.** The model to copy is `eps_g/business_investment_pct` —
  *"the accelerator DOMINATES its weak rate channel"*, a relative-strength claim **citing a
  measurement**. ⚠ Where no measurement exists, **say so** rather than inventing a cause.
- **D3. The RDP.** Check U is green; keep it that way — the dimension triple appears in
  `documentation/rdp/sections/S02_overview.tex` and **goes stale on every stage that lands.**

---

# §5 PROTOCOL

**One stage at a time. ONE MATLAB AT A TIME.** Batteries in the background, polling the `.done`
token — **ABORT lines first, then the `[mm-dd HH:MM]` STAMPS.**

⚠⚠ **A `.done` FILE IS NOT PROOF THIS RUN PRODUCED IT.** `stat` the token against `date`.
⚠ **`pgrep -f "run_step.sh <TAG>"` MATCHES YOUR OWN MONITOR SHELL.** Poll the `.done` mtime.
⚠ **A REPORT OLDER THAN THE BATTERY DID NOT RUN IN IT.** Check every stamp.
⭐ **AND THE FASTEST REAL CHECK IS A TOKEN DIFF AGAINST THE LAST GREEN BATTERY:**
```
diff <(sed -E 's/\[[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}\]/[S]/' dd_twin/C2R.done) \
     <(sed -E 's/\[[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}\]/[S]/' dd_twin/<NEW>.done)
```
On 2026-09-02 this reduced a whole landing battery to **two lines** — the dimension triple and
Check W — which is what made "nothing else regressed" a **measurement** rather than an impression.

**Any edit to `blocks/`, `data/`, `simulation/` or `twin_baseline`** ⇒ **full battery + coherence
probe + `diff_legs` against a BEFORE snapshot + the full guard sweep.** A `run_step.sh` is
**~12 min**; **budget for three** — the first two find your own mistakes. (2026-09-02 spent four
across two stages, one of which reverted.)

⭐ **BEFORE SPENDING A BATTERY — COMPILE-CHECK THE BLOCK AND SYNTAX-CHECK THE `.m`:**
```
cd dd_twin/blocks && matlab -batch "addpath('<dynare>/matlab'); dynare('prices','nopreprocessoroutput','notime')"
matlab -batch "r=checkcode('dd_twin/blocks/prices.m','-string'); disp(r)"
```
⭐ **AND READ THE PREPROCESSOR'S "not used in the model" WARNING** — a new parameter appearing
there means no equation reads it. On 2026-09-02 its **absence** was the first evidence STEP 1's
ten parameters were live.
⛔⛔ **NEITHER PROVES THE EQUATION REACHED THE JOINT MODEL — see §8.1.** `build_joint` reads the
**cherrypicked artefact**, which only the block's `.m` regenerates.

⚠ **Trap 63:** `dd_twin/data/dbase_updated.mat` can be TRUNCATED by a single-block check **and by
a mid-pilot abort**, and it is **gitignored**, so `git status` stays clean. ⇒ **after any
single-block check OR any aborted/killed battery, a `git checkout` is NOT enough — run a full
battery.** (Paid again on 2026-09-02 when `C2A` was killed mid-run.)

**Preserve at every landed commit:** PILOT ALL PASS · the three BGP walls · the guard sweep with
every failure adjudicated · `Z`'s set not growing unadjudicated · `X` justified · **TOTALGAP/INSIDE
at 100/11**.

**Every new document** opens with `python3 dynare/aux/model_facts.py --stamp`.

**At budget end:** rewrite **this file** from the state you actually leave, update evidence packs
**by ADDENDUM not by edit**, update MEMORY, and **commit + push per LANDED stage, on the green
state, with the register entry in the same commit.** ⭐ **Leave the next session a file whose §1 is
true.**

---

# §6 HOW TO RUN A STAGE — THE PREREG DISCIPLINE

⭐ **PREREG FIRST, BEFORE ANY EDIT** — `research/<topic>_<date>/PREREG_*.md` with a `model-sha1`
stamp, **predictions with bands in the units the instrument reports**, explicit **kill clauses**,
and **at least one control that can be SEEN TO FAIL**.

⚠⚠ **CHECK YOUR CONTROL CAN ACTUALLY SEE THE THING IT TESTS.** Trace it to the line that computes
its verdict. ⭐⭐ **2026-09-02 gave this a sharper form:** STEP 1's `C1-C2` checked an accumulator
law **only over the range its own loop had just written**, so it was **silent at exactly the two
indices that were wrong** — it PASSED while **Check H FAILED on the same two objects**.
⇒ **A CONTROL THAT CAN ONLY SEE THE REGION IT WROTE IS NOT A CONTROL.** Sweep the whole series.

⚠⚠⚠ **AND CHECK THAT A CONFIRMED PREDICTION HAS ONLY ONE EXPLANATION.** A control once predicted
*"0 of 136 legs move"* and **got exactly that, for the wrong reason** — the equations were **absent
from the joint model** (§1.-258(3)). **Ask what else would produce this number.**

⛔⛔⛔ **AND HONOUR YOUR OWN KILL CLAUSE.** §1.-263 built a faithful port, measured it working, and
**reverted it** on a clause written before the data. §1.-265 reverted on `PILOT GATE: FAIL` without
argument. ⭐⭐ **§1.-266 IS THE SHARPEST CASE YET, BECAUSE THE ESCAPE HATCH WAS OPEN:** the stage
moved **60 legs CLOSER to certificate and 55 further**, and flipped **three** signs toward cert as
well as three away — a "net positive, ship it" reading was genuinely available. **The clause says
ANY leg flipping AWAY, not a net count.** ⇒ **A NEAR-BALANCED RESULT IS NOT A LICENCE TO
ADJUDICATE; it is exactly the case the clause was written for.** **Adjudicating past your own kill clause — especially on a SIGN FLIP — is the move §G
forbids.** A stage that trips a stopping condition is **REVERTED, NOT SHIPPED, and the ladder
CONTINUES.** The one case that ends the session: **the revert does not restore the green state.**

⭐ **A REVERT IS NOT A DEAD END — IT IS A DIAGNOSIS.** PHASE B aborted (`PHB1`), was diagnosed, and
landed next battery (`PHB2`). STEP 2 died on an **ordering** defect that is now fully specified in
§3.3. **Diagnose, then rebuild; do not abandon.**

**Snapshot `dd_twin/parity/equivalence_legs.csv` before any edit** and `diff_legs.py` against it.
⛔ **Expect guards to fire. Each is right to.** Across 2026-09-01/02, Checks **S, F, T, V, U, C, H**
and **Z** each caught a real defect in a stage's own work. **Adjudicate in the pin with a reason —
and where the guard is right, FIX THE CONSTRUCTION, NOT THE PIN** (§1.-264(5)).

---

# §7 COMMANDS

```
zsh dd_twin/aux/run_guard_sweep.sh                        # 17 guards, the list is in CODE
zsh dd_twin/run_step.sh <TAG>                             # full battery + coherence + sweep (~12 min)
matlab -batch "run('dd_twin/probes/run_pf_battery.m')"    # the PF half alone
zsh dd_twin/run_block_check.sh <block> <TAG>              # ⚠ then a full run_pilot (trap 63)
python3 dd_twin/aux/diff_legs.py <before.csv>             # snapshot equivalence_legs.csv FIRST
python3 dd_twin/aux/make_coverage_inventory.py            # regenerate; then read the blocker column
python3 dd_twin/aux/check_cherrypick.py --negative        # replays the real A1A2 defect
python3 dynare/aux/model_facts.py --stamp                 # front matter for a new doc
python3 dynare/aux/model_facts.py <param>                 # PRODUCTION values — never grep the .mod
```

⚠ **MATLAB is not on PATH:** `/Applications/MATLAB_R2026a.app/bin/matlab`.
⚠ **Dynare:** `addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab')`.
⚠ **MATLAB segfaults at TEARDOWN after a PF run** (§1.-66) — **the exit code is not the verdict;
the report token is.**

---

# §8 TRAPS — `research/TRAPS_dd_twin.md` 1-66, PLUS THESE

**§8.1 ⭐⭐⭐ RULE 15: A NEW EQUATION'S NAME MUST GO IN THE BLOCK'S CHERRYPICK LIST IN THE SAME
EDIT.** Paid **three** times in `prices.m` alone. Omitted, `aggregate()` resolves the name
**EXOGENOUS-FROM-DBASE** — or drops it **entirely** if nothing reads it — and **every wall passes**
while `diff_legs` reports the *expected* `0 legs moved`. ⇒ **after adding any equation, read the
dimension triple and Check S BEFORE you read the legs.** ⭑ `prices.m`'s **CONTROL A-C7 / C1-C7** is
the local pattern: assert the name is in the `.mod` **and** in the cherrypick list, in the block,
before a battery is spent. ⭐ **This matters MOST for a deliberately inert stage**, whose predicted
result is byte-identical to the failure mode.

**§8.2 ⭐⭐⭐ CHECK THE BASE, NOT JUST THE NAME — SET MEMBERSHIP IS NOT COMMENSURABILITY.** PHASE B
was scoped by verifying every object `e_level` reads **exists**. All did. The port still aborted,
because `AU_S_BAR` sat on a **raw-log base 72.69 pp** off production's SS. ⭐⭐ **STEP 1 hit the same
class from a new angle:** production's SS sets `p_M_ne_star_level = p_M_ne_level = 0`, but PHASE B's
anchor error-corrects `AU_PCM_AUD_L − AU_PQ_NM_CYC` to **`AU_S_BAR`, not zero** — so a launch-zero
seed would have injected a **constant into an ECM**. ⛔ **A base error is invisible to every
DIFFERENCE-reading consumer**, so it sits for months and surfaces at the first **level**-reader.

**§8.3 ⭐⭐ THE TWIN HAS *THREE* LEVEL CONVENTIONS, NOT TWO.** **Launch-zero** for price-level
accumulators (`AU_P_M_L`, `AU_P_IB_L`, `AU_P_QNM_L`); **`au_pcom_norm`** for commodity levels
(`AU_S_BAR`, `AU_NFA_BAR`, `AU_REV_RES_GAP`); and ⭐ **ECM-ZERO-AT-LAUNCH** for a level that is an
error-correction **target** (`AU_E_L`, and now `AU_P_M_NE_L` / `AU_P_M_E_L`). ⛔ **An equation
carrying an ECM term needs the base that puts its TARGET right, which is not its family's.**

**§8.4 ⭐⭐⭐ A RESIDUAL-FREE IDENTITY HAS NOTHING TO ABSORB A FABRICATED QUARTER.** Where a law
cannot be evaluated, the history must be **NaN — never a carried-forward or flat-filled value**.
STEP 1 shipped both and Check H caught them at **exactly two indices** (a pre-launch flat-fill and a
carried terminal NaN). ⭑ `AU_P_M_L`/`AU_P_IB_L` look like a counter-example and are not: their
driver is finite in every quarter, so their carry branch never runs.

**§8.5 ⭐⭐⭐ MECHANICAL ORDERING — AND IT KILLED A STAGE ON 2026-09-02.** A `set_param_value` loop
runs **after** `dynare()`; a report block sits **inside** its `fopen`/`fclose` window.
⭐⭐ **THE EXPENSIVE FORM: a variable captured ONCE into a local (`Mp = dbase.AU_PI_M.data`, line
328) does not see a later `dbase` write.** Any stage that **replaces a series another block already
consumed** must move the *write* **upstream of every consumer**, not merely add it somewhere. **Map
the consumers by grepping `dbase.<NAME>` across all blocks before you write.**

**§8.6 ⭐⭐⭐ THE LHS OF ANY EQUATION BOUND FOR THE JOINT MODEL MUST BE A BARE VARIABLE OR A BARE
`diff`/`log` OF ONE.** `aggregate.m:348` splits on `{'diff','log','(',')','+','-','*','/'}` and
demands one token, so `100*diff(log(X))` yields `{'100','X'}`. **Scale factors go on the RHS.**

**§8.7 ⭐⭐⭐ A PAC EQUATION'S ADDITIVE PART TAKES ONLY `<one parameter>*<one variable>`.** Anything
else is *"Unsupported expression in PAC equation"*. **Fold it into its own variable** and put the
bridge inside the fold's definition. ⭑ Ordinary (non-PAC) equations are **exempt** — STEP 1's seven
carry multi-term RHS legs freely.

**§8.8 ⭐⭐ RENAMING BEATS PINNING WHEN A CLEAN NAME EXISTS.** `dyn_ols` resolves parameter names by
**substring** (Check D). ⛔⛔ **PRODUCTION'S OWN NAMES CAN COLLIDE WITH EACH OTHER:** `b_sr_pm` is a
substring of `b_sr_pm_e`, and `beta0_pm` of `beta0_pm_e` — ported verbatim, the energy leg's
constants would be unreachable. ⭐ **Sweep the LIVE parameter list in BOTH directions
mechanically** (STEP 1's `C1-C6`), never by eye.

**§8.9 ⭐⭐ A NEW LEG CAN BE LIVE IN ITS EQUATION AND MOVE NO IRF — DIFFERENT CLAIMS.** And an
INERT-BY-DESIGN stage is a legitimate design (§1.-251): it makes the *next* stage's attribution
exact. **But never let "0 legs moved" stand as evidence without first proving the equation is in
the model** (§8.1).

**§8.10 ⭐⭐ A PIN THAT OUTLIVES ITS CLAIM IS THE §1.-166 DECAY THE GUARDS EXIST TO CATCH.** ⚠ And
**verify before pruning**. ⭐ **Prose in a block REPORT decays the same way** — `imports.m` carried
*"no ENERGY import twin ... one aggregate twin series"* which STEP 1 made false. **Grep your own
block reports for claims your stage just falsified.**

**§8.11 ⚠ THE OLD ONES THAT STILL BITE.** **56** build regexes by concatenation, never `sprintf`;
write MATLAB through a *quoted* shell heredoc. **35/41** a block compiles against its OWN `.mod` —
a foreign read needs a `varexo` declaration in the reading block **even though its owner
cherrypicks it**. **40** two unit classes (percent vs fraction), every bridge **visible**.
**58** a guard that refuses your port **is the finding**.

---

# §9 NON-NEGOTIABLES

Mark every claim `[stated]` / `[inferred]` / `[assumed-absent]`, and **do not let an inference wear
a measurement's confidence.**

⛔ **`dynare/` IS READ-ONLY.** ⛔ **Closed items stay closed** (register §5): `theta_cost=0`,
`lambda_hyst=0`, `kappa_nfa=0`, `theta_dem` LOCKED, `alpha_c_r=0` **load-bearing**, the imposed +1
PV restriction, the insulated belief VAR, the hand-rolled m=1 MCE recursion.
⛔ **`ln_Leff_cyc` IS REFUSED** (§1.-254(3)). **The refusal is the deliverable.**
⛔ **NEVER TUNE INTO A COMPARATOR BAND.** **Test: does a gate script compute a pass/fail flag from
it?** If it is only *printed beside* a number, it is a comparator.
⛔ **Never impose a stylised fact against a significant estimate** — and never the reverse.
⛔ **Do NOT unseal the parity record on your own initiative** — a register decision (§1.-257).
**Check W is currently FAILING BY DESIGN.**
⛔ **The human commits** unless asked otherwise; subagents leave the tree dirty and report.

⭐ **A guard firing on your change is the guard WORKING.** Adjudicate it in the pin **with a
reason**; never silence one. **And where it is right, fix the construction.**

⭐ **Correct your own errors in place and keep the wrong version visible.** The most useful records
of 2026-09-01/02 are a **refuted driver claim** (§1.-264(1)), a **prediction confirmed for the wrong
reason** (§8.1), a **recommendation killed by its own control** (§1.-259), a **faithful port
reverted on its own kill clause** (§1.-263), a **vacuous control exposed by a guard** (§1.-264(6))
and a **prereg prediction corrected before its own battery** (§1.-264(7)).

⭐⭐ **PREFER A PROBE SWITCH TO AN EDIT — AND A CLONE TO A PROBE SWITCH.**

**The one thing that would waste the next session:** re-opening PHASE B, the `s_bar` base, the
PHASE C data question, STEP 2's two scoping questions, **the §3.3 reordering** (proven, `WALL 1`
`6.708e-09`), or **`theta_rer` as a standalone leg** (killed twice over, §1.-263 and now §1.-266
from the other side). **All settled — §3 carries every one of them.**

⭐ **Read §3. The measurements are DONE (§1.-269/-270); §3.2a carries the priced next stage.** Pre-register
it with the same kill clause, and **be willing to lose it**: if the joint stage also flips
`eps_tot_perm/cpi_inflation_qtr_pp`, the `piQ` EC is the missing third term and that is a scoping
result worth having, not a failure.
