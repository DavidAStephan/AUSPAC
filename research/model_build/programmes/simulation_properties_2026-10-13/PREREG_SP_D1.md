<!-- model-sha1: 24b23076597f80ac426e648d4498d967cf509559 | repo-head: d98c878a | flags:  | written: 2026-10-14 -->
# PREREG SP.D1 — government spending out of households' permanent income (R217)

Written 2026-10-14 BEFORE any clone run. Record: joint blob 24b23076597f (SPCL1). Rulings R217 (drop G from permanent income) and R218
(the host speeds by a proper PAC NLS first, Tier 0; it follows this row, on the record this row leaves). Register §1.-816.

## The change

`AU_HH_YPOT = exp(AU_YSTAR_L)·(1 − φ_fo·w_qn_m·(e^q − 1)) − w_nm_g·AU_G` loses its `− w_nm_g·AU_G` term, and the parameter `w_nm_g`
(read ONLY by this equation; `au_w_nm_g`, the government-output weight in supply and fiscal, is a different parameter and stays) is
removed from the block (`blocks/consumption.mod`, its declaration and initial value; `blocks/consumption.m`, the port, the history law,
the retired-law control and the report lines). Permanent income becomes private potential income net of the foreign-owned mining share
only, the FR-BDF / ECB-BASE form (neither nets government's own output). The target constant `au_consumption_tar_const` is re-estimated by
the pilot as every vintage (it absorbs the level: the base rises by w_nm_g·G ≈ 13 % of potential).

**Evidence carried (the test a ruling that reverses a landed port must carry):** P52 (§1.-141) brought this term from the frozen reference;
its concern (§1.-140(3)) was SIGN: on labour income a G boom RAISED the target. Here the base stays potential output, so a G boom does not
raise it: the R0 knock-out (the G term switched off, `evidence/sp_d/sp_d_knockout_g.txt`) keeps the eps_g consumption peak NEGATIVE (−0.119 @Q15).
AU data (SP.D part 3, H5, exploratory): G/YPOT coefficient +0.52..+1.05 against the model's 0.

## Predictions and bars (R0 cells measured by `tools/sp_d_knockout.m` control row on the clone; control = the live record)

| # | cell | control (record) | T0 knock-out | bar |
|---|---|---|---|---|
| P1 purpose | eps_g consumption peak | −0.549 @Q14 | −0.119 @Q15 | in [−0.25, −0.03], and ≤ 0 (P52's sign) — the control FAILS this bar |
| P2 | eps_i consumption peak | −0.306 @Q16 | −0.293 @Q21 | within ±0.06 of the control |
| P3 | eps_tot_perm consumption peak | +0.675 @Q21 | +0.573 @Q24 | in [+0.45, +0.75] |
| P4 | eps_g GDP peak | +1.150 | +1.150 | within ±0.10 |
| P5 | eps_i GDP peak / u peak | −0.378 / +0.065 | −0.374 / +0.062 | within ±0.05 / ±0.02 |

The knock-out did not re-estimate the target constant or recalibrate; the clone does both, so the cells may differ from the T0 column by
the launch-gap change. That is why each bar is a band, not a point.

## Kill clauses (the standard landing chain)

Pilot gate not ALL PASS; C1 (declaration diff) shows anything but the removal of `w_nm_g` (787 → 786 parameters, equations and endogenous
unchanged); Check RC fails; the mini's LR neutrality probe fails a row it passed on the record; the landing battery's exit rows D0, D2′, D3,
D4, D5 (a wall) — any one ⇒ REVERT. P1 missed ⇒ REVERT (the row's purpose). P2–P5 missed ⇒ STOP and adjudicate (collateral the knock-out did
not show). D2's inside count is expected to FALL (eps_g/consumption leaves the −0.75..−0.24 late-lobe band in the regimes where it moves):
a DISCLOSURE (R88), the price of the ruling, not a kill. The MCE and HY eps_g consumption cells are reported, not barred (no T0 measurement).

## Hand acts after a NO KILL (C3)

Pins naming `w_nm_g` (param_shadow_pin row `w_nm_g<au_w_nm_g`, any coverage/structure row the sweep names), the paper (S05 eq.
`dd_households_c_ypot` and its prose; parameter count 787 → 786 in the dimension claims), the model description and at-a-glance page, the
README pins, DISCLOSURES, KNOWN_LIMITATIONS, the declaration amendment, register, ledger. Guard sweep 37/37.
