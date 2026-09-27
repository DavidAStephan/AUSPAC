<!-- model-sha1: 24eb6e0ba45dc3da2206a00c83f3dfb3bfcda803 (record; DH3 applied on the tree) | written 2026-09-28 BEFORE the DH4 Tier 0 ran | R134 -->
# Pre-registration: DH4 — the fiscal price channel (eps_g → CPI y/y sign)

Clauses: dd_twin/aux/STANDING_CLAUSES.md @ e06c8ded3527
R8 block status: EMPTY (§1.-323/-324).

## §0 The object
eps_g CPI y/y: early lobe with the class sign (+0.046 @Q6 R0 on the record), argmax a late negative lobe (−0.062 @Q19; −0.054 at θ_h 0.091
in DH3's Tier 0) against a class band +0.147..+0.445 (AGREE+). F2 (§1.-594): the late lobe is the policy-rate path; the price host's EC
(t 0.45) and ULC (t −1.03) legs are unidentified; the gap leg `au_pq_ygap_sr` = −0.0013 is production's b2_pQ, "wrong-signed and
insignificant", numerically negligible.

## DH4.2 (R134) — measured on the post-DH3 pilot, no model change
`dd_twin/blocks/policy_block_report.txt` (07:55): native u-weight −0.01193 (s.e. 0.01176, t −1.01): NOT identified. Production's
−0.027306 stays. RULED (measurement).

## DH4.3 — the price demand leg, a sourced class value, decided by a rule fixed HERE, before the Tier 0
**Candidate:** `au_pq_ygap_sr` = **0.09**, FR-BDF wp736 Table 4.4.3 (p.42): β2 on the output gap ŷ_t in VA price inflation, 0.09
(s.e. 0.03), same units as the twin's leg (both sides log-fraction per quarter, so no bridge). The twin's own value is production's
insignificant estimate, so §0.6 (calibrate only where unidentified, disclose) permits it; F2's caution (the flat AU Phillips) is the
reason the rule below demands a clean result rather than a partial one.

**Decision rule (all three, measured on R0 by `tools/dh4_tier0.m` on the DH3 tree):**
1. eps_g CPI y/y argmax (Q1–40) is POSITIVE (D3 regained in R0);
2. no other CPI y/y class sign is lost in R0: eps_i negative, eps_s negative, eps_tot_perm positive, eps_tp negative-or-unchanged sign
   vs record (it is already a standing disagreement), eps_eff_bar unchanged sign vs record;
3. the eps_i CPI y/y trough does not move away from the RBA comparator (−0.10..−0.25), i.e. its magnitude does not fall.
**All three → build DH4.3 as a row** (apply script, the DH row chain, landing provisional, scored at DH7).
**Otherwise → DH4.4: scope out.** The fiscal CPI sign is disclosed on every scenario report; no value moves.

## Kill clauses at DH7
As PREREG_DH3.

---

## AMENDMENT 1 (2026-09-28, after the DH4 Tier 0 and BEFORE any build)

**(1) Instrument defect in the rule's code, disclosed.** The committed rule 2 (above, b3014fcc) reads "eps_tp negative-or-unchanged sign vs
record". The first run's code tested only "unchanged" and printed DO NOT BUILD because eps_tp's CPI y/y went NEGATIVE (−0.0948), i.e.
REGAINED its class sign (class AGREE−; the record's +0.0371 is a standing D3 disagreement). The code is corrected to the committed text;
the first run is kept as `evidence/dh4/tier0_run1_instrument_defect.txt`. The rule itself is unchanged.

**(2) Unit bridge, corrected before the build.** §DH4.3 above says FR-BDF's 0.09 enters "same units, so no bridge". That is wrong for the
CONCEPT: FR-BDF's ŷ is the aggregate output gap, while the twin's leg reads `AU_YHAT_NM_DEM = au_w_qn_nm·(own market gap)`
(`consumption_joint.mod:3206`), a share-weighted contribution; production's own mapping of b2_pQ divides by w_qn_nm for the same reason
(`prices.m:61`). The build value is therefore **au_pq_ygap_sr = 0.09/w_qn_nm = 0.1544** (no /100: FR-BDF's equation is log-fraction on
both sides, where production's was percent-class). The committed rule was re-applied at 0.1544 BEFORE the build
(`evidence/dh4/tier0.txt`): (1) eps_g CPI y/y argmax +0.2232 @Q5 ✓; (2) eps_i −0.1668, eps_s −0.9320, eps_tot_perm +0.2735, eps_tp −0.1403
(regained), eps_eff_bar sign unchanged ✓; (3) eps_i trough 0.0578 → 0.1668 ✓. **DECISION: BUILD.**

**Predictions for the build (R0; NOT STOPs):** eps_g CPI y/y argmax +0.223 ± 0.01 @Q5; eps_i CPI y/y −0.167 ± 0.01; eps_s −0.932 ± 0.01;
eps_tp −0.140 ± 0.01; eps_g rate peak +0.377 ± 0.01; eps_i GDP −0.525 ± 0.01. **Comparator warnings expected (bands are warnings):** eps_i
CPI 0.01 past the class band's far edge (−0.157) though inside the RBA band; eps_s CPI 0.13 past its far edge (−0.8); eps_g rate outside
+0.22..+0.28.

**Build:** `apply_DH4.py` edits `dd_twin/blocks/prices.m:61` (`pprod('b2_pQ')/pprod('w_qn_nm')/100` → `0.09/pprod('w_qn_nm')`) and the
report line that prints its derivation. **Gates:** the DH row chain (PREREG_DH3's P1–P7), C-PV with `--allow au_pq_ygap_sr` (the prices
`parameter-values.inc` line for this one name may move; every other line and every h_pac literal must not).
