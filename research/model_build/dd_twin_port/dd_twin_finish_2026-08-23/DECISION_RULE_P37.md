# DECISION RULE — PASS 37 (dd-twin driver STAGE 5: the debt ledger)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**Pre-registered BEFORE any edit.** ⛔ **NOT EDITED AFTER THE RUN.** Stages 1–4 closed at
§1.-125 / §1.-126 (PARTIAL) / §1.-127 / §1.-128.

---

## §0 WHAT THIS STAGE IS, AND THE ONE WAY IT CAN GO WRONG

Driver §4 STAGE 5: one table, one verdict each — **PAID**, **DISCLOSED** (with the words it ships
in), or **S-3** (new economics, recorded and not chased). **Exit: no debt is unlisted, and every
DISCLOSED one has its shipping words written.**

⚠⚠⚠ **THE FAILURE MODE IS NOT GETTING A VERDICT WRONG — IT IS OMITTING A DEBT.** A ledger that
looks complete and is not is worse than no ledger, because Stage 6's handover entry is built from
it and a debt absent here is **laundered** by the port. So the enumeration is **derived from four
sources**, and anything appearing in one and missing from the others is listed anyway:

1. the driver's own §4 STAGE 5 list (D1, D2, D3, D4, magnitude, PHASE, W3e, the four convention
   caveats, the `T7-D` tautology);
2. the **register's standing "Debts:" tails**, `grep`-ed across `research/open project issues.md`;
3. `dd_twin/README.md`'s ⚠-marked caveats;
4. **this session's own findings** (§1.-125 … §1.-128), which no earlier list can contain.

## §1 THE RULES OF VERDICT

* **PAID** — the debt no longer exists, and the entry **names the artefact that closed it**, so the
  claim is checkable rather than believed.
* **DISCLOSED** — it ships. **The exact shipping words are written in the ledger**, because a debt
  disclosed "in principle" is a debt not disclosed. ⚠ Driver §1(7): a debt **inherited from
  production** does not block the port; one **introduced by the port** must say so.
* **S-3** — new economics. Recorded, **sized**, and **not chased inside this driver**.
* ⭑ **A fourth is permitted and must be used where it is the truth: `RULED`** — a question that was
  open and has been **decided**, where the decision is the disposition (the diagonal-companion
  state question, the solver-extension mixture). Calling a ruled design choice a "debt" implies
  work outstanding that the register has already refused.

## §2 PREDICTIONS

* **P-1** The ledger runs to **20 or more** entries. The driver names nine; the register's tails add
  five; this session adds at least five more.
* **P-2** At least one debt appears in **exactly one** of the four sources — i.e. the four-source
  derivation is not redundant. ⭑ Genuinely open.
* **P-3** **D4 is not an independent debt**: the register records it **folded into D2**.
* **P-4** No entry comes out **PAID** that this session paid — Stages 1–4 *measured and disclosed*;
  they closed no economics. The PAID entries are all **inherited** (§1.-95's stopping rule, paid at
  §1.-117).
* **P-5** No battery token moves; Checks T/U/V/W/X unchanged. This stage writes prose only.

## §3 KILL CLAUSES

* **K1** A debt is found that the ledger cannot classify under PAID / DISCLOSED / S-3 / RULED →
  **it is listed with the verdict `UNCLASSIFIED` and named as a gap**, never dropped.
* **K2** Any battery token moves → **S-1**. **K3** Check T/U/V/W/X red → halt.
* **K4** A "debt" that is already closed in the register is listed as **PAID with its closing
  artefact**, not re-opened. ⚠ K4 has fired in three consecutive passes; the discipline is to check
  the artefact before asserting a gap.
* **K5** Writes confined to `research/dd_twin_finish_2026-08-23/`, the three record files, and
  `dd_twin/*.log`.
* **K6** ⭑ **NO DEBT MAY BE MARKED `DISCLOSED` WITHOUT ITS SHIPPING WORDS PRESENT IN THE LEDGER.**
  An entry reading "disclosed — see the register" is not a disclosure; it is a pointer to one, and
  Stage 6 would inherit a promise instead of a sentence.

## §4 MAY / MAY NOT

**MAY**: write `research/dd_twin_finish_2026-08-23/DEBT_LEDGER.md`; update the three record files.

**MAY NOT**: **pay any debt** — Stage 5 is an adjudication, and paying one is a model change with a
ruling of its own; touch production or any `dd_twin/` code or artefact; commit, push, branch, stash.
