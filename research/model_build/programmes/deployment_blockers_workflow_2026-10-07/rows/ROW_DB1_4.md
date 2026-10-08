<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 16c0272 | flags:  | written: 2026-10-07 -->
# ROW DB1.4 — remedy (i) STOPPED at Tier 0 in the clone; PARKED on ruling R195 (2026-10-07, 22:45–23:20)

**Built** (clone only; the live tree is untouched): `apply_DB1_4.py` on a scratch clone (7 components `kind ll` → `kind dl` in four block
files, `evidence/db1/db1_4_clone.diff`), the pilot in the clone (PILOT GATE ALL PASS, WALL 5/5b re-mint; clone joint blob 4ced826756c7),
then `tools/db1_4_t0.m` (`evidence/db1/t0_db1_4.txt`). Pre-registration `PREREG_DB1_4.md`.

**STOP 1 — C-Q1 (pre-registered, Tier 0, before recalibration) FAILS:** the no-shock R0 projection moves against the record by
−0.047 % of GDP at Q1 (bar 0.005) and −0.139 % of consumption at Q20 (bar 0.05; Q200 −0.013, inside). The whole projection moves: GDP
−0.31 % at Q24, business investment −3.4 % at Q16, employment +1.30 % and unemployment −0.70 pp at Q8, prices ±0.2 %. This is a LAUNCH
TRANSIENT, not the DP2c drift class: the re-minted expectations read the launch gap states (u-gap, rate gap, the hats) and forecast their
CHANGES instead of their levels, so the first eight quarters of the projection re-shape; by Q200 consumption is back within 0.013 %.

**STOP 2 — verifier read (a) (ladder-verifier, STOP on three findings):**
1. The pilot in the clone RE-ESTIMATED the employment host: `pe_n_hat` is a regressor of its conditional NLS, so the kind change moves
   `au_n_pac_L1` 0.7980 → 0.7334 and the R89 t-rule zeroes `au_n_dy` (conditional NLS +0.192, t 1.84 < 1.96; `employment.m:218-219`).
   The remedy therefore MOVES ESTIMATED VALUES, contrary to its eligibility rule (§3 DB1.4) and to the prereg's "no value moves"; the
   other three hosts' coefficients are ported/fixed and did not move. The C-Q1 reading is confounded by this (au_n_dy → 0 is itself a
   projection change), so it does not isolate the ll→dl mechanism.
2. C-Q1 had already fired (above).
3. The prereg and workflow §0 0.5 cited R147, WITHDRAWN at §1.-694; citations corrected (substance unchanged: C-Q1 is read before
   recalibration for every row). Smaller gaps noted for any re-run: name eps_i for the investment control; add D0 to the kill list;
   the diff comment's forward reference to §1.-739; pre-register that the live blob must equal the clone's; `db1_4_t0.m` compiles the
   live model (artefacts only).

**The IRF effect of the remedy (R0, clone, Tier 0; the reason the row exists; not a bar):**

| arm | object | record peak | clone peak |
|---|---|---|---|
| eps_i | GDP % | −0.544 | −0.390 |
| eps_i | consumption % | −0.654 | −0.310 (band −0.30..−0.12) |
| eps_i | business investment % | −2.66 | −2.21 |
| eps_i | unemployment pp | +0.294 | +0.086 (band 0.11..0.22) |
| eps_g | unemployment pp | −0.494 | −0.211 (band −0.44..−0.19) |
| eps_g | business investment % | −1.30 | +0.87 (sign flips) |
| eps_s | unemployment pp | −0.607 (OPPOSED, disclosure 16) | +0.244 (class sign AGREE+) |
| eps_pQ_nm | GDP % | −0.114 | −0.052 |

The remedy halves the consumption and unemployment over-responses, repairs the appreciation shock's opposed unemployment sign (B5's
first item), and flips the fiscal shock's business-investment sign. None of this is scored: the row stopped before the mini.

**Clone-only measurements after the STOP, for the ruling (no licence is claimed for either; §1.-694 forbids reading C-Q1 after
recalibration without a new ruling):** After `run_unconditional.sh 200` in the clone (YUP −0.02930 vs the record's −0.02949; NADD −0.00066 vs −0.00288: the employment add-factor shrinks to a quarter), C-Q1 still fails and now at the horizon: GDP −0.045 % at Q1, consumption −0.179 % at Q20 and **−0.173 % at Q200**, GDP −0.178 % at Q200 (`evidence/db1/t0_db1_4_postrecal.txt`). The recalibrated projection sits permanently 0.17–0.18 % below the record's: the DP2c pattern (§1.-694), not a transient the launch machinery absorbs.

**The remedy's own control on the clone's model:** `S_table_clone.md` (the DB1.1 instrument on the clone's model): consumption I_GAP on eps_i S8 = −0.31 (was +0.66), employment N_HAT on eps_g −0.23 (was +0.81), prices PQ_HAT on eps_pQ_nm −0.44 (was +0.59; S20 +2.9) — the sign reversal the algebra predicts; **business investment RKB_GAP on eps_i +2.46 (was +3.05): NOT reversed.** Its live target carries `AU_RKB_GAP(-1)*sigma_nm_w` directly while its expectation forecasts the belief hat `AU_IB_NM_HAT` (the belief and live targets differ, REVIEW §3.2b), so the `dl` kind on the hat does not pair with the live EC; the remedy as built leaves that host's double count in place, and the row's own post-landing control would have fired a clause-4 STOP on it.

**Ruling question R195 (the principal; the test is fixed here, before any further build):**
(a) **REVERT and DISCLOSE** — B1 ends DISCLOSED: the double count is real (§1.-738), the ll→dl remedy fails the standing C-Q1 bar by a
    launch transient and re-estimates the employment host; DISCLOSURES line 11 carries the test and these numbers; the readiness
    matrix keeps consumption and unemployment "over-respond". Nothing built.
(b) **RE-SCOPE the row and re-run**: hold the employment host's estimated coefficients at their record values (au_n_pac_L1 0.7980,
    au_n_dy 0.2314) so no estimated value moves; let the launch convention absorb the transient (the rebase add-factors and the R184
    employment add-factor are recalibrated AFTER the apply, as every landing does) and read C-Q1 after that recalibration under a NEW
    ruling that replaces the withdrawn R147 for a RE-MINT row (the bar unchanged: 0.005 % GDP at Q1, 0.05 % consumption at Q20/Q200).
    Test: that reading, then the mini and the phase battery under the prereg's STOPs. If the post-recalibration reading also fails,
    (a) applies.
(c) **Build remedy (ii)** (EC on `pac_target_nonstationary`) first and compare under the workflow's fixed choice rule — same C-Q1
    question arises; recommended only if (b) is refused.
Recommended: **(a)** — the post-recalibration reading refutes (b)'s premise exactly as DP2c's did (a permanent −0.17 % level after recalibration), and the remedy as built does not reverse business investment's double count. (b) remains available only under a new ruling that also re-designs the investment pairing (the live target's gap term versus the belief hat); (c) faces the same C-Q1 question. The decision is the principal's.

---

# ROW DB1.4 (re-scoped under R195, (2c)) — LANDED on DB1L1, 2026-10-08 (register §1.-754)

**Prereg** `PREREG_DB1_4b.md` (read (a) PASS, four notes carried). **Build** `apply_DB1_4b.py`: the seven `kind ll` → `kind dl` switches
plus `HOLD_N` in `employment.m` (au_n_pac_L1 0.7979630648, au_n_dy 0.2313605527 held; the conditional NLS 0.7334 t 3.15 / 0.1920 t 1.84
printed as a comparator). **Chain:** clone (`tools/db1_4b_clone.sh`; `evidence/db1/DB1_4b_CLONE_EVIDENCE.md`) → live
(`tools/db1_4b_live.sh`, resumed by `_resume.sh` after the record copy gained its `data/` sibling) → `tools/db1_4b_post.sh` (the clause-4
decomposition on the landed model, the sector probe) → `tools/db1_4b_exhibits.sh` (model object, the three comparator families, the
six landing examples).

| clause | read | verdict |
|---|---|---|
| P1 pilot | PILOT GATE ALL PASS (clone and live); live blob = clone blob 8234b53d3a93 | PASS |
| HOLD | both coefficients HELD at the record values in the block report and the joint; no other ESTIMATED line moved | PASS |
| P2 / P4 | Check H PASS (sweep), Check MJ PASS; recalibration YUP −0.029307 NADD −0.002987, Check RC PASS | PASS |
| P6 mini | 287 PASS / 1 FAIL / 0 ABSENT; the FAIL is the record's standing HY eps_pibar_perm AU_KB_NM (+0.053 vs +0.144), AU_K regained | PASS |
| D0 | 22 standing (37 → 22), no new failure; re-pinned | OPEN, no kill |
| D1 | no new refusal; PF phase-2 PASS | PASS |
| D2 | 23/24/20 of 40 (19/24/17); 2×-edge NEW 0, cleared 5 | disclosure, improved |
| D3 | 165/174; 9 standing (12); 4 regained; no new loss | PASS |
| D4 | eps_i GDP R0 −0.389 / MCE −0.448 / HY −0.520, HY outside the bracket | disclosed |
| D5 | every wall PASS | PASS |
| clause 4 (S on the landed model) | consumption −0.320, employment −0.221, prices −0.438 (≤ 0); business investment +2.402 REPORTED (2c) | PASS |
| C-Q1 (REPORTED) | GDP growth Q1 −0.045 pp; consumption Q20 −0.22 %, Q200 −0.17 %; GDP Q20 −0.38 %, Q200 −0.18 % (`t0_db1_4b_live.txt`, to Q200) | reported (disclosure 36) |
| C-EQ / C-CT | six landing examples WALLS PASS | PASS |

**Named cells** (record → live, R0 / MCE / HY): consumption/eps_i −0.654/−0.416/−0.708 → −0.307/−0.416/−0.338 (band −0.30..−0.12);
GDP/eps_i −0.544/−0.448/−0.669 → −0.389/−0.448/−0.520; business investment/eps_i −2.154/−1.813/−3.024 → −1.755/−1.812/−2.632;
unemployment/eps_i +0.294/+0.135/+0.364 → +0.071/+0.135/+0.097 (R0/HY now below 0.11..0.22); unemployment/eps_g −0.494/−0.312/−0.440 →
−0.394/−0.312/−0.392 (inside); business investment/eps_g −1.053/−1.061/−1.985 → +0.688/−1.060/−0.938; business investment/eps_s
+1.697/−1.315/+1.769 → −1.225/−1.315/−1.196; unemployment/eps_s −0.607/+0.427/−0.609 → +0.353/+0.427/+0.350. Every MCE cell unchanged.
Launch unemployment swing +1.48 pp @Q11 → +0.78 pp @Q13.

**Hand acts done:** lr and three-regime re-pins; class table (battery); regime table and R89 estimates table regenerated; DISCLOSURES 1
and 11 rewritten, 34–36 added; KNOWN_LIMITATIONS regenerated; diary `LIVE §6.2 PIN` and parity-1 restated; RDP S02 coherence restated;
Check B re-based with the reason (production's level-form literal is not the comparator for a `dl` component); parity record re-frozen;
sector probe; declaration Amendment 8; REVIEW §3.2b marked; register §1.-754; ledger DB1.4 LANDED. **Exhibits chain done (10:08):** the three comparator families re-run (R0 80 rows, MCE 13, HY 13, 0 failed) and merged; the six
landing examples WALLS PASS on the new DISCLOSURES; the model object exported FRESH; DD-DESC and KL regenerated. Final sweep 33/34: the
one FAIL is Check SCN S8 on the ten `PHASE_*` reports, owed at the DB1 phase close (T3, overnight).

