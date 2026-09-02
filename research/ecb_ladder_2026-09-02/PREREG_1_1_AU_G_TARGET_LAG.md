# PREREG — **LADDER ROW 1.1 (T3): `AU_G` READS ITS TARGET ONE QUARTER BACK, NOT TWO.** One token removed.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4489075d (dirty) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-02 -->
<!-- twin BEFORE (battery L01B): endo 358 (aux 68) | exo 121 | param 713 | mod_sha1 9e5ba48a39e6 | coverage 146/377 | legs 145 -->

## §0 THE DEFECT (SYNTHESIS §3 T3, verified against the source)
Production: `dln_g = … + b0_g*(ln_QN_gc_target(-1) − ln_G(-1)) + …` (au_pac.mod:3098) — the target is
read ONE quarter back. Twin: the host reads `AU_G_O(-1)` (consumption_joint.mod, `AU_G`) and
`AU_G_O = const + au_g_share*AU_QN_GC_TARGET(-1)` (fiscal.mod:318) — so the host sees the target
TWO quarters back. `AU_IG` in the same file reads `AU_QN_G_TARGET(-1)` directly and is right.

## §1 THE CHANGE
`fiscal.mod:318`: `AU_QN_GC_TARGET(-1)` → `AU_QN_GC_TARGET`. Nothing else. `AU_G_O`'s data series is
the OLS FITTED series of that equation (dyn_ols fitted_names_dict, fiscal.m:661), so it follows the
law by construction; `au_fisc_tar_const` re-fits on the contemporaneous target; `au_ecm_pac_g`,
`au_g_pac_L1`, `au_g_g` stay PORTED (fiscal.m asserts them to 1e-12).

## §2 PREDICTIONS
| # | prediction | kill |
|---|---|---|
| L11-P1 | dimension triple **identical** (358/68/121/713); `mod_sha1` CHANGES (one token); PILOT ALL PASS; BGP walls 0.013/0.022/0.020 | any wall ⇒ REVERT |
| L11-P2 | legs that MOVE: `govt_consumption_pct` on every shock (the target's timing is in every path) and, through `AU_G` in absorption, `imports_pct`/`gdp_pct` **slightly**; on `eps_g` the effect is largest. ⚠ The SYNTHESIS predicted "`eps_g` legs only"; that is too narrow — `AU_QN_GC_TARGET` moves on every shock that moves potential, so small movement on the permanent shocks is EXPECTED, not a failure | a leg moving on a shock that does NOT move `AU_QN_GC_TARGET` or `AU_G` ⇒ investigate |
| L11-P3 | `eps_g/govt_consumption_pct` 4.3211 @Q6 (cert 5.0000 @Q6) moves TOWARD cert (a one-quarter-earlier target read makes the error-correction bite sooner; the peak quarter should stay at Q6) | moving AWAY ⇒ investigate; sign cannot flip on a +5 % leg |
| L11-P4 | **no leg flips sign away from cert**; Check Z DEFECT count 40 does not rise; INSIDE 12 does not fall; TOTALGAP 113 does not rise | any ⇒ REVERT |
| L11-P5 | Check H PASS (no accumulator touched); Check S PASS; every PF token unchanged | H/S failing ⇒ STOP |

## §3 CONTROLS
- L11-C1 the COMPILED joint equation for `AU_G_O` reads `AU_QN_GC_TARGET` with no lag (grep after the pilot; can be seen to fail: the token is either there or not).
- L11-C2 `fiscal_block_report.txt` still records `au_ecm_pac_g = 0.05`, `au_g_pac_L1 = 0.85`, `au_g_g = 0.75` PORTED (fiscal.m's own assert).
- L11-C3 `diff_legs.py` against `equivalence_legs_BEFORE_1_1.csv`: the moved set is a subset of the legs P2 names; printed, whatever it is.

## §4 KILL CLAUSES — PREREG_CPI_AGGREGATE §4 verbatim (1–5).
Battery `L11A`.
