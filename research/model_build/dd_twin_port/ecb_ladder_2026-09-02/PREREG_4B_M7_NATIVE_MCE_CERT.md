<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-06 -->
<!-- ladder row 4b-M7 (Phase 4b CERTIFICATE PROBE, tag M7A; no shipped file edited); analyst (Opus)
     spec STAGE_SPEC_4B_M7_NATIVE_MCE_CERT.md, filed VERBATIM by the orchestrator (V1, 2026-09-05).
     BEFORE triple: this stage moves 0 shipped files, 0 legs, 0 params — no snapshot_pre_4b_m7/ and
     no equivalence/biphasic BEFORE csvs are taken, matching the 4b-M4/M5 probe precedent (a probe
     that changes nothing shipped has nothing to snapshot). twin AT HEAD (b254e42): the coder's own
     `git status --short` at build time shows only OTHER coders' in-flight files (parity/*.m,
     probes/p4b3*, m4_*, hybrid_*, build_joint_mce.m, check_mce_form.py, .gitignore, research
     4A_B8/4A_B3/M4/4C_H1 artefacts) plus this stage's three new files. -->
<!-- CORRECTIONS applied per the orchestrator's V1 header note on the stage spec (2026-09-05):
     (1) §4 clause 3's R8-block status is corrected below from the spec's stale "IN FORCE ... row
         3.3 has not landed ... reverted at §1.-321" to the CURRENT state: the R8 block is EMPTY by
         register §1.-323 (executed at the joint stage L35B) and §1.-324 records it STANDS after
         that stage's REVERT (Phase 3 PARKED, not IN FORCE at row 3.3's un-landed state).
     (2) the two clause-3 sentences are pasted VERBATIM from PREREG_1_9_T20_TARGET_LAG.md:40-41
         below, not the stage spec's own paraphrase of them. -->
# PREREG — LADDER ROW 4b-M7: THE NATIVE-MCE CERTIFICATE PROBE (Phase 4b)
**Tag M7A · certificate, not migration · no ruling · no shipped file edited · analyst edits nothing**

Source: `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_4B_M7_NATIVE_MCE_CERT.md`, §0–§4, restated here
as the PREREG of record with the two V1 corrections folded in. §5 OUTCOME is filed after the probe
runs (this document is written before that run).

---

## §0 THE OBJECT

**What is being compared.** ONE twin PAC host's forward expectation term, computed two ways on the
same model, same parameters, same driving path:

| | production line | twin line |
|---|---|---|
| host equation | `dynare/au_pac.mod:2157` (`pac_expectation_pac_ih`, REGIME==1) | `dd_twin/model/consumption_joint_mce.mod:2546` |
| host | `dynare/au_pac.mod` dwelling PAC host | `consumption_joint_mce.mod:2095` `diff(log(AU_IH)) = au_ecm_pac_ih*(AU_IH_TARGET(-1)-log(AU_IH(-1))) + au_ih_pac_L1*diff(log(AU_IH(-1))) + … + PE_MCE_AU_IH + res_AU_IH;` |
| generator | hand-written in the `.mod` | `dd_twin/model/build_joint_mce.m:153-155` (parsed, generated) |
| native machinery | **ABSENT** — `grep pac_model\|var_model\|model_consistent_expectations dynare/au_pac.mod` → **0 matches** `[stated]` | `dd_twin/blocks/dwelling.mod:294-323` (`var_model` `esat_ih`, `pac_model(pac_ih)`, `pac_target_info` 2 components) |

**Legs, unit classes, bases.**
- `PE_MCE_AU_IH`, `AU_IH_TARGET`, `log(AU_IH)`: **FRACTION** (log deviation, `0.01 = 1pp`); `PE` is a per-quarter log difference. Base: the twin's dd/level space, launch-zero on `AU_IH_O`'s own launch re-centring; **no `/100` anywhere in this stage** — all three arms share one unit class.
- `au_ecm_pac_ih = 0.5397`, `au_ih_pac_L1 = 0.291` (`consumption_joint_mce.mod:1334,1342`), `beta_pac = 0.98` (literal written by `build_joint_mce.m:94`, read from `model_object.json`) — all dimensionless. The block's own `au_beta_discount_ih` **must be asserted equal to 0.98** before any α is extracted (§1 E3); it is a *different parameter name* on the two sides.
- Steady state: `PE_MCE_AU_IH` has **no zero steady state** — the twin's targets drift (`pf_termpe.m:14-19`), so `PE* = ec·g/(1−(1−ec)β)` with `g` = the host's OWN trend-half drift (`AU_IH_O`, `binfo.trend`, `pf_termpe.m:59-63`).
- **Data regressors: none added.** Nothing is estimated. `dwelling.m`'s OLS range (`rangeOLS`, ends 2025Q4, `dwelling.m:13-19`) is **not re-entered**: the probe must call `pac.initialize` + `pac.mce.parameters` and **never** `pac.estimate.nls` (which is RNG-seeded, `dwelling.m:4,395`).

**The two algebras, exactly.**

*Hand-rolled (shipped, CLOSED item).* `PE_t = (1−ec)·β·PE_{t+1} + ec·(y_t − y_{t−1})`, `y` = the composite `AU_IH_TARGET`; every `pe_*` and the GN term stripped (`build_joint_mce.m:143-155`).

*Native (Dynare 7.0, `write_pac_mce_expectations.m:69-204`).* `α = flip(a2alpha([ec; ar]))`, `m = 1 + max_lag = 2`, so `α₁ = ec − ar − 1 = −0.7513`, `α₂ = ar = 0.291`, `A(1) = ec` exactly. Per **component**:
- nonstationary (`dd`, `AU_IH_O`): `Z_t = −Σᵢ αᵢβⁱ Z_{t+i} + A(1)[Δy_t − Σ_k Σ_{j≥k} α_{j+1}β^{j+1} Δy_{t+k}]`, **plus** the GN term `cc·diff(AU_IH_O(-1))` added beside `Z` in the host (`cherrypick.m:229`), `cc = 1/γ − (Σar + d)`, `d = A(1)A(β)·ι′(I−G)⁻²ι` (`+pac/+mce/parameters.m:70-75,129-137`).
- stationary (`ll`, `AU_IH_HAT`): `Z_t = −Σᵢ αᵢβⁱ Z_{t+i} + A(1)A(β)·y_t` — **in LEVELS, undifferenced, no GN** (`write_pac_mce_expectations.m:132-144`).

**Where they must differ by construction** (four sources, not three):
- **S1 GN** — native keeps `cc`; the twin strips it. `cc = 1 − ar − d` `[inferred]` ≈ **−0.00685**.
- **S2 AR-in-α** — the hand form is native with `ar := 0`: at `α₂ = 0`, `α₁ = ec − 1` and the native recursion collapses **exactly** to `(1−ec)βZ_{t+1} + ec·Δy_t` `[inferred, from the code above — this is the certificate identity]`.
- **S3 m>1 truncation** — **empty by construction on this host**: `m = 2`, and the only extra lead's coefficient is `α₂β²`, switched off by the same operation as S2. S3 is measurable only on a ≥2-AR-lag host (`AU_N`, `employment.mod:289-293`). Stated before the run.
- **S4 component decomposition** — the twin runs one recursion on the whole composite target in DIFFERENCES; native writes one `Z` per component and takes the `ll` component in LEVELS at `A(1)A(β)`. **Not measurable in vivo**: the joint model's `AU_IH_TARGET` (`consumption_joint_mce.mod:2099`) is the LIVE Zimic-renamed target and carries no component decomposition `[stated]`. ⇒ the in-vivo wedge is a **LOWER BOUND**.

**Where they must agree.** Only at `ar = 0` (S2 arm), where the identity is exact. Steady gains, `[inferred]`: native `(d+cc)·g = (1−ar)·g = 0.709·g`; hand `ec·g/(1−(1−ec)β) = 0.98322·g`.

**What this stage does NOT change.** The m=1 recursion (CLAUDE.md closed list — this row may only certify or measure it, never propose replacing it); `dynare/au_pac.mod`; every shipped `.mod`; `check_equivalence` pins; `pf_termpe`'s walls and widths; `FIN_DEFAULT` (`build_joint_mce.m:62`, `fin-OFF` is the PF-of-record form, Check MF S1). **No battery is run** — probe shape, the §1.-310 precedent.

**Host choice: `AU_IH` / `pac_ih`.** Exactly one AR lag ⇒ `m = 2`, the minimal non-degenerate native case (`m = 1` is impossible: `a2alpha.m:56` indexes `a(2)`); 2 components, the twin's modal shape (4 of 6 hosts); its target moves under `eps_i` (§1.-310 `κ_IH = −0.283 %`); it is **not** `AU_PQ_NM` (§1.-310 left it UNSETTLED at Q400, ×30.8) and **not** consumption (5 components, `consumption.mod:388-418`, an outlier). **Fallback, named now:** if the preprocessor refuses `model_consistent_expectations` with `pac_target_info`, fall back to `AU_IB_M` / `pac_mining` (`mining.mod:228-229`, no components, `kind=dl`, top-level `growth`) and drop S4 — disclosing that its target is unmoved by `eps_i`, so only leg A survives.

---

## §1 THE CHANGE — the probe (new files only)

**No anchor line in any shipped file is replaced. Nothing shipped is edited.** New files, all under `dd_twin/probes/`:
`mce_native_xcheck_probe.m`, `run_mce_native_xcheck_probe.m`, generated `mce_xcheck_dwelling_native.mod`, `mce_xcheck_joint_native.mod`, report `mce_native_xcheck_report.txt`.

**E1 — scratch block model.** Copy `dd_twin/blocks/dwelling.mod` verbatim to `dd_twin/probes/mce_xcheck_dwelling_native.mod`; ONE textual edit, asserted to occur **once**:
- anchor (verbatim, `dwelling.mod:296`): `pac_model(auxiliary_model_name = esat_ih, discount = au_beta_discount_ih, model_name = pac_ih);`
- new: same line with `, model_consistent_expectations` before the `)`.

**E2 — compile & extract.** `dynare` the scratch; `pac.initialize('pac_ih')`; `pac.mce.parameters('pac_ih')` (**never** `pac.update.expectation` — it `error()`s under MCE, `+pac/+update/parameters.m:51`); read `α` from `M_.params(M_.pac.pac_ih.mce.alpha)` and `cc` from the components' `growth_neutrality_param_index`; capture the native expression text with `write_pac_mce_expectations` for the report. **Re-assert `twin_baseline`'s solver triple immediately after every `dynare()` call** (`dynare()` resets `dynatol.f` to 1e-5 — the row 2.7 / §1.-310 trap).

**E3 — parameter transport, asserted.** Before extraction set, from `consumption_joint_mce.mod`'s own literals (READ, never typed): `au_ecm_pac_ih`, `au_ih_pac_L1`, and `au_beta_discount_ih := beta_pac`. Assert all three; a mismatch on β aborts (α depends on `(ec, ar, β)` only, so transport to the joint arm is legitimate **only** under this assertion).

**E4 — LEG A (algebra, on a common driving path).** Take the twin's PF-of-record no-shock and `eps_i` paths from `pf_exhibit_setup`/`pf_solve_twin` (`res_AU_I_GAP` at Q1, size `S.shock` read from the pin file, `pf_exhibit_setup.m:67-73`). Extract `AU_IH_TARGET`, `AU_IH_O`, `AU_IH_HAT`, Q1..Q400. Solve five arms by backward substitution from the terminal date:
`ARM0` hand; `ARM1` native full; `ARM2` native, `cc:=0`; `ARM3` `ARM2` with `α := flip(a2alpha([ec;0]))`; `ARM4` `ARM3` collapsed onto the composite target as one `dd` component.
`S1 = ARM1−ARM2`, `S2 = ARM2−ARM3`, `S4 = ARM3−ARM4`, `S3 ≡ 0`, `WEDGE = ARM1−ARM0`.

**E5 — LEG B (in vivo, PF).** Write `dd_twin/probes/mce_xcheck_joint_native.mod` = a copy of `consumption_joint_mce.mod` with the single equation at `:2546` replaced by the native `Z` recursion + `cc·diff(AU_IH_O(-1))` (α, cc as **numeric literals from E2**, one derived coefficient per fixed term — no product of two parameters). Terminal pin for the native `Z` **derived, never typed**: `Z* = A(1)(1−α₂β²)g / (1+α₁β+α₂β²)`, `g` = the same `gOwn` `pf_termpe` reads off `AU_IH_O`. Solve with `pf_solve_twin` on the same shock, same `res_carry`/`res_window`/guess/`tolmode`; report `log AU_IH` native − hand at Q1..Q40 and max|·| to Q400.
**Refusal path, pre-registered:** if `pf_own_rate` refuses the native arm's terminal pin, or the native arm does not converge, **leg B REFUSES and is disclosed**; the row lands on leg A alone. That is *not* clause 1 (which covers the shipped PF-of-record path only) and *not* clause 4.

---

## §2 PREDICTIONS

1. **[identity]** `max_t |ARM4 − ARM0| ≤ FLOOR_A` over Q1..Q400 on BOTH the no-shock and shocked paths. `FLOOR_A = 8·eps(max|Z|)/(1−ρ)`, `ρ = |α₁β+α₂β²|`, computed and printed, never typed (≈1e-16 for `|PE|~1e-2`). *What else would produce it:* a probe that built ARM4 from the hand formula rather than from the native code path — separated by control **C1**.
2. **[GN share]** `max|S1| / max|WEDGE| ∈ [0.5 %, 10 %]`, `cc ≈ −0.00685`. Consistent with §1.-310's `GN-would-add +0.007 pp` on `AU_IH` against `κ = −0.283 %` (2.5 %) `[inferred]`.
3. **[AR share]** `S2` is the largest single source, ≥ 50 % of `max|WEDGE|` — §1.-310's "AR term larger than κ on 5 of 6 hosts", now attributed to the α transform `[inferred]`.
4. **[S3]** exactly `0` — stated before the run; degenerate on a one-AR-lag host.
5. **[the closed form, the stage's sharpest stake]** `κ_hand − κ_native = −[ec/(1−(1−ec)β) − (1−ar)]·g/ec = −0.5081·g` `[inferred]`. With §1.-310's `κ_IH = −0.283 %` this predicts the host's own trend drift **`gOwn(AU_IH) = 0.557 %/q ± 10 %`**, a number the probe reads INDEPENDENTLY off `pf_termpe`'s table. Agreement certifies the wedge analytically and in vivo at once. *What else:* if `gOwn` lands far from 0.557 %/q, `κ_IH` carries the host's other trending legs (`au_ih_dy·g_Y`, `au_ih_pop·g_POP`) — the probe must then print those and re-close the identity, not tune it.
6. **[in vivo, leg B]** `log AU_IH` native − hand is nonzero at Q1 (first order in `ar`: the impact term `−A(1)α₂β²Δy_{t+1}` has no counterpart in the hand form), and at Q400 approaches `+0.5081·g ≈ +0.28 %` in `κ`, i.e. the native's level sits **below** the hand's. Sign stated; magnitude a self-set band, disclosed, never tuned.
7. **[instrument]** `mod_sha1` **UNCHANGED**; **0 of 145** legs move; `equivalence_legs.csv`, `equivalence_pin.txt`, `coverage_pin`, `zero_loaded_pin`, `twin_structure_pin` all byte-identical; mint files **stamps-only** (nothing minted); Check H rows: **this stage owns none**. *What else would produce "0 of 145":* the §8.1 failure mode — a probe that never ran, or that ran against a stale model. **Separated by C5** (entry/exit git hashes printed) **and by leg A's own non-zero wedge number**: a probe that produced 0 of 145 *and* a zero wedge has failed, not passed.
8. **[production]** production's REGIME=1 (`au_pac.mod:2157`) is the SAME m=1 form with the same AR omission and no native machinery anywhere in the file `[stated]`. Predict the arithmetic transfers verbatim ⇒ this row **names a PRODUCTION TICKET, ticketed not fixed**.

**P4b — the fragile pairs, stated before the data.** Every pair in `dd_twin/parity/biphasic_legs.csv` with `twin_lobe_ratio ≥ 0.95`, today:

| shock/leg | twin_lobe_ratio | `t1b_sign_ok` today | `t1_label` today |
|---|---|---|---|
| `eps_g` / `unemployment_rate_pp` (row 115) | 0.977521 | **1** | — |
| `eps_g` / `unemployment_gap_pp` (row 116) | 0.977521 | **1** | — |

Under the refined 3(b) (§1.-299) an `INVERTED` label kills **only if `t1b_sign_ok` changes 1 → 0**. Both pairs are `sign_ok 1` today, so a new `T1:LOBE-ORDER` on either is **pinned OPEN**, not a kill. **This stage predicts neither moves** (no shipped file changes; the CSV is not regenerated).

---

## §3 CONTROLS (each traceable to the line that computes its verdict; each able to be SEEN TO FAIL)

- **C1 mis-transcription, SEEN TO FAIL.** Re-run the identity leg with `α₂ := α₂·(1+1e-4)` in ARM4; assert prediction 1 **FAILS** and print the wedge it produces. A pass here is a probe defect.
- **C2 α provenance.** `α` read from `M_.params` after `pac.mce.parameters`; independently recompute `flip(a2alpha([ec;ar]))` in the probe; assert bit-equality. Fails if the compiled block's ec/ar mapping is not what the probe assumed.
- **C3 additivity, swept.** `max_t |WEDGE − (S1+S2+S4)| ≤ FLOOR_A` over **all** of Q1..Q400 and on both paths — not only the quarters the report prints.
- **C4 common driving path.** `max_t |y_arm − y_ARM0| == 0` **exactly** for every arm: a wedge may not come from a moved target.
- **C5 nothing shipped moved.** `git hash-object` at entry and exit for `consumption_joint_mce.mod`, `consumption_joint.mod`, `dd_twin/blocks/*.mod`, `dynare/au_pac.mod`; equal, printed. Then run `python3 dd_twin/aux/check_mce_form.py` and require **PASS** (the §1.-310 C7 two-producers trap: a probe that leaves Form-A on disk has broken the PF-of-record).
- **C6 tolerance rung.** Re-run leg A at two `FLOOR_A` scalings; a residual that does not shrink with the tolerance is an evaluator defect, not a wedge.
- **C7 solver triple.** Print `dynatol.f/x/v` immediately before every PF solve and assert the canonical triple; §1.-310 withdrew a finding for exactly this.
- **C8 units.** Assert the probe introduces no `/100` or `*100`; all arms differ only in the expectation term (diff the two generated `.mod` texts and assert exactly one equation differs).

---

## §4 KILL CLAUSES

1. **A PF own-rate REFUSAL on any host** — of the **shipped** PF-of-record run only (the probe's ARM0 baseline). A refusal on the probe-local native arm is a DISCLOSED REFUSAL of leg B (§1 E5), not clause 1. **Predicted NOT TRIPPED** (nothing shipped changes).
2. **Check Z growing unadjudicated.** Vacuous — no battery, no new equation in a shipped file. Predicted NOT TRIPPED.
3. **Sign-licensed legs.** Vacuous — 0 of 145 legs. Both sentences, pasted **VERBATIM** from `PREREG_1_9_T20_TARGET_LAG.md:40-41` (per the orchestrator's V1 correction — NOT the stage spec's own paraphrase):
   > ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
   > **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill. ⚖ **Refined at §1.-299 (2026-09-03, carried FORWARD from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a clause-3(b) kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers, not a kill.**

   **R8 block status, CORRECTED (orchestrator V1, 2026-09-05): the R8 block is EMPTY at this stage.** Register §1.-323 (executed at the joint stage `L35B`) emptied it and §1.-324 records it STANDS after that stage's REVERT — Phase 3 is **PARKED**, not "IN FORCE at the joint 3.1+3.2 stage with row 3.3 un-landed" as the stage spec's own text (pre-V1) read; that text described the state as of §1.-320/-321 and is stale. Because the block is empty, clause 3's R8 exemption has **no member to apply to** at this stage regardless — vacuous for the same reason (0 of 145 legs), stated for the record so a reader does not need to chase the block's history to confirm the vacuity.
4. **A control failing is clause 4 → STOP.** This is the live clause: C1 passing (i.e. the negative control not failing), C3, C4, C5 or C7 failing stops the row.
5. **Check H breaking a residual-free identity this stage does not own** — fix the construction, never the pin. Predicted NOT TRIPPED (no identity touched).

**No ruling is sought or filed.** The m=1 recursion is a CLAUDE.md closed item; this row may only **certify or disclose**. If the measured wedge motivates changing the twin's or production's operator, that is a re-opening of a closed item — **the principal's, out of the ladder's scope, and this spec stops there.**

---

## §5 TAG (of record, run pending)

**M7A.** Probe run of record: `dd_twin/probes/mce_native_xcheck_report.txt`; earlier runs archived as
`research/model_build/dd_twin_port/ecb_ladder_2026-09-02/mce_native_xcheck_report_RUN{n}.txt`. No battery, no `.done`, no
`mod_sha1` change. Token = the report's last line, in `pf_gn_wedge_probe`'s idiom: sources, shares,
`FLOOR_A`, C1's visible failure size, VERDICT. §5 OUTCOME is filed once the probe has actually run
(this document precedes that run; it is not amended in place — an outcome table is appended, or a
dated addendum is filed, per the DOCS discipline).

## INSTRUMENT AMENDMENT before run 1 (orchestrator V2, 2026-09-06; appended, nothing above edited)

**C5's scope narrowed from "every `dd_twin/blocks/*.mod` hash unchanged" to "the files this probe reads or compiles unchanged"** — `consumption_joint.mod`, `consumption_joint_mce.mod`, `dynare/au_pac.mod`, `dwelling.mod` and every file it `@#include`s — with the remaining block `.mod` hashes PRINTED as a disclosure (BEFORE → AFTER, equal or not) rather than asserted. Reason: a concurrent LIVE build (row 4a-B3) edits `wages.mod`/`wages.m` during this run; the probe neither reads nor touches them, and an assert over them would fail on another agent's edit exactly as P4B3 run 2's PC6 did. Not a relaxation of any model control: the scratch dwelling copy and the scratch joint copy are the only files the probe writes, both under refuse-to-overwrite asserts and deleted with the deletion asserted.

## INSTRUMENT AMENDMENT after run 1 (orchestrator, 2026-09-06; appended)

**Run 1 FAILED at E2 in the Dynare preprocessor** (`mce_xcheck_dwelling_native.mod: line 296, cols 96-124: syntax error, unexpected IDENTIFIER`; archived as `mce_native_xcheck_report_M7A_run1.txt` + log). Cause: E1's edit appended a `model_consistent_expectations` keyword to `pac_model()`, which Dynare 7.0's grammar does not have. Per this machine's `+pac/initialize.m:30-33`, model-consistent expectations are requested by **omitting `auxiliary_model_name`** — the coder's own R2 note had read that branch and drawn the opposite conclusion (an override after `pac.initialize`) instead of the edit it implies. E1 amended to `pac_model(discount = au_beta_discount_ih, model_name = pac_ih);` with the assert re-posed (aux name absent, new call present once); the R2 override becomes a no-op and is left printing. The unused `esat_ih` auxiliary VAR stays declared in the scratch. Own-instrument-code path (clause 4); nothing else changed; run 2 follows.

## INSTRUMENT AMENDMENTS after run 2 (orchestrator, 2026-09-06; appended)

**Run 2** (archived `mce_native_xcheck_report_M7A_run2.txt` + log) compiled the scratch block natively and Dynare's own `pac.initialize` set `model_consistent_expectations = true` with no override (the R2 question is closed by measurement: omitting `auxiliary_model_name` IS the request). Two further own-instrument defects: (1) **E2/E3** — the block `.mod` carries PLACEHOLDER `au_ecm_pac_ih`/`au_ih_pac_L1` (0.2/0.1); the pipeline transports the estimated values at build time (`dwelling.m:399-400`, `set_param_value` from `pprod('b0_ih')`/`pprod('b1_ih')`), so run 2's native alpha `[-0.9, 0.1]` was computed on the placeholders and leg A compared two DIFFERENT PAC blocks (E3 reported `matches literal: false` twice and prediction 1 failed at 1.9e-03 — those numbers are VOID, not a finding). Amended: the probe now transports the joint model's own literals (0.5397 / 0.291, read, never typed) into the compiled scratch BEFORE `pac.initialize`, exactly as the pipeline does; E3 keeps asserting the transport. (2) **E5/C8** — the spliced native equation was written on three physical lines against a one-line original, tripping C8's equal-line-count assert; now one line. Disclosed for the digest, not amended: the PF setup path leaves `options_.dynatol.f = 1.499e-07` (printed under C7 before both PF solves), not the canonical 1e-9 — the same object row 2.7 / §1.-310 measured. Run 3 follows; leg A/B numbers from runs 1–2 are not read for any verdict.

**Archive correction (orchestrator, 2026-09-06):** the two `cp` lines that were to archive run 1's report and log were pasted INTO this file by a shell heredoc slip instead of being executed (removed above); run 1's report was overwritten by run 2 before the slip was noticed. The surviving record of run 1 is its MATLAB log, `mce_native_xcheck_M7A_run1.log` (archived now), which carries the preprocessor error verbatim (`mce_xcheck_dwelling_native.mod: line 296, cols 96-124: syntax error, unexpected IDENTIFIER`). Nothing in run 1 beyond E1/E2 executed.

## INSTRUMENT AMENDMENTS after run 3 (coder, 2026-09-06; appended)

Per `ADJUDICATION_4B_M7_M7A.md` §(2)–(3) (clause 4 TRIPPED on run 3's C2/C3; C1 vacuous-pass): the
orchestrator verified the defect from the code directly — `bwdDD` (`mce_native_xcheck_probe.m:704-730`,
was `:615-635` in run 3) extends `y` with TWO leading points so `dY(t+1) = Delta y_t`, while `bwdHand`
(`:746-763`, was `:650-662`) extends with ONE leading point so its old `dY(t+1) = Delta y_{t+1}` — one
quarter early. Five changes, in the probe file only, all under clause 4's own-code path:

1. **`bwdHand` index fix (`:746-763`).** Minimal change: `PE(t) = (1-ec)*beta*PE(t+1) + ec*dY(t);`
   (was `dY(t+1)`), `dY` built exactly as before (one leading point, `dY(1) = y(1)-y0 = Delta y_1`).
   Index-convention comment added on all three arms: `bwdDD` (`:708-712`, TWO leading points,
   `dY(k)=Delta y_{k-1}`, `dTr(k)=Delta trend_{k-1}` — re-checked and found CONSISTENT, no change),
   `bwdLL` (`:734-735`, levels only, no dY), `bwdHand` (`:748-752`, ONE leading point, `dY(k)=Delta y_k`,
   FIXED).
2. **New control C-P (`:344-390`)**, inserted between E3 and E4, gating leg A. A synthetic
   `Delta y == 0` except a single unit pulse `Delta y_{40} = 1` on `N=120` points (`y0=0`, `trend=0`)
   is run through both `bwdHand(y,y0,ec,beta,Npad)` and `bwdDD(y,y0,ec-1,0,beta,ec,0,trend,trend0,Npad)`
   at the run-3 `ecVal`/`betaVal` (read from `M_.params`, never typed); closed form
   `Z_t = ec*c^(t*-t)` for `t<=t*`, `c=(1-ec)*beta`, else `0`. Asserts `max|arm-closed| <=` a
   FLOOR_A-class floor scaled to the pulse's own magnitude, AND the peak-date argmax `== t*`, for
   BOTH arms (`okCP`). A second, disclosed-only, constant-drift synthetic (`Delta y == g = 0.01`,
   closed form `Z == ec*g/(1-c)`) is run through both the fixed `bwdHand` and an inline replica of
   the PRE-FIX (run-3) index, printed side by side to show both pass — the "seen-to-pass-anyway"
   case named in the adjudication, disclosed not gating. `legA_unadjudicable = ~okCP` is carried
   through to leg A and the token; C-P failing does not suppress leg A's numbers.
3. **C1 rescale (`:493-513`).** `alpha1` perturbed by a RELATIVE 10% (`(ecVal-1)*(1+0.10)`, was
   `*(1+1e-4)`) in ARM4; asserts `c1worst > 1e3 * baselineResidP1` (the post-fix, floor-level
   prediction-1 residual, captured right after the P1 loop at `:462`), both numbers printed. R5's
   header note (`:78-88`) amended `[superseded in part]`, not deleted.
4. **C3 relabelled (`:519-531`)**, the computation kept: report line now
   `"C3 (conditional on P1: an identity restatement of ARM4-ARM0 -- carries no independent
   evidence)"`, with a follow-up line naming it `ADJUDICATED ... classed a SPEC ERROR, not scored`.
   It no longer feeds `allctrl` or `failId` (both lines removed).
5. **Token (`:684-698`)**: forms unchanged; a `legAtag` is computed once (`' LEG A UNADJUDICABLE
   (C-P FAIL)'` when `legA_unadjudicable`, else `''`) and appended to both the CERTIFIED and the
   MEASURED verdict lines.

Header amendment: a new resolution `R8` (`:105-118`) records this run's defect, fix and control in
the file's own RESOLUTIONS block, alongside R5's `[superseded in part]` note. `checkcode` re-run,
tail unchanged in kind (pre-existing style-only findings at lines 121/149/150/155/180 — global
variables, loop preallocation, `isscalar` — none new). No shipped file touched; run 4 follows,
launched by the orchestrator, not this edit.

## §5 OUTCOME (2026-09-06, M7A run 4; register §1.-330) — LANDED (certificate) WITH A MEASURED WEDGE

| # | predicted | measured (report line) | verdict |
|---|---|---|---|
| 1 identity | `max\|ARM4−ARM0\| ≤ FLOOR_A(16)=5.110e-17` both paths | **0.000e+00 / 0.000e+00** (:57-59) — bit-identical arms, stronger than the floor asked for | **MET** |
| C-P (new gate) | both arms == closed form, peak date == t* | `bwdHand` 1.388e-17, `bwdDD` 1.388e-17, peak date 40 = t*, floor 3.236e-15 (:42-44) | **PASS** — leg A's arm construction is now VERIFIED |
| 2 GN share | `[0.005,0.10]`, `cc ≈ −0.00685` | 0.0054 both paths (:80-81); `cc = −0.0068778881` (:27) | **MET** at the lower edge |
| 3 AR share | `S2` largest, ≥ 0.50 of `\|WEDGE\|` | 0.1145 / 0.1174; `S4 = 1.157e-02` = **88 %** (:57-58,80-81) | **MISSED** — a self-set share band, disclosed, not a wall |
| 4 S3 | 0 | 0.000e+00 (:57-58) | **MET, vacuous** |
| 5 closed form | `gOwn = 0.557 %/q ± 10 %` | 0.5560 %/q, −0.18 % (:77-78) | **MET** |
| 6 leg B | native−hand ≠ 0 at Q1 | **REFUSED**, 377×402 vs 376×402 (:87,93) | not scored — pre-registered refusal |
| 7 instrument | `mod_sha1` unchanged, 0 of 145 legs | 7 asserted hashes BEFORE=AFTER (:96-102), Check MF PASS (:140), `check_mce_form.py exit=0` (:121) | **MET** |
| 8 production | same m=1 form in REGIME=1 | unchanged `[stated]` | **MET** → ticket P15 |
| — WEDGE | (not pre-stated) | **1.313e-02 / 1.312e-02** (:57-58); decomposes to 1.735e-18 (:69) | **MEASURED** |

Controls: **C1 fires** 7.780e-04 / 7.473e-04 against a 0.000e+00 baseline (:64-66) — a real seen-to-fail. **C3** 1.735e-18 < FLOOR_A(16) (:69), un-gated and classed a spec error per the adjudication's §(2). **C4** vacuous (:72-73). **C5** PASS. **C6** 0.000e+00 (:75). **C7** disclosed-not-satisfied: `dynatol.f = 1.499e-07` before both PF solves (:49,51). **C8** true/true (:85). **C2** FAIL, `1.0423` (:21, :143) — adjudicated at (3).

`C-P PASS 1.388e-17/1.388e-17, peak date 40=t*, floor 3.236e-15 (GATES leg A). P1 MET 0.000e+00 both paths; P2 MET 0.0054 (edge); P3 MISSED 0.1145/0.1174 vs ≥0.50 — S4 88 % dominant, disclosed comparator; P4 MET vacuous; P5 MET 0.5560 vs 0.557; P6 NOT MEASURED (leg B REFUSED 377 vs 376); P7 MET; P8 MET [stated]. WEDGE 1.313e-02/1.312e-02, additive residual 1.735e-18. Controls: C-P PASS, C1 fires 7.780e-04 vs 0 baseline, C2 FAIL 1.0423 RECLASSIFIED (spec single-flip vs Dynare double flip; C4 class; re-pose), C3 1.735e-18 un-gated, C4 vacuous, C5 PASS, C6 0, C7 disclosed-not-satisfied (1.499e-07), C8 PASS. Drift case disclosed-not-gating: fixed-index 5.397e-03 = ec·g is a t=1 edge, labels correct, "both pass" wrong. Clauses: 1 NOT, 2 NOT, 3 CANNOT (R8 EMPTY), 4 NOT, 5 NOT. OUTCOME: CERTIFIED (identity) WITH A MEASURED WEDGE.`
