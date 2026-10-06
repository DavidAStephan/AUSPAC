# FINDINGS — M6 STAGE 3: LABOUR AND SLACK. GATE G4 PAID, AND IT EXPOSED A DEFECT THE RETIRED EQUATION HAD BEEN HIDING

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1(joint): b792b6521f87 | repo-head: ceb43f45 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-28 -->

Pre-registered in `DECISION_RULE_M6S3.md` **before any edit**. Driver:
`research/model_build/dd_twin_port/WORKFLOW_dd_twin_M6_STAGES_3_TO_8.md` §3.1, with `M6_LONG_RUN.md` §0/§2/§4/§6 binding.
Production READ-ONLY throughout. **Verdict: `PARTIAL` under G14** — 4 equations landed, 11 rows
adjudicated, 12 blockers named, 1 row re-sequenced.

---

## §1 ⭑⭑⭑ THE HEADLINE, AND IT IS NOT THE ONE THE PRE-REGISTRATION EXPECTED

**Gate G4 retired the twin's reduced-form Okun for production's accounting identity. Thirty of the
136 certified legs flipped sign and certificate-sign agreement fell 96 → 84.** That reads like a
large regression. **It is not, and the evidence that it is not was already on disk before this
stage ran** `[stated]`:

| `govt_shock_report.txt`, 1pp government spending | at `HEAD` (before) | after G4 |
|---|---:|---:|
| twin `ln_N` (employment) peak | **−0.5248 % @Q14** | −0.4744 % @Q14 |
| certified `ln_N` peak | **+0.2740 % @Q7** | +0.2740 % @Q7 |
| sign match on employment | **false** | **false** |
| twin `AU_U_GAP` (unemployment) peak | **−1.3880 pp @Q8** | +0.4315 pp @Q13 |

⛔⛔⛔ **BEFORE THIS STAGE THE TWIN SAID EMPLOYMENT FALLS *AND* UNEMPLOYMENT FALLS, ON THE SAME
SHOCK.** Those cannot both be true in any labour-market accounting. They were free to disagree
because the retired equation read the **output gap** and never looked at the twin's own employment:

    AU_U_GAP = au_u_rho*AU_U_GAP(-1) - au_okun*AU_Y_GAP + res_AU_U_GAP     [superseded]

⭑ **So G4 did not break the unemployment legs. It made the unemployment gap consistent with the
twin's own employment for the first time, and the sign flips are that accumulated inconsistency
becoming visible in a single step.** The twin had been scoring against the certificate on a slack
object that contradicted its own labour market — `au_okun = 13.08` with `au_u_rho = 0.833`, a free
estimate on the aggregate output gap, LR gain 0.78 pp per 1 % gap `[stated,
perm_closure_probe_report.txt]`.

⚠⚠ **AND THE EMPLOYMENT SIGN MISS IS PRE-EXISTING AND UNTOUCHED BY THIS STAGE** — `AU_N`'s equation
was not edited, and `git show HEAD` carries the identical `sign match false`. What changed is only
whether the twin's unemployment gap is allowed to disagree with it.

**Where the defect actually lives, NAMED:** production determines `ln_n_level` at `au_pac.mod:2196`
as a **four-sector VA-weighted composite**, whose non-market leg `ln_N_nmk` carries
`share_n_nmk = 0.31` `[stated]` — the sector government spending drives. The twin's single
aggregate employment host has no non-market leg at all. ⇒ **BLOCKED ON STAGE 8 (gate G12)**, and
`coverage_map_pin.txt` now records it as `ln_n_level | AU_N_LEVEL | SUBST` so the row count cannot
imply otherwise.

---

## §2 ⚖ THE PREDICTIONS, SCORED

| | prediction | outcome |
|---|---|---|
| **P1** | the two data gaps land, 132 obs, `sd` 0.00747 / 0.00729, trendless | ✅ **exact** — 132 obs each, `sd` 0.00747 / 0.00729, trend +3e-6 / −4.4e-5 per quarter |
| **P2** | new `AU_U_GAP` history corr ≥ 0.90 with the retired one, `sd` ratio in [1.15, 1.40] | ✅ **exact to four decimals** — corr **+0.9406**, ratio **1.2759**, max\|Δ\| **1.0643 pp**; and the difference is explained by `−100*(1−phi_lfp)*lfp_gap` at corr **+0.9868**, residual `sd` **0.0636 pp** |
| **P3** | `res_AU_U_GAP` ≤ 1e-10 after the repoint | ✅ **0.000e+00**, exactly |
| **P4** | ≥ 40 legs move > 1 %, **ZERO sign flips** | ⛔ **HALF REFUTED.** 95 legs moved > 1 % ✅ — but **30 SIGN FLIPS**, not zero. **The prediction was wrong and is recorded as wrong.** |
| **P5** | BK holds, `pilot_gate` keeps every wall | ✅ **PILOT GATE: ALL PASS**, twice |
| **P6** | ratchets move, neither re-pinned | ✅ TOTALGAP **101 → 100**, INSIDE **10 → 11**; **neither re-pinned (G7)** |

⭑ **P2 IS THE STAGE'S STRONGEST SINGLE RESULT AND IT WAS NOT GUARANTEED.** The twin's employment
comes from the manual panel and its participation/NAIRU from a different labour panel. Production's
identity nevertheless reconciles them to a residual `sd` of **0.064 pp**. Two independently sourced
datasets agreeing that closely on production's own algebra is what made this port admissible.

### 2.1 ⭑ THE CONTROL FIRED

`DECISION_RULE_M6S3.md` §7 required control C1 to **fail** in its second arm. Measured in
`supply_block_report.txt`, side by side, judged on its own figures and not on a guard's verdict:

    arm A  shipped history satisfies the identity : sd 0.000e+00  max 0.000e+00 pp
    arm B  RETIRED history against the same identity: sd 0.3886  max 1.0643 pp

⇒ Had the history been left on the observed gap, `res_AU_U_GAP` would have absorbed a 0.39 pp wedge
and the identity would have been decoration. **The repoint is load-bearing, demonstrated rather than
asserted.** All seven ported constants landed at worst \|diff\| **0.000e+00**.

---

## §3 ⛔⛔ THREE INSTRUMENTS BROKE. ALL THREE WERE MINE, AND THE BATTERY FOUND ALL THREE.

Driver §6 trap 8 says in as many words: *"when a stage renames or retires a state, grep the guards
for it."* **I did not, and it cost a whole battery pass.**

| instrument | what happened | repair |
|---|---|---|
| `parity/phase_attribution.m:466` | hardcoded `pval('au_u_rho')` / `pval('au_okun')`. Retiring them made it **throw**: `PHASE ATTRIBUTION: ABORTED` on a run whose pilot gate was ALL PASS | node rewritten to the identity's two contemporaneous sources, `K = 100 + 100·phi_lfp`. Restored to **25 of 25 LOCALISED, 0 OPEN** — its exact pre-stage state |
| `parity/govt_shock.m:165` | a **hardcoded sentence** — *"unemployment falls, the rate rises"* — printed one line under numbers that now read **+0.43 pp** and **−0.045 %/q**. The numbers regenerated correctly; the prose did not | the sentence is now **DERIVED from the signs it describes**, so it cannot go stale again. ⭑ Not restated — *derived* |
| `parity/pf_e2_e3.m:238` | the k-sweep `break`s on a failed solve, then the report indexes `E3{ki}` for every k anyway ⇒ `PF BATTERY: ABORTED` with a stack trace. **Latent since it was written**; only fired when G4 stalled one leg | the failing k is now **NAMED with its own residual**, its column reports NaN, and `void` fires. The void CONDITION is unchanged |

⭑ **The `govt_shock` case is the instructive one.** It is CLAUDE.md's staleness doctrine in
miniature — a superseded claim that still runs is a hazard; one that checks itself against the
artefact is not. The fix was not to rewrite the sentence but to stop it being a sentence.

### 3.1 ⚠ TWO MORE, FOUND BY GREPPING PROPERLY THE SECOND TIME

Neither is in the battery, so neither would have surfaced on its own:

* **`probes/fragility_probe.m:100`** perturbs a named parameter list that included `au_okun` and
  `au_u_rho`; `pval` would have thrown exactly as `phase_attribution` did. Replaced by `au_phi_lfp`
  and `au_rho_lfp` — ⚠ **and explicitly NOT claimed as an equivalent substitution**: the retired
  pair spanned the whole unemployment response, these two span only its participation leg, because
  the employment leg now enters through an **identity with no free coefficient to perturb**.
* **`probes/perm_closure_probe.m`** is §1.-168's completed investigation, and its entire premise —
  *"the twin's u_gap closure is an estimated Okun where production's is an identity"* — **is now
  historical**. Its P2 control (`au_okun = 0` kills the whole unemployment response) is
  **structurally void**. It now **asserts its own premise against the compiled twin and stops**,
  rather than reporting a comparison whose left-hand side no longer exists. Its findings stand as a
  record of §1.-168.

---

## §4 ⭑ AN UNEXPECTED CLOSURE: CHECK Y's NINE-SESSION-OLD HIT WAS THE GUARD'S OWN BUG

STAGE 8d lists `Check Y fiscal.m:36` as outstanding — *"raw `.data` from different sources combined
positionally, carried nine sessions — adjudicate it, do not dismiss it."*

Adjudicated here, because this stage tripped the identical pattern. **Y-S3 reads the base object
with a regex that stops at the first token before `(`, so `log(s1.AU_N(rs).data)` was read as base
`log`** — a wrapper function counted as an artefact. In `fiscal.m` every term is
`dbase.AU_G` / `dbase.AU_G_O` sliced by `rangeOLS`, `rangeOLS-1`, `rangeOLS-2`: **one artefact,
date-aware dseries ranges, identical lengths by construction.** ⇒ **A FALSE POSITIVE, with a
mechanical cause.**

The regex now strips `log/exp/abs/sqrt/real` before reading the base. ⛔ **These are elementwise and
cannot re-date a series, so the change cannot hide a genuine date-blind concatenation — and the
proof is that all four negative controls still fire, NC3 included**, which is the one this touched.
**Check Y: 2 HITS → PASS.** One STAGE-8d item closed early, and the class cannot recur.

---

## §5 WHAT LANDED

**Four new equations** in `blocks/supply.mod`, every constant READ from `model_object.json` and
asserted to 1e-12 (worst 0.000e+00): `AU_U_GAP` (production's identity, `:2684`), `AU_N_LEVEL`
(`:2608` rearranged), `AU_LFP_GAP` (`:2731`), `AU_H_GAP` (`:2736`), `AU_H_STAR_GAP` (`:3447`).
`au_u_rho` / `au_okun` retired; **this block now estimates nothing at all.**

**The two data gaps cost one line each**, exactly as the driver said `[stated]`: `build_dbase.m` has
run `detrend_cyc` on log participation and log hours since §1.-76 and kept only the trend.

⛔ **ONE VISIBLE `100*`, and it is the only bridge.** `AU_N_LEVEL` and `AU_LFP_GAP` are FRACTION;
`AU_U_GAP` stays PERCENT because `AU_UBAR` is percent and thirty-two belief loadings were minted
against `BRIDGE_CONST u_gap: x100`. **A unit change here would have been a 100× error across the
whole belief layer at once.** Check B is **unmoved** — MEAN(LIVE) 98.4 / 98.3, sign 32-32 — which is
the confirmation that a LIVE-layer change left the companion alone.

| | before | after |
|---|---:|---:|
| COVERAGE | 50/377 = 13.3 % | **56/377 = 14.9 %** |
| SUBST · PARTIAL · DDFORM | 15 · 21 · 13 | **18** · 21 · 13 |
| UNADJUDICATED | 278 | **269** |
| TOTALGAP (pin 99) | 101 | **100** |
| INSIDE (pin 12) | 10 | **11** |
| DEFECT · UNPORTED | 29 · 72 | **36** · **64** |
| cert-sign agreement, 136 legs | **96** | **84** |
| endo (aux) / exo / param | 197 (62) / 67 / 509 | **201 (62) / 70 / 514** |

⚠⚠ **READ THE VERDICTS, NOT THE TOTALS** (§1.-178). TOTALGAP fell and INSIDE rose, but the leg
transitions are the honest picture: **ATTRIBUTED → DEFECT 16**, DEFECT → ATTRIBUTED 8,
ATTRIBUTED → INSIDE 2, INSIDE → ATTRIBUTED 2, DEFECT → INSIDE 1. **Sixteen legs lost their
explanation** — they had been excused as *"attributable to an unported block"*, and that excuse was
resting on the retired Okun. ⛔ Neither ratchet was re-pinned, in either direction.

**Adjudications (no code):** `ln_n_level`, `ln_N_star`, `dln_n_star_bar`, `ln_N_eff`, `dln_emprate`
→ SUBST; `dln_n_1`, `dln_n_2` → **PORT free by substitution** (`dln_n` is already DDFORM against
`AU_N`, so `dln_n(-1)` IS `employment.mod`'s existing `AU_DLN_N1`).

**`pilot_gate` WALL 1 now walls all four new states** — 6.29e-10, 1.47e-10, 2.06e-10 and exactly
0.000e+00. A port whose replication nothing tests is a port nothing tests.

---

## §6 ⛔ TWO CORRECTIONS TO THE DRIVER, AND ONE TO MY OWN PRE-REGISTRATION

1. ⛔⛔ **The driver's §3.1 says `:2605 ln_N_star` "is already adjudicated `DDFORM`". IT IS NOT.**
   The trend+cycle recomposition adjudicated DDFORM is **`ln_N` (`:2608`)**; `ln_N_star` is the
   trend accumulator, and **M6 STAGE 2's own pin tail names it, by name, as one it deliberately
   left UNADJUDICATED.** The driver conflated the two. Adjudicated here as **SUBST**.
2. ⛔ **`s_COE` (`:2838`) is re-sequenced to STAGE 5**, with its reason: its only production reader
   is `i_COE` (`:2851`), which the driver itself assigns to STAGE 5. Porting it now would have
   manufactured a state nothing reads — the wired-but-weightless class, on purpose. Stage map
   corrected: STAGE 3 25 → 24 rows, STAGE 5 30 → 31.
3. ⛔⛔ **MY OWN PRE-REGISTRATION PROPOSED TWO ROWS THAT CHECK C REFUTED BEFORE THEY WERE WRITTEN.**
   §3.3 proposed `u_star_gap` and `nairu_rep` → SUBST against `AU_UBAR`. **S2 demands a twin
   EQUATION and `AU_UBAR` is exogenous data with no equation at all.** ⭑ *An object the twin HAS is
   not an equation the twin REPRODUCES* — the same refusal S2 handed M6 STAGE 1 for three of its
   rows. **Both stay UNADJUDICATED and the reason is now on file.** What made the *other* trend rows
   adjudicable is that the twin does carry named level identities — `AU_NSTAR_L` and `AU_ELS_L`.

---

## §7 ⚠ WHAT GOT WORSE, STATED AS PROMINENTLY AS WHAT IMPROVED

* **Certificate-sign agreement 96 → 84 across 136 legs**; 30 sign flips. §1 gives the mechanism and
  names the blocking stage. Under **G6** this is disclosed, never tuned away.
* **`eps_g/unemployment_gap_pp` and `eps_g/unemployment_rate_pp` go from right-signed to
  wrong-signed** (−0.452 → +0.142 against a certified −0.385). These are the two legs G4 most
  directly touches, and they are the clearest single instance of §1's finding.
* **Unemployment-leg sign agreement 13/18 → 11/18.** None improved.
* **The monetary unemployment leg loses magnitude**: relative peak miss 0.0943 → 0.5126 (TIER 3,
  blocks nothing since §1.-120). The old Okun was closer **because its slope was a free estimate on
  the output gap**, which is exactly the property G4 removed.
* ⚠ **PF exhibit E2/E3 is VOID: the `k=8` announcement leg stalls.** Its relative residual is
  **5.046e-11, INSIDE the 1e-10 correctness wall** — it is the solver's **stopping flag** that is
  false, §1.-111's class (*the stopping rule is a VALUE, not a correctness statement*). The two
  flags are now reported separately, ⛔ **and the void CONDITION is unchanged — a wall widened to
  admit one's own result is the thing this project forbids.** The core PF legs all solve: phase-0
  PASS, phase-2 PASS, this exhibit's own no-shock and shocked solves at 7.2e-16 / 8.0e-16.
* **`unported:imports` rose 5 → 8**, a Check Z sub-ratchet. Left failing for the principal (G7).

---

## §8 ⭑ REPRODUCIBILITY, AND THE STAGE-BOUNDARY DOUBLE RUN

Battery run **three** times (`M6S3` original instruments → 3 aborts; `M6S3B` repaired; `M6S3C` with
the E3 two-flag split). **Passes 1→2 and 2→3 were each IDENTICAL on all 136 legs** — verdict, peak
quarter and value — and in both cases the after-image was confirmed **newer** than the snapshot
(17:01:46 vs 16:56:56; 17:07:57 vs 17:02:52) before the diff was believed (§4.2: *a diff against a
stale artefact always passes*). Every battery was launched as a foreground command inside a
background task and judged by its `.done` token, never an exit code.

⚠ **One correction to my own reporting, caught by checking a timestamp rather than assuming.** The
two E3 *message strings* were fixed **after** pass 3's PF leg had already written its report
(edit 17:05:46, report 17:04:39), so pass 3 did **not** exercise them — its token still carried the
old wording. A fourth, PF-only run was made specifically to exercise them, because *an instrument
that did not run reads exactly like one that ran and found nothing* (§4.3). The correction itself
was necessary for the same reason the `govt_shock` one was: once the two flags were reported
separately, the line *"did not meet the 1e-10 correctness wall"* **contradicted the table three
lines above it** — k=8 meets that wall and fails only the stopping flag. It now states the **void
condition** it actually tests.

**Guards, on one tree:** B, C, F, L, R, S, T, V **PASS**; **Y PASS (was 2 HITS)**; X 2 OPEN and
Z / U / W FAIL, **all pre-existing and none touched**. Check T's six new candidates were each
**verified before pinning** — including a mechanical check that nothing in the joint model reads
`AU_H_GAP`, which is what makes its inertness a faithful reproduction of production's rather than a
manufactured one.

---

## §9 ➡ WHAT STAGE 3 HANDS FORWARD

* ⭐ **The single most valuable thing this stage produced is a NAMED, MEASURED motivation for
  STAGE 8b.** `ln_N_nmk` at `share_n_nmk = 0.31` is no longer an abstract coverage row: it is the
  reason a spending increase raises unemployment in the twin. **G12 forbids opening Tier C inside
  STAGES 3–7, so this is correctly deferred — but it is now the best-evidenced item in STAGE 8.**
* **Blocked and named:** `lfp_star_gap`, `dln_h_star`, `dln_lfp_star`, `ln_N_eff`'s build,
  `pi_w_m` / `pi_w_nmk` (G12) → STAGE 8; `pv_u_gap` → STAGE 5; `wt_H_real_gap` / `tr_H_real_gap`
  → STAGE 7; `s_COE` → STAGE 5. `u_star_gap`, `nairu_rep`, `dln_n_3` stay UNADJUDICATED with reasons.
* **S3.3 (the `ln_lambdaN → dln_prod → dln_ulc` chain) was NOT run.** ⭑ Its scoping result stands
  and is worth carrying: **the twin's wage curve reads the wrong object for production's
  `dln_prod`** — `wages.mod` loads `diff(AU_PROD_TR)`, measured trend productivity, where
  production's `dln_prod` is `dln_lambdaN`, labour-augmenting technical progress and a **pure shock
  process**. `wages.mod`'s own header says so and then loads the other object anyway. Porting it
  faithfully makes the leg **inert**, because production's is inert under every shock this battery
  fires. `dln_ulc`'s readers are STAGE 4 (`pQ_level_nm`) and STAGE 5 (`rw_gap`).
* ⚠ **Check F advisory, not this stage's:** `AU_YHAT_NMK_GAP` and `AU_YHAT_DW_GAP` are flagged
  *"NO LONGER FROZEN — prune its pin line"*. Both are M5 STEP B+C states, untouched here. Housekeeping
  for STAGE 8e's sweep.
