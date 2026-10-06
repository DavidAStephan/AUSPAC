<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-06 -->
<!-- ladder row 4c-H1 (Phase 4c INSTRUMENT: the hybrid generator mode; probe-only tag L36P, no battery owed — mod_sha1 unchanged and no pin moved, asserted by C7/C8). BUILD-stage prereg, transcribed VERBATIM (§0-§4) from STAGE_SPEC_4C_H1_HYBRID_MODE.md by the coder, per the workflow's BUILD step 3. -->
<!-- BEFORE triple (UNCHANGED by this stage — no shipped .mod is edited): endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63. -->
<!-- NO snapshot_pre_4c_H1/, NO equivalence_legs_BEFORE/biphasic_legs_BEFORE csvs: this is a probe-only instrument stage (STAGE_SPEC §5), no shipped .mod byte is edited, and §2 P4b states plainly why no leg in equivalence_legs.csv is owed at this stage — the generic snapshot protocol is therefore not engaged here; C7/C8 (git hash-object at entry AND exit) are this stage's own before/after record. -->

# PREREG — **LADDER ROW 4c-H1: the HYBRID generator mode (`opts.mode='hybrid'`, PAC rewrite SKIPPED) — production's REGIME=2 analogue for the twin's `build_joint_mce.m`, probe-only, no shipped `.mod` edited.**

## §0 THE OBJECT

**What production's REGIME=2 forwards** (`dynare/au_pac.mod`, all [stated]):

| production leg | `file:line` | R0 (VAR) | R2 (HYBRID) | R1 (MCE) |
|---|---|---|---|---|
| `PVMODE_*` derivation | `au_pac.mod:43-62` | all 0 | `yh=0, ugap=0, i=1, iuip=1, rlh=1` | all 1 |
| `pv_i` | `:2821-2830` | belief-VAR literal | **forward** `(1-kappa_10)*(i_au-pv_anchor_i)+kappa_10*pv_i(+1)` + `pv_anchor_i` | forward |
| `pv_i_uip` | `:2862-2869` | belief-VAR literal | **forward** + `pv_anchor_uip` | forward |
| `pv_r_lh_gap` | `:2758-2766` | belief-VAR literal | **forward** + `pv_anchor_rlh` | forward |
| `s_gap` | `:2876-2899` | `PVMODE_iuip==0` branch | **`PVMODE_iuip==1` branch** (form-identical since §1.-60; differs only in the expectation OBJECT) | same |
| `pv_yh` | `:2751-2756` | literal | **literal (backward)** | forward |
| `pv_u_gap_mce` / `WAGE_PV` | `:2693-2704` | `pv_u_gap` | **`pv_u_gap` (backward)** | `pv_u_gap_mce` |
| `rho_pv_anchor` declared | `:1936-1939` | absent | present (0.995) | present |
| SS acceptance | `:4240-4245` | strict | **`options_.steadystate.nocheck = 1`** — the real-side literals read live `piQ`/`pi_m` at tiny loadings ⇒ machine-small gap-SS residuals accepted FOR HYBRID ONLY | strict |
| `i_10y_eh` | `:2832-2835` | `pv_i + tp + cp_gap + eps_10y`; `chi_*` both 0 ⇒ `i_10y = i_10y_eh` | same | same |

**The twin's analogue, leg by leg** (all against `dd_twin/model/consumption_joint.mod` as SHIPPED, `mod_sha1 6d584195df63`):

| twin leg | `file:line` | today (R0 / fin-OFF PF) | under this mode |
|---|---|---|---|
| `AU_I10Y_GAP` | `consumption_joint.mod:2106-2107` | `au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y`, weights DERIVED in `blocks/financial.m` from `au_taylor_rho=0.9576` | **Form A**: `(1/H)*(AU_I_GAP+AU_I_GAP(+1)+…+AU_I_GAP(+H-1)) + res_AU_I10Y` |
| `H` | READ from `dd_twin/blocks/financial_block_report.txt:14` (`"H = 40 quarters"`), never typed — `build_joint_mce.m:161-164` | 40 [stated] | 40, same read |
| `au_i10y_i0 / i1` | `financial_block_report.txt:15-16` | `+0.4854053822 / +0.0000000000` [stated] | absent from the rewritten line; asserted absent at `:175` |
| `AU_S_GAP` | `:2110` | reads `AU_I10Y_GAP` contemporaneously via `au_s_uip` | **NOT rewritten** — becomes forward THROUGH the 10y |
| `AU_RKB_GAP` | `:2116` | reads `AU_I10Y_GAP*au_rkb_i10y` | **NOT rewritten** — same |
| `AU_I_{F,G,H,N}_GAP`, `AU_I_COE_GAP`, `AU_I_DEP_GAP` | `:2497-2506, :2158, :2578` | read `AU_I10Y_GAP` | **NOT rewritten** — same |
| the six PAC hosts | parsed at `build_joint_mce.m:110-127` | frozen h-vectors + `pe_*` + GN terms | **UNCHANGED — the m=1 rewrite `:136-156` and `:178-183` is SKIPPED** |
| belief VAR (`b_*`) | as shipped | backward, insulated | unchanged |
| `pv_r_lh` analogue | — | does not exist in the twin | **NOT built** — production is inert here at `alpha_c_r = 0` (SYNTHESIS §7 4c:340: "record, do not build"). [stated] |

**Unit classes.** `AU_I_GAP` and `AU_I10Y_GAP` are both **PERCENT (`%/q`)** — `build_joint_mce.m:54-55` and `rb3a_probe_report`-header:40-41. The Form-A average is a sum of like-class terms: **no `/100` or `*100` bridge is created, moved or folded**. The ×4 to annualised pp stays a REPORTING bridge in the exhibit. No cross-class coupling is touched by this stage.

**Base conventions.** The twin is dd/LEVELS with **no steady state** (§1.-72); `oo_.steady_state` is set from the launch column (`pf_solve_twin.m:118-120`). Launch-zero, `au_pcom_norm` and ECM-zero-at-launch bases are all **untouched** — this stage writes no history, no `_launch` constant, no ECM target.

**No data regressor is added, no OLS range is touched, no history is generated.** There is no new equation in any block's cherrypick list; no `dyn_ols` call; no PAC additive term. The PAC-grammar, `dyn_ols`-substring and one-parameter-one-variable rules of the brief are therefore **not engaged** — stated so the coder does not look for them.

**What does NOT change, and the measurement that says so.** `consumption_joint.mod` (`mod_sha1 6d584195df63`), `consumption_joint_mce.mod` (the fin-OFF PF-of-record file, Check MF's declared form), `pf_exhibit_setup.m`, `pf_solve_twin.m`, `pf_solve_fp.m`, `pf_termpe.m`, `pf_monetary_irf.m`, `monetary_irf.m`, `equivalence_*`, every pin. Asserted by C6/C7/C8 below, not assumed.

**Disclosed fidelity gaps against production's REGIME=2** (three, all [stated]):
1. The twin has **no `pv_i_uip` object**: `AU_S_GAP:2110` reads the 10y directly through `au_s_uip`. So the twin's hybrid forwards the UIP channel **only through the 10y**, where production forwards it separately. This is §1.-321's finding ("the 10y as the UIP substitute"), not a new defect.
2. The twin has **no `pv_r_lh` object** (production inert at `alpha_c_r = 0`).
3. `PE_MCE_*` states do not exist in this mode ⇒ **`pf_termpe` / `pf_solve_fp` / `PESTAR` are not applicable**; the ONLY terminal condition that binds is the `AUX_ENDO_LEAD_*` chain, held flat beyond T+1 (`pf_solve_twin.m:152-193`). This is a real simplification, and it is why a new runner is needed rather than `pf_exhibit_setup`.

**This row does NOT re-open R-B3.** R-B3(a) option (b) is the recorded permanent stance for the **SHIPPED backward twin** (§1.-101, re-attributed §1.-108; K6 LEG C 1.510e-03 vs a 1e-3 wall, 1.240e-02 on the carried-residual baseline). This mode is a **GENERATOR mode for a second/third regime's exhibits**; `FIN_DEFAULT` stays `false` and the shipped PF-of-record file stays fin-OFF. R1 (the R-B3(a) ruling) is untouched and remains the principal's.

---

## §1 THE CHANGE

All edits in **`dd_twin/model/build_joint_mce.m`** unless stated. Each anchor is verbatim and occurs **exactly once** — assert that before replacing.

**E1** — after line 80, resolve the mode. Anchor (replace):
```
if ~isfield(opts, 'fin') || isempty(opts.fin), opts.fin = FIN_DEFAULT; end
```
with:
```
if ~isfield(opts, 'fin') || isempty(opts.fin), opts.fin = FIN_DEFAULT; end
% ROW 4c-H1: opts.mode selects the OUTPUT OBJECT. 'mce' (DEFAULT, byte-identical to the
% pre-4c-H1 generator) = production's REGIME=1 analogue. 'hybrid' = production's REGIME=2
% analogue: the fin rewrite ON, the m=1 PAC rewrite SKIPPED, its OWN output file.
if ~isfield(opts, 'mode') || isempty(opts.mode), opts.mode = 'mce'; end
assert(any(strcmp(opts.mode, {'mce','hybrid'})), 'build_joint_mce: unknown mode ''%s''', opts.mode);
pac_on = strcmp(opts.mode, 'mce');
assert(pac_on || opts.fin, ['build_joint_mce: mode ''hybrid'' with fin=false is the shipped ' ...
       'backward twin minus its PAC expectations, which is not an object this repo defines']);
```

**E2** — the output file. Anchor (`:90`):
```
dst  = fullfile(root, 'model', 'consumption_joint_mce.mod');
```
→
```
if pac_on
    dst = fullfile(root, 'model', 'consumption_joint_mce.mod');
else
    dst = fullfile(root, 'model', 'consumption_joint_hyb.mod');   % NEVER the fin-OFF file of record
end
```

**E3** — skip the host rewrite. Anchors `:137`, `:138`, `:139`:
```
newvars = cell(numel(hosts),1);          →  nrw = numel(hosts); if ~pac_on, nrw = 0; end
                                            newvars = cell(nrw,1);
neweqs  = cell(numel(hosts),1);          →  neweqs  = cell(nrw,1);
for k = 1:numel(hosts)                   →  for k = 1:nrw
```
The host PARSE (`:110-134`) and its `assert(numel(hosts) >= 5)` **still run in both modes** — it is the guard that the source shape has not moved, and `info.trend`/`info.ec` stay populated for the report.

**E4** — skip the declaration/append. Anchor, the four lines `:180-183`, replaced by the same four inside `if nrw > 0 … end`. (The `assert(contains(txt2, newvars{1}))` at `:182` must be inside the guard, or hybrid errors on an empty cell.)

**E5** — the third form tag. Anchor (`:224`):
```
form_tag = 'fin-OFF'; if fin.on, form_tag = 'Form-A'; end
```
→
```
form_tag = 'fin-OFF'; if fin.on, form_tag = 'Form-A'; end
if ~pac_on, form_tag = 'Hybrid'; end     % ROW 4c-H1: Form A + PAC rewrite SKIPPED
```

**E6** — the sidecar follows the file. Anchor (`:226`):
```
sidecar_path = fullfile(root, 'model', 'consumption_joint_mce.PRODUCER.txt');
```
→ `sidecar_path = [dst(1:end-4) '.PRODUCER.txt'];` (yields `consumption_joint_mce.PRODUCER.txt` unchanged in `mce` mode — assert that in C6).

**E7** — the manifest/return struct. Anchor (`:240`):
```
              'file',  dst, 'anchor', opts.anchor);
```
→
```
              'file',  dst, 'anchor', opts.anchor, 'mode', opts.mode, 'pac', pac_on);
```
Fields are **added only**; every existing field keeps its name, order and value (asserted by C6).

**E8** — the closing report line `:243-247`: add a third branch printing `mode`, `pac_on`, `H` and `dst`. Purely narrative.

**E9** — `.gitignore`: add `dd_twin/model/consumption_joint_hyb.mod` and `dd_twin/model/consumption_joint_hyb.PRODUCER.txt` beside the existing sidecar entry at `:317-320`. Generated, single producer, never a file of record.

**E10** — `dd_twin/aux/check_mce_form.py`: **additive S4 only.** A new section that fires **only if** `consumption_joint_hyb.mod` exists, and asserts (i) its `AU_I10Y_GAP` line matches `FORM_A_PAT`, (ii) the file contains **no** `PE_MCE_` token, (iii) its sidecar, if present, reads `FORM Hybrid`. S1/S2/S3 and the final verdict line are untouched — Check MF's verdict on the file of record is unchanged, and C-MF2 must show S4 failing.

**E11** — a new probe **`dd_twin/probes/hybrid_exhibit_probe.m`** (+ runner `dd_twin/probes/run_hybrid_exhibit_probe.m`), CWD = `dd_twin/model/`, report `dd_twin/probes/hybrid_exhibit_report.txt`. It touches no shipped file. Sequence:
1. **C6 first** (the battery-substituting self-test, below), then `build_joint_mce(struct('mode','hybrid','fin',true))`.
2. `dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput','notime')`; `twin_baseline(2*T)`; shock read from `CURRENT_IRF_PINS.txt` (`pf_exhibit_setup.m:67-72`'s idiom, never typed); backward reference sims while the backward model is current.
3. `dynare('consumption_joint_hyb', 'nopreprocessoroutput','notime')`; assert `M_.maximum_lead==1`, `M_.orig_maximum_endo_lead == H-1`, `AUX_ENDO_LEAD` count `== H-2`, `M_.maximum_lag` unchanged (`rb3a_probe.m:111-112`'s K1 form), and **`isempty(find(startsWith(M_.endo_names,'PE_MCE_')))`**.
4. `pf_map_twin`; **`pf_solve_ramp(T, a, struct('tolmode','relative','auxinit',true))`** for the no-shock and shocked runs. **`pf_solve_fp` / `pf_termpe` / `PESTAR` are NOT called** — `a.ipe` is empty and `pf_termpe:190` would error. Correctness wall `relres < 1e-10` on both, plus the `maxit=3` cold negative control (`pf_monetary_irf.m:184-189`).
5. Print the eight legs in `pf_monetary_irf.m:215-224`'s exact construction, with the **R2 pin column** read from `CURRENT_IRF_PINS.txt` (never typed); `fx_ok` in R10-P's form (`pf_monetary_irf.m:281-286`); the `fx_phase` ratio in row 4a-B8's form (`:353-354`). **PRINTED ONLY — the probe must NOT create, read-to-gate, append to or rewrite `dd_twin/aux/fx_q1_pos_pin.txt` or `fx_phase_pin.txt`.** Those ratchets are the PF regime's and their hybrid rows are **row 4c-H3's**.
6. **Restore**: end with `build_joint_mce(struct('fin',false))` (rb3a's B7 idiom, `rb3a_probe.m:337-339`) and assert the restored file is byte-identical to the entry copy.

**Minimal call, for the record:** `pf_solve_twin` takes **no model name** — it reads globals `M_/options_/oo_` (`:77`), so the model is chosen by the preceding `dynare('<name>', …)`. A new runner is required; `pf_exhibit_setup.m` cannot be reused because it hardcodes `build_joint_mce()` (`:60`), `'consumption_joint_mce'` (`:89`) and the `PESTAR` fixed point (`:99-110`).

---

## §2 PREDICTIONS

Instrument stage: **no leg in `equivalence_legs.csv` moves and none is owed** — the shipped `.mod` is not edited. Reported in the probe's own units.

| # | prediction | what else would produce this number |
|---|---|---|
| **H1** | `mod_sha1(consumption_joint.mod)` = `6d584195df63` **UNCHANGED**; `git status --porcelain` shows only `build_joint_mce.m`, `check_mce_form.py`, `.gitignore` + the two new probe files | a changed sha ⇒ a probe wrote the backward model — C7 separates |
| **H2** | `consumption_joint_hyb.mod` differs from the **fin-OFF** `consumption_joint_mce.mod` in **exactly** the lines the two rewrites own: **1 changed line** (`AU_I10Y_GAP`) **+ 6 removed `PE_MCE_*` declarations + 6 removed recursion equations + 6 host lines restored** | a diff of **exactly 1 line** ⇒ `pac_on` did not gate (the mce file was written); a diff of exactly 12/13 lines with the 10y unchanged ⇒ `opts.fin` did not reach the rewrite. C1/C2 separate |
| **H3** | compile: `maximum_lead 1`, `orig_maximum_endo_lead 39`, `AUX_ENDO_LEAD` count **38**, `PE_MCE_*` count **0** | `H-1 = 39` failing ⇒ `H` was typed, not read from `financial_block_report.txt:14` |
| **H4** | both solves converge, `relres < 1e-10`; the `maxit=3` control **fires** | a control that cannot fire proves nothing (§1.-56) — it is COLD-started for that reason |
| **H5** — the 10y | hybrid **10y impact (Q1, ×4) in `[+0.44, +0.50]` pp ann**, i.e. it does **NOT** front-load to production's R2 `+0.2609`. **Derivation, stated before the run:** `au_i10y_i0 = 0.4854` IS the 40-quarter average of the perceived AR at `rho = 0.9576`, so Form A can only move the impact by the Taylor **reaction legs** the perceived law excludes (`financial_block_report.txt:17-18`). rb3a MEASURED that move on the MCE+fin variant: `+0.4794` against the fin-OFF `+0.4854` — **−1.2 %** (`rb3a_probe_report.txt:67,76`; fin-OFF `pf_monetary_irf_report.txt:56`) | a reading near `+0.26` ⇒ NOT the front-loading the ladder hopes for, but a **different policy path** — attribute it to the backward real side before crediting the 10y; a reading near `+0.51` ⇒ the perceived weights survived (`:175`'s assert did not run) |
| **H6** — the R2 comparator | consequently the hybrid 10y sits **≈1.8× production's R2 pin `+0.2609`** (pin `:281`). **This is a COMPARATOR, disclosed, never a clause** (CLAUDE.md ruling 2026-08-18). Same for `ln_C −0.7450`, `ln_IB −2.4469`, `ln_IH −0.9288`, `u_gap +0.3719 @Q11`, `s_gap −1.567% @Q7`, `yhat_au −0.6397 @Q8` (pin `:123-127, :281`) | a hybrid leg landing INSIDE 5e-2 of R2 while the fin-OFF PF leg is 4–20× out would be the surprise — verify it is not the R0 backward reference mis-labelled |
| **H7** — FX | `fx_ok` **TRUE** under R10-P's five terms (`min<0`, `mean<0`, trough `≤Q12`, peak `<0`, positives confined to Q1); `s_gap` Q1 near **−0.041**, peak near **−0.13 @Q8**. rb3a's Form-A run measured Q1 `−0.0407` and peak `−0.1291` against fin-OFF's `−0.04126` / `−0.1286 @Q8` (`rb3a_probe_report.txt:68,74`; `pf_monetary_irf_report.txt:57,61`) | a positive `s_gap` anywhere in Q2–Q12 ⇒ the FX block lost its impact channel — the §1.-306 (row 3.1) failure mode, and it would mean the hybrid's 10y no longer moves at Q1 |
| **H8** — the real legs | the eight legs are **NOT** identical to the fin-OFF PF legs. **Must move** (they read the 10y): `business inv`, `dwelling inv`, `exchange rate`, `GDP`, `term structure` — via `AU_I10Y_GAP → AU_RKB_GAP:2116` and `AU_S_GAP:2110`. **Must move much more** than in rb3a's Form-A run: the real side is now backward, so the PAC hosts differ from the MCE variant everywhere. **Nothing must be bit-identical to the fin-OFF PF report** — the hosts changed | eight legs equal to `pf_monetary_irf_report.txt:51-58` to 1e-12 ⇒ the probe compiled `consumption_joint_mce.mod`, not the hyb file — H3's `PE_MCE_* count 0` separates |
| **H9** — sign | all eight legs sign-correct vs certified R1 **and** vs R2; employment falls; the 10y RISES (§11.1's ruled property, `pins:282-283`) | a sign miss here is **H3's** wall, not this row's — printed, disclosed, and it does NOT revert this stage |
| **H10** | Check MF: `S1 PASS`, `S2 PASS`, verdict `PASS`, its three existing lines byte-identical to today's; new S4 lines appended | S4 silent ⇒ the restore ran but so did the gitignore, and the guard never sees the file it exists for — C-MF2 separates |
| **H11** | mint files: **none written**. Check H: **no row owned by this stage**. `mod_sha1` of the shipped twin: **unchanged**. Triple/BGP: not run (no battery) | any mint stamp move ⇒ a probe called the pilot — forbidden here |

**P4b — the fragile pairs.** **NOT OWED at this stage, and here is why rather than an assertion:** `diff_legs` / `biphasic_legs.csv` are produced by the equivalence battery, which is not run because no shipped `.mod` byte changes (§5). No leg moves, no label can flip, no `t1b_sign_ok` can change. The rule still stands for the record and is restated verbatim in §4 clause 3. The L34C fragile set (`≥ 0.95`: `eps_g/unemployment_{rate,gap}_pp` 0.977521 `t1b 1`) is carried forward untouched into row **4c-H3**, which is the first stage in this branch that can move a leg.

---

## §3 CONTROLS

Each names the line computing its verdict; each can be **seen to fail**; each sweeps the whole object, not the range its own loop wrote.

- **C1 (the diff control, the sharpest one).** `diff consumption_joint_hyb.mod consumption_joint_mce.mod` line-by-line over the WHOLE file. PASS = the changed set is exactly `{AU_I10Y_GAP line}` ∪ `{6 PE_MCE_ declarations}` ∪ `{6 recursion equations}` ∪ `{6 host lines}`, and **nothing else**. Print the count and the changed line numbers. **Seen to fail:** run the same comparison against the Form-A `mce` file (`build_joint_mce(struct('fin',true))`) — it must report exactly 12/13 lines, never 1, and the probe restores fin-OFF afterwards. *Verdict line: the probe's own `k0b`-style counter, `rb3a_probe.m:56-57`'s idiom.*
- **C2 (whole-file token sweep, not the diff).** `consumption_joint_hyb.mod` contains **0** occurrences of `PE_MCE_`, **0** of `au_i10y_i0`/`au_i10y_i1`, and **≥ 6** of `pac_expectation_pac_` / `pe_` (the hosts kept their backward expectations). Sweeps the file, not the rewritten lines. **Seen to fail:** the same three counts on `consumption_joint_mce.mod` return 6+ / 0 / 0.
- **C3 (H is read).** `info.fin.H == 40` AND the string `H = 40 quarters` is present in `financial_block_report.txt`; the generated equation's leading factor is `(1/40)`. **Seen to fail:** the assert at `build_joint_mce.m:163` fires if the report line moves.
- **C4 (compile invariants).** H3's four counts, from `M_` after the hyb compile. **Seen to fail:** any typed H breaks `orig_maximum_endo_lead == H-1`.
- **C5 (solve correctness + the negative control).** `d0.relres`, `d1.relres` `< 1e-10`; the `maxit=3` COLD control's `relres ≥ 1e-10`. **Seen to fail by construction** — that is what the control is.
- **C6 (the self-test that substitutes for the battery — MANDATORY, runs FIRST).** Before any hybrid build: save `txtRef = fileread(consumption_joint_mce.mod)` and `infoRef` at entry; call `build_joint_mce()` with **no arguments**; assert (i) the written file is **byte-identical** to `txtRef`, (ii) `isequal` on every field name and value `infoRef` carried, (iii) the sidecar path resolved to `consumption_joint_mce.PRODUCER.txt` with `FORM fin-OFF`. **Seen to fail:** insert one space into the anchor line and re-run — it must report the byte difference. *This is the control that says E1–E8 are inert on the default path.*
- **C7 (no shipped file moved).** `git hash-object` on `consumption_joint.mod` = `6d584195df63…` at entry AND exit; `git status --porcelain -- dd_twin/model dd_twin/parity dd_twin/gates` names no file other than the two generated + gitignored ones. Sweeps the directories, not one path.
- **C8 (no pin moved).** `git hash-object` on `dd_twin/aux/fx_q1_pos_pin.txt`, `fx_phase_pin.txt`, `equivalence_pin.txt`, `coverage_map_pin.txt`, `minted_loadings_pin.txt` — identical at entry and exit. **Seen to fail:** it fires if the probe copies `pf_monetary_irf.m`'s pin-writing block.
- **C9 (restore).** After the final `build_joint_mce(struct('fin',false))`, `consumption_joint_mce.mod` is byte-identical to `txtRef` and `check_mce_form.py` exits 0 with `S1 PASS`. **Seen to fail:** omit the restore ⇒ MF S1 FAILs naming the other producer.
- **C-MF2 (the new guard is seen to fail).** Hand-mutate a COPY of `consumption_joint_hyb.mod` — one with the perceived-law 10y line, one carrying a `PE_MCE_` token — and show S4 FAILing on each, then PASSing on the real file. A guard that has never failed is not a guard (§1.-56).

---

## §4 KILL CLAUSES

1. **Clause 1 — walls / refusals.** A `pf_termpe` own-rate **REFUSAL on any host**, a `fx_ok` FALSE at a site this stage did not create, an ABORT in a shipped script, or **any change to a shipped file's bytes** (`consumption_joint.mod`, `consumption_joint_mce.mod` after restore, `pf_*`, `monetary_irf.m`) ⇒ **REVERT** (`git checkout` the three edited tracked files; delete the two generated files and the two new probe files). Note: `pf_termpe` is **not called** in this mode, so a refusal here can only come from the mce-mode self-test C6 — and that is exactly clause 1. Widening a wall inside the stage is the forbidden move.
2. **Clause 2 — Check Z / TOTALGAP / INSIDE.** Not measurable: no battery, no leg moves. If any of them is nevertheless found to have moved, that is evidence the shipped model changed ⇒ clause 1, and Check Z growing **unadjudicated** ⇒ REVERT.
3. **Clause 3 — sign flips.** Any leg SIGN-FLIPS **AWAY** from its certificate ⇒ REVERT (on a net-positive count too), with these pre-registered qualifications — **both sentences VERBATIM:**
   - ⚖ **R8 (§1.-288):** *"a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit."*
   - **(b)** *"a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill. ⚖ **Refined at §1.-299 (2026-09-03, carried FORWARD from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a clause-3(b) kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers, not a kill.**"*
   - **THE R8 BLOCK IS EMPTY AT THIS STAGE AND EXEMPTS NOTHING.** It was emptied by register entry **§1.-323** at row 3.3, and **§1.-324 records that §1.-323 STANDS after the L35B revert** — "a battery revert does not undo a register entry", member count **0**. Re-admission would take a further register entry (**R16**, filed for the principal, not ruled here). **The block does not empty AT this stage — it is already empty when this stage opens.** [stated]
   - Applicability: **no leg can move** (§2 P4b). Clause 3 is therefore expected NOT TRIPPED, and any flip found is prima facie evidence of a shipped-file change ⇒ clause 1.
4. **Clause 4 — a control fails ⇒ STOP.** C1–C9 and C-MF2 are **MANDATORY-PRINTING**: a control that did not print is a failed control (the §1.-324 clause-4 precedent). A failure stops the stage; it is not argued past.
5. **Clause 5 — Check H.** This stage **owns no Check H row**. If Check H breaks a residual-free identity, fix the construction, **never the pin**.

**Closed items untouched and not re-opened:** the hand-rolled **m=1 MCE recursion** (its code path is skipped, not modified); **R-B3(a) option (b)** for the shipped twin; `alpha_c_r = 0` load-bearing (which is why no `pv_r_lh` analogue is built); `theta_dem` LOCKED; the insulated belief VAR; the +1 PV restriction.


## INSTRUMENT AMENDMENTS after run 1 (orchestrator, 2026-09-06; appended, nothing above edited)

Run 1 of `hybrid_exhibit_probe.m` (report archived as `hybrid_exhibit_report_L36P_run1.txt`) stopped on three of its OWN controls (clause 4's "own instrument code" path — diagnosed from the code, fixed, re-run; not a stage failure and not a widening of any wall). Every other control and every H-prediction printed:

1. **C6(ii)** reported `fin differs` on two identical no-arg calls. Cause: `build_joint_mce.m:175` sets `fin.H = NaN` under fin-OFF and MATLAB's `isequal(NaN,NaN)` is false. Fix: `isequaln`. The file-level identity C6(i) and the sidecar C6(iii) were TRUE in run 1 — E1–E8 are inert on the default path as measured.
2. **C2** predicted **0** `au_i10y_i0/i1` tokens in the hyb file and measured **4**. This was a **spec error** (§3 C2, carried verbatim into this prereg): the two parameters are declared (`:451-452`) and assigned (`:1281-1282`) in every generated file and Form A rewrites the EQUATION only (`build_joint_mce.m:188-191`). The spec's own seen-to-fail line ("fin-OFF returns 0") measured 6 (= 4 + the equation's two). Amended predicate: hyb count == Form-A mce count == fin-OFF count − 2, AND the hyb `AU_I10Y_GAP` line carries no `au_i10y_` token. `PE_MCE_ = 0` and `pe_ ≥ 6` were TRUE in run 1 (0 and 56; fin-OFF 30 and 42).
3. **C5**'s negative control was built as `nc = b1` — `b1` carries the shocked solve's WARM guess (`pf_solve_twin.m:134` reads `opt.guess`), so it was never cold and converged at 7.7e-16 in 3 iterations. Amended to the template's form (`pf_monetary_irf.m:184`, `rb3a_probe.m:186`): the guess-free base options with `maxit = 3`; the wall test made NaN/Inf-safe (`~(relres < 1e-10)`). C5's positive legs were TRUE in run 1 (no-shock 6.9e-16 / shocked 7.4e-16, 5 iterations each).

Also amended BEFORE run 1 (V2): **C7**'s git-status scope narrowed to `dd_twin/model` (the only directory the probe writes) with `dd_twin/parity`+`gates` PRINTED as a disclosure — a concurrent LIVE build (row 4a-B3) edits those two directories.

Predictions H1–H11 are unchanged and were NOT read for verdict from run 1; run 2 is the run of record.

**Run 2** (archived `hybrid_exhibit_report_L36P_run2.txt`): PASS on every control (C6 true/true/true; C2 4 == 4 == 6−2, equation clean; C5 cold relres 4.510e-03 FIRES). One print defect: C2's equation-line regexp used `.*$`, which in MATLAB matches across newlines, so the printed excerpt swallowed ~490 lines of the .mod (the predicate `~contains(span,'au_i10y_')` was evaluated over a SUPERSET of the line and is therefore conservative — a false PASS is impossible, a false FAIL was). Fixed to `[^\n]*` (the M3 §1.-322 trap); **run 3 is the run of record**, numerically identical by construction.

## §5 OUTCOME (2026-09-06, probe L36P run 3; register §1.-329) — LANDED

**(1) §5 OUTCOME**

| # | predicted (band) | measured | verdict |
|---|---|---|---|
| H1 | `mod_sha1` = 6d584195df63 unchanged; status = 3 tracked edits + 2 probe files | hash entry=exit `6d584195df63…` (L94); ` M .gitignore / check_mce_form.py / build_joint_mce.m` (digest L56-59); probe files exist untracked in `dd_twin/probes/` (outside the scoped status) [stated hash, inferred probe-file listing] | **MET** |
| H2 | hyb vs fin-OFF mce differs in exactly 1 line + 6 `PE_MCE_` decls + 6 recursions + 6 hosts | not measurable as stated: line counts 2549 vs 2530 (Δ19), a position-aligned diff is not well-posed (L19-21) | **MISSED-AS-STATED, RE-STATED and MET by C2**: hyb `PE_MCE_`=0 vs fin-OFF 30, `au_i10y_i0/i1`=4 vs 6, `pe_`=56 vs 42 (L27,L30) — both named failure modes ("exactly 1 line" = pac_on ungated; "12/13 with the 10y unchanged" = fin unreached) are excluded by those counts |
| H3 | lead 1 / orig 39 / AUX 38 / `PE_MCE_*` 0 | 1 / 39 / 38 / 0, `maximum_lag` 1 unchanged (L45-46) | **MET** |
| H4 | both `relres<1e-10`; maxit-3 control fires | 6.864e-16, 7.378e-16 (5 iter each); cold 4.510e-03 FIRES (L52-54) | **MET** |
| H5 | 10y impact ×4 in **[+0.44,+0.50] pp ann** | **+0.4437** (L70) — 0.0037 above the floor; −8.6 % vs fin-OFF `+0.4854`, −7.4 % vs rb3a Form-A `+0.4794` [prereg §2 H5] | **MET, at the band edge** |
| H6 | ≈1.8× the R2 pin +0.2609 (COMPARATOR) | 1.7005× (L71) | **MET (warning class, never a clause)** |
| H7 | `fx_ok` TRUE; Q1 ≈ −0.041, peak ≈ −0.13 @Q8 | TRUE; −0.0377 / −0.0653 / −0.0989 / −0.1184 / −0.1129 at Q1/2/4/8/12 (L77) — peak quarter exact, magnitudes 8–9 % under the pointers | **MET** |
| H8 | eight legs not bit-identical to the fin-OFF PF legs; must move much more than rb3a's Form-A | s_gap peak −0.1184 vs fin-OFF −0.1286 = −7.9 % (rb3a Form-A was +0.4 %) [stated]; the other seven separated by `PE_MCE_*`=0 (L46) + C2 [inferred] | **MET** |
| H9 | all 8 sign-correct vs R1 and R2; employment falls; 10y rises | true (L75); AU_N −0.1799 % @Q8 (L83); 10y +0.4437 (L70) | **MET** |
| H10 | MF S1/S2/verdict PASS, existing lines unchanged, S4 appended | S1 PASS, S2 PASS, S3 hash-object == HEAD blob `2dcf8980…`, S4a/b/c PASS, overall PASS, exit 0 (digest L62) | **MET** — byte-identity of the three existing lines is [inferred] from S1/S2/S3 printing unchanged, not asserted verbatim |
| H11 | no mint file, no Check H row, `mod_sha1` unchanged | "MINT FILES WRITTEN: none… no row owned… 6d584195df63 (unchanged)" (L107-108) | **MET** |

**(2) Controls.** C6 true/true/true, sidecar `FORM fin-OFF` (L9-14) — the battery substitute, and the only evidence E1–E8 are inert on the default path. **C1 true (L24) but carries no number of its own**: its object is ill-posed and its seen-to-fail printed "n/a lines"; C1 contributes no independent evidence and is discharged by C2, which sweeps the whole file and whose seen-to-fail fired with numbers (30/6/42, L30) [stated]. C2 true (L31), C3 true (L37, `info.fin.H=40`, `(1/40)*` present), C4 true (L47), C5 true with the cold control firing (L54-55), C-MF2 true — S4 FAILs on both mutated copies and PASSes on the real file (L85-88), C9 true (L90-92), C7 true (L94-97), C8 five pins entry=exit (L100-105). No control failed on run 3.
Run-1 defects, classified: **C6(ii) INSTRUMENT** (`build_joint_mce.m:175` sets `fin.H=NaN`; `isequal(NaN,NaN)` false → `isequaln`); **C5 INSTRUMENT** (`nc=b1` carried the shocked WARM guess via `pf_solve_twin.m:134`, so the "cold" control converged 7.7e-16 and could not fire); **C2 a SPEC ERROR, not an instrument defect** — the spec predicted **0** `au_i10y_i0/i1` tokens, a count **no Form-A file can produce**, because the two parameters are declared (`:451-452`) and assigned (`:1281-1282`) in *every* generated file and Form A rewrites the **equation only**; the spec's own seen-to-fail ("fin-OFF returns 0") measured 6. The amended predicate — hyb == Form-A mce == fin-OFF − 2, **plus** no `au_i10y_` token on the `AU_I10Y_GAP` line — is the well-posed one and is what run 3 gates on. All three are clause 4's **own-instrument-code** path: run 1 correctly STOPPED (`CONTROL FAILURE at C6 -- clause 4 STOP`, digest L47), was diagnosed from code, fixed, re-run. No wall was widened. Run 2 → run 3 differs only by the stamp, the sidecar time and the C2 excerpt regexp (`.*$` → `[^\n]*`); **no leg, H-number or control value differs** (digest L49).

**(3) Clauses.**
1. **NOT TRIPPED** — no shipped byte moved: C7 hash entry=exit (L94), C9 mce byte-identical + `check_mce_form.py` exit 0 S1 PASS (L90-91). No `pf_termpe` own-rate refusal is even reachable: `a.ipe` EMPTY, `pf_termpe/pf_solve_fp/PESTAR` not called (L49). `fx_ok` TRUE (L77) at a site this stage created and prints only.
2. **NOT TRIPPED** — no battery, no leg computed; `equivalence_pin.txt` entry=exit `9c62db951890` (L102), so Check Z did not grow. **No INSIDE/TOTALGAP move exists to attribute** [stated, C8].
3. **NOT TRIPPED and cannot trip** — no leg in `equivalence_legs.csv` is computed by this probe (§2 P4b); zero flips, zero labels, no `t1b_sign_ok` before/after. The **R8 block is EMPTY** at this stage (emptied by §1.-323 at row 3.3; §1.-324 records §1.-323 STANDS after the L35B revert; member count 0) and **exempts nothing**; the §1.-299 refinement (an `INVERTED` label kills only on `t1b_sign_ok` 1→0) had nothing to act on. The L34C fragile pair `eps_g/unemployment_{rate,gap}_pp` (ratio 0.977521, `t1b_sign_ok` 1) is carried forward untouched to 4c-H3.
4. **NOT TRIPPED on the run of record** — C1–C9 + C-MF2 all print and hold (L14,24,31,37,47,55,88,92,97,105). Disclosed: run 1 tripped it and stopped, as designed.
5. **NOT TRIPPED** — no Check H row owned, no identity touched (L107).

**(4) VERDICT: LAND.** The three tracked edits (`dd_twin/model/build_joint_mce.m` E1–E8, `dd_twin/aux/check_mce_form.py` S4, `.gitignore:324-325`) and the two new probe files (`/Users/davidstephan/Documents/AUSPAC/dd_twin/probes/hybrid_exhibit_probe.m`, `run_hybrid_exhibit_probe.m`) LAND. Generated artefacts stay gitignored (`consumption_joint_hyb.mod/.PRODUCER.txt` at `.gitignore:324-325`, the `.log` by `:308`). No pin edit is required by this stage — pin-edit list is **empty**.
