<!-- model-sha1: ddd53e54144de07c02c723da1dbbe45bac030e3e | written: 2026-10-12 | fresh-context re-score after programme RI -->
# RI.H — the readiness matrix re-scored against the evidence produced since 2026-10-09

## (a) Method

A fresh-context read on 2026-10-12, on the record RIGL1 (joint blob ddd53e54144d, Amendment 13). I read only these files:
`research/model_build/programmes/deployment_blockers_workflow_2026-10-07/evidence/db9/READINESS_RESCORE.md` (the 2026-10-09 re-score,
amended through 2026-10-10, all of it); the register `research/open project issues.md`, entries §1.-780 to §1.-797 only;
`auspac/scenario/DISCLOSURES.txt` (36 numbered lines); `research/forecasting/forecast_evaluation_2026-10-01/REPORT.md` §1 and its
"Addendum 2026-10-12" paragraph; and, to apply the rule below, the §0 matrix of
`research/audits_reviews/rba_deployment_readiness_review_2026-10-07/REVIEW.md` (its "why" column, nothing else). **I ran nothing.** No
MATLAB, battery, guard or `model_facts.py` call. Every number points to the entry or line cited. **Caveat:** this folder holds the RI.H
close-battery logs (`close_battery_RIHC1.log` and the example logs). I did not read them, so this re-score rests on the landing-tier
battery RIGL1 (§1.-796) and the G4 forecast run (§1.-797), not on a record-tier close battery.

Rule applied (the same as the 2026-10-09 file's): a use moves only if the evidence shows its §0 reason gone. A reason that is DISCLOSED
rather than fixed does not move a "not fit" verdict. A reason the principal RULED a limit is marked "ruled limit", but that does not make
the use fit. A ledger row marked "RULED" by the programme itself (for example RI.D, RI.E and RI.F, each concluding that no admissible
remedy exists) is scored as DISCLOSED, not as a principal's limit ruling. See (e).

## (b) The re-scored matrix

| use | was (2026-10-09) | verdict | why — what changed since 2026-10-09 |
|---|---|---|---|
| Author-run what-if deviations, R0, monetary and fiscal legs, 1–3 years, with the disclosures | usable now, GDP only with confidence | **usable now, GDP only with confidence** (unchanged) | No R0 transmission defect was fixed. RI.B left the R0 model byte-identical (§1.-793). RI.D DIAGNOSED the R0 monetary unemployment under-response: +0.0683 pp @Q6 per +100 bp against the class band 0.11..0.22, OPPOSED. Hours carry the labour adjustment, and DB1.4's `pe_n_hat` offsets the error-correction pull. No single knock-out reaches the band, every lever is estimated, ruled or ported, so no remedy was built and the cell stays DISCLOSED (§1.-791; disclosure 1: read it as a lower bound). After RI.G it is still +0.068 (§1.-796). Consumption per +100 bp is still past the band's deep edge: −0.31 R0, −0.33 HY, −0.41 MCE against −0.30..−0.12 (disclosure 11; anchor kept by R155). RI.G moved R0 +100 bp CPI y/y −0.124 → −0.122, wage growth −0.090 → −0.063 and eps_g CPI y/y +0.200 → +0.191; GDP stays at −0.378 (§1.-796). GDP remains the one path to hold with confidence. |
| The same in MCE/HY (announced, surprise or partially credible paths, deviations only) | usable, with the regime named on every number | **usable, with the regime named on every number** (unchanged; scope widened, defect fixed) | FIXED: the forward UIP present value lost the reference's slow anchor (ρ 0.995). The RER late/peak ratio fell 4.8e-2 → 2.5e-3 (bar 1e-2), and RIBL1 had NO KILL (§1.-793). The monetary real appreciation deepens: MCE −0.82 → −0.88 %, HY −0.86 → −0.93 % on RIGL1 (disclosure 18). FIXED: DB8's surprise sequencer started every step k ≥ 2 from a wrong state, so its published forward-guidance unemployment effect of 0.047 pp was wrong; the correct figure is 0.010 pp (PC1b, §1.-783). BUILT: partial credibility with a fixed weight c. Both endpoint identities are walled: C-CRED0 exact, and C-CRED1 at 1e-6 over Q1–40, calibrated on a control (§1.-783). RI.G put eps_i CPI y/y MCE back inside its edge (−0.155 against −0.157); HY is −0.166 (§1.-796). Still the case: HY sits outside the R0/MCE bracket (D4 disclosed), and a temporary inflation-target shock leaves a larger, still-converging NFA trace in MCE/HY (+0.14 → +0.31 % of GDP @Q200; row 6's limit; §1.-793). |
| Exchange-rate, terms-of-trade, world-demand or import-price scenarios | not fit | **not fit** (unchanged; nothing further fixed, three items now diagnosed and disclosed) | DISCLOSED, not fixed: (i) **ToT GDP** is +0.696 R0, +0.633 MCE and +0.605 HY against 0.33..0.35. RI.E re-checked F-DH5a's reasons on the record: the band is a weak temporary-shock comparator, the cell is inherited, and F-DH5a moves GDP away from the band (§1.-789). The permanent-ToT RER of −2.14 R0 against −1.5..−1.0 is 100 % the ported S_BAR level term, θ 0.214 (§1.-789). (ii) **The appreciation's opposed u lobe**: ratio 0.747 on the DW1 record (first peak +0.308 @h4, lobe −0.230 @h16). No single leg reaches R198a's bar of 0.50, and no candidate other than DB5.6's admissible one exists, so none was built (RI.F, §1.-792). (iii) **Commodity→AUD impact** is 0.17–0.19 against data of 0.22–0.27 (R204, §1.-781; the realised lag is design, §1.-782). NOT LANDABLE: **on the record an appreciation moves mining investment by exactly 0.0000** (CN1 control, §1.-785). CN1 was killed in four versions: v1 on LR4, v2 on NFA/W2/W3e, v3 on W2 and v4 on W3e's controls (§1.-785/-786/-794). The principal kept it PARKED (R207, §1.-795). RULED LIMIT (unchanged): world demand at half the class (§1.-544). FIXED earlier, held: the import-price consumption sign (DB5.3) and fuel→dwellings at +0.09 % (DW1, §1.-784). |
| Scenarios about the policy rule, r*, the inflation target, or forward guidance under partial credibility | not fit — ruled limit for rule/r*/anchor; partial credibility built | **not fit — RULED LIMIT (R206) for the rule, r* and the target. Forward-guidance rate paths under partial credibility move into row 2's usable scope.** | Of the §0 reasons, three (long-run inflation response below one, no r* term, the price-level-path anchor) are the principal's design rulings R196/R197. R206 extends them to the use (§1.-781), and the tool refuses such specs (C-RULE, disclosure 33). The fourth reason, "no unannounced-surprise option in MCE/HY", is gone: DB8 built it, PC1b corrected its state hand-over, and PC1 added a fixed-weight partial credibility `c` (§1.-783, disclosure 9). Its landing example `EXAMPLE_policy_rate_MCE_partial` is among the eight landing examples that pass their walls on RIGL1 (§1.-796). A forward-guidance rate path is therefore a row-2 scenario: regime named, c named, deviations only. The fixed weight carries no learning and no regime switch, and the price-level anchor (disclosure 17) conditions every path. Changing the rule, r* or the target stays not fit. |
| Baseline forecast of record, or scenarios whose level paths are published | not fit | **not fit** (unchanged; better evidenced, not skilled) | **I considered upgrading this row and did not.** Of the three §0 reasons, none is gone. (1) **Out-of-sample skill:** the pre-registered T2 headline is COMPLETE for the first time on RIGL1: 42/43 origins, scorer unchanged (§1.-797; REPORT.md addendum). The model beats AR in 6/16 cells (3 significant), AR is significantly better in 9, the model beats no-change in 8/16 (no-change significantly better in 7) and the BVAR in 6/16. Under §7 only the **cash rate** may be described as better than AR (0.54–0.72 @h2–h8). GDP is 1.5–3.5× AR and unemployment 2.9–4.0× AR, all significantly worse; CPI is 0.91–1.55× (h8 significantly worse). This is not a same-sample comparison with the 2026-10-01 3/16. (2) **Launch u swing:** +0.78 pp by Q13 (disclosures 6/36), halved but present. It is a launch convention (R145), measured on the DB1.4 record and not re-measured on RIGL1. (3) **Recursion:** NARROWED, not gone. T2 now runs from 2022Q1 (10 of 11 post-COVID headline origins, against 1 of 11 for the control, §1.-796), but samples ending 2019Q2–2021Q4 still fail (11 origins, §1.-797). R158's RBA-forecast comparison stays PARKED by the principal (RI.I, §1.-788). |
| Nominal, fiscal-sustainability, NFA or deflator paths beyond ~10 years | not fit — ruled limit (R205) | **not fit — RULED LIMIT (R205)** (unchanged) | Nothing in this row was fixed. RI.B made the MCE/HY NFA trace of a temporary inflation-target shock larger and still converging: +0.14/+0.15 → +0.31/+0.33 % of GDP @Q200 (§1.-793). The R0 RER late tail is the NFA stock's own slow mode (root 0.98175, `au_s_nfa` unidentified on the dd data, §1.-790), which was left untouched as R205's domain. On the real side, RI.A closed N1.6 (u-gap −0.0185 pp @Q800, inside ±0.05) and N1.0b (growth constants equal the BGP to 1e-4 %/q) (§1.-788). These are long-horizon real-side facts, not the nominal paths this row covers. Disclosures 5, 26 and 28 are unchanged. **Addendum after this re-score (2026-10-12, row RI.J, R208, §1.-801):** the S_GAP law's NFA loading is now CALIBRATED at the reference comparator's point estimate (long-run 0.050, was the ported 0.084); the R0 temporary-inflation-target RER tail falls about a third (Tier 0 −0.070/−0.055/−0.028 → −0.039/−0.035/−0.019 at Q100/160/200) and the MCE/HY RER rows end smaller (−0.034 → −0.024 @Q200) but no longer monotone (R96 family, disclosed). The NFA stock's own root (0.98175) is unchanged, so the row stays a RULED LIMIT (R205). |
| Handover to RBA analysts; running on RBA infrastructure | not ready (the document half met) | **not ready** (unchanged) | RI.I asked the principal at the programme's start, and the principal kept **DB7.4 (second machine, R194) PARKED** (§1.-788). No clean clone has run on a second machine. New negative evidence on reproducibility outside the author's tree: three in-repo clone batteries failed for missing non-model files. CN1C3 lacked `archive/pf/pf_e2_report.txt`, so PF steps never ran and walls were read off stale reports (§1.-786). RIBC1 lacked the register `.md`, which `class_table_probe.m:495` reads (§1.-793). RIBC2 lacked `.gitignore` (§1.-793). In addition, a gitignored generated `consumption_joint_hyb.mod` carried reverted CN1 v2 code for a day (§1.-793). The clone recipes were patched each time. The battery evidently depends on repo artefacts beyond the model, which is what a second-machine run would expose. |

## (c) Blocker end states

| # | end state | one line, pointers |
|---|---|---|
| B1 PAC double count | **PARTLY FIXED** (unchanged) | Fixed on consumption, employment and prices (DB1.4). Business investment is only halved (S +2.40) and disclosed (disclosure 34). RI.D shows DB1.4's `pe_n_hat` (dl kind) is what offsets the employment EC pull. That is the cost of the fix, not a residual double count (§1.-791). |
| B2 identification and provenance | **DISCLOSED** (+ one lag re-estimated) | RI.G estimates the wage lag and the price host's lag excluding 2020Q1–2021Q4. The wage lag 0.526 → 0.175 is adopted at t 2.01 (t −3.72 against the reference's 0.498). The wage-host root goes 0.86 → 0.93. The price lag (0.689, t 0.74) stays ported (§1.-796, disclosure 30). Still no EC speed is AU-identified (disclosure 30). |
| B3 nominal anchor and rule | **RULED LIMIT** (unchanged) | R196/R197 design, R206 use limit (§1.-781), C-RULE refusal (disclosure 33). |
| B4 validation | **PARTLY FIXED** (moved: OOS test complete, recursion narrowed) | The T2 headline is COMPLETE at 42/43 (§1.-797). Post-COVID recursion runs from 2022Q1 (§1.-796) and R200's disclosure is narrower. RI.A closed N1.6, N1.0b and W0.3 on the record (§1.-788). Still open: skill (only the cash rate beats AR; GDP and u significantly worse at every horizon), 2019Q2–2021Q4 origins, and R158 (DB4.5 PARKED again, §1.-788). I read no evidence that the @RBA band row was scored. |
| B5 Australian shocks | **PARTLY FIXED** (moved: forward RER tail fixed; three items diagnosed and disclosed; CN1 parked) | FIXED: import-price consumption sign (DB5.3), fuel→dwellings +0.31 → +0.09 % (DW1, §1.-784), forward RER late tail (RI.B, §1.-793). DISCLOSED: commodity→AUD impact (R204, §1.-781; was "OPEN" in the 2026-10-09 table), FX→u lobe 0.747 (RI.F, §1.-792), ToT GDP/RER (RI.E, §1.-789). PARKED: the AUD conversion of commodity income, so an appreciation moves mining investment by 0 (CN1 ×4, R207, §1.-795). RULED: world demand (§1.-544). |
| B6 handover and portability | **PARTLY FIXED** (unchanged) | DB7.4 kept PARKED on R194 (§1.-788). Clone-recipe gaps were found and patched during RI (§1.-786, §1.-793). |

## (d) Still not fit and not ruled a permanent limit — the next programme's first items

1. **Forecast skill on GDP and unemployment** (row 5). Both are significantly worse than AR at every horizon on the complete T2
   headline (§1.-797). Recursion fails on samples ending 2019Q2–2021Q4 (§1.-797). The launch u swing is +0.78 pp by Q13 (disclosure 36)
   and has not been re-measured on RIGL1. R158 is parked by the principal but not ruled a limit (§1.-788).
2. **Mining investment's response to the AUD** (row 3). It is exactly 0 on the record. CN1 is parked by R207 on the RER's NFA-leg slow
   mode, and that prerequisite is "not filed as a row" (§1.-795). The principal should either file it as a row or rule the response a
   limit (see (e)).
3. **The commodity history's A$ numeraire** (row 3). It is filed as a full re-estimation row (§1.-781 (a)) and not built.
4. **The appreciation's opposed unemployment lobe** (row 3). It is disclosed and owned by R198b. RI.F found no admissible candidate in
   the current spec (§1.-792). It was last measured on the DW1 record. RI.G's wage-lag change runs through the leg that carries it and
   has not been measured since (see (e)).
5. **R0/HY monetary unemployment below the band** (row 1's qualifier). It is diagnosed and disclosed with no admissible remedy
   (§1.-791). The candidate classes RI.D names (labour hoarding, an hours law) sit in the feature ledger, not in a row.
6. **ToT GDP and the permanent-ToT RER outside the class** (row 3). They are disclosed as inherited against a weak comparator (§1.-789).
   RI.E notes that R139's stated obstacle can now be met by the gap-form reference fill, but re-opening it is the principal's act.
7. **Second-machine run** (row 7). DB7.4 is parked on R194 (§1.-788). Without it, "running on RBA infrastructure" cannot move.
8. **Consumption per +100 bp past the band** (row 1). It reads −0.31/−0.33/−0.41 against −0.30..−0.12, and the real-rate anchor is kept by
   R155 (disclosure 11). It is disclosed, not ruled as a use limit.

Struck since 2026-10-09: partial-credibility forward guidance (built, PC1 §1.-783, now scored in row 2); row 6 (R205); rule/r*/target
(R206).

## (e) Disagreements and verdicts not decided

- **Disclosure 33 contradicts disclosure 9 and §1.-783.** Its last clause still reads "forward guidance under partial credibility is not
  built and not ruled". PC1 built it on 2026-10-10, and disclosure 9 says so.
- **Disclosure 4 does not carry the CN1 result.** §1.-786 says line 4 "now cites this entry". The line cites §1.-781/-782 but not
  §1.-785/-786/-794/-795. It never states the user-visible fact that an appreciation leaves mining investment unmoved on the record
  (CN1 control 0.0000, §1.-785). A reader of the scenario report cannot learn it there.
- **The appreciation lobe is unmeasured on RIGL1.** Disclosure 16 and RI.F (0.747) measure it on the DW1 record. RI.G then moved the
  wage lag 0.526 → 0.175 and the wage-host root 0.86 → 0.93. The lobe runs through the real wage, via the CES leg (disclosure 16), so the
  current figure is unknown. The two measurements on the same DW1 record also date the lobe differently: @h15 in §1.-784 and @h16 in
  §1.-792.
- **The launch u swing and the calibrated-leg sensitivity are one or more records behind.** Disclosures 6/36 give +0.78 pp from DB1.4,
  and RI.G moved the no-shock u-gap by −0.05/+0.06 pp at Q8/Q20 (§1.-796). Disclosure 32 quotes record 77c2f1ad9268, three landings
  back, although it says the report is regenerated by every battery.
- **The "RULED" status on RI.D, RI.E and RI.F is a programme verdict, not a principal's limit ruling.** I scored all three as
  DISCLOSED. If the principal means them as permanent limits, row 1's qualifier and three of row 3's reasons become "ruled limit", but
  rows 1 and 3 still would not move.
- **Moving partial-credibility forward guidance into row 2** is my call. The §0 reason for it (no surprise option) is gone. But the fixed
  weight carries no learning, and every path is conditional on the price-level anchor (R196). A reviewer could keep the whole of row 4
  "not fit".
- **The cash rate's "better than AR" is weak evidence of skill.** The 2026-10-01 report (§1) shows the AR-on-level benchmark
  extrapolating rate cycles too far, with the model worse than no-change at every horizon then. The files I read do not say whether the
  RIGL1 cash rate beats no-change.
- **The wage-lag adoption is knife-edge.** It sits at t 2.01 on the record, while at every recursive cut from 2022Q1 to 2024Q2 the
  estimate falls short of 1.96 and the ported 0.498 is used (§1.-796, disclosure 30). So the T2 headline scores a model that differs from
  the record in this coefficient at those cuts. That is R89's rule applied as pre-registered, but it means the record's wage dynamics are
  not the ones the post-COVID origins tested.
- **CN1's prerequisite lies inside a ruled limit.** R207 parks CN1 on the RER's NFA-leg slow mode (§1.-795), which is R205's ruled
  domain (§1.-790). The prerequisite is filed nowhere as a row. As things stand, nothing will un-park CN1.
- **Ratchets that are false at HEAD.** The HY FX disclosure pins (`fx_q1_pos_pin.txt`, `fx_phase_pin.txt`) are off the measurement:
  C-H2 is false at HEAD, Q1 −0.035 → −0.289, phase ratio 0.243 → 0.0076. They were not re-pinned because they never gate (§1.-793). A
  ratchet that is known false and kept reads as noise.
- **The paper's euro-area comparator rows** stay one landing back until RI.H (§1.-793). Since then only the RIGL1 sentinel has run
  (§1.-796). I did not read the RI.H close logs.
