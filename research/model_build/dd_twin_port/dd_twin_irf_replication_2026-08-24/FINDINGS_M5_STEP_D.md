# FINDINGS — M5 STEP D: `yhat_nm` BUILT AT ZERO IRF COST, AND AN OMISSION IN MY OWN LAST STEP

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: f291f1c96d92 | repo-head: 25793b62 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Executes `DECISION_RULE_M5D.md` (P3.a, pre-registered before any edit). Follows M5 STEP B+C
(§1.-186, `00289825`). Production READ-ONLY, never run, never written. **Nothing committed.**

---

## §0 THE HEADLINE

| | before | after |
|---|---|---|
| ⭑ **Check C COVERAGE** | 41/377 = 10.9 % | **47/377 = 12.5 %** |
| joint model | `endo 189 \| exo 65` | **`endo 196 \| exo 67`** |
| ⭑⭑⭑ **IRF legs changed** | — | **ZERO. `diff_legs.py`: *"no leg changed — verdict, peak quarter or value. IDENTICAL."*** |
| `pilot_gate` | ALL PASS | **ALL PASS** |
| Check B MEAN(LIVE) / sign | 98.4 / 98.3 / 32-32 | **unchanged** |
| Check F frozen / SHAREs | 2 / `ih` 0.91 · `pQ_nm` 0.75 | **unchanged** |
| TOTALGAP / INSIDE / DEFECT | 102 / 9 / 31 | **unchanged** |

**Built:** `AU_IV_STOCK`, `AU_IV_GAP`, `AU_IV_AG`, `AU_IV_M`, `AU_YHAT_DOM`, `AU_YHAT_NM`,
`AU_EPS_Q` — production's `:3113`, `:3115`, `:3117`, `:3119`, `:3110`, `:2278` — plus the
`+ w_qn_nm·eps_q` term restored on `AU_YHAT_NM_DEM`.

⭑ **The object is INERT by design.** Nothing reads `AU_YHAT_NM`; **the repoint that actually pays
`UP-yhat_nm` is STEP E**, deliberately separated so neither change is confounded with the other.

---

## §1 ⭑⭑⭑ WHY THIS OBJECT, AND THE PRIZE MEASURED TWO INDEPENDENT WAYS

Production's LIVE `yhat_nm` (`:2278`) fills `h_pac_*_var_yhat_nm_lag_1` in **three**
`pac_expectation_*` equations (`:2127`, `:2207`, `:2395`). The twin fills that slot with
**`AU_Y_GAP`**, its **AGGREGATE** gap, where production uses its **NON-MINING MARKET** gap —
`UP-yhat_nm`, disclosed at `belief_core_decl.inc:20-21` and never paid.

**(a) By h-weight**, from production's frozen literals `[stated]`: `pQ_nm` **26.34 %**, `ih`
**24.95 %**, `n_nm` **14.92 %**, `ib_nm` **10.71 %**, `c` **8.94 %**. ⭑ **It is the largest single
state in most of the twin's vectors.**

**(b) ⭑⭑ By how different the two objects actually are** — a check the h-weights cannot give:
`corr(AU_YHAT_NM, AU_Y_GAP) = +0.34` on the twin's own sample, with `sd` 0.011966 against 0.010046.
**Similar scale, genuinely different series.** Had the correlation been ~0.95 the substitution would
be nearly harmless whatever its weight; at 0.34 it is not. ⭑ *A weight says how much a slot matters;
it does not say whether the substitute belongs in it. This measures the second thing.*

⭑ **It is newly buildable, and M5 STEP B+C is precisely what unblocked it**: `yhat_dom` needs
`dln_ig`, and `iv_ag` needs `yhat_ag_gap` — **both built last step.**

⭑⭑ **And the split is clean.** `consumption_joint.mod:1591` defines
`AU_Y_GAP = log(AU_YER) − AU_YSTAR_L + res_AU_Y_GAP` — production's LIVE `yhat_au` identity — and
the belief core's own `AU_Y_GAP` law is **not cherrypicked**. ⇒ **one twin name doing two jobs**, the
Zimic split of §1.-178. **No belief-layer change, no re-mint.**

---

## §2 ⛔ AN OMISSION IN M5 STEP B+C, FOUND WHILE SCOPING THIS ONE

`au_pac.mod:3156` ends `… + w_qn_nm * eps_q`. **I dropped that term when I ported the equation**
(committed `00289825`). It moves no deterministic IRF already measured — the twin simply had no
`eps_q` shock on the demand gap — but it is a real gap in the port, **recorded against my own landed
step rather than buried**, and it is why STEP D is one unit: `yhat_nm` carries `+ eps_q` and
`yhat_nm_dem` carries `+ w_qn_nm·eps_q`, **the same shock at a fixed relative loading**.

---

## §3 ⛔⛔ THE CONTAINER REFUSED THE OBVIOUS PORT, AND THE REFUSAL IS A REAL CONSTRAINT

The first implementation wrote **one residual into both equations** — production's exact structure.
`pilot_gate` **aborted**:

> `Error using calibrateresiduals: Each residual should appear in only one equation, and an
> equation cannot have more than one residual!`

⭑ **This is a genuine property of the dd/PF container, not a defect in the port.** The twin inverts
its identities on history through `calibrateresiduals`, which requires a strict
**one-residual-per-equation** map. Production, solved backward with `varexo` shocks, has no such
constraint. **The two solution concepts differ here, and this is the first time that difference has
bitten a port.**

⭑⭑ **The fix expresses production's structure exactly rather than approximating it**: a one-line
carrier `AU_EPS_Q = res_AU_EPS_Q`, read by `AU_YHAT_NM` at 1 and by `AU_YHAT_NM_DEM` at
`au_w_qn_nm`. **One shock, two loadings, as production has it** — the `AU_S_GAP_LAG` /
`AU_I_GAP_LAG` one-line-identity idiom (§1.-181(4), `policy.mod:167`) applied to a shock rather than
a lag. ⚠ **Recorded because the next shared shock will hit the same wall**, and the pattern is now
established rather than rediscovered.

---

## §4 THE PREDICTIONS

| # | predicted | measured |
|---|---|---|
| **P1** | +6 endo, +1 exo | ⚠ **+7 endo, +2 exo** — the carrier (§3) and `res_AU_IV_STOCK`, **neither foreseen**. Recorded in the rule, not restated |
| **P2** ⭑⭑⭑ | every existing leg unchanged | ✅ **"no leg changed — verdict, peak quarter or value. IDENTICAL."** |
| **P3** | coefficients to 1e-12 | ✅ |
| **P4** | Check B unchanged | ✅ 98.4 / 98.3, sign 32/32 |
| **P5** | Check F frozen 2, SHAREs unchanged | ✅ |
| **P6** | COVERAGE +6 (41→47) | ✅ **47/377 = 12.5 %** ⚠ but the `yhat_nm_dem` **upgrade to PORT did NOT happen** — see below |
| **P7** ⭑ | `AU_YHAT_NM` FRACTION class | ✅ **ratio 1.19** (0.011966 vs 0.010046), nowhere near 100× |
| **P8** | `pilot_gate` ALL PASS, guards at their post-§1.-186 state | ✅ |
| **P9** | neither ratchet re-pinned | ✅ TOTALGAP 102 / INSIDE 9 / DEFECT 31, all **unchanged** |

**KILL CLAUSES: none fired.** Zero sign flips, zero verdict changes, zero peak-quarter changes.

⚠ **P6's second half is NOT delivered, and it is not quietly dropped.** I predicted `yhat_nm_dem`'s
row would upgrade `PARTIAL → PORT` once `eps_q` was restored. **The equation is now complete, but the
row stays `PARTIAL`** because `au_yhat_nmdem_const` is still a **DECLARED NORMALISATION** rather than
production's value — which is what `PARTIAL` means in that column. **The prediction conflated
"equation complete" with "port complete".** Reason written into the pin line.

---

## §5 WHAT DID **NOT** IMPROVE
- ⛔ **`UP-yhat_nm` IS STILL IN PLACE.** This step builds the object; it does not spend it. **STEP E
  is where the 26 % / 25 % / 15 % actually arrives**, and where the IRFs will move.
- **TOTALGAP, INSIDE, DEFECT, Check B — all unchanged.** ⭑ That is the *expected* result for an
  inert build and is the whole content of P2; it is not progress on fidelity and is not presented as
  such.
- **Checks U and W remain unaddressed** (driver §3.1's joined-up job with Check I). **Still nobody's.**
- Check C reports its one standing finding: *"commit the regenerated inventory"*.

## §6 WHAT THIS STEP DOES **NOT** CLAIM
1. ⛔ It does **not** claim `AU_YHAT_NM` reproduces production's `yhat_nm` **path** — the inputs are
   the twin's own and no production run exists to compare against.
2. ⛔ It does **not** claim the substitution is harmful *by this measurement alone*. `corr = 0.34`
   says the objects differ; **only STEP E's battery says what that costs.**
3. ⛔ It does **not** touch `AU_Y_GAP`, its identity, or anything that reads it.
4. ⛔ No re-estimation, no ratchet re-pinned, nothing committed.

## §7 NON-NEGOTIABLES OBSERVED
Production **READ-ONLY, never run, never written**. **No re-estimation** (§1.-136). **No object
substituted for a missing one.** Gate walls BLOCK — and one did (§3), stopping the step until the
structure was expressed correctly rather than weakened. Claims marked `[stated]` / `[inferred]`.
**An omission in my own previously-landed step is reported at the top (§2), and a prediction that
half-failed is reported as half-failed (§4).**
