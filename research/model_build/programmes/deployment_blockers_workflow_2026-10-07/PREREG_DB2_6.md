<!-- model-sha1: 8234b53d3a9392df8ef3697b71ffbb3510f90bbf | repo-head: 22f3d012 | written 2026-10-09 01:40 BEFORE the probe was run | workflow §4 DB2.6; SCOPE_DB2_6.md -->
# Pre-registration: DB2.6 — the m=1 wedge at the shipped lags, all six MCE hosts (diagnosis; no model change, no battery)

## §0 The object
The MCE and HY joints replace each PAC host's belief expectation by AUSPAC's hand-rolled m=1 recursion on the LIVE target
(`build_joint_mce.m`: `PE_MCE_X = (1−ec)·0.98·PE_MCE_X(+1) + ec·ΔTARGET`). Dynare's native MCE form (`write_pac_mce_expectations.m`,
read 2026-10-09 01:05) is of order m = the host's number of PAC lags + 1, per COMPONENT of the mint's composite target:
- every component: `Z_t = −Σᵢ αᵢ βⁱ Z_{t+i} + A(1)·[…]`, α = `a2alpha([ec; a₁..a_{m−1}])` (natural order, element i multiplies βⁱ: the M7A
  adjudication's C2 re-pose, `ADJUDICATION_4B_M7_M7A.md` §(3)), A(1) = 1 + Σα = ec;
- `kind ll`: `[…] = A(β)·y_t` (a LEVEL forecast; A(β) = 1 + Σ αᵢ βⁱ), no growth-neutrality term;
- `kind dd` and `kind dl` share the DIFFERENCED branch (the source special-cases only `ll`): `[…] = Δy_t − Σ_{k=1}^{m−1}(Σ_{j=k}^{m−1} α_{j+1} β^{j+1}) Δy_{t+k}`,
  plus the growth-neutrality correction `cc·Δgrowthvar_{t−1}` when the component declares `growth` (dd does; dl does not). **So the
  `bwdDL` arm SCOPE_DB2_6.md asked for is the dd arm with cc = 0** — no new algebra, read off the generator.
The host's expectation is Σⱼ cⱼ Zⱼ with the coefficients the R0 joint carries on `pe_*` (consumption `au_c_tw_i/pi/yh/tau`, the hat
weights `au_*_hat_w`, `au_pq_hat_tw`; the dd component 1).

**A new fact found while scoping (2026-10-09 01:30):** the LIVE targets no longer equal the mint's composites. `AU_IH_TARGET =
AU_IH_O + au_ih_uc·AU_UC_H_GAP(−1) + …` carries no `AU_IH_HAT` (M7A on 2026-09-06 asserted TARGET = O + HAT and found S3 = 0);
consumption's live target carries `AU_PV_YH`, the wealth and transfer gaps and `*_live` weights while the mint decomposes along
`AU_HH_OCOR_L, AU_I_GAP, AU_PI_GAP, AU_YH_RATIO, AU_TAU_PAYG_GAP`. The hand recursion forecasts the live target; the native form would
forecast only the mint's components. That difference is a source of its own (S3 below) and is measured, not assumed away.

## §1 Instrument: `auspac/probes/mce_wedge_probe.m` (new, generic; M7A's `mce_native_xcheck_probe.m` is left as the dwelling certificate)
Paths: `pf_exhibit_setup(200)` (cached), the no-shock 2T path re-solved (control: reproduces the setup path to 1e-6) and the eps_i path
(100 bp; `b.shock = true`), exactly M7A's leg A. Per host, everything read from the compiled MCE joint (`M_.params` by name) and its
text (anchors asserted: the `PE_MCE_*` line's form and 0.98; the host line's ec and lag terms; the R0 joint's `pe_*` coefficients).

| host | ec | lags a₁.. (m) | live target | mint components (kind, coefficient) | GN param |
|---|---|---|---|---|---|
| consumption | au_ecm_pac_consumption | au_hh_cor_pac_L1 (2) | AU_HH_TARGET | AU_HH_OCOR_L (dd, 1); AU_I_GAP (dl, au_c_tw_i); AU_PI_GAP (dl, au_c_tw_pi); AU_YH_RATIO (dl, au_c_tw_yh); AU_TAU_PAYG_GAP (dl, au_c_tw_tau) | pac_consumption_component1_… |
| mining | au_ecm_pac_mining | au_ib_m_pac_L1 (2) | AU_IB_M_O | the target itself (dl with growth: differenced + GN) | pac_mining_pac_… |
| business_inv | au_ecm_pac_binv | au_ib_nm_pac_L1, au_ib_nm_pac_L2 (3) | AU_IB_NM_TARGET | AU_IB_NM_O (dd, 1); AU_IB_NM_HAT (dl, au_binv_hat_w) | pac_binv_component1_… |
| dwelling | au_ecm_pac_ih | au_ih_pac_L1 (2) | AU_IH_TARGET | AU_IH_O (dd, 1); AU_IH_HAT (ll, au_ih_hat_w) | pac_ih_component1_… |
| employment | au_ecm_pac_n | au_n_pac_L1, L2, L3 (4) | AU_N_TARGET | AU_N_O (dd, 1); AU_N_HAT (dl, au_n_hat_w) | pac_n_component1_… |
| prices | au_ecm_pac_pq | au_pq_pac_L1 (2) | AU_PQ_TARGET | AU_PQ_O (dd, 1); AU_PQ_HAT (dl, au_pq_hat_tw) | pac_pq_component1_… |

Arms (backward substitution from a settled terminal, NPAD 200, M7A's index conventions): ARM0 = hand(target); ARM1 = Σ cⱼ·native(compⱼ)
at the host's α, with GN; ARM2 = ARM1 at cc = 0; ARM3 = ARM2 at α → [ec−1] (m = 1); ARM4c = hand(Σ cⱼ compⱼ); ARM4 = the m = 1 differenced
arm on the live target (the same object as ARM0 by a different code path). **Sources:** S1 = ARM1−ARM2 (growth neutrality), S2 = ARM2−ARM3
(the AR roots), S4 = ARM3−ARM4c (component KIND: ll levels vs differenced), S3 = ARM4c−ARM4 (the live target minus the mint's composite);
WEDGE = ARM1−ARM0 = S1+S2+S3+S4 + (ARM4−ARM0). Printed per host and path: max|WEDGE|, max|ARM1| (the scale), the ratio, each source's
share, max|target − Σc·comp|, and for dwellings WEDGE−S3 (the M7A-comparable number).

**Gates (a failure marks the host UNADJUDICABLE; nothing is reverted):**
- **C-P** (M7A's): on a unit pulse in Δy at t* = 40, bwdHand and the m = 1 differenced arm equal the closed form ec·c^(t*−t), c = (1−ec)β,
  to FLOOR 16·eps/(1−c), with the peak at t*.
- **C-M (new):** for each host's actual α (m up to 4) the loop recursions (differenced and level arms) equal a direct banded linear
  solve of the same equations on the pulse to 1e-12 — certifies the lead indexing at m > 1, which M7A's m = 2 pulse could not.
- **C-IDX:** max|ARM4 − ARM0| ≤ FLOOR_A(16) per host (M7A's prediction 1, now a per-host control).
- the composite identity for mining (its target IS the component): max|target − comp| = 0.

## §2 Predictions (stated before the run; none is a wall)
- P1 C-IDX at the floor on all six hosts.
- P2 S4 ≡ 0 (≤ FLOOR_A) for the five hosts whose components are all dd/dl (at m = 1 the differenced arm is linear in its input, so
  Σc·arm(comp) = arm(Σc·comp)); S4 ≠ 0 for dwellings only (the ll component).
- P3 dwellings' WEDGE−S3 within ±25 % of the 2026-10-07 report's WEDGE (1.061e-02 no-shock / 1.152e-02 eps_i at the same lag 0.5665;
  the paths have moved since, DB1.4), the continuity check with M7A.
- P4 the AR share S2 orders with the first lag: employment (0.798) > dwellings (0.567) > business_inv (0.33) > prices (0.30) > mining
  (0.074) > consumption (0.01), where S2 ≈ 0.
- P5 S3 is non-zero for dwellings and consumption (their live targets carry legs the mint does not) and zero for mining; sign and size not
  predicted.
- Magnitudes of WEDGE/scale per host: not predicted (predict nothing from one equation); they are the deliverable.

## §3 Deliverable
`auspac/probes/mce_wedge_report.txt` (token `MCE WEDGE PROBE (DB2.6): MEASURED | UNADJUDICABLE`), copied to `evidence/db2/mce_wedge_record.txt`;
the regime table's footnote (`make_auspac_regime_table.py`) gains one sentence on the forward regimes' m=1 recursion with the largest
WEDGE/scale ratio and its host; disclosure 9 gains the same sentence (folded, the count stays 36; the seven landing examples re-run);
KNOWN_LIMITATIONS regenerated; register entry; ledger DB2.6 RULED (diagnosis).

## §4 What this cannot say
It measures the wedge on two PF-of-record paths by backward substitution, not by re-solving the joint under the native form (M7A's leg B
was refused: the native machinery does not compile on the composite joint). A large wedge is a regime-comparability caveat on the MCE/HY
columns, not a defect of the R0 model, and the CLAUDE.md closed item (the hand-rolled m=1 recursion) is not reopened by this row.

## §5 Adjudication (written 2026-10-09 01:55 after the probe's third run, 01:40 stamp; `evidence/db2/mce_wedge_record.txt`; model 8234b53d3a93)
Gates: C-P, C-M (m = 2, 3, 4: loop vs linear solve ≤ 3.3e-16), C-IDX (ARM4 − ARM0 = 0.00e+00 on every host and path), the path controls
(no-shock re-solve 2.3e-10, eps_i relres 1.7e-14): ALL PASS → MEASURED on six hosts.
- **P1 MET** (0.00e+00 everywhere). **P2 MET**: S4 = 0.000 on the five dd/dl hosts, 0.036 on dwellings. **P5 MET**: S3 non-zero for
  consumption (0.63 of max|WEDGE|), business investment (0.67) and dwellings (1.05), zero for mining, employment and prices (their live
  targets equal the mint's composites to 1e-15).
- **P3 MISSED**: dwellings' WEDGE−S3 reads 4.6e-03 / 5.2e-03 against the 2026-10-07 report's 1.06e-02 / 1.15e-02 (−55 %), and its full
  max|WEDGE| 8.7e-02 sits at Q1 where the native arm reads −0.089 against the hand arm's −0.002: a LAUNCH-COLUMN effect — the native
  arm's Δcomponent at Q1 is read against the components' pre-sample column while the hand arm reads the live target's, and the
  composite's launch step differs from the target's (business investment's composite sits 7.2 % below its live target at Q1 and closes by
  Q8; dwellings' moves 1.7 % against it between Q2 and Q4). M7A's number was taken on the pre-DB1.4 paths with TARGET = O + HAT still
  holding; the comparison is not like for like and the row does not treat the miss as a defect of either instrument.
- **P4 MISSED as stated** (shares of maxima, denominators inflated by S3 and the launch quarter): S2 shares employment 0.93 > prices 0.10 >
  mining 0.07 ≈ business investment 0.06 > dwellings 0.04 > consumption 0.01; the ordering holds except dwellings.
- **The deliverable (the IRF wedge, eps_i minus no-shock, where drift and launch cancel):** max|native − hand| over Q1–160 and the ratio to
  the native term — dwellings 2.3e-03 (1.06), business investment 1.0e-03 (0.86; interior 2.10), employment 4.4e-04 (1.72), consumption
  1.2e-04 (0.17), prices 8e-06 (0.32), mining 0 (eps_i does not reach its target). Read: on the monetary IRF the m=1 shortcut's expectation
  response is of the same ORDER as the native one on four hosts and differs in SHAPE (the native response of dwellings is −0.0023 deeper at
  Q8); it is a fifth of the native term for consumption and a third for prices.
- **A second finding, not pre-registered:** the no-shock expectation terms differ in LEVEL (Q100: consumption 0.0051 hand vs 0.0069 native,
  mining 0.0049 vs 0.0085, employment 0.0037 vs 0.0006, dwellings 0.0054 vs 0.0010): the hand form omits the growth-neutrality correction
  (build_joint_mce drops the `*_growth_neutrality_correction` term with the expectation terms) and weights trend growth by ec/(1−(1−ec)β)
  rather than A(1)·A(β)/(1+Σαᵢβⁱ). The forward regimes' no-shock drifts are therefore their own, which is why R9-P publishes deviations only.
Deliverables per §3 done: the regime table's footnote reads the report (`make_auspac_regime_table.py wedge_note()`), disclosure 9 extended,
KNOWN_LIMITATIONS regenerated, the seven landing examples re-run.
