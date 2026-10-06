# ROW N1.4 — the forward 10-year rate becomes a CONSOL, as ECB-(RE)BASE and production write it — PRE-REGISTRATION

Status: **DESIGN + PREDICTION, WRITTEN BEFORE ANY BUILD.** Charter `research/model_build/programmes/dd_form_production_2026-09-16/prompt.md` ("the code
should follow the basic mechanics of the ECB-MC"; "port over the features of that model"). Driver `DRIVER.md` Phase N1 — filed under
**"then MCE settling"**, because the 10-y feeds user cost → capital, which is the loop N1.3 measured the slow mode in (§1.-462).
Model of record `consumption_joint.mod` `f45848fc0eca` (= `L103A`). Opened by the principal, 2026-09-18.

## 1. The defect

The twin's FIN-ON builds (HY, and MCE since `FIN_DEFAULT = true` at row 10.4) price the 10-year rate as an **explicit 40-term
arithmetic average** (`build_joint_mce.m:251`, "Form A"):

```
AU_I10Y_GAP = (1/40)*(AU_I_GAP + AU_I_GAP(+1) + ... + AU_I_GAP(+39)) + AU_TP_GAP + res_AU_I10Y;
```

**Nothing else in the family writes it that way.**

| model | form | leads |
|---|---|---|
| production `au_pac.mod:2827` | `pv_i = (1-kappa_10)*(i_au - pv_anchor_i) + kappa_10*pv_i(+1)`, `kappa_10 = 0.97` | **1** |
| ECB-(RE)BASE WP2965 Eqs 1–2 | "console 10y bond" — the repo's own reference note records production's `pv_i kappa_10=0.97` as *built to match it* | **1** |
| dd-twin, FIN-ON | the 40-term average | **39** |
| dd-twin `AU_PV_I_UIP`, same build | `(1-0.92)*(…) + 0.92*AU_PV_I_UIP(+1)` — **already a consol** | 1 |

⭐ **The twin is inconsistent with itself**: two forward present-value objects in one build, two formulations, and only the UIP one
follows the convention. Form A's own rationale (`build_joint_mce.m:46-52`) is sound *as a transformation* — it replaced a
**perceived** policy law with the model-consistent path, keeping the shape — but the shape it kept was never the ECB-MC shape.

**Cost.** Dynare expands leads > 1 into auxiliary variables: **39 of the model's 66 aux come from this one equation.** Stacked-solve
cost is quadratic in `endo`, so at 435 endo those 39 are ≈ **1 − (397/435)² = 17 %** of the memory and time of every forward solve —
against a measured 3,290 MB peak on an 8 GB machine (FB.6, §1.-463).

## 2. The change

Mirror production's `@#if PVMODE_i` branch exactly: leave the identity alone, switch the **PV** underneath it.

- `AU_I10Y_GAP = AU_PV_I + AU_TP_GAP + res_AU_I10Y` — **UNCHANGED** (already production's `i_10y_eh = pv_i + tp + cp_gap`;
  `cp_gap` stays absent and disclosed, as now).
- In FIN-ON builds only, `AU_PV_I`'s backward belief-VAR literal is **replaced** by
  ```
  AU_PV_I = (1-kappa_10)*((AU_I_AU - au_iss_dom) - AU_PV_ANCHOR_I) + kappa_10*AU_PV_I(+1);
  AU_PV_ANCHOR_I = rho_pv_anchor*AU_PV_ANCHOR_I(-1) + (1-rho_pv_anchor)*AU_I_GAP;
  ```
  `kappa_10 = 0.97` and `rho_pv_anchor = 0.995` **READ from `au_pac.mod`, never typed** — the `rho_pv_anchor` idiom row 9.2 already
  uses at `build_joint_mce.m:135-137`.
- R0 is untouched: it keeps the belief-core PV literal, which is the VAR regime by design (driver §3's table).

**Units** `[stated]`: `AU_I_GAP`, `AU_IBAR`, `AU_I_AU`, `AU_PV_I`, `AU_TP_GAP`, `AU_I10Y_GAP` are all **percent per quarter**
(CLAUDE.md's percent class). No `/100` bridge anywhere in this change; the `×4` to annualised pp stays a reporting bridge.

**The 1:1 anchor pass-through is preserved, and that is checkable algebra.** `AU_I_AU = AU_I_GAP + AU_IBAR`
(`consumption_joint.mod:2208`). With the gap parked at ḡ and `AU_IBAR` at b̄: the anchor → ḡ, the driver →
`(ḡ + b̄ − au_iss_dom) − ḡ = b̄ − au_iss_dom`, so the consol's fixed point is `AU_PV_I = AU_IBAR − au_iss_dom`. That is **exactly**
the `+1.000000000000*(AU_IBAR(-1) − au_iss_dom)` term the R0 literal carries (`:2244`), so the two regimes keep the same long-run
map — production's stated reason for the cycle-anchored form.

## 3. Why κ = 0.97 and not the duration-matching κ ≈ 0.951

The principal asked for "the proper consol value", taken as **production's and ECB-(RE)BASE's 0.97** — the charter says follow
ECB-MC mechanics, and the alternative (0.951, which matches the *mean lag* of the 40-quarter average being replaced) would be
calibrating to the artefact this row exists to remove. **Disclosed, per CLAUDE.md's calibration rule.**

⚠ The two are not the same instrument: equal weights over h = 0…39 have mean lag **19.5 q**; a κ = 0.97 consol has mean lag
**32.3 q**. But on a *persistent* policy gap the gap in responses is far smaller than that suggests, because the Taylor rule is
`au_taylor_rho = 0.9576`:

| | response to an AR(0.9576) policy gap |
|---|---|
| 40-q average | `(1/40)(1−ρ⁴⁰)/(1−ρ)` = **0.4854** |
| consol κ = 0.97 | `(1−κ)/(1−ρκ)` = **0.4218** |

⇒ **a ~13 % reduction**, not a regime change. ⭐ Corroboration that the algebra is right: the measured HY `i10y_ann_pp` on `eps_i`
is **+0.4525** (§1.-416 row 11.12) against this arithmetic's 0.4854 for the same object.

## 4. Predictions (pre-registered)

| # | prediction | kill if |
|---|---|---|
| P1 | FIN-ON builds lose ~38 endogenous (≈435 → ≈397); `M_.orig_maximum_endo_lead` falls 39 → 1 | endo falls by < 30 or the lead does not fall to 1 |
| P2 | peak RSS of a T = 400 forward solve falls ≥ 10 % (3,290 MB → ≤ 2,960 MB) | no measurable fall |
| P3 | HY `i10y_ann_pp` on `eps_i` moves +0.4525 → **+0.38…+0.42**; ⚠ still **OUTSIDE** the 0.108–0.275 band — **disclosed, not a kill** (CLAUDE.md: comparator bands are warnings) | outside +0.34…+0.46 |
| P4 | R0 is **byte-identical** — the rewrite is FIN-ON only and R0 keeps the belief literal | any R0 report line moves |
| P5 | D1 and D5 walls hold in all three regimes; D0 gains **no NEW** failure | any new D0 failure, or any wall |
| P6 | the consol's fixed point equals `AU_IBAR − au_iss_dom` to 1e-10 on a no-shock path (§2's algebra, measured not asserted) | any larger deviation |

## 5. Guards this change is KNOWN to move — enumerated before the build, not discovered after
1. **Check MF** (`check_mce_form.py`) derives the declared form from `FIN_DEFAULT` and the disk form from `FORM_A_PAT`. It must
   learn the consol form; the pattern is a **consumer-side** update, exactly the class of CLAUDE.md's items 7–8.
2. **`rb3a_probe.m`** exists to validate the Form-A extension, and its K0 asserts byte-identity to a frozen archive. **It will
   fail.** Record battery only (FB.1 dropped it from the landing tier). Its disposition is part of this row, not a surprise.
3. **Check T** — the comment text in `build_joint_mce.m` changes; a claim re-verdict may be owed.
4. **Class table / D2 / D3** — the HY (and MCE) `i10y_ann_pp` cell moves per P3; `three_regime_pin.txt` re-pins.
5. **`lr_pin.txt`** re-pins if any D0 row moves.

## 6. Exit
Battery on the full tree. P1–P6 all met ⇒ LAND. ⚠ **FB.6 stands: do not spend the battery while the machine is swapping** — the
result would be sound but the timing evidence for P2 would not be.

---

# MEASURED SO FAR (2026-09-18) — **P1 MET EXACTLY. ⛔ P2 MISSED, AND IT MATTERS.**

Applied (`apply_N1_4.py`, 6 anchors, `--revert` round-trips to the snapshot sha byte-for-byte). No battery yet.

## P1 ✅ — generate-and-compile smoke (`FB2_smoke/n14_smoke.m`), all six checks true
```
AU_PV_I is the consol                      true      AU_I10Y_GAP identity UNCHANGED   true
AU_PV_ANCHOR_I declared + defined          true      no belief literal left in AU_PV_I true
the 40-term average is GONE                true
COMPILED endo=398 (was 435)  exo=137  param=741  maximum_lead=1  orig_maximum_endo_lead=1 (was 39)
```
**37 endogenous gone; the explicit lead falls 39 → 1**, both as predicted.

## ⛔ P2 MISSED — the memory rationale for this row is REFUTED

| | Form A (FB.6 baseline) | N1.4 consol |
|---|---|---|
| endo / unknowns | 435 / 174,000 | **398 / 159,200** |
| **peak MATLAB RSS** | 3,290 MB | **3,226 MB — a 1.9 % fall** |
| ramp elapsed | 284.45 s | 65.63 s |
| peak swap during the run | 5,902 MB | 4,687 MB |
| relres | 1.239e-15 | 1.164e-15 |

P2 predicted **≥ 10 %** (≤ 2,960 MB) from the quadratic argument `(398/435)² = 0.837`. Measured **1.9 %**. The kill clause as
written ("no measurable fall") does not fire — 64 MB is measurable — but **the prediction failed and the reasoning behind it was
wrong.** Peak RSS is not dominated by the stacked Jacobian's `endo²` term: MATLAB's own footprint, Dynare's model structures,
`pf_exhibit_setup`'s cached solves and the full-path copies are all there regardless. The Jacobian did shrink; it is simply not the
peak.

⚠ **The 284 s → 66 s is NOT claimed.** Peak swap differed between the two runs (5,902 vs 4,687 MB) and FB.6 measured this machine
taking 38 / 52 / 63 s for an *identical* T = 200 workload. A 4.3× gap exceeds that 1.6× observed variance, so some of it may be
real — **but it is not separable from machine state and is therefore not evidence.** Sixth hypothesis of the session to be checked
against measurement rather than asserted.

## ⇒ What this row now rests on
**Fidelity, which was always the charter's actual requirement, and which is unaffected.** The twin wrote its forward 10-y as a
40-term arithmetic average while production, ECB-(RE)BASE (WP2965 Eqs 1–2) and the twin's own `AU_PV_I_UIP` all use a consol; after
this row the twin's entire forward block matches production **coefficient for coefficient**, every one READ and not typed:

| object | twin | production |
|---|---|---|
| PAC m=1 × 6 | 0.98 | `beta_pac` |
| `AU_PV_YH` | 0.95 | `beta_c` |
| `AU_PV_U` | 0.98 | `beta_w` |
| `AU_PV_I_UIP` | 0.92 | `beta_uip` |
| `AU_PV_I` | **0.97** | `kappa_10` |
| both anchors | 0.995 | `rho_pv_anchor` |

⛔ **The cost argument in §1 is withdrawn as a justification.** It is left in the record as what was predicted and what happened.

## Sweep for other anomalies of the same kind (read-only, this pass)
1. **No equation in any twin build now carries a lead ≥ 3 or a lag ≥ 3.** The 40-term average was unique.
2. The remaining 36–38-term `pe_*` equations are the frozen belief-VAR h-vectors (`h_pac_*_var_*_lag_1`), contemporaneous or lag-1,
   creating **no** lead auxiliaries — the dd-form/ECB-MC convention, not an anomaly.
3. **One production forward object has no twin counterpart: `pv_r_lh_gap`** — and it is CORRECTLY absent. Its only reader is
   `alpha_c_r*pv_r_lh_gap` in production's consumption equation, and `alpha_c_r = 0` is a **CLAUDE.md load-bearing zero**. Porting it
   would add a forward object multiplied by zero, which is what Check J exists to catch. The lending-rate channel itself is present
   (`AU_I_LH`, `:2211`, read by housing user cost, the bank lending rate and the debt-service ratio).
⚠ **What the sweep cannot see:** it checked lead/lag structure and forward-object inventory only. A wrong sign, a missing `/100`
bridge, or a wrong driver among states that are all present are invisible to it — Check N S2's stated limit, and the class that
produced the mining `pcom_gap`-vs-`pcom_level` defect. Those need the battery.
