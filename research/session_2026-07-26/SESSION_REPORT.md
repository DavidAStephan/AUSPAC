# AUSPAC — Session report, 2026-07-26

**Final-verifier pass.** Written after independently re-running every gate, re-deriving the
contested statistics, and rebuilding the paper. Evidence markers throughout: **[stated]** =
directly supported by a run or a file in this tree; **[inferred]** = a reasonable read;
**[assumed-absent]** = flagged because nothing addresses it.

**Tree state: DIRTY and UNCOMMITTED.** No commit, no push, no branch, no stash was made. HEAD is
still `8e07247` on `main`. The human commits. **[stated]**

Three workstreams ran this session: **W1** (wage-anchor archaeology), **P1** (forecast-publisher
fixes), **C1** (commodity impact-timing mechanism). This report covers all three, plus the
independent verification and the paper rebuild.

---

## 0. Headline

| Workstream | Outcome | Confidence |
|---|---|---|
| **W1 wage anchor** | Provenance **resolved**. The in-repo attribution was **false**. `kappa_w` **unchanged at 351.7**, reclassified ESTIMATED → CALIBRATED-DISCLOSED. | Resolved [stated] |
| **P1 publishers** | Four defects fixed; publishers migrated to the 11-observable production map. One acceptance criterion (AC-B5) **FAILED** and the plan's STOP instruction was **not** followed. | Landed, one deviation needing human ratification |
| **C1 commodity** | Mechanism identified, estimated, and wired **default-off**. Phase-A kill criterion **K5 fired** — but I find K5's verdict is **an artefact of the fitting window**. §4.3 **not closed**. | Genuinely unresolved |
| **Gates** | All independently re-run. **Every value matches its committed value exactly**; pin diff empty. | [stated] |
| **Paper** | Rebuilt once. **Zero undefined references.** Five stale/contradictory wage claims corrected first. | [stated] |

---

## 1. W1 — the wage archaeology (the item the principal asked to investigate carefully)

### 1.1 The honest answer to "where did 0.3432 come from?"

**It came from a real estimation run whose output was never kept, on a regressand the project
has since declared spurious, and it has been credited to the wrong estimator for seven weeks.**
**[stated]**

Precisely:

- **The estimator.** Constrained OLS (a `quadprog` QP), `data/pac_blocks/estimate_wage_phillips_constrained.m`,
  at commit **`3829d8b`**, **2026-05-30**. The commit message states the re-estimation and its
  effect ("constrained wage Phillips kappa_w 0.359 → 0.343"), superseding `0.3592` from `6cd4fb9`
  (2026-05-28). So a run demonstrably stood behind the number — it was **not** a hand-typed
  literal. **[stated]**
- **The artefact was never retained.** `.gitignore:19` is a blanket `*.txt`. Of 125 sibling
  results files, 81 were force-added back; `results_wage_phillips.txt` and
  `results_wage_phillips_constrained.txt` — the two that produced the live anchor — were not.
  A *robustness* sibling (`..._precovid.txt`) **was** force-tracked. So the project retained the
  robustness check for the anchor and discarded the anchor. That is the mechanism of the whole
  provenance gap. **[stated]**
- **The regressand is retired.** 0.3432 was estimated with `pi_w = diff(log(ulc))*100` — a
  *synthetic ULC* series. At `061fcb7` (2026-06-30) the project itself retired that left-hand
  side as **"SPURIOUS: it literally contains CPI"** and moved to AENA compensation per employee.
  The live anchor is therefore a pre-AENA number on a regressand the project no longer accepts.
  **[stated]**
- **The attribution was false.** `au_pac.mod`, `dynare/aux/kappa_w_lambda_cache.txt` and
  `dynare/irf_uncertainty_bands.m` all credited 0.3432 to the **ESAT-BVAR**. I verified this
  independently: `estimate_esat_bvar.m` first appears at `19e27e1` on **2026-07-03** — **34 days
  after** 0.3432 entered — and contains **no wage equation at all**. It supplied only
  `lambda_companion`, the PV *denominator*, via `diag_pv_u_scale.m`. It never supplied the
  numerator. **[stated]**
- **A fourth, also-wrong attribution existed.** The paper cited
  `estimate_wage_phillips_pv.m` line 87 as the source. That line is a `fprintf` that *prints*
  0.3432 for comparison; it does not produce it. **[stated]**

So the full chain of the live literal is:
`0.3432` (constrained QP, synthetic ULC, 2026-05-30) → `×100` fraction-class units fix
(`fc3bddd`, 2026-06-14) → `34.32` → `÷ lambda_companion 0.0976` PV normalisation (2026-07-04) →
**`kappa_w = 351.7`**. The numerator **has never been re-estimated since 2026-05-30**; every
later move was a rescale. **[stated]**

### 1.2 Does the current data reproduce it? No — and they do not reproduce anything else either

Re-estimated on the current 2026Q1 vintage against the live AENA regressand, the contemporaneous
slack slope spans **0.0595–0.2591** across specifications, and **not one is significant at 5%**.
Every 95% interval contains both 0.3432 **and zero**. Regenerated this session **[stated]**:

| Artefact (regenerated 26-Jul-2026) | Slope | s.e. | t | N |
|---|---|---|---|---|
| `results_wage_phillips.txt` (unrestricted OLS) | 0.2591 | 0.163 | −1.59 | 126 |
| `results_wage_phillips_constrained.txt` (QP, γ≥0 binds) | 0.0654 | — (no valid classical s.e.) | — | 126 |
| `results_wage_phillips_constrained_precovid.txt` | 0.0595 | — | — | 106 |

The committed pre-COVID sibling read `0.1127` and now reads `0.0595` — it moved by ~2× on the
`dln_prod` log-of-logs bug fix alone. **[stated]** So the replacement candidates are not more
reproducible than the incumbent; they are vintage-fragile and insignificant.

### 1.3 The verdict, and why it is the right one

**DOCUMENT, do not repin. `kappa_w` stays 351.7.** I independently verified it is untouched at
351.7 in the live `.mod`. **[stated]**

The reasoning that decides it is the **consequence** test, not the provenance test. The
doctrinally-matched candidate (the QP row, X≈0.0654) implies `kappa_w ≈ 67`, which drives the
first-year year-ended CPI response to **−0.055pp** against the RBA comparator band of
**−0.10…−0.25pp**. Staying in band needs **X ≥ 0.208**, which no structurally valid current
specification delivers. Repinning would replace an unretained-artefact estimate with an
untracked, vintage-fragile, insignificant one *and* break the model's monetary-transmission
validation. That is a lateral move that costs something. **[stated]**

There is a real tension here and the paper now says so plainly: **the only current candidate near
the band threshold (X = 0.2591) is also the least structurally valid** — an unrestricted OLS
returning wrong-signed `lambda_w = −0.104` and `gamma_w = −0.333`. R3 (identification) and R4
(transmission) point in opposite directions. Under the project's own coefficient policy — *impose
theory targets, estimate speeds, **calibrate only where unidentified, and disclose*** — an
unidentified parameter pinned to a stated validation target is correctly classified
**CALIBRATED-DISCLOSED**, exactly as `sigma_q` was reclassified on 2026-07-25. **[inferred, but
directly on the stated policy]**

Note what does **not** decide this: stability is not binding (HYBRID `max|eig|` is invariant at
1.087599 across candidates — the binding root is the UIP discount root, untouched by `kappa_w`),
and the "never impose a stylised fact against a significant estimate" lesson does not bite in
either direction, because **there is no significant estimate on either side**. **[stated]**

### 1.4 What landed

| Site | Change |
|---|---|
| `dynare/au_pac.mod` (kappa_w, lambda_w blocks) | False ESAT-BVAR attribution replaced with true provenance; reclassified CALIBRATED-DISCLOSED; calibration target disclosed; **estimator mixing disclosed** — `lambda_w`/`gamma_w` come from the 24-Jul AENA run, the `kappa_w` numerator from the 30-May synthetic-ULC run. That mixing was previously undisclosed anywhere. |
| `dynare/aux/kappa_w_lambda_cache.txt` | Attribution corrected. |
| `dynare/irf_uncertainty_bands.m` | Attribution corrected; **`kappa_w_prod` no longer hardcoded** — read from `M_.params` with a loud assert (the no-hardcoded-pins rule). The `rel_se = 0.2003/0.1793 = 1.1171` pair is **flagged, not re-sourced**: it comes from a 03-Jul pre-`dln_prod`-fix artefact and matches no live estimator. Retained deliberately (re-deriving it would move a published fan without re-pin sign-off) and carried as an owed item. |
| `documentation/_provenance/model_spec/06-wages-phillips.md` | L195 reconciliation note **closed**; the stale "live value is 24.5" claim corrected to 351.7. |
| `.gitignore` | Both production wage results files force-tracked — the **root-cause fix**, one line each. |
| `documentation/rdp/` | Disclosure paragraph added to §7; five further stale claims corrected by me — see §4 below. |

---

## 2. P1 — the publisher fixes

### 2.1 Spot-checks I ran myself

**Production observable map, genuinely wired.** `grep` confirms all four production scripts call
`forecast_obsmap('production')`: `run_forecast.m:41`, `forecast_currentvintage.m:44`,
`forecast_backtest_mh.m:35`, `D26_oos_harness.m:73`. The map's own docstring, which until this
session still said the migration was "the next agent's job", is corrected. **[stated]**

**No longer reading the free-drifting `u_gap` for publication.** Every surviving `u_gap` reference
in the two publishers is a *labelled diagnostic*, not a published path: `run_forecast.m:51` stores
it only for the A6 correlation check, `:229` prints the legacy convention as an explicitly labelled
comparison line, `:230-231` computes `corr(100*u_gap, u_meas_rep) = 0.938` against the 0.90
threshold. The published `URATE` column is `NAIRU_bar(T) + u_meas_rep`, exact at the jump-off:
`URATE(T) = 4.1756 pp` vs the ABS 6202 actual `4.1756`, residual `8.88e-16`. **[stated]**
For scale, the legacy convention published **−6.06%** unemployment in the 2026-07-11 round.

**Fan innovation scale derived, not hardcoded.** `dynare/forecast_shock_scale.m` computes the
per-shock scale from the replay; the single bare literal `CFG.cal_fac = 0.55` is gone, replaced by
a closed-form per-run derivation `c = median(RMSE_oos / sd_fan_raw)` read through the
self-asserting `dynare/read_oos_rmse.m`, which **has no fallback constant** and hard-fails on a
missing or stale artefact (falsification-tested by deleting the CSV). The only surviving 0.55 is
`CFG.legacy_cal_fac_archived`, explicitly labelled HISTORICAL and used only in the A/B arm.
**[stated]**

### 2.2 Before/after fan numbers — the material result

Measured `c = 0.8186` (IQR 0.5514–1.0882). URATE 80% fan width (P90−P10, pp), **paired draws,
same `Z`** (checksum asserted identical across arms): **[stated]**

| horizon | T+1 | T+2 | T+4 | T+6 | T+8 | T+12 |
|---|---|---|---|---|---|---|
| **LEGACY** (declared σ, c=0.55) | 0.46 | 0.56 | 0.81 | 0.92 | 0.94 | 1.03 |
| **NEW** (replay σ, derived c=0.82) | **11.85** | 14.08 | 15.83 | 16.62 | 16.64 | 16.80 |
| ratio NEW/LEGACY | 25.9× | 25.0× | 19.5× | 18.0× | 17.7× | 16.3× |
| implied by realised OOS (2×1.2816×RMSE) | 6.10 | 12.22 | 12.64 | n/a | 2.82 | n/a |

The old fan was **absurd** — a 0.46pp 80% interval on the unemployment rate one quarter ahead, for
a model that loses to a random walk by 5–8× RMSE on that very series. Widening it is the honest
move. But the new fan **overshoots the external OOS yardstick at every horizon** (1.94× at h=1,
**5.9× at h=8**) where the plan expected "within ~1.5×". The single-scalar `c` is being accepted
as-is pending a per-variable redesign. That is a **judgment call, not a passed check**, and it is
now recorded as such rather than absorbed. **[stated]**

### 2.3 The shock-scale finding, which is bigger than the fan

The derivation exposed that **five** controlled shocks draw far wider than their declared stderr.
Only `eps_n_nm` was previously known: **[stated]**

| shock | declared | replay | ratio |
|---|---|---|---|
| `eps_10y` | 0.0656 | 2.1292 | **32.5×** |
| `eps_n_nm` | 0.004852 | 0.0926 | 19.1× (known) |
| `eps_q` | 0.005356 | 0.0691 | **12.9×** |
| `eps_w` | 0.720 | 3.5822 | 5.0× |
| `eps_ib_nm` | 0.0272 | 0.0997 | 3.7× |

A 2.13 quarterly innovation in a %/q-class 10-year yield is ≈8.5pp annualised. That is not a
credible surprise, and the consequences are now published: Real GDP growth fan P10/P90 =
−15.38/+17.66 annualised at T+1; the deterministic 10y path runs 9.52–11.08%. **`eps_10y` and
`eps_q` are diagnosed only [inferred]** (a `pv_i` companion-loading artefact and an
aggregate-control-shock artefact respectively) and **not isolated**. This should gate use of the
round. **[stated]**

### 2.4 The deviation the human must ratify

**AC-B5 required no negative unemployment anywhere in the baseline table and said "If it still
does, STOP." The baseline publishes −1.99 / −2.03 pp at T+2 / T+4. The executor root-caused it and
shipped behind a flag instead of stopping.** **[stated]**

The diagnosis is now *measured* rather than asserted, and it is honest: `run_forecast.m` prints a
ranked `|uT(k)|/sd_replay(k)` table, showing `eps_n_nm` 1.15×, `eps_10y` 1.06×, `eps_w` 0.97× —
i.e. **no single outlier**; a ≈1× draw from an already-inflated distribution is still large in
absolute terms. Measured same-replay comparison: legacy min **−3.01pp** vs new **−2.03pp**, so the
new convention is *not* the cause. **[stated]**

Two claim retractions landed and I confirm both were warranted: the earlier "dominated by `eps_w`
/`eps_10y`, not `eps_n_nm`" assertion is **refuted** by the measured ranking (it was never backed
by a printed artefact), and the register's "−3.41pp" figure is **retracted** — no artefact ever
produced it; `forecast_round.txt` prints −3.01pp. **[stated]**

Also re-scoped correctly: the wild baseline is **not** a URATE problem. In the same round the cash
rate reaches 8.01%, wage growth swings +7.09 → −9.34, and the 10y runs 9.52–11.08%. Same terminal
add-factor mechanism, whole baseline. **[stated]**

---

## 3. C1 — the commodity channel

### 3.1 The mechanism

**COMFX**: a commodity **news** wedge in the FX risk premium. A new fraction-class AR(1) state
with SS = 0:

```
rp_com = rho_rp_com*rp_com(-1) + beta_s_news*(dln_pcom/100)
```

entered into `s_gap` **quasi-differenced** as `-(rp_com - rho_s*rp_com(-1))` in the
REGIME=0/`PVMODE_iuip==0` branch — so the net contribution is exactly `-rp_com`, decaying at
`rho_rp_com` and **immune to re-accumulation by `rho_s = 0.775`** — and as `-rp_com` in the
`PVMODE_iuip==1` branch, which has no `rho_s` term (degenerate form is the correct algebra, not a
shortcut). Driven by `dln_pcom`, so **no new shock**, no shocks-block edit, no `varobs`/OPS change.
The `/100` percent→fraction bridge is written **visibly** in the equation per the two-class units
doctrine. **[stated]**

Design merits noting: the naive contemporaneous variant `-beta*dln_pcom/100` was **tested and
rejected** because `rho_s` re-accumulates it (Q4 +27%), and raising `beta_s_tot` was ruled both
FORBIDDEN (closed item) and the **wrong shape** — a level term on `pcom_gap` (still 12.3pp at Q4)
worsens the very overshoot at issue. The wedge is exactly inert for `eps_tot_perm` (2.7e-14), so
it is orthogonal to `theta_rer_com` and preserves C16's de-double-counting result by construction.
**[stated]**

Also corrected en route: the premise in the register was **false**. "Impact muted, eventual
response closer to right" is wrong — the model undershoots impact by 3.3× **and** overshoots Q4+
by 2–14×. It is **one** defect (a phase shift), not two. **[stated]**

### 3.2 Activation evidence — and why I do not accept the ABANDON verdict as settled

Phase A **was** executed (`data/pac_blocks/estimate_comfx_news.m` →
`results_comfx_news.txt`, run 2026-07-26): a local projection of the RER gap on an AU-exogenous
US$ commodity surprise, HAC Newey–West L = h+4, three sub-samples, two `rho` variants.

- **K4 does not fire.** `b_0(1993Q2+) = +0.1838`, HAC `t = +2.20`, inside the anticipated data
  band [0.062, 0.166]. The channel is significant and correctly signed on impact. **[stated]**
- **K5 fires as computed.** The estimator's whole-profile weighted AR fit over h = 0…12 implies
  `rho_rp_com = 0.90 > 0.85`, and its own verdict line reads **"ABANDON... DO NOT WIRE."**
  **[stated]**

**I re-derived K5 independently and it does not survive.** The measured LP profile is not an AR(1)
at all: it collapses from 0.1838 (h=0) / 0.1928 (h=1) to 0.0366 (h=2), −0.0195 (h=3), −0.0150
(h=4) — i.e. **to zero within a year** — and then *re-rises* to 0.0926 at h=7 and 0.0796 at h=9.
Refitting `b_h = b_0·ρ^h` on nested windows with the same inverse-HAC-variance weights
(`scratchpad/vfy_k5_window.m`, run this session): **[stated]**

| fitting window | implied ρ | K5 (>0.85)? |
|---|---|---|
| h = 0…2 | 0.625 | no |
| h = 0…3 | 0.565 | no |
| h = 0…4 | 0.545 | no |
| h = 0…6 | 0.605 | no |
| h = 0…8 | 0.770 | no |
| **h = 0…12** | **0.860** | **FIRES** |

**K5's verdict is entirely determined by the fitting window.** K5 was designed to catch "the
impact response does not decay — it is `beta_s_tot` in disguise". What the data actually show is
the opposite: **the impact response decays fast** (ρ ≈ 0.55–0.63 on the impact window, near the
spec's 0.35 working value), and there is a **separate, later, medium-horizon response** at h=6–9
that the single-AR(1) test cannot represent and therefore misattributes to persistence. The
estimator half-acknowledged this ("secondary bump at h=6–9 not explained by a clean AR(1) decay")
but let the test fire anyway. **[stated] for the arithmetic; [inferred] for the interpretation.**

Note the h=6–9 bump plausibly *is* the NFA/FEER leg that M7 independently identifies as owning
63.3% of the Q13 appreciation — i.e. the two findings may be the same object seen twice.
**[inferred]**

### 3.3 Why it was wired, and the honest status

The block is **wired, gated `@#if COMFX`, DEFAULT 0**. Gating is by preprocessor rather than a zero
parameter deliberately and correctly: `rp_com` is a **new state**, so a zero-coefficient default
would still change the model dimension and append a root even when inert; `@#if` excises the block
and guarantees literal bit-identity. **[stated]**

**The wiring was done against the spec's own K5 branch**, on an explicit implementer instruction
that superseded the spec on that point. The implementer documented this tension prominently in the
`.mod` rather than burying it, which is the right call. But the plain position is: **§4.3 is not
closed, and the wire/abandon question is genuinely open** — the adjudication said K5 firing reverts
to do-not-wire, the artefact says ABANDON, the block is in the tree, and my re-derivation says the
test that fired is mis-specified for this profile shape. **That is the single item most needing the
principal's decision.** No re-adjudication should be attempted without re-running Phase A with a
decay test that separates the impact window from the medium-horizon response.

### 3.4 Adjacent findings, correctly escalated rather than bundled

- **M6 — undocumented regime asymmetry.** The `PVMODE_iuip==1` `s_gap` branch (used by
  **HYBRID and full-MCE**) carries **no `beta_s_tot` term at all**. Confirmed by direct Dynare IRF:
  the Q1 commodity elasticity of `s_gap` is **−0.0134 — wrong sign, the AUD *depreciates* on a
  commodity boom** — in the regime CLAUDE.md designates for IRF/scenario work, only correcting by
  Q4+. This is a wiring gap, not a re-litigation of the closed `beta_s_tot` value. **[stated]**
- **M7 — the medium-horizon overshoot has a named owner.** `rho_s`-accumulated attribution of a
  10pp `eps_pcom` IRF at Q13: **NFA/FEER 63.3%**, direct `beta_s_tot` 21.2%, real-long UIP 10.1%,
  PPP 3.3%, **UIP-PV only 2.1%**. This **refutes** the long-standing `au_pac.mod` comment claiming
  the UIP/monetary-reaction channel carries the transitory commodity appreciation — same class of
  defect as the ESAT-BVAR mislabel, and corrected this session. **[stated]**

---

## 4. Independent verification (my own runs, not the reports')

### 4.1 Gate battery — run from scratch, default settings

| Gate | Committed | **Measured by me** | Verdict |
|---|---|---|---|
| `check_bk_var` (REGIME=0/VAR) | 1.000000 | **1.000000** | PASS, exact |
| `check_bk` (HYBRID/REGIME=2) | 1.087599 ≤ 1.088043 | **1.087599** | PASS, exact |
| `DYN_FLAGS="-DREGIME=1" check_bk` (full-MCE) | 2.216785 ≤ 2.221267 | **2.216785** | PASS, exact |
| `check_gn_residuals` | 1.11e-16 | **1.11e-16**, all 5 blocks sum to 1.000000000000000 | PASS, exact |
| `repin_irf` → `CURRENT_IRF_PINS.txt` | — | **`git diff` EMPTY** (re-confirmed via `git status`) | bit-identical |
| `derive_nominal_pins` self-assert | — | **PASS (4/4)** | PASS |
| `derive_supply_pins` self-assert | — | **PASS** | PASS |
| `assert_ss_resid` (all runs) | — | 4.441e-16 | PASS |

**The commodity channel is genuinely inert at its default. Verified by me, not taken on report.**
**[stated]**

### 4.2 COMFX=1 gates — I ran these too, and found a defect doing it

The adjudication's binding condition K1 required running all three gates **with** `-DCOMFX=1`; the
gate report covered only the default-off state. I ran them:

| Gate, `-DCOMFX=1` | Measured | vs committed default-off |
|---|---|---|
| VAR | 1.000000 | identical |
| **HYBRID** | **1.087599** | identical |
| full-MCE | 2.216785 | identical |

**K1 does not fire.** The block-triangularity argument — spectrum(augmented) = spectrum(current) ∪
{`rho_rp_com`} — is now **RUN, not inferred**. **[stated]**

**Defect found and fixed while doing this.** The COMFX header's own prescribed verify command was
`DYN_FLAGS="-DCOMFX=1" ... check_bk`. But `check_bk.m:17` does `flags = getenv('DYN_FLAGS')`, which
**replaces** its default `-DREGIME=2` rather than appending. So that command silently builds
**REGIME=0** (the `.mod` default), reports `max|eig| = 1.000000`, and **PASSES against the HYBRID
band without ever constructing the HYBRID model** — a false PASS. I hit exactly this: my first
"HYBRID + COMFX" run returned 1.000000. Corrected the `.mod` comment to require explicit regime
flags (`-DREGIME=2 -DCOMFX=1`) and recorded the measured values there. The `.mod` still parses and
the HYBRID gate still passes after the edit (comment-only change). **[stated]**

This trap is **not COMFX-specific** — it applies to any future `DYN_FLAGS` composition. Carried as
an owed item.

### 4.3 Paper rebuild

`documentation/rdp/build.sh` run once. **`main.pdf` written, 1.50 MiB, exit 0, and a grep of the
fresh log for undefined references/citations returns ZERO matches.** Remaining warnings are
cosmetic only (five overfull `\hbox` in a data table, one underfull, two out-of-boundary
annotations). **[stated]**

**I swept for stale published numbers first, and found five.** The regenerated
`results_wage_phillips.txt` contradicted what the paper cited *from that very file*, and the new
W1 disclosure paragraph contradicted text 20 lines above it. Corrected:

1. `tables/tab_est_wage.tex` — Panel B was entirely stale against its own named source. Updated to
   the current vintage: `λ̂_w` −0.1096→**−0.1043**, `γ̂_w` −0.1970→**−0.3333**, `κ̂_w`
   0.3220→**0.2591** (s.e. 0.163, t=**−1.59**), R² 0.260→**0.175**. Critically, the status column
   read "**significant**" — it is **not** (t = −1.59); corrected.
2. `tables/tab_est_wage.tex` — `κ_w` status "Estimated (rescaled)" → **"Calibrated–disclosed"**;
   the false `estimate_wage_phillips_pv.m` source citation replaced with the true provenance.
3. `sections/S07_labour.tex` — the provenance paragraph rewritten with the true estimator, commit,
   date and retired regressand, explicitly correcting **both** prior attributions.
4. `sections/S07_labour.tex` — the "raw OLS slope 0.3220 (t = −2.09)" citation, stale against the
   regenerated file, → 0.2591 (t = −1.59), **and flagged as not significant**.
5. `sections/S07_labour.tex` §candid-limitations — read `κ_w` is "an estimated-and-twice-rescaled
   transform of a **significant** PV-equation slope estimate". Directly contradicted the new
   disclosure. Rewritten to state it is *not* in the estimated-and-significant category.

Plus one **mislabel found incidentally**: `appendix/D_parameters.tex` listed 351.7 as
`κ_{w,Okun}`, "**Okun coefficient** (emp → output gap)", status "Est". There is **no
`kappa_w_okun` parameter in the `.mod`** — the real Okun objects are `okun_coeff = −0.1143` and
`w_okun_*`. 351.7 is the wage-Phillips slack slope. Corrected symbol, description and status; a
`Cal-D` code added to the status legend. **[stated]**

---

## 5. Owed items

**Blocking / needs a human decision**

1. **Commit.** Tree is dirty; 14 tracked files modified, 12 untracked. Then the four-leg Tier-3
   (`dynare/aux/check_tier3_sync.sh`) on the resulting **clean** tree — it git-mutates and restores.
2. **Ratify the AC-B5 deviation.** An explicit STOP instruction was not followed. Diagnosis is
   sound and documented; the deviation still needs sign-off rather than discovery in a footer.
3. **Decide §4.3 / COMFX.** K5 fired; my re-derivation shows the verdict is window-driven. Wire /
   abandon / re-test with a two-component decay model. **Do not flip COMFX's default to 1 without
   this decision.**
4. **`data/pac_blocks/results_wage_phillips_constrained_precovid.txt` is a tracked-file diff** made
   by W1, not by the publisher pass (committed content 03-Jul pre-`dln_prod`-fix, κ=0.1127; new
   content current-vintage, κ=0.0595). It was regenerated by its own committed estimator and the
   before/after is documented — but it must be flagged **separately** from the publisher change at
   commit time.

**Diagnosed but unresolved**

5. **`eps_10y` (32.5×) and `eps_q` (12.9×)** — both **[inferred]**, neither isolated. A variance
   decomposition of `pv_i` and of `yhat_au`'s control-shock loading is the natural next step. The
   round should not be circulated for decision use until these are understood.
6. **Wild baseline across the whole unconditional forecast** — cash rate 8.01%, 10y 9.52–11.08%,
   wage growth +7.09→−9.34. Flagged and printed, not fixed.
7. **URATE fan overshoots the OOS yardstick** 1.94× at h=1 and 5.9× at h=8. Single-scalar `c`
   accepted as-is pending a per-variable calibration redesign.
8. **M6** (no `beta_s_tot` in the MCE `s_gap` branch → wrong-sign Q1 commodity elasticity in the
   IRF/scenario regime) and **M7** (NFA/FEER owns 63.3% of the Q13 overshoot) — own register items,
   not actioned.
9. **`.mod` measurement shock on `u_meas_rep`** — the structurally correct fix for the `eps_n_nm`
   19× finding. Full three-regime gate battery; own session.

**Smaller, but real**

10. **`DYN_FLAGS` replaces rather than appends.** Fixed in the COMFX comment, but the trap is
    general and `check_bk.m` still has no guard. Consider asserting the resolved regime.
    **Related, also unfixed:** a non-default gate run **overwrites the committed per-regime gate
    report**. I hit this — my `-DREGIME=1 -DCOMFX=1` run rewrote
    `dynare/check_bk_report_regime1.txt`'s `config flags:` line while leaving the eigenvalue
    identical, so a committed COMFX-on pin would have been indistinguishable from the default.
    I restored it by re-running at the default and verified the diff is empty. `check_bk.m`
    already guards `check_bk_report.txt` this way; the per-regime files are unguarded. **[stated]**
11. **`irf_uncertainty_bands.m` `rel_se = 0.2003/0.1793`** comes from a stale 03-Jul artefact
    matching no live estimator. Flagged in-file, deliberately not recomputed (would move a
    published fan without re-pin sign-off). Needs re-sourcing or a documented justification.
12. **`documentation/rdp/_inventory/parameters_db.md:169`** still lists `kappa_w = 17.0`
    "Estimated". Not compiled into the PDF, so it is not a published error, but it is stale.
    Left untouched deliberately — it is an inventory of a rewrite process I did not want to edit
    blind. **[stated]**
13. **P1 deferred four** — eight legacy diagnostic scripts still on the 10-observable map;
    `eps_n_nm`'s "Private demand" shock-group membership now mislabels measured-unemployment
    surprises in every OPS decomposition; `INDUSTRY_BACKTEST_C6_NOTE.md` on a mixed vintage.
14. **Scratch debris**: `scratchpad/vfy_k5_window.m` (mine), `scratchpad/probe_itemA.m`,
    `dynare/c1_comfx_*.m`, `dynare/w1_kappa_sweep_*.m`. Nothing reads them; human decides.

---

## 6. One-line status

Wage anchor **resolved and correctly reclassified without moving the parameter**; publishers
**fixed and materially more honest**, with one acknowledged deviation and a fan that is now too
wide rather than absurdly too narrow; commodity mechanism **built, estimated, and left off** with
its kill criterion **contested on evidence I generated**. Every gate at its committed value, pins
bit-identical, paper clean. **Nothing committed.**
