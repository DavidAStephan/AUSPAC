# NEXT SESSION — dd-twin: PASS 8, the PF residual field split by horizon. Is the fixed point's `relres` a TRUNCATION statistic?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 0e7e3b8d (clean) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**How to invoke:** *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_pf_truncation.md"*. This
supersedes `NEXT_SESSION_dd_twin_residual_convention.md`, which is kept as the record of §1.-105/-106.
The standing multi-session driver is still `research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md` (its ledger is
current as of §1.-108) — this file is the live item inside its stage 6 blocker.

**Read first, in order:** register **§1.-109**, §1.-108, §1.-107, §1.-106, §1.-105 (the chain reads
as one argument, and each entry corrects the one before it); `dd_twin/README.md` — the newest
trap-ledger entries are this chain's and they are the load-bearing ones;
`research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/FINDINGS_{E,F,G,P67}.md` and
`DECISION_RULE_{E,F,G,H,I,J,K,L,M,N,O,P6,P7}.md`;
`research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/FINDINGS_REOPEN.md`. Memory:
`project_dd_twin_pf_conditioning_2026_08_22` and its neighbours back to
`project_dd_twin_residual_convention_2026_08_22`.

---

## §1 Where things stand — all `[stated]`, controls held in every pass

**The twin's "+6 % baseline boom" is the projection's residual convention, not economics.**
`parity/twin_baseline.m` zeroes every `res_*` from Q1, which teleports each PAC block to its fitted
target — at the launch quarter **mining's target sits at 2.04× actual mining investment** — so the
projection is the model sprinting to its own internal fixed point. Carry the PAC **host** residuals
instead and **WALL T7 passes**. The result is **carry-invariant**:

| `res_carry` | mean `AU_Y_GAP` Q41-200 | `U_GAP` | `I_GAP` | fixed-point `relres` |
|---|---|---|---|---|
| `none` (**shipped**) | +0.06330 | −5.17 pp | +3.83 %/q | 6.621e-16 |
| `hosts` / `res_window` 12 | **−0.00507** | +0.38 pp | −0.07 %/q | 6.945e-11 |
| `hosts_real` / 12 | **−0.00611** | — | — | 2.204e-10 |

**The convention cannot ship**, and the reason is now precisely located: it costs the PF solve
**4–5 orders of accuracy**, entering at the **terminal-condition fixed point** and propagating to
every leg that consumes `PESTAR` (the seed solve, which has no `termPE`, is untouched). Measured
twice independently — §1.-107 from `pf_phase2_probe`, §1.-108 from `rb3a_probe` — and the
**economics is invariant to three decimals**, so it is numerical.

`twin_baseline` carries `opts.res_carry` ∈ {`none`,`targets`,`hosts`,`hosts_real`,`all`},
`opts.res_decay`, `opts.res_window`; `pf_solve_twin` carries `opt.tolrel`. **All default to the
shipped behaviour.** Nothing is shipped.

**Battery tokens — check these before reading any baseline:** `PILOT GATE: ALL PASS` ·
`PARITY 1 … WALLS MISS — EXPECTED AT THIS STAGE` · `PARITY 2 … WALL FAILURE — T7 LEVEL WALL`
(⚠ **expected**, and it is a baseline-convention artefact — read `T7-D` in the same report) ·
`CUTOVER PACKAGE: ALL WALLS PASS` · `PF PHASE-0 PROBE: PASS` · `PF PHASE-2 PROBE: PASS`
(a FAIL here is a regression — stop the session) · `PF E2/E3: ALL WALLS PASS` ·
`PF PARITY … WALLS MISS — MEASURED, ATTRIBUTED` · `RB3A PROBE: KILL at K2` ·
`CHECK T: PASS` · `CHECK V: PASS`.

## §2 THE LIVE ITEM — PASS 8, pre-registered in `FINDINGS_P67.md` §"PASS 8"

**Split the residual field by horizon.** Extend `dd_twin/probes/pf_fixedpoint_probe.m` (or write its
successor) to report, under **all three** conventions, the worst relative residual over the
**interior** (Q1…T−20) **separately** from the **terminal band** (T−19…T), plus the profile of the
worst-per-quarter ratio so the reader can see where it turns up rather than trusting two summary
numbers.

**Why this is the right instrument.** §1.-109's top-5 tables show a **monotone ramp into Q400 of
400** under both carries (`hosts` Q400/399/398/397; `hosts_real` Q399…395) against a **control
scattered at 1e-16** (Q400/248/330/67/299), and the offender is **in the wage–price block in every
variant**. A carried residual is a **permanent forcing**, and a terminal condition that holds led
variables flat beyond T+1 cannot be consistent with one.

**Pre-register before running**, with numeric thresholds — the last four passes each earned their
keep that way:

* the interior worst ratio under `hosts` vs the control's (does the interior sit at 1e-15/1e-16?);
* the terminal-band worst ratio;
* **the crossover quarter** — the first quarter, counting back from T, at which the ratio exceeds
  the interior's level. That number is the finding: it says how far the terminal error reaches.

⚠ **A clean interior would NOT dismiss the problem.** LEG C reads the **first 100 quarters** and
still degraded **8×** (§1.-108), so terminal error propagates backward through the forward-looking
block. If the crossover is deep, the terminal condition is the object; if it is shallow and LEG C
still degrades, the propagation channel is, and that is a different question again.

**Candidate remedies — none to be built before the measurement.** A longer horizon with the same
report window; a terminal condition that admits a constant forcing; a carry with decay short enough
to die before T (⚠ **probably already refuted** — §1.-107 measured decay costs the level fast,
0.99 → +0.043 against a 0.01 wall).

## §3 ⛔ The coupled ruling still reserved for the principal

Reserved by `DECISION_RULE_H.md` clause 1 **before the answer was known**, and honoured through two
flip attempts. It is now **one** question, not two:

1. **Which convention ships**, if any — `hosts`/12 (T7 −0.00507), `hosts_real`/12 (−0.00611), or
   `none` with the level disclosed.
2. **Whether WALL T7 should be re-scoped.** As written it measures *how far the launch data sits
   from the model's own fixed point* — a **fit** statistic wearing a stability wall's clothes.
   §1.-106 PASS 1 added `T7-D` (a flagless diagnostic carrying both numbers and both kills) and
   deliberately did **not** touch the wall, because re-scoping a wall until it goes green is what the
   hard rules forbid.

Whichever is ruled, adoption is a **re-pinning pass** with rule N's kill clauses, not a default flip.

## §4 DO NOT RE-CHASE — refuted with controls, each with its measurement

| candidate | verdict |
|---|---|
| **B-b**, the wage Phillips slack leg | **REFUTED ON SIGN** — it *amplifies*: `au_w_slack` ×{0,0.5,1,2} → mean `Y_GAP` {+0.0485,+0.0544,+0.0633,+0.1451}, non-solving from ×3. It was **my** recommendation. |
| **B-c**, the rate channels | refuted as a **lever**: needs **×25** of `a_c_i` (imposed) / `sigma_nm_w`, `a_ih_uc_w` (ports). ⚠ Within the family, `a_c_i` alone carries +4.48 lp of +5.54 — **the two investment rate loadings are inert on the level** (−0.03, +0.04). |
| **B-a**, the target constants | re-basing all seven at launch closes **81 %** and still fails (+0.01235). |
| the §1.-104 feedback loop as the gain | killing `a_n_y_w` closes 0.69 lp; the permanent-income gap legs 0.19; consumption's PV gap legs 0.18. |
| `res_carry = 'targets'` | **exactly inert** — every O-target series is the **fitted value of its own regression**, so `res_*_O` = 8.9e-16. |
| `res_carry = 'all'` | **explodes** (+68 % `Y_GAP`) — it carries the identity and state-law residuals, moving the *accounting*. |
| the **split baseline** (carry backward, seed PF from `none`) | dropped — the **live PF path takes the convention** (`pf_solve_ramp` 2T=400, relres 1.268e-11). |
| **D3**, the nominal unit root | refuted — `hosts_real` is **worse** (2.204e-10, 39 periods over the wall vs 0). |
| the **normalisation-artefact** reading of `relres` | refuted — scale falls 1.91× while `|R|` rises 5.5e4×. |
| **ramping** `pf_phase2_probe`'s pinned historical leg | not available — that leg's doctrine forbids redefining its modes. |
| **R-B3(a)** reopening on a fixed baseline | refuted — LEG C goes 1.510e-03 → **1.240e-02** (8× *worse*). Option (b) permanent, now for a measured reason. |

## §5 Outstanding hygiene — small, and it has already cost one battery run

⚠ **PINNING IS NOT A ONE-TIME ACT.** `probes/{trade_drift,eff_regime,ygap_carrier}_probe.m`
reproduce pinned records and pin `trend` but **not** `res_carry`. Pin them to `'none'` **before they
are next re-run** — deliberately not edited blind in a pass that cannot re-run them to check.

## §6 Standing traps (the README ledger is the full set)

Judge by report **tokens**, never exit codes — MATLAB segfaults at teardown. Never `run()` twin
scripts; call BY NAME with CWD = `dd_twin/model/`. `dynatol` is pinned inside `twin_baseline`;
`dynatol.f` is a **stopping** rule and `d.relres` the **correctness** test. `pval` vs `pval_block`.
Run `check_twin_claims.py` **and** `check_provenance.py` after any block or prose change. MATLAB at
`/Applications/MATLAB_R2026a.app/bin/matlab`, background + poll. **A wall passing at 7 % of its
budget is not evidence of health** (§1.-107). **A diagnostic probe must reproduce the failure before
it may explain it** — put that prediction in every diagnostic rule, or the clause list fires on the
predictions that did hold (§1.-107 PASS 5). **A pre-registered clause that turns out to be wrong is
recorded in its SUCCESSOR rule, never edited in place** — four clause lists needed this in the
§1.-105..109 chain.

## §7 Hard rules — unchanged

Production untouched and authoritative until cutover; R6 — a PF path certifies EXISTENCE only;
never commit/push/branch/stash unless asked; one change at a time; rules pre-registered in
`research/<topic>_<date>/` **before** each run and not edited after; every new wall needs a
visibly-failing negative control; comparator bands WARN, gate walls BLOCK; never impose against a
significant estimate — the twin's own included. Register entry per session, memory updated, the
roadmap ledger updated.
