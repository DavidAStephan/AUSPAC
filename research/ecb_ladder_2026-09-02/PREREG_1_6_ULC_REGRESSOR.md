# PREREG — **LADDER ROW 1.6 (T6): THE PRICE HOST'S ULC LEG READS `AU_PIW_GAP`, PRODUCTION'S OBJECT.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4489075d (dirty) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin BEFORE: the post-1.5 state (batteries L14A, L15A precede this; battery L16A) -->

## §0 THE DEFECT (SYNTHESIS §3 T6; B §A.1.1)
Production's price host carries `gamma_ulc_nm·(dln_ulc − pibar_au)` with `dln_ulc = pi_w − dln_prod`
and `dln_prod = dln_lambdaN` — TREND labour productivity (au_pac.mod:2676-2679). The twin's host
(prices.mod:904-905) carries production's coefficient (`au_pq_ulc_sr = gamma_ulc_nm = 0.3488`,
PORTED) on `diff(log(AU_COE/AU_YER))`, i.e. REALISED unit labour cost — realised productivity, not
trend — with the anchor netted as a second additive regressor sharing the parameter. The block's
own report (prices.m:1624-1632) calls the leg "a REGRESSOR CORRECTION, NOT ONLY A COEFFICIENT" and
fixed exactly this perversity in the TARGET (`AU_PQ_O` over `AU_PIW_GAP`) while leaving it in the
host. `AU_PIW_GAP = 100·(Δlog W − ΔAU_PROD_TR) − AU_PIBAR` (B §B.3) IS `100·(dln_ulc − pibar_au)`.

## §1 THE CHANGE
prices.mod:904-905: the two lines `+ au_pq_ulc_sr*diff(log(AU_COE/AU_YER))` and
`− au_pq_ulc_sr*AU_PIBAR/100` become ONE: `+ au_pq_ulc_sr*AU_PIW_GAP/100` (percent → fraction, the
visible bridge). Coefficient unchanged (PORTED). `AU_PIW_GAP` is already declared and cherrypicked
in prices.mod (:176, :698). prices.m:1624-1632's report text restated (Check T/V read it). The
`pac_params` define at :152 is unchanged.

## §2 PREDICTIONS
| # | prediction | kill |
|---|---|---|
| L16-P1 | dimension triple identical; `mod_sha1` changes; PILOT ALL PASS; PAC grammar accepts the swap (no "Unsupported expression"); BGP walls hold | any ⇒ REVERT |
| L16-P2 | the six `pQ`-attributed legs move (SYNTHESIS row 1.6); the CPI PHASE lag (A10: twin peaks late on `eps_i`, Q15 vs Q5) is the target statistic — the realised-productivity term was a slow, cycle-lagged regressor | `eps_i/cpi_inflation_qtr_pp` peak quarter moving LATER ⇒ investigate |
| L16-P3 | 0 sign flips away; ratchets hold; `eps_tot_perm/cpi_inflation_qtr_pp` must NOT flip away (the §1.-263/-266 kill leg) | any flip away ⇒ REVERT |
| L16-P4 | Check V: `au_pq_ulc_sr` tag unchanged (0.3488); Check X (zero-loaded) unchanged | STOP |

## §3 CONTROLS
- L16-C1 the compiled host reads `AU_PIW_GAP/100` and neither `AU_COE/AU_YER` nor a bare `AU_PIBAR` ULC term (grep, can be seen to fail).
- L16-C2 growth-neutrality: `AU_PIW_GAP`'s history mean ≈ 0 (prices.mod:764 disclosure) — printed; the residual mean of the host on history must not shift by more than 0.01 %/q.
- L16-C3 `diff_legs.py` against `equivalence_legs_BEFORE_1_6.csv`.
## §4 KILL CLAUSES — PREREG_CPI_AGGREGATE §4 verbatim. Battery `L16A`.
