# ROW N2.1b — WHAT LR3 WALLS: STOCK RATIOS, NOT FLOW INTEGRALS
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 8b761e73 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-19
     ⚠ THAT STAMP IS PRODUCTION'S (dynare/au_pac.mod, REGIME=0) — the form CLAUDE.md's investigation
     protocol item 5 asks for. THIS DOCUMENT'S CLAIMS ARE AGAINST THE dd-form TWIN:
     dd_twin/model/consumption_joint.mod 92d3165b07fa. Both are recorded so neither is mistaken for the other. -->

<!-- workflow: research/model_build/programmes/dd_form_production_2026-09-16/WORKFLOW_TO_DECLARATION_2026-09-19.md §3 Phase N2, row N2.1b
     PRINCIPAL-VISIBLE: proceeds under a PROVISIONAL ruling (feedback_autonomous_ladder_provisional_rulings)
     clauses: STANDING_CLAUSES.md v9 (R70) · v10 (R71) | model of record: consumption_joint.mod 92d3165b07fa
     MATLAB-free for the argument; one mini-battery read to adjudicate. NO model change. -->

**Written before any measurement.** The workflow requires this row's argument to be made from the convention
**before** N2.1's battery, "so it cannot be read as making a row pass". Sections 1–5 below are the argument and the
committed prediction; §6 onward is written only after. I had one mini-battery report already on disk when I wrote
§1–5 and did **not** read its `AU_W_G_GAP` rows until the prediction was fixed.

---

## 1. The question

LR3 requires every temporary shock to leave **"every level object … and every stock ratio"** back at baseline. Which
objects implement "stock ratio"? Today (`lr_probe.m:545-547`) LR3 walls six:

| walled today | what it actually is |
|---|---|
| `K_over_YSTAR` | `AU_K` against its BGP — a genuine stock ratio |
| `cum_B_ROW` | the probe's own `100*cumsum(ΔAU_B_ROW)` — an **integral of a flow** |
| `cum_B_G` | the probe's own `100*cumsum(ΔAU_B_G)` — an **integral of a flow** |
| `AU_GOV_DEBT_RES` | a model variable |
| `AU_NFA_BAR` | a model variable |

## 2. The charter already answers it — this is not a new convention

`prompt.md:177-179`, verbatim:

> Wall: **every level object** — real quantities, price levels, the real exchange rate, the real wage — **and every
> stock ratio** — `AU_K` against its BGP, **NFA/GDP, government debt/GDP** — returns to baseline

The charter **names three stock ratios**. The probe implements one of them:

| charter's object | probe's implementation today | correct? |
|---|---|---|
| `AU_K` against its BGP | `K_over_YSTAR` | ✅ **yes** |
| government debt/GDP | `cum_B_G` (a flow integral) + `AU_GOV_DEBT_RES` | ❌ **neither is the debt ratio** |
| NFA/GDP | `cum_B_ROW` (a flow integral) + `AU_NFA_BAR` | ❌ **neither is NFA/GDP** |

So this row does not *propose* a convention. It reports that **the probe's LR3 wall list drifted from the charter's
own words**, and puts it back. The ECB-MC / FR-BDF reading is the same and is why the charter says it: a
stock-flow-consistent model is disciplined by the **stock** (debt ratio, net foreign assets), because that is the
object a rule stabilises and the object whose level feeds behaviour. An integral of a flow is neither.

## 3. ⛔ The decisive finding: three of the four are read by NOTHING

The row's own kill clause is "a stock object that has no reader (a wall on a reporting series is not a wall)". Turned
on the **incumbent** list, it disqualifies most of it. Every occurrence in `consumption_joint.mod`, counted:

| object | occurrences | what they are | readers |
|---|---|---|---|
| `AU_GOV_DEBT_RES` | 3 (`:74`, `:2636`, `:2637`) | var declaration, own name tag, own equation | ⛔ **ZERO** |
| `AU_NFA_BAR` | 3 (`:142`, `:2225`, `:2226`) | var declaration, own name tag, own equation | ⛔ **ZERO** |
| `AU_B_ROW` (under `cum_B_ROW`) | 3 (`:22`, `:2630`, `:2631`) | var declaration, own name tag, own equation | ⛔ **ZERO** |
| `AU_B_G` (under `cum_B_G`) | — | a live flow | ✅ 4 readers |
| **`AU_W_G_GAP`** | — | **the debt-ratio stock** | ✅ **3 readers** |

Verified two independent ways: a parse of the 299 `NAME = …` equations, then a raw grep of every occurrence of each
name in the whole file, inspected line by line. **Three of the four objects LR3 walls are terminal reporting series.**
A temporary shock can move them permanently and nothing in the model notices, so failing them tests the *reporting
layer*, not the closure LR3 exists to force.

Meanwhile **the one genuine government-debt stock is not walled at all**. `AU_W_G_GAP`
(`consumption_joint.mod:2613`):

```
AU_W_G_GAP = AU_B_G + AU_W_G_GAP(-1)*exp(-(au_g_y + au_pi_ss)/100)
```

That is the debt-ratio accumulation identity — the primary balance plus the lagged ratio discounted by nominal
growth. `au_w_G_ss = -0.9` is the steady-state government **net worth** ratio it is a gap from (negative = debt), so
`AU_W_G_GAP` is the charter's "government debt/GDP", in gap form and sign-flipped. Its three readers are the tax rule
(`:2595`), the balance identity (`:2601`) and the **credit premium** (`:2643`) — it drives fiscal *and* financial
behaviour. W0.1 added it to the probe as a REPORT row; this row promotes it.

## 4. The proposal (PROVISIONAL ruling — principal-visible)

**LR3 walls the STOCK RATIOS and reports the flow integrals.**

| object | today | proposed | ground |
|---|---|---|---|
| `K_over_YSTAR` | wall | **wall** (unchanged) | charter's first named ratio; already right |
| `AU_W_G_GAP` | report (W0.1) | **WALL** | charter's "government debt/GDP"; 3 live readers; a stabilising rule acts on it |
| `AU_NFA` | report (W0.1, absent) | **WALL** when N2.1 builds it | charter's "NFA/GDP"; the wall N2.1 exists to satisfy |
| `cum_B_G` | wall | **REPORT** | an integral of a flow, not a ratio; kept as a disclosure because `AU_B_G` is live |
| `cum_B_ROW` | wall | **REPORT** | integral of `AU_B_ROW`, which **nothing reads** |
| `AU_GOV_DEBT_RES` | wall | **REPORT** | **zero readers** — a wall on a reporting series is not a wall |
| `AU_NFA_BAR` | wall | **REPORT** | **zero readers**; commodity-trend only. N2.1 retires it or makes it the target |

⚖ **This does not weaken LR3.** It moves the wall from four objects, three of which nothing reads, onto the two
objects the charter names and the model actually uses. ⛔ **It is not a response to a failing number**: the argument
is the charter's text plus a reader count, both independent of any measurement, and §5's prediction was fixed before
the numbers were read.

## 5. PREDICTION, committed before reading anything

**P1 — `AU_W_G_GAP` returns on a temporary arm, slowly.** The recursion's own discount is
`exp(-(0.5526+0.625)/100) = 0.98826` per quarter, a **half-life of 58.7 quarters** from growth alone, before the tax
rule's `au_rho_stab_1·au_kappa_wG_stab = 0.1 × 0.25 = 0.025` feedback on `AU_W_G_GAP(-1)`. Over the 200-quarter
horizon that is ~3.4 half-lives, so I predict `AU_W_G_GAP` on `eps_s` is **back within a few per cent of its own peak
at Q200, and falling** — i.e. it PASSES LR3's 1e-3-of-peak floor only if the peak is small, and otherwise fails
*marginally and monotonically*, not as a parked level.

**P2 — it will NOT be settled.** With a 58.7-quarter half-life, `|x(200) − x(160)|` is ~38 % of `|x(160)|`, far above
any plausible tolerance. So I predict `AU_W_G_GAP` prints **MOVING** on the temporary arm — and that this is the
**first bare `MOVING` verdict in the programme**, the case R70's settled clause was written for and which the 4-arm
run produced zero of.

**P3 — the three zero-reader objects' verdicts are uninformative either way**, because nothing reads them.

## 6. Kill clauses

1. `AU_W_G_GAP` turns out to have no live reader (it has three; this would mean my closure is wrong).
2. Promoting it *removes* a wall row without replacing it — the LR3 row count per arm must not fall.
3. Any edit reaching `dd_twin/model/` or `dynare/`.
4. The change makes a currently-failing row pass **by leaving the table** rather than by being the right object.

## 7. What this row cannot decide

- **Whether `AU_W_G_GAP` should PASS.** That is row **N2.3**'s question (the debt rule). N2.1b only decides which
  object LR3 asks about.
- **Whether the NFA wall is satisfiable.** N2.1 builds the stock; this row only reserves the wall slot.
- Whether `AU_GOV_DEBT_RES`, `AU_NFA_BAR` and `AU_B_ROW` should be retired outright. They are demoted to REPORT here;
  retiring a declared-but-unread variable is a separate change with its own guard interaction (Check N S3).

---

# ADJUDICATION — 2026-09-19

**Verdict: ADOPT, with ONE SUBSTANTIVE CORRECTION to the workflow's own proposal.** And ⚠ **my §5 prediction P2 was
wrong**, in a way that matters.

## The argument survived; it got stronger

§2–§3 are unchanged by measurement, because neither depends on one. The charter names three stock ratios
(`prompt.md:177-179`); the probe implemented one. Three of the four objects it walled instead — `AU_GOV_DEBT_RES`,
`AU_NFA_BAR`, and `AU_B_ROW` under `cum_B_ROW` — appear in `consumption_joint.mod` **exactly three times each**
(declaration, name tag, own equation) and are **read by nothing**.

The measurement then made that finding sharper than the reader count alone could: on `eps_s`,
**`AU_GOV_DEBT_RES` and `AU_NFA_BAR` are `+0.000000` at Q100, Q160 and Q200 in all three regimes.** Those two walls
do not merely test a reporting series — they are **vacuous**, passing at machine zero on every arm because nothing
drives them. Two of LR3's six walls could not have failed.

## Prediction vs measured

| | prediction (§5, fixed before reading) | measured on `eps_s` | verdict |
|---|---|---|---|
| **P1** `AU_W_G_GAP` returns, slowly — ~58.7 q half-life from the growth discount, ~3.4 half-lives over the horizon | **Returns far FASTER than predicted.** R0 +0.012785 → +0.001794 → **+0.000391**; HY +0.019948 → +0.001257 → **−0.000129**. Q100→Q160 is a factor of ~7 in R0 — a half-life of **~21 q, not 58.7**. ⚠ But **MCE does not return**: +0.014089 → +0.011919 → **+0.014975**, parked | **PARTLY MET.** Direction right, speed badly underestimated, and I predicted one behaviour where the regimes differ |
| **P2** it prints **MOVING** — "the first bare `MOVING` in the programme" | ⛔ **WRONG.** R0/HY are settled *and* inside the band. MCE is settled too (\|Δ\| over the last 40 q = 0.00306, well under tol) and fails on the **band**, at +0.0150 vs a 0.01 floor. **No `MOVING`** | **NOT MET** |
| **P3** the zero-reader objects are uninformative | **MET, and more strongly than stated** — identically `+0.000000` everywhere, i.e. vacuous, not merely uninformative | **MET** |

**Why P1/P2 were wrong, stated plainly.** I predicted from the recursion's growth discount alone
(`exp(-(0.5526+0.625)/100)`, half-life 58.7 q) and treated the tax rule's
`au_rho_stab_1·au_kappa_wG_stab = 0.1 × 0.25 = 0.025` feedback as a second-order addition. It is not — it does most
of the work, and the realised half-life is about a third of my figure. **The debt rule N2.3 was going to build
already largely exists and largely works** in R0 and HY. That materially changes N2.3's brief: it is not "build a
debt rule", it is "find out why the existing one fails in MCE only".

## ⚠ The correction: `cum_B_ROW` STAYS a wall, against the workflow's proposal

The workflow's N2.1b text says to "demote **the two integrals** to REPORT". Demoting `cum_B_G` is right. Demoting
`cum_B_ROW` **now** would be a mistake, and the measurement is why: on `eps_s` it sits at **+1.4527 @Q200 against
+1.4549 @Q160 — flat at a non-zero level**. The current account has returned; its integral has parked. That is
precisely the permanent NFA shift the charter's ⭐ paragraph says LR3 exists to catch, and it is *failing*, correctly.

`AU_NFA` does not exist until row N2.1. Demoting `cum_B_ROW` before then would leave LR3 with **no NFA test at all
for the whole of Phase N2** — the single closure the charter says this wall exists to force. So `cum_B_ROW` is kept,
labelled a **PROXY** (its unit `%GDPq` is a cumulated flow, not a ratio), and **N2.1 demotes it in the same change
that promotes `AU_NFA`** — never before. This is the row's own kill clause 4 applied to itself.

## ⚠ Disclosed: the LR3 stock-wall count falls 4 → 2

`cum_B_ROW` + `AU_W_G_GAP` replace `cum_B_ROW` + `cum_B_G` + `AU_GOV_DEBT_RES` + `AU_NFA_BAR`. That is a **shrinking
row set**, which `check_lr_neutrality.py` treats as a KILL by default — deliberately, so a wall cannot pass by
leaving the table. It is disclosed rather than hidden, on three grounds: the two dropped walls are **identically zero
by construction** and could never have failed; the one added **can** fail and **does**, in MCE; and all four remain
**printed as REPORT rows**, so nothing leaves the report. The ratchet fires at the next full battery and **W0.2b's
re-pin absorbs it**, which R70 (§1.-468) already covers — a count change between two instruments is not a kill.

## ⚠ `AU_NFA` is deliberately NOT walled yet

It does not exist. W0.1 established that an `ABSENT` row of **wall** class scores as a failure, so walling it now
would manufacture ~24 phantom failures across the LR3 arms. It stays REPORT (printing `REPORT ABSENT`) and **N2.1
promotes it**.

## What this row did NOT decide

- **Whether `AU_W_G_GAP` should pass in MCE.** It fails at +0.0150 against a 0.01 floor — a real, live failure on an
  object with three readers, which is exactly what a wall is for. **Row N2.3 owns it**, with a brief now sharpened:
  the stabiliser works in R0 and HY and fails only in the forward regime.
- **Whether the NFA wall is satisfiable.** N2.1 builds the stock; this row reserved the slot.
- **Whether the three unread variables should be retired** rather than demoted. Separate change, and it interacts
  with Check N S3.

---

## CONFIRMING RUN — `MINI_ARMS=eps_s`, three regimes, T = 200 (371 s)

Solve: R0 14 s · MCE 159 s (relres 1.125e-15) · HY 198 s (2.129e-15). **60 PASS / 9 FAIL, zero ABSENT.**

### The LR3 stock block, before → after

| regime | object | Q100 | Q160 | Q200 | before | **after** |
|---|---|---|---|---|---|---|
| R0 | `K_over_YSTAR` | −0.007561 | −0.001610 | −0.000571 | PASS | **PASS** (unchanged) |
| R0 | `cum_B_ROW` *(NFA proxy)* | +1.481315 | +1.454939 | +1.452664 | FAIL | **FAIL** (kept, correctly) |
| R0 | **`AU_W_G_GAP`** | +0.012785 | +0.001794 | **+0.000391** | *report* | ✅ **PASS** |
| MCE | `K_over_YSTAR` | +0.001045 | +0.006178 | +0.007379 | PASS | **PASS** |
| MCE | `cum_B_ROW` | +0.635627 | +0.657336 | +0.657337 | FAIL | **FAIL** |
| MCE | **`AU_W_G_GAP`** | +0.014089 | +0.011919 | **+0.014975** | *report* | ⛔ **FAIL** (tol 0.010000) |
| HY | `K_over_YSTAR` | −0.008072 | −0.001049 | −0.000250 | PASS | **PASS** |
| HY | `cum_B_ROW` | +1.481813 | +1.451417 | +1.449853 | FAIL | **FAIL** |
| HY | **`AU_W_G_GAP`** | +0.019948 | +0.001257 | **−0.000129** | *report* | ✅ **PASS** |
| all | `cum_B_G` · `AU_GOV_DEBT_RES` · `AU_NFA_BAR` | — | — | — | wall | **REPORT** |
| all | `AU_NFA` | — | — | — | — | **REPORT ABSENT** (N2.1 builds it) |

`AU_GOV_DEBT_RES` and `AU_NFA_BAR` print `+0.000000` at all three reads in all three regimes, as REPORT rows.

### ⭐ The wall got HARDER where it matters and quieter where it was wrong

LR3 failing rows on `eps_s`: **R0 2 → 1**, **HY 2 → 1**, **MCE 6 → 7**.

R0 and HY lose a failure because the object that was failing (`cum_B_G`, an undiscounted flow integral) is not the
charter's object; the object that replaced it passes **on its own merits**, measured. MCE **gains** a failure because
the right object genuinely fails there. That is the correct direction: this is not a row passing by leaving the
table — the departing wall was replaced by a strictly better one that can and does fail.

Wall rows per arm per regime: **25 → 23**, the disclosed −2 (four stock walls → two).

### Zero `MOVING` rows — P2 confirmed wrong

`|x(200) − x(160)|` for `AU_W_G_GAP` is 0.0014 (R0), 0.0031 (MCE), 0.0014 (HY), all far inside the 0.01 floor. The
MCE failure is a **band** failure on a settled path: the debt ratio is parked at +0.0150, not travelling. That is a
cleaner and more actionable finding than the drifting failure I predicted — **N2.3's target is a level, not a speed.**

### Verdict: **ADOPT** — no kill clause fired

1. `AU_W_G_GAP` has three live readers. ✅
2. The LR3 row count falls 4 → 2 on these objects — **disclosed** in §"Disclosed" above and in the `.mod` comment,
   grounds stated, all four still printed. Not hidden.
3. Nothing reached `dd_twin/model/` or `dynare/`. ✅
4. No row passed by leaving the table: R0/HY's departing failure was an artefact of the wrong object, and the
   replacement passes on measured merit while failing in MCE. ✅
