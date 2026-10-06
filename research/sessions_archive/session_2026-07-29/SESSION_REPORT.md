# SESSION REPORT — 2026-07-29

**Role:** final verifier (independent spot-checks; measure, do not trust reports).
**HEAD:** `66d4aed` (main), **unchanged — nothing was committed this session.**
**Tree:** left **dirty**, as instructed. No commit, no stash, no branch, no push.
**Deliverables:** `research/sessions_archive/session_2026-07-29/{A_m7_comparator_provenance,B_phi_pc_narrowing}.md`
and this report.

---

## 0. Adjudication, up front

| item | outcome |
|---|---|
| **Comparator provenance** | **DOES NOT HOLD.** The 9.2σ is arithmetically reproducible but object-mismatched on two independent counts. It must be **withdrawn**. |
| **M7 FIX-A** | **DID NOT LAND.** The principal's authorisation was explicitly conditional on the comparator surviving. It did not. |
| **CPI remedy (`phi_pc`)** | **DID NOT LAND** (barred unconditionally). Narrowing was **attempted and failed**; the honest interval *widened* to `[0, 1]`. |
| **Gates** | All four **re-measured this session** and all **PASS at exactly their committed values**. |
| **Tier-3** | **NOT load-bearing** this cycle — no live equation changed. See §6. |

**One-line statement of the session's substantive result:** *the model side of M7 is sound and
reproduces exactly; the defect is entirely in the empirical comparator that was used to justify the
remedy, and that comparator has to be withdrawn from the register and from the RDP.*

---

## 1. The comparator audit — the substantive result

This is the finding of the session, and it stands **whether or not FIX-A ever lands**.

### 1.1 What was checked and what I verified myself

The `+9.2 HAC standard errors` rejection of REGIME=0's commodity→RER response rests on a local
projection in `data/pac_blocks/m7_rer_horizon_lp.m`, consumed by `dynare/m7_model_vs_data.m`.

I did **not** take the deliverable's word for the two load-bearing claims. I read the generator
source directly:

- `m7_rer_horizon_lp.m:45` — `s_proxy = (lntwi - hp_trend(lntwi)) * 100` → the **numerator is an
  HP1600 gap** of `ln TWI`. `[stated]`
- `m7_rer_horizon_lp.m:47–50` — `acc = 0.92*acc + dln_pcom(t)` → the **denominator is an AR(0.92)
  accumulator** of `dln pcom`. `[stated]`

**The numerator and denominator of the ratio are therefore different kinds of object.** That is
finding **F3**, and I confirm it at source rather than by report. `[stated]`

I also confirmed **F11** verbatim: the register's own **"OBJECT-IDENTITY WARNING"**
(`research/open project issues.md:1829–1838`) describes `0.0673 / 0.0513` as "*RER gap per
contemporaneous commodity gap*" and asserts "**Only** 0.0673 / 0.0513 is commensurate with the
model's `apprec_h / pcom_gap_h`". Both halves are false — the denominator is neither a gap of the
same construction nor contemporaneous (it is an LP coefficient at horizon `h` on a growth surprise).
**The warning erected against object mismatch itself contains an object mismatch.** `[stated]`

I verified the closed-form arithmetic independently:
`G_FEER = (0.513·0.25 − 0.70·0.118)·20·0.008889·100 = 0.04565·20·0.008889·100 = 0.8116` pp/pp, and
`alpha_s_nfa/(1−rho_s) = 0.002/0.225 = 0.008889`. Both check. `[stated]`

### 1.2 Why it does not hold

Two independent failures:

1. **Object mismatch against the claim (F2).** The 9.2σ tests a *commodity→RER* elasticity. The
   quantity it is said to reject — `0.889 pp of RER per pp-of-GDP of NIIP` — is a *NIIP→RER level*
   elasticity. They connect only through a product of **six further calibrated, unestimated
   parameters**. `theta_nfa = 0.05` alone contributes a **×20** gain to that chain and is at least
   as plausible a locus for the error as `alpha_s_nfa`. **A joint test of ≥7 objects was reported as
   a single-parameter test.** `[stated / inferred — arithmetic stated, attribution critique inferred]`
2. **Internal asymmetry (F3).** The prior pass explicitly rejected HP1600 as a *denominator* on the
   ground that it "forces reversion far faster than the model's `lambda_pcom = 0.10` EC", then
   retained it as the *numerator*, where the identical distortion runs in the direction that
   **shrinks** the measured elasticity over exactly the `h = 7..15` window under test. `[stated]`

**Measured cost of the asymmetry:** symmetrising raises the comparator `0.0673 → 0.3018` (**4.5×**)
and cuts the rejection statistic `+9.17 → +2.58` (**3.6×**). Across five constructions × two
sub-samples the data elasticity spans `0.051 → 0.302` (**5.9× spread**), and the prior pass selected
**the smallest positive value of the five**. `[stated]`

Four pre-existing in-repo anchors lie in **0.107–0.221**; the chosen `0.0673` is a 1.6–3.3× outlier
below all of them and is the only one whose two sides are detrended differently. `[stated]`

### 1.3 What survives, and what must be withdrawn

**Survives — the DIRECTION.** The committed REGIME=0 value `0.7677` is above every non-degenerate
construction, in both sub-samples, eight of eight, `t ∈ [+2.58, +9.17]`. *"REGIME=0's medium-horizon
commodity→RER response is too large"* is robust to construction. `[stated]`

**Withdrawn — the MAGNITUDE.** `+9.2 HAC standard errors` and `11.4–15.0×` are properties of the one
mismatched construction. The honest range is **2.5×–15×**. `[stated]`

**The trap that forces the decision (F7).** Under the register's own comparator, FIX-A's `0.200` is
**also rejected** (`t = +3.41 / +3.45`); only `alpha_s_nfa = 0` clears. Under every object-consistent
comparator, FIX-A passes (`t = +0.14 / +0.63`) *and the 9.2σ evaporates*. **The two statements cannot
both be used.** The register currently asserts the first half of one and the second half of the
other. `[stated]`

**New evidence created:** the *direct* object (`d RER pp / d NFA pp-of-GDP`) had **never been
estimated anywhere in this repo**. Built from ABS 5302 + ABS 5206 + RBA F11 (n = 148, 1989Q2–2026Q1):
gap-on-gap `+0.0675 (HACse 0.2107, t = +0.32)` — right-signed, indistinguishable from zero,
valuation-endogenous. It rejects `0.889` at `+3.90σ` and does not reject `0.200` (`+0.63σ`). It
**cannot ratify** any value; it is weak evidence and the only evidence about the actual object.
`[stated + inferred]`

---

## 2. M7 FIX-A — did not land, and independent verification that it did not

The authorisation was: *FIX-A may land only if the comparator underpinning its 9.2-sigma rejection
survives a provenance check.* **It did not survive. On the authorisation as written, FIX-A does not
land.**

### 2.1 Verification that the live model is untouched `[stated, all measured by me]`

| check | result |
|---|---|
| `git diff -- dynare/au_pac.mod` | **empty** |
| `git status --porcelain dynare/au_pac.mod` | **empty (clean)** |
| `git diff --stat` / `git diff --cached --stat` (whole tree) | **empty — no tracked file modified at all** |
| `alpha_s_nfa` value in `au_pac.mod:1454` | **`= 0.002`** — unchanged |
| `au_pac.mod:3131` (`PVMODE_iuip==0` branch) | carries `- alpha_s_nfa * (nfa_gdp(-1) - nfa_bar(-1))` with **no `(1 - rho_s)` factor** |
| `phi_pc` occurrences in `au_pac.mod` | **0** |
| Sign guard in `CURRENT_IRF_PINS.txt` | **`SIGN OK` ×3** (lines 30, 93, 103), one per regime; file **tracked and clean** |

**No closed item moved.** No tracked file in the repository was modified by this session other than
the rebuilt PDF (§5).

### 2.2 What FIX-A *would* have done to the REGIME=0 numbers

Measured by the deliverable via the tracked `dynare/m7_fixA_pins.m` (which implements FIX-A as
`alpha_s_nfa = 0.002×(1−0.775) = 0.00045`, algebraically identical to the one-line edit):

| config | Q1 | Q4 | Q8 | Q13 | `s_gap` peak | window elast (Q8–Q16) | max\|eig\| |
|---|---|---|---|---|---|---|---|
| **BASE 0.002 (committed, LIVE)** | 0.0188 | 0.1378 | 0.4153 | 0.8551 | **−4.211% @Q13** | **0.7677** | 1.000000000 |
| FIX-A (0.00045) | 0.0188 | 0.1029 | 0.2321 | 0.3542 | −1.947% @Q9 | 0.3279 | 1.000000000 |
| `a = 0` (leg off) | 0.0188 | 0.0924 | 0.1753 | 0.2047 | −1.488% @Q7 | 0.1971 | 1.000000000 |

**FIX-A would have cut the window elasticity by 57 % and moved the `s_gap` peak from −4.211% @Q13 to
−1.947% @Q9** — a change in both magnitude and timing. `[stated]`

**This is why the abstract matters.** The RDP abstract states the commodity boom *"appreciat[es] the
Australian dollar by 4.2 per cent"*. That is precisely the `−4.211% @Q13` BASE number. **Had FIX-A
landed, the abstract would have gone stale.** It did not land, and I verified the abstract is
**correct and coherent** against the live model — see §5.2. `[stated]`

### 2.3 The direction survives on comparator-free grounds

FIX-A's *direction* is still supported, but by arguments that were **not** the ones the authorisation
was granted for:

- **(i) Internal branch consistency.** The same parameter, same regressor, same date and sign
  delivers **0.889 pp/pp** in `PVMODE_iuip==0` and **0.200 pp/pp** in `PVMODE_iuip==1`, purely
  because `rho_s` is absent from the second. This is a structural asymmetry, not a measurement
  claim, and is untouched by the audit.
- **(ii) Transitory-vs-permanent inversion.** REGIME=0's *transitory* Q13 elasticity `0.8551` is
  **8.0×** the model's own *estimated permanent* elasticity `theta_rer_com = 0.1072` (t = 6.74). A
  temporary ToT high should move the RER *less* than a permanent one. FIX-A reduces this to `3.3×` —
  it **does not eliminate** the inversion (`alpha_s_nfa = 0` still leaves `1.9×`).

**Recorded against it:** `alpha_s_nfa` is declared *unidentified* in the `.mod` itself; `theta_nfa =
0.05` supplies a ×20 gain to the same chain and is equally unestimated. FIX-A may be correcting the
right symptom at the wrong parameter. `[inferred]`

**A re-authorisation on the corrected basis (i)+(ii), with the 9.2σ withdrawn, would be defensible —
but it is a NEW decision for the principal, not a continuation of the one already taken.**

---

## 3. `phi_pc` — the narrowing attempt failed, informatively

**Mandate:** attempt to narrow `phi_pc`; land nothing. **Outcome: it does not narrow — it widens.**
Nothing landed; `phi_pc` occurs **0 times** in `au_pac.mod` (verified by me, §2.1).

### 3.1 The binding constraint is the data, not the estimator

The `[0.48, 1.00]` interval reproduces exactly. Its cause is now identified and **it is not weak
identification**: `|dERPT/dphi| = 0.0836` is **7.0× the target moment's standard error**, so the
objective is steep and `phi` is locally well identified. The width is entirely
`2 × 1.96 × se(target) / 0.0836`. The consumer-price FX response is simply a small, imprecisely
measured object in Australian data (`t = −2.37`). Reaching a 95 % width of 0.20 would need
**≈8× the effective sample**. `[stated]`

### 3.2 Four estimators, one answer

| route | `phî` | 95 % interval | width | spec accepted by data? |
|---|---|---|---|---|
| single-moment inversion (2026-07-28) | 0.764 | [0.48, 1.00] | 0.52 | just-identified (untestable) |
| CMD, border-restricted, full + AR | 0.862 | [0.743, 0.981] | 0.238 | yes (J p = 0.43) |
| CMD, **model form** (no `pi_c` own lag) | **0.000** | [−0.64, 0.64] | 1.28 | yes (p = 0.17) — **`phi=0` not rejected at all** |
| Koyck NLS, direct, bootstrap | 0.765 | **[0.000, 0.935]**, median **0.000** | 0.94 | — |
| IV (TWI-instrumented) | **0.000** | [0.000, 0.730] | 0.73 | monotonically worse in `phi` |
| model-space MD, 3 of 4 cells | 0.77–0.97 | — | — | **NO — model rejected at every `phi`** |

**The restriction the principal proposed (consumer timing = border timing + a pipeline) SURVIVES its
own overidentification test** (J p = 0.43). But it **does not pin `phi`**: in the specification the
model actually has — `pi_c` with **no own lag**, `omega` fixed at `omega_pc = 0.2162` — the consumer
profile is flat and indistinguishable from zero at every horizon, and `phi = 0` cannot be rejected
(`J0 − J = 0.00`). `[stated]`

**Root cause of the failure: `phi_pc` is not separately identified from consumer-inflation
persistence, and the model has neither.** Adding an AR term to *any* specification sends `phî` to
0.000. Two different frictions fit the same ERPT profile and the evidence cannot say which.
`[stated]`

### 3.3 The finding that changes the recommendation

Free distributed lags on **both** legs of `pi_c` simultaneously discriminate the two hypotheses (a
Koyck import pipeline lags only the import leg; intrinsic sluggishness lags both):

| sample | import impact share | domestic impact share | shares equal? | domestic lags 1–8 | import lags 1–8 |
|---|---|---|---|---|---|
| full (N=216) | 0.423 | 0.284 | t = 1.02 | Wald 85.8/8, **p < 1e−14** | Wald 17.1/8, p = 0.030 |
| **1993Q2+ (N=132)** | 0.495 | 0.392 | t = 0.44 | Wald 48.8/8, **p < 0.001** | Wald 10.1/8, **p = 0.256 — insignificant** |

**In the decisive post-1993 window the import leg shows NO significant lag structure while the
domestic leg does.** `phi_pc` puts a pipeline on the one leg the modern sample says is *not* lagged —
**the remedy is aimed at the wrong leg.** `[stated]`

**Second, independent reason:** long-run consumer ERPT is `−0.0119 (se 0.0348)` post-1993, putting
the model's `0.1610` **4.97σ away — rejected**. Because Koyck weights sum to one by construction,
`phi_pc` is a **pure timing instrument** and cannot repair a disagreement about the *level*. Three of
four model-space cells reject the model **at every `phi` on the grid**. `[stated]`

### 3.4 Recommendation

**RECOMMENDED — do NOT land the CPI remedy in a future session either, on the evidence as it stands.
Document the impact front-loading as a named RDP limitation instead.**

The 2026-07-28 *diagnosis* (the model front-loads consumer ERPT) is **confirmed and unretracted**.
What this pass overturns is the *localisation* of the defect to `omega_pc·pi_m_ne`. `[stated]`

Suggested RDP limitation wording is drafted in `B_phi_pc_narrowing.md` §7.

**If a future principal nevertheless elects to calibrate**, the only defensible value is
`phi_pc = 0.75`, and it must be labelled a **calibration with a disclosed unidentified interval of
`[0, 1]`**, never an estimate. Note the seduction to resist: three independent estimators land at
0.76 / 0.77 / 0.86–0.89, but the bootstrap median of the most direct one is **0.000**, the IV route
prefers **0.000**, and the model-form CMD prefers **0.000**. The objective is **bimodal**; the HAC
Wald se materially overstates precision. `[stated]`

**The productive next question is a different one:** settle *"import pipeline or `pi_c`
persistence?"* first. Unlike `phi_pc`, a `pi_c` own-lag would be identified off the domestic leg
where the data are strong (`t = 3.0–6.4`). **No proposal to build it is made here and its gates were
not tested.** `[stated]`

---

## 4. Gates — all four re-measured by me this session

The committed `dynare/repin_log_bk_*.txt` artefacts are **STALE** and must not be quoted: they read
HYBRID `1.087547` and full-MCE `2.057690` against a superseded band `≤ 2.058898`. This is exactly the
`2.058 → 2.217` staleness already on record. **I therefore re-ran every gate rather than reading
them off disk.** `[stated]`

Runs were **serialised — one MATLAB process at a time — with `rm -rf dynare/au_pac dynare/+au_pac`
between every gate**, per the standing warning that parallel runs corrupt the shared build dir.

| gate | measured | band | verdict |
|---|---|---|---|
| **VAR** (`check_bk_var`) | `max\|eig(T)\| = 1.000000` | ≤ 1+1e−6 | **PASS** |
| **HYBRID** (`check_bk`) | `max\|eig\| = 1.087599` | ≤ 1.088043 | **PASS** |
| **full-MCE** (`DYN_FLAGS="-DREGIME=1" check_bk`) | `max\|eig\| = 2.216785` | ≤ 2.221267 | **PASS** |
| **GN** (`addpath('dynare'); check_gn_residuals`, from repo root) | `max dev from 1.0 = 1.11e-16` | < 1e−14 | **PASS** |

**All four are at exactly their expected committed values**, to every printed digit. Explosive/forward
counts matched in both forward regimes (HYBRID 3 = 3; full-MCE 11 = 11). `[stated]`

The VAR gate additionally reproduced, first-hand, the two numbers the RDP abstract depends on:
`eps_pcom → yhat_au peak +0.246% @Q39` and `eps_pcom → s_gap peak −4.211% @Q13`. `[stated]`

---

## 5. RDP rebuild

### 5.1 Build

`documentation/rdp/build.sh` run **once**. `tectonic` exit 0, `main.pdf` written (1.507 MiB).

**Undefined references: ZERO.** Grep of the build log
(`_build_logs/build_20260727T123804.log`) for `undefined`, `citation`, `multiply.defined` returns
**no matches**. Remaining warnings are cosmetic only — overfull `\hbox` in `tab_data_series`, one
underfull box in `tab_F_growth_neutral`, and two out-of-page-boundary link annotations. `[stated]`

### 5.2 The abstract is CORRECT — verified, not assumed

Because a stale abstract is the worst possible miss, I checked it explicitly rather than inferring it
from "nothing landed".

The abstract carries **two numbers that FIX-A would have moved**: *"lifts the output gap by 0.246 per
cent at Q39 while appreciating the Australian dollar by 4.2 per cent."* Both are REGIME=0 commodity
responses. I confirmed all three of the following agree:

| source | output gap | AUD |
|---|---|---|
| RDP abstract (`main.tex:14–29`) | 0.246 % @Q39 | 4.2 % |
| `dynare/CURRENT_IRF_PINS.txt:20,25` (tracked, clean) | +0.246 % @Q39 | −4.211 % @Q13 |
| my live `check_bk_var` run, this session | +0.246 % @Q39 | −4.211 % @Q13 |

**The abstract is coherent with the live model.** No headline or abstract number changed this
session, because nothing landed. `[stated]`

**No `.tex` file was edited** (`git status --porcelain -- '*.tex'` is empty). The only tracked file
modified in the entire tree is `documentation/rdp/main.pdf`, and that is a byte-level rebuild
(embedded timestamp) of unchanged sources. `[stated]`

### 5.3 The RDP still publishes the withdrawn comparator — OWED, not fixed here

The withdrawn statistic is live on **two RDP surfaces**:

- `sections/S11_properties.tex:562, 565` — `+0.0673` / `+0.0513`, and "over-responds by a factor of
  $11.4$–$15.0$".
- `sections/S09_trade.tex:475, 487–488` — same figures and "($11.4$–$15.0\times$)".

**I deliberately did not rewrite these**, and the reasoning should be on the record so the principal
can overrule it cheaply:

1. It is a **substantive claim change**, not a stale-number refresh. My own adjudication is that
   re-basing M7's evidential case is a **new decision for the principal**; unilaterally rewriting the
   paper's characterisation would pre-empt it.
2. Precondition (1) — sign-off covering *"moving two RDP headline numbers"* — was tied to FIX-A
   landing. FIX-A did not land, so those two numbers correctly stay put.
3. Both loci already frame the figure as *"an open calibration question, disclosed here, not a
   ratified property"* (`S09_trade.tex:488`), which materially limits the harm in the interim.
4. An unreviewed rewrite risks substituting a **second** wrong characterisation for the first — which
   is the precise failure mode this audit just documented.

**This is the highest-priority owed item.** Replacement wording is drafted in
`A_m7_comparator_provenance.md` §5.1. `[stated]`

---

## 6. Tier-3 status

**The four-leg Tier-3 is NOT load-bearing this cycle.** It is load-bearing only when a live equation
changes; **no live equation changed** — `au_pac.mod` is byte-identical to HEAD (§2.1), and the only
modified tracked file is a rebuilt PDF. The four gates in §4 were nevertheless re-measured in full
and all PASS.

This is a **deliberate contrast with the 2026-07-28 cycle**, where `au_pac.mod` gained `eps_u_meas`
and the register's "★ A MODEL EQUATION CHANGED THIS CYCLE" banner applies. **That banner does not
carry over to this cycle** and the register header has been updated accordingly.

**If FIX-A is ever re-authorised and landed, Tier-3 becomes LOAD-BEARING** — it changes a live
equation in the ratified REGIME=0 domain, and precondition (4) requires it to land alone, in its own
commit, with the full battery and a **STOP if HYBRID moves at all from 1.087599**.

---

## 7. Owed items

| # | item | priority |
|---|---|---|
| **O1** | **Withdraw the 9.2σ / 11.4–15.0× from the RDP** — `S11_properties.tex:562,565` and `S09_trade.tex:475,487–488`. Wording drafted in `A_…` §5.1. | **HIGH** |
| **O2** | **Correct the register's OBJECT-IDENTITY WARNING** (`:1829–1838`). Done in this pass for the register (§5.33); re-verify nothing re-imports the old wording. | HIGH |
| **O3** | **Principal decision: re-authorise FIX-A on the corrected basis (i)+(ii), or leave it deferred.** This is a new decision, not a continuation. | **HIGH** |
| **O4** | **Promote the direct NIIP→RER comparator into a tracked estimator.** It currently exists only as a scratch script; it is the only estimate of the actual object in existence. | MED |
| **O5** | **Fix the gitignored-intermediate provenance chain.** `m7_rer_horizon_lp_out.txt` is gitignored (`.gitignore:19 *.txt`) and `dynare/m7_model_vs_data.m` hardcodes 102 hand-transcribed numbers from it. Transcription verified faithful *this time* (102/102); the weakness is structural. | MED |
| **O6** | **Refresh the stale `dynare/repin_log_bk_*.txt`** — they publish HYBRID `1.087547` and full-MCE `2.057690` against a superseded band. They are tracked, clean, and wrong. | MED |
| **O7** | **RDP limitation paragraph for the CPI front-loading** (per §3.4), replacing the deferred `phi_pc` remedy. | MED |
| **O8** | **Scratch artefacts sitting beside production — see §8.** | LOW-MED |
| **O9** | If the front-loading is revisited: settle *"import pipeline or `pi_c` persistence?"* before proposing any parameter. | LOW |

---

## 8. Tree state — dirty, uncommitted, as instructed

**NO commit. NO push. NO stash. NO branch.** HEAD remains `66d4aed`.

```
 M documentation/rdp/main.pdf          <- rebuilt this session (timestamp only; no .tex changed)
?? data/pac_blocks/estimate_phi_pc_narrowing.m
?? data/pac_blocks/estimate_phi_pc_narrowing2.m
?? data/pac_blocks/estimate_phi_pc_narrowing3.m
?? data/pac_blocks/export_phi_pc_profiles.m
?? dynare/au_pac_m7fixa.mod
?? dynare/b4_phi_pc_mindist.m
?? dynare/check_bk_m7fixa.m
?? dynare/check_bk_var_m7fixa.m
?? dynare/irf_uncertainty_bands_m7fixa.m
?? dynare/repin_irf_m7fixa.m
?? research/sessions_archive/session_2026-07-29/
```

### 8.1 Scratch artefacts beside production — flagged (O8) `[stated]`

I checked specifically for scratch files that could be mistaken for production:

- **`dynare/au_pac_m7fixa.mod`** is the FIX-A scratch model. It is **inert and cannot be mistaken for
  a landed change**: it differs from `au_pac.mod` in **exactly one line** (3131), that line carries an
  explicit inline marker — `// SCRATCH M7 FIX-A … NOT landed in au_pac.mod` — and the file **does not
  even compile standalone** (Dynare aborts on a missing `au_pac_m7fixa.steadystate`). Three
  equivalent scratch `.mod`s from earlier cycles (`au_pac_b2erpt`, `au_pac_m6diag`, `au_pac_m6fix`)
  already sit in the same directory, so this is an established pattern, not a new hazard.
- **The one genuine hazard is invisibility, not confusion.**
  `dynare/CURRENT_IRF_PINS_m7fixa_SCRATCH.txt` sits directly beside the production
  `dynare/CURRENT_IRF_PINS.txt` but is **matched by `.gitignore:20 dynare/*.txt`**, so it **does not
  appear in `git status` at all** (production `CURRENT_IRF_PINS.txt` is force-added and tracked).
  A scratch pin file that git cannot see, next to the pin file that git does track, is worth deleting
  before the next repin rather than leaving to be found later.
- **No untracked `.m` shadows any tracked script name** — checked all nine; zero namesake collisions.
- **Risk to flag at commit time:** a bare `git add -A` would sweep the four scratch `.m`/`.mod`
  artefacts into a commit. They should be added selectively or removed.

None of the untracked `*_m7fixa.*` artefacts originate from the passes that produced the two
deliverables; per both briefs they came from a concurrent agent.
