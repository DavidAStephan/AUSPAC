# FINDINGS — driver STAGE 1: the six comparisons, the null port, and the measured attributions

> ⛔ **THIS IS A HISTORICAL RECORD (2026-08-23) AND ITS MEASURED TALLIES ARE NOT CORRECTED.**
> Check U flagged five of them against today's battery. ⭑ **They are marked `[superseded]` at the
> site rather than rewritten, and that is the doctrine, not laziness**: CLAUDE.md's staleness rule
> says *"a line written in June quoting June's value is history and is never touched"*, and Check
> U's own failure text says the same — *"if you are deliberately quoting a superseded vintage, mark
> it `[superseded]` at the site rather than leaving it in live prose."* **Rewriting a findings
> document to today's numbers would falsify the record of what was measured then.** The file
> already used this convention on two claims on 2026-08-23; the remaining ones are brought into
> line. Live tallies belong in `documentation/rdp/` and `dd_twin/README.md`, which ARE corrected.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: e74c964f62c3 | repo-head: 2a1429b3 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

> ⚠ **HISTORICAL RECORD of the §1.-133 vintage** — every measured number below is
> [superseded] by §1.-137's consumption fidelity port (2026-08-24). Read the live reports.

Rules `DECISION_RULE_P40 … P44`, each pre-registered before its run and **none edited afterwards**.
Artefacts: `dd_twin/parity/shock_battery{.m,_report.txt}`, `phase_attribution{.m,_report.txt}`,
the three shared helpers `shock_defs.m` / `shock_run_arm.m` / `shock_base_of.m`, and
`run_shock_battery.m` / `run_phase_attribution.m`.

**Tokens: eleven unchanged. Guards: T/U/V/W/X/Y at their expected values. Production untouched and
NOT re-run. The sealed record is not written to. Nothing committed.**

---

## §1 THE HEADLINE

**IRF PARITY IS COMPLETE.** All ten certified standard shocks now carry either a twin-vs-certified
comparison with a measured attribution for every leg, or a recorded null-port verdict.

```
SHOCK BATTERY (6 shocks + 1 null port): TIER 1 STRUCTURAL MISS on 10 leg(s);
  TIER 2 PHASE MISS on 71 [superseded]; 81 of 83 [superseded] TIER-3 COMPARATORS OUTSIDE BAND; 25 UNATTRIBUTED [superseded]
PHASE ATTRIBUTION: 20 of 25 LOCALISED [superseded] (I 12 / H-up 2 / H-speed 3 / S 3); 5 MULTI-SOURCE [superseded]; 0 OPEN
```

91 comparable legs · 14 NULL legs named · 6 CERT-NEGLIGIBLE (4 escalated) · 11 phase-unavailable or
object-mismatched · **T1 sign PASS 73 / MISS 10** [superseded] · **T2 phase PASS 3 / MISS 71 [superseded]** · T3 81 of 83 [superseded]
outside the retained band, **computing no flag**.

## §2 THE FIVE RESULTS THAT MATTER

1. ⭑⭑⭑ **THE DRIVER'S OWN §2 TABLE NAMES A COUNTERPART THAT CANNOT CARRY THE CERTIFIED
   NORMALISATION.** For `eps_pop_bar` the table gives `AU_POP_L`. Production normalises `pop_lr` on
   **effective labour** (`ln_Leff_cyc` @Q399) — and `AU_POP_L` reaches `AU_ELS_L` through **no
   path**: it enters one equation, `AU_HD_GAP = au_rho_hd*AU_HD_GAP(-1) + diff(AU_POP_L -
   log(AU_KH))`, **in differences**. Measured base: **exactly `0.000e+00`**, below
   `make_shock_csvs.m`'s own `1e-12` skip floor. **The arm produces no comparable leg at all.**
   ARM B — `AU_POP_L + AU_NSUP_L + AU_LSUP_L`, the twin's whole population content — carries it,
   and is the primary. This is §1.-96's disclosed **double-carry**, and it is now *sized*: not a
   labelling nuisance but the difference between a shock that can and cannot be normalised.
2. ⭑⭑ **AND ARM B IS THE TWIN'S SINGLE BEST PARITY RESULT ANYWHERE.** A permanent +1 % population
   gives long-run GDP **+0.862 % [superseded]** against a certified **+0.963 %** — a **10 %** miss, against a
   battery in which 81 of 83 magnitude comparators sit outside a 1 % band and misses of 50–500 %
   are ordinary. **The twin reproduces production's long-run supply multiplier closely and its
   short-run demand transmission poorly**, which is a coherent and reportable property.
3. ⚠⚠ **`eps_pop_bar` FLIPS THE UNEMPLOYMENT SIGN, AND IT TRACES TO A NAMED, ALREADY-KILLED
   CHANNEL.** Certified `-0.211 pp @Q3`; twin `+0.386 pp @Q15`. Production's population shock
   *lowers* unemployment on impact; the twin's *raises* it — the labour-supply expansion reaches
   potential output immediately (`AU_ELS_L → AU_YSTAR_L`) and opens a negative output gap, while the
   demand-side employment response that would absorb it runs through `AU_N`, whose **population leg
   was KILLED at K7** (§1.-99, a perceived persistence of 0.9863 above the measured kind-ll
   ceiling). **Attributed to a named absence; not a new defect.**
4. ⭑ **THE `eps_ustar` GDP SIGN — the driver's flagged trap, and the one prediction I refused to
   band — PASSES.** Twin `+0.954 % [superseded] @Q71` against a certified `+0.612 % @Q12`. A NAIRU cut raises
   effective labour, which lifts potential (pushing the gap *down*) **and** the three investment
   targets and the employment target (pushing demand *up*); I could not sign the net from the
   equations, and the net is **positive, as production's is.** Phase misses by 59 quarters and
   **that is where D1 shows**: both models identify the NAIRU off a gap measured against potential.
   **Reported, not fixed** (driver §6).
5. ⛔ **THE `eps_ibar_us` NULL PORT, DERIVED AND FALSIFIABLE.** 0 exogenous and 0 endogenous of
   `consumption_joint.mod` match a world/foreign interest rate. The twin's *only* FX equation is
   `AU_S_GAP = au_s_rho*AU_S_GAP(-1) - au_s_uip*AU_I10Y_GAP + res_AU_S_GAP` — a reduced-form UIP
   with **exactly one driver, the domestic long rate**. There is no foreign leg for the shock to
   enter. ⭑ **The detector carries a RETROSPECTIVE negative control**: the same pattern, same code
   path, over **production's own `au_pac.mod`** returns **2 matches**. A counter that returns 0 and
   cannot be seen returning non-zero proves nothing (§1.-56). **Falsifier**: the verdict is false
   the moment any twin equation reads a foreign rate, or any block gains an estimated foreign-rate
   elasticity.

## §3 THE ATTRIBUTION CHAIN, AND WHY IT TOOK FOUR RULES

`shock_battery` returned **25 UNATTRIBUTED [superseded]** legs — refuting P-G's band of 2–12 by a factor of two,
because the frozen registry covers the four parity-1 PAC hosts and **nobody had ever measured a
phase attribution for GDP, exports, imports, unemployment or the policy rate.**

**P41** decomposed each into its own equation's terms — and **15 of its 16 `(I)` verdicts named the
leg's OWN LAG** as the dominant contributor (`au_taylor_rho*AU_I_GAP(-1)` at 96.1 %). *This leg
peaks late because it peaked late last quarter* is a restatement, not an attribution, and P41's own
`(M)` guard could not see it: **a share threshold cannot distinguish a source from a propagation
mechanism.** **P42** replaced the decomposition with the **exact AR convolution** — each driver's
contribution is `Σ_k ρ^k c_j x_{j,t-k}`, no own-lag term, still an exact identity — and followed the
closure **transitively** to a twin PAC host or an exogenous, which is §1.-125's actual device.

**P42's own kill clause then fired, and its premise was wrong.** K2 said *"the node table is
wrong — do not adjust the tolerance"*, naming its own diagnosis. Measurement said otherwise:
**three different shocks returned an identical `8.7174e-08`**, which three arms cannot share unless
it comes from the one thing they share, the **baseline solve**. `twin_baseline` pins
`dynatol.f = 1e-9`, an **absolute** Newton tolerance, and `AU_PI_GAP` carries a **×100 unit bridge**,
so K = 101 amplifies it to ~1e-7. **P43** derived the floor from the solver — §1.-81's own device
applied in the other direction — and **made the account falsifiable**: the baseline path's own
identity residual, measured with no differencing, is **9.4268e-08 [superseded]**. Solver-sized. **P44** then
fixed three defects found by *reading* P43's output.

> ⭑⭑⭑ **THE TRANSFERABLE RULE: A KILL CLAUSE THAT NAMES ITS OWN DIAGNOSIS IS A HYPOTHESIS WEARING
> A RULE'S CLOTHES. KILL ON THE SYMPTOM; DIAGNOSE AFTERWARDS.** P42's K2 should have read *"stop
> and diagnose"*. Obeying it literally would have meant "fixing" a node that was correct.

## §4 WHERE THE CLOSURES LAND — the answer to the open prediction

| terminal | chains | provenance |
|---|---|---|
| `AU_HH_COR` | **5** | `[§1.-125 PHASE RULING]` — (C) unreachable at any speed in range | <!-- [superseded] -->
| `AU_X` | **3** | `[NO PHASE RULING — a real gap]` |
| `AU_PIBAR` | **2** | `[DISCLOSED DEBT / OBJECT DIFFERENCE]` |
| `AU_YSTAR_L` | **2** | `[DISCLOSED DEBT]` — D1, the circular NAIRU |

**5 of 20 localised chains reach an actual §1.-125 phase ruling.** P42-D asked whether the battery's
phase result would collapse into *one already-ruled fact restated 25 ways* — a stronger and less
flattering outcome. **It does not.** Four distinct terminals, and **three of the four carry no phase
ruling at all**, which is itself the finding: `AU_X` (3 chains) is a twin PAC host whose phase
**nobody has ever adjudicated**, because parity 1 does not carry trade and §1.-100 ruled
production's trade blocks *not* PAC blocks.

A worked chain, `eps_c / policy_rate`:
`AU_I_GAP → AU_U_GAP (86.1 %) → AU_Y_GAP (100.0 %) → AU_YER (100.1 %) → AU_HH_COR (96.1 %)`,
with **measured** AR-implied lags of **+15 / +6 / +0** quarters. The 11-quarter phase miss is
consumption's ruled (C) verdict, delayed 21 quarters by two autoregressions — and *not* an
independent failure.

**The 5 (M) legs are all `eps_s`, all stopping at `AU_YER`.** Under a 10 % appreciation the demand
identity is genuinely multi-source: no component reaches 50 %. **Decomposed and not localised is a
measurement; unexamined is not.**

## §5 EVERY PREDICTION, SCORED VERBATIM

| rule | prediction | verdict |
|---|---|---|
| P40 | **P-A** sign passes on 4 named `eps_c` legs | ✅ on 3; the 4th reclassified CERT-NEGLIGIBLE, not failed |
| P40 | **P-B** `eps_c` govt consumption misses sign | ✅ cert `-0.0133 @Q59`, twin `+0.3818 @Q5` |
| P40 | **P-C** `AU_POP_L`-alone base is exactly 0 | ✅ **`0.000e+00`** |
| P40 | **P-D** its dwelling response is transitory | ✅ Q200 is **0.30 %** of peak (band 5 %) |
| P40 | **P-E** `eps_wdr` exports sign passes | ✅ |
| P40 | **P-F** ⭑ OPEN — `eps_ustar` GDP sign | ✅ **ANSWERED: passes** |
| P40 | **P-G** ⭑ OPEN — 2–12 unattributed | ⛔ **REFUTED: 25** |
| P41 | **P41-A** self-assert | ✅ 1.063e-14 |
| P41 | **P41-B** `eps_c` GDP consumption-dominated | ✅ 96.1 % |
| P41 | **P41-C** `eps_s` dwelling sign on `a_ih_uc_w*AU_I_GAP` | ✅ **104.5 %**, sign `+1` vs cert `-1` |
| P41 | **P41-D** ⭑ OPEN — 0–6 multi-source | ✅ 1 (under P41's own decomposition) |
| P41 | **P41-E** unemployment ≥ 90 % `AU_Y_GAP` | ⛔ **REFUTED — and the refutation exposed the own-lag defect** |
| P43 | **P43-A** ⭑ the falsifier | ✅ **9.4268e-08 [superseded]**, solver-sized |
| P43 | **P43-B** no assert fires | ✅ |
| P43 | **P43-C** ≤1 node above 10 % of floor | ⚠ **HOLDS VACUOUSLY** — `AU_PI_GAP`, the node it was about, is never visited |
| P43 | **P43-D** ⭑ OPEN — chains at `AU_HH_COR` | ✅ **ANSWERED: 5 of 20** [superseded] |
| P43 | **P43-E** policy rate driven by `AU_U_GAP` | ✅ **86.1 %** vs 13.9 % |
| P44 | **P44-A** the three fixes move no number | ✅ only `1.0e-09` and a section number differ |
| P44 | **P44-B** ruled-terminal count 9 → 5 | ✅ **5** |
| P44 | **P44-C** ⭑ OPEN — other false-provenance claims | ✅ **ANSWERED: none.** Every other `§1.-125` citation in the repo attaches to one of the four legs it actually ruled |

**Nineteen scored. Two refuted, one held vacuously and said so, four open ones answered.**

## §6 ⛔ DEFECTS FOUND IN MY OWN INSTRUMENTS, AND WHERE EACH IS RECORDED

| # | defect | recorded in |
|---|---|---|
| 1 | P40's C3 negligibility threshold is **not unit-invariant** — `policy_rate_qtr_pp` (0.0063) fell below the 0.01 line while `policy_rate_ann_pp`, the **same series ×4** (0.0252), did not. One object, two verdicts, decided by an annualisation bridge. **Disclosed, deliberately NOT fixed** — changing a pre-registered criterion after seeing what it caught is what non-negotiable 6 forbids. | P41 §0.2 |
| 2 | P40's escalation ledger did not identify its **ARM** — one row appeared twice with nothing to tell the two apart. | P41 §0.3 |
| 3 | P41's `(I)` class attributed 15 legs to **their own lag**. | P42 §0 |
| 4 | P42's **K2 named its own diagnosis** and was wrong. | P43 §0 |
| 5 | P43's terminal table banner-ed `AU_PIBAR` and `AU_YSTAR_L` as `[§1.-125 RULED]`. **§1.-125 ruled four PAC-host phase legs and nothing else** — a false provenance claim inside an instrument, the exact class §1.-119 exists because of, committed one instrument later. | P44 §1.1 |
| 6 | P43's node line numbers were inconsistent and the `AU_I_GAP` **report string** still printed `:666` — the fix had landed in the comment, where no reader looks. | P44 §1.2 |
| 7 | P43's summary still described a wall (`1e-8` relative, "machine precision") the code no longer applied. | P44 §1.3 |

⭑ **Defects 5–7 share one shape: THE CODE WAS CORRECTED AND THE PROSE DESCRIBING IT WAS NOT** —
§1.-119's own finding, three times in one instrument, by someone who had just read §1.-119.

## §7 CHECK T WENT **FAIL**, AND THE FIRST QUESTION ASKED WAS WHETHER THE CLAIMS WERE WRONG

Two new artefacts raised **three** absence-claim candidates. All three are **window artefacts** of
the deliberately over-inclusive detector — in each, the no-driver claim is about a *different*
variable. Adjudicated `SCOPED` in `twin_claims_pin.txt` with a written reason each; **Check T back
to PASS.** ⚠ The guard was not assumed to be over-firing: each sentence was read first.

## §8 WHAT STAGE 1 DOES **NOT** CLAIM

Not that the twin's magnitudes match — **81 of 83 comparators sit outside the retained band and
compute no flag.** Not that phase matches — **71 of 74 decidable legs miss.** Not that D1 is
settled; not that `AU_PIW_GAP` works. **No wall was widened, no estimate re-tuned, no default
moved, no sealed report written.** Nothing here is conformance evidence for production (R6).
