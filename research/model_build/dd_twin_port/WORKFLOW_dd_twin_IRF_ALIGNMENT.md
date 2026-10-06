# ⛔ STANDING WORKFLOW — aligning the dd/PF twin's impulse responses with production's

> ⛔⛔⛔ **SUPERSEDED 2026-08-25 by `research/model_build/dd_twin_port/WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md`.**
> **DO NOT WORK FROM THIS DOCUMENT.** It optimises the wrong objective: it treats the IRF gap as the
> work-list and asks, per leg, whether a difference is *licensed*. The principal's ruling (§1.-136)
> is that the twin must **RECREATE PRODUCTION**, so there are no differences to license. The five
> "never ports" ledger rows this document's inventory is built on were ratified **one day after**
> that ruling, under a delegated ledger ruling, on a cost/benefit §1.-168(5) has since measured
> wrong. ⭑ **Its MEASUREMENTS all stand and are reused by the successor; its VERDICTS do not.**


<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 6bedf259de8e | repo-head: 0cc7836d | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-25 -->

**What this is.** The multi-session programme that carries the twin from `TOTALGAP = 99` to
`TOTALGAP = 0`. It is **not** a session driver — the live driver is always named in
`research/open project issues.md` §1's pointer, and it is currently
`research/sessions_archive/NEXT_SESSION_dd_twin_TOT_BUNDLE.md`. This document says **what the whole job is, in what
order, why that order, and how a session is run**. A driver executes one slice of it.

**What it is not.** It is **not authoritative for rulings** — the register is. It is **not
authoritative for parameter values** — the compiled model is. Where this document quotes a number it
is a pointer, and a session must re-derive it. Everything here was measured on
`0cc7836d`; **re-measure before quoting** (§6.1).

---

## §1 THE TARGET, AND WHAT "ALIGNED" MEANS EXACTLY

### 1.1 The measurement
`dd_twin/parity/equivalence_battery.m` compares the twin against **ten certified production shocks**
(`research/comparators/standard_shocks_2026-08-19/csv/`, generated once at model-sha1 `81152876…`, production
**READ-ONLY and never re-run**) across **13 certified legs**, giving **136 adjudicated legs** (of
which 18 are NULL — no twin counterpart, and named as such).

Each leg is scored on **three tiers**, against the band ruled in `BAND_PROPOSAL.md` §4 and typed once
in `equivalence_battery.m:44-45`:

| tier | test | band |
|---|---|---|
| **1** | does the twin carry the certified **sign**? | exact |
| **2** | **phase** — `dq = twin_q − cert_q` | `|dq| ≤ 1` (CERTIFICATE), `≤ 8` (CHAIN, diagnostic) |
| **3** | **magnitude** — `lr = ln(|twin|/|cert|)` | `≤ ln(1.07)` (CERTIFICATE), `≤ ln(1.36)` (CHAIN) |

⚠ **Permanent legs** (certified peak quarter `≥ 0.95·H`) are scored **level-at-horizon with no phase
term** (P40 C2). ⚠ **The tier-1 statistic is `max|·|`, which is DISCONTINUOUS on a biphasic path**
(72 of 117 twin legs and 73 of production's are biphasic, §1.-166(1)). **T1b** — the twin's sign at
*production's own peak quarter* — labels every tier-1 miss `INVERTED` or `LOBE-ORDER` and is
**report-only** (§1.-167(2)). **Read `equivalence_report.txt` §3.1 before calling any sign
structural.**

### 1.2 The scoreboard
`TOTALGAP = DEFECT + ATTRIBUTED-UNPORTED`, ratcheted in `dd_twin/aux/equivalence_pin.txt`.
**The DEFECT ratchet is pinned at ZERO** — a new DEFECT is a stop.

⭑⭑⭑ **DONE IS NOT "136 LEGS INSIDE THE BAND", AND MISREADING THAT WOULD MAKE THE JOB IMPOSSIBLE.**
`TOTALGAP = 0` means every leg is **either** inside the certificate band **or** licensed by a
**RATIFIED** ledger row — a charter absence the principal has ruled the twin will never have (today:
`PD-1` the five-way industry disaggregation, `PD-4`, `PD-5`). So the endgame has **two exits per
leg**, and the second one is a *ruling*, not a port:

```
        leg
         |
   +-----+------------------------------+
   |                                    |
 PORTABLE?                        NOT PORTABLE
   |                                    |
 port it -> INSIDE                convert its licence from
   |                              PORT (unported, counts) to
 still outside?                   RATIFIED (charter, does not)
   |                                    |
 measure why; it is                  PRINCIPAL'S ACT
 a new DEFECT or a
 restated ledger row
```

**Every session is doing one of exactly three things:** moving a leg INSIDE, moving a licence from
PORT to RATIFIED (or the reverse, when a ground decays), or **measuring which of those two a leg
needs**. Anything else is not progress.

### 1.3 The census on `0cc7836d`

| verdict | n | in TOTALGAP? |
|---|---|---|
| **DEFECT** | **24** | ✅ yes |
| **ATTRIBUTED (unported: …)** | **75** | ✅ yes |
| INSIDE | 12 | no |
| NULL (no twin counterpart, named) | 18 | no |
| CERT-NEGLIGIBLE (certified peak < 1e-2) | 6 | no |
| OBJECT-MISMATCH (P40 C4, `eps_ustar`/u_rate) | 1 | no |
| **total legs** | **136** | **TOTALGAP = 99** |

---

## §2 THE GAP, FULLY INVENTORIED — this is the work-list, and it is finite

### 2.1 The 75 ATTRIBUTED-UNPORTED legs, by owning block

| block | legs | ledger row / tiers | what it actually owes (verify before believing — §4.1) |
|---|---|---|---|
| **employment** | **15** | `UP-employment` 23 | belief companion (P67) + the Okun/participation object — **§1.-150 measured it is reachable only once P68 ports** |
| **fiscal** | **10** | `UP-fiscal` **123** | ⛔ **BOTH STATED GROUNDS ARE PAID — see §3.1. This is the board's largest live ledger defect.** |
| **pQ** | 8 | `UP-pQ` 23 | `a_pQ_GST`, `theta_rer` (**needs a de-drifted VA price**), `rho_pQ_aux`, D3 |
| **supply** | 7 | `UP-supply` / `-wdr` 23 | `AU_UBAR` exogenous level vs AR(0.97); population double-carry; `kappa_xq` absent |
| **ib_nm** | 7 | `UP-ib_nm` 23 | companion + speeds + `tau_CIT`; the §1.-79 D2 rate-channel debt |
| **housing** | 7 | `UP-housing` 23 | `a_ih_ph`, `a_ih_pnew`, `c_eg` — **P69, blocked on a dwelling deflator** |
| **financial** | 7 | `UP-financial` 23 | ⚠ **ground MISDESCRIBED (§1.-169(2))**; foreign rate absent; 10y form |
| **imports** | 5 | `UP-imports` 3 | energy sub-block folded; `q_iad_*`; the relative import price |
| **exports** | 4 | `UP-exports` 3 | farm capacity substituted; the four `xdd_absm` sub-terms |
| **wages** | 2 | `UP-wages` 23 | speeds-only port; D3 |
| **policy** | 2 | `UP-policy` 3 | belief companion's anchor anticipation; the §1.-79 wedge |
| **consumption-remainder** | 1 | `UP-consumption-remainder` 3 | NW-L wealth/HtM/DSR legs; the `phi_fo` mining slice |

### 2.2 The 24 DEFECTs, by the object that owns them

| object | DEFECTs | status |
|---|---|---|
| ⚖ the **ToT expansion bundle** (`eps_tot_perm`) | **5** | §1.-169 — `s_bar` pays 3 tier-1 signs, cannot land alone. **PRINCIPAL'S.** |
| ⚖ **§1.-84's COMMON TREND** (`eps_wdr`) | **4** | **PRINCIPAL'S**; would re-baseline every IRF |
| ⚖ **`UP-pQ`'s de-drifted VA price** (`eps_pibar_au`) | **3** | **PRINCIPAL'S**; needs a VA deflator the panel lacks |
| the **FX gap** (`eps_i`/exports) | 1 | closed-negative by P65 §5; §1.-169(6) re-routes it, **unverified by re-solve** |
| `eps_s` (IB, consumption, dwelling, imports) | 4 | session work — the LOBE-ORDER question |
| `eps_g` (exports, imports, policy ×2) | 4 | session work — **the only cluster with no named principal-owned blocker** |
| `eps_c` (IB, policy ×2) | 3 | session work; the two policy legs are INHERITED from unemployment |

### 2.3 ⭑⭑⭑ THE LEVERAGE MAP — what unblocks what, and why the order below is what it is

```
  §1.-84 COMMON TREND (AU_WDR_L: one growth rate across history / projection / trend switch)
        |
        +---> unblocks P68 (the supply block's unemployment law; KILLED §1.-160 for want of it)
        |            |
        |            +---> UP-employment  15 UNPORTED   <-- the single largest block
        |            +---> UP-supply       7 UNPORTED
        |
        +---> eps_wdr's 4 DEFECTs (+ the 4.9x-hot eps_wdr unemployment leg)
                                                        TOTAL REACH: 26 of 99

  the ToT EXPANSION BUNDLE (s_bar + ib_nm/mining + P69 dwelling + fiscal + consumption)
        +---> eps_tot_perm's 5 DEFECTs + its ATTRIBUTED legs
        +---> pays 3 of the 6 INVERTED tier-1 misses           REACH: ~10 of 99

  UP-pQ's DE-DRIFTED VA PRICE (a new data bridge)
        +---> eps_pibar_au's 3 DEFECTs (exports, imports, RER)
        +---> pQ's 8 UNPORTED                                  REACH: 11 of 99

  UP-fiscal RESTATEMENT (grounds already paid by P66 -- §3.1)
        +---> re-adjudicates 10 legs; DEFECT count RISES       REACH: 10 of 99
```

⭑ **Three principal-owned objects sit on 47 of the 99.** That is the central fact of the current
board, and it is why §4's session loop puts *measurement that sharpens a routed decision* above
*porting whatever is nearest*.

---

## §3 THE FOUR WORKSTREAMS

### W1 — LEDGER INTEGRITY. **Do this first and keep doing it.**
> *A licence that survives the port that paid it hides a live IRF gap. §1.-155 established that
> ledger grounds decay; §1.-169(10) is the worked verification; §3.1 below is a live case.*

**W1.1 ⛔⭑⭑⭑ `UP-fiscal` — BOTH GROUNDS ARE PAID. Highest-value single item on the board.** `[stated]`

The row reads: *"AU_G_O share rule on LAGGED ACTUAL GDP vs production's `ln_G` ECM to POTENTIAL with
`phi_g = 0` — OPPOSITE SIGN BY CONSTRUCTION (C-2); **speeds**."*

Both are paid, and the twin's own sources say so:
- **the C-2 object**: `AU_G_O = … + au_g_share*AU_YSTAR_L(-1)` (`consumption_joint.mod:1037`) —
  **potential**, not actual. `dd_twin/blocks/fiscal.mod:107`: *"Reading `AU_YSTAR_L` instead is what
  pays it."*
- **the speeds**: `fiscal_block_report.txt` — `au_ecm_pac_g = 0.05 ← b0_g`, `au_g_pac_L1 = 0.85 ←
  rho_g`, `au_g_g = 0.75 ← g_g`, **"PORT LANDED (live values equal production's to 1e-12) : true"**.

⭑ **`UP-fiscal` is one of only THREE rows that license a tier-1 SIGN, and the only one that does so
on `*`** (the others are `UP-employment-pop`, scoped to `eps_pop_bar`, and `UP-financial-null`, scoped
to `eps_ibar_us`). It covers **10 legs**, and `eps_wdr`/govt_consumption is **using that tier-1
licence right now** (tiers `13`).

⛔ **WHY CHECK L DID NOT CATCH IT, AND THIS IS THE TRANSFERABLE PART:** Check L matches a row's cited
grounds against **parameter names**. `UP-fiscal`'s speeds ground is stated in **prose** — the single
word *"speeds"* — and its object ground is an **equation-structure** claim. **A ground stated in
prose rather than by name is invisible to a name-matching guard.** See W4.2.

⚖ **ROUTING, and it is not simple.** Restating the row **is** within standing authority (*"a
restatement a landed port PAID"*). But the restatement plausibly moves up to **10 legs from
ATTRIBUTED-UNPORTED to DEFECT**, and the **DEFECT ratchet is pinned at ZERO**. `TOTALGAP` would not
move (both verdicts count) but `DEFECT` would rise from 24 toward 34. **So: take the restatement and
the measurement; the DEFECT re-pin is the principal's.** ⭑ §1.-167(1) already ruled that a tightening
correctly shows as a worse score — **disclose it as what it is and do not soften it.**
⚠ **Do not assume the row is empty.** The twin ships **government consumption only** — no government
investment block, and `govt_investment_pct` is a NULL leg. That is genuine remaining content and it
belongs in the restated grounds.

**W1.2 Audit the other 17 PORT rows the same way.** For each: take the row's grounds sentence by
sentence, and for each clause find the compiled-model `file:line` that makes it true or false.
Rows already verified: `UP-exports`, `UP-imports` (§1.-169(10)); `UP-financial` (ground
**misdescribed**, §1.-169(2) — the twin is one *term* short of the certified column, not "one
deflator short of a different object"). **15 rows unverified.**
⭑ **Deliverable: a table with a `file:line` per clause and a PAID / OPEN / MISDESCRIBED verdict.**
Expect the DEFECT count to rise. That is the point.

### W2 — MEASUREMENT-ONLY ROUTING. **Cheap, unblocked, and it sharpens the principal's queue.**
> *Every one of these is a probe. None changes the model. All are takeable without a ruling.*

**W2.1 Re-solve the FX attribution.** §1.-169(6) claims by **superposition, not re-solve**, that
`eps_i`/exports (`lr −2.001`) is ~90 % the twin's RER being 10.4× too small, and `eps_pibar_au`/
exports' sign defect is the RER being wrong-signed. Force `AU_S_GAP` onto production's certified RER
path through `res_AU_S_GAP` (an exogenous ⇒ **exact re-solve**) and read the export legs.
**Falsification: if `eps_i`/exports stays outside `|lr| ≤ 0.36`, the attribution is WITHDRAWN** and
the export DEFECT is trade-block work after all. ⚠ Settles **attribution, not a port** —
`alpha_s_pi`/`alpha_s_rlong`/`alpha_s_nfa` are closed-negative (P65 §5). *(= the live driver's §3.2.)*

**W2.2 Settle §1.-167(2)'s T1b trigger.** Trigger, pre-registered: *"when the residual DEFECTs are
all LOBE-ORDER, the label is doing the scoring anyway and the change becomes free."* `[inferred]`
from two tables written at different passes: `s_bar` pays 3 of the 6 INVERTED tier-1 misses, leaving
`eps_pibar_au`/RER, `eps_wdr`/IB and `eps_wdr`/RER — **all three principal-owned**. **Recompute from
`equivalence_report.txt` §3.1 and `biphasic_legs.csv` directly.** The promotion is the principal's.

**W2.3 Price each principal-owned decision before it is put.** For the ToT bundle this is done
(`SCOPING_P72` §4). Do the same for **§1.-84**: measure what a common `AU_WDR_L` growth rate would do
to the pinned trend-OFF legs and to the parity record **before** the principal is asked to accept a
re-baselining of every IRF. ⚠ This is the most expensive measurement on the board and the most
valuable — 26 of 99 legs sit behind it.

**W2.4 The `eps_g` cluster** — 4 DEFECTs and **no named principal-owned blocker**, so it is wholly a
session's. Start from a real negative result: `eps_g`/imports is the leg the `(1−beta0_pm)` scalar
makes **worse** (§1.-169(9), prediction C2 failed), so its cause is **not** the import price
elasticity. `eps_g`/exports is **NEAR(chain), missing on PHASE alone** (`dq +5`).

### W3 — THE PAYABLE PORTS. **Only what clears the half-port test.**
> ⛔ **THE STANDING TEST, ruled at §1.-167(5) (P69) and re-affirmed by measurement at §1.-169 (P72):
> a port that is knowably or measurably wrong-signed on any leg does NOT land alone.** Before
> pre-registering any port, do the **coefficient arithmetic** (§1.-168(7)'s P70 lesson: one read
> killed a whole step) **and** the **collateral scan** (which other legs does the object touch?).

Currently payable-in-principle, in the order their blockers clear:

| # | port | blocked on | reach |
|---|---|---|---|
| 1 | **`s_bar` + the ToT expansion bundle** | principal (§3.1 of the live driver) | 5 DEFECT + `eps_tot_perm` ATTRIBUTED |
| 2 | **P68 → `UP-employment` / `UP-supply`** | §1.-84 common trend | 22 UNPORTED + 4 DEFECT |
| 3 | **P69 dwelling (a+b together or neither)** | a dwelling-investment deflator (data) | 7 UNPORTED + 1 DEFECT; **also a bundle member of #1** |
| 4 | **`UP-pQ`'s `theta_rer`** | a de-drifted **VA** price (data) | 8 UNPORTED + 3 DEFECT |
| 5 | **`UP-ib_nm` companion + speeds + `tau_CIT`** | nothing named — **verify under W1.2** | 7 UNPORTED + up to 4 IB DEFECT |
| 6 | **`UP-mining` / `UP-policy` / `UP-belief` companions (P67 family)** | nothing named — verify | 3 UNPORTED |

⭑ **#5 and #6 are the only rows on the board with no named blocker.** If W1.2 confirms that, they
are the next ports — and if W1.2 finds their grounds already paid, they are the next *restatements*.

### W4 — GUARD INTEGRITY. **A guard that cannot fail is worthless (§1.-56).**

**W4.1 The guard set and its STATED blind spots.** Run all eight after every step:
```
python3 dd_twin/aux/check_provenance.py        # V  every live coefficient carries a provenance tag
python3 dd_twin/aux/check_twin_claims.py       # T  absence-claims in dd_twin sources
python3 dd_twin/aux/check_twin_structure.py    # X  host <-> target bijection
python3 dd_twin/aux/check_ledger_freshness.py  # L  no row licenses on PAID grounds
python3 dd_twin/aux/check_claim_names.py       # R  model-state claims name REAL objects
python3 dd_twin/aux/check_cherrypick.py        # S  a block-defined equation SURVIVED into the joint
python3 dd_twin/aux/check_equivalence.py       # Z  EXPECTED to FAIL on the open DEFECTs
python3 dd_twin/aux/check_equivalence.py --controls    # five controls; ALL must fire
python3 dynare/aux/check_prose_staleness.py --files <new .md>   # G, on the lines you ADD
```
| guard | blind spot, stated |
|---|---|
| **R** | checks **EXISTENCE, not correctness**. `gamma_x_w` was its third live miss — every name existed and only the *object* was one term short (§1.-169). It also cannot tell an **absence claim** from a wrong one; adjudicate in `claim_names_pin.txt` **with the reason**, and **prune the pin when the claim stops being true**. |
| **L** | matches **parameter names**. **A ground stated in prose (*"speeds"*) or as equation structure is invisible** — that is W1.1. |
| **S** | proves an equation **survived**, not that it is correct. |
| **T** | scans `dd_twin` sources; a new probe's own prose can trip it. Adjudicate once, with the reason. |
| **Z** | the DEFECT ratchet is at zero **by design**, so Check Z is *expected* to FAIL while work is open. **Read the count, not the word.** |
| **V** | a provenance *tag*, not a provenance *check* — it cannot tell PORTED from mislabelled. |

**W4.2 The guard backlog, in priority order.**
1. ⭑⭑⭑ **Teach Check L to read equation-structure and prose grounds** (W1.1's blind spot). Minimum
   viable version: require every PORT row's grounds to cite a `file:line`, and fail when the cited
   line no longer contains the cited object. **That turns a prose ground into a checkable one.**
2. **A ledger-row EXPIRY**: any PORT row whose owning block has had a port land since the row was
   last restated must be re-verified or it fails. Cheap, and it is exactly the W1.1 class.
3. **Check J's variance half** (already routed, §7.7 of the live driver): a state endogenous but
   never excited. `check_zero_loaded.py`'s own stated limit.
4. **A tier-1-licence census guard**: only three rows license a sign; any change to that set should
   have to be deliberate.

---

## §4 THE SESSION LOOP — the standard operating procedure

### 4.0 Before anything
```bash
git hash-object dd_twin/model/consumption_joint.mod   # must match the driver's stamp
python3 dynare/aux/model_facts.py --check             # production object FRESH?
git status --porcelain                                # a clean start, or know why not
```
⛔ **If either hash has moved, STOP and reconcile.** The certificates were generated at model-sha1
`81152876…`; a moved production hash voids every comparison (`equivalence_battery.m` asserts this).

### 4.1 Read in this order, and never skip step 2
1. `research/open project issues.md` **§1's live-driver pointer**, then the last ~5 register entries.
2. ⭑ **The compiled model, for every premise the driver states.** `model_facts.py` for values, the
   `.mod` for equations, `file:line` for both. **The register is authoritative for RULINGS, never for
   VALUES.** Four published attributions have been refuted by their own probes in four days
   (§1.-166/-167/-168/-169) — **a driver's §3 is a hypothesis, not a finding.**
3. The findings/scoping memos the driver names.
4. `dd_twin/parity/equivalence_legs.csv` — recompute the leg counts you are about to quote.

### 4.2 Pre-register — **before any code runs**
Write `research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/DECISION_RULE_P<n>.md` containing:
- **the OBJECT**, derived from the compiled model, with `file:line` on **both** sides;
- ⭑ **the §2(A) check: does a coefficient CANCEL a visible `/100`? Run it either way and record the
  result** (`a_rKB_uc` hid a 28× error behind a derived coefficient, §1.-163);
- ⭑ **the coefficient arithmetic** — how much of the leg can this object *possibly* close? (P70 was
  killed by one read: a real, correctly-identified object that closes 3.6 %, §1.-168(7));
- ⭑ **the collateral scan** — which *other* legs does this object touch, and in which direction?
  (§1.-169: four right-signed legs flipped, and the port died on it);
- **numbered predictions**, each falsifiable, **including at least one that could kill the step**;
- **a falsification clause**, in the imperative;
- **kill clauses K1/K2/K4/K6**.

⛔ **A control must be able to fail, and a control must not encode a hypothesis** (§1.-169(9)).
If a control's code is stricter than its prose, the code is a *prediction* — say so.

### 4.3 Run
- `zsh dd_twin/run_step.sh P<n>` (~15 min) for a port. A **probe** needs only its own `run_*.m`.
- **Judge by the tokens in `dd_twin/P<n>.done` or the probe's report token — never the exit code**
  (MATLAB segfaults at teardown, §1.-66). ⚠ **If the pilot aborts, every later token is STALE.**
- Background launches must be `nohup … &`; **confirm the log exists before waiting on it.**
- **One MATLAB at a time**: `pgrep -x MATLAB_maca64` (`-x MATLAB` never matches).
- Amendments **between passes, never after** — and **record them in the artefact** (§1.-169 §0.2).

### 4.4 Adjudicate
- All eight guards on **one tree**.
- Check Z: read `DEFECT`, `ATTRIBUTED-UNPORTED` and `TOTALGAP`, and compare against the pin.
- ⚠ **A per-block UNPORTED rise is EXPECTED when DEFECTs are paid** (§1.-167(1)). **`TOTALGAP` is
  the ratchet that carries the monotone claim** — it is stricter than the per-block set because it
  fires on an `INSIDE → DEFECT` regression that no per-block count would show.
- **A new DEFECT is a stop.** Revert, or route it.

### 4.5 Record — a kill as fully as a landing
- `FINDINGS_*.md` or `SCOPING_*.md` under `research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/`, opening
  with a `model_facts.py --stamp` front matter.
- A numbered register entry in `research/open project issues.md` §1, **and update §1's live-driver
  pointer**.
- A successor driver if the object changed.
- `python3 dynare/aux/check_prose_staleness.py --files <new .md>` before handing back.
- **Report what did NOT move, and what got WORSE, as prominently as what did.**
- ⛔ **Never commit, push, branch or stash unless the user asks.** Leave the tree dirty and report.

---

## §5 KILL CLAUSES — what each means and what to do

| clause | trigger | action |
|---|---|---|
| **K1** | a wall that was green goes red (PF `relres`, BK, identity residual, `fx_ok`) | **revert**, preserve the diff under `p<n>_killed/`, record why |
| **K2** | the step's own object turns out not to exist / not to be what the rule said | **stop**, write the correction, do **not** re-aim mid-step |
| **K3** | the normalisation base falls below its floor, or `normerr ≥ 1 %` | tier-3 verdicts are **not like-for-like**; sign and phase survive, say so |
| **K4** | a prediction fails | ⭑ **CHECK WHY — the reason is usually the finding.** Do **not** re-explain a failure into a pass |
| **K6** | a guard fails and the failure is real | fix the cause, not the guard |
| **RATCHET** | a new DEFECT, or `TOTALGAP` rises | **stop and route.** §1.-169 is the worked example: the ratchet, not a judgement call, decided the port |

⚠ **Known non-K1s — expect them and do not chase them:** `T7` reads `−0.01630` against `|.| < 0.01`
since P66 (§1.-157); `rb3a_probe` has not solved since P67C (§1.-163(7)); Check W fails pre-existing
on `tot_parking`'s T7 and `rb3a`'s refuted-attribution banner.

---

## §6 STANDING TRAPS — every one of these has cost this ladder a session

### 6.1 About evidence
1. ⭑⭑⭑ **A GREEN TOKEN SET IS NOT EVIDENCE.** P68 pass 3 was fully green and completely inert.
2. ⭑⭑⭑ **SOURCE OF THE RESPONSE IS NOT SOURCE OF THE DISCREPANCY** (§1.-168(2)). Zeroing a channel
   measures what it *carries*, never what the *gap* is. Any zeroing probe needs a second leg that
   restores the missing object.
3. ⭑⭑⭑ **A LEG THAT IMPROVES BECAUSE ANOTHER LEG WENT WRONG IS NOT AN IMPROVEMENT** (§1.-169(5)).
   Before crediting a leg, look at the legs around it.
4. **"A cert-signed lobe exists somewhere" is not "the twin has production's sign"** (§1.-167(3)).
5. **A magnitude bound does not bound a sign** (§1.-168(5)).
6. **A gate report is not proof the gate ran** — the reports carry no model hash. Re-run.
7. **Never derive model state from a summary** — including this document, memory, and the register.

### 6.2 About objects
8. ⭑⭑⭑ **A TWIN OBJECT IS NOT PRODUCTION'S OBJECT — AND IT CAN BE PRODUCTION'S OBJECT MINUS ONE
   TERM** (§1.-169). **Read the definition chain to its end**, including preprocessor defaults:
   the `s_bar` finding was three equations and a `@#define` past where the driver stopped.
9. ⭑⭑⭑ **A DERIVED COEFFICIENT CAN HIDE A BRIDGE** (§1.-163). When a `/100` sits next to a
   coefficient, **check whether the coefficient cancels it** — and record the result either way.
10. **Two unit classes**: percent (`%/q`) and fraction (`0.01 = 1pp`). Any cross-class coupling needs
    a **visible** `/100` or `*100`. The twin's `AU_S_GAP` is **percent**; `AU_PCOM_L`/`AU_PCOM_BAR`
    are **fraction** (`financial.mod:143`).
11. **`'dl'` vs `' dd'` can never be inferred — declare it** (§1.-46).

### 6.3 About the machinery
12. **A new state must be CHERRYPICKED**, or `aggregate()` resolves it exogenous-from-dbase and the
    channel is **dead while every wall stays green**. Check S catches it — run it.
13. ⭑ **A residual injection is an EXACT re-solve ONLY if the injected path is a function of an
    EXOGENOUS.** `AU_PCOM_BAR`/`AU_DPCOM` qualify; `AU_PQ` does not. **Scan it before relying on it.**
    This is what let §1.-169 measure a whole port with **zero model changes** — the cheapest
    instrument this ladder has.
14. ⭑ **`shock_base_of.m`'s `lr_AU_WDR_L` case NETS `gamma_x_w*dSG` out of `AU_X_O`.** Any new term in
    `AU_X_O` contaminates the `eps_wdr` normalisation base unless it is netted there too.
15. **`AU_YSTAR_L` is built in BOTH `build_dbase.m` and the model**; **`AU_Q_GAP`'s bridge is built in
    BOTH `business_inv.mod` and `business_inv.m`.** Dual builds move together or decouple.
16. **`dyn_ols` cannot parse a constant expression inside an equation.**
17. **Blocks run with CWD = their own directory; probes with CWD = `dd_twin/model/`**, called by name
    with `probes/` and `parity/` on the path.

### 6.4 About doctrine
18. **Never impose a stylised fact against a significant estimate.** `au_okun`/`au_u_rho` and
    `au_s_uip` are `dyn_ols` estimates — trimming one to move a scoreboard is forbidden (§1.-164(4)).
19. **Comparator bands are WARNINGS; gate walls BLOCK.** Test: does a gate script compute a pass/fail
    flag from it?
20. **Production (`dynare/`) is READ-ONLY and never re-run.**
21. ⭑⭑⭑ **When a measurement refutes something you published, WITHDRAW IT IN THE RECORD.** Four times
    in four days — and at §1.-169 it happened to a paragraph drafted but not yet published, **which
    is the cheapest place for it to happen.**

---

## §7 THE PRINCIPAL'S QUEUE, ordered by leverage

| # | decision | reach | what it needs from a session first |
|---|---|---|---|
| **1** | **§1.-84's COMMON TREND** — one `AU_WDR_L` growth rate across history / projection / trend switch | **26 legs** (P68 → employment 15 + supply 7, + `eps_wdr`'s 4 DEFECTs) | **W2.3**: measure what re-baselining costs the parity record **before** it is put |
| **2** | **The ToT bundle** — does `s_bar` land with the expansion side, or not at all? | ~10 legs, incl. 3 INVERTED tier-1 misses | **done** (`SCOPING_P72` §4 sizes every member) |
| **3** | **`UP-fiscal`'s DEFECT re-pin** — the restatement is a session's, the ratchet is not | 10 legs re-adjudicated | **W1.1**: take the restatement, present the re-pin |
| **4** | **`UP-pQ`'s de-drifted VA price** — new bridge data | 11 legs | scope the ABS source the way P69's deflator was scoped |
| **5** | **P69's dwelling-investment deflator** — new bridge data; also a member of #2 | 8 legs | already scoped (`SCOPING_P69_OBJECTS.md`) |
| **6** | **Does tier 1 become T1b?** trigger pre-registered at §1.-167(2) | metric-wide | **W2.2** produces the evidence |
| **7** | **Does the RER leg map become `AU_S_GAP + AU_S_BAR`?** — changes what a tier scores on | 1 leg, but sets precedent | **done** (§1.-169(11)) |
| **8** | **Ledger sign-consequence class** — `UP-yhat_nm`/`PD-1` bound a magnitude and produce a sign inversion | doctrine | §1.-168(5), **read with §1.-169(3)** |
| **9** | **T7 / the §1.-103 baseline**, and whether PARITY 2's T5 one-unknown design is replaced | walls | — |
| **10** | **No FOREIGN BLOCK** — `UP-financial`'s count is a FLOOR, not a payable debt | 7+ legs | — |

⭑ **Nothing in this queue is takeable by a session.** The session's job is to make each decision
**cheaper and better-evidenced** — which is W2's entire purpose.

---

## §8 SEQUENCING — the recommended order, and why

**Phase A — integrity (no model change, no ruling needed).**
`W1.1` `UP-fiscal` restatement → `W1.2` the other 15 rows → `W4.2.1` teach Check L to read a
`file:line` ground. **Rationale: every later port is priced against the ledger. Pricing against a
decayed ledger is how a step lands on grounds that no longer hold — the failure §0's criterion
names.** Expect `DEFECT` to rise; disclose it as a tightening.

**Phase B — routing (probes only).**
`W2.1` the FX re-solve → `W2.2` the T1b census → `W2.4` the `eps_g` cluster → `W2.3` the §1.-84
pre-measurement. **Rationale: four of the seven DEFECT clusters are `[inferred]` attributions. An
attribution that is wrong sends a port at the wrong block, which is what P67E cost.**

**Phase C — the unblocked ports.**
Whatever `W1.2` finds has **no** named blocker — today the candidates are `UP-ib_nm` (#5) and the
P67-family companions (#6). Each gets the full §4.2 pre-registration including the **collateral
scan**, which is the step §1.-169 shows is not optional.

**Phase D — the principal's calls, in queue order.**
§7 #1 first: it is the largest single unlock on the board and everything about `eps_wdr` and the
employment/supply blocks waits behind it.

**Phase E — convert the residue.**
When every portable object has landed, the remaining legs are charter absences. **Converting a
`PORT` licence to `RATIFIED` is the second exit in §1.2 and it is the principal's act.** `TOTALGAP`
reaches 0 by porting *and* by ruling, not by porting alone.

---

## §9 DEFINITION OF DONE

`TOTALGAP = 0`, i.e. **`DEFECT = 0` and `ATTRIBUTED-UNPORTED = 0`, with the residue in
`ATTRIBUTED-LEDGER`** — plus:
- every **RATIFIED** premise verified against the compiled model with a `file:line`;
- **Check L clean** on a ledger whose every ground carries a checkable citation;
- all chain and PF walls green;
- all eight guards consistent on **one** tree;
- the parity record re-frozen and hashed (Check W), with `tot_parking`'s T7 and `rb3a`'s banner
  either resolved or re-ruled;
- and the whole thing reproducible from a clean checkout by `run_step.sh` + the guard battery.

⭑ **The honest current distance: 99 of 136 legs are in the gap, 12 are INSIDE, and 47 of the 99 sit
behind three decisions that are not a session's to take.** The programme is finite and the work-list
above is complete as of `0cc7836d` — but **re-derive it before you quote it.**
