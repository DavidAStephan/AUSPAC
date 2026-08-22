# NEXT SESSION — dd-twin STAGE 3 ROLLOUT (the remaining belief-layer state ports)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: f3b1db32 (clean at writing) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**How to invoke:** *"read and implement research/NEXT_SESSION_dd_twin_stage3_rollout.md"* — the
§1.-89..96 delegation continued. This is a **BUILD session with MATLAB runs**; delegated-implement
freely, but the ⛔ points below are memo-and-STOP. **Re-usable: one block per session**, working
the first block in §3's order not yet marked DONE, then updating the roadmap ledger.

**Read first, in order:** register **§1.-96** (and the [dd-twin] chain §1.-89..95);
`dd_twin/README.md` top-to-bottom once per fresh context — it is the trap ledger, and its four
newest entries (§1.-94 scale hygiene, §1.-95 the PF stopping rule, §1.-96 the `ih` port) are the
ones this session will touch; `research/dd_twin_ih_port_2026-08-22/DECISION_RULE.md` +
`FINDINGS.md` — **the template for everything below, and the source of the discipline that made
§1.-96 land first try**; `research/NEXT_SESSION_dd_twin_roadmap.md` (the standing driver, ledger
in place). Memory: `project_dd_twin_ih_port_2026_08_22` and neighbours.

---

## Where things stand — all `[stated]`, artefacts cited

* **The twin is GREEN and the §1.-90 kill is lifted.** Tokens as §1.-96 left them:
  `PILOT GATE: ALL PASS` · parity 1 MISS-expected · parity 2 `ALL WALLS PASS` (`T_shk` 346,
  `T_valid` 520) · parity 3 `WALLS PASS` · cutover `ALL WALLS PASS` · `PF PHASE-0/2: PASS`
  (LEG C 1.176e-04 under the unwidened 1e-3) · §6.3 `ALL WALLS PASS` · §6.2 MISS-attributed.
* **Stage 3 sessions 1–2 are DONE**: consumption (§1.-95, backward parity 71.55 → **84.79 %**,
  twin-PF **37.4 → 46.1 %**) and `ih` (§1.-96, full K-ladder green first attempt, zero downstream
  contamination).
* **The scale is hygienic** (§1.-94): `S_max` 2.73e+05, **0 of 162** variables above the typed
  1e-9. Do not loosen `dynatol.f`. **The PF wall is a STOPPING rule and `d.relres` is the
  CORRECTNESS test** (§1.-95) — any new PF solve uses `tolmode 'relative'` and asserts on
  `d.relres`, never on Dynare's `status`.

### ⚠⚠⚠ The one lesson §1.-96 exists to hand forward

**A materially loaded component can move the standard IRF by almost nothing, and that is not a
wiring failure.** `ih`'s new component reads WALL 6 ratio **1.882** — larger than the incumbent —
and moved parity 1's dwelling leg **31.24 → 31.47 %**. Scarcity under a monetary shock is a slow
negative feedback that *offsets* a tightening. **Measure a channel on the shock it is about**
(`probes/hd_channel_probe.m` is the worked example: +0.123 pp on a population shock against
**exactly 0** with the loading zeroed). Reading "the port bought nothing" off parity 1 is the
§1.-77 error — a wall failing for a reason unrelated to what it tests.

---

## THE JOB — one block, in this order

`ib_nm` → `pQ_nm` → `n_nm` → trade → the ruled **R-B3(a)** financial/FX probe.

### STEP 0 (MANDATORY, every block) — the precondition read

Read the LIVE target's loadings **from the compiled model** — `au_pac.mod` for the equation,
`model_object.json` for the values. **Never the aux companion spec**: that is §1.-90's error and
it recurred inside §1.-93's own rule. Then the three-outcome table (README):

| reading | form |
|---|---|
| loadings zero | SIMPLE target, `kind` declared |
| loadings live AND the gap constructible on the bridge | Design II composite component |
| loadings live but the gap NOT constructible | SIMPLE + a **named migration debt** |

⚠ §1.-96 is the proof this is not a formality: `ih`'s `a_ih_i`/`a_ih_pi`/`a_ih_u` are **all zero**,
and a composite built by analogy with consumption would have declared exactly the wrong states.
Also read **HOW** the state enters — `hd_gap` enters RAW and lagged, `yh` enters through a
forward **PV**. Porting one as the other is an error in both directions.

### ⚠⚠ STEP 0 FOR `ib_nm` HAS LIKELY ALREADY RETURNED — VERIFY IT, DO NOT ASSUME IT

Scoped at §1.-96 but **not verified in depth**, so treat this as `[inferred]` and settle it first:

* Live `ib_hat` (`au_pac.mod:2147`) has **exactly two drivers**:
  `(1−rho_ib_aux)*(ln_QN_nm_cyc(-1) − sigma_nm*rKB_hat(-1))`.
* The twin's target (`blocks/business_inv.mod`) is
  `AU_IB_NM_TARGET = AU_IB_NM_O + sigma_nm_w*AU_RKB_GAP` — **both drivers already present**, at
  the imposed `sigma_nm` with its visible `/100`; and `AU_RKB_GAP`'s realized law reads the 10y at
  `au_rkb_i10y` = 0.681, so a policy innovation **does** reach it.

**If that holds, `ib_nm` is a NULL PORT: there is no missing belief-layer state, and its 0.97
relative miss — the worst of the eight legs — is NOT a target-content gap.** It is the
**§1.-79 weak-rate-channels debt (D2)**, which §1.-91 already ruled is paid by the R-B3(a) probe.

**Then fork, and record the fork:**
* **(a) recommended** — write `ib_nm` up as a null port with the evidence (a short FINDINGS, a
  register entry, the ledger line), and **move to `pQ_nm`**. A null port is a real result and the
  cheapest one in the roadmap; do not manufacture a component to have something to port.
* **(b)** bring the ruled **R-B3(a)** probe forward out of the trade/FX slot, since D2 is what
  actually binds `ib_nm`. ⛔ This re-orders the ruled sequence — **memo and STOP**, do not
  re-order silently.

### STEPS 1–7 (every block that IS a port) — the §1.-96 template, verbatim

1. **Pre-register** `research/dd_twin_<block>_port_<date>/DECISION_RULE.md` BEFORE any change:
   the precondition table, the units map (**every bridge visible at its own weight** — `ih` has
   two ll components in two unit classes, 0.301 with no bridge beside −0.004966 with a `/100`),
   the K-ladder, the kill clauses, and **predictions you are willing to see refuted**. Do not edit
   it afterwards; record defects in FINDINGS instead (§1.-94 §2 is the worked example).
2. **Build**: bridge series → the REALIZED law in whichever block owns its inputs → the
   PERCEIVED law + component in the host block. **The perceived law is NOT cherrypicked** — the
   `AU_I_GAP`/`AU_HD_GAP` convention. Extend `pe_eval_names.m`, `twin_baseline`'s cleared-residual
   list, `pilot_gate`'s list and its WALL 6 row — **extend, never fork**.
3. **A new state gets a new identity WALL** (12 is the latest) asserting the bridge and the
   compiled model are the same object, machine zero, **with a negative control that is seen
   firing**.
4. **Run** `run_pilot` (full chain) → read the K-ladder K0–K6 → `run_pf_battery` for K7.
5. **Diff-read** every tracked report against `git HEAD`; **downstream contamination is a kill
   clause** (§1.-96 achieved exactly zero — that is the standard).
6. **Measure the channel on the shock it is about** if the standard battery cannot see it, with
   the loading-zeroed counterfactual as the control.
7. FINDINGS + register entry + roadmap ledger + `dd_twin/README.md` trap entry + memory. **Leave
   the tree dirty; the human commits.**

---

## Standing traps this session can hit

* Judge every run by its report **TOKEN**; MATLAB segfaults at teardown and exit 137s have
  happened repeatedly. A report is not proof the gate ran — diff the content.
* **Never `run()` twin scripts**; call them BY NAME with the folder on the path, CWD = `model/`
  for gates/parity, `blocks/` for estimation. The battery goes through
  `run_parity.m` / `run_gate_only.m`.
* `pf_solve_ramp` at **every** cold PF solve — a cold flat guess DIVERGES trend-ON.
* The shell CWD persists between calls; use absolute paths or run from the repo root.
* **`dynatol.f` stays the typed 1e-9.** §1.-94 made it valid; do not re-loosen it, and do not
  re-introduce a derived absolute wall (B1 refuted at §1.-93).
* Two `diff(log(·))` terms combined with `+`/`−` **abort the preprocessor** in a PAC host — and so
  does any two-lag subtraction. Write the single-unary-op form (`diff(X − Y)`).
* Every block reading a supply state must add it to its **DERIVED range mask**.

## Hard rules — unchanged

Production untouched and authoritative until cutover; **R6** holds (PF certifies existence only).
**NEVER commit, push, branch or stash** — the human commits. One change at a time, measured; rules
pre-registered before runs and not edited after; every new wall needs a visibly-failing negative
control. **Comparator bands WARN, gate walls BLOCK** (2026-08-18 ruling). Claims
`[stated]`/`[inferred]`/`[assumed-absent]`. Never impose a stylised fact against a significant
estimate — including the twin's own.

## ⛔ The honest expectation to carry in, so a miss is not read as a failure

§6.2's forward magnitudes miss by **0.54–0.97** against a provisional 5e-2 wall. Two ports in:
consumption moved its leg **+8.7 pp**, `ih` moved its **+0.23 pp**. **The remaining ports should
be expected to restore production's target CONTENT — which is what parity is adjudicated on — and
NOT to close the magnitude walls on their own.** The walls are provisional until stage 6 and a
residual miss is adjudicated per-block. If a session's evidence starts to say the walls cannot be
met by state ports at all, that is a **⛔ re-scoping memo for the principal**, not something to
absorb quietly across sessions.
