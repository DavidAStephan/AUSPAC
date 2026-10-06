<!-- model-sha1: b1149d1e4042cf58bee9c3cbc82a19fb5e11610e | repo-head: 3cedd3d | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-10 -->

# Financial markets — family re-read (XM-F)

Sixth block-level cross-model read, after consumption, dwelling investment, business
investment, prices/deflators, trade and wages. Reference set: **ECB-MC** (wp3119, read
first-hand this session — App A.3 §§A.3.1–A.3.2 eqs (48)–(61) and the **German equation
listing, Appendix E**, blocks `FINANCIAL-NFA` / `COUNTRY-PREMIUM` / `WEALTH` /
`PROPERTY-INCOME`), FR-BDF (wp736), ECB-BASE/RE-BASE, PEER-B (`references/peerb/15.finblock.prg`),
PEER-A.

**Why this block, now.** The 2026-08-08 cross-model pass produced
`monetary_financial.md` with six ranked findings F1–F6, none of which was ever ruled on. That
pass recorded ECB-MC's financial detail under **"Could not verify"** — its extraction agent
was lost mid-run, so the ECB-MC column was inferred from ECB-BASE. This session read it.

---

## 1. What ECB-MC actually does (first-hand)

The architecture matches AUSPAC's more closely than the 2026-08-08 pass could confirm:

| ECB-MC | AUSPAC | verdict |
|---|---|---|
| `YRB_10Y = OIS_10Y + CP_10Y`; `OIS_10Y = STN_E10Y + TP_10Y` | `i_10y_eh = pv_i + tp + cp_gap` | **same** |
| `TP_10Y = c + ρ·TP(−1) + β·G_YER_E10Y + β_us·dUSTP_10Y` | `tp = ρ·tp(−1) + (1−ρ)·tp_ss + β1·yhat_au(−1) + β2·ustp_gap` | same form; **regressor differs** (realised vs expected gap) |
| eq (48) `LR^i = vs^i·R(1) + vl^i·R(40) + RPR^i`, six rates | `i_COE/i_LB/i_BBB/i_lh/i_dep = ω·i_au + (1−ω)·i_10y + s` | **same**, five rates (no consumer-loan rate; `alpha_c_r`=0 is closed) |
| eq (49) **every** `RPR^i` = AR(1) + β·(expected avg output gap) | only `s_LB_firms`, `s_BBB` cyclical, and via *leverage* | **the real gap** — 3 of 5 spreads acyclical |
| `CP_10Y` loads expected gap, GDP-growth **volatility**, volatility×debt, debt, deficit | `cp_gap` loads debt and deficit only | gap documented, not adopted (AU sovereign channel is data-rejected) |
| eq (52) `NFW = (Y−C−IH) + NFW(−1)·REV`, `REV` = portfolio-weighted **long-rate/corp/equity** yield ratios (0.5930/0.0666/0.1622/0.1782) | `fwstock_gap` revaluation proxy reads the **policy** rate (`alpha_fw_i` on `i_gap(−1)`) | documented open (wealth block, not adopted here) |

So the block was already in-family on term structure and on the composite-rate form. The
findings are about **which parameters were measured** and **which spreads move with the cycle**.

---

## 2. Adopted

### XM-F1 — `beta1_tp` 1.0 → 0

**An undischarged rider, found by reading the adopting commit.** `b1a06ae2` (2026-06-16) set
`beta1_tp` 0 → 1.0 and its own message says: *"RE-VERIFY beta1_tp resonance after W1"*. W1
(wacc → investment) has since landed. The parameter's own artefact
(`results_term_premium.txt`, section *[domestic cyclical D1]*) records **`beta1_tp = 0.00`**
as the recommendation, with 1.0 taken *"per workplan"* and the sign *asserted, not measured*.

**Estimated for the first time** (`results_financial_block_xm.txt` S4; `tp` proxy =
`au_i10/4 − au_irate`, Newey–West, model space = 100× the `au_ygap`-space estimate):

| regressor | coefficient (model space) | t_HAC | n |
|---|---|---|---|
| `gap(−1)` | **−1.508** | −1.57 | 131 |
| `gap_t` | −0.480 | −0.59 | 131 |
| `gap(−1)`, pre-COVID | **−2.002** | −1.06 | 107 |
| forward-avg 8q (*the ECB-MC regressor*) | +0.742 | +0.34 | 123 |
| forward-avg 20q | −4.649 | −0.70 | 111 |

**Every realised-gap point estimate is negative where the model imposed +1.0**, nothing is
significant at any horizon or sample, and the sign is unstable across horizons. Not a theory
target — ECB-MC estimates this loading freely — so the coefficient policy sends it to **zero**,
not to a recalibration.

Not cosmetic: at `rho_tp`=0.8807 the old value carried a long-run multiplier of
1.0/(1−0.8807) = **8.4**, ≈34 bp p.a. on the 10Y per 1 pp of sustained output gap. It also
**double-counted** `chi_i10y_pv`=4.00, which already prices the *expected* labour-gap path into
`i_10y` (register §1.-21). The surviving cyclical premium is the documented one.

### XM-F2 — mortgage-rate vintage correction: `omega_lh` 0.8829 → **1.0**, `rho_lh` 0.7996 → **0.7917**, `spread_lh` 0.6851 → **0.6183**

The incumbent trio came from `results_mortgage_anchor.txt`, estimated on RBA F5 **`FILRHLBVS`
— the posted *Standard* variable rate**, a list price Australian banks discount heavily. It is
not the rate borrowers pay and not ECB-MC's concept (`DE_HH_L_IHN` uses MIR *outstanding*
rates). Register `P5_ADJUDICATION` §3 recommended imposing ω=1 and re-deriving the other two;
never done.

Measured (S1): `FILRHLBVS` overstates F6 `FLRHOOTA` (outstanding, owner-occupier, all
institutions) by **0.5485 %/q = 2.19 pp p.a.** on the 2019Q3+ overlap — comparable to the whole
of `spread_lh`.

Unrestricted anchor law, Newey–West (S2a):

| vintage | cash leg | 10Y leg | implied ω | n |
|---|---|---|---|---|
| `FILRHLBVS` posted Standard (**incumbent**) | +0.0596 (t +1.26) | +0.0570 (t +1.13) | 0.5115 | 131 |
| `FILRHLBVD` Discounted | **+0.4158 (t +2.10)** | −0.0160 (t −0.18) | **1.0401** | 86 |
| `FLRHOOTA` Outstanding (*ECB-MC concept*) | **+0.4402 (t +8.08)** | −0.0453 (t −1.32) | **1.1147** | 25 |

The incumbent row **reproduces the register's finding exactly** (P5 reported t_NW 1.26/1.14):
neither leg identified, so 0.8829 was a ratio of two insignificant coefficients. On **both**
correct-concept vintages the cash leg is identified and the 10Y leg is **wrong-signed**. So
ω=1 is now **data-supported, not merely institutional** — and it puts AUSPAC on PEER-B's form
(`rsvir = rcash + rsvir_spread`, finblock:108) and the RBA Bulletin's one-for-one first stage.
ECB-MC keeps a long-rate weight because euro-area mortgages are substantially fixed-rate;
Australia's are not.

Re-derived under ω=1 on the discounted series (longest correct-concept sample): `rho_lh`
0.7917 (t +11.48), `spread_lh` 0.6183 %/q. **The vintage correction barely moves the
smoothing** (0.7996 → 0.7917) — so F1's *"slowest mortgage pass-through of the five models"*
is a property of the AU data, not of the bad vintage.

*Disclosed caveats.* A fixed-rate tail exists (~15%, ~20% in 2020–21) but no positive 10Y leg
survives on any vintage, so it is not identifiable. DW = 0.65 on the restricted regression (as
on the incumbent's 0.56): residual autocorrelation persists, so `rho_lh` remains the
weakest-identified of the three.

---

## 3. Tested, NOT adopted

### XM-F3 — ECB-MC eq (49) cyclical spread on the mortgage leg

The headline family gap: ECB-MC makes **all six** spreads load the expected output gap;
AUSPAC has two, and via leverage. Tested on the one AU-testable leg (S3/S3b). The effect is
**right-signed (negative) essentially everywhere** and significant in several specifications —
but it is not adopt-grade, for two reasons that only appear on inspection:

1. **The level spreads carry ρ = 0.98–0.997.** Every significant forward-average result rests
   on **3–15 effective observations** once the overlap is counted.
2. **The one specification with full effective d.o.f.** — differenced, contemporaneous gap — is
   significant on the **posted-Standard** vintage (−0.0041, t −2.12, n=131) and **not** on the
   discounted vintage this same session adopts (−0.0026, t −1.60, n=86).

The significant estimate lives on the series being retired. Same shape as the XM-T1 lesson:
re-run the headline coefficient on the right basis first. Identifying this properly needs an
**expected-gap instrument — the same instrument the register already owes for `chi_i10y_pv`**
(§1.-21 "STILL OWED"). Do the two together.

### XM-F4 — ECB-MC eq (49) on the corporate legs: confirmed non-transferable

Re-tested against the forward-average gap (S5), which `estimate_nfc_accelerator.m` (2026-07)
never used. AU corporate spreads load the **contemporaneous** gap **positively** (A-rated
+0.0684, t +2.74 — now significant, where the 2026-07 run had t~1.7), i.e. wrong-signed for an
accelerator; the forward-average variants are insignificant and sign-unstable. **ECB-MC eq (49)
does not transfer to the AU corporate legs.** AUSPAC's leverage-based channel stands unchanged.

### Not testable — disclosed, not imposed

- **Deposit spread** (`spread_dep` = −0.15, constant; `omega_dep`/`rho_dep` also unestimated):
  no AU retail deposit-rate series in the repo. RBA F4 is absent; `DATA_DICTIONARY` row 177
  records that `i_dep` is synthesised in-model with no source file. **Pulling RBA F4 is the
  prerequisite** for ever estimating this leg.
- **Cost-of-equity spread** (`s_COE`, pure AR): no AU COE series; ECB-MC infers theirs from a
  Hasia–Fuller dividend-discount model. `s_COE` carries `w_COE`=0.5, the largest WACC weight, so
  an unestimated cyclical loading there would move the investment user cost on no AU evidence.

---

## 4. Behavioural consequences — and their attribution

Attribution run (parameters only, so `T`/`R` rebuilt from `M_.params` without recompiling):

| | HEAD | mortgage only | `beta1_tp` only | ADOPTED |
|---|---|---|---|---|
| `eps_g` → `s_gap` | −0.2498 @Q12 | −0.2500 @Q12 | −0.0914 @Q14 | −0.0914 @Q14 |
| `eps_pQ_nm` → `dln_ib` | −0.1921 @Q4 | −0.1921 @Q4 | **+0.1932 @Q9** | **+0.1932 @Q9** |
| `eps_i` → `s_gap` | +0.9444 @Q19 | +0.9444 @Q19 | +0.7454 @Q20 | +0.7448 @Q20 |

**Every material move is 100% `beta1_tp`.** The mortgage vintage correction is behaviourally
near-inert (4th decimal) — which is itself the reassuring result: the bad vintage was
distorting *provenance and the uncertainty fan*, not the IRFs.

⚠ **A published IRF changed sign.** `eps_pQ_nm` → `dln_ib` goes from −0.275% @Q4 to +0.277%
@Q9. Mechanism: with `beta1_tp`=1 the cost-push shock's output-gap effect raised the term
premium → long rate → WACC, and that user-cost rise dominated; with it gone, the surviving
effect (higher output price raises the marginal return to capital) flips the sign. Recorded
in S11 prose, not buried.

Other moves: VAR monetary trough −0.5123 → −0.5192 (1.3% deeper), HYBRID −0.5248 → −0.5267,
MCE −0.4925 → −0.5031; `i_10y` trough −0.091 @Q7 → −0.081 @Q5 (curve inverts slightly less,
slightly sooner); commodity → `ph_gap` +0.860 → +0.926 and `wealth_gap` +0.732 → +0.835
(housing/wealth respond more now that `i_lh` is fully cash-anchored).

⚠ **MCE nominal headroom worsens**: `pi_au` −0.1081 → −0.1127 against the 0.15 wall, headroom
27.9% → 24.9%. Disclosed, not blocking.

### ⚠ A near-miss worth recording

The re-pin made `pi_c`'s reported monetary peak flip from **+0.0565 %/q @Q16** (the late
FX-driven reflation hump flagged as a NEW OPEN item in commit `48f26ef4`) to **−0.0540 %/q
@Q6**. Read off the pin diff alone that looks like the open item closed. **It did not.**
Direct measurement of the whole path (probe validated against the pin: Q4 = −0.04500, exact)
gives trough −0.0540 @Q6 and hump **+0.0531 @Q16** — the hump shrank ~6%, and only *which
extremum is larger in absolute value* flipped. The open item stands.

---

## 5. Two guards were broken; both fixed

1. **`repin_irf.m`'s regime-ordering guard was dead.** It tested `VAR < MCE < HYBRID`, an
   ordering the model has not had since the 2026-08-08 theta-zero closure made MCE the
   *shallowest* regime (§11.1, ratified). The `*** ORDERING CHANGED ***` banner is **present in
   the committed 2026-08-09 pin file** — at least two promotion cycles read it and moved on.
   Restated against what §11.1 actually ruled: MCE shallowest is asserted; the VAR/HYBRID rank
   is unruled and now reported as informational rather than collapsed into the same alarm.

2. **The C18 fan would have been thrown off-centre.** `irf_uncertainty_bands.m` draws
   `omega_lh` with baseline read *live* from `M_.params` but a **literal cap of 0.99**. With
   `omega_lh` = 1.0 every draw would have been clamped below the production value — precisely
   the off-centre-fan defect the 2026-07-25 live-baseline fix was introduced to remove.
   `omega_lh` is now **imposed at its boundary**, so it carries no estimation uncertainty and is
   **removed from the draw list** (disclosed: the fan no longer spans mortgage-anchor
   composition). `rho_lh`'s SE updated 0.0387 → **0.0690** (the HAC SE on the corrected vintage,
   ~1.8× wider), so the fan's mortgage leg *widens* despite one parameter leaving.

---

## 6. Gate battery

| leg | result |
|---|---|
| `check_bk_var` (REGIME=0) | **PASS** incl. all six non-monetary shocks |
| `check_bk` (HYBRID) | **PASS** after re-pin |
| `DYN_FLAGS="-DREGIME=1" check_bk` (full-MCE) | **PASS** after re-pin |
| eigen re-pin | R2 1.090795502 → **1.090934522** (+1.27e-04); R1 2.221362724 → **2.221333849** (−1.30e-05). `bk_ok` holds in both (n_exp==nsfwrd = 3 and 11) — determinacy untouched |
| `check_gn_residuals` | identity **PASS**, max deviation 1.11e-16 |
| C21 fragility register | at baseline — only the by-design `alpha_c_r` hazard rows FAIL |
| `repin_irf` + `derive_nominal_pins` + `derive_supply_pins` | **PASS** (4/4 nominal, supply all OK) |
| `irf_uncertainty_bands` (C18) | **PASS**, pin inside 16–84 band at p55 |
| Check E structural claims | **PASS** (3 claims) |
| Check F paper-vs-pin | **PASS** after 26 citation updates |
| Check I dimensions | **PASS** 39/39 |
| Appendix C/D | **PASS** 9/9 after regeneration (4.4 correctly caught all four changed parameters) |
| Appendix B | **PASS** 387 entries, 386/386 covered |
| `find_dead_names` | 0 dead params / endo / exo |
| RDP build | **PASS** (`main.pdf`, 1.74 MiB) |
| **Tier-3 sync** | **OWED AT COMMIT** — refuses on a dirty tree by design |

---

## 7. Owed next

- **The expected-gap instrument** (survey unemployment/output-gap expectations). It now
  discharges *two* items: `chi_i10y_pv`=4.00 (register §1.-21) and XM-F3's mortgage-spread
  cyclicality. Do them in one pass.
- **Pull RBA F4** (retail deposit rates) — the precondition for estimating `i_dep`'s three
  unestimated parameters and for ECB-MC eq (49)'s deposit leg.
- **`fwstock_gap` revaluation reads the policy rate.** ECB-MC eq (52)'s `REV` is a
  portfolio-weighted function of the **long rate, corporate bond yield and cost of equity**.
  Wealth-block scope, not touched here.
- **`cp_gap` has no expected-gap or growth-volatility leg** (ECB-MC `DE_CP_10Y` has both).
  Its debt/deficit legs are already ECB-imposed against AU insignificance
  (`results_sovereign_premium.txt`: data-rejected), so adding a third un-estimated leg would
  compound that. Documented, not adopted.
- **Two S11 monetary-IRF numbers are unpinned** (`dln_ib` −0.265 @Q4, `ph_gap` −1.274 @Q7) and
  sit on the Check F allowlist as known debt. Measured this session at −0.2154 @Q3 and −1.2888
  @Q8 — i.e. **stale from an earlier vintage, and essentially unmoved by this change** (−0.2141
  → −0.2154, −1.2877 → −1.2888). Pre-existing; owed a pin line, not a rewrite.
- **WACC weights are still France's** (F3, unruled) — `w_COE`/`w_LB_firms`/`w_BBB` = 0.5/0.3/0.2
  transplanted from FR-BDF eq (98). The ABS 5232 Table 34 pull recipe is in `P6_LEDGER.md`.
- **F4 policy-rule speed limit: CLOSED NEGATIVE** — do not re-chase (HAC significance dies once
  2020–22 enters in any form; `P5_ADJUDICATION`).

## Artefacts

- `data/pac_blocks/estimate_financial_block_xm.m` → `results_financial_block_xm.txt` (S1–S5)
- `dynare/au_pac.mod`: parameter blocks + comment blocks at `i_lh`, `s_COE`, `i_dep`
- `dynare/gates/check_bk.m` (re-pin + history), `dynare/pins/repin_irf.m` (ordering guard),
  `dynare/pins/irf_uncertainty_bands.m` (draw list)
- RDP: `S08`, `S09`, `S10`, `S11`, `S01`, `S04`, `tables/tab_belief_rate.tex`, appendix regen
