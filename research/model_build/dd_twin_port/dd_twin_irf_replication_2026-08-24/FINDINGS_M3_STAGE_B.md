# FINDINGS — M3 STAGE B: THE FOUR-SECTOR GAP DISTRIBUTION, AND THE FIRST MOVE IN THE HEADLINE

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: f5d393ee | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Executes `WORKFLOW_dd_twin_M3_DORMANT_COMPARATOR.md` §3 STAGE B under
`WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md`. Pre-registered in `DECISION_RULE_M3B.md` **before any
edit**. Production READ-ONLY, never run.

---

## §0 THE HEADLINE

| | M3 STAGE A | **M3 STAGE B** |
|---|---|---|
| ⭑ **MEAN(LIVE) — the fidelity number** | 85.6 % | **90.6 %** |
| `pQ_nm` (LIVE) | 73.51 % · sign 8/8 | **88.55 % · 11/11** |
| `c` (LIVE) | 83.30 % | **83.30 % — UNCHANGED** |
| `ib_m` (LIVE) | 100.00 % | 100.00 % |
| `ib_nm` / `ih` / `n_nm` (DORMANT) | 97.85 / 86.04 / 99.99 | **98.83 / 99.96 / 99.99** |
| MEAN(RESYNC) | 94.6 % | **99.6 %** |

⭑⭑⭑ **THE HEADLINE MOVED FOR THE FIRST TIME.** Every earlier stage raised only DORMANT scores.

---

## §1 ⛔⛔ THE DEFECT — THE CORE GAVE ONE STATE A COMPONENT'S LAW AND AN AGGREGATE'S WEIGHT

- `[name='AU_Y_GAP']` carries **`b_yhat_nm`'s law** (`au_pac.mod:2075`) ⇒ there it *is* `yhat_nm`.
- `[name='AU_PI_GAP']` / `[name='AU_U_GAP']` loaded it at the **FULL** `kappa_pi_belief` /
  `okun_map`, where production loads a **VA-weighted sum over FOUR sector gaps**
  (`:2103` / `:2106`) ⇒ there it *is* the **aggregate**.

**That pairing is one production never has**, and it is the mechanical reason `AU_Y_GAP` read
**2.06×** in `c`, **1.63×** in `ih`, **1.58×** in `pQ_nm`.

⭑ **AND IT MADE `AU_QM_GAP` DEAD.** `AU_QM_GAP` appeared in the core **only as an LHS** — no
equation read it — so it minted **exactly 0.000000 in every block**: **Check J's class living in
the twin's own shared core**, the same defect Check B found in mining.

## §2 ⛔ TWO "M3-BLOCKED" STATES WERE NOT BLOCKED — the generator classified from the wrong law

`make_belief_core.py`'s `BLOCKED` list said `yhat_nmk_gap` and `yhat_dw_gap` reach M3 "via
`yhat_nm_dem`" and "via `ph_gap` and `yhat_nm_dem`". **Those are the LIVE laws' dependencies.**
The core is generated from the **`b_*` BELIEF block**, and the belief laws read neither:

| | `au_pac.mod` | reads |
|---|---|---|
| `b_yhat_nmk_gap` | `:2090` | `rho_nmk*lag + beta_nmk_xed*b_yhat_us(-1) + beta_nmk_c*b_yhat_nm(-1)` |
| `b_yhat_dw_gap` | `:2093` | `rho_dw*lag` — **a PURE AR(1)** |

⇒ **both constructible today, ZERO new data, ZERO `DATA:` blockers.** This is §1.-173(3)'s error
in a new shape — *classified from the name and the LIVE law rather than from the BELIEF equation
the mint actually reads.* **The two `BLOCKED` rows are WITHDRAWN, not restated.**

## §3 ⭑ A RECORDED "SATELLITE-VS-LIVE DRIFT" THAT IS NOT ONE
`FINDINGS_BELIEF_CORE_FANOUT.md` §5.3 records `w_qn_nm` **0.6043 sat / 0.583 compiled** as a Check
N-class divergence. **It is not.** `w_qn_nm + w_qn_ag = 0.5830 + 0.0213 = 0.6043` **exactly**, and
production's own `b_pi_au_gap` writes **`(w_qn_nm + w_qn_ag)`** for the same reason: the satellites
fold agriculture into non-mining. **A deliberate simplification. The claim is corrected.**

---

## §4 THE CONTROL THAT MADE IT FALSIFIABLE, RUN BEFORE ANYTHING WAS SCORED
Both weight sets sum to **exactly 1.0** (`w_qn` with `ag` folded: 1.000000; `w_okun`: 1.000000), so
the un-collapsed core is algebraically identical to the collapsed one when the four gaps are equal.

> **NC-M3B: Σ lag coefficient on the four gaps must equal `bc_kappa_pi_belief`, and Σ
> contemporaneous must equal `bc_okun_map`.** ✅ **PASS — |diff| 0.0 and 1.8e-15**, checked
> offline on the *generated* `.inc` before MATLAB ran. **KILL-1 not triggered.**

## §5 C7 — AN AMENDMENT, MEASURED SEPARATELY
C1–C6 left `ih` at **86.04 %** with **STATES PRESENT 100.0 %**: the three new states were present
but **inert at 0.01–0.03×**. Cause, checked in all five satellites `[stated]`: production's
`var_ih` loads `a_ih_y` on the **same four-sector combo** — the collapse existed a **second time,
inside the block's own target law**. Only `var_c` and `var_ih` do this; `var_n`, `var_ib` and
`var_piQ_hat` read `yhat_nm` **alone**, which is exactly why those three blocks needed no C7.

| | `ih` | MEAN(RESYNC) |
|---|---|---|
| after C1–C6 | 86.04 % | 94.6 % |
| after **C7** | **99.96 %** | **99.6 %** |

⛔ **C7 IS NOT THE VARIANT `PORT_SPEC_ih.md` §B.1 REFUSED.** That one put `a_ih_y*w_qn_nm` on
`AU_Y_GAP` **alone** and **discarded 40 % of production's income elasticity**. C7 **redistributes
the same elasticity** over the four states production splits it across; the weights sum to exactly
1.0, so `a_ih_y = 1 − rho_ih_aux` is untouched (and is now asserted). **The refusal's premise —
that the other three sectors did not exist — is gone.**

## §6 ⭑⭑⭑ THE §1.-176 ADJUDICATION IS RETIRED, NOT RESTATED — AND A REFUTATION IS WITHDRAWN
`ib_nm/g_gap` was **−0.000048** against production's **+0.000615**, tripped a pre-registered kill,
and was adjudicated below-`H_FLOOR` under a principal's ruling. It is now **+0.000171,
RIGHT-SIGNED**; `ib_nm`'s sign count went **7/7 → 11/11** and the verdicts row **no longer fires**.
Its verdict line is deleted, so **that widening now licenses nothing.**

⚠⚠ **AND MY §4 TEST THAT "REFUTED" THIS CAUSE WAS A VALID TEST OF THE WRONG OBJECT.** It perturbed
the four-sector **weights** inside **production's** companion — where the law assignment is already
correct — and found the collapse insufficient. The twin's defect was the **PAIRING** (`b_yhat_nm`'s
law on a state carrying the aggregate's weight), which production never has, **so no perturbation
of production's own weights could ever have reproduced it. THE REFUTATION IS WITHDRAWN.**
⭑ The lesson generalises: *a control run inside the reference model can only falsify hypotheses the
reference model is capable of expressing.*

---

## §7 WHAT IS **NOT** DONE, AND WHAT DID NOT MOVE
1. ⛔ **`c` IS UNCHANGED at 83.30 %** and is now the only LIVE block below 90 %. `consumption.mod`
   still carries its own hand-rolled 8-state companion and does **not** include the core, so C6
   never reached it — and `var_c` has the same four-sector combo C7 fixed for `ih`.
   ⭑ **`DECISION_RULE_M3B.md` §6.0 recorded this BEFORE the run** and deliberately did not bundle
   the migration. **That is the next registered step**, and it is where the remaining LIVE prize is.
2. ⛔ **The `AU_Y_GAP → yhat_nm` substitution REMAINS.** This stage fixed the **distribution**, not
   the substitution. Retiring it needs a genuine non-mining market VA series and is **not claimed**.
3. ⚠ **P5 half-failed as registered**: `pQ_nm ≥ 85 %` ✅ (88.5), but **`ih ≥ 95 %` FAILED on C1–C6**
   (86.04) and was met only by the C7 amendment. Recorded as a failed prediction, not back-fitted.
4. ⚠ `AU_S_GAP` / `AU_S_GAP_LAG` / `AU_PIBAR` are still absent from `prices`' eqtags — `pQ_nm`
   still reports `s_gap_lag` 3.46 % and `s_gap` 2.84 % MISSING. Not states C3 touches; a separate change.

## §8 AN INSTRUMENT CORRECTION INSIDE THESE NUMBERS — NOT A GAIN
Check B's `STATE` map had **no entry for `AU_QM_GAP`**, so the **same state was counted twice in
opposite directions**: `EXTRA` on the twin side and `q_m_gap` **MISSING** on production's. It was
masked because `AU_QM_GAP` minted exactly zero everywhere. Adding it, plus the two new states, is
**measurement completion** and is recorded as such.

## §9 GUARD STATE
**V / T / L / R / S / C / B PASS.** **Y: 1 hit, PRE-EXISTING** (`fiscal.m:36`). **Z: FAIL** — the
DEFECT ratchet by design plus **TOTALGAP and INSIDE still left failing for the principal** from
§1.-176. ⭑ **CONTROL: after the report-only Check-V edit the block was re-run and Check B
reproduced bit-identically** (83.30 / 98.83 / 99.96 / 99.99 / 88.55 / 100.00).
