# PRE-REGISTRATION — T15: `pi_w_m`, THE LAST ONE-HOP ROW

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->
<!-- twin at writing: endo 328 (aux 65) | exo 114 | param 684 | mod_sha1 4d9098d33ceb,
     COVERAGE 132/377. Written BEFORE any edit. §A delegation as quoted in TRANCHE 1's §0. -->

## §1 WHY THIS ONE ROW IS WORTH A BATTERY

Normally it would not be. **Its value is that it empties the frontier.** After T13, set A —
the rows whose every equation-read is already adjudicated — has **seven** members, and
**six of them are already adjudicated BLOCKED**: `dln_k_nm` and `ln_K_nm` on `supply.m`'s
L2-C1 refusal (§1.-239), `i_LB_firms`/`i_BBB`/`wacc` on the closed `i_10y`-LEVEL ruling
(R-B3 §1.-89), and `ln_IHN` on the absent `p_IH_level`. `pi_w_m` is the seventh and the only
one without a verdict.

⇒ **Landing it leaves the one-hop frontier containing nothing but adjudicated refusals**,
which is a clean and reportable terminal state for the handover: *every remaining row in the
port is behind a named blocker.* That is worth twenty minutes.

⭐ **And it is a near-mechanical repeat of machinery proved three hours ago.** `pi_w_m` is the
MINING sibling of `pi_w_nmk`, which T13 landed — same AR(1)-toward-`pi_w` form, the same
×100 wage bridge, the same residual-zero-on-history convention, the same parameter port.

## §2 THE ROW

`au_pac.mod:2449`:
`pi_w_m = rho_wm*pi_w_m(-1) + (1−rho_wm)*pi_w + theta_wm*(100*(dln_ib_m − dln_k_m)) + eps_wm`

Twin, in `prices.mod [G5]`:
```
AU_PI_W_M = au_rho_wm*AU_PI_W_M(-1)
          + (1 - au_rho_wm)*100*diff(log(AU_W))
          + au_theta_wm*(100*(diff(log(AU_IB_M)) - AU_DLN_KM))
          + res_AU_PI_W_M;
```
- new parameters, READ from production and asserted to 1e-12: `au_rho_wm` = 0.7056,
  `au_theta_wm` = 0.0013. New residual: `res_AU_PI_W_M`.
- new varexo in `prices.mod`: `AU_IB_M` and `AU_DLN_KM`, both `build_dbase.m` series
  (`:837`, `:867`) and therefore cold-safe.
- ⛔ **TWO ×100 BRIDGES, BOTH MANDATORY, BOTH VISIBLE.** The first is T13's: `AU_W` is the
  wage LEVEL, so production's percent `pi_w` is `100*diff(log(AU_W))`. The second is
  production's OWN — it writes `100*(dln_ib_m − dln_k_m)` because those are fraction log
  differences and `pi_w_m` is percent; the twin's `diff(log(AU_IB_M))` and `AU_DLN_KM` are the
  same fraction class, so the ×100 transfers **unchanged, not re-derived**.
- ⚠ **`pi_w_m` is read by NOTHING in production** — checked over the whole reference graph,
  and production's own comment at `:2450` says it: *"additive; aggregate `pi_w` never
  recomposed"*. So it is PORTED UNWIRED in the twin **because it is unwired in production**,
  which is a stronger statement than the usual one.
- ⚠ Same disclosure as T13: it sits on a wage host adjudicated **PARTIAL**.

## §3 PREDICTIONS

- **P1 — INERT.** `diff_legs` 0 moves on 136 legs; triple unchanged, three walls PASS;
  PILOT GATE ALL PASS; TIER 1 PASS; TOTALGAP 99; INSIDE 12. *Band: exact.*
- **P2 — DIMS.** `endo 328 → 329`, `exo 114 → 115`, `param 684 → 686`, `aux 65`. *Exact.*
- **P3 — COVERAGE.** `132 → 133/377` (35.3 %); `UNADJUDICATED 128 → 127`. *Exact.*
- **P4 — THE FRONTIER EMPTIES.** Re-running the closure, set A contains **six** rows and
  **every one of them carries an adjudicated refusal**. *Band: exact — six, all adjudicated.*
- **P5 — IT MOVES.** `std(AU_PI_W_M) > 1e-6`. *A floor, not evidence.*

## §4 CONTROLS

- **T15-C1 (must PASS).** The history satisfies its own written law to 1e-12, at every
  evaluable date including the first (the early-seed convention).
- **T15-C2 (must be able to FAIL).** A structural regexp over `prices.mod`'s code lines
  asserts **both** ×100 bridges are visible, built by concatenation (trap 56). To be measured
  in both perturbation directions before it is trusted.
- **T15-C3 (must PASS).** The two new parameters equal production to 1e-12.
- **T15-C4 (must PASS).** `res_AU_PI_W_M` is exactly zero on history by construction.
- ⭐ **T15-C5 (a NEW control, and the one worth having).** `theta_wm` = 0.0013 is small enough
  that the mining-capex leg could be invisible, and an invisible leg is Check J's class.
  Assert the leg's contribution is **non-negligible relative to the row's own variation**:
  `std(au_theta_wm*100*(diff(log(AU_IB_M)) − AU_DLN_KM)) / std(AU_PI_W_M) > 1e-3`. ⚠ Run-rule
  20: the ratio is MEASURED and printed before the threshold is trusted, and if it comes back
  below the floor the finding is that **production's own mining-capex wage spillover is
  numerically inert**, which is worth more than the row.

## §5 KILL CLAUSES

- **K1 — P1 fails** ⇒ revert, record which leg and which path (a new varexo shifts the shock
  ordering; that is the first suspect, and the attribution must say so).
- **K2 — T15-C1/C2/C3 fails** ⇒ a law, bridge or port error; fix only if nameable from the
  diff, else revert. No tolerance widening.
- **K3 — T15-C5 fires** ⇒ **do not silence it and do not drop the leg.** Record the measured
  ratio as a finding about production's specification, write the leg out anyway (it is
  production's shape), and adjudicate the row EXPECTED-inert in the pin.
- **K4 — COVERAGE moves by anything other than +1** ⇒ stop and reconcile.

## §6 ACCEPTANCE

Block check clean; FULL battery `T15A` 0 aborts; P1–P5 scored; C1–C5 reported with numbers
and C2 measured in both directions; `diff_legs`; sweep 13 PASS + A GREEN; Check X's new-zero
ratchet will NOT fire (neither parameter is zero); Check W re-frozen from the T15A set after
reading what moved; coherence probe; the RDP §2 dimension sentence corrected **again** in the
same commit; the closure re-run to show the frontier is all-adjudicated; register; push.

---

# RESULTS — SCORED, ON BATTERY `T15A` (2026-09-01)

`zsh dd_twin/run_step.sh T15A`, **0 aborts**, every token in class.

| | prediction | result |
|---|---|---|
| **P1** | INERT | **HELD.** `diff_legs` **136 legs, no leg changed — IDENTICAL.** Triple unchanged, three walls PASS; PILOT GATE ALL PASS; TIER 1 PASS; TOTALGAP 99/99; INSIDE 12/12 |
| **P2** | `endo 328→329`, `exo 114→115`, `param 684→686` | **HELD exactly.** `endo 329 (orig_endo 264, aux 65) \| exo 115 \| param 686`; `mod_sha1 c46eba2835d6` |
| **P3** | `COVERAGE 132 → 133` | **HELD exactly.** `133/377 = 35.3 %`; `UNADJUDICATED 127` |
| **P4** | ⭐ the frontier empties — six rows, all adjudicated | **HELD.** Set A is **6 rows and every one carries an adjudicated refusal**: `dln_k_nm` + `ln_K_nm` (L2-C1, §1.-239), `i_LB_firms` + `i_BBB` + `wacc` (the closed `i_10y`-LEVEL ruling, R-B3 §1.-89), `ln_IHN` (`p_IH_level` absent). **Every remaining row in the port is now behind a named blocker** |
| **P5** | it moves | **HELD.** `std(AU_PI_W_M)` = 3.8087e-01 |

**T15-C1** = `0.000e+00` — the law holds exactly at every evaluable date including the first.
**T15-C2** present on both ×100 bridges and **measured to FIRE in three directions**: the wage
×100 deleted → 0, the capex ×100 deleted → 0, the capex ×100 folded into the coefficient → 0.
**T15-C3** port to 1e-12. **T15-C4** the residual exactly zero on history.
⚠ Check X's new-zero ratchet did **not** fire, as §6 predicted — neither new parameter is zero.

## ⭐ T15-C5: THE LEG IS VISIBLE, AND IT IS A MEASUREMENT RATHER THAN AN ASSUMPTION

`theta_wm` = 0.0013 is small enough that the mining-capex wage spillover could have been
invisible — Check J's class wearing a coefficient. Measured: the leg carries
**2.8152e-02** of `AU_PI_W_M`'s own variation, **28× the 1e-3 floor**. So production's
build-phase spillover is real at the twin's data, and the row is not a weightless channel.
⚠ The control was written so that the *other* answer would also have been a result (prereg
K3: record the ratio, keep the leg because it is production's shape, adjudicate the row
EXPECTED-inert); it simply came back the good way.

## THE FROZEN RECORD

Three reports drifted, **all dimension bookkeeping** (`pf_phase0` 328→329/114→115/263→264,
`pf_phase2` 332→333 plus `AUX_*`, `rb3a` 370→371). ⭐ **Eight of the eleven show ZERO
non-stamp drift**, including every parity exercise and both PF exhibits — the model is
bit-stable across this landing. Re-frozen from the T15A set alone, `--register=§1.-242`;
**Check W PASS**.
