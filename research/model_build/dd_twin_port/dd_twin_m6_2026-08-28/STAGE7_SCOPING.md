# STAGE 7 SCOPING — measured before the stage runs, so the stage does not re-derive it

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: endo 219 (aux 62) / exo 81 / param 547 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-28 -->

<!-- repo-head: 0f2cb37b | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-28 | MATLAB-free -->

## §1 THE PARTITION VERIFIES — AND SO DOES THE DRIVER'S NUMBER, ONCE THE METHOD IS FIXED IN **BOTH** DIRECTIONS

The driver's §3.1 row list resolves to **exactly 70 unadjudicated rows** against
`coverage_inventory.csv`. ✅ **The partition closes as claimed.**

⚠⚠⚠ **AND HERE IS A FINDING I PUBLISHED IN THIS DOCUMENT AND THEN REFUTED WITH MY OWN NEXT
MEASUREMENT. IT IS WITHDRAWN IN PLACE RATHER THAN QUIETLY EDITED** (driver §8). An earlier draft of
this section read *"the driver's §2 method returns 31, not 38 … SCC-aware gives 40 … the driver's
published figure needs a correction."* ⛔ **BOTH of my numbers were wrong, in OPPOSITE directions,
and the driver's 38 is EXACTLY RIGHT.**

| method | portable | what it gets wrong |
|---|---:|---|
| §2 as literally written — one hop, no cycle handling | 31 | ⛔ **UNDER**: a plain fixpoint can never admit a **simultaneous block**, because each row in it is blocked by another row in it forever |
| + collapse strongly-connected components first | 40 | ⛔ **OVER**: it silently treats a **production-exogenous** name as available, without ever asking whether the **TWIN** has it |
| ⭐ **+ measure twin availability for those names** | ⭐ **38** | ✅ **= the driver's published figure, exactly** |

⭑⭑⭑ **THE LESSON IS ABOUT THE INSTRUMENT, NOT THE DRIVER.** Each fix alone gives a *worse* answer
than the driver's; only both together reproduce it. ⛔ **And the second error is the more dangerous
one, because it fails OPTIMISTIC** — it reports rows as portable that are blocked, and a session
acting on it would have started building `rp_k` and discovered `p_IB_level` missing only at the
first compile. ⭐ **Measured, not assumed: of the 8 production-exogenous names appearing as
blockers anywhere in the inventory, SEVEN ARE ABSENT FROM THE TWIN** — `p_C_level`,
`p_C_star_level`, `p_IB_level`, `p_IB_star_level`, `p_IH_level`, `p_IH_star_level`, `p_M_level`,
every one of them a **deflator LEVEL**. Only `pi_w_gap` is present (`AU_PIW_GAP`). ⇒ **That is
§1.-193's spine finding arriving from a completely different direction**, and it is why "treat an
unknown name as available" is not a harmless default here.

⇒ **What survives, unchanged: the driver's §2 CONCLUSION and its stage ORDER.** STAGE 7 at **38**
against STAGE 6 at **6** (§7) is the same ruling. ⭑ What is genuinely worth carrying forward is
that **§2's PROSE under-describes the method that produced its own number** — a session
reimplementing it from the text alone gets 31 and would wrongly "correct" a correct figure, which
is exactly what happened here.

**The three simultaneous blocks in STAGE 7, all confirmed by the SCC pass:**

| block | rows | verdict |
|---|---|---|
| `b_G` · `tau_G` · `w_G` | 3 | ⭐ PORTABLE as a block — the driver's *"the sector accounts port as ONE"*, mechanically confirmed |
| `tau_G_res` · `w_G_res` | 2 | ⭐ PORTABLE as a block |
| `dln_ph` · `ph_eq` · `ph_gap` · `prop_H_real_gap` · `uc_h_gap` | 5 | see §2 — it **unblocks**, on a structural zero |

## §2 ⭐⭐⭐ THE `uc_k` KEYSTONE ADJUDICATION THE DRIVER DEMANDED, ANSWERED WITH NUMBERS

The driver: *"`i_COE`/`i_LB_firms`/`i_BBB` read `i_10y`, a LEVEL where the twin has only
`AU_I10Y_GAP`, a gap — so landing `uc_k` is necessary and NOT sufficient. **Adjudicate that
mismatch explicitly before building.**"* ⭑ **It splits, and it splits cleanly.**

First, what `i_10y` even is at this vintage. `au_pac.mod:2836`:
`i_10y = i_10y_eh - chi_i10y_u*(100*u_gap(-1)) - chi_i10y_pv*(100*pv_u_gap)`, and
**`chi_i10y_u = 0`, `chi_i10y_pv = 0`** `[stated]`. ⇒ **`i_10y` IS `i_10y_eh` EXACTLY**, and
`i_10y_eh` is the **CLOSED R-B3 RULING** (§1.-89; the RB3A probe KILLED at K6, §1.-101; option (b)
is the permanent stance). ⇒ ⭑ **The blocker on production's long-rate LEVEL is a RULING, not data
and not effort.** No search closes it and none should be attempted.

Then the loadings, and this is the whole finding — **the household leg and the corporate leg are
not in the same position at all:**

| equation | its `i_10y` LEVEL share | verdict |
|---|---:|---|
| `i_lh` (`:3199`) household lending rate — `omega_lh` = **1** | ⭐ **EXACTLY 0** | ⭐ **PORTABLE. It reads `i_au` and `spread_lh` and NOTHING ELSE.** |
| `i_COE` (`:2850`) — `omega_coe` = 0.15 | **85.00 %** | BLOCKED by the closed ruling |
| `i_LB_firms` (`:2853`) — `omega_lb` = 0.5188 | **48.12 %** | BLOCKED |
| `i_BBB` (`:2856`) — `omega_bbb` = 0.1 | **90.00 %** | BLOCKED |
| **`wacc`** = `0.5*i_COE + 0.3*i_LB_firms + 0.2*i_BBB` | ⛔ **74.94 %** | ⛔ **three quarters of `uc_k`'s credit anchor is the closed ruling** |

⇒ ⭑⭑⭑ **THE ANSWER: `uc_k`'s corporate credit chain can never be `PORT` — at best `PARTIAL`/`SUBST`
— and the ground is a CLOSED RULING, so that is PERMANENT, not a to-do.** Under the standing
doctrine (*a ledger row may record only an IMPOSSIBILITY*) a **REGIME-GATED/ruling-gated** row is
exactly the admissible kind. ⛔ **Do not open a data search for `i_10y`.**

⇒ ⭐ **AND THE HOUSING BLOCK IS FREE.** `i_lh` was the only thing standing between the 5-row housing
cycle and portability; every other external dep of that cycle (`p_Qdw_level`, `tau_stamp_gap`,
`tau_prop_gap`, `uc_trend`, `tr_H_real_gap`) is itself a STAGE-7 portable row. **The household side
of STAGE 7 lands; the corporate side does not.**

⛔⛔ **AND THE INVENTORY CANNOT SEE THIS.** `coverage_inventory.csv` lists `i_10y` as an
`UPSTREAM:` blocker of `i_lh` — **while the coefficient on it is exactly zero.** That is
**Check J's class inside Check C**, already recorded once (M5 scoping) and here it would have cost a
correct row: a session trusting the blocker column would have called `i_lh` blocked and lost the
housing block with it. ⭑ **The blocker column is parsed from equation TEXT and does not read
coefficient VALUES.**

## §3 ⭑ ONE ROW THE DRIVER'S §3.1 LIST IS MISSING, AND IT IS LOAD-BEARING

**`i_au` (`au_pac.mod:2260`) — `i_au = i_gap + ibar`.** A pure identity. **Both inputs are already
in the twin**: `AU_I_GAP` (policy) and `AU_IBAR` (**ported at STAGE 5**, §1.-194). Its
`coverage_inventory` blocker is **`NONE`** — it is one of Check C's 16 PORTABLE-NOW rows.

It is **not in the driver's STAGE 7 row list**, and it gates `i_lh` (hence the housing block),
`i_COE`, `i_LB_firms` and `i_BBB`. ⇒ ⭑ **Re-sequence it into STAGE 7 under trap 16** (*port a row in
the stage where its twin-side reader exists*) — the identical treatment `s_COE`, `i_lh`, `pi_Q_dw`
and `p_Qdw_level` already received. ⚠ **`dln_c` (`:2353`) is the same shape** — blocked only by
`ln_c_level`, which is `PORT` — and the driver puts it in STAGE 8b; note it, do not move it twice.

## §4 WHAT REMAINS BLOCKED, AND BY WHAT — the honest residual

| binding blocker | blocks | class |
|---|---:|---|
| the `b_*` belief-VAR states (`b_g_gap`, `b_i_gap`, `b_pi_au_gap`, `b_q_m_gap`, `b_s_gap`, `b_s_gap_lag`) | 2 rows (`pv_yh`, `pv_r_lh_gap`) | **STAGE 8a** — the insulated belief VAR is a CLOSED item; these are its `pv_*` readers |
| `i_10y` LEVEL via `wacc` | the corporate credit chain + `uc_k` | ⛔ **CLOSED RULING** (§2) |
| `pi_c` | 1 | ⛔ **spine-blocked** (§1.-193) |
| `nfa_gdp` | 1 (`wealth_gap`) | STAGE 6 |

⭑ **`tau_GST_gap` is PORTABLE** (`:3345`, blocker `eps_tau_GST` + `yhat_au`, and `yhat_au` is
`PORT`→`AU_Y_GAP`). It is `pQ_nm`'s **only remaining MISSING belief state, worth 4.84 %** — the one
row in this stage that moves **Check B**.

---

## §5 ⛔ A DRIVER CORRECTION FOUND WHILE SCOPING — STAGE 8d's CHECK U ROW IS WRONG THREE WAYS

The driver's §3.2 8d table says: *"**U** — `S11_properties.tex` carries **3** stale exhibit numbers:
T1 pass 73 → 69, T2 pass **4 → 7**, T3 outside **82 → 80**."* **Measured by running Check U:**

| claim | driver says | ⭐ **live, measured** | file |
|---|---|---|---|
| S11 T1 pass | 73 → 69 | ✅ 73 → **69** | `S11_properties.tex` |
| S11 T2 pass | 73 → **7** | ⛔ 4 → **12** | `S11_properties.tex` |
| S11 T3 outside | 82 → **80** | ⛔ 82 → **81** | `S11_properties.tex` |
| T1 miss | *not listed* | ⛔ 10 → **14** | `S02_overview.tex` |
| T2 pass | *not listed* | ⛔ 4 → **12** | `S02_overview.tex` |
| T2 miss | *not listed* | ⛔ 70 → **62** | `S02_overview.tex` |
| T3 outside | *not listed* | ⛔ 82 → **81** | `S02_overview.tex` |
| twin pop multiplier | *not listed* | ⛔ 0.833 → **0.731746** | `S02_overview.tex` |

⇒ **8 stale claims across TWO files, not 3 in one.** ⭑ **And the driver's own framing is what makes
this matter**: 8d says the three checks are ONE job *because "fixing one alone makes the section look
current when it is not"* — and its own row list would have left **five** stale claims in the very
section it was fixing, four of them in a **different file it does not name**.

⛔⛔ **DO NOT FIX THESE UNTIL THE LAST BATTERY HAS RUN.** Every number above is regenerated by the
twin battery, and this session's ports move them. Fixing them now would write a *second* stale
vintage into the same prose — ⭑ the exact failure mode Check U exists to catch, committed by the
person fixing it. **Order: land everything → final battery → read the generated reports → correct
the prose → re-freeze Check W.** That is why 8d says W is re-frozen *after* the final battery and
never before, and it applies to I and U as well.

---

## §6 ⭐ `tau_GST_gap` — THE HIGHEST-VALUE ROW IN STAGE 7, SCOPED, AND ITS ONE OPEN QUESTION NAMED

It is `pQ_nm`'s **only remaining MISSING belief state, worth 4.84 % of |h|** — Check B says so
directly — and the one STAGE-7 row that moves **Check B** rather than only COVERAGE.

⭑⭑⭑ **IT IS A ZIMIC SPLIT, AND PRODUCTION SAYS SO IN ITS OWN COMMENT** (driver §6 trap 1):

| law | file | form |
|---|---|---|
| **BELIEF** `var_tau_GST_gap` | `dynare/aux/aux_pQ_nm.mod:208` | `rho_tau_GST*tau_GST_gap(-1) + eps_tau_GST` — ⭐ **a PURE AR(1), reading NOTHING** |
| **LIVE** | `au_pac.mod:3345` | `rho_tau_GST*tau_GST_gap(-1) + alpha_tau*yhat_au(-1) + eps_tau_GST` |

and `:3345`'s own trailing comment is *"(belief stays AR(1) -> documented seam, no regen)"*. ⇒
**Both laws must be ported, to their two different homes** — the AR(1) into the belief core, the
stabiliser form into the fiscal block. ⭑ **The belief leg is trivially constructible: it reads
NOTHING, so it adds no core dependency at all** — a strictly easier case than M4 STEP B's `var_pi_m`,
which at least needed `s_gap`/`s_gap_lag` already present.

Constants, all `[stated]`: `rho_tau_GST = 0.90`, `alpha_tau = 0.05`, `a_pQ_GST = 0.05`,
frozen literal `h_pac_pQ_nm_var_tau_GST_gap_lag_1 = 0.0144757242650596`.
⭐ `alpha_tau` needs **NO bridge**: production's `yhat_au` is FRACTION and `build_dbase.m:663`
builds `AU_Y_GAP` as FRACTION too (`log(AU_YER) - AU_YSTAR_L`), the same class.

### ⛔⛔ THE OPEN QUESTION, AND IT IS A 100× ONE — NAMED, NOT GUESSED

**What unit class is `tau_GST_gap`?** Its two live readers imply **opposite answers**, and the
arithmetic is on file so the next session does not redo it:

| reader | leg | if `tau_GST_gap` is PERCENT (1 = 1pp) | if FRACTION (0.01 = 1pp) |
|---|---|---|---|
| `b_G` (`:3248`, FRACTION of GDP) | `w_c*tau_GST_gap`, `w_c = 0.55` | ⛔ 1pp ⇒ **0.55 = 55 % of GDP**. Absurd. | ✅ 1pp ⇒ **0.55 % of GDP**, and `w_c` reads as the **GST base share**. Coherent. |
| `pi_c` (`:3063`, PERCENT %/q) | `alpha_GST*tau_GST_gap`, `alpha_GST = 0.05` | ✅ 1pp ⇒ **0.05 pp/q**, a gradual pass-through. Coherent. | ⛔ 1pp ⇒ **0.0005 pp/q**. Negligible to the point of inert. |
| the satellite's own shock | `eps_tau_GST`, `stderr 0.10` (`aux_pQ_nm.mod:240`) | ✅ 1sd = **0.1pp** of GST rate. Plausible. | ⛔ 1sd = **10pp**. Absurd. |

⇒ **TWO of the three readings say PERCENT and one says FRACTION** — so one of `w_c` / `alpha_GST`
is a **DERIVED coefficient hiding a 100**, which is the §1.-163/-164 class exactly (*"a derived
coefficient can HIDE a bridge"*, and Check R cannot catch it). ⛔ **I am NOT resolving it by
majority.** `b_G` is a STAGE-7 row this stage would also port, so getting it wrong corrupts two
equations at once in **opposite** directions — a compensating pair, the hardest kind to find.

⭑ **HOW IT GETS SETTLED, and it is a MEASUREMENT, not a preference:** Check B compares the twin's
minted loading against production's **frozen literal** `0.0144757242650596`. A 100× class error
shows up as a ratio of ~100 or ~0.01 and is unmissable. ⛔ **But the class must be argued FIRST and
the prediction pre-registered** — reading the class off the ratio afterwards is tuning to the
scoreboard, which this project forbids. **Pre-register PERCENT (two of three readings, and the
shock stderr is the least deniable of them), predict a Check B ratio in `(0.5, 2.0)`, and let the
run refute it.**

⇒ ⭐ **THIS IS A MILESTONE-SIZED ROW, NOT A LINE:** it is an M4-STEP-B-shaped belief-core addition
plus a live fiscal equation plus a 100× adjudication. **It deserves its own pre-registration and its
own pass**, and it is named here as the single highest-value thing left in STAGE 7.

---

## §7 STAGE 6 VERIFIED WITH THE SAME CORRECTED INSTRUMENT — THE DRIVER IS RIGHT THERE TOO

The driver's §3.3 says *"⭑ **PORTABLE TODAY: `ln_d_iad_e` and `nfa_bar`. THAT IS ALL.**"* and marks
STAGE 6 **2 of 36**. Run with the corrected closure:

| | rows | constructible | can ever adjudicate `PORT` |
|---|---:|---:|---:|
| **STAGE 6** | 36 | **6** | ⭐ **2** |

The six are `nfa_bar`, `ln_d_iad_e`, `x_gap`, and the import-VOLUME cycle
`ln_m_ne_level` · `m_ne_gap` · `dln_m_ne`. ⭑ **But four of the six inherit a `SUBST` input**
(`x_gap` reads `ln_x_eq`→`AU_X_O` SUBST; the import cycle reaches `ln_m_ne_eq`→`AU_M_O` SUBST), so
under **G2's `coef_status = IDENTICAL` rule** none of them can be `PORT` — they would land
`PARTIAL`/`SUBST` at best and **move COVERAGE not at all**.

⇒ ⭐ **The driver's "2" is the count that matters and it is CORRECT.** ⛔ **An intermediate figure
of 9 appeared in my own working and is WITHDRAWN** — it came from the optimistic `ext_ok` of §1 and
counted `ln_MN`, `ln_IBN`, `ln_IHN`, whose deflator levels (`p_M_level`, `p_IB_level`,
`p_IH_level`) are **ABSENT from the twin**, measured.

⇒ **THE STAGE ORDER STANDS AS RULED: `s_bar` → 7 → 8 → 6.** 38 against an effective 2.

## §8 THE REMAINING GUARD DEBT FOUND WHILE SCOPING — FOR STAGE 8d

⛔ **EIGHT PORTED STATES ARE NOT WALLED BY WALL 1.** §1.-192 established the doctrine in its own
comment in `gates/pilot_gate.m` — *"A port whose replication is not walled is a port nothing
tests"* — and then **§1.-194 shipped seven states without applying it**:

`AU_PIBAR_US`, `AU_IBAR`, `AU_IBAR_US`, `AU_USTP_GAP`, `AU_PI_US_GAP`, `AU_PI_US`, `AU_I_US`
(all M6 STAGE 5), plus **`AU_S_GAP_LAG`** (M4 STEP C).

⭑ `AU_S_BAR` was added to `repvars` in this step and came back at **1.421e-14**, so the mechanism
works and costs one line per state. ⚠ **It is NOT done for the other eight here, deliberately**: a
WALL-1 addition can only change the GATE verdict, and if one of them fails, that is a **K1 stop**
which deserves its own adjudication rather than being folded into a step about something else.
**STAGE 8d owns it.**

---

## §9 ⛔⛔ A HARNESS HAZARD FOUND BY WALKING INTO IT — A `.done` TOKEN CAN OUTLIVE ITS OWN RUN

`run_step.sh <TAG>` does `rm -f dd_twin/<TAG>.done` at the start and writes the token at the end.
⭑ **That is safe for sequential runs and UNSAFE the moment two overlap.** At STAGE 7 STEP A the
first attempt aborted in the pilot (a duplicate declaration); I fixed it and relaunched **the same
tag** before the first invocation had exited. Run 1 was still working through its downstream legs,
so:

1. run 2 removed the token,
2. run 1 **finished afterwards and wrote its own**,
3. `until [ -f <TAG>.done ]` returned immediately on **run 1's** token, and
4. its contents — `PF BATTERY: ABORTED`, `PHASE ATTRIBUTION: ABORTED`, `RB3A PROBE: ABORTED` —
   read exactly like a catastrophic failure of run 2, which was at that moment still running fine.

⛔ **This is §4 rule 2's trap in a costume the rule does not name.** The rule says *"a diff against
a stale artefact always passes"*; this is the harder sibling — **a stale artefact that FAILS**, and
so looks like a finding rather than like nothing. ⭑ The tell was **file mtimes**: the token was
`20:13:03` while the pilot log it supposedly summarised was `20:14:14` — *the token predated the run
it claimed to describe.*

⇒ ⭐ **THE RULE, and it costs one line: the token is only evidence if it is NEWER than
`<TAG>_pilot.log`.** Checking `[ -f <TAG>.done ]` alone is not enough, and neither is checking that
it is newer than the *snapshot* — §4 rule 2 already asks for that and it would not have caught this.
⚠ **And the deeper rule is §4 rule 6's, violated by me**: *ONE MATLAB AT A TIME*. I relaunched
without confirming the first process had exited — `pgrep -x MATLAB_maca64` showed it still alive.
**Confirm the process is gone before relaunching a tag, or use a new tag.**

## §10 ⛔⛔ THE `.done` HAZARD HAS A SECOND HALF, AND MY OWN FIX FOR THE FIRST WALKED INTO IT

§9 recorded that a `.done` token can outlive its own run, and prescribed *"confirm the process is
gone before relaunching a tag"*. ⭑ **I then implemented that as `pgrep -x MATLAB_maca64` and it
gave a FALSE ALL-CLEAR on the very next launch.**

⛔ **`run_step.sh` INVOKES MATLAB SEVEN TIMES SEQUENTIALLY** — pilot, PF battery, RB3A, shock
battery, phase attribution, twin-object export, equivalence — so **between legs there is no MATLAB
process at all.** `pgrep` sampled one of those gaps, reported *"no MATLAB running, safe to
launch"*, and a second `run_step.sh` started on top of the first. Both then wrote the same
`S7B_*.log` files and the same `.done`.

⭑ **THE TELL WAS AGAIN AN MTIME, AND IT WAS THE OPPOSITE COMPARISON FROM §9**: `dwelling.m`
(20:43:29) was **NEWER** than `S7B_pilot.log` (20:42:49) — *the log predated the fix it was
supposedly testing*, so the traceback it showed (`Error in dwelling (line 128)`) pointed at a line
that had since become a comment. ⚠ **A traceback whose line number no longer matches the file is
the signature of this class**, and it is worth more than the error text.

⇒ ⭐ **THE WORKING RULE, and it is cheap:** a `pgrep` snapshot cannot detect a multi-leg shell
script. **Wait for MATLAB to be absent CONTINUOUSLY** (a 60-second quiet window is enough — the
gaps between legs are seconds), or simply **use a fresh tag per launch** so two runs can never
alias onto the same artefacts. Both were done before the clean re-run.
⚠ **And the general lesson is the one this project keeps paying for:** the guard I wrote for a
hazard was itself vulnerable to a variant of that hazard, and only a *second* freshness check
caught it. §4 rules 2 and 3 are about instruments; **this is about the instrument that checks the
instrument.**
