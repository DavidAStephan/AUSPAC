# FINDINGS P52 — the income-object port: K3 FIRED, and what the symptom measured

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1 (P52 compile): cd70193543b3 | repo-head: 0f27270f | written: 2026-08-24 -->

Rule: `DECISION_RULE_P52.md` (pre-registered, not edited). Every number below is read from a report
written by this session's runs (`dd_twin/p52_*.log`).

## §1 THE HEADLINE — the port delivered exactly what it was predicted to deliver, and K3 fired anyway

**Predictions scored.** P52-A ✅ `eps_g`/`consumption_pct` −0.7455 @Q24 vs certified −0.604 @Q13 —
sign restored, the DEFECT line retired, verdict `ATTRIBUTED(unported:wages)`. P52-B ✅ every wall on
every battery item (PILOT GATE ALL PASS; PARITY 2 ALL WALLS PASS with the RESTATED T4 at 3.145e-04 and
T7 −0.00822 vs wall 0.01, moved from −0.00507; PARITY 3 WALLS PASS; CUTOVER ALL WALLS PASS; PF ×5
retained). P52-C ✅ `h_pac_consumption_component2..7_*` BYTE-IDENTICAL, `au_c_tw_*` byte-identical,
component1 moved (constant 0.00679 → 0.00633, AUX_DIFF 0.0222 → 0.0215; trend drift 0.00681 → 0.00636,
AR 0.1018 → 0.0989). P52-E ✅ all eleven sealed tokens retained byte-for-byte (RB3A `KILL at K0`).
P52-F ✅ 133/83/50/48/266. **P52-D ⭑⭑⭑ — the monetary consumption peak: −0.986 % @Q18 → −0.597 % @Q10
vs certified −0.728 % @Q10. WALL P3 (TIER-2 PHASE, consumption) PASSES: Q10 = Q10.** §1.-125's
class (C) halved at P49 (Q30 → Q18); the income OBJECT closes it. Magnitude 135.5 % → 82.05 % of
certified. On the PF side −0.3265 @Q14 → −0.2190 @Q9 (certified R1 −0.5267 @Q8). PARITY 3's
`ln_C`: +1.908 @Q14 (sign FALSE) → −0.999 @Q24 (sign TRUE, certified −0.359 @Q13).

**And the acceptance wall:** `EQUIVALENCE (DIAGNOSTIC): INSIDE 3; NEAR 15; ATTRIBUTED-UNPORTED 92
[mining 1, ib_nm 9, employment 15, housing 5, pQ 6, wages 3, exports 12, imports 9, fiscal 10,
policy 11, financial 8, consumption-remainder 3]; NULL 18; DEFECT 16` (from 4/9/93/18/14).
**Three DEFECTs RETIRED** (`eps_g`/C — the target; `eps_s`/IH; `eps_ustar`/M), **five CREATED**
(`eps_s`/C, `eps_pibar_au`/C, `eps_pibar_au`/M, `eps_wdr`/C, `eps_wdr`/IH), and three unported counts
ROSE (consumption-remainder 2 → 3, exports 11 → 12, pQ 4 → 6; wages 5 → 3, policy 13 → 11,
imports 10 → 9 fell — re-allocation, total 93 → 92). **K3 fires on both of its clauses. The port is
killed at its own clause, not explained.** Check Z: FAIL (19 findings).

## §2 WHAT THE SYMPTOM MEASURES — derived from the reports, then checked against the compiled model

The two consumption sign flips that K3 fired on:

| shock | certified | twin P51 (labour-income target) | twin P52 (potential base) |
|---|---|---|---|
| `eps_s` (appreciation) | −0.295 @Q6 | −3.989 @Q23 (sign ok, 13× too large) | +1.612 @Q41 (sign MISS) |
| `eps_wdr` (world demand) | +0.202 Q200 | +0.049 @Q27 (sign ok) | −0.135 @Q60 (sign MISS) |

Under P51 the twin's consumption target was unit-elastic in real labour income `COE/PQ`. On `eps_s`
that channel produced a −4 % fall that swamped the twin's oversized rate response (policy rate
−2.11 pp ann @Q32 vs certified −0.36 — the unported policy/pQ blocks); on `eps_wdr` it carried the
export boom into consumption. P52 removed that channel entirely. What remains on `eps_s` is the rate
leg alone: `au_c_tw_i` = −0.0128 per %/q on a −0.53 %/q gap ≈ +0.68 % of target [derived from the
report's own numbers and the block report's weight; not decomposed by a probe]. **Two wrong things
had been cancelling into the right sign; removing one exposed the other.** §1.-77's class: a half-port.

**Against the compiled model** (`model_facts.py`, `au_pac.mod`): production's target legs on labour
income are `beta_cl·(wt_H_real_gap − yh_inc_agg)` with `beta_cl` 0.5135, `yh_inc_agg` the
`w_sav_L/T/P` = 0.896/0.154/0.132 share-weighted aggregate of the three income gaps (`:3406`) — a
COMPOSITION term that is identically zero when the income sources move together. Its BELIEF companion
carries `wt_H_real_gap` as a **pure sink** (`h_pac_c_var_wt_H_real_gap_lag_1 = 0`;
`aux_consumption.mod:111–116` says so in words). So the LEVEL content of production's target is the
potential base — **P52's object is right** — and production's labour-income transmission into
consumption lives in the HOST: `alpha_c_wb·((pi_w(-1) − pi_c(-1))/100 + diff(ln_n_level(-1)) +
(w_sav_T/w_sav_L)·diff(tr_H_real_gap(-1)))` at **0.18** (`:2134`; assigned `:` "real wage-bill growth →
dln_c, FR-BDF-update WP1044"). The twin's host carries `b3_c·AU_Y_GAP` and nothing on the wage bill.
That leg is an NW-L item the plan itself names (`COVERAGE_PORT_PLAN.md` §3 "wage-bill"), and it is
constructible today: `pi_w − pi_c + Δln n` ≡ `Δlog(AU_W·AU_N/AU_PQ)` = `Δlog(AU_HH_DIR)`. **The
correction is production's own specification, values READ — not a licence, not a widening, not a
retune.** It is pre-registered as `DECISION_RULE_P53.md` and run under the same K3.

## §3 WHAT WAS NOT DONE, AND WHY

- No ledger row, pin line, band or wall was touched to make a leg pass. The three retired DEFECT lines
  are NOT yet removed from `equivalence_pin.txt` and the unported pins are NOT lowered: the pin moves
  only on a run that passes K3 (a downward move recorded off a killed run would be laundering).
- The three re-allocated unported rises (`exports`, `pQ`, `consumption-remainder`) are the harness's
  worst-input inheritance moving as consumption's legs moved; they are reported as K3 fired, not
  argued down.
- `AU_HH_DIR` was kept in the joint as an identity (WALL 1 / probes read it); the P53 host leg reads it.

## §4 SIDE FINDINGS

- ⭑ **A wall written against a target SPEC** (PARITY-2 T4, "unit-elastic in AU_HH_DIR") was restated to
  the new object before the run (the §1.-76 T6 precedent) and passes at 3.1e-04; the old object is
  printed as a disclosed wedge (dlog AU_HH_DIR 0.004436 vs dlog C 0.003674).
- ⚠ The stage-1 SHOCK BATTERY token moved 10 → 13 T1 misses / 23 → 27 UNATTRIBUTED (the same five
  legs); PHASE ATTRIBUTION token unchanged (20 of 25, 0 OPEN).
- `monetary_irf.m`'s stale `b2_c = −0.0137` bullet corrected inside the sealed generator (driver §3).
- The seal cycle ran to the letter: unseal (reason in MANIFEST) → chain → PF → RB3A → SB → PA →
  **twin object re-exported** → re-freeze → re-seal → Check W PASS. T/V/X/Y PASS; **U FAIL** on the
  numbers the port moved (README §6.2 peaks, S02/S11 tallies, pop multiplier 0.833 → 0.888, the
  FINDINGS_P40_P44 T1 count) — refreshed only once the cycle's final state is known (P53).
