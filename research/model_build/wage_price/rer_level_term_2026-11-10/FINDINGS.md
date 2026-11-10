# The R0/HY wage–price–hours gap on permanent shifts (row RE, 2026-11-10)

Model: MFL1, joint 8c2aa1b5d1dc (`model_facts.py --check` FRESH, head 88476043c). Asked by the principal ("do the next proposed item", after
§1.-1164). Nothing is built. Tier D and R0 probes only.

## 1. Where the permanent gap comes from (decomposition, exact)

The market VA price law (`consumption_joint.mod:2611`), term by term at Q199, shocked minus no-shock (`pqdec.py` on the `mf_dump` and
`mine_rec` dumps). The terms sum to the left-hand side to 1e-5 %/q.

| home-only productivity, %/q at Q199 | MFL1 R0 | NFL1 R0 | MFL1 MCE | MFL1 HY |
|---|---|---|---|---|
| EC `0.05*(target − pq)` | −0.00457 | −0.00177 | −0.00197 | −0.00349 |
| RER leg `au_pq_rer*AU_RER_PQ_GAP(-1)` | **+0.00396** | +0.00395 | +0.00386 | +0.00372 |
| market demand gap `au_pq_ygap_sr*AU_YHAT_NM_DEM` | **+0.00116** | −0.00209 | −0.00187 | +0.00017 |
| lag, GN, expectations, rest | +0.00078 | +0.00012 | +0.00010 | +0.00055 |
| markup gap `AU_RW_L` held by the EC | −0.00092 | −0.00036 | −0.00039 | −0.00070 |

The real wage (wage equation, R423: no real-wage EC) rests only where PV_U offsets the inflation gap. Hours rest where `n_rw*RW_L` offsets
the output gap. So any permanent constant in the price law becomes a permanent markup gap, inflation gap, hours gap, U gap and rate gap.
The two constants:

1. **The RER leg reads the PPP real rate, which no longer has a zero steady state.** `au_pq_rer` = theta_rer = 0.0067 was PORTED from
   the reference, where (prices.mod) "the gap's SS is 0 and the leg is a pure error correction". Since RX1 (R409),
   `100*AU_RER_PQ_GAP = AU_S_GAP + AU_S_BAR − 5.221` (measured: the constant is −5.221 at every horizon on MFL1's no-shock path). Since
   R429 and theta_rer_com, AU_S_BAR moves permanently: +0.59 % on a home-only supply rise, −2.04 % on a +10 % commodity trend. The leg
   is then a permanent constant in a growth equation [stated].
2. **The market demand gap stays nonzero on permanent composition and demand shifts.** Home-only supply: non-mining capital ends at 0.92,
   so market capacity reaches 0.97 % while market output reaches 0.99 %. The sign of the gap differs by record and regime (above).
   Commodity trend: the aggregate output gap rests at **+0.16 %** (Q400), the §1.-516 / LD1 class that R108 rules as disclosed [stated].

MF did not create the loop. It moved R0's market gap from −0.0021 to +0.0012, so the two constants stopped cancelling and started adding.

## 2. Tier D: the RER leg against the equilibrium rate (`tools/rer_eq_patch.py`, `evidence/tierD_rer_eq.out`)

The variant replaces `au_pq_rer*AU_RER_PQ_GAP(-1)` with `au_pq_rer*(AU_RER_PQ_GAP(-1) − (AU_S_BAR(-1) − S_BAR_launch)/100)`. In
deviations that is S_GAP/100, the pure error correction the reference intended. On the no-shock path S_BAR is constant at its launch value
(range 0), so the baseline is unchanged.

- **Home-only supply arms, R0 long run:** real_wage / RW_L −0.036..−0.040, all PASS (MFL1 −0.09..−0.10, FAIL); U −0.009 pp (MFL1 −0.017);
  KB_NM 0.94–0.95 (0.92). AU_IB now overshoots: 1.05 FAIL. The R0 LR mini has 3 FAIL rows.
- **World demand:** R0 unemployment back to MCE's sign (−0.016 pp @Q5; MFL1 +0.023 @Q160).
- **Permanent commodity trend +10 % (R0, T = 400, `tools/tot_path_probe.m`, `evidence/tot_paths400_*.csv`)** — **worse**:

  | Q400 | record | variant |
  |---|---|---|
  | U gap, pp | −0.0048 | −0.0367 |
  | policy-rate gap | +0.0020 | +0.0154 |
  | core inflation, %/q | +0.0004 | +0.0030 |
  | RW_L | +0.0011 | −0.0010 |
  | GDP % | +0.491 | +0.442 |

  CPI y/y trough −0.177 @Q8 → −0.120 @Q7 (the panel's "SIGN" on this cell is a peak-lobe switch: an early +0.17 @Q2 lobe).
  MCE: the commodity arm's policy-rate and dwelling cells change sign (peak-lobe switches; the values are small).
- Panel: 7 sign / 27 move / 403 cells, all on eps_tot_perm and eps_wdr.

**Reading.** On the commodity arm the record's RER leg (permanent appreciation → permanently lower domestic price inflation) was
cancelling the §1.-516 demand seed (+0.16 % output gap). Correcting the leg removes that cancellation and exposes the seed. The record's
small commodity-arm gap is two errors offsetting [inferred: the decomposition shows both terms; that they cancel is arithmetic, not
design].

## 3. What remains a decision

- Both seeds go back to §1.-516: nothing in R0/HY clears a permanent demand-composition shift, and §1.-516's class cross-check found that
  the whole family closes such shocks through a price level AUSPAC anchors. R108 disclosed the commodity case.
- The RER leg is a specification error on its own terms: its stated premise, a zero steady state, has failed since RX1/R429. It can be
  corrected independently, at the cost of uncovering the commodity-arm gap.
- Landing form, if corrected: the baseline-neutral form needs the launch value of S_BAR. The pure `S_GAP` form changes the no-shock
  price drift by about 0.06 %/q and needs the rebase recalibration and a forecast-path read.

## 4. Row RE landing read (ruling R433, register §1.-1165)

The principal chose "Land the RER fix" on §1-§3: the baseline-neutral form, on the light battery, with the larger commodity-trend gap
disclosed under R108 / §1.-516. `tools/apply_RE.py` adds an exogenous `AU_S_BAR_REF` (equal to AU_S_BAR on history, asserted in
prices.m; held at launch on the projection) and the fold `AU_RER_PQ_EQ = AU_RER_PQ_GAP − (AU_S_BAR − AU_S_BAR_REF)/100`, which the
price law's leg now reads. Chain `tools/re_land.sh`, log `evidence/re_land/chain.log`.

- **REL1 light battery (joint 752ad7b0a138):** CONVERGES in R0, MCE and HY; the new leg once in each generated `.mod`. INSIDE 18 / 19 / 19
  of 40. D3 reads one newly lost sign: MCE eps_tot_perm / dwelling +0.090 @Q3 (was −0.103 @Q9), the peak-lobe switch §2 predicted; two
  regained (R0 eps_tot_perm dwelling, R0 eps_wdr unemployment). Diff3 against MFL1: 7 sign / 26 move of 624, all on eps_tot_perm and eps_wdr.
- **Baseline:** every model variable's no-shock path within 6e-6 of MFL1's; the fold equals AU_RER_PQ_GAP on it (8e-16).
- **Full LR probe:** 1097 PASS / 22 FAIL (MFL1 40). Home-only RW_L R0 −0.035..−0.043, HY −0.024..−0.030 (PASS); U R0 −0.008..−0.010 pp;
  AU_KB_NM 0.93–0.95; R0/HY AU_IB 1.05 FAIL (R430 class). Matches Tier D (§2).
- **Commodity trend, R0, Q400 (`evidence/tot_paths400_REL1.csv`):** U −0.0343 pp, rate gap +0.0144, core inflation +0.0027 %/q, RW_L −0.0009;
  CPI y/y trough −0.12 @Q7. Within 10 % of the Tier D variant (U −0.0367), the launch literal vs the exogenous reference.
- **Sector / IO / examples:** SEC PASS, IOA PASS, eight EXAMPLE_* WALLS PASS (and again after disclosure 65, `evidence/re_examples/`).
