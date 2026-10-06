# ⛔ DECISION MEMO — lift the §1.-90 kill? (and one wall redesign the pass surfaced)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: efd99de3 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-94. The deliverable the driver `research/sessions_archive/NEXT_SESSION_dd_twin_scale_hygiene.md` §S4
requires: *"If K6 and K7 are green, write the one-page memo … and STOP for the principal to lift
the kill."* Evidence: `FINDINGS.md` (this folder), `before/` and `after_s3/`, and the tracked twin
reports. **No ruling is taken here.** Production untouched; R6 holds; nothing committed.

---

## R-S1 — LIFT THE §1.-90 KILL? **Recommended: YES.**

### The kill, and what it turned on

§1.-90 killed the consumption state port at K6 because the +10 % permanent-commodity **shocked**
path lost backward solvability at **Q312 < `T_ec` = 346**, so T2/T3 could not be evaluated and the
pre-registered kill clause fired. §1.-92 probed a NAIRU re-anchoring and read INCONCLUSIVE.
§1.-93 measured the cause: the **absolute-tolerance class**, not economics — the same path solved
the full horizon at a loosened `dynatol.f = 1e-8`, nothing diverged, and a derived absolute wall
(B1) was refuted because no single absolute tolerance serves a 12.4-order span. The ruled pay was
**scale hygiene, generalised**. It has now been paid.

### The measurement, at the UNCHANGED typed tolerance

| | §1.-90 / §1.-93 | now (§1.-94) |
|---|---|---|
| **probe A death quarter `D`** at typed `dynatol.f = 1e-9` | **312** | **347 of 346 — the full horizon** |
| … at maxit 1000 / 1e-8 / both | 312 / 347 / 347 | **347 / 347 / 347** |
| NAIRU sweep δ = 0…0.50 pp | 312 / 321 / 347 / 347 / 347 ("floor luck") | **347 / 347 / 347 / 347 / 347** |
| `tot_parking` `T_shk` | Newton death @Q312, script crashed | **346 = requested** |
| WALL T2 / T3 | unevaluable | **7.760e-09** / **0.994900** = imposed `theta_ibm` |
| `pilot_gate` | ALL PASS (K5) | **ALL PASS**, WALL 6 all five ll components loaded |
| parity 1 consumption | 84.79 % of certified | **84.79 %** — reproduced |
| signs + `fx_ok` | all 8 | **all 8** |

**Nothing was loosened to get this.** `dynatol.f` stays the typed 1e-9; `maxit` stays 200; no
wall was widened. The probe's control was restated (not widened) and still fires: an unreachable
1e-13 kills the path at Q5.

### Why the evidence is stronger than "the wall now passes"

The same pass moved **`T_valid` 400 → 520 on the *unported* twin** — the no-shock ladder's 520
rung, which died at Q457 for every session since §1.-82, now solves. The port had nothing to do
with that. Two independent backward-Newton horizons extended under the same change, which is what
a tolerance-class diagnosis predicts and an economics-class diagnosis does not.

### The cost of lifting, stated

* The consumption port becomes live, and with it a **large** permanent-ToT response: `AU_Y_GAP`
  +5.8 %, `AU_U_GAP` −4.54 pp at Q346 from a +10 % commodity level. It is **bounded** (every
  20-quarter growth ratio 0.975–1.003, no geometric flag) and it is a **comparator finding**, not
  a wall — carry it into the `eps_tot_perm` legs of the cutover package and into stage 5's NAIRU
  item, per §1.-93.
* **D1 (the NAIRU) stays an unpaid economic debt.** Lifting the kill does not pay it and does not
  claim to; §1.-93 decoupled the two and this session confirms the decoupling by measurement.
* K7 (the PF half) is **not scored** — see R-S2. If the principal wants the lift conditional on
  K7, the lift waits on R-S2.

### Options

* **A (recommended) — LIFT.** The port stays applied; record the consumption state port as DONE in
  the roadmap ledger; stage 3's rollout (`ih`, `ib_nm`, `pQ_nm`, `n_nm`, trade, financial/FX)
  proceeds in the scoping §4 order under R-B2.
* **B — lift conditionally**, after R-S2 is ruled and the PF half re-read.
* **C — do not lift**; revert the port and keep the scale-hygiene pass alone. Nothing in the
  evidence supports this: the stated kill criterion is met at the stated tolerance.

---

## R-S2 — THE PF HARNESS'S LAST TYPED ABSOLUTE WALL. **Recommended: restate it, as its own pass.**

The pass surfaced this; it did **not** create it, and **nothing was changed** (see below for why).

`pf_solve_twin`'s wall is `max(1e-9, 8·eps(scale))`. The `max`'s 1e-9 floor was there so the
derived wall could never be *tighter* than §1.-80's typed value, and it was inert only because the
scale was unhygienic. Measured now (`dd_twin/probes/pf_stall_probe.m`, new):

| | before | after |
|---|---|---|
| absolute residual, worst on `AU_COE` | 3.725e-09 | **3.9788e-09** — *essentially unmoved by the rescale* |
| the derived wall it is judged against | 5.960e-08 | **1.000e-09** (the floor now binds) |
| verdict | converged, 5 iterations | **stalls bit-exactly, fails at maxit 201** |
| **relative residual** — the twin's own stated assertion | 2.197e-14 | **2.2124e-12**, passing its 1e-10 wall **on both sides** |

So `pf_phase2_probe` aborts at its PESTAR seed solve and §6.2 / §6.3 / §6.5 did not run.
`PF PHASE-0 PROBE: PASS` is unaffected.

**Why nothing was changed here.** `DECISION_RULE.md` §5 set this pass's standard for restating a
wall — *the restated form must be shown to be TIGHTER than the literal it replaces* (which is how
`pilot_gate` WALL 2 was handled: 1.000e-04 → 6.940e-07, 144× tighter). Every candidate fix for the
PF wall is **looser** at the failing rung. Making it anyway would be tuning a wall to pass. And
wall redesigns in this migration are the principal's — §1.-85's ladder criterion and §1.-87's
`T_valid` both went to a checkpoint.

### Options

* **(a) recommended — make the PF wall genuinely scale-relative**: `dynatol.f = REL·scale` with
  `REL` pre-registered, and move `pf_phase2_probe`'s assert from Dynare's absolute `dP.ok` onto
  `d.relres` against its existing 1e-10 wall. This is `pf_solve_twin`'s own documented doctrine
  (*"the correctness assertion is the RELATIVE residual"*) finally applied to the gate as well as
  to the report. Cost: it is a LOOSENING of the absolute wall and must be published as one, with a
  visibly-failing negative control and a before/after on LEG C and the §6.2/§6.3/§6.5 exhibits.
* **(b)** drop only the `max(1e-9, …)` floor. ⚠ Measured to be **wrong**: `8·eps(1.5e4)` = 1.5e-11
  at the failing rung, i.e. tighter still.
* **(c)** leave it; the PF half of the battery stays red and the twin's forward regime is
  unusable until stage 6. Not recommended — §1.-85's `PF PHASE-2 PASS` is a certified result and
  should not be lost to a literal.

---

## STOP

The session stops here for **R-S1** and **R-S2**. The port is left **APPLIED** so the principal
can read the green battery on disk; the tree is dirty for the human, who commits. If R-S1 is
declined, `git checkout` of the `dd_twin/` sources reverts the port and the scale-hygiene pass
alone stands (`after_s3/` is its archived battery).
---

## RULING (principal, 2026-08-22): **"ok, commit push then keep working on implementation"**

Taken on the memo above, immediately after it was presented. Recorded here per the §1.-87
pattern, and **disclosed as delegated** — the instruction ratifies the memo's recommendations
rather than naming them one by one, so both are implemented as recommended and each is one line
to flip:

* **R-S1 → A, LIFT.** The §1.-90 kill is lifted; the consumption state port STAYS APPLIED and is
  recorded as DONE (session 1) in the roadmap ledger. Stage 3's rollout proceeds in the scoping
  §4 order.
* **R-S2 → (a), the recommended restatement.** The PF harness's absolute wall becomes a STOPPING
  rule measured in the model's own units, and `pf_phase2_probe`'s gate moves onto the RELATIVE
  residual it already computes. Executed as its own pre-registered change with a
  visibly-failing negative control and a published before/after
  (`DECISION_RULE_RS2.md`, `FINDINGS_RS2.md`).
