# T14 — WHAT "FINISH THE PORT" WOULD COST: THE OBJECTS PACKET

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->
<!-- twin: endo 328 (aux 65) | exo 114 | param 684 | mod_sha1 4d9098d33ceb | COVERAGE 132/377.
     Report-only: NO model change, NO battery. Measured off the committed
     dd_twin/aux/coverage_inventory.csv after the T13A battery. This is the packet
     §1.-240 §6 asked for, and it is FOR THE PRINCIPAL — it recommends nothing. -->

## §0 THE QUESTION THIS ANSWERS

G10 asked what *done* means and the question has been open since §1.-191. It could not be
answered because nobody knew what finishing the port would **cost**. §1.-240 measured that
the remaining rows sit behind a small number of missing or substituted objects. This packet
puts a **price and an order** on them.

⚠ **Everything below is an UPPER BOUND on what the reference graph permits.** "Unlocks"
means *every equation-read is then adjudicated*; a row still needs its parameters, a home
block that can declare its reads, and to survive that block's guards. Tonight produced two
worked counter-examples in one session: `dln_k_nm` was reachable and **refused** by
`supply.m`'s L2-C1; `i_LB_firms` and `i_BBB` are reachable and blocked by a **closed ruling**.

## §1 THE BUILD ORDER, GREEDY, WITH ITS PRICE PER STEP

At each step: the single object that unlocks the most further rows, given everything built
before it. From today's **COVERAGE 132/377 = 35.0 %**:

| step | object | line | today | +rows | reachable | COVERAGE ceiling |
|---|---|---|---|---|---|---|
| 1 | `ln_Leff_cyc` | 2491 | **SUBST** | +8 | 15 | 147/377 = **39.0 %** |
| 2 | `pQ_level_nm` | 2211 | **SUBST** | +7 | 22 | 154/377 = **40.8 %** |
| 3 | ⭐ `pv_yh` | 2753 | UNADJUDICATED | +6 | 28 | 160/377 = **42.4 %** |
| 4 | `dln_y_star_ag` | 2506 | UNADJUDICATED | +5 | 33 | 165/377 = **43.8 %** |
| 5 | `pQ_level` | 2115 | **SUBST** | +11 | 44 | 176/377 = **46.7 %** |
| 6 | `e_level` | 2627 | UNADJUDICATED | +10 | 54 | 186/377 = **49.3 %** |
| 7 | `pi_m` | 3056 | UNADJUDICATED | +9 | 63 | 195/377 = **51.7 %** |
| 8 | `pQ_level_nm_cyc` | 2220 | **SUBST** | +6 | 69 | 201/377 = **53.3 %** |
| 9 | `p_M_ne_level` | 3060 | UNADJUDICATED | +6 | 75 | 207/377 = **54.9 %** |
| 10 | `p_M_e_level` | 3049 | UNADJUDICATED | +7 | 82 | 214/377 = **56.8 %** |
| 11 | `p_X_level` | 3078 | UNADJUDICATED | +6 | 88 | 220/377 = **58.4 %** |
| 12 | `dln_y_star_nm` | 2425 | UNADJUDICATED | +4 | 92 | 224/377 = **59.4 %** |

**Eight objects buys 53.3 %. Twelve buys 59.4 %, and reaches 92 of the 128 rows that remain.**

⚠ **The marginal values are modest per object (+4 to +11) and that is itself the finding.**
No single build unlocks a large tranche, because the graph is deeply chained — the big
numbers only appear when a family is built together. §1.-240's *"~eight objects and
everything else is downstream"* was right about the **heads** and understated the **depth**;
this table is the correction, and the heads are still the right unit of decision.

## §2 THE FIVE THINGS IN THAT TABLE THE PRINCIPAL SHOULD SEE

### 2.1 ⭐ `pv_yh` is step 3, and it is already on the record for a different reason
`pv_yh` (`:2753`) is the object whose **collapse into a 7-state chain** is why `beta_ct` was
refused — G24, Check X's one standing OPEN item, payable at STAGE 8a (§1.-201, §1.-232).
It is also the **third-highest-value port unblock in the whole model**, worth +6 rows.
⇒ **The consumption debt and the port frontier point at the same object.** Nothing on record
had connected those two facts, and it means STAGE 8a buys twice what its own entry claims.

### 2.2 The top object is a SUBSTITUTION, not a data absence
`ln_Leff_cyc` (`:2491`), production's de-drifted effective-labour-supply level, is adjudicated
**SUBST** — the twin has `AU_ELS_L` and it is a **different object**. So the single
highest-value build in the model needs **no new data**: it needs production's own
construction, in place of a substitute the twin adopted. Same for `pQ_level_nm` (step 2),
`pQ_level` (step 5) and `pQ_level_nm_cyc` (step 8). ⇒ **Four of the top eight are
substitution debts, not data blockers**, which is a materially cheaper picture than the
standing *"the NM deflator's `DATA:` blocker caps the port"* framing implies.

### 2.3 …but the deflator family's HEAD really is the earned data blocker
`pQ_level` and `pQ_level_nm` are `AU_PQ` — a **CPI** standing in for a **non-mining VA
deflator**, and the twin's panel has never carried one. That absence is the **earned**
`DATA:` blocker (§1.-191) and it is not a modelling choice. Steps 2, 5 and 8 are therefore
one decision, not three, and it is a **data** decision: does the project acquire an AU
non-mining VA deflator series, or rule that the twin will not carry one?

### 2.4 `e_level` is the cleanest single open object
Step 6, +10 rows, and it is neither a data blocker nor a ruling: the twin carries `AU_S_GAP`,
a **gap**, where production carries the nominal exchange-rate **LEVEL** (`:2627`, a
random-walk accumulator of the gap change plus `s_bar` plus a PPP anchor under `PPPANCHOR`).
~~Everything it reads the twin already has.~~ ⚠ It is the head of the FX/commodity price-level
chain (`pcm_aud_level`, `p_oil_aud_level`, `p_fuel_aud_level`, `pi_au_trad`), so its +10 is
the chain, not the row.

> ⛔⛔ **CORRECTION, 2026-09-01 (T18 scoping). THE STRUCK SENTENCE IS FALSE, AND IT CONTRADICTS
> THIS PACKET'S OWN TABLE.** `e_level` reads five things and **two are absent**:
> `pQ_level_nm_cyc` — adjudicated **SUBST** (`AU_PQ`, a CPI, stands in), and **SUBST does not
> count for reachability**, so this row *is* behind the earned DATA blocker of §2.5 — and
> `pcm_aud_level`, which the twin has no counterpart for. Both enter through **one** leg, the
> PPP anchor, and it is **LIVE**: `au_pac.mod:39` sets `@#define PPPANCHOR = 1`.
> ⭑ The **table above is right and this prose was wrong**: step 6 already sits *after* step 5
> (`pQ_level`), which is exactly the dependency the sentence denies. **Where a packet's prose
> and its own table disagree, the table is the measurement.**
> ⭑ What remains available is a **PARTIAL** port with the PPP leg dropped — buildable today,
> and `PARTIAL` counts for reachability — but it removes production's **only** level anchor on
> a random-walk accumulator, leaving the twin's nominal FX level with no long-run tie to
> relative prices. That is a live-channel change and belongs to §5's data decision, not to an
> agent. Full working: `research/model_build/dd_twin_port/t16_2026-09-01/FINDINGS_T18_E_LEVEL_SCOPING.md`.
> ⚠ That memo also records, and refutes, a **cycle** claim of its own author's: `e_level` ↔
> `pcm_aud_level` is **not** a cycle (`wave` 1 and 2, `scc` empty), because `wave` relaxes lag
> edges where `blocker` does not.

### 2.5 The three that are already ruled, and stay ruled
| object | status | consequence |
|---|---|---|
| the non-mining VA deflator | **DATA blocker, EARNED** (§1.-191) | steps 2/5/8 need a series, not an equation |
| Tier C quasi-industries (`ln_Q`, the `ln_QN_*` family, `dln_y_star_*`) | **out of scope** (§1.-186; production's own `:2497` calls the rewrite *"NOT IRF-neutral"*) | steps 4 and 12 are inside a closed ruling |
| `i_10y` as a LEVEL | **CLOSED** (R-B3 §1.-89; RB3A killed at K6, §1.-101) | `i_LB_firms`, `i_BBB`, `wacc` are permanently blocked |

## §3 WHAT THE PACKET DOES **NOT** DO

It does not recommend building any of them, and it does not propose a target. ⛔ Both are
G10's, which is the principal's, and §1.-234's PROVISIONAL declaration is still awaiting one
word. What this changes is only that the word can now be an **informed** one: *done* at
35.0 % today, 39.0 % for one object, 53.3 % for eight, 59.4 % for twelve — and about
**36 rows** that no object in the model unlocks at all.

## §4 REPRODUCING IT

The closure and the greedy order are ten lines of Python over the committed
`dd_twin/aux/coverage_inventory.csv`; nothing is typed and nothing is remembered. The method
is in `FINDINGS_T9_BLOCKER_STRUCTURE.md` §1 (an `UNADJUDICATED` row becomes reachable once
every equation-read is adjudicated `PORT`/`PARTIAL`/`DDFORM`; `MINT` counts, **`SUBST` does
not**), iterated to a fixed point, then greedy over single additions.
⭐ **Re-derive it, do not quote it** — every landing moves it, and §1.-241 already showed the
arithmetic is self-consistent across one (COVERAGE +4, reachable −4, ceiling unchanged).
