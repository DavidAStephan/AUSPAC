# Monetary-shock price/inflation response: AUSPAC vs reference models

> **⚠ UPDATE 2026-06-23 — read §8 first. The AUSPAC rows in §1–§3 and §7 are STALE.** Two later
> changes moved the CPI response well off the "−0.05 flat outlier" headline below: (i) the `kappa_w`
> slope-on-PV fix took production to ≈ **−0.30 pp p.a.** (peer-mid), and (ii) the B1 unemployment-gap
> policy rule (branch `feat-b1-taylor-ugap-full`) takes it to ≈ **−0.18 pp p.a.** (peer-central). The
> **peer columns in §2 remain valid.** The "AUSPAC is the flat outlier" conclusion (§3) is RETIRED — see §8.

**Question.** How does AUSPAC's inflation response to a monetary-policy shock — VA-deflator inflation
(`piQ`) and CPI inflation (`pi_au`) — compare in magnitude with the reference models (FR-BDF, the ECB
family, and the Australian models)?

**Headline.** AUSPAC's **CPI** response is the **flattest in the comparison set** (≈ −0.05 pp p.a. per
100bp, vs −0.10 to −0.45 across peers). Its **VA-deflator** response (≈ −0.10 pp p.a.) is, by contrast,
**squarely in line with FR-BDF and ECB-(RE)BASE**. The **wage** response (≈ −0.20 pp p.a.) is where
AUSPAC concentrates its nominal adjustment. Since AUSPAC's **GDP** response is mid-range (−0.28 to −0.44%),
this implies a **high sacrifice ratio**: a normal output cost buys unusually little CPI disinflation. This is
a deliberate, AU-data-grounded feature (flat estimated price Phillips; slack enters through wages), but
AUSPAC sits at the *flat extreme* even among Australian models — a point to be ready to defend.

---

## 1. AUSPAC results (100bp cash-rate shock, properly scaled)

Method: `dynare/extract_price_irf.m`. Scaling follows the `check_bk` gate — a 1-std `eps_i` IRF is scaled by
`sc = 0.25/std(eps_i)` (100bp annual = 0.25%/quarter). Inflation/rate variables are percent-per-quarter
(scale ×sc); the GDP gap is fraction-class (×sc×100). **Validation:** the scaled cash rate `i_au` peaks at
exactly **0.25%/q = 1.00%/yr = 100bp** ✓, and the GDP gap reproduces `check_bk` exactly (−0.4368% hybrid /
−0.2789% VAR) ✓.

| Object | REGIME=2 (HYBRID, production) | REGIME=0 (VAR) | peak qtr |
|---|---|---|---|
| **CPI inflation `pi_au`** | **−0.012 %/q  (−0.048 pp p.a.)** | −0.011 %/q (−0.044 pp p.a.) | Q9 |
| Consumption deflator `pi_c` | −0.015 %/q (−0.059 pp p.a.) | −0.014 %/q (−0.054) | Q9 |
| **VA deflator `piQ`** | **−0.024 %/q  (−0.095 pp p.a.)** | −0.021 %/q (−0.084) | Q3–4 |
| VA mining `pi_Q_m` | −0.031 %/q (−0.123) | −0.005 %/q (−0.019) | Q1–2 |
| VA dwelling `pi_Q_dw` | −0.014 %/q (−0.057) | −0.014 (−0.056) | Q9–10 |
| **Wage inflation `pi_w`** | **−0.051 %/q  (−0.203 pp p.a.)** | −0.050 %/q (−0.200) | Q7–8 |
| Trimmed CPI | −0.008 %/q (−0.034) | −0.008 (−0.032) | Q8 |
| Tradeable CPI | −0.018 %/q (−0.070) | −0.003 (−0.013) | Q1 |
| Non-tradeable CPI | −0.017 %/q (−0.066) | −0.016 (−0.063) | Q9 |
| *Cash rate `i_au` (anchor)* | +0.25 %/q (=100bp) | +0.25 %/q | Q1 |
| *GDP gap `yhat_au` (context)* | −0.437% | −0.279% | Q9 |

Cumulative **price-level** deviation (Σ quarterly inflation, %): CPI **−0.04%**, VA-deflator **−0.12%**,
wage-level **−0.98%** (hybrid).

**Internal reading.**
- CPI is *flatter than its own VA deflator* (−0.048 vs −0.095 p.a.): the consumer basket is partly
  tradeable/import-anchored, so domestic slack passes through less than to pure domestic value added.
- The **wage** response (−0.20 p.a.) is ~4× the CPI response and ~2× the VA-deflator — AUSPAC's nominal
  adjustment runs through the labour market, not the price Phillips. (Consistent with the AU estimation:
  the price-Phillips activity slope is insignificant, `kappa_pi` t≈−0.27, while wage-Phillips slack is
  significant, t≈−2.96.)
- VAR vs HYBRID: inflation troughs are nearly identical across regimes (the real side is backward in both);
  the regimes differ mainly in the *output* gap (−0.28 vs −0.44), not in inflation.

---

## 2. Reference-model magnitudes (harmonized to ~100bp, annualized pp at trough)

Extracted from the reference PDFs (figure reads unless a numeric table is cited). **Units/shock caveats are
load-bearing — read the notes column.**

### CPI / consumer-price inflation trough

| Model | CPI infl trough (pp p.a.) | GDP trough | Shock / notes |
|---|---|---|---|
| **AUSPAC hybrid** | **−0.05** | −0.44% | 100bp, endogenous rule; Q9 |
| **AUSPAC VAR** | **−0.04** | −0.28% | 100bp; Q9 |
| FR-BDF wp736 (§5.2.1) | −0.09 | −0.15% | 100bp, ρ=0.92; fig |
| FR-BDF update (§5.1, hybrid) | −0.07 to −0.10 | −0.20 to −0.30% | 100bp; fig |
| ECB-BASE | −0.33 to −0.34 | −0.55% | 100bp transitory, backward; Fig D.3 |
| ECB-(RE)BASE backward | −0.22 | −0.5% | 100bp transitory; Fig 3 |
| ECB-(RE)BASE hybrid MCE | −0.18 to −0.20 | — | Fig 3 |
| ECB-(RE)BASE full MCE | −0.12 | −0.25 to −0.3% | Fig 3 |
| ECB-MC (wp3119) | *price-level −0.3%* | −0.6 to −0.8% | **100bp held 4 yrs** — not comparable (level, sustained) |
| RBA MARTIN | −0.12 to −0.15 | −0.5% | 100bp, year-ended; Bulletin Apr-25 |
| RBA DINGO (DSGE) | −0.10 | −0.55% | 100bp, year-ended |
| RBA Murphy | −0.20 | −0.2 to −0.3% | 100bp, year-ended |
| RBA Beckers (VAR) | −0.45 | −1.0% | 100bp, year-ended (deepest) |
| RBA-DSGE RSH (RDP 2015-07) | −0.5 to −0.6 | −0.6% | 100bp (1σ=40bp); quarterly ×4 |
| RBA-DSGE Reno (RDP 2018-04) | −0.25 to −0.30 | −0.4% | 100bp; p.a. |

### VA / GDP-deflator inflation trough

| Model | VA/GDP-defl trough (pp p.a.) | Shock / notes |
|---|---|---|
| **AUSPAC hybrid `piQ`** | **−0.095** | 100bp; Q3–4 |
| FR-BDF wp736 (VA deflator) | −0.10 (≈ +0.13–0.18 for the −100bp expansionary run) | 100bp |
| ECB-BASE (GDP deflator) | −0.33 | 100bp, backward |
| ECB-(RE)BASE backward (GDP defl) | −0.11 | 100bp |
| ECB-(RE)BASE full MCE (GDP defl) | −0.05 to −0.06 | 100bp |
| ECB-MC (GDP deflator) | *price-level −0.4 to −0.7%* | 100bp held 4 yrs — not comparable |

(peer AU models report no monetary-shock IRFs — methodology/structure papers only.)

---

## 3. Where AUSPAC sits

**CPI — AUSPAC is the flat outlier.** At −0.05 pp p.a. per 100bp, AUSPAC's CPI response is:
- ~½ of FR-BDF (−0.09 to −0.10),
- ~¼ of ECB-(RE)BASE backward (−0.22) and ~1/7 of ECB-BASE (−0.33),
- below *every* Australian comparator: ~⅓ of MARTIN/DINGO (−0.10 to −0.15), ¼ of Murphy (−0.20),
  ~1/10 of Beckers (−0.45) and the RSH DSGE (−0.5).

**VA deflator — AUSPAC is normal.** At −0.095 pp p.a., AUSPAC's value-added price response matches
FR-BDF (−0.10) and ECB-(RE)BASE backward (−0.11), and sits between the ECB full-MCE (−0.05) and ECB-BASE
(−0.33). So the *producer/value-added* price channel is conventional; the flatness is specific to the
**consumer** basket.

**GDP — AUSPAC is mid-range.** −0.28% (VAR) to −0.44% (hybrid) brackets FR-BDF (−0.15 to −0.30), sits below
ECB-BASE/(RE)BASE backward (−0.5 to −0.55) and within the Australian range (−0.4 to −1.0; RSH −0.6).

**Implication — high sacrifice ratio.** AUSPAC pays a normal output cost for monetary tightening but gets
unusually little CPI disinflation. Per 100bp: output −0.44% with CPI −0.05 p.a. ⇒ roughly **9 units of
output-gap-quarters per pp of annual CPI disinflation**, several times the FR-BDF/RBA-model norm. The VA-
deflator sacrifice ratio, by contrast, is conventional.

---

## 4. Why — the transmission mechanism

AUSPAC's flat *consumer*-price response is structural and estimated, not a calibration accident:

1. **Flat price-Phillips by AU estimation.** The GDP-deflator / CPI activity slope is insignificant on AU
   data (`kappa_pi` t≈−0.27). AUSPAC therefore routes the (significant) slack effect through the **wage**
   Phillips (`u_hat` t≈−2.96) into unit labour costs, and only weakly from there into consumer prices. This
   is the W4 finding in `ECBMC_W1_W5_EMPIRICAL_ISSUES` ("activity Phillips FLAT — expected") and the
   `project_au_flat_phillips` result.
2. **VA→CPI pass-through is a SLOW error-correction cointegration (full in the long run), not a broken link.**
   [Correction to an earlier draft of this doc that read the *contemporaneous* coefficient and wrongly called
   the link "near-zero".] The domestic VA deflator `piQ_dom` (ex-mining, what CPI rides) responds **−0.107 pp
   p.a.** — peer-normal. The consumer deflator's pass-through is structured the **FR-BDF Eq 79/80 way**: a
   levels cointegration, not a contemporaneous coefficient.
   - Core CPI ≈ 70% of the basket = `pi_c`, which **error-corrects** to a target
     `p_C_star_level = (1−omega_pc)·pQ_level_nm + omega_pc·p_M_ne_level` (≈ 0.77·domestic-VA-price +
     0.23·import-price) at speed **`b_ECM_pc = 0.0888`, AU Engle-Granger t=9.6** (`au_pac.mod:3569,1953`).
     So **long-run pass-through is FULL** (consumer prices track the VA+import composite); it is just slow
     (half-life ≈ 7–8 quarters).
   - The contemporaneous term `alpha_pc = 0.0006` is small *by construction* — regressing a smooth, anchored
     core-CPI *change* on a volatile VA-deflator *change* mechanically yields a tiny short-run coefficient.
     That is exactly why the model (like FR-BDF/ECB-MC) puts the pass-through in a **levels ECM**, where both
     series trend together and the relation is well-identified (t=9.6), rather than in the noisy SR coefficient.
   - **So the CPI flatness is a *speed×transitory-shock* effect, not a missing channel.** The shock is
     transitory, so the VA price itself reverts before the slow ECM fully passes it through ⇒ the headline-CPI
     inflation response (−0.048) is muted relative to the VA deflator (−0.107). The residual is the
     FX/import leg (AUD appreciation lowers `p_M_ne`) and dwelling-rent.
   - The genuine driver of *overall* nominal flatness is therefore **upstream** (the flat VA/wage Phillips,
     point 1), not the VA→CPI mapping, which is canonical and significantly estimated.
3. **Wage-centric nominal adjustment.** The −0.20 pp wage trough vs −0.05 CPI trough is the signature: the
   labour market does the nominal work, consistent with the estimated AU wage-vs-price slope split.
4. **Real side is conventional.** The output, investment and exchange-rate channels are mid-range, so the
   flatness is a *nominal-block* property, not a weak-transmission-everywhere property.

---

## 4b. The policy rule's inflation argument — AUSPAC (CPI) vs the family (GDP/VA deflator)

A structural difference directly relevant to the flat-CPI result: **what inflation the Taylor rule reacts to.**

| Model | Rule inflation argument | Evidence | HICP/CPI role |
|---|---|---|---|
| **AUSPAC** | **CPI gap `pi_au_gap`** | `i_gap = λ·i_gap(-1) + (1−λ)(alpha_i·pi_au_gap(-1) + β·yhat_au(-1))` (`au_pac.mod:1937`) | CPI **is** the target |
| FR-BDF | **EA GDP/VA deflator** | rule eq. 93 (wp736 p.84); "EA inflation computed with the GDP deflator" | HICP modelled, **no feedback** |
| ECB-MC | **GDP deflator** (`A_YED`, with `A_YED_TAR`/`G_A_YED`) | rule delegated to BASE core-VAR = {rate, GDP deflator, output gap} (App A.3 p.48) | HICP = `(1−ω)·GDP-defl + ω·import-defl`, downstream readout |
| ECB-BASE | **GDP deflator** | explicit rule eq. 48 p.36; "HICP… standalone object, **no feedback loop**" (p.35) | downstream |
| ECB-(RE)BASE | **GDP deflator** ("π is GDP-deflator growth") | rule "as in ECB-BASE" (p.6, eq.10–11) | downstream |

**The entire FR-BDF/ECB family reacts to the GDP/value-added deflator and treats consumer prices as a
no-feedback downstream readout.** AUSPAC does the opposite: it builds out the CPI block (food/energy/core via
the deflator chain) and makes **CPI the policy target**.

**Why this matters for the IRF.** AUSPAC's rule reacts to the *flat, slow-passing-through* CPI (−0.05 p.a.),
whereas the family's rules react to the *livelier* GDP/VA deflator (AUSPAC's analog: `piQ` −0.10). So the
family's endogenous policy feedback sees ~2× the inflation signal AUSPAC's does — compounding AUSPAC's muted
nominal response (the rule under-reacts because the index it watches barely moves).

**Is AUSPAC's choice defensible? Yes — and arguably more so than the family's.** The **RBA's actual mandate is
CPI** (the 2–3% target is headline/trimmed-mean CPI), so AUSPAC's CPI-reacting rule is a faithful positive
description of RBA behaviour. The ECB family, by contrast, reacts to the GDP deflator *despite* an HICP
statutory mandate — a modelling convenience (the GDP deflator is their single "core" domestic price). So the
deflator-vs-CPI rule choice is a genuine, defensible AU difference, **but it is also the lever that most
amplifies the flat-CPI transmission**: a robustness exhibit reacting to `piQ` (or a faster core measure)
would show how much of the muted response is the rule watching a slow index.

- **Shock persistence differs.** ECB-MC holds +100bp for 4 years (hence its large *price-level* numbers);
  ECB-BASE/(RE)BASE and the RBA models use a transitory 100bp with an endogenous policy rule, like AUSPAC.
  The cleanest comparators for AUSPAC are therefore **ECB-(RE)BASE, ECB-BASE, and the RBA models**, not
  ECB-MC's sustained-shock price-level path.
- **Inflation units differ.** Most references report *annualized* pp; the RBA Bulletin reports *year-ended*;
  RSH (RDP 2015-07) reports *quarterly* (×4 to annualize). AUSPAC's `pi_*` are quarterly %; the table column
  "pp p.a." multiplies the quarterly trough by 4. The **price-level** column in §1 is the unit-unambiguous
  cross-check.
- **Figure reads.** Most reference magnitudes are visual reads off IRF charts (only FR-BDF Table 6.4.1 and a
  few text statements are numeric); treat them as ±0.02–0.05 pp.
- **AUSPAC's own number is GE, not single-equation.** The single-equation AU Phillips OLS gives ≈ −0.09%
  (`project_au_flat_phillips`); the full-model general-equilibrium CPI trough is smaller (−0.05) because of
  offsetting feedback. Both say "flat."

---

## 6. Assessment / talking points for the ECB

1. **The value-added price channel is conventional** — AUSPAC's `piQ` response (−0.10 p.a.) matches FR-BDF
   and ECB-(RE)BASE backward. The PAC/error-correction price machinery transmits monetary policy to producer
   prices at the family-standard magnitude.
2. **The consumer-price response is deliberately flat**, reflecting two estimated AU facts: an insignificant
   price-Phillips activity slope and a significant *wage*-Phillips slope. AUSPAC honours the data rather than
   imposing a steeper consumer Phillips it cannot identify.
3. **Be explicit about the sacrifice-ratio implication.** AUSPAC delivers normal output effects with small
   CPI disinflation. If the ECB expects a steeper consumer Phillips, the defensible AU response is: the
   nominal adjustment is *relocated to wages/unit labour costs*, and the consumer basket is import-diluted —
   not that transmission is weak.
4. **AUSPAC is flatter than even other AU models** (MARTIN/DINGO/Murphy/Beckers). Worth pre-empting: the gap
   is partly the GE feedback (vs single-equation/VAR comparators) and partly the explicit wage-centric
   routing; a sensitivity that raises the price-Phillips slope toward the RBA-model range is a natural
   robustness exhibit to bring.

---

## 7. IMPLEMENTED — mechanical I-O-grounded CPI identity (2026-06-21)

Acting on the flat-CPI finding, the consumption deflator `pi_c` was rebuilt from the slow estimated ECM into a
**mechanical pass-through identity** with weights grounded in the ABS 5209 I-O tables:

```
pi_c = (1−omega_pc)·[ w_c_nm_core·(market VA inflation, pQ_level_nm diff) + w_c_nmk_core·pi_g ]
       + omega_pc·pi_m_ne + alpha_GST·tau_GST_gap + eps_pc
```

- `omega_pc = 0.2162` — total import content of HFCE (ABS 5209, Leontief; `data/decompose_hfce_domestic.py`).
- `w_c_nm_core = 0.8484`, `w_c_nmk_core = 0.1516` — core-HFCE (ex food/energy/rent) split between non-mining
  **market** VA inflation and non-market **public** price `pi_g`, VA-embodied basis. The level-2 leg fixes two
  flaws in the old aggregate `piQ_dom`: VA-share (not consumption-share) weighting, and double-counting dwelling
  vs the separate CPI rent leg. Retired (now unused): `rho_pc, alpha_pc, beta_pc_m, gamma_oil, b_ECM_pc`.
- `eps_pc` shrunk 0.5→0.15 (in a mechanical identity the deflator's own noise is small; IRF-invariant).

**Result:** CPI monetary response −0.048 → **−0.114 pp p.a.** (now in the FR-BDF/RBA/ECB-(RE)BASE range), CPI
tracks the VA deflator, all three BK gates PASS, SS-exact, output unchanged. **Cost:** CPI inflation volatility
~1.1 → ~1.35× data — the irreducible "VA price passes through" volatility once retail stickiness is removed.
The fundamental tradeoff is now explicit: full pass-through makes CPI *responsive like the VA deflator* but
*as volatile as it* — you cannot also keep CPI's empirical smoothness (which the old slow ECM bought at the
cost of responsiveness). Kept as the production spec (ECB-construction fidelity over the AU-estimated slow
pass-through).

---

## 8. UPDATE 2026-06-23 — post-`kappa_w` slope-on-PV fix + B1 unemployment-gap policy rule

The §1/§2/§3 AUSPAC rows describe the **−0.05 flat-outlier era** (and §7's mechanical-identity step to −0.114).
Two later changes moved the CPI response materially. **The §2 peer columns remain valid**; only the AUSPAC
placement changes. Numbers are 100bp, annualized pp p.a. (quarterly trough ×4), via `diag_termstruct.m`.

**(i) `kappa_w` slope-on-PV fix (post-this-doc, shipped to main).** The wage-Phillips slope was OLS-estimated
on the contemporaneous `u_gap` but applied to the ~3.6× smaller `pv_u_gap`, muting wage→CPI. Correcting
`kappa_w` 34.3→125 (then Fix-C → 24.5) un-muted it: **production CPI ≈ −0.30 pp p.a.** (wage ≈ −1.0,
VA-deflator ≈ −0.40) — peer-mid, no longer the flat outlier.

**(ii) B1 unemployment-gap policy rule (branch `feat-b1-taylor-ugap-full`).** Routing the Taylor rule —
both the live rule and the belief-VAR companion, with the 5 PV literals + 5 h_pac vectors regenerated — off
the **U−NAIRU gap** instead of the output gap (MARTIN-canonical) shifts the nominal block again:

| Object (100bp) | Production (post-`kappa_w`) VAR / HYBRID | **B1 U-gap swap** VAR / HYBRID |
|---|---|---|
| **CPI `pi_au`** (pp p.a.) | −0.31 / −0.32 | **−0.18 / −0.19** |
| VA-deflator `piQ` (pp p.a.) | −0.41 / −0.42 | −0.24 / −0.25 |
| Wage `pi_w` (pp p.a.) | −1.03 / −1.04 | −0.58 / −0.59 |
| Output `yhat_au` (%) | −0.53 / −0.54 | −0.49 / −0.54 |
| FX `s_gap` (%) | −1.83 / −1.04 | −0.99 / −0.81 |
| Term structure i_10y/i_au (HYBRID) | 0.417 | 0.414 |

*Mechanism.* A U-responsive rule's GE feedback stabilises the slack path, halving `pv_u_gap`'s belief loading
(0.259→0.123), so the wage-Phillips slack term transmits less (`kappa_w` unchanged) → shallower CPI/wage. FX
**damps** (not amplifies): the persistent `u_gap` enters `pv_i_uip` with a large *negative* loading (−1.68)
that offsets the rate-differential effect — economically, a tightening raises rates (AUD↑) but also
unemployment (signals future easing, AUD↓). Term structure intact: HYBRID `pv_i`/`pv_i_uip` are forward
jumpers summing the *live* persistent rate, immune to the belief swap. All 3 BK gates PASS, **no re-tuning**;
companion max|eig(Φ)|=0.985; belief-sync guard PASS.

**Peer placement of the B1 value (−0.18 pp p.a.) — peer-central, NOT the flat outlier:**
- matches the **AU-domestic cluster mid** (MARTIN −0.12/−0.15 · Murphy −0.20 · Reno −0.25/−0.30) and
  **ECB-(RE)BASE hybrid MCE (−0.18/−0.20)** — the most directly analogous SOE-hybrid comparator;
- **deeper** than the flattest peers (FR-BDF −0.09, DINGO −0.10), **shallower** than the deep end
  (ECB-BASE −0.33, Beckers −0.45, RSH −0.5/−0.6).
- Since B1 **adopts MARTIN's policy rule** and MARTIN itself sits at −0.12/−0.15, −0.18 is *more internally
  consistent* than the −0.31 production value (which is deeper than MARTIN). Re-tuning `kappa_w` up to restore
  −0.31 would push AUSPAC to the deep edge, away from the model whose rule it borrows — so B1 was kept as-is.

**Bottom line:** the §3 "AUSPAC is the flat outlier" conclusion is **fully retired**. Post-`kappa_w`-fix AUSPAC
is peer-mid (−0.30); under the B1 U-gap rule it is peer-central (−0.18). Both are defensible; −0.18 is the
better-centred and more MARTIN-consistent of the two.

---

### Sources
- AUSPAC: `dynare/extract_price_irf.m` (100bp-scaled IRFs, REGIME 0/2), validated against `dynare/check_bk.m`.
- §8 AUSPAC numbers: `dynare/diag_termstruct.m`, REGIME 0/2, branch `feat-b1-taylor-ugap-full` vs production baseline.
- FR-BDF: `references/wp736.pdf` (Fig 5.2.1 p.106, Fig 6.2.2 p.119); `references/FR-BDF-update.pdf`
  (Fig 5.1.1 p.104, Table 6.4.1 p.119).
- ECB: `references/ecb-mc.pdf` (Fig 9 p.63); `references/ecb-base.pdf` (Fig D.3 p.110);
  `references/ecb-re-base.pdf` (Fig 3 p.34).
- Australia: `references/RBA_mon_transmission.pdf` (RBA Bulletin Apr-2025, Graphs 1–2 p.11);
  `references/dsge-aus.pdf` (RDP 2015-07 RSH, Fig 2); `references/rba-dsge.pdf` (RDP 2018-04 Reno, Fig 9);
  `references/peerb.pdf`, `references/AUS-M_Short Overview.pdf` (no IRFs).
- Supporting AUSPAC context: `research/comparators/ECBMC_W1_W5_EMPIRICAL_ISSUES_2026-06-20.md` (W4 flat Phillips);
  memory `project_au_flat_phillips`.
