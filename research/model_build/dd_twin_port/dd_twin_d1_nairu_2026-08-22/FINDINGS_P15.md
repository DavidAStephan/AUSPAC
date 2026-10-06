# FINDINGS P15 — LEG B: §1.-107's kill is VOID on the current harness, and three of my predictions died

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 009b4b95 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Rule `DECISION_RULE_P15.md`, pre-registered and not edited. Probe `dd_twin/probes/pf_legb_probe.m`
— a seventh successor, and deliberately **not** `pf_legb_tol_probe.m`, whose §1.-107 verdict was
recorded and not accepted because it omitted `termPE` from LEG B's real call. **No default moved;
the 1e-10 wall untouched; nothing adopted.**

## The five legs, and the fields no pass had ever printed for LEG B

| leg | `termPE` from | `ok` | `iter` | `dynatol.f` | `absres` | **`relres`** | `absres/tolf` | vs wall |
|---|---|---|---|---|---|---|---|---|
| **A** `hosts` / 1e-12 | `hosts`@400 | true | 4 | 2.582e-08 | 3.607e-09 | **5.153e-10** | **0.140** | fail |
| **B** `hosts` / 1e-13 | `hosts`@400 | true | 5 | 2.582e-09 | 3.638e-12 | **4.417e-16** | 1.41e-03 | **PASS** |
| **C** `hosts` / 520 PE | `hosts`@520 | **false** | 201 | 1.526e-09 | 1.676e-09 | 1.143e-11 | **1.098** | fail |
| **D** `hosts` / own FP | own @T=200 | **false** | 201 | 2.534e-09 | 6.293e-09 | 4.322e-11 | **2.483** | fail |
| **E** `none` (control) | `none`@400 | true | 5 | 2.597e-09 | 3.638e-12 | 4.381e-16 | 1.40e-03 | PASS |

* **P-AA0 held** — leg A reproduces §1.-107's **5.153e-10** to four digits, and it took an explicit
  `tolrel = 1e-12` override to do it, because §1.-112 moved the default. §1.-107's own lesson
  ("pinning is not a one-time act") applied to §1.-107's own record.
* **P-AA5 held** — the control reads **4.381e-16**, exactly the shipped report.
* **P-AA1 REFUTED** — leg B reads **4.417e-16**. The tolerance alone fixes LEG B *completely*.
* **P-AA3 REFUTED** — leg D, my starred prediction, does **not** converge (`ok` false at `maxit`).
* **P-AA4 REFUTED** — leg A's `absres/tolf` is **0.140**, not the < 0.1 I predicted.

## ⇒ Clause 2: STOPPING RULE AFTER ALL. §1.-107's LEG B kill is VOID on the current harness.

## ⚠ Why I got it wrong, and it is the §1.-111 pattern for the fifth time — this time in a *prediction*

I inferred *"the wall is not binding at T = 200"* from the **control** leg's `absres/tolf` of
1.401e-03. Under `hosts` that ratio is **0.140** — a hundredfold different regime, and squarely the
§1.-107 *"a wall passing at 7 % of its budget is not evidence of health"* territory. **I imported a
binding-ness measurement from a configuration where it had not been measured.** The clause list still
returned the right answer because it was written to cover the outcome I thought unlikely.

**And a new failure mode worth its own note.** P-AA2's prose said *"leg C stays ≥ 1e-10"*; leg C's
`relres` is **1.143e-11**, which is *below* 1e-10 — so the prose is false. The predicate was scored
**true** because clause 8 defined **"clears" = `ok` true AND `relres` < 1e-10**, and leg C does not
converge. Only the pre-registered definition saved it. **Define the predicate once, precisely, and
let each prediction refer to it — do not restate it loosely per prediction.**

## ⚠⚠ The large claim, and what actually licenses it

With this, every measured PF objection to the carried-residual convention is accounted for:

| objection | status |
|---|---|
| §1.-107's **LEG B** kill (5.153e-10) | **VOID on the current harness** — 4.417e-16 at `TOL_REL` = 1e-13 |
| the no-shock **fixed point** (6.945e-11) | passes the 1e-10 wall, and always did |
| §1.-108's **LEG C** 8× | its own window is at the floor (4.458e-16); a `PESTAR`-**value** debt (§1.-110) |
| the **residual-field wedge** | one boundary wedge, horizon-**invariant**, Q1–400 window 4.360e-13 at 2T = 520 (§1.-113) |
| **D3** / normalisation artefact / truncation / global | each refuted with its own measurement |

**⛔ This does NOT license adoption, and this pass does not claim it.** Establishing it needs the
full convention battery — flipping `res_carry` and re-running everything — which is exactly the
⛔ `DECISION_RULE_H.md` clause 1 ruling reserved for the principal since §1.-105 and honoured by ten
passes.

## ⚠ And a caveat that should travel with the good news: the passing point is not robust

Legs **C** and **D** are small perturbations of leg B — the same convention, the same horizon, a
`PESTAR` derived 120 quarters further out, or derived at T = 200 itself — and **neither converges**
(`ok` false at `maxit` = 201, with `absres/tolf` of 1.098 and 2.483, i.e. *at or above* the wall).
So leg B passes at the floor while two neighbours in configuration space do not converge at all.
**The shipped configuration works; the neighbourhood is thin.** That is a property of the convention
under PF that no single passing number conveys, and it belongs in any adoption decision.

⚠ Note also that leg D refutes hypothesis (iii) directly: deriving the terminal condition at
T = 200 is **harder**, not easier, so `pf_exhibit_setup`'s "derive once at 2T and hold fixed" is not
the cost — it is doing work.

## What is settled

1. **LEG B passes under the shipped harness** (`TOL_REL` = 1e-13): 4.417e-16 against a 1e-10 wall,
   where §1.-107 measured 5.153e-10 at 1e-12. Reproduced, then cured, in one run.
2. **The mechanism is the stopping rule**, the same §1.-111/-112 class — leg A was at **14 % of its
   budget**, not comfortably inside it.
3. **The imposed-`PESTAR` hypothesis is refuted** by leg D, and the longer-horizon-`PESTAR`
   hypothesis by leg C.
4. **The convention's PF blocker chain is measured out** — and adoption is still the principal's.
