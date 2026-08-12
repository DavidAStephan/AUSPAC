<!-- model-sha1: 83f4a59f8ce966a61bf98355cb849151986c2eca | repo-head: 98e6558 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 (obsolescence banner added; skeleton below is 2026-08-03 19:14, pre-dates the v2 REJECT verdict) -->

# ⚠ OBSOLETE — DO NOT FILL. Marginal-VA-content routing was REJECTED 2026-08-03.

**This results memo is a skeleton for an adoption that will not happen.** It was drafted
as `MARGINAL_SPEC.md` v1's W5 companion document, written *before* the three adversarial
reviews (`REVIEW_closure-bgp.md`, `REVIEW_stability-loopgain.md`,
`REVIEW_accounting-doublecount.md`) and the resulting `MARGINAL_SPEC_v2.md`, which carries
the **VERDICT: REJECT** and supersedes v1 in full. No MAIN-SESSION-ONLY `.mod` block from
v1 survives the revision — there is nothing here to execute, and this memo's
`{{TO-FILL}}` cells must **never** be populated by a main-session run. If a future agent
finds this file and is tempted to "finish filling it in," stop and read
`MARGINAL_SPEC_v2.md` §1 and §4 first: the design is disproved, not merely unmeasured.

Why not just delete it: it is retained, per `MARGINAL_SPEC_v2.md` §6, as the record of
what the (rejected) v1 design intended to measure — useful context for the reopen
conditions in `MARGINAL_SPEC_v2.md` §4, and for the archived machinery listed there,
should the topic ever be revisited under the **R-A successor form** (the only admissible
one; see below). It is not evidence that anything was adopted, run, or committed.

**Disproof, one line each (full argument in `MARGINAL_SPEC_v2.md` §1):**
1. The inelasticity premise is false for dwellings — `beta_dw_c=0.053`, `rho_dw=0.945`
   [stated, `model_facts.py`], long-run gain `0.053/0.055=0.9636`, 40% of the "unrouted"
   VA slice this design assumed was demand-blind.
2. The denominator `D_c = m_c+n_c+omega_pc` splices a quantity-frame VA content with a
   price-frame import weight and has no accounting referent
   (`m_c+n_c+dw_c+omega_pc = 1.0147 > 1` [stated, reproduced]).
3. No coherent calibration is both premise-consistent and boundary-safe: honest reroute
   (mining+ag only) gives uplift ≈1.00–1.05 (0–2.3% delivery); identity-closing gives 1.377
   sitting exactly on the absorption=1 boundary (sign-flip risk).
4. HYBRID BK slack is 0.0405%-of-level against two same-class precedents that each
   exceeded it; `check_bk.m:100` prohibits a third band widening without the owed
   root-displacement analysis (register §1.-4).
5. Delivery is 0–2.3% of `std(sd_gap)` at any defensible calibration, against 3 new
   parameters, 5 equation edits, a Check H sub-check, a mandatory full repin, and Check F
   firing on the paper — while the dominant sd_gap drivers (`eps_pcom` 23.5%, `eps_m_ne`
   16.9%, the G4 `theta_dem` shutoff −23.9%) are untouched by any consumption-content
   change.

**Reopen only with all four conditions of `MARGINAL_SPEC_v2.md` §4**, cumulative:
`w_iad_*` content-vs-share audit resolved; `s_c` decomposed in `build_io_bridge`; the
register §1.-4 root-displacement analysis done; successor uses the **R-A form**
(reference the *realised* supply-only sector aggregate, not potential — preserves the
exact potential-cancellation of `ln_Q`, adds no new parameter, no new simultaneity).

---

## Original v1 skeleton (pre-review, never executed — kept verbatim as the historical
## record of what the rejected design intended to measure; every `{{TO-FILL}}` below is
## an instruction to a main-session run that must NOT occur under the current verdict)

# Marginal-VA-content routing of the consumption cycle — results memo

**Status:** {{TO-FILL: ADOPTED / REVERTED (trigger #N)}} · chi_dem_marg = {{TO-FILL}} ·
committed {{TO-FILL: sha}}

**Status, actually: REJECTED pre-execution. See banner above. Nothing below was ever
measured; do not treat any figure in this section as a result.**

## 1. What changed

The demand→VA accumulators (`dln_Q_nm_dem` :3522, `dln_Q_nmk_dem` :3579) route
consumption's cyclical excess over potential growth at MARGINAL content
(m_c_marg = 0.624015133947, n_c_marg = 0.120428143229; uplift ×1.1820) instead of average
(m_c = 0.527914392034, n_c = 0.101881743820), gated by `chi_dem_marg`. Average legs, Check
H (a)/(b) closures, imports, and all other components untouched. Division-satellite tilts
carry the matching `o_d_c/m_c`-proportional legs. Spec + algebra: `MARGINAL_SPEC.md`
(v1 — superseded; see `MARGINAL_SPEC_v2.md` for why this uplift is wrong: Leg 1 shows
dwellings is not the inelastic sector v1 assumed, so `m_c_marg`/`n_c_marg` above rest on a
false premise).

## 2. Delivery (the numbers this was done for)

| metric | before (2026-08-03 baseline) | after | source |
|---|---|---|---|
| std(sd_gap) | 2.0692 | {{TO-FILL}} — **will not be filled; see banner** | marginal_content_test_report.txt §iii |
| std(sd_gap)/std(yhat_au) | 0.839 | {{TO-FILL}} | same |
| eps_i 100bp Q8 demand total | −0.6346 | {{TO-FILL}} | same, Part-2 table |
| eps_i 100bp Q8 VA total | −0.4043 | {{TO-FILL}} | same |
| eps_i 100bp Q8 wedge | −0.2303 (36% of demand fall) | {{TO-FILL}} (predicted ≈ −0.165 by v1; v1's own predicted ceiling is itself disproved — see `MARGINAL_SPEC_v2.md` Leg 3) | same |
| marginal routed share of a C dollar | 0.629796 (average) | 0.744443 (v1's rejected uplift; premise-honest ceiling is 1.00–1.05, i.e. 0.6298–0.6613, per Leg 3A) | arithmetic, K3 |
| eps_i yhat_au peak | −0.377% @Q8 (pin) | {{TO-FILL}} @Q{{TO-FILL}} | CURRENT_IRF_PINS.txt |

## 3. Safety gates

| gate | result |
|---|---|
| irf_prepost @ chi=0 | {{TO-FILL: IDENTICAL / NOISE ≤1e-9 + explanation}} — **N/A, not executed** |
| marginal_content_test (vi) T,R bitwise @ chi=0 | {{TO-FILL}} |
| BK REGIME=0 / HYBRID / full-MCE | {{TO-FILL}} / {{TO-FILL}} / {{TO-FILL}} — HYBRID is known-blocked regardless of calibration (`MARGINAL_SPEC_v2.md` Leg 4: 0.0405% slack vs a same-class change class that has twice exceeded it) |
| unit-root count vs baseline (BASE cfg) | {{TO-FILL}} == {{TO-FILL}} |
| largest non-unit eigenvalue modulus (Δ vs baseline) | {{TO-FILL}} ({{TO-FILL}}) |
| Check H | {{TO-FILL}}/11 |
| yhat_sat_sum_rep max abs (eps_i IRF) | {{TO-FILL}} (≤1e-9 required) |
| SS residual | {{TO-FILL}} |

## 4. THETA0 permanent-shock wedges (check_trend_consistency method, settled yhat_nm_dem per shock)

| shock | baseline | after | Δ | class after |
|---|---|---|---|---|
| eps_lambdaN_LR +1% | −0.096 | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} |
| eps_gprod +1% | −0.109 | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} |
| eps_pop_bar +1% | −0.095 | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} |
| eps_wdr +1% | −0.0125 | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} |
| eps_tot_perm +10% | +0.37 (drifting @Q200) | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} |
| eps_e_perm +1% | ~0 | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} |

A-priori bound on the add-on's contribution: w_c·(m_c_marg−m_c) = 0.0529 × |δ_c−Δpot|;
adjudication ceiling was +0.15 per +1% shock. Measured max Δ: {{TO-FILL}} — **N/A: this
bound is itself the object Leg 4/10 (stability review) showed does not vanish on a
permanent supply shock the way BGP intuition suggests; the "de-drifted excess bracket"
argument holds for the *market-potential-referenced* form specifically because
potential cancels exactly out of `ln_Q` (archived reduced form, `MARGINAL_SPEC_v2.md`
§4) — but v1's own add-on term breaks that exact cancellation (§1 Leg 4, second half).
Do not read this row as "small and therefore safe."**

## 5. Pins moved

repin vintage: {{TO-FILL: date + env var used}} — **N/A, not executed**. derive_nominal_pins / derive_supply_pins:
{{TO-FILL: AGREE/divergence}}. Check F paper-vs-pin: {{TO-FILL: findings count → RDP items}}.

## 6. Residual wedge attribution (what is left in sd_gap and why it stays)

{{TO-FILL: sd_gap_decomp re-run — per-leg variance shares; expected survivors: supply-side
eps_q/eps_nmk legs, import-behaviour leg (slow b0_m_ne=0.048 EC), ih/gc average-content
legs (no in-model import content), exports (excluded on economics, SPEC §1.5).}}
**Per `MARGINAL_SPEC_v2.md` Leg 5b, this attribution was measured WITHOUT this design**
(`sd_gap_decomp_report.txt`, committed): eps_pcom 23.46%, eps_m_ne 16.85%, eps_i only
3.63% — the design's target shock is a minor contributor, and its two largest
survivors (eps_pcom, eps_m_ne) are untouched by any consumption-content routing.

## 7. Dims and truth-tool state

dims {{TO-FILL: 411/93/645 expected}} · model_object.json re-exported post-compile
{{TO-FILL: timestamp}} · model_facts --check {{TO-FILL: FRESH}} · Tier-3 post-commit
{{TO-FILL: N/10}}.

**None of the above was run. Compiled dims at the time of the REJECT verdict (re-verified
this session via `model_facts.py --check`): FRESH, `mod_sha1=83f4a59f8ce9…`,
`generated=2026-08-03T15:57:17`, `head=98e6558` — same stamp as `MARGINAL_SPEC_v2.md`'s
front matter. No `.mod` edit occurred; dims are whatever the committed model already has.**
