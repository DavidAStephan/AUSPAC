<!-- model-sha1: ebd983ad09be (the record, L159A) | written 2026-09-27, BEFORE the re-land | register §1.-650 onward -->
# Pre-registration: the NL4-E1 re-land after the HY harness fix (§1.-650)

## Why a re-land
- The first build (§1.-648) passed its pilot, C-E1, C-PV, C-LIVE and Check H.
- It died only on the harness's HY false negative, which is now fixed (principal-applied, `13167c81`).
- The spec and Amendment 1 are unchanged; see `specs/SPEC_NL4-E1.md` for every prediction.

## Chain
1. `apply_NL4E1.py`, then the pilot; the blob must be **1e12cb495806** (the first build's).
2. C-E1: the history max is 1.2550e-02.
3. C-PV: byte-identical.
4. C-LIVE on the joint (read by hand).
5. Check H.
6. **C-HY:** `LR_REGIMES=MCE,HY LR_ARMS=eps_c` lr_probe must print `HY NO-SHOCK REFERENCE ... : true`. The positive control is the record (true at L159A). The negative control is the E1 model under the OLD harness (false, §1.-648).
7. The 16-arm mini: 0 new kill-class rows under R75/R96/R99, and every arm solves in every regime.
8. Gates-only W3E-R, with the **HH_COR direct-channel bound |Δρ| ≤ 5.9e-4 (R0-indicative ε 1.49 %)**. A HH_COR FAIL is a kill.
9. The NL4 phase battery, after the phase's other rows.

## Kill clauses
SPEC_NL4-E1 §4 as amended.
