<!-- record blob 8234b53d3a93 (live) | clone joint blob bdc2cedde2c7 | written 2026-10-08 13:50 from clone_chain_db56.log (third clone), t0_db5_6*.txt, lobes_clone_db56.txt, clone_mini_db56.log -->
# DB5.6 — clone evidence (three clones, 12:56–13:48) and the Tier-0 STOP

| item | clause | read (third clone, normalised) | verdict |
|---|---|---|---|
| pilot | P1 | PILOT GATE ALL PASS; joint blob bdc2cedde2c7; `AU_N_TARGET = AU_N_O + AU_N_HAT − au_nlive·au_ces_sigma·AU_RW_L`, the hat without the rw leg; `au_n_rw` absent | PASS |
| STOP-B control | 1 | `AUSPAC_NLEG=ygap_rw` on the clone rebuilds the record blob 8234b53d3a93 exactly; the T form rebuilds bdc2cedde2c7 reproducibly; MCE joint carries `X_AU_RWREF0` and the referenced target term | PASS |
| normalisation controls | §0b | baseline prints `D_n raw −0.0403 → −0.0042` (the record's own D_n) and `AU_N_TARGET state shifted +0.0361`; the launch target at h−1 equals the record's (2.2552) | PASS |
| C-Q1 (REPORTED) | — | GDP growth Q1 0.0000 (recal −0.00005) pp; consumption Q20 +0.018 %, Q200 −0.000 %; GDP Q20 −0.005 %, Q200 0.000 % — inside even the old bars. First twelve quarters: unemployment +0.07 … +0.42 pp (h4) … −0.32 pp (h10) against the record; market employment −0.75 % at h5, +0.47 % at h10: the real-wage term acts at once on the launch real-wage path (+1.1 % by h4). Launch u-swing: +0.36 pp by h3 (record +0.37 by h9) | reported |
| mini | P6 | 287 PASS / 1 FAIL (the standing HY eps_pibar_perm AU_KB_NM, +0.0504 vs tol 0.05) / 0 ABSENT; MCE and HY built and solved on the T base | PASS |
| **purpose test (R198a)** | **6** | **eps_s opposed-lobe ratio 0.511 (first positive +0.448 @h3, opposed −0.229 @h8) against the bar ≤ 0.50; control 0.729.** First clone (un-normalised baseline) 0.489, second 0.507, third 0.511: the normalisation moved the no-shock path the nonlinear IRF is taken around | **STOP (by 0.011)** |
| named arms (R0 peaks, record → clone) | reported | eps_pQ_nm unemployment −0.18 @h5 / +0.15 @h10 → −0.43 @h3 / +0.45 @h8 (two-lobed, 2.5× the record's amplitude; the price shock lowers the real wage and the target rises at once — row 12.7's mechanism, §1.-450); eps_pQ_nm market employment +0.32 → +0.75 / −0.74; eps_pQ_nm GDP −0.055 → −0.122, dwellings −0.68 → −0.78 (class signs kept in R0); eps_i unemployment +0.071 → +0.104 (toward the class band 0.11..0.22); eps_s first lobe +0.353 → +0.448 (class point +0.353); eps_g unemployment −0.39 → −0.40 | reported |

**Verdict: the row STOPS at Tier 0 in the clone on its pre-registered purpose test (0.511 > 0.50). Nothing on the live tree was touched
(`git status` clean on the six builders and the joint).** The build is correct and its two construction fixes are verified by exact controls;
the class form itself is not adopted because the bar the principal set is missed by 0.011. The three clones' dumps are kept
(`evidence/probe/db56clone1_*`, `db56clone2_*`, `db56clone_*`).
