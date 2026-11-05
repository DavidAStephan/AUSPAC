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

## Addendum A (2026-11-05, ruling R410, register §1.-1132): the control re-taken, the landing battery RXL1, a D3 KILL; NOT LANDED
**The re-take** (`tools/apply_R410.py`, PREREG Addendum A, fixed before the run). Plant 2 is row 7.5(i)'s superseded lead terminal `'flat'`, seeded from the T* control.
- On the RX1 clone it reads **v2 3.01e-02**, against plant 1's 1.27e-03, so the control **FIRES** at the unchanged 3e-3 bar. The PF token reads **WALLS MISS**, as on the record (`evidence/r410/`).
- No bar was moved.

**Live landing** (`tools/rx_land.sh`, `evidence/rx1_land/`):
- apply RX1 + R410; pilot ALL PASS; joint blob 430466c6a0cb, 0 diff lines against the screened clone;
- Check RC PASS;
- battery **RXL1** (landing tier, key eb902b82, 09:58–11:56, paging at swap 4.2–4.7 GB).

**Every D-row read** (`evidence/rx1_land/RXL1_three_regime.txt`):
- **D0 PASS: every LR wall passes in every regime.** The record had D0 OPEN on one pinned R96 row.
- D1 PASS.
- D2′ PASS (0 implausible).
- **D3 FAIL (KILL): one newly lost sign.** MCE `eps_tot_perm/dwelling_investment_pct`, class AGREE−: +0.0686 at Q3, against the record's −0.0922 at Q10.
- D4 ordering DISCLOSED, anticipation PASS.
- D5 PASS (every open wall ratcheted).

**The guard sweep: 30/43.** The 13 non-PASS are the post-landing regeneration set: Check W refreeze; Check U and V; PV-TAB; DN; KL; DD-DESC; TT; S10T; RDP-H; SCN (the landing examples); IOA and SEC (the sector probe).

**The D3 cell, read.** The MCE response is two-lobed on both models:
- the early positive lobe is +0.048 at Q2 on the record and +0.069 at Q3 on RX1;
- the later negative lobe is −0.092 on the record and below 0.069 in magnitude on RX1 (the class table keeps no per-quarter path).

D3 scores the larger lobe, so the sign flipped. R0 and HY keep the class sign (−0.073 and −0.072). Every value is under 0.1 %. `[inferred]` The shift is in the expected-inflation path the dwelling real rate reads (row DW1). Under RX1 the nominal rate moves with the inflation differential instead of closing a PPP gap, so the MCE disinflation that drove the negative lobe is smaller. Not traced.

**Outcome.** A D3 kill is a battery kill, so **RX1 is NOT LANDED**.
- The tracked tree was restored from HEAD.
- The gitignored state was rebuilt at the record (`tools/rx_revert.sh`, `evidence/rx1_revert/`).
- `auspac/ledger/RXL1.done` is kept as the record of the kill, as for BCUL1.

**For the principal (owed):**
- **(i)** Rule the MCE dwelling cell a standing D3 row: pinned and disclosed as a two-lobed response whose early lobe is now the larger, under 0.1 %, with R0 and HY keeping the sign. Then land RX1 on RXL1's measurement (same model, same key) and do the post-landing regeneration.
- **(ii)** Keep RX1 filed.

## Addendum B (2026-11-05, ruling R411, register §1.-1133): RX1 LANDED on RXL2, with the D3 cell standing
**The principal, on Addendum A's choice:** "(i)".

**The landing** (`tools/rx_land2.sh`, `evidence/rx1_land2/`):
- A fresh battery, because RXL1's PF and monetary reports had been overwritten by the revert.
- Re-applied RX1 + R410; pilot ALL PASS; live joint **430466c6a0cb** (= RXL1's, 0 diff lines against the screened clone); Check RC PASS.
- Battery **RXL2** (landing tier, key 7458ec6f): every D-row as RXL1's.

**The D-rows:**
- **D0 PASS in every regime.** The record's pinned MCE eps_g/AU_G row HEALED; lr_pin re-pinned with 0 open, 993 rows.
- D1 PASS.
- **D2 inside counts 20/21/19 → 16/19/18.** Two NEW beyond-2× cells, both MCE eps_s (the policy rate and unemployment), from the larger exchange-rate response. D2 is a disclosure ratchet, so these are re-pinned.
- D2′ PASS.
- **D3: the one KILL on RXL1 and RXL2 is MCE eps_tot_perm/dwelling_investment_pct, now STANDING by R411.**
  - `--repin` also recorded, by the scoreboard's own standing rules: MCE eps_pQ_nm/gdp_pct (R77 lead lobe agrees, −0.022); R0 and HY eps_wdr/policy_rate_ann_pp (R50 lobe crossings, ±0.013); HY eps_tot_perm/policy_rate REGAINED.
  - After the re-pin the scoreboard reads **EXIT CONDITION MET, D0–D5 PASS**.
- D4 disclosed, anticipation PASS.
- D5 PASS: W3e the standing miss; the control FIRES on plant 2.

**Hand acts:**
- **Check W:** drift captured (`evidence/rx1_land2/check_W_drift_before_refreeze.txt`); parity re-frozen with `--refreeze --register="§1.-1133 R411"`.
- **Check V:** `au_s_mom` pinned ESTIMATED in provenance_pin.txt.
- **PV-TAB:** `au_s_mom` classed ESTIMATED-AU in make_provenance_table.py (EST_NAMES); UNCLASSIFIED 44 = pin.
- **Check U:** README §6.2 re-quoted. Business investment −0.3799 → −0.3932, GDP −0.2679 → −0.3181, parity-1 39.26 → 40.19 %.
- **Check DN:** disclosures 3, 11, 12 and 18 re-quoted. Their claims changed: the monetary CPI trough is now INSIDE the RBA band in all three regimes (−0.138 / −0.148 / −0.145); monetary consumption is just outside the class band in R0 (−0.302); the 10-year rate is inside the class band in HY.
- **Disclosures 14 and 47** rewritten; **disclosure 51** (RX1) added.
- KL, DD-DESC, TT, S10T and RDP-H regenerated.
- SEC and IOA PASS (sector probe re-run).
- The landing examples re-run (`evidence/rx1_post/`).
- The parameter count is unchanged at 786 (`au_s_mom` in, `au_lambda_ppp` out), so Check I needs nothing.
- Amendment 63 written.

**Owed (T3):**
- the PHASE example set;
- the full comparator re-run (the Glance page; MCE and HY on the exchange-rate arms);
- the comparator's unpinned held-gap arms re-derived for momentum;
- the paper prose (R404).

## Addendum C (2026-11-05): the exchange-rate CPI pass-through and the small cost push, diagnosed on the RX1 record (no model change)
Evidence: `evidence/glance_reread/` (`fam_new.txt`, `pt_cp_decomp.txt`, `pc_erpt_t0.txt`); tools `pt_cp_decomp.py` (comparator dumps, R0) and `pc_erpt_t0.py` (history).

**1. Exchange-rate CPI pass-through (FR-BDF 2026 arm, 4.2×).**
- **The border stage is in line.** Import prices fall −5.7 % on impact and −7.1 % by Q3, about 0.7 of the 10 % (RBA Bulletin 2011: about 0.8).
- **The consumer stage is too deep and too fast.**
  - The CPI level falls −1.9 % by Q5 and −2.6 % by Q9, against the RBA's about −1 % over up to three years.
  - Year-ended CPI at the peak (Q5, −1.47 pp) is core −1.17, food −0.18 and energy −0.10.
  - Core is the consumption deflator. Its import leg (−0.42 at impact) is repeated by the ported persistence 0.661. Value-added prices add −0.33 and −0.27 a quarter, because the rule is off and GDP falls 2 %.
- **On the dd history** (Newey–West):
  - The consumption-deflator law's import weight relative to value added is **0.207 (se 0.088), equal to the ported 0.216 (t −0.1)**.
  - But both cost legs are small: VA +0.095 and imports +0.032 a quarter, with an own lag of 0.29 and a constant carrying about 58 % of mean inflation.
  - The reduced-form consumer pass-through on E_L is **0.049 (se 0.025)** per unit.
- **So the excess comes from the law's FORM, not from the import weight.** The model passes both cost legs through fully and fast, with no anchor share, while the data's consumer inflation is largely anchored. This confirms §4 4.8's diagnosis (front-loaded, and the data dispute the level), now on the dd model's own data.
- **A remedy is a specification row, not a parameter.** An anchored law, `PI_C = ρ·PI_C(−1) + a·AU_PIBAR + (1−ρ−a)·[cost legs] + ECM`, keeps level homogeneity through the ECM, with a ≈ 0.6 on the history.
  - ⚠ It would also weaken the VA → CPI pass-through. The cost-push CPI response is already half FR-BDF's (+0.59 against +1.26 pp), so that would widen the cost-push gap.

**2. The small cost push (ECB-BASE D.9 arm, GDP 0.26×).**
- **The trade channel now matches ECB-BASE.** ECB-BASE's own nominal rate depreciates (−0.59 %) and its exports rise (+0.11). AUSPAC depreciates +0.78 % on impact with the real rate about flat, and exports rise +0.03.
- **Before RX1 the 0.82× came from exports falling the wrong way.**
- **What is small is domestic demand:**
  - real disposable income −0.002 % and the real wage −0.007 (wage inflation +0.08 the next quarter catches up with CPI);
  - consumption −0.07 against −0.21;
  - the policy rate +0.036 %/q at its peak (+0.14 pp annualised) against ECB-BASE's +0.37, and the 10-year rate about 0 against +0.10;
  - investment −0.10 to −0.15 against −0.53.
- **The causes sit in ruled parts of the model:**
  - consumer prices pass the VA shock through only 0.26 on impact;
  - wages index to CPI;
  - the policy rule's smoothing is R384's.
- None is an exchange-rate property; RX1 only exposed them.
- The FR-BDF arm (NEER pinned, rule off) is GDP −0.21 against −0.47: exports −0.38 against −0.92 (AUSPAC's real appreciation is transitory) and dwelling investment −0.04 against −0.76.

**Nothing is changed by this addendum.**
