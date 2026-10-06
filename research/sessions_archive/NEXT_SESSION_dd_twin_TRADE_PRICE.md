# ⛔⛔ RUN-TO-COMPLETION DRIVER — the TRADE cluster: the twin's trade price leg has production's NUMBER and the wrong OBJECT

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 6bedf259de8e (VERIFY with `git hash-object dd_twin/model/consumption_joint.mod` BEFORE anything) | repo-head: see §1 | flags: REGIME=0 | written: 2026-08-25 -->

**Invoke:** *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_TRADE_PRICE.md"*

**Supersedes `NEXT_SESSION_dd_twin_INVERTED.md`**, whose §3 attribution its own §3.1 probe REFUTED
(§1.-168) and whose §3.2/§3.3 are both closed — kept as the record. Read
**`research/open project issues.md` §1.-146 … §1.-168**; that is authoritative and this is its
operating manual. Read **`FINDINGS_PERM_CLOSURE.md`** and **`SCOPING_P70_TOT_INCOME.md`** before §3.

---

## §0 GOAL, CRITERION, STANDING AUTHORITY

**Match production's standard-shock IRFs in the dd/PF twin.** Every judgement resolves by:
**an attribution that excuses a leg on grounds that no longer hold does not make the twin match —
it hides a live IRF gap. Make the measurement STRICTER and the gap VISIBLE.**

⭑ **STANDING AUTHORITY (delegated §1.-156, §1.-161, §1.-167; exercised and recorded four times at
§1.-168 — DO NOT STALL):** you MAY, unasked, decide anything that (a) makes a measurement stricter,
(b) applies already-ruled doctrine, (c) restates a wall onto the object the model now imposes **at
the same tolerance**, or (d) scopes a step down **with the omission named**. Record every such
decision as a ruling with its reason.
⛔ **You MAY NOT, without the principal:** widen a wall, move a band, **change what a tier SCORES
on**, grant or restore a licence, re-baseline the parity record or the pinned trend-OFF legs, edit
`equivalence_ledger.txt` beyond a restatement a landed port PAID, or **commit/push**.

**DONE is falsifiable:** `TOTALGAP = 0` — i.e. `DEFECT = 0` **and** `ATTRIBUTED-UNPORTED = 0` with
the residue in `ATTRIBUTED-LEDGER`; every RATIFIED premise verified against the compiled model with a
`file:line`; Check L clean; all chain/PF walls green; guards consistent on one tree.

## §1 STATE

Twin **`6bedf259de8e`**. `TOTALGAP = 99` (**DEFECT 24 + ATTRIBUTED-UNPORTED 75**); INSIDE 12; NEAR 29;
NULL 18. Landed: **P57–P66, P67B, P67C, P67D**. Killed: **P68**, **P67E** (both branches, §1.-166(6)).
Scoped out without a rule: **P71** (§1.-168(6)) and **P70** (§1.-168(7)). Guards **V/T/X/L/R/S all
PASS**; **Check Z FAIL (24)** — 24 OPEN, 0 unpinned, no false alarms; **CONTROLS: ALL FIRE**.
⚠ Check W (frozen parity) fails **pre-existing** on `tot_parking`'s T7 (§1.-103/-157, by design) and
`rb3a`'s refuted-attribution banner (§1.-108); neither is in the guard list at §6.

## §2 ⭑⭑⭑ READ THIS FIRST — THE FOUR LESSONS THAT COST THIS LADDER MOST

**(A) A DERIVED COEFFICIENT CAN HIDE A BRIDGE.** The 28× `eps_pibar_au` gap was **one divisor**:
`a_rKB_uc = 100*(1−rho_rKB_aux)/uc_k_ss` (`au_pac.mod:4004`) cancels the visible `/100` in `rKB_hat`
(`:2153`). ⭑ **THE RULE: when a `/100` sits next to a coefficient, CHECK WHETHER THE COEFFICIENT
CANCELS IT.** §1.-168(7) ran this check on `alpha_prop_com` and it did **not** fire (a literal) —
**run it either way and record the result.** **Check R cannot catch this class — every name EXISTS,
only the OBJECT is wrong.**

**(B) ⭑⭑⭑ A TWIN OBJECT IS NOT PRODUCTION'S OBJECT — AND THIS DRIVER IS ENTIRELY ABOUT THAT.**
Six steps and P67E died on it. **READ THE EQUATION THAT DEFINES WHAT A COEFFICIENT MULTIPLIES, ON
BOTH SIDES. A VALUE THAT MATCHES PROVES NOTHING** — §3 is a case where the value matches *exactly*
and the object is the one production's own comment rules out.

**(C) "A CERT-SIGNED LOBE EXISTS SOMEWHERE" IS NOT "THE TWIN HAS PRODUCTION'S SIGN".** `max|·|` is
discontinuous on a biphasic path (72 of 117 twin legs, 73 of production's). ⛔ **ASK THE CONTINUOUS
QUESTION AT PRODUCTION'S OWN QUARTER**; `equivalence_report.txt` §3.1 answers it for every leg.
**READ IT BEFORE calling any sign or phase change structural.**

**(D) ⭑⭑⭑ NEW AT §1.-168 — "THIS LEG CARRIES 99.8 % OF THE RESPONSE" IS NOT "THIS LEG IS THE CAUSE
OF THE GAP".** Zeroing the twin's labour-supply leg took `eps_pop_bar` unemployment from **+0.22439
to +0.00035** — it removed the response and did **not** deliver production's **−0.21092**. *Source of
the response ≠ source of the discrepancy.* ⭑ **AND THE MIRROR, SAME ENTRY: do the coefficient
arithmetic BEFORE writing the rule.** P70's object was real, correctly identified and named by
production's own comment — and closed **3.6 %** of its leg. One read killed a whole step.

**AND: A GREEN TOKEN SET IS NOT EVIDENCE** (P68 pass 3 was fully green and inert). **Every rule and
probe MUST carry a falsification clause, gate its verdict on ALL its predictions, and when a
prediction fails, CHECK WHY** — at §1.-168 both substantive predictions failed and the *reasons* were
the finding.

## §3 THE WORK — THE TRADE CLUSTER, AND IT IS THE BEST-TARGETED WORK ON THE BOARD

### 3.0 THE ANATOMY OF THE 24 DEFECTs, RECOMPUTED FROM `equivalence_legs.csv` (not from memory)

| by leg | n | | by tiers missed | n |
|---|---|---|---|---|
| business_investment | 4 | | **23 only (SIGN IS RIGHT)** | **12** |
| **imports** | **4** | | 123 (sign missed) | 11 |
| **exports** | **3** | | 13 | 1 |
| consumption | 3 | | | |
| policy_rate (ann+qtr) | **5** | | | |
| real_exchange_rate | 2 | | | |
| dwelling / unemployment | 1 / 2 | | | |

⭑ **HALF THE DEFECTS ALREADY HAVE THE RIGHT SIGN.** They are phase/magnitude work, and they cluster.

⭑⭑⭑ **AND FIVE OF THEM ARE NOT INDEPENDENT WORK AT ALL — the `why` column says so.** All five
`policy_rate` DEFECTs (`eps_c` ×2, `eps_g` ×2, `eps_wdr`) adjudicate *"inherits the worse Taylor
input unemployment_gap_pp -> employment"*. **They are DOWNSTREAM of the unemployment object.** Do not
aim a step at the policy block for them; `UP-policy`'s speeds were PAID at P58/P59.

**The unemployment gap across all nine shocks** (the upstream object, all ATTRIBUTED except the last):

| shock | cert @q | twin @q | dq | ln ratio |
|---|---|---|---|---|
| `eps_c` | −0.3218 @5 | −0.2588 @5 | **0** | −0.218 |
| `eps_pibar_au` | −0.2005 @15 | −0.2078 @13 | −2 | **+0.036 (inside the 7 % band)** |
| `eps_ustar` | +0.2778 @4 | +0.2998 @6 | 2 | +0.076 |
| `eps_s` | +0.6793 @7 | +0.5987 @9 | 2 | −0.126 |
| `eps_i` | +0.3334 @11 | +0.2663 @14 | 3 | −0.225 |
| `eps_g` | −0.3850 @6 | −0.5008 @8 | 2 | +0.263 |
| ⚠ `eps_wdr` | −0.0159 @19 | −0.0778 @15 | −4 | **+1.587 (4.9× HOT)** |
| ⛔ `eps_pop_bar` | −0.2196 @3 | +0.2786 @6 | 3 | SIGN |
| ⛔ `eps_tot_perm` | +0.0889 @13 | −0.1919 @200 | 187 | SIGN |

⭑ **The twin's Okun closure is GOOD on transitory shocks** — phase exact on `eps_c`, inside the
certificate band on `eps_pibar_au`, within ~1.3× on five of seven. **The two sign failures are the
permanent shocks §1.-168 routed to the principal, and `eps_wdr` is the one real magnitude outlier.**
⛔ **DO NOT RE-TUNE `au_okun`/`au_u_rho` — they are `dyn_ols` ESTIMATES** (`dd_twin/blocks/supply.m:49`),
and trimming an estimate to move a scoreboard is §1.-164(4) verbatim.

### 3.1 STEP 1 — ⭑⭑⭑ **THE OBJECT-CLASS SCOPING. DO THIS FIRST; IT IS THE WHOLE STEP'S PREMISE, AND IT MAY KILL IT.**

**THE FINDING THAT OPENS THIS DRIVER, `[stated]`, and it is §2(B) in its purest form:**

```
PRODUCTION  au_pac.mod:2961
  ln_x_eq = (1-w_x_res-w_x_ag)*beta_x*ln_wdr + w_x_res*ln_QN_m + w_x_ag*ln_Q_ag
          + gamma_x * ((pcm_aud_level - pQ_level_nm_cyc)/100);
      // price COMPETITIVENESS (foreign price in AUD vs domestic VA price), NOT THE RER GAP;
      // /100 = percent->fraction bridge          <-- PRODUCTION'S OWN COMMENT

TWIN        consumption_joint.mod:1013
  AU_X_O  = res + au_exp_tar_const + au_x_wdr_eff*AU_WDR_L + au_w_x_res*(AU_QNM_CYC+AU_QM_TREND)
          + AU_S_GAP*gamma_x_w;
TWIN        consumption_joint.mod:1028
  AU_M_O  = res + au_imp_tar_const + AU_IAD_L*au_m_abs + gamma_m_w*AU_S_GAP + chi_m_cyc_w*AU_Y_GAP(-1);
```

⭑ **`gamma_x_w = 0.003928` is EXACTLY production's `gamma_x = 0.3928` divided by 100** — the
magnitude and the bridge are ported perfectly. **What is wrong is the OBJECT the coefficient
multiplies**: production multiplies a **price-competitiveness LEVEL** (foreign price in AUD vs the
de-drifted domestic VA price); the twin multiplies **`AU_S_GAP`, a mean-reverting nominal TWI GAP** —
the very thing production's comment says it is **not**. Same for imports at `gamma_m_w`.

⛔ **BUT THE RIGHT OBJECT IS NOT AVAILABLE, AND THAT IS WHY STEP 1 IS A SCOPING AND NOT A PORT.**
`[stated]`: production's term needs `pcm_aud_level = pcm_f_level + e_level` (`au_pac.mod:2648`) and
`pQ_level_nm_cyc` (`:2220`). **The twin's ONLY price level is `AU_PQ`** (plus the commodity level
`AU_PCOM_L`) — it has **no foreign price level, no nominal exchange-rate LEVEL, and no de-drifted VA
price**. The last of those is already the named blocker on `UP-pQ` (*"theta_rer — needs a de-drifted
VA price, the §1.-63 class"*).

**STEP 1 must therefore answer, by MEASUREMENT and by READING, before any rule:**
1. ⭑ **THE HYPOTHESIS TO PROBE, `[inferred]` and pre-registered here so it can fail:** production's
   leg is a **LEVEL ratio of two prices** and the twin's is a **mean-reverting GAP**, so **the twin's
   trade price channel cannot carry a PERMANENT relative-price shift at all**. The two most extreme
   trade legs are exactly what that predicts: `eps_pibar_au`/exports cert **+0.54226 @Q17** vs twin
   **+0.00351** (**0.6 %**), and `eps_tot_perm`/imports ln-ratio **−1.541**. Build a probe on the
   `perm_closure_probe` / `rkb_channel_probe` pattern that **zeroes `gamma_x_w`/`gamma_m_w` in turn**
   and measures how much of each trade leg the price channel carries, on a TRANSITORY and a PERMANENT
   shock.
   ⛔ **FALSIFICATION CLAUSE, mandatory:** if zeroing the price legs barely moves `eps_pibar_au`/exports
   and `eps_tot_perm`/imports, then the price OBJECT is **not** what those legs are missing, the
   hypothesis is **WITHDRAWN not re-explained**, and the cluster's cause is elsewhere (the absorption
   leg `AU_IAD_L`, the capacity leg, or the `xdd_absm` sub-terms `UP-exports`/`UP-imports` name).
2. **Is a de-drifted domestic price buildable from `AU_PQ`?** `pQ_level_nm_cyc` de-drifts by
   `pi_ss_au` (`au_pac.mod:2220`) — a one-line construction **if** the object is legitimate. ⚠ The
   twin's `AU_PQ` is a **CPI**, production's `pQ_level_nm` is a **VA price**: that is an object
   substitution and must be **scoped and named**, not assumed (§1.-166(10)'s P69 lesson).
3. **Is a foreign price in AUD reachable at all?** If it needs new data, it is a **DATA SCOPING
   task** and routes like P69 — write `SCOPING_P72_TRADE_PRICE.md` and **stop there**.

### 3.2 STEP 2 — **THE RULE THE PROBE EARNS.** Pre-register `DECISION_RULE_P72.md` per §5 and run it.
⚠ **Only if STEP 1 clears BOTH object questions.** If either is blocked on data or on a new
substitution, **STOP AT THE MEASUREMENT, write the scoping doc, and move to §3.3** — a half-port of a
relative-price channel is the §1.-77 hazard and §1.-167(5) refused exactly that for P69.
⭑ Note what makes this port unusually safe **if** it clears: the coefficient is already production's,
so the step swaps an OBJECT and **imposes nothing against an estimate**.

### 3.3 STEP 3 — **THE TRADE ABSORPTION/CAPACITY LEGS**, if §3.2 stalls or lands short.
The other six trade DEFECTs are magnitude, sign already right: imports `eps_s` +0.607, `eps_g` +0.391,
`eps_pibar_au` +0.335 (systematically **HOT and LATE**), `eps_tot_perm` −1.541 (**cold and early**);
exports `eps_g` ln-ratio **−0.084 — inside the 36 % chain band, missing on PHASE alone (dq +5)** and
`eps_i` −2.001. `UP-imports` names *"the 5 % energy sub-block folded into one series; the `q_iad_*`
within-leg intensities absent"*; `UP-exports` names *"farm capacity `ln_Q_ag` substituted; the
IG/`k_dw_use`/`x_res_use`/`x_ag` sub-terms of `xdd_absm` absent"*. **Verify each against the compiled
model before believing it — Check L exists because ledger grounds decay** (§1.-155).

### 3.4 DEFERRED, RULED, DO NOT RE-OPEN WITHOUT THE PRINCIPAL
- **P71 / the INVERTED unemployment cluster** — §1.-168. `eps_pop_bar` is the **§1.-99 KILL** behind
  `UP-employment-pop` (licensed 1-2-3, so ATTRIBUTED, not a DEFECT); `eps_tot_perm` is the
  aggregate-for-non-mining substitution — **`UP-yhat_nm` (tier 3, ≤0.30) and `PD-1` RATIFIED
  (≤0.06)**. ⭑ **A MAGNITUDE BOUND DOES NOT BOUND A SIGN**, and the ledger is silent on a consequence
  class it never covered. A proxy non-mining gap from `AU_QM_GAP` (:1019) / `AU_QNM_CYC` (:899) /
  `w_qn_m` is a **NEW SUBSTITUTION, not a port** — the principal's.
- **P70 / the ToT real-income object** — §1.-168(7). Real, correctly identified, **closes 3.6 %**
  (`alpha_prop_com` literal 0.01, `rho_prop` 0.644, `beta_cp` 0.0937, **`rho_c_aux = 0`** so no
  amplification). **Do not port it.** The unnarrowed other half of `DECISION_RULE_P63.md` §5(2) is
  **belief anticipation** (`UP-belief`), unmeasured.
- **P67E (the rate leg)** — killed in BOTH branches (§1.-166(6)); `au_rkb_i10y` is **t = +5.49**.
  Successor is the perceived-persistence wedge (§1.-79), **not** the WACC, and its rule must be
  re-derived from the compiled model first (§1.-160).
- **P69 (housing)** — **one step or neither** (§1.-167(5)): `a_ih_pnew` is **4.0× `a_ih_ph` and enters
  with a MINUS**. Blocked on a dwelling-investment deflator the twin has neither as object nor data.
  See `SCOPING_P69_OBJECTS.md`.

## §4 STANDING TRAPS
- **`pgrep -x MATLAB`** never matches — it is `MATLAB_maca64`. **One MATLAB at a time.**
- A background launch must be `nohup … &`; **confirm the log EXISTS before waiting on it.**
- **`dyn_ols` cannot parse a constant expression inside an equation** (`au_g_g/100`).
- **A new state must be CHERRYPICKED** or `aggregate()` resolves it exogenous-from-dbase and the
  channel is DEAD while every wall stays green. **Check S catches this — run it.**
- ⭑ **A NEW PROBE'S OWN PROSE TRIPS CHECK T.** §1.-168's probe was flagged on its own absence-claim
  and adjudicated **SCOPED** in `twin_claims_pin.txt`. Expect it; adjudicate once, with the reason.
- **`AU_YSTAR_L` is built in BOTH `build_dbase.m` and the model**; **`AU_Q_GAP`'s bridge is built in
  BOTH `business_inv.mod` and `business_inv.m`'s `q_raw`.** Dual builds move together or decouple.
- **`T7` reads −0.01630 vs `|.| < 0.01` since P66** — ruled NOT a K1 (§1.-157). Expect it.
- **`rb3a_probe` has not solved since P67C** — NOT a K1 (§1.-163(7)).
- **Blocks run with CWD = their own directory**; `run_step.sh` handles it. Probes run with
  **CWD = `dd_twin/model/`** and are called BY NAME with `probes/` and `parity/` on the path.
- ⚠ **A per-block UNPORTED rise is EXPECTED when DEFECTs are paid** (§1.-167(1)). Check the RETIRED
  list in `equivalence_pin.txt` first. **`TOTALGAP` is the ratchet that carries the monotone claim.**

## §5 PROTOCOL — R3 §2, unchanged
Cumulative steps on an unsealed, uncommitted tree. Pre-register each in
`research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/DECISION_RULE_P<n>.md`: object derived from the
**compiled model** with `file:line`, predictions, **a falsification clause**, kill clauses
**K1/K2/K4/K6**. Amendments **between** passes, never after. Check Z is a per-step diagnostic and the
final acceptance; `equivalence_pin.txt`'s DEFECT ratchet stays at ZERO.
**Run:** `zsh dd_twin/run_step.sh P<n>` (~15 min). **Judge by the tokens in `dd_twin/P<n>.done`,
never the exit code.** ⚠ **If the pilot aborts, every later token is STALE.**
A probe alone does **not** need `run_step.sh` — give it its own `run_*.m` and judge its report token.
Preserve evidence under `p<n>_step/` (or `p<n>_killed/` + the reverted diff).

## §6 GUARDS — all seven after every step
```
python3 dd_twin/aux/check_provenance.py        # V  every live coefficient carries a provenance tag
python3 dd_twin/aux/check_twin_claims.py       # T  absence-claims in dd_twin sources
python3 dd_twin/aux/check_twin_structure.py    # X
python3 dd_twin/aux/check_ledger_freshness.py  # L  no ledger row licenses on PAID grounds
python3 dd_twin/aux/check_claim_names.py       # R  model-state claims name REAL objects
python3 dd_twin/aux/check_cherrypick.py        # S  a block-defined equation SURVIVED into the joint
python3 dd_twin/aux/check_equivalence.py       # Z  EXPECTED to FAIL on the 24 OPEN DEFECTs
python3 dd_twin/aux/check_equivalence.py --controls   # five controls; ALL must fire
```
Limits, stated: **R** checks EXISTENCE not correctness (**§2(A) is its second live miss, and §3's
`gamma_x_w` would be its third — every name exists**). **S** proves an equation SURVIVED, not that it
is correct. **Z**'s DEFECT ratchet is at zero by design.
⚠ Also run `python3 dynare/aux/check_prose_staleness.py --files <your new .md files>` before handing
back — it judges the lines a commit ADDS.

## §7 NEEDS THE PRINCIPAL — route around, do not stall
1. **§1.-84's COMMON-TREND work** — `AU_WDR_L` needs ONE rate across history/projection/trend switch.
   **P68 is blocked on it**, and it is load-bearing for the `eps_wdr` cluster (**4 DEFECTs**, plus the
   4.9×-hot unemployment leg at §3.0). It would re-baseline every IRF.
2. **Whether tier 1 BECOMES T1b.** Trigger pre-registered (§1.-167(2)): *when the residual DEFECTs are
   all LOBE-ORDER.* Not yet.
3. ⭑ **NEW (§1.-168(5)): `UP-yhat_nm` / `PD-1` bound the aggregate-for-non-mining substitution on
   MAGNITUDE and it produces a SIGN inversion on `eps_tot_perm`.** Whether the ledger should carry a
   sign-consequence class at all is a ruling, not a session's.
4. **P69's dwelling-investment deflator**, and — likely the same class — **§3.1's foreign price in
   AUD**. Both are new bridge data.
5. **No FOREIGN BLOCK** — `UP-financial`'s count is a FLOOR, not a payable debt (§1.-157).
6. **T7 / the §1.-103 baseline item**, and whether PARITY 2's T5 one-unknown DESIGN is replaced.
7. **Check J's variance half** — a state endogenous but never excited. A guard change.

## §8 NON-NEGOTIABLES
Production (`dynare/`) is **READ-ONLY and never re-run**. Comparator bands are WARNINGS; gate walls
BLOCK. Mark claims `[stated]` / `[inferred]` / `[assumed-absent]` and never give an inference the
confidence of a measurement. **Never impose a stylised fact against a significant estimate.**
**Record a kill as fully as a landing.** **Report what did NOT move, and what got WORSE, as
prominently as what did.** ⭑ **When a fix makes a number worse, MEASURE** — and ⭑⭑⭑ **when a
measurement refutes something you published, WITHDRAW IT IN THE RECORD** (§1.-167(3) and §1.-168(1)
are the worked examples; it has now happened three times in three days).
