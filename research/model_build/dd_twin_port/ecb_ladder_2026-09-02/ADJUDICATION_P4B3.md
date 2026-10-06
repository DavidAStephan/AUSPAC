<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-06 -->

# ADJUDICATION — probe P4B3 (row 4a-B3 pre-stage measurement)

Filed verbatim by the orchestrator from the ladder-analyst's return, 2026-09-06. Report of record `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/p4b3_pv_u_gap_report_P4B3.txt` (= `dd_twin/probes/p4b3_pv_u_gap_report.txt`, run 3, 303 lines; token `:303`). Spec `STAGE_SPEC_4A_B3_PV_U_GAP.md`. The analyst edited nothing and ran nothing.

---

**ADJUDICATION — probe P4B3 (row 4a-B3 pre-stage measurement).** Report of record `/Users/davidstephan/Documents/AUSPAC/dd_twin/probes/p4b3_pv_u_gap_report.txt` (run 3, 303 lines; token `:303`). Spec `/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_4A_B3_PV_U_GAP.md`. I edited nothing and ran nothing.

**1. CONTROLS PC0–PC6 — all PASS [stated]**

| PC | verdict | deciding line |
|---|---|---|
| PC0 dbase pre-flight | PASS | `:20`; all 13 + `AU_W` present, `AU_U_GAP` and `AU_PI_M` last non-NaN **2025Q4** (`:15,:17`), rest 2026Q1 — tail spread 1 q ≤ 1. This CONFIRMS as measured what §0's HISTORY paragraph carried as `[inferred]`. |
| PC1 compiled equation | PASS | `:45` `equation found=1 ; au_w_slack word boundary=1`; verbatim host at `:44`. |
| PC2 seven-leg identity | PASS ×5 | max\|resid\| `1.739e-10` (`:58`), `1.051e-09` (`:107`), `1.027e-09` (`:155`), `6.702e-11` (`:203`), `9.831e-10` (`:251`) — each against its derived floor, `PASS=1` in-line. |
| PC3 NC-F (`AU_G_GAP` ≡ 0) | PASS ×5 | `PC3=1` in each header, and independently visible: `b_g_gap +0.000000e+00` in all five term tables (`:82,:131,:179,:227,:274`). |
| PC4 drop-`b_yhat_nm` self-test | PASS ×5 | `PC4=1` in each `===` header (`:58,:107,:155,:203,:251`). |
| PC5 bridge sd | PASS (printed) | `:68-80` etc.; see finding F2 below. |
| PC6 scope | PASS | `:296-298` — `consumption_joint.mod` hash BEFORE=AFTER `6d584195…`; `dynare/` git status empty; `dd_twin/model` BEFORE=`M build_joint_mce.m` = AFTER (dirty from another coder, **unchanged by the probe**), scope note `:299-301`. |

Ancillary: the ported-term arithmetic is already verified pre-stage — `−kappa_w·b_u_gap·1e-4 = −0.00183405663053` = compiled `au_w_slack`, max dev `4.337e-19`, `PASS=1` (`:50`). That is control C-EQ measured on the shipped model, one stage early. Compile triple `endo 372 | exo 122 | param 738` (`:3`) = §0's shipped twin [stated]. `kappa_w = +289.8781` read from `model_object.json` (`:40`), never typed.

**DISCLOSURES (three, none of them adjudications):** (a) run 1 ABORTED in the probe's own instrument code on a `dvState.AU_PIBAR` field bug — fixed, re-run; own-controls abort #1 for this row, clause 4's "abort in this stage's OWN instrument code on a non-pinning call" path, diagnosed and re-run, not a stage failure. (b) run 2 is numerically IDENTICAL to run 3 and is archived at `/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/p4b3_pv_u_gap_report_RUN2_PC6_concurrency.txt`; its only FAIL was PC6's scope check, tripped by another coder editing `dd_twin/model/build_joint_mce.m` mid-run — a **concurrency artefact**, not a probe defect (the same file is dirty-but-unchanged in run 3, `:298`). (c) §2's bands below are written AFTER the measurement and are disclosed as such; none is tuned toward.

**2. PER SHOCK — C / O / N / R, dominant omitted term, PE bounds** [all stated]

| shock | argmax Q1..40 | C | O | N | R=O/C | dominant omitted term @argmax | PE-wage impact / cum (pp/q) | PE-CPI (info) |
|---|---|---|---|---|---|---|---|---|
| `eps_i` | **Q3** `:67` | −1.043e-05 | −8.416e-04 | −8.520e-04 | **+80.69 REINFORCING** | `b_i_gap` −7.991e-04 = **+94.9 % of O**; `b_yhat_nm` +5.1 % (`:89,:85`) | −0.0842 / **−0.1676** | −0.0585 |
| `eps_g` | **Q3** `:116` | +1.191e-05 | +8.978e-05 | +1.017e-04 | **+7.54 REINFORCING** | `b_yhat_nm` +8.928e-05 = **+99.4 %** (`:134`) | +0.0090 / +0.0179 | +0.0062 |
| `eps_pibar_au` | **Q7** `:164` | +8.600e-05 | +7.958e-05 | +1.656e-04 | **+0.93 REINFORCING** | `b_yhat_nm` +72.9 %, `b_i_gap` +42.3 %, `b_pi_au_gap` −17.3 % (`:182,:186,:187`) | +0.0080 / +0.0158 | +0.0055 |
| `eps_tot_perm` | **Q2** `:212` | −3.520e-07 | +5.179e-05 | +5.143e-05 | **−147.13 OFFSETTING** (C ≈ 0 denominator) | `b_pi_au_gap` +5.291e-05 = **+102.2 %**; `pi_m` −8.3 % (`:235,:237`) | +0.0052 / +0.0103 | +0.0036 |
| `eps_ustar` | **Q4** `:253` | −6.722e-04 | +4.064e-04 | −2.658e-04 | **−0.60 OFFSETTING** | `b_yhat_nm` +59.7 %, `b_i_gap` +43.2 % (`:277,:281`) | +0.0406 / **+0.0809** | +0.0282 |

Signed-R sweep over the reported quarters: `eps_i` REINFORCING Q4–Q17 (+2.27…+80.69), OFFSETTING Q20/Q26 as C changes sign (`:60-66`); `eps_g` reinforcing 6 of 8 (`:109-116`); `eps_pibar_au` reinforcing Q4–Q12 then offsetting Q16–Q20 (`:157-164`); `eps_tot_perm` mixed, \|R\|>1 at Q16 (+3.78) and Q17 (+1.20) (`:208-209`); `eps_ustar` mixed, +60.3 at Q12 off a near-zero C (`:255`).

**Does the omission REINFORCE as §0's Okun arithmetic predicted (same sign, 2.33×)?** **Partly, and its carrier is different.** At the argmax it reinforces on 3 of 5 shocks and by far more than 2.33× on two of them (`eps_i` +80.7, `eps_g` +7.5) [stated]. It OFFSETS at the argmax on `eps_ustar` (−0.60) — the shock that loads `u_gap` most directly, i.e. exactly the path the Okun arithmetic was written for — and on `eps_tot_perm` (against a C of 3.5e-07, an artefact of a vanishing denominator, not a large offset) [stated; the eps_ustar reading is the substantive one]. And the predicted carrier `b_yhat_nm` dominates on only 3 of 5 (`eps_g` 99.4 %, `eps_ustar` 59.7 %, `eps_pibar_au` 72.9 %); on `eps_i` it is `b_i_gap` (94.9 %) and on `eps_tot_perm` `b_pi_au_gap` (102.2 %) [stated]. §0's arithmetic was marked `[inferred, arithmetic only]` and is now superseded by measurement on both counts — record that, do not re-argue it.

**F2 — a finding the LIVE stage must carry.** Four of the twelve ported terms have `sd(bridged dv) = +0.000000e+00` on **every** probed shock: `AU_G_GAP` (frozen, PC3's object), `AU_QM_GAP`, `AU_YHAT_US`, `AU_DPCOM` (`:73,:78,:80` and the same four rows at `:122/:127/:129`, `:170/:175/:177`, `:218/:223/:225`, `:265/:270/:272`) [stated]. §0's F2 line "MOVABLE on an IRF 97.110 %" removed only `b_g_gap`; on these five shocks the movable mass is **94.975 %** (97.110 − 0.274 − 1.861 − 0.0008) [inferred, arithmetic]. This is precisely Check J's stated blind spot ("the coefficient is fine but the state never moves") and must be DISCLOSED in the LIVE `wages.m` report, not treated as a defect; C3 must be written against `sd(AU_PV_U)`, never against these four inputs.

**3. MATERIALITY VERDICT — LIVE.** The pre-stated band (§0b, written before the run) reads:
- **(i)** trips on **20 of 25** shock×leg certified-quarter tests. Decisive extremes: `eps_i`/`cpi_inflation_qtr_pp` @Q5 `|O|=8.1182e-04` vs `|C|=9.7718e-05`, **ratio 8.3077** = 83× the 0.10 band (`:96`); `eps_tot_perm`/`cpi_inflation_yy_pp` @Q2 ratio 147.1275 (`:242`, off a near-zero C — disclosed, not leaned on); `eps_ustar`/`unemployment_rate_pp` @Q4 ratio 0.6046 (`:291`). Non-trips: `eps_g`/`unemployment_gap_pp` 0.0857 (`:149`), `eps_pibar_au`/`unemployment_rate_pp` 0.0666 and `_gap_pp` 0.0180 (`:196-197`), `eps_tot_perm`/`cpi_qtr` @Q1 0/0 (`:241`), `eps_ustar`/`cpi_qtr` @Q6 0.0012 (`:288`).
- **(ii)** trips on **5 of 5** shocks: max\|PE-wage-cum\| 0.167619 / 0.017881 / 0.015849 / 0.010314 / 0.080944 pp/q vs the 0.01 band (`:101,:150,:198,:246,:293`). `eps_tot_perm` clears it by 3 % only — disclose the margin.

Either branch alone carries it. **VERDICT: LIVE.** The omission is not immaterial; row 4a-B3 proceeds to the LIVE stage `L37A`. No argument past the band. §0b's alternative path (disclosure-only closure, `coverage_map_pin.txt:762`/`:153` rewritten to "MEASURED, magnitude X") is NOT taken.

**4. §2 BANDS ⧗ FILLED — for the LIVE prereg (PREREG_4A_B3.md). Written AFTER a measurement; disclosed as such; not tuned toward.**

**P4 (wage inflation, `dv(diff(log(AU_W)))·100` pp/q).** Predicted move = the probe's `100·O(q)`; band = ±3× the own-lag-cumulated PE bound at the peak quarter; `> 10×` ⇒ RECORDED + re-verified, never a kill [band arithmetic inferred from the stated PE bounds].

| shock | impact Q1 | peak Q | predicted peak move | band (±3× PE-cum) | re-verify threshold (10×) |
|---|---|---|---|---|---|
| `eps_i` | **0.0000 exactly** | Q3 | −0.0842 | ±0.5029 | ±1.6762 |
| `eps_g` | **0.0000** | Q3 | +0.0090 | ±0.0536 | ±0.1788 |
| `eps_pibar_au` | **0.0000** | Q7 | +0.0080 | ±0.0475 | ±0.1585 |
| `eps_tot_perm` | **0.0000** | Q2 | +0.0052 | ±0.0309 | ±0.1031 |
| `eps_ustar` | **0.0000** | Q4 | +0.0406 | ±0.2428 | ±0.8094 |

**P4-Q1 (new sub-band, and the sharpest control the probe hands the LIVE stage):** `C = O = N = 0` exactly at Q1 on all five shocks (`:59,:108,:156,:204,:252`) — every regressor enters at `(-1)` and `AU_PV_U`'s SS is 0. So the LIVE stage must leave `dv(pi_w)` **bit-unchanged at Q1 on every shock**; any Q1 move is a timing error in the ported equation and is seen-to-fail, not a judgement call. Add it to §3's control list.

**P5 (which scored legs move most).** `eps_i` is the dominant shock by an order of magnitude in `|O|` at certified quarters (5.5e-04…8.1e-04, `:96-100`). Ordered expectation: (1) `eps_i`/`cpi_inflation_qtr_pp` @Q5 and `cpi_inflation_yy_pp` @Q7; (2) `eps_i`/`unemployment_gap_pp` @Q11, `consumption_pct` and `unemployment_rate_pp` @Q10; (3) `eps_ustar`/`unemployment_rate_pp` + `unemployment_gap_pp` @Q4 and `consumption_pct` @Q13; (4) `eps_tot_perm`/`unemployment_gap_pp` @Q13; (5) `eps_pibar_au`/`consumption_pct` @Q53; (6) `eps_g`/CPI pair @Q14/Q16. Expected LEAST-moved, and these are the diagnostic ones: `eps_ustar`/`cpi_inflation_qtr_pp` @Q6 (ratio 0.0012) and `eps_pibar_au`/`unemployment_gap_pp` @Q15 (0.0180) — a large move on either is evidence of a bridge error, not of the stage's mechanism. `policy_rate_*` legs are NOT measured by the probe [stated: absent from its materiality set]; they follow the CPI legs by P5's chain and any policy move must be attributed through a CPI move first.

**P10 (TOTALGAP / INSIDE).** Keep §2's prior band **TOTALGAP 107 ± 5 / INSIDE 18 ± 4** unchanged — the probe measures a wage-curve term, not leg gaps, so no directional refinement is derivable from it [inferred; stated only that the wage term moves]. What the probe DOES license is the attribution rule: every INSIDE/TOTALGAP move must be attributed first to the `eps_i` or `eps_ustar` wage→ULC→price chain (the two shocks carrying ≥ 0.08 pp/q cumulated PE wage bounds); a move concentrated on `eps_g`/`eps_pibar_au` unemployment legs, which the probe measured BELOW the 0.10 band (`:149,:196,:197`), is UNATTRIBUTABLE to this stage's mechanism and is clause 2. P6 (≥ 100 of 145 legs move) is supported and stands unchanged: all five probed shocks carry non-zero `O` from Q2 onward.

**5. NO RULING TAKEN.** `kappa_w = 289.8781` is calibrated off the companion's `pv_u_gap`-on-`u_gap` slope (§0, `au_pac.mod:1210-1214`); the measurement that the omitted terms exceed the carried one by 2.3×–80× on `eps_i` is exactly the input to the question of whether that calibration should be re-derived once all thirteen loadings are live. That is **R15**, the principal's, per §4 NOT PROPOSED. Named, and I stop there. No closed item is re-opened; `pv_u_gap_mce` stays row 4b-M6, OPEN.

**6. TEXT TO CARRY**

*Register — next free number is `§1.-327`, headline in house style:*
> `feat(dd-twin): §1.-327 PROBE P4B3 MEASURED — LIVE: the twin's wage curve carries ONE of pv_u_gap's fourteen loadings and the other thirteen are NOT small — on eps_i the omitted set is 80.7× the carried slack term at its Q3 argmax (O −8.416e-04 vs C −1.043e-05) and 8.31× the carried term at cpi_inflation_qtr_pp's certified Q5, against a pre-stated 0.10 band; (i) trips on 20 of 25 shock×leg tests and (ii) on 5 of 5 (max cumulated PE wage bound 0.1676 pp/q vs 0.01); §0's Okun arithmetic was RIGHT on sign at 3 of 5 argmaxes and WRONG on carrier — the driver is b_i_gap (94.9 %) on eps_i and b_pi_au_gap (102.2 %) on eps_tot_perm, not b_yhat_nm, and on eps_ustar the omission OFFSETS the carried term (R −0.605 @Q4); four of the twelve ported terms (b_g_gap, b_q_m_gap, b_yhat_us, dln_pcom) have sd = 0 on every probed shock, so movable mass is 94.975 %, not §0's 97.110 % — Check J's stated blind spot, disclosed; every PC0–PC6 PASS (PC2 identity ≤ 1.7e-10, PC3 the frozen AU_G_GAP term identically 0, PC6 dynare/ clean and consumption_joint.mod hash unchanged); run 1 aborted on the probe's own dvState.AU_PIBAR field bug (fixed), run 2 numerically identical with a PC6 FAIL that was another coder editing build_joint_mce.m mid-run (concurrency artefact, archived); read-only, dynare/ untouched, NO model change; NEXT: LIVE stage L37A under PREREG_4A_B3 with §2's ⧗ bands FILLED FROM THIS REPORT and disclosed as post-measurement`

*Ledger row `4a-B3` note:*
> `PROBE MEASURED → LIVE stage L37A owed (P4B3 run 3, LIVE on both branches: eps_i/cpi_qtr @Q5 ratio 8.3077 vs band 0.10; max|PE-wage-cum| 0.167619 pp/q vs 0.01). Row 4b-M6 (pv_u_gap_mce) stays OPEN.`

*SYNTHESIS addendum line (A1.27 — no new row id needed; the finding attaches to 4a-B3 and to the existing 4b-M6 row):*
> `A1.27 (2026-09-06) — row 4a-B3's pre-stage probe P4B3 MEASURED the twin's wage-curve omission as LIVE, not immaterial: 13 of pv_u_gap's 14 loadings are absent and the missing set is 80.7× the carried slack term at eps_i's Q3 argmax and 8.31× it at cpi_inflation_qtr_pp's certified Q5. Two corrections to §0 as filed, both measured: the omission's carrier is b_i_gap / b_pi_au_gap on two of five shocks (not b_yhat_nm), and it OFFSETS rather than reinforces on eps_ustar. Whether kappa_w's 34.32/λ calibration should be re-derived once the full literal is live is R15 (principal's) and is not taken here.`

*Prereg §5-style OUTCOME lines for the probe:*

| # | predicted (§0b) | measured | verdict |
|---|---|---|---|
| PC0–PC6 | all PASS or ABORT | all PASS (`:20,:45,:58…:251,:296-298`) | MET |
| §0 Okun prior | omission REINFORCING, ≈ 2.33× the carried term, carried by `b_yhat_nm` | reinforcing at 3/5 argmaxes, 0.93×–80.7×; offsetting on `eps_ustar` (−0.605) and `eps_tot_perm`; carrier `b_i_gap`/`b_pi_au_gap` on 2/5 | PARTLY MET — sign yes, magnitude and carrier NO; §0's `[inferred]` line superseded by measurement |
| materiality (i) | ≥ 0.10 at any cert_q on any shock ⇒ LIVE | 20/25 trip; max 8.3077 (`:96`) ex-artefact, 147.13 (`:242`) with it | TRIPPED |
| materiality (ii) | cumulated PE wage bound ≥ 0.01 pp/q at q ≤ 40 | 5/5 trip; max 0.167619 (`:101`); min 0.010314 (`:246`, +3 % margin — disclosed) | TRIPPED |
| §0b decision | LIVE or MEASURED-OMISSION | token `:303` `P4B3: MEASURED -- LIVE (…)` | **LIVE** |
| scope | `dynare/` untouched, no model edit | `:296-297` hash unchanged, git status empty | MET |

*Prereg-for-the-LIVE-stage instruction:* sign `PREREG_4A_B3.md` copying spec §0/§1/§3/§4 **verbatim**, with §2 carrying the P4/P4-Q1/P5/P10 bands above and the sentence "these bands are written after the P4B3 measurement and are disclosed as post-measurement; none is tuned toward". Carry into §1's edit list the orchestrator's V1 finding — **five** live readers of `au_w_slack`, not three: `dd_twin/gates/pf_gates_twin.m:256,:282`, `dd_twin/probes/fragility_probe.m:107`, `dd_twin/probes/brake_loop_probe.m`, `dd_twin/probes/brake_strength_probe.m`, **plus `dd_twin/parity/tot_parking.m:406,426` and `dd_twin/probes/pf_price_host_rate_probe.m:206`** — all re-pointed in the same edit, and C8's `grep -c 'au_w_slack' = 0` extended to both new files or the PREREG_3_1 A2 abort shape recurs. Snapshot per §5 item 2 before any edit.

---

**Orchestrator note (V4 read, 2026-09-06):** the addendum number in §6 is superseded — A1.27 is taken by row 4a-B8 (L36A, §1.-326, docs in flight at the time of this filing); the P4B3 addendum is **A1.28**. The register number §1.-327 stands.
