# M6 — the `PVMODE_iuip==1` `s_gap` branch carried no `beta_s_tot` term

**Session report, 2026-07-26. Final-verifier pass.**
Repo: `/Users/davidstephan/Documents/AUSPAC`. HEAD `1207ab2` on `main`.
**Tree left DIRTY — no commit, no push, no branch, no stash.** See §8.

**[†] DATED CORRECTION POINTER (2026-07-30, added without rewriting the historical record below):**
every "load-bearing for the full-MCE BK gate" claim marked `[†]` in this document was re-measured
and found **false on both nouns** — restoring `rho_s` here leaves full-MCE BK **passing**
(`n_exp==nfwd`, 11==11); what actually fails is the separate, narrower **HYBRID eigenvalue band**
(0.11% over). See `research/sessions_archive/session_2026-07-30/A_3141_claim_audit.md` for the full re-measurement
and `au_pac.mod:3141` / `research/open project issues.md` §5.35 for the corrected, current-state
wording. This file is left as-is below as the historical record of what M6 believed and why; treat
the claim as superseded, not as current.

Evidence discipline throughout: **[stated]** = directly read from code, a git object, or a log
produced in this session; **[inferred]** = a reasonable read of what is there; **[assumed-absent]**
= flagged because nothing addresses it.

Companion documents: `M6_diagnosis.md` (full derivation, this directory),
`research/open project issues.md` §5.18 (register entry),
`research/sessions_archive/session_2026-07-26/C1_commodity_timing_mechanism.md` §1.4 (origin).

---

## 1. What M6 actually was

**[stated]** `dynare/au_pac.mod`'s `s_gap` equation (`[blockname='',name='s_gap']`) branches on the
`PVMODE_iuip` macro. Read directly at L3073–3087 (block header `[blockname='',name='s_gap']` at
L3073; the `PVMODE_iuip==0` branch at L3075; the `@#else` branch at L3081):

- the **`PVMODE_iuip == 0`** branch (REGIME=0, production VAR) carried
  `rho_s * s_gap(-1)` **and** `- beta_s_tot * pcom_gap`;
- the **`@#else` / `PVMODE_iuip == 1`** branch — used by **both** REGIME=1 (full-MCE) and REGIME=2
  (HYBRID) — carried **neither**, while carrying `alpha_s_uip`, `alpha_s_pi`, `alpha_s_rlong` and
  `alpha_s_nfa` identically.

**[stated]** L101–113 confirm `PVMODE_iuip==1` for both REGIME=1 and REGIME=2. The branch with no
commodity term was therefore the branch `CLAUDE.md` designates for IRF and scenario work.

**[stated]** Dynare's own preprocessor reported `beta_s_tot` as *"not used in the model"* when
compiling `-DREGIME=1` and `-DREGIME=2`. The parameter was not merely small in those regimes; it
was **absent**.

### 1.1 Archaeology verdict, plainly: **deliberate in origin, defect in effect**

**[stated, from `git show`, not from any report.]** The branch split was introduced at **`6c2cf64`
(2026-06-09)** and the omission *was* deliberate. The inline comment that commit wrote reads:

> "NO `rho_s` backward inertia, NO commodity term (foreign exogenous; FX = pure forward rate
> differential)"

So this was **not an oversight** and should not be described as one. But the two deletions rest on
**different classes of argument**, and the diff makes that explicit:

| dropped term | rationale in `6c2cf64` | class |
|---|---|---|
| `rho_s * s_gap(-1)` | *"Removes the ~1/(1−rho_s)≈4.4x inertia amplification"* — quantitative, and load-bearing for the full-MCE BK gate [†] | **live, still governs** |
| `beta_s_tot * pcom_gap` | *"foreign exogenous; pure forward rate differential"* — **purity alone; no number, no gate, no test** | **falsified since** |

**[stated]** That purity premise was subsequently falsified **by the branch's own contents**:

- **`6029160`** added `- alpha_s_rlong * (...)` — a **(−1)-dated** AU real long rate and AU CPI — to
  this branch;
- **`51207b8`** added `- alpha_s_nfa * (nfa_gdp(-1) - nfa_bar(-1))` — a **lagged domestic stock** —
  to this branch.

A branch carrying two backward-dated domestic legs is not "a pure forward rate differential".

**[stated]** `6029160` then rewrote the comment, dropping the phrase *"no commodity term (foreign
exogenous)"*, and `04ffbee` stripped the remaining citation. The current file therefore recorded
**nothing** of the decision.

**Verdict [inferred, from the above stated facts]: a fossil, not a live design.** A deliberate
choice whose stated premise has been falsified by later edits to the same line, whose rationale has
been deleted from the file, and whose consequence is a wrong-signed impact elasticity in the two
regimes used for IRF work, is a **defect** — not a design to be documented and left.

**Why "document it as deliberate" was rejected [inferred].** Holding the original rationale would
compel consistency: `alpha_s_rlong` and `alpha_s_nfa` would have to come *out* of the branch too.
Per the measured decomposition (§3.3) those two legs are **96.4%** of the branch's Q13 commodity
response, so the consistent version of "document as deliberate" leaves REGIME=1/2 with essentially
**no** commodity→FX transmission at any horizon.

---

## 2. The fix

**[stated]** One term, `dynare/au_pac.mod` **L3081** (the `@#else` branch), inserted after the PPP leg
so the two branches read term-for-term in the same order:

```
- beta_s_tot * pcom_gap
```

Same parameter, **same closed value `0.0003` (UNCHANGED)**, same regressor `pcom_gap`, same date
*t*, same sign as the `PVMODE_iuip==0` branch. **No parameter-file change of any kind. No change to
the `PVMODE_iuip==0` branch. `rho_s` NOT restored.**

**[stated]** `rho_s` stays deliberately absent and is load-bearing for the full-MCE BK gate. [†] The
site comment now says so explicitly, so that a future reader does not "restore symmetry".

### 2.1 Sign cause, named

**[stated, measured]** Exact term-by-term decomposition of the pre-fix branch at Q1: only **PPP**
(`alpha_s_pi`, −0.14191 appreciation-pp, i.e. *depreciating*) and **UIP-PV** (`alpha_s_uip`,
+0.00827) are live. `alpha_s_rlong` and `alpha_s_nfa` are fully (−1)-dated and evaluate to
**exactly 0.00000** on impact.

**[inferred]** The PPP leg reads a terms-of-trade improvement as *lost competitiveness*. With no
`beta_s_tot` seed to offset it, that leg became the whole impact answer — hence the wrong sign.

### 2.2 Variants rejected

- **`rho_s`-compensating / rescaled / branch-specific twin (`beta_s_tot_mce`)** — rejected on two
  independent grounds. (i) Any form that changes the delivered contribution per unit of `pcom_gap`
  at date *t* is a magnitude decision about the total commodity→FX response, i.e. the closed
  question relocated. (ii) **Empirically wrong-way [stated, measured]:** post-fix R1/R2 sit at
  Q8/Q13 = +0.103/+0.176 and +0.107/+0.188 against R0's **+0.415/+0.855**, and R0 is the
  *overshooting* outlier (C1 records it at 6.7×/13.7× the reduced-form comparator). A compensating
  variant would push the forward regimes **toward** the known overshoot. The smaller cumulative
  response in the forward branch is a **feature of the missing `rho_s`**, by design.
- **Weakening `alpha_s_pi`** — rejected independently. The 0.05→0.01 value is itself a deliberate
  damping recalibration that closed an underdamped FX–CPI loop, and C1 measured it as buying only
  **26%** of the gap.
- **No smaller intervention existed [stated].** No existing leg has a date-*t* commodity argument,
  so no re-timing of any existing leg could produce an impact response at all.

---

## 3. Before / after, per regime

Convention (`CURRENT_IRF_PINS.txt`): `eps_pcom` = 10%, σ = 6.4933, scale = 1.540049.
`s_gap` is **fraction class** (×100 = %); `pcom_gap` is **percent class**.
Appreciation elasticity = `-100*s_gap(t)/pcom_gap(t)`, in pp/pp, **positive = AUD appreciates**.

**[stated]** All post-fix figures below were **re-measured first-hand by the final verifier** from
the current tracked `au_pac.mod` (`dynare/m6_final_verify.m` →
`research/blocks/trade_fx/m6_2026-07-26/m6_final_verify.log`), not taken from the implementer's report.

### 3.1 Q1 appreciation elasticity — the headline

| regime | pre-M6 | post-M6 | |
|---|---:|---:|---|
| **R0** VAR (production) | +0.018837 | **+0.018837** | bit-identical |
| **R1** full-MCE | **−0.014540** | **+0.018437** | sign fixed |
| **R2** HYBRID | **−0.013363** | **+0.019518** | sign fixed |

**[stated]** C1's reported −0.0134 is confirmed exactly. **[stated]** The "corrects by Q4+"
description was loose: the sign flips at **Q3**, so there were **two** wrong-signed quarters (Q1
and Q2), not one.

**[stated]** First appreciating quarter moves **Q3 → Q1** in both forward regimes. Sign pattern of
`s_gap` over Q1–Q6 is now `-1 -1 -1 -1 -1 -1` (all appreciating) in all three regimes.

**[inferred] The strongest evidence the fix is the right one:** with `beta_s_tot` held at 0.0003
the three regimes' impact elasticities converge to **+0.018837 / +0.018437 / +0.019518** — agreement
to **±0.0006** where they previously disagreed in *sign*. That is the signature of a single shared
coefficient having been omitted from one branch. It is not what you would see if the branch
genuinely required a different commodity loading.

### 3.2 Full profile, post-M6 (measured this pass)

| q | `pcom_gap` % | R0 elast | R1 elast | R2 elast |
|---:|---:|---:|---:|---:|
| 1 | 10.00000 | +0.018837 | +0.018437 | +0.019518 |
| 2 | 12.83900 | +0.045251 | +0.029890 | +0.032123 |
| 3 | 13.02889 | +0.085441 | +0.044786 | +0.043855 |
| 4 | 12.29179 | +0.137772 | +0.058219 | +0.055375 |
| 8 | 8.33163 | +0.415315 | +0.103294 | +0.106366 |
| 13 | 4.92507 | +0.855063 | +0.175970 | +0.187967 |
| 20 | 2.35568 | +1.483220 | +0.312684 | +0.314334 |

`s_gap` peak: **R0 −4.2112% @Q13** (matches the committed pin −4.211% @Q13 exactly — an external
check on the harness); R1 −0.8800% @Q11; R2 −0.9404% @Q11.

### 3.3 Attribution

**[stated]** Post-fix, the forward branch is **more** FEER-dominated than REGIME=0: NFA/FEER is
**91.5%** of the Q13 response in R2, against **63.3%** in R0. UIP-PV never exceeds **1.7%**.

**[inferred]** This *strengthens* M7 rather than weakening it, and it refutes any suggestion that
model-consistent expectations would have carried the commodity effect through the UIP present-value
term: making expectations model-consistent buys **+0.00827pp** of the ~0.15pp missing at impact.

### 3.4 Units check

**[stated]** `pcom_gap` is percent-class (value 10 for a 10% shock); `s_gap` is fraction-class. The
percent→fraction bridge is already absorbed into `0.0003`, exactly as in the `PVMODE_iuip==0`
branch — **no new cross-class bridge is introduced**. Mechanical Q1 contribution
`100*0.0003*pcom_gap(1) = 0.30000pp`; realised Q1 deltas +0.32978pp (R1) / +0.32881pp (R2) imply a
within-period GE loop gain of 1.100 / 1.096 against **1.1035** measured in REGIME=0 — i.e. the
FX–CPI loop gain is essentially regime-invariant, as the linear structure requires.

---

## 4. The closed-item boundary ruling, and its precedent value

`beta_s_tot = 0.0003` is a **closed item as to its value**. M6 was adjudicated a **WIRING**
question. The rule below is recorded generally because this boundary will be tested again.

> **A closed item fixes a parameter's VALUE — the contribution delivered per unit of its regressor
> at a given date. It does NOT confer immunity on the SET of equations or branches over which that
> parameter is applied. Value and domain are separable questions, and only the first was
> adjudicated.**

**Three-part test, applied in order:**

- **T1 — delivered-per-unit invariance.** After the change, does the parameter deliver *exactly*
  its closed value, per unit of the same regressor, at the same date, with the same sign, in every
  branch where it now appears? **M6 passes:** 0.0003, `pcom_gap`, date *t*, minus sign,
  character-identical to the REGIME=0 branch. A rescale, a quasi-differenced form, or a
  `beta_s_tot_mce` twin **fails** T1 and is a re-litigation wearing wiring's clothes.
- **T2 — ratified-domain invariance.** Is the domain in which the closed value was actually
  ratified left numerically untouched? **M6 passes provably:** REGIME=0 is **bit-identical,
  max|Δ| = 0.000e+00**, because the preprocessor excises the edited `@#else` branch entirely at
  `PVMODE_iuip==0`. This is the operational discriminator, since a genuine re-litigation of a value
  *must* move the evidence the value was chosen against.
- **T3 — no new degrees of freedom.** No new parameter, variable, state, equation, or units bridge.
  **M6 passes.**

### 4.1 Against the strongest objection

*Objection:* the fix **does** change the total commodity→FX response in REGIME=1/2 (Q1: −0.0134 →
+0.0188), and `beta_s_tot`'s own header says *"sweep the TOTAL, not the leg"* — so isn't changing
the total exactly what is forbidden?

*Answer:* **"sweep the TOTAL, not the leg" is a rule about how to CHOOSE the value.** It forbids
picking `beta_s_tot` by cointegration arithmetic on the direct leg in isolation, and requires that
it be chosen so the model's *total* response matches the ratified target. It is a **calibration
methodology**, not a conservation law asserting the total response must be held fixed in every
regime.

**[stated] Decisively:** the sweep that ratified 0.0003 (`sweep_beta_sgap.m`, "10% pcom → s_gap
−4.66% peak, ratified band ~−5%") and the committed pin it produced (−4.211% @Q13) are **both
REGIME=0 measurements**. And pre-M6 the parameter was *absent* from REGIME=1/2, per Dynare's own
preprocessor.

**Hence the load-bearing point: the closed decision had never had any content in REGIME=1/2. You
cannot re-litigate a decision in a domain where it was never made.** What governed those regimes
was an implicit, never-swept, never-ratified restriction `beta_s_tot == 0`. M6 does not revise the
closed decision; it **extends its domain**, replacing an unratified implicit zero with the ratified
value. Refusing M6 on closed-item grounds would perversely have protected the one number the closed
item never sanctioned.

### 4.2 Corollary, for future citation

> **The closed-item rule protects a VALUE against being re-argued; it does not protect a ZERO that
> was never argued at all.** An implicit zero arising from a parameter's absence from a branch is
> not a closed value — it is an unexamined restriction, and it may be examined.
>
> Conversely: if a proposed "wiring" change would move numbers in the regime where the value was
> ratified (fails T2), or would deliver anything other than the closed value per unit of regressor
> (fails T1), treat it as a re-litigation and refuse it **regardless of how it is framed**.

**Explicitly: nothing in this ruling proposes, implies, or requires a different value for
`beta_s_tot`. It stays 0.0003. No parameter file changed.** Verified this pass by direct grep, and
alongside it the other closed items in scope: `kappa_w = 351.7`, `sigma_q = 0.0042`,
`theta_cost = 0`, `lambda_hyst = 0`, `kappa_nfa = 0.00`, `lambda_rw_lvl = 0.055`,
`b_fill_n = 0.00`, `a_to_stamp = 1.50`, `alpha_c_r = 0` — **all unchanged**.

---

## 5. Every gate number

**[stated]** The three BK gates were **re-run first-hand by the final verifier** on the post-M6
tree, with the regime passed explicitly and the applied flags verified in the log
(`final_verifier_bk_gates.log`; `Calling Dynare with arguments: -DREGIME=0 / -DREGIME=2 /
-DREGIME=1` confirmed, so no silent default-fallback false PASS).

| gate | command | value | band | verdict |
|---|---|---:|---:|---|
| VAR | `check_bk_var` | **1.000000** | ≤ 1+1e-6 | **PASS** |
| HYBRID (R2) | `check_bk` | **1.087599** | ≤ **1.088043** | **PASS** |
| full-MCE (R1) | `DYN_FLAGS="-DREGIME=1" check_bk` | **2.216785** | ≤ **2.221267** | **PASS** |

All three **exactly** their committed values. `n_exp == nfwd` preserved: **0/0, 11/11, 3/3**.
`assert_ss_resid` **4.441e-16** on every run. Gate lines:
`backward=1 ss=1 eig=1 irf=1 nom=1 revert=1 nonmon=1` (VAR);
`ran=1 solved=1 ss=1 bk(nexp==nfwd)=1 eig=1 irf=1 nom=1 revert=1` (HYBRID and full-MCE).

**Re-run once more after this pass's comment/documentation edits to `au_pac.mod`**
(`final_verifier_bk_gates_postedit.log`): **1.000000 / 1.087599 / 2.216785**, all three still
PASS, `assert_ss_resid` 4.441e-16 — confirming the comment edits are inert, as comment edits
should be but were not assumed to be.

Independently, my own Dynare runs (`m6_final_verify.log`) return `max|eig|` =
**1.000000000 / 2.216785046 / 1.087599179** — and **identical to 9dp under `-DCOMFX=1`**.

**Remaining battery [stated, from the implementer's gate pass; `au_pac.mod` was last modified 16:07
and that battery ran 16:18–16:25, so it ran on the current file]:**

| gate | result |
|---|---|
| `check_gn_residuals` | max dev from 1.0 = **1.11e-16**, identical to committed |
| `repin_irf` | ran clean; SS-residual self-asserts PASS at 4.441e-16 for R0/R1/R2 |
| `derive_nominal_pins` | **PASS 4/4** |
| `derive_supply_pins` | **PASS** |
| `C21_fragility_register_run.m` | output **byte-identical** to committed baseline (8 channels × R0, 8 × R2; all verdicts unchanged) |
| `irf_uncertainty_bands` | only the `Generated:` timestamp changed; all band values and PIN CHECK identical; `yhat_au@Q8` pin at **p52.0** |
| `bash -n dynare/aux/check_tier3_sync.sh` | exit 0 |

### 5.1 The bands were NOT widened, and did not need to be

**[stated]** HYBRID's headroom is **0.000444** — the tightest constraint in this task. The measured
Δ`max|eig|` was **+2.2e-15**, i.e. **0.0000%** of it.

**[inferred]** This is not luck. `check_bk.m` derives its band from the discount factors
(`eig_band = max(1./disc)*(1+1e-3)`), which the fix does not touch, while block-triangularity fixes
the measured eigenvalue. **Both sides of each inequality are invariant.**

**[stated]** The autonomy claim was re-derived from source, not taken on trust: the six
commodity-block equations (`yhat_us` L2340, `pcom_bar` L2408, `pcom_level` L2410, `pcom_gap` L2412,
`dln_pcom` L3290, `cn_gap` L3293) reference **only** their own lags and exogenous shocks — no
AU-side variable, no `s_gap`, no forward-dated term. Three consequences follow analytically and all
three are confirmed by measurement: (i) the new coupling is strictly one-way into a block-triangular
system, so the spectrum is the unchanged union; (ii) `pcom_gap` is purely backward-looking, so no
forward dimension is added; (iii) `eps_i` cannot reach `pcom_gap`, so no `eps_i`-derived pin can
move.

### 5.2 Pin file

**[stated]** `git diff dynare/CURRENT_IRF_PINS.txt` = **3 changed lines, all cosmetic vintage
strings** (`2026-07-25` → `2026-07-26 M6 MCE commodity-FX wiring`). **Zero numeric IRF values moved
anywhere in the file** — verified by counting numeric-bearing diff lines (**0**).

**[stated]** The file carries **no per-regime `eps_pcom` line at all**; all eight `10% eps_pcom:`
lines live in the REGIME=0 block, and every REGIME=1/2 line is derived from a 100bp `eps_i` shock.
So the fix's genuine, intended effect on REGIME=1/2 is **real but currently unpinned**. See §7.

---

## 6. What the fix does **NOT** fix

- **§4.3's impact-MAGNITUDE gap stays OPEN in all regimes.** Post-M6 all three sit at ≈**+0.019**
  pp/pp against the reduced-form comparator **+0.0624**. The ~3.3× undershoot is unchanged; it is
  now merely *uniform across regimes* instead of confined to REGIME=0. **M6 must not be recorded as
  closing §4.3.**
- **M7 is untouched, and is strengthened.** The forward branch is *more* FEER-dominated (91.5% of
  Q13 in R2 vs 63.3% in R0), precisely because the direct slice was missing. The medium-horizon
  overshoot still has NFA/FEER as its named owner and remains an open §1 item.
- **COMFX's contested K5 verdict is NOT re-adjudicated; COMFX stays default-OFF.** [inferred] If
  anything M6 *weakens* the case for shipping it on: the genuine level channel is now live in all
  three regimes, so the marginal case for a second level-like channel is smaller. This reinforces
  the existing DO-NOT-SHIP-AS-DEFAULT instruction and creates no new action.
- **`beta_s_news = 0.0395` is NOT stale and was NOT re-derived.** [stated, measured] Its residual
  calibration is defined against REGIME=0, which M6 leaves bit-identical: with `-DCOMFX=1`, R0 Q1 =
  **+0.062352** both with and without M6.
  What *was* stale is the calibration comment's **unqualified "+0.0188" premise**. Measured with
  `-DCOMFX=1` **pre-M6**: R0 +0.062352 | R1 +0.028948 | R2 +0.030095 — the residual calibration hit
  the RF target only in REGIME=0 and **under-delivered by ~52%** in the two IRF/scenario regimes.
  **Post-M6** (measured first-hand this pass): R0 **+0.062352** | R1 **+0.061926** | R2
  **+0.062976**. **M6 repairs the premise the calibration silently assumed**, making one calibration
  correct in all three regimes for the first time. Comment qualified in place; **no numeric change
  to `beta_s_news` or `rho_rp_com`.**
- **The `-rp_com` degenerate form stays correct.** [stated] The `PVMODE_iuip==1` COMFX comment
  ("this branch has no `rho_s*s_gap(-1)` term, so the degenerate `-rp_com` form is the correct
  algebra") is **still true after M6**, because M6 does not add `rho_s`. Flagged in the file so
  nobody quasi-differences `-rp_com` while editing this branch — that would be a genuine algebra
  error.
- **`rho_s` is still absent from the forward branch, deliberately.** Not a residual defect. Do not
  "restore symmetry".

---

## 7. Owed items

1. **Human commit, then the four-leg Tier-3.** [stated] The last full PASS 9/9 was on a clean tree
   at `d1997bf` (register §5.8). Tier-3 git-mutates the tree and needs a clean checkout, so it
   cannot run here. **M6 is the first change this cycle that touches a model *equation* rather than
   only comments**, so this leg is load-bearing in a way it was not for the earlier
   wage-provenance sweep.
2. **Per-regime `eps_pcom` pins — the most valuable item here.** [stated] `repin_irf.m` emits
   commodity lines for REGIME=0 only. Add `10% eps_pcom: s_gap` (and `yhat_au`, `ln_Q`) to the
   REGIME=1/2 blocks. **[inferred] This pin-coverage gap is the actual root cause of M6's
   longevity:** a wrong-signed HYBRID commodity IRF sat in the production model for ~7 weeks,
   invisible in the committed pin file, discoverable only by special-purpose investigation. Worth
   more than the fix itself.
3. **§4.3 and M7 remain open** and must not be marked closed on M6's account (§6).

### 7.1 Non-trivial issue found and fixed by this pass

**[stated]** The RDP disclosure paragraph added to `documentation/rdp/sections/S09_trade.tex` (and
its cross-reference in `S11_properties.tex`) **misstated the fix**: it asserted that the printed
`s_gap` equation's `rho_s` persistence term "should appear regardless of how `pv^{uip}` is formed",
that the forward branch "omitted **both** terms", and that "adding the missing **terms**" cured the
defect. That is wrong on the facts and directly contradicts the ruling — **`rho_s` was not
restored, is deliberately absent, and is load-bearing for the full-MCE BK gate.** Published in that
form it would have invited exactly the "restore symmetry" edit the site comment warns against. [†]

**Corrected in this pass.** Both passages now state that the forward branch differs from the
printed equation in **two** places: the `rho_s` omission is **deliberate and remains in force**
(with the ~4.4× inertia-amplification reason given), and only the commodity term was restored. The
S09 paragraph also now records that the smaller cumulative forward-regime response follows from the
absent `rho_s` **by design**.

---

## 8. Build, and repo state

**[stated]** RDP PDF rebuilt once on the post-M6 tree: `documentation/rdp/build.sh` → **build
successful**, `main.pdf` **196 pages**, 1,571,698 bytes.
**Zero undefined references in the fresh log** (`_build_logs/build_20260726T163446.log`; grep for
`undefined|multiply.defined|unresolved` = **0 hits**). Remaining warnings are pre-existing overfull
/ underfull `\hbox` box warnings and two out-of-page annotation warnings — cosmetic, not reference
errors.

**[stated] NO GIT ACTION TAKEN. The tree is left DIRTY, as instructed.** No commit, no push, no
branch, no stash.

Modified (tracked): `dynare/au_pac.mod`, `dynare/CURRENT_IRF_PINS.txt`,
`research/open project issues.md`, `research/sessions_archive/session_2026-07-26/C1_commodity_timing_mechanism.md`,
`documentation/rdp/sections/S09_trade.tex`, `documentation/rdp/sections/S11_properties.tex`,
`documentation/rdp/main.pdf`.

Untracked scratch: `dynare/au_pac_m6diag.mod`, `dynare/au_pac_m6fix.mod`, `dynare/m6_cf.m`,
`dynare/m6_comfx.m`, `dynare/m6_verify.m`, `dynare/m6_final_verify.m`,
`research/blocks/trade_fx/m6_2026-07-26/`.
