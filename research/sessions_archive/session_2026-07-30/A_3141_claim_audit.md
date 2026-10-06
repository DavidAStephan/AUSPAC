# A — Claim audit: does `au_pac.mod` L3141's "rho_s DELIBERATELY ABSENT" comment block M7 FIX-A?

**Date:** 2026-07-30 · **Role:** claim auditor · **HEAD:** `66d4aed` (main)
**Target:** the trailing comment on the `PVMODE_iuip == 1` branch of `[blockname='',name='s_gap']`,
`dynare/au_pac.mod:3141`, final three sentences.
**Live `au_pac.mod` was NOT modified.** `git diff -- dynare/au_pac.mod` = 0 lines. All testing was
done on clearly-named scratch copies (inventory in §7).

---

## 0. Bottom line

| # | Claim as written at L3141 | Verdict | Basis |
|---|---|---|---|
| **(i)** | rho_s's absence "is load-bearing for the full-MCE BK gate (removes ~1/(1-rho_s) inertia amplification)" | **FALSE as written** | Measured. Restoring `rho_s*s_gap(-1)` leaves the **full-MCE gate PASSING** (`n_exp=11==nfwd=11`, max\|eig\| 2.216785 → **2.216783**, band 2.221267). The BK condition holds in **both** forward regimes. |
| **(ii)** | "do NOT restore symmetry by adding rho_s back" | **TRUE, but for a different reason and in a different regime than stated** | Restoring rho_s **does** break a committed gate — but it is the **HYBRID eigenvalue band** (1.089274 > 1.088043, by 0.11 %), not determinacy, and not full-MCE. |
| **(iii)** | the smaller cumulative response "is intended, not a miscalibration to compensate for" | **OVERREACHED** | Demonstrated for the **`beta_s_tot` commodity leg only** (M6_diagnosis §5.3). **Never demonstrated for `alpha_s_nfa`** — and affirmatively contradicted for it by the M7 provenance finding that `0.002` was never swept. |

**Does the comment block M7 FIX-A? NO — on all three counts.** FIX-A does not touch this branch
(it is excised by the preprocessor at `PVMODE_iuip==1`); claim (ii) is literally about adding rho_s
here, which FIX-A does not do; and claim (iii) is about a different leg with a different regressor
class. **The comment is not a reason to block FIX-A, and it is not evidence that the `alpha_s_nfa`
level asymmetry is designed.**

This audit does **not** resolve whether FIX-A should land. The prior pass's F7 (0.200 is rejected by
the register's own comparator) is untouched by anything here. This audit removes one purported
obstacle; it does not supply an authorisation.

---

## 1. Provenance — what wrote the claim, and on what evidence

### 1.1 The claim's own commit

`git log -S"rho_s remains DELIBERATELY ABSENT" -- dynare/au_pac.mod` returns exactly one commit
[stated]:

> `419a574` — *fix(fx): wire beta_s_tot into the MCE/HYBRID s_gap branch — corrects a wrong-sign
> commodity→FX impact response (M6)*

So the sentence was written **during the M6 pass (2026-07-26)**, in a commit whose subject and whose
entire diff are about `beta_s_tot`. The M6 diagnosis states this as an explicit drafting instruction
to itself (`research/blocks/trade_fx/m6_2026-07-26/M6_diagnosis.md:248–250`) [stated]:

> The branch's trailing comment … should be rewritten to record (a) that the commodity term is
> deliberately present …, (b) that `rho_s` remains deliberately absent and is load-bearing for the
> full-MCE gate — so a future reader does not "restore symmetry" by adding `rho_s` back, and (c)
> that the absence of `rho_s` is what makes the same coefficient deliver a *smaller cumulative*
> response here, by design (§5.3).

Note the drift already present at drafting: the diagnosis wrote "load-bearing for the **full-MCE
gate**"; the `.mod` comment renders it "load-bearing for the **full-MCE BK gate**". "BK" was added in
transcription. That single inserted word converts a magnitude claim into a determinacy claim, and it
is the word that is false (§2).

### 1.2 The evidence claim (i) actually rests on — a 2026-06-09 measurement on a different model

Claim (i) is not original to M6. M6 inherited it from `6c2cf64` (2026-06-09), the commit that deleted
rho_s in the first place. Its inline comment, verbatim [stated, `git show 6c2cf64`]:

> `// D2/P2 clean ECB one-period UIP jumper (ECB-RE-BASE WP2965 Eq10): NO rho_s backward inertia, NO
> commodity term … Removes the ~1/(1-rho_s)~4.4x inertia amplification that left full-MCE s_gap at
> -8% after the jumper normalization alone.`

Read it precisely. **"left full-MCE s_gap at −8%" is a magnitude statement about a model that was
already solving.** It is not "BK failed". The same commit message reports the gate passing at
`n_exp=5==nfwd=5, max|eig|=1.0870` [stated]. So even the original evidence never claimed a
determinacy failure — it claimed an IRF-magnitude problem.

**And that evidence has since gone stale in a way that is measurable.** The `-8%` figure was
obtained at `alpha_s_uip = 0.15` — the commit says so ("kept alpha_s_uip=0.15") [stated]. The
current value is `alpha_s_uip = 0.0185` (`au_pac.mod:1401`) [stated] — an **8.1× reduction** in the
loading on the very leg that rho_s was said to over-amplify. Measured today with rho_s restored, the
full-MCE 100bp monetary `s_gap` peak is **−1.97 %**, not −8 % (§2.2). The `-8%` condition no longer
obtains.

**This is the same fossilisation pattern the M6 pass itself diagnosed — applied to only one half of
the commit it was auditing.** M6's §2.1 correctly separated `6c2cf64`'s two deletions and showed the
`beta_s_tot` half rested on an untested purity argument. It then accepted the `rho_s` half at face
value on the strength of its 2026-06-09 numbers — *"the `rho_s` deletion is load-bearing and must not
be touched"* (M6_diagnosis:114) — **without re-measuring it.** [stated, from the diagnosis text; the
M6 directory contains no rho_s counterfactual run.] The scepticism was correct and was applied to
one leg only.

### 1.3 Was claim (iii) ever demonstrated for `alpha_s_nfa`? — **No.** This is the crux.

The `+0.148` / `+0.891` figures in the comment are **`beta_s_tot`'s commodity-leg contribution
slices**, derived at M6_diagnosis §5.3 [stated]:

> In the `PVMODE_iuip==0` branch the term's contribution accumulates:
> `contribution_T = −beta_s_tot·Σ_j rho_s^{T−j}·pcom_gap_j`, worth **+0.891pp** at Q13. In the
> `PVMODE_iuip==1` branch there is no `rho_s`, so the contribution is just
> `−beta_s_tot·pcom_gap_T` = **+0.1478pp** at Q13.

`beta_s_tot` appears in that derivation; `alpha_s_nfa` does not. §5.3's three supporting reasons are
each **specific to `beta_s_tot`** [stated]:

1. *"It is a value re-litigation in disguise, and the closed item's own rule says so"* — the rule
   cited is **`beta_s_tot`'s own header comment** (*"sweep the TOTAL, not the leg"*). That rule is
   attached to `beta_s_tot`. `alpha_s_nfa` has no such rule.
2. *"The evidence points the other way"* — the comparator invoked is the **commodity→FX** medium-horizon
   profile (REGIME=0 overshooting 6.7×/13.7× at Q8/Q13). It is a statement about the commodity leg.
3. *"The defect being fixed is an impact-sign defect"* — M6's defect. FIX-A's object is not an
   impact-sign defect.

`alpha_s_nfa` appears in M6_diagnosis only as a **share-of-response decomposition** (§3: it carries
78.1 % / 84.3 % of the branch's Q13 commodity response) — a measurement of how large the leg is, not
an endorsement of the value it is calibrated at.

**And the following pass went the other way on it.** `research/sessions_archive/session_2026-07-27/B_m7_feer.md`
found, first-hand [stated]:

- `alpha_s_nfa = 0.002` **was never swept**; `diag_sgap_loop.m`, the provenance the `.mod` cited,
  sweeps only `alpha_s_pi × kappa_w` and contains `alpha_s_nfa` in **no** configuration;
- the stabilisation criterion it was justified by is **monotone** in `alpha_s_nfa` and therefore
  cannot pin an interior value;
- *"the same number means two different economic things in the two branches, by a factor
  1/(1−rho_s) = 4.44"* — stated there as a **defect to disclose**, not as a design.

**Finding P1 [stated].** Claim (iii) was demonstrated for one leg (`beta_s_tot`), stated in the
`.mod` in leg-neutral language ("the same coefficient", "in this branch"), and has since been read as
governing the whole branch. It has never been demonstrated for `alpha_s_nfa`, and the only pass that
examined `alpha_s_nfa` directly concluded the opposite.

---

## 2. Claim (i), tested empirically

### 2.1 Method

Two scratch copies of `au_pac.mod` in `dynare/`:

- `au_pac_A3141ctl_SCRATCH.mod` — **byte-identical** to the live file (`diff` returns nothing).
  Runs as the control, so the harness is validated against the committed pins.
- `au_pac_A3141rhos_SCRATCH.mod` — differs from live by **exactly one line** (`diff` = 1 hunk,
  L3137): `rho_s * s_gap(-1)` prepended to the `PVMODE_iuip==1` `s_gap` RHS. No parameter change,
  no new variable, no new state.

Gate harness `dynare/check_bk_A3141_SCRATCH.m` is `check_bk.m` with two changes: the `.mod` filename
is read from `$A3141_MOD`, and the eigenvalue diagnostics are computed even when the solve fails (the
committed version suppresses them on failure — useless for this question). Verified `check_bk.m` and
`check_bk_m7fixa.m` are identical modulo filenames before templating [stated]. **All four Dynare runs
were serialised**, one MATLAB process at a time, and each `.mod` has its own `+build` directory.

### 2.2 Results — all four runs

| run | regime | solved | n_exp | nfwd | **BK (n_exp==nfwd)** | max\|eig\| | band | eig_ok | **GATE** |
|---|---|---|---|---|---|---|---|---|---|
| **CONTROL** | full-MCE (R1) | 1 | 11 | 11 | **PASS** | **2.216785** | 2.221267 | 1 | **PASS** |
| **TEST (rho_s in)** | full-MCE (R1) | 1 | 11 | 11 | **PASS** | **2.216783** | 2.221267 | 1 | **PASS** |
| **CONTROL** | HYBRID (R2) | 1 | 3 | 3 | **PASS** | **1.087599** | 1.088043 | 1 | **PASS** |
| **TEST (rho_s in)** | HYBRID (R2) | 1 | 3 | 3 | **PASS** | **1.089274** | 1.088043 | **0** | **FAIL** |

Control reproduces the two pinned gate values **exactly** (2.216785 / 1.087599), so the harness is
faithful.

IRF block, 100bp `eps_i`:

| | yhat peak | **s_gap peak** | nfa_gdp peak | pi_au pk | pi_w pk |
|---|---|---|---|---|---|
| CONTROL full-MCE | −0.4104 % | **−0.5940 %** | −0.2298 | −0.0491 | −0.0534 |
| TEST full-MCE | −0.5243 % | **−1.9675 %** | −0.8874 | −0.0838 | −0.0607 |
| CONTROL HYBRID | −0.4149 % | **−0.6093 %** | −0.2350 | −0.0519 | −0.1282 |
| TEST HYBRID | −0.5556 % | **−2.1475 %** | −0.7815 | −0.0997 | −0.1297 |

In the failing HYBRID run, **7 of the 8 gate predicates still pass**:
`ran=1 solved=1 ss=1 bk=1 eig=0 irf=1 nom=1 revert=1`. Only `eig_ok` fails.

### 2.3 What actually moves — the spectrum

`dynare/a3141_eigcmp_SCRATCH_out.txt` (both mods, both regimes, one session):

```
HYBRID    CONTROL  n_exp=3  nsfwrd=3  max|eig|=1.087599179   top: 1.087599 1.052632 1.032875 1.000000 ...
HYBRID    TEST     n_exp=3  nsfwrd=3  max|eig|=1.089274182   top: 1.089274 1.052632 1.033311 1.000000 ...
full-MCE  CONTROL  n_exp=11 nsfwrd=11 max|eig|=2.216785046   top: 2.216785 2.055161 1.370679 1.263454 1.168719 1.128415 1.087600 ...
full-MCE  TEST     n_exp=11 nsfwrd=11 max|eig|=2.216783339   top: 2.216783 2.055234 1.370787 1.263576 1.168719 1.128063 1.089263 ...
1/beta_uip = 1.086956522   HYBRID band = max(1/disc)*(1+1e-3) = 1.088043478   rho_s = 0.775  1/(1-rho_s) = 4.444
```

Reading [stated]:

- **The explosive-root COUNT is unchanged in both regimes.** No root crosses the unit circle in
  either direction. Determinacy is untouched. Adding a backward AR(1) root of 0.775 to a jumper
  branch does not, and mechanically cannot, create a new explosive root.
- **One root moves: the `beta_uip` jumper root**, 1.087599 → 1.089274 in HYBRID. It is visibly the
  *same* root in full-MCE, where it is 7th in the list and moves identically (1.087600 → 1.089263)
  without binding. The displacement is **+0.154 %**, caused by rho_s perturbing the
  `s_gap ↔ pv_i_uip ↔ CPI` feedback loop the jumper root lives in.
- **The full-MCE binding root is the PAC employment root ~2.2168, which is essentially inert**
  (moves *down* by 1.7e-6). The regime the comment names is the regime the change does not reach.
- The band has only **0.1 % headroom** over the analytic `1/beta_uip = 1.086957`, and the committed
  control already consumes **59 %** of it (1.087599 sits +0.059 % above analytic). A +0.154 %
  displacement therefore trips it. **Exceedance is 0.001231 in absolute terms, 0.11 %.**

### 2.4 The amplification sub-claim

`~1/(1-rho_s)` = 4.444×. Measured amplification of the monetary `s_gap` peak: **3.52×** (HYBRID,
0.6093→2.1475) and **3.31×** (full-MCE, 0.5940→1.9675). The "~" is doing honest work — the
amplification is real, roughly the right order, and damped below the naive figure by the loop's own
feedback. **This part of claim (i) is TRUE.** It is the "load-bearing for the full-MCE BK gate"
clause that is false, and note that both resulting values sit comfortably inside the gate's own
`|s_gap| < 5 %` sanity bound.

### 2.5 Verdict on claim (i)

**FALSE AS WRITTEN.** [stated]

- "full-MCE" is wrong: full-MCE **passes**, on every predicate, with the binding eigenvalue moving
  *down*.
- "BK gate" is wrong: the BK condition `n_exp == nfwd` holds in **both** forward regimes. Nothing
  about determinacy is at stake.
- The true adjacent statement is: *rho_s's absence is load-bearing for the **HYBRID eigenvalue
  band**, which it exceeds by 0.11 %, by displacing the `beta_uip` jumper root — a band the
  committed model already sits at 59 % of.*

That is a materially weaker and more contingent constraint than the one the comment asserts, and a
reader deciding whether to touch this equation would act differently on the two versions. The
comment **overstates its own basis**, exactly as the task hypothesised.

**Honesty note, stated plainly:** the operational advice *"do not add rho_s back"* nonetheless
**survives**. A committed gate does fail. Anyone acting on this audit must not read "claim (i) is
false" as "adding rho_s is safe". It is not; it is just not unsafe for the stated reason.

---

## 3. Does any of it forbid FIX-A?

FIX-A, per `dynare/m7_fixA_pins.m` and `B_m7_feer.md` §"Exact edit" [stated]:

```
PVMODE_iuip == 0 branch ONLY:
  - alpha_s_nfa * (nfa_gdp(-1) - nfa_bar(-1))
  ->  - (1 - rho_s) * alpha_s_nfa * (nfa_gdp(-1) - nfa_bar(-1))
```

`REGIME == 0 ⇒ PVMODE_iuip = 0`; `REGIME == 1` and `REGIME == 2 ⇒ PVMODE_iuip = 1`
(`au_pac.mod:104–123`) [stated]. **The branch carrying the L3141 comment is excised by the
preprocessor in exactly the two regimes FIX-A leaves alone.** REGIME=1 and REGIME=2 are bit-identical
under FIX-A by construction.

**Claim-by-claim:**

- **(i) — irrelevant even if it were true.** It is a statement about the forward branch's BK
  behaviour. FIX-A does not modify the forward branch, so it cannot disturb whatever rho_s's absence
  is load-bearing for. (It is also false, per §2.)
- **(ii) — literally not triggered.** "do NOT restore symmetry by **adding rho_s back**". FIX-A adds
  rho_s nowhere. It multiplies the *other* branch's coefficient by `(1−rho_s)` — symmetrising from
  the opposite side, by *removing* accumulation gain rather than *adding* inertia. The prohibition is
  about a specific edit, and this is not that edit. The two are not equivalent: adding rho_s to the
  forward branch adds a state and perturbs the jumper spectrum (§2.3); FIX-A adds nothing and leaves
  both forward spectra bit-identical.
- **(iii) — this is the one that could bite, and it does not, but only just.**

**On (iii), be precise about what is claimed versus what a reader infers.**

*What is literally claimed:* "**the same coefficient** delivers a smaller **CUMULATIVE** response in
this branch by design (Q13 +0.148pp here vs REGIME=0's +0.891pp)". The parenthetical pins the referent
unambiguously: those two numbers are `beta_s_tot`'s Q13 contribution slices, and nothing else in the
repo produces them. Literally, (iii) is a claim about the commodity leg's **response profile to a
transitory impulse**.

*What a reader infers:* the sentence is written in leg-neutral language ("the same coefficient", "in
this branch", "the absence of rho_s is why"), it sits at the end of a paragraph about the branch as a
whole, and the sentence immediately preceding it — the 78.09 % / 84.25 % figures — is about
**`alpha_s_nfa`**. A reader arriving at the closing "*that is intended, not a miscalibration to
compensate for*" will reasonably take it as ratifying **branch asymmetry as such**, including
`alpha_s_nfa`'s. Under that reading, FIX-A's premise — that the asymmetry is a defect — is declared
contradicted before it is argued.

**So: (iii) does not forbid FIX-A on its terms, but as written it functions as a standing objection
to FIX-A's premise, and it has no evidentiary backing for that function.** This is the mechanism by
which a leg-specific finding became a branch-wide design claim. It is the third instance in three
sessions of a confidently-written number being read past its domain.

**There is also a difference of KIND that (iii) cannot bridge, even by generous reading.**

| | `beta_s_tot` (what (iii) was derived for) | `alpha_s_nfa` (what FIX-A targets) |
|---|---|---|
| regressor | `pcom_gap` — **stationary transitory gap** | `nfa_gdp(-1) − nfa_bar(-1)` — **near-I(1) stock gap** |
| what the branch difference is | a difference in the **dynamic profile** of the response to a transitory impulse | a difference in the **static / long-run LEVEL gain** |
| magnitude | Q13 +0.148 vs +0.891 pp (a horizon-specific slice) | **0.200 vs 0.889 pp of RER per pp-of-GDP of NIIP** (the asymptote) |
| defensible as regime-dependent? | plausibly — regimes may transmit a transitory shock differently | **no** — see §4 |

A model may legitimately deliver different *dynamics* under different expectation regimes. A
long-run *level* elasticity that differs by 4.44× purely by expectation regime is a different and much
harder claim, and §5.3 never made it.

---

## 4. Is the asymmetry defensible on its merits, independent of the comment?

The object: one parameter, `alpha_s_nfa = 0.002`, delivering **0.889 pp of real appreciation per
pp-of-GDP of NIIP** in `PVMODE_iuip==0` (because `0.002/(1−0.775) = 0.008889`) and **0.200 pp/pp** in
`PVMODE_iuip==1` (because there is no accumulation). Is that correct, or an artefact?

### 4.1 The case that it is correct

1. **The two branches are genuinely different structural models of the exchange rate, not two
   calibrations of one.** `PVMODE_iuip==0` is a backward AR(1) RER with a belief-VAR present value;
   `PVMODE_iuip==1` is an ECB-(RE)BASE WP2965 Eq-10 one-period UIP jumper, in which persistence is
   supposed to arrive through the forward object `pv_i_uip` (β_uip = 0.92), **not** through a
   backward AR(1). On that reading `rho_s` in branch 0 is a **reduced-form stand-in** for persistence
   that branch 1 models explicitly. Two different machineries mapping the same NIIP gap into the RER
   need not — arguably should not — carry the same coefficient. This is a coherent argument and it is
   the strongest one available.
2. **Neither branch derives the NFA term from theory.** Under strict UIP the RER level is pinned by
   the expected future rate path; a FEER/NIIP competitiveness leg is an ad hoc addition in *both*
   branches. Theory therefore does not determine its correct normalisation, and "make them equal" is
   itself a choice, not a derivation.
3. **The regimes' fit differs, and the difference is where the fit lives.** Per `B_m7_feer.md`, the
   forward regimes' Q8–Q16 commodity→RER elasticity is not rejected by the LP comparator
   (|t| ≤ 2.1) while REGIME=0 is rejected at t = +9.2. Collapsing the branches destroys information
   about which regime matches data.

### 4.2 The case that it is an artefact

1. **The stand-in reading fails a measurement test.** If `rho_s` in branch 0 were substituting for
   forward persistence in branch 1, the two branches' overall FX dynamics should be comparably
   persistent by different routes. They are not merely comparable — on the monetary shock they are
   **near-observationally-equivalent**: control `s_gap` peak is **−0.6093 %** (HYBRID) vs **−0.5940 %**
   (full-MCE), a 2.5 % difference (§2.2). The branches differ by 4.44× **only and precisely on the
   legs `rho_s` happens to accumulate**. That is the signature of an accounting consequence of where
   a lag operator sits, not of two economies with different transmission.
2. **The regressor is a stock, so the disputed object is an equilibrium object.** For a sustained
   NIIP deviation the branch-0 RER response converges to 0.889 pp/pp and branch-1's to 0.200 pp/pp.
   A FEER competitiveness elasticity answers "how much real depreciation restores external balance".
   That is a question about *where* the economy goes, and an expectations regime is a hypothesis
   about *how* it gets there. A regime switch that moves the destination by 4.44× is not modelling a
   different expectation mechanism; it is two different answers to one structural question.
3. **Nobody chose 0.889 — it has no intender.** It is the ratio of two independently-set numbers:
   `alpha_s_nfa = 0.002`, set at `51207b8` and (measured first-hand at M7) **never swept**, its cited
   provenance `diag_sgap_loop.m` containing it in no configuration; and `rho_s = 0.775`, an RER
   persistence parameter set for unrelated reasons. "Intended" requires an intender, and the audit
   trail contains none. A number that emerges as the quotient of two unrelated calibrations, that
   appears in no sweep, and that no commit message mentions, is the definition of an artefact.
4. **The comment's own defence points at FIX-A, not away from it.** §5.3's reason 2 argues that the
   *smaller* forward-branch response is *closer to the data* and that a compensating variant would
   push toward REGIME=0's "known overshoot". Read as a statement about which of 0.889 and 0.200 is
   right, that is an argument that **0.200 is the better number and 0.889 is the overshoot** — which
   is FIX-A's direction. §5.3 declined to act on it only because acting would have re-litigated a
   *closed* value (`beta_s_tot`). `alpha_s_nfa` is not closed: it is not on the session's closed
   list, and M7 measured that it was never swept.
5. **The corroborating check runs the same way.** `B_m7_feer.md` reports the static gain
   `(w_x_res·w_x − phi_fo·w_qn_m)·(1/theta_nfa)·(alpha_s_nfa/(1−rho_s))·100 = 0.812` pp/pp against an
   **estimated** permanent elasticity `theta_rer_com = 0.107` — a transitory commodity high moving
   the RER 7.6× more than a permanent one. The `1/(1−rho_s)` amplifier is the term carrying that
   inversion, and it is the term FIX-A removes.

### 4.3 Verdict on §4

**Artefact, for this leg.** [inferred — from measured inputs, but the step from "no intender + an
equilibrium object" to "wrong" is a judgement, not a measurement.]

There is a coherent economic reading in which the two branches' RER **dynamics** should differ, and
§4.1(1) is a real argument that should not be waved away. There is **no** coherent reading in which
the **long-run NIIP→RER level elasticity** should differ by 4.44× as a function of expectation regime,
because that elasticity is a statement about equilibrium and the regimes are hypotheses about
adjustment toward it. Argument 4.2(1) is what breaks the tie empirically: the branches are
near-identical on the monetary shock and diverge 4.44× only on the rho_s-accumulated legs, which is
what an accounting artefact looks like and not what two different transmission mechanisms look like.

**Scope of this verdict, stated narrowly.** It establishes that the asymmetry is **not a design
feature**, so claim (iii) cannot be used as a reason to leave it alone. It does **not** establish
that 0.200 is the right value, nor that FIX-A should land. Under the register's own comparator
FIX-A's 0.200 is itself rejected (prior pass, F7). Removing an undefended asymmetry and choosing the
right level are two decisions; this audit closes only the first.

---

## 5. Verdict

**Claim (i): FALSE.** Determinacy holds with rho_s restored in both forward regimes
(`n_exp==nfwd`, 3/3 and 11/11). full-MCE — the regime the comment names — **passes every predicate**,
with its binding eigenvalue moving *down* (2.216785 → 2.216783). The real constraint is the **HYBRID
eigenvalue band**, exceeded by 0.11 % via a 0.154 % displacement of the `beta_uip` jumper root. The
evidentiary basis (`−8 %` at `alpha_s_uip = 0.15`, 2026-06-09) is stale: at today's
`alpha_s_uip = 0.0185` the measured figure is `−1.97 %`.

**The comment: OVERREACHED, in two distinct ways.**
- **(a) Regime/mechanism overreach.** A HYBRID *magnitude band* was written up as a full-MCE
  *determinacy* constraint. That is claim (i), and it is false as written while a weaker true
  statement is available.
- **(b) Scope overreach — the one that matters here.** A finding demonstrated for `beta_s_tot`
  (transitory regressor, response profile) was written in leg-neutral language and now reads as
  ratifying branch asymmetry generally, including `alpha_s_nfa` (stock regressor, long-run level
  gain), for which it was never demonstrated and for which the next pass found the opposite.

**Does it block FIX-A? NO.** FIX-A edits only the `PVMODE_iuip==0` branch, which is excised in the
two regimes this comment governs. (i) is about the forward branch and is false. (ii) prohibits an
edit FIX-A does not make. (iii) is about a different leg of a different regressor class, and on its
merits (§4) the asymmetry it is read as defending is an artefact rather than a design. **Anyone
citing L3141 against FIX-A is citing a claim about `beta_s_tot`'s response profile against a proposal
about `alpha_s_nfa`'s level elasticity.**

---

## 6. Exact replacement wording

Replace the final three sentences of the L3141 comment — from `rho_s remains DELIBERATELY ABSENT
here` through `not a miscalibration to compensate for.` — with the following. **Everything before
that point (the M6 wiring-fix narrative, the S1 correction, the 78.09 %/84.25 % shares) is accurate
and should be left exactly as it stands.**

> `rho_s` remains DELIBERATELY ABSENT here. **RE-MEASURED 2026-07-30** (`research/sessions_archive/session_2026-07-30/A_3141_claim_audit.md`; scratch mods `dynare/au_pac_A3141{ctl,rhos}_SCRATCH.mod`, control byte-identical to this file and reproducing both pinned gate values exactly): adding `rho_s * s_gap(-1)` to this branch does **NOT** break determinacy in either forward regime — `n_exp == nfwd` holds in both (HYBRID 3==3, full-MCE 11==11) — and the **full-MCE gate PASSES unchanged** (max|eig| 2.216785 -> **2.216783**, band 2.221267; the binding PAC employment root is inert). The previous wording here ("load-bearing for the full-MCE BK gate") was **FALSE on both nouns**: it is not the BK condition and it is not full-MCE. What restoring `rho_s` actually does is displace the `beta_uip` jumper root 1.087599 -> **1.089274**, which exceeds the **HYBRID** band 1.088043 by **0.11%** — so the HYBRID gate fails on `eig_ok` alone (7 of its 8 predicates still pass) — and amplify the 100bp monetary `s_gap` peak **3.3-3.5x** (-0.609 -> -2.148 HYBRID; -0.594 -> -1.968 full-MCE, both still inside the gate's own |s_gap|<5% bound). The 2026-06-09 (`6c2cf64`) basis for the original deletion — "left full-MCE s_gap at -8% after the jumper normalization alone" — no longer describes this model: `alpha_s_uip` has since gone 0.15 -> 0.0185 (8.1x), and the measured figure today is -1.97%. **Operationally: still do NOT add `rho_s` back — a committed gate does fail — but cite the HYBRID eigenvalue band, not determinacy, and not full-MCE.**
>
> **SCOPE OF THE "BY DESIGN" CLAIM — CORRECTED 2026-07-30.** The statement previously here — that the absence of `rho_s` makes the same coefficient deliver a smaller CUMULATIVE response "by design (Q13 +0.148pp here vs REGIME=0's +0.891pp)" — is **true of the `beta_s_tot` COMMODITY leg and of that leg only**. Those two figures are `beta_s_tot`'s Q13 contribution slices, derived at `M6_diagnosis.md` §5.3, whose three supporting reasons are each `beta_s_tot`-specific (that leg's own "sweep the TOTAL, not the leg" rule; the commodity->FX comparator overshoot; and the fact that M6 was fixing an impact-SIGN defect). **It does NOT extend to the `alpha_s_nfa` FEER leg and must not be read as ratifying branch asymmetry in general.** The two legs differ in kind: `pcom_gap` is a stationary transitory gap, so there the branch difference is a difference in *response profile*; `nfa_gdp(-1)-nfa_bar(-1)` is a near-I(1) **stock**, so there the branch difference is a difference in the **long-run LEVEL gain** — `alpha_s_nfa/(1-rho_s)` = **0.889 pp of RER per pp-of-GDP of NIIP** in the `PVMODE_iuip==0` branch versus `alpha_s_nfa` = **0.200 pp/pp** here. Nobody selected 0.889; it is the quotient of two independently-calibrated numbers, and `alpha_s_nfa = 0.002` was **never swept** (`research/sessions_archive/session_2026-07-27/B_m7_feer.md`). **That asymmetry is an OPEN QUESTION, not a design, and nothing in this comment bears on M7 FIX-A**, which edits only the `PVMODE_iuip==0` branch (excised here by the preprocessor) and adds `rho_s` nowhere. See `research/blocks/trade_fx/m6_2026-07-26/M6_diagnosis.md` for the M6 derivation and gate re-verification.

**Short form**, if the long version is judged too heavy for an inline comment:

> `rho_s` deliberately absent. RE-MEASURED 2026-07-30 (`research/sessions_archive/session_2026-07-30/A_3141_claim_audit.md`): restoring it does NOT break BK in either forward regime (`n_exp==nfwd`) and full-MCE PASSES unchanged (2.216785 -> 2.216783); it displaces the `beta_uip` root 1.087599 -> 1.089274, breaching the **HYBRID** band 1.088043 by 0.11%, and amplifies monetary `s_gap` 3.3-3.5x. So: do not add it back, but the constraint is the HYBRID eigenvalue band, NOT determinacy and NOT full-MCE (the earlier "load-bearing for the full-MCE BK gate" wording was false). The "+0.148 vs +0.891 by design" claim is about the **`beta_s_tot` leg only** (M6_diagnosis §5.3) and does NOT ratify the `alpha_s_nfa` level asymmetry (0.200 vs 0.889 pp/pp), which is an OPEN question — see `session_2026-07-27/B_m7_feer.md`. Nothing here bears on M7 FIX-A, which does not touch this branch.

**Two consequential edits elsewhere, following from §1.2 and §2:**

1. `M6_diagnosis.md:114` — *"the `rho_s` deletion is load-bearing and must not be touched"* — should
   carry a dated pointer to this audit. As written it is the source every later reader inherits, and
   it was never measured by that pass.
2. `check_bk.m`'s HYBRID band comment currently justifies the 0.1 % headroom as covering numerical
   fuzz around the analytic `max(1/disc)` root. The committed model consumes **59 %** of it. That is
   worth recording next to the band, so a future reader knows a 0.11 % structural displacement is
   enough to trip it — i.e. that this gate is currently a **tight** bound, not a loose sanity check.

---

## 7. Scratch inventory — where everything is, and what is safe to delete

**`dynare/au_pac.mod` was NOT modified.** `git status --porcelain dynare/au_pac.mod` returns nothing;
`git diff -- dynare/au_pac.mod` returns 0 lines. Verified after all runs.

⚠ **All of the following are DISPOSABLE AUDIT SCRATCH and must NOT be committed.** A bare
`git add -A` would sweep them in. Every one carries `A3141` in its name; `git clean` them or delete by
that pattern.

Under `/Users/davidstephan/Documents/AUSPAC/dynare/`:

| path | what |
|---|---|
| `au_pac_A3141ctl_SCRATCH.mod` | verbatim copy of `au_pac.mod` (control) — `diff` vs live is empty |
| `au_pac_A3141rhos_SCRATCH.mod` | control + `rho_s * s_gap(-1)` on the `PVMODE_iuip==1` branch (1-line diff, L3137) |
| `check_bk_A3141_SCRATCH.m` | `check_bk.m` with the `.mod` name from `$A3141_MOD` and eigen-diagnostics retained on failure |
| `a3141_eigcmp_SCRATCH.m` | sequential spectrum comparison, both mods × both regimes |
| `a3141_eigcmp_SCRATCH_out.txt` | its output (§2.3 table) |
| `check_bk_report_regime{1,2}_au_pac_A3141{ctl,rhos}_SCRATCH_A3141_SCRATCH.txt` | 4 gate reports (§2.2 table) |
| `au_pac_A3141{ctl,rhos}_SCRATCH.log`, `+au_pac_A3141{ctl,rhos}_SCRATCH/`, `au_pac_A3141{ctl,rhos}_SCRATCH/` | Dynare build/log dirs |

Console logs: `/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/c8eb04f8-b7df-4c4a-b179-c1fdde59ab8c/scratchpad/{ctl_R1,rhos_R1,ctl_R2,rhos_R2,eigcmp}.log`.

**Serialisation:** all five MATLAB invocations were run one at a time, and each `.mod` compiles into
its own build directory (`+au_pac_A3141ctl_SCRATCH` / `+au_pac_A3141rhos_SCRATCH`), so neither the
shared `dynare/au_pac/` build dir nor the committed reports were touched at any point.
