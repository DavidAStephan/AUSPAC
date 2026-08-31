# PRE-REGISTRATION — T4: THE FISCAL DE-DRIFT FLOW-GAP CLASS (overnight ladder; §A delegation)

<!-- repo-head: cbad22d6 | twin mod_sha1 53eca10626e7 | written 2026-08-31 BEFORE any T4
     measurement ran and BEFORE any edit. Authorization: the driver §A (the principal's
     "implementing your recommendations as we go without my review", quoted there). -->

## §1 THE MECHANISM — [stated] from code read this session

1. `AU_B_F/B_G/B_H` (joint :2191/:2194/:2197) de-drift their flow legs at the 0.75
   constants (`au_g_ib`, `au_g_g`×2, `au_g_c`, `au_g_ih`) while the projection grows at
   g* ≈ 0.556 — each leg contributes a CONSTANT ≈ (0.75−g*)/100 × its weight on the
   projection. Desk (weights from the compiled model, to be re-read exactly at run):
   B_H ≈ +(w_c+w_ih)·1.94e-3 ≈ +1.1e-3/q; B_F ≈ +w_ib·1.94e-3 ≈ +2.3e-4/q;
   B_G raw ≈ +(w_gc+w_gi)·1.94e-3 ≈ +4.5e-4/q before the stabilizer responds.
2. **The reader closure is LIVE into consumption** [stated, swept this session]:
   `AU_B_G → AU_TAU_G_GAP` (:2188, the stabilizer) `→ AU_TR_H_REAL_GAP` (:2278) and
   `AU_TR_H_FISC`/`AU_YF_H` — and `AU_TR_H_REAL_GAP` enters BOTH the consumption HOST
   (:1762, the `au_c_trwb` diff pair) and the consumption TARGET (:1774, the `beta_ct`
   legs). Also `AU_W_G_GAP` compounds the B_G bias into a debt-gap level.
   **Terminal (no readers — verified): `AU_CP_GAP`, `AU_W_F_GAP`, `AU_W_H_GAP`,
   `AU_W_N_GAP`, `AU_B_ROW`** — the credit-premium arm of the closure is wired but
   read by nothing (a Check-J-class fact worth recording in its own right).
3. So the S10-class disease has ONE remaining live route: fiscal balances → taxes →
   transfers → consumption, biased by a constant on every projection. History is
   untouched by any repair of the S1/S2/S10 pattern (the constants are 0.75 there).

## §2 THE STAGE — measure, then repair iff material (the T4 spec's branches)

**(i) MEASURE** (instrument `t4_fiscal_dedrift_probe.m`, the s1/s3 pattern: trend-ON
no-shock baseline T=400, late-window means; plus the same under a COUNTERFACTUAL run
with `qnm_dedrift`-style substitution OFF — i.e. today's model IS the biased case and
the 'sample' controls of S10 are not needed here; the counterfactual is the REPAIRED
model, so run 1 measures only): late-window levels/drifts of B_F, B_G, B_H,
TAU_G_GAP, TR_H_REAL_GAP, W_G_GAP, YF_H, and the consumption-target `beta_ct` leg's
contribution. **Materiality test (pre-registered): the bias is MATERIAL if the
`beta_ct·TR_H_REAL_GAP` term contributes ≥ 1e-4 (0.01 %) to the consumption target
level on the projection, OR any measured fiscal gap exceeds 1e-3.**
**(ii) if immaterial**: record the numbers, retire the lead, no edit — commit the memo.
**(iii) if material — THE REPAIR** (the ratified rate-series pattern, 4th application):
the de-drift constants INSIDE `AU_B_F/B_G/B_H` only read the EXISTING varexo
`AU_G_QNM` (%/q, /100 bridges; NO new exo; history ≡ 0.75 bit-identical by the asserted
one-rate premise; projection g_y*). ⛔ STAY rows re-swept and held: the RELATIVE
pairings (`au_g_g−au_g_y` in :2147/:2168), the discount factors `exp(−(au_g_y+π)/100)`
(:2206/:2215), every accumulation constant, and all host anchors. Edit sites:
`blocks/fiscal.mod` (the block source — verify the equations live there, not supply) +
regenerated `.inc`/joints via the pilot; `build_dbase.m`'s fiscal history recursions
must be checked for the PAIRED treatment (do its B_*/W_G history recursions use the
same constants? — if yes they keep using the CONSTANT value, which equals the series
on history; assert, don't assume).

## §3 PREDICTIONS (branch iii; scored against the run)

| # | prediction | band | kill clause |
|---|---|---|---|
| P1 | pre-repair biases match the §1 desk signs and orders (B_H ≈ +1.1e-3, B_F ≈ +2.3e-4, B_G-raw ≈ +4.5e-4 class) | ×/÷ 2.5 | opposite SIGN on any ⇒ my mechanism reading is wrong — stop, re-derive before any edit |
| P2 | post-repair: every measured fiscal projection gap falls by ≥ 90 %; TR_H_REAL_GAP → ~0; the consumption target's beta_ct leg → ~0 | — | < 50 % fall ⇒ a second constant class is live — stop, attribute |
| P3 | history/trend-OFF bit-identical; PILOT ALL PASS | — | broken ⇒ REVERT |
| P4 | the triple moves < 0.003 on every pair and ALL THREE walls hold (consumption's projection path shifts slightly through the target) | walls 0.013/0.022/0.020 | any wall FAIL ⇒ REVERT (ladder STOP rule §B.6 does not fire on a reverted stage) |
| P5 | ratchets at pin (99/12); value moves in the RBA1 class, 0 sign flips, 0 verdict transitions | — | flip/transition ⇒ STOP, attribute; revert unless adjudicated |
| P6 | PF battery 0 aborts; gObs margins move ≤ 0.1 of wall each | — | NEW abort ⇒ stop and attribute |
| P7 | dims: endo/exo/param UNCHANGED (no new symbols — the existing series gains readers) | — | — |

**Controls:** C1 the leg-sum of each B_* equation reproduced by the instrument < 1e-9
(the PB-1 class). C2 the repaired model under a `qnm`-'sample' projection (AU_G_QNM held
at 0.75) reproduces the PRE-repair biases (the control FIRES — the S10 NC pattern
covers this stage free of charge since the same series drives it). C3 Check W: verify
whether any of the 11 frozen reports' CONTENT moves (govt_shock/tot_parking read fiscal
paths in deviations — trap: deviations cancel constants, so prediction: frozen content
does NOT move except stamps; if it does, §B.4(W) applies — full re-freeze with
`--register=` in the same commit, trap 54).

## §4 NON-NEGOTIABLES
`dynare/` READ-ONLY. `theta_dem` LOCKED. The relative-pairing/discount/anchor STAY rows
held. Kills recorded as fully as landings. Commit per §A.2 only on the green state, with
the register entry (§1.-23x) in the same commit.

---

# RESULTS — battery `T4A` (2026-08-31), scored against §3

| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | de-drift legs +1.1e-3/+2.3e-4/+4.5e-4 (×/÷2.5) | **+1.1804e-3 / +2.5040e-4 / +4.6411e-4** — within 10 % of desk on all three | **HELD** |
| P2 | post-repair: every fiscal gap falls ≥ 90 % | ⛔ **THE KILL FIRED (< 50 %): the gaps fell only 2–4 %** (B_H 3.007e-2 → 2.888e-2, TAU_G 7.797e-2 → 7.752e-2, TR 0.582 → 0.579). **Attribution (the kill's duty, measured term-by-term):** the repair's OWN legs fell ≥ 99 % (post-repair −2.5e-6/−1.8e-6/−1.5e-6 vs the +1.2e-3 class; C1b live-form closes 1.791e-10; the constant-form C1 now FAILS by exactly 1.183e-3 — the control proving the repair compiled). **The parked LEVELS belong to a SECOND, unrepaired class: parked baseline drivers flowing through correctly-ported accounting — `AU_Y_GAP` +6.74e-2 (a +6.7 % output-gap LEVEL parked late in the no-shock trend-ON projection), the `AU_I_H/G/F_GAP` complex at −0.1035 (all three IDENTICAL ⇒ one upstream object), `AU_REV_RES_GAP` +1.295 — with the tax stabilizer (TAU_G/GST/PAYG/CIT) responding.** My prereg mis-attributed the levels to the de-drift class; the de-drift class was real but an order smaller. The G24-landmine claim TRANSFERS to this new lead (TR's park is stabilizer-driven, not de-drift-driven) — the run-1 probe comment saying T4 clears it is WITHDRAWN | **MISSED as written; kill fired; attributed** |
| P3 | history bit-identical; PILOT ALL PASS | PILOT ALL PASS; fiscal.m seam assert in-log | **HELD** |
| P4 | triple moves < 0.003; walls hold | **0.0005 / 0.0072 / 0.0066 — UNCHANGED at the printed digits; ALL THREE walls pass** | **HELD** |
| P5 | ratchets at pin; RBA1 class | TOTALGAP 99 = pin, INSIDE 12 = pin; category line identical; **102 value moves, 0 sign flips, 0 verdict transitions** | **HELD** |
| P6 | 0 aborts; gObs ≤ 0.1 moves | 0 aborts; **gObs margins IDENTICAL to S12A's six lines** | **HELD** |
| P7 | dims unchanged | endo 317 \| exo 112 \| param 680 \| mod_sha1 4b72c8e435eb | **HELD** |

**Controls:** C1 (constant form) fired post-repair at 1.183e-3 exactly as §2's note requires;
C1b (live form) 1.791e-10; the fiscal.m paired seam asserted. C3: 9 of the 11 frozen
reports moved CONTENT with the battery (the projection baseline shifted slightly through
the transfers feed) — §B.4(W) applied: the record RE-FROZEN AND RE-SEALED from the T4A
set (`--register=§1.-235`), Check W PASS.

**Disposition:** **T4 STANDS** — a correct, complete repair of its own object (the fiscal
de-drift class, ≥99 % removed), with P2's magnitude prediction refuted and the kill
honoured: the parked fiscal LEVELS are a DIFFERENT object, now named and measured —
**the parked no-shock baseline drivers (Y_GAP +6.7 %, the shared I-gap complex −0.103,
REV_RES +1.30)** — recorded as the T4-successor lead (the §1.-103/T7 LEVEL-park family
seen on the BASELINE; nothing walls projection gap LEVELS today). Goes to the morning
packet and the next driver; NOT chased tonight.
