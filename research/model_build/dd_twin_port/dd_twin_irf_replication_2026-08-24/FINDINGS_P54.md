# FINDINGS P54 — the POLICY port: ⛔ KILLED AT K1, and the kill MEASURES the port order

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1 (baseline, restored): fd1ba3158293ea70de260c09a5f3b1e51848f4df | repo-head: 0f27270f | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

Rule: `DECISION_RULE_P54.md` (pre-registered, **not edited after the run**). Probe:
`PROBE_P54A.md` (pre-registered, with a pre-run amendment recording that its first execution was
void — see §3). Evidence: `p54_killed/` (the chain reports, both PF reports, the two run logs, the
live parameter files) and `p54_code.patch` (the complete code diff; `git apply` re-creates it).
**`dd_twin/` is RESTORED to HEAD `0f27270f`** — `git hash-object dd_twin/model/consumption_joint.mod`
= `fd1ba315…` = the twin object's stamp; Check W PASS; T/V/X/Y/U PASS; Check Z FAIL at its pinned 14.
Production untouched and not re-run. **Nothing committed.**

## §1 THE HEADLINE

The port was **correct by the compiled model, landed exactly, kept every chain wall — and was
killed at K1 by ONE number**: PF PHASE-2's terminal-condition fixed point returned
`CORRECTNESS relres = 1.384e-10` against a **1e-10** wall, where the sealed baseline reads
**2.633e-11**. No wall was touched, in either direction.

**Scored against the rule's own predictions:**

| | prediction | outcome |
|---|---|---|
| P54-D (determinacy) | PILOT GATE ALL PASS, BK determinate | ✅ **ALL PASS** — production's sub-unit `alpha_i_live` = 0.3001 does *not* cost the twin determinacy |
| P54-E (tokens) | the ten named tokens retained | ⛔ nine retained; **PF PHASE-2 FAILED** (the tenth). PARITY 2 `ALL WALLS PASS` (T1 1.665e-16, T2 1.030e-08, T3 = the imposed `theta_ibm` 0.994900, T7 inside), PARITY 3 `WALLS PASS`, CUTOVER `ALL WALLS PASS`, PILOT GATE `ALL PASS` (73 walls incl. WALL 6 and its negative control), PF PHASE-0 `PASS`, DESIGN II MINT `ALL PASS`, STEP 5 `ALL PASS`, PAC HOST PROBE `REPRODUCED` |
| P54-F (dims/provenance) | 132/82/50/48/265 unchanged, `POLICY BLOCK: PORTED` | ✅ token moved as predicted; no variable, parameter or auxiliary added |
| P54-G (financial knock-on) | small, same sign | ✅ `au_i10y_i0` 0.5149308491 → **0.4854053822** (`au_i10y_i1` 0 both) — the predicted `rho` knock-on, measured |
| P54-B (`policy` 13 not falling much) | **untested** — the equivalence battery is downstream of the PF battery and was never reached | recorded as unscored, not as confirmed |
| P54-A (the two `eps_pibar_au` DEFECTs) | **untested**, same reason | unscored |

The port itself landed to the letter: `au_taylor_rho` +0.9576000000 = `lambda_i`,
`au_taylor_pi_r` +0.0127242400 = `(1−lambda_i)·alpha_i_live`, `au_taylor_u_r` −0.0273056000 =
`−(1−lambda_i)·beta_u`, `PORT LANDED : true`. Side result, measured and not predicted: PARITY 1's
monetary consumption peak moved **−0.985902 % @Q18 → −0.931477 % @Q17** (certified −0.7276 @Q10;
128.0 % of certified, from 135.5 %). WALL P3 still reads `false`. PARITY 3's `ln_C` moved
+1.908 → **+1.847495 @Q14** against certified −0.3590 @Q13 — still sign-false, which is the
consumption income object's DEFECT and belongs to the re-application row, not to this one.

## §2 ⭑⭑⭑ WHAT THE KILL MEASURES — the INFLATION leg, isolated by a probe

The rule's K1 says *stop, diagnose, preserve*. The diagnosis is a measured three-point ladder, not
an argument. Every number is the same probe (`pf_phase2_probe`) on the same wall:

| configuration | terminal fixed point, `relres` | verdict (wall 1e-10) |
|---|---|---|
| **baseline** — all three speeds NATIVE (sealed record) | **2.633e-11** | PASS, 3.8× headroom |
| **probe A2** — `rho` and `beta_u` PORTED, `alpha` NATIVE | **5.424e-11** | PASS (2.1× worse than baseline) |
| **P54** — all three PORTED | **1.384e-10** | ⛔ **FAIL** (a further 2.6×; 5.3× off baseline) |

Both halves of the port cost conditioning, and **the inflation leg is the one that crosses the
wall.** The other legs of the same probe say where the loss is *not*: the LIVE SEED solve did not
degrade at all — it improved, 1.968e-15 (baseline, `AU_HH_DIR` @Q396) → 6.601e-16 (P54, `AU_YER`
@Q74) — and PF PHASE-0 passed throughout. So this is not a PF solve that got worse; it is
specifically **the terminal condition**, which is exactly a long-run object.

**The mechanism** [inferred from the ladder + the compiled model, not measured by a decomposition]:
production's long-run inflation response is `alpha_i_live` = **0.3001**, i.e. **sub-unit**, so the
long-run *real* rate response to inflation is negative. Production carries that safely — REGIME=0
is backward-looking, and its price block error-corrects at `b0_pQ`-speed 0.2577. **The twin's price
block is UNPORTED and error-corrects 5× slower** (`au_ecm_pac_pq` 0.0491, ledger row `UP-pQ`). Cut
the rule's inflation response by 72 % while the block it reads is still the native, sluggish one,
and the nominal loop's damping is supplied by neither: the stochastic model stays determinate
(PILOT GATE passed), but the *terminal* condition of the forward-expectations variant loses the
conditioning it had. This is the ledger's own **D3 / C-7 "nominal near-unit-root"**, showing up in
the one place a long-run object is asserted to a hard tolerance.

**⛔ THE CONCLUSION IS ABOUT THE ORDER, NOT ABOUT THE PORT.** Nothing here says production's rule is
wrong or that the twin should not carry it. It says the rule **cannot be given production's
inflation response while the price block it reads is native** — the rule and the block it reads are
one object, and porting half of it is the §1.-77 half-port class again, met on the nominal side.
The driver's own row 2 said to *measure* this rather than assume it (*"the rate response is the
rule READING the price block; the D3 loop is where the 5.8× lives or does not"*). It is now
measured, and it points the other way from the order the driver derived.

**⚠⚠⚠ AND THE TEMPTING HALF-PORT IS REFUSED, EXPLICITLY.** Probe A2 shows a configuration that
PASSES the wall: `rho` and `beta_u` ported, `alpha` native. **It is not shipped and must not be.**
It is not production's rule and not the twin's — it is a third object nobody estimated, and it is
*worse economics* than either: it makes the slack leg 8 % stronger while leaving the inflation leg
3.57× production's, so the twin's already 2–16× oversized policy-rate response would grow on the
slack-dominated shocks. A configuration that passes a wall because two errors were left in place
is the P52 cancelling-errors finding, restated. The probe is a diagnostic; it is not a candidate.

## §3 ⚠⚠⚠ A PROBE THAT EDITS `parameter-values.inc` IS A SILENT NO-OP FOR EVERY MCE OBJECT

The probe's first execution returned **bit-identical numbers to the killed run in every digit**
(`1.384e-10`, `1.275e-09`, `dynatol.f 7.244e-11`, 6 iter, `AU_YER @Q74`). A parameter change that
moves nothing in the 4th significant figure has not arrived; it is not a finding about the
parameter. It had not arrived:

- `pf_phase0_probe:64` → `build_joint_pf`, which aggregates
  `dd_twin/simulation/estimation/*/parameter-values.inc`. That build **did** take the probe value.
- `pf_phase2_probe:87` → **`build_joint_mce()`, which TRANSFORMS `dd_twin/model/consumption_joint.mod`**
  — the stochastic joint the CHAIN wrote — and never reads the estimation folder. So the MCE
  variant still carried the ported value and the terminal fixed point was re-measured on the thing
  the probe was trying to remove.

This is a general trap for this repo, recorded as such: **the two PF variants are built from
different sources**, and any future probe that reaches for the cherrypicked file will silently
re-measure the unchanged model on every phase-2 object. The corrected probe set the value in
*both* sources; the amendment was written into `PROBE_P54A.md` **before** the second run.

⭑ It is also the reassuring half of the diagnosis: it proves the killed run's 1.384e-10 is the
ported rule reaching the MCE model, not a build artefact.

## §4 ⛔ C-3 IS FALSE AGAINST THE COMPILED MODEL — a ruled licence resting on a wrong premise

Found while deriving the object, before any edit; it is the reason this rule ported the speeds only.

The ruled ledger (`dd_twin/aux/equivalence_ledger.txt`) says, twice:

- `UP-policy … speeds; endogenous AU_PIBAR with indexation vs production's **exogenous** pibar_au (C-3)`
- `UP-policy-pibar | PORT | 23 | * | eps_pibar_au | | policy | the instrument object itself differs on this shock (C-3): a residual impulse to an AR-with-indexation is not a clean target step`

and the prose ledger's C-3 row reads *"`AU_PIBAR` is an endogenous AR with indexation; production's
`pibar_au` is exogenous"*, prescribing *"the S-port of the policy block should carry production's
exogenous target"*. The driver's §1 row 1 inherits it as *"C-3 exogenous `pibar_au` — production's
target object"*.

**Against the compiled model, `pibar_au` is ENDOGENOUS** (`model_object.json`; `au_pac.mod:2335`):

```
pibar_au = lambda_pibar*pibar_au(-1)
         + (1 - lambda_pibar)*((1 - omega_pibar)*pi_ss_au + omega_pibar*pi_au(-1)) + eps_pibar_au;
```

and the twin's `AU_PIBAR` is that law **term for term**, at the **same three compiled constants**
(0.93 / 0.30 / 0.625), indexing to the **same object** — production's `pi_au` is CPI inflation and
the twin's `100·diff(log(AU_PQ))` is CPI inflation (`AU_PQ = au_cpi`, `build_dbase.m:173`;
`shock_legs.m:8` names the twin's price host as the CPI). The anchor is **already a faithful port**.
There is no exogenous target object to move to, and acting on C-3 as written would have meant
porting production to an object production does not have.

**Consequences, and what was deliberately NOT done.** `UP-policy-pibar` licenses tiers 2 and 3 on
**every leg of `eps_pibar_au`** on the strength of a premise that is false. Withdrawing it makes
Check Z **stricter**, which is the safe direction — but the ledger was RULED by the principal
(§1.-140) and re-ruling it is theirs. **The ledger is untouched.** The exact edit, for the
principal:

- `UP-policy`: replace the C-3 clause with the true difference — *speeds; the rule's inflation
  response reads a price block that is itself unported (D3/C-7)*. The row's tiers, legs, shocks,
  cap and block are unchanged; only the text is wrong.
- `UP-policy-pibar`: **delete, or re-justify.** Its stated reason does not survive the compiled
  model. Deleting it moves the two `eps_pibar_au` policy-rate legs — already `DEFECT` today, so the
  immediate Check Z count does not move — but it removes an unearned licence from every *other*
  `eps_pibar_au` leg.
- The prose `PERMANENT_DIFFERENCE_LEDGER.md` §C-3 row and its §B pointer need the same correction.

⚠ The broader lesson is the one CLAUDE.md already states and this pass met in a RULED artefact:
**the register is authoritative for verdicts, never for values or model state.** C-3 is a *ruling*
whose *premise* is a model-state claim, and the model-state half was never checked against the
compiled model. Rulings that embed a factual premise should carry the `file:line` that supports it.

## §5 THE SMALLER FINDINGS

- ⚠⚠ **The P48 "ARCHIVED NATIVE" template self-erases, and it would have FAILED Check V here.**
  It archives the superseded value by reading `dd_twin/aux/twin_model_object.json` — which the seal
  cycle **re-exports at the end of every cycle**. By the next run the "archive" is the PORTED value.
  It is already visible: `blocks/consumption_block_report.txt`'s ARCHIVED NATIVE
  `au_ecm_pac_consumption` +0.2006000000 is byte-identical to its PORTED +0.2006000000. Consumption
  survives only because those two coincide. **Policy's do not** (0.9615795805 vs 0.9576000000), and
  `check_provenance.py` compares **every** tagged value line against the live value — so a
  classified archive line carrying a superseded number is a hard FAIL, not a note. P54's policy
  block therefore **re-runs the native OLS every cycle** and prints it under a COMPARATOR header
  (which `HEADER_RULES` classifies to nothing): an estimate re-derived from data cannot go stale.
  **The consumption block is NOT fixed here** (scope) — the one-line fix is to do the same there.
  It is live but harmless today; it becomes a defect the moment those two values diverge.
- ⚠ **`blocks/financial.m:41` reads `au_taylor_rho` by PARSING the policy block report**
  (`pval_block`, first `name\s*=\s*number` match). Any re-layout of that report silently re-points a
  live coefficient. P54's report keeps the ported value as the first `=`-form occurrence and prints
  the native one without an `=` — deliberate, and worth knowing before the next edit of that report.
- ⚠ **A report file read immediately after a run can still be the pre-run copy.** PARITY 1's
  consumption peak was read as the baseline −0.985902 @Q18 moments after the chain returned; the
  chain's own stdout (`p54_pilot.log:5548`) and the preserved report both say **−0.931477 @Q17**.
  The driver's "judge by tokens after the run settles" rule exists for the truncated-file case; this
  is the other one — a *complete, stale* file, which looks entirely trustworthy. Cross-check a
  headline number against the run log.
- `probes/brake_strength_probe_report.txt` and `probes/phase_probe_report.txt` quote the native
  `au_taylor_*`; they are not in the chain, not in the sealed record, and Check T scans `*.m`/`*.mod`
  only. Disclosed. (Moot at HEAD — the tree is restored.)
- The queued `monetary_irf.m:460` stale `b2_c = −0.0137` bullet **was** corrected inside the sealed
  generator during this cycle (live `b2_c` = 0, CLOSED NEG 2026-08-18, `au_pac.mod:3925`), together
  with the bullet below it, which claimed the rule's *"free estimates land on production's"* — no
  longer the live values under a port. Both corrections are in `p54_code.patch` and are **re-queued**,
  because the tree was restored. They need a seal cycle that survives.

## §6 WHAT WAS NOT DONE, AND WHY

No wall was widened, lowered or re-read; no band moved; no sign licensed; no pin, ledger row or
verdict touched. Nothing was pinned, lowered or licensed off a killed run. The equivalence battery
was **not reached** (the PF battery aborts at `pf_phase2_probe:265`), so P54-A and P54-B are
**unscored** and the K3 accounting definition pre-registered in the rule was never exercised — it
stands, unused, for the run that gets that far. Production was not edited and not re-run.
