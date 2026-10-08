<!-- model-sha1: 8234b53d3a9392df8ef3697b71ffbb3510f90bbf | repo-head: 9a6d56f | flags:  | written: 2026-10-09 -->
# SCOPE: DB2.6 — the m=1 wedge at the shipped AR lags, all six hosts (written 2026-10-09 00:20, before any build)

**The object.** The MCE and HY joints carry AUSPAC's hand-rolled m=1 forward recursion for each PAC expectation (`build_joint_mce.m`; a CLAUDE.md closed item). Ladder row 4b-M7 (M7A, register §1.-327) measured its wedge against Dynare's native PAC/MCE machinery on ONE host (dwellings, `pac_ih`) at the lag of that day: WEDGE 1.313e-02 on a pulse, with the AR share `S4` 88 % of it. DB2.6 owes the same number for all six hosts at the SHIPPED lags (dwellings 0.567 since E1-ih, employment 0.798 since LB1/DB1.4's hold, the ported lags of the rest), published beside the regime table as the regime-comparability caveat.

**The instrument that exists.** `auspac/probes/mce_native_xcheck_probe.m` (810 lines; 53 host-specific lines naming `pac_ih`/`AU_IH`/dwelling): E1 generates a scratch copy of the dwelling block with `model_consistent_expectations` and compiles it from `auspac/blocks/`; E2 reads the native MCE parameters; E4/E5 build the comparison arms on the joint; the report carries ARM0/ARM4 identity, the GN share, the AR share `S4`, the closed form and the WEDGE. Its record: `auspac/probes/mce_native_xcheck_report.txt` (M7A run 4, 2026-09-06).

**What DB2.6 needs.** (1) The probe parameterised by host: a table {block file, pac model name, host variable, the EC/lag parameter names, the target equation name} for the six hosts, and E1's scratch-block generation made generic (each block's `.mod` differs in its `pac_target_info` components and `@#include` lines; the generator asserts its anchors per block). (2) One run per host, the six WEDGE numbers and their AR shares at the shipped lags, in one report (`auspac/probes/mce_native_xcheck_report.txt` gains a six-row table; the dwelling row re-measured at 0.567 against M7A's 0.557-era number). (3) The caveat line beside the regime table (`make_auspac_regime_table.py`) and a DISCLOSURES line (owned by the DB2.6 entry). No model change; no battery; the probe's own identity controls (C-P, C1, C3) per host.

**Effort.** A half-day MATLAB row: the generalisation is the work (each host's scratch block must compile and its native MCE parameters resolve), the runs are minutes each. It is the next MATLAB row after DB2.4; it does not block DB2.5's ruling.

## Design facts from the probe (read 2026-10-09 00:30, `mce_native_xcheck_probe.m:139-480`)

- **Leg A is pure backward substitution on the PF-of-record paths** (no-shock and eps_i, `pf_exhibit_setup(200)` + `pf_solve_auspac`): per
  host it reads the TARGET, the `dd` component and the `ll` component off the solved paths and compares ARM0 = the hand m=1 recursion
  (`bwdHand(y, ec, beta)`) with ARM1 = the full two-root PAC expectation (`bwdDD` on the dd component with the GN term + `bwdLL` on the ll
  component, alpha1/alpha2 from ec and ar); WEDGE = ARM1 − ARM0, decomposed S1 (GN), S2 (AR share), S4 (two roots vs one). The native
  compile (E1/E2) only supplies and checks alpha1/alpha2 against `pac.mce.parameters`.
- **Host table for the generalisation** (the `pac_model(...)` anchor per block, the target and its components):
  consumption `pac_consumption` / `AU_HH_OCOR_TARGET` (1 dd + 4 **dl** since DB1.4); business_inv `pac_binv` / `AU_IB_NM_TARGET` (dd + dl);
  dwelling `pac_ih` / `AU_IH_TARGET` (dd + ll ×n: UNCHANGED by DB1.4, the M7A host); employment `pac_n` / `AU_N_TARGET` (dd + dl);
  mining `pac_mining` / `AU_IB_M_TARGET` (the whole target `dl`); prices `pac_pq` / `AU_PQ_TARGET` (dd + dl). EC/AR names per block as in
  the DB2.2 anchor tests.
- **The new requirement:** four hosts' stationary components are `kind dl` since DB1.4 (§1.-754) and mining's target is `dl`: the probe's
  `bwdLL` arm (a level forecast, BDT A.84) does not apply to them; a `bwdDL` arm (the forecast of the component's CHANGES, A.74, with the
  same alpha1/alpha2 roots) must be written and certified against a closed form on a pulse (the C-P gate's pattern) before any host is
  measured. Dwellings (`ll`) can be re-measured first at the shipped lag 0.567 as the continuity check against M7A (1.313e-02 at 0.557).
- **Effort, revised:** the `bwdDL` arm + its closed-form gate is the design work (an hour with the algebra written out); the host table and
  the per-block E1 anchors are mechanical; six runs of a few minutes each on the PF-of-record paths (one `pf_exhibit_setup`, shared).
  A prereg with the dl algebra and the dwelling continuity control comes first. Not started at 00:35; the first MATLAB row of the next session.

