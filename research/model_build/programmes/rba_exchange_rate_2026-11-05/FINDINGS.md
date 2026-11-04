<!-- model-sha1: 668810a0e826f43a5692582a437a73ab352459af | written: 2026-11-05 -->
# Programme RX, row RX1: findings (ruling R409, register §1.-1131)

Prereg `PREREG_RX1.md` (bars fixed before every run). Apply `tools/apply_RX1.py`; chain `tools/rx_chain.sh`; evidence `evidence/rx1/`.

**Outcome.**
- RX1 is BUILT on a clone and passes every Tier 0 bar, including the row's purpose: the FR-BDF 2026 exchange-rate arm now reverts.
- The row screen **STOPS at S6**: the PF gates read **VOID**, not the record's WALLS MISS, because the W3E-R planted control no longer fires on the RX1 model (v2 1.27e-03 against its 3e-3 bar; the record's fires at 9.64e-03).
- Moving that bar after the result is the principal's act (R407 set it on 2026-11-04). **Nothing lands; the live model is unchanged (record 668810a0e826).**

## 1. What RX1 is: the RBA error-correction model in the dd form `[stated]`
The total real exchange rate is q = `AU_S_GAP` + `AU_S_BAR` (PERCENT, + = depreciation).
- **E1, history.** `AU_S_GAP`'s history is the F15 real TWI **net of** `AU_S_BAR` (option (i), IRD1c). Control RX-C1 holds the identity to 1.8e-15 on 134 quarters. The gap's sd is 10.8 (16.6 for the whole rate); the launch gap is −18.6 (−22.5 for the whole rate).
- **E2, the gap law** is the RBA ECM, term for term: `dq = −(1−0.775)(q − AU_S_BAR)(−1) + dAU_S_BAR + au_s_mom·dq(−1) + legs`.
  - The speed 0.225/q is R273's ruled 0.775, equal to the RBA's γ −0.22.
  - The long run is `AU_S_BAR` (θ 0.214, ruled).
  - The momentum term, the RBA's α1·ΔRTWI(t−1), is **estimated at +0.2075, Newey–West t 2.83**, with ρ imposed.
- **E3, one real exchange rate.** `dAU_E_L = dq + dAU_PQ_NM_CYC − dAU_PCM_F_L + res`, and `au_lambda_ppp` is retired. Bar (t1) on every arm: the clone's total and price-deflated real rates coincide to 1e-10, while the record's part by up to 6.1 pp.

The clone pilot gate is ALL PASS and Check RC passes. Clone joint blob 430466c6a0cb.

## 2. The Tier 0 bars (`evidence/rx1/rx_t0.txt`, token RX T0 BARS: PASS)
| bar | record | RX1 clone |
|---|---|---|
| (t1) total = PPP real, Q1–40 | parts 0.07–6.1 pp | 1e-10 ✓ |
| (t2) own FX shock held 8q, GDP Q40/peak | 0.06 | 0.02 ✓ |
| **(t3) FR-BDF 2026 FX arm, NEER pinned (neerw), GDP Q40/peak** | **0.58** (−1.40 at Q40) | **0.13** (−0.26) ✓ |
| **(t3) exports Q40/peak** | **0.66** (−3.92) | **0.10** (−0.46) ✓ |
| (t4) monetary FX sign wall | PASS | PASS ✓ |
| (t5) launch path: GDP/consumption by Q12 ≤ 1 %, imports ≤ 3 % | — | −0.60 / −0.15 / +1.27 ✓ |

On the comparator arm:
- the total real rate is +0.28 at Q40, against the record's +12.5;
- the GDP trough is −2.00 against −2.42;
- consumption at Q40 is −0.56 against −1.54.

The ECB-MC 16-quarter arm reverts too: GDP −0.07 at Q40, against the record's +0.50 overshoot.

## 3. The screen (`evidence/rx1/screen.log`)
- **S3** Check RC PASS.
- **S5** R0 LR mini: 188 PASS, **0 FAIL**.
- **S4** R0 panel against the record: 6 sign changes, 4 cells leaving their band, 87 moves over 208 cells. These are warnings and are disclosed here:
  - the own exchange-rate shock is larger (GDP −1.18 → −1.56, exports −2.87 → −3.62, imports out of band). This is the momentum term;
  - monetary GDP −0.28 → −0.32, with consumption −0.292 → −0.302 now just outside its band, and the real appreciation −0.50 → −0.58;
  - **cost push: exports −0.18 → +0.05 and imports +0.15 → −0.06 change sign**, because the nominal rate now depreciates with domestic inflation;
  - the other three sign changes are tiny: the term-premium real rate and the world-demand policy rate (±0.01), and the consumption-shock real rate.
- **S6** PF gates **VOID**. W2 PASS, as on the record. W3e is the standing open miss (R404): consumption ρ 0.99345 / 0.99130, against the record's 0.99394. What changed is the R365/R407 planted control: "UIP-PV 0 pin in the T* permanent", v2 1.27e-03, **DOES NOT FIRE**.
  - `[inferred]` Under RX1 a wedge in the interest-parity PV no longer leaves a lasting footprint: the gap carries it, the gap reverts, and the price-deflated rate no longer parts from it. So the plant lost power, not the model.

## 4. Also found (instrument)
- **`comparator_arms_probe.m`** hard-coded the record's nominal law. Its NEER pin divided by `au_lambda_ppp`, and its exogenised variants zeroed the gap law by name.
  - Both now read the model: the identity-form pin when the model has no `au_lambda_ppp`, and `au_s_mom` zeroed and filtered when present.
  - On the record nothing changes (the λ branch is the old code; with no `au_s_mom` the filter is the old one).
- **Arms that impose a held gap path with ρ alone overshoot under momentum.** The unpinned `fx_10pct_8q_ruleoff` reaches +12.9 % at Q4 instead of 10 %, and rx_t0's own `eps_s_8q` reaches −11.8. If RX1 lands, those paths need re-deriving with the momentum term.
- **The launch wedge.** The clone's no-shock nominal rate ends 6.7 % stronger than the record's by Q200, with exports −3.3 % and GDP −1.3 %. The launch gap between the price-deflated real rate and F15 (about −7, the IRD1c remainder) is held by the identity. The record's PPP correction closed it over time.

## 5. For the principal (ruling owed)
RX1 is ready to land except for one control. The choices:
- **(a)** Re-take the W3E-R planted control for the RX1 model, as R407 did, calibrating the bar on the control: either a plant that keeps its power when the two real rates are one, or the bar re-set on the RX1 plant (1.27e-3). Then land: pilot, battery RXL1 (`tools/rx_land.sh`), and every D-row read.
- **(b)** Leave RX1 filed and keep the record.

The measurement is complete either way. The landing chain is written, but without (a) the battery's PF leg would read the same VOID.
