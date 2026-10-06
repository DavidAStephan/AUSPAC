<!-- model-sha1: c3891d07eabd690d660edfac3b3af5c51859b924 (L168A) | written: 2026-09-30 -->
# ROW MW2.3 — labour: the u-gap decomposition and the identification audit (F7), on the L168A record (register §1.-707)

Evidence:
- `evidence/mw2/mw23_ugap_decomposition.txt` (tool `tools/mw23_ugap_decomposition.m`; linearisation remainder ≤ 0.004 pp)
- `evidence/mw2/mw23_labour_iv.txt` (tool `tools/mw23_labour_iv.py`)

## A. Where the fiscal unemployment response comes from
eps_g: G +1 % of launch GDP at its peak, rule on, R0. u −0.424 pp at Q1, −0.541 at Q2 `[stated]`.

| h | u-gap | market heads (w 0.646) | NON-MARKET heads (w 0.310) | participation |
|---|---|---|---|---|
| Q1 | −0.424 | −0.207 | **−0.217** | 0.000 |
| Q2 | −0.541 | −0.363 | −0.209 | +0.030 |
| Q4 | −0.158 | −0.058 | −0.182 | +0.082 |
| Q8 | −0.373 | −0.315 | −0.143 | +0.081 |

- **Half the impact is government employment.** Non-market heads follow non-market output
  (`AU_NLEAF_NMK = au_n_q_nmk·(log Q_NMK − …)`, au_n_q_nmk 0.2538 PORTED), and non-market output follows government demand. So a
  government-consumption shock hires public-sector workers in the same quarter.
- ⚠ **Comparability, not a defect `[inferred]`:** the class's G shocks (FR-BDF: intermediate consumption; ECB models' government
  consumption with government employment exogenous) do not carry that channel. The like-for-like part, market heads, is −0.21 at Q1
  and −0.36 at Q2, inside the class band −0.44..−0.19. `[inferred]` rests on the class papers' shock definitions (twin_arm_map note,
  FR-BDF §5.2.4); not re-read here.
- **Market heads** move through the host's contemporaneous growth leg: market GVA +0.42 %/q at Q2 × au_n_dy 0.48.
- **Participation** moves only from Q2 (its law reads lagged u) and offsets +0.03..+0.08.

Cost-push (1 % VA price, rule off, nominal held): u −0.291 at Q6 while GDP is −0.063. It is ALL market heads (−0.326): the real wage
falls 1 %, and the employment target's real-wage leg (the principal's CES leg, N1.14b, §1.-514) hires. A ruled design: disclose.

## B. Identification
**(1) au_n_dy on contemporaneous market GVA growth** (R142: 0.482, t 4.56, conditional NLS). Reduced form conditional on the fixed EC
speed; the PAC expectation terms are not on the dbase and are omitted (limit).

| sample | n | OLS | 2SLS | first-stage F |
|---|---|---|---|---|
| full | 124 | +0.542 (t 8.15) | +0.510 (t 3.05) | 3.0 (weak) |
| **excl. 2020–21** | 116 | **+0.235 (t 1.89)** | +0.392 (t 0.85) | 1.2 (weak) |

- The instruments are weak, so the IV is uninformative.
- **The OLS significance rests on the 2020–21 quarters.** Without them the leg is about 0.24 and not significant at 5 %.
- Precedent: θ_h was adopted on its ex-2020–21 specification (R138, §1.-687). `employment.m`'s own rule imposes 0 when |t| < 1.96
  (ROW L1).

**(2) Participation: WITHDRAWN, invalid by construction.** The first regression (participation gap on the employment gap) gave k0 +0.63
(t 16.8). But the employment gap `AU_N_LEVEL = log N − NSTAR`, and `NSTAR = pop × trend participation × (1 − ū)` (`build_dbase.m:488`),
so the employment gap contains the participation gap by construction: in the data it loads 1.19 on it, R² 0.80. That coefficient is
the identity, not a behavioural response. A clean test needs the observed unemployment rate with valid demand instruments, and the
instruments available are weak (F 1–10). Participation's same-quarter response is **not identified in this design**. The carried
values (φ 0.5, ρ 0.85, −0.15 on lagged u) have no estimate behind them `[stated]`.

## C. Candidate menu for LB1 (for the principal at MW3.2; nothing built)

| # | candidate | effect on F7 | status |
|---|---|---|---|
| (a) | **Disclose**: add the comparability point (half the fiscal impact is public-sector hiring the class shocks do not carry; the market part is inside the band) and the cost-push real-wage hiring | explains, does not change | always available |
| (b) | **Re-estimate au_n_dy in the block's own conditional NLS on the ex-2020–21 sample** (the R138 precedent), adopted by R89 / employment.m's rule (\|t\| ≥ 1.96, else 0) | removes some or all of the market-heads impact | Tier-0 first: the block's own estimator on the restricted range. The sample choice is the principal's (as at R138). |
| (c) | A same-quarter participation response | would cut the impact | not identified here; feature ledger with a design note (u_obs + stronger instruments) |
| (d) | Revisit the CES real-wage leg (cost-push hiring) | cost-push u sign | ⛔ a principal design (N1.14b); disclose only |

Recommendation: **(a) now, plus (b) as a Tier-0 estimate**, under a decision rule fixed before it runs: adopt the ex-2020–21 estimate
by R89; build only if it moves the R0 fiscal u impact by ≥ 0.05 pp.
