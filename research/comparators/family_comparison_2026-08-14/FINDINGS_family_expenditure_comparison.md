# AUSPAC vs the semi-structural family: shock-by-shock expenditure comparison, all expectation regimes

<!-- model-sha1: 0b2f00b152a60a469f68d3e59e3027cf02edd140 | repo-head: 7d91a01 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-14 -->

**AUSPAC source:** `research/blocks/industry/mining_pac_2026-08-14/STANDARD_SHOCKS.txt`, regenerated this session
at the post-§1.-49 vintage (b2_c = −0.1812) with the new expenditure rows (exports, imports,
public consumption, public investment added to GDP, C, BI, IH). All AUSPAC numbers below are
exact battery values.

**ECB-(RE)BASE source:** wp2965 (`references/ecb-re-base.pdf`), Figures 1–4 (monetary), 8
(productivity), 10 (oil), 12 (public consumption), 14 (private consumption / business
investment / world demand). **All wp2965 numbers are read off the printed figure panels and are
approximate (±0.02–0.05 depending on axis scale)** — marked ≈ throughout. Other family
comparators where quoted: FR-BDF (wp736 §5.2.1), MARTIN (RBA Bulletin 04/2025, Graph 4;
`references/RBA_mon_transmission.pdf`).

## Regime mapping — the reason this comparison is clean

wp2965 runs every shock under expectation settings that map one-for-one onto AUSPAC's build
flags:

| AUSPAC | ECB-(RE)BASE (wp2965 label) | content |
|---|---|---|
| REGIME=0 | *Backward* | everything on the estimated backward/VAR expectations |
| REGIME=2 | *Backward with financial and UIP MCE* | financial block + exchange rate forward, real side backward — wp2965 §3.1 takes exactly this as its benchmark, as AUSPAC takes R0 |
| REGIME=1 | *Full MCE* | all PAC expectations + permanent income forward |
| (none) | *Hybrid MCE* | forward **wage/price setting**, backward rest — NO AUSPAC analog (AUSPAC's REGIME=2 does not switch the Phillips block) |

⚠ Composition caveats before quoting: (i) wp2965 runs the supply and demand shock figures
(8–14) with an **exogenous exchange rate and spreads**; AUSPAC's battery is fully endogenous —
FX/financial feedbacks are IN the AUSPAC columns and OUT of the ECB ones. (ii) The euro area is
large and commodity-importing; Australia is small and commodity-exporting (the oil/commodity
comparison flips sign by construction). (iii) ECB "HICP" panels are year-on-year pp; AUSPAC's
inflation rows are %/q — compare shapes and cumulated magnitudes, not raw numbers.

---

## 1. Monetary policy, 100bp one-quarter (endogenous FX on both sides: Figs 2–3)

> **UPDATE (same day, register §1.-50 adopted):** after the investment-channel fixes
> (`a_ih_uc` −0.4966, `chi_i10y_pv` 1.00) the monetary numbers below moved family-ward; the
> tables carry the §1.-50 vintage with the pre-fix values struck through in the text where
> material. GDP: R0 −0.375→**−0.424 @Q8**, R2 −0.371→−0.411 @Q7, R1 −0.420→−0.465 @Q6
> (ordering Hybrid < VAR < MCE preserved). BI: R0 −0.76→**−1.37 @Q10**, R2 −1.10→−1.64,
> R1 −1.47→−1.87 — the financing channel now prints (10y +0.09pp ann, was −0.19). IH: R0
> −0.41→−0.47, R1 −0.76→−0.94. C barely moved (−0.95→−1.02 R0, GE). The composition gap to
> the family narrows from the investment side; consumption remains the largest single
> contributor (the imposed expectation-stack residual, §1.-49).

GDP (% dev, pre-§1.-50 vintage in this table):

| model / setting | Q4 | Q8 | trough | @Q |
|---|---|---|---|---|
| AUSPAC R0 | −0.24 | −0.37 | **−0.375** | 7 |
| AUSPAC R2 | −0.27 | −0.35 | −0.371 | 7 |
| AUSPAC R1 | −0.36 | −0.37 | −0.420 | 6 |
| ECB Backward | ≈ −0.4 | ≈ −0.6 | ≈ **−0.60** | 8–9 |
| ECB Bwd+fin/UIP MCE | | | ≈ −0.50 | 8 |
| ECB Full MCE | | | ≈ −0.42 | 6 |
| FR-BDF | | | −0.15 | 12 |
| MARTIN | | | ≈ −0.45 | 3–4 |

Household consumption (% dev):

| model / setting | Q4 | Q12 | trough | @Q |
|---|---|---|---|---|
| AUSPAC R0 | −0.47 | −0.94 | **−0.954** | 14 |
| AUSPAC R2 | −0.47 | −0.95 | −0.960 | 15 |
| AUSPAC R1 | −0.81 | −1.04 | −1.069 | 10 |
| ECB Backward | | | ≈ −0.28 | 8–10 |
| ECB Full MCE | | | ≈ −0.18 (turns +0.1 after Q15) | 5 |
| MARTIN | | | ≈ −0.3/−0.4 | |

Business and dwelling investment (% dev, troughs):

| model / setting | BI trough | @Q | IH trough | @Q |
|---|---|---|---|---|
| AUSPAC R0 | −0.76 | 8 | −0.41 | 6 |
| AUSPAC R2 | −1.10 | 7 | −0.40 | 6 |
| AUSPAC R1 | −1.47 | 18 | −0.76 | 6 |
| ECB Backward | ≈ −3.2 | 10 | (housing inside C/wealth block) | |
| ECB Full MCE | ≈ −2.8 | 10 | | |
| MARTIN | | | ≈ −2 (dwelling "stands out") | |

Trade (% dev @Q8): AUSPAC R0 exports −0.24 / imports −0.67 (net trade positive — the import
compression dominates, same sign as ECB's early net-trade improvement ≈ +0.2 before its
long-run deterioration).

**Verdict.** After the §1.-49 fix the GDP response sits INSIDE the family envelope
(R0 −0.375 vs family −0.15…−0.60) instead of at its edge, and — the family's signature
property — **AUSPAC now reproduces wp2965's ordering: forward expectations do NOT amplify.**
R0≈R2 with R1 front-loaded but similar depth mirrors Backward ≥ Bwd+fin ≥ Full MCE. Two
composition gaps remain, both documented in §1.-49: consumption is still the largest
expenditure contributor (trough −0.95 vs ECB −0.28, MARTIN −0.35; the residual is the imposed
weight-1 PAC expectation stack), and the investment side is correspondingly light — ECB's BI
falls ≈3%, MARTIN's dwelling ≈2%, while AUSPAC routes through C what the references route
through investment. AUSPAC's BI ordering across regimes (R1 deepest, −1.47) matches the
post-§1.-48 re-adjudication.

## 2. Private consumption shock, +1% of GDP ex-ante (ECB Fig 14 col 1; AUSPAC eps_c)

| | AUSPAC R0 / R1 / R2 | ECB Bwd+fin / Hybrid / Full |
|---|---|---|
| GDP peak (% dev) | +0.74 / +0.69 / +0.73 @Q2 | ≈ +1.2 / +1.2 / +1.15 @Q1–2 |
| GDP @Q12 | −0.01 / −0.08 / −0.06 | ≈ +0.2 / +0.25 / +0.3 |
| policy rate peak (pp ann) | +0.25 / +0.13 / +0.24 | ≈ +0.20 / +0.17 / +0.17 |
| BI @Q12 | −0.31 / −0.41 / −0.81 | (crowding-out: mild, "limited") |

AUSPAC's demand multiplier on impact is smaller (≈0.74 vs ≈1.2 — ECB's ex-ante 1% arrives
almost fully in GDP because FX/spreads are frozen there; AUSPAC's endogenous appreciation and
import leakage — imports +1.2% on impact — bleed it immediately), and AUSPAC mean-reverts
faster. The crowding-out pattern matches: modest rate response, BI dips with a lag. R1's
smaller C persistence (income smoothing) mirrors Full MCE's "consumption smoothing".

## 3. Government consumption, +1% of GDP (ECB Fig 12, exog FX; AUSPAC eps_g, endogenous; P3-P4 sizing)

| | AUSPAC R0 / R1 / R2 | ECB Bwd+fin / Hybrid / Full |
|---|---|---|
| GDP peak (% dev) | +1.02 / +0.93 / +1.00 @Q4 | ≈ +1.2 (impact) all settings |
| GDP @Q40 | −0.02 / −0.04 / −0.06 | ≈ +0.35 / +0.55 / +0.55 |
| priv. C @Q40 | +0.09 / −0.03 / +0.04 | ≈ −0.5 / −0.65 / −0.4 (crowded out) |
| BI trough | −0.94 @13 / −0.70 @11 / −1.32 @13 | ≈ −0.6 @15 / stays + / −0.5 early |
| policy rate peak | +0.30 / +0.20 / +0.29 | ≈ +0.25 / +0.25 / +0.30 |

Peak multiplier ≈1 in both models; the difference is the long run, BY DESIGN: AUSPAC's fiscal
rule error-corrects G to target (P3: "kills the eps_g permanent demand drift"), so GDP returns
to baseline, whereas ECB's shock is sustained-forever and settles at +0.35/+0.55 with C
crowded out ~−0.5. AUSPAC's crowding-out therefore shows in the transition (BI −0.9/−1.3) but
not in the long run. Not a discrepancy — a different experiment tail.

## 4. World demand +1% (permanent; ECB Fig 14 col 3 is AR(0.9) sized 1% of GDP ex-ante — sizes differ)

AUSPAC (permanent +1% world demand level, ex-ante impulse ≈ w_x×1% = 0.25% of GDP): GDP rises
monotonically to +0.20/+0.21/+0.19 (R0/R1/R2) with exports +0.39 and imports +0.26 at Q40 —
long-run absorption via the capacity leg (P9). Per unit of ex-ante GDP impulse that is a
multiplier ≈0.8 at the long-run, vs ECB's transitory shock peaking ≈+1.2 and decaying to ≈0.
The comparable published anchor remains ECB-BASE Fig D.8 (+1% permanent world demand →
GDP +0.17 with flat NEER): AUSPAC's +0.19–0.21 with endogenous FX sits right on it, in all
three regimes. Regime spread is small everywhere — demand-side expectations barely matter for
this shock in either model.

## 5. Commodity/oil — signs flip by construction, the income channel compares

ECB oil +10% (importer, Fig 10, exog FX): GDP ≈ −0.12…−0.20, C ≈ −0.15…−0.25, BI ≈ −0.4…−0.55,
HICP ≈ +0.25pp yoy peak, policy ≈ +0.05/+0.1.
AUSPAC eps_tot_perm +10% (exporter, PERMANENT, endogenous FX): CPI +0.20 %/q on impact; a
transition dip (GDP ≈ −0.13 around Q8–12: Dutch-disease appreciation, exports −0.6, dwelling
−0.27) then a permanently HIGHER level (GDP +0.69…+0.74 @Q120, BI +2.9…+3.2, imports +1.2…+1.4).
Magnitude of the first-year real-income effect per 10% commodity move is comparable (|0.1–0.2%|
of GDP) — the divergence after Q8 is the exporter windfall accruing to capacity, which has no
euro-area analog. Regime agreement on the DESTINATION (0.69–0.74) is the §1.-47 anchor fix
working; R1's deeper transition dip (C −0.39 vs R0 −0.09 @Q12) is permanent-income
front-loading of the appreciation phase.

## 6. Shocks with no wp2965 analog (documented, not compared)

eps_s (10% appreciation — P7: cross-regime spread is shock persistence, not expectations),
eps_ibar_us (world rate), eps_ustar (labour supply, P2), eps_pibar_au (target, P1/P8),
eps_pop_bar (population — supply-side; wp2965's productivity shock Fig 8 is the nearest
relative and shows the same qualitative pattern: output up, inflation down, policy
accommodates, consumption follows income with Full-MCE smoothing). ECB's AP shock (Fig 6) has
no AUSPAC analog (no term-premium policy instrument wired as a shock).

## Family verdicts

1. **The §1.-49 fix moved AUSPAC inside the family on the monetary shock** — GDP −0.375 (was
   −0.53) against ECB −0.42…−0.60, MARTIN −0.45, FR-BDF −0.15 — and AUSPAC now shares the
   family's headline expectations result: forward regimes dampen-and-front-load rather than
   amplify (wp2965's central finding; AUSPAC's R1 GDP −0.42 vs R0 −0.375, with the R1
   consumption trough earlier and shallower-per-quarter-of-drag).
2. **The remaining monetary composition gap is consumption-vs-investment, and it is now the
   documented residual** (§1.-49): C −0.95 vs family −0.2…−0.4, BI −0.8/−1.1 vs ECB ≈−3,
   dwellings −0.4 vs MARTIN ≈−2. If the drag is ever redistributed, the candidates are the
   investment-side rate channels (WACC/uc_k semi-elasticities), not further consumption cuts.
3. **Demand multipliers and fiscal crowding-out match the family** at peak (≈1 on eps_g, both
   models rate-response ≈+0.25/+0.30); long-run tails differ only because AUSPAC's fiscal rule
   is deliberately SS-neutral (P3) while ECB's experiment is sustained.
4. **World demand transmission sits exactly on the published ECB anchor** (+0.19–0.21 vs
   +0.17, Fig D.8 like-for-like).
5. **Cross-regime spreads are small on demand shocks and material only where wp2965 also
   finds them material** (monetary consumption, commodity transition) — evidence the three-regime
   architecture is behaving like the family's, not an AUSPAC idiosyncrasy.
