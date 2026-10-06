<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 400d722d | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

# dd-twin: the supply block, fiscal, and the price sign — the first finding attributable to the dd FORM

Register §1.-75. Continuation of §1.-74 under the standing principal direction to keep
implementing. `dynare/` untouched; both certified artefacts read, never regenerated.

**Thirteen blocks** now run in one joint model and every report token is green:

| artefact | token |
|---|---|
| `blocks/*_block_report.txt` (13) | `… ESTIMATED` |
| `gates/pilot_gate_report.txt` | `PILOT GATE: ALL PASS` (6 walls, worst replication 2.06e-08) |
| `parity/monetary_irf_report.txt` | eight legs — **sign passes on all eight** |
| `parity/tot_parking_report.txt` | `ALL WALLS PASS` |
| `parity/govt_shock_report.txt` | `PARITY 3: WALLS PASS — crowding-out legs miss, attributed` |
| `probes/pac_host_probe_report.txt` | `REPRODUCED, CONTROL PASSES` |

---

## 1. The headline: the price sign flipped, and the cause was the dd form

§1.-73 measured the twin's inflation response to a tightening as **positive** where production's
is negative, and blamed the missing wage block. §1.-74 built wages, the response **halved** but
stayed positive, and the entry corrected itself: the cause was the missing supply side. This
session built the supply side too — and the response *still* barely moved. Three attributions, two
of them wrong, and the third only became testable once the first two were built.

What finally localised it is arithmetic the twin can now do on itself:

- the wage slack leg estimated **−0.00091** per pp with the right sign, and Okun estimated at
  **1.77** per unit output gap with a persistence of 0.956 — both live, both correctly signed;
- but the twin's whole monetary response is ~0.08% of GDP, so the slack channel delivers ~1e-4 on
  the wage level over ten quarters;
- against that, employment's estimated output elasticity of 0.67 means measured productivity falls
  ~0.33× the output fall, which **raises** unit labour cost by ~0.026% — twenty times larger.

The productivity channel dominates because **the twin's price TARGET carries actual unit labour
cost, and production's does not.** Production's `piQ_hat` targets the *de-trended* price level and
has no trend driver at all; actual ULC reaches production's price block only through the host's
short-run leg `gamma_ulc_nm*dln_ulc`. The dd form **requires** the target to carry a trend, and
ULC is the only trend available — so the twin was forced to put in a long-run target an object
production deliberately keeps out of one. A transitory productivity dip then moves the *desired*
price level persistently.

**This is the first thing in the whole migration attributable to the FORM rather than to a missing
block.** §1.-72 recorded that "NO part is attributable to the dd form change". That was true of
what had been measured then; it is no longer true in general, and the exception is now identified
and bounded.

**The fix stays inside the family form**: the target is a markup over **trend** unit labour cost,
`log(AU_W(-1)) − AU_PROD_TR(-1)`, where the trend productivity path is the one the supply block's
potential output is already built from — nothing new is fabricated. Firms price off normal unit
labour cost; the cyclical part still reaches prices through the short-run host leg, which is
exactly where production puts it.

**Result: the inflation peak is now −0.001132 %/q @Q6 against a certified −0.0748 %/q @Q5.** Sign
correct, phase one quarter early, magnitude still 1.5% of certified.

## 2. The supply block, and what it is not

`blocks/supply.{mod,m}` — an **Okun relation** (`au_u_rho` 0.956, `au_okun` 1.765, right-signed)
over two pilot-only filters built in `build_dbase.m`: a trailing 40-quarter mean of the
unemployment rate standing in for the NAIRU, and potential employment × cumulated trailing-mean
productivity growth, re-centred so the gap is mean-zero.

⚠ **These are filters, and the block says so in its own header.** They are the kind of fabricated
object §1.-73 refused to invent when it ruled the employment gap a *named debt* rather than a
component. The difference is that they are now declared as filters, in one place, with the
re-centring visible — not smuggled in as a weight inside somebody's target. A real supply block
replaces these two series and nothing else.

**Four named debts closed on this one state**, each at production's own loading:

| block | loading | bridge |
|---|---|---|
| employment | `a_n_y` = 0.257 on the output gap | **none** — both sides fraction class. The only loading in the twin that ports verbatim. |
| imports | `chi_m_cyc` = 0.5 | /`w_qn_nm` only |
| prices | `a_pQ_y` = 0.043 | /`w_qn_nm`/100 |
| wages | `kappa_w` | **estimated, not ported** — production loads a PV of the gap, the twin the gap itself |

Employment moves from SIMPLE to **Design II** as a result: §1.-73 ruled it simple *because* its one
material loading sat on an unconstructible gap. That is what a named debt was for — a debt that can
be paid.

⚠ **One live production loading was deliberately NOT declared, and the reason is arithmetic, not
availability.** `a_pQ_u` = −0.021 re-expressed on the twin's pp-class gap in a log target is
**−2.1e-6**, against `a_pQ_w`'s 4.367e-3 — about 1:2000. Declaring it would wire exactly the
channel WALL 6 exists to catch. The finding is the arithmetic itself: **production's price target
barely responds to slack directly; its demand response runs through wages.**

## 3. Fiscal, and a third parity exercise

`blocks/fiscal.{mod,m}` — government consumption, the last block of the scoping document's §4 list.
A policy instrument, not a behavioural block: a stable government share in the long run (unit
elasticity imposed), with `res_AU_G` as the `eps_g` analogue.

The demand decomposition is now **checkable arithmetic**: at 2026Q1, consumption 51.4%, business
investment 20.0%, dwellings 5.3%, net exports +0.6%, government 22.9%, remainder **−0.16% of GDP**
(inventories + statistical discrepancy). ⚠ Public investment is **not separately identified** — the
remainder is far too small to contain it, so it already sits inside one of the investment series.
Disclosed rather than double-counted.

**Parity exercise 3** (`parity/govt_shock.m`) is the first that tests the twin's **demand
multiplier** rather than a rate or a relative price. The shock size is derived from the government
share at the launch point, not hardcoded. Both walls pass: GDP rises, and the impact response
satisfies the demand identity exactly, with an impact multiplier of **1.04**.

The crowding-out legs miss on sign — production has ln_C at −0.359% and ln_IB at −0.418% while GDP
rises — and that was **written into the script before it ran**: crowding out needs a policy
reaction, and the twin's policy block is a reduced-form AR with nothing responding to output. Those
misses are the missing Taylor rule and close when a rule migrates.

## 4. Parity: sign passes on all eight legs

| leg | twin | certified | sign |
|---|---|---|---|
| consumption | −0.0773% @Q7 | −0.7276% @Q10 | ✓ |
| business investment | −0.0152% @Q10 | −2.1568% @Q11 | ✓ |
| dwelling investment | −0.0658% @Q7 | −0.9053% @Q7 | ✓ (phase ✓) |
| **prices (CPI)** | **−0.00113 %/q @Q6** | −0.0748 %/q @Q5 | **✓ (new)** |
| employment | falls | not in either registry | ✓ |
| **unemployment** | **rises** | +0.3334 pp @Q11 | **✓ (new leg)** |
| term structure | +0.0741 pp ann. | +0.2062 pp ann. | ✓ |
| exchange rate | −0.0164% @Q7 | −1.3200% @Q8 | ✓ (`fx_ok`) |

The unemployment leg is new and it **replaces a registry gap with a real comparison**: the
certified `u_gap` has been in the pin file all along, and until the supply block existed the twin
had nothing to compare against it. The employment *magnitude* leg remains genuinely unavailable in
both certified artefacts.

Magnitudes are still 1–11% of certified. The attribution is unchanged: no Taylor rule, reduced
belief companions, and a monetary transmission that starts small and propagates through
accelerators.

## 5. Standing checkpoints

1. **Belief-layer ratification (checkpoint 1)** — still open; Step 5 not started.
2. **Parity walls** — still the §6 provisional values, never tuned toward. Note the price fix was
   *not* a tuning: it changed which object the target carries, on a stated theoretical argument,
   and the result was measured afterwards.
3. **Scoping §4 is now complete** — every block on its list exists. What this session added beyond
   it (the supply block) is a filter-based stand-in, and replacing it with a structural supply side
   is the natural next scoping question.
4. R6 holds: nothing in `dd_twin/` is conformance evidence for production, or the reverse.
