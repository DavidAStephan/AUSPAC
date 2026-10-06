<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 737d70bf9331 | repo-head: da7cd47d | written: 2026-09-08 -->
# SESSION REPORT 2026-09-08 — EMPLOYMENT FIRST, and what the queue's exhaustion measured

Driver: `NEXT_SESSION_PROMPT_EMPLOYMENT_FIRST.md`. Two rows, one full build-and-revert cycle, two
batteries (`L55A` the measurement — ABORTED and **unminted**; `L55R` the restore, of record), and a
Tier-E close. **Register `§1.-369`, `§1.-370`, `§1.-371`. Head `da7cd47d`, tree clean, pushed.**

## What was asked, and what happened to it
The driver re-ordered the queue to put **`3.8C` before the FX chain** on four grounds, and said the
re-ordering **is the point**. `3.8C` was run first, exactly as instructed. It **built cleanly, measured
well, and reverted** — and then `3.6`'s own re-check, which the driver also ordered, **falsified the
re-ordering's terminal step**. ⛔ **The queue is now exhausted by BLOCKAGE, not by completion:** Check O
reads **0 OPEN, 7 BLOCKED**. That is the shape §9 anticipated, and it is the session's headline.

## §1.-369 — ROW 3.8C (R22 β): the port is sound and the ledger refuses it
`log(AU_N) = AU_NSTAR_L + AU_N_LEVEL` as a definition, the PAC host on the stationary `AU_N_LEVEL`
with a SIMPLE `kind=ll` target — production's own shape (`au_pac.mod:2257`, and its satellite
`aux_employment_nm.mod:127,202-207` was the **in-repo existence proof** that Dynare accepts it).
- ✅ **It mints ONE h vector**, equal to HEAD's `component2` to **max|Δ| 1.355e-20** over 17 shared
  states and the constant, with **zero** `component1_*` and **zero** growth-neutrality parameters
  surviving. Production has none either ⇒ **(β) deletes a twin-only forward channel**.
- ✅ **The 11.110× Q1 hump collapses to a 1e-16 arithmetic identity:** `AU_U_GAP@Q1` equals
  `−100·au_n_ygap_sr·AU_YHAT_NM_DEM@Q1` = **−1.014848e-02** / **−1.239916e-02**.
- ✅ **Three of the four labour legs flip `t1b_sign_ok` 0 → 1.** ⚠ **The sign is repaired, the magnitude
  is not:** 3.5 % / 7.8 % of certified at the certificate's own peak.
- ⛔ **CLAUSE 3 KILL (5)**, none of the five pre-registered, and **clause 2 trips independently**
  (TOTALGAP 103→104, INSIDE 22→21). **Three of the five are the exact §1.-324 killers** ⇒ **the
  employment block reaches those legs on its own**, and **repairing the basing did not un-block the FX
  chain — it flipped the same legs the FX port did.**
- ⚖ **3.8C → BLOCKED, not CLOSED** (§5(4)): built, measured and refused, not disproven.

## §1.-370 — ROW 3.6: the re-ordering fails at its last step, its grounds re-confirmed
R22(β) moves **every leg in 3.6's named chain by ≤ 0.393 %** and leaves `eps_g/policy_rate_ann_pp`
wrong-signed at **−0.06967** against cert **+0.249476**, because `eps_g` never moves `AU_NSTAR_L`.
⇒ **3.6's object is not R22(β)'s BASING.** ⚠ Ground (3) is a *description* of the miss and this row
re-verifies every clause of it; ground (2)'s attribution stands. **An ordering that turned out not to
help is not a refutation of the evidence that motivated it.** ⛔ **Inert basing excludes basing and
nothing else** — the CSV's own `why` field names four untested survivors (the inherited `gdp_pct`
Okun→**fiscal** miss, the belief companion **P67**, the Okun/participation object **C-6**, the unported
supply-block law **P68**). The live driver's §3 is now **self-asserting**: its 3.6 bullet and its
FX-chain bullet carry their withdrawn text quoted, so the next session cannot re-follow a void premise.

## §1.-371 — TIER E: §5(3)'s one re-freeze spent, Check W FAIL → PASS
Walls re-read from `L55R` **first** (PILOT ALL PASS · BGP 0.013/0.022/0.020 · `pf_phase0`/`pf_phase2`
PASS · all six PF hosts `-> OWN` at convergence · `rb3a` PASS through K6 · `fx_ok` in R0/PF/HY · INSIDE
22 at a pin of 22), seal **second**. The drift cleared is the **one benign line** §2 earmarked it for.
**Guard state at the close: A GREEN · B C D F H L MF MJ O Q R S T U V W X Y PASS · Z FAIL(41) · BR
FAIL(1)**, both failures adjudicated with a measurement behind them (§1.-362). **§5(3) is now spent.**

## ⛔ THE SESSION'S OWN DEFECTS — five, every one mine, and two are the driver's named traps
1. **A WALL 6 negative control that was a LITERAL** (`~(0 > 1e-3)`) reading nothing from the model —
   the **third tautological control in two sessions** (§6.1).
2. **A `pf_termpe` stationary wall TYPED as an absolute `1e-6`**, inside a function whose every other
   host is judged by the pinned scale-free `0.45*au_pi_ss/100 = 2.8125e-3` and whose five level hosts'
   own `gObs` ran 5.4e-3…7.0e-3. It refused at **0.0007 of that wall** and **aborted the PF and RB3A
   legs** — §6.3's magnitude-comparison defect, the **fourth in two sessions**.
3. **A `p38` control asserting `twin_q == 1`** — it **assumed the very defect the probe existed to
   measure** and aborted on the repair. ⇒ *a probe built around a defect encodes that defect in its
   controls.*
4. **A fourth control that FAILED in the run of record while I called the count three** — `C5 Q6`,
   whose reference is frozen at the HEAD model and so **cannot pass in a build arm**. I read the FAIL
   line and did not write it down. ⇒ *an artefact's last line is part of the evidence, and "I know why
   that failed" is not a record.*
5. **A probe's default output path DESTROYED CITED EVIDENCE** — `p38_twin_ugap_probe.m:36` overwrote
   `p38_twin_ugap_report_3_8A.txt`, the file the R22 memo cites, replacing 439 lines with a 195-line
   aborted run. **The citation would still have resolved, to different numbers.** Restored from HEAD;
   **the fix is the one thing kept through the revert and declared** (`P38_TWIN_TAG`, default `LIVE`).

## ⭐ AND FOUR FRAMING OVER-CLAIMS, ALL STOPPED BY THE VERIFIER, ALL MINE
Four `ladder-verifier` reads, **every one of which STOPPED a row, and every one of which was right**:
"two disjoint routes" (a documentary entry cited as a measurement, rebuilding a reading its own
verifier had struck one row earlier — **row 3.1's suppressed-channel trap, repeated**); "18 shared
states" (17); a `pf_termpe` repair described in the present tense while byte-identical to HEAD; "the
grounds are FALSIFIED" (they are re-confirmed); "the miss is in the GAP DYNAMICS" (an attribution
disclaimed two lines later); a verdict misquoted as `employment` where the CSV says `fiscal`; "10 s.f."
against a source that prints 4; "eight non-trend shocks" where seven are scorable.
⇒ **Every correction was re-derived from the artefact before being applied (§6.11), and two second
reads were spent because a STOP had changed a conclusion.**

## What is owed, and what a next session should NOT re-follow
- ⛔ **`NEXT_SESSION_PROMPT_EMPLOYMENT_FIRST.md` §3 IS SPENT** and now says so at its head.
- **The four surviving candidates for `eps_g/unemployment_gap_pp`'s 32 %** have four distinct owners;
  naming which one carries it is the next measurement, and **no row has licensed a choice among them**.
- **The `eps_ustar` policy-rule decomposition** (§1.-369 settle 3): the twin's leg was sign-correct at
  **110 %** of certified and (β) reversed it, in the same stage that made the `unemployment_gap_pp` the
  Taylor rule reads sign-**correct**. Plausibly one channel; **not measured**, and it is the one open
  measurement that is neither blocked nor parked.
- **Six new P-entries** (row 5.3b) and **`pf_gn_wedge_probe.m`'s G1 loop**, which assumes every host
  carries a GN term and is in **no automated path** — named, not repaired.
- ⚖ **Acceptance items 1 and 2 close with a FINDING, not a build.** Items 3–6 met.
