# FINDINGS — the `O`-target rename premise, re-measured; and why AUSPAC diverges from ECB-MC

> <!-- model-sha1: ff1c8d64c10e56147d0c5c3ae47927f6e81e47c9 | repo-head: eb2cf60 (stamp) / f5e80c6e (actual) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-13 -->

**Status: NOTHING RENAMED. Model bit-untouched. This document is a premise check on
`SCOPE_o_target_convention_rewrite.md`, plus the deeper divergence investigation the principal
asked for.**

**Headline: the rename was not started, because the scope document's central measurement is
wrong in both directions — the job is more than twice as large as scoped, and considerably less
justified.**

---

## 1. The scope document's §0 correction is itself false

`SCOPE_o_target_convention_rewrite.md` §0 states:

> A grep for `*(X_star(-1) - …)` / `*(X_bar(-1) - …)` returns **nothing**: `_star`/`_bar` are
> trends and are never the target of an error-correction.

**That grep returns nothing for two mechanical reasons, neither of them economic** `[stated]`:

1. **Wrong suffix.** The price-block targets are named `_star_level`, not `_star`. The pattern
   `X_star(-1)` cannot match `p_C_star_level(-1)`.
2. **Wrong argument order.** `pcom_bar` and `nfa_bar` appear with the target on the *right* of
   the minus — `(pcom_level(-1) - pcom_bar(-1))` — so a `X_bar(-1) - …` pattern misses them.

The correct sweep (all lagged error-correction differences in `au_pac.mod`) returns **eleven**
`_star`/`_bar` error-corrections that §0 says do not exist `[stated]`:

| line | error-correction term | target |
|---|---|---|
| 2841 | `b_ECM_pm_ne * (p_M_ne_star_level(-1) - p_M_ne_level(-1))` | `p_M_ne_star_level` |
| 2851 | `b_ECM_pm_e * (p_M_e_star_level(-1) - p_M_e_level(-1))` | `p_M_e_star_level` |
| 2862 | `b_ECM_pc * (p_C_star_level(-1) - p_C_level(-1))` | `p_C_star_level` |
| 2866 | `b_ECM_pib * (p_IB_star_level(-1) - p_IB_level(-1))` | `p_IB_star_level` |
| 2870 | `b_ECM_pih * (p_IH_star_level(-1) - p_IH_level(-1))` | `p_IH_star_level` |
| 2880 | `b_ECM_px * (p_X_star_level(-1) - p_X_level(-1))` | `p_X_star_level` |
| 3100 | `b_ECM_food * (p_food_star_level(-1) - p_food_level(-1))` | `p_food_star_level` |
| 3112 | `b_ECM_en * (p_energy_star_level(-1) - p_energy_level(-1))` | `p_energy_star_level` |
| 2219 | `lambda_pcom * (pcom_level(-1) - pcom_bar(-1))` | `pcom_bar` |
| 2687/2693 | `alpha_s_nfa * (nfa_gdp(-1) - nfa_bar(-1))` | `nfa_bar` |
| 2567 | `lambda_h * (h_gap(-1) - h_star_gap(-1))` | `h_star_gap` |

And a **sixth convention neither document mentions** — the `_target` suffix `[stated]`:

| line | term | target |
|---|---|---|
| 2899 | `b0_g * (ln_QN_gc_target(-1) - ln_G(-1))` | `ln_QN_gc_target` |
| 2903 | `b_ig * (ln_QN_g_target(-1) - ln_IG(-1))` | `ln_QN_g_target` |

This is not stale history. `p_C_star_level` and its `b_ECM_pc` leg entered the repo in the same
commit lineage (`3358b35a`, "P-A (FR-BDF pricing port)") `[stated]` — the `_star` names have been
error-correction targets from the start. §0 was simply mis-measured.

### The corrected inventory

| convention | count | targets | role |
|---|---|---|---|
| `_hat` | **6** | `c_hat`, `ib_hat`, `ib_m_hat`, `ih_hat`, `n_hat`, `piQ_hat` | PAC-block long-run target |
| `_eq` | **4** | `ln_x_eq`, `ln_m_ne_eq`, `ln_m_e_eq`, `ph_eq` | plain single-equation ECM equilibrium |
| `_star_level` | **8** | the eight price-level targets above | price-level ECM target |
| `_bar` | **2** | `pcom_bar`, `nfa_bar` | stochastic-trend EC anchor |
| `_star_gap` | **1** | `h_star_gap` | gap-space trend anchor |
| `_target` | **2** | `ln_QN_gc_target`, `ln_QN_g_target` | fiscal anchor |
| unsuffixed | **2** | `ln_Leff_cyc` (target of `ih_hat`), `ln_Q` (target of `ln_Q_E`) | ordinary variable used as anchor |
| **total** | **25** | | |

**The scope document says 10 objects across 2 conventions. The model has 25 across 7.** The
blast-radius table in §3 of the scope document is, by contrast, exactly reproducible — I
re-measured all ten rows and they are correct `[stated]`. The error is in *what was counted*, not
in *how it was counted*.

---

## 2. The finding that reverses the recommendation

Having measured it properly, the interesting result is not that the job is bigger. It is that
**the suffixes are not drift. They carry information, and the `O`-prefix cannot.**

### `_hat` is an exact marker for "PAC block"

`au_pac.mod` declares six PAC expectation objects — `pac_c`, `pac_ib_m`, `pac_ib_nm`, `pac_ih`,
`pac_n_nm`, `pac_pQ_nm` — one per satellite in `dynare/aux/` `[stated]`. The six `_hat`
error-correction targets are **exactly** the targets of those six blocks, with no exceptions in
either direction `[stated]`.

So in AUSPAC today, `X_hat` tells you: this target has a belief satellite, a frozen h-vector, a
`kappa_*_gn` growth-neutrality term, and a Tier-3 Leg A sync obligation. `X_eq` tells you it has
none of those — it is an ordinary contemporaneous equilibrium. That distinction is load-bearing
in this repo and it is **legible from the name today**.

A uniform `o_` prefix erases it. `o_c_level` and `o_x_level` would look identical while one is a
PAC target carrying five pieces of machinery and the other is a one-line algebraic definition.
**That is a net loss of information, and the scope document's proposed rename would cause it.**

The scope document's own "middle option" — collapse `_eq` into `_hat` — has the *same* defect for
the same reason, and is worse for being cheap enough to do casually.

### The two structural idioms differ too, and the naming tracks them

The `_hat` and `_eq` families are not merely named differently; they are **wired** differently
`[stated]`:

```
_hat  (inline-difference idiom, ECB-MC's own form):
    diff(ln_c_level) = b0_c*(c_hat(-1)-ln_c_level(-1)) + …      // the gap is anonymous

_eq   (named-gap idiom):
    x_gap  = ln_x_eq - ln_x_level;                              // the gap is a first-class endo
    dln_x  = g_x + b0_x*x_gap(-1) + …
```

The named-gap idiom exists because those gaps are *read by other equations* — `x_gap`, `m_ne_gap`
and `m_e_gap` all feed `tb_gap` at line 2733 `[stated]`. A rename that unified the naming without
unifying the idiom would advertise a uniformity the model does not have.

### The remaining six `_hat` variables are a genuine, separate inconsistency

`BLR_hat`, `MAPI_hat`, `MAPU_hat` are AR(1) smoothed indicators; `rKB_hat` and `yh_ratio_hat` are
auxiliary companion states (`rho_*_aux`, `eps_var_*`). **This** is real drift — `_hat` doing double
duty as "PAC target" and "smoothed latent thing" — and it is not what either document proposed to
fix.

**`g_hat` is worse than drift: it is dead.** `g_hat = ln_QN` is a bare identity and **no equation
reads it** `[stated]` — it survives only in the `var(log_deflator = LT_Y)` group, the `stoch_simul`
reporting list and the steady state. Three comments still described it as the live govt
error-correction target; the govt equations actually error-correct to `ln_QN_gc_target` /
`ln_QN_g_target`, which cumulate `dln_y_star` and have nothing to do with `g_hat`. Those comments
were **fixed on 2026-08-13** (comment-only, code verified byte-identical), and the replacement
asserts "`g_hat` feeds nothing live" in the exact phrasing **Check E** parses — so the claim is now
machine-tested against the reference graph rather than merely asserted.

**`g_hat` was then REMOVED** (register §1.-42), in a separate change with its own falsifier:
431/92/733 → **430/92/733**, source kept at `research/blocks/fiscal/g_hat_removal_2026-08-13/`. The falsifier is
unusually strong for a dimension change — **all five gate reports regenerated bit-identical**, the
C18 band report moved by its timestamp alone, and the IRF pin file moved only by its date stamp and
five signed-zero flips with **no** change to any non-zero value. Removing it also removed a
**published RDP error**: Appendix B.FI.4 printed `g_hat` as $\hat{g}_t = \Delta\ln g_t - g_g$
"entering domestic demand aggregates", when the equation was `g_hat = ln_QN` and it entered
nothing. That entry passed `check_appendix_b` throughout, which is precisely that guard's stated
limit — it tests coverage and naming, not the maths inside a correctly-named entry.

**Resolution for the five surviving non-target `_hat` names: pinned, not renamed.** `rKB_hat` and
`yh_ratio_hat` are embedded in `h_pac_*` parameter names
(`h_pac_ib_nm_var_rKB_hat_lag_1`, `h_pac_c_var_yh_ratio_hat_lag_1`) and declared in the satellites,
so renaming means a full regen plus Tier-3 Leg A for a purely cosmetic gain — **the same trade this
document rejects for the `o_` rewrite**, and it would be incoherent to accept it here. Check M
Section 4 pins all six as `HAT-KNOWN` and blocks a seventh, so the dilution stops where it is.

---

## 3. Why AUSPAC is written so differently from a model that is almost the same

The comparison document answers this with three causes (native `pac_model` vs frozen h-vector;
backward-deterministic vs stochastic BK; countries vs industries). Those are right. Measuring the
naming question turned up a fourth that is, for *naming specifically*, the dominant one.

### 3.1 ECB-MC's variable names are database keys. AUSPAC's are not.

This is the root cause, and it is visible in the data layer `[stated]`:

| | model variable | data key |
|---|---|---|
| ECB-MC | `DE_HH_COR` | `DE_HH_COR` — the AWM/ECB warehouse series |
| AUSPAC | `ln_c_level` | `au_consumption` (`au_pac_model_data.csv`) |
| AUSPAC | `yhat_au` | `au_ygap` |

ECB-MC's name must resolve in the ECB's data warehouse, so it must be a **mnemonic**: fixed-width,
positional, composed of registered segments (`DE_` country, `HH_` sector, `COR` concept).
Once names are mnemonics, the only free composition operator left is **prefixing an unused
letter** — which is precisely what `O` is. `DE_HH_OCOR` is not a design insight about
error-correction; it is the one grammatical slot the mnemonic scheme had available.

AUSPAC decouples the two namespaces, so its names are free to be *descriptive*
(`ln_ib_level_nm`) and its composition operator is naturally a **suffix**. Suffixing is why
AUSPAC can carry `_hat` / `_eq` / `_star_level` as *semantic classes* at all. ECB-MC could not
express that distinction in its scheme even if it wanted to.

**So the two conventions are not competing solutions to one problem. They are solutions to two
different problems, and each is right for its own constraint.**

### 3.2 ECB-MC replicates over a homogeneous axis; AUSPAC over a heterogeneous one

ECB-MC is 5 countries × **one template**. When you instantiate the same block five times, the
name must be *computable* — `name = f(country, sector, concept)` — so a mechanical grammar is not
a virtue, it is a **requirement**. A hand-authored name would break the fifth instantiation.

AUSPAC's five industries are not a template `[stated]` — named-equation counts by industry
suffix: mining 14, non-mining market 12, non-market 6, dwellings 6, agriculture 6. Mining carries
a commodity-price block and a separate PAC investment satellite that agriculture does not have;
dwellings is a quasi-industry with a housing stock. **There is nothing to generate**, so there is
no forcing function toward a generative grammar — and correspondingly no free lunch from adopting
one.

### 3.3 AUSPAC synthesises four parent models; ECB-MC descends from one

This is `[inferred]` on naming, but the pattern is striking. Each AUSPAC target convention matches
a *different* reference model in `references/` `[stated]` for the reference side:

| AUSPAC convention | matching reference | evidence in `references/` |
|---|---|---|
| `_hat` (PAC targets) | FR-BDF / the PAC literature | `\hat{}` is the standard target notation; wp736 is the source paper |
| `_eq` (trade, house price) | **PEER-A** | `xgseq`, `xmineq`, `xnceq`, `idweq`, `cnrseq`, `pgcomeq` |
| `_star_level` (price ECMs) | **PEER-B** | `pxgs_nc_star`, `pmgs_nc_star`, `py_nc_star`, `pgva_nc_star`, `pe_nc_star` |
| `O`-prefix | ECB-MC | `DE_BU_OITR` |

PEER-B's price-target grammar is `p<concept>_<sector>_star`; AUSPAC's is `p_<CONCEPT>_star_level`.
PEER-A's trade-equilibrium grammar is `<concept>eq`; AUSPAC's is `ln_<concept>_eq`. These are close
enough that coincidence is a strain.

**Read that way, AUSPAC's "three conventions" are a fossil record of block-by-block porting from
four parents** — the block came from PEER-B, so the target is `_star`; from PEER-A, so it is `_eq`;
from FR-BDF, so it is `_hat`. ECB-MC has one convention because it has one ancestor (the AWM
lineage) and one axis of replication.

That is a much better account than "drift, not design" — and it also explains why the
inconsistency has been so stable: each individual porting decision was locally correct.

⚠ It does **not** make the result costless. A reader who does not know the provenance sees
arbitrariness, and nothing in the repo currently states this mapping. That is the real defect,
and it is a *documentation* defect, not a naming one.

---

## 4. Recommendation

**Do not do the full `o_` rewrite, and do not do the scope document's middle option either.**

Both destroy the `_hat`/`_eq` PAC-vs-plain-ECM distinction (§2), which is real, exactly
predictive, and used daily. Both are now known to be ~2.5× the scoped size. Both churn every
ratchet file, six satellites, nine estimators and the paper, for a benefit — reading a target off
its name — that the suffixes **already deliver**, and deliver with more resolution than `o_`
would.

What the measurement does support, in ascending cost:

1. **Document the convention.** One table in the rationale doc: suffix → role → parent model.
   This is the actual missing artefact; §3.3 is most of it already. Zero model risk.
2. **Make it machine-checkable.** A check that every error-correction target carries a suffix from
   the sanctioned set, and that `_hat` is used **iff** the target belongs to one of the six PAC
   blocks. That is the ECB-MC virtue — a machine-checkable naming rule — obtained without a
   rename, and it would have caught this document's subject matter automatically.
3. **Fix the genuine drift only** (§2, last part): the five non-target `_hat` variables
   (`BLR_hat`, `MAPI_hat`, `MAPU_hat`, `rKB_hat`, `yh_ratio_hat`) and the misleading
   `g_hat` comments. Small, real, and it is the one thing here that is unambiguously an error.

### What was actually done (2026-08-13)

All three, in the cheapest form that closes them:

1. **Documented** — `research/AU_PAC_MODEL_RATIONALE.md`, "ECM target naming": the suffix → role →
   parent-model table, the two-idioms note, and the sign rule for reading target direction.
2. **Guarded** — `dynare/aux/check_target_convention.py`, pre-commit **Check M**. Section 1 the
   `_hat`⟺PAC bijection; Section 2 an inventory ratchet over a hand-adjudicated pin; Section 3 the
   sanctioned-suffix backstop; Section 4 `_hat` reserved, with the six known non-target uses pinned
   `HAT-KNOWN` so a seventh is blocked. Falsified with eight mutation tests — every defect class
   fires, the control passes, and the hook was proved to block then restored.
3. **Drift** — the `g_hat` comments fixed (comment-only, code byte-identical, and the replacement
   is now machine-tested by Check E). The five `_hat` names were **pinned rather than renamed**,
   for the reason given in §2: renaming them is the same cosmetic-diff trade this document
   rejects.

No `.mod` code changed. The three stability gates were re-run after the comment edit and all five
gate reports regenerated **bit-identical**; `model_object.json` diff is stamp-only (3 lines);
dimensions unchanged at 431 / 92 / 733.

---

## 5. What was verified, and what was not

`[stated]`, re-measured at the stamped sha1:
- dimensions 431 / 92 / 733; `model_facts.py --check` FRESH
- the full lagged-EC sweep (§1) and the 25-target inventory
- the six PAC blocks ↔ six `_hat` targets bijection
- the scope document's §3 blast-radius table (correct as written)
- per-industry equation counts; data-key vs model-name separation
- PEER-B `_star` and PEER-A `eq` target naming, read from `references/peerb/*.prg` and
  `references/peera/PEER-A Doc - Equation Listing EV.txt`

`[inferred]`:
- the provenance mapping in §3.3. The reference-side naming is `[stated]`; the claim that AUSPAC
  *inherited* each convention from that specific parent is inference from the match, not from a
  stated attribution in the `.mod` or the rationale doc.

**Verification run after the comment fix** `[stated]`:
- all three stability gates PASS (`check_bk_var`, `check_bk` HYBRID, `DYN_FLAGS="-DREGIME=1"
  check_bk`), each with `fx_ok=1`, and **all gate reports regenerated bit-identical** — absent from
  `git status` after being rewritten
- `au_pac.mod` code byte-identical across the edit (sha256 of the comment-stripped file unchanged)
- `model_object.json` regenerated: diff is 3 lines, all stamp fields; counts 431/92/733 unchanged
- the ten MATLAB-free checks and the full pre-commit hook all exit 0

⚠ **Trap hit during that run, now recorded in `CLAUDE.md`:** the REGIME=1 gate recompiles and
leaves `dynare/au_pac/model/json/` in MCE state (417 equations, no belief-VAR block). Battery items
7 and 8 read that JSON and fail *spuriously* — B1 reports 417-vs-431, B4 reports twelve `b_*`
orphans. Following the documented battery order reproduces it. Recompile REGIME=0 before running
them; do not adjudicate the findings.

Not done: nothing was renamed. (`g_hat` WAS removed, but as a separate change — register §1.-42.)
