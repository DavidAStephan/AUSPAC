# FINDINGS — stage 3, session 3b: the `pQ_nm` inflation-gap state port — **FULL K-LADDER GREEN, P-A AND P-D BOTH REFUTED**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-97. Rule pre-registered in `DECISION_RULE.md` (this folder) before any change and
not edited after. Production untouched; R6 holds; nothing committed by the delegate.

**Session verdict: the port lands with every K-rung green and zero downstream contamination —
and two of the four pre-registered predictions are REFUTED, one of them in a way that re-opens
a decision three sessions old.**

---

## §1 — The precondition found an omission that was never a decision

Read from `au_pac.mod:2121`, every one of `piQ_hat`'s six gap loadings is live. Where each had
ended up before this session:

| loading | value | status before §1.-97 |
|---|---|---|
| `a_pQ_w` on `pi_w_gap` | 0.4367 (dominant) | ported §1.-73 |
| `a_pQ_i` on `i_gap` | −0.021 | ported §1.-73 |
| `a_pQ_y` on `yhat_nm_dem/w_qn_nm` | 0.043 | ported §1.-75 |
| **`a_pQ_pi` on `pi_au_gap`** | **0.007** | ⚠ **in NEITHER list** |
| `a_pQ_u` on `u_gap` | −0.021 | recorded as deliberately excluded |
| `a_pQ_GST` on `tau_GST_gap` | 0.05 | not constructible (no tax series in `data/`) |

⚠⚠ **`a_pQ_pi` was an undeclared, UNDISCLOSED omission.** `prices.mod` and
`prices_block_report.txt` both LISTED it in the precondition table from the day the block was
written, and the report's "NOT PORTED" line names "the u_gap, output-gap and GST legs" — it
appears in neither the ported set nor the disclosed-absent set. **The three-outcome table was
read for what to WIRE and never for what was LEFT OVER**, and nothing in the battery can see
the difference: a leg that is simply never mentioned produces no artefact to check. Both the
`.mod` and the block report now carry an explicit where-each-loading-ended-up table, which is
the cheap structural fix.

⚠ **How it enters: RAW and LAGGED** — `pi_au_gap(-1)*a_pQ_pi`, and note the contrast with
`c_hat`, which writes the bridge INSIDE the equation as `(pi_au_gap(-1)/100)*a_c_pi` (`:2140`)
because *its* target is already a log level. **Same economics, opposite placement of the /100 —
read the target's own unit class, never the sibling block's.** No forward PV anchor, so none is
invented (the §1.-90 mirror error, §1.-96).

## §2 — The port adds no new state, and therefore no new wall

`AU_PI_GAP` already exists and is already endogenous: its REALIZED law is `policy.mod:123`,
`AU_PI_GAP = 100*diff(log(AU_PQ)) − AU_PIBAR`, and `pilot_gate` **WALL 11** already asserts that
identity inverts to machine zero with its own negative control. **So the §1.-96 template's
"a new state gets a new identity WALL" does not apply here, and that is stated rather than
skipped**: re-asserting an already-walled identity under a new number is a duplicate, not a
guard. What is new is a **WALL 6 row**.

The PERCEIVED AR(1) lives in `prices.mod` and is **deliberately not cherrypicked** — the
established `AU_I_GAP`/`AU_Y_GAP`/`AU_HD_GAP` convention. Residual named `res_pq_pigap`, not
`res_AU_PI_GAP`, because the realized law owns that name (consumption's own `res_c_pigap`
precedent). Weight `a_pQ_pi_w` = `a_pQ_pi`/100 = **7.0e-05**, READ from `model_object.json` and
never typed.

## §3 — The K-ladder: all green

| rung | result |
|---|---|
| **K0** WALL 11 (the identity this rests on) | unchanged, machine zero, control still firing — **no new wall by design** |
| **K1** compile / aggregate | pass |
| **K2** mint | `DESIGN II MINT: ALL PASS`, `STEP 5: ALL PASS` |
| **K3** host NLS | non-degenerate: `au_ecm_pac_pq` 0.0490814 → **0.0490857**, `au_pq_pac_L1` 0.3099, `au_pq_ulc_sr` −0.02279 |
| **K4** WALL 6 | the new component is materially loaded — contribution 3.486e-08, **ratio 1.281e-03** vs the 1e-3 wall ⚠ see §5 |
| **K5** pilot gate | **`PILOT GATE: ALL PASS`** |
| **K6** `tot_parking` | **`ALL WALLS PASS`**, `T_shk` = **346**, `T_valid` = **520**, T2 = 7.760e-09, T3 = `theta_ibm` exactly |
| **K7** PF battery | **`PF PHASE-2: PASS`**, LEG C **1.178e-04** under the unwidened 1e-3; **§6.3 `ALL WALLS PASS`**; `PF PHASE-0: PASS` |

**No kill clause fired. Downstream contamination is ZERO**: every non-price block report is
content-identical except Dynare timestamps — consumption, business_inv, dwelling, employment,
mining, exports, imports, financial, fiscal, policy, supply and all six Design II mints. The
single non-stamp line outside the price block is in `wages_block_report.txt`, which *prints*
the price block's own EC speed (0.049081 → 0.049086); no wage estimate moved. `fx_ok` and all
eight parity-1 signs hold, including **WALL P8, the §1.-75 load-bearing price sign**;
`cutover_package: ALL WALLS PASS` (the §11.1 10y property).

The MCE transform picked the component up correctly: `AU_PQ` now reports **6** backward
expectation terms replaced (was 5), 136 endogenous (was 135).

⚠ **Reproducibility was checked, not assumed**: the pilot was run twice on identical sources and
every gate number came back bit-identical.

**P-B and P-C confirmed.** The positive-feedback loop `AU_PQ → AU_PI_GAP → AU_PQ_TARGET(-1) →
AU_PQ` is bounded — measured loop gain **3.436e-04**/quarter against the pre-registered
arithmetic's ~7e-4 — and `T_valid` did not fall (520, unchanged). The lag break kept the
backward Newton well-posed; K6 was never at risk.

## §4 — ⚠ P-A REFUTED in magnitude, and the reason is measured not argued

Parity 1's inflation peak moved **−0.032709 → −0.032710 %/q** — the right DIRECTION and
essentially no size (relative miss 0.5627, unchanged to four decimals). The price LEVEL at Q20
moved −0.157444 → −0.157490 %, also the right direction. **The second consecutive port whose
standard-battery move is ~nil**, after `ih`'s 0.23 pp.

Measured on the shock the channel is about — `probes/pigap_channel_probe.m`, a one-off +1 %/q
cost push to `res_AU_PQ`, which is what backward indexation governs. `PIGAP CHANNEL PROBE: PASS`.

| | Q4 | Q8 | Q20 | Q80 |
|---|---|---|---|---|
| price level %, shipped | 1.20723 | 1.06547 | 0.66248 | 0.33618 |
| price level %, `a_pQ_pi_w` = 0 | 1.20669 | 1.06509 | 0.66243 | 0.33604 |
| the component's worth, pp | +5.45e-04 | +3.77e-04 | +4.29e-05 | +1.46e-04 |

The channel transmits with production's sign and is **worth 0.043 % of the price-level response
at Q80**. Half-life of the deviation: **20 quarters with the channel and 20 without**.

⚠ **Stated limit, not glossed**: the difference is not one-signed across the horizon (Q40 reads
−1.41e-04 while Q80 reads +1.46e-04) because the price path itself is non-monotone at this
size. WALL G1 reads Q80; the whole profile and `max|LEG1−LEG2|` = 5.45e-04 are printed beside
it so the wall cannot be read as more than it is.

**⚠⚠⚠ WHY IT IS SMALL IS THE SESSION'S REAL RESULT, AND IT IS THE COMPANION, NOT THE WEIGHT.**
`a_pQ_pi_w` = 7.0e-05 is one third of `|a_pQ_i_w|` = 2.1e-04, whose component reads WALL 6 ratio
1.369e-01 — 107× larger. The difference is entirely in the **minted h**, and in a
block-diagonal companion the h is a function of the state's own PERCEIVED persistence. Measured
in this block, and the dependence is steep:

| state | perceived ρ | minted h |
|---|---|---|
| `AU_PIW_GAP` | 0.0117 | 3.62e-05 |
| `AU_PI_GAP` | **0.2092** | 8.44e-04 |
| `AU_Y_GAP` | 0.7316 | 8.72e-03 |
| `AU_I_GAP` | 0.9775 | 3.89e-02 |

A PAC expectation is a discounted forward SUM, so **a state the agents believe mean-reverts in
~1.3 quarters contributes almost nothing to it, however large its target weight.** That is a
statement about the twin's reduced companion, not about production, whose `pQ_nm` expectation
runs on a multivariate gap-space belief VAR in which `pi_au_gap` is predicted BY the other
states and not only by its own lag.

**P-D REFUTED**: the rule predicted the new row would land between `AU_I_GAP` (1.369e-01) and
`AU_PIW_GAP` (4.311e-03). It landed **below both**, at 1.281e-03 — the thinnest margin of any
declared component in the twin. The prediction assumed the weight ratio would carry the
ordering and ignored the persistence term. Recorded, not re-scored.

## §5 — ⚠⚠⚠ THE THINNEST WALL-6 MARGIN IN THE MODEL, disclosed

The new component passes WALL 6 by **28 %** (1.281e-03 against 1e-3). That is a PASS — WALL 6 is
a wall, it blocks, and it did not block — but it is the closest any declared component in the
twin has come to the zero-loaded-channel guard, and it is recorded so a future re-estimate of
`au_pq_pigap_ar_L1` that moves the perceived persistence down is read as the wall firing on a
known-marginal row rather than as a surprise. **The wall was NOT widened and must not be.**

## §6 — ⚠⚠⚠ A THREE-SESSION-OLD DECISION IS RE-OPENED: the `a_pQ_u` exclusion does not survive

The rule (§3) required the inherited `a_pQ_u` exclusion to be **re-verified in WALL 6's own
units rather than inherited**, and said what to do if it failed. It failed.

The §1.-75 argument compares RAW COEFFICIENTS — "−2.1e-6 against `a_pQ_w`'s 4.367e-3, about
1:2000" — and concludes the leg is immaterial. **But WALL 6 is explicitly a CONTRIBUTION test,
`|w·h| × std(state)`, and a raw-coefficient comparison is the exact percent-vs-fraction
shortcut that wall exists to refuse.** Redone in the wall's own units:

* weight on the twin's pp-class `AU_U_GAP` in a log target = **−2.1000e-06** (both bridges
  visible: the fraction→pp 0.01 and the percent→log-level /100);
* `std(AU_U_GAP)` = 0.6696 pp over the estimation range;
* h assigned = 3.8875e-02, **the largest any declared ll component here carries** — an upper
  bound by construction;
* ⇒ **WALL 6 ratio 1.998e-03, ABOVE the 1e-3 wall** — and above the newly-ported inflation-gap
  component's own 1.281e-03.

**Verdict: NOT confirmed, and NOT refuted either.** The bound assigns `AU_U_GAP` the persistence
of the block's most persistent state, and nothing in this block estimates `AU_U_GAP`'s perceived
law — so its tightness is unknown, and settling it means estimating that law, which means
declaring the component, which is the decision itself. The honest label is neither "immaterial,
1:2000" nor "material". **Deliberately not acted on in the same pass as the `a_pQ_pi` port**
(one change at a time, §1.-78); it is the named first candidate for the next price-block pass.

⚠ What DOES survive from §1.-75 is the economics, unchanged: production's price target responds
to slack an order of magnitude less than to wage inflation, and its demand response runs through
WAGES. Only the *quantitative* immateriality claim is withdrawn.

## §7 — NAMED, recorded not taken

* **`prices.mod` TYPES three of its four target weights** where `consumption.m` derives its from
  `model_object.json`, and **one is already rounded**: `a_pQ_y_w` is typed 0.000738 where
  `a_pQ_y`/`w_qn_nm`/100 = 0.00073756432… (5.9e-04 relative). Harmless in size, exactly this
  repo's dominant failure class. The block report now prints typed-vs-derived with the delta for
  all three, every run, so it is visible at read time. Deriving all four is a pass of its own.
* **Every cross-state h in the twin's minted vectors is EXACTLY zero** — the companions are
  diagonal AR(1) systems, so a state can only enter the expectation of its own component. This
  is the scoping §5 STATE question in its sharpest measurable form, and the same structure
  independently explains why production's `h_pac_ib_nm` loads `u_gap` at +0.0735 where the twin
  can load it nowhere (§1.-97a FINDINGS §5). **`pQ_nm`'s reduced companion is justified for now,
  sized, and named** — which is what the roadmap asks of each block.
