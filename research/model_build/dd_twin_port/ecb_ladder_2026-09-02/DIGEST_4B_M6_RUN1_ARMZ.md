<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-06 -->
# DIGEST — 4b-M6 RUN 1 + ARM Z (numbers only)

## (1) RUN 1 — wagepv_probe_run1.log / wagepv_probe_report_run1_aborted.txt
- C-BI: flag-OFF hash 5ca057b445a41b1825cda95c959b5844ae069d52 (matches disk entry copy); flag-ON hash 8a7660e572a8ab170158c2b9823691eca5398af3 (differs); second flag-OFF build hash 5ca057b445a41b1825cda95c959b5844ae069d52 (== first); infoOff.wagepv.on=0, infoOn.wagepv.on=1; C-BI=true (report_run1_aborted.txt:5-12)
- C-EQ: AU_PVU_ANCH carries (AU_U_GAP/100)=true; AU_PVU_MCE carries (AU_U_GAP/100)=true; host line ON/OFF byte-identical on au_w_kappa,/100=true; AU_PV_U's own 13-term law present, unread=true; C-EQ=true (report_run1_aborted.txt:14-22)
- C-LIT: beta_w info.wagepv.bw=0.98 | model_object.json=0.98 | diff=0.000e+00; rho_pv_anchor info.wagepv.rho=0.995 | au_pac.mod:1938 regexp=0.995 | diff=0.000e+00; C-LIT=true (report_run1_aborted.txt:24-28)
- BASELINE (report_run1_aborted.txt:30-31): res_carry='hosts', res_window=12, res_decay=1, trend=true; shock +0.2500 %/q on res_AU_I_GAP at Q1
- pf_termpe classifier lines, run1.log:692-697 — five OWN + one REFUSED:
  - AU_HH_COR (AU_HH_TARGET) gObs +5.0028e-03 own +5.3424e-03 [AU_HH_OCOR_L] -> OWN, gap-drift 0.121, spread 0.268/0.30, typed p -0.08918, nearest typed REAL 0.198 (line 692)
  - AU_IB_M (AU_IB_M_O) gObs +5.5601e-03 own +5.5601e-03 -> OWN, gap-drift 0.000, spread 0.001/0.30, typed p -0.00000, nearest REAL 0.000 (693)
  - AU_IB_NM (AU_IB_NM_TARGET) gObs +4.0715e-03 own +5.5602e-03 -> OWN, gap-drift 0.529, spread 0.000/0.30, typed p -0.23818, nearest REAL 0.529 (694)
  - AU_IH (AU_IH_TARGET) gObs +3.0015e-03 own +5.5602e-03 -> OWN, gap-drift 0.910, spread 0.000/0.30, typed p -0.40938, nearest REAL 0.910 (695)
  - AU_N (AU_N_TARGET) gObs +3.8023e-03 own +3.8102e-03 -> OWN, gap-drift 0.003, spread 0.000/0.30, typed p -0.28125, nearest REAL 0.625 (696)
  - AU_PQ_NM (AU_PQ_TARGET) gObs +5.0390e-02 own +5.0487e-02 [AU_PQ_O] -> REFUSED, gap-drift 0.035, spread 0.851/0.30, typed p +7.17278, nearest typed NOMINAL 13.717 (697)
- REFUSAL verbatim (run1.log:699-712): host AU_PQ_NM, target AU_PQ_TARGET, trend half AU_PQ_O; SPREAD WALL windows 13-25/38-50/63-75%: trend half [+6.3104e-02 +4.5123e-02 +2.5253e-02] (spread/|mean| 0.851, wall 0.30). DRIFT PROFILE target [+6.3025e-02 +4.5026e-02 +2.5176e-02 +9.8789e-03], trend [+6.3104e-02 +4.5123e-02 +2.5253e-02 +9.9448e-03] (windows 13-25/38-50/63-75/87-99%); late 75-95% +1.4708e-02; tail 20q +7.2604e-03; typed p +7.17278
- Error chain (run1.log:699-716): pf_termpe.m line 210 -> pf_solve_fp.m line 43 -> wagepv_probe.m line 173 -> run_wagepv_probe.m line 21 -> run.m line 100
- Segfault: "Segmentation violation detected at 2026-09-06 17:52:04 +1000" (run1.log:726, also 750)

## (2) OFF reference — dd_twin/L38D_pf.log, same call, AU_PQ_NM + five hosts
- First occurrence (L38D_pf.log:507-512): AU_HH_COR OWN gap-drift 0.017 spread 0.026/0.30; AU_IB_M OWN 0.000/0.001; AU_IB_NM OWN 0.038/0.000; AU_IH OWN 0.018/0.000; AU_N OWN 0.001/0.000; AU_PQ_NM OWN gObs +6.6452e-03 own +6.6453e-03 gap-drift 0.000, spread 0.109/0.30, typed p +0.17360, nearest REAL 0.386
- Second occurrence (L38D_pf.log:527-533): identical six lines/values to first (byte-for-byte repeat)
- Third occurrence (L38D_pf.log:987-992): AU_HH_COR REFUSED gap-drift 0.053 spread 0.471/0.30; AU_IB_M REFUSED gap-drift 0.000 spread 3.000/0.30; AU_IB_NM OWN 0.258/0.000; AU_IH OWN 0.040/0.000; AU_N OWN 0.002/0.000; AU_PQ_NM OWN gObs +1.0041e-02 own +1.0035e-02 gap-drift 0.002, spread 0.198/0.30, typed p +1.60656, nearest typed NOMINAL 1.348

## (3) ARM Z — wagepv_probe_armZ.log / wagepv_probe_report_armZ.txt
- Report body (report_armZ.txt) byte-identical to run1's report except run stamp: run1 "2026-09-06 17:51:41" vs armZ "2026-09-06 17:56:10" (only diff line, `diff` output). Same C-BI/C-EQ/C-LIT/baseline values as RUN 1 (armZ.txt:5-31, all == run1 values above). Probe did NOT complete: no C-INIT/C-TERM/C-T2T/C-MO/C-NZ/C-HYB/C-IPE/C-MF/RESTORE lines exist (aborted before those stages, same as RUN 1).
- pf_termpe classifier lines, armZ.log:706-711 — THREE REFUSED, three OWN:
  - AU_HH_COR gObs +4.8949e-03 own +5.2980e-03 -> REFUSED, gap-drift 0.143, spread 0.321/0.30, typed p -0.10644, nearest REAL 0.237 (706)
  - AU_IB_M gObs +5.5601e-03 own +5.5601e-03 -> OWN, gap-drift 0.000, spread 0.001/0.30 (707)
  - AU_IB_NM gObs +3.7414e-03 own +5.5602e-03 -> OWN, gap-drift 0.647, spread 0.000/0.30, typed p -0.29100 (708)
  - AU_IH gObs +2.4381e-03 own +5.5602e-03 -> REFUSED, gap-drift 1.110, spread 0.000/0.30, typed p -0.49952, nearest REAL 1.110 (709)
  - AU_N gObs +3.8019e-03 own +3.8102e-03 -> OWN, gap-drift 0.003, spread 0.000/0.30 (710)
  - AU_PQ_NM gObs +6.0345e-02 own +6.0458e-02 -> REFUSED, gap-drift 0.040, spread 0.838/0.30, typed p +8.76550, nearest typed NOMINAL 17.257 (711)
- "WAGEPV PROBE: ABORTED" (armZ.log:712); error chain pf_termpe.m:210 (armZ.log:713-714) -> pf_solve_fp.m:744
- Segfault: "Segmentation violation detected at 2026-09-06 17:56:32 +1000" (armZ.log:757, also 781)

## (4) Tree state
- `git status --short dd_twin/ research/model_build/dd_twin_port/ecb_ladder_2026-09-02/`: modified — dd_twin/gates/pf_gates_twin.m, dd_twin/model/build_joint_mce.m, dd_twin/model/pf_solve_twin.m, dd_twin/model/pf_termpe.m; remainder untracked (probe scripts, logs, reports, snapshot_pre_4b_M6/, prereg/spec/apply files) — no staged/deleted files.
- `git hash-object dd_twin/model/consumption_joint_mce.mod` = 5ca057b445a41b1825cda95c959b5844ae069d52; `git rev-parse HEAD:dd_twin/model/consumption_joint_mce.mod` = 5ca057b445a41b1825cda95c959b5844ae069d52 — MATCH, == HEAD.
- `git hash-object dd_twin/model/pf_solve_twin.m` = b9d889358e1eda194da5e0161a4cdfe307f884a3 — MATCH to the recorded stage hash (not the arm's edited version).
- Sidecar `dd_twin/model/consumption_joint_mce.PRODUCER.txt`: `PRODUCER wagepv_probe | FORM fin-OFF | SOURCE mod_sha1 737d70bf9331 | ANCHOR off | WAGEPV on | built 2026-09-06T17:56:14`

## (5) diff_legs vs *_BEFORE_4b_M6.csv
- equivalence_legs.csv: `python3 dd_twin/aux/diff_legs.py equivalence_legs_BEFORE_4b_M6.csv` — 145 legs before, 145 after, "no leg changed -- verdict, peak quarter or value. IDENTICAL." Raw `diff` BEFORE-vs-current: exit 0, no output (byte-identical).
- biphasic_legs.csv: 135 legs before, 135 after (row count reported by diff_legs.py before erroring `KeyError: 'twin_q'` — that column is not in biphasic_legs.csv's schema, which is shock,leg,verdict,...,t1_label; the instrument is built for equivalence_legs.csv's schema). Raw `diff` BEFORE-vs-current: exit 0, no output (byte-identical).
- 0 legs moved on both files; no battery ran.
