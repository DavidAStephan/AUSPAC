<!-- model-sha1: 4bc3108374265e8e011e04e33a209db5669aad59 | written: 2026-10-15 -->
# PREREG SP.F B1 — the PAYG gap through the present value of after-tax income (R229)

Written 2026-10-15 before any clone run. Record 4bc310837426 (SPEL1). The principal (R229): "B1: full FR-BDF form". Stage A: §1.-831.

## The change (`apply_SP_F.py`, `data/build_household_tax_rate.py`)

- History: the PAYG (personal income tax) gap is the OBSERVED household income-tax rate on COE (ABS 5206 SA), as a deviation from its 1995Q1+
  mean, replacing the synthetic recursion. The law's persistence and output-gap loading are ESTIMATED in the block each vintage, adopted iff
  |t| ≥ 1.96 (stage A: ρ 0.775 adopted; α insignificant → the ported 0.05 stands).
- Target: the separate contemporaneous term au_c_tw_tau·τ_t leaves the live target; the live target reads au_c_pvtax·τ_{t−1}, with
  au_c_pvtax = −0.70 × the PV weight of τ under its belief law ((1−β_c)ρ/(1−β_c ρ), the AU_PV_YH formula; ≈ −0.103 at ρ 0.775), DERIVED and
  asserted. The belief weight au_c_tw_tau = −0.70 (after-tax scale, labour income taxed), mirroring the income ratio (belief weight 1, live
  PV). The expectation is re-minted by the pilot. A temporary tax change is discounted by its persistence; a permanent one carries −0.70.
- **C1 expected:** parameters +1 (au_c_pvtax); var and varexo unchanged.

## Bars (R0, `tools/sp_d_knockout.m` control row on the clone; control = `evidence/sp_f/t0_record.txt`)

| # | cell | record | bar |
|---|---|---|---|
| P1 purpose | the block report: history = observed, ρ estimated, au_c_tw_tau −0.70, au_c_pvtax < 0 asserted | synthetic, 0.92, −0.2387 | all four hold (the record fails) |
| P2 | eps_tax (PAYG gap +1 pp) consumption peak | −0.046 @Q4 | ≤ 0 and |·| ≤ 0.50 |
| P3 | eps_i consumption / GDP | −0.267 / −0.352 | [−0.35, −0.15] / [−0.45, −0.25] |
| P4 | eps_g GDP | 1.150 | 1.15 ± 0.10 |
| P5 | eps_s consumption / eps_tot_perm consumption | +0.109 / +0.521 | [−0.20, +0.25] / ≥ +0.24 |

## Kill clauses and battery (lean, as SP.E)

Clone: pilot ALL PASS, C1, Check RC, the bars, the mini (no new LR failure) — any miss ⇒ STOP. Live: pilot, recalibration, ONE landing battery:
D0 new failure, D2′, D3, D4 anticipation, D5 ⇒ REVERT. Then the landing examples. No sentinel, no PHASE set.
⚠ Disclosed in advance: the launch tax gap is about +0.025 (2026Q2), so the launch target falls about 0.26 % through au_c_pvtax; the fiscal
block's revenue and the after-tax labour-income gap read the same, now observed and ~10× more volatile, history (their history residuals move).

## §2 — v2 (R230, 2026-10-15), after the v1 clone STOPPED (§1.-833)

v1 put the after-tax scale −0.70 on the BELIEF target and a tax rise raised consumption (P2 missed); the mini had one new R0 LR row (AU_KB_NM
+0.0508). v2: the belief weight au_c_tw_tau EQUALS the live loading au_c_pvtax (−0.70 × the PV weight ≈ −0.103), so the expectation forecasts the
same present-value term. Everything else, the bars and the kill clauses unchanged; the v1 R0 LR row must not appear (a new mini failure is a STOP).

## §3 — v3 (R231, 2026-10-15), after the v2 clone STOPPED on P2 (§1.-835)

v2: consistent PV form, a temporary tax rise still lifted consumption +0.022 % (the PAC expectation of the tax's reversal outweighs the slow EC; the
references' short-run tax effect comes from current-income channels). v3 adds: the host's wage-bill leg alpha_c_wb·Δ reads AFTER-tax labour income
AU_WT_H_REAL_GAP (= AU_WB_L + au_alpha_wth_payg·τ(−1) + res) instead of pre-tax AU_WB_L — ECB-BASE's hand-to-mouth channel on disposable labour
income. **C1 expected:** still exactly au_c_pvtax added. Bars and kill clauses unchanged (P2: the tax-shock consumption peak ≤ 0).
