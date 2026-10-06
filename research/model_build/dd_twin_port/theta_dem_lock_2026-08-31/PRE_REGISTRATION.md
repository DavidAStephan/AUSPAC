# PRE-REGISTRATION — lock `au_theta_dem` at zero, and rule out un-zeroing it as the §2A fix

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 1c75056c | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-31 -->

**Principal's instruction (2026-08-31):**
> *"there was some mention of theta_dem; my memory from the production version is that we got rid
> of this term and/or made it zero. it was a way to make sure that (under simulation) changes in
> value-added = change in expenditure gdp. but in the production version we avoided this problem
> by carefully aligning demand and supply components. make sure we dont have this term in the
> twin, its not necessary unless the model is written badly"*

Principal's ruling on the options put to them: **lock at zero + rule it out** (not physical excision).

---

## §1 WHAT IS ALREADY MEASURED — before any edit

| claim | evidence | class |
|---|---|---|
| production `theta_dem = 0` | `au_pac.mod:1367`, *"CANDIDATE 2026-08-08 (principal-instructed): 0.05 -> 0"* | [stated] |
| production `theta_dem_nmk = 0` | `au_pac.mod:1678` | [stated] |
| production's gap is driftless BY CONSTRUCTION | `au_pac.mod:1610` — `g_qnm` is a DERIVED adding-up residual, and the five sector weights sum to exactly 1.0000 (0.118 + 0.583 + 0.1849 + 0.0928 + 0.0213) | [stated] |
| twin carries `au_theta_dem = 0` | `blocks/supply.mod:305`; the 3 joint `.mod`; live cherrypick `simulation/estimation/supply/parameter-values.inc:91` | [stated] |
| the term's measured contribution to twin history | **exactly 0.000000** over 130 quarters | [stated] |
| `au_theta_dem_nmk` does not exist in the twin | the non-market leg is DROPPED, disclosed at `supply.mod:734-735` / `fiscal.m:623-644` | [stated] |
| **nothing guards the TWIN's own `au_theta_dem`** | `supply.m:108` asserts `pprod('theta_dem')` — *production's* parameter. No `pval`/`.mod` assertion exists. | [stated] |

**The drift of `AU_YHAT_NM_DEM` is NOT the `theta_dem` leg and NOT the potential side** (measured,
`scratchpad/decomp.py`, 130 growth observations):

| leg | pp over 130q |
|---|---|
| IMPORTS | **−17.28** |
| EXPORTS | +4.34 |
| BUS INV + mining capex | +4.95 |
| GOVT cons + inv | +2.46 |
| DWELLINGS | −1.31 |
| others | +0.06 |
| `−theta_dem*yhat(−1)` | **0.000** |
| demand re-add vs potential | −0.37 |
| **= drift** | **−7.85** (OLS trend −11.13) |

⭑ Potential grows **0.7549 %/q** against `au_g_qnm = 0.75` — nearly aligned. The drift is the
DEMAND components not growing at their assumed `g_j = 0.75 %/q`, imports dominating. Production
never sees this because it runs the equation only in DEVIATION space, where `dln_m = g_m` holds by
assumption of the steady state; the twin runs it on real ABS data, where the assumption is
testable and FAILS.

⚠ **The history drift and the §1 simulation drift are DIFFERENT SYMPTOMS.** In a deviation
experiment every `g_j` and `g_qnm` constant cancels exactly between shocked and control paths, so
the history's mis-set `g_j` **cannot** explain W3d6's growing `AU_YHAT_NM_DEM` deviation
(1.156e-03 → 1.477e-03, ratio 1.277). They share a ROOT — demand aggregate and supply potential
are two independently-built objects with nothing forcing them to agree — but they are not the same
defect and a fix for one is not automatically a fix for the other. **Do not report them as one.**

---

## §2 THE RULING TO RECORD

**`au_theta_dem` MAY NOT BE UN-ZEROED TO SOLVE §2A.** `theta_dem` is a demand→potential
error-correction: it forces `yhat_nm_dem` stationary by *pulling realised demand back onto
potential*, which is a patch for demand and supply components that do not add up. Production
rejected exactly that patch on 2026-08-08 and instead made the adding-up hold by construction
(`g_qnm` derived, weights summing to 1). The twin must be fixed the same way — by ALIGNMENT — and
a non-zero `au_theta_dem` would mask the defect rather than remove it, while adding a feedback
production does not have.

Scope of the ruling: it forbids un-zeroing as a REMEDY. It does not forbid a diagnostic run that
sets it non-zero to measure something, provided the value is reverted and never committed.

---

## §3 WHAT I WILL BUILD

`dd_twin/aux/check_zero_lock.py` — **CHECK A**, Check J's doctrine on the twin side, scoped to
a LOCK LIST of parameters whose value is a RULING rather than an estimate. Three sections:

- **S1 LIVE VALUE.** The twin's live value, read from `simulation/estimation/<block>/parameter-values.inc`
  (the authoritative "what is live" per Check V — never a block `.mod` placeholder, never prose),
  equals the locked value.
- **S2 NO DIVERGENCE.** Every `.mod` that ASSIGNS the name assigns the same locked value, so
  `supply.mod` and the three joint files cannot drift apart.
- **S3 PRODUCTION STILL AGREES.** Production's counterpart still holds its value, read from
  `dynare/aux/model_object.json`. This generalises `supply.m`'s existing `pprod` asserts and is
  MATLAB-free, so if production ever un-zeroes `theta_dem` the twin is TOLD instead of silently
  carrying a stale port.

Seed lock list (the set `supply.m` already asserts on production's side but not the twin's):
`au_theta_dem`/`theta_dem` 0 · `au_kappa_mqc`/`kappa_mqc` 0 · `au_b_xres`/`b_xres` 0 ·
`au_chi_wdrcap`/`chi_wdrcap` 1 · production-only `theta_dem_nmk` 0 · production-only `psi_dw` 0.

---

## §4 PREDICTIONS — falsifiable, written BEFORE the run

- **P1** All lock entries PASS on the current tree; final token GREEN.
- **P2** S2 finds `au_theta_dem` ASSIGNED in exactly **4** `.mod` files
  (`blocks/supply.mod`, `model/consumption_joint.mod`, `model/consumption_joint_mce.mod`,
  `model/consumption_joint_pf.mod`) — comment-only mentions at `supply.mod:734,789-791` must NOT
  be counted.
- **P3** S3 passes for all six production counterparts.
- **P4 NEGATIVE CONTROL, COUNT WRITTEN FIRST:** patching a scratch copy of `blocks/supply.mod` so
  it reads `au_theta_dem = 0.05` makes S2 report **exactly 1** violating file and the final token
  RED. If it reports 0, 2 or more, the detector is wrong and I fix the detector, never the pin.

## §5 KILL CLAUSES
- **K1** If the guard cannot read a block's `parameter-values.inc`, it must FAIL LOUDLY, never
  skip. A lock that silently skips is worse than no lock. If I cannot make it fail loudly I
  WITHDRAW the guard rather than ship a silent one.
- **K2** If P2's count is not 4, I have a comment/`contains` defect (trap 22 / memory's trap 42) —
  fix the regex, re-run, and record the miss.
- **K3** If the negative control does not fire, the guard does not ship.

## §6 TRAPS IN SCOPE
- **Trap 22 / trap 42 — LIVE HERE.** `supply.mod:734-735` and `:789-791` mention `au_theta_dem` and
  `au_theta_dem_nmk` **in comments**. The scanner MUST strip `//` comments and MUST use a
  word-boundary assignment regex, never `contains`. `\bau_theta_dem\s*=` correctly does not match
  `au_theta_dem_nmk = ` (the `_` is not a word boundary) — that is Check D's shadowing class and it
  is handled by construction, not by luck.
- **Trap 18** — judge by the final token AND check the report mtime against the run.
- ⛔ `dynare/` is READ-ONLY: S3 READS `model_object.json` and never writes production.

---

# RESULT — 2026-08-31, scored against §4 as written

| | prediction | outcome |
|---|---|---|
| **P1** | all lock entries PASS, token GREEN | ✅ **HELD** — 6 entries, `CHECK A: GREEN` |
| **P2** | `au_theta_dem` assigned in exactly **4** `.mod` files, comment mentions NOT counted | ✅ **HELD** — 4 of 4 (`blocks/supply.mod`, `model/consumption_joint{,_mce,_pf}.mod`) |
| **P3** | all six production counterparts pass S3 | ✅ **HELD** — `theta_dem` 0, `theta_dem_nmk` 0, `kappa_mqc` 0, `b_xres` 0, `chi_wdrcap` 1, `psi_dw` 0 |
| **P4** | negative control ⇒ **exactly 1** violating file, token RED | ✅ **HELD AT THE PRE-REGISTERED COUNT** — `1 of 4 .mod files diverge`, `CHECK A: RED`, and it named the file |

⭐ **P4 was sharper than pre-registered, and the extra fact is the useful one: S1 stayed GREEN
throughout the negative control.** Patching `blocks/supply.mod` does not touch
`parameter-values.inc`, so the live-value section could not see the divergence — **S2 is not
redundant with S1, it is the section that catches a block/joint drift**. That is the case the twin
had no guard for at all.

Two further controls, both fire:
- **C1 comment-blindness** — `supply.mod` holds **10** prose mentions of `au_theta_dem` against
  **1** code assignment. A `contains`-based detector would have counted 10. Trap 22 / trap 42, met
  in this guard's own input exactly as §6 predicted.
- **C2 shadowing** — the word-boundary regex returns `[0.0]` against a probe holding both
  `au_theta_dem_nmk = 0.05` and `au_theta_dem = 0`. Check D's class, handled by construction.

## Own errors, recorded
1. **The rename assert fired on me and it was right.** Renaming `CHECK Z-LOCK` → `CHECK A` (the
   first name collided with `check_equivalence.py`, which is already Check Z), I asserted 5
   occurrences in the `.py` and there were **4**. The docs had already been rewritten by the time
   the `.py` aborted, leaving a brief inconsistent state — fixed in the next call. **The lesson is
   the one the guard itself encodes:** the count must be verified before the write, not asserted
   after it, and a multi-file rename must be one transaction or none.
2. **The first name was wrong.** `Z-LOCK` reads as a variant of Check Z and is not one. Letters
   free in BOTH namespaces (production uses E/G/I/J/M/N/P and K as doctrine; the twin uses
   B/C/D/F/H/L/R/S/T/U/V/W/X/Y/Z) are **A, K, O, Q**. Check A = ADJUDICATED.

## State after this step
- `dd_twin/aux/check_zero_lock.py` — **NEW**, Check A, GREEN, 6 locked entries, 3 controls fire.
- Added to the guard sweep in `research/model_build/dd_twin_port/DEEP_PUSH_dd_twin_M6_STAGE8.md` (an unrun guard is this
  project's dominant failure mode).
- Register ruling **§1.-220**.
- **Full sweep unchanged otherwise**: B/C/D/F/H/L/R/S/T/V/Y PASS · X 2 OPEN by design ·
  Z 39 (the disclosed regression, NOT re-pinned) · U/W FAIL. Nothing moved.
- ⛔ **No model file edited. No rebuild. No ratchet re-pinned.** `blocks/supply.mod` was patched
  for the negative control and restored — verified byte-identical against a backup, and
  `git status` clean apart from this step's own new files.

## ➡ WHAT THIS HANDS §2A
1. ⛔ **The `theta_dem` lever is now RULED OUT and MECHANICALLY LOCKED.** §2A must fix
   `AU_YHAT_NM_DEM` by ALIGNMENT, as production did.
2. ⭑ **The first concrete move is named and is NOT done here:** `au_g_qnm = 0.75` is a hardcoded
   literal at `blocks/supply.mod:294` where production DERIVES it as an adding-up residual
   (`au_pac.mod:1610`). Restoring the derivation restores the *guarantee*; today the value is
   right only by coincidence.
3. ⚠⚠ **But §2A must first say WHICH drift it is fixing** (§1(6) of the register entry): the
   history drift (−7.85 pp, demand components not growing at `g_j`, imports −17.28 pp dominating)
   and the simulation drift (W3d6, deviation ratio 1.277) are different symptoms of one root, and
   every `g_j`/`g_qnm` CONSTANT cancels in a deviation experiment. **A `g_qnm` fix cannot move the
   simulation symptom.** Deriving `g_qnm` is correctness, not the W3e repair.
4. ⭑ **The next diagnostic is cheap and missing:** `pf_gates_twin.m`'s W3d6 reports
   `AU_YHAT_NM_DEM` as a whole. Split its deviation into `AU_Q_NM_DEM_L` versus
   `au_w_qn_nm*AU_QN_NM_L` and the simulation defect localises to the demand accumulator or to
   potential in one run. ⚠ Trap 20: that must be an INLINE loop in the script, not a local function.
