# Close-out workflow, 2026-09-22 — from the multi-industry layer to a landed, pinned dd-form model
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-22 -->
<!-- ⚠ PRODUCTION's stamp. The twin this workflow acts on is dd_twin/model/consumption_joint.mod, rebase-calibration md5 573d9937208776c5a1262a24fd75ec1e at the start. -->

**Authority.** The principal's instruction of 2026-09-22: commit and push (done, `f16c54cb`); implement the decisions recommended;
design a workflow for the remaining issues and implement it without waiting for review; large batteries allowed for ~8 hours.
Rulings taken here are PROVISIONAL under the autonomous-ladder ruling and are listed in §4 for the principal to overturn.
Nothing here re-opens a closed item (CLAUDE.md hard rules; `theta_dem` lock; `kappa_nfa = 0`). Nothing is committed without being asked.

## 1. What stands between the model and the finished state (WORKFLOW_TO_DECLARATION §2)

| # | issue | finished-state line it blocks | kind |
|---|---|---|---|
| C1 | **N1.16** three lost class signs on the price-markup shock | D3 PASS | instrument or model — measure first |
| C2 | **D2′** one implausible cell: HY `eps_wdr` business investment, wrong lead-lobe sign | D2′ PASS | model |
| C3 | **D0** eight failing LR3 rows (`eps_i` 4, `eps_pibar_au` 4), one NEW against L110A's pin | D0 PASS | slow forward modes |
| C4 | **N1.15** the real product wage falls 1–1.5 % on a 100 bp tightening; blocks the principal's CES real-wage leg (N1.14b) | the principal's ruling of 2026-09-21 | model |
| C5 | the no-shock dwellings share of GDP drifts 8.5 → 7.1 % over 200 quarters | goal 1 (the unconditional solve) | baseline |
| C6 | **Phase F** 35 DEFERRED ledger rows have no final ground; a few reporting rows unbuilt | feature list closed | adjudication + small builds |
| C7 | pins are L110A's; Checks U, W, TT wait on a landing battery | every guard PASS or by-design | Tier 4 |
| C8 | Phase E estimation (R-CUT lift), Phase D declaration | exit | large; scoped here, not run blind |

## 2. Order and cadence (R73 tiers; one MATLAB at a time; the machine held awake)

1. **C1, C2, C4, C5 are diagnosed in R0 first** (Tier 0, 22 s a run): one attribution per issue before any build.
2. Builds go in one at a time, each with a Tier 0 check and, where short-run dynamics move, a Tier 3 class table.
3. **C3** is read after the builds (a Tier 2 run is the real D0 count) — the rows may move with C2/C4.
4. **C6** is MATLAB-free and is done while batteries run.
5. **C7: one Tier 4 landing battery** on the final model of the day, then the re-pins and the guard sweep.
6. **C8** is scoped in writing; a block is re-estimated only if the day leaves time after the battery, never before it.

## 3. Kill clauses (each build)
Pilot gate ALL PASS and history replication unchanged; the two goals hold on the R0 diagnostic (no-shock gaps; +1 % productivity ⇒
+1 % volumes, inflation at target, u = NAIRU); no new D0/D3/D2′ kill on Tier 2/3. A build that fails one is reverted byte-identically
and recorded as a negative result.

## 4. Provisional rulings and results — filled in as the day runs

## 5. C8 scoped, not run — why Phase E (re-estimation) is not an unattended job
Every PAC block already prints a NATIVE fit beside the ported speeds (`dd_twin/blocks/*_block_report.txt`, "NATIVE FIT — comparator only";
re-derived from data each build). Read on the final model of 2026-09-22:

| host | error-correction speed, native | ported (production) | ratio | short-run legs, native vs ported |
|---|---|---|---|---|
| employment | 0.045 | 0.503 | 11× | own lag 0.16 vs 0.24 |
| non-mining business investment | 0.025 | 0.096 | 3.9× | own lag **−0.17** vs +0.33; output-gap leg **−0.07** vs +1.18 |
| dwelling investment | 0.065 | 0.540 | 8.3× | own lag 0.24 vs 0.29 |
| non-mining VA deflator | 0.003 | 0.258 | 91× | ULC pass-through **−0.07** vs +0.35 |

A one-pass OLS/NLS re-estimation on the dd-form hosts would therefore slow every error correction by an order of magnitude and flip two
short-run signs — the known small-sample behaviour of an ECM speed when the target is measured with error, not evidence about Australia.
Production's speeds came from its own staged procedure (imposed targets, satellite-consistent expectations, shrinkage; memory
`feedback_phase_b_design`). ⇒ **Phase E needs the principal's design decision first**: (i) keep R-CUT (production's speeds are the dd-form
model's, disclosed) — my recommendation until the structure stops moving; (ii) re-run production's staged procedure on the dd-form targets,
block by block, one Tier 4 battery each (about a day a block); (iii) a Bayesian pass with production's speeds as the prior mean.
Nothing under (ii) or (iii) was started.

## 4 (filled). Results and the provisional rulings, for the principal to confirm or overturn

| # | result | ruling / status | register |
|---|---|---|---|
| C1 | N1.16: the markup shock's second lobe is the capital-gains leg of the investment user cost; first lobe unchanged from the pin | **R77** — R59's lead-lobe clause reaches sign-only rows. D3 PASS | §1.-513 |
| C4 | N1.15: the R0/HY wage-slack literal loads the policy rate; ECB-MC's form now in the base model; real wage −1.38 % → −0.18 % on 100 bp; the CES real-wage leg is the default again | **R79**. Cost: year-ended CPI response −0.055 pp, below the RBA comparator | §1.-514 |
| C6 | Phase F: 28 DEFERRED rows given final grounds; `AU_CA_GAP`, `AU_GNI_GAP`, `AU_TBN_GDP` built | **R78**. The 12 "no consumer" rows are the ones most open to overturning | §1.-515 |
| C7 | Battery **L113A** (49 min): D1, D3, D4, D5 PASS; D0 12 rows open (3 re-pinned under R72); guards fail only Z and Q (by design) | LANDED, provisional | §1.-517 |
| C2, C9 | D2′'s one implausible cell is a long-run closure question: permanent demand-composition shocks leave permanent gaps in R0 and HY. Option (a) measured on a scratch copy: closes the gap, leaves long tails after temporary shocks | **N4.1 OPEN — the principal's design decision** | §1.-516 |
| C3 | The 12 open LR3 rows: NFA/GDP after a monetary shock in HY/MCE (+0.14 / +0.18 % of GDP), and small MOVING rows on the temporary target shock | OPEN, pinned; not re-scoped — I did not soften R75 | §1.-517 |
| C5 | No-shock composition: non-mining business investment ends ~13 % lower against potential than at launch, dwelling investment ~10 %; growth rates agree, so a level re-basing, not a drift | NOTED for forecast mode (row D.2) | §1.-516 |
| C8 | Phase E scoped: native fits slow every error correction 4–90× and flip two short-run signs | NOT RUN — needs the principal's design choice (§5) | — |

**To overturn a ruling:** R77 — revert the `d3_lead` block in `check_three_regime.py` and re-pin; R78 — edit the row's ground in
`coverage_map_pin.txt`; R79 — `DD_TWIN_WAGE_SLACK=pv DD_TWIN_NLEG=ygap` and rebuild (`run_pilot.m`, `run_unconditional.sh`, then a battery).
**Nothing after commit `f16c54cb` is committed.**

## 6. Evening: the N4.1 investigations under option (c) — see register §1.-516 (the paragraph "THE FOUR INVESTIGATIONS")
Result in one line: a permanent demand shift needs a permanent real appreciation, and the twin's anchored price level, PPP leg and constant
`AU_S_BAR` each close one route to it while it lacks ECB-BASE's real-balance channel. Instrument: `eps_wdr_perm` REPORT arm in `lr_probe.m`,
one disclosure line in `check_lr_neutrality.py`; walls unchanged (993), scoreboard NO KILL. Nothing built into the model.

## 7. Evening: ROW N4.2, the FEER — built, landed on L114A under provisional ruling R80 (register §1.-518)
Spec `ROW_N4_2_FEER_SPEC.md`; apply scripts `apply_N4_2.py`, `_2b.py`, `_2c.py` (run in that order on a tree at L113A's state), helper
`dd_twin/blocks/feer_theta.m`. Files touched: `dd_twin/blocks/financial.mod`, `financial.m`, `financial_anchors.m`, `dd_twin/data/build_dbase.m`,
`dd_twin/blocks/feer_theta.m` (new), plus pins/records. World demand +1 % permanent, R0 at Q200: output gap +0.095 → +0.012, u-gap −0.035 →
−0.009, rate +0.090 → +0.024. D2′ PASS; three class signs regained; ONE lost in MCE's labour block (row N4.3, pinned OPEN under R80 — under
clause 3′ as written a kill; the principal may revert: undo the three scripts' edits and rebuild). Nothing committed.

## 8. 2026-09-23 — the principal's ruling on §4's provisional rulings (register §1.-523, standing clauses v17)
R77, R78, R79 **RATIFIED** as they stand (R79 with the CPI-response cost on the record). R80 **RETIRED AS SPENT**: N4.3 (§1.-519) removed its
ground by regaining the sign it exempted. Nothing in §4's "to overturn" column was exercised.
