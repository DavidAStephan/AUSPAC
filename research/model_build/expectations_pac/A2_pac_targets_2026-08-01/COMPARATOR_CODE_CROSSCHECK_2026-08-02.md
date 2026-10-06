<!-- model-sha1: 07df0acf49096919ec2e7047a1b185bfd63c8a81 | repo-head: fbdc98f | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-02 -->

# Comparator code cross-check: PEER-B (full EViews release) and PEER-A (equation listing) vs the AUSPAC gap architecture

*2026-08-02. Primary-source verification of the claims in `ECB_DISCUSSION_output_gap_identity.md`
§6–7 and of the factor-demand design (industry employment/investment/capital vs potential).
Sources: `references/peerb/` (13 EViews program blocks + peerb.pdf, read end-to-end by three
parallel readers) and `references/peera/` (Equation Listing EV + Database Listing + Short
Overview). All claims below are `[stated]` from the source code/listings unless marked.*

## 1. Provenance corrections

- **PEER-B is the Australian Treasury** macroeconometric model — Treasury Paper 2021-09
  (Bullen, Conigrave, Elderfield, Karmel, Lucas, Murphy, Ruberl, Stoney & Yao, Sep 2021).
  Earlier session notes guessing NZ were wrong.
- `8.potentblock.txt` (formerly loose in `references/`) is **PEER-B's** potential block
  (EViews `peerb.append` code), not PEER-A's, despite having sat alongside the PEER-A docs.
- `research/PEERA_MODEL_SCOPING_2026-06-24.md:49` mis-states PEER-A's `G<ind>ST` as "the CES
  at trend labour/hours"; the listing's own section heading is "Potential Output **given
  Employment and Capital**" — it reads **actual employment × trend hours** (correction note
  added in that file).

## 2. The headline finding: PEER-B's output gap is behaviourally INERT

Verified exhaustively (grep across all 13 blocks, three independent readers):

- **`ygap` has ZERO behavioural readers.** It feeds one diagnostic (`prodgap`), which feeds
  nothing (8.potentblock.txt:327–346).
- **No demand-side level error-corrects to potential anywhere in PEER-B.** Consumption anchors
  to actual non-property income + net wealth (Ando–Modigliani, unit income elasticity
  imposed; 9.hhblock.prg:198). **Government consumption and investment error-correct to
  ACTUAL GDP** (11.pubblock.prg:45,51) — a positive, multiplier-amplifying level feedback.
  Trade and inventories anchor to actual activity (10.tradeblock.prg:197–252;
  13.nablock.prg:66).
- The only live potential-side object is `gtm_trend_g`, the aggregate trend **growth rate**
  (8.potentblock.txt:383 — trend productivity + population + hours + participation +
  Δlog(1−NAIRU)) — used exclusively as steady-state drift, never as a level gap.
- Several PEER-B "trends" **chase actuals**: `gtmz_trend_smooth` ECs toward actual nominal GDP
  at 0.1/q (8.potentblock.txt:302); industry trend-employment shares partial-adjust 0.7/0.3
  to actual shares (:212–213).
- Stabilisation is entirely the labour-market quantity chain: demand → `gva_nc = in_vnc·d_nc`
  (pure demand identity, 13.nablock.prg:361) → labour demand → `rnu` → `rnu_gap` → wage
  Phillips ((U−U*)/U, 6.employblock.prg:839) → prices → **Taylor rule on the unemployment
  gap** (15.finblock.prg:102) → rates → demand; plus the household wealth-to-income target.

**Family taxonomy this fixes** (supersedes the "PEER-B is close" framing in earlier session
notes):

| model | gap behaviourally live? | demand-to-potential level device |
|---|---|---|
| AUSPAC | yes — pQ/n read the level, ib the lagged change | `theta_dem` (mechanical, realized dynamics) |
| ECB-BASE | yes — via expectations | belief-VAR gap attractor pinned at 0 (WP 2315 A.13) |
| PEER-B | **no — report-only** | **none; u-gap chain carries everything** |
| PEER-A | no — `GDPAT` is an exogenous HP filter (OE calc, no equation) | none |

So ECB-BASE and AUSPAC are the only members of the comparison set running a behaviourally
live identity gap, and `theta_dem` has no PEER-B counterpart because PEER-B never poses the
problem. This strengthens `ECB_DISCUSSION` §6a and question 3 (see that doc's §9 addendum).

## 3. PEER-B confirmations of AUSPAC design choices (code-verified)

- **Potential reads TREND labour supply, never actual employment**: `nn_trend =
  nap_trend·npr_trend/100·(1−nairu/100)` (6.employblock.prg:984; hours multiplied on via
  `nwh_trend`), λN labour-augmenting on the trend labour input; `gva_trend_i` = CES(trend
  labour × λN, **actual K(−1)** × trend utilisation, fixed factor). Equilibrium-capital
  variants exist but are wholly commented out. Matches AUSPAC's `ln_N_eff`/actual-`ln_K_nm`
  convention exactly.
- **Per-industry Tobin-q investment** (`IC = 0.09·(AR(−1)−CC(−1)) + 0.9·IC(−1)`,
  7.investblock.prg:326–352) with **no output accelerator at all** — output enters only via
  the profit rate. Where growth accelerators exist (imports/exports/inventories) they are
  always growth-form with a `(1−β)·gtm_trend_g` offset. **No behavioural equation anywhere
  consumes a gap level** — the strongest corroboration of the §5b growth-form decision.
- **Own-PIM capital per sector** (7.investblock.prg:337–376) feeding the sector production
  functions; investment drift uses the **aggregate** trend growth (0.95/0.05-smoothed), not
  industry trends.
- NC output demand-determined by identity chain; mining/ag supply-determined from CES
  production functions, and **commodity exports are supply residuals**
  (`xgs_min = y_min − e_min`, 10.tradeblock.prg:239–244; the CET volume split is commented
  out — CET survives only in prices).
- Policy rule on the unemployment gap (coefficients are exogenous workfile series;
  "Δ²" term is actually Δ₂(U−U*)/2); household inflation expectations adaptive to the 2.5
  target.

## 4. PEER-B release caveats (quote the code, not the paper)

- **Financial-market expectations are backward-looking in the released code** — the PDF's
  forward UIP (eq 18) and term-structure lead (eq 19) are not implemented; `ri10y` is a
  closed-form Taylor-rule substitution and `rie_rba = rie_rba_hh` under a header that says
  "forward looking" (15.finblock.prg:89–137; 4.exogblock.prg:119). The forward solve is a
  separate, non-included configuration.
- The fiscal debt-stabilisation rule (PDF eq 15) is **commented out**; the live line freezes
  the tax rate ("Temporary fix", 16b:118–120) — government debt is not stabilised in the
  release.
- NAIRU: Kalman-filtered driftless RW **in estimation only**; exogenous in the solved model;
  projection converges geometrically to a judgemental 4.25 (6.employblock.prg:440–466).
- Trend TFP is hard-set to 1 (`A_i_star`, 6.employblock.prg:23–25) — all trend productivity
  is labour-augmenting.
- Real GDP is a **⅔-expenditure/⅓-production weighted average** (nominal ⅓/⅓/⅓ incl.
  income), discrepancies frozen, check identities non-binding (13.nablock.prg:499–513) — so
  AUSPAC's explicit `sd_gap` layer is more explicit than the family's, as `ECB_DISCUSSION`
  §7 claimed, and more so than previously stated.
- Apparent code defects: `A_ag`/`A_nc` TFP identities use the wrong sigmas
  (6.employblock.prg:938–940), an `lamba=1600` typo neuters an HP call
  (5.calibblock.prg:124), and the PDF-eq-15 units doubt is flagged in-code.

## 5. PEER-A verification (equation listing, 2014 vintage)

- 11 industries; per-industry employment (ECM to CES factor-demand targets), investment
  (Q + user-cost + accelerator + utilisation), own-PIM capital. **No industry capital is a
  residual** — residuals are institutional sectors (government enterprises). AUSPAC's
  residual `dln_k_nm` construction is mildly non-standard vs both comparators (PEER-B's
  mirror-image: NC *trend-employment share* is the residual).
- `G<ind>ST` capacity = CES at **actual employment** × trend hours × actual capital;
  `NAIRU` appears zero times in the equation listing; the industry supply block and the
  labour-supply/NAIRU block are structurally disconnected. Economy-wide potential `GDPAT`
  is an exogenous HP filter; industry trends `gXt` are top-down shares of it, unreconciled
  with the bottom-up `gXst`.
- Output demand-determined for 9 of 11 industries (I-O/AIDS demand system); mining is the
  one capacity-constrained industry (ECM to capacity lagged 7q — cf. AUSPAC's time-to-build
  4–16q); agriculture supply-side with rainfall.

## 6. Consequence for AUSPAC (with the same-day loop-gain sweep)

The comparator evidence plus the pQ/n loop-gain sweep
(`evidence/gapfix/pqn_loopgain_sweep.txt`; register §1.-4 post-adoption block) settle the
"should pQ/n read the gap level?" question as follows: the level readers are an AUSPAC
choice with no family counterpart (ECB-BASE routes gap influence to prices/employment via
expectations; PEER-B routes it via unemployment only), but they are **measured loop-safe**
(price side inert to 16–23×; §4-class cycle requires ~8× on all four readers jointly), and
they are AUSPAC's substitute for ECB-BASE's expectations discipline given the deliberately
frozen belief layer. Status: keep, disclosed; re-estimation of b2_pQ/b5_n is estimation
hygiene, not risk mitigation.
