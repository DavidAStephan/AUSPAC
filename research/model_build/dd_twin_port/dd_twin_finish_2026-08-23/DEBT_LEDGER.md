# DEBT LEDGER — dd-twin driver STAGE 5 (DONE(7))

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**Rule** `DECISION_RULE_P37.md` (pre-registered, not edited). **Exit:** no debt unlisted, and every
DISCLOSED one carries **the words it ships in**.

⚠⚠⚠ **THE FAILURE MODE OF THIS STAGE IS OMISSION, NOT MISCLASSIFICATION.** Stage 6's handover entry
is built from this file, so a debt missing here is **laundered by the port**. The enumeration is
therefore derived from **four independent sources** — the driver's §4 STAGE 5 list, the register's
standing `Debts:` tails, `dd_twin/README.md`'s ⚠ caveats, and this session's own findings
(§1.-125…§1.-128) — and anything present in one and absent from the others is listed anyway.

**Verdicts**: **PAID** (gone; the closing artefact is named) · **DISCLOSED** (ships; shipping words
written) · **S-3** (new economics; recorded, sized, not chased) · **RULED** (was open, has been
decided; the decision *is* the disposition) · **OPEN** (a guard gap, sized).

---

## §1 THE ECONOMICS DEBTS

### D1 — the gap-identified, circular NAIRU · **DISCLOSED** · *inherited from production*
> **Shipping words:** *"The twin's NAIRU is gap-identified and therefore circular: potential output
> is defined off a gap that is itself measured against potential (§1.-76). **This is production's
> defect, not the port's** — the twin reproduces it faithfully, and §1.-105 dissolved the '+6 %
> baseline boom' that had been read as evidence for it (the boom was the projection's residual
> convention). It is a **dated, disclosed limitation** of both models. **D1 SHIPS DISCLOSED AND
> DOES NOT BLOCK CUTOVER.** A reader must not conclude from the port being finished that the NAIRU
> question is settled; it is not, in either model."*

⚠ Driver §1(7) requires these words to appear **in the handover entry**, or "the port has quietly
laundered a known defect".

### D2 — weak rate channels · **S-3** *(sized, not chased)*
Measured: the user-cost channel carries **~14 %** of `AU_IB_NM`'s peak response with production's
sign; the other **~87 %** is the §1.-78 demand accelerator (`probes/rkb_channel_probe_report.txt`).
⭑ **The attribution was corrected at §1.-119 and the correction is the load-bearing part**: this is
a channel-**STRENGTH** result, **not** a target-**CONTENT** gap — the chain `AU_I_GAP → AU_I10Y_GAP
→ AU_RKB_GAP →` the target is **live at every link**, which is why §1.-97 adjudicated `ib_nm` a
**null port** rather than porting a state. Paying it means re-estimating or re-specifying a
transmission elasticity: **new economics, S-3.**

### D3 — the nominal-level near-unit-root · **DISCLOSED** · ⭑ *refined by measurement at §1.-128*
> **Shipping words:** *"Nothing in the twin pins the **nominal level**: wages are homogeneous in
> prices and prices in wages. **Measured at §1.-128** under a permanent commodity shock, both
> nominal levels are still drifting at Q190 at a **common** rate (`AU_W` 5.824e-05, `AU_PQ`
> 5.086e-05 per quarter, agreeing to 1.145x) while the **real wage** and **every real host** have
> settled an order of magnitude below. ⭑ **It is a NEAR-unit-root, not an exact one**: the drift
> **decays**, with half-lives of **73.7 and 65.9 quarters**, so the nominal level *is* eventually
> pinned — on a horizon far beyond any policy horizon. A decaying drift is a **documented
> limitation**; an accelerating one would have been a correctness failure, and the probe was written
> to distinguish them before it was run."*

### D4 — the EH joint-expectation debt · **RULED — not an independent debt**
The register **folds D4 into D2** (*"D4 EH joint-expectation — FOLD INTO D2"*). Listed here so the
driver's own §4 list is fully accounted for, and so no future reader hunts for a missing D4.

### The MAGNITUDE parity gap · **DISCLOSED** *(§1.-119 attribution, §1.-120 ruling)*
> **Shipping words:** *"The twin's response **magnitudes** are not walled. 15 of 15 magnitude legs
> sit outside their reference bands (15x–148x), attributed to belief-layer content that is
> **measured absent and permanent** — `yh_ratio_hat` (54.6 % of production's consumption
> expectation, no constructible twin state), `ih`'s `a_ih_ph`/`a_ih_pnew` (no house-price index, no
> IH deflator), `n_nm`'s population leg (killed at K7 above the measured kind-ll persistence
> ceiling), and exports' `w_x_res`/`w_x_ag` (61.6 % of that block's weight). **No scheduled work
> closes these.** ⚠⚠ **THE COST, IN THE REGISTER'S OWN WORDS: THE TWIN SHIPS WITH NO BLOCKING TEST
> THAT ITS RESPONSES ARE THE RIGHT SIZE.** The 1e-2/5e-2 bands are retained and printed with each
> leg's multiple of the band; they compute no flag."*

### PHASE · **2 × S-3 + 2 × DISCLOSED** *(§1.-125)*
**Business investment** and **dwelling** → **S-3**: the certified peak quarter is *reachable* by an
EC speed inside the twin-to-production range (`au_ecm_pac_binv` 0.0586 → ≈0.0848; `au_ecm_pac_ih`
0.0790 → ≈0.1827). **Sized, and not chased** — production's speeds are estimated on a different
object (§1.-71) and *never impose a stylised fact against a significant estimate*.

**Consumption** and **prices** → **DISCLOSED**:
> **Shipping words:** *"The twin's consumption and price peaks arrive ~20 and ~32 quarters late and
> the certified quarter is **unreachable at any host speed in the twin-to-production range**. Their
> composite targets do peak late (Q28, Q27), but the lateness is dominated by a component whose
> **derived** reference closure reaches a twin PAC host (`AU_HH_OCOR_L` 86.1 %, `AU_PQ_O` 99.9 %) —
> so it is **the same estimated-speed fact restated one equation upstream**, not absent belief
> content. **Phase remains a BLOCKING, RED wall on all four legs**; nothing was demoted."*

### `pf_gates_twin` WALL W3e · **DISCLOSED** *(§1.-128, ships with D3)*
> **Shipping words:** *"`WALL W3e` — PE jumpers must revert under a permanent shock — is **RED and
> was never softened**. It fails on `AU_W` at 8.819e-02 against a 5e-2 band. **Measured attribution:
> it is D3 surfacing in a reversion test** — a PE jumper is a discounted forward sum, so a host
> whose nominal level is still drifting at Q190 cannot have a settled jumper. ⚠ **The `ec >= 0.05`
> exemption is load-bearing and the honest count outside the band is TWO, not one**: `AU_PQ` sits at
> `ec = 0.0491`, exempted by 0.0009, with the second-worst ratio in the table (8.147e-02). Both are
> the twin's nominal hosts; all eight real hosts are inside. **The cut was reported, not changed.**"*

## §2 THE CONVENTION CAVEATS (§1.-118, four) — all **DISCLOSED**

| # | caveat | shipping words |
|---|---|---|
| C1 | **T7 ≠ the model** | *"`WALL T7` passing under `res_carry='hosts'` means the projection no longer teleports each block to its fitted target — **not** that the model became stable. A change in T7 under this convention is not a change in the model."* |
| C2 | **the passing point's neighbourhood is THIN** | *"`pf_legb_probe` legs C and D are small perturbations of the shipped configuration — a `PESTAR` derived at 2T = 520, or at T = 200. §1.-121 measured leg C **now converging** (4.635e-16) under the per-equation rule; **leg D still does not**. The shipped configuration works and one named neighbour does not."* |
| C3 | **`res_decay` = 1.0** | *"`res_decay` stays **1.0** — ruled explicitly at §1.-120, having been 1.0 by default and not by decision from §1.-105 to §1.-119 — so the launch disequilibrium is **carried forever** rather than closed. Rule H's decay legs H4/H5 were **never ruled** and remain a live design question."* |
| C4 | **the §6.2 exhibit was re-pinned** | *"§1.-118 re-pinned the §6.2 exhibit (twin-PF business inv −0.0703 @Q11 → −0.0783 @Q12; parity-1 business inv 6.45 → 7.41 % of certified). **Prose quoting the pre-§1.-118 peaks is stale.** Check U guards the numbers; §1.-119 corrected 16 claims at the generator."* |

## §3 THE MACHINERY DEBTS

| debt | verdict |
|---|---|
| **The PF per-equation stopping rule** (§1.-95) | ⭑ **PAID at §1.-117.** `pf_solve_ramp` runs each rung through `pf_solve_pereq` until its per-equation residual stops improving — **no stopping tolerance at all** — and the caller's **unchanged 1e-10 wall** is the only test. Closing artefacts: `model/pf_solve_ramp.m`, `model/pf_solve_pereq.m`. |
| **The `T7-D` tautology** (§1.-119) | **DISCLOSED.** *"`tot_parking`'s T7-D block was built to run `'hosts'`/12 as a counterfactual against a `'none'` wall; §1.-118 made `'hosts'`/12 the default, so it now **re-derives WALL T7 and reports that it agrees with itself**. It is labelled a tautology in place and left computing exactly what it computed — inverting the counterfactual is a **behaviour** change, not a prose fix."* |
| **The coexisting stopping rules** (§1.-122) | ⭑ **RULED — CLOSED NEGATIVE**, decided in the driver §5 on §1.-122's measurement. `TOL_REL` is **not binding** on any live solve (ratios 0.001–0.011), `relres` is **bit-identical** under both rules, and extending the per-equation rule to `pf_solve_twin`'s ~16 call sites **flips one gate flag at unchanged accuracy** because `d.ok` means a different thing on the two paths. **It buys nothing and costs a gate-semantics rewrite.** The mixture is a **ruled state**, not an open question. |
| **`opt.maxit` routes controls to the legacy path** (§1.-117) | **DISCLOSED.** *"`opt.maxit`, if set, routes to the legacy single-call path — which is what preserves every negative control that stops Newton short to make a wall visibly fail. It also means **the controls are not exercised under the per-equation rule**: a disclosed coverage gap, not a hidden pass."* |
| **The diagonal-companion STATE question** (§1.-97) | ⭑ **RULED — a DESIGN decision, not a debt.** Every cross-state `h` in the twin is **exactly zero** because the companions are diagonal AR(1) systems, so a state can enter the expectation of **its own component only**. Sized and justified per block. Calling it a debt would imply outstanding work the register has already refused. ⚠ It is *why* the twin's expectations are weaker than production's gap-space belief VAR, and that consequence is carried by the **magnitude** entry above. |

## §4 THE STRUCTURAL ABSENCES

| debt | verdict |
|---|---|
| **`AU_PIW_GAP` is autonomous** (§1.-125/-126) | **DISCLOSED.** *"The wage-inflation gap enters the price target at a weight ported from production's **dominant** price loading (`a_pQ_w` = 0.4367) and is an **AR(1) in its own residual with no driver whatever**, so the term contributes **exactly zero** on every shock. It is the **only** autonomous composite-target component in the twin, across all seven targets. Six perceived companion states receive a **realized** law from another block at cherrypick; **`AU_PIW_GAP` alone did not**. ⚠ Do **not** read this as 'the twin has no wage→price channel' — the channel is alive via `AU_PQ_O`→`AU_W` and the host's `au_pq_ulc_sr` ULC term (157,670x on the drop-one control). What is dead is the **component**. The analogous realized law is **constructible** from objects already in the model. **CHECK X reports it OPEN on every run until it is paid.**"* |
| **Population carried twice + the dwelling-stock anchor** (§1.-96) | **DISCLOSED** — carried unchanged from §1.-96; both are named, sized absences in the dwelling block's target construction. |
| **`a_n_pop` + the kind-ll persistence ceiling** (§1.-99) | **DISCLOSED.** *"`n_nm`'s population leg was **killed at K7** on a perceived persistence of 0.9863, above the measured kind-ll ceiling bracketed at (0.9775, 0.9863). Predict WALL 6 from **perceived persistence**, never from the weight."* |
| **Exports' two sectoral-capacity absences** (§1.-100) | **DISCLOSED** — `w_x_res`/`w_x_ag`, **61.6 %** of `ln_x_eq`'s weight, absent and measured permanent. Feeds the magnitude entry. |

## §5 THE GUARD GAPS (§1.-126) — **OPEN**, sized

| id | question that survives | size |
|---|---|---|
| OPEN-2 | a twin `check_length_alignment` — no estimator may align two differently-dated artefacts by length | ~0.5 day |
| OPEN-3 | a twin Tier-3 **LEG D** — the `kappa_w` lambda-drift class | ~0.5 day |
| OPEN-4 | a twin **C21 fragility register** — parameter-perturbation robustness | ~1–2 days |
| OPEN-5 | a twin **`irf_uncertainty_bands`** (the C18 fan); depends on OPEN-4 | ~1 day |

> **Shipping words:** *"**The twin's guard set is thinner than production's by four sized items.**
> ~30 production guards were adjudicated (12 analogue-running, 7 re-pointed, 9 retired with a
> written 'what stops existing'), and these four carry no analogue. Stage 6 must state this rather
> than imply guard parity."*

## §6 STATED LIMITS OF THE TWIN'S OWN GUARDS — **DISCLOSED**

* **Check T** is blind to a claim naming no `AU_*` variable in its window (§1.-119) — which is how
  the §6.2 attribution paragraph went two rulings stale.
* **Check X S1/S3** detect an autonomous *component*; they do not detect a component that moves but
  moves negligibly — that is WALL 6's job, and WALL 6's own limit is that a contribution ratio is
  not a variance decomposition.
* **The phase probe is PARTIAL EQUILIBRIUM** — target and forcing held at their shipped paths, so
  every arm is a **bound** on what a host's own speed can do, not a re-simulation.

## §7 HANDED BACK TO PRODUCTION, NOT PART OF THE PORT

Found while building the twin's guard ledger (§1.-126); these are **production's** inventory
defects and belong to production's register:

* ⛔ **Check J (`check_zero_loaded.py`) is invoked by no hook** — battery item 10 and a cheap-check
  in CLAUDE.md, absent from `.githooks/pre-commit`. **A guard nothing runs automatically.**
* ⚠ **Two different guards are both called "Check K"** (the hook's PV-discount guard; and
  `check_length_alignment.py`, whose docstring opens *"Check K: no estimator may align…"*).
* ⚠ **Check H is in the hook and in none of CLAUDE.md's lists** (`check_weight_closure.py`).
* ⚠ **Tier-3 sync has FIVE legs, not the four CLAUDE.md names** — LEG E is a provenance guard.

---

## §8 TALLY

**26 entries.** PAID **1** · DISCLOSED **15** · S-3 **3** · RULED **3** · OPEN **4**.
⭑ **Nothing is UNCLASSIFIED** (rule K1 did not fire).
⚠ **Nothing was PAID by this session** — Stages 1–4 *measured and disclosed*; they closed no
economics, and the one PAID entry was closed at §1.-117, before this driver began.
