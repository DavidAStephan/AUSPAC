# FINDINGS — T18 SCOPING: `e_level` IS NOT THE CLEAN OBJECT THE PACKET AND THE DRIVER SAY IT IS

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 04b25960 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->

<!-- report-only, no model change. written 2026-09-01, against COVERAGE 133/377 -->

## §1 THE CLAIM, AND WHY IT IS WRONG

`FINDINGS_T14_THE_OBJECTS_PACKET.md` §2.4 — carried verbatim into this session's driver as T18:

> **`e_level` is the cleanest single open object.** Step 6, +10 rows, and it is neither a data
> blocker nor a ruling ... **Everything it reads the twin already has.**

**The last sentence is false**, and the packet's own greedy table (§2, step 6 *after* step 5
`pQ_level`) already implies it. From `coverage_inventory.csv`, regenerated this session:

```
e_level,2627,...,UNADJUDICATED,"UPSTREAM-LAG:pQ_level_nm_cyc,pcm_aud_level",
        1, 5 reads: eps_e_lvl pQ_level_nm_cyc pcm_aud_level s_bar s_gap
           3 present: eps_e_lvl s_bar s_gap
```

Two of its five reads are absent, and each is absent for a *different, already-adjudicated*
reason:

| absent read | status | consequence |
|---|---|---|
| `pQ_level_nm_cyc` | **SUBST** — `AU_PQ` (a CPI) stands in for the non-mining VA deflator | ⛔ `SUBST` **does not count for reachability** (`FINDINGS_T9_BLOCKER_STRUCTURE.md` §1: *"MINT counts, SUBST does not"*). This is the **DATA blocker**, §1.-191, EARNED — the very thing §2.4 says `e_level` is not behind. |
| `pcm_aud_level` | UNADJUDICATED, blocker `UPSTREAM:e_level` | the twin has no counterpart, so the name cannot be written. ⚠ **NOT a cycle — see §1.1.** |

⭐ Both absences enter through **one leg** — the PPP anchor, and it is **LIVE**: `au_pac.mod:39`
sets `@#define PPPANCHOR = 1`, so `:2624-2626` is compiled, not dead code:

```
- lambda_ppp * (pcm_aud_level(-1) - pQ_level_nm_cyc(-1) - s_bar(-1))
```

⇒ **"land the head" as the driver scopes it — port `e_level` whole — is not available.** Its PPP
leg needs two names the twin does not carry, one of them the earned DATA blocker.

### §1.1 ⚠ A CORRECTION TO MY OWN FIRST READ, RECORDED RATHER THAN QUIETLY FIXED

The first draft of this memo called `e_level` ↔ `pcm_aud_level` **a two-node cycle**, inferred
from the two `blocker` strings naming each other. **That is wrong, and the inventory says so in a
column I had not read**: `wave` is **1** for `e_level` and **2** for `pcm_aud_level`, and the
`scc` column is **empty** for both. `make_coverage_inventory.py:85-93` states the doctrine, and it
is a distinction the deep-push driver got wrong once already:

> `wave`    asks *"must these port TOGETHER?"* → **a lag edge IS a relaxation. FIXED.**
> `blocker` asks *"does the twin CARRY the name?"* → a lag is NOT a relaxation.

`e_level` reads both absent objects **at a lag** (`pcm_aud_level(-1)`, `pQ_level_nm_cyc(-1)`), and
a predetermined reference can never be a simultaneity — so there is no cycle, the graph is a DAG
under the wave relaxation, and `e_level` sits at wave 1. Two facts, two columns, and reading only
one of them produced a confident false claim. **Trap 42 on my own work: a name in a text column is
not a graph.**

⭐ **The correction makes the recommendation in §2 STRONGER, not weaker.** The register already
carries this exact shape as a landed precedent: `dln_Q_nmk_dem` landed **PARTIAL** with
`blocker = UPSTREAM:yhat_nmk_dem` **correct** — the leg was DROPPED for want of the name — while
its `wave = CYCLE` was **false**. The same file records that collapsing that blocker to `NONE`
"would have replaced a true warning with a false all-clear."

## §2 ⭐ WHAT *IS* AVAILABLE, AND IT BREAKS THE CYCLE

Everything outside the PPP leg is present:

```
e_level = e_level(-1) + eps_e_lvl + (100*(s_gap - s_gap(-1)) + (s_bar - s_bar(-1)))
```

- `s_gap` → `AU_S_GAP`, **and the bridge is free**: `AU_S_GAP` is PERCENT where production's
  `s_gap` is FRACTION (Check B `BRIDGE_CONST` ×100), so production's own `100*(s_gap - s_gap(-1))`
  becomes **`AU_S_GAP - AU_S_GAP(-1)`** exactly — production's visible ×100 is *absorbed by the
  twin's unit class*, not re-derived. ⚠ That is a bridge that disappears, which is the shape most
  likely to be mistaken for a missing one; it needs the comment, not the multiplier.
- `s_bar` → `AU_S_BAR`, adjudicated **PORT** (`coverage_map_pin.txt`), blocker `--`.
- `eps_e_lvl` → a new twin varexo.

⇒ **A PARTIAL port of `e_level` with the PPP-anchor leg omitted and disclosed is buildable today,
and `PARTIAL` counts for reachability** — so it **breaks the `e_level` ↔ `pcm_aud_level` cycle**
and makes the FX/commodity price-level chain reachable, without touching the data decision.

⚠ **What that PARTIAL costs, stated rather than waved at.** The PPP anchor is the only
mean-reverting force on a random-walk accumulator. Dropping it leaves `e_level` a **pure random
walk in the twin** where production's has a level anchor — so the twin's nominal FX level would
have no long-run tie to relative prices. That is a substantive difference, not a rounding one, and
it is exactly the kind of thing §1.-136 exists to make visible. It should be preregistered with a
prediction about the level's drift and a control that can fail, or put to the principal first.

## §3 THE RECOMMENDATION

1. **Correct the packet in place.** §2.4's *"Everything it reads the twin already has"* is
   refuted; the row's own table entry (step 6, after step 5) was already right. Corrected here
   rather than in the packet, because the packet is the principal's artefact and this session did
   not commission a rewrite of it.
2. **T18 is NOT executed this session.** Not for want of budget: the honest scope is either a
   PARTIAL that removes production's only FX level anchor (§2), or the data decision (packet item
   5). ⭐ **I can name the fence** — the driver's §A lesson requires that before deferring, and
   here it is: this is not an agent deferral for taste, it is the *one* structural choice the
   packet already flagged as the principal's, and §2's PARTIAL changes a live FX channel's
   long-run behaviour. Item 5 of the morning packet is where it belongs, now with a route attached.
3. ⭐ **What the packet's prose actually got wrong, stated precisely.** Not the ORDER — its greedy
   table already puts `e_level` at step 6, after `pQ_level` at step 5, which is right. What is
   wrong is the one sentence *"Everything it reads the twin already has"*, which contradicts the
   table beside it and is what the driver's T18 was built on. ⇒ **when a packet's prose and its own
   table disagree, the table is the measurement and the prose is the summary.** That is the general
   lesson here, and it is the same one §1.1 records against my own first read of it.
