# PREREG — **LADDER ROW 4b-M6: the wage curve's FORWARD slack PV under the twin's MCE/PF mode
— production's `pv_u_gap_mce` analogue (au_pac.mod:2693-2704). Two NEW MCE-only variables
`AU_PVU_ANCH` / `AU_PVU_MCE`, one token swap in the compiled wage host line, `AU_PV_U`'s own
law LEFT IN PLACE. PF-ONLY, default OFF via `WAGEPV_DEFAULT = false` + `DD_TWIN_WAGEPV=1`.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 6bae1e1f (row 4c-H3 LANDED, §1.-333, tree CLEAN at spec-write) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-06 -->
<!-- twin BEFORE (battery of record L38D): endo 373 (aux 66) | exo 122 | param 738 | mod_sha1 737d70bf9331 | TOTALGAP 103 / INSIDE 22 | coverage 157→158 | R8 block EMPTY (§1.-323) | R10-P in force | fx_phase ratchet in force (4a-B8, §1.-326) | Phase 3 PARKED (§1.-324) -->
<!-- MCE variant BEFORE (fin-OFF, wagepv-OFF): endo 377 x 402 [inferred, 4b-M7 leg-B refusal line + 4a-B3's +1] -->
<!-- BEFORE snapshot: equivalence_legs_BEFORE_4b_M6.csv + biphasic_legs_BEFORE_4b_M6.csv, and pf_monetary_irf_report.txt / pf_gates_twin_report.txt / pf_phase2_report.txt / hyb_monetary_irf_report.txt archived *_BEFORE_4b_M6.txt (copied after L38D, before any edit) -->
<!-- PRE-STAGE FILES: snapshot_pre_4b_M6/ (build_joint_mce.m, pf_solve_twin.m, pf_gates_twin.m, pf_termpe.m, consumption_joint_mce.mod, consumption_joint_hyb.mod, the six pins, HASHES.txt) at HEAD 6bae1e1f -->

## §0 THE OBJECT — production beside the twin

**PRODUCTION, REGIME=0 (what the twin already carries).** `dynare/au_pac.mod:2686-2691`
`pv_u_gap`, the belief-VAR PV of the unemployment gap, 14 terms, all regressors at `(-1)`; read
by `pi_w` `:2705-2708` through the macro `@{WAGE_PV}` (`:2703` selects `pv_u_gap` when
`PVMODE_ugap == 0`) at `− kappa_w * @{WAGE_PV}`, `kappa_w = 289.8781` (`:1210`). Landed in the
twin as `AU_PV_U` at row 4a-B3 (`dd_twin/blocks/wages.mod:223-238`, compiled
`dd_twin/model/consumption_joint.mod:2437-2438`), 13 of 14 loadings live, `piQ` refused on a
DATA ground.

**PRODUCTION, REGIME=1 (this row's object).** `au_pac.mod:49-54` sets `PVMODE_ugap = 1`, which
turns on TWO equations and re-points the macro:
```
:2695  pv_u_gap_mce = (1 - beta_w) * (u_gap - pv_anchor_ugap) + beta_w * pv_u_gap_mce(+1);
:2697  pv_anchor_ugap = rho_pv_anchor * pv_anchor_ugap(-1) + (1 - rho_pv_anchor) * u_gap;
:2701  @#define WAGE_PV = "pv_u_gap_mce"
```
`beta_w = 0.98` (`:1247`), `rho_pv_anchor = 0.995` (`:1938`). Both new variables SS = 0
(`:3475-3476`, `pv_u_gap_mce = 0` at `:3477`). Unit class: `u_gap` is **FRACTION**
(`0.01 = 1pp`), so `pv_u_gap_mce` and `pv_anchor_ugap` are FRACTION; `pi_w` is PERCENT/q, and
the coupling is the coefficient `kappa_w`, carried un-bridged (a calibrated slope, not a unit
conversion). `pv_u_gap` STAYS in the model under REGIME=1 — the `i_10y` premium leg (`:2835`)
deliberately reads the belief object in every regime (`:2687-2690`), at `chi_i10y_pv = 0` since
§1.-57, i.e. **dead** [stated].

**WHAT THE ANCHOR IS FOR, load-bearing here.** `au_pac.mod:1925-1935`: the belief-VAR literals
price ONLY the cycle, so a *parked* permanent component in `u_gap` contributes zero to the
backward PV. A naive forward recursion prices cycle PLUS parked component, and
`kappa_w ≈ 290` turned "a few bp" into multi-percent long-run wedges (measured: eps_pop_bar
REGIME=1 ended at GDP +1.55 % for a +1 % labour-supply shock). Every forward PV therefore prices
its argument relative to a slow AR anchor of itself, so the forward object has the SAME fixed
point (zero) as its belief twin. ⛔ **An unanchored port is ruled out by production's own
§1.-47 finding, not by preference** — and it matters more in the twin, whose PF path starts
from the backward twin's terminal state, where `AU_U_GAP ≠ 0`.

**THE TWIN'S MCE VARIANT TODAY — YES, it has this defect.** `dd_twin/model/build_joint_mce.m`
rewrites exactly two things (six PAC hosts' expectation terms; under `opts.fin`,
`AU_I10Y_GAP`'s perceived-law line). It contains **no** `AU_PV_U` / `au_w_kappa` / `AU_WAGE`
reference — the parser needs an EC term `ec*(TARGET(-1)-log(X(-1)))` and the wage line
(`consumption_joint.mod:2429`) is not that shape (`n_hosts = 6`). **So the twin's MCE/PF model
runs production's BACKWARD 13-term VAR-belief PV of slack inside a forward-looking model** —
`AU_PV_U` is left exactly as compiled, every regressor at `(-1)`. [stated, not inferred].
(`AU_PV_YH` is in the same position; **not this row's**.)

**DECIDED: two NEW variables, one TOKEN swap in the host line, `AU_PV_U`'s own law LEFT IN
PLACE.** (1) production keeps both objects and switches the reader; (2) `build_joint_mce.m`'s
own doctrine is that retired expectation equations are LEFT IN PLACE, reporting-only; (3)
rewriting `AU_PV_U`'s law would give ONE name two different laws across the twin's two models
and contradict the `dbase.AU_PV_U` history `wages.m` generates and Check H grades; (4) leaving
it live keeps `AU_PV_U` in `pf_map_twin`'s `e2p` set, a real initial condition, and
`pf_gates_twin.m`'s index valid.

**THE TWO NEW VARIABLES ARE MCE-ONLY AND NON-PE — the real hazard.** `pf_map_twin.m:32-44`
maps by name against the BACKWARD model; a new name in neither `e2p` nor `a.ipe` lands in
`a.mceOnlyNonPE`. Nothing gives such a variable an initial condition (`pf_solve_twin.m:147`)
or a terminal one (`:163-165`), and `pf_solve_fp.m:36,51`'s warm-start guess overwrites the
WHOLE array including the terminal column — §1.-81's own defect #3, verbatim. Both conditions
are therefore written EXPLICITLY:
- **anchor initial** = `AU_U_GAP(launch)/100` — the anchor at its own fixed point given the
  launch slack, so the priced deviation starts at exactly 0. The alternative (0) prices a
  spurious deviation of order `0.02·u/(1−0.98·0.995) ≈ 0.8·u/100`, an O(0.5 pp/q) fictitious
  wage shift at `kappa_w/100 = 2.9` [inferred, arithmetic].
- **PV terminal** = 0 — the anchor makes the priced object mean-zero on any settled path,
  unlike the six hosts (whose targets DRIFT, the reason `pf_termpe` exists). `pf_termpe` is
  NOT extended to this variable and `PE_MCE_` is deliberately NOT used as its prefix.

**UNIT CLASSES AND THE VISIBLE BRIDGE.** Twin `AU_U_GAP` is pp/PERCENT
(`pf_gates_twin.m:296`); production's `u_gap` is FRACTION. Both new variables are built in
FRACTION, exactly `AU_PV_U`'s class, so the host term's `/100` and coefficient are
byte-unchanged; each new equation carries its own **visible `/100` on `AU_U_GAP`**, never
folded into 0.98 or 0.995.

**BASE CONVENTIONS.** `AU_U_GAP`: the supply block's pp gap, not launch-zeroed.
`AU_PVU_ANCH`: no base of its own — initialised AT `AU_U_GAP/100`. `AU_PVU_MCE`: zero at its
own fixed point by construction. `AU_PV_U`: unchanged (bases tabulated at
`STAGE_SPEC_4A_B3_PV_U_GAP.md:43`). No OLS range: no `dyn_ols` host, no data regressor, no
dbase history.

**WHAT DOES NOT CHANGE.** The backward twin: `wages.mod`, `wages.m`, `consumption_joint.mod`,
`mod_sha1 737d70bf9331`, all 145 legs, every R0 pin, Check H, the mint files, Check F's frozen
set, `coverage_map_pin`'s counts. `kappa_w`, `lambda_w`, `beta_w`, `rho_pv_anchor`,
`chi_i10y_pv = 0`, `AU_PV_YH`, `alpha_c_r = 0`, `theta_dem`, the m=1 recursion (CERTIFIED
§1.-330), `FIN_DEFAULT`, `ANCHOR_DEFAULT`, `pf_termpe`'s classifier and its two walls, the
hybrid's output. **The measurement that says so:** the edit list touches four files, none of
which the backward compile reads.

**⚠ `rho_pv_anchor` CANNOT BE READ FROM `model_object.json`.** Declared inside
`@#if (PVMODE_i==1) || (PVMODE_iuip==1) || (PVMODE_rlh==1) || (PVMODE_ugap==1)`
(`au_pac.mod:1936-1939`), all 0 under REGIME=0 — the compiled production object does not carry
it. READ by regexp from `dynare/au_pac.mod:1938` with an exactly-one assert. `beta_w` IS
unconditional (`:581`, `:1247`) and read from `model_object.json` like `beta_pac`. Verified
during build: `python3 dynare/aux/model_facts.py rho_pv_anchor` → "not a parameter, variable or
shock in the compiled model"; `model_object.json`'s `beta_w` = 0.98.

## §1 THE CHANGE — four files, PF-ONLY, default OFF (`apply_4b_m6.py`, every anchor once)

**`dd_twin/model/build_joint_mce.m`** (6 anchors, grouped as the spec's 5 table rows + one
consequential info-struct/print addition the spec's own prose requires alongside them):
1. `WAGEPV_DEFAULT = false;` added beside `ANCHOR_DEFAULT`, the `FIN_DEFAULT` idiom exactly.
2. `opts.wagepv` resolved outside the `opts.anchor` if-block, ANDED with `pac_on` (production's
   own REGIME=2 switch, `au_pac.mod:55-62`, means the hybrid skips this rewrite too).
3. The **§2c block**: reads `beta_w` from `model_object.json`, `rho_pv_anchor` by regexp from
   `au_pac.mod:1938` (exactly-one assert), finds the exactly-one
   `au_w_kappa*AU_PV_U/100` term and rewrites it to `au_w_kappa*AU_PVU_MCE/100`.
4. The two generated equations (exact literals below), appended guarded `if ugap.on`.
5. `info` gains `'wagepv', ugap`; the main `fprintf` gains one conditional line naming
   `beta_w`/`rho_pv_anchor`/the rewritten line number.
6. The `PRODUCER` sidecar line gains a `WAGEPV %s` field (additive, never `FORM`).

**The two generated equations, exactly** (`%.16g` literals from `PJ.param(beta_w)` and the
`au_pac.mod` regexp, never typed):
```
	[blockname='',name='AU_PVU_ANCH']
	AU_PVU_ANCH =  0.995*AU_PVU_ANCH(-1) + (1-0.995)*(AU_U_GAP/100);
	[blockname='',name='AU_PVU_MCE']
	AU_PVU_MCE =  (1-0.98)*((AU_U_GAP/100) - AU_PVU_ANCH) + 0.98*AU_PVU_MCE(+1);
```
(literal values shown at the numbers `%.16g` currently resolves to: `rho_pv_anchor = 0.995`,
`beta_w = 0.98`; the source is the regexp/JSON read, not these digits.)

**`dd_twin/model/pf_solve_twin.m`** (2 anchors): edit A appends the ROW 4b-M6 **initial**
block right after the `opt.auxinit` block — `iA=AU_PVU_ANCH`, `iU=AU_U_GAP`,
`oo.endo_simul(iA,1:a.mlP) = oo.endo_simul(iU,1:a.mlP)/100` when `iA` resolves, a no-op
otherwise. Edit B appends the ROW 4b-M6 **terminal** block after the whole `termPE` if/else —
`iM=AU_PVU_MCE`, `oo.endo_simul(iM,end) = 0` when `iM` resolves.

**`dd_twin/gates/pf_gates_twin.m`** (1 anchor, two edit sites): the `iPVU` resolution at W3d4
now picks `AU_PVU_MCE` first, else `AU_PV_U`, errors if neither is present, and prints the
resolved name; the `:283` label reads the resolved name instead of the hardcoded `AU_PV_U`.
W3d4 is REPORTED, NOT WALLED — a stale index would be a false attribution, fixed because it
would be wrong.

**`dd_twin/model/pf_termpe.m`** (1 anchor, C-IPE): `assert(numel(ipe) == binfo.n_hosts, ...)`
inserted immediately after the `ipe = find(startsWith(M_.endo_names, 'PE_MCE_'))` line — a
control against a FUTURE `PE_MCE_`-prefixed addition getting a silent zero terminal it was
never classified for.

**No parameter added** (literals only, the file's own `%.16g` idiom). **No variable-name
collision, both ways**: `AU_PV_U` is not a substring of `AU_PVU_ANCH`/`AU_PVU_MCE` (after
`AU_PV` comes `U`, not `_`), and neither new name is a substring of any existing name or of
each other. Neither starts with `PE_MCE_`, so `pf_map_twin.m:44`, `pf_termpe.m:105` (pre-edit),
`pf_phase3_probe.m:61` and `hyb_monetary_irf.m:139` are untouched by design. **No cherrypick
list, no dbase history, no launch quarter** — PF initial conditions come from
`Binit`/`e2p`/`dynamic_set_auxiliary_series`, replaced here by the two EXPLICIT conditions.

**env-var plumbing (no file needs editing for this).** `build_joint_mce.m`'s own
`getenv('DD_TWIN_WAGEPV')` fallback means every caller that does not pass `opts.wagepv`
explicitly — in particular `pf_exhibit_setup.m:60`'s bare `build_joint_mce()`, and therefore
`run_pf_battery.m`'s whole PF battery via `pf_phase2_probe`/`pf_monetary_irf`/`pf_gates_twin`/
`hyb_monetary_irf` — inherits the OS-level environment variable set at the shell that launches
MATLAB. `run_step.sh` needs no code change; the ON battery is launched as
`DD_TWIN_WAGEPV=1 zsh dd_twin/run_step.sh L39A`. The OFF path (the committed default, no env
var) is the file of record and needs no launch-line change at all.

## §2 PREDICTIONS (bands are WARNINGS; walls are named in §4)

| # | prediction | action |
|---|---|---|
| P1 | Backward twin BIT-UNCHANGED: `mod_sha1 737d70bf9331`, endo 373/exo 122/param 738, **0 of 145 legs**, `equivalence_legs.csv`/`biphasic_legs.csv` byte-identical to `BEFORE_4b_M6` | any leg moving ⇒ **STOP** (clause 4) |
| P2 | MCE model (fin-OFF, flag ON): endo **+2** exactly, exo +0, param +0, `M_.maximum_lead` stays 1, `AUX_ENDO_LEAD` unchanged (0 under fin-OFF), `a.mceOnlyNonPE` gains exactly `{AU_PVU_ANCH, AU_PVU_MCE}` | any other delta ⇒ STOP |
| P3 | Flag OFF: `consumption_joint_mce.mod` hash equals the pre-stage hash; `consumption_joint_hyb.mod` byte-identical; Check MF PASS, `FORM fin-OFF`, new `WAGEPV off` field | a changed OFF-path hash ⇒ STOP |
| P4 ⭐ | PF wage inflation non-zero at Q1: predicted `dv(diff(log(AU_W)))(Q1)` ∈ **[−0.10, −0.01] pp/q** on `eps_i` [inferred, PE arithmetic] | Q1 = 0 ⇒ host swap did not compile; outside 10× ⇒ re-verify + record, not a kill |
| P5 ⭐ | Eight PF legs: prices deepen/peak earlier than Q7; unemployment rises toward certified; consumption/GDP/investment deepen slightly | TIER 1 sign on all 8 legs BLOCKS; magnitudes are comparators |
| P6 ⛔ | `fx_phase` ratio MOVES and STAYS < 0.02 (live 0.014258 today, 71 % of tolerance already consumed) | breach ⇒ clause 1 REVERT |
| P7 | PF `fx_ok` TRUE; `FX_Q1_POS_PIN` a shrink (RE-PIN branch, printed not rewritten) or held | growth past pinned+tol ⇒ clause 1 |
| P8 ⭐ | `pf_termpe` classifies all six hosts, no REFUSAL (`AU_PQ_NM` the exposed one, GAP-wall margin 0.038) | any own-rate REFUSAL ⇒ clause 1 REVERT |
| P9 | Check H/B/F/MJ/S/C unchanged — this stage owns no Check H row | a Check H move ⇒ STOP |
| P10 | TOTALGAP 103 / INSIDE 22 UNCHANGED EXACTLY | any move ⇒ P1's failure |
| P11 | The hybrid is unaffected: `hyb_monetary_irf_report.txt`'s legs, `fx_phase 0.338312`, `PE_MCE_* count = 0`, `a.ipe` EMPTY reproduce; `grep -c AU_PVU_MCE consumption_joint_hyb.mod` = 0 | any hybrid move ⇒ the `pac_on` gate leaked ⇒ STOP |

**THE HYBRID QUESTION, decided by production's own switch.** `au_pac.mod:55-62`: REGIME=2 sets
`PVMODE_ugap = 0`, so production's HYBRID wage curve reads the belief `pv_u_gap`, as REGIME=0
does. `opts.wagepv = opts.wagepv && pac_on` makes the twin's hybrid skip it too; 4c-H3's walls
are untouched whether or not 4c-H3 has landed (it has). C-HYB proves it byte-for-byte.

**P4b — THE FRAGILE PAIRS, stated before the data** (`dd_twin/parity/biphasic_legs.csv`, read
today, L38D vintage; five pairs with lobe ratio ≥ 0.95, values confirmed unchanged since the
spec was written):
- `eps_c/cpi_inflation_yy_pp` ratio **0.966318**, `t1b_sign_ok = 0`, label (none) — pinned OPEN.
- `eps_s/policy_rate_ann_pp` ratio **0.952047**, `t1b_sign_ok = 1`, label **T1:LOBE-ORDER**.
- `eps_s/policy_rate_qtr_pp` ratio **0.952047**, `t1b_sign_ok = 1`, label **T1:LOBE-ORDER**.
- `eps_g/unemployment_rate_pp` ratio **0.971905**, `t1b_sign_ok = 1`, label (none).
- `eps_g/unemployment_gap_pp` ratio **0.971905**, `t1b_sign_ok = 1`, label (none).

Under the refined 3(b), an `INVERTED` label kills only if `t1b_sign_ok` changes 1 → 0. The
three `t1b_sign_ok = 1` shocks can be killed by a NEW inversion; `eps_c/cpi_inflation_yy_pp` at
0 cannot. **On this stage all five are predicted UNCHANGED to every digit**, because 0 of 145
legs move — clause 3 therefore CANNOT TRIP.

## §3 CONTROLS — each traceable to the line that computes its verdict, each SEEN TO FAIL

**C-BI** flag-OFF hash equals the pre-stage snapshot hash (twice, for a control that can also
fail on itself); flag-ON hash differs. **C-EQ** the two new equations + the rewritten host line
printed VERBATIM from the ON-path `.mod`; `(AU_U_GAP/100)` in both; host line differs in
exactly one token; `AU_PV_U`'s law survives unread. **C-LIT** `0.98`/`0.995` asserted equal to
`model_object.json`/the regexp read, 1e-15. **C-INIT** `AU_PVU_ANCH(1:mlP) == AU_U_GAP(1:mlP)/100`
to 1e-15. **C-TERM** read from the FINAL returned `oo` of `pf_solve_fp`:
`AU_PVU_MCE(end) == 0` exactly, both residual measures < 1e-4. **C-T2T** `T=200` vs `T=400`,
Q1-60 window, all eight legs, wall 1e-3. **C-MO** `a.mceOnlyNonPE` printed IN FULL before/after,
asserted `AFTER == BEFORE ∪ {AU_PVU_ANCH, AU_PVU_MCE}`. **C-NZ** `sd(AU_PVU_MCE)` > 1e-10 and
< 1. **C-HYB** hybrid built with `DD_TWIN_WAGEPV=1`: byte-identical hyb file, 0 `AU_PVU_MCE`
tokens, `a.ipe` empty, `PE_MCE_*` count 0. **C-IPE** `numel(ipe) == binfo.n_hosts`, `6 == 6`.
**C-MF** Check MF PASS, `FORM fin-OFF` unchanged, `WAGEPV` field present. **C-SCOPE**
`git status --short`: only the four pre-registered files plus reports; `dynare/` untouched; the
seven backward-twin hashes BEFORE == AFTER; the two legs CSVs byte-identical to
`BEFORE_4b_M6`. **C-K0** `rb3a_probe` on the default OFF path; a stale `before/` archive is
disclosed, not a clause-1 kill.

Instrument stage `dd_twin/probes/wagepv_probe.m` (+ runner
`dd_twin/probes/run_wagepv_probe.m`) implements C-BI, C-EQ, C-LIT, C-INIT, C-TERM, C-T2T,
C-MO, C-NZ, C-HYB, C-IPE and C-MF standalone (the flag-ON controls the L39A battery itself
cannot run at its committed default), restoring the flag-OFF file and asserting byte-identity
on exit. C-SCOPE and C-K0 are the landing battery's own controls, run at L39A/L39B.

## §4 KILL CLAUSES — WRITTEN BEFORE THE BATTERY

1. `PILOT GATE` not ALL PASS / any BGP wall / **a PF wall set regresses** (TIER 1 sign on any
   of the eight PF legs, `fx_ok` false in any regime, `fx_phase` ratio outside pinned ± 0.02,
   `FX_Q1_POS_PIN` BREACHED) / any PF exhibit ABORTS / **an own-rate REFUSAL on ANY host** ⇒
   **REVERT** (restore `build_joint_mce.m`, `pf_solve_twin.m`, `pf_gates_twin.m`,
   `pf_termpe.m` from `snapshot_pre_4b_M6/`; full restore battery). A K0 kill from R-B3(a) on
   a stale `before/` archive is the per-vintage archive, not a kill.
2. Check **Z** grows **unadjudicated**, or TOTALGAP/INSIDE worsens **and** is unattributable ⇒
   **REVERT**. (Predicted vacuous: 0 legs move.)
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT**, with these pre-registered
   qualifications (pasted VERBATIM from `PREREG_1_9_T20_TARGET_LAG.md:40-41`; diff below shows
   zero difference):
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of
     `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not
     carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of
     certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a
     clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN
     DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from
     clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a
     **register entry**, never a pin edit. Today the block holds one leg,
     `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through
     `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's
     acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed
     and a wrong sign kills.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is
     pinned OPEN as a lobe-order switch, not a kill. ⚖ **Refined at §1.-299 (2026-09-03,
     carried FORWARD from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a
     clause-3(b) kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an
     `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path
     (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes'
     numbers, not a kill.**
   - ⛔ **THE R8 BLOCK IS EMPTY AT THIS STAGE (§1.-323) and stands empty per §1.-324.** It
     does not empty *at* this row; only a register entry empties it, and one already did. The
     R8 sentence is pasted verbatim because clause 3 carries it, but **it exempts no leg
     here**. Clause 3 is furthermore predicted **VACUOUS**: 0 of 145 legs move,
     `biphasic_legs.csv` is not regenerated. Any flip at all is P1's failure first, and STOPs
     under clause 4 before clause 3 is reached.
4. Any control (C-BI, C-EQ, C-LIT, C-INIT, C-TERM, C-T2T, C-MO, C-NZ, C-HYB, C-IPE, C-MF,
   C-SCOPE) fails ⇒ **STOP**.
5. Check **H** disagrees with any residual-free identity — this stage OWNS NONE and touches
   none — ⇒ **fix the construction, never the pin**.

*Verbatim check (clause 3 vs `PREREG_1_9_T20_TARGET_LAG.md:40-41`): `diff` of the two R8/(b)
bullets returns EMPTY — see the BUILD REPORT.*

Battery **`L39A`** (flag ON via `DD_TWIN_WAGEPV=1`, plus one flag-OFF regeneration for
C-BI/C-HYB in the same run) → adjudication → pins/RDP → closing **`L39B`**. The committed
default stays OFF; `mod_sha1` and every R0 pin are unchanged and no equivalence re-pin is owed
unless P1/P9/P10 disagree.

## §5 OUTCOME — not yet run (this document ends at the build/instrument stage; the L39A
battery and its adjudication are owed before this section is filled).

---

## §5 OUTCOME (2026-09-06; register §1.-334) — REVERTED on clause 1

| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | backward twin bit-unchanged, 0 of 145 legs | 145→145, both legs csvs byte-identical to `*_BEFORE_4b_M6` (raw `diff` exit 0) | HELD (partial; counts never re-derived, no battery) |
| P2 | MCE endo +2, lead 1, `mceOnlyNonPE` +2 | NOT MEASURED — the probe aborted before the count print | — |
| P3 | flag-OFF `.mod` hash == pre-stage; Check MF PASS | C-BI: OFF `5ca057b4…`, ON `8a7660e5…`, second OFF `5ca057b4…` = PASS at probe time; the file was left ON by each ON run and restored from snapshot each time | PASS then; the tree is now byte-identical to HEAD |
| P4 | PF `dv(diff(log(AU_W)))(Q1)` ∈ [−0.10, −0.01] pp/q | NOT MEASURED (no PF path returned). ARM Y later printed the wage term at **+1.5641e-02 per quarter in fraction units (= +1.56 %/q)** at Q1 ⚠ [unit label corrected at the verifier read (b)]. ⚠ It is **not** comparable to P4's band: P4 predicts a MONETARY-SHOCK DEVIATION `dv(diff(log AU_W))(Q1)`, ARM Y prints a NO-SHOCK BASELINE level term — different objects, so the earlier "opposite sign to the prediction" reading is withdrawn | — |
| P5 | eight PF legs move, TIER-1 signs hold | NOT MEASURED | — |
| P6 | `fx_phase` moves, stays < 0.02 | NOT MEASURED | — |
| P7 | `fx_ok` TRUE; `FX_Q1_POS_PIN` shrink-or-held | NOT MEASURED | — |
| P8 | `pf_termpe` classifies six hosts, no REFUSAL | RUN 1/1b: one REFUSAL, `AU_PQ_NM`, spread 0.851/0.30, gObs +5.0390e-02. ARM Z: three REFUSALS | **MISSED on every arm** |
| P9 | Check H/B/F/MJ/S/C unchanged; owns no H row | NOT MEASURED (no battery); no backward-twin file touched | — |
| P10 | TOTALGAP 103 / INSIDE 22 exactly | NOT MEASURED as a report; unchanged by construction (0 legs moved) | — |
| P11 | hybrid unaffected, `grep -c AU_PVU_MCE hyb` = 0 | 0 `AU_PVU*` tokens in `consumption_joint_hyb.mod` | HELD (partial; C-HYB's asserts never ran) |

**Controls.** C-BI, C-EQ, C-LIT PASS with their printed lines. C-INIT, C-TERM, C-T2T, C-MO, C-NZ, C-HYB, C-IPE, C-MF, RESTORE **NOT REACHED** — the abort precedes them. C-SCOPE and C-K0 NOT RUN (battery controls, no battery). ARM Y later measured C-INIT (exact), C-TERM and C-NZ (sd 2.060e-03) on the report-only seed.

**Clauses.** 1 **TRIPPED** — P8's own pre-stated wall, `pf_termpe.m:210` errors, so it is a wall and not a comparator. 2 not tripped (no leg re-scored, Check Z unregenerated). 3 **CANNOT TRIP** — no leg computed; the R8 block is EMPTY (§1.-323) and exempts nothing here; P4b's five fragile pairs are unmoved to every digit, `biphasic_legs.csv` being byte-identical to its BEFORE copy. 4 not tripped (the three controls that ran PASSED; nine were not reached, which is recorded as such and not as passing). 5 not tripped.

**VERDICT: REVERT.** Executed by file copy from `snapshot_pre_4b_M6/` with printed hash-equality on all five files; a revert battery is waived on that byte-identity, the tree being the L38D state.

### INSTRUMENT AMENDMENTS (appended 2026-09-06)
1. **RUN 1 and ARM Z overlapped another coder's MATLAB compiles** in `dd_twin/model`. RUN 1b was re-run with nothing else alive and reproduced RUN 1 line for line (same six classifier lines, `AU_PQ_NM` spread 0.851). **RUN 1b is the run of record for the refusal.**
2. The tracked `consumption_joint_mce.mod` was left flag-ON by each ON run — MATLAB segfaults at teardown after the abort (§1.-66 class), so the probe's own restore never executes — and was restored from the snapshot each time. Four occurrences. A future ON-path probe must restore in an `onCleanup`, not at the end of the script.
3. ARM Y (report-only, no PE* pinned) and ARM W (`res_decay` 0.9, diagnostic) were added by the orchestrator after the adjudication asked for the first; both are in the artefact list.
4. Verifier read (a) PASSED with disclosures D1–D5. Read (b) was **killed by the session rate limit** and is NOT ON RECORD for this row; the adjudication and its three addenda were filed without it, and this is disclosed in the register entry.
