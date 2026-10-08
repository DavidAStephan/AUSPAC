<!-- DB4.1 material, written by db73_db41_postclose.sh: the 2022Q2 T2 re-fit (run_origin.sh T2 2022Q2) against the record 8234b53d3a93 -->
# DB4.1 -- the post-COVID re-fit (2022Q2) on the record 8234b53d3a93: the pilot itself aborts in the price layer

**What was run (2026-10-08 23:53, `tools/db73_db41_postclose.sh`):** `run_origin.sh T2 2022Q2` (the forecast evaluation's clone-and-re-fit
recipe: `AUSPAC_DATA_END=2022Q2`, every block re-estimated on data to 2022Q2, the joint rebuilt) on the DB1.4 record. On the IR4 record
(3ccc44b8f675, §1.-727) all eight post-COVID T2 builds passed the pilot gate and six then diverged in prices within 6-12 quarters of their
no-shock path. **On this record the 2022Q2 build does not reach the gate:** `PILOT: ABORTED` at the history-replication simulation
(`auspac_simul_bw`): every backward solver fails in period 74-75 of the replication, and the largest Newton residuals at the starting
guess are the PRICE-LEVEL chain -- `AU_PQ_NM_CYC` 129, `AU_P_QNM_L` 128, `AU_P_X_L` 102, `AU_P_FOOD_L` 100, `AU_P_EN_L` 91, `AU_PI_AU_EN` -78,
`AU_PI_AU_FOOD` -61 (`evidence/db4/t2_2022Q2/pilot.log:9858-9866`). The divergence IR4 saw on the projection now appears on the sample
itself: the block estimates fitted to 2022Q2 give a nominal layer whose replication explodes two thirds of the way through the history
(period 74 of a 1995Q2.. sample is about 2013-14). The vintage smoke test (DB7.3) could not run in the clone (the joint's build artefacts
are incomplete after the abort) -- the control reads "fails before the smoke test", a stage earlier than the workflow expected.

**Which estimates moved against the record (the blocks that ran before the abort; the prices block's own report is the record's):**


| block | line (record) | line (2022Q2 re-fit) |
|---|---|---|
| dwelling | au_ih_pac_L1             = +0.5665094439   <- ESTIMATED (ROW E1-ih, R89: NLS conditional on the fixed EC speed | au_ih_pac_L1             = +0.5573454654   <- ESTIMATED (ROW E1-ih, R89: NLS conditional on the fixed EC speed |
| policy | au_taylor_rho            = +0.9524817305   <- ESTIMATED (ROW E1-pol, R89: OLS conditional on the fixed u-weigh | au_taylor_rho            = +0.9809583846   <- ESTIMATED (ROW E1-pol, R89: OLS conditional on the fixed u-weigh |
| wages | au_w_pac_L1              = +0.5260076080   <- ESTIMATED (ROW E1-w, R89: OLS in the equation's form under dynam | au_w_pac_L1              = +0.6300027954   <- ESTIMATED (ROW E1-w, R89: OLS in the equation's form under dynam |

## The 2022Q2 clone no-shock path (vintage_smoke in the clone): NOT RUN -- the pilot aborted before the joint's artefacts were complete
```
VINTAGE SMOKE -- ROW DB7.3 | model 1a7dd3c78a24 | H = 160 | run stamp 2026-10-08 23:55:11
baseline: launch 2022Q2 | res_carry=rebase trend=1 (READ from auspac_baseline's desc)

```

## What this leaves for the ruling (workflow §6 DB4.1: a RULING, not a fix in DB4)
The resolution is one of: **(a)** a minimum estimation sample per block below which the ported value is kept (an R89 amendment, stated in
the limitations note) -- the sample to 2022Q2 is 109 quarters, so the rule would have to bite on the pandemic quarters' leverage, not on
length; **(b)** a per-block identification wall in the pilot (a block refuses an estimate whose host root modulus exceeds 1 or whose EC
speed is non-positive, printing why) -- the three moved estimates above are inside those limits (lag 0.56, rho 0.98, lag 0.63), so (b)
as written would not have caught this build; the wall that did catch it is the pilot's own history replication; **(c)** disclose that the
model cannot be re-estimated on a sample ending in 2020-2022 (`KNOWN_LIMITATIONS.md` §3 already says the recursion fails at every
post-COVID origin) and keep the record's estimates for those origins. The T2 evaluation's 18 missing origins are re-run under whichever
is ruled and `REPORT.md` amended. Recommended: (c) now, with (a) kept open for the next vintage programme; (b) is a different guard.
