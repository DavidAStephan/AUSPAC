# FINDINGS P67D — ✅ LANDED on the OBJECT, ⚠ **DEFECT UNCHANGED at 24**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 6bedf259de8e (post-P67D) | repo-head: 03ec7b67 (tree DIRTY, nothing committed) | flags: REGIME=0 | written: 2026-08-25 -->

Rule `DECISION_RULE_P67D.md`, pre-registered **before P67C's results were in hand** — its overshoot
factor of **1.295** was written in `DECISION_RULE_P67C.md` §6 before P67C ran. Evidence `p67d_step/`.
Twin `c18a663544fa` → **`6bedf259de8e`**. `au_rkb_fisher` **1.0 → 0.7671788148**, computed as
`1 − au_rkb_ar_L1` from the block's own live estimate, never typed.

## §1 THE TWO DISCRIMINATING PREDICTIONS BOTH LANDED, TO UNDER 1%

| | predicted | measured | cert |
|---|---|---|---|
| **P-D1** `eps_pibar_au`/business inv | band **+4.8…+6.0**, point **+5.358** | **+5.3934** | +5.1220 |
| **P-D2** `eps_i`/business inv | **within 10%** of −2.8316 | **−2.8014** (−1.1%) | −2.1568 |

✅ P-D1 is **0.7% off the point estimate**; the leg goes from **1.364× hot to 1.053×**.
✅ P-D2 moved **1.1%** — the anchor leg moved and the 10y leg did not, which is exactly what the
§3 scope-out was designed to test. **A general dimmer would have moved both.**
✅ **P-D3** — every P67C sign fix HOLDS (gdp, consumption, dwelling, imports, unemployment ×2,
policy rate ×2, CPI all production-signed), and ten of the twelve `eps_pibar_au` legs moved
**closer** to the certificate.

⭑ **This confirms `FINDINGS_P67C.md` §6's attribution.** The 1.295 AR-gain factor was derived from
`a_rKB_uc`'s construction, predicted in advance, measured at 1.364 and 1.313 from two different
drivers, and now paid to within 5%. The mechanism is settled: **production's `uc_k` is a STATIC
identity, so its coefficient of 1 IS the long-run gain; the twin's `AU_RKB_GAP` has an own-lag, so a
coefficient of 1 gives long-run gain `1/(1−ar)`.** P67B matched the IMPACT coefficient where the
load-bearing object for a CES *target* is the LONG-RUN gain.

## §2 ⛔ AND YET — P-D4 IS FALSE. THE SCORE DID NOT IMPROVE

| | P67C | P67D | |
|---|---|---|---|
| Check Z DEFECT | 24 | **24** | ⚠ unchanged |
| TIER-1 structural miss | 11 | **12** | ⛔ worse |
| shock battery UNATTRIBUTED | 23 | **24** | ⛔ worse |
| equivalence NEAR | 27 | **29** | ✅ better |
| TIER-2 phase miss | 66 | 67 | ⛔ worse |

**P-D4 predicted DEFECT ≤ 24 (met) AND TIER-1 ≤ 11 (NOT met).** Recorded FALSE, not softened.

**THE NEW TIER-1 MISS, NAMED:**

```
eps_c  business_investment_pct   cert +0.6150    +0.7880 -> -0.8139   ⛔ SIGN FLIPPED
```

One leg was fixed in exchange (`eps_g`/`imports_pct`, +0.7567 → −0.7882 against cert −0.5332).

⚠ **I do not have a measured explanation for the `eps_c` flip and will not invent one.** `[stated]`:
weakening the anchor's user-cost gain flipped the sign of business investment on a *consumption*
shock. `[inferred]`, unverified: on `eps_c` the anchor and the 10y move in opposite directions
through the Taylor rule, so the net user-cost response is a difference of two terms whose relative
weight this step changed — a difference of similar magnitudes is exactly where a sign is fragile.
**That is a hypothesis, not a finding, and the honest next move is `rkb_channel_probe` re-run on
`eps_c` rather than another rule.**

## §3 THE JUDGEMENT — LANDED, and why a score that did not improve is not a kill

**No kill clause fired.** K1: every wall token is **byte-identical** to P67C's — pilot `ALL PASS`,
`pf_phase0`/`pf_phase2` (correctness relres **2.190e-15** against a 1e-10 wall), `pf_e2_e3`
`ALL WALLS PASS`, `cutover_package` `ALL WALLS PASS`, PARITY 1/2/3 unchanged. K2: guards
**V/T/X/L/R/S all PASS**. K4: §5's falsification clause required P-D1 outside +4.8…+6.0 or P-D2
moving >10% — **neither fired**. K6: no invented coefficient; only `au_rkb_ar_L1`, already live.

**It lands because the object is right, not because the score improved** — and the score is
explicitly reported as UNCHANGED. `au_rkb_fisher = 1 − au_rkb_ar_L1` restores a gain production
imposes as a **Jorgenson identity**, and CLAUDE.md's coefficient policy is *impose theory targets*.
The alternative — keeping a coefficient that is 1.295× the identity because a diagnostic count
happens to prefer it — is tuning a structural constant to a scoreboard, which is the thing this
project's doctrine most consistently forbids.

⚠ **The honest summary is therefore two-sided:** P67D **paid the `ib_nm` user-cost channel in full**
(1.364× → 1.053× on the shock that isolates it, on a prediction made in advance) and **bought no net
DEFECT reduction.** Both halves belong in the record.

## §4 WHAT IS NOW OPEN, in the order the measurement supports

1. **`eps_c`/business investment sign** — new, unexplained, above. Probe before rule.
2. **P67E — the I10Y leg's long-run gain.** Deliberately scoped out of P67D (§3 of the rule):
   `au_rkb_i10y/(1−ar) = 0.949` against production's WACC long-rate weight
   `w_COE(1−ω_coe)+w_LB(1−ω_lb)+w_BBB(1−ω_bbb) = 0.74936` — **1.27× hot, the same class as the one
   P67D just paid**, and it is why `eps_i`/business investment stays at 1.30× hot. ⚠ But
   `au_rkb_i10y` is **ESTIMATED**, so this is a claim against an estimate and needs its own reading
   (CLAUDE.md: *never impose a stylised fact against a significant estimate*) — the rest of the WACC
   (spreads, `cg_k`, `rp_k`, `alpha_CIT`) is the alternative way to pay it structurally.
3. **The four wrong-signed legs P67C exposed** — `eps_s` and `eps_wdr` business investment,
   `eps_pibar_au` exports and RER. `rb3a_probe_report.txt`'s standing
   *"the 10y RISES on a tightening : false"* is the candidate common object.
4. **`rb3a_probe.m:295`** still crashes on a NaN leg (§4 of `FINDINGS_P67C.md`).
