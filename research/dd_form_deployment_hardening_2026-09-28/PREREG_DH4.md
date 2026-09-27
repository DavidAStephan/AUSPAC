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
