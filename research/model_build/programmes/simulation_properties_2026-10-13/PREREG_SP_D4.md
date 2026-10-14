<!-- model-sha1: 263a7d0044f17c32fd4c58295d1724e6188977aa | written: 2026-10-14 -->
# PREREG SP.D4 — consumption EC speed calibrated at 0.12 (R223)

Written 2026-10-14 BEFORE any clone run. Record 263a7d0044f1 (SPDL1). Ruling R223 (register §1.-823): "Live row: EC 0.12, disclosed".

## The change

`blocks/consumption.m` stops porting the host's EC speed from the archived reference (b0_c = 0.2006) and CALIBRATES it at 0.12: inside the
PAC-consistent 95 % intervals of most specifications (SP.D2/D3b/D3d, §1.-818..-822: 0.04–0.14 across every spec with the COVID dummies,
0.2006 rejected in all but one), and FR-BDF's value. The block mints the expectation (h-vector, growth-neutrality term) AT 0.12, so the joint
carries a consistent expectation. The lag and the short-run legs stay ported: an **R214 exception** (the set fails R89; the speed alone is
moved), disclosed. The value prints under its own CALIBRATED line in the block report, not under PORTED.

## Bars (R0 cells by `tools/sp_d_knockout.m` control row on the clone; T0 = the knock-out with h re-minted at 0.12, `sp_d_knockout_ec12.txt`)

| # | cell | control (record) | T0 at 0.12 | bar |
|---|---|---|---|---|
| P1 purpose | live au_ecm_pac_consumption; the joint h equals the grid h at 0.12 | 0.2006 | 0.12 | EC = 0.12 exactly; max|h − h_grid(0.12)| < 1e-9 (the control fails both) |
| P2 | eps_i consumption peak | −0.298 | −0.284 @Q19 | in [−0.33, −0.24] |
| P3 | eps_s consumption peak | +0.090 @Q3 | +0.106 @Q3 | in [0, +0.20] (positive lead lobe kept) |
| P4 | eps_g consumption argmax / GDP peak | −0.121 / 1.151 | +0.107 @Q2 / 1.149 | in [−0.25, +0.25] / 1.15 ± 0.10 |
| P5 | eps_tot_perm consumption peak | +0.589 | +0.579 @Q31 | in [+0.45, +0.70] |
| P6 | eps_i GDP peak / u peak | −0.378 / +0.064 | −0.355 / +0.060 | in [−0.42, −0.30] / [+0.04, +0.09] |

The T0 knock-out was not recalibrated; the clone recalibrates, so the cells may differ by the launch-gap change (bands, not points).

## Kill clauses

Pilot gate not ALL PASS; C1 (declarations) anything but unchanged (no name is added or removed); Check RC fails; the mini's LR probe fails a
row the record passes; the landing battery's exit rows D0 (new), D2′, D3, D4 anticipation, D5 — any one ⇒ REVERT. P1 missed ⇒ REVERT. P2–P6
missed ⇒ STOP and adjudicate. D2 changes are disclosures (R88).
