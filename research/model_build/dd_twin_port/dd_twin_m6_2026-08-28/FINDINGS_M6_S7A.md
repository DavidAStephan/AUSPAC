# FINDINGS — M6 STAGE 7 STEP A + STEP B: the house-price / user-cost chain. Verdict **LANDED**.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: endo 219 (aux 62) / exo 81 / param 547 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-28 -->

<!-- repo-head at start: 0f2cb37b (+ STEP s_bar, uncommitted) | REGIME=0 COMFX=0 OPS=0 | 2026-08-28 -->
Rule: `research/model_build/dd_twin_port/DECISION_RULE_M6_S7A.md` (P3.a, before any edit). Scoping:
`research/model_build/dd_twin_port/dd_twin_m6_2026-08-28/STAGE7_SCOPING.md`. Production **READ-ONLY** throughout.

## §1 ⭐⭐⭐ THE HEADLINE — THREE ZEROS TURNED A TWELVE-ROW BLOCK INTO A NINE-ROW CHAIN, AND A FOURTH "ZERO" WAS NOT ZERO AT ALL

The driver puts the household block behind `uc_k`, whose credit anchor is **74.94 % the closed
R-B3 ruling** (STAGE7_SCOPING §2). The house-price chain looked equally entangled: a five-row
simultaneous block reaching the fiscal sector accounts through `ph_eq`. **Both readings came from
equation TEXT. The VALUES say something else:**

| coefficient | value | consequence |
|---|---:|---|
| `beta_phy` | **0** | `ph_eq` does **not** read `wt_H_real_gap`/`tr_H_real_gap`/`prop_H_real_gap` |
| `beta_phuc` | **0** | `ph_eq` does **not** read `uc_h_gap` |
| `beta_rent_ph` | **0** | `ph_eq` does **not** read `p_Qdw_level` |
| `omega_lh` | **1** | `i_lh`'s `i_10y` leg is multiplied by **exactly zero** |

⇒ ⭐ **`ph_eq` reduces EXACTLY to `−theta_uc*uc_trend(-1) − theta_stamp*tau_stamp_gap(-1)`, the
house-price block's entire dependency on the fiscal accounts VANISHES, and the "simultaneous block"
is a CHAIN.** production's own comment at `:3204` says *"ph_eq inert"*; nothing had read it.

⛔⛔ **AND THE FOURTH ZERO IS NOT A ZERO. `a_ih_uc = −0.4966`.** The driver §3.1 says *"`uc_h_gap`
was built and then multiplied by `a_ih_uc = 0` (Check J's founding case): port it zero-weighted
**with a live assertion that it is still zero**."* ⭑ **That assertion would FAIL.**
`au_pac.mod:2027` reads `a_ih_uc = -0.4966;  // … (XM-H1, LIVE)`. CLAUDE.md's sentence is a true
record of Check J's **founding case**; the parameter was turned on afterwards. ⚠ **The twin's own
dwelling block report has printed `a_ih_uc = -0.4966 … -> LIVE` all along** — the block knew; the
driver and CLAUDE.md are what went stale. *Read the value, not the comment* — and here the stale
comment is in **CLAUDE.md itself**.

## §2 WHAT LANDED — NINE EQUATIONS, THEN A REPOINT

**STEP A** (`i_au` · `i_lh` · `tau_prop_gap` · `tau_stamp_gap` · `uc_trend` · `ph_eq` · `dln_ph` ·
`ph_gap` · `uc_h_gap`), landed **inert**. **STEP B** repointed the twin's LIVE dwelling target.

| # | prediction | outcome |
|---|---|---|
| **P1** | `endo` 210→**219**, `exo` 76→**81**, `param` 530→**545** | ✅ **EXACT** (`aux` 62 unchanged, though not predicted) |
| **P2** | ⭐ ARM 1 inert | ✅ **136/136 IDENTICAL** in verdict, peak quarter **and value** |
| **P3** | WALL 1 < 1e-6 on all nine | ✅ worst **6.218e-10**; the four identities at 0 – 1.5e-10 |
| **P4** | Check B unmoved | ✅ 98.4 / 98.3, sign 32-32 |
| **P5** | COVERAGE 65→**74** | ⛔ **REFUTED AS WRITTEN: 65 → 69.** Nine rows adjudicated, but **four `PORT` and five `PARTIAL`** — I predicted the row COUNT right and the RELATION optimistically. `UNADJUDICATED` 259 → **250**, exactly as predicted. Each `PARTIAL` names its missing term. |
| **P6** | `res_AU_DLN_PH` disclosed, not gated | ✅ `sd(AU_DLN_PH)` = 0.02073 reported with the half-life argument |

**STEP B's effect, attributable because ARM 1 was measured inert:** **115 of 136 legs moved.**
`DEFECT` 35 → **34**; TIER-1 STRUCTURAL MISS **14 → 12**; UNATTRIBUTED **24 → 22**;
`PARITY 1 (monetary) TIER 1 STRUCTURAL **PASS**`; `pilot_gate` **ALL PASS**.
`TOTALGAP` **99** and `INSIDE` **12** unmoved (UNPORTED 64 → 65 offsets the DEFECT fall) — ⛔ **neither
re-pinned (G7)**.

⚠ **THREE SIGN FLIPS, REPORTED AS PROMINENTLY AS THE IMPROVEMENTS.**
`eps_g/dwelling_investment_pct` **+0.1003 → −0.0860**, `DEFECT → ATTRIBUTED(unported:housing)` — it
*gained an explanation*. `eps_pibar_au/policy_rate_ann_pp` and `/policy_rate_qtr_pp` flip
**−0.0502 → +0.0504** and **−0.0126 → +0.0126**, and **stay `DEFECT`**. Under **G6** a worse leg is
disclosed, not reverted.

## §3 THE CONSTRUCTION QUESTION, AND WHY IT IS NOT A COMPROMISE

P69's series is a **nominal index** whose real growth averages **+0.8 %/q**; production's `ph_gap`
must be trendless. ⭐ **Production's own SS block settles it**: `:3616` `ph_gap = 0; // housing
prices at trend at SS` and `:3615` `dln_ph = 0; // zero real housing price growth at SS`. **`ph_gap`
IS the deviation from trend, by definition** — so de-trending is the faithful reading, not a
concession, and it is recorded as a **DECLARED NORMALISATION**.
⭑ **`AU_DLN_PH` is built as `diff(AU_PH_GAP)`**, never independently, because `ph_gap`'s equation
is residual-free and the accumulation must hold exactly (§6 trap 2, which broke WALL 1 twice).
**CONTROL C2, on data before the model runs**: raw real drift **+0.00798 log/q**, de-trended
**+1.49e-18**. ⚠ **Disclosed, not gated**: the ported law's root is 0.816 (half-life 3.4 q) while
the de-trended gap swings over decades, so `res_AU_DLN_PH` is **expected to be large** — an honest
statement about the object; production carries `eps_ph` because production does not explain it either.

## §4 ⛔ FIVE OWN ERRORS, EVERY ONE CAUGHT BY RUNNING SOMETHING

1. **`AU_PI_GAP` declared twice.** I added it `varexo` where the shared belief core already
   supplies it as `var`. Preprocessor abort, first compile.
2. ⛔⛔ **A CHECK PLACED ABOVE THE THING IT CHECKS IS NOT A CHECK.** STEP B's 100× guard read
   `dbase.AU_UC_H_GAP` **forty lines before** the history block that creates it — abort:
   *"dseries::subsref: Unknown public method"*. ⭑ **§1.-194's lesson in a second costume**: there
   it was a `dyn_ols` regressor built too late, here an **assertion** reading a series built too
   late.
3. ⛔⛔ **§6 TRAP 7, NAMED AND THEN IGNORED BY ME.** Retiring `a_ih_uc_w` **aborted the entire
   phase-attribution run**, because `phase_attribution.m:639` hardcoded it — **§1.-192's class
   exactly**, and trap 7 says *"when a stage renames or retires a state, GREP THE GUARDS FOR IT"*.
   I did not; the battery found it. Fixed, and the node is now a **three-way** decomposition —
   silently keeping two legs would have under-attributed the target and dumped the shortfall in the
   residual column. **Then I grepped repo-wide properly** and found two more live prose references
   (`README.md:659`, `dwelling.mod:236`), both corrected.
4. ⛔ **TRAP 14 AGAIN, IN THE REPORT LINE I HAD JUST EDITED.** I substituted the variable
   `a_ih_uc_w` → `au_ih_uc` and **left the prose**, printing `-0.4966` under a sentence reading
   *"= a_ih_uc/100 … the /100 is the percent/q → fraction bridge"* — a description of `-0.004966`.
   Now **derived from the value**.
5. ⚠⚠ **CONTROL C1 PARSED ZERO EQUATIONS AND STILL PRINTED "NONE".** Its regex expected
   `[name='…']` where the joint model writes `[blockname='',name='…']`, and variable names also
   occur **inside** `h_pac_*_var_X_lag_1` parameter names. ⭑ **Its POSITIVE CONTROL is what caught
   it** — §4 rule 3 live. Fixed version parses **157** equations, finds every reader of the nine to
   be one of the nine, `AU_UC_H_GAP` read by **nothing**, and the positive control returns 5 and 23
   readers. **That is the version P2's evidence rests on.**

## §5 ⛔⛔ A HARNESS HAZARD AND THE GUARD I WROTE FOR IT, WHICH FAILED THE SAME WAY

Full write-up in `STAGE7_SCOPING.md` §9–§10. In short: a **`.done` token can outlive its own run**
when two `run_step.sh` invocations overlap, and it then reads like a catastrophic failure of the
run still in progress. ⭑ I prescribed *"confirm the process is gone"*, implemented it as
`pgrep -x MATLAB_maca64` — **and it gave a false all-clear**, because `run_step.sh` launches MATLAB
**seven times sequentially** and `pgrep` sampled a gap **between legs**.
⭐ **Both tells were mtimes, in opposite directions**: first the token **predated** the pilot log it
claimed to summarise; then `dwelling.m` was **newer** than the log supposedly testing it, so the
traceback pointed at a line that had become a comment. ⇒ **Wait for MATLAB to be absent
CONTINUOUSLY, or use a fresh tag per launch.** Both were done before the clean re-run.

## §6 STATE

`endo` **219** (aux 62), `exo` **81**, `param` **546** (STEP B adds `au_ih_ph`; `a_ih_uc_w` retired,
`au_ih_uc` added). COVERAGE **69/377 = 18.3 %**, UNADJUDICATED **250**.
Check B **98.4 / 98.3, sign 32-32**. `TOTALGAP` **99**, `INSIDE` **12** — **not re-pinned**.
Guards `B/C/D/F/L/R/S/T/V/X/Y` handled: **Check X's new `au_alpha_ph_y` adjudicated EXPECTED**
(a structural zero **written out** under trap 11, because `AU_Y_GAP` exists — the deliberate
contrast with `ph_eq`'s three omitted legs, whose objects do not); **Check T's two new claims
verified before pinning**; `S4:hpac_structural` measured **already 124 at HEAD**, so its
"ROSE 100 → 124" is pre-existing and untouched.
**Nothing committed; the tree is left dirty.**

---

## §7 ⭐ STEP C, AND THE MEASUREMENT THAT DECIDED IT — A RATCHET IS NOT A DISTANCE MEASURE

Scoping STEP B's coverage note turned up one more leg whose blocker had **dissolved**:
`c_eg*dln_ph(-1)`, production's **capital-gains momentum** term in the dwelling HOST
(`au_pac.mod:2186`), `c_eg = 0.5481`, **LIVE**. The twin listed it NOT PORTED *"needs a house-price
index"* — P69 cleared that data and **STEP A built `AU_DLN_PH`**. ⇒ ported as `au_ih_ceg`, no bridge
(fraction on fraction). ⛔ `b_ph_ih`'s Tobin-Q leg stays dropped and is now the **only** absent host
leg: trap 11 licenses dropping because **both** conditions hold — `b_ph_ih = 0` **and** its object
`p_IH_level − p_C_level` does not exist in the twin.

⚠⚠ **STEP C MADE THE RATCHETS WORSE, AND IT IS LANDED ANYWAY. THE MEASUREMENT IS WHY.**

| | after STEP B | after STEP C |
|---|---:|---:|
| DEFECT | 34 | **35** |
| `TOTALGAP` | 99 *(= pin)* | **100** *(pin 99)* |
| `INSIDE` | 12 *(= pin)* | **11** *(pin 12)* |
| TIER-2 phase misses | 63 | ⭐ **62** |
| TIER-3 outside band | 81 | ⭐ **80** |

**Both ratchet losses are dwelling legs — the block STEP C touched**: `eps_g/dwelling_investment_pct`
flips sign (`ATTRIBUTED → DEFECT`) and `eps_c/dwelling_investment_pct` loses `INSIDE`.

⭐⭐⭐ **BUT THE DISTANCE TO THE CERTIFICATE IMPROVED, AND THAT IS THE MEASUREMENT THE VERDICT
COUNTERS CANNOT SEE.** Mean `|twin − cert|` across all nine dwelling legs:

> **0.3712 → 0.3095, a 17 % improvement.** Four legs closer, five further — but the four move far
> more than the five: `eps_pibar_au` **0.444 → 0.138**, `eps_pop_bar` **0.570 → 0.253**,
> `eps_i` **0.298 → 0.105**, `eps_s` **0.975 → 0.801**, against `eps_g` **0.125 → 0.364** and
> `eps_c` **0.009 → 0.108`.

⇒ ⭑ **§1.-178's doctrine has a converse, and this is it.** That entry taught *"read the VERDICTS,
not the totals"*, because two legs moving oppositely leave a total unchanged. **The mirror is just
as real: a verdict counter is not a DISTANCE measure.** `TOTALGAP` and `INSIDE` count how many legs
sit in which bucket; they went **against** a change that cut mean error to the certificate by a
sixth. Judging STEP C by them alone would have rejected a faithful port that made the block
measurably more like production.

⛔ **THE RULING, and it is the standing one, not a fresh judgement:** **G6** — a worse leg is
disclosed, not reverted; **G7** — nothing re-pinned in either direction; and §1.-164's recorded
stance that *"P67D paid the identity and bought NO score — landing it anyway is the ruling against
tuning to a scoreboard."* ⭐ **STEP C is a faithful port of a live production leg whose object now
exists. It stands, and the ratchet regression is disclosed here as prominently as the gain.**

⚖ **PRINCIPAL'S:** the session's net on the ratchets is **`TOTALGAP` 100 → 100 and `INSIDE`
11 → 11** — `s_bar` took both to their pins and STEP C gave that back — with **DEFECT 36 → 35**.
If the ratchets are to be treated as binding rather than as disclosure instruments, **STEP C is the
one row to reconsider**, and it is isolated: a single parameter, `au_ih_ceg`, on a single line.
