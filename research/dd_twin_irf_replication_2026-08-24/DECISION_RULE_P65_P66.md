# DECISION RULES P65 (FINANCIAL / FX) and P66 (FISCAL) — STEPS 9 and 10 under REORDER_RULE_R3 §5

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: d1e7a1f3 | written: 2026-08-24, drafted while P62 ran; each §0 finalised from the previous step's result BEFORE its run -->

**PRE-REGISTERED BEFORE THE RUNS.** Protocol `REORDER_RULE_R3.md` §2.

## P65 — the FX equation as production's backward form (`au_pac.mod:2878`), the EH map kept

```
s_gap = rho_s·s_gap(-1) − alpha_s_uip·pv_i_uip + alpha_s_pi·(pi_au_gap − pi_us_gap) − beta_s_tot·pcom_gap
      − alpha_s_rlong·((real 10y gap)_AU − (real long)_US) − (1−rho_s)·alpha_s_nfa·(nfa gap)
```
Production's `s_gap` is FRACTION; the twin's `AU_S_GAP` is PERCENT (`100·log`) → every coefficient
carries `×100` on the s side; `pv_i_uip` (a discounted AVERAGE of the rate differential, `(1−β)`
prefactor) ↔ the twin's `AU_I10Y_GAP` (the EH average of expected policy rates, %/q) — the same
object class, foreign leg absent; `pcom_gap` (PERCENT level) ↔ `100·(AU_PCOM_L − AU_PCOM_BAR)`.

| production | value | twin | port |
|---|---|---|---|
| `rho_s` | 0.775 | `au_s_rho` | **0.775** (native 0.942) |
| `alpha_s_uip` | 0.0185 | `au_s_uip` on `AU_I10Y_GAP` | **1.85** (native 0.34 — the twin's UIP was 5× weaker than production's) |
| `alpha_s_pi` | 0.01 | `au_s_pi` (NEW) on `AU_PI_GAP` | **1.0** (`pi_us_gap` absent) |
| `beta_s_tot` | 0.0003 | `au_s_tot` (NEW) on `(AU_PCOM_L − AU_PCOM_BAR)` | **3.0** (= 0.0003·100·100) — the CLOSED item, ported not re-litigated |
| `alpha_s_rlong` | 0.02 | `au_s_rlong` (NEW) on `(AU_I10Y_GAP(-1) − AU_PI_GAP(-1))` | **2.0** (US leg absent) |
| `alpha_s_nfa` | 0.000844 | — | S-3 (no NFA in the twin) |
| `AU_RKB_GAP` law | (production: `rKB_hat` on a WACC user cost) | stays ESTIMATED | disclosed (UP-ib_nm D2) |
| the EH map `au_i10y_i0/i1` | derived from the rule's ρ | unchanged | re-derives from the ported `au_taylor_rho` |

Predictions: chain + PF PASS; `fx_ok` (appreciation on a tightening) still true — the UIP sign is
unchanged and 5× stronger; Check Z `financial` 8 falls; the `eps_wdr`/RER DEFECT (production's
world-demand/ToT leg) moves via `au_s_tot` on the commodity gap only if `eps_wdr` moves `AU_PCOM_L`
(it does through `AU_DPCOM`'s US-gap leg? no — `eps_wdr` is world demand, not the US gap: predicted
NOT retired; recorded for the belief row).

## P66 — government consumption as production's ECM (`au_pac.mod:3098`, `phi_g` = 0)

`dlog G = g_g/100 + rho_g·(dlog G(-1) − g_g/100) + b0_g·(AU_G_O(-1) − log G(-1))`, `AU_G_O = c + AU_YSTAR_L`
(production's target cumulates POTENTIAL growth — the ledger's C-2: the old share rule read ACTUAL
GDP). `rho_g` 0.85, `b0_g` 0.05, `g_g` 0.75 READ. No PAC, no mint. `eps_g` stays `res_AU_G`.
`pe_eval_names` drops `pac_expectation_pac_g`; `build_joint_mce`'s host-count floor lowered with
the reason (six of production's ten "hosts" are not PAC blocks).

Predictions: chain + PF PASS; PARITY 3's crowding-out legs move (the G target no longer chases the
boom); Check Z `fiscal` 10 falls; the `eps_g` DEFECTs on IB/imports are ib_nm's and trade's.

Kill clauses for both (R3 §2): K1, K2, K4, K6.

## P65 §4 AMENDMENT — written after pass 1 and BEFORE pass 2

⛔ **PASS 1 IS KILLED AT K1, AND THE RULE'S OWN MAP WAS WRONG.** Pass 1
(`p65_step/pass1/`) failed four walls at once — `PARITY 2: WALL FAILURE` (T5a *and* T5b),
`CUTOVER PACKAGE: WALL FAILURE`, `RB3A PROBE: ABORTED` on **the §11.1 RULED property "the 10y
RISES on a tightening (impact AND peak > 0) : false"**, and the PF historical seed at `Inf`. A
sign failure on a ruled property is a **wall**, not a comparator. Diagnosed against the compiled
model, not iterated on:

⭑⭑⭑ **`pv_i_uip` AND `i_10y_eh` ARE DIFFERENT OBJECTS, AND THE RULE'S §1 TABLE COLLAPSED THEM
ONTO ONE TWIN STATE.** `au_pac.mod:2864` shows `pv_i_uip` is a **belief-companion VAR-PV
literal** — a linear form over twelve BELIEF states (`b_u_gap` at −7.893, `b_yhat_nm` at +2.049,
`b_i_gap` at +0.432, …) — while `i_10y_eh = pv_i + tp + cp_gap` (`:2833`) is the
expectations-hypothesis LONG RATE, and production's own comment at that line says the FX/UIP leg
reads `i_10y_eh` deliberately so the counter-cyclical premium never enters the jumper loop. The
twin's `AU_I10Y_GAP` is the EH analogue of **`pv_i`**, so it is the right state for the
`alpha_s_rlong` leg and the WRONG state for `alpha_s_uip`. Pass 1 loaded it **twice** — −1.85
contemporaneous and −2.00 lagged, ≈ 5.4× the native 0.34 — which is what flipped the 10y's sign
and diverged the seed. This is the §1.-49 / §1.-79 object-mismatch class, met again inside a
single equation.

**THE CORRECTED MAP (pass 2):**

| production term | ported? | twin |
|---|---|---|
| `rho_s` 0.775 | ✅ PORT | `au_s_rho` 1:1 — a persistence of the same variable |
| `alpha_s_pi` 0.01 | ✅ PORT | `au_s_pi` = ×100 on `AU_PI_GAP` (domestic half; `pi_us_gap` absent) |
| `beta_s_tot` 0.0003 | ✅ PORT | `au_s_tot` = ×100×100 on `(AU_PCOM_L − AU_PCOM_BAR)` — the CLOSED item, ported not re-litigated |
| `alpha_s_rlong` 0.02 | ✅ PORT | `au_s_rlong` = ×100 on `(AU_I10Y_GAP(-1) − AU_PI_GAP(-1))` — this is the leg that legitimately reads the twin's 10y |
| `alpha_s_uip` 0.0185 on `pv_i_uip` | ⛔ **NOT PORTED — S-3** | `pv_i_uip` is a BELIEF-VAR PV over twelve belief states the twin does not carry. It is the ledger's `UP-belief` row and **P67's object**. `au_s_uip` stays the twin's own estimate on `AU_I10Y_GAP`, disclosed as an approximation of a different object |
| `alpha_s_nfa` | ⛔ S-3 | no NFA stock (unchanged) |

⚠ **AND `au_s_uip` IS RE-ESTIMATED CONDITIONAL ON THE PORTED `rho_s`, NOT CARRIED OVER.** Pass 1
left a `au_s_uip` that had been fitted JOINTLY with a native `rho_s` of 0.942 while shipping a
ported 0.775 — a split estimated pair, which is the R1 §3 refusal. Pass 2 fixes every ported
coefficient first and fits `au_s_uip` alone against them, so the shipped pair is internally
coherent. The pass-1 joint estimate is kept and printed as the comparator.

**Predictions unchanged from §1 except:** the 10y sign wall returns TRUE (the double loading is
gone); `financial` falls less than the rule first implied, because the UIP leg — production's
largest FX coefficient by loading — is explicitly deferred to P67.

## P65 §5 AMENDMENT — written after pass 2 and BEFORE pass 3

⛔ **PASS 2 ABORTED AT THE PILOT — AND IT ABORTED ON ITS OWN GUARD, WHICH IS THE FINDING.**
`financial.m`'s sign assertion fired: re-fitted conditional on the ported legs, `au_s_uip` came
out **−2.740 (se 0.821, t = −3.34)** — *significantly* wrong-signed, not marginally. Measured, not
inferred (`P65 MEASUREMENT` line, `p65_step/pass2/`). ⚠ Every downstream stage then ran on a tree
the pilot never rebuilt and its reports are STALE — the §1.-147 stale-report trap, met again;
pass 2's tokens below the pilot line are void and are not read.

⭑⭑⭑ **THE REAL FINDING: THREE OF PRODUCTION'S FIVE FX LEGS MULTIPLY DIFFERENTIALS THE TWIN
CARRIES ONLY THE DOMESTIC HALF OF.** Read off `au_pac.mod:2878` in full:

| leg | object | portable? |
|---|---|---|
| `rho_s * s_gap(-1)` | a persistence of the same variable | ✅ **PORT** |
| `alpha_s_uip * pv_i_uip` | a BELIEF-VAR PV over twelve belief states (`:2864`) | ⛔ no twin object — **P67** |
| `alpha_s_pi * (pi_au_gap − pi_us_gap)` | **a DIFFERENTIAL** | ⛔ twin has the AU half only |
| `beta_s_tot * pcom_gap` | a level gap, **not** a differential | ✅ **PORT** |
| `alpha_s_rlong * ([AU real long] − [US real long])` | **a DIFFERENTIAL** | ⛔ twin has the AU half only |
| `(1−rho_s)*alpha_s_nfa * (nfa gap)` | an NFA stock | ⛔ absent (unchanged) |

**A coefficient fitted on a DIFFERENCE, applied to one side of it, over-weights that side** — the
foreign half moves with the domestic one and partly offsets it. That is the §1.-49 class again
(*"estimated on an HP gap, multiplied a 4×-more-persistent state"*), and pass 2 **priced it**: with
`alpha_s_rlong` imposed on the AU half alone, the free contemporaneous rate coefficient is driven
to −2.74 at t = −3.34 to offset it. ⚠ **The register forbids imposing a stylised fact against a
significant estimate** (2026-06-14), and this estimate is significant — so the imposition is what
gives way, not the sign.

⭑ **This is exactly the grounds the ledger already states** for `UP-financial` — *"foreign rate
absent (ex PD-8)"* — now with a number behind it instead of prose.

**PASS 3 PORTS WHAT IS ACTUALLY PORTABLE, AND NOTHING ELSE:**
`rho_s` → `au_s_rho` (1:1) and `beta_s_tot` → `au_s_tot` (×100×100 on the fraction commodity gap;
the CLOSED register item, ported not re-litigated — and a genuinely NEW terms-of-trade channel the
twin's FX has never had). `au_s_uip` stays the twin's own estimate on `AU_I10Y_GAP`, re-fitted
conditional on those two. `alpha_s_pi`, `alpha_s_rlong`, `alpha_s_uip` and `alpha_s_nfa` are all
**S-3, each with its object named.**

⛔ **AND IT OPENS A SCOPE ITEM R4 DID NOT HAVE: there is no FOREIGN BLOCK in the ladder.** Three
of these five legs need `pi_us_gap` and a US real long rate. Until the twin carries a foreign
block, `UP-financial` cannot be closed by any amount of coefficient porting — which makes
`financial`'s residual count a **floor**, not a debt P65 was ever going to pay. Recorded for the
principal; **not** added to the order unilaterally, because it needs new data on the bridge (the
P69 class) and that is a scoping decision, not a step.

Predictions for pass 3: chain + PF walls PASS (the double loading and the imposed differential are
both gone); the §11.1 ruled 10y sign returns TRUE; `financial` falls only slightly; the `eps_tot_perm`
FX legs move — the ToT channel is new.
