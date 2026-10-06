# dd-twin §1.-81 ITEM 3 — what ends `T_valid`: not the I/K closure, and not any one block

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

Continues `FINDINGS.md` in `research/model_build/dd_twin_port/dd_twin_pf_terminal_2026-08-21/`, which measured that the
twin's PAC targets have no asymptotic drift and so promoted ITEM 3 — give the twin a balanced
growth path — from one of two ways out to **the only way out**. §1.-77 named the **I/K stock–flow
closure** as its first step.

The decision rule was written **before** the measurement, in `DECISION_RULE.md` beside this file,
and explicitly allowed the measurement to **rule the closure out**. It did.

Reproduce (CWD = `dd_twin/model/`, called by name): `bgp_probe`. Production untouched.

---

## The verdict, through the pre-registered rule

Both controls pass first: `AU_REST_DEM` is exogenous and its measured growth is **exactly
0.000e+00** with differential exactly −(GDP growth); the adding-up identity reconstructs `dlogY`
from each period's own shares to **2.214e-05** against a 5e-4 wall.

Growth differentials against GDP, no-shock baseline, last 40 of 400 solvable quarters (%/q):

| component | g early | g late | diff early | diff late | accelerating |
|---|---|---|---|---|---|
| `AU_M` | 0.793 | 1.014 | +0.164 | **+0.675** | yes |
| `AU_IB_M` | 2.741 | 0.996 | +2.112 | **+0.657** | no |
| `AU_X` | 0.599 | −0.251 | −0.030 | **−0.591** | yes |
| `AU_IH` | 0.371 | −0.137 | −0.258 | −0.476 | yes |
| `AU_IB_NM` | −0.172 | −0.033 | −0.801 | −0.373 | no |
| `AU_HH_COR` | 0.855 | 0.219 | +0.227 | −0.120 | no |
| `AU_G` | 0.388 | 0.339 | −0.241 | **−0.001** | no |
| GDP | 0.629 | 0.340 | — | — | — |

**The top three differentials are within a factor of 1.14 of each other and of both signs.** The
pre-registered rule's candidate **D fires**: *no single block — the twin has no common `g_y`*, and
under that rule **no single-block fix may be started this session**. That outcome was written down
first precisely so it could not be avoided by picking a block after the fact.

### Candidate A — the I/K closure — is ruled out, on the evidence rather than by omission

The rule required **both** halves: an investment block leading *and* the I/K ratio failing to
settle. **Neither investment block leads.** `AU_IB_NM` ranks fifth and `AU_IH` fourth; the leaders
are imports and mining.

| ratio | Q1 | Q100 | Q240 | terminal | implied `g` = I/K − δ |
|---|---|---|---|---|---|
| `(IB_M+IB_NM)/KB` | 0.02078 | 0.01974 | 0.02129 | 0.02269 | **+0.93 %/q** |
| `IH/KH` | 0.01248 | 0.00949 | 0.00759 | 0.00652 | **−0.07 %/q** |

⚠ Read the last column as the diagnosis it is. Production imposes BGP `I/K = g + δ`
(`au_pac.mod:2364`). The twin's two capital stocks imply **mutually inconsistent growth rates that
are also inconsistent with GDP's measured 0.34 %/q** — and the dwelling one is *negative*, i.e.
gross housing investment has fallen below depreciation and the housing stock is shrinking. So the
capital block is not innocent; it is simply **not the thing that ends `T_valid`**, and building the
closure first would have been treating a symptom because it was the one already named.

### Candidate B fires on the ranking, and its obvious explanation is **refuted by measurement**

Imports lead. The natural account: `AU_IAD_L` is an **import-content**-weighted average of the same
components GDP weights by **expenditure share** (`consumption_joint.mod:627`), the elasticity on it
is imposed at 1 (§1.-78), so two weightings of the same growth rates must diverge — making B and D
one finding rather than two.

**That story is testable and it fails.** Under a unit elasticity the index growth *is* the import
growth:

| | early (Q1–40) | late |
|---|---|---|
| index growth `Σ w_iad·g` | 0.639 | **0.132** |
| measured import growth | 0.793 | **1.014** |
| unexplained residual | 0.154 | **0.882** |
| GDP growth, for scale | 0.629 | 0.340 |

Late, the index would push imports **below** GDP (0.132 vs 0.340) while they in fact grow far above
it. So **the import drift is not the re-weighting**, and "imports lead because the index re-weights"
is withdrawn rather than shipped as a narrative. Whatever carries it sits inside the import block's
own target — its constant, the relative-price component, or the growth-neutrality term. That is a
**named, unresolved question**, and per the D verdict it was not chased here.

---

## ⚠⚠⚠ Two findings the probe produced that were not what it was looking for

### 1. `AU_G` already satisfies the BGP condition, and it shows how

`AU_G`'s differential is **−0.00081 %/q** — three orders below every other block — and its share
moves 0.2268 → 0.2038 across 400 quarters. It is the one block whose target is keyed to GDP:
`AU_G_O = res + au_fisc_tar_const + au_g_share·log(AU_YER(-1))` (`consumption_joint.mod:636`).

**The twin therefore already contains a worked example of the fix, inside itself.** A target that
inherits GDP's growth stops its share drifting, in this model, measured. That is the pattern the
common-trend job has to generalise — not by keying every target to GDP (consumption's target is
permanent income, imports' is an absorption index; that would be economics by convenience) but by
giving the **trend objects those targets are built from** a common growth rate, which is exactly
what production's declared `g_y`/`g_pop`/`g_ib` do.

### 2. ⚠⚠ `T_valid` = 168 is netting an offsetting composition shift inside one aggregate

`tot_parking` measures `T_valid` over five shares and takes **`IB_M + IB_NM` as one**. Decomposed:

| component | share Q1 | Q100 | Q240 | terminal | leaves [0.5×, 2×] at |
|---|---|---|---|---|---|
| `AU_IB_M` | 0.0287 | 0.1342 | 0.3818 | 1.1117 | **Q32** |
| `AU_IB_NM` | 0.1181 | 0.0804 | 0.0572 | 0.0327 | Q230 |
| `AU_IH` | 0.0540 | 0.0477 | 0.0316 | 0.0156 | Q280 |
| `AU_M` | 0.2325 | 0.2787 | 0.3622 | 0.8772 | Q297 |
| `AU_X` | 0.2511 | 0.2355 | 0.1514 | 0.0649 | Q282 |
| `AU_HH_COR` | 0.5120 | 0.5365 | 0.5113 | 0.4351 | never ≤ Q400 |
| `AU_G` | 0.2268 | 0.2122 | 0.2062 | 0.2038 | never ≤ Q400 |

**Mining investment's share alone doubles by Q32.** It survives to Q168 in `tot_parking` only
because a *rising* mining share is netted against a *falling* non-mining one inside the combined
investment aggregate. So every long-run wall read at Q168 is read on a path where mining investment
is already between **4.7× (Q100) and 13.3× (Q240)** its launch share. That is §1.-72's
"read shares at the launch point" one level deeper: the rule was applied to the reporting, then to
the walls at §1.-77, and it is still being defeated by an aggregate that hides the composition
shift it exists to detect.

⚠ **Not changed here, and deliberately.** Re-partitioning `T_valid` would move the horizon of every
long-run wall in the twin at once — precisely what the staging discipline forbids doing in the same
pass as anything else (§1.-78 lost an attribution that way; §1.-79 avoided the repeat only by
staging). It is flagged with the measurement attached, for the principal.

---

## What "give the twin a BGP" actually is — scoped, not started

The D verdict forbids a single-block fix, so this is the deliverable. The job is **not** the I/K
closure and **not** the import block; it is that the twin has no common trend growth rate, which
production supplies as declared constants every trend keys off.

1. **Declare the trend growth rates.** Production has `g_y`, `g_pop`, `g_ib`. The twin has none —
   each block's drift is whatever its own estimated constant produces. Everything below depends on
   this existing first.
2. **Make each PAC target's trend component consistent with them.** `AU_G` is the existence proof
   (differential −0.0008); `AU_IB_M` is the counter-example and the worst offender — §1.-81 measured
   its target drift **constant to 0.00 across four windows**, a hardcoded deterministic drift of
   +1.0 %/q against GDP's +0.34 %/q. A fixed drift that is not the common drift is the most
   mechanical BGP violation available and is the natural first target once (1) exists.
3. **Then the I/K closure**, in production's own form
   `dln_k = (1−δ−g/100)·dln_k(-1) + (δ+g/100)·(dln_i − g_i)` — which cannot be written before (1),
   because the `g` in it *is* the common trend growth rate. That ordering is why the closure was
   the named debt and still could not be the first step.
4. **Re-derive `T_valid` on the finer partition** once the above lands, and re-read every long-run
   wall against it — as one deliberate, staged change with the before/after published.
5. **Only then** re-run `pf_phase2_probe`. LEG C's ladder already shows the twin reaching
   3.310e-04 relative between T = 140 and 160 (inside the 1e-3 wall); what fails is monotonicity
   and the shorter horizons, both of which are the same drift problem.

### Two named, unresolved questions this pass created

* **What carries the import drift?** The scale driver explains 0.132 %/q of a measured 1.014 %/q.
  The residual is inside the import target — constant, relative price, or growth-neutrality term.
* **The dwelling capital stock is shrinking** (`IH/KH` = 0.0065 against `δ_h` = 0.0072). Whether
  that is a target-drift artefact or a genuine mis-specification is untested.
