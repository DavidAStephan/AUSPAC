<!-- model-sha1: 1f2de835049319e683d21eade28b7355e56961e7 | repo-head: 43ad259 | flags:  | written: 2026-10-27 -->
# PREREG RV1 — Tier 0 for RV1.3 (forward UIP terminal) and RV1.4 (reference path), written before any run

DIAGNOSTIC on the record 1f2de835 (no model file changed). Tool `tools/rv1_tier0.m`, MCE (pf_exhibit_setup + pf_solve_auspac, the class
table's own route), T = 200.

**RV1.3.** `pf_solve_auspac.m:216` pins `AU_PV_I_UIP(T+1) = 0`; since RI.B its law `PV = (1−b)·D + b·PV(+1)`, D = `AU_I_GAP − (AU_I_US − AU_IBAR_US)`,
has the fixed point D(T) for a settled differential. The error the pin puts on PV(t) is b^(T+1−t)·D(T) (algebra, not a prediction of any
response). In published IRFs (shocked − no-shock) the relevant quantity is ΔD(T) = D_shocked(T) − D_noshock(T). Measured: D(T) on the
no-shock path; ΔD(T) on three arms (res_AU_I_GAP +0.25 one quarter; res_AU_S_GAP −10 one quarter; res_AU_PIBAR +0.25 permanent); the implied
PV error at Q40 and Q160 and its FX effect `au_s_uip·100·error`.
**Bar (stated before the run):** if |ΔD(T)| · b^41 · au_s_uip · 100 < 1e-4 % of FX at Q160 on every arm, and |D(T)| on the no-shock path
gives a PV error < 1e-4 pp at Q160, RV1.3 is CLOSED BY MEASUREMENT (comment only). Otherwise the fixed-point terminal is built.

**RV1.4.** `pf_uref_auspac.m` solves the reference with both drive switches (`au_pvu_live`, `au_nlive`) temporarily zeroed on that path only. Measured: max |uref(:,2) − AU_Y_GAP_noshock| and
max |uref(:,3) − AU_RW_L_noshock| over Q1–40, Q41–160 and Q161–200, where the no-shock path is the drive-ON MCE solve.
**Bar:** both < 1e-4 over Q1–160 → the reference's slack-off construction does not bite in the published window: close by measurement
and document at the line; otherwise RVQ4 is put with the numbers.
C0 (control): the no-shock solve converges with relres < 1e-10 (the class table's own P-line reported 2.787e-14).
