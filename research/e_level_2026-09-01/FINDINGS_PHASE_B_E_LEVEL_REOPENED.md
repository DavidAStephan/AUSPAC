# FINDINGS — PHASE B: the `e_level` decision has **DISSOLVED**, not changed. The full port is buildable.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->
<!-- twin: endo 333 (aux 67) | exo 116 | param 688 | mod_sha1 37693375f9ac -->
<!-- report-only. NO model change is made by this document. -->

Driver `research/next_session.md` §3 **PHASE B**, which said: *"Do A1, re-derive `e_level`'s
blocker set from the regenerated inventory, and **put the question again with the new facts**. Do
**not** build (i) unilaterally — T18's ruling stands until it is replaced."*

⭐ **This is that re-derivation, and the new facts do not re-pose the question. They remove it.**

## §1 THE QUESTION T18 PUT, AND WHY IT NO LONGER HAS TWO BRANCHES

`research/t16_2026-09-01/FINDINGS_T18_E_LEVEL_SCOPING.md` §3 ruled the choice belonged to the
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
