#!/usr/bin/env python3
"""apply_DP1.py -- ROW DP1 (R138, PREREG_DP1.md): theta_h's deciding specification is S3 (ex-2020/21), theta_h = 0.3230, ESTIMATED.
ONE anchor in dd_twin/model/apply_live_n_target.m: the au_theta_h assignment (was the FR-BDF-derived class value 1 - 0.30/(1 - 0.67),
R133). build_joint_mce.m reads the NAME and is untouched. Every anchor asserted exactly once; a sentinel refuses a second run.
Usage: apply_DP1.py [--root <dd_twin dir>] [--dry]"""
import sys, pathlib, re
args = sys.argv[1:]; dry = '--dry' in args
root = pathlib.Path(args[args.index('--root') + 1]) if '--root' in args else pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
SENT = 'ROW DP1 (R138'
A = root / 'model' / 'apply_live_n_target.m'; ta = A.read_text()
if SENT in ta: sys.exit('apply_DP1: REFUSED -- sentinel present (already applied)')
OLD = ("au_theta_h = 1 - 0.30/(1 - 0.67);   // ROW DH3 (R133, register 1.-672): the HOURS share of the cyclical labour requirement; "
       "desired heads load (1 - theta_h) on the output gap. CALIBRATED: FR-BDF wp736 Table 4.5.7 p.52 (n_hat = 0.30*y_hat(-1) + "
       "0.67*n_hat(-1), long-run 0.909); the twin''s own estimate is 0.0665, t 0.46, not identified (evidence/dh3/theta_h_fit.txt)\\n")
NEW = ("au_theta_h = 0.3230;   // ROW DP1 (R138, register 1.-680): the HOURS share of the cyclical labour requirement; desired heads "
       "load (1 - theta_h) on the output gap (ROW DH3). ESTIMATED: S3 = the dynamic hours-per-worker-gap regression excluding "
       "2020Q1-2021Q4 (the JobKeeper hours collapse), long-run 0.3230, s.e. 0.1578, t 2.05, N 123 "
       "(research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/evidence/dh3/theta_h_fit.txt); S3 made the deciding specification by the "
       "principal (R138); was the FR-BDF-derived 0.0909 (R133)\\n")
n = ta.count(OLD)
if n != 1: sys.exit(f'apply_DP1: REFUSED -- anchor found {n}x in apply_live_n_target.m')
BAD = re.compile(r'(?i)\b(feeds nothing|reporting[- ]only|read by nothing|has no driver|inert)\b')
if BAD.search(NEW): sys.exit('apply_DP1: REFUSED -- the new line carries a Check T claim phrase')
print('apply_DP1: E0 PASS -- 1 anchor found exactly once; no Check T phrase in the new text')
if dry: sys.exit(0)
A.write_text(ta.replace(OLD, NEW, 1))
print(f'apply_DP1: applied to {A}')
