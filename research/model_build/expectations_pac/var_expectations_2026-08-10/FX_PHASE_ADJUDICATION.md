# The `kappa_pi_belief` ceiling is a gate artefact, and the FEER leg owns it

<!-- model-sha1: 5f5c451ade5bce70d9a1ee0f28665b0302b5a9e7 | repo-head: 017cf43 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 -->
<!-- written: 2026-08-11 | HEAD at writing: 017cf43f | tree: DIRTY (the uncommitted ruling-1/3 package, plus this session) -->

Answers the investigation brief at `NEXT_SESSION_BRIEF.md` in this folder. That brief asked why
AUSPAC "cannot hold a data-consistent Phillips slope and a correctly-signed monetary FX response at
the same time", and suggested the interesting possibility was that both are symptoms of something
structural in the belief companion.

**It is not the companion. The two are not in conflict at all, and the appearance that they are is
produced by the `fx_ok` gate leg measuring something other than what it says.** The residual
constraint, once the gate is measuring the right thing, belongs to a leg the register already has
open: M7's NFA/FEER channel.

---

## 1. The measurement that reframes it

`fx_ok` asserts `s_gap` **peak** < 0 on a 100bp tightening, where "peak" is `max|s_gap|` over the
200-quarter IRF. The response is **two-phase in all three expectation regimes** — an appreciation
trough, then a depreciation hump — so that statistic reports **which phase is larger**, not the sign
of the monetary FX response.

`dynare/diagnostics/fx_sign_phases.m` → `fx_sign_phases_report.txt`:

| regime | impact | trough | @Q | hump | @Q | ratio hump/trough |
|---|---|---|---|---|---|---|
| REGIME=1 full-MCE | −0.3237 | −0.6864 | 4 | +0.0942 | 15 | **0.137** |
| REGIME=2 HYBRID | −0.2338 | −0.3182 | 3 | +0.1948 | 18 | **0.612** |
| REGIME=0 backward VAR (production) | +0.0037 | −0.5615 | 7 | +0.5443 | 20 | **0.969** |

**The production regime sits 3% from the flip point.** The brief's measured "ceiling between
`kappa_pi_belief` 7.0 and 8.0" is that ratio crossing 1.0. Across the entire measured range
5.1182 → 8.5191 each phase moves by under 3%; nothing structural breaks, the two nearly-equal
phases simply swap ranking. The appreciation trough at Q7 is ≈ −0.56 % throughout, including at
values the gate rejects.

## 2. What produces the hump

`dynare/diagnostics/fx_sign_decomp.m` decomposes the `s_gap` equation leg by leg, each convolved
with its own `rho_s` carry so the columns sum to the level (reconstruction residual 3.7e-03 on a
level of 0.54, per-period 3.1e-17):

| leg | Q7 (trough) | Q20 (hump) |
|---|---|---|
| `−alpha_s_rlong ·(real long differential)` | **−0.3349** | +0.0744 |
| `−alpha_s_uip · pv_i_uip` | −0.1687 | +0.0375 |
| `alpha_s_pi ·(pi_au_gap − pi_us_gap)` | −0.1306 | +0.1288 |
| `−alpha_s_nfa ·(nfa_gdp − nfa_bar)` | +0.0727 | **+0.3035** |
| **total `s_gap`** | **−0.5615** | **+0.5443** |

The hump is a **net-foreign-asset stock adjustment**: the tightening appreciates, the trade balance
worsens, NIIP/GDP falls to −0.398 pp by Q20, and the FEER leg pushes back. That is a legitimate live
channel, not a belief-block artefact.

**The brief's stated mechanism is right in direction and wrong in weight.** `pv_i_uip` does turn
negative (first at Q10, min −0.0071 @Q15), exactly as the brief predicted from its −10 loading on
`b_u_gap`. But that leg is **7% of the hump and 30% of the trough**, and switching it off makes the
problem *worse*, not better — see the next table. It is holding the correct sign up, not pushing it
over.

## 3. Which parameter actually sets the ranking

`dynare/diagnostics/fx_sign_sensitivity.m` perturbs `M_.params` **in memory** and re-linearises
(the model is exactly linear, so `T = −J0\Jm1` is exact at the perturbed vector). **`au_pac.mod` is
untouched by that script and nothing below was landed.**

| variant | trough | hump | ratio | fx_ok? |
|---|---|---|---|---|
| BASELINE (shipped) | −0.5615 | +0.5443 | 0.969 | PASS |
| **M7 FIX-A equivalent** `alpha_s_nfa·(1−rho_s)` | **−0.6286** | **+0.2787** | **0.443** | PASS |
| `alpha_s_nfa = 0` | −0.6492 | +0.1973 | 0.304 | PASS |
| `alpha_s_nfa` halved | −0.6042 | +0.3751 | 0.621 | PASS |
| `alpha_s_rlong` halved | −0.3938 | +0.4703 | 1.194 | **FAIL** |
| `alpha_s_uip = 0` | −0.3465 | +0.4479 | 1.292 | **FAIL** |
| `alpha_s_pi = 0` | −0.4194 | +0.3777 | 0.901 | PASS |

At the FEER gain the **forward branch already delivers** (0.200 pp of RER per pp of NIIP/GDP against
this branch's 0.889), the ratio falls to **0.443** and the appreciation **deepens**. The margin to
the flip point becomes **0.557** against the ~**0.03** that `kappa_pi_belief` needs.

**So the constraint is REGIME=0-specific for a reason the register already names.** `rho_s = 0.775`
turns every `s_gap` flow coefficient into a `1/(1−rho_s) = 4.44×` level gain, and the forward branch
has no `rho_s`. This is M7 / §5.21 / §5.36 verbatim: *"0.889 vs 0.200 for the same parameter, solely
because `rho_s` is absent from the forward branch"*, a quantity §5.36 records as **rejected by every
comparator in the repo**, and `au_pac.mod:3291` records as *"an OPEN QUESTION, not a design"* whose
value *"nobody selected"* and which *"was never swept"*.

**Nothing here authorises FIX-A.** Its four preconditions are unmet and its own value 0.200 is
rejected too. What is new is that the leg's over-gain is now measurably **blocking an unrelated,
data-supported estimation ruling**, which is evidence bearing on M7's precondition (1) and did not
exist before.

**On the brief's §3 hypothesis** (that `b_pi_au_gap` lacks an inflation attractor): it was not
needed and was not pursued. The belief block's contribution to the phase balance is 7%, and the
constraint dissolves at the FEER leg without touching the companion. The hypothesis would have
reopened the closed insulated-belief-VAR ruling to fix 7% of a problem that is 56% somewhere else.

---

## 4. ⚠ The guard redesign, and the trap in it

The obvious fix — "test the appreciation phase instead of the peak" — **is a weakening, and it took
measuring the historical defect to see it.**

Re-measured at `567617b9`, the last commit before the sign fix, in a throwaway worktree:

| regime | trough | @Q | hump | @Q | ratio | first-12q min | first-12q mean |
|---|---|---|---|---|---|---|---|
| REGIME=0, **the wrong-signed pin** | −0.5245 | 7 | **+0.7448** | 20 | **1.420** | −0.5245 | **−0.2954** |

**The configuration that shipped a wrong-signed monetary FX response had a perfectly well-formed
appreciation phase.** An appreciation-phase test alone would have passed it. What distinguished it
was the ratio — 1.420 then against 0.969 now. **The old peak test was accidentally doing the ratio
test's job**, which is why it worked, and why replacing it with the "obviously correct" economic
test would have quietly removed the guard's power.

So the replacement is **two legs**, in `check_bk_var.m` (REGIME=0) and `check_bk.m` (REGIME=1/2):

- **`fx_ok`** — the economic claim, now actually tested on the horizon over which it is a claim
  about monetary transmission: `min(s_gap[1:12]) < 0` **and** `mean(s_gap[1:12]) < 0` **and** the
  trough falls inside the window. Every regime's trough is at Q3/Q4/Q7 (and Q7 historically); every
  hump is at Q15–Q20. The window separates them cleanly.
- **`fx_phase_ok`** — a **pinned ratchet** on `|hump|/|trough|`, per regime, which is where the
  discriminating power lives. `FX_PHASE_TOL = 0.02` absolute, deliberately tighter than the
  `kappa_pi` move of ~0.03, so a change that shifts the phase balance enough to matter must be
  adjudicated and re-pinned rather than absorbed.

Pins, measured at one model on 2026-08-11: **R0 0.969392, R2 0.612364, R1 0.137220.**

Net effect: one number was tested before, in one regime's worth of luck; two are tested now, in
three regimes, and the failure modes are reported separately because they have different causes and
different owners.

**All three gates PASS with the new legs** (`fx=1 fxphase=1` in each report).

---

## 5. Also done this pass — the brief's §7 owed list

1. **The standing "AU CPI Phillips is genuinely flat" claim is WITHDRAWN at all live surfaces.**
   `estimate_cpi_phillips.m` now ships the COVID ladder itself, so the claim has an artefact to
   point at rather than a research note:

   | specification | `kappa_pi` | t | N |
   |---|---|---|---|
   | full sample, 6 COVID dummies (2020Q1–2021Q2) | +0.0878 | 1.28 | 126 |
   | full sample, no dummies (**the row the claim rested on**) | −0.0517 | −1.06 | 126 |
   | pre-COVID only (to 2019Q4), no dummies | +0.0758 | 0.94 | 106 |
   | 2020Q1 onward only, no dummies | −0.2065 | **−2.17** | 20 |

   **The only significant row is the twenty-observation subsample that does the flipping.**
   ⚠ **Scope, stated because it is easy to overclaim:** on *this* estimator's design
   (contemporaneous price legs) the COVID-controlled slope is positive but **not significant**. The
   `t = 2.07` figure belongs to the **ESAT lagged-leg design** a companion VAR must use. Different
   objects; neither supersedes the other; they agree on the point at issue. The supported statement
   is **"not separately identified, and positive once COVID is controlled"** — not "flat".
   Corrected at: `results_cpi_phillips.txt` (ladder + verdict), RDP `S11_properties.tex` (withdrawal
   footnote), `EMPIRICAL_ISSUES` Issue 3 (evidence line replaced; its suggestion to set
   `theta_yed = −0.015` is withdrawn — that would have published the artefact), and `au_pac.mod`'s
   `theta_yed` note. The brief said the claim also sits in `CLAUDE.md`; **it does not** — that
   pointer was wrong and is corrected in the `.mod`.

2. **Sweep of the `estimation_data.mat` consumers: CLEAN, and now guarded.** All 59 consumers
   examined; 12 combine it with `l2_data_layer*.mat`. Every one except the already-fixed
   `estimate_cpi_phillips.m` aligns by date key (`qkey` / `.dates` / `align_q`). New **Check K**
   (`dynare/aux/check_length_alignment.py` + `length_alignment_pin.txt`) makes it durable by
   flagging the one construction that is never right — a slice offset computed as a difference of
   two lengths. **Verified against the historical defect**: run at `567617b9` it fires on both
   offending lines; on the current tree it passes with an empty pin file.

3. **`l2_time_integrity` lifted** to `data/pac_helpers/l2_time_integrity.m` and called by **17**
   estimators (the brief said 14). The shared version adds a second leg the local one did not have:
   a **smoothness** test for the trend-class series that have no `dataset.csv` counterpart
   (`y_tilde`, `y_bar`, `c_star`, …), where a cross-reference cannot be built but a scramble still
   destroys the defining property. Verified against three counterfactuals — permuted `piQ`,
   2-quarter-displaced `u_hat`, and permuted `y_tilde`, the last of which **only** the smoothness
   leg can see. `estimate_esat_bvar.m` reproduces its artefact **bit-identically** through the
   shared helper.
   ⚠ **Recorded because it nearly became a false headline:** while building the registry, `y_tilde`
   scored corr@0 = 0.026 against `au_ygap` with its peak at shift −4 — a textbook scramble
   signature. It is not scrambled (ac1 = 0.994). `y_tilde` is the HP trend of GDP **growth**;
   `au_ygap` is an output-gap **level**. Different objects. This is the third time in two sessions
   that a wrong comparator has imitated the scramble signature.

4. **`wt_H_real_gap` OPEN verdict RESOLVED → EXPECTED**, and the old reason was wrong. It said the
   state "reaches nothing". It reaches live `c_hat` at **`beta_cl` = 0.5135**, added by the P1/F3
   recomposition on 2026-08-08. The zero loading is nevertheless correct: the tilt is netted against
   `yh_inc_agg`, which is **host-only**, so the recomposition tilts are a documented, deliberate
   seam absent from the companion's `var_c` row. The stale `b_HtM` declaration is removed from
   `aux_consumption.mod` (unused there, never entered Φ, no h-vector effect).
   ⚠ **Disclosed at its size:** the agents' forecast of `c_hat` omits a live channel carrying 0.51.
   That is a design decision of the P1/F3 package, not a defect, but it is larger than "seam"
   usually implies.

5. **Check J is now PASS**, and it recorded a confirmation of the uncommitted package: `s_gap` and
   `pi_m` have **left** the zero-loaded list — ruling 3's `beta_pc_m_belief` 0.0193 gave the FX
   belief state a live route into expected inflation, which was the whole point. Two consequential
   verdicts were owed and are now written: `piQ` EXPECTED (its ~0 loading is the *correct* answer to
   the lagged-timing question, not a prior artefact — do not transcribe the contemporaneous 0.3826),
   and `pibar_au` EXPECTED (anchors are forecast out of the gap PV by design).

---

## 6. What is still open, and what the next decision is

**`kappa_pi_belief` is unchanged at 5.1182.** Ruling 2 remains owed, but its blocker is now named
and measured rather than mysterious: adopting the SUR value 8.5191 pushes the REGIME=0 phase ratio
above 1.0 and trips the new `fx_phase_ok` ratchet — i.e. it makes the **published** monetary FX peak
a Q20 depreciation, even though the Q7 appreciation is intact and `fx_ok` would still pass. That is
a real disclosure question about an RDP headline number, and it is a decision, not a measurement.

**RULED 2026-08-11 by the principal: ruling 2 is SEQUENCED BEHIND M7.** Not because the evidence
is short — the data support 8.5191 — but because the order is cheaper. At the FEER leg's
forward-branch gain the ratio is 0.443, leaving **0.557** of margin against the ~**0.03**
`kappa_pi` needs, so ruling 2 would then clear with no disclosure decision at all; adopting now
forces one. **The two questions are the same question.** The measurement is written into the M7
register item so the FEER decision carries it; nothing about FIX-A's four preconditions changes.

### ⚠ Owed and NOT run this session, with reasons

- **`check_tier3_sync.sh` — CANNOT RUN.** It requires a clean tree and git-mutates/restores; the
  tree is dirty by design (the uncommitted package plus this session's work).
- **`repin_irf`, the pin re-derivations, C18** — deliberately **not** run. They regenerate
  `CURRENT_IRF_PINS.txt`, which would fold the unsettled ruling-1/3 package into the published pin
  file. They belong to the settling of that package, not to a gate-correctness fix.
- **⚠ HYBRID eigenvalue drift, belonging to the uncommitted package and NOT to this session's
  changes:** `check_bk` (REGIME=2) reports `max|eig| = 1.090946524` against `EIG_PIN.R2 =
  1.090951449`, drift **−4.51e-06** against a 1e-5 tolerance — **45% of budget consumed**, passing.
  Nothing in this session touches the model's dynamics, so this is the ruling-1/3 package moving the
  jumper root and it has not been adjudicated. Per the precedent set on 2026-08-10 (`EIG_PIN.R1`
  re-pinned at 99% of budget *although the gate passed*, precisely so the next change would not be
  mis-attributed), this should be adjudicated and re-pinned when the package is settled. REGIME=1
  drift is +1.96e-10, i.e. correctly unmoved.

### Reproduce

```
matlab -sd dynare -batch "fx_sign_phases"       # both phases, all three regimes
matlab -sd dynare -batch "fx_sign_decomp"       # s_gap decomposed by UIP leg
matlab -sd dynare -batch "fx_sign_sensitivity"  # what sets the ranking (in-memory, .mod untouched)
python3 dynare/aux/check_length_alignment.py    # Check K
python3 dynare/aux/check_zero_loaded.py         # Check J
```
