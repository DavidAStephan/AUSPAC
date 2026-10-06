<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-05 -->
<!-- ladder row 4b-M7 (Phase 4b CERTIFICATE PROBE, tag M7A; no shipped file edited); analyst (Opus) spec, filed VERBATIM by the orchestrator. -->
<!-- ORCHESTRATOR V1 (2026-09-05): PASS on the object, the four-source decomposition, the certificate identity (native at ar := 0 collapses to the hand-rolled form) and the controls; TWO CORRECTIONS the coder applies when writing the prereg: (1) §4 clause 3 — the R8 block is EMPTY by register entry §1.-323 (executed at the joint stage L35B) and §1.-324 records it STANDS after that stage's REVERT (the spec's "IN FORCE … row 3.3 has not landed … reverted at §1.-321" reads stale state — the joint stage of record is L35B/§1.-324, Phase 3 PARKED); (2) the two clause-3 sentences must be pasted VERBATIM from PREREG_1_9_T20_TARGET_LAG.md:40-41 (the spec paraphrases them). §6's register number: the next free at docs time (§1.-326 is 4a-B8's). -->
# STAGE SPEC — LADDER ROW 4b-M7 (Phase 4b) — THE NATIVE-MCE CERTIFICATE PROBE
**Tag M7A · certificate, not migration · no ruling · no shipped file edited · analyst edits nothing**

---

## §0 THE OBJECT

**What is being compared.** ONE twin PAC host's forward expectation term, computed two ways on the same model, same parameters, same driving path:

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
3. **Sign-licensed legs.** Vacuous — 0 of 145 legs. Both sentences, verbatim:
   > **(R8, §1.-288)** the only ratchet-adjacent ruling on record exempted the CLAUSE, not the ratchet — the leg stays an OPEN DEFECT in Check Z.
   > **(§1.-299 refinement)** INVERTED kills only on a CHANGE in `t1b_sign_ok`.
   **R8 block status: IN FORCE at this stage.** §1.-320 rules it stays in force at the joint 3.1+3.2 stage and empties only at row 3.3; row 3.3 has not landed (the joint stage REVERTED at §1.-321), and **only a register entry empties it** `[stated]`.
4. **A control failing is clause 4 → STOP.** This is the live clause: C1 passing (i.e. the negative control not failing), C3, C4, C5 or C7 failing stops the row.
5. **Check H breaking a residual-free identity this stage does not own** — fix the construction, never the pin. Predicted NOT TRIPPED (no identity touched).

**No ruling is sought or filed.** The m=1 recursion is a CLAUDE.md closed item; this row may only **certify or disclose**. If the measured wedge motivates changing the twin's or production's operator, that is a re-opening of a closed item — **the principal's, out of the ladder's scope, and this spec stops there.**

---

## §5 TAG

**M7A.** Probe run of record: `dd_twin/probes/mce_native_xcheck_report.txt`; earlier runs archived as `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/mce_native_xcheck_report_RUN{n}.txt`. No battery, no `.done`, no `mod_sha1` change. Token = the report's last line, in `pf_gn_wedge_probe`'s idiom: sources, shares, `FLOOR_A`, C1's visible failure size, VERDICT.

---

## §6 DOCS

- **Register:** next free entry — head is **§1.-325**, so **§1.-326** (the brief's "§1.-328" is stale; read the head, never assume). Body: the four sources with sizes, the certificate identity, the closed form and the `gOwn` cross-check, C1's failure size, "PINS: NONE MOVE", `mod_sha1` unchanged.
- **Ledger** `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md:84`: `4b-M7 … OPEN` → **LANDED-as-certificate** if prediction 1 holds and the wedge decomposes to the floor; **MEASURED (wedge disclosed)** otherwise. Row id must be NAMED in SYNTHESIS §7 (Check O S1, `check_workflow_status.py:56`).
- **SYNTHESIS addendum** (dated, never a body rewrite): T12's line at `:133` gets the measurement it asks for — and its claim "Dynare's native MCE keeps GN" is **confirmed** (`+pac/+mce/parameters.m:129-137`) while its implied size is corrected: on `AU_IH`, GN is ~2.5 % of the wedge and the α transform is the rest.
- **PRODUCTION TICKET (named, not fixed):** production's REGIME=1 hand-rolled recursion carries the same AR-in-α omission at `au_pac.mod:2125,2157,2205,2224,2235,2393` and uses no native `pac_model` machinery at all `[stated]`. File beside P1–P14 in SYNTHESIS §4 as a new **P15**, with the closed-form gain ratio `(1−ar) vs ec/(1−(1−ec)β)` per host. **Do not touch `dynare/`.**
