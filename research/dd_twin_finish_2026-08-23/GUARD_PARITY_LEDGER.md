# GUARD PARITY LEDGER — dd-twin driver STAGE 2 (DONE(4))

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**Rule** `DECISION_RULE_P33.md` (pre-registered, not edited). **DONE(4) asks**: every guard
protecting production either **(a)** has a twin analogue running, **(b)** is re-pointed at the
twin, or **(c)** has a recorded retirement verdict naming what stops existing.

⚠⚠ **A FOURTH VERDICT IS USED WHERE NONE OF THE THREE IS HONEST**: **(d) OPEN** — the question
survives the migration, no analogue exists, and one is **not built here**. Forcing such a guard
into "retirement" would be a false claim about what stops existing; calling it an "analogue" would
be a lie. **Every (d) is sized.** Because (d) entries remain, **STAGE 2 REPORTS PARTIAL** and this
file names exactly what is outstanding.

**Inventory derived from three mechanical sources**, never from CLAUDE.md alone: `.githooks/pre-commit`
(the checks that actually block — `core.hooksPath` is `.githooks`, so `.git/hooks/` is inert,
verified), `ls dynare/aux/check_*.py` + `ls dynare/gates/*.m` + `check_tier3_sync.sh`'s LEG headers,
and CLAUDE.md as **cross-check only**.

---

## §1 ⚠ WHERE THE THREE SOURCES DISAGREE — reported, not reconciled silently

| finding | detail |
|---|---|
| ⛔ **Check J (`check_zero_loaded.py`) is in NO hook.** | CLAUDE.md lists it as battery item 10 **and** in the cheap-check list, and describes it as a ratchet built 2026-08-10 after three zero-loaded-channel incidents. It appears **nowhere** in `.githooks/pre-commit`. **It is a guard nothing runs automatically** — it fires only when a human remembers to type it. |
| ⛔ **`find_dead_names.py` is in no hook either**, consistent with CLAUDE.md ("hand-verify every survivor"), so it is advisory by design — but the distinction is nowhere written down beside Check J's. |
| ⚠ **Check H exists in the hook and is absent from CLAUDE.md's lists.** | `check_weight_closure.py`, the demand-weight closure guard (`research/weight_closure_2026-08-02/SPEC_A_closure.md`). CLAUDE.md's guard prose never mentions it. |
| ⚠ **Two different guards are both called "Check K".** | The hook's **Check K** is the PV-discount-factor duplication guard; `dynare/aux/check_length_alignment.py`'s own docstring opens *"Check K: no estimator may align two differently-dated artefacts by LENGTH"*. Same letter, unrelated questions. |
| ⚠ **Tier-3 sync has FIVE legs, not four.** | CLAUDE.md: *"four legs (h_pac regen, kappa_c_gn, PV-literal hashes, kappa_w lambda drift)"*. `check_tier3_sync.sh` carries **LEG A–E**; **LEG E is a provenance guard** (estimate claims → checked-in artefact). |

⭑ **None of these is a twin problem — they are PRODUCTION guard-inventory drift, found by
building the twin's ledger.** They are recorded here and belong to production's own register, not
to the port.

## §2 THE LEDGER

### 2.1 Guards that BLOCK production commits (`.githooks/pre-commit`)

| letter | production guard | protects | verdict |
|---|---|---|---|
| **A** | belief param sync `au_pac.mod` ↔ `aux_consumption.mod` | the belief satellite's parameters matching the model's | **(c) RETIRES.** The twin has no `aux_*.mod` satellite pair: `pac.update.expectation` runs at **build time** inside each block, so there is no second file to drift from. **What stops existing: the satellite/model parameter pair.** Checkable: `ls dd_twin/**/aux_*.mod` is empty. |
| **B/C** | `kappa_c_gn` vs its regen record, and its mint-inputs | a stale growth-neutrality correction | **(c) RETIRES.** The twin mints `pac_*_pac_growth_neutrality_correction` at build time from the companion; there is no `kappa_c_gn_regen.txt` to go stale. **What stops existing: the regen record.** ⚠ The *question* — "is the GN correction consistent with its inputs?" — survives and is **covered**, by battery item 4's companion-independence test (LEG 5 of each Step-5 mint, six blocks with controls). |
| **D** | PV-literal SHA-256 hashes | a hand-edited frozen VAR-PV literal | **(c) RETIRES** — driver §4 STAGE 2 already settles this ("the frozen-literal drift class"). **What stops existing: the paste.** The twin has no `pv_*` literal block. |
| **E** | `check_structural_claims.py` — "X feeds nothing live" comments the reference graph falsifies | falsifiable comment-claims in the `.mod` | **(a) ANALOGUE RUNNING — CHECK T.** ⚠⚠ **DRAFTED AS `(d) OPEN` ON §1.-97's WORDING AND THAT WAS STALE — K4 FIRED.** §1.-97 recorded *"no twin analogue of Check E"*, but **Check T was built at §1.-98, one pass later**, and its own first line reads *"the dd-twin's analogue of production's Check E"*. ⭑ It tests the **mirror-image** claim class, and that is the right design rather than a shortfall: production's exact phrase set (*"feeds nothing live"*, *"reporting-only"*) occurs **0 times** in the twin's `.mod` files (measured), while the twin's characteristic claim is *"X has no driver / is driven by its own residual alone"* — which is what Check T resolves against the compiled joint model. ⚠ Its stated limit stands: blind to a claim naming no `AU_*` variable (§1.-119). |
| **F** | `check_paper_pins.py` — RDP figure vs `CURRENT_IRF_PINS.txt` | published figures decoupling from pins | **(b) RE-POINT, deferred to STAGE 7.** Consumer of the **RDP**, which still describes production; re-pointing now turns it red for a reason that is not a defect (driver §4 STAGE 3's own doctrine). |
| **G** | `check_prose_staleness.py` — added prose quoting superseded parameter values | stale parameter claims in new text | **(b) RE-POINTABLE, and partially covered now.** Check **T** (`check_twin_claims.py`) already asks the twin's version of this question. ⚠ Its stated limit — it is blind to a claim naming no `AU_*` variable (§1.-119) — is real and unclosed. |
| **H** | `check_weight_closure.py` — demand-weight closure | share weights summing by construction | **(a) ANALOGUE RUNNING.** `pilot_gate` WALL 5 (frozen-literal bijection, 24/24) and the twin's identity walls (`cutover_package`, `tot_parking` T5a/T5b) cover the closure question. ⚠ Not a line-for-line port — recorded as **coverage, not equivalence**. |
| **I** | `check_paper_dims.py` — RDP dimension claims | published dimensions vs the model object | **(b) RE-POINT, deferred to STAGE 7** — same RDP-consumer reason as F. Costed READY at §1.-123. |
| **K** | PV discount factors duplicated in `au_pac.mod` vs `build_pv_var.m` | a silent backward/forward branch asymmetry | **(c) RETIRES** with D — no duplicated PV machinery in the twin. **What stops existing: the duplicate.** |
| **L** | `check_generator_constants.py` — hardcoded model constants in scripts | a generator drifting from the compiled model | **(a) ANALOGUE RUNNING — Check V** (`check_provenance.py`), which tags every live parameter ESTIMATED/IMPOSED/PORTED/MINTED and surfaces value mismatches, with two negative controls. |
| **M** | `check_target_convention.py` — ECM-target naming | `_hat` bijective with the six PAC blocks | **(b) RE-POINT, and the pin must be RE-ADJUDICATED** (driver §4 STAGE 3). Reads `au_pac.mod` directly; the `_hat`↔six-PAC-block question survives because the twin has the six blocks. **STAGE 3.** |
| **N** | `check_satellite_fidelity.py` | satellite ↔ live-model fidelity | **(c) RETIRES at cutover** — already settled by driver §4 STAGE 2. **What stops existing: the satellite.** `pac.update.expectation` runs at build time, so the question collapses to "is the companion declared in the model", which the twin's `var_model` declaration answers by construction. |
| **P** | `check_paper_irf.py` — RDP IRF numbers vs the pin file | published IRF numbers going a vintage stale | **(a) ANALOGUE RUNNING — Check U** (`check_twin_irf.py`, 4 sections, built at §1.-119 for exactly this). |

### 2.2 The standing battery (register §3)

| item | production guard | verdict |
|---|---|---|
| 1 | three stability gates: `check_bk_var` (R0), `check_bk` (HYBRID), `-DREGIME=1 check_bk` (MCE) | **(c) PARTIAL RETIREMENT, with the reason already ruled.** The twin has **one** backward regime analogue plus PF. **What stops existing: the R1/R2 BK uniqueness certificate** — §1.-68's *accepted trade*, to be documented at STAGE 6 item 3. ⚠ The **`fx_ok` leg survives and is ported** (`monetary_irf` WALL P15). The **SANE/nominal/reversion legs survive** in `pf_gates_twin` and the parity walls. |
| 2 | `check_tier3_sync.sh` LEG A–E | **LEG A (h_pac splice) (c) RETIRES** — driver-settled; the splice stops existing. **LEG B/C (kappa_c_gn, PV literals) (c) RETIRE** with B/C/D above. **LEG D (kappa_w lambda drift)** ✅ **CLOSED at §1.-131 → (c) RETIRES.** `grep -c kappa_w consumption_joint.mod` = **0**; the twin's wage host loads `AU_U_GAP` **directly** at an ESTIMATED `au_w_slack` = −0.00222, so **the PV-aggregate normalisation constant — and the calibration basis that could drift — stops existing**. *Falsifier: any `kappa_*` appearing in the joint model, or a parameter tagged IMPOSED on a companion-moment justification.* **LEG E (provenance) (a) ANALOGUE — Check V.** |
| 3 | C21 fragility register | ✅ **CLOSED at §1.-131 → (a) ANALOGUE RUNNING**: `dd_twin/probes/fragility_probe.m`, 67 draws, **two arms** (coherent / h-held, never averaged). *[originally:]* **(d) OPEN-4.** ⛔ The question survives entirely: how fragile is the solution to parameter perturbation? **No twin analogue exists.** **Size: ~1–2 days** (a perturbation sweep over the twin's estimated speeds, re-running `pf_gates_twin` per draw). |
| 4 | `check_gn_residuals` — growth-neutrality identity | **(a) ANALOGUE RUNNING.** ⚠⚠ **THIS ROW WAS DRAFTED AS `(d) OPEN` AND THAT WAS WRONG — K4 FIRED ON MY OWN CLAIMED GAP.** `cutover_package_report.txt:141-151` addresses it explicitly, and its reasoning is better than the test I was about to specify: the GN scalar is a function of {ec speed, ar lag, discount} **alone** (§1.-71), so re-deriving that closed form in a gate *"would only compare a hand-transcription of `hVectors.m` against `hVectors.m`'s own output — a check that fails when the TRANSCRIPTION is wrong and passes when the model is."* ⭑ The falsifiable version is **COMPANION-INDEPENDENCE**, and it runs where the companion can actually be perturbed: **LEG 5 of each Step-5 mint** (`blocks/design2_mint.m`) moves a companion parameter and requires the h-vector to **MOVE** while the GN scalar stays **BIT-IDENTICAL** — **six blocks, each with its own control** (`blocks/step5_belief_layer_report.txt`). |
| 5 | `repin_irf` + `derive_nominal_pins` / `derive_supply_pins` | **(a) ANALOGUE RUNNING** — the parity exercises regenerate every twin IRF number end to end and **Check U** pins them, with `twin_irf_pin.txt` as the pin file. |
| 6 | `irf_uncertainty_bands` (C18 fan) | ✅ **CLOSED at §1.-131 → (a) ANALOGUE RUNNING**, from the same sweep. *[originally:]* **(d) OPEN-5.** No twin analogue. **Size: ~1 day**, and it depends on OPEN-4's perturbation machinery. |
| 7 | `check_appendix_tables.py` | **(b) RE-POINT, deferred to STAGE 7** (RDP consumer; READY per §1.-123). |
| 8 | `check_appendix_b.py` | **(b) RE-POINT, deferred to STAGE 7** (same). |
| 9 | `check_paper_dims.py` (Check I) | as I above — **STAGE 7**. |
| 10 | `check_zero_loaded.py` (Check J) | **(a) ANALOGUE RUNNING, ⭑ AND NOW EXTENDED PAST PRODUCTION'S OWN BLIND SPOT.** `pilot_gate` **WALL 6** is the twin's Check J (contribution units \|h\|×std, with an inline negative control). **NEW: `check_twin_structure.py` (CHECK X) S1** closes the case CLAUDE.md records Check J as *unable* to see — *"the coefficient is fine but the state never moves"* — and it found a live one, `AU_PIW_GAP`. |

### 2.3 Other production guards

| guard | verdict |
|---|---|
| `dynare/gates/check_identities.m` | **(a) ANALOGUE RUNNING** — `pilot_gate` WALL 11 + `cutover_package` identity walls (5.24e-16). |
| `dynare/gates/assert_ss_resid.m`, `levels_ss.m` | **(c) RETIRES.** ⭑ **The twin has no steady state to assert** — §1.-80 measured that PF solves it *without* one. **What stops existing: the steady-state object.** |
| `dynare/gates/check_pac_restrictions.m`, `verify_pac_chi_pv.m` | **(a) ANALOGUE RUNNING** — `pilot_gate` WALL 5 (24/24 frozen-literal bijection at 4.7e-17) + WALL 6. |
| `dynare/gates/check_trend_consistency.m` | **(a) ANALOGUE RUNNING** — `probes/bgp_probe.m` + `twin_baseline`'s derived-drift extrapolation (§1.-84's common-trend result). |
| `dynare/gates/check_moments.m`, `check_nl.m`, `check_nl_fwd.m` | **(c) RETIRE.** Moment-matching was **ruled out** for this project (`feedback_no_std_matching`); the non-linearity gates target the stochastic solution the twin does not use. **What stops existing: the stochastic-solution object.** |
| `find_dead_names.py` | **(a) ANALOGUE RUNNING — CHECK X S2**, and it asks the **stronger** question (Dynare's "does an equation read it?", not the tool's "is it mentioned?"). Measured **0 of 927** declared names across 19 hand-written blocks, seeded as a tight ratchet; NC4 proves the path can fail. |
| `check_length_alignment.py` (**a second "Check K"** — see §1) | ✅ **CLOSED at §1.-131 → (a) ANALOGUE RUNNING: CHECK Y** (`dd_twin/aux/check_twin_alignment.py`), three sections, **four controls incl. two RETROSPECTIVE** ones that fire on production's *actual* `estimate_cpi_phillips.m` shape. **PASS** — clean. *[originally:]* **(d) OPEN-2.** ⚠⚠ **DRAFTED AS `(c) RETIRES` ON A WRONG READING OF WHAT IT GUARDS.** It is not a data-panel guard: it forbids an estimator **aligning two differently-dated artefacts BY LENGTH**, after `estimate_cpi_phillips.m` combined a 132-obs and a 140-obs artefact ending five quarters apart, behind an `assert` that *tested a length the trim had already imposed*. **The twin estimates every block on `dd_twin/data/build_dbase.m`'s dbase over per-block ranges, so the question fully survives.** **Size: ~0.5 day.** |

## §3 ✅ ALL FOUR (d) OPEN ITEMS ARE CLOSED AT §1.-131 — **DONE(4) IS NOW MET**

Three were **built** (CHECK Y; the fragility register; the C18 fan from its sweep) and one was
**retired on measurement** (Leg D). **12a → 15a, 9c → 10c, 4d → 0d.** ⛔ **No item was re-labelled
to reach DONE**: the one (d)→(c) move names what stops existing (*the PV-aggregate normalisation
constant*) and carries a falsifier.

⚠ **The Stage-2 shortfall wording in the HANDOVER and §1.-130 is now SUPERSEDED** — it said the
guard set was thinner by four sized items, which was true when written and is not now. The
superseding entry is §1.-131.

---

## §3-HISTORICAL — the four (d) OPEN items, as they stood at §1.-126

⚠⚠ **THIS TABLE STARTED AT FIVE AND TWO OF THEM WERE NOT GAPS AT ALL.** `check_gn_residuals` and
Check **E** were both drafted `(d) OPEN` and both are **already covered**, by `cutover_package`'s
companion-independence argument and by Check **T** respectively — and in **both** cases the existing
coverage is **better reasoned than the test I was about to specify** (see those rows). A third,
`check_length_alignment`, moved the *other* way: drafted `(c) RETIRES` on a wrong reading of what it
guards, corrected to `(d) OPEN`. ⭑ **Three of ~30 rows wrong on the first pass, all three caught by
reading the artefact instead of trusting the summary** — the K4 discipline, and the register's own
rule that a "finding" already disclosed is a re-statement.

| id | question that survives | size |
|---|---|---|
| **OPEN-2** | a twin **`check_length_alignment`**: no estimator may align two differently-dated artefacts by length. The twin estimates on a dbase over per-block ranges, so the defect class is live. | ~0.5 day |
| **OPEN-3** | a twin **Tier-3 LEG D**: the `kappa_w` lambda-drift class. | ~0.5 day |
| **OPEN-4** | a twin **C21 fragility register**: parameter-perturbation robustness. | ~1–2 days |
| **OPEN-5** | a twin **`irf_uncertainty_bands`** (the C18 fan); depends on OPEN-4. | ~1 day |

⚠ **None of the four is a blocker for cutover under DONE(4) as written**, because DONE(4) asks for
*a verdict*, and (d) with a size **is** a verdict — but it is an honest one that says the guard set
is **thinner than production's**, and STAGE 6's handover entry must say so in those words rather
than implying parity.

## §4 WHAT STAGE 2 BUILT

**`dd_twin/aux/check_twin_structure.py` — CHECK X**, three sections, MATLAB-free, all ratcheted,
pin `dd_twin/aux/twin_structure_pin.txt`:

* **X-S1** autonomous composite-target components — **closes the blind spot CLAUDE.md names for
  Check J in its own words**. Reports the live, unfixed `AU_PIW_GAP` (seeded **OPEN**, not
  EXPECTED, because it is an unpaid debt).
* **X-S2** declared-but-unread names, Dynare's question, over the **hand-written blocks**.
* **X-S3** perceived-state completion — the generalisation of §1.-125's finding.

**Four negative controls, all firing**: NC1 synthetic autonomous component detected; **NC2
RETROSPECTIVE — the live, unfixed `AU_PIW_GAP` defect is reported on the current tree, with no
defect written for the guard**; NC3 S3 detects it independently of S1; NC4 a synthetic
declared-but-unread parameter injected into a real block is reported.

⚠⚠ **X-S2's FIRST DRAFT WAS VACUOUS AND WAS CAUGHT BY THIS PASS'S OWN K1.** It asked the
declared-but-unread question of `model/consumption_joint.mod` and got **0 of 367** — a pass that
**could not have failed**, because the joint model is *generated* by `aggregate()` and a generator
emits only what it references. Re-pointed at the 19 hand-written block files, where the defect can
actually live. ⚠ Its second draft then reported **10 dead names, all the token `in`**: the blocks
put `@#for … in …` loops **inside** their declaration blocks, so the preprocessor's own keywords
were being read as declared names.

**Token: `CHECK X: 2 OPEN/FAIL item(s) — S1:AU_PIW_GAP, S3:AU_PIW_GAP`** — by design. An OPEN item
is an unpaid debt the guard reports on **every** run until it is paid or re-adjudicated.
