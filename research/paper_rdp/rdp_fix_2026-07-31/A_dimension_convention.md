# A — Dimension convention: decision, measurement, and the exact six-site edit

**Audit item** 1 (HIGH, blocking) · **Role** dimension convention decider · **Date** 2026-07-31
**Base** `cf435f0` on `main`, tree clean at start. **Documentation pass — no model/estimation file was edited.**
**Scope discipline** No `git` operation was performed. `dynare/au_pac.mod` was not touched. `alpha_s_nfa`, `theta_nfa`, `COMFX` and `phi_pc` are untouched and out of scope.

**Evidence discipline** `[stated]` = read first-hand from a command output or file in *this* pass · `[inferred]` = a reasoned read · `[assumed-absent]` = nothing in the repo addresses it.
**Standing-lesson compliance** Every number below was re-derived in this pass from a live Dynare 7.0 compile of `dynare/au_pac.mod` (`M_.endo_nbr` / `M_.orig_endo_nbr` / `M_.aux_vars` / `M_.exo_nbr` / `M_.param_nbr` / `M_.eq_nbr`), or from a `comm` diff of the dumped `M_` name vectors. **No figure was copied from `PAPER_CONSISTENCY_AUDIT.md`, from a prior deliverable, or from another section of the paper.** Raw measurement artefacts are in this directory: `_dim_measure.txt`, `_endo_names_default.txt`, `_exo_names_default.txt`, `_param_names_default.txt`, `_endo_names_bev0.txt`, `_exo_names_bev0.txt`, `_param_names_bev0.txt`.

---

## 1. Measurement

### 1.1 Method

Seven separate MATLAB processes, run strictly **serially** (the shared `dynare/au_pac/` build directory was never contended). Each process ran `dynare au_pac.mod <flags> nograph` and then read `M_` directly. Dynare's `clear` at the start of each `dynare` call is why one config per process was used rather than a loop.

The temporary driver `dynare/dimcount_tmp.m` was deleted after the run and the **default build was recompiled last**, so `dynare/+au_pac/` is back at the production configuration and `git status` is clean apart from this deliverable directory. `[stated]`

### 1.2 The grid (all figures measured this pass)

| build | `endo_nbr` (compiled) | `orig_endo_nbr` (block-declared) | auxiliaries | `exo_nbr` | `param_nbr` | `eq_nbr` |
|---|---|---|---|---|---|---|
| **DEFAULT** (`REGIME=0`, `BEVERIDGE=2`, `COMFX=0`, `OPS=0`) | **410** | **363** | **47** | **93** | **663** | 410 |
| `-DREGIME=1` (full MCE) | 396 | 351 | 45 | 93 | 663 | 396 |
| `-DREGIME=2` (HYBRID) | 410 | 363 | 47 | 93 | 663 | 410 |
| `-DBEVERIDGE=0` | 403 | 356 | 47 | 92 | 658 | 403 |
| `-DBEVERIDGE=1` (DMP variant) | 408 | 361 | 47 | 93 | 664 | 408 |
| `-DCOMFX=1` | 411 | 364 | 47 | 93 | 665 | 411 |
| `-DREGIME=1 -DBEVERIDGE=0` | 389 | 344 | 45 | 92 | 658 | 389 |

`[stated]` — `research/paper_rdp/rdp_fix_2026-07-31/_dim_measure.txt`. The DEFAULT row was measured **twice**, in two independent processes (first run and the restore run), and returned `410 / 363 / 47 / 93 / 663 / 410` both times. `[stated]`

### 1.3 Auxiliary decomposition, default build

47 auxiliaries = **34** endogenous-lag-of-order-≥2 auxiliaries (`M_.aux_vars.type == 1`) + **13** `diff`-operator auxiliaries (`type 8` = 4, `type 9` = 9). This reproduces `dynare/au_pac.log` exactly: *"Substitution of Diff operator: added 13 auxiliary variables and equations"* and *"Substitution of endo lags >= 2: added 34 auxiliary variables and equations"*, and `au_pac.log`'s *"Found 410 equation(s)"*. `[stated]`

The auxiliaries are indices 364–410 of `M_.endo_names` (`AUX_DIFF_*`, `AUX_DIFF_LAG_*`, `AUX_ENDO_LAG_*`), so the declared block occupies 1–363 contiguously. Two of them are long PAC lag chains: `AUX_ENDO_LAG_116_1..15` and `AUX_ENDO_LAG_1079_1..15`. `[stated]`

### 1.4 What the Beveridge block actually contributes (needed for Task 4)

`comm` diff of the dumped name vectors, `DEFAULT` minus `-DBEVERIDGE=0`: `[stated]`

- **7 declared endogenous**: `v_gap`, `theta_gap`, `f_gap`, `q_gap`, `u_hat_bev`, `u_meas_bev`, `vstar_gap` — exactly the seven S07 already lists. (363 − 356 = 7. ✓)
- **1 exogenous**: `eps_v`. (93 − 92 = 1. ✓)
- **5 parameters**: `xi_match`, `kappa_buf`, `bev_slope`, `kappa_theta`, `b_fill_n`. (663 − 658 = 5. ✓)
- **0 auxiliaries**: 47 both with and without the block (the `AUX_ENDO_LAG_*` names differ only by preprocessor renumbering).

**Secondary finding, S07:** Table `tab:beveridge` (S07:616–636) lists **seven** rows, but only **five** of them are declared model parameters at the shipped `BEVERIDGE=2`. `rho_v` is **not** in `M_.param_names` under `BEVERIDGE=0`, `=1` or `=2` — verified by `grep -cx rho_v` against both dumps, count 0. `[stated]` It is an estimation-side reference for the variant-1 (DMP) specification, which the table's own Description column says. `sigma(eps_v)` is a shock standard deviation, not a parameter. The corrected S07 sentence below says "5 of the 663 parameters" and names them, so it does not contradict the table; a reader who counts table rows and gets 7 is reconciled by the parenthetical. **No table edit is required and none is proposed.**

### 1.5 Where 405 / 657 / "359 + 46" came from

- `359 + 46 = 405` **exactly**. `[stated]` The S11 decomposition therefore reconciles arithmetically with the stale headline it sits under, but with neither measured addend (363 and 47). This is the signature of a decomposition **back-fitted to a stale headline** rather than measured. `[inferred, high confidence]`
- `359` also appears independently at `S01_intro.tex:232` ("approximately 359 equations") and as a source comment at `appendix/B_equations.tex:6` ("~359 equations across 13 blocks"), so the addend was most likely lifted from the Appendix-B equation-listing target. `[inferred]`
- `405` and `657` are not reproduced by **any** of the seven builds in §1.2, in any combination of the four macro switches, under any of the three counting conventions. `[stated]` They are legacy vintages; `MEMORY.md` records `405/92/668` at the 2026-07-09 paper-alignment rewrite and `params=657 not 668` at the 2026-07-20 RDP rewrite, i.e. the published triple is a **chimera of three different vintages** (an endogenous count from July 9, a shock count from July 28, a parameter count from July 20). `[inferred — MEMORY is not an authoritative source and is cited only to explain provenance, not to establish a number]`

### 1.6 New finding not in the audit: the endogenous count is regime-dependent

`PAPER_CONSISTENCY_AUDIT.md` §A.1 measured only the default build and correctly stated that `663` holds in all three regimes. It did **not** measure the endogenous count by regime. Measured here: `[stated]`

- `exo_nbr = 93` and `param_nbr = 663` are **invariant** across `REGIME` 0/1/2. ✓
- `endo_nbr` is **not**: 410 under `REGIME=0` and `REGIME=2`, but **396** under `REGIME=1` (declared 363 → 351; auxiliaries 47 → 45), because the belief-VAR recursion objects are preprocessed out when every PV object becomes a forward jumper.

**Consequence for the fix.** The construction *"a fully gated, three-regime gap system with N endogenous variables"* (S01:36) and *"closes in a pure gap-deviation system with N endogenous variables"* (S12:25) is malformed for **every** N under **every** convention, because no single endogenous count covers all three regimes. This is not an argument for one convention over another — block-declared moves too (363 vs 351) — it is an argument that **the build must be named once, in the text**. The edits below do that.

### 1.7 Peer convention (Task 2 input)

- **FR-BDF** (`references/FR-BDF.pdf` = `references/wp736.pdf`, p. 291 of the extracted text): *"a large-scale model for France, which contains detailed behavioral equations as well as a detailed accounting framework (**around 400 equations in total**)"*. `[stated]` An approximate, as-written **equation** count. No parameter count and no shock count is published.
- **ECB-MC** (`references/ecb-mc.pdf`), **ECB-BASE** (`references/ecb-base.pdf`), **ECB-(RE)BASE** (`references/ecb-re-base.pdf`): searched the extracted text for headline size statements (`around/about/approximately N`, `N equations`, `N variables`, `number of equations/variables`). **No headline dimension triple, and no model-size figure of the AUSPAC kind, was found in any of the three.** `[assumed-absent]`
- **PEER-B** (`references/peerb.pdf`): counts *key* equations discussed in the paper (20), not model dimensions. `[stated]`

**Comparability does not discriminate.** 410 and 363 both sit at "around 400", and no peer publishes a parameter count at all. Comparability therefore places no constraint on the choice; reproducibility and honesty decide it.

---

## 2. Decision

> ### **Publish the compiled totals of the default production build: 410 / 93 / 663.**
> **Convention, stated in the text:** *the dimensions Dynare compiles and solves — literally `M_.endo_nbr`, `M_.exo_nbr` and `M_.param_nbr` after `dynare au_pac.mod` with no flags (`REGIME=0`, `BEVERIDGE=2`, `COMFX=0`, `OPS=0`)*. Give the 363 + 47 decomposition **once**, in S11, and name the build **once**, in S02.

I searched for a reason not to recommend the compiled totals and did not find one. The three candidate conventions:

| | reproducible by a reader? | honest about state? | peer-comparable? |
|---|---|---|---|
| **compiled (410)** | **yes — one command, one field, no arithmetic** | **yes — every one of the 47 auxiliaries is a state in the transition matrix Appendix F reports the spectrum of** | tie (both round to FR-BDF's "around 400") |
| block-declared (363) | only via `M_.orig_endo_nbr`, a field a reader must know exists and must know excludes auxiliaries | **no** — hides 47 states, including two 15-quarter PAC lag chains | tie |
| declared + stated auxiliaries (363 + 47) | yes, but requires two numbers and an addition | yes | tie |

**Why compiled wins on reproducibility.** A reader checks `410 / 93 / 663` by running the model file the paper ships and printing three scalars. There is no convention to reconstruct, no field to know about, and nothing to add up.

**Why the third option is specifically rejected as the *headline*.** It is the convention the paper already nominally uses at S11 — and it is exactly the one that failed. Requiring the author to maintain two addends that must sum to a third published figure is what produced `359 + 46 = 405`: a sum that is internally consistent and externally wrong. A convention whose failure mode is *self-consistent* is the worst available choice for a number that has now drifted at least twice. The decomposition is still worth publishing (it is informative, and it tells a reader why 410 > the ~363 equations Appendix B lists), but it must be **derived from** the headline, not the source of it. Hence: headline 410 in five places, decomposition in one.

**Why honesty also points at 410.** Appendix F publishes the eigenvalue spectrum of the transition matrix (`app:solution:eigenvalues`), and that matrix is 410 × 410 in the default build. A reader given 363 and then given a spectrum cannot reconcile the two.

**The one real cost, and how the edits pay it.** 410 is not regime-invariant (§1.6). The edits absorb this by naming the default production build in S02 and stating the 396 figure for full MCE there, so the paper is never asserting a regime-free endogenous count. The shock and parameter counts *are* regime-invariant and need no qualifier.

---

## 3. The edits — one derivation, six sites

All six sites carry the **same** derivation from §1.2's DEFAULT row. Line numbers are as read this pass from `cf435f0`; the `old` blocks are verbatim.

### 3.1 `documentation/rdp/main.tex:17–18` (abstract)

Two numerals only. The abstract's design budget (~100 words, 5 sentences) is unchanged; no qualifier is added here — the convention is stated in S02, which is where a reader who wants to check it will go.

**old**
```latex
built in the FR-BDF/ECB-MC tradition, with 405 endogenous variables, 93 shocks, and
657 parameters.
```
**new**
```latex
built in the FR-BDF/ECB-MC tradition, with 410 endogenous variables, 93 shocks, and
663 parameters.
```

### 3.2 `documentation/rdp/sections/S01_intro.tex:36–37`

Also repairs the malformed "three-regime system with N endogenous variables" construction (§1.6) by attaching the count to the build rather than to the three-regime system.

**old**
```latex
it.  The resulting model is a fully gated, three-regime gap system with 405 endogenous
variables, 93 exogenous shocks and 657 parameters, carrying no numerical steady-state solve
```
**new**
```latex
it.  The resulting model is a fully gated, three-regime gap system whose default production
build compiles to 410 endogenous variables, 93 exogenous shocks and 663 parameters, carrying
no numerical steady-state solve
```
Line 38 (`and achieving static-residual precision of $4.4\times10^{-16}$.`) is unchanged.

### 3.3 `documentation/rdp/sections/S02_overview.tex:286–287` — the site that states the convention

**old**
```latex
The compiled model has \textbf{405 endogenous variables}, \textbf{93 exogenous shocks}, and
\textbf{657 parameters}.  The ninety-third shock, $\varepsilon^{u}_{meas}$, is the residual of the
```
**new**
```latex
The default production build (\texttt{REGIME=0}, \texttt{BEVERIDGE=2}, \texttt{COMFX=0},
\texttt{OPS=0}) compiles to \textbf{410 endogenous variables}, \textbf{93 exogenous shocks},
and \textbf{663 parameters}.  Throughout this paper, dimensions are the \emph{compiled}
dimensions Dynare solves: exactly \texttt{M\_.endo\_nbr}, \texttt{M\_.exo\_nbr} and
\texttt{M\_.param\_nbr} after \texttt{dynare au\_pac.mod} with no macro flags.  Of the 410
endogenous variables, 363 are declared in \texttt{au\_pac.mod} and 47 are auxiliaries the
preprocessor generates (34 for endogenous lags of order two or more, 13 for \texttt{diff}
operators); the auxiliaries are genuine states and enter the transition matrix whose spectrum
Appendix~\ref{app:solution} reports.  The shock and parameter counts are invariant across the
three expectation regimes; the endogenous count is not, because the belief-VAR recursions are
preprocessed out under full MCE, where the same file compiles to 396 endogenous variables.
The ninety-third shock, $\varepsilon^{u}_{meas}$, is the residual of the
```
`\ref{app:solution}` is the label at `appendix/F_solution.tex:11`; verified to exist. `[stated]`

The following sentence (S02:288–290, the `eps_u_meas` inertness claim) and the declared-but-unused-parameter sentence (S02:290–293) are **unchanged and out of scope**. *Optional strengthening, offered not required:* the vague *"A substantial minority of the declared parameters are declared-but-unused"* can be made checkable — the preprocessor reports **91** unused parameters on the default build (`au_pac.log` `WARNING: Parameter(s) ... not used in the model`, tokenised and counted this pass; 91 of 663 = 13.7 %). `[stated]` If the author wants the number, the phrase becomes *"Ninety-one of the 663 declared parameters are declared-but-unused"*. Flagging only; **not part of the item-1 fix**.

### 3.4 `documentation/rdp/sections/S07_labour.tex:673–674` — Task 4, the self-inconsistency

The current sentence claims the block "disturbs" none of the triple. It disturbs all three: at the shipped `BEVERIDGE=2` default the block **is inside** the published counts (7 endogenous, `eps_v`, 5 parameters — §1.4). What it genuinely does not disturb is the *dynamics*, because it is recursive at the shipped knob values. The corrected sentence says that, and states the excised counterfactual so a reader can check the claim.

**old**
```latex
and the parameters in Table~\ref{tab:beveridge}; none disturbs the 405/93/657 core
dimensions because the block is recursive.
```
**new**
```latex
and the parameters in Table~\ref{tab:beveridge}.  Because \texttt{BEVERIDGE=2} is the shipped
default, these objects are \emph{inside} the published 410/93/663 dimensions: they supply 7 of
the 363 declared endogenous variables, 1 of the 93 shocks ($\varepsilon^{v}$), and 5 of the 663
parameters ($\xi_{match}$, $\kappa_{buf}$, $b_{ev,slope}$, $\kappa_{\theta}$, $b_{fill,n}$;
$\rho_{v}$ in Table~\ref{tab:beveridge} is the variant-1 reference and is not declared at
\texttt{BEVERIDGE=2}).  Compiling with \texttt{-DBEVERIDGE=0} excises them and yields
403/92/658.  What the block leaves undisturbed is the \emph{dynamics}: it is recursive at the
shipped knob values ($\kappa_{\theta} = b_{fill,n} = 0$), so every impulse response reported in
this paper is bit-identical to the pre-block model.
```

### 3.5 `documentation/rdp/sections/S11_properties.tex:151–153` — the decomposition sentence

**old**
```latex
The dimensions of the live model are $\mathbf{405}$ declared endogenous variables
(359 block-declared plus 46 Dynare auxiliaries), $\mathbf{93}$ exogenous shocks, and
$\mathbf{657}$ parameters.
```
**new**
```latex
The dimensions of the live model are $\mathbf{410}$ compiled endogenous variables
(363 declared in \texttt{au\_pac.mod} plus 47 preprocessor auxiliaries --- 34 endogenous-lag
and 13 \texttt{diff}-operator), $\mathbf{93}$ exogenous shocks, and $\mathbf{663}$ parameters,
read as \texttt{M\_.endo\_nbr}, \texttt{M\_.exo\_nbr} and \texttt{M\_.param\_nbr} on the
default production build.
```
Note the deliberate change of noun: `405 **declared** endogenous variables (359 block-declared plus 46 auxiliaries)` was self-contradictory even before the numbers were wrong — a total described as "declared" cannot include auxiliaries. The replacement says "compiled".

### 3.6 `documentation/rdp/sections/S12_conclusion.tex:4–5` (source comment) and `:25–26` (body)

**old (comment)**
```latex
%% Dimensions: 405 endogenous / 93 exogenous / 657 parameters (2026-07-28: exogenous 92->93,
%% the eps_u_meas measurement-equation residual; parameter count corrected to the body text)
```
**new (comment)**
```latex
%% Dimensions: 410 compiled endogenous (363 declared + 47 preprocessor auxiliaries) /
%% 93 exogenous / 663 parameters. CONVENTION: compiled totals from M_ on the DEFAULT
%% production build (REGIME=0, BEVERIDGE=2, COMFX=0, OPS=0); measured 2026-07-31.
%% Do NOT hand-edit these: regenerate with dynare/aux/print_dims.sh (Tier-3 Leg F guards them).
```

**old (body)**
```latex
with no single-sector European counterpart --- closes in a pure gap-deviation system with 405
endogenous variables, 93 exogenous shocks, and 657 parameters, carrying no numerical
```
**new (body)**
```latex
with no single-sector European counterpart --- closes in a pure gap-deviation system that
compiles to 410 endogenous variables, 93 exogenous shocks, and 663 parameters, carrying no
numerical
```
`S12:27`'s Blanchard–Kahn-in-all-three-regimes claim is **audit item 21**, not item 1, and is deliberately left alone here.

### 3.7 Post-edit acceptance check (mechanical, no compile)

```
grep -rn --include='*.tex' -E '\b405\b|\b657\b|\b359\b|\b46 Dynare\b' documentation/rdp
```
Measured **now**, before any edit, that grep returns exactly: `[stated]`

- `\b405\b` — **7 rows, every one of them a dimension site** (`main.tex:17`, `S01:36`, `S02:286`, `S07:673`, `S11:151`, `S12:4`, `S12:25`). Zero legitimate hits.
- `\b657\b` — **7 rows, every one of them a dimension site** (`main.tex:18`, `S01:37`, `S02:287`, `S07:673`, `S11:153`, `S12:4`, `S12:26`). Zero legitimate hits.
- `\b359\b` — **4 rows**: `S11:152` and the two of §3.8 (`S01:232`, `B_equations.tex:6`), plus exactly **one legitimate hit**, `tables/tab_est_vaprice.tex:31` ($R^{2}_{SR} = 0.359$; the leading `0.` still opens a word boundary).
- `46 Dynare` — 1 row, `S11:152`.

**Acceptance:** after the six edits, `\b405\b` and `\b657\b` must return **zero** rows, `46 Dynare` must return zero rows, and `\b359\b` must return **one** row (`tab_est_vaprice.tex:31`) if §3.8 is also actioned, or three rows if §3.8 is deferred.

### 3.8 Two related sites — flagged, NOT fixed here

Same `359` provenance, but they are **equation-listing** counts, not the dimension triple, and fixing them needs a measurement I did not make.

- `sections/S01_intro.tex:232`: *"Appendix~B, ECB-MC pattern adapted to approximately 359 equations"*.
- `appendix/B_equations.tex:6` (source comment): *"~359 equations across 13 blocks"*.

The block-declared system is square at **363** equations (`orig_endo_nbr` = 363, and `eq_nbr` = `endo_nbr` in every build measured — §1.2). `[stated]` But Appendix B does **not** enumerate all 363: a crude count of equation environments across `appendix/B_parts/B00–B12` returns **322**, and that count is unreliable because `align` blocks hold several numbered equations each. `[stated for the 322; the inference that Appendix B is incomplete is [inferred]]` I therefore do **not** propose substituting 363 — that would assert a completeness Appendix B may not have (cf. audit item 9, where Appendix C's completeness claim is false).

**Recommended minimal safe edit, for the principal to accept or defer:** drop the count rather than restate it — `(Appendix~B, ECB-MC pattern adapted to the AU block structure)`. A genuine count of Appendix B is a separate, small task and is **not delivered by this pass**.

`appendix/B_equations.tex:75` (*"AR shock processes for all 93 exogenous variables"*) is **correct** as it stands and needs no edit. `[stated]`

---

## 4. Durable guard — specified, not built

Two artefacts. Neither is written by this pass.

### 4.1 `dynare/aux/print_dims.sh` + `dynare/aux/print_dims.m` — the author-facing generator

`print_dims.m` is a **one-config** script (Dynare's `clear` at the top of every `dynare` call makes a loop unusable — this is the concrete failure I hit and worked around this pass): reads flags from `$DIMFLAGS`, compiles, appends one row of `endo_nbr / orig_endo_nbr / numel(aux_vars) / exo_nbr / param_nbr / eq_nbr` plus the `aux_vars.type` histogram.

`print_dims.sh` drives it once per config — DEFAULT, `-DREGIME=1`, `-DREGIME=2`, `-DBEVERIDGE=0` — **serially** (one MATLAB process at a time; the shared `dynare/au_pac/` build directory makes concurrency unsafe), then:

1. writes `dynare/aux/dims_pin.txt`: the grid of §1.2 plus a `TRIPLE=410/93/663` line and the aux decomposition;
2. writes `dynare/aux/dims_fragment.tex`: the **ready-to-paste** S11 sentence with the measured numbers already substituted, so the author never retypes a digit;
3. **finishes by recompiling the DEFAULT build**, leaving `dynare/+au_pac/` in the production configuration (do not omit this — I had to do it by hand).

`dims_pin.txt` must be **force-added** past `.gitignore`'s `*.txt` rule, exactly as Leg D's `kappa_w` cache is.

### 4.2 Tier-3 **Leg F** in `dynare/aux/check_tier3_sync.sh` — the drift gate

Follows the Leg D / Leg E pattern already in the script: `AUSPAC_LEGF=0` skips, `log_ok` / `log_fail`, elapsed time into `check_tier3_report.txt`.

- **F1 — paper-side grep, 0 s, no compile.** Fails if `grep -rn --include='*.tex' -E '\b405\b|\b657\b' documentation/rdp` returns anything (retired triple resurfacing), **and** fails if the literal strings `410`, `93` and `663` are not each present at the six sites of §3. Cheap enough to run unconditionally. This is the leg that actually catches the failure mode we have: a correction landing on one surface and not the other five.
- **F2 — model-side pin, one Dynare compile (~15 s).** Recompiles the DEFAULT build, reads `M_`, compares `endo_nbr / orig_endo_nbr / exo_nbr / param_nbr` against `dims_pin.txt`. FAIL on any drift, with the message naming the moved field and instructing the author to run `print_dims.sh` and re-propagate to all six sites. Marginal cost is small — Leg A already runs six compiles.

**Why both legs.** F2 alone catches the model moving; F1 alone catches the paper going stale against a still-correct pin. The failure that produced item 1 was **F1's**: the model moved on 2026-07-28 (`eps_u_meas`, 92 → 93), one site was updated, the other five were not, and the triple became a chimera of three vintages. A model-side pin would have passed throughout.

**Suggested wording for the FAIL message** (so the next author cannot patch one site): *"Dimension drift: the triple changed. Do NOT patch a single site. Run `dynare/aux/print_dims.sh`, then propagate the new triple to all six sites listed in `research/paper_rdp/rdp_fix_2026-07-31/A_dimension_convention.md` §3."*

---

## 5. Residual risks and what is explicitly not resolved

1. **Appendix B's equation count** (§3.8) is a live, unmeasured inconsistency. Flagged, not fixed.
2. **`eq_nbr == endo_nbr` in every build measured** `[stated]`, so I treat "declared equations" and "declared endogenous variables" as the same 363. That is right for a square Dynare model and I verified the equality in all seven builds, but it is an identification of two nouns, not a direct count of `equations;`-block entries in the `.mod`. `[inferred]`
3. **The `-DBEVERIDGE=1` parameter count is 664**, one *more* than the shipped `BEVERIDGE=2`'s 663. Measured `[stated]`; I did not decompose which parameter differs, and no paper claim depends on it. Noted so a future reader does not mistake it for an error.
4. **Nothing here touches** `alpha_s_nfa`, `theta_nfa`, `COMFX`, `phi_pc`, any IRF, any gate, or any parameter value. The tree is clean apart from this directory.
