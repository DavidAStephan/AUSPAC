# NEXT SESSION — dd-twin: the Q520 PF wall. Why does the SHIPPED baseline's fixed point die in ONE quarter at `T_valid`?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 009b4b95 (dirty — this session's work uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**How to invoke:** *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_pf_horizon_wall.md"*. This
supersedes `NEXT_SESSION_dd_twin_pf_truncation.md`, which is kept as the record of PASS 8's
pre-registration. The standing multi-session driver is `research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md`
(ledger current as of §1.-110) — this file is the live item inside its stage 6 blocker.

**Read first, in order:** register **§1.-110**, §1.-109, §1.-108, §1.-107, §1.-106, §1.-105 (the
chain reads as one argument and each entry corrects the one before it); `dd_twin/README.md` — the
newest five trap entries are this chain's and they are load-bearing;
`research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/FINDINGS_P89.md` and `FINDINGS_P67.md`;
`DECISION_RULE_{P8,P9}.md`. Memory: `project_dd_twin_pf_horizon_wedge_2026_08_22` and its
neighbours back to `project_dd_twin_residual_convention_2026_08_22`.

---

## §1 Where things stand — all `[stated]`, controls held in every pass

The carried-residual convention's PF cost is now **located**, not just named. At the terminal-condition
fixed point, 2T = 400:

| statistic | `none` (shipped) | `hosts`/12 | `hosts_real`/12 |
|---|---|---|---|
| WHOLE Q1–400 | 6.621e-16 | 6.945e-11 | 2.204e-10 |
| INT Q1–380 | 4.948e-16 | **2.976e-11** | 7.359e-11 |
| TERM Q381–400 | 6.621e-16 | 6.945e-11 | 2.204e-10 |
| **LEGC Q1–100** | 4.287e-16 | **4.458e-16** | 4.309e-16 |
| crossover XC1 / XC10 | undef | **Q148 / Q189** | Q123 / Q169 |
| backward rate | — | **0.9584** | 0.9506 |

**It is ONE wedge at the boundary reaching ≈250 quarters back**, decaying at `pf_solve_twin`'s own
documented **(1−ec)·β**, which at β = 0.98 gives **ec = 0.0221** — a wage-host EC speed, in the block
the wedge sits in. Neither a truncation statistic (the interior is not clean) nor global (the field
before ≈Q140 is at the floor). **LEG C's own window is at the floor**, so §1.-108's 8× is a
**`PESTAR`-VALUE** debt, not residual-field contamination — newly named, unpaid.

**The level result is carry-invariant and unchanged**: WALL T7 −0.00507 (`hosts`) / −0.00611
(`hosts_real`) / +0.06330 (shipped).

**Battery tokens — check these before reading any baseline:** `PILOT GATE: ALL PASS` ·
`PARITY 1 … WALLS MISS — EXPECTED AT THIS STAGE` · `PARITY 2 … WALL FAILURE — T7 LEVEL WALL`
(⚠ **expected**; read `T7-D` in the same report) · `CUTOVER PACKAGE: ALL WALLS PASS` ·
`PF PHASE-0 PROBE: PASS` · `PF PHASE-2 PROBE: PASS` (a FAIL here is a regression — stop the
session) · `PF E2/E3: ALL WALLS PASS` · `PF PARITY … WALLS MISS — MEASURED, ATTRIBUTED` ·
`RB3A PROBE: KILL at K2` · `CHECK T: PASS` · `CHECK V: PASS`.

## §2 ⛔⛔ THE LIVE ITEM — the Q520 wall, and it is under the SHIPPED convention

PASS 9 went to 2T = 520 (the **ruled coarse `T_valid`**, §1.-94) to test whether the wedge is a
fixed boundary property or accumulates. **It never got to ask**, because the instrument died first
and the death is the finding:

* **`none` (SHIPPED) at 2T = 520 reads `relres` 8.622e-07 against a 1e-10 wall** — nine orders worse
  than the same control at 2T = 400 — and **all of it is in ONE quarter: Q520, `PE_MCE_AU_W`**, the
  wage host's MCE present-value auxiliary. Q1…Q500 are entirely at 2–4e-16. A single terminal-quarter
  spike, **not a ramp**.
* **`hosts` at 2T = 520 never produced a fixed point**: its *seed* (`pf_solve_ramp`, no `termPE`)
  missed the wall at **9.514e-10**.

⚠⚠ **`T_valid` = 520 was ruled on `tot_parking`'s DEMAND-SHARE definition. Nothing had ever measured
the PF fixed point there.** So the first-named remedy — a longer horizon with the same report
window — cannot be tested until this is paid, and **the blocker has nothing to do with `res_carry`**.

**Pre-register before running**, with numeric thresholds, and include the standing clauses that the
last five passes each needed:

* the **reproduction** clause (a diagnostic must reproduce the failure before it may explain it):
  `none` @520 reads 8.622e-07 with its worst at Q520 in `PE_MCE_AU_W`;
* an explicit **LEG-FAILURE** clause, distinct from VOID and from an out-of-band value — PASS 9's
  clause list had none and described a leg that never solved as "the wedge moved";
* thresholds on the two candidate causes below, chosen so they cannot both fire.

**The two candidate causes, and they are separable by measurement.** *(a)* **The fixed-point
iteration does not converge at 520** — `pf_solve_fp` runs to `FP_TOL` = 1e-4 or `FP_MAX` = 40 and
returns whatever it has, without erroring. Its contraction sequence `d.fp` is returned and **neither
PASS 8 nor PASS 9 reported it**; report it first, it is free. A modulus that was ~0.56 at §1.-81 and
is ≥1 at 520 would settle this in one run. *(b)* **It converges, and `PE_MCE_AU_W`'s own equation is
violated at the last quarter** — a terminal-condition form problem specific to a PV auxiliary at the
truncation point, which would make it the same family as the wedge but a different mechanism.

⚠ **Do not widen the wall to make 520 pass.** `d.relres < 1e-10` is a correctness assertion, not a
comparator (CLAUDE.md's wall/comparator test: a gate script computes a pass/fail flag from it).

## §3 ⛔ The coupled ruling still reserved for the principal — unchanged and untouched by three passes

Reserved by `DECISION_RULE_H.md` clause 1 **before the answer was known**, honoured through two flip
attempts and PASSES 6–9. It is **one** question:

1. **Which convention ships**, if any — `hosts`/12 (T7 −0.00507), `hosts_real`/12 (−0.00611), or
   `none` with the level disclosed.
2. **Whether WALL T7 should be re-scoped.** As written it measures *how far the launch data sits
   from the model's own fixed point* — a **fit** statistic wearing a stability wall's clothes.
   §1.-106 PASS 1 added `T7-D` (a flagless diagnostic carrying both numbers and both kills) and
   deliberately did **not** touch the wall.

Whichever is ruled, adoption is a **re-pinning pass** with rule N's kill clauses, not a default flip.

## §4 DO NOT RE-CHASE — refuted with controls, each with its measurement

| candidate | verdict |
|---|---|
| the fixed point's `relres` as a **TRUNCATION** statistic | **REFUTED** — INT Q1-380 is 2.976e-11, not the floor (§1.-110 PASS 8). |
| the degradation as **GLOBAL** | **REFUTED by the profile** — Q20–Q120 sit at 2-4e-16; PASS 8's clause-4 token fired on **one** quarter (Q143, 1.06× `CLEAN1`, `AU_PQ_O` — the ramp's own equation) and its substantive claim is not supported. |
| **D3**, the nominal unit root | refuted — `hosts_real` is **worse** (2.204e-10, 39 periods over the wall vs 0). |
| the **normalisation-artefact** reading of `relres` | refuted — scale falls 1.91× while `\|R\|` rises 5.5e4×. |
| §1.-108's LEG C 8× as **residual-field contamination in LEG C's window** | refuted — that window reads **4.458e-16**; it is a `PESTAR`-VALUE debt. |
| **B-b**, the wage Phillips slack leg | **REFUTED ON SIGN** — it *amplifies*: `au_w_slack` ×{0,0.5,1,2} → mean `Y_GAP` {+0.0485,+0.0544,+0.0633,+0.1451}, non-solving from ×3. |
| **B-c**, the rate channels | refuted as a **lever**: needs **×25** of `a_c_i` (imposed) / `sigma_nm_w`, `a_ih_uc_w` (ports). |
| **B-a**, the target constants | re-basing all seven at launch closes **81 %** and still fails (+0.01235). |
| `res_carry = 'targets'` / `'all'` | **exactly inert** (`res_*_O` = 8.9e-16) / **explodes** (+68 % `Y_GAP` — it moves the accounting). |
| the **split baseline** (carry backward, seed PF from `none`) | dropped — the live PF path takes the convention. |
| **R-B3(a)** reopening on a fixed baseline | refuted — LEG C 1.510e-03 → **1.240e-02**. Option (b) permanent, for a measured reason. |
| carrying with **decay** short enough to die before T | probably refuted — §1.-107 measured 0.99 → +0.043 against a 0.01 wall. |

## §5 Outstanding hygiene

**PAID at §1.-110**: `probes/{trade_drift,eff_regime,ygap_carrier}_probe.m` now pin
`res_carry='none'` at every `twin_baseline` call site. ⚠ The pin was **not** verified by re-running
those probes — it rests on a proof that it is bit-identical (`twin_baseline` initialises
`res_carry = 'none'` and reads `res_decay`/`res_window` only inside `if ~strcmp(res_carry,'none')`).
**Confirm on their next real re-run.**

## §6 Standing traps (the README ledger is the full set)

Judge by report **tokens**, never exit codes — MATLAB segfaults at teardown, and a `nohup … &`
launch returns before MATLAB does, so **a "completed" notification is not a finished run**: check the
report's own run stamp. Never `run()` twin scripts; call BY NAME with CWD = `dd_twin/model/`.
`dynatol` is pinned inside `twin_baseline`; `dynatol.f` is a **stopping** rule and `d.relres` the
**correctness** test. `pval` vs `pval_block`. Run `check_twin_claims.py` **and**
`check_provenance.py` after any block or prose change. MATLAB at
`/Applications/MATLAB_R2026a.app/bin/matlab`, background + poll. **A wall passing at 7 % of its
budget is not evidence of health** (§1.-107). **A diagnostic probe must reproduce the failure before
it may explain it** (§1.-107). **A pre-registered clause that turns out wrong is recorded in its
SUCCESSOR rule, never edited in place** — five clause lists needed this across §1.-105..110.
**Write a new pass as a SUCCESSOR probe with its own report**, never as an extension of a closed
pass's probe (§1.-110). **Report the profile, not two summary numbers** (§1.-110).

## §7 Hard rules — unchanged

Production untouched and authoritative until cutover; R6 — a PF path certifies EXISTENCE only;
never commit/push/branch/stash unless asked; one change at a time; rules pre-registered in
`research/<topic>_<date>/` **before** each run and not edited after; every new wall needs a
visibly-failing negative control; comparator bands WARN, gate walls BLOCK; never impose against a
significant estimate — the twin's own included. Register entry per session, memory updated, the
roadmap ledger updated.
