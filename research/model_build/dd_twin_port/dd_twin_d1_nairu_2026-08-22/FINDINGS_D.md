# FINDINGS D — the §1.-103 ruling, steps 1–2: the +6 % level is THREE TARGETS LANDING ABOVE POTENTIAL; WALL T7 now reads the level and fails by design

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-104. Rule `DECISION_RULE_D.md` (pre-registered). Probe `dd_twin/probes/ygap_level_probe.m`
(report tracked); wall `parity/tot_parking.m` WALL T7 (driver `research/sessions_archive/NEXT_SESSION_dd_twin_level_boom.md`
STEP 2, the number stated before the run). Production untouched; nothing committed.

## §1 — Step 1: the LEVEL decomposition (`probes/ygap_level_report.txt`)

Trend-ON no-shock path, Q1..200; adding-up control 2.6e-04 against 5e-03. Launch `Y_GAP` −0.92 % →
Q200 +5.43 %; cumulative log growth actual **+1.176** vs potential **+1.113** (0.556 %/q — the derived
g*): **excess +6.35 lp, demand UP** (P-D1 ✓).

| component | launch share | contribution to the gap level (lp) | own level vs potential at Q200 |
|---|---|---|---|
| **`AU_HH_COR`** | 0.513 | **+5.14** | **+10.9 %** |
| **`AU_IB_M`** | 0.028 | **+3.34** | **+84.0 %** (the §1.-82 2.01× settled transition) |
| **`AU_X`** | 0.250 | **+2.81** | +11.3 % |
| `AU_IB_NM` | 0.120 | −2.55 | −27.5 % |
| `AU_G` | 0.230 | −1.80 | −8.6 % |
| `AU_M` | −0.237 | −0.87 | +6.0 % |
| `AU_IH` | 0.053 | +0.54 | +8.6 % |
| `AU_REST_DEM` | 0.043 | −0.24 | −6.4 % |

**P-D2 REFUTED** — not broad-based: three blocks each carry ≥ 1/3. **P-D3 confirmed** — the
remainder is innocent (−0.24 lp), so the driver prompt's B1 ("anchor `AU_REST_DEM`") is refuted
before it is tried and is struck there. Trend-OFF: same +6.4 lp, consumption +8.0 / mining +3.1,
exports +1.7, imports −3.2.

Reading `[stated]`: the ELS-keyed targets inherit potential's GROWTH (§1.-84) and their
constants, estimated on history, decide where they LAND. Mining lands 84 % above (the known 2.01×
share transition the §1.-87 exit-without-settling criterion deliberately lets park); consumption's
target is permanent income `W·N/PQ`, and with slack at −5 pp employment and wages run above trend
— a loop (income → consumption → output → slack → employment → income) that a flat Phillips slack
leg (`au_w_slack` −0.0022) and 13.6 %-strength rate channels never close; exports follow world
demand at g* from a launch level below their target.

## §2 — Step 2: WALL T7 (`parity/tot_parking_report.txt`)

`mean AU_Y_GAP` over Q41–200 of the no-shock path = **+0.0633** against |·| < 0.01 → **FAILS**;
the same criterion on the last 40 quarters of the inversion history = **−0.00011** → passes. The
token reads `PARITY 2 … WALL FAILURE — T7 LEVEL WALL (§1.-103, fails by design until option B/C)`
so the red token cannot be mistaken for a regression of the parking walls (T1–T6 and the §1.-91
ladder control all still pass). Nothing widened, nothing tuned. ⚠ `run_pilot.m`/the roadmap's
battery-token list now expect this token until step 3 pays or C is ruled.

## §3 — ⛔ STEP 3 IS A DESIGN RULING, presented and NOT built

> **⚠ WITHDRAWN AND SUPERSEDED 2026-08-22 (§1.-105, `FINDINGS_E.md`). The recommendation below —
> "B-b recommended first" — was MINE and it is REFUTED ON SIGN.** Measured (rule F,
> `probes/brake_loop_probe_report.txt`): `au_w_slack` × {0, 0.5, 1, 2} → mean `Y_GAP`
> {+0.0485, +0.0544, +0.0633, +0.1451}, monotone **increasing**, with real labour income rising
> alongside; ×3 and above will not solve. **The wage Phillips slack leg AMPLIFIES the boom** — slack
> raises wage growth, wages outrun the price pass-through, real labour income rises, and real labour
> income *is* consumption's target. The reasoning in the B-b bullet ("...cut real income; the boom
> then self-limits") has the direction backwards, and two artefacts already on disk when it was
> written contradicted it: the projection was already at a **real policy gap of +3.25 %/q** with
> `Y_GAP` still +6 %, and the Taylor rule's **own** slack leg carries 0.83 of the sustained gap
> against the inflation leg's 0.17, so B-b's channel was redundant with a leg reading `AU_U_GAP`
> five times harder.
>
> **B-a and B-c are also refuted as levers** (B-c needs ×25 of three numbers the twin ports or
> imposes; B-a closes 81 % and still fails T7), and the §1.-104 feedback loop is **not** the gain
> (killing `a_n_y_w` closes 0.69 lp). The object is **option B-f — the projection's residual
> convention**: `twin_baseline` zeroes every residual from Q1, which teleports each target to its
> fitted value (mining's sits at **2.04× actual**), and the projection is the model sprinting there.
> Carrying the PAC **host** residuals instead gives mean `Y_GAP` **−0.0075 — WALL T7 PASSES**.
> **Read `FINDINGS_E.md` for the ruling; the menu below is kept as the record of what was tried.**



The object is named: three target LEVELS. The candidate mechanisms, each its own pre-registered
pass with the §1.-103 success criterion (T7 passes AND `run_rb3a_probe` LEG C < 1e-3):

* **B-a — re-base the target constants at launch** (`au_consumption_tar_const`,
  `au_exp_tar_const`, and mining's) so each target LANDS on its launch level and grows at g*.
  Cheapest; but it overrides three **significant estimates** (the rule against imposing against
  an estimate applies to the twin's own) and it freezes the mining transition the principal ruled
  to let park. Not recommended as the first try.
* **B-b — close the loop where production closes it: the slack leg.** Production's wage Phillips
  `kappa_w` = 289.9 on `pv_u_gap` is the dominant live loading (`wages.mod` header) and the twin
  carries `au_w_slack` = −0.0022 on `AU_U_GAP(-1)` — the `pv_u_gap` object is UNCONSTRUCTIBLE
  (§1.-75) and that is why the leg is flat. A −5 pp slack gap that moves wages would raise prices,
  lift the rule's inflation leg and cut real income; the boom then self-limits. **Recommended
  first**: it pays D1's live symptom with production's own mechanism, touches one block, and the
  §1.-79 inflation-shock exhibit is its natural control. Design question for the ruling: a
  `pv_u_gap` analogue (a PV of the twin's perceived `AU_U_GAP` law, the R-B3(a) machinery) or a
  production-strength loading on the realized lag.
* **B-c — production-strength rate channels** (D2 proper) — after B-b if T7 still fails.
* **C — disclose**: the twin's no-shock projection is a +6 % boom; every exhibit a deviation.

**No build starts before the ruling.** Every option above touches an estimated coefficient or a
block's target, which the staging discipline reserves for a pre-registered pass.
