# FINDINGS E — §1.-103 step 3: the "+6 % boom" is the PROJECTION'S RESIDUAL CONVENTION, not the model. B-b refuted ON SIGN (my own recommendation, withdrawn); B-c and B-a refuted as levers

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register **§1.-105**. Rules `DECISION_RULE_E/F/G/H/I.md`, each pre-registered before its run and
none edited after. Probes `dd_twin/probes/{brake_strength,brake_loop,target_level,baseline_residual,convention_irf}_probe.m`
(reports tracked). Driver `research/sessions_archive/NEXT_SESSION_dd_twin_level_boom.md` STEP 3, under the standing
§1.-103 delegation. **Production untouched. Nothing committed. `twin_baseline`'s new option
defaults to the shipped behaviour, so no shipped path changed.**

## The headline

The twin's no-shock projection parks at `Y_GAP` +6 % because **`twin_baseline` zeroes every
residual from Q1**. Each PAC block enters the projection carrying a real disequilibrium — mining's
target sits at **2.04× actual mining investment** at the launch quarter — and zeroing the residual
does not hold the economy where the data left it: it **teleports each target to its fitted value**,
and the projection is the model sprinting to its own internal fixed point. **The sprint is the
boom.**

Carry the ten PAC **host** residuals at their terminal values instead and the projection reads
**mean `Y_GAP` −0.0075, `U_GAP` +0.57 pp, `I_GAP` −0.34 %/q, `PI_GAP` −0.018 %/q** — a closed gap,
a near-zero policy gap, a near-zero inflation gap. **WALL T7 passes.** Nothing was estimated,
imposed, ported or tuned to get there.

## The control that makes all of it readable

Every one of the five passes re-derived WALL T7's statistic from scratch and had to reproduce
`tot_parking`'s shipped **+0.06330**. It did, in all five, to **|d| ≤ 1.8e-06**. The backward
simulator is purely recursive, so Q1..200 of a T=200 solve is bit-identical to Q1..200 of
`tot_parking`'s T=346 solve — the reproduction is exact, not approximate, and a failure would have
voided each pass by its own pre-registered clause.

## What was refuted, in the order it was tried

### B-b — the wage slack leg: REFUTED **ON SIGN**. The recommendation was mine and it was wrong.

`FINDINGS_D` §3 recommended B-b first, reasoning that a −5 pp slack gap that moved wages "would
raise prices, lift the rule's inflation leg and cut real income; the boom then self-limits". The
direction is backwards. Measured (rule F):

| `au_w_slack` × | 0 | 0.5 | **1 (shipped)** | 2 | 3 | 5 | 25 |
|---|---|---|---|---|---|---|---|
| mean `Y_GAP` | +0.0485 | +0.0544 | **+0.0633** | +0.1451 | non-solving | non-solving | non-solving |

Monotone **increasing**, with real labour income against potential rising alongside it (P-F2 held).
The wage Phillips slack leg **amplifies** the boom: slack raises wage growth, wages outrun the
price pass-through, real labour income rises, and real labour income *is* consumption's target
(`AU_HH_OCOR_L = const + log(AU_HH_DIR)`). Past ×2 the loop will not solve at all.

Two things were already on disk that should have stopped the recommendation being written, and I
did not consult them: `policy_drift_report.txt` shows the projection already parked at a **real
policy gap of +3.25 %/q (13 %/yr)** with `Y_GAP` still +6 %, and the same report shows the Taylor
rule's own **slack leg carries 0.83** of the sustained gap against the inflation leg's 0.17 — so
B-b's channel (slack → wages → prices → `PI_GAP` → `au_taylor_pi_r`) was redundant with a leg of
the rule that reads `AU_U_GAP` **directly and five times harder**. The reasoning error was
recoverable from artefacts that existed when the recommendation was made.

### B-c — the rate channels: refuted as a **LEVER**, not as a channel.

Rate loadings ×2 → +0.0436, ×5 → +0.0236, ×10 → +0.0152, ×15 → +0.0118, ×25 → +0.0079 (passes).
**×25 is the requirement**, and all three loadings are production's own numbers: `sigma_nm_w` and
`a_ih_uc_w` are **ports**, `a_c_i` is **imposed**. A multiplier of 25 on a port is a fabrication.
The channel is live (`rkb_channel_probe`); the *lever* is refuted.

⚠ **Within the family, consumption is the entire brake.** `a_c_i` alone ×25 closes **+4.48 lp** of
the family's +5.54; `sigma_nm_w` alone ×25 closes **−0.03 lp** and `a_ih_uc_w` alone ×25 **+0.04 lp**.
**The two investment rate channels are inert on the level.** That is a standing fact about the twin
worth keeping: §1.-97's D2 debt is about the *investment* rate channels, and on the projection level
they carry nothing at all.

### The §1.-104 feedback loop — refuted as the gain (P-F5).

Killing `a_n_y_w` (output → employment target) closes **0.69 lp**; killing the permanent-income gap
legs **0.19 lp**; killing consumption's own PV gap legs **0.18 lp**. The income → employment →
consumption loop `FINDINGS_D` named is real and **small**. Rule F only ever tested brakes *on* the
loop until this leg; a brake and a feedback gain are different objects and only one of them was
what the level was made of — and it turned out to be neither.

### B-a — the target constants: refuted, but it is what pointed at the answer.

Shifting the three carriers' constants by minus their launch EC gaps → +0.0255. Shifting **all
seven** → **+0.01235**, still outside the 0.01 wall but closing **81 %** of the level. B-a fails
its own test and, in failing, names the object: **the launch EC gaps** (rule G's ledger).

| block | EC gap @ launch (logs) | own level vs potential @Q200 |
|---|---|---|
| **mining** | **+0.7108** (target = 2.04× actual) | +84.0 % |
| imports | −0.2439 | +6.0 % |
| `ib_nm` | −0.2293 | −27.5 % |
| government | −0.1949 | −8.6 % |
| dwelling | +0.1336 | +8.6 % |
| exports | +0.1242 | +11.3 % |
| consumption | +0.0370 | +10.9 % |
| employment | −0.0074 | −17.9 % |

## What was found — option B-f, and it overrides nothing

`twin_baseline` gains `opts.res_carry` ∈ {`'none'`, `'targets'`, `'hosts'`, `'all'`} and
`opts.res_decay` ∈ [0,1]. **Default `'none'`, and with the default the function is bit-identical to
what it was** — the existing zeroing line still runs and the new block does not.

| leg | `res_carry` | decay | mean `Y_GAP` | `U_GAP` pp | `I_GAP` %/q | `PI_GAP` | **T7** |
|---|---|---|---|---|---|---|---|
| H0 | `none` (shipped) | — | +0.06330 | −5.166 | +3.834 | +0.582 | fail |
| H1 | `targets` | 1.00 | +0.06330 | −5.166 | +3.834 | +0.582 | fail |
| **H2** | **`hosts`** | **1.00** | **−0.00749** | **+0.573** | **−0.343** | **−0.018** | **PASS** |
| H3 | `all` | 1.00 | +0.68246 | −50.393 | +21.682 | +4.465 | fail |
| H4 | `hosts` | 0.99 | +0.04315 | −3.314 | +1.983 | +0.386 | fail |
| H5 | `hosts` | 0.95 | +0.06814 | −5.408 | +3.610 | +0.597 | fail |
| H6 | `all` | 0.99 | +0.30472 | −22.862 | +10.989 | +2.092 | fail |

**`'targets'` is exactly inert and that is the mechanism visible** (P-H1, predicted before the run):
every O-target series on the database is the **fitted value of its own target regression**, so
`calibrateresiduals` returns `res_*_O` at **8.9e-16** — machine zero. The disequilibrium lives in
the **host** residual (max |host| **4.97e-02**, mining), because a target sitting above actual shows
up historically as a persistently negative `res_AU_*` in the PAC host. `'targets'` and `'hosts'` are
different objects, not two spellings, and the measurement says so rather than the prose.

`'all'` **explodes** (+68 % `Y_GAP`) — carrying the identity and state-law residuals forever moves
the *accounting*, not the disequilibrium. That distinction was designed into the option before it
was run, and H3 is what it looks like when it is ignored.

## The cost, measured — B-f is **not** inert for the shock exhibits

Rule H *argued* that a residual convention cancels in any exercise that differences two
simulations. Rule I **measured** it, because `monetary_irf`'s walls P2/P5/P7/P9/P14/P16/P18 are
relative peak misses at a **1e-2** wall and the demand identity is written on **levels**, so the
baseline level changes the share weights a log-deviation is taken over.

| peak, 100bp `eps_i` | `none` | @Q | `hosts` | @Q | rel change |
|---|---|---|---|---|---|
| consumption % | −0.61687 | 31 | −0.61775 | 29 | 0.0014 |
| **business investment %** | **−0.13918** | **14** | **−0.17160** | **16** | **0.2329** |
| dwelling investment % | −0.28493 | 11 | −0.29133 | 11 | 0.0224 |
| `AU_PQ` inflation %/q | −0.03271 | 39 | −0.03155 | 37 | 0.0355 |
| `AU_I10Y_GAP` %/q | +0.12873 | 1 | +0.12873 | 1 | 0.0000 |
| `AU_S_GAP` | −0.31378 | 16 | −0.31321 | 16 | 0.0018 |
| `AU_U_GAP` pp | +0.26610 | 32 | +0.26012 | 29 | 0.0225 |

**Every sign survives and the `fx_ok` gate leg holds under both** (max `AU_S_GAP` over Q1–12 =
−0.0438, identical). But **business investment's peak moves 23.3 % and its peak quarter Q14 → Q16**
— against a 1e-2 wall. That is arithmetic the convention cannot avoid: mining carries the largest
launch residual (−0.0497) and is inside a 346-quarter share transition, so its weight inside "total
business investment" is exactly what the convention changes. **So B-f is a RE-PINNING pass, not a
one-line default flip.** A cost, not a refutation, and it is stated here rather than discovered
during the flip.

## ⛔ THE DESIGN RULING — reserved by rule H clause 1 before the answer was known

Rule H clause 1 was written before the run and it says *which mode and decay ship is a design
ruling and goes to the principal with this table, not chosen here*. That reservation stands even
though the answer came out clean, so **nothing is flipped**. What is on the table:

1. **`res_carry = 'hosts'`, `res_decay = 1.00`** — closes the level outright; asserts the launch
   disequilibrium persists forever. Costs a re-pin of the business-investment parity walls.
2. **`res_carry = 'hosts'`, `res_decay` ∈ (0.95, 1.00)** — reads the disequilibrium as something the
   economy closes. Monotone between H0 and H2 (P-H4 held); 0.99 leaves +0.043, so anything that
   closes the level is **very** close to 1.00. An economic judgement, not a fit statistic.
3. **Keep `'none'` and re-read WALL T7 instead.** The strongest version of the case against B-f:
   T7 as written measures *how far the launch data sits from the model's own fixed point* — a
   **fit** statistic — and calling that a stability wall may be the actual defect. Under this
   reading `FINDINGS_D` §2's "fails by design" was righter than it knew, and the pay is to re-scope
   T7 rather than to change the baseline.
4. **Option C (disclose)** — now much weaker than when `FINDINGS_D` listed it, because the level has
   a named, measured, non-coefficient cause.

**My recommendation: option 3 first, then option 1.** T7 should be re-scoped to say what it
measures — launch disequilibrium, not instability — and `'hosts'` should then be adopted as the
**projection** convention for the level exhibits with the parity walls re-pinned in the same pass.
⚠ I make that recommendation having just had one refuted on sign in this same chain, so it is
offered as a recommendation and not as a finding.

## What this chain says about the method, and it is the part worth keeping

* **A pre-registered clause can be wrong, and the fix is to say so, not to edit it.** Rule E's
  clause 5 conflated *the probe broke* with *the model refused to solve*, and voided a pass whose
  controls had held. Rule F's clause 5 concluded "nothing in the twin's coefficient space" from a
  set of legs that never tested the target constants. Both are recorded in the successor rule
  rather than repaired in place.
* **Four passes tested things that could not have been the answer**, and each was ruled out by a
  control that visibly moved. The null control that mattered most — `au_w_slack = 0` — moved in
  the direction *opposite* to the one its own recommendation predicted. A control that can only
  confirm proves nothing (§1.-56).
* **Every wall in the battery passes on this projection, and always did.** T7 was built at §1.-104
  to make the level un-ignorable, and it worked: it is the wall that got the object named.
