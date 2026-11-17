# Audit 3, part A1: consumption and labour (agent read, 2026-11-17)

<!-- model-sha1: 76ed80cb5fc7d0199f22db172600a4cbe6a87a76 | repo-head: 609bb05 | flags:  | written: 2026-11-17 -->

A read-only subagent's report, kept as received. The joint was rebuilt while it read (13:54, with row DW's first form on); line numbers
are that joint's. PDF pages are file pages. Not re-verified line by line by the main session; nothing was run.

Most defects in these two blocks are already in the dynamics review, audit 2 or programme CO. Two findings are new (F1, F5); F2 and F3
add a new part to known items; F4 and F6 are known, with reference numbers and sizes added.

| id | Equation | What AUSPAC does | References | Why it matters, size | Disclosed? | Test |
|---|---|---|---|---|---|---|
| **F1** | `AU_HH_COR`; `AU_WB_L` | Short-run legs read gaps whose trend steps: 0.18 (PORTED) on the change of the labour-income gap; 0.08 (CALIBRATED) on the level of the output gap. | FR-BDF 2019 eq. 61, p.59: 0.26 on the change of the gap. FR-BDF 2026 eq. 35, pp.46-47: 0.32 on real wage-plus-transfer growth less HP-trend growth. ECB-BASE eq. 7, pp.16, 96: 0.361 on actual income growth. | A labour-supply step lowers R0/HY consumption though no income fell. [stated] class table, population +1 %: -0.269 % at Q2 (R0), -0.270 (HY), +0.262 at Q4 (MCE); trend unemployment -1 pp: -0.288 / -0.288 / +0.381. | Not found. | Tier D patch: wage-bill leg on actual real labour-income growth less trend growth, the output-gap leg on its change; read Q2 on both arms. |
| **F2** | `AU_RW_L`; `AU_L_HAT`; `AU_W` | The real wage has no live reader: all three loadings are zero. `AU_W_O` is read by nothing [stated, reader sweep]. | FR-BDF eq. 55 (2019 p.54), eq. 29 (2026 p.41): sigma 0.53 on the efficient real wage in target employment. ECB-BASE eq. 42 p.32, ECB-MC eq. 34 p.44: n* = mc + log(1-alpha) + y - w. ECB-BASE eq. 45: wage gap 0.50. FR-BDF has no wage-side correction either, so only the labour-demand leg is missing. | A wage rise raises labour income and prices; nothing lowers hiring. [inferred] +1 % wage: target employment -0.53 % (FR-BDF), -1 % (ECB), 0 here. | Zeros: yes (disclosures 60, 67(e), 68(b)). New: no class-table arm shocks the wage residual; no register record of a wage shock found. | Tier D extra arm on the wage residual, R0 and MCE; read unemployment and labour share. |
| **F3** | `AU_L_MKT` | The short-run output leg (0.2314, carried) still reads the change of the AGGREGATE gap; row 3.1 moved only the target to the market gap. | FR-BDF eq. 56 / eq. 30: 0.15 / 0.13 on the change of the market-branches gap. | Government spending +1 % of GDP: hours +0.236 % at Q1 with 0.577 of the spending non-market. [inferred] 0.04-0.05 pp of the -0.32 pp Q1 unemployment move; R0 peak -0.443 against band edge -0.44. | Target part: yes. This leg: not found. | Tier D patch on the market gap's change; read the spending arm at Q1 and peak. |
| **F4** | `pe_l_o`, `pe_ocor` (minted constants) | Expected trend growth is a constant. A change in trend growth leaves hours 2.0 x and consumption 7.13 x the change off target [inferred; reproduces CO6]. | FR-BDF eq. 58 (2019 p.56), eq. 32 (2026 p.43): the expectation is omega x last quarter's actual trend growth, the remainder on actual trend growth. | [inferred] Population growth +1 pp a year: hours 0.5 % below target; consumption 1.1 % below. | Yes: disclosure 73(i), CO6 spec, which says a labour-supply ramp was not run. | A population-growth ramp arm. |
| **F5** | `AU_WEALTH_GAP`; `AU_HH_TARGET` | The housing-wealth leg is 0.6887 x (house-price gap - household income), times 0.1. The house-price law has no income term, so a permanent +1 % income lowers the target 0.069 %. | ECB-BASE eq. 5 (p.16, Table D.1 p.96): weights sum to 1, wealth in level, 0.078; its house price follows income per housing stock. | [stated] Efficiency +1 %: MCE consumption +0.957 beside GDP +1.028. Attribution [inferred]. | Affordability term: yes (disclosure 50). This consequence: not found. | Strip the income term of the wealth gap on the efficiency arm, `DEV_MCE=1`. |
| **F6** | `AU_PV_U` x `au_w_kappa` | Slope 0.058 %/q per pp: a ported coefficient on a changed object. | FR-BDF 2019 0.080; 2026 0.093; ECB-BASE 0.092. | Below all three and the Australian estimate in the simulated form, 0.219 (t 1.956). | Yes: review L5, §1.-1173. | None new; the estimate missed the 1.96 rule by 0.004. |
| **F7** | labels | Four provenance labels disagree between the description and the block reports. | n/a | Provenance only. | In part. | n/a |

## Consumption block against the references (the agent's)

- **Target.** Household potential + present value of the income ratio + real-rate gap + 0.1 x wealth: FR-BDF eq. 59-60 / eq. 33-34
  plus ECB-BASE's wealth term. The rate loading (-1.1456 per unit of quarterly rate, PORTED) equals FR-BDF 2026's -1.15 [units inferred].
- **Differences.** The rate is the cash-rate gap in the same quarter; FR-BDF's is the household lending rate (smoothing 0.88).
  `AU_I_LH` exists but only the debt-service leg reads it. The present value loads own income only; FR-BDF adds unemployment and wage
  growth. No short-run change-in-rate term (FR-BDF -0.71 / -1.07); instead -0.10 x the change in debt service.
- **Speed.** 0.12, CALIBRATED (Australian range 0.04-0.14). FR-BDF 2019 0.12, 2026 0.29; ECB-BASE 0.343; ECB-MC 0.03-0.28.
- **PAC.** The error correction closes on five legs and the expectation covers four: wealth has none (audit 2 G5), and the inflation
  leg forecasts realised inflation while the target reads expected (G4).

## Labour block against the references (the agent's)

- **Target.** Trend labour supply plus the market output gap at unit elasticity: FR-BDF's eq. 55 in gap form without the real-wage term.
- **Speeds.** Error correction 0.30, CALIBRATED (native 0.21, t 1.74), against FR-BDF 0.06 / 0.07 and ECB-BASE 0.038. Lag 0.40
  against 0.87 / 0.874. The host is hours, theirs heads.
- **Wage.** FR-BDF's form: no level correction; the price side closes the real wage. **Participation.** Wholly ported and unidentified.

## Checked and found clean (the agent's)

Unit bridges in the two hosts, the wage law, the unemployment present value, the debt-service, deposit and transfer legs, and
participation. Wage nominal weights sum to 1; the income present value's weights sum to 1. No ported-impact-at-a-new-speed loading in
consumption: the rate loading sits in the target.
