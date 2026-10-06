# DECISION RULE F — step 3a (second pass): B-b's SIGN, B-c's required strength, and the LOOP

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-105. Successor to `DECISION_RULE_E.md`, which returned **VOID** by its own clause 5.
Probe `dd_twin/probes/brake_loop_probe.m`. **Report-only.**

## Why rule E voided, and the defect in it that I am disclosing rather than editing

Rule E's L1/L2 (`au_w_slack` ×5, ×25) **did not solve** — the Newton failed and surfaced as Dynare
7's broken failure-reporting path (`dynamic_backward_model_for_simulation` undefined, the symptom
the twin README already documents). Rule E's clause 5 treats "a leg diverges" as VOID, so the
probe voided and I am not re-reading it into a different branch.

**The clause was wrong and I am saying so rather than fixing it silently.** It conflated *the probe
broke* with *the model refused to solve under the override*. The second is a measurement. Rule F
does not inherit the conflation: a leg that fails to solve is reported as **NON-SOLVING at that
multiplier**, which is a result, and only a failure of the L0 control voids the pass.

## What rule E's surviving legs already established — all `[stated]`, controls held

* **P-E0 held**: L0 reproduced WALL T7 at +0.06330 (|d| 1.8e-06). The device is sound.
* **P-E1 held**: the null control moved (|d| 1.5e-02), so the slack leg is not inert.
* ⚠ **The null control moved the WRONG WAY.** `au_w_slack = 0` gives mean `Y_GAP` **+0.04852**
  against the shipped **+0.06330** — *removing* the slack leg makes the boom **smaller**, and
  `U_GAP` goes from −5.17 pp to −3.89 pp with it. The wage Phillips slack leg is not a brake on
  the level; on this projection it is an **amplifier**. Consistent with that, ×5 and ×25 do not
  solve at all.
* Rate loadings ×5 → +0.02361; **×25 → +0.00787, which PASSES T7**. The transmission family can
  move the level.
* `au_taylor_u_r` ×3 → +0.02150, so P-E4 was **refuted**: the signal is not irrelevant.

## The constraint rule E did not price, and it decides what "×25" is worth

All three B-c loadings are **production's own numbers**, not free twin parameters:
`sigma_nm_w = −sigma_nm/100` and `a_ih_uc_w = a_ih_uc/100` are **PORTS** (`business_inv_block_report.txt:60`,
`dwelling_block_report.txt:23`); `a_c_i` is **IMPOSED** and disclosed (`consumption_block_report.txt:14`).
`au_taylor_u_r = −0.0229` sits against production's implied reduced form −(1−0.9576)·0.644 = −0.0273.
So a multiplier materially above 1 on any of them is **a fabrication, not a port**, and the
twin's doctrine is that it ports production's spec. **A leg needing ×25 has not found a defect —
it has found that the lever is somewhere else.** That makes "what multiplier is actually needed"
the number this pass must produce, and it is the headline.

## The legs

`twin_baseline` re-run inside each leg; every override restored; restoration asserted. Statistic
throughout is WALL T7's (`mean AU_Y_GAP`, Q41..200, trend-ON, wall 0.01), reported beside
`U_GAP`, `I_GAP`, `PI_GAP`, and **mean log `AU_HH_DIR` less mean `AU_YSTAR_L`** — real labour
income against potential, the object the B-b sign story turns on.

| family | legs |
|---|---|
| **S** — B-b's sign, at multipliers that can solve | `au_w_slack` × 0, 0.5, 2, 3 |
| **R** — B-c's bracket | rate loadings × 2, 10, 15 (×1/×5/×25 known from rule E) |
| **Rd** — which rate loading carries it | `a_c_i` ×25 alone; `sigma_nm_w` ×25 alone; `a_ih_uc_w` ×25 alone |
| **F** — the §1.-104 amplifying loop, killed at each link | F1 `a_n_y_w`=0 (`Y_GAP`→employment target); F2 `a_yh_y`=`a_yh_u`=0 (the permanent-income gap legs); F3 `a_c_pv_ygap`=`a_c_pv_ugap`=0 (consumption's own PV gap legs) |

Family F is the leg rule E lacked. §1.-104 named the mechanism — *income → consumption → output →
slack → employment → income* — and rule E only ever tested **brakes on** that loop, never the loop
itself. A brake and a feedback gain are different objects and only one of them is what the level
is made of.

## Predictions — stated before the run, not edited after

* **P-F0** (control) L0 reproduces +0.06330 ± 1e-5. Otherwise VOID.
* **P-F1** mean `Y_GAP` is **monotonically increasing** in the `au_w_slack` multiplier across
  {0, 0.5, 1, 2, 3} restricted to the legs that solve — the leg amplifies.
* **P-F2** mean log `AU_HH_DIR` less potential is **higher** at ×1 than at ×0 — the amplification
  runs through **real** labour income, i.e. wages outrun the price pass-through.
* **P-F3** the smallest rate multiplier passing T7 is **> 10**.
* **P-F4** within family Rd, `a_c_i` alone closes **more** than either investment loading alone
  (consumption carries +5.14 lp of the level, §1.-104).
* **P-F5** at least one family-F leg closes **more** of the level than the whole rate family at
  ×25 — the loop, not the brake, is the object.

## The rule

1. **P-F1 ∧ P-F2 hold** → **B-b is REFUTED ON SIGN**, not on strength. It is struck from the
   step-3 menu and `FINDINGS_D` §3's recommendation is **withdrawn with the reason recorded** —
   the recommendation was mine, and it was wrong about the direction of the mechanism.
2. **P-F3 holds** → **B-c is refuted as a coefficient change**: closing the level needs > 10× three
   numbers the twin ports or imposes from production. Recorded as a refutation of the *lever*, not
   of the *channel* (the channel is live — `rkb_channel_probe`).
3. **P-F5 holds** → a **new option B-d** is named: the pay is the loop's own gain, not a brake on
   it. Step 3b **scopes** B-d — it touches estimated/ported target loadings, so it is a
   pre-registered pass of its own and a design ruling, not a build inside this one.
4. **P-F3 fails** (some multiplier ≤ 10 passes T7) → B-c is live at a defensible strength and step
   3b builds it.
5. **Every leg fails to close the level and P-F5 fails** → nothing in the twin's coefficient space
   closes it: **option C (disclose)**, drafted for the principal.
6. **L0 fails P-F0** → VOID.

A leg that does not solve is reported as NON-SOLVING and is excluded from the monotonicity test,
not treated as a pass or a failure of T7.

## Hard rules carried in

Production untouched. Nothing committed. Judged by the report token. `dynatol` pinned by
`twin_baseline`. `check_twin_claims.py` and `check_provenance.py` re-run after the prose lands.
