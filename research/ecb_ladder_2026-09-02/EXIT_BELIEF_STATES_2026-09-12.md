<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 3f741049191c | repo-head: d90b909d | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-12 -->
# THE BELIEF-STATES SESSION'S EXIT — close-out memo, 2026-09-12

**Driver:** `NEXT_SESSION_BELIEF_STATES_B1_B2_32.md` (rows B1, B1b, B2, 3.2b). **Outcome: the stop in its §6 — "3.2
reverts (Phase 3 re-parks)"** — reached with a measured reason, as pre-registered in `research/lean/ROW_3.2b.md`. This memo
adds no new measurements. Every number here is the cited row's own.

## 1. The rows
| row | commit | verdict | what it settled |
|---|---|---|---|
| B1 §1.-390 | `fc61a1f6` | LANDED `L64A` | The twelve insulated belief laws (`au_pac.mod:2074-2110`) are `AU_BS_*` joint-model states, read by nothing. Both scored CSVs are byte-identical to HEAD: an exact null |
| B1b §1.-391 | `d6a41254` | LANDED `L65B` | `eps_i`/`eps_s` fire `res_bs_i_gap`/`res_bs_s_gap` 1:1 at every battery impulse site. A second exact null. On histories, production's certificate starts every `b_*` at 0 |
| B2 §1.-392 | `3f49b2e2` | REVERTED (dry runs) | Both literals re-pointed: KILL (4) plus clause 2. The split runs put 3 kills and clause 2 on the wage literal `AU_PV_U` alone; `eps_s/consumption` is a conjunction. Ruling R31: zero histories |
| B2a §1.-393 | `d90b909d` | LANDED `L67A` | `AU_PV_YH` alone reads `AU_BS_*`, with no sign move anywhere. The realised-for-belief substitution is gone from one of the two landed literals |
| 3.2b §1.-394 | (this commit) | REVERTED (dry run) | All three of 3.2's kills are gone and the payload stays (`eps_i/RER` −0.480, 36 % of certified). ⛔ KILL (2) on `eps_ustar/RER` and `eps_pop_bar/RER`, both pre-registered. **Phase 3's revert #3** |

## 2. The finding
The belief states did the job BS1 (§1.-389) scoped them for. The realised-for-belief substitution M11 blamed for 3.2's
`eps_g` kills is real: reading the insulated states removes those kills. What stops 3.2b is the other half of the
same swap. On the two permanent-supply shocks, the retired shortcut `−au_s_uip·AU_I10Y_GAP` is the only right-signed term in
the twin's `AU_S_GAP`. At HEAD it contributes +0.02793 / +0.02688 against a price leg of −0.00117 / −0.00073, with ToT and `s_bar` at 0. The
belief states barely move on those shocks. Production gives those legs their sign through `alpha_s_nfa`, which carries 77–82 % of its certified
depreciation there (M4, §1.-328; row 3.7), and the twin has no NFA leg. **So a UIP port on belief states needs a right-signed
carrier for these two legs first; production's is the NFA leg** `[inferred]`: whether porting it suffices in the twin is unmeasured
(M4: NFA is 6.6/9.9 % of L35B's twin gap). That is a sequencing finding, not a defect in 3.2b's construction: probe C1/C2 hold to ≤ 5.7e-16, and the open-loop
forecast called both kill values to ±0.001 before the run.

## 3. State left behind
Phase 3 is **RE-PARKED**. The re-armed series is spent: 3.1 §1.-367, 3.2 §1.-386, 3.2b §1.-394. Un-parking it is not a
ladder decision. `financial.mod`/`.m` are at HEAD. `apply_3_2b.py`, `snap_3.2b/` and the instrument `w32b_uip_probe.m` are
kept. `AU_PV_U` stays on live states, disclosed (§1.-392). No pin moved in 3.2b, and R25a/R30 are unspent.

## 4. For the principal
1. **The FX chain's order.** 3.2b re-lands only once the two legs do not flip. **An R8 entry is measured-refused**: §1.-344's minimum
   is 0.7043/0.7908 over four archived states, 0 of 2 eligible; HEAD today, from this dry run, is 0.708/0.795. That stands even though
   3.2b puts them at −1.6 % / −0.25 %. One candidate route is **3.7** (port `alpha_s_nfa`, which is not the closed `kappa_nfa`)
   `[inferred]`, and its sufficiency is unmeasured. The other is §1.-344's: close the FX port negative with this measurement
   as the reason. 3.7 is PARKED-BEHIND and is yours to authorise.
2. **Un-parking Phase 3**, whether after 3.7 lands or on a different route.
3. **HY `fx_phase` C-H2** (§1.-393): the ratio rose 0.243354 → 0.244447, inside tol. That is an UPWARD move, which the NO-GROW writer
   refuses, so the line stays false until it is ruled on. The HY `fx_q1` tightening re-pin is owed to an armed run.
4. **R31 (zero belief histories)** is provisional under §5(4), with its falsifier and reversal in `PROVISIONAL_RULINGS.md`.
5. **An instrument fix is owed.** `clause3_scan.py` prints `twin_at_cert_peak` through string slices, `[:12]` in the kill row
   (`:288`) and `[:11]` at `:323` and `:187`, so a number in scientific notation loses its exponent in the report. All three
   sites need the fix. The kill logic is unaffected.
