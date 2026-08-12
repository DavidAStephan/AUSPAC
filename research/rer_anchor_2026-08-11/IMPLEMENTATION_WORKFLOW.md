<!-- model-sha1: 35be50df87f400993a902db5cb5e872c16eba0f7 | repo-head: d319db02 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-11 -->

# FX block — implementation workflow (follow-on from R-B / register §1.-37)

Ordering principle, and it is not the same as the priority order in the advisory note:
**everything that does not touch `au_pac.mod` comes first.** R-B is in the tree uncommitted; adding
more model edits on top would make its diff unreviewable, and the human commits.

Second principle: **W2 (data) gates the measurement steps.** Every open judgment in §1.-37 —
`lambda_ppp` over [0.029, 0.071], the leaking placebo, the unidentified interest-leg split,
`theta_rer_com` — traces to one root cause: T=133 and a US-only price proxy against a
trade-weighted exchange rate. Re-measuring before fixing the data just re-buys the same ambiguity.

| step | touches `.mod`? | gates needed | blocked by |
|---|---|---|---|
| W1 estimator repair | no | none | — |
| W2 trade-weighted foreign price | no | none | — |
| W3 re-measure on the better panel | no | none | W2 |
| W4 `.mod` follow-ups (comment, rename, `lambda_ppp`) | **yes** | full battery | W3, R-B commit |
| W5 `rho_s` re-examination | **yes** | full battery | W4 |
| W6 XM-T2/T3 re-derive | **yes** | full battery | W5 |
| W7 housekeeping | no | none | — |
| — `beta_uip` | deferred, not in this workflow | | |

---

## W1 — Repair `estimate_va_price_rer_ecm.m` (the live trap)

**Why first:** it currently prints `VERDICT: ... -> use it` while its own Engle-Granger ADF
(−1.496 against its own stated −3.4) says cointegration is REJECTED. Anyone re-running it re-mints
`theta_rer = 0.0067` with apparent authority. CLAUDE.md doctrine: *when you supersede something,
either delete it or make it self-asserting.*

- Verdict must consult the EG-ADF it already computes, and refuse to bless a non-cointegrated pair.
- Step 1 estimates `a = 2.3444`; Step 2 imposes a unit coefficient. Make the inconsistency visible.
- Header note: superseded by `R1_rer_reversion.py`; do not re-derive `theta_rer` from this file
  until W2 gives it a real foreign price.
- **Not deleted** — it is the provenance record for the shipped `theta_rer`.

**Done when:** re-running prints a verdict consistent with its own test statistics.

## W2 — A trade-weighted foreign price series

**Why it gates everything:** the RER is trade-weighted; the price proxy is US-only. ECB-BASE uses
competitors' export prices in USD (WP2315 §3.1). Sample is capped at 1993Q1 by `us_pi`.

- Build a trade-weighted partner price (G7/OECD CPI or partner export deflators), FRED for foreign
  per the sourcing policy; extend back as far as the TWI allows (1970Q1).
- Precedent to follow: `download_extended_data.m`, existing `fred_*` files.
- ⚠ If the fetch is not possible offline, STOP and report — do not substitute a worse proxy
  silently. A US-only series with a trade-weighted label is exactly the error W1 is repairing.

**Done when:** a documented quarterly series exists with a DATA_DICTIONARY entry and provenance.

## W3 — Re-measure on the better panel

Re-run `R1_rer_reversion.py` against W2's series. Four questions, all currently open:

1. **`lambda_ppp`** — does the [0.029, 0.071] range collapse? Does the placebo stop leaking once the
   basket is not US-dominated?
2. **The interest-leg split** — regress the RER on short and long real differentials jointly.
   Combined they now give ≈4.3% per 100bp vs ECB-BASE's 4.2%: total right, split unidentified.
3. **`theta_rer`** — a real price-side speed, against the incumbent 0.0067 and the 0.0025/0.0248
   pair.
4. **`theta_rer_com`** — 0.214 vs the measured 0.259/0.322. ⚠ Same object class §5.33 withdrew as
   construction-sensitive over 0.05–0.30. Report a construction-sensitivity band, never a point.

**Done when:** each of the four has a number with a HAC se, a sample-robustness split, and an
explicit cointegration verdict.

## W4 — `.mod` follow-ups

Only after R-B is committed, so each diff is separately reviewable.

- **W4a `alpha_s_pi` comment** ([:1506](../../dynare/au_pac.mod)) calls it "the relative-inflation/PPP
  leg"; it loads inflation *gaps*, a flow, so it error-corrects nothing — and now there IS a real
  PPP anchor a layer up. Fix the comment (comment-claims doctrine, Check E) and check the two do not
  double-count.
- **W4b rename `eps_e_perm`** — no longer permanent (9.4 q half-life). Referenced by the shock-group
  block and the diagnostics harnesses. **Must be bit-identical**: verify IRFs unchanged to machine
  precision, or it was not a rename.
- **W4c `lambda_ppp`** — move only if W3 says so.

## W5 — `rho_s` re-examination (NEW question, opened by R-B)

`rho_s = 0.775` carried persistence in a block that previously had **no level anchor at all**. Now
that `e_level` error-corrects, some of that is being done twice. If `rho_s` can come down, it also
shrinks the `1/(1-rho_s) = 4.444x` branch-asymmetry gain that M7 FIX-A only partly resolved.

⚠ **Hypothesis, not a finding — nothing measured yet.** ⚠ The register records that wrapping the
whole branch in `(1-rho_s)` was TESTED AND REJECTED (it broke monetary transmission, 3–6x too
small). This is a different proposal — lowering `rho_s` itself — but it lands in the same place and
must be measured against the same evidence.

## W6 — Re-derive XM-T2/T3

The trade patch was withdrawn *only* because the permanent real exchange rate had no absorber. It
now does. ⚠ Authored against `48f26ef`; the model has moved five times. **Re-derive, do not
re-apply.** Its own coefficients (`gamma_x` 0.3928, `gamma_m_pne` −0.8615) should be re-estimated on
the W2 panel.

## W7 — Housekeeping (no model risk)

- CLAUDE.md says "642 params / 410 endo / 93 exo"; actual is **740 / 438 / 93**.
- `C21_fragility_register_run.m` header pins `yhat_au -0.3388%@Q7` and `max|eig|=1.000000`; actual
  **−0.5486%** and **1.0906**. This is the hardcoded-baseline decoupling pattern the project has hit
  three times — the fix is to read from the pin file, not to retype the numbers.

## Deferred — `beta_uip`

`beta_uip = 0.92` (near-fully forward) against ECB-BASE's estimated `alpha_s = 0.0912` (~9% forward)
is the **largest remaining structural gap** in the block. Deliberately out of scope: it sits
directly in the jumper loop, the HYBRID determinacy margin reads 39.2% consumed with 14.05% of level
left, and it deserves a scoped investigation rather than a coefficient change bolted onto other
work.

## Not in scope — closed, do not re-litigate

`beta_s_tot` (M6), the imposed +1 PV restriction, the insulated belief VAR, `theta_cost=0`,
`kappa_nfa=0`, `alpha_c_r=0` (load-bearing).
