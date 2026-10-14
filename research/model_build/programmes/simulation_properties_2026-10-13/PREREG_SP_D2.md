# PREREG SP.D2 — the consumption host's speeds by a PAC-consistent NLS (R218; Tier 0, no model change)

Written 2026-10-14 BEFORE the run. Runs on the record SP.D1 leaves (R218: "first", after SP.D1), in a SCRATCH copy of `auspac/` (the
block driver rewrites tracked artefacts). Tool `tools/sp_d_pacnls.m`, output `evidence/sp_d/sp_d_pacnls.txt`, token `SP_D PACNLS: DONE`.
Register §1.-816.

## Why

SP.D part 3 (§1.-815) estimated EC 0.074 (se 0.014) ex-2020/21 against the ported 0.2006, but CONDITIONAL on the expectation weights minted at
EC 0.2006: a PAC host's h-vector depends on its EC speed and lag, so that estimate is not PAC-consistent.

## Method

Concentrated NLS on a grid. For each EC ∈ {0.02, 0.03, …, 0.30, record} and L1 ∈ {0, record, 0.05, 0.10, 0.15}: (1) the consumption block
re-mints h (`pac.update.expectation('pac_consumption')`, after `consumption.m` has run in the scratch copy) — every `h_pac_consumption_*`
parameter and the growth-neutrality correction; (2) the joint model's history of pe_ocor, pe_i_gap, pe_pi_gap, pe_yh, pe_c_tau is rebuilt from
those values (`equation.evaluate` on the data-launched `init`); (3) given (EC, L1) the five short-run legs (Y_GAP, ΔWB(-1), ΔDSR, ΔDEP,
ΔTR(-1)) are linear: OLS, SSR. Profile over the grid: the optimum, the record point's LR statistic, the EC 95 % LR interval (L1 concentrated
out, χ²(1) 3.84), the L1 values inside the LR set; the legs at the optimum with t vs 0 and vs anchor; θ_E (the expectation sum free) at the
optimum. Full sample and ex-2020Q1–2021Q4 (one dummy per quarter; the reading sample, as SP.C and LB1).

## Controls

**C-H:** the block's re-minted h at the record (EC, L1) equal the joint model's values to 1e-9 (the mint is the one the joint carries).
**C-E:** at the record point, the conditional fit reproduces `sp_d_estimate.m` H1's legs (same regressors, same sample) — read by eye from the
two reports; a disagreement in the second decimal is a STOP.

## Reading rules (no adoption here)

- The record EC is REJECTED if its LR statistic exceeds 5.99 (χ²(2), EC and L1 jointly) ex-2020/21; the PAC-consistent EC is the optimum, with
  its LR interval.
- R214 arithmetic is reported: the set {EC, L1, the five legs} from this one fit is adoptable only if every member passes R89 (|t| ≥ 1.96; for
  EC and L1 the LR set excludes 0). The verdict goes to the principal as a ruling question with its own prereg for a live row; nothing is
  adopted by this row.
- If the PAC-consistent EC sits inside the LR interval of the record value (no rejection), the conditional 0.074 was an artefact of fixed h and
  the ported set stands, disclosed.
