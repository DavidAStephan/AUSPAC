# Interrogating the identity table — findings

Session 2026-08-04 (evening). **Measurement only. The model is unchanged; the tree carries no
`.mod` edit.** Everything below is reproducible from
`research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/probe_table_interrogation.m` →
`table_interrogation.txt`, one compile, at

    au_pac.mod sha1 = 0e53efd54d31c14cae9722a2fb689259c1fca670
    419 endo / 93 exo / 693 param   REGIME=0   (= commit 47d18d34)

## 0. The table reproduces, and one artefact did not

`probe_identity_table.m` re-run at the live model reproduces `identity_table.txt`
**byte-for-byte** — same sha1 in the header, same 86 rows, MEAN 13.4% / 0.00665 pp, MEDIAN
8.9% / 0.00238 pp, SUM 0.57210 pp. The table is good. [stated]

`dynare/diagnostics/sd_gap_irf_decomp_report.txt` was **not**. It sat on disk stamped
`sha1=56128dfe…`, which is not `au_pac.mod` at any of the last three commits — an
uncommitted mid-Stage-N working state — and still reported `eps_y_ag` at the pre-Stage-N
84.1% / 56.6%. It is `.gitignore`d (`*.txt`), so this is a working artefact that drifted, not
committed evidence; but the handoff's gate battery lists it as passing at `47d18d34` and it had
not been re-run there. **Regenerated; it now stamps `0e53efd5…` and reads `eps_y_ag` 93.6% /
53.0%.** Its WORST% column agrees with my independent transcription of the G-algebra to every
printed digit, which is the cross-check I wanted on both. [stated]

## 1. The measurement instrument this session adds

The existing decomposition splits the raw per-period wedge `dW` by **mechanism**
(G1 uncovered content, G2 imports, G3a/G3b unrouted VA, G4/G5/G6 reconciliation). That grouping
cannot answer "what is the floor", because G1 mixes the content that *could* be routed with the
content that *cannot*.

So `dW` is re-split by **content class** instead. Every G1 term is
`(weight) × (1 − m − n) × driver`, and the ABS bridge partitions that `(1 − m − n)` exactly:

| leg | U = 1−m−n | mining | dwellings | agric | leak (imp+tax) | basis |
|---|---|---|---|---|---|---|
| c non-rent | 0.2876 | 0.0123 | **0.0000** | 0.0235 | 0.2816 | −0.0298 |
| c rent | 0.8543 | 0.0029 | **0.8115** | 0.0006 | 0.0402 | −0.0010 |
| ib | 0.3532 | 0.0248 | 0.0000 | 0.0121 | 0.3234 | −0.0071 |
| ih | 0.2154 | 0.0200 | 0.0000 | 0.0087 | 0.1936 | −0.0068 |
| gc | 0.1120 | 0.0062 | 0.0005 | 0.0040 | 0.1026 | −0.0013 |
| gi | 0.2942 | 0.0209 | 0.0000 | 0.0070 | 0.2732 | −0.0069 |
| x other | 0.2799 | 0.0597 | 0.0208 | 0.0324 | 0.1854 | −0.0185 |
| x resource | 0.8170 | **0.7351** | 0.0000 | 0.0012 | 0.0829 | −0.0022 |
| x agric | 0.6603 | 0.0096 | 0.0000 | 0.4893 | 0.1643 | −0.0028 |

`basis` is **defined** as the residual `U_model − (mn+dw+ag+leak)`, so the partition is an
identity; it is then checked against `(m_csv−m_model)+(n_csv−n_model)`, i.e. against the
`s_m = 1.004045` / `s_n = 1.270867` closure rescale, and every row agrees to ≤ 3.6e-6. Four
buckets follow, and they sum to `dW` exactly (asserted at 1e-12 for all 76 shocks):

- **UNROUTED-VA** = mining+dwellings+agric content of uncovered demand **+ G3a + G3b**
  → the wedge that survives a *perfect* import block. **This is the floor.**
- **LEAK** = import+product-tax content **+ G2 + G2b** → the avoidable part.
- **BASIS** = the closure rescale, normally invisible.
- **RECON** = G4+G5+G6 (0.0% everywhere, as Phase 4 established).

## 2. Q4 — the ten no-output shocks are genuinely closed

| | max\|yhat_au\| | max\|sd_gap\| | max\|D\| | max\|R(:,j)\| | endo moved |
|---|---|---|---|---|---|
| 9 of 10 | **0.0** | **0.0** | **0.0** | 1.0 | 1–6 |
| `eps_v` | 6.1e-21 | 5.2e-22 | 2.6e-21 | 1.0 | 4 |

Nine are **bitwise zero**, not small. Every one has `max|R(:,j)| = 1` and moves 1–6
endogenous variables, so none is a dead shock — they reach vacancies / property tax / export
prices / hours / the lending rule / macroprudential / the drift and stop there. `eps_v` is
6e-21, i.e. floating-point dust on a path that does reach output-relevant variables with a
coefficient at the rounding level. **The "trivially closed" reading is correct and is not a
division-by-zero artefact.** [stated]

## 3. Q5 — `eps_iv` is not an inventory-accounting failure

| ×100 (pp) | h=0 | h=1 | h=2 | h=4 |
|---|---|---|---|---|
| `iv_gap` | **0.43200** | −0.03675 | −0.11146 | −0.06183 |
| `yhat_au` | 0.37181 | −0.05336 | −0.09819 | −0.03362 |
| `sd_gap` | **−0.00517** | −0.00102 | 0.00225 | 0.00369 |
| `dln_c` | −0.14631 | 0.12244 | 0.08234 | 0.00182 |
| `dln_m` | −0.07689 | 0.04764 | 0.04856 | 0.00630 |
| G1 | −0.02285 | 0.01634 | 0.01318 | 0.00114 |
| G2+G2b | +0.01768 | −0.01283 | −0.00998 | −0.00068 |

`iv_gap` moves **83.6×** the wedge and appears in **no** G row — it enters `ln_Q`, `ln_Q_div`
and `ln_Q_E` identically and cancels exactly, as §5a ruled. The wedge is **entirely induced**:
the stock build raises measured GDP, consumption and imports respond within the period
(−0.146 pp and −0.077 pp at impact), and *those* movements carry the ordinary
content-vs-import residual. `eps_iv` and `eps_nmk` have **identical demand composition**
(spread 0.0000) and identical metrics (1.4% / FLOOR 0.7%) for exactly this reason: both are
pure `ln_Q`-level bumps whose only demand consequence is the induced one. **Nothing is owed
here.** [stated]

## 4. Q1 — the clusters: half real, and the mechanism is not the one proposed

**First, the collinearity story is dead.** Over the whole-model shape basis (each variable's
path normalised before stacking, so the cosine is not hijacked by whichever series carries the
biggest numbers) the **maximum off-diagonal |cos| is 0.9946 and there are zero exactly-collinear
pairs**. No two shocks are the same shock rescaled. Only four pairs share an identical
`yhat_au` *shape*: `eps_lh`/`eps_dep`, `eps_dep_inc`/`eps_DSR`, `eps_lfpstar`/`eps_ustar`,
`eps_s`/`eps_i_us`. [stated]

**What actually sets the number.** `sd_gap` and `yhat_au` are both linear functionals of the
same demand vector, so `WORST% = max|sd_gap| / max|yhat_au|` is a function of the shock's
**demand composition** and of nothing else — not its size, not its origin, and (when both
maxima fall at the same horizon) not its persistence. Two shocks reaching output through the
same mix share the number without their IRFs being proportional at all.

Tested directly: group the shocks by `WORST%` rounded to one decimal, then measure the maximum
spread of their sign-normalised composition vectors at the wedge peak.

| WORST% | shocks | composition spread | verdict |
|---|---|---|---|
| 9.2 | `eps_c` `eps_lh` `eps_dep` `eps_dep_inc` `eps_DSR` | **0.0000** | **one number** |
| 7.7 | `eps_s` `eps_i_us` | 0.0000 | one number |
| 3.0 | `eps_lfpstar` `eps_ustar` | 0.0000 | one number |
| 1.4 | `eps_iv` `eps_nmk` | 0.0000 | one number |
| 8.8 | `eps_stamp` `eps_to` `eps_fw` | 0.0383 | one number |
| 12.3 | `eps_pcom` `eps_cn` | 0.0618 | one number |
| 6.3 | `eps_10y` `eps_pc` | 0.1140 | close |
| 8.9 | `eps_tau_PAYG` `eps_d2y` `eps_e_perm` | 0.2168 | 2 of 3 |
| 9.4 | `eps_lambdaN_LR` `eps_ustp` `eps_tau_GST` | **1.1085** | **coincidence** |
| 2.6 | `eps_g` `eps_y_nmk` | **0.8579** | **coincidence** |

**The ~19–22% "investment/financial" cluster is real and is one mix.** `eps_tau_CIT`,
`eps_COE`, `eps_lev`, `eps_LB_firms`, `eps_BBB`, `eps_pibar_au` all sit at
c 0.29–0.41 / ib 0.30–0.39 / gc −0.08…−0.13 / −m −0.16…−0.17 — a spread of ~0.06 across six
shocks. It is not "investment"; it is **≈40% consumption + ≈35% business investment**. [stated]

**The ~8–10% "twenty shocks" cluster is over-merged.** Only the five pure-consumption-channel
shocks are genuinely one number. The rest are consumption-*dominant* with materially different
government-consumption and export legs — `eps_ibar` (c 0.65, gc −0.14), `eps_i` (c 0.55,
x −0.28), `eps_lfp` (c 0.58) — and two of the twenty land on 9.4% by coincidence, from mixes
1.1 apart. **The middle of the table does not collapse to two constants.** It collapses to
*composition*, which is a continuum with two dense regions.

⚠ The handoff's refuted mechanism ("investment should sit *below* consumption from per-dollar
uncovered content, ib 0.3532 vs c 0.4109") fails for a simpler reason than shock persistence:
`0.4109 = 1 − m_c − n_c` is the **average** consumption dollar. The model routes consumption at
the **non-rent** dollar, U = **0.2876**, which is *below* ib's 0.3532. So the per-dollar numbers
predict the observed *ordering* after all — the wrong coefficient was being quoted, and no
appeal to shock persistence is needed to rescue it. They do **not** predict the *magnitude*
(0.3532/0.2876 = 1.23 against an observed 21/9.2 = 2.3), and they should not be expected to: the
~19–22% group is a 40/35 consumption/investment mix, not a pure `ib` mix, and its wedge peaks
7–13 quarters out where the import absorber has had time to move. Ordering explained;
magnitude still owed. [inferred]

## 5. Q2 — the floor

**A model with a perfect import block and no closure-rescale residual, everything else
unchanged, posts a census of MEAN 8.7% / MEDIAN 7.0%, against the live 13.4% / 8.9%. That is
65% of the current headline.** [stated]

Per-shock, at each shock's own wedge peak, the four buckets are an exact signed partition of
`sd_gap`. Mean ratios to |sd_gap|: **LEAK 1.04, UNROUTED-VA 0.69, BASIS 0.24**, RECON 0.00.
The unrouted-VA bucket carries the same sign as `sd_gap` for 56 of 76 shocks.

⚠ **FLOOR% is not a lower bound on the achievable headline, and must not be quoted as one.**
The buckets offset: `FLOOR% ≥ WORST%` for **26 of 76** shocks, so a model with a *worse* import
block can post a *lower* `WORST%`. FLOOR% is the size of the wedge that no import-side work can
touch. This is the same pathology Phase 4's FREE% was built for, one level down.

**No, the ~9% cluster is not the floor.** The five pure-consumption shocks read WORST 9.2 against
FLOOR **5.1** — roughly half of that cluster is the import/tax bucket, i.e. addressable without
routing any VA.

**And a term nobody has been looking at.** `BASIS` — the `s_m`/`s_n` closure rescale — is worth
0.24 of the average wedge and **46% of `eps_c`'s** (−0.0261 pp against a +0.0568 pp wedge, i.e.
the rescale *shrinks* the eps_c wedge from ~0.083 to 0.057). It is a deliberate
nominal-vs-chain-volume basis reconciliation and cannot simply be set to zero — dropping it
breaks `Σ w_j m_j = w_qn_nm`. But it belongs in the record: **a quarter of the average census
number is a normalisation choice rather than a missing channel**, which is the same class of
caveat as `theta_E` and had not been measured.

## 6. Q3 — the two "big holes" are one hole, and it is a different one

### Dwellings-via-consumption is **not** a hole (0.0971 is the wrong object)

`0.0971 = w_c × dw_c` is the **average** dwellings content of a consumption dollar. The model
does not route consumption at the average: the D-3 rent/non-rent split puts

    dw_cnr = 0.000000     dw_crent = 0.8115

— a **non-rent consumption dollar has zero dwellings content**, and the entire 0.1766 sits on
the rent dollar, whose driver in both accumulators is `dln_k_dw_use`, the dwelling *stock*.
Measured on `eps_c`: `max|dln_k_dw_use| / max|dln_c| = 0.019`, the G1 dwellings row peaks at
0.0029 pp against a G3b dwellings-VA response of 0.0027 pp, and **the net dwellings bucket peaks
at 0.00044 pp = 0.1% of `max|yhat_au|`**. Census-wide the dwellings bucket averages **1.3%** —
the smallest of the three blocks by a factor of four. [stated]

The mirror test confirms the architecture rather than the hole: `eps_q_dw`, a pure dwellings-VA
shock, reads WORST 4.0% / FLOOR 3.9% — dwellings VA moving with no expenditure counterpart is a
real wedge, but a small and *supply-side* one. **The dwellings direction that is open is
production→expenditure, not expenditure→production, and it is worth ~1.3% of the census.**

### Mining-via-exports is real but **6.8× smaller than quoted**

Measured on `eps_x`, a pure export-demand shock: `max|dln_x| = 0.0100`, and
**`dln_x_res_use ≡ 0` — identically zero.** Stage G made resource exports supply-determined, so
an export-*demand* shock moves only the `xoth` leg. `ln_Q_m` moves 2.7e-17.

The marginal export dollar is therefore not the average export dollar:

    marginal (the leg that moves):  w_x × mn_xoth = 0.25 × 0.0597 = 0.0149
    average  (the handoff's 0.1015): w_x × mn_x   = 0.25 × 0.4060 = 0.1015

`mn_x = 0.4060` is dominated by `mn_xres = 0.7351`, on a leg whose demand never moves by
construction. **Routing mining-via-exports at the average content would force 6.8× the mining
response the demand side can justify** — the same error, in the same direction, as sizing the
farm export leg to close the identity alone (SPEC §5d).

⚠ **And it is architecturally blocked, not merely unbuilt.** `q_m_gap` (`au_pac.mod:3306`) has
no export-demand and no domestic-demand term at all; Stage G's whole point is that causality
runs mining→exports. Routing export demand *into* mining VA reverses that. Any Stage-O here has
to be the `xoth` leg's 0.0597 only, and has to say why it does not contradict Stage G.

### The block that actually bites on consumption is **agriculture**

At `eps_c`'s wedge peak the unrouted-VA bucket (+0.0317 pp of a +0.0568 pp wedge) decomposes:

    agriculture  +0.0206 pp   (65%)
    mining       +0.0109 pp   (34%)
    dwellings    +0.0002 pp   ( 0.6%)

because `ag_cnr = 0.0235` per non-rent consumption dollar against `mn_cnr = 0.0123` and
`dw_cnr = 0`. `w_c × ag_cnr = 0.0129` of GDP is unrouted, and it is unrouted *completely*:
`yhat_ag_gap` (`au_pac.mod:3644`) is a pure AR(1) in `eps_ag`, acyclical by construction, with no
demand term of any kind. Census-wide the agriculture bucket averages 3.4% against mining 5.3%
and dwellings 1.3%. [stated]

**This is the same missing channel SPEC §5d named for `eps_y_ag` — farm→domestic
absorption, 43.7% of agriculture VA — arriving from the opposite direction.** §5d found it by
asking where farm VA goes; this finds it by asking what a consumption dollar contains. The two
measurements are independent and agree that domestic food absorption is the open item.

## 7. The outliers (handoff §(d)), now attributed

| shock | WORST% | FLOOR% | LEAK% | dominant term at the peak | verdict |
|---|---|---|---|---|---|
| `eps_y_ag` | 93.6 | **82.2** | 18.4 | `AGRva −0.0043` | floor-dominated: farm potential VA, no expenditure leg |
| `eps_wnmk` | 83.0 | 19.2 | **96.0** | LEAK −0.0014 | import block |
| `eps_pg` | 72.7 | 16.9 | **83.2** | LEAK −0.0062 | import block |
| `eps_pdw` | 46.1 | 6.3 | **43.6** | LEAK −0.0034 | import block |
| `eps_w` | 43.4 | 16.5 | **57.0** | LEAK +0.0343 | import block |
| `eps_pQ_nm` | 32.8 | 15.2 | **44.6** | LEAK −0.0364 | import block |

**Stage L is aimed at the right thing.** All five price/wage outliers are leak-dominated by a
factor of 2.5–5 over their floor, so a fix inside the import block can in principle take them
most of the way — which the `G1-LED`/`G2-LED` mechanism labels did not establish (they disagree
among themselves on this set: `eps_wnmk`/`eps_pg`/`eps_pdw` are labelled G1-LED and
`eps_w`/`eps_pQ_nm` G2-LED, yet the content split puts all five in the same bucket).

`eps_y_ag` is the only outlier that Stage L cannot touch.

## 8. A reporting defect in the census, found on the way

`sd_gap_irf_decomp.m:518` hardcodes the label **`'content G1-LED (exports)'`** onto every
G1-dominant shock. The refreshed census applies it to **64 of 76 shocks**, including `eps_c`,
`eps_DSR`, `eps_dep` and `eps_iv` — whose export leg does not move at all (composition x = 0.00).
The code's justification is a *per-dollar* fact ("uncovered content per export dollar is 0.625,
worst of any component"), promoted to a *per-shock* claim. It is the falsifiable-comment class,
and the worklist grouping it produces is misleading: it puts the five pure-consumption shocks in
an "exports" bucket. The composition vector this session computes is the obvious replacement —
label from the leg that actually moves. **Not fixed; flagged.**

## 9. What this changes about the worklist

1. **Agriculture→domestic absorption is the single largest structural item**, and it is one
   channel serving two shocks: `eps_y_ag` (93.6%, floor-dominated, the farm-potential side) and
   the agriculture content of consumption (65% of the unrouted-VA bucket on every
   consumption-led shock). SPEC §5d already scoped the `eps_y_ag` half and ruled the timing
   objection inapplicable to a permanent shock. This session says the same channel is also the
   larger half of the consumption cluster's floor.
2. **Dwellings-via-consumption should come off the worklist.** It is 0.1% of `eps_c` and 1.3% of
   the census; the D-3 split already handles it correctly. Only the production→expenditure
   direction (`eps_q_dw`, 4.0%) remains, and it is small.
3. **Mining-via-exports should be re-scoped from 0.1015 to 0.0149** and must be reconciled with
   Stage G before anything is built.
4. **Stage L keeps its priority on the accounting**, now with an attribution rather than an
   inference: 2.5–5× leak-over-floor on all five price/wage outliers.
5. **The floor is 8.7% mean / 7.0% median**, so ~35% of the current census is import-block and
   basis work and ~65% requires routing the 0.2321 of unrouted GVA. Neither part is small, and
   the offsetting between them (26 of 76 shocks) means neither can be judged by the headline
   alone.

## 10. Reproduction

    matlab -sd dynare -batch "addpath('../research/model_build/accounting_identities/gdp_identity_closure_2026-08-04'); probe_table_interrogation"
    matlab -sd dynare -batch "probe_identity_table"      # the table itself
    matlab -sd dynare -batch "sd_gap_irf_decomp"         # the census (refreshed this session)

`probe_table_interrogation.m` carries three hard asserts that make a transcription error
impossible to hide: the filtered G groups must reproduce `sd_gap` (< 1e-8, all 76 shocks), the
content re-split must reproduce G1 (< 1e-10), and the four buckets must reproduce `dW` (< 1e-12).
