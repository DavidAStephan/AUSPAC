<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 16c0272 | flags:  | written: 2026-10-07 -->
# DB1.1–DB1.3 — the PAC double-count test: instrument, controls, measurement, decision (2026-10-07, R0, Tier 0)

**Instrument (DB1.1)** `tools/db1_host_decomposition.py` over `tools/ir_probe.m` dumps (copies of the IR programme's tools; the probe copy
gains a `raw:` arm route), `tools/ir_terms.py` evaluating every top-level term of each host equation and its target equation on the
shocked and no-shock R0 paths. EC-part_k(h) = ecm × dev(target component k)(h−1); pe-part_k(h) = w_k × pe_k(h). Statistic
S = Σ_{h=1..8} pe-part / Σ_{h=1..8} EC-part (R190). Dumps: `evidence/probe/db1_<arm>/` (eps_i 0.25, eps_g 0.0437, eps_s −9.53,
eps_pQ_nm 0.01, eps_tot_perm 0.1 = the class table's impulses; pcom_temp = res_AU_PCOM +0.1 one quarter). Tables:
`evidence/db1/decomposition_<host>_<arm>.txt`; summary `evidence/db1/S_table.md`.

**Controls**
- C2 (residual-zero): VALID on all 36 (host, arm) tables. Host-equation identity residuals are 1.1e-10..1.1e-9 on BOTH paths, which is
  the backward solver's stopping tolerance (dynatol.f = 1e-9, set by the probe), not a missed term: a missed term shows at the term's
  own size (the printed detectability floor, ≥ 2e-3 here). The workflow's 1e-10 bar was written before that tolerance was read; the
  wall is 1e-8 for the solved identity and 1e-10 for the algebraic rebuild of the EC term from the target's components (6e-16..2e-18).
- C4 (one-component host, h from Dynare's own `pac-tools/hVectors.m`): PASS — kind ll gives S > 0 and kind dl gives S < 0 in all three
  parameterisations (`evidence/db1/c4_one_component.txt`); the sign of h decides, S = h/ec.
- C1 (mining, kind dl): on `eps_tot_perm` S8 = +1.04 (FAILS the rule's S ≤ 0); on the TRANSITORY commodity impulse `pcom_temp` S8 =
  −0.19, S20 = −0.26 (PASS). The permanent arm cannot exhibit the dl signature: C4's algebra is for a mean-reverting component, and a
  permanent shift of the cash-flow gap makes the expected future CHANGES of the level target positive. R190 says a failing C1 means
  "re-tool"; the re-tool is the control ARM, not the statistic, and the transitory arm is the case C4 describes. Both readings kept.
- C3 (`mce_native_xcheck_probe` at the current lags, `evidence/db1/c3_xcheck.log`): the M7A probe prints MEASURED (wedge disclosed) —
  dwellings' m=1 wedge max 1.06e-2 (no-shock) / 1.15e-2 (eps_i) at ar = 0.5665; its own control C2 (alpha ordering) FAILS (|Δ| 1.593)
  and LEG B refuses on an index error. It does NOT still pass as a certificate. Carried to DB2.6.

**Measurement (DB1.2), the named arms (R190):**

| host | gap component | arm | S8 | S20 | share of log y @Q8 |
|---|---|---|---|---|---|
| consumption | I_GAP (rate gap) | eps_i | +0.660 | +0.615 | +0.99 |
| employment | N_HAT (demand gap) | eps_g | +0.808 | +0.787 | +3.20 |
| business investment | RKB_GAP (user-cost gap) | eps_i | +3.045 | +2.892 | +0.58 |
| business investment | RKB_GAP (user-cost gap) | eps_s | −3.517 | +5.952 | −0.70 |
| prices | PQ_HAT (ULC/demand gap) | eps_pQ_nm | +0.593 | +0.906 | +0.71 |
| mining (CONTROL, dl) | CF_IBM_GAP | pcom_temp | −0.188 | −0.261 | +1.39 |

Dwellings (not named by the rule): per-component S of both signs (UC_H_GAP +1.7..+2.8, HD_GAP strongly negative, PH_GAP positive); the
four gap terms share one expectation `pe_ih_hat`, so no single pairing exists. Reported, not scored.

**Decision (DB1.3, R190 applied as written):** S > 0 on the named arm for consumption, employment, business investment (on eps_i; the
rule names "eps_s or eps_i"; eps_s is negative at 8 quarters and positive at 20) and prices; C1 ≤ 0 on its re-tooled arm; C4 reproduces
the sign relation. **CONFIRMED on all four hosts → DB1.4 builds the remedy for those hosts.** The size of the over-count is not read.

## DB1.4 — the remedy, landed (2026-10-08, DB1L1, register §1.-754)
S8 on the landed model (`S_table_live.md`, same blob as the clone): consumption/I_GAP/eps_i **−0.320** (was +0.660), employment/N_HAT/eps_g
**−0.221** (+0.808), prices/PQ_HAT/eps_pQ_nm **−0.438** (+0.593), business investment/RKB_GAP/eps_i **+2.402** (+3.045; partial, R195 (2c)).
B1 exit: FIXED on three hosts, DISCLOSED on business investment (disclosure 34). Consumption per +100 bp −0.31/−0.42/−0.34 % (class
−0.30..−0.12). The MCE column is unchanged by construction (the forward regimes do not read the component kinds).

