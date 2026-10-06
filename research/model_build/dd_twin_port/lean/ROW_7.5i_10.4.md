<!-- repo-head: 5b59a3c8 | base twin: L91A (declared, R58) | written: 2026-09-15 -->
# ROW 7.5(i) + ROW 10.4 re-land — the lead auxiliaries' terminal becomes a solved fixed point, then FIN inside the MCE-of-record

Scripts: `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_7_5i.py` (7 anchors, `--root`), then `apply_10_4.py` (7 anchors, unchanged since §1.-429).
Snapshots: `research/model_build/dd_twin_port/lean/snap_7.5i/` (pf_solve_twin.m) and `research/model_build/dd_twin_port/lean/snap_10.4_L92/` (the 10.4 files plus the 10.2r harness files,
taken from `git show HEAD`, each byte-equal to the tree). ⚠ The §1.-429 snapshot `snap_10.4/build_joint_mce.m` PREDATES row 9.2. A revert
from it would silently drop forward UIP, so it is not used.

## Object

**7.5(i).** At HEAD every `AUX_ENDO_LEAD_*` terminal is set to the led variable's column T+1 (`pf_solve_twin.m:198-211`, the pre-registered
FLAT rule). sim1 never solves column T+1 (§1.-81), so that value is **the guess's** [stated]. The new default `'fp'` sets
`AU_I_GAP(T+1) = AU_I_GAP(T)` of the **solved** path and every lead auxiliary to the same value. It is iterated inside the call, in row 10.0b's
loop, with one Newton step per boundary update, to 1e-14. Negative controls (`opt.maxit` without `opt.polish`) get one pass and no step
(the L83A lesson). `'flat'`/`'ar'` stay reachable.
No-op where there are no lead auxiliaries, so R0 and the fin-OFF MCE are untouched. HY carries the same 38 leads and moves.

**10.4.** `FIN_DEFAULT` false → true (Form-A 40q EH 10-year and forward UIP in the MCE-of-record), plus the four instruments that expect the
declared form. Unchanged from L86A.

**Why one battery for both:** 10.4 does not move R0 or HY (L86A F1, measured), and 7.5(i) does not move R0 or fin-OFF MCE (by construction,
`d.nleadfp = 0`). So every HY movement attributes to 7.5(i), and every MCE movement to the pair, which is how the driver orders them.

## Scratch smoke (clone `scratchpad/c75`, 7.5(i) + 10.4, before any battery)

| wall | L86A (flat terminal) | smoke (fp terminal) |
|---|---|---|
| W1 A-vs-B deviation (wall 1e-8) | 8.867e-05 false | **1.193e-13 true** |
| W3e `PE_MCE_AU_IB_NM` terminal/peak (wall 5e-2) | 0.387 false | **5.923e-03 true** |
| W2 reversion | true | true |
| NC3 negative control fires | true | true |
| PF GATES token | WALLS MISS | **ALL WALLS PASS** |

E2/E3 (smoke): **ALL WALLS PASS**; the maxit-3 negative control fires (rel resid 1.92e-03); "10y IMPACT declines with k: twin-PF true".
HY exhibit (smoke): **TIER 1 PASS**, `fx_ok` true (Q1/Q2/Q4/Q8/Q12 −0.284/−0.504/−0.796/−0.936/−0.737). ⭐ The Q200 hump that classified
TERMINAL-ARTEFACT under the flat rule is now **interior and horizon-stable**: hump +0.1292 % @Q129–130 against a trough of −0.9459 @Q7,
ratio 0.137 at every horizon, classification **PHASE-PROPERTY**. That meets row 7.5's own exit ("the HY hump moves off Q200 or is attributed").
⚠ The clone is not a git repo, so the exhibit's git-based scope controls read nothing there; the battery is the record.

Lead-bearing endogenous in the FIN-ON MCE build: 47 = 38 aux + 6 PE + 2 AU_PV_* + **AU_I_GAP** (the root). No other terminal column is
unpinned [stated, smoke75.log].

## Predictions (written BEFORE battery L92A)

| # | prediction | a miss means |
|---|---|---|
| P1 | R0 column: 0 cells changed | leak ⇒ STOP |
| P2 | D1 PASS in all three regimes; PF phase 2 PASS; no `pf_termpe` refusal | refusal ⇒ REVERT |
| P3 | PF gates W1 ≤ 1e-8 and W3e True (as smoked) | ⇒ REVERT |
| P4 | E2/E3 ALL WALLS PASS with the negative controls firing; the 10y impact declines with k under twin-PF | controls silent ⇒ VOID (L83A class) |
| P5 | HY monetary TIER 1 True, `fx_ok` True; HY cells move by < 5 % of their magnitude; the HY terminal hump leaves Q200 or is attributed | TIER 1 false ⇒ REVERT |
| P6 | D2′ 0 implausible in all regimes; D3, D4 (anticipation), D5 PASS | an implausible cell ⇒ adjudicate, then REVERT if it is this row's |
| P7 | the PF leg is slower (more fixed-point passes), not faster | — |

## Adjudication — battery `L92A` (evidence `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_7_5i_10_4_L92A/`)

Token: `NO KILL`; D1 PASS, **D2′ NOT MET (1)**, D3 PASS, D4 PASS (anticipation: 10-y impact 0.4020 → 0.2915 over k = 1..16), D5 PASS, D6 DISCLOSED.
Compiled MCE of record verified Form-A (`AU_I10Y_GAP = (1/40)*(AU_I_GAP+AU_I_GAP(+1)+…)`) with forward UIP
(`AU_PV_I_UIP … +0.92*AU_PV_I_UIP(+1)`).

| # | verdict | measured |
|---|---|---|
| P1 | ✅ MET | R0 column 0 cells changed (40 parsed cells) |
| P2 | ✅ MET | D1 PASS; PF phase 2 PASS (terminal fp relres 1.257e-15); no refusal |
| P3 | ✅ MET | PF GATES ALL WALLS PASS: W1 and W3e True in battery (smoke: 1.19e-13, IB_NM 5.9e-3; L86A 8.9e-5 and 0.387) |
| P4 | ✅ MET | E2/E3 ALL WALLS PASS, controls firing |
| P5 | ✅ MET | HY TIER 1 True; HY 1 cell moved, < 5 %; HY hump Q129–130 interior, PHASE-PROPERTY (was TERMINAL-ARTEFACT @Q200) |
| P6 | ⛔ MISSED | D2′: **MCE `eps_tot_perm/gdp_pct` +1.1025 @Q160 BOUNDARY = 3.15× the far edge 0.35** (L91A fin-OFF +0.9661 = 2.76×). R0 +0.9339, HY +1.0143, production +0.7534 @Q200 |
| P7 | ✅ MET | PF leg 08:00 → 09:09 (~70 min) |

MCE moves (FIN inside MCE): `eps_i` GDP −0.374 → −0.628 (MCE now ≈ R0 −0.610), business investment −0.703 → −2.226, RER −0.625 → −1.001,
10-y +0.206 → +0.482, imports −0.352 → −0.662, exports −0.368 → −0.610. MCE class count 17 → 16 (disclosure).

### ⛔ The one implausible cell, attributed by measurement (`totattr.m`, same 7.5(i) harness, FIN on vs off; reproduces the table to 4 dp)

| PF `eps_tot_perm`, deviation | Q20 | Q40 | Q80 | Q160 | Q200 |
|---|---|---|---|---|---|
| GDP %, fin-OFF | +0.397 | +0.563 | +0.797 | +0.966 | +0.989 |
| GDP %, **Form-A** | +0.426 | +0.610 | +0.883 | **+1.103** | +1.125 |
| policy gap, pp ann (both builds) | −0.011 / −0.009 | −0.020 / −0.019 | −0.031 / −0.032 | −0.053 / −0.056 | −0.058 / −0.062 |
| 10-y gap, pp ann, fin-OFF | −0.001 | +0.000 | +0.000 | +0.000 | +0.000 |
| 10-y gap, pp ann, **Form-A** | −0.019 | −0.025 | −0.040 | −0.059 | −0.062 |
| business investment %, off / Form-A | +1.67 / +1.94 | +2.26 / +2.62 | +2.20 / +2.64 | +2.12 / +2.62 | +2.12 / +2.61 |
| non-mining capital %, off / Form-A | −0.02 / +0.01 | −0.06 / +0.01 | −0.05 / +0.09 | −0.18 / +0.09 | −0.21 / +0.09 |
| consumption %, off / Form-A | +0.25 / +0.28 | +0.31 / +0.35 | +0.36 / +0.44 | +0.40 / +0.53 | +0.41 / +0.55 |

**Cause [stated from the printed paths].**
1. The twin's policy rate parks lower after a permanent terms-of-trade gain in both builds. That is the standing D3 disagreement
   (class AGREE+: rates rise) and row 11.20's TWIN-OWN miss.
2. Under the perceived law the 10-year rate is inert, so that fall never reaches investment.
3. Under Form A the 10-year rate is the model-consistent average of the lower expected path, exactly as the EH identity requires. It lifts
   business investment, the non-mining capital stock and consumption, and GDP crosses 3× the edge.

**FIN is working, and it exposes an upstream wrong-signed long-run policy response.** The band's own note calls it a weak comparator
(temporary shocks against a permanent one), but R58's 3× rule is not moved after seeing a value.

**VERDICT.** Row 10.4 had its build (`L86A`) and its adjudicated fix (row 7.5(i), `L92A`), so under the stop rule it **REVERTS** for the second
time, with the measured cause above. The owner is **row 11.20** (the long-run policy response to a permanent terms-of-trade gain). Forward
UIP in MCE reverts with it (it rides on FIN).
**Row 7.5(i) LANDS ALONE:**
- every prediction about it is met (P1–P5, P7);
- it repairs the W1/W3e defect that reverted 10.4 at L86A, a guess-dependent terminal the MCE-of-record will need whenever FIN returns;
- it moves HY by < 5 % and turns HY's Q200 terminal artefact into an interior phase property.

Restored from `snap_10.4_L92/` (four files byte-equal to HEAD, verified with `git diff --quiet`). Restoration battery **`L92R`** = 7.5(i) alone.

## `L92R` — row 7.5(i) alone (the landed state)
`EXIT CONDITION MET (R58) -- D1-D5 PASS`; D2′ 0 implausible; PF GATES / E2/E3 ALL WALLS PASS; W3e True; HY hump PHASE-PROPERTY. R0 = L91A.
MCE = L91A (fin-OFF; 7.5(i) is a no-op there, `d.nleadfp = 0`). HY moves ≤ 3e-4 (scoreboard re-pin). Check U PASS (no claim moved). The RDP table
changed only its stamp (TT PASS). Check W re-frozen here (§1.-438). ⚠ The live 10-y anticipation flag reads `false` (perceived law).

---
# ROW 10.4 — THIRD landing attempt, on rows 3.5 + 11.24 (battery `L94A`, 2026-09-15)
**Base:** `L93A` (EXIT MET). The §1.-437 blocker, MCE `eps_tot_perm/gdp_pct` 3.15× the edge, was traced to the trade targets' cyclical FX proxy
(row 11.20 M3), which row 3.5 replaced with production's competitiveness levels.
**Scratch smoke** (`c36`, the same base + `apply_10_4.py`):
- EXIT MET: D2′ 0 implausible, D3 PASS, D5 PASS; PF gates ALL WALLS PASS (W1 1.8e-13, W3e True); E2/E3 ALL WALLS PASS;
- the live 10-y anticipation flag is **true**;
- MCE `eps_tot_perm/gdp_pct` **+0.576 (1.65×)**; MCE `eps_i` 10-y +0.48, business investment −2.15, RER −1.00.

**Predictions (before `L94A`).**
- R0 and HY 0 cells changed.
- D1–D5 PASS.
- D2′ 0 implausible.
- The live 10-y anticipation flag `true`.
- MCE `eps_tot_perm/gdp_pct` ≤ 3× the edge (smoked +0.58).
- W1 ≤ 1e-8 and W3e True.
- A miss on any wall ⇒ REVERT from `snap_10.4_L92/`.

## ✅ `L94A` — ROW 10.4 LANDS (register §1.-440; evidence `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_10_4_L94A/`)
Token **`EXIT CONDITION MET (R58) -- D1-D5 PASS`**. Compiled MCE of record: `AU_I10Y_GAP = (1/40)*(AU_I_GAP+AU_I_GAP(+1)+…)`, `AU_PV_I_UIP(+1)`
present; `PRODUCER … FORM Form-A`; Check MF PASS. **Every prediction met:**
- R0 **0** and HY **0** cells changed; MCE 32 moved.
- D2′ 0 implausible; 2×-edge NEW 0.
- D3 PASS: MCE `eps_tot_perm/consumption` regained; MCE `eps_g/exports` +0.018 is R59 immaterial.
- PF gates ALL WALLS PASS (**W1 1.765e-13**, **W3e True**); E2/E3 ALL WALLS PASS.
- **The live 10-y anticipation flag is `true`.**
- MCE `eps_tot_perm/gdp_pct` **+0.576 (1.65×)**, was +1.10 at L92A.
- MCE `eps_i`: GDP −0.519, business investment −2.146, RER −1.003, 10-y +0.482, consumption −0.499.

Re-pins paid:
- Check U: README §6.2 by hand; no other claim moved.
- Scoreboard `--repin`; RDP table regenerated (TT PASS).
- **Check W re-frozen on L94A.**
- Guard sweep: only Z and Q, both by design.
