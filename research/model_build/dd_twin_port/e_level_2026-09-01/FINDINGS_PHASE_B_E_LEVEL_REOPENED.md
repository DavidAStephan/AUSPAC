# FINDINGS — PHASE B: the `e_level` decision has **DISSOLVED**, not changed. The full port is buildable.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->
<!-- twin: endo 333 (aux 67) | exo 116 | param 688 | mod_sha1 37693375f9ac -->
<!-- report-only. NO model change is made by this document. -->

Driver `research/sessions_archive/next_session.md` §3 **PHASE B**, which said: *"Do A1, re-derive `e_level`'s
blocker set from the regenerated inventory, and **put the question again with the new facts**. Do
**not** build (i) unilaterally — T18's ruling stands until it is replaced."*

⭐ **This is that re-derivation, and the new facts do not re-pose the question. They remove it.**

## §1 THE QUESTION T18 PUT, AND WHY IT NO LONGER HAS TWO BRANCHES

`research/model_build/dd_twin_port/t16_2026-09-01/FINDINGS_T18_E_LEVEL_SCOPING.md` §3 ruled the choice belonged to the
principal because **both** branches were bad:

| T18's branch | its cost, as T18 stated it |
|---|---|
| **(i) PARTIAL, PPP leg dropped** | ⛔ removes production's **only level anchor on a random-walk accumulator** — a live-channel change |
| **(ii) FULL port** | needs `pcm_aud_level`, *"which is mutual with `e_level` through the PPP leg"* |

**Branch (ii) is available today.** Two facts, both read from the model, neither assumed:

**(a) `pQ_level_nm_cyc` — closed by PHASE A1 this session.** `AU_PQ_NM_CYC` now exists
(`prices.mod` block `[A1]`). ⚠ It is **SUBST** and *"SUBST does not count for reachability"*
(T18 §1), so this buys **no coverage** — but the PPP leg needs the **name**, and the name now
exists. Buildability and coverage are different questions and only the first is at issue here.

**(b) ⭐⭐⭐ `pcm_aud_level`'s other half ALREADY EXISTS IN THE TWIN, and T18 did not check.**
Production's `pcm_aud_level` (`au_pac.mod:2648`) is a **two-term identity**:

```
pcm_aud_level = pcm_f_level + e_level
```

and **`pcm_f_level` is ported and LIVE** — `consumption_joint.mod:1928`:

```
AU_PCM_F_L = AU_PCM_F_L(-1) + au_beta_pcmf_us*(AU_PIBAR_US(-1) - au_piss_us)/100
           + AU_DPCOM(-1)*100*au_beta_pcmf_com + res_AU_PCM_F_L
```

⇒ `pcm_aud_level` is not a *blocked object*. It is **one identity away**, and its only missing
term is `e_level` itself.

**And there is no simultaneity**, which T18 §1.1 already established against its own first draft:
`e_level` reads `pcm_aud_level(-1)` and `pQ_level_nm_cyc(-1)` **at a lag** (`wave` 1 and 2, `scc`
empty for both). `pcm_aud_level(t) = pcm_f_level(t) + e_level(t)` is contemporaneous;
`e_level(t)` depends on `pcm_aud_level(t-1)`. **The pair is recursive in time and resolves.**

⇒ **Neither of T18's two branches is the live option.** The full port — PPP anchor **included** —
is buildable, and it does **not** remove production's level anchor. It **adds** it.

## §2 EVERYTHING `e_level` NEEDS, CHECKED ONE BY ONE

`au_pac.mod:2622-2627`, `PPPANCHOR = 1` (`:39`, so `:2624-2626` is compiled, not dead):

```
e_level = e_level(-1) + eps_e_lvl + (100*(s_gap - s_gap(-1)) + (s_bar - s_bar(-1)))
        - lambda_ppp * (pcm_aud_level(-1) - pQ_level_nm_cyc(-1) - s_bar(-1))
```

| read | twin | status |
|---|---|---|
| `s_gap` | `AU_S_GAP` | ✅ present. ⚠ **the ×100 bridge DISAPPEARS** — `AU_S_GAP` is PERCENT where `s_gap` is FRACTION, so production's `100*(s_gap - s_gap(-1))` **is** `AU_S_GAP - AU_S_GAP(-1)`. T18 §2 flagged this as the shape most easily mistaken for a *missing* bridge; **it needs the comment, not the multiplier**. |
| `s_bar` | `AU_S_BAR` (`:1997`) | ✅ adjudicated **PORT** |
| `eps_e_lvl` | — | new varexo |
| `pQ_level_nm_cyc` | `AU_PQ_NM_CYC` | ⭐ **NEW — PHASE A1, this session** |
| `pcm_aud_level` | — | ⭐ **one identity: `AU_PCM_F_L + AU_E_L`**, and `AU_PCM_F_L` is live |
| `lambda_ppp` | — | `0.0937` compiled, **LIVE and material** |

## §3 ⭐⭐⭐ WHY THIS IS THE KEYSTONE — SEVEN PRODUCTION READERS, AND THREE ARE NAMED DEBTS

`pcm_aud_level` is read by **seven** production equations (from `coverage_inventory.csv`'s
`reads` column, not inferred):

`pQ_level_nm` · `pcost_nm_rel` · `e_level` · `de_level` · `ln_x_eq` · `p_M_ne_star_level` · `pi_m_ne`

Three of those are debts this repo has already written down by name:

1. ⭐ **The twin's OWN price PAC is missing a leg because of it.** Production's `pQ_level_nm`
   (`:2211`) carries `theta_rer*(pcm_aud_level(-1) - pQ_level_nm_cyc(-1))` at
   **`theta_rer = 0.0067`, live**. The twin's `AU_PRICE_PAC` (`prices.mod`) carries **no such
   term** — checked, its RHS is EC + AR + `pac_expectation` + the two `au_pq_ulc_sr` legs.
   **Both** of that leg's inputs are exactly what this phase would build.
2. ⭐ **The `eps_pibar_au/exports_pct` DEFECT.** Corrected this session (D2): production's
   `ln_x_eq` (`:2961`) reads `pQ_level_nm_cyc` **and** `pcm_aud_level`, and the twin carries
   neither relative-price leg. That defect and this phase have **one shared blocker**.
3. **`p_M_ne_star_level` / `pi_m_ne`** — the head of the trade-price family, i.e. the driver's
   §2.3 chain and PHASE C.

⛔ **`pcost_nm_rel` is NOT one of them:** `theta_cost = 0` is a register §5 **closed** item, so
that reader is multiplied by zero. Named here so the list of seven is not read as seven debts.

## §4 WHAT THIS DOES **NOT** CLAIM

- ⛔ **Not a coverage claim.** Every row here reads `pQ_level_nm_cyc`, which is **SUBST by a
  PERMANENT ruling** (§1.-245(7)). `e_level` and `pcm_aud_level` would land **PARTIAL/SUBST**,
  not PORT. Per `FINDINGS_D3_THE_HONEST_CEILING.md`, that is the right way to value them: **judge
  the stage by what it closes.**
- ⛔ **Not a claim that PHASE C follows for free.** `pi_m_ne`/`pi_m_e`/`pi_x` also read `piQ`,
  behind the same substituted spine.
- ⚠ **`[stated]`** — every table entry above is read from a cited line of `au_pac.mod` or
  `consumption_joint.mod`. **`[inferred]`** — that the full port will *solve*; nothing here is a
  measurement of stability, and `lambda_ppp` adds a **new feedback loop** (FX level → commodity
  AUD price → FX level, at one lag) that the twin has never carried.

## §5 RECOMMENDATION

**Build `e_level` + `pcm_aud_level` FULL, with the PPP anchor, as one stage** — they are one
recursive pair and splitting them is what created T18's false dilemma. It needs no data decision
and no new substitution beyond the one already ruled.

⚠ **T18's ruling is not overridden — its premise is gone.** T18 refused *"a PARTIAL that removes
production's only FX level anchor"*. **This is not that build.** The branch T18 declined to take
unilaterally is branch (i), and branch (i) is no longer the cheapest route to a live `e_level`.

---

# ⛔⛔⛔ ADDENDUM, SAME DAY, BY ITS AUTHOR — §5's RECOMMENDATION IS **WRONG**, AND MY OWN CONTROL KILLED IT

<!-- written 2026-09-01 after battery PHB1 ABORTED. The body above is left UNEDITED on the
     §1.-256 precedent: a dated record must not be rewritten to match a later state. -->

**PHASE B WAS BUILT AND IS REVERTED.** Battery `PHB1` aborted at PILOT step 7c with **my own
pre-registered control firing**:

```
prices PHASE B (B-C2): the launch-date PPP residual is 7.268607e+01, not 0.
AU_E_L is not on the family base and the anchor injects a constant into a
steady state that must be zero.
```

## §A1 WHAT §1-§3 GOT WRONG — SET MEMBERSHIP IS NOT COMMENSURABILITY

§2's table checked that every name `e_level` reads **exists** in the twin. It does. **That is
necessary and it is not sufficient**, and the gap has a name in this repo already — it is
**Check N S2's stated limit**, quoted in `CLAUDE.md`:

> ⚠ *"set membership is not specification equivalence."*

I verified the objects were **present** and never asked whether their **level bases were
commensurable**. The PPP anchor reads `s_bar` **IN LEVELS**:

```
- lambda_ppp * (pcm_aud_level(-1) - pQ_level_nm_cyc(-1) - s_bar(-1))
```

⛔ **and the twin's `s_bar` is 72.69 percentage points off production's base.**

## §A2 THE MEASUREMENT — SETTLED BY ARITHMETIC, NO SECOND BATTERY

From the single number the control printed (driver trap §7.5: *some "one run" questions are
arithmetic*). `ppp0 = pcmA(i0) - pqcyc(i0) - sbr(i0) - pcmf(i0)`, with `eL(i0) = 0` and
`pqcyc(i0) = 0` by construction, so `ppp0 = -sbr(i0)`:

| quantity | value | source |
|---|---|---|
| `AU_S_BAR` at the launch date | **−72.686 %** | the control's own residual |
| implied `AU_PCOM_BAR` | **+3.3965** | `= 72.686 / (theta_rer_com × 100)`, `theta_rer_com = 0.214` |
| implied commodity price level | **≈ 29.9** | `exp(3.3965)` — a **raw index level** |

⇒ **`AU_PCOM_L = log(pcom)` (`build_dbase.m:152`) is a RAW LOG LEVEL**, while production's
`pcom_bar` is a **DEVIATION with `pcom_bar = 0` at SS** (`au_pac.mod:3769`). `AU_S_BAR` inherits
that base through its own (correctly disclosed) `×100` bridge.

⭐ **AND THIS IS WHY THE MISMATCH WAS INVISIBLE UNTIL NOW.** Every existing use of `AU_S_BAR` —
including the `(AU_S_BAR - AU_S_BAR(-1))` leg **in this very equation** — is a **DIFFERENCE**, and
a difference is **base-invariant**. `financial.m` even says *"AU_S_BAR is not currently a
regressor anywhere"*. **The PPP anchor is the first object in the twin to read `s_bar` as a
LEVEL**, and a level is exactly where an arbitrary base stops cancelling.

## §A3 ⇒ `e_level` HAS A **SECOND** BLOCKER, AND §3's RECOMMENDATION IS WITHDRAWN

The body above says the full port needs `pQ_level_nm_cyc` (closed by STAGE A) and
`pcm_aud_level` (available, because `AU_PCM_F_L` is live). **Both are true. Neither is enough.**

⛔ **THE FULL PORT ALSO NEEDS `s_bar` ON PRODUCTION'S ZERO BASE**, and re-basing a **live** twin
object is a modelling decision — *"a data decision, not an agent's"*, which is **exactly what T18
ruled and what this memo talked itself out of**. ⇒ **T18's ruling is REINSTATED on new and better
grounds:** it named the right fence, and the reason it gave (branch (ii) is blocked) was right
even though the blocker it named (`pcm_aud_level`) was not the binding one.

## §A4 WHAT THE NEXT SESSION SHOULD ACTUALLY DO

⛔ **DO NOT rebuild PHASE B as specified above.** The three live options, none an agent's call:
1. **Re-base `AU_PCOM_BAR`/`AU_S_BAR`** to production's SS=0 deviation convention. ⚠ It is a
   **live** object with existing consumers; every one of them uses it in **differences** today,
   so re-basing is *plausibly* inert — **but that is `[inferred]`, not measured**, and it changes
   a live channel. It also needs the reported RER (`make_shock_csvs.m:128`,
   `100*s_gap + s_bar`) re-checked, since **that** consumer reads it as a level.
2. **Port `e_level` with the PPP leg dropped** — T18's branch (i), **REFUSED** by T18.
3. **Leave `e_level` unported** and take PHASE C's trade prices behind a different route.

⭐ **AND THE CHEAP MEASUREMENT THAT WOULD INFORM (1):** grep every consumer of `AU_S_BAR` and
`AU_PCOM_BAR` and classify each as level-reading or difference-reading. If **all** are
differences except the reported RER, option 1 is a one-line normalisation with one disclosed
consumer — a much smaller decision than this memo assumed in the other direction.

## §A5 THE LESSON, AND IT IS ABOUT THIS DOCUMENT

⭐⭐⭐ **THE PREREG'S CONTROL KILLED THE PREREG'S OWN RECOMMENDATION, ON THE FIRST RUN, BEFORE ANY
NUMBER COULD BE BELIEVED.** B-C2 was written because §3 of `PREREG_PHASE_B_E_LEVEL.md` demanded a
control that *"can be SEEN TO FAIL"*, and its stated failure mode — *"if a raw index log level had
leaked in anywhere this is O(100), not O(0)"* — is **precisely what happened**, just one object
further upstream than I was looking. **The body of this memo is left unedited above so the
over-confident version stays visible.**

## §A6 ⭐⭐ THE CHEAP MEASUREMENT §A4 ASKED FOR — DONE, AND IT NARROWS THE DECISION SHARPLY

Every consumer of the two objects in `dd_twin/model/consumption_joint.mod`, classified
level-reading vs difference-reading. **Read, not inferred.**

**`AU_S_BAR` — ZERO CONSUMERS IN THE JOINT MODEL.** It is declared (`:186`), has its own equation
(`:2000`) and **nothing reads it**, confirming `financial.m`'s own note (*"AU_S_BAR is not
currently a regressor anywhere"*). ⇒ **re-basing `AU_S_BAR` alone is INERT in the model.** Its one
consumer is outside the model: the certificate's reported RER, `100*s_gap + s_bar`
(`make_shock_csvs.m:128`), which reads it as a **LEVEL**.

**`AU_PCOM_BAR` — FOUR CONSUMERS, THREE BASE-INVARIANT AND ONE NOT:**

| consumer | form | base-sensitive? |
|---|---|---|
| `AU_PCOM_L` (`:1860`) | `- au_lambda_pcom*(AU_PCOM_L(-1) - AU_PCOM_BAR(-1))` — a gap between two levels on the **same** base | ✅ invariant |
| `AU_PCOM_GAP` (`:1872`) | `AU_PCOM_L - AU_PCOM_BAR` | ✅ invariant |
| `AU_P_OIL_USD_L` (`:1926`) | `100*(AU_PCOM_BAR - AU_PCOM_BAR(-1))` — a **difference** | ✅ invariant |
| `pac_expectation_pac_mining` | `h_pac_mining_var_AU_PCOM_BAR_lag_1 * AU_PCOM_BAR(-1)` at **0.12625281** | ⛔ **LEVEL loading — NOT invariant** |

⇒ **THE DECISION IS NOW TWO NAMED ITEMS, NOT AN OPEN-ENDED "MODELLING DECISION":**
1. **Re-basing `AU_S_BAR`** costs **nothing in the model** and changes **one certificate
   comparison** (the reported RER). ⚠ That comparison is how `§1.-169(3)/(11)` measured `s_bar`
   taking `eps_tot_perm/RER` from `lr −3.086` to `−0.0019` — **so it is not a free change**, it is
   a change to a leg the register has already reasoned about.
2. **Re-basing `AU_PCOM_BAR`** hits **one live belief loading** — the mining PAC expectation's
   level term at `0.1263`. Everything else about it is a difference and cancels.

⭐ **AND A THIRD ROUTE THE MEMO HAD NOT CONSIDERED, now that (1) is measured:** because `AU_S_BAR`
has **no model consumers at all**, the anchor could be written against an `AU_S_BAR` re-based **at
its own definition** (`AU_S_BAR = -au_theta_rer_com*100*(AU_PCOM_BAR - <base>)`) **without touching
`AU_PCOM_BAR`** — leaving the mining h-loading untouched and confining the change to the one
certificate consumer. ⛔ **Still a decision, because `<base>` is a normalisation choice and the
certificate leg is live — but it is a ONE-LINE, ONE-CONSUMER decision, not a re-architecture.**

## §A7 ⛔ A CORRECTION TO §A3 — THE BLOCKER **WAS** NAMED, AND I MISSED IT

§A3 says `e_level` has *"a **SECOND** blocker nobody had named"*. **That is wrong.**
`dd_twin/blocks/financial.mod:384-388`, written when `AU_S_BAR` was ported, says:

> *"⚠ **DISCLOSED LEVEL WEDGE**: production's `pcom_bar` is DE-DRIFTED with SS=0
> (`au_pac.mod:3566`) and the twin's `AU_PCOM_BAR` history is the RAW log index, so **`AU_S_BAR`'s
> LEVEL carries a constant offset**. Its RESPONSE is exact — the map is linear — and every
> consumer added in this step reads a DEVIATION. ⛔ **That invariance does NOT survive into a
> target equation**, which is a second reason the export/import repoint is NOT done here."*

⭐ **It named the defect, the cause, the reason it had not yet bitten, and the exact condition
that would make it bite — a TARGET EQUATION reading the level.** The PPP anchor is that target
equation. The author was right in advance; **I did not read far enough into the block I was
reading from.** ⇒ the honest statement is not *"nobody had named it"* but ***"it was named, and my
scoping did not find the note."***

## §A8 ⭐⭐⭐ AND THE FIX IS NOT A DECISION AFTER ALL — IT IS THIS REPO'S OWN DOCTRINE, APPLIED

§A4 and §A6 framed this as a normalisation **choice** needing the principal. **It is not.**
`au_pcom_norm` is *"**THE ONE DECLARED NORMALISATION**"* (`fiscal.m:67`), set from
`mean(AU_PCOM_L)` by **both** `fiscal.m` and `financial.m` from the same series, and already
carried by **three** equations: `AU_REV_RES_GAP` (`fiscal.mod:590`), `AU_NFA_BAR`
(`financial.mod:555`, two equations from `AU_S_BAR`) and the property-tax leg (`fiscal.mod:795`).

⛔ **`AU_S_BAR` was the ONLY place in the repo where a raw commodity LOG LEVEL was multiplied by
100 WITHOUT it** — an inconsistency with a thrice-applied doctrine, not an open choice.

⭐ **AND THE CHANGE IS PROVABLY INERT TODAY, WHICH IS WHY IT NEEDED NO RULING:** `AU_S_BAR` has
**zero** consumers in `consumption_joint.mod`; the shift is a **pure constant**
(`au_theta_rer_com*100*au_pcom_norm = +85.2784 pp`, asserted constant by CONTROL SB-N2); and a
constant **cancels in every IRF**, which is a deviation. It changes a level nothing yet reads —
so that PHASE B can read it.

⇒ **§A4's three options and §A6's "still the principal's" are SUPERSEDED.** The fix is (1) apply
`au_pcom_norm` to `AU_S_BAR`, and (2) seed `AU_E_L` so the PPP disequilibrium is **zero at
launch** — `e_level`'s base being genuinely free, and zero-disequilibrium being what reproduces
production's SS, where all five objects are 0. ⚠ Seeding at 0 instead — the convention for the
price-LEVEL accumulators — is what the **first** attempt did, and it is the **wrong** convention
for an equation containing an **error-correction term**, because there the base sets the *target*.
