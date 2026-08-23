# DECISION RULE P42 — the own-lag defect, and the TRANSITIVE reference closure that fixes it

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: e74c964f62c3 | repo-head: 2a1429b3 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**PRE-REGISTERED BEFORE ANY EDIT OR RUN.** Successor to `DECISION_RULE_P41`, which is **not
edited**. Third consecutive rule in this chain whose predecessor's defect is recorded here rather
than patched there.

---

## §0 ⛔ P41 SCORED, AND THE DEFECT ITS OWN REFUTED PREDICTION EXPOSED

| # | verdict |
|---|---|
| **P41-A** | ✅ **HOLDS.** Worst SHAPE-1/2 decomposition residual **1.063e-14**, coded as an `assert`. |
| **P41-B** | ✅ **HOLDS.** `eps_c` GDP: `AU_HH_COR` at **96.1 %**, above the 50 % bar. |
| **P41-C** | ✅ **HOLDS, and precisely.** `eps_s` dwelling sign localised to `a_ih_uc_w*AU_I_GAP` at **104.5 %** of the target response, sign `+1` against a certified `-1`. |
| **P41-D** ⭑ | ✅ **HOLDS.** The open one: **1** (M) MULTI-SOURCE against a band of 0–6. |
| **P41-E** | ⛔ **REFUTED — and the refutation is the finding.** |

⭑⭑⭑ **P41-E PREDICTED THE UNEMPLOYMENT LEGS WOULD BE DOMINATED BY `AU_Y_GAP` AT ≥ 90 %. THE
MEASURED DOMINANT CONTRIBUTOR IS THE LEG'S OWN LAG, AT 83.2 %.** `-au_okun*AU_Y_GAP` carries only
**16.8 %**. Chasing that down exposes a defect in **my own instrument**, not in the model:

> ⛔ **FIFTEEN OF P41's SIXTEEN `(I) IDENTITY-INHERITED` ATTRIBUTIONS ARE VACUOUS.** In each, the
> dominant "contributor" is the leg's own autoregressive lag — `au_u_rho*AU_U_GAP(-1)` (83.1–83.2 %,
> seven legs) or `au_taylor_rho*AU_I_GAP(-1)` (95.8–96.1 %, eight legs). The instrument's own
> sentence reads *"its phase is a DERIVED CONSEQUENCE of `au_u_rho*AU_U_GAP(-1)`'s phase"* — which
> says **this leg peaks late because it peaked late last quarter.** That is a restatement, not an
> attribution, and **driver criterion 1 is therefore NOT met on those fifteen legs.**

⚠ **AND P41's OWN (M) GUARD COULD NOT CATCH IT.** (M) fires when *no* contributor reaches 50 %.
Here one contributor reaches 96 % — the classifier was maximally confident and maximally
uninformative. **A share threshold cannot distinguish a source from a propagation mechanism**; only
the equation's structure can. That is the transferable lesson and it is this chain's third instance
of *a device meant to remove a wall's influence re-creating it elsewhere* (§1.-111, §1.-116, §1.-117).

⭑ **P41-B SURVIVES UNTOUCHED** and is the one (I) leg with a real driver, which is why the defect
was visible at all: `eps_c / gdp_pct` sits on SHAPE 1, an identity with **no own-lag term**, and it
returned `AU_HH_COR` at 96.1 %. The two shapes disagreed, and the disagreement was the signal.

## §1 THE FIX — AN AUTOREGRESSIVE TERM IS PROPAGATION, NOT SOURCE

For a first-order filter `y_t = rho*y_{t-1} + SUM_j c_j*x_{j,t}` started from `y_0 = 0` (true here:
every path is a DIFFERENCE of two simulations that coincide before Q1), the solution is exactly

```
    y_t = SUM_{k >= 0} rho^k * SUM_j c_j * x_{j, t-k}
```

so the contribution of driver *j* is `SUM_k rho^k * c_j * x_{j,t-k}` and **these sum to `y_t`
exactly, with no own-lag term at all.** The autoregression does not disappear — it is *inside*
every driver's contribution as the `rho^k` weight, which is precisely where it belongs: it shapes
**when** the driver arrives, and the driver decides **what** arrives.

This is not a softening of P41's test. It is **still an exact identity**, so P41-A's self-assert
survives and is strictly stronger (it now has to hold over the whole convolution, not one quarter).

## §2 AND THEN THE CLOSURE IS FOLLOWED TRANSITIVELY, WHICH IS §1.-125's ACTUAL DEVICE

§1.-125 did not stop at one level. It classified on a **DERIVED reference closure** — the README's
words are *"a component whose derived reference closure reaches a twin PAC host"*. So each dominant
driver is decomposed in turn until the chain terminates at a **twin PAC host** or an **exogenous**:

| node | equation, read off the compiled model | drivers |
|---|---|---|
| `AU_U_GAP` | `= au_u_rho*AU_U_GAP(-1) - au_okun*AU_Y_GAP` (`:846`) | `AU_Y_GAP` |
| `AU_I_GAP` | `= au_taylor_rho*AU_I_GAP(-1) + au_taylor_pi_r*AU_PI_GAP(-1) + au_taylor_u_r*AU_U_GAP(-1)` (`:666`) | `AU_PI_GAP`, `AU_U_GAP` |
| `AU_PI_GAP` | `= 100*diff(log(AU_PQ)) - AU_PIBAR` (`:669`) | `AU_PQ`, `AU_PIBAR` |
| `AU_Y_GAP` | `= log(AU_YER) - AU_YSTAR_L` (`:861`) | `AU_YER`, `AU_YSTAR_L` |
| `AU_YER` | the demand identity (`:855`) | the ten twin hosts + `AU_REST_DEM` |

**TERMINALS** are the twin's own PAC hosts (`AU_HH_COR`, `AU_IB_M`, `AU_IB_NM`, `AU_IH`, `AU_X`,
`AU_M`, `AU_G`, `AU_N`, `AU_PQ`, `AU_W`) and exogenous levels. A chain that reaches
`AU_HH_COR` inherits **§1.-125's (C) ruling**; one that reaches `AU_IB_NM` inherits **(A)/S-3**; and
so on. The attribution is then the terminal's own **already-ruled** verdict, reached by a computed
path — which is what "measured attribution" has meant in this chain since §1.-125.

⚠⚠ **THE NODE TABLE IS HAND-TRANSCRIBED FROM THE COMPILED MODEL, AND THAT IS THE PASS-31 FAILURE
MODE** (*"a typed classification inside an instrument is this repo's dominant failure mode wearing a
lab coat"*). **The mitigation is structural, not care:** every node asserts that its own
decomposition reproduces its own left-hand side to machine precision. **A mis-transcribed node
fails its own identity check and stops the run.** A wrong table cannot pass silently.

## §3 THE PHASE LAG IS MEASURED, NOT ASSERTED

Saying "the AR delays it" is worth nothing without a number. Each SHAPE-2 node reports the
**measured lag**: the peak quarter of its dominant DRIVER against the peak quarter of the node
itself. That is the AR's contribution to phase, in quarters, derived from the two paths.

## §4 THE PREDICTIONS

| # | prediction | band |
|---|---|---|
| **P42-A** | **THE SELF-ASSERT, STRENGTHENED.** Every convolution decomposition reproduces its own left-hand side over the FULL horizon. `assert`, not observation. | max rel. residual < 1e-8 |
| **P42-B** | With the own-lag term removed, **every unemployment leg is 100 % `AU_Y_GAP`** — the Okun equation has exactly one non-autoregressive driver, so the share is 1 by construction and the only content is the CHAIN and the LAG. ⚠ This one is nearly a tautology and I am saying so rather than banking it as a hit. | share = 1.000 |
| **P42-C** | **THE ONE I ACTUALLY WANT.** For the policy-rate legs, the dominant non-AR driver is **`AU_U_GAP`, not `AU_PI_GAP`** — the twin's Taylor rule reacts to an activity gap that moves an order of magnitude more than its inflation gap. | `AU_U_GAP` share ≥ 0.60 |
| **P42-D** ⭑ | **OPEN — I DO NOT KNOW.** How many of the 25 chains **terminate at `AU_HH_COR`**. Consumption is the twin's largest demand component and §1.-125 ruled it **(C) UNREACHABLE**, so if most chains land there the whole battery's phase result collapses to *one already-ruled fact restated 25 ways* — which would be a **much stronger and much less flattering** result than 25 independent misses. I cannot derive it. **No band.** |
| **P42-E** | No chain reaches a terminal that is **not** a twin PAC host or an exogenous, i.e. the node table is closed. | 0 open chains |

## §5 THE KILL CLAUSES

* **K1** — any battery token moves, or Check W drifts. **S-1: revert, record, stop.**
* **K2** — a node's identity assert fires. **The node table is wrong. Fix it, re-run, and record
  that the first transcription was wrong** — do not adjust the tolerance.
* **K3** — a chain fails to terminate within **6** hops. Report it as an **OPEN CHAIN**, not as a
  terminal; a truncated chain presented as a closure is the laundering K6 forbids.
* **K4** — I find myself wanting to add a node **after** seeing where a chain lands, in order to
  reach a more convenient terminal. **Forbidden.** The table is written from the compiled equations
  before the run, and a chain that stops early is **(O) OPEN**, a reportable result.
* **K5** — any edit to `twin_baseline.m`, a block, or a shipped `.mod`. **Stop.**
* **K6** — the same stage fails twice with different approaches. **S-4.**

## §6 DONE

1. All 25 legs re-classified with the own-lag term removed and the closure followed to a terminal.
2. The 15 vacuous attributions **replaced by measured chains**, or honestly reported **(M)/(O)**.
3. P41's five predictions scored (§0 — done, above, before the run).
4. Tokens and guards unchanged. Nothing committed. Production untouched.
