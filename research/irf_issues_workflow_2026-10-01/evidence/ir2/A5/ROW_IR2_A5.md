<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-06 (IR2.A5, Tier 0; nothing built) -->
# ROW IR2.A5 (M11) — R0 long-rate anomalies

Evidence: `dev_16q.txt` (dump `evidence/probe/a5_base`, `mon_100bp_16q_ruleoff` and `mon_100bp`, R0; STAMP `IR_PROBE: DONE`, model 3ccc44b8…).

## 1. The finding on the IR1 instrument `[stated]`
`mon_100bp_16q_ruleoff` (ECB-MC Fig 9; rule off, rate held +1.00 pp ann. for 16 q, fiscal rule held since IR1.2): R0 10-year **+1.41 pp
ann. @16** (> the held short rate), GDP −1.62 @16; HY/MCE fall 0.025/q from +0.40 to 0 as the expectations hypothesis says. On
`mon_100bp` (rule on): R0 10-year 0.000 @0, +0.206 @1, −0.005 @30 while the policy rate is +0.235.

## 2. Equations `[stated]`
`AU_I10Y_GAP = AU_PV_I + AU_TP_GAP + res` (:2384); in R0 `AU_PV_I` is a weighted sum of LAGGED belief states (`AU_BS_*(−1)`, :2474);
the belief rate `AU_BS_I_GAP = 0.93·AU_BS_I_GAP(−1) + 0.0294·AU_BS_PI_GAP(−1) − 0.048·AU_BS_U_GAP + res_bs_i_gap` (:2228) — the
insulated belief VAR (a CLOSED item: measured here, not changed).

## 3. Measurement (`dev_16q.txt`) `[stated]`
The arm fires the SAME residual path into the live rate and its belief partner (`res_AU_I_GAP` = `res_bs_i_gap` = +0.25 for h 0–15,
R149's 1:1 mirror of R132's partnered convention). With the rule off the live rate IS its residual (+0.25 held). The belief rate is
AR(0.93) in its own residual, so it ACCUMULATES: **+0.25 @0, +1.07 @4, +1.64 @8, +2.15 @15 — 8.6× the held rate — and +1.93 @16, +1.20 @20
after the hold ends**. `AU_PV_I` (the R0 10-year) follows: +0.35 %/q @15–16 = +1.41 pp ann. The R0 GDP trough −1.6 rides on that belief.

## 4. Classification `[inferred from 3]`
- **The Fig 9 anomaly is an INSTRUMENT defect (new finding C8):** mirroring a HELD residual path 1:1 into an AR(0.93) belief partner makes
  the market believe a rate path rising to 8.6× the one imposed. The 1:1 mirror is exact for a ONE-QUARTER impulse (R132 measured that
  case: C-EQ 0.0) and wrong for a held path under the rule-off variant, where the live residual is the whole level every quarter. The
  like-for-like partner residual is the OPEN-LOOP path through the belief law (`res_bs_t = path_t − 0.93·path_{t−1}` − the small π/u
  terms), so that the belief rate tracks the imposed rate. It affects every comparator arm that holds a rate with the rule off:
  `mon_100bp_16q_ruleoff` (+ `_neer`/`_neerw`), and the MCE-only forward-guidance arms `fg_25bp_*` (in MCE only through what the belief
  states still feed).
- **The production scenario tool is probably not exposed** `[inferred, check owed]`: its rate legs run with the rule ON, so after the
  first quarter the live residual that holds the rate is small (≈ 0.25 − 0.952·0.25 − feedback) and so is the partner's; the belief
  stays near the held path. A rule-OFF scenario leg would be exposed in the same way. Check: read `res_bs_i_gap` and `AU_BS_I_GAP` off the
  `EXAMPLE_policy_rate` (R0) run.
- **The impact zero and the h = 30 sign flip on `mon_100bp` are the insulated belief VAR's own properties** (CLOSED item): `AU_PV_I`
  reads only LAGGED belief states, so the R0 10-year is 0 in the impact quarter by construction, and the belief rate (AR 0.93 plus its
  π/u terms) decays faster than the live rate (ρ 0.952 plus the estimated rule), so the 10-year turns slightly negative (−0.005) while
  the policy rate is still +0.235. Already disclosed in kind (DISCLOSURES line 8: the R0 10-year is 0 on non-monetary arms).

## 5. Candidate menu for IR3.A
| candidate | kind | touches | note |
|---|---|---|---|
| (a) C8 instrument fix: the comparator's rule-off rate-hold arms feed the belief partner the OPEN-LOOP path through the belief law, not a 1:1 copy; re-run the affected arms (3 regimes) | instrument | R132/R149's "1:1 partnered" convention, for held paths in the COMPARATOR only (the model and the scenario tool are untouched) | research-side, like IR1; re-score M11 after |
| (b) check the scenario tool's rule-off exposure (read the belief state on a rule-off leg) and, if exposed, a DISCLOSURES line | measurement / disclosure | R132 | no model change |
| (c) disclose the impact zero and the h ≈ 30 flip as the insulated belief VAR's properties | disclosure | the CLOSED item (stated, not reopened) | extend DISCLOSURES line 8 |

**Recommendation:** (a) + (b) + (c). Nothing here reopens the insulated belief VAR: (a) changes only what the comparator feeds it.
