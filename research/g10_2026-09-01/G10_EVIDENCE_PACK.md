# G10 EVIDENCE PACK — IS THE dd-TWIN PRODUCTION READY?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: e44e6a8d | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->
<!-- twin: endo 330 (aux 65) | exo 115 | param 683 | mod_sha1 ef004854ab30 | COVERAGE 133/377 = 35.3 % -->
<!-- batteries this session: G0A (PHASE 0, landed) · G24A (S1.2 probe, killed and reverted) · CLEAN2 (cold clone, E7) -->

⛔ **THIS PACK DOES NOT DECLARE G10 MET. The word is the principal's** (§1.-234 made it
PROVISIONAL). What follows is the evidence that makes the decision a one-liner: each of the eight
criteria, its measurement, **MET / NOT MET**, and for every unmet one **what it would cost**.

---

# §0 THE ONE-LINE ANSWER

> **SIX of eight MET, one MET-in-substance-but-not-mechanically (E4), and ONE NOT MET (E2) —
> and E2 is a RULING, not a build.**

That single item is also what makes the Check W re-freeze **impossible** rather than merely
undone, and what keeps three PF exhibits from running at all. **It is a ruling, not a build**, and
it is by a wide margin the highest-value thing the principal can do next.

| # | criterion | verdict | one-line reason |
|---|---|---|---|
| **E1** | GUARDS CLEAN | ✅ **MET** | 17 guards; the 3 non-passing all carry adjudicated verdicts *with reasons in their own pins*, and the automation gap is closed |
| **E2** | BATTERY CLEAN (0 aborts) | ⛔ **NOT MET** | 1 PF abort, which additionally **blocks 3 further exhibits from running at all** |
| **E3** | WALLS PASS | ✅ **MET** | PILOT ALL PASS; triple 0.0004 / 0.0072 / 0.0066 against 0.013 / 0.022 / 0.020 |
| **E4** | EVERY LEG ATTRIBUTED | ⚠ **SUBSTANCE MET, COUNT NOT** | all 19 explained; the battery still prints 19 because rule P40 K6 makes the registry unwritable after the fact |
| **E5** | DEFECTS RULED | ✅ **MET, and stronger than at handover** | all 33 carry written verdicts — and as of today they are all **true**, which 9 were not |
| **E6** | COVERAGE STATED AND BOUNDED | ⚠ **PARTIALLY MET** | number and frontier stand; the deflator cap is now **ruled**; the objects packet is not executed |
| **E7** | REPRODUCIBLE | ✅ **MET** | a cold clone reproduces **28 of 28 tokens**, the guard sweep, and every artefact byte-for-byte bar its provenance stamp |
| **E8** | DOCUMENTED | ✅ **MET** | Checks I / P / G / U all PASS, and U was **repaired** this session |

---

# §1 E1 — GUARDS CLEAN ✅ **MET**

`zsh dd_twin/aux/run_guard_sweep.sh` — **17 guards** (16 at handover, +Check Q):

```
B PASS · F PASS · C PASS · V PASS · R PASS · T PASS · S PASS · L PASS · Y PASS · D PASS
U PASS · H PASS · Q PASS · A GREEN
X  1 OPEN  (S4:beta_ct)
Z  FAIL    (33 findings, all pinned OPEN by design — the ratchet is at ZERO)
W  FAIL    (mechanically impossible to re-freeze — §2)
```

**The criterion reads: *"Every guard either PASSES or carries an adjudicated verdict with a reason
in its pin. No guard failing without a pin line; no guard outside automation."*** All three
conditions now hold:

| guard | verdict | where the reason lives |
|---|---|---|
| **X** | OPEN, `beta_ct` | `twin_structure_pin.txt` — and **rewritten today** with the measured retry (§1.-246): the refusal's *verdict* confirmed, its *mechanism* refuted |
| **Z** | 33 OPEN DEFECT rows | `equivalence_pin.txt` — every row carries a named cause, and **9 of them were corrected today** from descriptions that were no longer true |
| **W** | FAIL | `frozen_parity_record/MANIFEST.txt` — the impossibility written into the manifest itself today, so the guard's failure carries its reason where the guard is read |

⭐ **The "no guard outside automation" clause is CLOSED this session.** `run_guard_sweep.sh` is now
called by `run_step.sh` after every battery and its full output is recorded **in the `.done`
token**. A battery can no longer be spent without the guard state being made undeniable. This was
the root cause behind §1.-244: Check H was in *no* automated path and had been failing for a day
on a real defect.

**What changed today:** +1 guard (**Check Q**, pin-note freshness, with five controls demonstrated
to discriminate); Check U **repaired** FAIL → PASS; the sweep wired into the battery.

---

# §2 E2 — BATTERY CLEAN ⛔ **NOT MET**, and it costs more than one line of a report

`dd_twin/G0A.done`: pilot 0 aborts · **PF 1 abort** · rb3a 0 · shock 0 · phase-attribution 0 ·
export 0 · equivalence 0.

**The abort:** `PF PHASE-2 PROBE: FAIL`. Its negative control — which asserts that the *retired*
trend-off terminal-PE derivation still fails — **did not fire**. `pf_termpe` classifies each host
on the binary test `min(|gObs−gR|, |gObs−gN|) < 0.45·|gN−gR|`, boundary **2.8125e-03**, and
`AU_PQ`'s trend-off drift moved **2.8205e-03 (distance 1.0028, refused) → 2.7981e-03 (distance
0.9949, accepted)**. **The drift moved 0.79 % and the threshold sits inside that move.** Nothing
healed; a binary verdict crossed a knife-edge.

### §2.1 ⭐⭐ THE COST IS THREE EXHIBITS, NOT ONE ABORT — AND THAT WAS NOT PREVIOUSLY RECORDED

`pf_monetary_irf.m:30` asserts `PF PHASE-2 PROBE: PASS` as its own precondition and **refuses to
run otherwise** — correct behaviour — taking `pf_e2_e3` and `pf_gates_twin` with it. So since T16:

| battery | phase-2 | the 3 downstream PF exhibits |
|---|---|---|
| T15A | **PASS** | ran |
| T16A, U1A, **G0A** | FAIL | **did not run — their `.done` tokens are from 01:18-01:19** |

For three consecutive batteries those three tokens printed **unchanged**, including a
*"DIRECTION leg failed, which is a REGRESSION"* claim **not re-measured since**, on a model that
has since moved 115 of 136 legs. **Nothing was hidden and nothing was wrong** — the token block
printed the TOKEN and not the MTIME, and trap 43 says mtimes are the only proof a gate ran.
**Fixed today:** `run_step.sh` now prints `[mm-dd HH:MM]` beside every token.

### §2.2 WHAT IT WOULD COST TO MEET E2

**A ruling, not a build.** The control guards a principal ruling (§1.-225(3), the trend-ON
terminal-PE authorization) and re-adjudicating it is not an agent's call. Three options, priced:

| option | cost | consequence |
|---|---|---|
| (a) rule the margin ADJUDICATED at its measured distance | one line | E2 met — **but because a live alarm is WAIVED**, and the binary proxy stays to flip again on noise |
| **(b) replace the binary proxy with a direct, continuous test of the spiral** | ~2 h + a battery | **⭐ RULED BY THE PRINCIPAL, 2026-09-01 — see §1.-248.** E2 clears because the control is **SATISFIED ON ITS MERITS**: measured directly the spiral IS present, so a control that tests the spiral PASSES. **B requires nobody to dismiss anything** — that is the argument that decided it |
| (c) leave it | free | E2 and W stay unmet indefinitely and the 3 PF exhibits stay un-run |

⭐⭐ **THE RULING IS TAKEN: OPTION B** (§1.-248). ⛔ **Its boundary is narrower than "change a
control's pass/fail logic" sounds and must not be misread: `pf_termpe`'s OWN 0.45 classifier is
NOT being changed** — it is a live safety assert on the terminal condition and is behaving
correctly. What changes is a **separate negative control** that has been using that classifier's
exception as a **proxy** for a question the classifier was never asked. The band is **fixed in
advance at `p ∈ [0.15, 0.85]`, derived from the five CONVERGED hosts (3.6× the largest) and not
from `AU_PQ`**, which is what stops it being tuning. Design, prereg and controls:
`research/NEW_SESSION_PROMPT.md`. **Not yet implemented.**

⛔ **NOT DONE HERE, and the fence is named:** the driver's S0.2 explicitly said *"change no
pass/fail logic and no verdict — `allpass = false` stays"*. What was done is the part required
regardless: the probe printed *"The spiral healed silently (a model change?)"*, **a causal claim
its own numbers refute**. That message is corrected, the margin now travels with the verdict for
every host on both paths, and the pass/fail expression is left **byte-identical**.

---

# §3 E3 — WALLS PASS ✅ **MET**

- `PILOT GATE: ALL PASS` (`G0A`, and re-verified after the S1.2 restore)
- the three BGP coherence walls: **0.0004 / 0.0072 / 0.0066** against **0.013 / 0.022 / 0.020**
  — 67 % to 97 % headroom
- nominal/magnitude walls: in band
- ⭐ **RE-RUN AT THE END OF THIS SESSION, AND THE CAVEAT IS GONE.** An earlier draft of this pack
  disclosed that the coherence report predated the session's work and was being quoted on the
  ground that the model is bit-identical to the one that produced it. **That inference has been
  replaced by a measurement:** `run_bgp_coherence_probe` was re-run on the final state and returns
  **`|g(POTENTIAL) − g(EXPENDITURE)| = 0.0004`, `|g(POTENTIAL) − g(sector VA)| = 0.0072`,
  `|g(sector VA) − g(sector POTL)| = 0.0066`** — the same three numbers, to the digit, with
  `BGP COHERENCE PROBE: WALLS PASS` on all three pairs. ⭐ **The regenerated report differs from
  the previous one in exactly ONE line — its `run stamp` — and is byte-identical everywhere else**,
  which is stronger evidence than the inference it replaced. ⚠ The probe is **not** part of
  `run_step.sh`, so it must be run deliberately; that is a standing gap worth closing.

---

# §4 E4 — EVERY LEG ATTRIBUTED ⚠ **SUBSTANCE MET, COUNT NOT**

`parity/shock_battery_report.txt` prints **19 UNATTRIBUTED**, unchanged. Full working:
`FINDINGS_E4_ATTRIBUTION.md`. **All 19 are now explained:**

| class | count |
|---|---|
| **mechanical duplicates** of a sibling leg in the same shock | **6** |
| non-primary sensitivity arm whose **primary arm passes** | **1** |
| already carrying a written verdict in `equivalence_pin.txt` | **9** |
| attributed here for the first time | **3** |

⭐ **And one sentence explains the shape of the list:** **10 of 19 are a TIER-2 (PHASE) miss on a
leg whose registry entry excuses TIER 3 (magnitude) only; 9 are TIER-1 (SIGN) misses.** The
registry was written to excuse **magnitude**, and the twin's remaining misses are **phase and
sign**. Exactly one leg (`eps_c/gdp_pct`) has no registry entry at any tier.

⛔ **The count cannot be moved by a memo, and that is correct.** Rule P40 K6 forbids adding a
registry entry after seeing the miss it would excuse — that is the laundering §1.-125 refused.

### §4.1 WHAT IT WOULD COST TO MEET E4 MECHANICALLY

| # | change | legs moved | touches the model? |
|---|---|---|---|
| 1 | a read-only Check Z cross-reference in the shock battery (reporting only) | **9** | no |
| 2 | collapse duplicate legs so a sibling-determined leg is not double-counted | **6** | no |
| 3 | gate `tot.unattr` on `sh.primary`, to match the report's own banner | **1** | no |
| 4 | a future pass that *earns* registry entries for the three new attributions | **3** | no |

**Items 1-3 move 16 of 19 without touching the model.** All three re-baseline a published count,
which is why none was taken inside PHASE 0 (the §1.-107 class).

---

# §5 E5 — DEFECTS RULED ✅ **MET — and materially stronger than at handover**

All **33** Check Z DEFECT rows carry a written verdict and a named cause. **Zero are UNPINNED**,
and that was already true at handover — the driver's premise that they needed adjudicating was
stale.

⭐ **The real finding was one level down, and it is the §1.-166 decay recurring.**
`check_equivalence.py` verifies that a pin **LINE** exists with a **VERDICT** and **never reads the
note's CONTENT**. Of the 20 rows quoting a number, **9 were describing a leg the model no longer
has**, and two **denied the very defect they now carry**:

- `eps_wdr/business_investment_pct` read *"right sign, 81 % of magnitude … a PHASE defect, **NOT a
  sign one**"* against a live **tiers-123 sign miss** (−0.128212 @Q25 vs certified +0.145443 @Q41);
- `eps_g/policy_rate_ann_pp` read *"the twin **OVERSHOOTS** (+0.44155 @Q15)"* against a live
  **−0.059143 @Q23** — an overshoot that had crossed zero.

**What the nine say is the most useful thing in the pin: the twin has moved a long way under the
ports, in both directions.** Magnitude **paid** on four (`eps_wdr/policy_rate_ann_pp` 5.6× → 1.13×;
`eps_tot_perm/business_investment_pct` 43 % → **100.1 %**, now a pure phase defect;
`eps_tot_perm/imports_pct` 21 % → 76 %; `eps_s/imports_pct` 1.8× → 1.48×); **regressed** on three.

**All nine rewritten with live numbers, verdicts unchanged at OPEN, the ratchet still at ZERO, no
row out of the DEFECT set** — only the descriptions changed, from false to true, each keeping its
superseded text in brackets.

⭐ **And the guard that should have caught it now exists — Check Q**, in the sweep, grading
MATCH / DRIFT / STALE, with square brackets as the superseded-quote channel and **five controls
demonstrated to discriminate**. It then **fired correctly on its first real event** (PASS → FAIL
under the S1.2 probe, PASS again on restoration) — the §1.-56 demonstration it would otherwise
have needed staged.

---

# §6 E6 — COVERAGE STATED AND BOUNDED ⚠ **PARTIALLY MET**

**COVERAGE 133/377 = 35.3 %**, UNADJUDICATED 126, frontier fully adjudicated (§1.-241). Unchanged
this session — no rows were ported, by design: PHASE 4 was not started.

### §6.1 ⭐ WHAT DID MOVE: THE DEFLATOR CAP IS NOW **RULED**

Steps 2/5/8 of the objects packet are one data decision. **Both options the driver offered were
wrong, and checking was the whole job** (`FINDINGS_S3_1_NM_VA_DEFLATOR.md`):

- **(a) build it from ABS 5206 current-price ÷ chain-volume industry GVA — IMPOSSIBLE.** The
  workbook's own Index cell B6 reads **`Table 6. Gross Value Added by Industry, Chain volume
  measures`**; `Data1`/`Data2` are two halves of that one volume table. **There is no quarterly
  current-price industry GVA to divide by.** Building it would have manufactured a quarterly
  profile and called it a measurement.
- **(b) keep `AU_PQ`, a CPI — wrong substitute.** `data/au_domestic_deflators_q.csv` already
  carries the **ABS 5206 Table 5 Domestic Final Demand IPD** (`A2303726A`, 267 rows,
  1959Q3-2025Q4), and a controlled 2026-06-02 test in which **only the deflator changes** scores
  it **σ 0.5451, t 12.88, R² 0.6145 — GATE-1a PASS**, against the GDP-IPD's **0.1175, DW 0.321 —
  FAIL**. σ moved **4.6×** on the deflator swap alone, because a domestic absorption deflator
  strips the mining/ToT export-price contamination. ⭐ **And it is the fidelity direction:
  production's own `gamma_ulc_nm` / `gamma_uck_nm` were identified against it.**

> **RULED: the twin will not carry a MEASURED non-mining value-added deflator — none exists
> quarterly. The substitution is PERMANENT, and the substitute is `dfd_ipd`, NOT a CPI, with the
> residual expenditure-vs-value-added import-price wedge DISCLOSED and not closed.**

⭐ **A ruled cap is a production-ready property; an unruled one is a hole.**

### §6.2 THE CEILING, STATED PLAINLY

- the packet reaches **53.3 % at eight objects** and **59.4 % at twelve**;
- ⚠ **~36 rows are unlocked by no object at all.** The port does **not** converge to 100 %, and
  saying otherwise would be the most misleading sentence available here;
- `ln_Leff_cyc` (+8, the largest single object) is an **adjudicated SUBST** — the twin already has
  `AU_ELS_L`, a *different* object — and building production's version would put **two disagreeing
  labour aggregates in one model**. It needs a ruling before it needs code.

### §6.3 WHAT IT WOULD COST

Executing the `dfd_ipd` swap is a `data/` change ⇒ full battery + coherence probe + `diff_legs` +
sweep, on a **live** channel most blocks read, so nearly every leg moves. It needs its own prereg.
⚠ **And it is NOT a replacement of `AU_PQ`**, which is correctly a CPI where production uses one —
it is a **new observable** used where production uses `pQ_level_nm`. **Estimated unlock: the
packet's ~+24 rows**, the largest single move on the board. **Not claimed as achieved.**

---

# §7 E7 — REPRODUCIBLE ✅ **MET**

**Procedure (T1's, §1.-233, recipe in `dd_twin/BOOTSTRAP.md`):** `git clone` the repo to a scratch
path — **a cold clone, with ZERO `.mat` files** (`dbase.mat`, `supply_calib.mat` and every mint
are gitignored and rebuilt by the run) — then `zsh dd_twin/run_step.sh CLEAN2` inside it, and diff
against the main tree's `G0A`.

### §7.1 THE RESULT

| comparison | result |
|---|---|
| `.done` **verdict tokens** | **28 of 28 IDENTICAL** ⚠ the token list has since grown to **29** — the BGP coherence probe was wired into the battery at the close of this session (§7.4), *after* `CLEAN2` ran. 28 is what was measured and is left standing as the record |
| **guard sweep**, all 17 guards | **IDENTICAL** (13 PASS + A GREEN + H + Q; X 1 `beta_ct`; Z 33; U PASS; W FAIL) |
| **dimensions** | `endo 330 (aux 65) \| exo 115 \| param 683 \| mod_sha1 ef004854ab30` — identical |
| `dd_twin/model/consumption_joint.mod` | **byte-identical** |
| `parity/equivalence_legs.csv` | **byte-identical**; `diff_legs` — *"no leg changed — verdict, peak quarter or value. IDENTICAL."* |
| `aux/twin_model_object.json` | identical **except its provenance stamp** (`generated`, `repo_head`) — which is what a provenance stamp is for |
| monetary consumption peak | **−1.338689 % @Q18** in both, to every printed digit |
| `PILOT GATE` | ALL PASS in both |
| shock battery | `TIER 1 13 / TIER 2 63 / 82 of 83 / 19 UNATTRIBUTED` in both |

⇒ **A cold clone with no build artefacts reproduces every shipped number.**

### §7.2 ⭐⭐⭐ AND THE NEW MTIME STAMPS EARNED THEIR PLACE ON THE FIRST RUN

`CLEAN2`'s own token block shows the three PF exhibits at **`[09-01 10:02]`** while the battery's
legs ran **10:03-10:23**. **They are OLDER than the battery that printed them — inside a cold
clone.** They came from **git**, not from the run, exactly as in the main tree (§2.1), because
`pf_monetary_irf` refuses to run while phase-2 is at FAIL.

**Without the stamps added today, `CLEAN2`'s token block would have read as fully green on those
three lines.** The very first battery after the change made a reader able to see it at a glance.
That is trap 43 — *"report mtimes are the only proof a gate ran"* — made mechanical instead of
remembered.

### §7.3 A LATENT INSTANCE OF THE VERY DEFECT THIS LEG EXISTS TO CATCH — FOUND AND FIXED

T1 found `run_step.sh` hardcoding `cd /Users/davidstephan/Documents/AUSPAC`, so a clone's battery
silently ran against the **main tree**, and fixed it to derive the root from `$(dirname $0)/..`.
**`run_block_check.sh` still carried the identical hardcode** and was fixed today the same way.

⭐ **The lesson is the class, not the line: a fix applied to ONE file in a family is not applied to
the family.** `BOOTSTRAP.md` already states the rule — *"If a future runner needs the repo root,
derive it; never type it"* — and this file was the standing counter-example to it. All three
runners (`run_step.sh`, `run_block_check.sh`, `run_guard_sweep.sh`) now derive.

### §7.4 ⭐ AND ONE MORE CHECK BROUGHT INSIDE AUTOMATION

Writing §3 exposed that **the BGP coherence probe — which produces the ENTIRE evidence for E3 —
was in no automated path at all.** The three walls were only ever as fresh as the last time
somebody remembered to run it, and on 2026-09-01 that gap was live: the report predated the whole
session and this pack had to quote it on an *inference* rather than a measurement. Re-running it
changed exactly one line, its run stamp — **but that was luck, not a guarantee.**

⛔ **This is the same class as §1.-244**: a check kept outside automation goes stale silently,
whether it lives in a prose driver (Check H) or in a human habit (this one). `run_bgp_coherence_probe`
is now called by `run_step.sh` and its report is in the token list, which is why the count is 29
going forward. ⚠ **It has not yet been exercised inside a full battery** — the next battery is its
first, and that is the honest status.

⚠ **DISCLOSED:** `CLEAN2` was cloned at `e44e6a8d`, so it tested the **shipped** state and did
**not** include the `run_block_check.sh` fix (uncommitted at clone time). That fix is irrelevant to
this result — `CLEAN2` runs `run_step.sh`, which already derived — but it means the block-check
path itself has **not** been exercised from a clone. One block check in a fresh clone would close
that, and is the obvious first item for the next reproducibility pass.

---

# §8 E8 — DOCUMENTED ✅ **MET**

Check **I** PASS (40 dimension claims, 4 twin-scoped) · Check **P** PASS (30 IRF claims) ·
Check **G** PASS (added prose agrees with the live model) · Check **U** **PASS**.

⭐ **Check U was FAILING at handover and was repaired**, which is the substantive E8 work: five
stale claims corrected against the live reports — parity T2 `10 → 11` and `64 → 63` in
`S02_overview.tex`, `10 → 11` in `S11_properties.tex`, the population multiplier `0.721 → 0.717`,
the economy-wide coherence `0.0005 → 0.0004`, and `README.md`'s parity-1 business investment
`175.97 → 176.17 %`.

**Also folded in (S0.3):** a disclosure paragraph in `S02_overview.tex` recording **where the port
and the Australian data disagree most** — the twin's own sample rejects the imposed
error-correction speed in **all five** PAC hosts while accepting the imposed short-run persistence
in **three of five**. ⚠ Marked at the site as a **measurement pointer**, dated and citing
`research/t16_2026-09-01/T17_NLS_STANDARD_ERRORS.txt`, and **deliberately not registered in Check
U** — a registry entry pointing at a file no run regenerates would go stale silently, which is the
exact failure Check U exists to prevent.

**S0.3's decision itself: the three significant legs STAY PORTED.** `policy`'s inflation leg
(t = +3.03), `mining` (t = 3.47, z = +29.0) and `prices` (t = 2.71, z = +10.0) all have
significant native estimates that reject their ported values, and none is re-estimated: the twin
is a **port of production, not a rival estimate of the Australian economy**; §1.-136 FULL FIDELITY
FIRST stands; §1.-237's lesson is that a closer leg is not fidelity; and T17's `z` is a one-sample
statistic ignoring production's own estimation error, so it **overstates** every divergence.

---

# §9 THE KILLS, AS FULLY AS THE LANDINGS

⭐ **S1.2 / G24 is the session's most useful record, and it is a kill.** `FINDINGS_S1_2_G24_RETRY.md`.

`beta_ct` at production's own value **does not explode** — the refusal's stated mechanism is
refuted, and the 2026-08-29 explosion is an artefact of the probe's own design (the per-leg method
zeroed the other three tilts, breaking the same adding-up restriction in the opposite direction; a
restriction cannot be tested one element at a time).

**And on `monetary_irf` alone it looked like a clear win:** magnitude miss **0.8399 → 0.1074
(7.8× closer)**, reversion **restored** where the shipped model does not revert, parity-1 business
investment **176.17 % → 168.49 %** of certified, and the aggregate income loading back to
production's exact **−1.000000**.

**The full battery killed it:** shock-battery TIER 1 **sign** misses **13 → 23 (+10)**, Check Z
DEFECT **33 → 46**, **25 sign flips** across 136 legs, and **two ratchets fired in the blocking
direction** — `S4 TOTALGAP` is monotone-down and **rose 99 → 102**, `S5 INSIDE` is monotone-up and
**fell 12 → 9**. A ratchet is a **wall**, not a comparator.

⇒ **Had I judged on the exercise that motivated the hypothesis, I would have shipped ten new sign
misses.** That is §A.4's rule and §1.-237's *"a closer leg is not fidelity"*, both paying off in
one stage.

**G24 is now a sharper question than the one it was raised as:** not *"the twin cannot carry
production's coefficient"* but *"it can, and doing so trades one much-improved leg for ten new
sign misses and two broken ratchets."*

### §9.1 THE DEFECTS FOUND BY CONTROLS THAT REFUTED MY OWN FIRST READING

1. **`run_parity.m` aborts, and it is not `beta_ct`.** `dbase_updated.mat` is built incrementally
   by every block, but `consumption.m:45` loads the **base** database and `:1141` saves
   `dbase_updated` — and consumption runs **first**. So **a single-block check resets the shared
   database and discards ten blocks' contributions.** It is **gitignored**, so nothing shows.
   Fixed: `run_parity.m` now asserts the precondition by name.
2. **My `pe_ibnm_o` diagnosis was wrong** and the control said so — it fails identically at
   `beta_ct = 0`.
3. **I had the ARM A/B mapping backwards** until I read `shock_defs.m`, and was about to write
   "3 of the 19 are non-primary". It is **1**.

---

# §10 THE RECOMMENDATION, AND THE ONE LINE THE PRINCIPAL NEEDS

**Do not promote G10 to MET today.** Promote it when E2 clears, because E2 is not one abort — it
is the item that also makes E7's sibling (the Check W re-freeze) *impossible* and keeps three PF
exhibits from running at all.

> **The one line: rule on `pf_termpe`'s `AU_PQ` classification margin.** Adjudicate it at its
> measured distance (0.9949 of the 0.45 wall) with the arithmetic as the reason, and E2 clears,
> Check W becomes re-freezable, and the three PF exhibits run again — **all three from one
> ruling.**

**A reader who disagrees should check these, in this order:**

| claim | check it with |
|---|---|
| the three PF exhibits did not run | `stat` their mtimes against the battery's — or read the new `[mm-dd HH:MM]` stamps in any `.done` |
| the knife-edge, not a repair | `probes/pf_phase2_report.txt`, the per-host margin table |
| the 33 Z rows are now true | `python3 dd_twin/aux/check_pin_freshness.py` |
| the G24 kill | `research/g10_2026-09-01/FINDINGS_S1_2_G24_RETRY.md` §6, and `dd_twin/G24A.done` |
| no quarterly AU non-mining VA deflator | `abs_5206_industry_gva.xlsx`, Index cell **B6** |
| the twin is unchanged by all of this | `git diff --quiet dd_twin/model/consumption_joint.mod` |
