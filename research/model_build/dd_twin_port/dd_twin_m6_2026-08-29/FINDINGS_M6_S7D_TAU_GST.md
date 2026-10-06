# FINDINGS — M6 STAGE 7 STEP D: `tau_GST_gap` LANDED. MEAN(LIVE) 98.3 → 99.9 %, MISSING 1 → 0.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 6928a6c0 | twin: endo 220 (aux 62) / exo 82 / param 552 | mod_sha1 640cde2247a1 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

Pre-registration: `PREREG_M6_S7D_TAU_GST.md` (written before any edit). Driver:
`research/sessions_archive/NEXT_SESSION_PROMPT.md` §3.1. **Nothing committed — tree left dirty for the principal.**

---

## §1 RESULT

| measure | before | after |
|---|---|---|
| Check B `pQ_nm` states present | 95.2 % | ⭐ **100.0 %** |
| Check B `pQ_nm` REPRODUCED | 95.13 % | ⭐ **99.97 %** |
| Check B `pQ_nm` sign | 15/15 | **16/16** |
| ⭐ **Check B MEAN(LIVE)** | 98.4 % / 98.3 % / 32-32 / missing 1 | ⭐⭐⭐ **100.0 % / 99.9 % / 33-33 / missing 0** |
| Check C COVERAGE | 69/377 = 18.3 % | **70/377 = 18.6 %** (UNADJUDICATED 250 → 249) |
| the `tau_GST_gap` slot | MISSING | `0.014476` vs frozen `0.014476`, **ratio 1.00 `ok`** |
| WALL 1 replication | — | **2.273e-11** |
| TOTALGAP / INSIDE / DEFECT / UNPORTED | 100 / 11 / 35 / 65 | ⭐ **100 / 11 / 35 / 65 — all unchanged** |
| max \|Δ\| over 136 IRF legs | — | **8.551e-05**, 0 sign flips, 0 peak-quarter changes, **0 verdict changes** |
| guards | `B/C/D/F/L/R/S/T/V/Y` PASS; `X` 2 OPEN; `Z`/`U`/`W` FAIL | ⭐ **identical** |

⭐ **8.551e-05 is ~90× below the twin's own median solver floor (0.0077, §1.-172).** The last
missing state of the twin's largest belief vector landed at an IRF cost that is
**unmeasurable against the model's numerical noise**, and every ratchet held.

`PILOT GATE: ALL PASS`. Twin dims `219 (aux 62) / 81 / 547` → **`220 (aux 62) / 82 / 552`**.

⭐ **REPRODUCIBILITY (§4 rule 9).** The battery ran **four times**; the final two are the same
model and are **bit-identical**: `max |Δ| run1 vs run2 = 0.000e+00` across all 136 legs, **0**
verdict changes, **0** peak-quarter changes, same `mod_sha1 640cde2247a1`, same dims,
`PILOT GATE: ALL PASS` both times.

---

## §2 ⛔⛔⛔ THE ONE REAL DEFECT IN THIS STEP WAS MINE, TWO GUARDS CAUGHT IT INDEPENDENTLY, AND IT MADE A GOOD NUMBER LOOK LIKE A FINDING

The first battery (`S7D3`) returned: `PILOT GATE: ALL PASS`, `WALL 1 replication AU_TAU_GST_GAP =
0.000e+00`, TOTALGAP unmoved, Check B 100 %. I recorded in draft: *"max |Δ| = 3.995e-06 — the live
channel is real but nearly inert."*

⛔ **IT WAS NOT INERT. IT WAS NOT RUNNING.** `Check S` (cherrypick):

> `OPEN  blocks/prices.mod defines AU_TAU_GST_GAP — EXOGENOUS in consumption_joint.mod`

I had written the Zimic split correctly and **omitted `AU_TAU_GST_LIVE` from `prices.m`'s
cherrypick list**, so `aggregate()` resolved the state as an exogenous read from the dbase. The
`a_pQ_GST` leg was live (the constructed history did feed the target — hence the 4e-06), but
**production's automatic-stabiliser loop `AU_Y_GAP → AU_TAU_GST_GAP` was absent**: the state was
FED and could not RESPOND. That is Check F's class (a `varexo` state cannot move) reached from a
different direction, and it is the §1.-160 P68 failure mode.

⭐ **`Check C` found the SAME defect independently from the other side** — `coverage_map_pin.txt`
maps to twin equation `AU_TAU_GST_GAP`, *"which does NOT exist"*, because Check C reads the joint
model where the state had no equation. **Two instruments, one defect, neither trusting the other.**

### ⭐⭐⭐ AND IT LEAVES A NEW, REUSABLE TELL — AN *EXACTLY ZERO* WALL IS EVIDENCE OF A DEAD CHANNEL

| | dead (`S7D3`) | live (`S7D5`) |
|---|---|---|
| WALL 1 `AU_TAU_GST_GAP` | ⛔ **0.000e+00** | ✅ **2.273e-11** |
| twin dims | endo 220 (aux **63**) / exo 82 / param **550** | endo 220 (aux **62**) / exo 82 / param **552** |
| max \|Δ\| over 136 legs | 3.995e-06 | **8.551e-05** |

⛔ **A replication residual of EXACTLY 0.000e+00 on a state that is supposed to be SOLVED is the
signature of a data replay** — the "simulation" was reading the state straight out of the dbase, so
sim ≡ data trivially. **I read that exact zero as the strongest possible pass.** It was the
opposite. ⭐ The live law returns 2.273e-11 — a real solved residual — and the true IRF effect is
**20× larger** than the dead-channel artefact.

⚠ **This is the second time THIS BLOCK has paid for this exact class.** `prices.m`'s own comment
already records Check S catching it for `AU_PQ_HAT`. Recorded in the code at the fix site.

---

## §3 ⛔⛔ TWO THINGS THE DRIVER PUBLISHED ABOUT THIS ROW ARE REFUTED — both measured before editing

Full argument in `PREREG_M6_S7D_TAU_GST.md` §1. In short:

**3.1 The driver's pre-registered test was INERT.** It instructed: *"predict a Check B ratio in
(0.5, 2.0) against the frozen literal, and let the run refute it."* ⛔ That ratio was **already
1.000 and could not be moved by this row**: the mint reproduced the frozen literal at
`|d| 3.123e-17` (`pQ_nm_design2_mint.txt:44`) before the twin had the state at all, `build_joint`
copies mint values verbatim, and Check B's bridge for this state is 1.0. **The h-loading is a
function of the companion's COEFFICIENT matrix, not its data** — so the slot reads 1.00 for *any*
unit class. ⭐ Check F's founding lesson (§1.-190) one level up: the driver proposed to settle a
**units** question with an instrument that reads **coefficients**.

**3.2 The class is FRACTION, not PERCENT — and production says so in its own comments.** The
scoping tallied "two of three readings say PERCENT" by counting only this state's own two readers
plus its shock. It missed the **tax-gap family**, which shares `alpha_tau` and the law shape:

| reading | implies |
|---|---|
| `b_G` `w_c = 0.55` — the same parameter `b_H` uses as the consumption/GDP share | FRACTION |
| `b_G` `w_bG_payg = 0.47` — production's comment: *"PAYG **revenue base share** ~ COE/GDP"* (`:1243`) | **FRACTION `[stated]`** |
| `b_G` `w_bG_cit = 0.20` — production's comment: *"CIT **revenue base share** ~ corporate GOS/GDP"* (`:1244`) | **FRACTION `[stated]`** |
| `c_hat` `a_c_PAYG = −0.2387` — else a 1pp payroll rise cuts consumption **24 %** | FRACTION |
| `to_gap` `a_to_stamp = 1.50` (a CLOSED register item) — else **−150 %** turnover | FRACTION |
| ⭐ **P3, measured this session**: `std(AU_TAU_GST_GAP) = 1.877e-03` — 0.19 pp of GST rate under FRACTION; 0.0019 pp (inert) under PERCENT | **FRACTION**, from the state's own dynamics |
| `pi_c` `alpha_GST = 0.05` | PERCENT |
| `eps_tau_GST` `stderr 0.10` | PERCENT |

**Six to two**, and three of the six are national-accounts shares production labels as such.
**`b_G` is not the odd one out; it is three of the votes.**

---

## §4 ⭐⭐⭐ WHY THE 100× DID NOT GATE THE WORK — THE CONSTRUCTION IS UNIT-CLASS **COVARIANT**

The history is built by iterating **production's own live law** on `AU_Y_GAP` with zero
innovations — the idiom already in the repo for the sibling `tau_PAYG_gap` (`consumption.m:196`).
`AU_Y_GAP` is FRACTION (`build_dbase.m:663`) exactly as production's `yhat_au` is, so the recursion
emits a series in **production's units for `tau_GST_gap`, whatever those units are.** Every bridge
is 1.0 **by derivation, not assumption**, and `eps_tau_GST` — the one PERCENT-flavoured input — is
structurally excluded because innovations are zero.

⇒ **I never had to decide the class to build a faithful twin**, which is a better outcome than
picking a side. The residual tension is a **candidate 100× inside production** and is §5's item.

---

## §5 ⛔ THE "no GST series" BLOCKER WAS REFUTED WITHOUT NEW DATA — the FOURTH such claim in three sessions

`prices.mod`, `prices.m` and `prices_block_report.txt` all carried *"a_pQ_GST*tau_GST_gap is DATA
(no GST series exists) … Do NOT substitute for it"* — for five weeks. ⭐ **The sibling needs no
series either.** `tau_PAYG_gap` is adjudicated `PORT` with an **identical dependency set**
(`eps_*`, `yhat_au`) and a *constructed* history. This is not a substitution; it is the same
construction, from production's own law. All three sites are corrected in place with the false
sentence quoted and dated.

⭐ **The pattern is now explicit enough to state as a rule:** *an absence verified against ONE
object must not be carried to a SECOND without re-testing it against that object's own dependency
set.* (After the house-price index, `q_market_exag`, and government investment.)

⚠ And `coverage_inventory.csv` listed the blocker as `UPSTREAM:eps_tau_GST,yhat_au` — where
`yhat_au` is `PORT`→`AU_Y_GAP` and `eps_tau_GST` is a shock. **The blocker column was
over-inclusive here too**, the same Check-J-inside-Check-C class §2 of the scoping already named.

---

## §6 ⭐ A SIDE FINDING: `pac_expectation_pac_pQ_nm` STAYS `SUBST`, BUT ON **ONE** REASON, NOT THREE

`coverage_map_pin.txt`'s note gave three reasons. Re-checked this session:

1. **STANDS, and is now the only one:** the twin's `AU_PQ` **IS `au_cpi`** (`build_dbase.m:186`),
   not production's non-mining VA deflator — a genuinely different OBJECT, and the §1.-193 spine
   class. Check B is structurally blind to it.
2. ⛔ **DISCHARGED** by this step — *"10 production states still absent, worth 27.1 %, of which
   `tau_GST_gap` (4.84 %) is a DATA blocker with no milestone"* is now **zero absent**, and the
   `tau_GST` clause was doubly wrong because the blocker was never DATA.
3. ⛔ **DISCHARGED at M5 STEP E** — `AU_PQ_HAT` reads `AU_YHAT_NM`, not `AU_Y_GAP`, so the 1.58×
   substitution is gone.

⇒ **The verdict is unchanged and its ground has narrowed from three reasons to one.** ⚠ Two of the
three were already false when last read — this file's own staleness hazard in miniature: *a SUBST
verdict surviving on reasons nobody re-checks.* Corrected in place.

---

## §7 ⚠ A HARNESS ERROR OF MY OWN THAT COST ~20 MINUTES — AND IT PRINTED A REASSURING MESSAGE

My first battery launch was
`rm -f dd_twin/S7D2.done dd_twin/S7D2_*.log && … && nohup zsh run_step.sh S7D2 & ; echo "launched"`.
In zsh an **unmatched glob is a hard error**, so `rm` failed on `S7D2_*.log` (no such files yet),
the `&&` chain died, `run_step.sh` **never ran** — and the trailing `echo`, a separate statement not
conditioned on the launch, printed **"launched S7D2"**. I polled a battery that did not exist.

⭐ **The tell was in the launcher's own output, one line above the reassuring one**
(`(eval):1: no matches found`). I read the exit code and the last line. ⇒ **Rule: a progress
message not conditioned on the launcher's exit status is a fabricated confirmation** — §6 trap 19's
class ("an instrument can parse nothing and still print a clean result") in a harness command rather
than a checker. **Verify a launch by its ARTEFACT** (`<TAG>_pilot.log` exists and MATLAB is up), which
is what the successful relaunch did.

---

## §8 ⚖ FOR THE PRINCIPAL

1. ⭐ **NEW — a candidate 100× INSIDE PRODUCTION.** `tau_GST_gap`'s unit class is internally
   inconsistent: six readings say FRACTION (three of them national-accounts shares production
   labels as such, plus the state's own measured scale), two say PERCENT (`pi_c`'s `alpha_GST`, and
   `eps_tau_GST`'s `stderr 0.10`). Under FRACTION, `pi_c` prices a +1 pp GST rise at **0.015 pp** of
   cumulative CPI level where the 1999 GST introduction moved the CPI by order **3 pp**.
   ⛔ **Not acted on** — production is READ-ONLY, G5 forbids re-estimation, and the twin's port is
   covariant to the answer. Recorded for M8.
2. ⛔ **A THIRD unattributed token regression, for §5 item 3 of the driver.** `PF BATTERY: ABORTED`
   **first appears at `S7C`** (last session) and is absent from `SBAR1`/`SBAR2`/`S7A1`/`S7B3`.
   ⭐ **Verified NOT mine** — it predates this session's first edit. It joins `pf_monetary_irf`
   and `tot_parking` as regressions that must be adjudicated **before** Check W is re-frozen.
3. **G10 and G19 are carried, untaken.** This step did not touch either: TOTALGAP and INSIDE are
   both **unchanged**, so G19's BIND-or-DISCLOSE question is not exercised here.

## §9 WHAT THIS STEP DID **NOT** DO
⛔ No re-estimation. ⛔ **No ratchet re-pinned, in either direction** (G7) — `belief_fidelity_pin`
still reads `pQ_nm 88.55 %`, deliberately. ⛔ No production file touched. ⛔ No substitution.
⛔ `b_G` **not** ported — it is the driver's §3.2 and the other half of §3.2's compensating pair;
it now has §3.2's unit finding on the record before it is attempted.
