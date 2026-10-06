# ⚖ DECISION RULE — M6 STEP `s_bar` (driver `WORKFLOW_dd_twin_M6_STAGES_6_TO_8.md` §3.0, gate G17)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: endo 219 (aux 62) / exo 81 / param 547 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-28 -->

<!-- written BEFORE any edit (P3.a). repo-head: 0f2cb37b | flags: REGIME=0 COMFX=0 OPS=0 | 2026-08-28 -->

## §0 WHAT THIS STEP IS, AFTER THE SCOPING RESOLVED AN AMBIGUITY IN ITS OWN DRIVER

⛔⛔ **THE DRIVER'S §3.0 CARRIES TWO INCOMPATIBLE READINGS AND THE SCOPING SETTLES WHICH IS MEANT.**
It says `s_bar` *"lands inert in the model"* (true — its only production readers `e_level`/`de_level`
are spine-blocked) **and** that it is *"scored on the certified RER legs"* (which an inert object
cannot move) **and** it pre-registers §1.-169's `TOTALGAP 99 → 101` with two unemployment legs
flipping (which only a change to a LIVE equation can produce).

⭑ **RESOLVED BY MEASUREMENT, NOT BY PREFERENCE.** §1.-169's numbers came from a construction
(`NEXT_SESSION_dd_twin_TOT_BUNDLE.md` LEG B) that **also repointed the export and import
competitiveness targets**. That is why exports and unemployment moved. **This step is the driver's
literal text: the equation, plus the reporting object it exists to correct.** The export/import
repoint is scoped in §5 below and is **NOT** done here — it is trade work and STAGE 6 owns it.

## §1 READING — asserted mechanically. ⛔ A FALSE SCAN VOIDS THE RUN.

| # | claim | status |
|---|---|---|
| R1 | `au_pac.mod:2381` is `s_bar = - theta_rer_com * pcom_bar` | `[stated]` verified |
| R2 | `theta_rer_com = 0.214`, `model_object.json` | `[stated]` verified |
| R3 | production's `s_bar` readers are **exactly** `e_level` (`:2623`) and `de_level` (`:2632`) | `[stated]` verified |
| R4 | production's `s_gap` (`:2876`) does **NOT** read `s_bar` — it is a stationary AR to zero | `[stated]` verified |
| R5 | `e_level` sums `100*(s_gap - s_gap(-1)) + (s_bar - s_bar(-1))` ⇒ ⭑ **`s_bar` is PERCENT-class** | `[stated]` verified |
| R6 | twin `AU_PCOM_L = log(pcom)` (`build_dbase.m:153`), `AU_PCOM_BAR = AU_PCOM_L` (`:868`) ⇒ ⭑ **twin `AU_PCOM_BAR` is FRACTION-class** ⇒ **a visible `100*` bridge is REQUIRED** | `[stated]` verified |
| R6b | `financial.mod:209` already documents the same direction for `au_s_tot` (*"x100 x100 … the twin's commodity gap is FRACTION where production's `pcom_gap` is PERCENT"*) — an **independent** confirmation of R6 | `[stated]` verified |
| R7 | the twin's leg map is `real_exchange_rate_pct -> AU_S_GAP` **alone** (`parity/shock_legs.m:30`) | `[stated]` verified |
| R8 | ⭐ the **CERTIFICATE's** `real_exchange_rate_pct` is `100*Y(s_gap) + Y(s_bar)` — `research/comparators/standard_shocks_2026-08-19/make_shock_csvs.m:128`, **read at the generator, not carried from a comment** | `[stated]` verified |

⇒ ⭑⭑⭑ **R7 ∧ R8 IS THE DEFECT THIS STEP EXISTS TO FIX: THE TWIN HAS BEEN SCORING A DIFFERENT
OBJECT THAN THE CERTIFICATE ON THAT LEG.** Not a coefficient gap — a **missing term in the reported
composite**. `theta_rer_com` was CANDIDATE-dated 2026-08-08, so the twin's leg map has been one term
short of the certificate for the whole equivalence programme.

## §2 WHAT IS BUILT

**ARM 1 — the port.** `financial.mod`, a residual-free identity (production carries no shock on it;
the `AU_S_GAP_LAG` / `piQ_phil_rep` precedent):
```
AU_S_BAR = - au_theta_rer_com * 100 * AU_PCOM_BAR;
```
`au_theta_rer_com` READ from `model_object.json`, asserted to 1e-12, never typed. History generated
by the law (§6 trap 2) and built **above** every `dyn_ols` call (§4 rule 11).
⭑ **Check D clean**: `au_theta_rer_com` neither contains nor is contained in any of the 529
compiled twin parameter names (G18 — **checked in both directions before the name was chosen**).

**ARM 2 — the reporting object.** `parity/shock_legs.m:30` becomes `AU_S_GAP + AU_S_BAR`, so the
twin reports the certificate's own composite (R8). ⛔ **This changes NO model equation.**

⚠ **DISCLOSED LEVEL WEDGE, stated rather than hidden.** Production's `pcom_bar` is a de-drifted
trend with **SS = 0** (`au_pac.mod:3566`); the twin's `AU_PCOM_BAR` history is the **raw log**
commodity index. So `AU_S_BAR`'s **LEVEL** is offset by a constant while its **RESPONSE is exact**,
because the map is linear and every consumer in this step reads a **deviation** (`dlv`). ⛔ **That
invariance does NOT extend to §5's export/import repoint**, where the level would enter a target and
be absorbed by an OLS constant — which is a second reason §5 is not done here.

## §3 PREDICTIONS — pre-registered, gated

| # | prediction |
|---|---|
| **P1** | `AU_S_BAR` lands residual-free: WALL 1 identity residual **< 1e-10**; `endo` 209 → **210**; `exo` **76 unchanged**; `param` 529 → **530**. ⚠ `aux` is **NOT** predicted unchanged (§6 trap 12). |
| **P2** | ⭐ **ARM 1 IS INERT: with the leg map UNCHANGED, `diff_legs.py` reports 0 VERDICT changes and 0 SIGN FLIPS.** This is the M5 STEP D pattern and it is what makes P3 attributable to the repoint and to nothing else. ⚠ **Stated in the instrument's own vocabulary on purpose**: `diff_legs` adjudicates VERDICTS, and adding an endogenous leaf changes the solved system's size, so any sub-verdict numerical movement is **disclosed with its magnitude against the per-leg solver floor** (§1.-172) rather than asserted away. |
| **P3** | ⭐ **ARM 2 moves ONLY `real_exchange_rate_pct` legs — at most 10 of 136. NO other leg's number changes at all**, because Arm 2 edits no equation. |
| **P4** | on `eps_tot_perm` the RER long-run ratio moves from **−3.086** toward **1**; twin RER long-run approaches cert **−2.133**. ⚠ Direction gated, magnitude **disclosed not gated** — three stages have landed since §1.-169 measured it. |
| **P5** | Check B **UNMOVED** (98.4 / 98.3, sign 32-32) — a LIVE-layer addition touching no companion. |
| **P6** | COVERAGE 64 → **65**/377; UNADJUDICATED 260 → **259**. |

## §4 KILL CLAUSES

- **K1** a gate wall (driver §4 / stop-list 1): `pilot_gate` loses a wall; WALL 1 > 1e-6; SANE
  magnitude (`|yhat_au|<2%`, `|s_gap|<5%`); nominal bounds; the FX sign/phase legs; BK/PF fails.
- **K2** ⭐ **P2 FAILS** — a leg moves while the leg map is still `AU_S_GAP` alone. Then `AU_S_BAR`
  reaches the model by a path this rule did not scope, and the step **stops until it is named**.
- ⛔ **NOT KILLS, and this is G6/G17 in force:** a worse `TOTALGAP`; the RER leg's own verdict
  getting worse; any leg moving in Arm 2 that P3 predicted. **A worse leg is disclosed, never
  reverted.** ⛔ **G7: nothing is re-pinned, in either direction.**

## §5 ⛔ EXPLICITLY OUT OF SCOPE, WITH ITS EVIDENCE ON FILE SO THE NEXT READER DOES NOT RE-DERIVE IT

Production has **two** distinct `s_gap`-class FX legs in trade and **they are not the same object**:

| production | twin | is it `s_bar`-bearing? |
|---|---|---|
| `dln_x` (`:2967`) `b3_x * s_gap` | `exports.mod:172` `au_x_fx*AU_S_GAP/100` | ⛔ **NO** — production reads its own **stationary `s_gap`**. The twin leg is already a faithful 1:1 port. **Adding `AU_S_BAR` here would be a defect.** |
| `ln_x_eq` (`:2960`) `gamma_x*((pcm_aud_level - pQ_level_nm_cyc)/100)` | `exports.mod:182` `gamma_x_w*AU_S_GAP` | ⭐ **YES** — a competitiveness **LEVEL** that error-corrects to `s_bar`; the twin's proxy is stationary and so has **no permanent component at all** |
| `ln_m_eq` `gamma_m_pne*((p_M_ne_level - pQ_level_nm)/100)` | `imports.mod:190` `gamma_m_w*AU_S_GAP` | ⭐ **LIKELY** — ⚠ **NOT VERIFIED HERE**; whether the import price level error-corrects to `s_bar` needs `p_M_ne_level`'s own chain read, and that chain is **spine-blocked** (§1.-193) |

⇒ **STAGE 6 owns rows 2 and 3.** They are trade equations, they carry the level wedge of §2, and row 3
cannot even be adjudicated until the spine question is settled. ⭑ **Recording the distinction is the
product of this scoping**: a session that added `AU_S_BAR` to all three legs would have corrupted the
first one, and nothing in the guard set would have caught it.

## §6 CONTROLS — and one that must be SHOWN TO FAIL

- **C1 (inertness is real, not assumed)** — the §1.-193 grep control: `AU_S_BAR` occurs in the
  compiled joint model exactly **3** times (declaration, tag, own equation) against a **read**
  control that occurs many more. ⛔ **If the grep returns "leaf" for BOTH, the control is void** and
  P2's evidence is withdrawn.
- **C2 (the leg map is load-bearing) — MUST FAIL** — pass 1 and pass 2 differ **only** in
  `shock_legs.m`. If pass 2's RER legs come back **IDENTICAL** to pass 1's, the reporting change did
  nothing and Arm 2 is withdrawn. ⭑ **The prediction is that C2 FAILS, i.e. the legs DO move** —
  it is the control that separates "the instrument ran" from "the instrument ran and found nothing"
  (§4 rule 3).
- **C3 (freshness)** — ⛔ every before/after diff checks the after-image's **mtime is newer** than
  the snapshot before the diff is believed (§4 rule 2; it fired again at §1.-194).
