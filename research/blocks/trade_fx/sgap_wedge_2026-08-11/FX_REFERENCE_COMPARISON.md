<!-- model-sha1: (working tree, R1 candidate) | repo-head: 8bbce690 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-11 -->

# AUSPAC's exchange rate vs FR-BDF, FR-BDF update, ECB-BASE, ECB-(RE)BASE

Read in the papers, not in summary: `references/wp736.pdf` §4.8.4 (eq. 101–105),
`references/FR-BDF-update.pdf` §3.7.5 (eq. 90–100, Tables 3.7.18–19),
`references/ecb-base.pdf` §3.1 "Exchange Rate and Price/Interest Parity" (eq. 34–38, Table D.11),
`references/ecb-re-base.pdf` §2.1.3 (eq. 10).

---

## 1. What each model does

| | object | driver | coefficient | persistence |
|---|---|---|---|---|
| **FR-BDF** (wp736 eq.105) | real ER **level** `q = ξ + p − p*` | `PV_nd(i−i*) − PV_nd(π−π*)`, non-discounted PV of **short** rates from E-SAT | **exactly 1, IMPOSED** by the forward solution | **AR(1) in the RESIDUAL**, ρ = 0.95 / 0.96 |
| **FR-BDF update** (eq.94) | same | same; expectations re-dated `t\|t` (was `t\|t−1`) | same | same |
| **ECB-BASE** (eq.38) | `q = q̄ + α(r^f − r)`, Baxter (1994) | ex-ante **real 10-year** differential | β1=1, β2=−1, β4=−β3 **IMPOSED**; β3 = **−0.042** (se 0.008) estimated | **AR in the RESIDUAL**, inside `q̄` |
| **ECB-(RE)BASE** (eq.10) | nominal effective ER | `i_t = i^F_t + E_t(s_{t+1}−s_t)`, **short** rates, MCE | unity, structural | none (pure jumper) |
| **AUSPAC** (`au_pac.mod` `[name='s_gap']`) | `s_bar + s_gap` | **five legs**: `pv_i_uip`, `(π_au−π_us)` gap, `pcom_gap`, real **10y** differential, NIIP/FEER gap | 0.0185, 0.01, 0.0003, 0.02, 0.002 — **all CALIBRATED, none imposed** | **`rho_s = 0.775` on `s_gap(-1)`** |

## 2. Where AUSPAC matches

- **Trend/gap split is ECB-BASE's own architecture.** `q = q̄ + gap` ≡ `s_bar + s_gap`. This is also
  why §1.-35 is a real seam: a permanent ToT appreciation belongs in `s_bar`, and ECB-BASE agrees.
- **Symmetry** — one coefficient on a *differential* — matches ECB-BASE's imposed `β4 = −β3`.
- **Running UIP off an expectations object** rather than the current policy rate is FR-BDF's design.

## 3. Where AUSPAC differs

### 3.1 Where the accumulation lives — and this is NOT simply "where the AR sits"

My first reading was that FR-BDF merely places the AR in the residual, so quasi-differencing
AUSPAC's drivers would align it. **That reading is wrong and the measurement refuted it (§4, V1).**

FR-BDF's driver is a **non-discounted PV**: for an AR(ρ) rate gap, `PV_nd(i) = ρ/(1−ρ)·(i−ī)`. The
accumulation is **already inside the driver**. The `(1−ρL)` quasi-differencing then stops the
*equation* from accumulating a second time. ECB-BASE takes the other route: no accumulation
anywhere — a contemporaneous real-10y term with an estimated coefficient, persistence parked in the
trend `q̄`.

AUSPAC's legs are mostly **per-period flows** (`pcom_gap`, the inflation gaps, the real-rate
differential, the NIIP gap); only `pv_i_uip` is a PV. So `rho_s` is doing the job FR-BDF's PV
construction does — it is the **only** thing converting flow drivers into a level elasticity.

> ### ⚠⚠ CORRECTION 2026-08-11 (same day) — "ECB-BASE has no accumulation" WAS WRONG
>
> An earlier version of this section said ECB-BASE has "no accumulation anywhere". **That is false,
> and settling the β3 unit question is what exposed it.** ECB-BASE eq. (37) is
> `q = q̄ + α(r^f − r)` with **`α = 1/(1 − θ_k)` stated explicitly in the text**, where `θ_k` is the
> RER *gap's own* decay (eq. 36). That is **exactly AUSPAC's `1/(1−rho_s)` accumulation** — ECB-BASE
> solves it forward into a level coefficient, AUSPAC writes it recursively as a lagged dependent
> variable. **Same object, two notations.**
>
> **AUSPAC's `rho_s` accumulation is therefore reference-sanctioned, not unorthodox.** The critique
> in §3.2–3.4 (five legs vs one restricted object; the rate read twice; nothing imposed) stands
> unchanged. The critique that the *accumulation form* is a departure does not, and is withdrawn.
>
> This also settles the units **rigorously**: `α = 1/(1−θ_k) ≥ 1` for any `θ_k ∈ [0,1)`, so
> β3 = −0.042 **cannot** be α in the same units — the `/100` bridge is required. **Rates are in
> percent; α = 4.2; the level elasticity is 4.2% per 100bp.** No figure-reading or plausibility
> judgement needed.

| | accumulation | how it is expressed |
|---|---|---|
| FR-BDF | inside the **driver** (non-discounted PV) | quasi-differenced equation, unit coefficient |
| ECB-BASE | **`α = 1/(1−θ_k)`** — the gap's own persistence | solved forward into a **level** coefficient, estimated |
| AUSPAC | **`1/(1−rho_s)`** — the gap's own persistence | written **recursively** as `rho_s·s_gap(-1)` |

**The real gap is now a magnitude, not a form.** ECB-BASE's α = 4.2 per 100bp; AUSPAC's rlong leg
delivers `alpha_s_rlong·0.25/(1−rho_s)` = `0.02×0.25/0.225` = **2.22% per 100bp**, i.e. **~53% of
ECB-BASE's**. And ECB-BASE's implied gap persistence is in AUSPAC's neighbourhood under the k=1
reading (`θ = 0.762` vs `rho_s = 0.775`); under the theoretically-correct k=40 reading (the rate is
the 10-year, and Baxter matches the gap horizon to the rate horizon) it implies a quarterly RER-gap
root of 0.993. **Which reading ECB-BASE intends is unresolved and matters for calibration, not for
the units conclusion above.**

**Consequence for the M7/branch-gain debate:** the register's rejection of the whole-branch
`(1−rho_s)` correction was **right**, and for a better reason than it recorded — that fix, and the
quasi-differenced variant V1, both remove the system's only accumulation without restoring it inside
the drivers. Not a conflation. The register's ruling stands and should not be re-opened on this
argument.

### 3.2 AUSPAC reads the interest rate twice

FR-BDF reads the PV of short rates. ECB-BASE reads the real 10-year. RE-BASE reads the short rate.
**AUSPAC reads both** a PV leg (`alpha_s_uip·pv_i_uip`) and a 10-year leg (`alpha_s_rlong`), plus a
third leg (`alpha_s_pi`) standing in for FR-BDF's `PV(π−π*)`. Theory has **one** object here;
AUSPAC has three independently-calibrated legs. Measured in §4 (V2a/V2b) — the double-count is real
and both legs carry material weight.

### 3.3 Coefficient discipline

FR-BDF imposes unity. ECB-BASE imposes three restrictions and estimates one coefficient. **AUSPAC
imposes nothing and calibrates five.** Against CLAUDE.md's own policy — *impose theory targets,
estimate speeds, calibrate only where unidentified* — the FX block is the least conformant in the
model. **[inferred, unit-sensitive]** ECB-BASE's β3 = −0.042 reads as ~4.2% appreciation per 100bp
on the real 10-year; AUSPAC's `alpha_s_rlong` = 0.02 on a %/q rate gives ~0.5% impact and ~2.2%
after the 4.44× accumulation — same order in the long run, ~8× smaller on impact.

### 3.4 Two legs with no counterpart

`beta_s_tot` (commodity→FX) and `alpha_s_nfa` (NIIP/FEER stabiliser). Neither FR-BDF nor ECB-BASE
has an NFA term in its exchange-rate equation — ECB-BASE runs the causation the other way (FX →
foreign assets), and its only NFA coefficient sits in *household net interest income* (β2 = 0.065,
se 0.058, insignificant), a different object from `chi_nfa_i`. Both AUSPAC legs are defensible
AU-specific additions for a commodity exporter, but they are additions to the family, not
replications of it.

## 4. Variants measured (REGIME=0, `check_bk_var`, all on the R1 base)

| variant | monetary trough | hump | **phase ratio** | commodity peak | ToT wedge | gate |
|---|---|---|---|---|---|---|
| **HEAD** (FIX-A, no R1) | −0.6286 @Q7 | +0.2825 @Q19 | **0.4493** | −1.525 | +0.0868 | **PASS** |
| **R1** (drop `cp_gap` from the reader) | −0.6178 @Q7 | +0.5743 @Q20 | 0.9295 | −1.699 | **−0.0000** | FAIL |
| **V1** = R1 + quasi-difference all drivers | **−0.1765** @Q3 | +0.1743 @Q16 | 0.9874 | −0.975 | −0.0000 | FAIL |
| **V2a** = R1, drop `alpha_s_rlong` (FR-BDF-pure) | −0.2876 @Q5 | +0.2037 @Q19 | **0.7083** | −1.609 | −0.0000 | FAIL |
| **V2b** = R1, drop `alpha_s_uip` (ECB-BASE-pure) | −0.4027 @Q8 | +0.4815 @Q20 | **1.1956** | −1.685 | −0.0000 | FAIL |

Five findings:

1. **Every variant closes §1.-35** (wedge −0.0000%). All contain R1; R1 is what closes it, confirmed
   four independent ways.
2. **HEAD is the ONLY configuration that passes `fxphase`.** Every move toward the references makes
   the monetary FX phase balance worse. This is the uncomfortable result and it must not be buried.
3. **V1 collapses monetary transmission** — trough −0.6178 → **−0.1765**, a 3.5× loss. Quasi-differencing
   a *persistent* driver by a root near its own nearly cancels it: `X_t − rho_s·X_{t−1}` is small at
   every horizon past impact, and the trough is at Q3–Q7, not Q1. The "impact is preserved" argument
   holds only at t = 1 and is therefore useless here. **V1 is refuted.**
4. **V2b (ECB-BASE-pure) is the worst: ratio 1.196** — the hump now EXCEEDS the trough, i.e. the
   medium-run FX response reverses sign, the boundary the BoP session flagged. Dropping the PV leg
   is clearly wrong for AUSPAC.
5. **V2a (FR-BDF-pure) is the best of the alignments on phase (0.708) and keeps the commodity peak
   near HEAD (−1.609 vs −1.525)** — but at 2.2× weaker monetary FX transmission (−0.2876 vs
   −0.6286). Note its trough sits just below HYBRID's −0.3183, i.e. inside the forward-regime range.

**What (2) and (5) jointly say:** AUSPAC's passing phase balance currently depends on `cp_gap` — a
wrong-signed channel by every reference's standard — doing stabilising work inside the UIP reader,
*and* the `alpha_s_rlong` leg net of `cp_gap` is itself the largest hump generator (dropping the
whole leg, V2a, beats R1 on phase). The FX block's headline property is an emergent artefact of five
free coefficients, not something any of them targets.

## 5. Recommendation

**Do not adopt V1, V2a or V2b.** V1 is refuted; V2a and V2b delete live channels and both fail.

**R1 remains the only candidate with a clean argument** (all four references keep credit premia out
of the UIP reader; ECB-BASE deliberately keeps the *term* premium in, which R1 also does), and it is
the only change that closes §1.-35.

**The real conclusion is larger than R1.** AUSPAC's `s_gap` carries five calibrated legs where the
references carry one theory-restricted object, and its phase balance is not derived from anything —
it is where five free coefficients happen to land. A principled fix is a **block re-derivation on a
reference template** — either FR-BDF (PV drivers + quasi-differencing) or ECB-BASE (contemporaneous
real-rate, persistence in the trend), with the coefficients **re-calibrated jointly** against both
the level elasticity and the phase balance. That is a session of its own, and it is the honest answer
to "why don't we look like them": we look different because the block was assembled leg by leg
against gates, rather than derived from a parity condition and restricted.
