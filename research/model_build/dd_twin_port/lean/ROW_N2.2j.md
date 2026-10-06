# ROW N2.2j — ATTRIBUTE THE MCE SUPPLY-ARM LABOUR SPLIT. ✅ ATTRIBUTED ⛔ NOT A LANDING.
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-19
     ⚠ PRODUCTION's stamp. Claims are against the dd-form twin at the reverted L106A state:
     consumption_joint.mod 8a0a94e621fc, consumption_joint_mce.mod 5be5cc794370 — BOTH VERIFIED UNCHANGED after the run. -->

**Verdict in one line.** The MCE supply-arm labour split is **attributed to the MCE-only live employment target**
(`consumption_joint_mce.mod:2225`): switching `au_nlive` 1 → 0 takes the Q200 employment shortfall from
**−0.0624 % to +0.0077 %** — an **8.1× reduction** that also flips the sign — and both supply arms agree
(**8.10×** on `eps_pop_bar_B`, **8.01×** on `eps_eff_bar`). ⛔ **It is not a fix:** the same switch makes GDP
**worse** (`AU_YER` miss −0.0649 → **−0.1871**) and leaves 7 of 9 walled objects still missing.

Evidence `research/model_build/programmes/dd_form_production_2026-09-16/ROW_N2_2j/`; probe `dd_twin/probes/n22j_supply_split.m`.
⛔ Measures and fixes nothing: no `.mod` edit, no recompile, no battery. `dynare/` untouched, nothing committed.

---

## 1. Instrument

Post-compile parameter switches on `M_.params` (the ROW N2.2a idiom), 6 switches × the **2 supply arms that
actually fail** — `eps_pop_bar_B` (LR1) and `eps_eff_bar` (LR2), which in `N22G` failed on an **identical
20-object set**, i.e. one mechanism, not two. Each switch re-solves **its own no-shock reference**.

⭐ **The algebra was used to choose WHAT to measure, never to predict the outcome** (memory
`feedback_predict_nothing_from_one_equation`). Read off the compiled model:

```
:2779  AU_U_GAP   = 100*(au_phi_lfp*AU_LFP_GAP - AU_N_LEVEL) + res      ← the loop
:2866  AU_LFP_GAP = au_rho_lfp*AU_LFP_GAP(-1) + au_alpha_lfp_u*AU_U_GAP(-1)/100 + res
:2863  AU_N_LEVEL = log(AU_N) - AU_NSTAR_L                              ← its ONLY forcing
:2764  AU_NSTAR_L = AU_NSUP_L + log(1 - AU_UBAR_EFF/100)                ← AU_NSUP_L is the shocked varexo
```

The U↔LFP pair is a **closed two-equation subsystem**, so `AU_N_LEVEL` is its only input. In the probe's units
that is an **exact identity, checked on every row**:

- `IDENT-U`  `AU_U_GAP_pp == au_phi_lfp*AU_LFP_GAP_pp − AU_N_LEVEL_pp`
- `IDENT-N`  `AU_N_LEVEL_pp == AU_N_% − AU_NSTAR_L_%`

**All 24 identity checks passed, max residual ~1e-14, zero unit-reading failures.** The `*100` bridges are the
ones `lr_probe.m:450-505` uses, reproduced with each bridge visible — this is the 100× seam CLAUDE.md names,
wired as a self-check rather than trusted.

**Control.** BASE reproduces the blocker table of `PROMPT_NEXT_SESSION_2026-09-19` §2 **to four decimals on all
five objects**: `AU_N` +0.9376, `AU_U_GAP` +0.0421, `AU_LFP_GAP` −0.0406, `AU_KB_NM` +1.6256, `AU_RW_L` −1.2163.

---

## 2. Result — `eps_pop_bar_B`, dev@Q200, T=200

`AU_N_LEVEL` **is** the `AU_N` miss exactly (IDENT-N, since `AU_NSTAR_L` = +1.0000 by construction on this arm),
so it is the single metric for "how much of the +1 % did employment fail to take".

| switch | drift | readable | **N_LEVEL** | **× vs BASE** | U_GAP | LFP_GAP | AU_YER | KB_NM | RW_L | MISS |
|---|---|---|---|---|---|---|---|---|---|---|
| BASE | 0.0211 | control | −0.0624 | 1.00× | +0.0421 | −0.0406 | +0.9351 | +1.6256 | −1.2163 | 9 |
| **`au_nlive`=0** | 0.0125 | ok | **+0.0077** | **8.10×** | −0.0052 | +0.0052 | **+0.8129** | +1.0566 | +0.1855 | **7** |
| `au_n_rw`=0 | **0.2769** | ⛔ **no** | −0.1202 | 0.52× | +0.0812 | −0.0778 | +1.0263 | +2.0668 | −2.4166 | 10 |
| `au_phi_lfp`=0 | 0.0134 | ok | −0.0546 | 1.14× | **+0.0546** | −0.0519 | +0.9531 | +1.7468 | −1.6532 | 10 |
| `au_ces_alpha`=0 | 0.0542 | borderline | −0.0336 | 1.86× | +0.0226 | −0.0220 | +0.8511 | +1.4144 | −0.4808 | 7 |
| `sigma_nm_w`=0 | 0.0398 | ok | −0.0533 | 1.17× | +0.0359 | −0.0348 | +0.8692 | +1.2533 | −0.9526 | 8 |

`eps_eff_bar` replicates throughout: **8.01× / 0.51× / 1.15× / 1.86× / 1.17×**.

**Mechanism, read off the diagnostics.** At BASE `AU_N_HAT` parks at **−0.0712 %**, dragging
`AU_N_TARGET` to **+0.9288** instead of +1.0000; the ECM takes `AU_N` to +0.9376, so `AU_N_LEVEL` = −0.0624 and
the loop maps that onto the gaps. With `au_nlive`=0, `AU_N_HAT` is **exactly 0.0000**, `AU_N_TARGET` is **exactly
+1.0000**, and the split disappears. That is the whole chain, measured end to end.

⭐ **A red herring is retired.** §2 flagged `AU_U_GAP` +0.0467 and `AU_LFP_GAP` −0.0452 as "near-equal and
opposite" as though that were a clue. It is an **identity of the loop**: in its steady state
`LFP = (α/(1−ρ))·U = −U` (α=−0.15, ρ=0.85) and `U = −N_LEVEL/(1−G)` with gain `G = φα/(1−ρ) = −0.5`. BASE:
`−(−0.0624)/1.5 = +0.0416 ≈ +0.0421` ✓. `φ=0`: `−N_LEVEL = +0.0546` ✓ (measured +0.0546). The equal-and-opposite
pattern **carries no information about the cause** — and the loop is a **1.5× damper**, confirming §1.-474's
"stabilising" on the supply arms for the first time.

---

## 3. ⛔ What this does NOT establish — three stated limits

1. **It is not a landing.** `au_nlive`=0 heals `AU_N`, `AU_U_GAP`, `AU_LFP_GAP`, `AU_YSTAR_L` and **worsens GDP**
   (`AU_YER` −0.0649 → −0.1871), `AU_H_GAP` and `AU_Y_GAP`. 7 of 9 walled objects still miss, headed by
   `AU_KB_NM` +1.0566 and `AU_RW_L` +0.1855. **The split is attributed; the supply arm is not repaired.**
2. **The two legs are NOT apportioned.** `au_n_rw`=0 was the designed isolator (it is the one candidate
   `pf_uref_twin` does **not** force, so it leaves the demand leg and its reference mismatch intact). Its
   no-shock drift came back at **0.2769, 13× the control** ⇒ terminal inconsistent ⇒ **INDETERMINATE, not a
   measured negative.** Demand-leg vs real-wage-leg remains open.
3. **One confound, named before the run.** `pf_uref_twin.m:25` forces `au_nlive`=0 **on the reference solve**, so
   S1 also removes that part of the §1.-479/-480 reference mismatch. §1.-485 already ruled the reference out as
   the supply-arm cause (m=2 cleans it 3.9–6.2×, **zero verdicts flip**), which supports reading S1 as the
   target's *content* — but that reading is **`[inferred]`**, not `[stated]`, from this row alone.

---

## 4. ⚠ A defect in my own instrument, twice, in the same class

**Both times I set a bar without checking it against the control's already-measured value.**

- **The drift bar.** Typed at `5e-4`; the BASE control's own drift is **0.021052** — a number **n22a had already
  printed as 0.0211 and read as flat**. Every row in the run is therefore labelled "UNRELIABLE". Corrected to
  `max(0.05, 3×BASE)` = 0.0632, calibrated on the control; a correction block is appended to the report so the
  artefact self-asserts rather than sitting on disk misleading. Under the corrected bar exactly **one** switch
  is unreadable.
- **The acceptance rule.** I pre-registered "attributes iff both gap misses fall below TOLG = 0.05 pp". **BASE's
  gaps were already 0.0421 and 0.0406 — under 0.05.** A rule the control already passes cannot discriminate, so
  it was replaced by `|AU_N_LEVEL|`, which IDENT-N makes exactly the `AU_N` miss. The replacement is disclosed
  here rather than quietly substituted.

Neither error changes a measured number; both changed what the run would have been *read* to mean.

---

## 5. What follows

- **N2.2g is still blocked and this row does not unblock it.** The split is attributable but not removable
  without a GDP cost, so "re-run the `N22G` mini and check the 11 supply rows heal" is **not** yet warranted.
- **The live employment target's specification is now the object**, not the reference and not the wage block:
  `AU_N_HAT` must go to zero on a permanent supply shock and does not. Its `au_n_hat_pop*AU_DPOP_BAR(-1)` leg and
  the `/au_w_qn_nm` demand gearing (measured 1.10× the backward form, **not** a unit seam) are the next reads.
- **`au_ces_alpha` is a real secondary amplifier** (1.86× on both arms) but its drift is borderline **by exactly
  the mechanism n22a warned about** — it moves potential's level — so it needs its own terminal, not a switch.
- **Owed before any landing:** the R0/HY byte-identity control (⭐⭐ lesson 3). This probe switches parameters on
  the MCE-compiled model only, so it says nothing about what a real `.mod` change would do to R0/HY.
