<!-- model-sha1: ebd983ad09be (the record, L159A) | written 2026-09-27, BEFORE the build | register §1.-646 onward -->
# Pre-registration: NL6-C1c (NFA diluted at actual nominal GDP) on L159A

- **Spec:** `specs/SPEC_NL6-C.md` §1 C1c, with Amendment 2 (R111 statistic, the Baumol ε, W3E-R bands) and Amendment 3.
- **Verifier reads:** read (a) STOP → amended; the built diff PASS.
- **Every prediction and band is Amendment 2's (A2.1–A2.3, as amended by A3).** This file adds only what the build verifier found, and the chain.

## Tier 0 (run on L159A, `nl6_t0.txt`)
- Ŝ = +0.0191 (predicted [−0.05, +0.08]).
- FC is VALID (max 0.064, predicted ≤ 0.12).
- PC-A and PC-M behave as required.
- The restated STOP line **does not fire**, so C1c is built.

## Added before the run (build verifier, not a re-read of any result)
- **C-NL6-5, as constructed, differentiates the AU_NFA_GDP equation's residual alone** with respect to NFA(−1). The diluted interest leg sits in the AU_INC_OUT_GAP equation.
  - **Predicted reading:** ρ0 − χ(i+tp)/100·ē ≈ **0.97508**, a MISS of about 6.7e-3 against its own 1e-4 tolerance. This is a structural blindness of the control, not evidence about the law.
  - The trend root is certified analytically instead: the total NFA(−1) coefficient is carry·(D − ē) + ρ0, which equals ρ0 = 0.9817455 on trend (build verifier point 1).
  - C-NL6-5 is report-only (try/catch) and is **not** a kill.

## Chain (stops on any failed step)
1. Snapshot NL6C1cpre (taken on L159A).
2. Run `apply_NL6C1c.py`, then the pilot, judged by its log.
3. Run `nl6_c1c_controls.m`.
4. Mini: 15 walled arms + eps_tot_perm; 0 new unpinned.
5. `probes/run_pf_gates_only.m` for **C-W3c** (Δρ1, Δρ2, ΔE(M), ΔE(L1) per host against L159A's gate report).
6. Phase battery **L160A**.

## Kill clauses (Amendment 2 A2.6, unchanged)
- STOP: a pilot ABORT, a C-NL6-1/2/3/4/6/7/8 failure, or Ŝ_post > 0.5.
- REVERT: a mini with a new unpinned row.
- REVERT at L160A: a new D0 outside R96/R99, a lost D3 sign, a D2′ implausible cell, **any D5 wall (a W3E-R FAIL on any host, HH_COR included, or VOID)**, or LR1/LR2 not exact.
- **HH_COR's PASS is not predicted** (band [0.9890, 0.9950] straddles ρ̄ 0.99288; L159A reads 0.99198).
- The no-shock NFA/G/S_GAP readings are disclosures (A2.2 as amended by A3).
