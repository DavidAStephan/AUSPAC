# ✅ RETIRED — dd-twin STAGE 3 ROLLOUT (the belief-layer state ports) — **COMPLETE at §1.-100**

> **DO NOT INVOKE THIS FILE FOR A NEW SESSION.** The block rollout it drives is finished: all six
> production PAC blocks have had their precondition read from the compiled model and their
> constructible content ported or adjudicated (§1.-95..§1.-100). It is kept as the record of how
> that was done — the per-block precondition discipline, the K-ladder, and the traps below are
> still the reference for any future port.
>
> **THE LIVE PROMPT IS `research/sessions_archive/NEXT_SESSION_dd_twin_rb3a.md`** — the ruled R-B3(a) financial/FX
> MCE extension, the last stage-3 item.

# NEXT SESSION — dd-twin STAGE 3 ROLLOUT (the remaining belief-layer state ports)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY — §1.-97 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22, revised after §1.-97 -->

**How to invoke:** *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_stage3_rollout.md"* — the
§1.-89..96 delegation continued. This is a **BUILD session with MATLAB runs**; delegated-implement
freely, but the ⛔ points below are memo-and-STOP. **Re-usable: one block per session**, working
the first block in §3's order not yet marked DONE, then updating the roadmap ledger.

**Read first, in order:** register **§1.-100** and **§1.-99** (then §1.-98/-97, and the chain §1.-89..96);
`auspac/README.md` top-to-bottom once per fresh context — it is the trap ledger, and its newest
entries (the four §1.-97 ones at the top, then §1.-94 scale hygiene, §1.-95 the PF stopping rule,
§1.-96 the `ih` port) are the ones this session will touch; `research/model_build/dd_twin_port/dd_twin_ih_port_2026-08-22/DECISION_RULE.md` +
`FINDINGS.md` — **the template for everything below, and the source of the discipline that made
§1.-96 land first try** — and then `research/model_build/dd_twin_port/dd_twin_pQnm_port_2026-08-22/FINDINGS.md` +
`research/model_build/dd_twin_port/dd_twin_ibnm_nullport_2026-08-22/FINDINGS.md`, which are the same template applied to a
REAL port and to a NULL one; `research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md` (the standing driver, ledger
in place). Memory: `project_dd_twin_ih_port_2026_08_22` and neighbours.

---

## Where things stand — all `[stated]`, artefacts cited

* **The twin is GREEN and the §1.-90 kill is lifted.** Tokens as §1.-97 left them:
  `PILOT GATE: ALL PASS` · parity 1 MISS-expected · parity 2 `ALL WALLS PASS` (`T_shk` 346,
  `T_valid` 520) · parity 3 `WALLS PASS` · cutover `ALL WALLS PASS` · `PF PHASE-0/2: PASS`
  (LEG C **1.178e-04** under the unwidened 1e-3) · §6.3 `ALL WALLS PASS` · §6.2 MISS-attributed ·
  `RKB CHANNEL PROBE: PASS` · `PIGAP CHANNEL PROBE: PASS` · `UGAP CHANNEL PROBE: PASS` ·
  **`CHECK T: PASS`** (`python3 auspac/aux/check_auspac_claims.py`, MATLAB-free — run it after any
  block gains a realized law, and after any prose edit to a parity generator).
* **Stage 3 sessions 1–3 are DONE**: consumption (§1.-95, backward parity 71.55 → **84.79 %**,
  twin-PF **37.4 → 46.1 %**), `ih` (§1.-96, full K-ladder green first attempt, zero downstream
  contamination), and **§1.-97 — `ib_nm` verified a NULL PORT and `pQ_nm`'s `a_pQ_pi` component
  ported, full ladder green, zero downstream contamination, pilot reproducible three times**;
  and **§1.-98 — the three §1.-97 follow-ups**: **Check T** built (`auspac/aux/check_auspac_claims.py`,
  the twin's Check E analogue — its first run found FOUR more live stale claims), all four price
  weights derived from `model_object.json`, and **`a_pQ_u` settled by WALL 6 and KEPT**, so
  `pQ_nm` now declares a component for EVERY live loading in its precondition table (six).
* **The scale is hygienic** (§1.-94): `S_max` 2.73e+05, **0 of 162** variables above the typed
  1e-9. Do not loosen `dynatol.f`. **The PF wall is a STOPPING rule and `d.relres` is the
  CORRECTNESS test** (§1.-95) — any new PF solve uses `tolmode 'relative'` and asserts on
  `d.relres`, never on Dynare's `status`.

### ⚠⚠⚠ The lesson §1.-97 exists to hand forward — READ THIS BEFORE THE PRECONDITION

**EVERY CROSS-STATE h IN THE TWIN'S MINTED VECTORS IS EXACTLY ZERO.** The companions are diagonal
AR(1) systems, so a component's minted `h` is a function of that state's **own perceived
persistence** and nothing else. Measured inside one block: ρ 0.0117 → h 3.62e-05; ρ 0.2092 →
h 8.44e-04; ρ 0.7316 → h 8.72e-03; ρ 0.9775 → h 3.89e-02. **A PAC expectation is a discounted
forward sum, so a live target weight on a fast-mean-reverting state buys almost nothing**:
`pQ_nm`'s new component has one third of `a_pQ_i`'s weight and **107× less** WALL 6 contribution,
passing the wall by only **28 %** — the thinnest margin in the twin.

Three things follow for every remaining block:
* **Predict the WALL 6 row from the state's PERCEIVED PERSISTENCE, not from its weight.** §1.-97's
  P-D did the latter and was refuted.
* **Expect the standard battery not to move, and plan the channel probe in from the start** —
  it is where the result actually is. Two consecutive ports moved parity 1 by ~nil (`ih` 0.23 pp,
  `pQ_nm` 1e-6 %/q) for two DIFFERENT structural reasons, both measured.
* **The scoping §5 STATE question is now SIZED, not just named.** Production's companions are
  multivariate (its `h_pac_ib_nm` loads `u_gap` at +0.0735, three times `ib_hat`'s own entry); the
  twin's are not. ⚠ Porting a cross-state loading into a target that does not carry it would be
  the Check-J invented-weight error. Whether the twin should carry multivariate companions is a
  **DESIGN decision for the principal, not a port.**

### ⚠⚠ Three further §1.-97 traps

* **Read the precondition table for what is LEFT OVER, not only for what to wire.** `a_pQ_pi` was
  live, listed in `prices.mod`'s own precondition table, and in NEITHER the ported set nor the
  disclosed-absent set for three sessions. Nothing in the battery can see that. Every block now
  owes a **WHERE-EACH-LOADING-ENDED-UP** table in both the `.mod` and the block report.
* **Re-verify an inherited exclusion in the WALL's own units.** `a_pQ_u`'s "1:2000, immaterial"
  was a RAW-COEFFICIENT argument; WALL 6 is a CONTRIBUTION test, and redone properly the bound
  lands **ABOVE** the wall. **RE-OPENED** — neither confirmed nor refuted, and the named first
  candidate for a price-block pass of its own.
* **When a block gains a realized law, run `python3 auspac/aux/check_auspac_claims.py` (Check T)
  — it is the sentence-that-said-it-did-not-have-one guard, built at §1.-98 for exactly this.**
  `parity/monetary_irf.m` asserted "THERE IS STILL NO TERM STRUCTURE IN THE TWIN" for five
  sessions after §1.-74 built one, three screens below its own WALL P13 reading the 10y response;
  Check T's first run then found FOUR more of the same class, the worst being a `prices.mod`
  paragraph arguing against wiring a channel live since §1.-74 — **it set its own closing
  condition ("this closes when wages migrate"), the condition was MET, and nobody came back to
  the sentence.** ⚠ Check T reads VARIABLE NAMES: a claim phrased in English is still invisible,
  and that blind spot is named, not closed.
* **A raw-coefficient argument is not WALL 6's test, and two components can sit at the same thin
  margin for OPPOSITE reasons** (§1.-98): `AU_PI_GAP` is thin because its perceived persistence
  is 0.2092; `AU_U_GAP` because its weight is −2.1e-06 (two bridges). Before excluding a live
  loading as "immaterial", compute the CONTRIBUTION — and note you cannot, without declaring the
  component, which is why `a_pQ_u` had to be declared to be adjudicated.

### ⚠⚠⚠ The one lesson §1.-96 exists to hand forward

**A materially loaded component can move the standard IRF by almost nothing, and that is not a
wiring failure.** `ih`'s new component reads WALL 6 ratio **1.882** — larger than the incumbent —
and moved parity 1's dwelling leg **31.24 → 31.47 %**. Scarcity under a monetary shock is a slow
negative feedback that *offsets* a tightening. **Measure a channel on the shock it is about**
(`probes/hd_channel_probe.m` is the worked example: +0.123 pp on a population shock against
**exactly 0** with the loading zeroed). Reading "the port bought nothing" off parity 1 is the
§1.-77 error — a wall failing for a reason unrelated to what it tests.
⚠ **§1.-97 SHARPENS THIS AND IT MATTERS**: "the shock it is about" is **not always a non-standard
shock**. `rkb_channel_probe` uses the MONETARY shock (a user-cost channel is exactly what a
monetary shock is for) and `pigap_channel_probe` a COST-PUSH shock (backward indexation governs
inflation PERSISTENCE, not the impact response to a policy shock). **Pick the instrument the term
is about**; the loading-zeroed counterfactual is the control in every case, and the override must
be restored with an asserted check.

---

## THE JOB — one block, in this order

~~`ib_nm`~~ (NULL PORT, §1.-97) → ~~`pQ_nm`~~ (DONE, §1.-97 + §1.-98) → ~~`n_nm`~~ (KILLED at K7,
§1.-99 — option **A** ruled: a measured debt) → ~~trade~~ (**NULL PORT, §1.-100**) → **the ruled
R-B3(a) financial/FX probe — THE LAST STAGE-3 ITEM.**

✅ **THE BLOCK ROLLOUT IS COMPLETE.** All six production PAC blocks have had their precondition
read from the compiled model and their constructible content ported or adjudicated. ⚠ Trade
needed the precondition read differently and that is the transferable part: **production's trade
blocks are NOT PAC blocks**, so there was no belief-layer target to read — the honest analogue is
production's EC *equilibrium levels*. Imports' three drivers are all present; exports is missing
61.6 % of its weight to two unconstructible sectoral-capacity legs, **already accurately
disclosed in the block** — a verification, not a discovery.

**R-B3(a) is where everything left points**: `ib_nm`'s 0.9355 miss is D2 (§1.-97, measured — the
rate channel is live and carries 13.6 % of the peak), and `n_nm`'s port is blocked by a PESTAR
harness property, not by economics (§1.-99). §1.-91 ruled D2/D4 are paid by this probe.

### ⛔ BEFORE STARTING TRADE, READ §1.-99's OPTIONS

`n_nm`'s port died on a HARNESS property, not on anything about population: a near-unit-root
component halved the host EC and slowed the PESTAR fixed-point contraction until the terminal
condition stopped solving to the correctness wall. **That touches every remaining block**, so
option **B** (re-scope the PESTAR fixed point) would change what the rest of stage 3 can carry.
The recommended option **A** is to leave `a_n_pop` as a measured debt and proceed to trade — but
the choice is the principal's and the memo presents all four. **If trade's precondition turns up
a component whose perceived persistence is near the (0.9775, 0.9863) bracket, expect the same
death and check the PESTAR leg early rather than at K7.**

✅ **`n_nm`'s STEP 0 RETURNED AT §1.-99 and both halves of the guess were right**: the §1.-73
"unconstructible gap" debt was already paid at §1.-75 (the block has been Design II for
sessions, under a header still calling it SIMPLE — now corrected), and reading `n_hat` off the
compiled model for "anything else live" found **`a_n_pop` = 1, the LARGEST loading in the
target**, unported because "the bridge carries no population trend" — false since §1.-96.
**That is the pattern to carry into trade: the enabling event for one block's port is routinely
the unporting reason for another's, and nothing revisits the sentence.**

### STEP 0 (MANDATORY, every block) — the precondition read, AND A BIJECTION NOT A CHECKLIST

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

### ✅ RESOLVED AT §1.-97 — `ib_nm` (kept for the reasoning, which generalises)

**VERDICT: NULL PORT, verified.** `ib_hat` has exactly two drivers and both already have twin
components; the rate chain is LIVE at every link (`au_i10y_i0` 0.5149 → `au_rkb_i10y` 0.6811 →
`sigma_nm_w` −0.005366) and carries **13.6 %** of the `AU_IB_NM` peak against the accelerator's
**87 %** (`probes/rkb_channel_probe.m`). Its 0.9355 miss is the §1.-79 **D2** debt, ruled paid by
R-B3(a). **Fork (a) taken; fork (b) NOT taken.** ⚠ The verification also caught a tracked parity
artefact asserting the opposite of the compiled model for five sessions — see §1.-97 Part A(2).

<details><summary>The original scoping text, kept because the reasoning generalises</summary>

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

</details>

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
7. FINDINGS + register entry + roadmap ledger + `auspac/README.md` trap entry + memory. **Leave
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

§6.2's forward magnitudes miss by **0.54–0.97** against a provisional 5e-2 wall. Three sessions
in: consumption moved its leg **+8.7 pp**, `ih` **+0.23 pp**, `pQ_nm` **~0**, and `ib_nm` had
nothing to port at all. **The remaining ports should
be expected to restore production's target CONTENT — which is what parity is adjudicated on — and
NOT to close the magnitude walls on their own.** The walls are provisional until stage 6 and a
residual miss is adjudicated per-block. If a session's evidence starts to say the walls cannot be
met by state ports at all, that is a **⛔ re-scoping memo for the principal**, not something to
absorb quietly across sessions.
