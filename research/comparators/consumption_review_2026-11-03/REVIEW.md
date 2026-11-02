<!-- model-sha1: c755990683c60ce9f61570d7bad3700de7cd744e | repo-head: 87c7d0ce | flags:  | written: 2026-11-03 -->
# Consumption equation against FR-BDF, ECB-BASE, ECB-MC and FRB/US: why the recovery is slow

The principal, 2026-11-03: "deep review of the consumption equation against FRB/ECB models, focussing on functional forms, target variables, etc. Why does consumption take so long to recover to baseline after a temporary shock in AUSPAC". Review only, no model change. Record c755990683c6 (CTL1).

Runs: R0 on the CT clone (joint identical to the record with comments stripped; base rerun equals the record's dump exactly). Tables: `evidence/decomposition.txt`, `evidence/strips_summary.txt`. Tools: `tools/c_decompose.py`, `tools/c_strips.sh`, `tools/c_strips2.sh`. Raw dumps are not kept in the repo; the scripts regenerate them.

## 1. The answer
Consumption is slow because its **target** is slow, not because the equation adjusts slowly. After Q8, consumption stays within about 0.03 of its target. The target stays low because it reads stocks and stock-like states that themselves take decades to return: household wealth, potential output (through capital), and income legs tied to property income and to transfers cut to stabilise debt.

Half-recovery on +100 bp is Q63. In the peers it is Q6–Q16 in the ECB family and FRB/US, and Q28–Q29 in FR-BDF's backward version.

| Consumption, +100 bp | peak | half-recovered | sign change |
|---|---|---|---|
| AUSPAC R0 | −0.30 @Q25 | **Q63** | none by Q200 |
| FR-BDF 2019 VAR | −0.15 @Q15 | Q29 | Q37 |
| FR-BDF 2026 VAR | −0.17 @Q13 | Q28 | Q40 |
| FR-BDF 2026 Hybrid | −0.24 @Q14 | Q28 | Q40 |
| FR-BDF 2026 MCE | −0.14 @Q3 | Q9 | Q13 |
| ECB-BASE | −0.28 @Q3 | Q11 | after Q20 |
| ECB-(RE)BASE backward | −0.36 @Q7 | Q16 | Q21 |
| ECB-(RE)BASE full MCE | −0.12 @Q2 | Q6 | Q10 |
| FRB/US (read from ECB-BASE's figure) | −0.48 @Q7 | Q15 | after Q20 |
| RBA MSM | −0.30 @Q3 | Q13 | after Q19 |

Peer paths are read from the published figures in `research/comparators/comparator_irfs_2026-09-26/`. Their policy-rate paths are not identical to AUSPAC's.

## 2. Which term holds consumption down
The consumption path is split exactly into the terms of its own equation (the sum reproduces the path to three decimals at every quarter shown). Each row filters that term through the host, in % of consumption. This is accounting, with feedback left inside each term.

| Term | Q8 | Q20 | Q40 | Q60 |
|---|---|---|---|---|
| Consumption | −0.193 | −0.294 | −0.254 | −0.161 |
| Wealth (target) | −0.007 | −0.078 | **−0.104** | −0.066 |
| Income PV (target) | −0.006 | −0.054 | **−0.080** | −0.042 |
| Potential output (target) | −0.003 | −0.034 | **−0.060** | −0.051 |
| Output-gap leg b3 (host) | −0.071 | −0.085 | −0.039 | −0.021 |
| Real rate (target) | −0.138 | −0.083 | −0.026 | −0.005 |
| Expectation terms (host) | +0.066 | +0.050 | +0.038 | +0.017 |
| Other | −0.034 | −0.010 | +0.017 | +0.007 |

Three slow target legs supply −0.244 of −0.254 at Q40. The direct rate leg is the early driver and has largely gone by then.

**Income.** At Q40 transfers are about 60 % of the income shortfall, property income about 25 % and wages about 20 %, with lower PAYG tax offsetting about 10 % (approximate shares, by the aggregator's weights). The wage bill barely moves (peak −0.06 %). Transfers fall about 1.0 % at Q20 because government net assets fall and the rule cuts transfers to stabilise debt. FR-BDF also uses social transfers as a fiscal instrument.

**Wealth.** `AU_WEALTH_GAP` is a smoother (ρ 0.9) on house prices (Q40 −0.24), half the financial stock (Q40 −0.65, θ 0.05) and small housing and debt legs. The composite is about −0.57 at Q40 and the smoothed state −0.77, so the smoothing itself adds roughly a quarter to the tail there [inferred from those two numbers].

**Potential.** The non-mining capital stock is −0.29 % at Q30, and with depreciation 0.0134 it rebuilds slowly. `AU_HH_OCOR_L` reads actual potential one for one, so that shortfall enters the target.

**What the landing did.** Row CT lengthened the tail: Q40 −0.179 → −0.254, with the income PV −0.007 → −0.080. Before the landing, the slowness was already there through wealth and potential.

## 3. Strips: closing each channel in R0
Each strip applies a parameter override to both the shocked and no-shock runs, and reads the difference.

| Strip | Monetary C peak | C Q40 | half-recovered | GDP half |
|---|---|---|---|---|
| Base | −0.302 @Q25 | −0.254 | Q63 | Q31 |
| Wealth leg off | −0.207 @Q14 | −0.108 | **Q42** | Q20 |
| Debt-rule transfers off | −0.249 @Q23 | −0.211 | Q63 | Q24 |
| b3 output-gap leg off | −0.230 @Q29 | −0.209 | Q67 | Q29 |
| All three off | −0.111 @Q7 | −0.080 | Q65 | Q17 |
| FR-BDF 2026 speeds (EC 0.29, L1 0.17) | −0.320 @Q24 | −0.239 | Q54 | Q26 |
| Rule smoothing 0.85, long-run responses held | −0.194 @Q22 | −0.134 | Q51 | Q17 |
| Wealth off + rule 0.85 | −0.145 @Q9 | −0.050 | **Q34** | Q15 |

- **Speed is not the monetary problem.** More than doubling the EC moves the trough by one quarter. The early response gets larger, which the band does not want.
- **Wealth is the largest single lever.** It takes a third off the peak, moves the trough to Q14 and shortens GDP's tail as well.
- **The rule is the second lever.** It works through the stocks: the direct rate leg is small by Q40.
- **"All three off" leaves a plateau near −0.09 from Q12 to Q30.** That is potential output and property income, and half-recovery is measured from a small peak, so Q65 there does not mean the same as in the base.

Not all temporary shocks behave alike:

| Consumption half-recovered | Monetary | Fiscal (ρ 0.9) | Cost push |
|---|---|---|---|
| Base | Q63 | Q23 | Q10 |
| Wealth off | Q42 | Q20 | Q10 |
| b3 off | Q67 | Q6 (peak +0.06) | Q6 |
| FR-BDF speeds | Q54 | Q8 | Q11 |

The fiscal tail is a different mechanism. The target barely moves. Nearly the whole response is the level output-gap leg integrated at EC 0.12, a slow EC integrating a level leg, the class of the R378 lesson; the cost-push tail near −0.03 is mainly debt-rule transfers.

## 4. Functional forms against the family
| | AUSPAC | FR-BDF 2019 / 2026 | ECB-BASE | ECB-MC (DE) | FRB/US |
|---|---|---|---|---|---|
| Target anchor | **actual potential**, capital-dependent | long-run GDP trend ȳ | sum of permanent incomes + wealth, shares sum to 1 | as ECB-BASE | separate propensities, plus wealth |
| Income | total real after-tax; PV AR 0.9636, income only | total disposable, single propensity, ratio to ȳ; β about 0.95; VAR policy function | labour 0.545, transfer 0.271, property 0.107 | 0.537, 0.286, 0.098 | by income type |
| Wealth weight | **0.119**, on a smoothed gap | none: insignificant on French data | 0.078 (s.e. 0.067) | 0.080, calibrated (FR 0.037) | yes |
| Rate in target | real policy gap, −0.287 % at impact | real lending rate gap, α1 −0.95 / −1.15 | none | none | not sourced |
| Short-run rate term | debt-service and deposit changes | Δ real lending gap −0.71 / −1.07, PV of rates | spread −0.003 | spread −0.002 | not sourced |
| EC speed a0 | **0.12**, calibrated | 0.12 / 0.29 | 0.343, times (1−θ) | 0.106 | not sourced |
| Lag a1 | 0.01 | −0.08 / +0.17 | 0.011 | 0.174 | not sourced |
| Current-income channel | **b3 0.08 on the output-gap LEVEL**; 0.18 wage-bill and 0.031 transfer changes, lagged | Δ cyclical output 0.26 / Δ(wages + transfers) 0.32 | θ 0.361 on Δ(labour + transfer income) | θ 0.100 | not sourced |

FRB/US: the FR-BDF paper (footnote 45) and ECB-BASE state the differentiated propensities, wealth and PAC approach. A web search did not return the equation itself, so coefficients are left unsourced rather than quoted from memory.

**Where AUSPAC differs in form, in order of what it costs:**
1. **The anchor.** Peers tie the target to a trend or to permanent income; AUSPAC ties it to potential, so a temporary dip in capital enters the target. FR-BDF 2026 reads ȳ as "long run trend" [stated]; that it does not respond to a temporary capital dip is [inferred].
2. **Wealth.** AUSPAC's weight is above ECB-BASE's 0.078; ECB-MC's calibrated values run from 0.037 (FR) to 0.183 (IT). I found no second smoother in the peers' stated forms. Its pieces are calibrated: the 0.119 is ported, κ_fw 0.5 is a conservative calibration, and financial wealth's own consumption effect is −0.017 (t −0.2) on AU data (§1.-1009).
3. **The level leg.** Every peer's current-income channel is in changes. AUSPAC's is a level in a growth equation, so in the long run consumption reads b3/EC = 0.67 of the output gap. That feeds C → GDP → gap → C.

**Where AUSPAC is not the odd one out.** EC 0.12 equals FR-BDF 2019 and is above ECB-MC. The income PV is FR-BDF's form. Rule smoothing 0.92 is near FR-BDF's 0.89.

## 5. Rulings these touch, and what to do
Nothing here is built. Each item below is a recommendation for a ruling.

1. **Wealth, first.** Keep the leg (the principal asked for wealth in the target) and test its calibration at Tier 0: estimate the weight and ρ_w on AU data, and read the target with the smoother removed. Not to be tuned to a band. Limit: `a_c_w` sits in the G7 adding-up with β_cp, so a new weight must keep that sum.
2. **The anchor, second.** Tier 0 a trend anchor, FR-BDF's form. Permanent supply shocks reach consumption through potential (N1.10), so the test must keep them scaling, and must read every LR arm. I found no ruling that closes this and no test of a trend anchor; R217 kept potential as the base for a different question.
3. **Leave EC alone.** R223/R224 set 0.12; PAC-consistent NLS gives 0.07 ex-2020-21 (LR 0.05–0.10, §1.-818), so the AU evidence points slower. The FR-BDF speeds strip did not re-mint the expectation vectors, so read it as a sensitivity.
4. **Leave b3 alone for now.** R380 is the principal's, and it carries the fiscal response: without it consumption peaks +0.06 against +0.345. A differenced form would need its own Tier 0 with R236's test: the current-income leg is not identified on AU data.
5. **Leave rule smoothing alone.** R384 set 0.92 after R376. The strip is reported because it is the second lever; the principal should know that the choice costs about 12 quarters of half-recovery.

Items 1 and 2 should also be read on W3e: row CT's tail is the suspected cause [inferred], and neither strip scored that wall here.

## 6. What was not measured
- MCE and HY. All strips are R0.
- Potential has no strip: a parameter cannot close it without breaking the level, so its −0.060 is accounting only.
- Parameter switches are read as deviations under the same override. Expectation vectors are frozen, so wealth, b3 and rule strips leave the PAC weights as minted.
- The rule strip does not change the belief VAR's own rate law (as R376 disclosed), so R0's 10-year rate and exchange rate stay on the old law.
- No walls, LR arms or W3e were scored on any strip.
- The peers' tails may also depend on their shorter simulated horizons: ECB-BASE, FRB/US and RBA MSM stop near Q20.
