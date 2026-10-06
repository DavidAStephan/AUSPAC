<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-06 (IR2.F2: F5; Tier 0; prototype in research scratch only, production untouched) -->
# ROW IR2.F2 (F5) — the scenario tool's conditioning loop steps in the wrong units on log-form hosts

Evidence here: `units.csv` / `units_log.txt` (the impact derivative of every residual of the joint model, 127 pairs from `res_pairs.csv`);
`proto_test.txt` (the prototype against a byte copy of the production loop). Tools: `tools/ir2_f2_units.m`, `tools/ir2_f2_proto_test.m`,
`tools/proto_f2/condition_path.m` (the PROTOTYPE, research scratch) and `proto_f2/condition_path_prod.m` (a byte copy of production,
renamed). All runs were at the R0 record launch 2026Q2 with H = 40 and beliefs `partnered`.

## 1. The mechanism `[stated]`
`dd_twin/scenario/condition_path.m` updates `X(q, j) += e`, where e is the variable's miss. That is a Gauss–Seidel step with slope 1, so
it converges only where d = ∂var(q)/∂res(q) satisfies |1 − d| < 1. The forward loop `condition_path_fwd.m` measures its Jacobian, so it
is not affected.

## 2. Which residuals `[stated]` (`units_log.txt`)
| class | count | residuals (d at impact) | the unit step |
|---|---|---|---|
| unit (|d − 1| < 1e-3) | 104 | — | exact |
| near-unit (contemporaneous feedback) | 9 | `res_AU_PI_GAP` 1.049, `res_AU_S_GAP` 1.049, `res_AU_E_L` 1.048, `res_AU_PI_C` / `_AU_CORE` 1.031, `res_AU_PI_M_NE` 1.028, `res_AU_PI_M_E` 1.020, `res_AU_YER` 1.020, `res_AU_Y_GAP` 1.019, `res_AU_IAD_L` 0.994 | converges, at factor ≤ 0.05 per pass |
| **level-of-a-log host** (`diff(log(X)) = … + res`) | **14** | `res_AU_HH_COR` 364, `res_AU_M` 168, `res_AU_G` 160, `res_AU_PQ_C` 156, `res_AU_PQ_NM` 108, `res_AU_X_RES` 97, `res_AU_IB_NM` 86, `res_AU_X_NR` 78, `res_AU_IH` 38, `res_AU_IG` 28, `res_AU_W` 25, `res_AU_IB_M` 20, `res_AU_N_MKT` 9.5; d = the variable's level | **diverges** (factor d − 1 per pass) |

Twenty-three residuals are classed NON-UNIT in `units.csv`: the 9 near-unit ones and the level-of-a-log hosts. The production loop
cannot condition consumption, imports, government consumption, the price level, business, dwelling or public investment, exports,
wages or employment at all.

The README invites exactly this ("government consumption is conditioned through `res_AU_G`"). The shipped specs avoid it only because
all 13 use `res_AU_I_GAP`, `res_AU_PCOM` or `AU_WDR_L`.

Production on the four diff(log) cases (`proto_test.txt` B–E) throws Dynare's masked Newton error. The loop's overshoot drives the
backward solve to a point where Newton fails.

## 3. Candidate (a), prototyped `[stated]` (`proto_test.txt`)
`proto_f2/condition_path.m` makes three changes:
- It measures each inverted leg's impact derivative once, with one probe solve per leg at its first window quarter (h = 1e-4).
- It steps by e/d where |d − 1| ≥ 0.5, and keeps the unit step otherwise.
- It asserts that every miss is finite. This closes the loop's exposure to IR2.F1's D1: its `max(worst, abs(e))` omits NaN.

| case | production | prototype |
|---|---|---|
| A1 policy rate (example) | hit 0 | **bit-identical** (path and innovations) |
| A2 commodity (example) | hit 0 | **bit-identical** |
| A3 world demand (example, exogenous) | hit 0 | **bit-identical** |
| A4 FX −2 % (near-unit, d 1.049) | hit 3.6e-14, 41 solves | **bit-identical** |
| B G +1 % q1–8 | THROWS | hit 1.1e-13; matches a log-step reference to ≤ 2.2e-13 (GDP, CPI log ×100; U) |
| C consumption +1 % q1–4 | THROWS | hit 1.1e-13; matches the reference to ≤ 1.8e-13 |
| D G +1 % and rate +100 bp jointly | THROWS | both legs hit (1.1e-13, 0) |
| E CPI level +0.5 % q1–4 | THROWS | hit 1.1e-13; matches the reference to ≤ 5.2e-13 |

**Costs:**
- One extra solve per inverted leg, plus one base solve. `info.solves` therefore rises by 2 on the examples; that is metadata only.
- A new `info.step_divisor` field.

**Not run here, owed at IR4.3:**
- the forecast evaluation's 2010Q1 conditional run, which needs a T2 clone, reproduced without the harness's `log_legs`;
- Check SCN;
- the six examples and the seven OC examples through `run_scenario.sh`.

The prototype is bit-identical on every instrument those specs use (A1–A3), so the examples are expected to stay identical `[inferred]`.

## 4. Classification `[inferred from 1–3]`
**(ii) tool defect.** The loop assumes an additive same-unit residual, which 14 log-form hosts violate by their level. It is not a model
defect, and it is not visible on any shipped spec.

## 5. Candidate menu for IR3.F
| candidate | kind | note |
|---|---|---|
| **(a) a measured impact derivative in the ONE R0 loop** (the prototype) | tool | bit-identical on every additive leg; automatic; also covers any future scaled residual; Check SCN S1/S5 stay one loop per regime class |
| (b) a `log` flag per leg (the harness's `log_legs`) | tool | the user must know which residuals are log-form; the near-unit class stays as it is |
| (c) README only: list the 14 residuals the tool cannot condition | disclosure | leaves the defect in place |

**Recommendation:** (a), as IR4.3, plus a README line saying that log-form hosts are conditioned in their own level units.
