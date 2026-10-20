<!-- model-sha1: 6780f56a54b538fda0d0698442de2ae69da18e5c | repo-head: fc36b8ae | flags:  | written: 2026-10-20 -->
# PREREG SP.H3 — the nominal expenditure layer on actual prices (audit H3; R272, R277; principal 2026-10-20 "finish the rest of H2 and move on to H3")

Written 2026-10-20 before any run, on top of SP.H2c (PREREG_SP_H2c.md; batched with it for one landing battery, R284).

## What is left of H3 after H2a–H2c
The audit row H3 ("nominal layer AU_YEN, sector nominal VA, GOS = real data × H2 law prices") is mostly closed by the rows before it: sector nominal VA is
the industry accounts since SP.H2b (VN_NM since SP.P3), so GOS = VN − COE is data less data; the consumption, dwelling and export expenditure prices are data
(AU_PADJ_C time-varying, IG7a; SP.H2a). What remains is the EXPENDITURE side of nominal GDP (`simulation/identities/model.inc:86-107`):
- **government consumption and public investment** are priced at the non-market VA price (AU_P_QG_L + AU_P_STAR_L + AU_PADJ_NMK), not their own deflators
  (H2a T0: GG FCE vs that law drift −3.1, public GFCF −37.1 log points; SP.H2b recorded the move here);
- **business investment and imports** are priced at their LAW levels, PARKED on the laws by R282/R283 (§1.-919) because their law HISTORIES on the data fail
  W3e through the user cost and the launch (H2a T0 drifts −42.4 and −31.0).

## The row (`apply_SP_H3.py`)
The nominal layer's price add-factors become TIME-VARYING on history (the IG7a pattern of AU_PADJ_C), so each nominal expenditure component equals volume × its
ABS 5206 implicit price deflator on history and is held at its launch value on the projection (where it moves with the model's own price, as now):
AU_EN_G ← GG FCE IPD (A2303939F) through a NEW exogenous **AU_PADJ_G**; AU_EN_IG ← public GFCF IPD (A2303723V) through a NEW **AU_PADJ_IG**; AU_EN_IB ← the
business-investment IPD (A2303710J) and AU_EN_M ← the imports IPD (A2303729J) through the EXISTING AU_PADJ_IB and AU_PADJ_IMP, made time-varying.
Each add-factor = 100·log IPD − its reference-year mean − the model's price level, carried flat beyond the data (`data/abs_expenditure_deflators_q.csv`,
`data/build_expenditure_deflators_q.py`, SP.H2a's data). The business-investment and import LAWS and their histories are untouched (R282/R283 stand): only
the reporting/nominal layer reads the add-factors. AU_PADJ_NMK stays for VN_NMK. Readers that move by design: AU_YEN and AU_PGDP, the nominal shares, the
nominal trade balance, and fiscal.m's launch constants estimated on AU_YEN and the shares (au_she_gx0 etc.).

## Bars (fixed now)
In the SP.H2c clone after its screen (`tools/sp_h3_clone.sh`): pilot ALL PASS; C1 varexo adds exactly {AU_PADJ_G, AU_PADJ_IG}, nothing else; P1 (dbase):
for G, IG, IB, M the log of AU_EN_x / volume minus log IPD is a constant on history (sd ≤ 1e-10, ≥ 120 quarters); REPORTED the same for C, IH, X (data
since IG7a/SP.H2a), and AU_PGDP against the ABS GDP IPD (A2303730T: corr of q/q growth, level drift); then the ROW SCREEN (R284). On a PASS: H2c + H3 applied
to the live tree and one landing battery for the batch. A KILL → the principal with an R272 rework.
Measured, not predicted: au_she_gx0 and the fiscal launch constants; the launch nominal shares against the data; YUP.

## Addendum A (2026-10-20, after the first clone pilot) — a build defect caught by CONTROL C-SHE; bars unchanged
The first clone pilot ABORTED in `build_sector_layer.m` CONTROL C-SHE: fiscal.m's au_she_gx0 (0.256368) ≠ AU_SHE_G + AU_SHE_IG at e7t1 (0.260550). fiscal.m
REPRODUCES the nominal expenditure layer at its launch quarter (`fiscal.m:159-203`; it runs before build_sector_layer's final pass) with the constant
add-factors H3 replaced. The apply now mirrors the time-varying add-factors there (same reference year, same carry rule). The clone is reset to its SP.H2c
commit and the chain re-runs from the apply.

