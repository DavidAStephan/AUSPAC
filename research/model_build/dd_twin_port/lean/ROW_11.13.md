<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4875e556 | twin mod_sha1 (real tree): 96e41f2110c7 (L74R) ; scratch target: a5631bc1aade (L74A) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-13 -->
# ROW 11.13 — MEASURE THE rlong LEG's FX→CPI LOOP (a measurement; no model change in the real tree). Tag `M1113`
Clauses: `dd_twin/aux/STANDING_CLAUSES.md` @ `888e3fbdd1` (v3) — none can fire: no battery, no `.mod` edit in the real tree.
Files: `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_13/` (scratch build script, three probes, their reports).
Scratch: a `cp -R dd_twin` clone with `apply_8_3.py` applied through a symlinked `research/` (the
`m4_scratch_build.sh` idiom, §1.-328), pilot re-run inside it. **The real tree is asserted clean vs its
pre-row state at start and end** (`git status --porcelain` identical; `dynare/` clean).

## Object (§1.-417's open question)
Row 8.3's leg tripled the monetary RER, killed the HY baseline and flipped an MCE `eps_s` sign. The
[inferred] mechanism is an FX→`AU_PI_C`→FX loop. Production carries the **same** leg and passes BK.
Three questions, each with the instrument that can see it:
- **Q1 (loop share)** — on `eps_i` and `eps_s`, how much of the twin's `AU_S_GAP` is the rlong leg, and within it the `AU_PV_I` / `AU_TP_GAP` / `−(AU_PI_C−au_pi_ss)` / US halves (cumulated through ρ, the M4 recursion)? Same split for production (`i_10y_eh−cp_gap` / `−pi_c` / US).
- **Q2 (amplification, same model)** — the ratio trough(with leg) / trough(leg zeroed), twin (scratch, `au_s_rlong` 2 → 0) and production (`alpha_s_rlong` 0.02 → 0, state-space recomputed). ⚠ zeroing the leg in production removes production's *own* calibrated channel; it is a counterfactual, not a proposal.
- **Q3 (pass-through)** — `AU_PI_C` per 1 % of `AU_S_GAP` on `eps_s` in the twin **without** the leg vs production's `pi_c` per 1 % of `100·s_gap` with its leg zeroed (cumulated Q1–Q8 over mean RER Q1–Q8, same window both sides).
- **Q4 (HY)** — does the HY no-shock reference fail at a **threshold** in `au_s_rlong` (sweep 0 / 0.5 / 1.0 / 1.5 / 2.0) or only at 2.0, and does `pf_solve_pereq` (the ruled fallback) solve it where the ramp does not? Plus the launch-quarter wedge `AU_PI_C(last) − au_pi_ss` (the prereg-of-3.3's named history-base risk).

## Predictions
| # | prediction | what a miss means |
|---|---|---|
| P1 | scratch model hash = **a5631bc1aade** (L74A); the twin probe's no-leg run reproduces L73H's eps_i RER trough **−0.4931** and the with-leg run L74A's **−1.5042**, each to 1e-3 | a different number ⇒ the scratch is not the model 8.3 measured; nothing downstream is interpretable (STOP) |
| P2 | leg identity: the cumulated legs sum to `AU_S_GAP` to ≤ 1e-8, and dropping the rlong leg breaks it by exactly that leg (self-test) | the decomposition is a tautology or wrong |
| P3 | ⭐ **the loop hypothesis:** on BOTH shocks the twin's rlong leg is dominated by its `−(AU_PI_C−au_pi_ss)` half (> 60 % of the cumulated rlong leg at the RER trough); the `AU_PV_I` half is the larger on production's `eps_i` | `AU_PV_I` dominant in the twin ⇒ **the loop reading is wrong** and 8.3's amplification is the 10-y channel itself |
| P4 | amplification: twin **≈ 3.0** on `eps_i` (−1.504/−0.493, by construction of P1); production **< 1.5** | production ≥ 2.5 ⇒ the twin is not unusual; the HY failure then needs a different cause |
| P5 | pass-through: twin's `AU_PI_C`/RER on `eps_s` **larger in magnitude** than production's, by ≥ 1.5× | similar ⇒ the difference is elsewhere in the loop (e.g. `AU_S_GAP`'s own persistence or the uip leg), not CPI |
| P6 | HY: the no-shock reference converges at `au_s_rlong` = 0, fails at 2.0; a threshold exists strictly between; `pf_solve_pereq` does **not** rescue 2.0 | `pereq` solves at 2.0 ⇒ the HY failure is a **solver-route** artefact, not a property of the model — and 8.3's D1 kill would be an instrument finding |

**Controls that can fail:** P1's two reproductions; P2's self-test; the real tree's porcelain equality.
**Nothing here moves a coefficient toward a band** (driver §7.1). The output is a cause, filed.

---

## ⚖ ADJUDICATION — measured 2026-09-13 on the scratch clone (hash **a5631bc1aade = L74A**), production REGIME=0. **ROW 11.13 MEASURED.**
Evidence: `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_13/` (8 probes, 8 reports, the scratch build script). Real tree:
`git status --porcelain` identical before and after except the new evidence folder; no `.m/.mod/.py/.sh` under
`dd_twin/` differs from HEAD; `dynare/` clean.

| # | MET? | evidence |
|---|---|---|
| P1 | **MET, EXACTLY** | scratch hash a5631bc1aade; zeroed leg reproduces L73H **−0.493087 @Q7**, ported leg L74A **−1.504212 @Q12**; production reproduces its certificate **−1.320225 @Q8** |
| P2 | **MET** | cumulated-leg identities 2e-16 (twin) / 3e-18 (production); drop-the-leg self-tests exact; `eps_i` does not shock `AU_S_GAP` (shock flow 9e-16), so the identity is not a tautology |
| P3 | **MET** | twin `eps_i` rlong leg **−1.148 @Q12: 83.6 % `−(AU_PI_C)`**, 16.4 % `AU_PV_I`. ⚠ **but production's is ALSO CPI-dominated: 63.4 %** |
| **P4** | ⛔ **MISSED — and it changes the reading** | production's own leg amplifies its monetary RER **2.07×** (−0.638 → −1.320); the twin's **3.05×**. The leg is a large channel **in production too**; the twin is not doing something alien |
| P5 | **MET** | pass-through `sum AU_PI_C Q1..8 / mean RER Q1..8`, zeroed leg: twin `eps_i` **1.248** vs production **0.662** (1.9×); twin `eps_s` 0.086 vs production 0.045 (1.9×) |
| **P6** | ⚠ **threshold MET; "pereq does not rescue" MISSED — and the rescue is FALSE** | HY no-shock reference converges at `au_s_rlong` 0 and 0.5 and fails from **1.0**. `pf_solve_pereq` reaches relres **9.5e-12** at 2.0 (inside the 1e-10 wall, STALLED, which row 7.4's rule would ACCEPT) — **but the path is not bounded**: no-shock `AU_S_GAP` swings +2.48 @Q8 → −4.30 @Q100, and a one-quarter `eps_i` leaves **RER −6.69 % at Q200**. ⇒ **the D1 kill in §1.-417 was substantively right**, and a pereq fallback on a no-shock reference must never be added without a boundedness check |

### ⭐⭐⭐ THE CAUSE, LOCATED THREE LEVELS UP — each level measured, twin vs production, same shock, same window
1. **FX → why 3× and 5 quarters late:** the rlong leg's `−(AU_PI_C)` half accumulates for longer because the twin's CPI
   response is **larger and does not turn**: `AU_PI_C` on `eps_i` (leg zeroed) −0.107 @Q8, −0.121 @Q12, against
   production's `pi_c` −0.039 @Q8, **+0.014 @Q12**.
2. **CPI → which input:** cumulated `AU_PI_C` legs @Q12 — the domestic VA-price leg **twin −0.100 vs production +0.011**;
   import prices −0.010 vs +0.021; production's `b_ECM_pc` leg only −0.008 @Q8 / +0.001 @Q12. ⇒ **the CPI ECM the twin
   omits (§1.-268) is NOT the cause** — under a tenth of the gap.
3. **VA price → which leg of the price PAC host:** cumulated Q1..12 of `100·dlog AU_PQ_NM` vs production's `dpQ_level_nm`:
   | leg | twin | production |
   |---|---|---|
   | **ECM toward the target** | **−0.322** | **+0.372** |
   | short-run unit labour cost | −0.537 | −0.391 |
   | own lag | −0.382 | −0.078 |
   | PAC expectation (twin named; production = remainder) | −0.172 | −0.103 |
   ⭐ **The ECM leg has the OPPOSITE SIGN.** Production's target `piQ_hat` (`au_pac.mod:2121`) is a **stationary gap**
   that returns to zero (−0.090 @Q8 → −0.005 @Q16), so once the price level has fallen below it the ECM pulls prices
   **up**. The twin's `AU_PQ_TARGET = AU_PQ_O + hat`, with `AU_PQ_O = const + au_pq_ulc·(log AU_W(−1) − AU_PROD_TR(−1))`
   — a **nominal unit-labour-cost LEVEL** — and a transitory rate shock lowers the nominal wage level permanently, so the
   target **keeps falling** (−0.009 @Q8, −0.016 @Q12, −0.020 @Q16) and the ECM drags prices **down**. The wage side
   compounds it: `AU_PIW_GAP` −0.164 @Q8 / −0.123 @Q12 vs production `pi_w` −0.117 / −0.049, and the wage target reads
   `log AU_PQ_NM(−1)` — **a nominal wage–price LEVEL loop with no stationary anchor inside the horizon.**

⇒ **Rows 8.3 and 8.5 both wait on this object.** 8.5's `alpha_s_pi` leg reads `AU_PI_GAP` (the same persistent
inflation — its trough went to Q13) and 8.3's rlong leg reads `AU_PI_C` (Q12). Neither port is wrong; both faithfully
integrate a CPI response that is too persistent. ⭐ **This measurement also confirms 8.5's T1 fact from the other
side:** production's `alpha_s_pi` leg carries **−0.158 (24.8 %)** of its monetary RER; the twin's −0.0025.
⚠ **Not claimed:** that the level target is the *only* cause (the wage leg is a second, smaller contributor), or which
fix is right — ECB-MC's PAC targets are levels [inferred — verify against references/ecb-mc.pdf App E before scoping], so "make the target a gap" is a specification decision, not
a bug fix. **Filed as ledger row 11.14.**
