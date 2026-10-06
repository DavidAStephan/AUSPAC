# FINDINGS — the PERMANENT-CLOSURE probe (driver `NEXT_SESSION_dd_twin_INVERTED.md` §3.1, STEP 1)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-25 -->
<!-- twin-mod-sha1: 6bedf259de8e10aab131498e7b8f3a2168f56c52 (VERIFIED at run time by the probe itself) -->

Instrument `dd_twin/probes/perm_closure_probe.m` (+ `run_perm_closure_probe.m`), report
`dd_twin/probes/perm_closure_probe_report.txt`, log `dd_twin/perm_closure.log`.
Token: **`PERM CLOSURE PROBE: MEASURED`**. Predictions were pre-registered in the script header
before the run; the certified anchor and the twin hash are verified inside the script.

## §0 THE HEADLINE — ⭑⭑⭑ THE DRIVER'S OWN ATTRIBUTION IS REFUTED BY ITS OWN PROBE

The driver §3 states, `[stated]`, that on permanent shocks the twin's unemployment moves opposite
to production's in both directions, and then attributes it `[inferred]`:

> *"A sign error that flips with the shock is not a coefficient; it is the LONG-RUN CLOSURE."*

**It is not the closure.** Read the SHIPPED simulations through PRODUCTION'S closure — the
accounting identity `u = -(cyclical employment)`, computed from the twin's OWN employment block —
and **both legs are still inverted, and one of them gets four times worse**:

| shock | cert @ its peak | twin `AU_U_GAP` | twin under PRODUCTION'S closure |
|---|---|---|---|
| `eps_pop_bar` @Q3 | **−0.21092** | +0.22439 ✗ | **+0.87615 ✗ (3.9× worse)** |
| `eps_tot_perm` @Q11 | **+0.06870** | −0.13091 ✗ | **−0.16979 ✗ (1.3× worse)** |

Swapping the closure does not recover production's sign on either shock. The cause is **upstream of
the closure**, in what drives employment/output in the first place. That correction is owed to the
register and is made here rather than after a rule was written against it (§8: when a measurement
refutes something published, withdraw it in the record).

## §1 THE FOUR PRE-REGISTERED PREDICTIONS

| | prediction | result |
|---|---|---|
| **P1** | removing the labour-supply leg FLIPS `eps_pop_bar` unemployment to production's NEGATIVE sign | **FALSE** |
| **P2** | CONTROL — with `au_okun = 0` the twin's `AU_U_GAP` response is identically zero on both shocks | **TRUE** (exactly `0.000000e+00`, shipped 0.2786 / 0.1919) |
| **P3** | the production-closure counterfactual carries production's sign on both shocks | **FALSE** |
| **P4** | structure not speed, asserted by scanning both `.mod` files (10 scans) | **TRUE** (10/10) |

P2 and P4 are the validity conditions and both hold, so the run **is** evidence. P1 and P3 are the
substantive tests and both failed — and the failures are the finding.

## §2 P4 — THE TWO CLOSURES ARE DIFFERENT OBJECTS `[stated]`, scanned not narrated

```
TWIN        AU_U_GAP    = au_u_rho*AU_U_GAP(-1) - au_okun*AU_Y_GAP + res_AU_U_GAP   (joint :1061)
PRODUCTION  u_gap       = -ln_n_level + phi_lfp*lfp_gap                        (au_pac.mod:2684)
TWIN        AU_N_TARGET = AU_N_O + AU_Y_GAP*a_n_y_w                                 (joint :962)
PRODUCTION  n_hat       = rho*n_hat(-1) + (yhat_nm_dem(-1)/w_qn_nm)*a_n_y + ...
                          + dln_pop_bar(-1)*a_n_pop + (ln_rw_level(-1)/100)*a_n_rw  (au_pac.mod:2199)
```

All ten scans pass: the twin's unemployment reads the **aggregate output gap** and no employment
object; production's is an **accounting identity on a cyclical employment composite** and reads no
output gap; production's employment target reads **non-mining demand**, the **real wage** and
**population growth**; the twin's reads the **aggregate output gap** and `AU_NSTAR_L` only.
Every leaf of production's composite is de-drifted by `dln_pop_bar` (`au_pac.mod:2446/:2501/:2516`).

⭑ **A hypothesis REFUTED BY READING, recorded rather than published.** The first candidate was that
the twin had ported production's *belief-VAR* Okun law (`okun_coeff`/`rho_u_gap`, `au_pac.mod:2106`)
as its **live** closure — §2(B)'s object-mismatch class exactly. It is false: `au_okun`/`au_u_rho`
are estimated by `dyn_ols` in the twin's own supply block (`dd_twin/blocks/supply.m:49`), and the
values do not match (13.083/0.8332 vs −0.1143/0.8261). Checked before it was written down.

## §3 P1 — WHY IT FAILED, AND THE FAILURE IS SHARPER THAN THE PREDICTION

`eps_pop_bar`, `AU_U_GAP` at production's own peak quarter Q3 (cert **−0.21092**):

| leg | @Q3 |
|---|---|
| LEG 1 SHIPPED (`AU_POP_L`+`AU_NSUP_L`+`AU_LSUP_L`) | **+0.22439** |
| LEG 2 the same shock WITHOUT `AU_LSUP_L` | **+0.00035** |
| LEG 3 `AU_LSUP_L` alone | **+0.22404** |

**The labour-supply/potential leg carries 99.84 % of the twin's response.** But removing it does not
deliver production's NEGATIVE response — it delivers **no response at all**.

⭑ **THE DISTINCTION THAT MATTERS, and it is why the clause had to be answered in two parts:**

- **Is the trend/potential layer the SOURCE of the twin's response?** **YES**, overwhelmingly.
- **Is it the source of the DISCREPANCY with production?** **NO.** With it removed the twin has
  nothing; production still has −0.21. **Production has a channel the twin lacks entirely.**

⛔ **RULING (§0(a), a stricter measurement; reason recorded).** The driver's falsification clause —
*"if zeroing the labour-supply and potential legs does not move the `eps_pop_bar` unemployment sign,
the trend attribution is REFUTED and is WITHDRAWN"* — **is triggered on its letter** and the
attribution is **WITHDRAWN as an explanation of the discrepancy**. It is **restated, not rescued**,
as the narrower thing the measurement supports: *the trend/potential layer is the source of the
twin's response and not of the gap.* This is recorded as a withdrawal because the clause was
written to stop exactly the move of re-explaining a failed prediction into a pass.

⚠ LEG 2 also shows **why** the twin has nothing left: `AU_POP_L` and `AU_NSUP_L` are nearly inert
in it. LEG 2's `AU_YER` is +0.04 % at Q1 decaying to +0.002 % at Q200, against LEG 1's +0.97 %.
`AU_POP_L` reaches only `AU_HD_GAP` (joint :1067); `AU_NSUP_L` reaches only `AU_NSTAR_L`→`AU_N_O`.
**The twin's population shock reaches demand almost entirely through the SUPPLY side** — the
`AU_ELS_L` legs in the mining, business-investment, dwelling and fiscal targets (:836/:911/:944/:1037).

## §4 P3 — THE MISSING CHANNEL, NAMED

`u_prod = -100*(dlog AU_N - au_emp_scale*dAU_NSTAR_L)`, from the shipped runs (§6 of the report).

**`eps_pop_bar`**: `AU_NSTAR_L` jumps to **+1.000 %** on impact and stays; `AU_N` is at **+0.025 %**
at Q1, +0.121 % at Q3, and only reaches the anchor around Q20. So the twin's cyclical employment is
**−0.876 pp** at Q3 → `u_prod` **+0.876**. The twin's employment does not lead a permanent
labour-supply shift; **it lags it by years**.

Production does not, and the reason is a named coefficient: **`n_hat` carries
`dln_pop_bar(-1)*a_n_pop` with `a_n_pop = 1`** — a direct population-**growth** leg that pushes
cyclical employment UP on impact — while every leaf of its composite is de-drifted by the same
`dln_pop_bar`. `AU_N_TARGET` has no such leg.

**`eps_tot_perm`**: `AU_NSTAR_L` does not move; `AU_N` rises **+0.170 %** at Q11, driven by
`AU_Y_GAP*a_n_y_w` — so both twin objects say a ToT boom LOWERS unemployment. Production says it
RAISES it, and its own path *reverses*: −0.0002/−0.0032/−0.0026 at Q1–Q3, POSITIVE from Q4, peaking
+0.0687 @Q11. **A pure-Okun object cannot reverse against its own output gap.** Production's can,
because its employment driver is **non-mining** demand (`yhat_nm_dem`, `a_n_y = 0.257`) and the
**real wage** (`a_n_rw = −0.0159`), which move against aggregate output on a permanent ToT gain.
⚠ That production-side mechanism is `[inferred]` from the equations — production is READ-ONLY and
was not re-run — but the twin-side measurement it is inferred against is `[stated]`.

## §5 ⭑⭑⭑ WHERE THIS LANDS — TWO LEDGER ROWS, AND ONE OF THEM HAS A GAP ITS LICENCE DOES NOT COVER

**`eps_pop_bar`** → row **`UP-employment-pop | PORT | 123 | ... | eps_pop_bar`**, whose grounds are
*"n_nm population leg KILLED at K7 (§1.-99) — the ONLY sign licence on a labour leg"*. The object
this probe identifies **is that leg**. It is already licensed on tiers 1-2-3, so these legs are
ATTRIBUTED and not DEFECTs, and the object was **attempted and killed**. Re-opening a documented
kill is not this session's (§0: may not grant or restore a licence).

**`eps_tot_perm`** → the driver of the difference is production's **non-mining** output gap, which
the twin substitutes with the aggregate. That is row **`UP-yhat_nm | PORT | 3 | * | * | 0.30`**
(*"non-mining output gap object SUB'd by `AU_Y_GAP` — bounded by the mining share of the gap"*) and,
upstream of it, **`PD-1 | RATIFIED`** (*"five-way industry disaggregation absent"*, bound 0.06) —
the twin's charter.

⭑ **THE FINDING FOR THE PRINCIPAL, `[stated]`: both rows license this substitution as a bounded
TIER-3 MAGNITUDE effect (≤ 0.30 / ≤ 0.06). On `eps_tot_perm` the same substitution produces a
TIER-1 SIGN inversion — because a permanent terms-of-trade shock is precisely the shock that drives
mining and non-mining output in OPPOSITE directions, so the aggregate is not a scaled proxy for the
non-mining gap there, it is the wrong sign. A magnitude bound does not bound a sign, and neither row
claims to** — which is why `eps_tot_perm/unemployment_*` correctly score as DEFECT rather than
ATTRIBUTED. The guard is behaving correctly; the *ledger* is silent on a consequence class it never
covered.

## §6 THE ROUTING DECISION — §3.2's STOP CONDITION IS MET (not via §1.-84)

Driver §3.2: *"It may land on §1.-84's common-trend work, which is the PRINCIPAL'S… If the probe
points there, STOP AT THE MEASUREMENT, write it up, and move to §3.3."*

It does **not** point at §1.-84. It points at **(a) a documented kill (§1.-99)** already licensed
on all three tiers, and **(b) `PD-1`, a RATIFIED charter absence** — the industry disaggregation the
twin deliberately does not have. Editing the ledger beyond a restatement a landed port paid, and
granting or restoring a licence, are both outside standing authority (§0). **So the same stop
applies for a different reason: no `DECISION_RULE_P71` is written, the measurement is the
deliverable, and the session routes to §3.3.** Recorded as a ruling with its reason.

⚠ **What is NOT claimed:** that nothing could be done. A proxy non-mining gap could be built from
objects the twin already carries (`AU_QM_GAP` :1019, `AU_QNM_CYC` :899, `w_qn_m`). That would be a
**new substitution**, not a port of production's object, and inventing one is a ledger act. It is
named here as the candidate a principal's ruling would decide, not taken.

## §7 STATED LIMITS
1. `u_prod` is a **restatement** of the twin's own paths through a different accounting identity,
   **not a re-solve** under production's closure — wiring `AU_U_GAP` to `AU_N` would feed back
   through the Taylor rule, the wage curve and the consumption target. Not measured.
2. It **omits** `phi_lfp*lfp_gap` (`phi_lfp = 0.5`): the twin has **no participation object at
   all**, verified mechanically. Adjudicated SCOPED in `twin_claims_pin.txt` (Check T fired on it).
3. `eps_pop_bar` and `eps_tot_perm` only. `eps_ustar` is OBJECT-MISMATCH (P40 C4) and was excluded
   by design; `eps_wdr`'s two INVERTED legs are not unemployment and are untested here.
4. This probe reads **signs through two closures**, not a variance decomposition between them.
   **Which of the three named differences dominates is NOT settled** and must not be asserted.

## §8 STATE — nothing landed, nothing committed
No model file changed; `au_okun` restored and the restoration asserted (`max|d| = 0`). Twin still
`6bedf259de8e`. `TOTALGAP` unchanged at **99** (DEFECT 24 + UNPORTED 75). All seven guards
**PASS** (Check T after the one adjudication in §7.2). New/changed files: the two probe scripts, the
probe report, `dd_twin/perm_closure.log`, one line in `twin_claims_pin.txt`, and this memo.
