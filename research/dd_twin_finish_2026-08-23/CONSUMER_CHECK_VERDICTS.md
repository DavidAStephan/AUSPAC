# CONSUMER-CHECK VERDICTS — dd-twin driver STAGE 3

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**Rule** `DECISION_RULE_P34.md` (pre-registered, not edited). Driver §4 STAGE 3's six checks, each
**re-pointed, re-scoped or retired with a recorded verdict**. Costing run first, as the driver
requires: `check_repoint_readiness.py` → **0 of 4 model-object consumers BLOCKED on a missing key**;
the twin object is schema-compatible and a re-point is a *path edit*. ⚠⚠ The **semantic** question is
not, and that is what the verdicts below turn on.

---

| # | check | verdict |
|---|---|---|
| 1 | `check_appendix_tables.py` | **DEFERRED to STAGE 7, with the paper.** RDP consumer: Appendix C/D would describe the twin's **240** parameters against production's **735** — an editorial decision, not a path edit. Re-pointing now turns it red **for a reason that is not a defect**, which is the driver's own doctrine. |
| 2 | `check_paper_dims.py` (Check I) | **DEFERRED to STAGE 7.** Same reason: the RDP still *describes* production. |
| 3 | `check_appendix_b.py` | **DEFERRED to STAGE 7.** Same, plus it reads the compiled **equation JSON**, not only the model object. |
| 4 | `check_zero_loaded.py` (Check J) | **RE-SCOPED, in two halves.** **S2 → BUILT as CHECK X-S4.** **S1 → NOT PORTED, for a measured reason** (below). |
| 5 | `check_target_convention.py` (Check M) | **RE-SCOPED → BUILT as CHECK X-S5.** |
| 6 | `check_satellite_fidelity.py` (Check N) | **RETIRED — verdict written below.** |

## §1 CHECK J — why S1 is not ported, stated falsifiably rather than as "it does not apply"

**S2 transfers directly and is now CHECK X-S4.** Measured: **95** exactly-zero compiled parameters,
**all 95 read by an equation**; **94** are `h_pac_*` **structural** zeros and **exactly one** is
substantive. ⚠ The two populations are **counted separately** — the twin's companions are diagonal
(§1.-97), so every off-diagonal `h_pac_*` entry is zero *by construction*, and a ratchet dominated
by a build-time identity would never fire on the population it was built for.

The one substantive zero is **`au_i10y_i1`**, the second-lag coefficient in
`AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y`. **Adjudicated
EXPECTED**: §1.-79 replaced the twin's reduced-form AR(2) policy process with production's own
**AR(1)** Taylor rule (`au_taylor_rho` 0.9616), and an AR(1) policy gap has no second-lag term, so
the weight is legitimately zero — a structural consequence of a ruled change, not an unestimated
channel. ⚠ **It is already disclosed** (`financial_block_report.txt:14`), so this is a
**re-statement, not a finding**. ⚠ If the rule ever regains a second lag, X-S4 is where that
surfaces.

**S1 is NOT ported, and the reason is measured, not assumed.** Its question is *"is a state
weightless against the largest same-unit-class loading in the same vector?"* — **26 of the twin's
27 h-vectors carry ≤1 nonzero non-constant loading**, so on them the question is **undefined**: the
only nonzero *is* the largest. (The single exception is `h_pac_consumption_component4`, whose
`AU_YH_RATIO` perceived law reads `AU_Y_GAP` and `AU_U_GAP`.)

⭑⭑ **AND THE TWIN ALREADY ANSWERS THE QUESTION BETTER — VERIFIED, NOT ASSERTED.** `pilot_gate`
**WALL 6** compares every declared kind-ll component in **CONTRIBUTION units**, and the report says
so in its own words: *"contributions = |h| x std(state), not raw coefficients"*. That is precisely
the metric `check_zero_loaded.py`'s **own docstring** names and declines to compute:

> *"The honest metric would be |loading| x sd(state) from the companion's stationary covariance,
> which needs MATLAB … This check is the cheap, MATLAB-free proxy."*

Re-verified this pass: WALL 6 is **present and green** (`every declared kind-ll component is
materially loaded (wall 0.001) : true`) with an **inline negative control that visibly fails**
(*"the same flag with each weight forced to zero comes out FALSE"*). ⭑ **The twin implements the
metric production documents itself as unable to do.**

And **CHECK X-S1** (§1.-126) closes the case **both** miss — Check J's own stated limit, *"the
coefficient is fine but the state never moves"*.

## §2 CHECK M — the `_hat` bijection does not transfer; the twin's own does

**Measured: the twin has ZERO `AU_*_HAT` names.** Production's Section 1 asserts `_hat` ⟺ the six
PAC blocks; there is nothing in the twin for that to range over. The lowercase `c_hat` / `ib_hat`
occurrences are **comments referring to production's names**, not twin variables.

The twin's own convention is real, and **CHECK X-S5** asserts it **in both directions**:

* **`X_TARGET` ⟺ the host carries a COMPOSITE (multi-component) PAC expectation**
* **`X_O` ⟺ a SIMPLE (single-component) one**

Measured on the current tree: **10 error-correcting hosts, 7 `_TARGET` (2–6 expectation terms), 3
`_O` (1 each), 0 violations.** Direction (b) is the one with teeth — it is what stops a suffix
drifting into a generic "target-ish" marker, exactly as Check M's own docstring says of its own.
Both directions carry a negative control (NC6, NC7).

⚠ **Production's `target_convention_pin.txt` is NOT ported.** It carries hand-adjudicated
`EC`/`EC-UNS`/`NOT-EC` verdicts over production's candidates, and every one of them is a claim about
`au_pac.mod`. The twin's bijection is **fully mechanical and needs no pin** — which is a *stronger*
position than production's, not a weaker one.

## §3 CHECK N — the retirement verdict, written as a claim about what stops existing

> **Check N asks whether a SATELLITE still matches the LIVE model.** It fires on `au_pac.mod` or any
> `dynare/aux/aux_*.mod`, and its three sections all presuppose a **second file** carrying a
> companion whose parameters can drift from the model's.
>
> ⛔ **WHAT STOPS EXISTING: THE SATELLITE FILE ITSELF.** The twin has **no `aux_*.mod`** — verified
> mechanically, `find dd_twin -name "aux_*.mod"` returns **0**. Each block declares its companion
> **inside its own `.mod`** as a `var_model`, and `pac.update.expectation` runs at **build time**
> in the same MATLAB session that estimates the block. There is no second artefact to drift, and no
> interval during which one could.
>
> **Check N's question therefore collapses to "is the companion declared in the model", which the
> `var_model` declaration answers by construction** — the driver's §4 STAGE 2 wording, confirmed
> here by measurement rather than adopted.
>
> ⚠ **AND ITS S1 SUB-QUESTION SURVIVES IN A DIFFERENT PLACE, so the retirement is not a loss.**
> S1 — *a shared parameter name holding different values in two files* — is the general
> stale-duplicate class, and the twin's analogue is **CHECK V** (`check_provenance.py`), which tags
> every live parameter ESTIMATED/IMPOSED/PORTED/MINTED and surfaces value mismatches against the
> report that claims them, with two negative controls. **Verified green this pass.**
>
> **Checkable, so this verdict can be falsified rather than believed:** if `dd_twin/**/aux_*.mod`
> is ever non-empty, or if any block moves `pac.update.expectation` out of its build script, this
> retirement is void and Check N must be ported.

## §4 WHAT MOVED, AND WHETHER IT IS GREEN

| built | result |
|---|---|
| **CHECK X-S4** | `94` structural / `1` substantive, the substantive one adjudicated EXPECTED with a reason. Ratchet green. |
| **CHECK X-S5** | `7` composite / `3` simple / **0 violations**, both directions. Green. |

`CHECK X: 2 OPEN/FAIL item(s) — S1:AU_PIW_GAP, S3:AU_PIW_GAP` — **unchanged**, because X-S4 and
X-S5 add no new OPEN item. **Seven negative controls, all firing** (NC1–NC7).

**STAGE 3 EXITS DONE**: all six carry a recorded verdict, and the two that moved are green.
