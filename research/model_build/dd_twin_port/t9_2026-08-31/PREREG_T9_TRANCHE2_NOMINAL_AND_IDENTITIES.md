# PRE-REGISTRATION — T9 TRANCHE 2: TWO NOMINAL EXPENDITURE LEVELS AND TWO IDENTITIES

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-31 -->
<!-- twin at writing: endo 321 (aux 65) | exo 112 | param 680 | mod_sha1 bf693a5de431 (post-T9A).
     Written BEFORE any edit. §A delegation as quoted in TRANCHE 1's §0. -->

## §1 HOW THE TRANCHE WAS SCOPED, AND A CORRECTION TO TRANCHE 1'S OWN SCOPING NOTE

Tranche 1 deferred the nominal P·Q overlay as one family on the ground that it shares a
**level-convention** question. That reason was true but **not the binding one, and the
record is corrected here rather than left standing**: of the eight overlay rows, six read a
deflator level the twin does not have at all — `p_C_level`, `p_X_level`, `p_IH_level` and
`p_Qg_level` have no twin counterpart, because the twin carries no `pi_c` / `pi_x` /
`pi_ih` / `pi_g`, and `prices.mod`'s own `[E]` header says it built the **two** accumulators
it could. So the family cannot land as a family. **Only the two rows whose deflator exists
are portable**, and they are in this tranche.

Scoping was redone over the **reference graph**, not the `blocker` column (which the driver
documents as failing in both directions): an `UNADJUDICATED` row is a candidate only if
every read that is itself an equation is adjudicated `PORT`/`PARTIAL`/`DDFORM` — **`SUBST`
excluded, because a substituted input changes the object**. Nine rows survive; four are in
this tranche and the other five are adjudicated in §3.

## §2 THE TRANCHE — FOUR EQUATIONS, TWO BLOCKS

| production | line | twin name | equation | home |
|---|---|---|---|---|
| `dln_k_nm` | `:2423` | `AU_DLN_K_NM` | `(dln_k − w_ib_m·dln_k_m)/(1 − w_ib_m)` | `supply.mod` |
| `ln_d_iad_e` | `:3024` | `AU_D_IAD_E` | `ln_d_iad_e(-1) + iad_e` | `supply.mod` |
| `ln_MN` | `:2912` | `AU_MN_L` | `ln_m_level + p_M_level/100` | `prices.mod` |
| `ln_IBN` | `:2917` | `AU_IBN_L` | `ln_IB + p_IB_level/100` | `prices.mod` |

**Homes chosen by the block=own-`.mod` rule** (trap 35). `supply.mod` already declares
`AU_DLN_KAGG` (production's `dln_k`, PORT) and `AU_IAD_E` (PARTIAL) and needs **one** new
varexo, `AU_DLN_KM` — which is a `build_dbase.m` series, so it is present on a cold run
exactly as `AU_QNM_CYC` already is in that same block. `prices.mod` already declares
`AU_P_M_L` and `AU_P_IB_L` and needs **two** new varexo, `AU_M` and `AU_IB`, both built in
`build_dbase.m` (`:307`, `:890`) and therefore cold-safe. **No new parameter anywhere**:
`au_w_ib_m` = 0.21 is already ported and asserted.

⛔ **UNITS — the one real risk in this tranche, and it is the `/100`.** `p_M_level` and
`p_IB_level` are **PERCENT**; `ln_m_level` and `ln_IB` are **LOGS**. Production writes the
bridge visibly and so does the twin. A missing `/100` would inflate the deflator's
contribution 100-fold and is exactly trap 40's class, so **control T9B-C3 asserts the
bridge structurally, on code lines, by regex** — not by reading the number it produces.

⚠ **THE LEVEL BASE DIFFERS, AND IT IS DISCLOSED RATHER THAN NORMALISED AWAY.** Production's
`ln_m_level` / `ln_IB` are deviation accumulators; the twin's `AU_M` / `AU_IB` are actual
levels in \$bn (`build_dbase.m`), which is why both rows are adjudicated **DDFORM** in the
pin. So `AU_MN_L` and `AU_IBN_L` carry the twin's own level base, and their **first
difference** — the only content a nominal log level has — is production's exactly.
⛔ No normalising constant is invented: an invented constant would make the level *look*
like production's while resting on a number nothing checks.

## §3 THE FIVE CANDIDATES NOT TAKEN, EACH WITH ITS VERDICT

- ⛔ **`i_LB_firms` (`:2854`) and `i_BBB` (`:2857`) — BLOCKED ON A CLOSED RULING, and this is
  the tranche's second finding.** Both read `i_10y` as a **LEVEL**, at weights
  `1 − omega_lb = 0.4812` and `1 − omega_bbb = 0.9000`. `financial.mod:399-402` records
  that *"production's `i_10y` LEVEL is a closed ruling the twin cannot carry"* (R-B3,
  §1.-89; the RB3A probe KILLED at K6, §1.-101, option (b) the permanent stance) — which is
  why the twin's household lending rate `AU_I_LH` drops that leg, and it may only do so
  because `omega_lh = 1` makes the weight **exactly zero**. It is not zero here. ⭐ The
  corporate spreads themselves ARE ported (`AU_S_LB_GAP` / `AU_S_BBB_GAP`) — I first
  recorded them absent by grepping `AU_S_LB_FIRMS`, which is trap 42 in its purest form and
  is recorded as such. What blocks the two rates is the anchor, not the spread.
- ⛔ **`pi_w_m` (`:2449`) and `pi_w_nmk` (`:2452`) — NOT TAKEN.** Portable on reads
  (`pi_w` → `AU_W`, PARTIAL) but they need three new parameters and they are **LIVE** sector
  wage satellites sitting on top of an aggregate wage host that is itself only PARTIAL.
  A later tranche, with the aggregate's PARTIAL status resolved or explicitly accepted.
- ⛔ **`ln_IHN` (`:2919`) — BLOCKED.** Its deflator `p_IH_level` has no twin counterpart
  (no `pi_ih`), the same absence that keeps five of its overlay siblings out.
- ⭑ **`sup_rec_E` (`:3124`) — PORTABLE, DEFERRED FOR A BUILD-ORDER REASON worth writing
  down.** It reads `AU_EPS_Q` (defined in `supply.mod`) and `AU_EPS_NMK` (defined in
  `fiscal.mod`), so its only correct home is **`fiscal.mod`**, which runs LAST — putting it
  in `supply.mod` would make a cold pilot abort on a history that does not exist yet, which
  is precisely the hazard `fiscal.m`'s CONTROL C-D4 already watches from the far side. It
  needs one new parameter (`au_phi_sup_rec` = 1). Next tranche.

## §4 PREDICTIONS

- **P1 — INERT.** Nothing reads any of the four in the twin (they are `PORTED UNWIRED`, the
  established disclosed pattern). `diff_legs` **0 moves, 0 flips, 0 verdict transitions** on
  136 legs; the triple **0.0005 / 0.0072 / 0.0066**, three walls pass; PILOT GATE ALL PASS;
  TIER 1 PASS; TOTALGAP 99; INSIDE 12. *Band: exact.*
- **P2 — DIMS.** `endo 321 → 325`, aux 65, exo 112, param 680 all unmoved. *Band: exact.*
  ⚠ **This makes the RDP §2 dimension sentence stale again in the same session, and Check I
  will say so.** It is corrected in the same commit, and that is the point of the guard.
- **P3 — COVERAGE.** `121 → 125 → 129/377` (34.2 %); `UNADJUDICATED 135 → 131`. *Band: exact.*
- **P4 — THE BRIDGE IS PRESENT.** T9B-C3, the structural `/100` regex, passes on both
  nominal rows.
- **P5 — THE NOMINAL ROWS MOVE.** `std(AU_MN_L)` and `std(AU_IBN_L)` on history are each
  `> 1e-4`. ⚠ Weak by itself — a log level of a growing series must move — so it is stated
  as a floor, not as evidence of correctness; **T9B-C1 is what tests correctness.**

## §5 CONTROLS

- **T9B-C1 (must PASS, structural).** The nominal rows' **growth** decomposes exactly:
  `max|Δ AU_MN_L − Δlog(AU_M) − Δ AU_P_M_L/100| = 0` to machine precision, and the same for
  the `IB` pair. This is the level-base-invariant test — it holds whatever base the twin
  carries, and it fails on a wrong bridge, a dropped term or a wrong operand.
- **T9B-C2 (must be able to FAIL).** `max|AU_DLN_K_NM − (AU_DLN_KAGG − au_w_ib_m·AU_DLN_KM)/(1 − au_w_ib_m)| < 1e-12`
  on history, **and** `std(AU_DLN_K_NM) > 1e-8`. The second half is the one that can fail:
  a de-composition whose non-mining residual were constant would mean the twin's aggregate
  and mining capital growths move together, which they do not.
- **T9B-C3 (structural, on CODE LINES ONLY — rule 19, the E-C4 pattern).** A word-boundary
  regexp over `prices.mod`'s non-comment lines asserts both nominal rows are written with a
  **visible** `/100` on the deflator term. It fails if a later tidy-up folds the bridge into
  a literal.
- **T9B-C4 (must PASS).** `AU_D_IAD_E`'s recursion reproduces its own definition on history
  to machine zero, seeded one index early so the equation holds at its first evaluable date
  (the Check-H head class the tilts' `i0-1` seed exists for — this row DOES have an own lag,
  unlike tranche 1's, so the seed matters here and is asserted).

## §6 KILL CLAUSES

- **K1 — P1 fails.** Any leg moves ⇒ **revert the whole tranche** and record which row and
  which path. An unwired row that moves a leg is not unwired.
- **K2 — T9B-C1 or C3 fails.** A bridge or operand error. Fix inside the tranche only if the
  cause is nameable from the diff; otherwise revert and record. ⛔ No tolerance widening.
- **K3 — T9B-C2's second half fires** (`AU_DLN_K_NM` is constant). Then the decomposition is
  vacuous in the twin and the row is **adjudicated, not landed** — the other three still land.
- **K4 — COVERAGE moves by anything other than +4.** Stop and reconcile before committing.

## §7 ACCEPTANCE

Block checks on `supply` and `prices` clean; FULL battery `T9B` 0 aborts (ABORT lines first,
then MTIMES); P1–P5 scored; C1–C4 reported with their numbers; `diff_legs` against the
pre-edit snapshot; sweep 13 PASS + A GREEN; Check W re-frozen from the T9B set alone with
`--register=` if any frozen report moves content; coherence probe unchanged; **the RDP §2
dimension sentence corrected in the same commit** (Check I); register entry; commit + push.

---

## §8 AMENDMENTS MADE DURING EXECUTION — both recorded, both made after seeing a number

**(a) `dln_k_nm` is REFUSED, by the twin's own guard, and it is NOT in the tranche.**
`supply.m`'s CONTROL **L2-C1** fired on the block check, before any battery was spent:
*"AU_DLN_KAGG is READ by another equation in supply.mod … It is ported DELIBERATELY UNWIRED
— the twin already reaches non-mining capital EXACTLY via `AU_KB_NM`, and two disagreeing
capital objects must not both go live. STAGE 8b must CHOOSE."* ⭐ **The guard was right and
was not silenced.** Every read the row needs exists (`AU_DLN_KAGG` PORT, `AU_DLN_KM` PORT,
`au_w_ib_m` ported), so it is blocked by a **deferred design decision**, not by absence —
and choosing between the twin's two capital objects is STAGE 8b's, not a reporting
tranche's. ⚠ Note the shape of it: `AU_DLN_K_NM` would itself have been unwired, so nothing
economic would have gone wrong today; what would have gone wrong is that `AU_DLN_KAGG`'s
"unwired" claim in the file would have become **false**, and the next port would have
extended from it. **The tranche is therefore THREE rows, not four, and P3's band becomes
`COVERAGE 125 → 128` (33.9 %), `UNADJUDICATED 135 → 132`.**

**(b) T9B-C1's wall is corrected from `== 0` to `< 1e-12`, and the correction is disclosed
because it was made after seeing the number.** The control was first coded as exact equality
and measured **9.949e-16** — it fired on floating-point rounding. Exact equality is
**arithmetically impossible** for this identity: it runs through `log()` and a division,
unlike tranche 1's rows which are additions of the same doubles, so `== 0` was never a
testable control. §5's own wording is *"to machine precision"*, and 1e-12 is this project's
standing identity wall — the one `C-C1`, `E-C6` and `T9-C1` all use. ⛔ **This is a
mis-coded control corrected to match its own pre-registration, not a wall widened to reach
green**, and the distinction is exactly the one K2 forbids blurring, so it is written down
in the prereg, in `prices.m` beside the assertion, and in the block report.

---

# RESULTS — SCORED, ON BATTERY `T9B` (2026-09-01)

`zsh dd_twin/run_step.sh T9B`, **0 aborts**; all eleven parity/gate tokens identical to T9A's.
Both blocks were block-checked first, and **two guards fired there** before a battery was
spent — §8 records both.

| | prediction | result |
|---|---|---|
| **P1** | INERT | ⭐ **HELD.** `diff_legs`: **136 legs, no leg changed — verdict, peak quarter or value. IDENTICAL.** Triple **0.0005 / 0.0072 / 0.0066**, three walls PASS. PILOT GATE ALL PASS; TIER 1 PASS; TOTALGAP 99/99; INSIDE 12/12 |
| **P2** | `endo 321 → 325` (amended to **324** at §8(a), three rows not four) | **HELD on the amended band.** `endo 324` (`orig_endo 259`), aux 65 / exo 112 / param 680 unmoved; `mod_sha1 bf693a5de431 → 3db420df5733` |
| **P3** | `COVERAGE 125 → 129` (amended to **128**) | **HELD on the amended band.** `COVERAGE = 128/377 = 34.0 %`; `UNADJUDICATED 132` |
| **P4** | the `/100` bridge is present (T9B-C3) | **HELD, and PROVED ABLE TO FAIL**: the pattern matches the live `.mod` (both rows) and returns **0** on a `/100 → *0.01` folding and **0** on a deleted bridge |
| **P5** | both nominal rows move | **HELD.** `std(AU_MN_L) = 7.3872e-01`, `std(AU_IBN_L) = 6.7117e-01` (floor 1e-4) — a floor, not evidence; **T9B-C1 is the correctness test** |

**T9B-C1** = `9.949e-16` against a 1e-12 identity wall (see §8(b) for why the wall is not
exact zero). **T9B-C4** = law `0.0e+00` at every evaluable date including the first, range
`2.0449e-01`. **T9B-C2** was retired with the row it guarded (§8(a)).

## ⭐ WHAT THE FROZEN-RECORD DRIFT SHOWED, READ BEFORE RE-FREEZING

Six frozen reports drifted, more than tranche 1's three, and two of them by dozens of lines —
so the drift was read line by line before the record was touched. Three classes, and **none
of them is economics**:

1. **Dimension bookkeeping**: `pf_phase0` (321→324, 256→259), `pf_phase2` (325→328 plus its
   MCE-only / auxiliary-partition counts), `rb3a_probe` (363→366).
2. **Solver noise at 1e-15/1e-16**, every value 5–7 orders inside its wall: `pf_gates_twin`'s
   ramp-A residual 7.36e-16 → 5.71e-16, its CES-reconstruction control 2.665e-15 → 3.553e-15;
   `pf_monetary_irf`'s no-shock residual 6.517e-16 → 7.859e-16. **No IRF peak moved.**
3. ⭐ **One qualitative change, and it is an IMPROVEMENT that was not predicted.**
   `pf_e2_e3`'s **k=8 leg goes stopping FALSE → TRUE**, its relative residual **5.772e-11 →
   8.490e-16**, and the report's *"at least one k-leg STALLED BY THE STOPPING RULE"*
   disclosure paragraph disappears because no leg stalls any more. ⚠ **Its adjudication is
   unchanged**: under the R4-4 re-point (§1.-231) the criterion is the correctness residual,
   which was already inside the wall at k=8, so the leg was CORRECT before and is CORRECT
   now. Mechanism: three more endogenous change the stacked Newton system's size, and the
   solve now reaches tolerance instead of stalling one iteration short. ⛔ **Recorded, not
   claimed as a repair** — nothing in this tranche was aimed at the PF solver, and an
   improvement nobody designed is a fact about conditioning, not a result.

Record re-frozen and re-sealed from the T9B set alone (trap 54), `--register=§1.-239`
carrying that three-class reconciliation (trap 55); **Check W PASS**.

## ⛔ AND THE RDP DIMENSION SENTENCE WENT STALE WITHIN THE SAME SESSION

Check U went **FAIL** on `RDP twin endo count quoted 321.0 vs live 324.0` — a sentence
corrected to 321/256 a few hours earlier for T9A. It was corrected again in this commit, and
the point is worth keeping: **the guard caught it, the written instruction beside it did
not.** That comment block in `S02_overview.tex` has now recorded the same lesson three times
from three different sessions; this is the first time the interval was hours.
