<!-- model-sha1: 5ecbaa3e4bf5a3f8c940be66e6e0c44be81f60a9 | repo-head: 0ad4def | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-09 -->
<!-- NB stamped with the WORKING-TREE hash; dynare/aux/model_object.json was STALE for the
     whole of this pass and the .mod hash moved twice while it ran (85c8df64 -> 5ecbaa3e ->
     db73ba2b), i.e. another agent was editing the model concurrently. -->

# P7 — RDP prose pass (cross-model comparison Tier 4 + P1/P2 ground-truth repair)

Scope: `documentation/rdp/` only. No MATLAB, no gates, no `build.sh`, no commit.

## Standing constraint that shaped every edit

`python3 dynare/aux/model_facts.py --check` reported **STALE** at the start of the pass and
stayed stale throughout (the working-tree `au_pac.mod` hash moved twice during the pass).
Per the instruction, **no parameter value is quoted in any line added here**. Every new or
rewritten passage is written symbolically, and where the paper previously published a value
that P1/P2 superseded, the value is either removed and routed to Appendix~D (which is
generated from the compiled model) or retained and marked `[superseded]`. IRF numbers were
not touched anywhere — Check F paper-vs-pin sync remains owed on a later pass, as planned.

## Tier-4 items (SYNTHESIS §2)

| # | Item | Landed at |
|---|---|---|
| 1 | supply F2 — wp736 §4.9 as family precedent for companion-space pinning | `sections/S03_expectations.tex:208-223` (new para after the `sigma_q` disclosure) |
| 2a | supply F5 — `eps_gprod` as an AUSPAC innovation, no counterpart in any reference shock menu | `sections/S04_supply.tex:351-365` (after the Harrod-neutral TFP verification) |
| 2b | supply F5 — `eps_dy_bar` "estimation observable only" | `appendix/B_parts/B01_potential_and_supply.tex:330-333` (descriptor for `dy_bar_gap`) |
| 3 | investment F4a — leverage-dependent corporate spreads now family-standard (wp1044 eq.~50) | `sections/S06_investment.tex:158-162` (after the WACC/financial-accelerator para) |
| 4 | fiscal F6 — FR-BDF multiplier comparator footnote + monetary-union caveat (closes register §1.-11's owed item) | `sections/S10_fiscal_monetary.tex:224-242` (footnote `fn:frbdf_multiplier`); cross-reference added at `sections/S02_overview.tex:418-421` |
| 5 | monetary F5 — RE-BASE WP2965 §2.1 precedent for keeping the belief-VAR-priced counter-cyclical premium under MCE | `sections/S11_properties.tex:397-405` |
| 6 | supply F7 — forecast-horizon caveat on frozen industry shares | `sections/S04_supply.tex:64-83` (new `\paragraph` in the five-way partition subsection) |
| 7 | SYNTHESIS §3 — the six confirmed leads over the reference family | `sections/S01_intro.tex:84-105` (new para after the four "departures") |

Notes on the individual items:

- **(1)** Written as *precedent*, not justification: the paragraph first states the doctrine
  (pin to the companion's own sustained/long-run moment, never to a realised live moment,
  because the live long-run response is zero by design), then cites wp736 §4.9 pp.96–97 and
  its eqs.~129–130 ("trends should be exogenous when feasible"; anchor "not to the *actual*
  variable… but to the long run equilibrium") as the family's own statement of the same
  principle.
- **(2a)** The claim made is the falsifiable one from `supply_longrun.md` F5: no counterpart
  in the *published shock menu* of FR-BDF, ECB-BASE, ECB-MC or PEER-B. The scale is described
  as a disclosed calibration; the numeric standard deviation is deliberately not quoted.
- **(4)** The footnote cites wp736 §5.2.4 pp.108–109 ("above one on impact", with the
  wp1044 update retaining it) and gives the three structural reasons the AU number is
  smaller by construction: no ECB reaction to French conditions plus debt-insensitive long
  rates in FR-BDF vs an independent Taylor rule here; higher AU import leakage; and the
  Stage-R income-netting identity that closes the demand loop balanced-budget. The existing
  AU multiplier figures in that paragraph were left untouched (they are pinned diagnostics,
  not IRF pins, and re-quoting them was out of scope).
- **(7)** Six clauses, one each, factual, no superlatives, and closed with an explicit
  disclaimer that these are structural differences and not evidence of superior fit.

## P1/P2 ground-truth repair (fiscal + household)

Grep of the five flagged phrases found exactly one literal hit — `S10:334` "The financing
block is largely report-only" — but the surrounding block was false in five further places.
All fixed in `sections/S10_fiscal_monetary.tex`, §`sec:debt_rule`:

| What was false | Fix | Line |
|---|---|---|
| Transfer rule shown with a `kappa_debt_fiscal` **stock-gap** leg outside the smoothing | Rule re-stated in FR-BDF eq.~125 **flow** form (`rho_stab_2 * b_G`) plus the disclosed AUSPAC target-form stock leg inside the `rho_stab_1` smoothing; old leg retained in one sentence marked `[superseded]` with the reason it became explosive | 319–346 |
| `b_G` shown with debt service on `w_G_ss` and no instrument revenue | Service moved to the **actual** stock `w_G(-1)` (the `r-g` capability) and the three rate-gap × base-share revenue legs added, with the ABS 5206 base-share provenance and the fraction-class no-bridge note | 348–376 |
| Wealth stock shown as a mechanical AR(1) pull-back to target | Replaced by the **debt identity in deviation form** with the `exp(-(g_y+pi_ss_au)/100)` nominal-growth erosion and a visible `/100`; the pull-back is marked `[superseded]` with the reason (it stabilised the stock off-model, which is the rule's job) | 378–392 |
| France's steady-state vector published as AUSPAC's | Replaced by a statement that the vector and `tau_G_ss` are Australian (ABS 5512, ratios to *quarterly* GDP), values routed to Appendix~D; the France-verbatim vector kept in one `[superseded]` clause; the arithmetic consequence spelled out (a smaller `tau_G_ss` doubles the transfer-elasticity loop gain, which is why the loading is where it is) | 394–408 |
| "the transfer rule reaches no household income" (implicit throughout) | New `\paragraph{The transfer rule now reaches household income.}` with eq.~`tr_H_fiscal_leg`: the elasticity form, the `(1-rho_tr)` level-imposition, the `tau_G_res` resource-netting superposition, and the `tr_H_fisc` Ricardian netting out of the forward permanent-income objects. **The loading is explicitly disclosed as a gate-constrained placeholder pending a principal's ruling**, and described as a lower bound on the channel rather than an estimate of it | 410–450 |
| "The financing block is largely report-only" | Rewritten: report-only *through the 2026-08-07 vintage* `[superseded]`, now carrying live fiscal arithmetic; the sovereign-premium seam paragraph otherwise unchanged | 451–455 |

Table `tables/tab_financing.tex:14-19, 27-33`: the `kappa_debt_fiscal` row (parameter deleted
from the model) removed and replaced by `rho_s2` / `kappa_wG` / `alpha_tr_tauG` rows; the
three France-verbatim `w^j_ss` values and the new rows' values all routed to
`App.~\ref{app:parameters}` rather than re-quoted; table note explains the substitution and
records what the table carried through the 2026-08-07 vintage.

Household side, `sections/S05_households.tex` (P1 changed the consumption block, so the
displayed equations had gone false):

- `:42-43` — two rows added to the variable table (`tr_H_fisc`, `yh_inc_agg`).
- `:72-75` — `eq:c_target` income legs re-displayed in **recomposition** form
  (netted against the share-weighted income aggregate; transfer leg additionally net of the
  fiscal component).
- `:159-172` — new paragraph explaining the recomposition/adding-up discipline (ECB-BASE
  unit-sum elasticities; FR-BDF's implausible free estimates) and the Ricardian netting;
  imposed, not estimated.
- `:218-230` — the "suppressed from display" note extended from two terms to three, adding
  the real wage-bill growth leg with its visible `/100` bridge, its wp1044 pedigree (the
  FR-BDF update replaced its own output-gap proxy for HtM income with exactly this term),
  and its disclosed-calibration/owed-to-estimation status.
- `:320-325` — the transfer process is no longer purely exogenous to policy: it reads the
  debt-stabilising rule, resource-netted; size flagged as the open placeholder.
- `:327` — "The transfer process remains calibrated" → "The transfer process's *own loadings*
  remain calibrated."

## Checker results

| Check | Result |
|---|---|
| `python3 dynare/aux/check_paper_dims.py` | **exit 2 — WARN**: "39 dimension claims consistent, but `model_object.json` is STALE vs `au_pac.mod`". The 39 claims agree; the checker refuses to certify against a stale object. Not a defect introduced here — no dimension claim was added or edited in this pass. |
| `python3 dynare/aux/check_prose_staleness.py --all` | **exit 0, refused to judge**: "model_object.json is STALE (stamped 9a997c5a7ee4, tree 5ecbaa3e4bf5). Cannot judge prose against a stale model." Advisory sweep produced no findings because it could not run. |

Both refusals have the same single cause and the same fix: regenerate the model object
(`matlab -batch "addpath('dynare/paper'); export_model_object"` from the repo root) once the
concurrent model edits have settled, then re-run both. Because this pass added **no**
parameter-value claims, Check G has nothing new to judge in it either way; the residual risk
it would catch is zero by construction.

## Not done, deliberately

- **No IRF numbers touched.** Check F (paper ↔ `CURRENT_IRF_PINS.txt`) remains owed; the
  stale regime-ordering narrative in `S12_conclusion.tex` and the pre-closure trough figures
  in `S01_intro.tex` §"three interchangeable expectation regimes" are known-stale and were
  left for that sync, which must run after the pins settle.
- **No generated files edited** (`appendix/gen/*`), which carry an explicit DO-NOT-EDIT
  banner and are regenerated by `make_appendix_tables.py`.
- **Appendix B was already current** for every P1/P2 equation (B03 `c_hat`/`tr_H`/
  `tr_H_fisc`/`yh_inc_agg`, B09 `tau_G`/`b_G`/`w_G` + twins), so the only appendix edit here
  is the `dy_bar_gap` descriptor.
- **`sections/S10` §`sec:tax`** still describes the four tax instruments as acting at one
  place each in the model. That is now incomplete rather than false — they also reach `b_G` —
  and the new text at `:367-372` says so explicitly rather than rewriting the older passage.

---

# P8 — Check F paper↔pin sync (2026-08-09)

Follow-on pass that discharges the item left open above ("No IRF numbers touched"). Scope:
`documentation/rdp/` only. `dynare/` untouched; no MATLAB, no gate, no `repin_irf`, no commit.

## Verdict

| | before | after |
|---|---|---|
| `check_paper_pins.py` MISMATCH | **36** | **0** — `PAPER-PIN CONSISTENCY: PASS`, exit 0 |
| claims agreeing with pins | 6 | 43 |
| allowlisted (known debt) | 2 | 2 — untouched (`dln_ib`/`eps_i`/VAR, `ph_gap`/`eps_i`/VAR) |

`dynare/pins/CURRENT_IRF_PINS.txt` (2026-08-09 vintage) was treated as authoritative throughout;
the paper was moved to it, never the reverse.

## What moved

Roughly **110 published numerals** across **14 files**. The paper was carrying at least four
distinct pin vintages simultaneously (2026-07-25, 2026-08-04, 2026-08-08 and the pre-closure
07-28 text), so several passages were two re-pins behind rather than one.

Files touched:

`sections/` — S01_intro, S02_overview, S03_expectations, S04_supply, S05_households,
S06_investment, S07_labour, S08_prices, S09_trade, S10_fiscal_monetary, S11_properties,
S12_conclusion · `tables/` — tab_monetary_irf, tab_s11_regime_comparison ·
`appendix/` — F_solution.

Pinned families re-synced end to end:

- **100 bp `eps_i`, VAR** — `yhat_au` −0.450@Q8/Q9 → **−0.493@Q9**; `ln_Q` → **−0.514@Q9**;
  `s_gap` → **+0.990@Q18**; `pi_au`/`piQ`/`pi_c`/`pi_w` → −0.0634/−0.0865/−0.0807/−0.1279;
  `u_gap` +0.4885@Q14; `u_meas_rep` +0.3610@Q12; `i_10y` @Q15 −0.040, @Q40 **+0.012**;
  year-ended CPI −0.147@Q4, rolling −0.213@Q6.
- **Forward regimes** — HYBRID −0.4481@Q8 / −0.4705@Q8 / +0.370@Q21; MCE −0.3758@Q7 /
  −0.3506@Q6 / −0.835@Q3, plus both `u_gap`/`u_meas_rep` columns.
- **10 % `eps_pcom`** — `yhat_au` −0.478@Q19, `ln_Q` +0.828@Q54, `s_gap` −4.183@Q13,
  `ph_gap` +0.973@Q38, `prop_H_real_gap` +0.719@Q50, `wealth_gap` +0.995@Q48,
  `pi_au` +0.131@**Q2**, `piQ` +1.398@Q1, Q1 −0.1975 pp, impact elasticity 0.019751.
- **1 pp `eps_g`**, **1 pp `eps_pQ_nm`**, **100 bp `eps_tp`**, **1 pp `eps_q_us`** — every
  quoted leg, including the S02 headline-IRF table.

## Narrative repairs the numbers forced

Three passages could not be fixed by changing numerals alone, and were rewritten minimally:

1. **Regime ordering** (the item flagged above as stale in `S12_conclusion.tex` and
   `S01_intro.tex`). The pre-closure text — "forward regimes amplify", "spread 0.018 pp",
   "ordering unadjudicated / inverted" — was false in direction, magnitude and status. §11.1 had
   already been rewritten to the post-closure story at the 08-08 vintage; that story was
   propagated to **S01, S02 (×2), S03 (×2), S10, S12, `tab_monetary_irf`,
   `tab_s11_regime_comparison`, `appendix/F_solution`** and re-valued to 08-09:
   MCE (−0.376) < HYBRID (−0.448) < VAR (−0.493), spread **0.117 pp**, mechanism = the
   counter-cyclical term premium pricing the *expected* labour-gap path into the long rate.
2. **Monetary FX sign.** The VAR/HYBRID `s_gap` pins are now positive peaks (+0.990@Q18,
   +0.370@Q21); only full MCE pins an appreciation (−0.835@Q3). Passages asserting "a 100 bp
   tightening appreciates the AUD" (S09 §Signature Dynamics, S11 eq. `monetary_headline`, both
   regime tables) were restated as *the largest pinned response is a late depreciation*, with
   the MCE exception named. The `s_gap` column header in `tab_monetary_irf` changed
   "trough" → "peak" for the same reason.
3. **Commodity and foreign-demand gap humps deleted.** The pin file now reports the `eps_pcom`
   `yhat_au` peak *as* the early dip (no later positive hump), and `eps_q_us` `yhat_au` has
   turned negative (−0.047@Q20). Sentences reading "unambiguously expansionary for the output
   gap" / "before turning positive at +0.416% at Q47" / "mildly expansionary" were re-cast as
   level-expansionary-but-gap-negative, consistent with the theta-zero closure language already
   in S01/S04/S09.

Two derived quantities were re-derived rather than re-read, and are flagged as such:

- **S09 impact arithmetic.** The identity is the paper's own (`beta_s_tot`×10 pp = 0.30 pp less
  the PPP leg = the pinned Q1 value). With the Q1 pin at −0.1975, the PPP leg follows by
  residual as 0.1025. Not independently measured.
- **S11 C18 fan.** `dynare/pins/irf_uncertainty_bands_report.txt` was itself regenerated this
  session (09-Aug 09:19) and was read directly: trough band now [−0.659, −0.437] at **Q9**,
  median −0.501, width 0.222 pp, pin at p56.0; CPI band 0.150 pp/q @Q4; `u_gap` band
  0.141 pp @Q14. The 2026-07-23 draw-scheme comparison in the same paragraph is now
  inconsistent with those widths and was marked `[superseded]` rather than rewritten.

## Deliberately not touched

- **Eigenvalues.** `tab_F_bk_summary` (2.216785 / 1.087599), `tab_s02_regimes`
  (2.057685 / 1.087546) and `tab_s11_regime_comparison` (2.217 / 1.090) disagree with each
  other *and* with the current gate reports (`regime1` 2.216576, `regime2` 1.091634). These are
  gate-report measurements, not IRF pins, and Check F does not judge them. **Owed debt.** The
  one consequence handled here: `S03_expectations.tex` asserted the reports "publish max|eig|
  = 1.089924 and 2.216602, the same values as Table~\ref{tab:bk_summary}" — a claim now false
  in both halves. That clause was replaced with a provenance statement (both reports
  regenerated at the 2026-08-09 re-pin) rather than a new number.
- **Unpinned diagnostics** quoted against their own artefacts: nominal-GDP decomposition
  (already `[unverified]`), fiscal multipliers (`fiscal_multiplier.m`), the S09/S11 term-by-term
  FX attribution percentages, `to_gap`/`wealth_gap`/`ph_gap` under `eps_i`, the S04 supply
  multiplier table (`eps_gprod`, a different shock from the pinned `eps_lambdaN_LR`), and the
  S09 elasticity profile at Q4/Q8/Q13 (a commodity-*gap* elasticity, not recoverable from the
  pins). Q1 of that profile **is** the pinned impact elasticity and was updated (+0.0198).
- **Historical quotes** ("earlier versions reported…", `[superseded]`, `[unverified]`,
  "retracted", "withdrawn") — left verbatim, per the register's history-is-not-a-defect rule.

## Checker results

| Check | Result |
|---|---|
| `python3 dynare/aux/check_paper_pins.py` | **PASS, exit 0** — 0 MISMATCH, 0 ABSENT, 43 agreeing, 2 allowlisted |
| `python3 dynare/aux/check_paper_dims.py` | **PASS, exit 0** — 39 dimension claims consistent (it now certifies: `model_object.json` is fresh again, where the P7 pass got a STALE refusal). No dimension claim was edited. |
| `python3 dynare/aux/check_prose_staleness.py --all` | **exit 0, advisory**: 108 files / 33 507 lines, **163** parameter claims disagreeing with the live model — top offenders `lambda_w` 19× (prose 0.356 vs live 0.4979), `kappa_w` 17× (24.5 vs 351.7), `beta_u` 12× (64.4 vs 0.644), `gamma_w` 11× (0.866 vs 0), `a_c_yh` 6× (0.10 vs 1). None introduced here — this pass added **no parameter-value claims**, only IRF figures, which Check G does not judge. The blocking form (`check_prose_staleness.py`, staged-lines-only) also returns exit 0. |

The paper could not be built for verification: no `pdflatex`/`xelatex`/`lualatex` on this
machine. Math delimiters on every added line were checked by hand instead. A `build.sh` run is
owed before the next paper commit — per the 2026-07-31 lesson, the RDP can silently fail to
build.
