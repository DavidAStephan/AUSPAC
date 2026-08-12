<!-- model-sha1: 4283f34bab5608e47f2c6ddb3c3be69e3265e2be | repo-head: 8bbce690 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-11 -->

# Design spec — FX block re-derivation on a reference template

**Status: §5(1) and §5(2) EXECUTED 2026-08-11. `au_pac.mod` is at HEAD. Harness:
`dynare/diagnostics/fx_joint_sweep.m`. Results: `sweep_HEAD.txt`, `sweep_R1.txt`.**

> ## ⚠⚠ RESULT — THE BIND IS UPSTREAM. §1.-36 IS THE BINDING CONSTRAINT ON THIS WHOLE BLOCK.
>
> **§5(1) settled, rigorously.** ECB-BASE states `α = 1/(1−θ_k)`, and `α ≥ 1` for any
> `θ_k ∈ [0,1)`. So β3 = −0.042 **cannot** be α in the same units — the `/100` bridge is required.
> **Rates are in percent, α = 4.2, target level elasticity = 4.2% per 100bp.** No figure-reading.
> Corollary that reverses an earlier claim in `FX_REFERENCE_COMPARISON.md`: **ECB-BASE's α IS an
> accumulation of exactly AUSPAC's `1/(1−rho_s)` form** — solved forward instead of written
> recursively. AUSPAC's accumulation is reference-sanctioned; the gap is a magnitude (2.22% vs 4.2%),
> not a form.
>
> **§5(2) built and run — and it closes the question the spec was written to open.** Joint sweep over
> `alpha_s_rlong × alpha_s_uip`, at HEAD and with R1, verification row reproducing `check_bk_var`
> exactly:
>
> - **R1 decouples the wedge from rlong strength completely** — wedge = −0.0000 at *every* candidate,
>   where at HEAD it scales linearly (0.0854 → 0.1342 → 0.1880 → 0.2909). A fourth independent
>   confirmation of the §1.-35 attribution.
> - **But NO candidate satisfies both remaining targets.** Hitting ECB-BASE's 4.2%/100bp needs
>   `alpha_s_rlong = 0.0567`, and the phase ratio then runs **1.36–1.52** — far outside the
>   forward-regime range [0.1423, 0.6232]. The best phase anywhere in the R1 grid is **0.7156**
>   (`a_rl` 0.02, `a_uip` 0.05), still outside. There is also a **stability boundary between
>   `a_rl` = 0.0567 and 0.08** (`max|eig|` breaks).
> - **Direction is clean and interpretable:** raising `alpha_s_uip` *improves* phase (0.9295 → 0.8312
>   → 0.7156); raising `alpha_s_rlong` *worsens* it (0.93 → 1.05 → 1.18 → 1.52). The PV channel is
>   the well-behaved one; the 10y channel is the hump generator. Consistent with V2a.
>
> **WHY THE BIND EXISTS — and this is the load-bearing sentence.** In REGIME=0 the level elasticity
> comes **entirely from `alpha_s_rlong`**, because `pv_i_uip` terminates at **exactly zero** under a
> permanent shock (§1.-36: the belief companion anchors permanent rate expectations to `ibar` and is
> blind to any permanent policy-rate deviation from it — measured, `pv_i` end 0.000000 vs `i_au` end
> +0.043909). So the PV channel contributes **nothing** to a permanent rate differential, all the
> level elasticity is forced onto the 10y leg, and that leg is the one that generates the hump.
>
> **CONSEQUENCE FOR THIS SPEC: neither Template A nor Template B resolves it.** Both re-arrange the
> FX equation; neither restores the companion's ability to carry a permanent policy-rate level.
> Template A is actively *worse* — its PV driver would inherit the blindness. **The FX block is not
> the place to fix this.** §1.-36 must be resolved first, or the 4.2% level-elasticity target must be
> abandoned as unreachable in REGIME=0 and the block calibrated to the phase criterion alone.
>
> The rest of this spec remains valid as the FX-side design once that upstream decision is made.

> ## ⚠⚠ PASS 2 — THE "OTHER OPTION" WAS EXECUTED AND YIELDS NO VIABLE CANDIDATE
>
> **The conditional was resolved AGAINST resolving §1.-36**, on the references: FR-BDF's `PV_nd`
> converges *only* because the policy rate mean-reverts to neutral (eq. 96), and its permanent-level
> channel runs through the **neutral rate `ī`** (Table 3.7.19: `i−ī` loads 1.97, `ī−ī_LR` loads
> **31.3**) — which AUSPAC's `pv_i` already replicates via `1.000·ibar(-1)`. AUSPAC's anomaly is that
> `i_au` settles **+0.0439 %/q above `ibar`** permanently, because the Taylor rule answers a permanent
> `u_gap`. Neither reference has permanent gaps. Teaching the companion to carry a permanent
> *gap-driven* rate deviation models something **neither reference has** and breaks the PV's own
> convergence property. **Less aligned, not more.** ⇒ the 4.2% target is abandoned and the block is
> calibrated to the phase criterion alone.
>
> **Executed — and it fails.** Sweeping `alpha_s_rlong` DOWN and `alpha_s_uip` UP under R1 produced 13
> REGIME=0-feasible candidates. Two were shortlisted and re-measured across all three regimes:
>
> | candidate | REGIME=0 | HYBRID | full-MCE | forward range | inside? |
> |---|---|---|---|---|---|
> | HEAD | **0.4493** | 0.6232 | 0.1423 | [0.142, 0.623] | **YES** |
> | R1 alone | 0.9295 | 0.7967 | 0.2141 | [0.214, 0.797] | no |
> | C1 `a_rl` 0.010 / `a_uip` 0.050 | 0.5816 | 0.5031 | 0.0301 | [0.030, 0.503] | **no** |
> | C2 `a_rl` 0.020 / `a_uip` 0.080 | 0.6170 | 0.4749 | 0.0357 | [0.036, 0.475] | **no** |
>
> **⚠ THE REGIME=0-ONLY SWEEP WAS MISLEADING AND ITS CRITERION WAS WRONG AS APPLIED.** It scored
> candidates against the forward range measured **at HEAD**. But `alpha_s_uip` and `alpha_s_rlong` sit
> in **both** branches, so the range **moves with the candidate** — and it moves DOWN faster than
> REGIME=0 descends into it. Both shortlisted candidates read "inside" on the fast sweep and are
> outside when measured honestly.
>
> **WHY, structurally:** the residual gap between REGIME=0 and the forward regimes **is the `rho_s`
> accumulation**, which exists only in the `PVMODE_iuip==0` branch. **Shared coefficients cannot close
> a branch-asymmetric gap.** No `(alpha_s_rlong, alpha_s_uip)` pair will.
>
> **RESULT: HEAD remains the only configuration satisfying the phase criterion** — now tested across
> five alignment variants (V1, V2a, V2b, R1) and two recalibrated candidates. **R1's sign fix cannot
> be absorbed by recalibrating the FX block.** The choice is unchanged and is a judgement call, not a
> calibration problem: keep HEAD with a documented sign defect, or accept a phase-ratio degradation.
>
> **Any future attempt must vary something branch-asymmetric** — `rho_s` itself (⚠ companion-shared,
> `check_belief_sync`-guarded at `au_pac.mod:1189` ⇒ belief regen), or the branch structure. Both are
> outside a calibration sweep. **Do not re-run this sweep expecting a different answer.**

> ## PASS 3 — STRUCTURAL STRIP-BACK ("simplify toward ECB-BASE"). Real knowledge, no viable config.
>
> Eight structural variants, at HEAD and under R1 (`sweep_structural_HEAD.txt`,
> `sweep_structural_R1.txt`). ⚠ REGIME=0 only — the moving-range caveat from pass 2 applies to every
> row, so these are shortlist entries, not results.
>
> | variant | trough | phase | comm | wedge |
> |---|---|---|---|---|
> | HEAD | −0.6286 | 0.4493 | −1.525 | +0.0854 |
> | drop `beta_s_tot` | **−0.6286** | **0.4493** | −0.776 | +0.0854 |
> | drop `beta_s_tot` + `alpha_s_pi` | −0.4734 | **0.2551** | −0.603 | +0.0854 |
> | ECB-BASE strip (`rlong` only) | −0.3126 | 0.0723 | −0.006 | +0.1149 |
> | FR-BDF strip (`uip`+`pi` only) | −0.2960 | 0.4479 | −0.064 | **−0.0000** |
> | *under R1:* drop `beta_s_tot` | −0.6178 | 0.9295 | −1.093 | −0.0000 |
> | *under R1:* + drop `alpha_s_pi` | −0.4635 | 0.8553 | −0.875 | −0.0000 |
> | *under R1:* `uip`+`rlong` only | −0.4800 | 0.6578 | −0.065 | −0.0000 |
>
> **Four findings, three of them new:**
>
> 1. **`beta_s_tot` is FREE on monetary grounds** — dropping it leaves trough and phase
>    **bit-identical** (−0.6286 / 0.4493). `pcom` is exogenous to AU monetary policy, so the leg
>    contributes nothing to `eps_i`. Its only cost is the commodity peak (−1.525 → −0.776).
> 2. **⚠⚠ HALF THE COMMODITY→AUD RESPONSE RUNS THROUGH THE FEER LEG, NOT THE COMMODITY LEG.** With
>    both removed, `comm` collapses to **−0.006**. So the transmission is ~50/50 between the direct
>    `beta_s_tot` leg and commodity → trade balance → NIIP → FEER → `s_gap`. Nobody had decomposed
>    this, and it means the commodity→FX story is substantially a *stock* story.
> 3. **`alpha_s_pi` is a second phase offender** — dropping it moves phase 0.4493 → 0.2551 at HEAD.
> 4. **A literal ECB-BASE strip is the WRONG target for AUSPAC.** It keeps the phase offender
>    (`alpha_s_rlong`), deletes the helper (`alpha_s_uip`), undershoots to 0.0723 (below full-MCE's
>    0.1423) and destroys the commodity channel.
>
> **VERDICT: strip-back does not rescue R1.** Under R1, every configuration that keeps a live
> commodity channel has phase ≥ 0.6578 — above the range. The only rows reaching acceptable phase
> (FR-BDF strip, 0.4479) do so by setting `alpha_s_rlong = 0`, which zeroes **both** the level
> elasticity **and** the commodity channel (−0.064 vs −1.525, **96% gone**). **They buy the phase
> criterion by deleting the economics that makes this an Australian model.** Not adoptable.
>
> **The one independently adoptable finding is (1)**, and it is a genuine trade, not a free win:
> `beta_s_tot` costs nothing monetary and would remove a calibrated leg with **no counterpart in
> either reference** — but it halves a published commodity→RER headline, and M6 closed the leg
> deliberately on a total-response sweep. **Recorded as an option, not a recommendation.**

**Original spec follows. `au_pac.mod` is at HEAD; nothing in it is implemented.**

Written because four one-leg patches (M6, M7 FIX-A, R1, and the V1/V2 alignments) have now each hit
the same wall, and the diagnosis is complete enough to say why: the defect is the **assembly** of the
`s_gap` equation, not any single leg. Evidence for every claim below is in `FINDINGS.md` and
`FX_REFERENCE_COMPARISON.md` in this folder.

---

## 1. The problem, stated once

`s_gap` carries **five calibrated legs** where FR-BDF and ECB-BASE each carry **one theory-restricted
object**, and it reads the interest rate **twice** (`alpha_s_uip·pv_i_uip` *and* `alpha_s_rlong·`
real-10y differential) where no reference reads it more than once. Nothing in the block is imposed:
FR-BDF imposes unity on its PV differential; ECB-BASE imposes `β1=1, β2=−1, β4=−β3` and estimates
one coefficient (β3 = −0.042, se 0.008). AUSPAC calibrates 0.0185 / 0.01 / 0.0003 / 0.02 / 0.002.

Consequences now measured, not asserted:

1. **The monetary FX phase balance is not derived from anything.** It is where five free coefficients
   land. `FX_PHASE_PIN` has been re-pinned three times in three weeks (0.9695 → 0.9993 → 0.4493).
2. **The passing phase balance depends on a wrong-signed channel.** `cp_gap`, a sovereign credit
   premium, sits inside the UIP reader; removing it (R1) is correct by every reference's standard and
   pushes the ratio 0.4493 → 0.9295. `alpha_s_rlong` net of `cp_gap` is itself the largest hump
   generator (V2a, dropping the whole leg, beats R1 at 0.7083).
3. **`rho_s` is load-bearing in a way the references' persistence is not.** AUSPAC's legs are
   per-period flows, so the `1/(1−rho_s) = 4.44×` accumulation is the *only* thing converting them
   into a level elasticity. Both the whole-branch `(1−rho_s)` fix and V1 quasi-differencing delete it
   without restoring it in the drivers, and both break transmission (V1: trough −0.6178 → −0.1765).

## 2. Two admissible templates — pick ONE, do not blend

**Template A — FR-BDF** (wp736 eq.105, update eq.94).
```
(1 - rho L) q = (1-rho) phi + (1 - rho L) * [ PV_nd(i - i*) - PV_nd(pi - pi*) ] + eps
```
- Drivers are **non-discounted PVs**: the accumulation lives *inside the driver*.
- Equation is quasi-differenced so it does not accumulate twice.
- Coefficient on the PV bundle is **exactly 1, imposed**.
- **Requires**: a PV state for the inflation differential (AUSPAC has none — `alpha_s_pi` reads a
  current gap), and `pv_i_uip` re-expressed as a non-discounted PV (it is currently a *discounted
  average*, `beta_uip = 0.92` prefactor). Both are new states in the REGIME=0 companion ⇒ **belief
  regen**, with all three standing riders (§2 of the register: `kappa_pi_belief` Phase-2, `sigma_q`
  re-derivation, `kappa_w` re-pin).

**Template B — ECB-BASE** (WP2315 eq.37–38).
```
q = q_bar + alpha * (r_f - r)        alpha = 1/(1 - theta_k)
```
- **No accumulation anywhere.** Contemporaneous real-rate differential; persistence lives in the
  trend `q̄`, which AUSPAC already has as `s_bar`.
- Restrictions imposed: price homogeneity and symmetry; **one** coefficient estimated.
- **Requires**: deleting either `pv_i_uip` or `alpha_s_rlong` (V2b measured the former —
  ratio 1.196, FX reverses sign, so **the survivor must be the PV leg, not the 10y leg**, contrary to
  ECB-BASE's own choice); moving `rho_s`'s job into `s_bar`; re-deriving `theta_rer_com` jointly.
- **Cheaper** — no new states, no belief regen. **But** it removes the device that currently
  generates AUSPAC's level elasticity, so §1(3) says it cannot be done without re-calibration.

**Recommendation: Template B first**, as a measurement, precisely because it needs no belief regen
and therefore costs one session rather than three. If its joint re-calibration cannot hit both
targets in §3, Template A is the fallback and the belief-regen cost is then justified.

## 3. The calibration must be JOINT, against two targets

Every past attempt moved one coefficient and read one number. The block has five coefficients and at
least two properties that must hold simultaneously:

| target | current | source of truth |
|---|---|---|
| **level elasticity** — permanent 100bp real-rate differential → RER | ~2.2% (with the 4.44×) | ECB-BASE β3 ⇒ ~4.2%/100bp **[inferred, unit-sensitive — resolve the units before using]** |
| **monetary phase balance** `\|hump\|/\|trough\|` | 0.4493 (REGIME=0) | **no empirical comparator exists** — deep dive §1; internal consistency vs HYBRID 0.6232 / full-MCE 0.1423 |
| commodity→RER peak | −1.525% | §5.33/§5.36 — comparators withdrawn; internal consistency only |
| permanent-ToT `s_gap` wedge | +0.0868% | must be **0** — it is a gap |

⚠ **The phase balance has no external target and must not be treated as if it does.** The honest
criterion is the one FIX-A used: REGIME=0 should sit *inside* the forward-regime range, not above it.

## 4. Non-negotiables carried in

- **R1's finding survives any template**: a sovereign credit premium must not sit in the UIP reader.
  No reference has one there. Whichever template is chosen, the rate object it reads must be net of
  `cp_gap`. (ECB-BASE deliberately *does* keep the **term** premium in — so `tp` stays.)
- **Do not re-propose**: whole-branch `(1−rho_s)`; V1 quasi-differencing of flow drivers; V2b
  dropping `pv_i_uip`; another empirical comparator (§5.33, §5.36, deep dive §1). All refuted, all
  recorded in register §1.-35.
- **`beta_s_tot`** is closed by M6 on a **total-response** sweep. Any template that changes the
  accumulation changes that total ⇒ `beta_s_tot` must be re-derived to preserve M6's total, which
  honours the ruling rather than re-opening it.
- **§1.-36** — the belief companion is blind to permanent policy-rate levels — is upstream of this
  block and is **not** fixed by it. Under Template A it becomes load-bearing (the PV driver would
  inherit the blindness), which is a further argument for Template B.

## 5. Sequencing

1. Resolve the ECB-BASE β3 unit question (percent vs decimal) — it is the only external number in
   §3 and everything scales off it. One careful read of WP2315 Table D.11 and the estimation text.
2. Build a **joint** sweep harness: coefficients → (level elasticity, phase ratio, commodity peak,
   ToT wedge) across all three regimes. Extend `m7_sgap_wedge.m`; it already reports three of the
   four and its identity residual guards the transcription.
3. Template B candidate; measure; only then decide on Template A.
4. Full §3 battery, `repin_irf`, paper, Tier-3 after commit. **Expect to re-pin `FX_PHASE_PIN`** —
   and this is the context in which that re-pin is legitimate, because it will be the output of a
   derivation rather than an accommodation of a one-leg patch.

## 6. Why this is not being done now

Two of my predictions about this block were wrong within one session (the −0.026% residual; "impact
is preserved under quasi-differencing"). Both were caught by measurement — the identity residual and
the gate respectively — but they establish that this block's behaviour is not reliably predictable
from its algebra. A joint re-calibration on that footing needs the sweep harness in §5(2) built
*first*, not reasoning. That is the correct next session, and it is now fully specified.
