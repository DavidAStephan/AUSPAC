<!-- model-sha1: 547db798bba715a568f42edc3f393555f5fa09b0 | repo-head: 39a2efe | flags:  | written: 2026-12-02 -->

# Verify: estimation practice and provenance (21 comments)

Area: the adoption rule in practice, the generated provenance classes (model description section 3), data flags, the generated
block synopses. Read-only; nothing under `auspac/`, `archive/`, `documentation/`, `data/` or the register was edited.

**How the provenance table was read without writing anything.** `make_provenance_table.py --check` still writes
`evidence/db2/provenance.tsv` in the programme folder, so it was NOT run in place. A scratch copy with only its three path
constants changed (output to the session scratchpad; the pin is only read under `--check`) was run with `--check`:
`CHECK PV-TAB PASS -- 880 parameters: ESTIMATED-AU 95 | PORTED 217 | PORTED-BY-VALUE (unverified) 62 | CALIBRATED 72 |
LAUNCH/NORMALISATION 81 | MINTED 242 | TYPED/SWITCH 69 | UNCLASSIFIED 42; data-dependent 271`. No repo file changed (`git status`
unchanged for `auspac/` and `research/model_build/`). Every class quoted below is from that run [stated].

Claim marks: [stated] = read in code, a block report or a run; [inferred] = my reasoning.

---

## Comment 10 — provenance labels do not match the block descriptions — MODEL-DEFECT (in the provenance generator, not in a simulated equation)

The reviewer is right on every parameter they name, and the cause is in the classifier,
`research/model_build/programmes/deployment_blockers_workflow_2026-10-07/tools/make_provenance_table.py` [stated]:

1. **The "vintage diff" rule (line 71) labels anything that changed since the L166A object (Oct 2026) `ESTIMATED-AU`.** It fires
   AFTER the tag, calibration-name and port rules fail, and it cannot tell a data move from a ruling. 33 of the 95 ESTIMATED-AU come
   from it [stated]. Among them: six exact zeros that are restrictions (`au_n_rw`, `au_binv_kacc`, `a_yh_u`, `a_yh_y`, `au_s_pi`,
   `au_x_fx`; L166A values −0.138, 0.05, −0.07, 0.12, 1, 0.1), calibrations (`au_ecm_pac_binv` 0.07 R250; `au_alpha_ph_r` −0.47 R446;
   `au_alpha_ph_hd` the reference's long run held; `au_rkb_ar_L1` 0.8907 "the SP.H2aR4 calibration", financial report:181/265),
   derived or rescaled values (`au_w_kappa` "(shipped) DERIVED from the reference's slope, the estimate NOT adopted",
   wages report; `au_rkb_fisher` = 1 − ar; `au_tg_res` = a sum of two shares, .mod comment; `au_gamma_m_e_w`/`ne_w` DERIVED, imports
   report; `au_pq_rer` = theta_rer × speed ratio), normalisations (`au_ces_gamma_l` "pinned by the wp1044 §3.1.2 normalisation",
   `au_ces_kl0_nm` "DERIVED: log(AU_KB_NM/AU_K) at the base quarter", supply report:49-59) and data shares (`au_w_m_e`, `au_w_m_ne`,
   `au_wm_e`, `au_wm_ne`, `au_mnio_xnr`). By my reading only about nine of the 33 are adopted fits (`au_ecm_pac_ih`, `au_ih_pac_L1`
   grid point, `au_lambda_ph` t 4.41, `au_rho_ph` t 6.79, `au_ecm_pac_x`, `au_x_pac_L1`, `au_ecm_xres` t 7.76, `au_xres_a` t 16.57,
   `rho_tau_PAYG`) [inferred]. So the headline "95 estimated" overstates fitted, adopted coefficients by roughly 20-25.
2. **The tag regex (line 34) only reads `name = value <- TAG` or a bare ESTIMATED/CALIBRATED/IMPOSED word.** Block reports that
   write the provenance in parentheses (`au_ecm_pac_binv = +0.07 (ROW SP.K6b, R250: top of the AU PAC-consistent interval ...)`,
   business_inv report:24; `au_binv_kacc ... (R242: ... wrong-signed)`), or start the tag with anything else (`au_pq_ygap_sr ... <-
   0.09/w_qn_nm (ROW DH4.3: FR-BDF beta2, CALIBRATED ...)`, prices report:89; `au_w_kappa ... (shipped) DERIVED ...`) are missed.
   That is why `au_pq_ygap_sr` is UNCLASSIFIED [stated].
3. **Rows applied in `auspac/model/apply_review_rows.m` never reach a block report**, and the classifier does not read the joint's
   own inline comments: `au_binv_k = 0.75; // ROW IQ: CALIBRATED` (.mod:2441), `au_ih_k = 1.5; // ROW IHK: CALIBRATED` (.mod:2431),
   `au_pcib_rho = 0.944; // REVIEW ROW AB: CALIBRATED` (.mod:2417), `au_feer_qm = 0.186; // ROW FQ` (.mod:2444). The first two fall to
   PORTED-BY-VALUE by coincidence (0.75 = `rho_to`, 1.5 = `a_to_stamp`); the last two to UNCLASSIFIED [stated].
4. **It ignores Check V's own adjudicated pin** (`auspac/aux/provenance_pin.txt`, 107 rows). 15 rows disagree; seven are Check V
   DERIVED and table UNCLASSIFIED (`au_theta_feer` "ROW N4.2 ... Marshall-Lerner at internal balance", `au_qm_els0`, `w_iad_e_ibnm`,
   `w_iad_e_ibm`, `au_kappa_nwy`, `au_m9b_lvl`), and some are stale on the Check V side (`au_b_ig`, `au_rho_ig` re-estimated in row
   IGE) [stated].
5. **The PORTED rule's text lies when it fires on a "production" tag.** Six rows say "reference value match" while the value differs
   from the named reference value: `au_kappa_ph` 0.6887 vs 1.0, `au_kappa_debt` 0.2016 vs 0.3, `au_kappa_fw` 0.5129 vs 0.5,
   `au_theta_nfa` 0.0118 vs 0.025, `au_kappa_ihq` 0 vs 0.1, `au_alpha_fw_i` 0 vs −0.675 [stated]. These are ABS-share calibrations
   or zeros (register line 1888: "ABS shares 0.6887 / 0.5129 / 0.2016"), not ports.
6. **The "data-dependent" column (271) has the same confound** as rule 1: it is a diff against L166A, so it counts every ruling since
   October as a data dependence. The docstring's control is 109.

Also: `au_taylor_pi_r` is ESTIMATED-AU by an explicit rule (line 67, R384 RE-DERIVED). That is a deliberate choice and arguably right
(the long-run response is the estimate). It would be better as its own class, "derived from an estimate". The mining host's three
"ESTIMATED conditional on the held speed" legs (t 0.90, 1.49, 0.75; mining report:9-15) are counted ESTIMATED-AU, while register
§1.-1169 calls the set "a calibration, disclosed as one".

**Action.** Fix the classifier, then regenerate the table, model description §3 and the paper's counts:
(a) move the vintage-diff rule to a flag, not a class; (b) read parenthetical and non-leading tags; (c) read the joint's
`// ... CALIBRATED|ESTIMATED|DERIVED|IMPOSED` comments; (d) read `provenance_pin.txt` before the fallbacks; (e) class exact zeros
with a ruling as RESTRICTION; (f) add a DERIVED-FROM-ESTIMATE class. No Tier D: no simulated number moves. Do NOT run
`make_provenance_table.py` without `--check` (it rewrites the shrink-only pin).

## Comment 4 — the stated coefficient policy does not match practice — DESIGN-CHOICE-RULED (each departure has a ruling); the paper's rule is wrong

The rule the paper states is R89 (§1.-579): "an insignificant estimate keeps the imposed family value ...; a significant estimate
is never overridden." Practice differs, and every case I checked has its own ruling [stated]:
- Significant estimates overridden: the price EC speed (native 0.0251, s.e. 0.0101, prices report:250-254; R425 calibrates 0.05);
  the hours momentum lag (native 0.308, t 2.46; R379 calibrates 0.40, employment report:25); the policy smoothing (R384, 0.92 after a
  W3e wall failure); the wage-side real-wage correction (0.125, t −3.4, dropped by R423); the transfers term (−0.022, t −2.9,
  zeroed by R457, theory-sign rule).
- Insignificant estimates adopted: the mining legs conditional on the held speed (t 0.90 / 1.49 / 0.75, mining report:13-15, row 1.5,
  §1.-1169); the non-market gap persistence `au_rho_nmk` (t 1.06, supply report:6, row IS4); programme XD's export-deflator
  `au_pxn_rho` (t 0.64), `au_pxn_ecm` (t 1.46, "weakly identified, DISCLOSED") and `au_pxn_f0` (t 1.91) (prices report:57-61). These
  are new legs with no reference value to fall back on [inferred: that is the real rule].
- Australian point estimates used as calibrations below the threshold: `au_alpha_h_y` (t 1.93, R353), the dwelling user-cost pair
  (NW t −1.37, IHR/R444), the dwelling stock loading 1.5 (IHK/R445), the wealth weight 0.100 (t 0.74, register line 1888).
- External benchmarks as the fallback: the wage lag and indexation at ECB-BASE's 0.14 (R276, wages.m:349-357), and the consumption
  speed at FR-BDF's 0.12 (R223).
- The reviewer's threshold cases: the wage slope is 1097.11 / 560.84 = t 1.956 < 1.96, so "just short" is right unrounded
  (wages report:157). That sub-point is a misread. The non-market loading is t −1.97 (supply report:7), above the threshold, and is
  adopted as ESTIMATED.

**Action:** rewrite the policy paragraph (Introduction, overview, Appendix H) to describe the five routes above. No model change, no
Tier D. The reviewer adds no test the rulings lacked. They correctly show that R89's "never overridden" clause has been superseded
case by case (R379, R384, R423, R425, R457).

## Comment 23 — estimation summaries overstate what was fitted — PAPER-ONLY

The model is as Section 3 describes it [stated]. The shared belief core is transcribed from the reference's compiled object by
`make_belief_core.py` (consumption report:52-60, "generated from the compiled production model"), not re-estimated. That is the
closed "insulated belief VAR" item. `pac.estimate.nls` re-mints h at each draw, and minting is a computation, not an estimation.
Of the six PAC hosts (minted `h_pac_*` for consumption, binv, ih, l, mining, pq), only `au_ecm_pac_ih` 0.15 is an adopted estimate;
the other five speeds are CALIBRATED. CES sigma/alpha equal the reference's `sigma_nm` (0.5366) and 0.35, and `au_ces_gamma_l` is a
normalisation (supply report:45-52). **Action:** the three summaries name the routes (adopted current-vintage fits, diagnostic native
fits, the ported core and its 2024Q3 sample, imposed CES, calibrated speeds, computed loadings).

## Comment 137 — wage calibrations depart from the stated fallback — DESIGN-CHOICE-RULED (R276), and the reviewer adds a new point

`wages.m:349-357` [stated] holds the lag at 0.14 and re-estimates the indexation γ every pilot by OLS (lag held, ex-2020-21). It
adopts γ iff it is positive and |t| ≥ 1.96, "else ECB-BASE's 0.14". This vintage gives 0.2334, t 1.90, so the fallback fires (wages
report:15). When R276 was taken (§1.-909) the estimate was 0.276, t 2.25, and it was adopted. The ruling never weighed 0.14 against
the reference's 0, because the fallback was not in play. **New in the review:** γ now switches between about 0.23 and 0.14 with the
data vintage. The t uses homoskedastic OLS errors (`tI`, wages.m:355), not Newey-West. And no test separates 0.14 from 0.
Tier D would size what the choice matters:
`DEV_SET="au_w_index=0,au_w_anchor=0.86"` and `DEV_SET="au_w_index=0.2334,au_w_anchor=0.6266"` (homogeneity: anchor = 1 − 0.14 − γ).
Read the cost-push shock (CPI at Q4, wages) and the +100 bp shock (year-ended CPI). Prediction [inferred]: γ=0 cuts the cost-push CPI
peak noticeably (disclosure 60: the cost push "feeds wages and back") and shrinks the monetary CPI response slightly; 0.2334 does the
opposite. **Action:** paper states R276's fallback rule; optional Tier D above for the disclosure.

## Comment 168 — zeroing the cash-flow legs — DESIGN-CHOICE-RULED (row CF0 / disclosure 82; R457 / disclosure 86)

The answer to the reviewer's open question [stated]: yes, the zeros replace non-zero archived values. `au_c_dsr = 0` "production
alpha_DSR/100 = −0.001006 overridden"; `au_c_dep = 0` "production alpha_dep/100 = +0.0005 overridden" (consumption report:274-275).
The transfers term (+0.031, never estimated) goes to 0 under "keep an estimate only if it is significant with the sign theory
gives" (disclosure 86). That theory-sign rule is a sixth route the stated policy does not list. **Action:** paper only.

## Comment 176 — consumption speed 0.12 — DESIGN-CHOICE-RULED (R223, §1.-823)

`au_ecm_pac_consumption` 0.12, CALIBRATED (classifier `CALIB_NAMES`, "ROW SP.D4 (R223)"). No PAC-consistent estimate was adopted.
0.12 is FR-BDF's value, chosen inside most of the Australian intervals; under R89's literal fallback the rejected 0.2006 would have
been kept. Nothing new to test. **Action:** the paper says that the selection is the principal's R223, at FR-BDF's value.

## Comment 261 — do the native fits re-mint? — REVIEWER-MISREAD (worth one clarifying clause in the paper)

Yes, they do [stated]. The native fits are `pac.estimate.nls` (prices.m:2278, employment.m:211). The Dynare 7.0 routine writes an SSR
function that calls `pac.update.parameters` on every evaluation (`utilities/estimation/write_ssr_routine.m:39`), and that function
recomputes the h vector and the growth-neutrality parameter (`+pac/+update/parameters.m:210-253`). The interval (hours 0.157 ± 2 ×
0.102) and the rejection (price 0.0251, t −2.46 against 0.05) therefore compare fully re-minted PAC specifications. They are Wald
statements, not LR profiles. The "void" read the paper mentions (line 4801) is a simulation at a lower speed without re-minting,
which is a different object. **Action:** say in the paper that native fits re-mint.

## Comment 296 — the native price-speed comparison without cointegration — PAPER-ONLY (the imposition is ruled: R423/R425, disclosure 60)

Disclosure 60 already says the price and trend ULC are not cointegrated (ADF −2.48, 5% critical −2.88), and that "the
single-equation EC speed is about zero under a trend, a break, GST, COVID dummies or a 2000 start". The reviewer is right that the
native 0.025 is conditional on the imposed target. Its t of 2.48 against zero is below Ericsson-MacKinnon ECM-test critical values,
so it is no evidence of error correction [inferred]. A further point: disclosure 60 still quotes the native as "0.029 (s.e. 0.013,
t −1.6 against 0.05)", which does not reject 0.05. The live block report has 0.0251, s.e. 0.0101, t −2.46 (prices report:254), which
does. The paper follows the report, so the disclosure line is stale [stated]. **Action:** limit the sentence to the imposed
specification; refresh disclosure 60's native numbers at the next landing.

## Comment 337 — the archived NLS robustness claim — PAPER-ONLY (archive only; no bearing on the model of record)

`data/pac_blocks/nls/RESULTS_NLS_COMPARISON.md` [stated] covers consumption, employment and housing. Δb0 is +0.003, −0.004 and
+0.006: agreement to two decimals, not three. The housing lag moved by −0.07. The block-VAR PV terms were frozen at the hand χ
("only the target-expectation weights are internally consistent"). "Without the clamps" holds for the speeds only; the hand
consumption lag clamp bound. **Action:** reword ("within 0.006"), name the three blocks, cite the file and its caveat.

## Comment 346 — house-price speed is not a below-threshold adoption — PAPER-ONLY

The dwelling report (REVIEW ROW 4.3 / ROW PHT) shows `au_lambda_ph` = 0.1129, t 4.41 against zero, and t −2.78 against the
reference's 0.184 [stated]; register §1.-1173 says the same. Since row PHT added the trend regressors the adoption has been above
threshold. The declaration's "adopted below the threshold" is from an earlier fit. **Action:** correct the declaration (Appendix H,
"Estimation on the model's own history").

## Comment 106 — dwelling calibrations at Australian point values — DESIGN-CHOICE-RULED (IHR: R444 agent-provisional; IHK: R445 principal)

Both are stated in the code. `au_ih_hat_i = −0.0156134720 <- CALIBRATED (ROW IHR): (4/100) × b_uc × (1 − rho), b_uc −1.2968 ...
(NW t −1.37)` (dwelling report:24), and `au_ih_k = 1.5; // ROW IHK: CALIBRATED ... (the data's point value about 1.5, not
identified)` (.mod:2431). R445 reads "BOTH LOADINGS CALIBRATED, NOT IDENTIFIED". The household recap (main_slim.md:3646-3649, "the
other coefficients of the two hosts are the reference's or calibrations to it") is wrong for these two and for `au_alpha_ph_r`.
**Action:** fix the recap and list "Australian point value when not identified" as a route under comment 4.

## Comment 146 — the user-cost sample end — PAPER-ONLY (plus stale hard-coded strings in the block report)

The user-cost OLS runs on `rangeRKB = rangeOLS(1):min(rangeOLS(end), last quarter every regressor is finite)` (financial.m:120-124).
The dynamic print in this vintage gives **1995Q1..2026Q2**, equal to the block range (financial report:177) [stated]. The same line's
hard-coded text, "ONE quarter short ... AU_P_IB_L / AU_P_QNM_L / AU_TAU_CIT_GAP end at 2025Q4" (financial.m:1605), is stale. So is
"C4 rangeOLS 1995Q1..2026Q1 PASS" (financial.m:1643, a literal). The paper's data flag (main_slim.md:11869-11872) copied the stale
text; its provenance note (main_slim.md:4321-4324, "1995Q1–2026Q2") is the correct one. `au_rkb_ar_L1` and `au_rkb_i10y` are
calibrated (financial report:265), so the regression feeds only the printed comparators. **Action:** delete the flag's second
sentence or re-date it. Make the two prints dynamic when `auspac/` is next edited.

## Comment 164 — the net-worth gap 2025Q4 → launch — DESIGN-CHOICE-RULED (R293 overlay, "carried flat beyond the data's end"); the paper's "no quarter is filled by assumption" is false

`data/household_nw_q.csv` ends 2025Q4 (nw_gap −0.00412). `fiscal.m:734-736` carries every household balance-sheet gap flat past
its last observation (`v(f2+1:end) = v(f2)`): the wealth, debt-to-income, debt-service and financial-wealth gaps. The deposit rate
and deposit income are carried the same way (fiscal.m:807-808), and the turnover gap too (DN7a) [stated]. So `AU_WEALTH_GAP` in
2026Q1-Q2 is 2025Q4's value. The consumption target reads `au_c_w*X_AU_HHWREF` net (with `au_hh3_on = 1` the live
`au_c_w*AU_WEALTH_GAP(-1)` cancels against `-au_c_w*(AU_WEALTH_GAP(-1)-X_AU_HHWREF)`, .mod:2525). The reference is the lagged
realised gap on history (apply_review_rows.m:1116) and the second-pass no-shock path on the projection (auspac_baseline.m:1277-1278),
so it starts from the carried value. Size: 0.1 × 0.004 = 0.0004 log points of target [inferred: negligible]. **Action:** the paper
says which series are carried flat and from when. Nothing for the model.

## Comment 193 — audit flags and ported coefficients — EMPIRICAL-CHECK-NEEDED (a provenance trace, no regression)

The direct trace is done [stated]. The dd model reads none of the flagged series. AWE `A84990050R` (flag c) has "no reader found
by name" (DATA_DICTIONARY.md:75). The legacy `house_price_history_long.csv` (flag g) was replaced in the dd history by the BIS
back-chain (R298, `data/build_house_price_q.py`; dwelling.m:229-232). `A2302898C` (flag d) has no reader in `auspac/` or the
builders. Flag h is stale for the dd model: it does read ABS 5302 (`data/build_bop_nfa_q.py`, financial.m:1020-1024; R313/R314).

**Not traced:** ported coefficients whose archived estimator used a flagged input. Two leads:
- `data/pac_blocks/estimate_leverage_d2y.m` reads `house_price_history_long.csv` (line 17). The ported `au_rho_d2y` 0.68 may come
  from it.
- `au_alpha_ph_hd` holds the reference's long-run loading, which was fitted on the legacy house-price history.

**Action:** for each PORTED parameter (217 + 62 by value), map reference name → `data/pac_blocks/estimate_*.m` → input files, and
intersect with the flagged set. MATLAB-free; one table.

## Comment 45 — HP gaps at launch — EMPIRICAL-CHECK-NEEDED (a first measurement made here)

`AU_UBAR = hp_trend(u, 1e5)` on the full labour history (auspac/data/build_dbase.m:500). The "0.68pp end-of-sample bias" has no
artefact: build_dbase.m:480-484 asserts it, and the register has no measurement [stated by grep]. A real-time read on
`data/labour_macro_series.csv` (script `evidence/verify_provenance_hp_realtime.py`, run here; it writes nothing) [stated]:
- HP(1e5) endpoint minus the full-sample HP, for origins with at least 12 later quarters (last 68): mean −0.26, mean|·| 0.68, max
  1.31 pp.
- 2000Q1-2019Q4 origins: mean −0.25, mean|·| 0.61 pp.
- The 40-quarter trailing mean against the same full-sample HP: mean|·| 0.36 pp (0.63 pre-2020). At the last quarter it differs by
  0.65 pp, which is very likely how the 0.68 was measured: a filter difference scored against the HP itself.
- Origin 2021Q2's endpoint was revised by −0.92 pp after 20 quarters; origin 2025Q2's by +0.03 after 4.

So the two-sided trend does not avoid end-point error at launch: its own revision is about as large as the bias it replaced
[inferred from the above]. Sector gaps (HP 1600) were not measured. **Action:** the paper qualifies the claim and reports these
revisions. The model is untouched. The launch gap moves only the baseline; scenario deviations are unaffected to first order
[inferred]. Forecasting is out of the standing priority.

## Comment 341 — the pre-2003 house-price source — PAPER-ONLY

The model of record reads `data/house_price_q.csv`, built by `data/build_house_price_q.py` [stated]:
- from 2003Q3, ABS 6416 RPPI (A83728455L) chain-linked on 6432 (A83728647F);
- before 2003Q3, back-chained on BIS `Q:AU:N:628` (nominal, index; `data/abs_rba/bis_spp_au_q.csv`, fetched 2026-10-22; R298).
Both sources are original series, not seasonally adjusted [inferred for the BIS series from its dataset; the file carries no SA
flag]. The appendix row (main_slim.md:12081) is the archived audit's file. Only `data/pac_blocks/estimate_leverage_d2y.m`
(archived) still reads it. **Action:** a dd row in the inventory with the BIS key, the splice quarter and "Orig."

## Comment 350 — declared vs compiled counts — PAPER-ONLY

The compiled object gives endo 570 (471 declared + 99 auxiliary), exo 244, param 880 [stated]. `modfile.json` holds 570 equations;
`modfile-original.json` holds 471. The reviewer is right that each auxiliary adds an equation. **Action:** "471 declared equations
(570 after preprocessing)"; regenerate the Check I claims if the sentence changes.

## Comment 307 — coefficients that embed unit bridges — MODEL-DEFECT (a breach of the project's own units convention; the values are right)

Two hidden bridges [stated]:
- `AU_IH_HAT` (log, fraction) reads `AU_I_GAP(-1)*au_ih_hat_i` and the inflation gap times `au_ih_hat_pi`, both percent %/q
  (.mod:2891). The coefficient is `(4/100) × b_uc × (1 − rho)` = −0.0156 (dwelling report:24).
- `diff(log(AU_PQ_NM))` reads `au_pq_uck_sr*diff(AU_RKB_GAP)`, where `au_pq_uck_sr` = gamma_uck_nm/100 (prices report:90) and
  `AU_RKB_GAP` is percent (its legs are `AU_I_GAP` and `AU_PIBAR` with unit long-run gains, .mod:2750).
CLAUDE.md "Conventions" forbids both. The same section of the equation shows visible bridges elsewhere (`AU_PIW_GAP*au_pq_ulc_sr/100`).

A related generated-doc defect: `make_dd_model_description.py:15-20` labels every `*_GAP` without a PCT-regex hit as "fraction".
The glossary therefore calls `AU_S_GAP`, `AU_RKB_GAP`, `AU_BS_PI_GAP`, `AU_BS_I_GAP`, `AU_BS_U_GAP` and `AU_BS_S_GAP` fraction, though
all are percent (the paper itself says per cent for `AU_S_GAP` and `AU_RKB_GAP`).

**Tier D (a behaviour-neutral refactor; the prediction is no movement):** a DEV_PATCH that replaces `AU_I_GAP(-1)*au_ih_hat_i` with
`AU_I_GAP(-1)*4/100*au_ih_hat_i`, the inflation term's `*au_ih_hat_pi` with `*4/100*au_ih_hat_pi`, and `au_pq_uck_sr*diff(AU_RKB_GAP)`
with `au_pq_uck_sr*diff(AU_RKB_GAP)/100`, together with `DEV_SET="au_ih_hat_i=-0.390336800,au_ih_hat_pi=0.390336800,au_pq_uck_sr=0.1878"`. [superseded] (trial settings, or the record before this review, joint 547db798bba7)
Expected: R0 class panel and LR identical to the null to round-off (MCE/HY files carry the same terms, 3 hits each). A landing must
change `dwelling.m` (the companion that mints the ih h-vector) and `prices.m` the same way. **Action:** low priority; fix the
generator's unit heuristic at the same time.

## Comment 82 — GENERATED synopsis misdescribes B447-B471 — PAPER-ONLY (generated documentation)

`make_dd_model_description.py:39-46` [stated] puts in "generated" every equation that no block `.mod` names and whose name matches
no host prefix. The 25 such equations are the row-added objects: `AU_TGAIN`, `AU_PV_FRB`, `AU_PV_PID`, `AU_I_SYS`, `AU_NFD_L`,
`AU_SPR`, `AU_RUX`, `AU_PCIB_L`, `AU_FEERW_L`, `AU_X` and others (description 1.15). The `pe_*` terms are filed under their hosts
(for example `pe_ocor`, description line 51). The synopsis text is hand-written in
`research/model_build/programmes/deployment_blockers_workflow_2026-10-07/MODEL_DESCRIPTION_body.md:15` and is wrong. **Action:**
rewrite line 15 ("equations added by review rows outside any block file: financial present values, the policy rule's systematic
part, external-account and accounting auxiliaries"), point to the host sections for `pe_*`, and regenerate.

## Comment 147 — the employment synopsis — PAPER-ONLY (generated documentation)

`AU_L_HAT` (.mod:2939) = rho·hat(−1) + au_nlive·au_n_mkt_w·[(YHAT_NM_DEM − rho·YHAT_NM_DEM(−1))/au_w_qn_nm + au_n_rw·AU_RW_L(−1)]
+ pop. It reads the current and lagged demand gap, and `au_n_rw = 0` (.mod:2398, review row 3.2a). The host (.mod:2921) reads
`au_l_ygap_sr*AU_YHAT_NM_DEM + au_l_dy*diff(AU_YHAT_NM_DEM)`. Provenance (employment report:24-45): EC 0.30 CALIBRATED (row 3.4),
L1 0.40 CALIBRATED (R379), L2/L3 ported (b2_n, b3_n), `au_l_dy` "HELD at the heads host's record value (R195)". So only `au_l_dy` is
carried from the heads host, not the speeds. **Action:** rewrite `MODEL_DESCRIPTION_body.md:5`.

## Comment 184 — the wages synopsis — PAPER-ONLY (generated documentation; one stale block-report string)

The wage equation `AU_W` (.mod:3161) [stated] reads: lagged wage growth ×0.14, `(au_pi_ss + AU_PITAR_DEV)/100` ×0.72 (the official
target path, not `AU_PIBAR`), lagged CPI inflation ×0.14, trend productivity ×0.86, `−au_w_kappa*AU_PV_U/100`, and the mining
spill-over. The two real-wage corrections are zero (`au_w_rw_gap = 0`, `au_ecm_pac_w = 0`, R423). `AU_PIW_GAP` is not a regressor.
The wages block report also says the anchor is "on AU_PIBAR/100" (wages.m:386, a literal), which is stale against the equation.
**Action:** rewrite `MODEL_DESCRIPTION_body.md:6`; fix the wages.m print when `auspac/` is next edited.
