# FINDINGS D3 — the honest PORT ceiling, re-derived. **The driver's §2.1 conclusion is refuted.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->
<!-- twin: endo 333 (aux 67) | exo 116 | param 688 | mod_sha1 37693375f9ac | coverage 133/377 = 35.3 % -->

Driver `research/sessions_archive/next_session.md` §3 **D3** and §2.1, which asked for exactly this and said:
*"DO NOT TRUST MY ARITHMETIC ON THAT EITHER … Re-derive it and write the number you get into the
register."* This is that re-derivation. **It does not confirm the driver.**

## §1 THE HEADLINE — TWO DIFFERENT QUANTITIES WERE CONFLATED

§2.1 says: subtract the refused, out-of-scope and permanently-substituted steps from the objects
packet and *"the honest PORT ceiling is far lower"* than 53.3 %.

⛔ **That inference does not hold, and the reason is that it is about the wrong object.**

| quantity | what it is | verdict |
|---|---|---|
| the **packet's yield** | how much coverage *those twelve objects* deliver | ⭐ §2.1 is **RIGHT**, and PQ1 measured it: step 2 delivered **zero** |
| the **port's ceiling** | how many of 377 rows can **ever** be PORT | ⛔ §2.1 is **WRONG** — it is far **HIGHER** than 53.3 %, not lower |

The packet is a *build order*, not a bound. Nothing about steps 2/5/8 being permanently
substituted makes any row *outside* the packet unreachable. §2.1 subtracted from the packet and
then reported the remainder as a property of the port.

## §2 THE MEASUREMENT — AND THE MODEL THAT WOULD HAVE MADE THE DRIVER RIGHT IS REFUTED

For §2.1's conclusion to hold, contamination would have to **propagate**: a row reading a
permanently-substituted object could not itself be PORT. That is the `pQ_level_nm_cyc` rule
(`coverage_map_pin.txt:101`, *"INHERITS ITS INPUT'S VERDICT"*) applied transitively.

I computed the closure over the reference graph (377 equations, 1012 endogenous edges), seeded
with every row carrying an existing written ruling: the VA-deflator spine `pQ_level`,
`pQ_level_nm`, `pQ_level_nm_cyc` (§1.-245(7) PERMANENT), `ln_Leff_cyc` (§1.-254(3) REFUSED), and
`dln_y_star_ag` / `dln_y_star_nm` (§1.-186 Tier C).

| model | blocked | implied ceiling | **rows it contaminates that are ALREADY PORT** |
|---|---|---|---|
| ruled seeds only, **no** propagation | 73 | **304 / 377 = 80.6 %** | **1** |
| ruled seeds, **strict transitive** | 312 | 65 / 377 = 17.2 % | ⛔ **82** |
| + MINT, DDFORM transparent | 296 | 81 / 377 = 21.5 % | ⛔ 69 |

⛔⛔ **THE TRANSITIVE MODEL IS REFUTED BY 82 COUNTEREXAMPLES SITTING IN THE TREE.** It says 82
equations can never be PORT that **are pinned PORT today**, each adjudicated against both `.mod`
files. `dln_c`, `dln_g`, `dln_k`, `DSR_gap`, `def_p_M_level`, `dln_Q_nm_dem` and 76 others.

**And the repo already states why**, in the `pibar_au` row of `coverage_map_pin.txt:54`:

> *"⭐ THAT IS THE `pi_au` ROW'S FIDELITY QUESTION, NOT THIS ONE — **the inventory is per
> equation**, and this equation's own form and constants are production's."*

Contamination is **not** a graph property. A row is SUBST when the substituted object *is* its
content (`pQ_level_nm_cyc` is nothing but the de-drifted VA deflator); it stays PORT when the
substitution is one input among several and the equation's own form and constants are
production's. That is an **adjudication per row**, and it is why no arithmetic returns the ceiling.

## §3 WHAT CAN HONESTLY BE SAID — A BRACKET, NOT A NUMBER

- **Floor — reached today: `133/377 = 35.3 %`.**
- ⭐ **Hard ceiling — `344/377 = 91.2 %`.** 33 rows can never be PORT by an existing written
  ruling and *no* propagation assumption: 6 ruled seeds + 12 MINT (production's insulated belief
  VAR, never cherrypicked — Design II) + 15 DDFORM (the `ll→dd` rewrite, never counted).
- **The realistic ceiling is below that and is not computable today**, because it depends on 126
  UNADJUDICATED rows, each needing the per-equation judgement §2 describes.
- **The deflator spine's true cost is 32 rows, not "+24 nominal" and not the whole downstream
  cone:** 30 UNADJUDICATED + 2 SUBST direct readers. **Zero are currently PORT.** Those 30 are
  where the spine's permanence actually bites — among them `e_level`, `piQ`, `pi_c`, `rp_k` and
  all thirteen `share_*_nom` rows. **96 of the 126 unadjudicated rows are not one hop from the
  spine at all.**

⇒ **Plan against the bracket `[35.3 %, 91.2 %]` and against *defects closed*, never against a
packet ceiling.** §2.2's "FINAL SHAPE = every disclosed defect CLOSED or RULED" is unaffected by
any of this — which is the driver's own best point, and it survives its §2.1 being wrong.

## §4 A SECOND FINDING, FOUND BY THE CONTROL — `ib_m_hat`

The one-hop model contaminates exactly **one** currently-PORT row, and it is worth naming.
`ib_m_hat` (`au_pac.mod:2389`) is pinned **PORT** (`coverage_map_pin.txt:61`) and reads
`ln_Leff_cyc` — **REFUSED by §1.-254(3)** — at **unit weight**, and it is **not** a dead edge
(`dead_edges` for that row is `i_gap`, i.e. `sigma_ibm = 0`; the labour term is live).

The twin's `AU_IB_M_O` (`consumption_joint.mod:1841`) carries `au_ibm_leff*AU_ELS_L` with
`au_ibm_leff = 1`. **The PORT is defensible in substance** — both sides are the effective-labour-
supply input at unit weight — but the two are *built differently*: production accumulates five
trend growth rates (`dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star + dln_lambdaN`,
`:2491`) while the twin composes three levels (`log(1-AU_UBAR_EFF/100) + AU_EFF_L + AU_LSUP_L`,
`:2402`).

⚠ **The defect is the DISCLOSURE, not (on this evidence) the verdict.** The pin note reads in
full: *"quasi-rent cash-flow target; kind='dl' DECLARED (§1.-46)"* — it does not mention the
labour leg at all, so a reader cannot tell that a PORT row's second term rests on an object the
register **refused**. `[stated]` that the note is silent; `[inferred]`, **not** measured, that the
two constructions agree numerically — this is Check N S2's own stated limit (*set membership is
not specification equivalence*) and settling it needs a measurement nobody has made.
**Action taken:** the note is extended to disclose it. **Not** re-pinned SUBST — that would be
imposing a verdict on an inference, which §8 forbids in exactly this direction.

## §5 REPRODUCE

```
python3 dd_twin/aux/make_coverage_inventory.py     # regenerates coverage_inventory.csv
# then: read the `relation`, `reads`, `dead_edges` and `blocker` columns; the closure is a
# fixed point over `reads` restricted to production-endogenous names (1012 edges of 377 rows).
```
⚠ **The `blocker` column is the TEXT column the inventory itself warns "fails in BOTH directions"
(six measured cases). §3's numbers come from the `reads` graph and the `relation` column, not from
`blocker`.**
