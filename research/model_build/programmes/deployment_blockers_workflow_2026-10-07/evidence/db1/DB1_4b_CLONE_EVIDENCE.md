<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b (record) | clone joint blob 8234b53d3a9392df8ef3697b71ffbb3510f90bbf | written 2026-10-08 07:10 from clone_chain_b.log, t0_db1_4b*.txt, S_table_clone_b.md, clone_mini_b.log -->
# DB1.4 (re-scoped, R195) — clone evidence before read (a)

Chain `tools/db1_4b_clone.sh`, 06:54–07:06 (apply → pilot → T0 → recalibration → T0 re-read → four control dumps + S table → mini).

| item | prereg clause | read | verdict |
|---|---|---|---|
| pilot | STOP P1 | `PILOT GATE: ALL PASS`; no `PILOT: ABORTED` in clone_pilot_b.log; WALL 5 composite transmission true | PASS |
| hold | STOP HOLD | employment report: `au_n_pac_L1 = +0.7979630648 <- HELD (conditional NLS here +0.7334, t 3.15)`, `au_n_dy = +0.2313605527 <- HELD (conditional NLS here +0.1920, t 1.84)`; ESTIMATED lines of the consumption, business_inv and prices reports byte-identical to the record; the PRINTED COMPARATORS moved (read (a) note 1, not adopted values): business_inv native NLS `au_ecm_pac_binv` +0.0242 → +0.0511, `au_ib_nm_pac_L1` −0.1964 → −0.1920, `au_binv_ygap` −0.0214 → −0.0107 (ported live values unchanged); prices conditional NLS +0.9070 → +0.9351 (live 0.3037 unchanged); employment conditional NLS +0.7334 (t 3.15) / +0.1920 (t 1.84) against the held 0.7980 / 0.2314 | PASS |
| C-Q1 (REPORTED) | §REPORTED | before recalibration: no-shock Δlog GDP Q1 −0.04681 %, consumption Q20 −0.2360 % / Q200 −0.1910 %, GDP Q20 −0.3963 % / Q200 −0.1969 %; after recalibration (REBASE_YUP −0.029307, NADD −0.002987): −0.04483 %, −0.2184 / −0.1734 %, GDP −0.3796 / −0.1783 % | reported; same order as the first attempt (−0.047 / −0.139), consumption's launch move larger (−0.24 vs −0.14) because the held employment coefficients no longer absorb part of it |
| S, named cells (clause 4, S8 on the clone after recalibration vs the record, DB1_RESULT.md) | ≤ 0 | consumption/I_GAP/eps_i +0.660 → **−0.320**; employment/N_HAT/eps_g +0.808 → **−0.221**; prices/PQ_HAT/eps_pQ_nm +0.593 → **−0.438** (read (a) note 4: its Σ₁..₈ EC denominator is small, +0.054, and S20 reads +6.16; the prereg names S8, so the test is met, and the S20 sign is disclosed) | PASS (the remedy acts) |
| S, business investment (REPORTED under (2c)) | — | binv/RKB_GAP/eps_i +3.045 → +2.402 (S20 +2.543): the hat's `dl` form does not reach the live target's RKB gap | reported, disclosed |
| C2 | clause 4 | every row VALID | PASS |
| mini (clone, `DB1_4b`) | STOP P6 | 287 PASS / 1 FAIL / 0 ABSENT; the one FAIL is HY eps_pibar_perm AU_KB_NM Q(T) +0.0534 (tol 0.05), the record's standing FAIL (lr_neutrality_report: +0.144 FAIL MOVING HDEP, plus AU_K +0.071 FAIL, both HY) — no NEW kill-class row, AU_K regained; all arms SOLVED | PASS |
| other S cells moved | reported | consumption/PV_YH/eps_pQ_nm S8 +289.6 (first attempt +62.4): Σ₁..₈ EC = +0.0000 and pe = +0.0086 on the dd-kind income component (a ratio with a zero denominator; S20 −2.44, as before) [stated, decomposition_4bclone_consumption_eps_pQ_nm.txt]; employment/N_HAT/eps_g "share of log y" −60.5: log y at Q8 = −0.0163 on the employment target under eps_g (EC +1.268, pe −0.280; the share divides by a near-zero level) [stated, decomposition_4bclone_employment_eps_g.txt]. Neither is a transmission change; S8 on both hosts' named cells is read from the sums, not the share | reported |

Diff of the clone against the record: `db1_4b_clone.diff` (employment.m HOLD_N block + 7 kind switches; nothing else).

**Read (a): PASS** (ladder-verifier, 2026-10-08 07:2x) with four notes, all carried: comparator moves disclosed above; the T0 script prints the path to Q200 and takes a label (`db1_4_t0.m`); the prices S20 sign disclosed. The live chain `tools/db1_4b_live.sh` follows.
