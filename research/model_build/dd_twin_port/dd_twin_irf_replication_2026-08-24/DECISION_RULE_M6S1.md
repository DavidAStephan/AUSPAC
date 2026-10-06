# DECISION RULE — M6 STAGE 1: TEST THE §1.-188 REFUSAL BEFORE REPAIRING ANYTHING, AND TWO CORRECTIONS TO MY OWN DOCUMENTS

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1(joint): 52d57e55f52b | repo-head: 69e8823f | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Pre-registered under `research/model_build/dd_twin_port/WORKFLOW_dd_twin_M6_LONG_RUN.md` §3.1 and the standing workflow's
P3.a, **before any edit**. Follows §1.-188 (`5d664cab`). Production READ-ONLY, never run, never
written. Gates **G1–G8 taken at their defaults** except where §1 amends them.

---

## §1 ⛔⛔ TWO CORRECTIONS TO DOCUMENTS I WROTE TODAY, BOTH BEFORE ACTING ON THEM

### 1.1 ⛔⛔⛔ THE M6 DRIVER'S OWN DEFAULT G1(c) BUYS 14 % OF THE PROBLEM, NOT THE PROBLEM

`WORKFLOW_dd_twin_M6_LONG_RUN.md` G1 defaults to *"(c) anchor the cumulated object to its own
potential counterpart so the trends cancel by construction, as production does."* **Arithmetic on
the three measured trends refutes it as a sufficient fix** `[stated]`:

| | %/q |
|---|---:|
| `AU_Q_NM_DEM_L` realised trend | **+0.3660** |
| its imposed constant `au_w_qn_nm*au_g_qnm` | +0.4372 |
| ⇒ **the de-drifted demand components' own mean** | **−0.0712** |
| `au_w_qn_nm × AU_QN_NM_L` trend | +0.4488 |
| ⇒ wedge `0.3660 − 0.4488` | **−0.0828** ✅ = the measured trend |

⭑ **DECOMPOSITION: 86 % of the wedge is the DE-DRIFTED DEMAND COMPONENTS not growing at their
ported `g_*`; only 14 % is the potential anchor.** Anchoring `AU_Q_NM_DEM_L` to
`diff(AU_QN_NM_L)` would leave **−0.0712 %/q**, i.e. −9.3 pp over the sample against −10.85 pp.
⇒ **G1(c)'s default is AMENDED here, not silently dropped: the anchor is necessary and NOT
sufficient, and the dominant term needs G1(d) — a residual `calibrateresiduals` can absorb.**

### 1.2 ⛔⛔ AND §1.-188's REFUSAL STATED A COST ON THE WRONG OBJECT — UNTESTED, AND THIS STAGE TESTS IT

`FINDINGS_M5_STEP_E.md` §2 refused four legs because wiring them *"would put a −10.85 pp drift
into three LIVE LEVEL legs"*. **That cost is stated about the LEVEL PATH. The battery scores an
IRF — a DIFFERENCE of two simulations from the same launch point — and a DETERMINISTIC drift enters
both and largely cancels.** `[inferred]`, and the twin is nonlinear so *largely* is not *exactly*.

⛔ **SO THE REFUSAL MAY HAVE BEEN OVER-CAUTIOUS, AND I DO NOT KNOW.** What I measured
(`sd`, trend, `corr`) is a property of the **history**; what I refused on is a property of the
**IRF**; **I never connected them.** ⭑ *A magnitude bound does not bound a sign* (§1.-167(4)) has a
sibling: **a HISTORY statistic does not bound an IRF.**

➡ **THIS STAGE THEREFORE MEASURES BEFORE IT REPAIRS.** The driver's §3.1 order (guard → repair →
land) is **re-ordered to land → measure → repair-only-if-needed**, because the repair's necessity is
exactly what is unknown. *The project's own rule: when you cannot tell, MEASURE — and a control that
encodes the hypothesis is not a control.*

---

## §2 THE CHANGE — S1.0, the four legs, and nothing else

⭑ **EVERY COEFFICIENT IS ALREADY CORRECT.** Each of the four carries the `/w_qn_nm` fold and only
the object is wrong (§1.-188(1)'s signature table). This is a four-line repoint.

| # | site | production | after |
|---|---|---|---|
| A1 | `business_inv.mod:353` `au_binv_ygap*diff(AU_Y_GAP(-1))` | `:2231` `((yhat_nm_dem(-1)−yhat_nm_dem(-2))/w_qn_nm)*b3_ib` | `au_binv_ygap*diff(AU_YHAT_NM_DEM(-1))` |
| A2 | `employment.mod:276` `au_n_ygap_sr*AU_Y_GAP` | `:2257` `(yhat_nm_dem/w_qn_nm)*b5_n` | `au_n_ygap_sr*AU_YHAT_NM_DEM` |
| A3 | `prices.mod:508` `au_pq_ygap_sr*AU_Y_GAP` | `:2211` `(yhat_nm_dem/w_qn_nm)*b2_pQ` | `au_pq_ygap_sr*AU_YHAT_NM_DEM` |
| A4 | `imports.mod:176` `chi_m_cyc_w*AU_Y_GAP(-1)` | `:3008` `chi_m_cyc*(yhat_nm_dem(-1)/w_qn_nm)` | `chi_m_cyc_w*AU_YHAT_NM_DEM(-1)` |

**A5 — the `varexo` bookkeeping.** After A1–A4 nothing in `business_inv`, `employment`, `prices` or
`imports` reads `AU_Y_GAP`, and **a declared-but-unread exogenous is a hard Dynare ERROR**
(`business_inv.mod:78`'s own note). Each loses `varexo AU_Y_GAP` and gains `varexo AU_YHAT_NM_DEM`.
⛔ **`consumption` and `dwelling` KEEP `AU_Y_GAP`** — their remaining readers are the live `yhat_au`
legs (§1.-188(1.2)), and `supply` keeps it for the Okun and `AU_IV_STOCK`.

**A6 — the finiteness masks** in the four `.m` files gain `AU_YHAT_NM_DEM`, so an estimation window
is never computed over a quarter the regressor does not cover.

⛔ **NOT IN S1.0:** no trend repair, no guard, no `AU_Q_NM_DEM_L` change, no re-estimation, no
ratchet re-pinned. **S1.1 (the guard) and S1.2 (the repair) are gated on what S1.0 measures.**

---

## §3 NUMBERED PREDICTIONS

**Regressor scale change, measured `[stated]`:** the three LEVEL legs (A2/A3/A4) see
`sd 0.034146` against `0.010077` = **3.39×**, of which **only 1.32× survives detrending**;
the DIFF leg (A1) sees `sd(diff) 0.008252` against `0.007489` = **1.10×**, plus a new constant
**−0.000828/q** in the host.

| # | prediction | instrument |
|---|---|---|
| **P1** | `endo`/`exo` **unchanged** at 196/67. A repoint creates nothing. ⚠ four `varexo` swap names | `build_joint` |
| **P2** ⭑⭑⭑ | **THE STAGE'S ACTUAL QUESTION.** If the −10.85 pp drift is deterministic and cancels in the IRF difference, the legs move by roughly the **DETRENDED** ratio (1.32× on the level legs), **not** the raw 3.39×, and **no SANE wall goes near its bound**. ⛔ **If instead a wall breaks or a leg moves by ~3×+, the §1.-188 refusal is VINDICATED and S1.2 becomes mandatory.** ⭑ **Both outcomes are pre-registered and both are publishable** | `diff_legs.py`, `pilot_gate` |
| **P3** | legs owned by `imports`, `pQ`, `employment`, `ib_nm` move; other blocks move only through the chain | `diff_legs.py` |
| **P4** | Check B **unchanged** (98.4 / 98.3, 32/32). These are LIVE host/target legs, not companion states | Check B |
| **P5** | Check F frozen **2**, every SHARE unchanged | Check F |
| **P6** | Check C COVERAGE **rises by at most 4** — the four production equations these legs sit in may upgrade, but only if their *other* terms already reproduce. ⚠ **I expect 0–2 and will name which row moved and why** | Check C |
| **P7** | ⛔ neither ratchet re-pinned (G7), whatever they do | Check Z |
| **P8** | `pilot_gate` ALL PASS; guards end `B/S/V/C/L/R/T/F` PASS, `X` 2, `Y` 1, `U/W/Z` pre-existing | full sweep |

### ⛔ KILL CLAUSES
1. **KILL-1 — a GATE WALL breaks**: `pilot_gate` loses a wall, WALL 1 > 1e-6, SANE magnitude
   (`|yhat_au|<2 %`, `|s_gap|<5 %`), nominal bounds, FX sign/phase, BK/PF fails ⇒ **the refusal is
   vindicated: revert A1–A4, land S1.2 first, and re-attempt.** ⭑ **That is a KILL of the STEP, not
   of the STAGE** — driver §2 lists a repaired wall as content, not a stop.
2. **KILL-2 — a ported coefficient moves.** Nothing here should touch one ⇒ diagnose.
3. **KILL-3 — Check B moves ≥ 0.1 pp in either direction** ⇒ the repoint reached the belief layer,
   which it must not.
4. **KILL-4 — WALL 1 identity inversion fails** ⇒ §6 trap 2, the equation and the history disagree
   ⇒ fix the history, never weaken the wall.

### ⚠ WHAT WOULD **NOT** BE A KILL
`TOTALGAP`/`INSIDE` worsening (G6/G7). Sign flips — **disclosed and adjudicated against production's
CERTIFIED sign, never a tier count**. Legs moving outside the solver floor: this step is a
transmission change and IRF-neutrality is **not** pre-registered.

---

## §4 WHAT THIS STAGE DOES **NOT** DO
⛔ No re-estimation (G5, §1.-136). ⛔ No ratchet re-pinned (G7). ⛔ Production never run or written.
⛔ **No trend repair and no guard until S1.0 has reported** — building either now would presume the
answer to P2. ⛔ It does **not** touch `AU_Y_GAP`'s live readers, the belief core, or `AU_G_GAP` /
`AU_PI_M` / `tau_GST_gap`.

## §5 NON-NEGOTIABLES
Mark claims `[stated]` / `[inferred]`. Comparator bands are WARNINGS; **gate walls BLOCK**.
**Record a kill as fully as a landing; report what got WORSE as prominently as what improved.**
⭑ **Two of my own documents are corrected in §1 BEFORE being acted on, and if P2 vindicates the
§1.-188 refusal I will say so as plainly as if it had refuted it.** Never commit, push, branch or
stash unless the principal asks.
