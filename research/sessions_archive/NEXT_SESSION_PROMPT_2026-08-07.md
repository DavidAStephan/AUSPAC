# Next-session prompt — AUSPAC, after the 2026-08-06 sessions

Paste the block below as the opening prompt. Everything above the rule is context for you, the
principal; everything below it is written to be handed to the agent verbatim.

Two sessions ran on 2026-08-06 and both are pushed (`bfb61f11`, `405cb641`). The register
entries they wrote are **§1.-12, §1.-13, §1.-14** — read those three first, they carry every
measurement this prompt refers to. `research/` is **gitignored**, so this file and the register
exist only in the working copy.

The prompt is written long and explicit on purpose. It front-loads a **traps** section because
four separate things cost real time on 2026-08-06, and three of them were me getting a fact
wrong and correcting it later rather than checking first.

---

## PROMPT

Continue the AUSPAC demand-vs-GVA wedge programme and the RDP hygiene work. Read `CLAUDE.md`
first, then `research/open project issues.md` **§1.-12, §1.-13, §1.-14** (all written
2026-08-06), then §1.-7 and §1.-8 for the older rulings they refer back to. Do not propose
anything before you have read those.

### State at handoff

- `main` is at **`405cb641`**, pushed, **tree clean**.
- Dimensions **421 endo / 93 exo / 700 param**. Do not quote 410/642 — that was stale in the
  paper for a week and is now fixed in five places including the abstract.
- Full battery **PASS**, including **Tier-3 all legs** on the clean tree.
- Wedge totals: **peak |D| 2.7608 pp**, **persistent (p4+) 2.3266 pp**.
- Pins are at the **2026-08-06 vintage**; Check F passes with 0 findings.
- Four diagnostic evidence files are now **tracked** (via `.gitignore` negation):
  `demand_va_wedge_table_report.txt`, `fiscal_multiplier_report.txt`,
  `demand_va_adding_up_report.txt`, `wedge_ec_attribution_report.txt`.

The wedge ranking is **`dynare/diagnostics/demand_va_wedge_table_report.txt`**. Regenerate it
(`matlab -sd dynare -batch "demand_va_wedge_table"`) rather than trusting the copy on disk, and
note it now **sorts on `p4+` (the h≥4 maximum), not the peak** — that is a ruling, see traps.

---

## TRAPS — read before you touch anything

These each cost time on 2026-08-06. Most are not in `CLAUDE.md`.

1. **Git hooks live at `core.hooksPath = .githooks/`, NOT `.git/hooks/`.** I looked in
   `.git/hooks`, found it empty, and told the principal no pre-commit hook was installed. Wrong
   — the hook exists, runs, and passed. Check `git config core.hooksPath` before concluding
   anything about hooks.

2. **Check F names the line where a claim STARTS, but the number may be on the NEXT line** if
   the LaTeX wrapped. A line-indexed patch script will silently skip those and report "MISS".
   Three of twenty did this. **Always re-run `check_paper_pins.py` after patching** — do not
   trust the patch's own success count.

3. **Curated glossary rows are treated as AUTHORED LATEX and are NOT escaped.**
   `documentation/rdp/_inventory/{param,var}_glossary.tsv` descriptions go into the appendix
   verbatim. A bare `_` in an identifier (`yhat_nm_resid`) breaks the build with "Missing $
   inserted". Write `\texttt{yhat\_nm\_resid}`. The **`.mod`-comment fallback path IS escaped**;
   the curated path is not. I hit this twice in one session.

4. **`make_appendix_tables.py` can ABORT, and when it aborts it leaves the previous,
   correct-looking output on disk.** It aborted on two guards — a bare `$` in `ag_xag_c`'s `.mod`
   comment (opens math mode) and an unmapped `⚠` (no T1 glyph). Both guards were *right* to fire
   and both are now fixed at the class level, but a new special character in a `.mod` comment
   will do it again. This is the §1.-2 failure shape: **a generator that cannot run looks
   identical to one that ran and agreed.**

5. **`export_model_object` must be re-run after ANY parameter change.** Otherwise
   `model_facts.py` and `check_weight_closure.py` refuse with "stale model object" — which reads
   like a failure but is the guard working. Command (from repo root):
   `matlab -batch "addpath('dynare/paper'); export_model_object"`. It does not compile or solve,
   so it is exempt from the concurrency hazard.

6. **`repin_irf` prints "ORDERING CHANGED — re-read Sec 11.1" against an older stored
   reference, not against the previous vintage.** It fired on 2026-08-06 and **the ordering had
   not changed** — MCE was already deepest on both `yhat_au` and `ln_Q`, and all three regimes
   moved by the same +0.0043. Diff the actual previous pin file before believing the banner.

7. **Tier-3's OK count is not a score.** It read **11/11** on one run and **10/10** on the next
   with every leg still passing — the "ratchet shrank" notice is itself counted as an OK. Do not
   read a lower count as a regression; diff the `+ Leg …` lines between runs.

8. **Tier-3 needs `au_pac.mod` clean** (only that file, not the whole tree). It git-mutates and
   restores. So the sequence for any model change is: change → battery → commit → *then* Tier-3.

9. **Never run two Dynare jobs concurrently.** They all own `dynare/au_pac/` and `+au_pac/`.
   MATLAB runs are slow: use background + poll, or timeouts up to 600000 ms.

10. **An unassigned Dynare parameter is NaN, not 0.** A derived assignment placed above its
    inputs yields NaN and the model then fails to solve behind nothing but a "parameters have no
    value" warning. Put derived assignments *after* everything they read.

11. **`resol` in Dynare 7 will not accept a populated `oo_.dr`.** To compare two parameter
    settings, recompile each arm and restore with `git checkout` from a clean tree.

---

## FACTS THAT ARE EASY TO MISREAD — get these right or the work goes wrong

- **`leak_*` is NOT an import content.** It is imports **plus net product taxes**. This mattered:
  the entire `iad` argument rested on "farm exports charged ~0.412 implied against the I-O's
  `leak_xag` 0.164", and `leak_xag` was the wrong object. The like-for-like import content is
  **`imp_xag` = 0.1416**, with `tax_xag` = 0.0227 — the heaviest product-tax wedge of any column,
  13.8% of that leg's leak. The I-O side was overstated by 16% and the real gap is **wider**, not
  narrower. `build_io_bridge.m` now emits `imp_*` and `tax_*` for every leg and every carve.

- **"The wedge IS the EC" does NOT mean "disclosed, nothing to fix".** `wedge_ec_attribution.m`
  measures that 85.8% of the persistent wedge is accumulated `theta_dem`/`theta_dem_nmk` drain.
  **That is near-tautological** — the EC is the model's only reconciliation channel, so almost
  any demand-vs-GVA mismatch is expressed as accumulated EC. Stages M/N/O/P each fixed a wedge
  that was ~100% EC-mediated beforehand, by giving the output an expenditure door so the EC no
  longer had to drain it. **EC% IS THE SYMPTOM, NOT THE DIAGNOSIS**, and it is **not a triage
  key**: `eps_nt`, which Stage P already fixed (−82%), scores 84.9; the unfixed `eps_pcom` scores
  100.1. The discriminator that works is the **`dominant` column** in `demand_va_wedge_table` — a
  SUPPLY-SECTOR label (MINING/DWELLINGS/AGRIC VA) means output moved with no demand counterpart.

- **`b0_m_e = +0.11` is CORRECT and must not be "fixed".** wp1044's `beta2 = -0.11` loads
  `(actual − target)`; AUSPAC's `m_e_gap` is `(target − actual)`, so `+0.11` **is** that estimate
  — there the sign flip is the convention. Its neighbour `b1_m_e` was genuinely wrong (+0.38 →
  −0.38, corrected 2026-08-06) because wp1044 eq (111) carries that term in the identical form
  AUSPAC uses. Both sites now carry comments saying which is which. Read them.

- **The wedge table's sort key is `p4+`, deliberately.** Do not "restore" the peak sort. The
  three rejected alternatives are argued **in the script at the sort**. A DEMOTED/PROMOTED block
  makes the effect visible (`eps_q` #1→#26, `eps_nmk` #4→#52).

- **The Leontief bridge DOES close.** `sum(B·f)/GVA = 0.999999998`, product-by-product 6e-09,
  and 1.19e-06 against the independently published Table 7. Any note you find claiming
  `1.0202` / "product-level 9.3%" describes the **pre-2026-08-04 basis** and is stale. I
  repeated that stale figure as a live caution and had to withdraw it.

---

## THE WORK, in the order I would do it

### 1. The Appendix B audit — the biggest concrete item, and it is a session of its own

`documentation/rdp/appendix/B_parts/` is **13 fragments, ~319 equations**, and claims to list
"every equation in `dynare/au_pac.mod` in closed mathematical form". **It is hand-written and it
is not machine-checked** — only Appendices C and D are. On 2026-08-06 I opened ~6 equations
while doing Stage P/R prose and **5 of them were wrong**:

- `B09` **B.FI.1**: `b0_g` and `phi_g` **swapped**, error-corrected to `ln_QN_nmk` instead of
  `ln_G`, and no deviation form on the AR.
- `B09` **B.FI.2**: gave `dln_ig` a stabiliser leg it does not have, and omitted its EC entirely.
- `B01` **`ln_QN_g_target`**: omitted `dln_y_star` altogether.
- `B03` **`c_hat`**: the slot labelled `c_hat` contained a garbled version of the SHORT-RUN
  equation.
- `B03`: **`diff(ln_c_level)` — the model's central PAC equation — was MISSING from the "full
  equation listing" entirely.**

All five are fixed. **On that sample rate the appendix's own claim does not hold.** Do not audit
it by hand. The right form is what §5.41 did for C/D: **a generator plus a bijection check**,
so that every equation in `M_` has exactly one appendix entry and drift becomes impossible.
Mirror `dynare/aux/make_appendix_tables.py` + `check_appendix_tables.py`. Expect the hard part
to be rendering `.mod` expressions as LaTeX; a defensible intermediate is a checker that
verifies *coverage and naming* (every equation named, no orphans) even if the maths stays
hand-written, because 4 of the 5 defects above were structural, not typographic.

### 2. The `iad` two-basis decision — measurement is done, the modelling call is not

§1.-13 discharged the precondition (register §1.-6's owed `s_c` decomposition). Both bases are
now measurable per leg. What remains is the **modelling decision** the principal held:

- The `iad` need was derived as `1 − routed VA`, and Stages M/N/O route VA explicitly, so the
  implied need is **shock-dependent**: farm exports route 0.663 under a DEMAND shock and ~0.164
  under a SUPPLY shock. A single `q_iad_xag` cannot be right.
- The two-basis split (an explicit demand leg and supply leg) is the structurally correct answer.
  It multiplies content constants and touches every `iad` twin, **energy and non-energy** — and
  the register carries a hard **both-twins-in-one-commit-or-neither** stop condition (§1.-6).
- **Target 0.1416, not 0.164**, if any `q_iad_xag` is built.
- What it unblocks: the mining capacity-margin absorber, i.e. the **MINING VA group, 0.3193 pp =
  13.7% of the persistent wedge**. And there is a clean negative worth knowing —
  `wedge_ec_attribution` measures the mining group's non-EC residual at **0.0014 pp**, so
  **there is no second defect hiding behind the missing mining door**. Build the door and the
  whole 0.3193 pp is addressable with nothing left to chase.

⚠ **Do NOT re-propose Stage Q** (a mining-capacity export push in `dln_x`). It was built,
measured and REFUTED — it made `eps_pcom` *worse* (+3.3%), because `b0_x = 0.3749` gives the
export ECM a ~1.5q half-life so a capacity push cannot reach an h≈30 peak. §1.-8 has the detail.

### 3. The residual worklist nobody has looked at

`wedge_ec_attribution_report.txt`'s RESIDUAL column is the part of the wedge the reconciliation
is **not even absorbing**: **0.3952 pp of 2.3266 pp**, and it is *concentrated*, not spread:

        eps_w      EC% 31      eps_pQ_nm  EC% 42      eps_ib_nm  EC% 49
        eps_pib    EC% 50      eps_COE    EC% 60      eps_lev    EC% 61

These are nominal and investment shocks. **Nobody has asked why their wedge is not EC-mediated.**
That is a genuinely new partition and it is the one thing the failed triage test did produce.
Start by reading the `dominant` column for each alongside the EC share.

### 4. Guard-surface gaps found on 2026-08-06 (small, cheap, worth closing)

- **No guard reads DIMENSIONS.** Check F reads IRF pins, Check G reads parameter *values*, and
  neither reads "421 endogenous / 700 parameters". That claim was wrong in five places including
  the abstract, since the 2026-07-28 commenting pass. `model_object.json` has the true counts —
  a five-line checker would close this permanently.
- **Check F's coverage is thinner than its PASS suggests**: it fully resolved **46 of 209**
  scanned paper claims. `S10`'s "+0.390 @Q4" was stale and Check F never reached it; the
  `n_ib`-for-`n_gi` error in `eq:govt_ownprod` was a *symbol* error a numeric guard cannot see at
  all. Widening resolution coverage is real work with a real payoff.

### 5. Standing register items, not started, in no particular order

- **Historical shock decomposition is BLOCKED** (§1.-0.5). It matters beyond itself: it is the
  evidence that would settle whether the free IS residual (`eps_q`/`eps_nmk`) is doing real work
  or absorbing measurement error, which is the precondition for the ECB-BASE/FR-BDF alignment of
  deleting it. §1.-13 ruled "leave and disclose" explicitly *pending* that evidence.
- **The 1.1183 determinacy margin is untracked and un-re-measured** (§1.-7). It is the only
  number standing between `check_bk` and having no ceiling, and it lives solely in an untracked
  file. `check_bk` now prints the cumulative margin (**76.3% consumed, 2.81% of level left**),
  which makes the exposure visible but not fixed.
- `share_iv_nom` / `share_GDP_sum_nom` equations remain **PARKED** (§1.-5) with a documented
  ripple chain.
- `nfa_reval = 0.45` unit-class question is **open as its own ticket** (§5.39).
- The forecast fan still fires **STOP-8** (§5.28).
- **10 unverifiable estimates** remain open from the provenance pass (§5.37).

---

## HARD PROHIBITIONS — do not re-litigate

Each has a documented verdict; re-opening one wastes a session and the register says so.

- **`theta_dem` = 0.05** — settled §1.-4, spectrum-load-bearing.
- **The `gamma_x` rescale** — the single largest lever ever measured (total |D| −14.1%) and
  **rejected on doctrine**: the F10 convention makes `gamma_x = 0.4` the deliberate TOTAL-basis
  elasticity with implied non-resource 0.82, published at `S09_trade.tex:87-89`. Any revisit must
  come from **estimation of the export block**, never from the identity.
- **Stage Q** — refuted, see above.
- **Do not make `ln_Q_div` carry `sup_rec_E`** — it zeroes the metric while changing no model.
- **Do not invent an AU fiscal-multiplier literature range.** Measured, not assumed: all ten
  reference PDFs were extracted and swept, and "multiplier" in a fiscal sense appears in exactly
  two, **both French**. Every AU source returns zero. ⚠ Note also that
  `research/model_build/programmes/fix_workflow_2026-07-23/C20-fiscal-benchmark.md` §2.4's "adopted AU evidence range"
  (0.30–0.55 / 0.50–0.80) is itself the §1.-11 **category error** — it brackets GDP *responses*,
  not multipliers, so it is off by ~1.955×. **Do not promote it to a benchmark.**
- The §5 closed list generally: `theta_cost=0`, `lambda_hyst=0`, `kappa_nfa=0`,
  `beta_s_tot=0.0003`, `lambda_rw_lvl=0.055`, `b_fill_n=0`, `a_to_stamp=1.50`, the imposed +1 PV
  restriction, the insulated belief VAR, the hand-rolled m=1 MCE recursion. `alpha_c_r=0` is
  **load-bearing**.

---

## STANDING RULES OF WORK

- **Every structural change gets a disable switch that is bit-identical at 0** (`chi_gnmk`,
  `chi_inc_norm`, `chi_xcap`, `chi_xagcap`, `phi_cap_rec`, `phi_sup_rec`), and derived constants
  are **computed in the `.mod`, never typed**.
- **Judge changes on structure, not on the ranked total.** Stage R moved the total by only −1.8%
  and made six hump shocks *worse*; it was adopted because the model was violating balanced
  growth. **Say which criterion you are using**, and if a change is good structurally but bad on
  the metric, say that too rather than picking whichever number flatters it.
- **Coefficient policy:** impose theory targets, estimate speeds and short-run dynamics,
  calibrate only where unidentified — and **disclose when you calibrate**. Note the 2026-08-06
  precedent: `b1_m_e` was framed by the register as "its own estimation decision", but there is
  **no AU energy-import volume series** in the repo, so it could not be estimated and the honest
  resolution was to match the cited source and re-label it calibrated-imported. **Check whether
  the data exists before accepting an "estimate it" framing.**
- **Never impose a stylised fact against a significant estimate** (lesson, 2026-06-14).
- **Evidence discipline:** mark claims `[stated]`, `[inferred]`, or `[assumed-absent]`. If you
  cannot find something, say so rather than assuming what "should" be there by FR-BDF/ECB
  convention.
- **Look model state up, don't grep for it:** `python3 dynare/aux/model_facts.py <name>`.
- **A gate report is not proof the gate ran.** Re-run rather than trust one whose provenance you
  cannot date.
- **Leave the tree dirty and report; the principal commits** unless explicitly asked otherwise.

## The battery, for any model change

1. `check_bk_var`, `check_bk`, and `DYN_FLAGS="-DREGIME=1" check_bk` — **all three**.
2. `check_nl`, `check_identities`, `check_gn_residuals`.
3. `python3 dynare/aux/check_structural_claims.py` (E), `check_weight_closure.py`,
   `find_dead_names.py`, `check_appendix_tables.py` (**now §3 item 7**),
   `check_prose_staleness.py --all` (advisory).
4. `export_model_object` if any parameter moved, then re-run 3.
5. `repin_irf` (+ `derive_nominal_pins`, `derive_supply_pins`) → then
   `python3 dynare/aux/check_paper_pins.py` (F) → **fix the RDP, never bypass**.
6. `irf_uncertainty_bands` (C18) and `C21_fragility_register_run`. ⚠ C21 **overwrites** its own
   results file, so comparing against it is circular — compare against the FAIL table in
   `C21-fragility-register.md`. The intended FAIL set is exactly `alpha_c_r=-0.95`,
   `alpha_c_r=-1.10`, `beta_cl=0.80`.
7. `bash dynare/aux/check_tier3_sync.sh` — **after** the commit (needs `au_pac.mod` clean).
8. Rebuild the paper: `bash documentation/rdp/build.sh`. ⚠ **The paper can silently fail to
   build** — check the exit code, not just the log tail.
