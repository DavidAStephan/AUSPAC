# SCOPE — full adoption of the ECB-MC `O`-target naming convention

> <!-- model-sha1: ff1c8d64c10e56147d0c5c3ae47927f6e81e47c9 | repo-head: eb2cf60 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-13 -->

---

> # ⛔ SUPERSEDED SAME DAY — DO NOT EXECUTE THIS DOCUMENT
>
> **Its central measurement is wrong, and the rename it scopes was CLOSED NEGATIVE on 2026-08-13
> (register §1.-41).** Read
> [`FINDINGS_target_convention_premise_check.md`](FINDINGS_target_convention_premise_check.md)
> instead. In summary:
>
> - **§0 below is false.** It claims a grep proves `_star`/`_bar` are never error-correction
>   targets. That grep misses them for two mechanical reasons: the price-block targets are named
>   `_star_**level**`, not `_star`; and `pcom_bar`/`nfa_bar` sit on the **right** of the minus
>   because the term is negated. There are **eleven** such error-corrections, plus a seventh
>   convention this document never mentions (`_target`).
> - **The true inventory is 25 targets across 7 conventions, not 10 across 2.**
> - **The rename would destroy information.** `_hat` is *bijective* with the six PAC blocks, so it
>   already encodes "has a belief satellite, a frozen h-vector, a `kappa_*_gn` term, a Tier-3 Leg A
>   obligation". A uniform `o_` prefix flattens seven semantic classes into one. The §6 "middle
>   option" (`_eq` → `_hat`) has the identical defect.
> - ECB-MC's `O`-prefix is a consequence of its variable names being **AWM database keys** — the
>   only composition slot a positional mnemonic leaves free — not a design insight worth importing.
>
> **What survives and is still useful:** §3 (the blast-radius table, independently reproduced and
> correct as written) and §4 (the bit-identity falsifier, correctly specified — reuse it verbatim
> for any future `.mod` rename). The error was in *what* was counted, not *how*.
>
> Adopted instead: **Check M** (`dynare/aux/check_target_convention.py`), which delivers the one
> genuine ECB-MC virtue here — a machine-enforceable naming rule — at zero model diff.

---

**Status: SCOPED, NOT STARTED, THEN CLOSED NEGATIVE. Nothing has been renamed, and nothing should be.**
Written for a session with no memory of the one that produced it.

---

## 0. Read this first — a correction to the claim that motivated this work

The comparison document
`research/comparators/ecbmc_code_comparison_2026-08-13/ECBMC_vs_AUSPAC_CODING_APPROACHES.md` asserts that
AUSPAC has *"three conventions for ECM targets (`c_hat`, `ln_x_eq`, `*_star_bar`) where ECB-MC
has one"*, and calls it *"drift, not design"*.

**That was measured properly afterwards and is too harsh.** `[stated]`, from the compiled model:

| suffix | count | role | is it an ECM target? |
|---|---|---|---|
| `_hat` | 12 | PAC long-run target | **yes** (6 of them) |
| `_eq` | 4 | trade/house-price ECM equilibrium level | **yes** (all 4) |
| `_star` / `_bar` | 33 | stochastic **trend** | **no — never** |

A grep for `*(X_star(-1) - …)` / `*(X_bar(-1) - …)` returns **nothing**: `_star`/`_bar` are
trends and are never the target of an error-correction. So AUSPAC does **not** have three
conventions for one role. It has:

- **one genuine inconsistency** — `_hat` vs `_eq` for the same semantic role (the long-run
  target of an error-correction), covering **10 objects**; and
- **two unsuffixed targets** that follow no convention at all: `ln_Leff_cyc` (target of
  `ih_hat`) and `ln_Q_E` (target of `ln_Q`, the GDP-E reconciliation).

**The job is therefore roughly 12 objects, not ~50.** That is materially smaller than the
comparison document implies, and whoever picks this up should not go looking for a phantom
`_star_bar` problem.

⚠ It also means the honest cost/benefit has shifted. The original recommendation was *"adopt the
rule for new targets, do not retrofit"*. The principal has since asked for the full rewrite to be
scoped, which is recorded here and is what this document does — but the smaller true scope is a
point **in favour** of doing it, not against.

## 1. The target convention

ECB-MC `[stated]`, wp3119 Appendix E: every error-correcting variable `X` is paired with a
target `OX` by mechanical prefix.

```
DE_BU_ITR   →  DE_BU_OITR     business investment, real   → target
DE_HH_COR   →  DE_HH_OCOR     consumption, real           → target
DE_LNN      →  DE_OLNN        employment                  → target
DE_MTR      →  DE_OMTR        imports, real               → target
DE_XTR      →  DE_OXTR        exports, real               → target
```

You read the long run off the name, with no lookup and no per-block memory.

## 2. The rename inventory

The 10 ECM targets plus the 2 unsuffixed ones. Proposed names follow the ECB-MC idea (`o_`
prefix on the *variable the target belongs to*) adapted to AUSPAC's lowercase style. **These are
proposals, not decisions — settle them before writing any code.**

| # | current | role / error-corrects | proposed | notes |
|---|---|---|---|---|
| 1 | `c_hat` | `ln_c_level` | `o_c_level` | |
| 2 | `ib_hat` | `ln_ib_level_nm` | `o_ib_level_nm` | |
| 3 | `ib_m_hat` | mining investment | `o_ib_level_m` | |
| 4 | `ih_hat` | `ln_ih_level` | `o_ih_level` | itself EC's to `ln_Leff_cyc` |
| 5 | `n_hat` | `ln_n_level_nm` | `o_n_level_nm` | |
| 6 | `piQ_hat` | `pQ_level_nm_cyc` | `o_pQ_level_nm` | |
| 7 | `ln_m_ne_eq` | `ln_m_ne_level` via `m_ne_gap` | `o_m_ne_level` | |
| 8 | `ln_m_e_eq` | `ln_m_e_level` | `o_m_e_level` | |
| 9 | `ln_x_eq` | exports | `o_x_level` | |
| 10 | `ph_eq` | house prices | `o_ph` | |
| 11 | `ln_Leff_cyc` | target of `ih_hat` | **leave** | also used as a general anchor elsewhere — renaming it would be wrong |
| 12 | `ln_Q_E` | target of `ln_Q` | **leave** | it is the expenditure-side GDP measure, not a target object |

**Recommendation on 11 and 12: do not rename them.** They are not target objects that happen to
be misnamed; they are ordinary variables that appear on the long-run side of an identity. Forcing
an `o_` prefix onto them would make the convention *less* informative, not more.

So the defensible rename set is **10 variables**.

## 3. Blast radius — measured, not estimated

`[stated]`, counted at the stamped sha1:

| target | refs in `au_pac.mod` | embedded in `h_pac_*` **parameter names** | refs in `aux/*.mod` | estimator files | RDP files |
|---|---|---|---|---|---|
| `c_hat` | 16 | 1 | 7 | 3 | 12 |
| `ib_hat` | 14 | 1 | 4 | 0 | 11 |
| `ib_m_hat` | 8 | 1 | 4 | 0 | 10 |
| `ih_hat` | 15 | 1 | 3 | 0 | 11 |
| `n_hat` | 11 | 1 | 3 | 3 | 10 |
| `piQ_hat` | 9 | 0 | 9 | 0 | 13 |
| `ln_m_ne_eq` | 5 | 0 | 0 | 0 | 6 |
| `ln_m_e_eq` | 5 | 0 | 0 | 0 | 6 |
| `ln_x_eq` | 6 | 0 | 0 | 1 | 7 |
| `ph_eq` | 15 | 0 | 0 | 2 | 10 |
| **total** | **104** | **5** | **30** | **9 files** | **up to 13 files each** |

### ⚠ The hazard that makes this more than sed

**Five of the targets are embedded in `h_pac_*` PARAMETER names**, e.g.
`h_pac_c_var_c_hat_lag_1`. Those names are **generated by the satellite models** in
`dynare/aux/` (`aux_consumption.mod` etc.), spliced into `au_pac.mod` by
`dynare/aux/patch_hpac.m`, and **`patch_hpac.m` asserts that the parameter-name sets match
exactly** before it will write. So a rename must be done on *both* sides in the same change:

1. rename the variable in `au_pac.mod`;
2. rename it in the satellite `.mod` files that declare the companion;
3. rename the `h_pac_*` parameters that embed it;
4. re-run `regen_hpac.m` → `patch_hpac.m --write`;
5. `check_belief_sync.m`, then the full `check_tier3_sync.sh` (Leg A is exactly this).

**Renaming `au_pac.mod` alone will fail Tier-3 Leg A**, and that is the guard working correctly.

Secondary consumers to update in the same change:
- `dynare/aux/check_pv_literals.sh` — the PV expressions are hash-pinned; if any renamed name
  appears inside `pv_*`, the hashes must be re-pinned (`--repin`) and the new pin committed.
- `documentation/rdp/_inventory/{var,param}_glossary.tsv` — hand-curated, read by the appendix
  generator. Rename rows here or Appendix C/D loses descriptions.
- `documentation/rdp/appendix/B_parts/*.tex` — authored equation entries are keyed by name;
  `check_appendix_b.py` B4 will flag every orphan.
- `dynare/aux/zero_loaded_verdicts.txt`, `zero_loaded_pin.txt`, `provenance_backlog.txt`,
  `documentation/rdp/_inventory/{undescribed,appendix_b}_backlog.txt` — all keyed by name; all
  are ratchets that will fire.
- `dynare/pins/CURRENT_IRF_PINS.txt` and the `paper_artifacts/` generators, if any renamed name
  is a pinned series.

## 4. The falsifier — non-negotiable

**A rename must leave the model numerically identical.** The verification is the same one used
for the 2026-08-12 narrative lift and the 2026-08-13 Beveridge removal, and it is what makes this
change safe to accept:

1. Snapshot the pre-change tree.
2. After the rename, **all five gate reports must regenerate BIT-IDENTICAL** —
   `check_bk_var_report.txt`, `check_bk_report.txt`, `check_bk_report_regime1.txt`,
   `check_gn_residuals`, `check_identities_report.txt`. They must **not appear in `git status`**.
3. Dimensions unchanged: 431 / 92 / 733.
4. `derive_nominal_pins` and `derive_supply_pins` re-derive and `error()` on divergence — they
   must pass untouched.
5. Tier-3 11/11.

If any gate report moves by a single digit, **the rename has changed the model and must be
reverted**, not adjudicated. There is no legitimate reason for a name change to move a number.

⚠ A pure `sed` on the `.mod` will *appear* to work and pass the stability gates while silently
breaking Tier-3 Leg A. The bit-identity of the gate reports is necessary but **not sufficient**;
Leg A is the check that actually binds here.

## 5. Suggested execution order

1. **Settle the target names first** (§2). Renaming twice is worse than renaming once.
2. Do it **one target at a time**, each as its own commit with the full falsifier run. Ten small
   verified commits beat one large one — and if a gate report moves, you know which name did it.
3. Start with `ln_m_ne_eq` / `ln_m_e_eq` / `ln_x_eq` — no `h_pac_*` entanglement, no satellite
   involvement, smallest blast radius. They prove the pipeline before touching consumption.
4. Do `c_hat` **last**: 16 `.mod` refs, 7 satellite refs, 3 estimators, 12 RDP files, and it sits
   inside the `pac_expectation_pac_c` h-vector expression that the P1/F3 recomposition seam
   already makes delicate.
5. Paper last of all, in one pass, then rebuild and re-run Check I + appendix B/C/D.

## 6. Honest assessment — should this be done at all?

**Arguments for:** the true scope is 10 objects, not 50; the convention is genuinely better than
what AUSPAC has; the verification story is strong and well-rehearsed; and the repo has just
demonstrated (twice) that it can execute a large mechanical change with a byte-identity falsifier.

**Arguments against:** it is a purely cosmetic diff touching ~150 references across the model,
six satellites, nine estimators and the paper, against a model under active adjudication; it will
churn every ratchet file; and the benefit — reading a target off its name — is already available
via `model_facts.py`. The `_hat` convention is also *internally* consistent for all six PAC
targets; the real inconsistency is only that trade and house prices use `_eq` instead.

**A middle option worth putting to the principal before starting the full rewrite:** rename only
the four `_eq` targets to `_hat`, making AUSPAC internally consistent on one suffix (10 objects →
4 renames, zero `h_pac_*` entanglement, no satellite regeneration, no Tier-3 risk). That captures
most of the benefit for roughly a tenth of the risk, and leaves the `o_`-prefix question open.

**This document scopes the full rewrite as asked. It does not recommend it over the middle
option.**

## 7. Sources

- `references/ecb-mc.pdf` Appendix E, pp. 69–80 — the `O`-prefix convention in situ.
- `research/comparators/ecbmc_code_comparison_2026-08-13/ECBMC_vs_AUSPAC_CODING_APPROACHES.md` §11 — where
  this was raised, and §0 above for the correction to it.
- `dynare/aux/patch_hpac.m` — the name-set assertion that makes this more than a text edit.
- Commits `39991e0c` (narrative lift) and `8f7d679b` (Beveridge removal) — worked examples of the
  bit-identity falsifier this rename must reuse.
