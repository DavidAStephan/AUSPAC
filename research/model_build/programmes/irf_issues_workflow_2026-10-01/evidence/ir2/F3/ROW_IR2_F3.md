<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-06 (IR2.F3: F6; Tier 0; prototype in research scratch only) -->
# ROW IR2.F3 (F6) — the masked Newton error, and which helper to ship

Evidence here: `shim_test.txt` (2011Q1 T0 launch, the IR2.F1 failure; `solve_algo` 4). Tools: `tools/ir2_f3_shim_test.m`,
`tools/proto_f3/dynamic_backward_model_for_simulation.m` (the PROTOTYPE), `tools/newton_shim/` (the plain diagnosis shim of IR0.3).

## 1. Three behaviours of one Newton failure `[stated]`
| path state | what the caller sees |
|---|---|
| production (the routine is absent) | THROWS `Undefined function 'dynamic_backward_model_for_simulation'` — the real message is lost |
| the plain shim (forwards to `backward_model.dynamic_model`) | **RETURNS** a path with 16,360 of 22,880 forecast cells non-finite, **no error** |
| the fail-loud prototype | THROWS `TWIN NEWTON FAILURE: Nonlinear solver routine failed with errorcode=4 in period 57. \| largest residuals at the Newton starting guess: AU_KB −35.2, AU_KB_NM −22.9, AU_P_QM_L −15.9, AU_KH −13, …` |

On success the prototype is inert. At the 2026Q2 record launch the path is bit-identical with and without it, because Dynare calls the
routine only from its failure branch (`+backward_model/simul_nonlinear_model.m:148`, inside `catch Error`).

## 2. Why the plain shim must not ship `[stated]`
It changes failure semantics from a throw to a silent NaN return. Every caller that relies on the throw (85 files call
`simul_backward_model` directly; IR2.F1 §3) would then read a failed simulation as finished. MATLAB's `max` omits NaN, so a
`max(abs(…)) < tol` wall passes. The forecast evaluation's WALL4 did exactly this under the shim (IR2.F1 D1). The same exposure sits
in `condition_path.m`'s `max(worst, abs(e))`, which the IR2.F2 prototype closes.

## 3. The prototype's design `[stated]`
- It keeps production's semantics (the call throws) and makes the throw informative.
- The solver's message comes from the caller's `Error`, and the equation names from the caller's `eqtags`, both via `evalin('caller', …)`.
- It ranks the residuals at Dynare's starting guess (y = the previous quarter), which is what the branch evaluates. That is where Newton
  started, not where it stopped.
- Error identifier: `twin:newton`. An IR4.2 fallback wrapper can catch it by identifier, and it can also catch production's
  "Undefined function" form. **Either way the wrapper must test finiteness itself**, because a future Dynare release that ships the
  routine returns NaN like the plain shim.
- `evalin('caller', …)` couples it to the release's variable names (`Error`, `eqtags`). Each read is in a `try`, so a renamed variable
  degrades to "<solver message not visible>" and never to silence.

## 4. Classification `[stated]`
**(ii) tool defect** in Dynare 7.0 arm64, known since R130. The finding here is that the obvious diagnostic shim is itself a hazard.

## 5. Candidate menu for IR3.F
| candidate | kind | note |
|---|---|---|
| **(a) ship the fail-loud helper ON the default path** (`dd_twin/aux/newton_diag/`, added by the joint model's path setup) | tool | inert on success (bit-identical); every failure now names its errorcode, period and equations; semantics unchanged (it throws) |
| (b) ship it OFF the default path behind `TWIN_NEWTON_DIAG=1` (the workflow's draft) | tool | safe, but production failures keep the masked message unless someone re-runs with the flag |
| (c) ship the plain shim behind the flag | — | rejected: silent NaN (§2) |

**Recommendation:** (a), with IR4.2's wrapper, as IR4.5. (b) is the fallback if the principal wants no addition to the default path.
