# FINDINGS — M6 STAGE 8 ITEM E (2026-08-30)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin AFTER: endo 317 (aux 65) | orig_endo 252 | exo 109 | param 684 | mod_sha1 96411c2ead07 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 -->

Pre-registration `PREREG_STAGE8_E_TILTS.md`. Batteries `NBT4` (result), `NBT5` (seal).
`dynare/` READ-ONLY and only read.

## §1 WHAT LANDED — five production equations, all inert

| production | line | twin | block | relation |
|---|---|---|---|---|
| `def_p_M_level` | :2302 | `AU_P_M_L` | prices | **PORT** |
| `ln_P_star` | :2614 | `AU_P_STAR_L` | prices | **PORT** |
| `tilt_cst` | :3159 | `AU_TILT_CST` | supply | **PORT** |
| `tilt_gds` | :3161 | `AU_TILT_GDS` | supply | **PORT** |
| `tilt_svc` | :3163 | `AU_TILT_SVC` | supply | **PORT** |

**COVERAGE 116 → 121 (32.1 %)**, UNADJUDICATED 144 → 139, SUBST 30 and PARTIAL 60 unchanged.

## §2 ⛔ I DID NOT DO WHAT THE DRIVER SAID, AND THE SCOPING IS THE REASON

`NEW_SESSION_PROMPT.md` §3C sends the next session to `pi_ih` + `def_p_IH_level`, warning
*"re-derive, do not assume symmetry"*. Re-derived, and the asymmetry is **not** the one it
anticipated. It expected `p_IH_star_level` might lack `p_IB_star_level`'s VA-deflator blocker; it
has exactly the same one. What differs is upstream: **`alpha_pih = 0.256`, where `alpha_pib = 0`.**

The `alpha_pib*piQ` leg that §1.-216's item C could OMIT as a true zero is, in `pi_ih`, one of the
equation's largest loadings — larger than `beta_pih_m` (−0.0318), comparable to `rho_pih` (0.356).
The twin has no `piQ`: its single inflation rate is the **CPI-for-VA-deflator substitution**
recorded at `coverage_map_pin.txt:99` and disclosed at `build_dbase.m:57`. Landing `pi_ih` therefore
means writing that substitution **at a live 0.256 weight** — a modelling decision, not a port.
⇒ **Deferred to a step that argues it on its own evidence**, exactly as `sup_rec_E`'s probe fix and
the `AU_NMK_RESID` data-layer move were.

⭐ **What the scan found instead is better.** `def_p_M_level` was sitting at `blocker NONE`, reads
only `pi_m` and `pibar_au` — both live — and is the **exact structural sibling of `AU_P_IB_L`**,
landed hours earlier. It is also the object whose absence forced item C's dropped ECM leg.

## §3 ⭐ TRAP 14 — EARNED THIS MORNING, APPLIED THIS AFTERNOON, AND IT HELD

§1.-216 lost a row because every variable in `sup_rec_E` sat at the solver's noise floor and the PF
correctness test is RELATIVE. The pre-registration checked all five rows for an O(1) anchor **before
the first edit**: `AU_PI_M`/`AU_PIBAR` are O(1) for the price pair, and the tilts read raw
investment and export LEVELS, O(10–100). **P6 predicted no new `pf_phase2` finding and there was
none** — the probe returned its baseline token `PF PHASE-2 PROBE: FAIL`, untruncated.

## §4 ⛔⛔ A CONTROL I PROPOSED AND MY OWN MEASUREMENT KILLED — BEFORE IT WAS WRITTEN DOWN

I expected the three tilts to **sum identically to zero**: each adds `w_z*o_div_z*(dln_z−g_z)` and
subtracts `s_div_div*X`, and `Σ s_div_* = 1` **exactly**, so they telescope *if*
`Σ_div o_div_z == m_z` for every leg. Measured:

| leg | `Σ_div o_div_z` | the `m_z` | \|diff\| | |
|---|---|---|---|---|
| `ib` | 0.625309159306 | `m_ib` 0.625309159306 | **0.000e+00** | HOLDS |
| `g` | 0.310886456482 | `m_g` 0.310886456482 | **5.551e-17** | HOLDS |
| `c` | 0.487916651318 | `m_cnr` 0.583593099397 | **9.568e-02** | FAILS |
| `x` | 0.390780321869 | `m_xoth` 0.645614813588 | **2.548e-01** | FAILS |

⇒ **they do not sum to zero**, and the failures are structural: `dln_Q_nm_dem` carries the
dwelling-rent term on consumption and the resource/agriculture terms on exports, which the tilts do
not. **Rule 20 is why this was run before it was written into a pre-registration**, and it is the
second control this programme has killed by measuring it first. CONTROLS E-C1/E-C1b now assert
**both directions**, so if production ever completes the partition the control fires.

## §5 ⭐⭐⭐ CHECK H CAUGHT A REAL DEFECT IN TWO SECONDS — AND THE FIX BEAT A PIN

All three tilt histories disagreed with their compiled equations at **rel 2.5 – 4.6 %**
(`AU_TILT_SVC` 2.954e-03, `AU_TILT_CST` 7.271e-04, `AU_TILT_GDS` 3.092e-04), reported `UNPINNED`.

The diagnosis was done by measurement, not inspection. Recovering the *implied* forcing
`f_impl(t) = x(t) − ρ·x(t−1)` and regressing the discrepancy on every leg gave **correlations of
±0.02 to ±0.10 against all eight** — no missing term. Profiling across time then gave the answer:
**the breach was at exactly one index each, the first evaluable date, and machine-zero after.**

Cause: the recursion seeded `x(1:i0) = 0` and ran from `i0+1`, which **imposes** `x(i0) = 0` — a
value the equation should have produced. That is the HEAD class, and three existing rows
(`AU_S_H_GAP`, `AU_YH_INC_AGG`, `AU_YH_DIS_REP`) are **pinned** for exactly it.

⭐ **Fixed rather than pinned.** Seeding one index earlier lets the recursion produce `x(i0)` itself,
so the equation holds at every evaluable date. Check H is clean at **140 evaluated with no new pin
row** — P4 exactly. *A pin would have recorded the artefact; the fix removes it.*

⚠ **And one measured cost, kept deliberately.** The first evaluable index is 3, not 2, because
`au_theta_dem` is 0 and `AU_YHAT_NM_DEM` is NaN at t=1 — **`0*NaN` is `NaN`**, so the zero-weighted
leg of the two-leg bracket costs one observation at the head. Kept: E-C4's two-leg form is the
point, and one quarter of 133 is the right price for an equation that stays correct if `theta_dem`
ever moves.

## §6 TWO EXACT SIMPLIFICATIONS, BOTH MEASURED

1. **`phi_mcapex_dom == m_ib` to every digit (difference 0.000e+00)**, so
   `(o_div_ib/m_ib)*phi_mcapex_dom == o_div_ib` and `dln_ib_m` drops out of production's own
   equation — the **third** exact mining-capex cancellation in this programme. Both legs written
   anyway, on the `AU_Q_NM_DEM_L` / `AU_Q_NMK_DEM_L` precedent.
2. **The tilt's demand bracket IS the twin's own accumulator.** Production subtracts
   `s_div*(dln_Q_nm_dem − w_qn_nm*g_qnm + theta_dem*yhat_nm_dem(-1))`, and :3186 makes
   `dln_Q_nm_dem = X − theta_dem*yhat_nm_dem(-1) + w_qn_nm*g_qnm`, so the bracket **is** the demand
   block `X`. `AU_Q_NM_DEM_L` carries `X/100 − au_theta_dem*AU_YHAT_NM_DEM(-1)` and no `g_qnm` term
   at all. ⛔ Written as **two legs, not collapsed**: collapsing is correct today (`theta_dem = 0`)
   and silently wrong the day it moves. **CONTROL E-C4 asserts the form structurally.**

## §7 RESULTS — EVERY PREDICTION HELD

| | predicted | measured |
|---|---|---|
| **P1** | 0 of 136 legs change verdict, sign, peak or value | **HELD.** 23 rows differ in the 11th–12th significant figure; worst **2.051e-11**; **zero** verdict, sign, peak-quarter or attribution changes |
| **P2** | `orig_endo` 252, `exo` 109 unchanged, `param` 684 | **EXACT, all three.** ⭑ The parameter count was *checked* — all 16 new names tested against the 668 compiled twin parameters, all 16 reused names confirmed present — which is the check §1.-216(13) and §1.-212(7) both failed to apply |
| | `aux` NOT predicted | 64 → **65**: `diff(AU_Q_NM_DEM_L)` creates one auxiliary shared by all three tilts. **First step in this series to move `aux`**, and the reason never to predict it |
| **P3** | COVERAGE 116 → 121, UNADJ 144 → 139 | **EXACT** |
| **P4** | Check H evaluated 135 → 140, no new H1 row | **HELD, after the §5 fix** |
| **P5** | ratchets at pin | **HELD.** `TOTALGAP` **99**, `INSIDE` **12**, DEFECT 34, UNPORTED 65, Z 37 — none re-pinned (G7) |
| **P6** | no new `pf_phase2` finding | **HELD** — baseline token, untruncated |

`endo 311 → 317 (aux 64 → 65) | exo 109 | param 668 → 684`, `mod_sha1 2e25c50f933a → 96411c2ead07`.
`S02_overview.tex` corrected in the same commit — **twelfth** consecutive current step.
Guards `B/C/D/F/H/L/R/S/T/V/Y` PASS, `X` 2 OPEN by design, `U`/`W` FAIL, `Z` FAIL at 37.

## §8 ✅ SEALED

`NBT4` and `NBT5` token blocks **identical apart from the tag**; **0 of 136 legs differ** between
them. Trap 33 verified: `NBT5.done` 20:39 against its own pilot log 20:22, `equivalence_legs.csv`
rewritten 20:39 against a 20:20 launch, abort counters **1 and 1** in the same file (`_pf.log`) and
on the same line (`PF BATTERY: ABORTED`, the standing regression).

⭐ `NBT4` differs from the previous seal `NBT3` in **exactly one line, the counts line** — rule 10's
ideal, for the second consecutive step:

```
- endo 311 (aux 64) | exo 109 | param 668 | mod_sha1 2e25c50f933a
+ endo 317 (aux 65) | exo 109 | param 684 | mod_sha1 96411c2ead07
```

## §9 WHAT I AM NOT CLAIMING

- ⛔ **NOT** that `AU_P_M_L` pays item C's ECM debt. It supplies ONE of `p_IB_star_level`'s two
  inputs; the other is `pQ_level_nm`, still the missing VA deflator. **`pi_ib` stays PARTIAL** and
  `def_p_IB_star_level` stays UNADJUDICATED.
- ⛔ **NOT** that the tilts reproduce `dln_Q_nm_dem`'s consumption and export legs. §4 measures
  exactly what they omit, and that is production's specification, not the twin's shortfall.
- ⛔ **NOT** that `AU_P_STAR_L` will ever be read. Its only production reader `ln_P` (:2616) needs
  `pQ_level`, adjudicated SUBST.
