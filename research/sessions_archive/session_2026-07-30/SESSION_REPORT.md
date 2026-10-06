# Session report — 2026-07-30
## `au_pac.mod:3141`'s claim, and the locus of the M7 FEER over-response

Repo: `/Users/davidstephan/Documents/AUSPAC`. HEAD `66d4aed` on `main`, **unchanged**.
**Tree left DIRTY. No commit, no push, no stash, no branch, no `git add`.** See §7.

Role: **final verifier**. Deliverables audited: `A_3141_claim_audit.md` (claim audit),
`B_theta_nfa_vs_alpha_s_nfa.md` (locus settlement), both in this directory. Predecessor:
`research/sessions_archive/session_2026-07-29/A_m7_comparator_provenance.md`, the audit that produced the two
questions closed here.

Evidence discipline throughout: **[stated]** = read directly from code, a git object, an on-disk
gate report, or a command run in this session; **[inferred]** = a reasonable read of what is there;
**[assumed-absent]** = flagged because nothing addresses it.

**Standing lesson applied.** On 2026-07-27 a comparator was found wrong by 4×; on 2026-07-29 the M7
"9.2 σ" was withdrawn as object-mismatched, and its replacement `0.200` turned out to be rejected by
the register's own comparator too. Accordingly **every number in this report was re-derived by the
final verifier from primary artefacts** — the four on-disk gate reports, `git diff`, comment-stripped
file comparison, the built PDF's extracted text, and first-principles arithmetic — **not read out of
the prior agents' prose.** Two things were caught this way and are recorded in §5.

---

## 1. What the `:3141` comment actually claimed, and whether each part survived

The comment is the trailing annotation on `+ eps_s;` closing the **`PVMODE_iuip==1`** (`@#else`)
branch of `[name='s_gap']` — the branch compiled under REGIME=1 (full MCE) and REGIME=2 (Hybrid).
Its final two sentences carried three separable claims. `[stated]`

### Claim (i) — "`rho_s` … is load-bearing for the full-MCE BK gate" → **FALSE, on both nouns**

**Measured, not argued.** Two scratch model files were built: a **control** (a copy of the file) and
a **test** differing by exactly one line — `rho_s * s_gap(-1)` added to the `@#else` branch. I
verified both facts myself rather than accepting them: `[stated]`

- comment-stripping the control and `HEAD:dynare/au_pac.mod` yields **byte-identical** text (`diff`
  empty, not merely "no substantive difference"), so the control is a valid baseline;
- comment-stripping control against test yields a **single-line diff at `L3137`**, and that line is
  the `@#else` branch (identified structurally: it is the branch that carries *no* `rho_s`).

| gate | control | test (`rho_s` restored) | band | verdict |
|---|---|---|---|---|
| full-MCE (REGIME=1) | `2.216785` | **`2.216783`** | `2.221267` | **both PASS**, `explosive 11 / nsfwrd 11` in both |
| HYBRID (REGIME=2) | `1.087599` | **`1.089274`** | `1.088043` | control PASS; **test FAIL, `eig=0`, other 7 predicates all `=1`** |

The Blanchard–Kahn *condition itself* (`n_exp == nfwd`) holds in both regimes in both builds, and the
full-MCE binding eigenvalue moves **down**. So the claim is false about the **mechanism** (it is an
eigenvalue *band*, not determinacy) and false about the **regime** (it is HYBRID, not full-MCE).
`[stated]`

What does fail is the HYBRID band, by `(1.089274 − 1.088043)/1.088043 = **0.113 %**`. I confirmed the
"59 % consumed" characterisation analytically from `check_bk.m:89`: `eig_band = max(1./disc)·(1+1e-3)`
with `beta_uip = 0.92` gives an analytic root `1/0.92 = 1.086956522` and a band of `1.088043478`,
total headroom `0.001086957`; the committed `1.087599179` sits `0.000642657` above the analytic root
= **59.1 %** of that headroom. `[stated]` The band is a *tight* bound, not a loose sanity check.

The comment's **amplification sub-claim is TRUE and stands**: HYBRID `s_gap` peak `−0.6093 → −2.1475`
(**3.52×**), full-MCE `−0.5940 → −1.9675` (**3.31×**) — against the naive `1/(1−rho_s) = 4.44×`.
Both stay inside the gate's own `|s_gap| < 5 %` bound, which is exactly why `eig` and not `irf` is
the predicate that trips. `[stated]` The 2026-06-09 evidentiary root for the original deletion (a
`−8 %` full-MCE `s_gap`) is **stale**: it was measured at `alpha_s_uip = 0.15`, which is now `0.0185`
(8.1× smaller), and today's measured figure is `−1.97 %`. `[stated]`

### Claim (ii) — "do NOT restore symmetry by adding `rho_s` back" → **SURVIVES, operationally**

A committed gate genuinely fails. The prohibition stands; only its **citation** changes. `[stated]`

### Claim (iii) — the smaller cumulative response "is by design" → **TRUE but OVER-SCOPED**

The supporting derivation (`M6_diagnosis.md` §5.3) is `beta_s_tot`-specific on all three of its
grounds. Written in leg-neutral language, it had been read as also ratifying the `alpha_s_nfa` FEER
leg's asymmetry. The two legs differ **in kind**: `pcom_gap` is a stationary transitory gap, so the
branch difference there is a difference in *response profile*; `nfa_gdp(-1) − nfa_bar(-1)` is a
near-I(1) stock, so the branch difference there is a difference in *long-run level gain*
(`0.889` vs `0.200` pp/pp). Nobody selected `0.889` — it is the quotient of two independently
calibrated numbers, and `alpha_s_nfa = 0.002` was never swept. `[stated]` That asymmetry is an
**open question, not a design**.

### The claim that matters most: **none of the three ever bore on FIX-A**

FIX-A edits only the **`PVMODE_iuip==0`** branch. That branch is **excised by the preprocessor** in
the two regimes this comment governs. Claim (i) is false *and irrelevant*; claim (ii) prohibits an
edit FIX-A does not make (FIX-A adds `rho_s` nowhere); claim (iii) is about `beta_s_tot`'s response
profile, not `alpha_s_nfa`'s level elasticity. `[stated]`
**The comment was never a blocker — but clearing an obstacle authorises nothing.**

---

## 2. What the locus analysis concluded, and why

**Question:** is the medium-horizon commodity→RER over-response located at `theta_nfa` or at
`alpha_s_nfa`? **Answer: `alpha_s_nfa`. `theta_nfa` is decisively refuted — in both directions.**

The gain is `G_FEER = (w_x_res·w_x − φ_fo·w_qn_m)·(1/θ_nfa)·(α_s_nfa/(1−ρ_s))·100 = 0.8116`, so
`G_FEER ∝ 1/theta_nfa`. Every empirical route B tested pulls `theta_nfa` **down** — accounting-identity
drag `0.0141` (se `0.0010`); structural regression `0.0153` (se `0.0060`, **+5.8 σ** from `0.05`);
model-consistent gap-NLS `0.0130` (se `0.0011`); SSR at `0.05` is 8.0–8.7× the profile minimum across
all three smoothings. `[stated, from B]` Moving `theta_nfa` toward its measured value therefore makes
the symptom **worse** (`G_FEER 0.8116 → 3.1214`, a 3.85× increase). I verified that proportionality
arithmetically: `0.8116 × (0.05/0.0130) = 3.1215`. `[stated]` `theta_nfa` is also not BK-binding in
any regime.

Two further points make the refutation robust rather than merely directional. **(a)** `theta_nfa`'s
*behavioural* content is not identified at all — NFA/GDP is a unit root on every ADF spec tested and
a Bohn test finds no current-account response to the lagged NIIP; only its *accounting* counterpart
(the nominal-GDP denominator drag) is identified. **(b)** "Both mis-set" is also true, but the two
**compound rather than offset**: correcting `theta_nfa` toward the data makes the required
`alpha_s_nfa` correction ~4× *larger*. `[stated, from B]`

`alpha_s_nfa` is the only lever that reduces the over-response and the only one with a contained
blast radius — one equation, versus `theta_nfa`'s re-scaling of the entire permanent-ToT `nfa_bar*`
anchor (`−16.52 → −63.54` at the data value). `[stated, from B]`

A **structural critique survives independent of the locus finding**: the channel routes an I(1)
NIIP/GDP stock through a stationary gap via a hand-set reversion rate doing double duty as
stationarity device and gain — the same error class already fixed for commodity prices
(`project_commodity_trend_rearchitecture`). That is a critique of the **channel**, not a
reassignment of the locus. `[inferred]`

**The locus finding does not authorise FIX-A.** FIX-A's `0.200` remains rejected by the register's
own C1 comparator (`t = +3.41 / +3.45`), and B's units correction removed the last comparator that
had cleared it (§3 below).

---

## 3. What was corrected

| # | surface | what changed | class |
|---|---|---|---|
| 1 | `dynare/au_pac.mod` `:3159` (`s_gap` `@#else` branch) | claim (i) replaced with the measured result; claim (iii) scoped to `beta_s_tot`; explicit note that FIX-A edits a branch excised here | **comment only** |
| 2 | `dynare/au_pac.mod` `:1446`/`:1452` | `nfa_reval` unit-class question flagged; `theta_nfa` recorded **CLOSED-BY-OMISSION, not by decision**, with the three refuting routes | **comment only** |
| 3 | `dynare/check_bk.m` | HYBRID band recorded as a **tight** bound (59.1 % consumed) | comment only |
| 4 | `documentation/rdp/sections/S09_trade.tex` | (a) `rho_s`/BK claim corrected; (b) `11.4–15.0×` withdrawn → `2.5×–15×`; (c) "commensurate object" over-claim retracted | published text |
| 5 | `documentation/rdp/sections/S11_properties.tex` | (b) and (c) as above | published text |
| 6 | `research/MODEL_HISTORY_AND_FINDINGS.md:962` | corrected outright | record |
| 7 | `research/blocks/trade_fx/m6_2026-07-26/{SESSION_REPORT,M6_diagnosis}.md` | **annotated**, not rewritten — dated `[†]` pointers, left as historical record | record |
| 8 | `research/open project issues.md` | new **§5.35** (claim) and **§5.36** (locus); §5.33 F7's "passes on every object-consistent comparator" corrected; header banners refreshed | register |

**The correction states the measured result, not a softened version of the old claim.** The old text
asserted a *determinacy* constraint in *full MCE*. The replacement asserts an *eigenvalue-band*
constraint in *HYBRID*, names the failing predicate (`eig`, 1 of 8), quantifies the exceedance
(0.11 %), records that the band is 59 % consumed, and states explicitly that **full-MCE BK passes**.
It does not hedge the old claim; it reverses it and keeps only the operational conclusion. `[stated]`

### The F7 trap's second horn, falsified

B's finding (B8) is that §5.33 F8's direct NIIP→RER comparator has a **4× units mismatch**: the
model's `nfa_gdp` accumulates flow legs that are shares of **quarterly** GDP with no `/4` bridge,
while the comparator regressed RER on NFA/**annual** GDP. In commensurate units the committed
`0.889` is rejected at `t = +16.7` (not `+3.90`) and **FIX-A's `0.200` at `t = +2.99`** (not accepted
at `+0.63`). `[stated, from B]` **There is now no comparator in the repo under which `0.200`
clears.** B's own robustness check is honest about its limits: the quarterly re-run does not rescale
coherently across specifications — (a)/(b)/(e) rescale at ≈4.0×, but (c) rescales only 1.36× while
its HAC s.e. scales 4.19×, and (d) flips sign — so the implied target is reported as a **range**
(~1.1×10⁻⁴ quarterly route to 3.8×10⁻⁵ annual route, a 2.95× spread), not a point. The headline is
robust to the choice either way. `[stated, from B]`

---

## 4. What did NOT change, and why

**No parameter, no equation, no declaration.** `git diff -- dynare/au_pac.mod` is `+28 / −6`, **all
comment lines**. Proof rather than assertion, stated at the precision actually measured: strip every
`//` comment from the working file and from `HEAD:dynare/au_pac.mod` and the two differ by **exactly
22 blank lines and nothing else** — the lines where new comment text was added. Drop the blank lines
and `cmp` reports the two **byte-identical**. (The looser phrasing "comment-stripping yields
byte-identical text" would have been an overstatement; the blank-line residue is real and is stated
rather than glossed.) `[stated]`

`alpha_s_nfa = 0.002` (`:1475`), `theta_nfa = 0.05` (`:1452`), `nfa_reval = 0.45` (`:1446`) — all
unchanged, all re-grepped. Every do-not-re-litigate value re-checked and unmoved: `theta_cost = 0`,
`lambda_hyst = 0`, `kappa_nfa = 0.00`, `lambda_rw_lvl = 0.055`, `b_fill_n = 0.00`,
`a_to_stamp = 1.50`, `kappa_w = 351.7`, `sigma_q = 0.0042`, `beta_s_tot = 0.0003`, `alpha_c_r = 0`,
`alpha_s_pi = 0.01`, `b_sr_pm = 0.5494`, `@#define COMFX = 0`. **No closed item moved.** `[stated]`

**Why nothing landed**, in the adjudicator's order:
1. **The comparator target has a live 4× unit-class question.** B8 identifies the mismatch but could
   not adjudicate it — a dedicated FX-revaluation regression gave `t = +1.46`, `R² = 0.044`, too weak
   to settle which class `nfa_reval = 0.45` belongs to. Landing a value calibrated against an
   unadjudicated unit class is the exact failure mode of the last two sessions. `[stated]`
2. **`G_FEER` is not the object the window comparator tests.** It is a product of six calibrated,
   unestimated parameters; a test of the commodity→RER window elasticity is not a test of the
   NIIP→RER level elasticity.
3. **`theta_nfa = 0.05` is now a known-rejected value.** Landing `alpha_s_nfa = 0.200` today would
   silently price in `theta_nfa = 0.05` — rejected at 5.8 σ in the direction that would make the
   required `alpha_s_nfa` smaller still. The internally coherent pair
   `(theta_nfa = 0.0130, alpha_s_nfa = 0.000117)` exists and is measured, but it is a **two-parameter
   structural decision**, not a digit change.

**Four-leg Tier-3 is NOT load-bearing at commit time** — no live equation or parameter changed. ⚠ But
note an operational trap: `dynare/aux/check_tier3_sync.sh:49–50` **aborts on a dirty `au_pac.mod`**
(`git diff --quiet -- dynare/au_pac.mod`). It cannot be run *before* the comment commit lands; run it
after, or accept the abort knowingly. `[stated]`

---

## 5. Verification performed by the final verifier, including two things caught

**All four gates re-measured, serially, one Dynare invocation at a time.** `[stated]`

| gate | value | band | source |
|---|---|---|---|
| VAR | `1.000000` | `≤ 1+1e-6` | **fresh `check_bk_var` run this pass**, `nonmon_ok = 1` over six shocks |
| HYBRID | `1.087599` | `≤ 1.088043` | claim-audit **control** build (code byte-identical to HEAD) |
| full-MCE | `2.216785` | `≤ 2.221267` | claim-audit **control** build |
| GN identity | `1.11e-16` | `< 1e-14` | **fresh `check_gn_residuals` run this pass**, from the repo root |

**RDP.** Rebuilt (197 pp). Latest build log has **zero** case-insensitive `undefined` hits; the built
PDF's extracted text has **zero** `??`. Both corrected passages render. `[stated]`

**Abstract — verified, not assumed.** It publishes two FEER-sensitive figures, *"lifts the output gap
by 0.246 per cent at Q39 while appreciating the Australian dollar by 4.2 per cent."* The fresh
`check_bk_var` run reproduced `eps_pcom → yhat_au +0.246 % @Q39` and `eps_pcom → s_gap −4.211 % @Q13`
**exactly**. No published number changed this cycle, because no parameter did. Had FIX-A landed, the
`s_gap` peak would have moved to `−1.947 % @Q9` and the abstract would have gone stale. `[stated]`

**Withdrawn-figure sweep.** Every remaining occurrence of `9.2` and `11.4–15.0×` on a tracked surface
is either (a) an explicit withdrawal statement, (b) struck-through text retained for traceability,
(c) the legitimate range endpoint `t ∈ [+2.6, +9.2]`, or (d) unrelated (`11.42 %/q` fuel shock,
`rho_LB` t = 11.4, section numbers `11.4`, `+9.2 %` in an unrelated `sigma_q` table). **No live
assertion of either withdrawn figure remains** in the RDP or the register. `[stated]`

### Caught #1 — a second, uncorrected copy of the falsified object-identity warning

`§5.33 F11` falsified the register's object-identity warning; the 2026-07-29 pass corrected the copy
at **§5.29** but a **second copy in §4.3 was missed** and was still asserting, live and unqualified,
that `0.0673 / 0.0513` is "Q8–Q16 RER *gap* per contemporaneous commodity *gap*" and that "**Only**
the second is comparable to the model's `apprec_h/pcom_gap_h`". Both halves are the exact claim
F11 disproved. **Corrected in place this pass**, with the original struck through. `[stated]`

### Caught #2 — mixed denominators in the new `check_bk.m` note

The note added this pass read "displaces the beta_uip jumper root by as little as +0.154 % (0.11 %
beyond the remaining 40.9 %)". The `59.1 %`/`40.9 %` figures are shares **of headroom**; the
`0.154 %`/`0.11 %` figures are fractions **of the eigenvalue's level**. Read together they invite an
error of ~1000×. **Clarified in place**, with the denominators named explicitly. `[stated]`

### Caught #3 — my own first draft overstated the comment-strip proof

The natural phrasing "comment-stripping both files yields byte-identical text" is **not what the
command returns**: it returns a diff of 22 blank lines, because comment-only lines strip to empty
rather than vanishing. Byte-identity holds only after blank lines are also removed. The substantive
conclusion is unaffected, but the register and this report now state the measured result rather than
the tidier one. Recorded here because the standing lesson applies to the verifier too. `[stated]`

### Two line-reference slips corrected in the register

`theta_nfa`'s site was cited as `au_pac.mod:1447`; it is `:1452` post-edit. And the scratch inventory
described the control mod as "byte-identical to live" — it is byte-identical (comment-stripped) to
**HEAD**, not to the now-comment-corrected working file. Both fixed; the register now cites the
**branch**, not the line, wherever the citation must survive drift. `[stated]`

---

## 6. Adjudication as landed

```json
{"comment":"claim-overreached-correct-it","locus":"alpha_s_nfa","land":false}
```

- **comment** — corrected in place at the site, on both overreaches (regime/mechanism, and scope).
  Not retracted: it is not uniformly false, and its operational prohibition survives.
- **locus** — `alpha_s_nfa` recorded as the settled locus (**§5.36**); `theta_nfa = 0.05` marked
  CLOSED-BY-OMISSION, **not** closed-by-decision, and explicitly distinguished from `kappa_nfa = 0`,
  which *is* on the do-not-re-litigate list. `theta_nfa` is **not** on that list.
- **land** — `false`. Zero parameter-value diff.

---

## 7. The principal's remaining decision

**One paragraph, as asked.** Both diagnostic questions are now closed and neither closes in FIX-A's
favour: the `:3141` comment was never an obstacle to FIX-A (it governs a branch FIX-A does not
touch), and `alpha_s_nfa` is confirmed as the right parameter — but FIX-A's specific value `0.200`
is now rejected by **every** comparator in the repository, including the register's own, because
B8's 4× units correction removed the last one that had cleared it. So the live question is no longer
*"should FIX-A land"* but *"what is the FEER channel's specification?"*, and there are three
coherent answers: **(a)** re-open `theta_nfa` and `alpha_s_nfa` **jointly** as one pre-registered
two-parameter decision (the only internally coherent candidate being `0.0130 / 0.000117`), accepting
the permanent-ToT `nfa_bar*` anchor re-scaling and the documentation cascade that entails — this is
**premature** until B8's unit class is adjudicated by a *tracked* estimator rather than a scratch
comparator; **(b)** treat the I(1)-stock-through-a-stationary-gap finding as the real defect and
re-specify the channel, which is the largest change but the only one that removes the error class
rather than re-tuning inside it; or **(c)** accept the leg as disclosed-and-unidentified, freeze it,
and stop paying audit cost on a chain whose gain is a product of six unestimated parameters. **The
interim posture adopted this pass is (c) with the disclosure corrected** — exactly the comment,
register and RDP corrections landed here, and nothing further; (a) and (b) both remain fully open
and neither is foreclosed by anything done today.

---

## 8. Tree state and scratch

**The working tree is DIRTY and is left dirty. No commit, no push, no stash, no branch, and no
`git add` of any kind was performed.** `[stated]`

⚠ **A bare `git add -A` here would sweep scratch into a commit.** The index already carried ~48
staged files before this session began; **none of them were touched.** Nothing edited in this pass is
staged — every modified file shows as unstaged.

**Files modified this pass** (all unstaged):
`dynare/au_pac.mod` (comment-only) · `dynare/check_bk.m` ·
`documentation/rdp/sections/S09_trade.tex` · `documentation/rdp/sections/S11_properties.tex` ·
`documentation/rdp/main.pdf` · `research/MODEL_HISTORY_AND_FINDINGS.md` ·
`research/blocks/trade_fx/m6_2026-07-26/{SESSION_REPORT,M6_diagnosis}.md` · `research/open project issues.md` ·
this file.

**Scratch left on disk, untracked, none staged:**
- `dynare/au_pac_A3141ctl_SCRATCH.mod`, `dynare/au_pac_A3141rhos_SCRATCH.mod` — control and
  one-line-diff test models;
- `dynare/check_bk_A3141_SCRATCH.m`, `dynare/a3141_eigcmp_SCRATCH.m` + `_out.txt` — scratch harness;
- `dynare/check_bk_report_regime{1,2}_au_pac_A3141{ctl,rhos}_SCRATCH_A3141_SCRATCH.txt` — the four
  gate reports this report's §1 table is derived from;
- `dynare/{+,}au_pac_A3141{ctl,rhos}_SCRATCH/` — build and log directories;
- final-verifier logs in the session scratchpad:
  `/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/c8eb04f8-b7df-4c4a-b179-c1fdde59ab8c/scratchpad/`
  (`var_gate.log`, `gn_gate.log`, `rdp_main.txt`, `{head,work,ctl}_nocomment.mod`).

**Flagged, deliberately not edited:** `dynare/au_pac_m7fixa.mod` (untracked) and
`dynare/au_pac_b2erpt.mod` (**tracked**, committed at `411b36c`) still carry the **pre-correction**
`:3141` comment text verbatim. Both were outside the adjudicator's named five-surface list. The
tracked one is a live copy of a now-corrected false claim and should be swept in a future pass.
`[stated]`
