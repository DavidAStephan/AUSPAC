# DECISION RULE — M6 STAGE 4: THE PRICE CORE. THE STAGE IS BLOCKED, AND THE DELIVERABLE IS THE RE-ORDERING

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1(joint): b792b6521f87 | repo-head: 08954094 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-28 -->

Pre-registered under `research/model_build/dd_twin_port/WORKFLOW_dd_twin_M6_STAGES_3_TO_8.md` §3.2 and P3.a, **before any
edit**. Follows §1.-192 (`08954094`). Production READ-ONLY. Gates **G1–G14 at their defaults**.

---

## §1 ⭑⭑⭑ THE FINDING, MEASURED BEFORE ANY CODE WAS WRITTEN: STAGE 4 CANNOT BE DONE FOURTH

The driver assigns 34 rows to STAGE 4 and sequences it before STAGES 5–8. **A portability closure
over those 34 rows says it must come AFTER 5, 6 and 8** `[stated]`.

**Method.** For each row, take its unadjudicated upstream set; drop shocks; drop objects the twin
already carries under another name (`pibar_au`→`AU_PIBAR`, `pi_w_gap`→`AU_PIW_GAP`,
`yhat_au`→`AU_Y_GAP`, `dln_pcom`→`AU_DPCOM`, `s_gap`→`AU_S_GAP`). A row is portable only if every
remaining upstream is outside the blocked set — **iterated to a fixpoint**, because a row whose only
blocker is another STAGE-4 row is just as blocked. ⚠ **The transitive-closure test was tried first
and DISCARDED**: with 303 equations in one simultaneous block (§1.-171, *a macro model is not a
DAG*) it returns 32 of 34 and means nothing. **The one-hop-plus-fixpoint test is the one reported.**

| blocking object | stage it lands in | STAGE-4 rows it blocks |
|---|---|---:|
| `pQ_level_nm` / `pQ_level` / `piQ` — **the substituted spine** | ⛔ **`DATA:` blocked, G3 CLOSED NEGATIVE and EARNED** | **8** |
| `e_level`, `p_oil_aud_level`, `pcm_aud_level` | **STAGE 5** | **6** |
| `p_M_e_level`, `p_M_ne_level`, `pi_m_ne` | **STAGE 6** | **4** |
| `pi_w_nmk`, `share_*_nom` | **STAGE 8** (G12) | **2** |
| — blocked only via another blocked STAGE-4 row | — | **14** |

⇒ ⭑⭑⭑ **THE PORTABILITY SET CLOSES AT SIX ROWS OF THIRTY-FOUR, AND AT ONE AFTER THE SCOPE RULE
BELOW.** This is not a shortfall in effort; it is the shape of the block. **Production's price core
is a SYSTEM of nine deflators** — aggregate VA, non-mining market VA, mining VA, dwelling VA,
non-market VA, plus the consumption / import / business-investment / housing-investment expenditure
deflators and their long-run targets — **and the twin has exactly ONE price level, `AU_PQ`, which is
the CPI** (`build_dbase.m:57`, `au_cpi`), already `SUBST` against both `pQ_level_nm` and `pQ_level`.

⛔ **AND THE SPINE IS THE ONE THING THIS PROGRAMME MAY NOT BUILD.** G3 is closed negative and the
search is written down (§3.2.1): the repo has the **volume** side of industry GVA and **no
current-price side to divide it by**. Under **§2 stop-list item 2** a `DATA:` blocker, once its
search is written, **stops a stage and never the run**.

---

## §2 ⚖ THE SCOPE RULE, CARRIED FORWARD FROM STAGE 3 AND APPLIED WITHOUT EXCEPTION

> **A production equation is ported in the stage where its twin-side reader exists. Porting it
> earlier manufactures a Check-J state and buys a coverage point with no economics behind it.**

Applied to the six survivors:

| row | production readers | verdict |
|---|---|---|
| `:3454` `piQ_phil_rep` | **0** — production's own comment: *"report-only … Routes nothing live"* | ⭐ **PORT.** A leaf in production, so a twin leaf **reproduces** that inertness rather than manufacturing it — the `h_gap` precedent from STAGE 3 |
| `:2614` `ln_P_star` | 1 (`ln_P`) | **RE-SEQUENCED** — see below |
| `:2617` `ln_P` | **0** | ⛔ **REFUSED ON A UNIT/OBJECT MISMATCH** — see §3 |
| `:2539` `pi_Q_dw` · `:2541` `p_Qdw_level` | 2 / 4 — `pQ_level`, `piQ` (spine), `share_Qdw_nom` (S8), `ph_eq` (S7) | **RE-SEQUENCED to STAGE 7**, where `ph_eq` lands. Porting them now is the `s_COE` case exactly |
| `def_p_M_level` | 3 | ⛔ **BLOCKED** — it accumulates `pi_m`, and the twin's `AU_PI_M` is one of **Check F's two FROZEN states** with no joint equation at all. A level accumulating a frozen state is inert by construction |

---

## §3 ⛔ `ln_P` IS REFUSED, AND THE REASON IS THE ONE THIS PROJECT HAS PAID FOR MOST OFTEN

Production writes `ln_P = ln_P_star + pQ_level` (`:2617`). `pQ_level` is a **de-drifted level, SS 0**
— production's own comment on the companion (`:2220`) says so in as many words. The twin's `AU_PQ`
is a **raw CPI index**, and the only way to write the twin's `ln_P` would be
`AU_LN_P_STAR + 100*log(AU_PQ)`.

⛔ **That puts a RAW LEVEL into a slot production reserves for a DE-DRIFTED DEVIATION.** It is not a
unit bridge that a visible `/100` fixes; the two objects differ by a cumulated trend. ⭑ *Read the
equation, not the series name* (§6 trap 6). **`ln_P` stays UNADJUDICATED**, and `ln_P_star` —
whose only reader it is — is **re-sequenced with it** rather than shipped inert.

⇒ ⭑ **STAGE 4 LANDS EXACTLY ONE EQUATION.** Small on purpose. The stage's product is §1's map.

---

## §4 ⭑ WHAT THE CPI-COMPONENTS DATA ACTUALLY CARRIES — checked, not assumed

The driver says *"`data/abs_6401_cpi_components.csv` is in the repo — check it before declaring a
blocker; the food/energy split is the likeliest thing it carries."* **Checked `[stated]`:** five
series, 143 obs each, 1990Q1–2025Q3 — `20001` Food & non-alcoholic beverages, `40081` Automotive
fuel, `40055` Electricity, `115524` Gas, `10001` All-groups CPI.

✅ **The food/energy split IS there.** ⛔ **Trimmed mean, tradables, non-tradables and core are
NOT**, so `pi_au_trim`, `pi_au_trad`, `pi_au_nontrad`, `pi_au_core` have no data behind them here.
⚠ **But the data was never the binding constraint**: `pi_au_food` and `pi_au_energy` are blocked on
`e_level` (STAGE 5), and their `_star` targets on `pQ_level_nm` (the spine) and `p_M_e_level`
(STAGE 6). ⭑ **A data search that succeeds against a blocker that was never data is still a
negative result, and it is recorded as one so the next session does not repeat it.**

⛔⛔ **AND A SECOND, DEEPER REASON `pi_au` IS NOT PORTABLE AS AN ADDITION.** Production's `pi_au`
(`:2295`) is the CPI *built as* a food/energy/rent/core aggregate. The twin's `AU_PQ` **is** the CPI
and its inflation is generated by the price PAC host. Porting `pi_au` would give the twin **two
CPIs** — the one its host generates and the one the decomposition aggregates — with nothing forcing
them to agree. **That is STAGE 3's `nairu_rep` refusal exactly**, and it is refused for the same
reason: *a second, unconnected object is a coverage point bought with a duplicate.*

---

## §5 ⚖ PREDICTIONS

**P1** `piQ_phil_rep` lands and **ZERO of the 136 legs change** — verdict, peak quarter or value.
It is read by no production equation and will be read by no twin equation, so the IRF *cannot* move.
⭑ *A leg that moves refutes the claim that this row is a leaf*, and would mean the port reached
something it should not have. ⚠ **`endo` is NOT predicted unchanged** — §1.-189's P1 missed exactly
that way, and a new state can spawn an auxiliary (trap 12).

**P2** `pilot_gate` ALL PASS; `TOTALGAP`, `INSIDE`, DEFECT and Check B all unchanged. Neither
ratchet re-pinned (G7).

**P3** COVERAGE **56 → 57** and nothing else moves in Check C: no SUBST, PARTIAL or DDFORM row is
added, because **the honest verdict on 29 of the 34 rows is that the twin has no counterpart
equation to name** — and S2 refuses a mapping whose twin side does not exist (STAGE 3 §6.3's lesson,
one stage later).

## §6 ⛔ KILL CLAUSES
* **KILL-1** any `pilot_gate` wall, BK or PF failure ⇒ revert within the stage. For a reporting leaf
  that nothing reads, a wall breaking would mean the equation is not the leaf it is claimed to be.
* **KILL-2** P1 fails and a leg moves ⇒ **do not absorb it**; find what read the new state.

## §7 ⭑ THE CONTROL, AND IT MUST FAIL
> **C1 — LEAFNESS IS MECHANICAL, NOT ASSERTED.** After the build, grep the compiled joint model for
> the new state. It must appear **only** in its own declaration, its residual's declaration and its
> own equation — **exactly the test that adjudicated `AU_H_GAP` at STAGE 3**. The control that must
> fail: the same grep for a state that IS read (`AU_PIW_GAP`) must return **more** than those three,
> proving the grep can distinguish the two cases rather than always returning "leaf".

## §8 ORDER
Snapshot legs → edit `prices.mod` / `prices.m` → **full battery** (a new endogenous needs one) →
`diff_legs.py` on verdicts → adjudicate → Check C → guards → `FINDINGS_M6_STAGE4.md` → ledger.
⛔ **Then STAGE 5, which is what unblocks six of STAGE 4's rows.** Tree left dirty.
