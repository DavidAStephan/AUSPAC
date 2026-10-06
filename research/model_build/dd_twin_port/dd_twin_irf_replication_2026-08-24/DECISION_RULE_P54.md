# DECISION RULE P54 — PORT ROW #1: the POLICY block (the Taylor rule's speeds)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: fd1ba3158293ea70de260c09a5f3b1e51848f4df (VERIFIED = `git hash-object dd_twin/model/consumption_joint.mod` AND = twin_model_object.json's stamp, at session start) | repo-head: 0f27270f | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

**PRE-REGISTERED BEFORE ANY EDIT OR RUN.** Driver `research/sessions_archive/NEXT_SESSION_dd_twin_IRF_REPLICATION.md`
§1 **row 1**, executing the principal's delegated ruling (§0 of that driver = memo recommendation (A),
register §1.-141(5)).

**Numbering.** The driver's §2 says *"numbering continues from P53"* and then parenthetically
*"P54 is row 3"*. Those conflict once the order was re-derived. This file takes the general rule —
numbers track RUNS in order, as P52 (run 1) and P53 (run 2) did — so **P54 = row 1 (policy)** and the
driver's row-3 label is corrected in place to "the P52/P53 re-application" with no pre-assigned number.

## §0 BASELINE, VERIFIED BEFORE ANYTHING (driver §2 step 1)

`git hash-object dd_twin/model/consumption_joint.mod` = `fd1ba315…` = `twin_model_object.json`'s
`stamp.mod_sha1` ✅ (counts 132 endo / 82 orig / 50 aux / 48 exo / 265 param).
Check W **PASS** (11 frozen reports, no drift, 11 verdict tokens). Checks T, V, X, Y, U **PASS**.
Check Z **FAIL (14 findings)** — the pinned state, not a broken guard.
Live token: `EQUIVALENCE (DIAGNOSTIC): INSIDE 4; NEAR 9; ATTRIBUTED-UNPORTED 93 [employment 15,
policy 13, exports 11, imports 10, fiscal 10, ib_nm 9, financial 8, housing 5, wages 5, pQ 4,
consumption-remainder 2, mining 1]; NULL 18; DEFECT 14`.

## §1 THE OBJECT — derived from the compiled model, and ⛔ A LEDGER PREMISE FALSIFIED ON THE WAY

Production's live rule (`au_pac.mod:2291`):

```
i_gap = lambda_i*i_gap(-1) + (1 - lambda_i)*(alpha_i_live*pi_au_gap(-1) - beta_u*(100*u_gap(-1))) + eps_i;
```
`model_facts.py`: `lambda_i` 0.9576, `alpha_i_live` 0.3001 (`:1176` `= alpha_i`, last-wins), `beta_u` 0.644.

The twin's live rule (`simulation/estimation/policy/model.inc`, read — not the block placeholder):

```
AU_I_GAP = au_taylor_rho*AU_I_GAP(-1) + au_taylor_pi_r*AU_PI_GAP(-1) + au_taylor_u_r*AU_U_GAP(-1) + res_AU_I_GAP;
```
at the **native §1.-79 OLS estimates** `au_taylor_rho` +0.9615795805098047,
`au_taylor_pi_r` +0.04111171180216968, `au_taylor_u_r` −0.0228738145383458.

**The two forms are algebraically the same equation** — the twin writes production's reduced form
because `dyn_ols` is linear in parameters. So the port is a pure re-parameterisation:

| twin parameter | ported value | from |
|---|---|---|
| `au_taylor_rho`  | **+0.9576**       | `lambda_i` |
| `au_taylor_pi_r` | **+0.01272424**   | `(1 − lambda_i)·alpha_i_live` |
| `au_taylor_u_r`  | **−0.0273056**    | `−(1 − lambda_i)·beta_u` |

**No 100× bridge, and its absence is the correct port** — verified, not assumed: the certified column
is `unemployment_gap_pp = 100*u_gap` (`research/comparators/standard_shocks_2026-08-19/make_shock_csvs.m:123`) and
the twin's `AU_U_GAP` is compared to it **unscaled** (`shock_legs.m:25`), so `100*u_gap` (production, pp)
and `AU_U_GAP` (twin, pp) are the same object and `beta_u` ports at face value. Likewise
`pi_au_gap` and `AU_PI_GAP` are both %/q. **"The rule's activity leg exactly as production" is therefore
already true of the FORM; only `beta_u` was native.** [stated]

What the port does, in structural terms:

| | native | ported | ratio |
|---|---|---|---|
| smoothing `rho` | 0.961580 | 0.957600 | — |
| LR inflation `alpha` | 1.070048 | 0.300100 | **×0.280** |
| LR slack `beta_u` | 0.595356 | 0.644000 | **×1.082** |
| impact `pi_r` | 0.0411117 | 0.0127242 | ×0.310 |
| impact `u_r` | −0.0228738 | −0.0273056 | ×1.194 |

### ⛔ C-3 IS FALSE AGAINST THE COMPILED MODEL — and the driver's row-1 text inherits it

The ruled ledger says (`dd_twin/aux/equivalence_ledger.txt`, rows `UP-policy` and `UP-policy-pibar`;
prose `PERMANENT_DIFFERENCE_LEDGER.md` §C-3): *"endogenous `AU_PIBAR` with indexation vs production's
**exogenous** `pibar_au`"*, and the driver's row 1 repeats it as *"C-3 exogenous `pibar_au` —
production's target object"*. **Both are wrong.** From the compiled model:

- `pibar_au` is **ENDOGENOUS** (`model_object.json`; `au_pac.mod:2335`):
  `pibar_au = lambda_pibar*pibar_au(-1) + (1-lambda_pibar)*((1-omega_pibar)*pi_ss_au + omega_pibar*pi_au(-1)) + eps_pibar_au;`
- The twin's `AU_PIBAR` is that law, term for term, at `lambda_pibar` 0.93 / `omega_pibar` 0.30 /
  `pi_ss_au` 0.625 — the **same three compiled constants** — indexing to the same object (production's
  `pi_au` is CPI inflation; the twin's `100*diff(log(AU_PQ))` is CPI inflation, `AU_PQ = au_cpi`,
  `build_dbase.m:173`).

So the anchor is **already a faithful port**, and there is no "exogenous target object" to move to.
**This rule therefore ports the SPEEDS only and changes no anchor economics.** Acting on C-3 as
written would mean porting production to an object production does not have (driver §4: production is
authoritative). The consequence for the ledger is recorded in §5 and raised to the principal —
**this rule does not touch the ledger**, because the ledger is a RULED artefact.

### Also in scope (hygiene, numerically a NO-OP — pre-registered so it is not a surprise in the diff)

1. `au_lambda_pibar` / `au_omega_pibar` / `au_pi_ss` are **typed literals** in `blocks/policy.mod`
   (0.93 / 0.30 / 0.625) while `build_dbase.m` READS the same three from `model_object.json` to build
   the `AU_PIBAR` series. Two copies of one constant is the WALL-10 pattern the block's own header
   names. They become **READ** in `policy.m` (`pprod`), exactly as `build_dbase.m` does.
   **Predicted numerically identical to 1e-16** — the literals already equal the compiled values.
2. The native OLS is **kept and re-run every cycle**, reported as a NATIVE COMPARATOR and then
   overwritten by the port before `cherrypick`. This is deliberate: see §4 F-1.
3. Driver §3's queued item: `parity/monetary_irf.m:460`'s stale `production b2_c = −0.0137` (live
   **0**, CLOSED NEG 2026-08-18) is corrected, and the bullet immediately below it — which claims the
   rule's *"free estimates land on production's"* — is restated, because after this port they are no
   longer the live values. Named token in the register.

## §2 PREDICTIONS

- **P54-A (the DEFECTs this row owns).** `eps_pibar_au`/`policy_rate_ann_pp` and `/policy_rate_qtr_pp`
  **stop being DEFECT** (cert +0.150478 @Q25 vs twin −0.339811 @Q18, a sign MISS). Mechanism, from the
  report's own numbers: on a +1pp target step `AU_PI_GAP` jumps sharply NEGATIVE on impact (the anchor
  moves, realised inflation has not), and at `alpha` = 1.07 that impact cut (twin −0.0850 %/q @Q18)
  beats the later positive hump that slack produces (twin `u_gap` −0.185, contributing ≈ +0.110 %/q at
  its own peak). The port cuts the impact leg to 28 % and raises the slack leg 8 %, so the **positive**
  extremum is predicted to become the peak — production's own ordering. Genuinely a prediction: the
  certified path crosses zero three times and the pin already records this leg's peak statistic as
  fragile (recorded, NOT used to soften anything).
- **P54-B (⛔ the honest one: `policy` 13 is NOT predicted to fall much).** The driver's row-1 column
  says "policy 13 → lower". Measured against the live report, most policy-rate legs miss on
  **magnitude inherited from slack, not from the rule**: on `eps_s` the twin's `u_gap` is +2.595 pp vs
  certified +0.679 (3.8×) and the slack channel carries ≈ 83 % of the twin's −0.997 %/q policy peak;
  applying the port's ×1.082 slack / ×0.280 inflation re-weighting to the report's own peaks moves
  that ≈ −5 %. The `eps_s` policy gap is **employment's** (the harness says so itself: *"inherits the
  worse Taylor input unemployment_gap_pp -> employment"*). Predicted: `policy` **13 → 13 ± 2**, and the
  ratchet closes at rows 7–8 (trade, employment), not here. Recorded now so it is not re-discovered
  as a failure later.
- **P54-C (the K3 accounting — see §3).** The two `eps_pibar_au` DEFECTs, once retired, most likely
  become `ATTRIBUTED(unported:policy)`, i.e. `policy` 13 → 15 **raw**. That is a leg moving from the
  strictly worse category to the weaker one, not a new miss.
- **P54-D (genuinely unknown — DETERMINACY).** `alpha_i_live` = 0.3001 is a **sub-unit** long-run
  inflation response; production is determinate with it because REGIME=0 is backward-looking, and the
  twin is too (PAC expectations minted off a backward companion). But the twin's price block is
  UNPORTED and 5× slower to error-correct (`au_ecm_pac_pq` 0.0491 vs 0.2577), so the nominal loop is
  *less* self-reinforcing, not more. Predicted: PILOT GATE ALL PASS, BK determinate. **If it is not,
  that is the measurement that says pQ must precede policy — a re-derivation of the order from a
  measurement, which the driver permits, and NOT a licence to widen anything.**
- **P54-E (tokens).** Retained: PF PHASE-0, PF PHASE-2, PF PARITY, PF E2/E3, PF GATES, PILOT GATE,
  PARITY 2 `ALL WALLS PASS`, PARITY 3 `WALLS PASS`, CUTOVER `ALL WALLS PASS`, RB3A `KILL at K0`.
  May move in their counts: PARITY 1, SHOCK BATTERY, PHASE ATTRIBUTION. The block token changes
  `POLICY BLOCK: ESTIMATED` → **`POLICY BLOCK: PORTED`** (consumption's `PORTED + MINTED` precedent);
  `run_pilot.m`'s documented token list is updated with it.
- **P54-F (dims + provenance).** Twin dims **UNCHANGED 132/82/50/48/265** — no variable, no parameter,
  no auxiliary is added; three parameter VALUES move. Check V: `au_taylor_rho`/`_pi_r`/`_u_r` reclassify
  ESTIMATED → **PORTED**, `au_lambda_pibar`/`au_omega_pibar`/`au_pi_ss` IMPOSED → **PORTED**, no OPEN,
  no UNTAGGED, no value mismatch.
- **P54-G (the knock-on I must not be surprised by).** `blocks/financial.m:126` DERIVES the 10-year
  EH weights `au_i10y_i0` / `au_i10y_i1` from `au_taylor_rho`, and runs AFTER policy in the chain.
  `rho` 0.961580 → 0.957600 therefore moves the term structure slightly — which is why the CHAIN is
  re-run and never the block driver (driver §2 step 4). Predicted: small, same sign, `financial`
  ratchet unchanged.

## §3 KILL CLAUSES — symptom only, no wall touched

- **K1.** Any TIER-1 wall fails (PILOT GATE; PARITY 2 T1–T7; PARITY 3; CUTOVER; PF PHASE-0/2 and the
  three PF exhibits) → stop, diagnose, preserve. No wall widened in either direction.
- **K2.** A nominal path breaches SANE/nominal bounds, or reversion fails → stop and diagnose.
  ⚠ This is the clause `alpha` = 0.3001 is most likely to trip; it is a STOP, never a re-tune.
- **K3 — as written in P52 §2, with ONE accounting definition pre-registered here.**
  The port is KILLED if **either**
  (i) the run creates **any DEFECT not on `equivalence_pin.txt`**, or
  (ii) any block's `ATTRIBUTED(unported:<block>)` count exceeds
       `pin(<block>) + (number of that block's pinned DEFECT lines this run retires)`.
  **Why (ii) is a definition and not a widening.** A DEFECT line and an unported line are the SAME LEG
  in two states, and DEFECT is the strictly worse one; the pin's monotone-downward intent is that no
  leg gets worse. Reading a DEFECT→ATTRIBUTED transition as a "rise" would kill a port for succeeding —
  which is exactly what happened to P52 (§1.-141(3): three counts rose as three DEFECTs retired) and
  what the S-4 memo's option (B) asked the principal to rule on. **The conservative half is kept in
  full: no leg may newly become unported, and the PIN IS STILL ONLY EVER MOVED DOWNWARD** — a raw count
  above its pin is reported as-is and NOT written into the pin. Both the raw and the conserved numbers
  are reported. This is stated before the run; it is not available afterwards.
- **K4.** Any token outside P54-E's named set moves → S-1.
- **K5.** This row fails twice with different approaches → S-4, a ruling.

## §4 THE TRAPS THIS ROW WALKS INTO — named before the run

- **F-1 ⚠⚠⚠ THE ARCHIVE-OF-A-NATIVE-ESTIMATE SELF-ERASES, and Check V would FAIL on it.**
  The P48 template archives natives by reading `aux/twin_model_object.json` — which the seal cycle
  **re-exports at the end of every cycle**. So the next run's "ARCHIVED NATIVE" is the PORTED value.
  `blocks/consumption_block_report.txt` already shows this: its ARCHIVED NATIVE
  `au_ecm_pac_consumption` +0.2006 is byte-identical to its PORTED +0.2006. Consumption survives only
  because the two happen to coincide. **Policy would not** (0.961580 vs 0.957600) — and Check V
  compares **every** tagged line against the live value, so a classified archive line carrying a
  superseded number is a hard FAIL, not a note. Two consequences:
  1. `policy.m` **re-runs the native OLS every cycle** and prints it under a header that classifies to
     nothing (`comparator` → `None` in `check_provenance.py`'s HEADER_RULES) — a native estimate that
     is re-derived from data can never go stale, which is the doctrine's own answer.
  2. The consumption defect is REPORTED, with its one-line fix, and queued for row 2's seal cycle —
     not fixed here (scope). It is live-but-harmless today.
- **F-2** `run_pilot.m`'s header documents `POLICY BLOCK: ESTIMATED` as the expected token; it changes.
- **F-3** `probes/brake_strength_probe_report.txt` and `probes/phase_probe_report.txt` quote the native
  `au_taylor_u_r` / `au_taylor_rho`. They are NOT in the chain and NOT in the sealed record, and Check T
  scans `*.m`/`*.mod` only — so they go stale silently. Disclosed, not fixed (they are dated probe
  evidence, i.e. history).
- **F-4** Check V's classifier takes the section header, and `\bestimated\b` is matched BEFORE
  `\bported\b`. The PORTED header must not contain the word "estimated".
- **F-5** MATLAB exit 137 at teardown is the known segfault (§1.-66) — judge by report tokens only.
  Each run is 6–10 min and they cannot overlap; the chain and the PF battery are SEPARATE background jobs.

## §5 WHAT THIS RULE DOES **NOT** DO

- It does not touch `equivalence_ledger.txt`. The C-3 finding above **removes** the factual basis of a
  ruled licence (`UP-policy-pibar` licenses tiers 2,3 on **every** leg of `eps_pibar_au` on the strength
  of "a residual impulse to an AR-with-indexation is not a clean target step" — production's
  `pibar_au` is exactly such an AR-with-indexation, driven by exactly `eps_pibar_au`). Withdrawing a
  licence makes Check Z **stricter**, which is the safe direction — but the ledger was RULED by the
  principal, and re-ruling it is theirs, not mine. It is raised in `FINDINGS_P54.md` §5 with the exact
  edit, and left unmade.
- It does not widen a wall, move a band, license a sign, edit or re-run production, or commit anything.
