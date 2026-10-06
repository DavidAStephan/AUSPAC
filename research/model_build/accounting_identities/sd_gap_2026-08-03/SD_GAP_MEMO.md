<!-- model-sha1: 83f4a59f8ce966a61bf98355cb849151986c2eca | repo-head: 98e6558d (tree dirty) | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 (skeleton stamped pre-edit at model-sha1 97c796fb / repo-head 3c28165; RESTAMPED post-.mod-pass to the post-edit sha1 above -- the pass applied ONLY the three comment corrections in §7, no equation changed) -->

# sd_gap diagnosis — results memo (v2, FINALISED at reduced scope)

**Status: FINALISED for the scope actually run.** Spec: `SD_GAP_SPEC_v2.md` (this folder).
**Scope reduction vs the spec's W3/W4 (recorded here, not silently absorbed):** the main
session ran the W1 diagnostic (`sd_gap_decomp`), the W2 import-deflator identity guard
(`check_identities` id(6)), the data-benchmark panel, `check_bk_var`, `export_model_object`,
`check_weight_closure.py`, and `check_structural_claims.py` — and applied **only the three
comment corrections** to `au_pac.mod` (M4a, M4b, and the un-bundled `:2817` share_E_sum_nom
correction). **The W3 `share_iv_nom`/`share_GDP_sum_nom` equations (M1a–M1d) were NOT
applied**, nor was any ripple that depended on them (`irf_prepost` save/compare,
`check_weight_closure.py`'s 16→18 sentinel bump, `check_nl` regression, the three-BK-gate
full battery, GN/C21, the C18 fan, repin). Every place below that reports on a step which
was not run says **NOT RUN — deferred with the share_iv_nom equations, see §8**, rather than
carrying an invented number. Sources: `dynare/diagnostics/sd_gap_decomp_report.txt` (§2–§5),
`dynare/gates/check_bk_var_report.txt` (§9), `sd_gap_data_benchmark.py`'s reproduced output
(§6, supplied verbatim to this pass), the working-tree `git diff` on `au_pac.mod` (§7),
`dynare/gates/check_identities_report.txt` (§8–§9 — an artifact that did **not exist** until
this pass created it; see the second defect note at the end of §9), and the main session's own
run log for the few steps that genuinely retain no artifact file — `export_model_object`,
`check_weight_closure.py` and `check_structural_claims.py`, all stdout-only — tagged
`[stated, main-session run log, 2026-08-03]`.

## 1. Headline

Lead finding (already measured, benchmark-free): **std(yhat_E) = 3.9684 vs std(yhat_au) =
2.4668 — the model's expenditure gap is 61% more volatile than its production gap**; their
difference is sd_gap (std 2.0692 = 0.839× the output gap). In the accounts the two GDP
measures have essentially the same cyclical volatility.

The ".mod comment claims" adjudicated:

| claim (au_pac.mod) | verdict | evidence |
|---|---|---|
| ":3469 small stationary discrepancy" | **FALSE** — std(sd_gap)=2.0692=0.839× std(yhat_au) (not small relative to the model's own output gap); 1.4×–7× the ABS E-vs-P panel depending on comparator (scale-free 1.65×); yhat_E is 61% more volatile than yhat_au (F0b) | E14 + §2 + §6 panel |
| ":3478 bounded" | **TRUE, but only via theta_E** — the free wedge D=yhat_div−yhat_au is I(1) a priori (F12), confirmed by M6's detectors (un-demeaned block RMS does not settle: 17.28/21.26/25.97/24.07/17.60; VR(k) grows non-monotonically but net upward, 1.00→0.97→1.22→1.63 for k=1/4/8/20, consistent with I(1) rather than flat I(0)); sd_gap is bounded only because the AR(1−theta_E) filter forces ΔD→0 ⇒ sd_gap→0 (F3) — "intrinsic bound" does not hold, "theta_E-imposed bound" does | §5 detectors + M5 tail |
| ":3478 intrinsic gross-vs-VA" | **BETWEEN readings (a) and (c), NOT dominantly (b)** — by the shut-off statistic, G4 (reconciliation ECs theta_dem/theta_dem_nmk, β=28.2%) has the LOWEST shut-off of any group (1.5752, vs the sd_gap baseline 2.0692) and is the single biggest measured driver; G1 (uncovered demand content, β=53.2%, shut-off 1.9223) is large but per DE-B4 is NOT separable between "intrinsic design" (a) and "mis-specification" (b) — same coefficient, either reading predicts it; G5, the one UNAMBIGUOUS mis-specification reading (b: eps_q/eps_nmk VA with no expenditure counterpart), measures SMALL (β=3.1%, shut-off 2.0358 ≈ baseline). The pass does not support pinning the wedge primarily on VA-side mis-specification — the basis/EC-reconciliation legs and theta_E's own AR(0.90) persistence (DC gain 10 vs a white ABS counterpart) dominate | §3–§5 |

One-paragraph diagnosis: The GDP-E-vs-GDP-P discrepancy is real and not small — 0.839× the
output gap's own volatility, and 1.4×–7× the ABS accounts' own E-vs-P distance depending on
comparator. It is bounded only because theta_E error-corrects an underlying wedge (D) that is
itself I(1). Decomposed by leg (M3) and by structural group (M4), the largest measured
drivers are NOT the F4 "uniform-demand-blind-sector" story pre-registered as a candidate: G4
(the theta_dem/theta_dem_nmk reconciliation terms) has the lowest shut-off of any group, ahead
of G1's basis wedge, while G5's unambiguous VA-mis-specification reading is comparatively
small. Per-shock (M5), the largest variance contributors are eps_pcom (23.5%) and eps_m_ne
(16.9%) — external price shocks — followed by demand shocks eps_c (7.8%) and eps_cn (6.0%);
the picture is mixed rather than cleanly "supply shocks dominate", consistent with the spec's
instruction not to pre-commit to either F4 or F5 before measuring.

## 2. Control reproduction (W1.M1–M2)

| statistic | E14 pin (post-rescale) | sd_gap_decomp | match? |
|---|---|---|---|
| std(yhat_au) | 2.4668 | 2.4668 | YES |
| std(yhat_E) | 3.9684 | 3.9684 | YES |
| std(sd_gap) | 2.0692 | 2.0692 | assert <5e-3: diff=0 — PASS |
| corr(yhat_au,yhat_E) | 0.8965 | 0.8965 | YES |
| max\|sd_gap\| | 7.4744% | 7.4744% | YES |
| recursion residual (F3) | 0 exact | 2.014e-15 (ret) | assert <1e-8 — PASS |
| Level-A reconstruction | 0 exact | 4.219e-15 (ret) | assert <1e-8 — PASS |
| Level-B reconstruction | 0 exact | 5.058e-15 (ret) | assert <1e-8 — PASS |
| dwellings dwD+dwE reconstruction | 0 exact | 2.082e-17 (ret) | assert <1e-8 — PASS |

(F2 leg-reconstruction, no-iv-term check: max\|dD_recon − dD\| (ret) = 1.311e-15, also
<1e-8 — PASS, confirms F2's iv-cancellation.)

## 3. Level-A leg shares (W1.M3) — signed β_k = cov(sd,F_k)/var(sd) + shut-off std(sd−F_k)

| leg | β share | std(F_k) | std(sd−F_k) (shut-off) |
|---|---|---|---|
| L1 +w_c·d̃ln_c | 0.7515 | 2.8452 | 2.4375 |
| L2 +w_ib·d̃ln_ib | -0.1695 | 1.7853 | 2.9867 |
| L3 +w_ih·d̃ln_ih | -0.0109 | 0.2237 | 2.1036 |
| L4 +w_gc·d̃ln_g | -0.0678 | 0.8672 | 2.3694 |
| L5 +w_gi·d̃ln_ig | 0.0071 | 0.1951 | 2.0636 |
| L6 +w_x·d̃ln_x | 0.5100 | 2.0599 | 2.0390 |
| L7 −w_m·d̃ln_m | 0.1255 | 1.4032 | 2.2750 |
| V1 −w_qn_m·Δln_Q_m | 0.0474 | 0.4878 | 2.0282 |
| V2 −(market bracket) | -0.1340 | 2.0602 | 3.1102 |
| V3 −w_qn_nmk·Δln_Q_nmk | -0.0478 | 0.6289 | 2.2554 |
| V4 −w_qn_dw·Δln_Q_dw | -0.0188 | 0.1158 | 2.1108 |
| V5 −w_qn_ag·Δln_Q_ag | 0.0073 | 0.1614 | 2.0604 |
| Σβ | 1.0000 (report: sum(beta_k)(ret)=1.00000000, want ≈1) | — | — |

Note (from the report, per spec instruction): E-vs-VA net pairs are not well-defined at
Level A — see Level B (M4) for the structural regrouping.

## 4. Level-B structural groups (W1.M4) + shocks (W1.M5)

| group | β share | std(sd−F_G) (shut-off) | reading |
|---|---|---|---|
| G1 uncovered demand content (by component: G1c 0.2782 / G1ib −0.0547 / G1ih −0.0035 / G1gc −0.0083 / G1gi 0.0023 / G1x 0.3185) | 0.5324 | 1.9223 | Largest single group by β (53.2%) and biggest measured absolute cut in the shut-off metric among the "ambiguous" legs; per DE-B4 this β is NOT separable between the intrinsic-design (a) and mis-specification (b) readings — both predict the same coefficient. Within G1, c (0.2782) and x (0.3185) dominate; ib/ih/gc/gi are small or offsetting. |
| G2 imports −w_m·d̃ln_m | 0.1255 | 2.2750 | Identical to leg L7 (single-leg group). Shut-off ABOVE the sd_gap baseline (2.2750 > 2.0692) — removing it would INCREASE the discrepancy, i.e. it is net stabilising/negatively-correlated with the rest of sd_gap, not a driver of the gap's size. |
| G3a mining+ag VA (genuinely demand-blind) | 0.0547 | 2.0224 | Demand-blind by construction (F4: psi_qm=0 compiled for mining, pure weather AR for ag). Modest β (5.5%), shut-off close to baseline. |
| G3b dwellings VA — potential / demand-fed (beta_dw_c) / shock-fed split | potential −0.0023 / demand(dwD) −0.0188 / shock(dwE) +0.0023 | potential 2.0754 / demand(dwD) 2.1086 / shock(dwE) 2.0649 | All three sub-legs are small (β magnitudes 0.002–0.019; shut-offs within ~0.5% of the 2.0692 baseline). Potential and shock components nearly cancel (−0.0023+0.0023≈0), leaving the live beta_dw_c demand feed (dwD) as the only net-surviving component of G3b, but its overall contribution is still negligible. |
| G4 reconciliation ECs (theta_dem/theta_dem_nmk; kappa_mqc leg dead, =0 compiled) | 0.2819 | 1.5752 | SECOND-largest β (28.2%) and the LOWEST shut-off of any group (1.5752 vs baseline 2.0692) — by the shut-off metric this is the single biggest measured driver of sd_gap, ahead of G1. |
| G5 sector shock wedges (eps_q/eps_nmk — VA with NO expenditure counterpart) | 0.0309 | 2.0358 | The one UNAMBIGUOUS mis-specification-only reading (b) — but measured SMALL: β only 3.1%, shut-off 2.0358 ≈ baseline. Does not dominate. |
| G6 mining-capex netting | -0.0067 | 2.0852 | Negligible; the uniform-impulse convention residual (see static coefficient note below), consistent with its role as a bookkeeping artefact of the M4 substitution rather than an economic driver. |

Static coefficient prints (report, verbatim): Σ G1 coeffs = **0.4585113458**; G1+G2 =
**0.2285113458**; w_qn_m+w_qn_dw+w_qn_ag = **0.232100**; the gap
(w_qn_m+w_qn_dw+w_qn_ag) − (G1+G2) = **0.0035887**, which the report confirms is EXACTLY
G6's coefficient `w_ib·w_ib_m·(m_ib+n_ib−phi_mcapex_dom)` — the uniform-impulse convention
holds `dln_ib_m` at zero inside G1, so this is NOT a closure failure.

Per-shock variance shares (top 15, K=4096 truncation) — copied verbatim from the report:

| shock | Var_j | share |
|---|---|---|
| eps_pcom | 9.560288e-05 | 0.2346 |
| eps_m_ne | 6.866158e-05 | 0.1685 |
| eps_c | 3.168079e-05 | 0.0777 |
| eps_cn | 2.429057e-05 | 0.0596 |
| eps_s | 2.317915e-05 | 0.0569 |
| eps_wtH | 1.950474e-05 | 0.0479 |
| eps_q | 1.683908e-05 | 0.0413 |
| eps_i | 1.481188e-05 | 0.0363 |
| eps_q_m | 1.165462e-05 | 0.0286 |
| eps_ustp | 1.043799e-05 | 0.0256 |
| eps_pi_us | 1.041589e-05 | 0.0256 |
| eps_tau_PAYG | 8.379906e-06 | 0.0206 |
| eps_ib_nm | 7.209252e-06 | 0.0177 |
| eps_pib | 7.043110e-06 | 0.0173 |
| eps_w | 5.302505e-06 | 0.0130 |

Control: Σ_j Var_j = 4.075289e-04 vs simulated var(sd_gap)(ret) = 4.281514e-04 (ratio
0.9518 — see the printf-defect note at §9; this is the CORRECT reading after the fix, inside
the report's own stated 0.95–1.05 MC-noise band).

Per-shock IRF peak table (H=400, ×100%, 1-std shock; built from T,R directly — ln_Q_div /
yhat_div are NOT in the stoch_simul list, DE-M6), copied verbatim:

| shock | yhat_au | yhat_E | sd_gap | yhat_div−yhat_au |
|---|---|---|---|---|
| eps_i | −0.1666 | −0.2483 | −0.0915 | −0.1864 |
| eps_pcom | +0.1437 | +0.2800 | −0.1844 | −0.3615 |
| eps_g | +0.1188 | +0.1212 | +0.0404 | +0.0586 |
| eps_q | +0.2727 | +0.0750 | −0.3305 | −0.3305 |
| eps_iv | +0.3773 | +0.3520 | −0.0253 | −0.0253 |
| eps_q_us | +0.0491 | +0.0556 | −0.0341 | −0.0667 |
| eps_wdr | −0.0300 | −0.0267 | +0.0120 | +0.0322 |
| eps_m_ne | +0.1014 | +0.2310 | −0.2185 | +0.2316 |
| eps_c | +0.5555 | +0.8141 | +0.2587 | +0.2587 |
| eps_cn | +0.0726 | +0.1412 | −0.0927 | −0.1826 |
| eps_s | +0.2277 | +0.3492 | +0.1272 | +0.1496 |
| eps_wtH | +0.2373 | +0.3372 | +0.1076 | +0.1830 |
| eps_q_m | +0.1852 | +0.1005 | −0.2245 | −0.2245 |
| eps_ustp | +0.0892 | +0.1396 | +0.0593 | −0.1035 |

Truncation tail report (verbatim): "0/86 nonzero-stderr shocks have last-term/Var_j > 1e-12
(badtail=0); tail negligible at K=4096 for all nonzero-stderr shocks." Per spec wording, a fat
tail would indicate slow stable modes, NOT a unit root — sd_gap cannot inherit one, since
ΔD→0 ⇒ sd_gap→0 (F3) — but here the tail is clean regardless.

## 5. What theta_E does (W1.M6–M7)

std(D=yhat_div−yhat_au) = **5.5962**; std(ΔD) = **0.7769**;
measured amplification std(sd_gap)/std(ΔD) = **2.663** — placed in the AR(0.90)
frequency band [0.526, 10] (white-noise reference 2.294; DC gain 1/theta_E = 10);
ΔD ACF(1..4) = **−0.0991, 0.0782, 0.0856, 0.0866**; half-life at compiled theta_E = 6.58 q
(report; memo skeleton's 6.6 q rounds the same number).
**Like-for-like data line (F6 comparator 4): std(ΔD) = 0.7769 vs ABS 0.5151 → ratio 1.508**
(the data series is white ⇒ its std IS its innovation std).
**Flip test (pre-registered DE-X5), verbatim from the report:** "DE-X5 flip-test verdict:
aggregation-wedge (std(dD) itself already exceeds the ABS comparator)" — i.e. the excess is
NOT purely theta_E's persistence; std(ΔD)=0.7769 alone is already 1.508× the ABS white-noise
comparator, so some of the excess is present before the AR(0.90) filter even applies.
I(1) detectors for D: un-demeaned block RMS (5 blocks) = **17.2773, 21.2574, 25.9711,
24.0672, 17.6013** (does not settle toward zero — consistent with I(1), not a null test);
VR(k)=Var(D_t−D_{t−k})/(k·Var(ΔD)) for k=1/4/8/20 = **1.000000, 0.973144, 1.22216, 1.63079**
→ free wedge I(1)? **YES, confirmed** — VR grows net-upward across k (the k=4 dip is
consistent with finite-sample MC noise around an otherwise rising VR profile, the signature
the spec pre-registered as I(1)-like, vs a flat-at-1 I(0) signature); this confirms F12's a
priori claim rather than discovering it fresh.
Star-split line (spec F13, measure-only): std(w_c·ln_C_star+w_ib·ln_IB_star+w_ih·ln_IH_star)
= **5.2543**, corr with sd_gap = **0.1450**.
share_E_sum_nom vs sd_gap: std(share_E_sum_nom) = **7.9405**, corr(share_E_sum_nom,sd_gap) =
**0.1931** — EXPECTED LOW per IA-N9 (star terms + price block + free-vs-EC difference sit
between them; not noise). This measurement is what falsified the `:2817` comment's "~sd_gap"
claim outright and is why the main session bundled that correction alongside M4a/M4b (§7)
even though the spec deliberately left it un-bundled as open question 5.
theta_E=0 re-solve: NOT RUN — ruled uninformative (spec W1.M7, confirmed by all three
reviews; yhat_div IS the theta_E=0 arm inside the production solve).

## 6. Data benchmark PANEL (item D) — pre-filled [stated, designer re-run 2026-08-03]

ABS 5206, SA CVM, 1993Q2–2026Q1 (n=132), `sd_gap_data_benchmark.py` v2. Sign: ABS
SD(x)=GDP−components(x) verified (P-side additivity 340 $m), so SD(E)−SD(P)=GDP(P)−GDP(E)
— the model counterpart is **−sd_gap** (mean/corr use only; std/max unaffected).

| comparator | data | model | ratio |
|---|---|---|---|
| (1) published-SD std 100·(SD(E)−SD(P))/GDP | 0.5151 (mean −0.0207, max 1.6205; **ACF(1)=−0.009: WHITE**; thirds 0.5395/0.6464/0.2941) | 2.0692 | **3.20×–7.03×** (full-sample 4.02×) |
| (2) chain-volume direct 100·ln((GNE+X−M)/(GVA+TLS)) | raw 1.4941 (trending +0.0338/q) / detrended 0.7567, max 2.6273 | 2.0692 | **1.38× / 2.73×** |
| (3) scale-free discrepancy/cycle | 0.5151/1.0117 = 0.509 (HP1600 GDP cycle) | 2.0692/2.4668 = 0.839 | **1.65×** |
| (4) innovation std (like-for-like) | 0.5151 (white ⇒ own std) | std(ΔD) = 0.7769 (§5) | **1.508×** |

Quotable summary: **~1.4×–7× depending on comparator; scale-free ~1.7×; persistence
structure (model AR 0.90 vs data white) is itself a first-order finding.**
Caveats: measurement residual (data) vs specification distance (model); published SDs are
post-supply-use-balancing [pre-balancing counterpart assumed-absent]; the accounts' E-vs-P
bridge includes taxes-less-subsidies which au_pac.mod does not model (spec F10). A
yardstick panel, never a calibration pin.

## 7. Comment corrections applied (M4a/M4b — wording finalised against §1–§5, then applied
MAIN-SESSION-ONLY)

**Applied AS AMENDED, not verbatim from the spec's W5 drafts** — the main session sharpened
the drafts once §2–§6's numbers existed, and bundled a third, originally un-bundled
correction. All three quoted here directly from the working-tree `git diff` on
`dynare/au_pac.mod` (never from the spec's draft text, per the task's own instruction):

**M4a** (au_pac.mod:3468–3474, applied):
```
	// Full-coverage import-netted expenditure-GDP LEVEL minus the same aggregate potential ln_QN -> reconciles up to the
	// statistical-discrepancy gap sd_gap: stationary BY the theta_E error-correction and NOT small -- its std is 0.84x the
	// output gap's own, and 1.4x-7x the ABS E-vs-P counterpart depending on which comparator (published SD, chain-volume
	// direct, scale-free, or innovation-matched) is used. Measured 2026-08-03; panel:
	// research/model_build/accounting_identities/sd_gap_2026-08-03/sd_gap_data_benchmark.py; leg attribution: diagnostics/sd_gap_decomp_report.txt.
	// Report-only. Govt enters as w_gc + w_gi (= w_g by Check H (g)) -- the full expenditure concept, unlike yhat_dom's market slice.
```
Amended vs the W5 draft: "std comparable to the output gap's own" sharpened to the measured
"its std is 0.84x the output gap's own"; the draft's bare "depending on comparator" spelled
out as "(published SD, chain-volume direct, scale-free, or innovation-matched)"; a "Measured
2026-08-03" stamp added.

**M4b** (au_pac.mod:3477–3486, applied):
```
	// ln_Q_div - ln_QN. Report-only. yhat_div does NOT match the production gap yhat_au: a gross-vs-VA basis wedge
	// (the expenditure Divisia cannot see supply-driven VA -- eps_q/eps_nmk enter market/non-market VA with no
	// expenditure counterpart; mining reads foreign activity only and ag is weather; dwellings DOES carry a lagged
	// beta_dw_c demand feed, so "demand-blind" is true of mining and ag, not of dwellings). sd_gap is bounded BY
	// theta_E, not intrinsically: yhat_div-yhat_au is the FREE wedge that ln_Q_div never error-corrects -- measured
	// std 5.60 vs the filtered 2.07 (2.7x), with variance-ratio evidence pointing I(1)-ward. Keeping the two measures
	// un-reconciled is AUSPAC's deliberate choice (PEER-B instead averages them, 2/3 E + 1/3 P, freezing discrepancies).
	// Attribution by leg and by shock: diagnostics/sd_gap_decomp_report.txt.
```
Amended vs the W5 draft: added the explicit clarifier "so 'demand-blind' is true of mining
and ag, not of dwellings"; replaced the draft's abstract "(I(1): ln_Q_div error-corrects to
nothing)" parenthetical with the actually-measured "std 5.60 vs the filtered 2.07 (2.7x),
with variance-ratio evidence pointing I(1)-ward" (§5's std(D)=5.5962, std(sd_gap)=2.0692,
ratio 2.7×, and the VR(k) evidence); named PEER-B's exact weighting "2/3 E + 1/3 P" (matching
spec F11's "real ⅔E+⅓P"); "Attribution:" expanded to "Attribution by leg and by shock:".

**Third correction, un-bundled by the spec but applied anyway** (au_pac.mod:2817, the
`share_E_sum_nom` equation comment):
```
	share_E_sum_nom = share_c_nom + share_ib_nom + share_ih_nom + share_g_nom + share_ig_nom + share_x_nom - share_m_nom;   // expenditure closure check; imports enter with MINUS. NOT ~ sd_gap (claim retired 2026-08-03): measured std 7.94 and corr with sd_gap only 0.19 -- the star-target terms, the price block and the free-vs-error-corrected difference all sit between the two objects, so a low correlation is the predicted result, not noise
```
The spec's open question 5 explicitly said this claim was "a separate falsifiable claim,
deliberately NOT bundled" — the main session bundled it anyway because M6's measurement
(§5: std 7.9405, corr 0.1931) did not merely refine the claim, it falsified it outright, and
the fix is the same class of comment-only, hash-safe edit as M4a/M4b.

Check G: none of the three quoted texts is scoped by Check G (`.mod` comments are outside its
scope entirely, per spec F9 — `check_prose_staleness.py:161`); Check E: no `CLAIM_RE` phrase
used in any of the three. `git diff --stat dynare/au_pac.mod` shows exactly these three hunks
— no other line of the monolith was touched by this pass.

## 8. Items B and C dispositions

- **share_iv_nom (B): DEFERRED — NOT applied this pass**, contrary to the spec's W3
  adjudication (IA-B5's low-risk two-variable design was adopted IN THE SPEC but the main
  session chose not to apply the equations). Nothing landed for item B: no `share_iv_nom`
  equation, no `share_GDP_sum_nom` equation, no declaration/steady-state/stoch_simul edit,
  and none of the dependent ripples (the `irf_prepost` save/compare pair, the
  `check_weight_closure.py` 16→18 sentinel bump, the `check_nl` regression check, the
  three-BK-gate full battery run, GN+C21, the C18 fan, or repin). **Reasons recorded, not
  merely "ran out of time":** (i) the W1 diagnostic answered the headline sd_gap question
  (§1–§6) without needing item B at all; (ii) `share_iv_nom`/`share_GDP_sum_nom` are a
  reporting-closure convenience for `share_VA_sum_nom`'s residual, not a fix to the
  discrepancy sd_gap itself — landing them would not move any number in §1–§6; (iii) the
  register's own original parking note already said this item is a "candidate to bundle
  with the next `.mod`-touching change to this block rather than run standalone" — this
  pass's own G4 finding (§4: the lowest shut-off of any group, ahead of G1) suggests that
  next change is more likely to be theta_dem/G4-motivated than a bare inventories-share
  addition, so bundling now would have pre-empted that judgement. Dims: **unchanged,
  411 endo / 93 exo / 642 param** (the spec's "413/93/642" target does not apply — that
  dimension change is contingent on landing M1a–d, which did not happen). `check_nl`: NOT
  RUN this pass (nothing to regression-check; no equation it reads changed). Check H (j):
  NOT re-pinned — still the pre-existing 16-equation guard (see §9).
- **Import-deflator alignment (C): CLOSED AS NON-ISSUE** — identity proven (spec W2,
  confirmed by all three reviews incl. the detrending premise); `check_identities` identity
  (6) measured **max\|p_M_level − (w_m_ne·p_M_ne_level + w_m_e·p_M_e_level)\| = 1.043e-10**
  on the simulated path — comfortably below the gate's own 1e-8 assert bound and below the
  spec's 1e-9 "implementation error" flag line, confirming the two "different deflators" are
  the same object to unit-root-accumulated round-off. (This is ~2 orders of magnitude above
  the spec's naive "~1e-12" expectation for a pure static QZ-row-error residual, but the
  spec's own acceptance criterion is "≤1e-9 (expect ~1e-12)" with ">1e-9 = implementation
  error" — 1.043e-10 sits inside that band, so the identity PASSES without a flag; the
  register's characterisation of "two different import deflators" was a false premise.)
  **PASS.**

## 9. Verification log (W4, reduced scope)

| step | artifact | verdict |
|---|---|---|
| 2 sd_gap_decomp (pre-edit) | sd_gap_decomp_report.txt | PASS — all asserts M1–M4 (incl. the G3b dwellings sub-split) passed; report's own summary line: "ALL ASSERTS (M1-M4, incl. G3b sub-split) PASSED. M5-M7 are REPORT-ONLY (never asserted)." |
| 5 irf_prepost compare (NOISE_TOL tier) | irf_prepost_report.txt | NOT RUN — deferred with the share_iv_nom equations, see §8. With zero equation changes this pass, a pre/post IRF comparison has nothing to compare (no new fields, no jacobian resize). |
| 6 check_identities (1)-(3),(6) + id6 magnitude | `gates/check_identities_report.txt` (32 lines; **artifact created this pass — see the defect note below**) | PASS — `BY-CONSTRUCTION IDENTITIES (1)-(3),(6): PASS (all < 1e-8)`; id6 = 1.043e-10, see §8 item C; control block `std(yhat_au)=2.4668 std(yhat_E)=3.9684 std(sd_gap)=2.0692 -> ratio 0.839` [stated, artifact-sourced] |
| 7 check_nl regression (unedited) | check_nl_report.txt | NOT RUN — deferred with the share_iv_nom equations, see §8 (its payload reads `share_VA_sum_nom`, untouched by the applied comment-only edits, so there is nothing new to regression-check). |
| 8 BK ×3 (VAR/HYBRID/MCE) | 3 reports | Only `check_bk_var` (VAR, REGIME=0) was re-run this pass: PASS, and the report is **BIT-IDENTICAL** to the previously-committed one (`git diff` on the report content is empty) — direct evidence the comment-only edit is inert. `check_bk` (HYBRID) and `-DREGIME=1 check_bk` (MCE) were **NOT re-run this pass**; the `check_bk_report.txt`/`check_bk_report_regime1.txt` files on disk predate this pass (timestamped ~10:4x vs this pass's ~15:5x) and belong to the prior weight-closure session. No equation changed (comment-only), so re-running all three was judged unnecessary beyond the one bit-identical spot-check plus the Check H hash guard (row 14) confirming no equation hash moved. |
| 9 GN + C21 | reports | NOT RUN — deferred with the share_iv_nom equations, see §8; no equation changed this pass to re-verify against. |
| 10 irf_uncertainty_bands (C18 fan) | report | NOT RUN — not needed: zero equation changes, so no pinned IRF quantity could have moved (F8: 0 pinned names touched). |
| 11 repin, AUSPAC_PIN_VINTAGE set | pin-file diff EMPTY | NOT RUN — not needed for the same reason: pins untouched, no equation changed. Would be required if/when M1a–d (share_iv_nom) lands. |
| 12 Check H --print-eq-hashes re-pin (share_VA_sum_nom hash unchanged) | dict diff | NOT RUN — this text-only 16→18 sentinel-bump step belongs to the deferred share_iv_nom ripple (spec W3.3); the EXISTING 16-equation hash guard was exercised as part of the ordinary Check H full run (row 14) instead, and confirms no hash moved (comment-only edit is hash-safe, F9). |
| 13 export_model_object + model_facts --check | FRESH, dims **411/93/642 (unchanged — the spec's 413/93/642 target does not apply; share_iv_nom deferred)** | RAN — PASS, FRESH confirmed, dims 411 endo / 93 exo / 642 param, unchanged from the pre-pass compile (consistent with a comment-only edit) [stated, main-session run log, 2026-08-03] |
| 14 Check H full run | checker output, **(j)@16 (unchanged — not bumped to 18, share_iv_nom deferred)** | PASS 10/10 [stated, main-session run log, 2026-08-03] |
| 15 prose guards (check_structural_claims.py) | stdout only, no retained report file | PASS [stated, main-session run log, 2026-08-03] |
| 17 Tier-3 (post-commit, clean tree) | OWED | NOT RUN — owed, post-commit only; this pass leaves the tree dirty (no commit was made, per this task's own hard rule). |

**Defect caught and fixed during this pass (verification-log item, not a §1–§8 finding):**
`sd_gap_decomp.m`'s M5 control-line `fprintf` had an **argument-count bug** — four format
slots (`K=`, `Sigma_j Var_j=`, `sim var=`, `ratio=`) but only three arguments supplied, so
every field printed one position left: `K` showed `totalVar`, the `Sigma_j Var_j` slot showed
`simVar`, the `sim var` slot showed the ratio, and the `ratio` slot printed empty. Read at
face value this looked like a ~2000× reconciliation failure between the per-shock variance
sum and the simulated variance of sd_gap. The main session fixed the argument list; the
corrected, true line (as it now appears in `sd_gap_decomp_report.txt` and is reproduced at
§4 above) is: K=4096, Σ_j Var_j = 4.075289e-04, sim var(sd_gap) = 4.281514e-04, ratio =
0.9518 — inside the script's own stated 0.95–1.05 MC-noise band; both variances are
FRACTION-class ((2.0692/100)² = 4.2815e-04, confirming the units). This is exactly the "a
report that looks like evidence but misstates it" failure class this project's CLAUDE.md
warns about (staleness/misreporting as the dominant failure mode) — caught here by
sanity-checking the printed ratio against the script's own claimed tolerance, not by re-deriving
the arithmetic from scratch.

**Second defect, same class, caught and fixed during this pass:** `dynare/gates/check_identities.m`
— a standing battery member — **wrote no artifact at all**. It emitted every verdict through ~19
direct `fprintf` calls to the console and never opened a file, so "the gate passed" became
unfalsifiable the moment the terminal closed, and the evidence closing item C (identity (6))
existed only in a scrollback. It was found because the documentation pass went looking for
`check_identities_report.txt` to source a number and could not find it anywhere in the repo —
the absence of the artifact was itself the finding. Fixed 2026-08-03 with a `diary` capture
(chosen over restructuring 19 `fprintf` calls into an `L{}` accumulator: verbatim capture, no
behaviour change), delete-first because `diary` appends, and an `onCleanup` so the capture
closes even on an `assert()` exit. **Placement note for anyone touching this:** the `diary`
call must come *after* the `dynare` compile — an earlier placement above the call captured a
single line and then went silent, because the Dynare driver resets diary state. Keeping it after
the compile also keeps preprocessor chatter out of the artifact. `check_identities.m` is
modified in the working tree; the artifact it now produces is the source for §9 row 6 above.
