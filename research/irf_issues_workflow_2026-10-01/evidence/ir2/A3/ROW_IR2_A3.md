<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-06 (IR2.A3, Tier 0, scratch only; nothing built) -->
# ROW IR2.A3 (M3) — the forward-regime exchange rate: no impact jump; nominal depreciation with a positive rate gap

Evidence here: `terms_MCE_AU_S_GAP.txt`, `terms_MCE_AU_PV_I_UIP.txt`, `terms_MCE_AU_PV_ANCHOR_UIP.txt`, `terms_MCE_AU_E_L.txt`, `dev_MCE.txt`
(dump `evidence/probe/a12f_base`, `mon_100bp`, MCE; every identity residual ≤ 2.1e-14). The HY law is form-identical
(`consumption_joint_hyb` :2305/:2361).

## 1. The finding on the IR1 instrument `[stated]`
`mon_100bp`: nominal FX (+ = appreciation) +0.267 @0 (MCE) / +0.244 (HY), peak +0.62 @4 / +0.56; −0.11 @30 (MCE) while the policy rate is
still +0.20. Papers: +2.45 at impact (REBASE UIP-MCE), +1.48 (FR-BDF 2026 MCE/Hybrid), −3.08 (FR-BDF 6.2.5 hybrid easing).

## 2. Equations (forward regimes)
`AU_S_GAP = 0.775·AU_S_GAP(−1) − 100·au_s_uip·AU_PV_I_UIP − au_s_tot·(PCOM − PCOM_BAR) + au_s_pi·(π − π_US) − 100·au_s_nfa·(NFA − NFA_BAR)(−1) + res`;
`AU_PV_I_UIP = 0.08·(i_gap − i_US gap − AU_PV_ANCHOR_UIP) + 0.92·AU_PV_I_UIP(+1)` (a discounted forward sum);
`AU_PV_ANCHOR_UIP = 0.995·(−1) + 0.005·(i_gap − i_US gap)`; `AU_E_L = E_L(−1) + ΔS_GAP + ΔS_BAR − λ_ppp·(PCM_AUD − PQ_NM_CYC − S_BAR)(−1)`.
`au_s_uip` = 0.0185, `au_s_rho` = 0.775 (both literals; production's `alpha_s_uip` = 0.0185, `archive/au_pac.mod:1281`).

## 3. Decomposition (MCE) `[stated]`
- **Impact:** `AU_S_GAP` −0.267 = UIP leg **−0.256** (= 1.85 × PV 0.138) + inflation leg −0.011; nothing else. A textbook UIP jump for this
  rate path (Σ i_gap ≈ 0.25/(1−0.95)) would be ≈ −5: the impact is set by the UIP loading 1.85 on a PV with weight 0.08/q.
- **Build-up:** the persistence term carries the gap to −0.78 @4–8 (ρ·S(−1) −0.55..−0.62); the UIP leg decays with the rate.
- **NFA** +0.001..+0.014, **ToT** 0, **UIP anchor** ≤ 0.017 by h = 40 (×0.08×1.85 ⇒ negligible).
- **The late depreciation is NOMINAL only:** the real gap stays appreciated (−0.107 @30) while `AU_E_L` turns to depreciation from h ≈ 16
  (+0.12 @40). `AU_E_L` − `AU_S_GAP` is the CUMULATED PPP correction: the early nominal appreciation makes foreign prices in AUD cheap
  relative to the domestic level, so −λ_ppp·(PCM_AUD − PQ_NM_CYC) adds a depreciation drift each quarter (+0.12 by h = 40 against a real gap of
  0.00) — the M19 family (state vs price-based rate) and the M2 price-level round trip feeding the nominal rate.

## 4. Hypotheses `[inferred from the exact decomposition]`
H3-a (small UIP loading on a discounted PV) carries the impact: CONFIRMED. H3-b (ρ_s) builds the peak and cannot create an impact jump:
CONFIRMED as the build, not the damping. H3-c (NFA) negligible: REJECTED. The "depreciation while the rate gap is positive" is the PPP
cumulation in the nominal rate, not a UIP failure: the real gap never depreciates while the rate gap is positive. No switch run was
needed: the decomposition is an exact identity, so switches would restate it.

## 5. Rulings and history that bound it (grep the object) `[stated]`
- **`alpha_s_uip` = 0.0185 is CALIBRATED-DISCLOSED** in the frozen reference (`archive/au_pac.mod:1281-1290`, ll register 1.-61: "No AU
  FX-response comparator band exists to estimate against, so re-deriving the value would be tuning to taste -- the doctrine forbids it …
  re-open only with a new identification"). Inherited by the twin's port (§1.-415).
- **The reference also carries `alpha_s_rlong` = 0.02** (a lagged real long-rate differential, `au_pac.mod:1245, :2893`); its port to
  the twin (row 8.3) **met its FX class exit and was REVERTED on two walls** (§1.-417: the HY baseline no longer solved; the MCE policy rate
  lost its class sign on `eps_s`); §1.-418 found production's own copy amplifies the monetary FX response 2.07×. The reference's forward
  responses were −1.45 (HY) / −1.73 (MCE) per 100 bp against the twin's peak +0.62 (MCE): part of the gap is that missing leg.

## 6. Reference convention
ECB-(RE)BASE's UIP-MCE variants jump +2.45 (full UIP); FR-BDF 2026 +1.48; ECB-BASE (backward) +0.64 @0 → +1.74 @8. The twin's
forward FX sits below the backward ECB-BASE line.

## 7. Candidate menu for IR3.A
| candidate | kind | touches | note |
|---|---|---|---|
| (a) disclose: "a 100 bp tightening appreciates the AUD 0.27 % on impact, 0.62 % at the peak (MCE); the nominal rate drifts to a small depreciation after h ≈ 16 through the PPP correction while the real gap stays appreciated" | disclosure | none | numbers above |
| (b) re-identify `au_s_uip` | estimate | the ll ruling 1.-61 ("re-open only with a new identification") | needs an identification strategy (none on record); the comparator bands are warnings and cannot be the target |
| (c) re-port `alpha_s_rlong` | specification (port) | §1.-417's revert (two walls) | would have to clear the HY-baseline and MCE-sign walls that killed row 8.3 |

**Recommendation:** (a). (b) and (c) only on the principal's initiative, each naming what it reopens.
