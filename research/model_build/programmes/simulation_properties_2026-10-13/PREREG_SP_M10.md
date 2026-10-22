<!-- model-sha1: 488de49328a10b8e61b815e3d72e94c2e8199212 | repo-head: fd9a137b | flags:  | written: 2026-10-22 -->
# PREREG SP.M10 — the house-price history without the undocumented backcast (R291 item 7; RULINGS R298 + R299, register §1.-942)

Written 2026-10-22 before any run; on top of SP.M1b + SP.M1d (the third row of the batch, R284; the clone is the SP.M1d clone after its screen).

## What the history is now
`auspac/blocks/dwelling.m:214` reads `data/house_price_spliced_ext.csv`: ABS 6416 RPPI (A83728455L) verbatim from 2003Q3, chain-linked after 2021Q4 on ABS 6432
mean-price growth, and back-chained before 2003Q3 on `data/house_price_history_long.csv`, whose header says "SOURCE: UNDOCUMENTED" — 41 quarters
(1993Q2–2003Q2) of the model's window. AU_PH_GAP = log price − log AU_PQ, minus a linear trend fitted over the window; AU_DLN_PH = its first difference.

## Data (`data/build_house_price_q.py` → `data/house_price_q.csv`)
From 2003Q3 the same file verbatim; before, back-chained on the BIS residential property price index for Australia (Q:AU:N:628, nominal, 1970Q1–; raw
`data/abs_rba/bis_spp_au_q.csv`, BIS statistics API, fetched 2026-10-22). Measured: BIS growth equals the ABS level file's growth over 2003Q4–2021Q4
(corr 1.0000, 73 q) — BIS republishes the RPPI there; its pre-2003 source note could not be read (bis.org 403), so that segment's origin is [unverified]
beyond "BIS". Against the undocumented series, BIS growth correlates 0.52 over 1993Q2–2003Q2 (mean growth 1.81 vs 1.63 %/q). Nothing before 1970Q1.

## The row (`apply_SP_M10.py`)
dwelling.m reads `data/house_price_q.csv` (the definition of the gap unchanged, R299). `auspac/aux/battery_key.py` adds `data/*.csv` (a defect found while
scoping: the key missed the files rows SP.H2..SP.M1d added, so a data-only change would not re-key a battery; it is not a model change).

## Bars (fixed now)
Clone + apply: pilot ALL PASS; C1 no declaration change; **P1** (`tools/sp_m10_p1.py`, Python on the clone's dbase, independent of dwelling.m): AU_PH_GAP =
log(house_price_q) − log(AU_PQ) minus its OLS linear trend over the finite window, to 1e-10 over ≥ 120 q; AU_DLN_PH = its difference to 1e-12; REPORTED: the
correlation and max difference against the record's AU_PH_GAP (identical from 2003Q3 up to the trend refit; the 1993–2003 segment differs), the launch value,
the dwelling/fiscal block estimates that move, YUP. Then the ROW SCREEN. A KILL → the principal with an R272 rework.
Control C0: the same P1 code on the record's dbase with `data/house_price_spliced_ext.csv` reproduces the record's AU_PH_GAP to 1e-10.

## Result (2026-10-22, clone chain + ROW SCREEN; register §1.-943)
C0 PASS (6.7e-16). Pilot ALL PASS; C1 no change; P1 1.1e-15 over 134 q, AU_DLN_PH exact. REPORTED: vs record corr 0.964, max |diff| 0.097 (trend refit
0.00902/q vs 0.00796); launch −0.109 (record −0.072); dwelling native EC 0.064 → 0.070, L1 0.243 → 0.228 (live calibrated values unchanged); no consumption or
fiscal estimate moved; YUP −0.057047. ROW SCREEN SPM10 PASS (R0 0 moves; W3e true; PF ALL PASS). Every gated bar met.
