<!-- model-sha1: f81e1a31c3aa34e62c641a381ecfdb2c52ff2236 | repo-head: 9d6e35b | flags:  | written: 2026-10-17 -->
# SCOPING SP.P — the core domestic price equation (non-mining GVA deflator) against ECB-BASE and FR-BDF 2026

Written 2026-10-17 (principal: "scope aligning the main price/deflator equation (GVA price?) across ECB-BASE/FR-BDF and AUSPAC"). Scoping only:
nothing built or run. Record f81e1a31c3aa. Reference equations read from `references/ecb-base.pdf` (WP 2315), `references/FR-BDF-update.pdf`
(WP 1044), `references/ecb-mc.pdf`; page numbers are the printed ones. **Closed rulings this touches:** R196 (§1.-753; DB3.2 §1.-742) — the
price-level-path anchor IS the design, DB3.4 (a ULC debt row) NOT opened; R206 (§1.-781) — the rule, r* and the inflation target are a ruled use
limit; R197 — no r* term. Nothing below reopens them; the options that would are marked and carry the test a ruling would need.

## 1. The three designs

| | AUSPAC (record) | FR-BDF 2026 (eq. 16, p.29; target eq. 4, p.28) | ECB-BASE (eq. 44, p.33 = B.56; ECB-MC eq. 36) |
|---|---|---|---|
| object | non-mining market GVA deflator AU_PQ_NM (mining VA price is commodity-driven, separate) | VA deflator | GDP deflator at factor cost |
| form | PAC, error correction in LEVELS (`consumption_joint.mod:2563`) | PAC, error correction in levels | hybrid NK Phillips curve in INFLATION; no level, no EC |
| long-run target | AU_PQ_O = the price level ON THE INFLATION-TARGET PATH (`:2566`, PQ_NM_CYC cumulates inflation less target) + 0.01·AU_PQ_HAT | factor-price frontier: ULC per efficiency hour + an MPK term; constant markup; unit ULC elasticity imposed | none (marginal cost = −α/(1−α)·ŷ − ŵ: a cyclical markup) |
| speed / lag | EC 0.2577, L1 0.3037 (both PORTED; native EC degenerates at 0, t vs anchor −20.9) | β0 0.05 (s.e. 0.02), β1 0.20 (0.08), 1998–2021 | indexation δπ 0.39, expectations βπ 0.63 (Bayesian) |
| demand / slack | 0.154 on the non-mining demand gap (= FR-BDF 0.09 bridged; CALIBRATED, AU estimate wrong-signed; disclosure 3) | β2 0.09 on the output gap | 0.12 on (ŵ + α/(1−α)ŷ) |
| wage / cost leg (short run) | 0.3488 on the wage-inflation gap (ported; native −0.12, t vs anchor −4.2) | none (wages enter only through the target and π*Q = 0.71(πW − Δē) + 0.29π̄*Q) | the wage gap ŵ inside marginal cost |
| other short-run | RER gap 0.0067, Δ user cost 0.0019 | eight dummies (four COVID) | none in (44); energy and indirect tax in ECB-MC's code |
| expectations | PAC PV (belief VAR; MCE recursion in MCE) | PAC PV of target growth, loading 1 | VAR E[π(t+1)], dated t−1 |
| nominal anchor | the LEVEL path (price-level targeting by construction; disclosure 17) + AU_PIBAR | explicit trend-inflation term (1 − β1 − ω)π̄*Q, ω 0.62 (growth neutrality); π̄ an exogenous E-SAT AR(0.9468) at 2 % | the attractor π̄: 0.7955 own lag, 0.2045 toward π_ss, 0.0973 on realised inflation |

**Inflation anchors compared (steady state).** AUSPAC AU_PIBAR (`:2248`): λ 0.93, ω 0.30 → π̄ = 0.70·target + 0.30·realised. ECB-BASE π̄: 0.678·π_ss +
0.322·realised. **They are the same in substance**; FR-BDF's π̄ is exogenous (a hard anchor). [inferred from the printed laws]

**Other deflators.** All three build consumption and investment deflators as error corrections on the core price and import prices with dynamic
homogeneity (ECB-BASE eq. 46–47; FR-BDF eq. 51–55; AUSPAC AU_PI_C `:2719`: (1−ω)·VA + ω·imports, its own EC). **Already aligned in form**; not
in scope.

## 2. Why DB3.2 lost the anchor, and what it did NOT test
DB3.2 (§1.-742, `apply_DB3_2.py`) replaced ONE line — AU_PQ_O became log W − trend productivity + a constant markup — and kept everything else:
the Dynare growth-neutrality term on ΔO (now ΔULC), no explicit trend-inflation term, no recalibration (its pilot FAILED WALL 1). Result: wages and
prices chased each other (+0.16 %/q for ever), LR4 delivered +0.66 of a +1 pp target change. **It was not FR-BDF 2026's specification**, which also
carries (1 − β1 − ω)π̄*Q and forms target growth as 0.71(πW − Δē) + 0.29π̄*Q, with π̄ exogenous. [inferred] With AU_PIBAR following realised
inflation (30 %) and a rule whose long-run inflation response is 0.80 (disclosure 33), a ULC target has nothing that pins inflation unless the
FR-BDF trend term is anchored to something that does not itself drift — which is why the price-level path was adopted (§1.-491). R196 ruled on
DB3.2's evidence; it did not see a test of the full FR-BDF form.

## 3. Options

**P0 — measurement, no closed ruling touched (recommended first).** On the record's form, the SP.L0 recipe: a PAC-consistent concentrated NLS of
the price host (h re-minted per (EC, L1) grid point in a scratch copy, `pac.update.expectation('pac_pq')`), ex-2020/21 primary. Report: EC and L1
95 % sets (the ported 0.2577 / 0.3037 against FR-BDF 0.05 / 0.20); the wage-gap leg with t vs 0 and vs 0.3488 (FR-BDF has none); the demand leg (the
calibrated 0.154); FR-BDF's set (lag + output gap only) by BIC. Then an R0 knock-out (h from the grid) of any candidate. Cost: one scratch MATLAB run
(~15 min) + a knock-out. Adoption of anything is the principal's (the speeds were kept by R89/R201; SP.L1 is the precedent for a re-estimate).

**P1 — measurement.** Is there an Australian ULC price frontier to anchor to? Cointegration of log AU_PQ_NM with log ULC per efficiency hour
(FR-BDF's target, constant markup, unit elasticity imposed and free), 1995–2026, with the markup's stability (break tests at the GST 2000 and the
mining boom). If no stable markup exists, option P2 has no target to build on and the question closes on data. Cost: MATLAB-free or one short run.

**P2 — FR-BDF 2026's full form (touches R196 → the principal first).** A clone of: target = trend ULC + markup (from P1), the explicit
(1 − β1 − ω)π̄*Q term, target growth π*Q = β(πW − Δē) + (1 − β)π̄*Q in the expectation, with π̄*Q tied to the inflation-target path (not to
AU_PIBAR's realised-inflation leg). History-consistent build (WALL 1) before anything. **Named STOPs (the test R196 would need):** LR4 (+1 pp target
delivers +1 pp inflation and cash rate within tol, every real level neutral), no-shock inflation drift below 0.01 %/q, W3e, the class sign on the
cost-push and FX arms. Cost: a clone chain (~1.5 h) after P0/P1, plus the anchor design.

**P3 — ECB-BASE's form (touches R196 and the PAC host structure → not recommended).** A hybrid NKPC around the attractor, no price level. It
replaces the PAC price host (and its MCE recursion, a W3e host), gives up the level round-trip, and its nominal anchor would rest on a rule whose
long-run inflation response is below one (a ruled use limit, R206). Listed for completeness.

## 4. Recommendation
Run **P0 and P1** (measurements, no closed ruling touched; P0 is the same lean recipe that identified the dwelling speeds). Bring their results to
the principal with the R196 question framed by §2: DB3.2 tested a partial ULC form, not FR-BDF 2026's; whether to test the full form (P2) is the
principal's call. Keep P3 off the table unless the principal wants the ECB-BASE structure specifically — its anchor would rest on a sub-unit rule.
