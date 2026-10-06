# Consumption spec + coefficient sense-check vs FR-BDF (both vintages), ECB-BASE, MARTIN, peer AU models

<!-- model-sha1: fc72acd146cf4736ea3def29d7439ac1e1d2772e | repo-head: 878088b | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-18 -->

Question (principal, 2026-08-18): AUSPAC's monetary consumption response is large relative to
other Australian models — check the spec carefully against the PAC parents (FR-BDF, **especially
the updated paper**; ECB-BASE) and sense-check the coefficients against peer AU models, MARTIN.

Prior art this doc extends (does not repeat): the ECB-BASE equation-level comparison
`research/comparators/family_comparison_2026-08-14/FINDINGS_consumption_vs_ecbbase_equations.md` (commit
`3806f4d7`) and the family IRF battery `FINDINGS_family_expenditure_comparison.md`. Register
context: §1.-49 and §1.-51 (both RESOLVED 2026-08-14; trough −1.25 → **−0.747% @Q10**, GDP −0.42).

Sources read this session (four independent extraction passes, page/file citations in each):
- **FR-BDF 2019**: wp736 §4.6.1 pp.53–60, Table 4.6.2 p.56; monetary shock §5.2.1 pp.105–106.
- **FR-BDF update**: `references/FR-BDF-update.pdf` = **Banque de France WP #1044, May 2026**
  (Dubois, Ducoudré, Martin, Petronevich, Seghini, Thubin & Turunen, "Re-estimated FR-BDF"),
  §3.5.1 pp.41–45, Table 3.5.2 p.44, App. A p.124; monetary shock §4.1 pp.94–95.
- **MARTIN**: RDP 2019-07 Online Appendix eq. (8)–(9) pp.9–10 (fetched, scratchpad copy);
  `references/RBA_mon_transmission.pdf` (RBA Bulletin Apr 2025) pp.11–17.
- **PEER-B**: `references/peerb/9.hhblock.prg` (code authoritative; equation at :90, target :88).
- **PEER-A**: `references/peera/PEER-A Doc - Equation Listing EV.txt` C5 `conseq` :1580–1597.

## 1. Architecture: is the PAC spec "similar"? — YES, and specifically FR-BDF-conformant

AUSPAC (`dynare/au_pac.mod:2079`, compiled values):

```
Δln c = b0_c·(ĉ−c)₋₁ + b1_c·Δln c₋₁ + PAC_expectation[weight 1, β 0.95, imposed +1 PV]
        + b2_c·i_gap₋₁/100 + b3_c·ŷ + HtM legs + α_DSR·ΔDSR/100 + α_dep·Δdep/100
        + α_wb·(real wage-bill growth composite) + κ_gn·GN term + ε
b0_c 0.2006, b1_c 0.01, b2_c −0.1812, b3_c 0.0265, α_DSR −0.1006, α_dep 0.05, α_wb 0.18
ĉ: unit income elasticity, propensities β_cl 0.513 / β_ct 0.273 / β_cp 0.094, a_c_w 0.119,
   discount β_c 0.95; income-belief persistence rho_yh_aux 0.7837
```

FR-BDF, both vintages (wp736 eq. 61 p.56; WP1044 eq. 35 p.43) — the same skeleton term for
term: EC + lagged Δc + **weight-1** PV expectation stack + a direct short-run rate term + a
rule-of-thumb income term + growth-neutrality term. Three corroborations that matter:

1. **The weight-1 expectation stack is FR-BDF's design, in both vintages.** Nothing like
   ECB-BASE's (1−θ) = 0.639 bracket scaling exists in FR-BDF; the PV terms enter unscaled with
   the imposed unit restriction (wp736 p.56; WP1044 p.43). ⚠ This **upgrades the standing
   verdict of the 2026-08-14 ECB doc**: its "only unprotected lever" — adopting (1−θ) scaling —
   would move AUSPAC *off* its FR-BDF parent onto the ECB-BASE cohort-aggregation branch. It is
   a cross-family design fork, not an AUSPAC defect. The −0.37 @Q10 that leg contributes vs
   ECB-BASE is inherited, disclosed FR-BDF architecture.
2. **The WP1044 update moved FR-BDF toward AUSPAC's short-run income design.** Its headline
   consumption change replaces the Δoutput-gap RoT proxy (β2 0.26) with **real wage + transfer
   income growth** (β2 0.32, Table 3.5.2 p.44) — exactly the object AUSPAC's α_wb = 0.18
   composite already carries (the `.mod` comment at :3983 already cites WP1044 as source).
3. **β_c = 0.95 matches** wp736's deliberate below-standard consumption discount
   (Reifschneider risk-adjustment, p.55). WP1044 keeps a consumption-specific β but does not
   print it (NOT FOUND; model-wide PAC β is 0.98).

FR-BDF differences that are *French-data* outcomes, not spec gaps: no wealth term (tried,
insignificant, wp736 fn.45 p.54 — AU evidence differs, a_c_w 0.119 stays), one aggregate income
propensity (the labour/transfer/property split "gave nonsensical estimates" on French data,
same fn. — AUSPAC's split is the ECB-BASE design, propensities aligned to Table D.1).

## 2. Coefficient sense-check — every number that has a family bracket sits inside it

| coefficient | AUSPAC | family bracket | verdict |
|---|---|---|---|
| EC speed b0_c | 0.2006 | FR-BDF 0.12 (2019) → **0.29 (WP1044)**; ECB effective (1−θ)a₀ = 0.219; MARTIN γ 0.08 | **IN — dead centre of the parents**; MARTIN is the slow outlier |
| lagged Δc b1_c | 0.01 (clamped) | FR-BDF −0.08 → **+0.17**; ECB a₁ 0.011 | IN (noisy in every model; WP1044's own sign flipped) |
| RoT/income leg α_wb | 0.18 on wage-bill growth | FR-BDF β2 0.26 → **0.32** (same regressor class as WP1044); ECB θ 0.361; MARTIN 0.15 imposed on Δhcoe | **IN — bracketed by MARTIN 0.15 and FR-BDF 0.32** |
| wealth propensity a_c_w | 0.119 (target level) | ECB ηD 0.078; **MARTIN 1−β1 = 0.16 long-run net-wealth elasticity** (App. eq. 8); peer AU models wealth-in-target, values NOT FOUND | **IN — between ECB and MARTIN**; owner-occupier elevation vs ECB already disclosed |
| income propensities β_cl/ct/cp | 0.513/0.273/0.094 | ECB ηL/ηT/ηP 0.545/0.271/0.107 (aligned by design, A2) | IN |
| DSR cash-flow α_DSR | −0.1006 on ΔDSR | MARTIN's entire cash-flow channel ≈ **−0.15% C per 100bp** (Bulletin p.15); La Cava et al. 2016 benchmark −0.1…−0.2% per 100bp-for-a-year | **IN, if anything small side** — the leg contributes −0.10 @Q10 |
| discount β_c | 0.95 | FR-BDF 0.95 (2019); ECB ≈0.93 | IN |
| belief income persistence rho_yh_aux | 0.7837 | FR-BDF income-*ratio* auxiliary 0.92/0.93 (different object — ratio-to-trend vs de-drifted level; not directly comparable) | no conflict; §1.-51 estimate stands |
| direct rate leg b2_c | **−0.1812 on the policy-gap LEVEL** | see §3 — **no comparator carries this object** | **OUT of family — the one genuine spec divergence** (disclosed) |

peer AU models cannot arbitrate any number: PEER-B's coefficients are runtime EViews estimates
recorded nowhere in the folder (all NOT FOUND; its estimation sample was deliberately shortened
to 2000–2019 "to increase responsiveness", `9.hhblock.prg:84`), and the PEER-A listing is
symbolic-only (`a0con…c6con`, no values file — corroborates
`research/comparators/cross_model_comparison_2026-08-08/households.md:55`).

## 3. The one real divergence: b2_c is a LEVEL term on the policy gap — no parent or peer carries that object

How each model gets the interest rate into consumption:

| model | direct SR term in Δc | rate in target/long run | cash-flow leg |
|---|---|---|---|
| **AUSPAC** | **b2_c −0.1812 × i_gap LEVEL/100** — presses every quarter the gap persists; cum **−0.34 @Q10** of the −0.70 trough decomposition | none (α_c_r = 0, closed load-bearing ruling) | α_DSR −0.1006 (MARTIN-consistent size) |
| FR-BDF 2019/WP1044 | β3 −0.71 → **−1.07** on **Δ(real retail lending-rate gap)** — a *difference* term, transient; and the retail rate reaches the policy shock only through pass-through re-estimated **0.12 → 0.043**/q (App. A p.124), so first-quarter effect of 100bp ≈ −1.07×0.043 ≈ **−0.05%** | α1 −0.95 → **−1.15** on the r_LH level gap (implied IES ≈ 0.1, wp736 p.54), transmitted at EC speed | none |
| ECB-BASE | βₓ −0.003 on the consumer-lending **spread** (barely moves) | none (rate only via PV discounting) | none |
| MARTIN | none | **+0.5×RCR/100 inside the EC bracket** — ⚠ factor-10 conflict between RBA's own sources: main text says 100bp ⇒ 0.05% long-run C, Online Appendix eq. (8) prints 0.5%/100bp; unadjudicated | via non-labour income: ΔNCR coef −1.94 (s.e. 1.13) feeding hdy/Δhoy; total ≈ −0.15% C per 100bp |
| PEER-B | **none** | −c(5) × annual real cash rate in log c* (value NOT FOUND); impact per quarter = c(1)·c(5), small | none (debt netted in wealth stock) |
| PEER-A | **none** | **none** — transmission 100% via wealth (house prices ← RIMORT/RRIGLAT; equities ← RIGL/RI90) and rents | none |

So AUSPAC's b2_c is *not* FR-BDF's β3 (difference-form, retail-rate) — functionally it is the
**α1 level channel relocated into the short run and re-keyed to the policy gap**, with α_c_r = 0
having closed the PV-rate-target route. Three readings, in order of force:

1. **It is estimate-backed on the model-consistent object** (§1.-49: the M2-offset estimate on
   the rule-deviation state, −0.1812) — under standing doctrine ("never impose a stylised fact
   against a significant estimate") it stays. The AU institutional story (variable-rate,
   pass-through ≈ 1, so policy gap ≈ household lending gap) is exactly the term FR-BDF needs
   two equations (β3 + sluggish r_LH auxiliary) to express. On that reading b2_c ≈ collapsing
   FR-BDF's retail-rate leg under unit pass-through — the AU short-cut is defensible.
2. **But the family arithmetic shows it is doing target-channel work in SR clothing**: FR-BDF's
   measured whole-of-rate-channel consumption trough is −0.15/−0.17% (both vintages — WP1044
   *raised* every rate coefficient yet the trough barely moved because pass-through fell to
   0.043); MARTIN's cash-flow-plus-intertemporal consumption is ≈ −0.15%. AUSPAC's b2_c leg
   alone is −0.34 cum @Q10 — ≈ 2× the *entire* rate channel of either reference.
3. **The C/GDP response ratio is the out-of-family symptom**: AUSPAC 0.75/0.42 ≈ **1.8** vs
   MARTIN < 1 ("declines by a bit less than GDP", RDP 2019-07 §5.1; Bulletin: slow, modest C
   inside a −0.45 GDP trough), FR-BDF ≈ 0.8, ECB ≈ 0.5–0.7. Every reference is
   trade/investment-led; AUSPAC alone is consumption-led — consistent with the standing §1.-49
   composition residual and the family-battery verdict that any further redistribution should
   *add* to investment-side rate channels rather than cut C legs already inside brackets.

## 4. Standing verdict (this doc changes emphasis, no rulings)

- **Spec: conformant.** The PAC skeleton, weight-1 expectation stack, discount, EC speed, RoT
  income leg and target propensities are all inside the FR-BDF/ECB parents — and WP1044 moved
  FR-BDF *toward* AUSPAC on the income leg. The weight-1 stack should no longer be described as
  the "only unprotected lever" without noting it is FR-BDF-conformant; adopting ECB's (1−θ)
  would be a parent swap, not a repair.
- **Coefficients: all inside family brackets except b2_c's object.** b0_c, α_wb, a_c_w, α_DSR,
  β_c, propensities — each sits between published family values (table §2).
- **The residual ~2–2.5× elevation vs ECB/MARTIN is one named object**: the level-form policy-gap
  leg (−0.34 of the trough), plus the FR-BDF-inherited weight-1 stack when compared to ECB only.
  b2_c is estimate-backed and institutionally motivated but its cumulative contribution is ≈2×
  the whole measured rate channel in FR-BDF or MARTIN. If the principal ever wants the C/GDP
  ratio inside family, the candidate re-spec is the FR-BDF-update transcription — β3 on
  **Δ(real household lending-rate gap)** (difference form; AUSPAC already carries i_lh and
  spread_lh in the DSR block) with the persistent-level work returned to a target rate term —
  but that re-opens the closed α_c_r = 0 ruling and needs re-estimation + full battery;
  **documented, not actioned, adjudication-gated**.
- MARTIN's own documentation carries a factor-10 internal discrepancy on its long-run rate
  semi-elasticity (0.05 vs 0.5 % per 100bp); do not quote a MARTIN long-run rate anchor without
  that caveat.

---

# ACTIONED same session (principal-directed): §1.-52 — b2_c closed negative, battery PASS

<!-- model-sha1: 24bd699b72c67fb9b6d685d547c821b6dfeddd6c | repo-head: 3806f4d (working tree, uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-18 -->

The principal ruled the C/GDP ratio must move toward the family. Actions taken, in order:

1. **x9 estimation** (`x9_b2c_frbdf_form.m` → `results_x9_b2c_frbdf_form.txt`): the FR-BDF
   object menu on model-consistent replayed states. Every form insignificant (i_gap level
   t −0.33; retail rLH level t −0.12; FR-BDF Δ-form t −0.88 full / −0.14 ex-COVID; R² identical
   with no rate leg). Decision rule pre-stated → **b2_c = 0** (`au_pac.mod:3809`), Check J
   re-pinned with justification.
2. **Full §3 battery PASS** — three adjudicated ratchet moves, all in documented one-sided
   directions (NM pins: parked ToT residual shrinks again; R2 eig +6.65e-05; R1 clean). GN 0 dev,
   C21 baseline-identical, pins + bands regenerated, 8 stale eps_pcom RDP quotes fixed (Check F
   0 findings). Tier-3 owed post-commit.
3. **Post-change monetary IRF (100bp, battery-normalised):**

   | regime | GDP trough | C trough | BI | IH | C/GDP |
   |---|---|---|---|---|---|
   | R0 | −0.346 @Q8 | −0.583 @Q11 | −1.31 | −0.46 | **1.69** |
   | R1 | −0.354 @Q6 | −0.551 @Q9 | −1.94 | −0.86 | 1.56 |
   | R2 | −0.360 @Q7 | −0.592 @Q11 | −1.87 | −0.46 | 1.64 |

   2022–24 episode backtest: imputed consumption drag **−2.65 pp @2024Q4 vs −2.37 observed**
   (was −6.35 at §1.-49 open; MARTIN ≈ −1.5); leg decomposition: expectation −1.52, DSR −0.53,
   rest −0.68, direct 0.00.
4. **The flow-exact decomposition** (`c_leg_decompose.py`, residual 4e-18) @Q10: expectation
   −0.359 (of which the h-vector's i_gap states −0.299 — the stack pricing the target's a_c_i
   real-rate leg, the FR-BDF anchor the principal imposed at `216695e3`), wagebill −0.122,
   DSR −0.098, b3 −0.055, EC +0.084, dep +0.018.

## Why the ratio stops at ~1.6: the composition identity

C now contributes ≈ 87% of the GDP trough because the non-C expenditure contributions nearly
cancel: BI −1.31 × w ≈ −0.16, IH −0.46 × w ≈ −0.03, X −0.23 × w ≈ −0.05, against an imports
cushion +0.15. The family's ratio < 1 comes from the other side of the identity: ECB-BASE's BI
falls ≈ 3% (≈ −0.36 of GDP alone) and MARTIN's dwellings ≈ 2%, with MARTIN's net trade a large
NEGATIVE contributor. Mechanical counterfactual: at ECB-sized BI (−3) and MARTIN-sized IH (−2),
AUSPAC's GDP trough ≈ −0.62 and the ratio ≈ **0.94 with consumption untouched**.

**Every remaining consumption coefficient is protected** (estimate-backed, family-anchored, or
institutional — §2 table above), and the investment sizes are protected the other way (§1.-50:
`a_ih_uc` at the AU estimate, family ~5× divergence disclosed and BLOCKED; `b0_ib` closed
negative; dwellings ACQUITTED on the 2022–24 episode). The ratio question is therefore now a
**doctrine collision**: family conformance vs never-impose-against-an-AU-estimate. Only the
principal can trade those off; the quantified options are (a) accept ratio ≈ 1.6 with the
episode-fit defence (imputed −2.65 vs observed −2.37 is the strongest external-credibility stat),
or (b) impose family-sized investment semi-elasticities and disclose the imposition.
