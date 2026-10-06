<!-- model-sha1: 19426a288ab37db1ec578a10847059ba2b67a78d | repo-head: 522789a5 (model_facts --check echoes head=fd87bb6, a dead pre-history-rewrite SHA; mod_sha1 matches so the object is FRESH) | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-02 -->

# RUNBOOK — weight-closure 2026-08-02: post-workflow serialized steps (main session / human)

Written by the completeness-critic pass. Every step below is for the MAIN session (or the
human directly) — the producing workflow could not run MATLAB, edit `au_pac.mod`, or
commit, by hard rule. **Execute strictly in order; steps 4–7 share `dynare/au_pac/` +
`dynare/+au_pac/` and must NEVER run concurrently with each other or anything else**
(register §3.H hazard; `B_runbook.md:36-41`).

Current state this runbook starts from [stated, verified 2026-08-02]:
- Tree has exactly two untracked files: `dynare/aux/check_weight_closure.py`,
  `dynare/gates/check_trend_consistency.m` (`git status --short`). Nothing staged, nothing
  committed, no patch applied.
- The checker correctly **FAILS pre-patch** (6/8, checks (a)+(b)) — `A_checker_dryrun.txt:56-59`,
  EXIT=1. That is the designed baseline, not a defect.
- `model_object.json` is FRESH at `mod_sha1=19426a2...` (`model_facts.py --check`).

---

## Step 1 — Apply PATCH A atomically (human/sanctioned implementer; agents never edit `au_pac.mod`)

Spec: `PATCH_A_au_pac_closure.md`. Apply **E1–E13 to `dynare/au_pac.mod` AND E14 to
`dynare/gates/check_identities.m` in the same landing** — E14 alone hard-fails pre-patch;
E1–E13 alone leave `check_identities.m:39-42` printing retired six-leg wedge narratives
that contradict the new E1/E9 comments (`PATCH_A_au_pac_closure.md:18-22, 215-221`).

- All 14 old_strings were byte-verified unique (count=1) against the working tree at
  `mod_sha1=19426a2...` (`PATCH_A_au_pac_closure.md:11-16`). If `au_pac.mod` has moved
  since, **re-verify each old_string before editing** — a drifted anchor means re-derive,
  not force.
- Do NOT edit `o_svc_*` (`:1621-1624`) or `s_div_*` (`:1616-1618`) — residual definitions,
  they rescale automatically (`PATCH_A_au_pac_closure.md:126`).
- E10 wording hazard: never introduce the byte sequence `@prov` + whitespace + two words in
  the `n_c` comment block — `check_provenance.sh:131` `PROV_TAG_RE` would classify it as a
  live tag with a bogus artefact path and hard-fail Tier-3 Leg E
  (`PATCH_A_au_pac_closure.md:148-153`).

## Step 2 — Regenerate the model object (repo root, compile-free, gate-concurrency-exempt)

```
cd /Users/davidstephan/Documents/AUSPAC
/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath('dynare/paper'); export_model_object"
```

Asserts CWD = repo root; does not compile/solve or touch `dynare/au_pac/` (CLAUDE.md), so
it is exempt from the serialization hazard — but run it alone anyway for hygiene.

## Step 3 — Checker must now PASS; then (and only then) wire Check H

```
python3 dynare/aux/check_weight_closure.py --explain   # must exit 0, 8/8 PASS
```

Expected post-patch numbers (`PATCH_A_au_pac_closure.md:256-261`): S′ rel resid ≈1.1e-13,
S_nmk′ ≈1.3e-12, Σ_d o_d_k = m_k exact, phi_mcapex_dom′ = 0.545885948237 < m_ib′.
**If it does not pass, STOP — do not proceed to gates, do not wire Check H.** Diagnose via
the leg tables; a mismatch means a transcription error in step 1.

Also:

```
bash dynare/aux/check_provenance.sh    # confirm "EXEMPT_COUNT" went 0 -> 1 (n_c sole @prov-exempt entry)
```

(`PATCH_A_au_pac_closure.md:270-272`; `check_provenance.sh:355` prints the count.)

Then apply `PATCH_A_precommit.md` (Check H wiring into `.githooks/pre-commit`, anchor at
line 270). **Never apply it before the checker passes** — pre-patch it would block every
future commit touching weight lines against a correctly-failing checker
(`PATCH_A_precommit.md:100-105`). Note its designed behavior: staleness (rc 2) escalates
WARN→BLOCK only when the staged diff touches a weight line.

Optional but recommended (E14 note iii, `PATCH_A_au_pac_closure.md:247-250`): record
`check_identities.m`'s printed `std(sd_gap)` from the last pre-patch run and the first
post-patch run — that pair is the MEASURED GDP-E-side effect of the rescale; quote it in
the adoption note instead of any by-construction GDP-E claim (math review R4).

## Step 4 — The three BK gates, SERIALIZED (register §3.1; run all three — no skipping)

```
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk_var"                       # REGIME=0
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk"                           # HYBRID
DYN_FLAGS="-DREGIME=1" /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk"    # full-MCE
```

One at a time, each to completion (generous timeout, up to 600000 ms, or background+poll).
The REGIME=1 report once went 30 days stale across two promotion cycles — run all three.
Watch the HYBRID `beta_uip` jumper-root band: a third band widening is embargoed pending
root-displacement analysis (register §1.-4 warning; memory 2026-08-02).

## Step 5 — `check_trend_consistency` baseline (workstream B gate, first-ever run)

```
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_trend_consistency"
```

Full invocation/read-out contract: `B_runbook.md` (this folder). Key points:
- Serialized like every gate (fresh `dynare au_pac.mod -DREGIME=0 nograph`).
- REGIME=0 only; the script hard-asserts purely-backward.
- Report: `dynare/gates/check_trend_consistency_report.txt`. The only hard gate is the
  mechanical line (SS resid <1e-6, zero explosive roots in BASE and THETA0). A FAIL there
  — especially an explosive root under THETA0 — is a genuine discovery contradicting the
  register §1.-4 loop-safe ruling: **escalate, do not treat as a wedge finding**
  (`B_runbook.md:105-111`).
- Since this runs POST-rescale, the BASE rows also serve as the post-patch trend-
  consistency baseline; `TC|`/`KX|` lines are the machine-readable payload for step 6.
- Known gap: `PERMTRENDS=1` is documented but NOT wired — setting it has no effect; the
  eps_hstar/eps_lfpstar rho:=1 third config must be added first if ever needed
  (`B_runbook.md:125-136`).

## Step 6 — kappa_xq decision, strictly per PATCH_C gating (default: DO NOT APPLY)

`PATCH_C_kappa_xq.md` gating conditions 0–6 ALL bind, in order (`:10-39`). As of this
writing NONE are satisfied. In particular:

- **Condition 0:** `<D_GE_XQ>` must be MEASURED via the cumulative-gap two-point solve
  (Σ_{t=0..200} yhat_nm_dem under permanent eps_wdr, monotone in kappa_xq — MEMO §7).
  First confirm which statistic the step-5 `KX|` rows actually report before reusing them;
  the stale 2026-06 D=0.1928 is a sanity band, not a value. This needs additional MATLAB
  runs (two kappa_xq points) beyond the single step-5 baseline.
- **Condition 6:** with the step-1 rescale landed, the solve must use the POST-RESCALE
  `m_x = 0.3387846973` (eight-leg factor 0.9853892210, not the six-leg 0.9801116 — MEMO §3).
- Even if kappa_xq is NOT changed this pass, **re-run the stress gate anyway after the
  rescale** — the demand-side leg `w_x*m_x` moved while the potential-side leg did not, so
  the eps_wdr wedge changed at fixed kappa_xq (`PATCH_C_kappa_xq.md:131-134`). Step 5
  already satisfies this if it ran post-patch.
- If applied: `<D_GE_XQ>` is a placeholder — Dynare will not parse it; both edits move the
  assignment below `:1700` (assignment order load-bearing); regenerate
  `dynare/aux/comment_inventory.json` (no pre-commit check covers it — condition 5); the
  monetary pins must be bit-identical (kappa_xq is MP-exogenous — any eps_i pin movement is
  a wiring defect that BLOCKS the patch, condition 4 / post-patch check 4).
- **Reasonable default for this landing: leave kappa_xq at its current literal, land the
  rescale alone, and treat PATCH_C as a separately-gated follow-up.**

## Step 7 — Repin, with the vintage env var SET

```
AUSPAC_PIN_VINTAGE=2026-08-02 /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "repin_irf"
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "derive_nominal_pins"
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "derive_supply_pins"
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "irf_uncertainty_bands"   # C18 fan
```

- `repin_irf.m:49` reads `getenv('AUSPAC_PIN_VINTAGE')` — **unset, it silently back-dates
  the pin vintage** (memory, 2026-07-30 consolidation). Set it to the landing date.
- `derive_nominal_pins`/`derive_supply_pins` independently re-derive and `error()` on
  divergence — they are part of the pin step, not optional.
- Expect small non-monetary pin moves from the rescale (SPEC_A §4.3 step 5 anticipates
  this); **monetary (eps_i) pins should be inspected against the old
  `dynare/pins/CURRENT_IRF_PINS.txt` before it is overwritten** (the rescale touches only
  demand-aggregation weights; adjudicate any monetary movement before commit). Read old
  values from the pin file, never from prose.
- Also run before commit, per the register §3 battery (not in the task's short list but
  standing policy): `check_gn_residuals` (from repo root) and
  `research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_run.m`. Note: C21 lives under
  `research/`, which is now LOCAL-ONLY/untracked — it still exists locally and still runs.

## Step 8 — Commit (HUMAN ONLY), then owed-after-commit

One landing commit containing: E1–E13 (`au_pac.mod`) + E14 (`check_identities.m`) +
`dynare/aux/check_weight_closure.py` + Check H hook wiring + regenerated
`dynare/aux/model_object.json` + repinned `dynare/pins/CURRENT_IRF_PINS.txt` + band/gate
reports. Note Check H itself will run on this commit — the object must be fresh (step 2
re-done if `au_pac.mod` changed again after step 6).

Then, in order:

1. **Tier-3 sync:** `bash dynare/aux/check_tier3_sync.sh` — **requires a CLEAN tree** (it
   git-mutates and restores), which is why it is post-commit. Expect Leg E to see the new
   `@prov-exempt n_c` entry (EXEMPT_COUNT=1).
2. **Register update** (`research/open project issues.md` — quote the spaces): the entries
   owed per SPEC_A §7 — (i) Check H + checker as a §3 battery footnote; (ii) the C9
   kappa_xq fixed-point follow-up (threshold −0.0016) with PATCH_C's gating conditions;
   (iii) the RDP refresh debt increment — **Check F will fire on the moved pins**, add to
   the already-owed RDP refresh (register §1.-4); (iv) the nmk wedge-attribution open
   question (R9) — the opposite-signed market/nmk wedges (`A_checker_dryrun.txt:49-54`)
   are a boundary-misallocation signal the by-construction PASS now hides; keep it on the
   record, visible via `--explain`. Also record the MEMO §8 ruling request (kappa_xq
   arbiter = cumulative-gap statistic) for the principal.
3. Advisory sweeps: `python3 dynare/aux/check_prose_staleness.py --all` (the E-patches mark
   superseded values `[superseded]` inline, so Check G should be quiet on the landing;
   the sweep is for pre-existing prose quoting old m_*/n_* values) and
   `python3 dynare/aux/find_dead_names.py` (hand-verify survivors).

---

## What this runbook CANNOT cover (flagged, with owners)

1. **Estimation-gated:** `b2_pQ`/`b5_n` (+`b3_ib` host) re-estimation hygiene after the
   identity-gap/rescale changes — register §4.9, estimation-gated, out of scope here.
   The FEER sweep's §6 tracked NIIP-RER estimator and the FX-revaluation estimator
   (§5.39 prerequisite) are likewise estimation work not schedulable by this runbook.
2. **FEER sweep (workstream C / idea 6) is scoping-only and DOUBLE-GATED:**
   `PLAN_feer_sweep.md` §8 — (a) B8 unit-class adjudication by a tracked estimator
   (register §5.36 binding precondition), and (b) explicit principal sign-off re-opening
   the joint `(theta_nfa, alpha_s_nfa, nfa_reval)` three-object decision. No value moves
   until both hold; posture (c) freeze stands. This runbook must not schedule any cell.
3. **`<D_GE_XQ>` measurement** needs a small bespoke MATLAB harness (two kappa_xq points
   through the stress gate's cumulative-gap statistic) that does not exist yet — only the
   arbiter definition does (MEMO §7). Budget it before promising PATCH_C.
4. **RAS builder (`data/build_weight_system.m`)** is design-only (SPEC_A §6); building it,
   the `weight_system.csv` artefact, upgrading `n_c`'s `@prov-exempt` to a real tag, and
   the self-asserting supersession of `build_io_bridge.m`/`build_io_division_rows.m` are
   future work items — until then the scalar rescale + Check H are the complete interim
   system.
5. **Clean-tree requirements:** Tier-3 (step 8.1) is the only git-mutating check; nothing
   before the commit may assume a clean tree, and nothing after may run it on a dirty one.
6. **PERMTRENDS third config** of the stress gate is documented-not-wired (step 5 note);
   wiring it needs the `derive_supply_pins.m:49-58` override pattern.
7. **Principal decisions this runbook cannot make:** adopt the nmk leg despite the R9
   opposite-signed wedge attribution (or split the E14 assert per R5/R9 option B — keep
   `mres` hard, demote `nres` to WARN); accept the SPEC_A §7 open supersession of the
   `.mod:1773` "documented, immaterial" comment disposition; the MEMO §8 register ruling.
8. **History-rewrite caveat:** stamps in these artifacts echo `head=fd87bb6`, a dead
   pre-rewrite SHA (the 2026-08-02 purge changed every SHA). Freshness is judged by
   `mod_sha1`, which matches — do not chase `fd87bb6` in `git log`; it resolves only in
   `~/Documents/AUSPAC-pre-purge-2026-08-02.bundle`.
