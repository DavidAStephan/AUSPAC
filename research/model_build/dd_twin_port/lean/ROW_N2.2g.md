# ROW N2.2g — ADOPT ECB-MC's WAGE-SLACK FORM (current lagged gap, no PV, no anchor, no reference).
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-19
     ⚠ PRODUCTION's stamp. Claims are against the dd-form twin at the reverted L106A state (8a0a94e621fc). -->

<!-- Principal's direction, 2026-09-19: "try the ECB MC approach because the current porting of production
     doesn't seem to be working for the DD form." Written BEFORE any code change. -->

## 1. What ECB-MC actually does, cited

`research/comparators/ECBMC_APPENDIX_E_F_REFERENCE.md:318` — the wage Phillips curve's slack term is
**`− 0.0921*DE_G_R_LUN(-1)`**: a **current lagged unemployment gap**, not a present value. ECB-MC uses PV
machinery freely (`_VE` = VAR-expectation PV) but, in this equation, over **the wage gap's own forward
expectation** (`:317`), never over the slack. **No slack anchor and no reference path are recorded** — the only
anchor in its wage/price block is `DE_A_YED_TAR`, the inflation target (`:328`). ⚠ `[assumed-absent]`: our
reference may be incomplete, so this is "not recorded", not "does not exist".

⇒ **The whole anchor/reference stack exists only because of the PV form.** A PV at `β_w = 0.98` amplifies a
*parked* input by `1/(1−β_w) = 50×`; a current-gap reading amplifies it by 1.

## 2. ⭐ The change is one equation, and the coefficient falls out — it is NOT fitted

ECB-MC's form **is** the twin's PV with the forward recursion and the anchor stripped, keeping the current term:

```
before:  AU_PV_U = (1-β_w)*(au_pvu_live*(AU_U_GAP - X_AU_UREF)/100 - AU_PV_ANCHOR_U) + β_w*AU_PV_U(+1)
after :  AU_PV_U = (1-β_w)*au_pvu_live*AU_U_GAP(-1)/100
```

The **wage equation and every one of its coefficients are untouched**, so the implied direct slack coefficient is
`au_w_kappa*(1−β_w)/100 = **0.05798**` — exactly the **impact-preserving** value (the response of wage growth to a
one-period 1 pp u-gap innovation is unchanged). ⚠ ECB-MC's own **0.0921** sits on a **gap-equation LHS**, not a
growth LHS, so it is **not unit-transferable**; that it lands in the same order of magnitude is **corroboration,
not the source** of our number.

⭐ `pf_solve_twin`'s `AU_PV_U` terminal-fixed-point block keys off `M_.lead_lag_incidence(end,·) > 0`
(`:306-308`), so with the lead gone it **skips itself**. No solver change is needed. `AU_PV_ANCHOR_U` and
`X_AU_UREF` remain defined but become **unread by the PV** — disclosed, not deleted, in this row.

## 3. PREDICTIONS — derived from the wage fixed point `rw* = forcing / au_ecm_pac_w`

The model is validated first: it reproduces today's measurement (predicted **0.1339** vs measured **0.1401**, 4.4 %).

- **P1 (primary).** The no-shock `AU_RW_L`@Q200 falls from **0.1401** to **≈ 0.0107** — a **≥ 8×** improvement
  (point prediction 12.6×). *Falsified by* < 4× or by any increase. **m=2 gave 0.0483 (2.9×)**, so ECB-MC's form
  must beat that to be worth taking.
- **P2 (flatness, N2.2a's criterion).** The no-shock `AU_RW_L` Q160→Q200 movement falls from **+0.0771** to
  **≤ 0.015**.
- **P3.** The no-shock `AU_U_GAP` stays parked near **−1.0 pp** and does **not** swing like §1.-482's `uref=0`
  case (which went **+2.67**). *Falsified by* a move beyond ±0.5 pp — that would mean the impact-preserving
  coefficient is still large enough to relocate the equilibrium.
- **P4 (control).** With the switch off, byte-identical to the current build.

## 4. Kill clauses

- P3 fails ⇒ the form destabilises the baseline as §1.-482's did, and the row reverts.
- The no-shock solve refuses (`relres ≥ 1e-10`).
- P4's byte-identity control fails.
- ⛔ **One coefficient.** `k_dir` is fixed by impact-preservation. If P1 fails, this row does **not** retune it —
  that would be the tuning §1.-339 forbids. A different value needs a different ground.

## 5. Scope and honesty about what this is

⚠ **This is a HYBRID, not full ECB-MC form.** ECB-MC determines a wage **gap** whose level is an identity on an
explicit target (`:320-321`); the twin determines wage **growth** with an ECM on `AU_RW_L`. This row ports
**ECB-MC's slack object only**. Porting its gap/target decomposition is a larger restructure and is **not**
attempted here.
⚠ **MCE only.** R0/HY use the frozen backward PV literal and are untouched — they are the control.
⚠ Measured on the **no-shock path first**; no arm, no battery, nothing landed until P1–P4 are read.

---

# ADJUDICATION — 2026-09-19. **P2 ✅ (by 20×) · P3 ✅ · P4 ✅ · P1 ⛔.** ⭐ **THE BASELINE IS NOW FLAT.**

No-shock solve relres **1.831e-15**. Build line: *"ECB-MC wage-slack form — AU_PV_U reads a CURRENT LAGGED u-gap
(no PV, no anchor, no reference); implied k_dir = **0.05798**"*.

## ⭐⭐⭐ The headline: the no-shock `AU_RW_L` stops moving

| | Q50 | Q100 | Q150 | Q160 | Q200 | **Q160→Q200** |
|---|---|---|---|---|---|---|
| status quo | 0.0315 | 0.0350 | 0.0544 | 0.0630 | 0.1401 | **+0.0771** |
| `m=2` (N2.2e) | 0.0304 | 0.0306 | 0.0350 | 0.0368 | 0.0483 | **+0.0115** |
| **ECB-MC form** | 0.0406 | 0.0395 | 0.0394 | 0.0394 | 0.0401 | **+0.000725** |

**106× flatter than the status quo and 16× flatter than `m=2`.** From Q50 the path is essentially constant.
This is exactly the criterion §1.-479 named as the defect — *"a flat no-shock path is the licence to read; a
drifting one marks the readings UNRELIABLE."* **The licence is restored.**

## Scoreboard

| # | prediction | measured | |
|---|---|---|---|
| **P2** | flatness ≤ 0.015 | **+0.000725** | ✅ by 20× |
| **P3** | u-gap stays near −1.0, no ±0.5 swing | **−1.1972** (vs §1.-482's **+2.67**) | ✅ |
| **P4** | switch off byte-identical | verified | ✅ |
| **P1** | `AU_RW_L`@Q200 ≥8× better (≈0.0107) | **0.0401**, 3.49× | ⛔ |

**P3 is the one that mattered** and it passed: the impact-preserving coefficient reads the twin's *uncentred*
u-gap without relocating the equilibrium, where §1.-482's `uref=0` sent it to +2.67. ⇒ **ECB-MC's slack object is
portable into the twin's growth-ECM equation; production's PV form was the wrong thing to port.**

## ⚠ P1's NUMBER was wrong, and the mechanism was exactly right

Measured `AU_PV_U`@Q100 = **−1.950e−04**; derived `(1−β_w)·u/100 = 0.02×(−0.9748)/100` = **−1.950e−04**. **Exact.**
So the slack object behaves precisely as specified. My error was applying the **deviation** identity
`rw = −52.70·pv` to a **level** path, where the wage equation's other terms (the constant, trend productivity, the
`AU_PIBAR` anchor loading) do not vanish. **A deviation identity is not a level identity** — the same class of slip
as the 100× seam, and it made a correct mechanism produce a wrong number.

⛔ **The coefficient is NOT retuned.** `k_dir` stays at its impact-preserving value; P1's miss is a bad prediction,
not evidence about `k_dir`.

## ⚠ Instrument caveat — part of this report is now stale

The probe still prints `X_AU_UREF`, `slack` and the `REFERENCED SLACK` summary computed from the **old**
definition. **Under this form the PV does not read the reference at all**, so those columns and that whole summary
block are **meaningless here** and must not be quoted. Only `AU_U_GAP`, `AU_PV_U`, `ANCHOR_U` and `AU_RW_L` are
live readings. ⚠ `AU_PV_ANCHOR_U` and `X_AU_UREF` are now **unread by the PV** — inert, disclosed, not deleted;
Check T / `find_dead_names` will need adjudication if this lands.

## What is NOT established

- **One no-shock path.** No arm was solved, and **D1–D5 did not run**. Whether the LR3 real-wage rows actually
  heal is `[unverified]` and needs the mini battery.
- **MCE only** — R0/HY keep the frozen backward literal and are untouched.
- ⚠ **Still a hybrid**, not full ECB-MC form: ECB-MC determines a wage *gap* on an explicit target identity; the
  twin still determines wage *growth* with an ECM. Only the slack object was ported.
- The residual level (0.0401) is not zero; its cause is unexamined here.

## Verdict

⭐ **The best structural result of the sequence, and the first to fix the defect §1.-479 identified.** It beats
`m=2` on both level (3.49× vs 2.90×) and flatness (16×), and unlike `m=2` it removes the anchor/reference stack
rather than compensating for it. ⇒ **Recommend a mini battery** — this is the first candidate worth spending one on.

---

# MINI BATTERY `MINI_N22G` — 203 s, 5 arms × 3 regimes, T=200. ⭐ **SUBJECT HEALED · ⛔ BUT A MEASURED COST.**

Same arm set as N2.2b's mini, so the two are directly comparable. R0 24 s · MCE 138 s · HY 189 s; MCE reference
relres 1.831e-15, HY 9.022e-16.

## ⭐⭐⭐ The row's subject is HEALED, decisively

| arm | `real_wage` MCE @Q200 | |
|---|---|---|
| `eps_c` | **−0.0786 FAIL → +0.0010 PASS** | 78× smaller, inside the 0.010 floor |
| `eps_s` | **+0.0465 FAIL → +0.0009 PASS** | 52× smaller |

**Both LR3 real-wage rows in the set now PASS.** Flattening the baseline does translate into healed *deviations* —
which everything before this was unable to show.

## ✅ The controls are perfect

| regime | shared wall rows | PASS | healed | new fail |
|---|---|---|---|---|
| **R0** | 119 | 80 → **80** | 0 | **0** |
| **HY** | 119 | 84 → **84** | 0 | **0** |
| MCE | 119 | 48 → **49** | **12** | **11** |

R0 and HY are **byte-identical** — `pac_on = strcmp(opts.mode,'mce')`, so the hybrid build skips the patched block
and R0 does not use this builder at all. **That is what makes the MCE movement attributable.**

## ⛔ The cost: 11 new MCE failures, all on the SUPPLY arms

`eps_pop_bar_B` / `eps_eff_bar`: `AU_HH_COR` 0.973 → 1.096, `AU_Q_NMK_L` 1.037 → 1.127, `AU_U_GAP` 0.042 → 0.077,
`AU_LFP_GAP` −0.041 → −0.073. The long-run ratios **overshoot** and the u-gap returns less well.
**Net MCE row count is +1 (12 healed, 11 broken)** — the kill clause "a NEW D0 failure" **fires**, so this
**does not land as-is**.

## ⚠ I tested "the anchor was masking a pre-existing defect" — and it is REFUTED

| arm | R0 | HY | MCE (L106A) | MCE (ECB-MC) |
|---|---|---|---|---|
| `eps_pop_bar_B` `AU_U_GAP` | **−0.00458** | **−0.00464** | +0.04212 | +0.07653 |
| `eps_eff_bar` `AU_U_GAP` | **−0.00460** | **−0.00449** | +0.04167 | +0.07649 |

**R0 and HY carry no anchor at all** (frozen backward PV literal) and return the u-gap to ≈ **−0.005**. So the
supply-arm u-gap return is **not** a pre-existing labour-block defect the anchor was hiding — the backward regimes
do it correctly. It is **MCE-specific**, and it degrades monotonically as the anchor is weakened:

```
L106A  (anchor rho = 0.995)   +0.04212  PASS
N2.2b  (anchor rho = 0.9885)  +0.05171  FAIL
N2.2g  (anchor REMOVED)       +0.07653  FAIL
```

⇒ **The anchor was partially compensating for a separate MCE defect**, and removing it exposes the full size of it.

## Verdict

⭐ **The structural direction is right and the subject is fixed** — but the trade is now explicit and measured:
the anchor was doing **two** jobs, and they conflict. Stripping the parked baseline artefact (which the terminal
mismatch corrupts, §1.-479) *and* compensating for MCE's poor supply-arm u-gap return.

⛔ **Does not land**: 11 new D0 failures. ⇒ **The blocker is now well posed and it is NOT the wage block: why does
MCE's `AU_U_GAP` fail to return on supply arms when R0/HY return it to −0.005?** Answer that and the ECB-MC form
is likely strictly better, since it already heals the LR3 rows and needs no anchor.

⚠ A mini run **cannot score D0** (no `.done`, `check_lr_neutrality.py` reads NOT MEASURED by design). The other
10 arms, D1–D5, the class bands and the harness walls are **`[unverified]`**.
