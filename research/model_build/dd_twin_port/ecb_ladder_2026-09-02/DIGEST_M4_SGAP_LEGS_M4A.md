# DIGEST — ladder row M4, battery M4A (numbers only, no verdict)

Reports of record (ARCHIVED):
- PART (a) production: `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/m4_prod_sgap_legs_report_M4A.txt` (token `M4a: MEASURED`, run 1)
- PART (b) twin (L35B scratch clone): `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/m4_twin_sgap_legs_report_M4A.txt` (token `M4b: MEASURED`, run 1); MATLAB log `m4_twin_sgap_legs_M4A.log`

**T10 instrument change (verbatim, made by the orchestrator BEFORE the twin run):** control T10 (C-M8/P7 scope) was amended from "no non-`??` git status line in the real repo" to "the real repo's consumption_joint.mod at the shipped hash 6d584195df63 at START and END, and the porcelain status identical as a set at START and END on the symlink-reachable paths dynare/, data/, documentation/; every non-`??` line printed as a disclosure" — because concurrent stages (4c-H1, 4a-B3) hold tracked edits in the real repo that the scratch neither reads nor touches; the report prints 3 non-`??` lines at START and END, 0 reachable-path lines, hash STABLE, status STABLE (twin report lines 5-10, 191-196).

## (0) tokens verbatim
- prod (m4_prod...txt:262): `M4a: MEASURED -- eps_ustar Q10 s_gap(cert,frac)=+0.000378 rlong=+1.242497e-05(3.3%) pi=+1.140113e-06(0.3%) uip=-2.355087e-07(-0.1%) | eps_pop_bar Q11 s_gap(cert,frac)=+0.000329 rlong=+4.519947e-06(1.4%) pi=-2.240666e-06(-0.7%) uip=-1.987122e-07(-0.1%) | rho_s=0.775000 alpha_s_rlong=0.020000 alpha_s_pi=0.010000; identity max|resid| both shocks < 1e-10`
- twin (m4_twin...txt:198): `M4b: MEASURED -- see per-shock blocks above (eps_ustar @Q10, eps_pop_bar @Q11, shares also @Q8); all identities/self-tests/US-half/cumulated PASS; REAL repo shipped hash + status unchanged START==END`

## (0b) every PASS=/MET= line
prod (m4_prod...txt): 33 (C1 max|resid|=4.337e-19, PASS=1); 35 (C2 self-test rlong@Q10 breaks -1.242497e-05, PASS=1); 94 (A6 max|s_bar|=0.000e+00, PASS=1); 110 (P5 @Q10 garbled print "+101.000000", PASS=2.497511e-07 — INSTRUMENT DEFECT, not a measurement, per brief); 112 (P1 rlong leg @Q10=+0.001242, MET=1); 130 (Sec1c cumulated max|resid|=1.301e-18, PASS=1); 149 (C1 max|resid|=4.337e-19, PASS=1); 151 (C2 self-test rlong@Q11 breaks -4.519947e-06, PASS=1); 210 (A6 max|s_bar|=0.000e+00, PASS=1); 226 (P5 @Q11 garbled print "+101.000000", PASS=1.679823e-07 — INSTRUMENT DEFECT); 228 (P1 rlong leg @Q11=+0.000452, MET=1); 246 (Sec1c cumulated max|resid|=1.409e-18, PASS=1).

Certificate reproduction proper (A6, not the garbled P5 print): line 100 Q10 100*s_gap+s_bar=+0.037799; line 217 Q11 100*s_gap+s_bar=+0.032891.

twin (m4_twin...txt): 6 (hash-object START, PASS=1); 19 (C-M10 PASS); 29 (leg-name scan, PASS=1); 42 (C-M1 eps_ustar @Q8 diff=3.331e-16, PASS=1); 43 (six-leg identity max|resid|=1.776e-15, PASS=1); 60 (AU_RLONG_DIFF bracket identity max|resid|=5.551e-17, floor 1.400e-08, PASS=1); 61 (C-M5 US-half all 0.000e+00, PASS=1); 62 (self-test rlong@Q10 breaks +6.196513e-02, PASS=1); 103 (T8/C-M3 cumulated max|resid|=1.360e-15, PASS=1); 118 (C-M1 eps_pop_bar @Q8 diff=1.110e-16, PASS=1); 119 (six-leg identity max|resid|=8.604e-16, PASS=1); 136 (bracket identity max|resid|=5.362e-10, PASS=1); 137 (C-M5 all 0.000e+00, PASS=1); 138 (self-test rlong@Q11 breaks +2.955361e-03, PASS=1); 179 (T8/C-M3 cumulated max|resid|=1.069e-15, PASS=1); 194 (hash-object END = START, PASS=1); 195 (git status set-equal START==END, PASS=1); 196 (C-M8/T10 overall PASS=1).

## (1) P0–P7 (§2 of STAGE_SPEC_M4_SGAP_LEGS_PERMANENT.md)
- **P0** (scratch mod hash = 74ec895497d317f25150ffd14ae47476e6f8ed55): NOT printed in either M4A report of record — no line number in `m4_prod_sgap_legs_report_M4A.txt` or `m4_twin_sgap_legs_report_M4A.txt` carries this string. Value as stated in the task brief text, sourced to the L35B pilot (outside these two reports).
- **P1**: eps_ustar rlong leg @Q10 on 100*s_gap scale = +0.001242, predicate `|.|<0.010 and >=0`, MET=1 (m4_prod...txt:112). eps_pop_bar rlong leg @Q11 = +0.000452, MET=1 (m4_prod...txt:228).
- **P2**: twin rlong cumulated share of AU_S_GAP @Q8: eps_ustar cum_rlong=-4.273e-01, "rlong share +81.7%" (m4_twin...txt:104); eps_pop_bar cum_rlong=-4.115e-01, "rlong share +81.0%" (m4_twin...txt:180). AU_S_GAP@Q8 = -5.228018e-01 / -5.079223e-01 (m4_twin...txt:104,180).
- **P3** (bracket, Q7 — Q7 itself is NOT a printed quarter; nearest printed rows are Q6 and Q8): eps_ustar Q6: AU_PV_I=-4.478e-03, (AU_PI_C-ss)=-1.058e-01, AU_RLONG_DIFF=+1.013619e-01 (m4_twin...txt:67); Q8: AU_PV_I=-8.554e-03, (AU_PI_C-ss)=-7.486e-02, AU_RLONG_DIFF=+6.630136e-02 (m4_twin...txt:68). eps_pop_bar Q6: AU_PV_I=-3.198e-03, (AU_PI_C-ss)=-1.007e-01, AU_RLONG_DIFF=+9.753896e-02 (m4_twin...txt:143); Q8: AU_PV_I=-7.557e-03, (AU_PI_C-ss)=-6.910e-02, AU_RLONG_DIFF=+6.153923e-02 (m4_twin...txt:144). Both quarters, both shocks: AU_PV_I and (AU_PI_C-ss) carry the SAME sign (both negative) as printed.
- **P4**: twin (AU_PI_C-ss) @Q6: -1.058e-01 (eps_ustar, m4_twin...txt:67), -1.007e-01 (eps_pop_bar, m4_twin...txt:143). @Q40 (T9): -1.605684e-02 (eps_ustar, m4_twin...txt:112), -1.689277e-02 (eps_pop_bar, m4_twin...txt:188). Production pi_c @Q40 (this-run, same normalised units): +2.579751e-05 (eps_ustar, m4_prod...txt:125), +6.559719e-05 (eps_pop_bar, m4_prod...txt:241).
- **P5**: A6 certificate column, eps_ustar Q10 100*s_gap+s_bar=+0.037799 (m4_prod...txt:100); eps_pop_bar Q11 100*s_gap+s_bar=+0.032891 (m4_prod...txt:217); max|s_bar|=0.000e+00 both shocks (m4_prod...txt:94,210). (The dedicated "P5:" printed lines at m4_prod...txt:110,226 carry a garbled fprintf argument "+101.000000" — flagged as an instrument defect, not a measurement, per brief instruction.)
- **P6**: twin AU_S_GAP(8)+AU_S_BAR(8) = -0.522801786881509 (eps_ustar) vs archived L35B twin -0.522801786881509, |diff|=3.331e-16 (m4_twin...txt:42); = -0.507922319648963 (eps_pop_bar) vs archived L35B twin -0.507922319648963, |diff|=1.110e-16 (m4_twin...txt:118).
- **P7**: mod_sha1 shipped consumption_joint.mod START = 6d584195df63a1a45db6a94d5c807707a0c2e082 (m4_twin...txt:6); END = same, "== START's" (m4_twin...txt:194). git status --porcelain: 23 non-empty lines, 3 non-`??` at START (m4_twin...txt:7-10) and 3 non-`??` at END, "START==END (set) PASS=1" (m4_twin...txt:195); C-M8/T10 overall PASS=1 (m4_twin...txt:196). NOTE per T10 amendment above: P7 as originally worded ("only `??` lines") is NOT what is printed — 3 non-`??` lines are printed and disclosed at both START and END, not asserted absent.

## (2) production per-shock (eps_ustar cert Q10 / eps_pop_bar cert Q11)
Six flow legs (s_gap | lag | uip | pi | tot | rlong | nfa):
- eps_ustar Q8 (m4_prod...txt:45): +3.470379e-04 | +2.396e-04 | -2.274e-07 | +6.664e-06 | +1.848e-19 | +2.000e-05 | +8.102e-05
- eps_ustar Q10 [certified] (m4_prod...txt:46): +3.779925e-04 | +2.867e-04 | -2.355e-07 | +1.140e-06 | +3.382e-19 | +1.242e-05 | +7.793e-05
- eps_ustar Q40 (m4_prod...txt:51): +7.765232e-05 | +6.531e-05 | +1.072e-08 | +8.519e-08 | -7.217e-20 | +1.018e-06 | +1.123e-05
- eps_ustar Q200 (m4_prod...txt:53): -3.026326e-05 | -2.375e-05 | +2.613e-10 | -1.500e-09 | +3.770e-20 | +1.223e-09 | -6.509e-06
- eps_ustar Q399 (m4_prod...txt:54): -7.531533e-07 | -5.978e-07 | +4.272e-11 | -2.771e-10 | +1.499e-21 | -7.697e-10 | -1.543e-07
- eps_pop_bar Q8 (m4_prod...txt:161): +2.771551e-04 | +1.834e-04 | -1.811e-07 | +5.710e-06 | +1.167e-19 | +1.842e-05 | +6.977e-05
- eps_pop_bar Q11 [certified] (m4_prod...txt:163): +3.289083e-04 | +2.497e-04 | -1.987e-07 | -2.241e-06 | +2.944e-19 | +4.520e-06 | +7.709e-05
- eps_pop_bar Q40 (m4_prod...txt:167): +2.734965e-04 | +2.145e-04 | +3.785e-08 | +4.779e-07 | +4.838e-19 | +1.640e-06 | +5.686e-05
- eps_pop_bar Q200 (m4_prod...txt:169): +2.778016e-05 | +2.195e-05 | -1.197e-09 | +1.012e-08 | +4.877e-19 | +2.773e-08 | +5.798e-06
- eps_pop_bar Q399 (m4_prod...txt:170): +8.767502e-08 | +7.325e-08 | -1.425e-11 | -8.322e-11 | +5.306e-19 | -3.211e-10 | +1.485e-08

Cumulated decomposition + shares (m4_prod...txt §Sec1c/A5):
- eps_ustar Q8 (line 135): s_gap+3.470379e-04 | cum_uip-5.536e-07 cum_pi+3.082e-05 cum_tot+3.545e-19 cum_rlong+6.355e-05 cum_nfa+2.532e-04; shares (line 65-71): lag+69.0% uip-0.1% pi+1.9% tot+0.0% rlong+5.8% nfa+23.3%
- eps_ustar Q10 [cert] (line 136): s_gap+3.779925e-04 | cum_uip-7.539e-07 cum_pi+2.277e-05 cum_tot+7.503e-19 cum_rlong+6.373e-05 cum_nfa+2.923e-04; shares (line 59-64): lag+75.9% uip-0.1% pi+0.3% tot+0.0% rlong+3.3% nfa+20.6%
- eps_pop_bar Q8 (line 251): s_gap+2.771551e-04 | cum_uip-4.027e-07 cum_pi+2.706e-05 cum_tot+2.153e-19 cum_rlong+5.532e-05 cum_nfa+1.952e-04; shares (line 182-187): lag+66.2% uip-0.1% pi+2.1% tot+0.0% rlong+6.6% nfa+25.2%
- eps_pop_bar Q11 [cert] (line 253): s_gap+3.289083e-04 | cum_uip-6.675e-07 cum_pi+1.220e-05 cum_tot+6.726e-19 cum_rlong+4.689e-05 cum_nfa+2.705e-04; shares (line 175-180): lag+75.9% uip-0.1% pi-0.7% tot+0.0% rlong+1.4% nfa+23.4%

pi_c | pv_i | i_10y_eh | cp_gap | i_gap | pi_au_gap (A7, m4_prod...txt):
- eps_ustar Q8 (line119): +8.540578e-04 | +6.821569e-06 | +1.149667e-02 | +1.148985e-02 | -3.519462e-02 | +6.663890e-04
- eps_ustar Q10 (line120): +3.571435e-04 | +6.799212e-06 | +1.382850e-02 | +1.382170e-02 | -3.781879e-02 | +1.140113e-04
- eps_ustar Q40 (line125): +2.579751e-05 | -2.108973e-07 | -2.843167e-03 | -2.842956e-03 | -2.866913e-03 | +8.518677e-06
- eps_ustar Q200 (line127): +3.259272e-08 | -7.450740e-09 | +2.580512e-04 | +2.580587e-04 | +1.991648e-04 | -1.499630e-07
- eps_pop_bar Q8 (line235): +7.486969e-04 | +5.492877e-06 | +7.661043e-03 | +7.655550e-03 | +1.340628e-02 | +5.709948e-04
- eps_pop_bar Q11 (line237): -2.765248e-05 | +5.693158e-06 | +1.147717e-02 | +1.147148e-02 | +5.843609e-03 | -2.240666e-04
- eps_pop_bar Q40 (line241): +6.559719e-05 | -9.812660e-07 | +2.067995e-03 | +2.068977e-03 | -1.378048e-02 | +4.778632e-05
- eps_pop_bar Q200 (line243): +1.401624e-06 | +3.250270e-08 | +5.817233e-03 | +5.817201e-03 | -1.950738e-02 | +1.012276e-06

P1 line: rlong leg @Q10 on 100*s_gap scale=+0.001242, MET=1 (m4_prod...txt:112); @Q11=+0.000452, MET=1 (m4_prod...txt:228).

## (3) twin per-shock
Normalisation: eps_ustar raw base pass1 +1, final err 0.000% (m4_twin...txt:39-40); eps_pop_bar pass2 scale +0.01 -> achieved +0.01, err 0.000% (m4_twin...txt:115-116).

C-M1: eps_ustar -0.522801786881509 vs archived -0.522801786881509, |diff|=3.331e-16, PASS=1 (m4_twin...txt:42; predicted -0.522802). eps_pop_bar -0.507922319648963 vs archived -0.507922319648963, |diff|=1.110e-16, PASS=1 (m4_twin...txt:118; predicted -0.507922).

Six flow legs (AU_S_GAP | lag | uip | tot | rlong | pi_dom | pi_for), argmax Q1..40 = Q8, argmax Q1..200 = Q8 (both shocks, lines 44,120):
- eps_ustar Q8 [ARGMAX both windows] (line49): -5.228018e-01 | -3.045e-01 | +3.126e-02 | -0.000e+00 | -1.898e-01 | -5.978e-02 | -0.000e+00
- eps_ustar Q10 [cert] (line50): -4.038028e-01 | -3.976e-01 | +5.564e-02 | -0.000e+00 | -6.197e-02 | +1.558e-04 | -0.000e+00
- eps_ustar Q40 (line56): -6.656413e-02 | -3.450e-02 | +1.027e-02 | -0.000e+00 | -2.507e-02 | -1.727e-02 | -0.000e+00
- eps_ustar Q200 (line58): -7.976010e-04 | -5.695e-04 | -5.232e-03 | -0.000e+00 | +2.962e-03 | +2.042e-03 | -0.000e+00
- eps_pop_bar Q8 [ARGMAX both windows] (line125): -5.079223e-01 | -3.008e-01 | +2.761e-02 | -0.000e+00 | -1.805e-01 | -5.429e-02 | -0.000e+00
- eps_pop_bar Q11 [cert] (line127): -2.400740e-01 | -2.921e-01 | +4.497e-02 | -0.000e+00 | -2.955e-03 | +1.005e-02 | -0.000e+00
- eps_pop_bar Q40 (line132): -7.030492e-02 | -3.804e-02 | +1.164e-02 | -0.000e+00 | -2.615e-02 | -1.776e-02 | -0.000e+00
- eps_pop_bar Q200 (line134): -7.838252e-04 | -5.600e-04 | -5.015e-03 | -0.000e+00 | +2.836e-03 | +1.956e-03 | -0.000e+00

Cumulated decomposition + shares (T8/C-M3):
- eps_ustar Q8 (line104): AU_S_GAP-5.228018e-01 | cum_uip+1.822e-01 cum_tot-0.000e+00 cum_rlong-4.273e-01 cum_piDom-2.777e-01 cum_piFor-0.000e+00 | rlong share +81.7%
- eps_ustar Q10 [cert] (line105): AU_S_GAP-4.038028e-01 | cum_uip+2.026e-01 cum_rlong-4.214e-01 cum_piDom-1.850e-01 | rlong share +104.4%
- eps_pop_bar Q8 (line180): AU_S_GAP-5.079223e-01 | cum_uip+1.649e-01 cum_rlong-4.115e-01 cum_piDom-2.613e-01 | rlong share +81.0%
- eps_pop_bar Q11 [cert] (line182): AU_S_GAP-2.400740e-01 | cum_uip+1.898e-01 cum_rlong-3.097e-01 cum_piDom-1.202e-01 | rlong share +129.0%

Bracket inputs (AU_PV_I | AU_TP_GAP | (AU_PI_C-ss) | US-half=0 | AU_RLONG_DIFF):
- eps_ustar Q8 (line68): -8.554e-03 | +0.000e+00 | -7.486e-02 | 0 | +6.630136e-02
- eps_ustar Q10 (line69): -1.553e-02 | +0.000e+00 | -2.075e-02 | 0 | +5.217011e-03
- eps_pop_bar Q8 (line144): -7.557e-03 | +0.000e+00 | -6.910e-02 | 0 | +6.153923e-02
- eps_pop_bar Q11 (line146): -1.187e-02 | +0.000e+00 | -5.264e-03 | 0 | -6.603696e-03

Q40/Q200 terminal values, T9 ((AU_PI_C-ss) | AU_PV_I | AU_S_GAP | AU_PI_GAP | AU_PIBAR):
- eps_ustar Q40 (line112): -1.605684e-02 | -3.324724e-03 | -6.656413e-02 | -1.727002e-02 | +8.104846e-04
- eps_ustar Q200 (line113): +2.818793e-03 | +1.343203e-03 | -7.976010e-04 | +2.041900e-03 | +9.175579e-04
- eps_pop_bar Q40 (line188): -1.689277e-02 | -3.668838e-03 | -7.030492e-02 | -1.776004e-02 | +5.291022e-04
- eps_pop_bar Q200 (line189): +2.700160e-03 | +1.287422e-03 | -7.838252e-04 | +1.956142e-03 | +8.788358e-04

Residuals vs floors: six-leg identity max|resid| Q1..200 = 1.776e-15 eps_ustar (line43) / 8.604e-16 eps_pop_bar (line119), no printed floor for this identity in-report. AU_RLONG_DIFF bracket identity max|resid|=5.551e-17 eps_ustar / 5.362e-10 eps_pop_bar vs floor 1.400e-08 (lines 60,136). Cumulated (T8/C-M3) max|resid|=1.360e-15 eps_ustar / 1.069e-15 eps_pop_bar vs floor 3.550e-09 (lines 103,179). C-M5 US-half+AU_TP_GAP: all four terms =0.000e+00 both shocks (lines 61,137).

C-M7 compiled equation text, VERBATIM (lines 21-27):
```
AU_S_GAP =  AU_S_GAP(-1)*au_s_rho-au_s_uip*100*AU_PV_I_UIP-au_s_tot*(AU_PCOM_L-AU_PCOM_BAR)-au_s_rlong*AU_RLONG_DIFF(-1)+au_s_pi*AU_PI_GAP-au_s_pi*AU_PI_US_GAP+res_AU_S_GAP;
AU_RLONG_DIFF =  AU_PV_I+AU_TP_GAP-(AU_PI_C-au_pi_ss)-(AU_IBAR_US-au_iss_us+AU_USTP_GAP-(AU_PI_US-au_piss_us));
```

C-M8 (shipped mod_sha1 + git-status, START/END): line6 START hash 6d584195df63a1a45db6a94d5c807707a0c2e082; lines 7-10 START porcelain, 3 non-`??` lines listed verbatim: ` M .gitignore`, ` M dd_twin/aux/check_mce_form.py`, ` M dd_twin/model/build_joint_mce.m` — these three lines are row 4a-B8's tracked edits in the real repo, NOT M4's; line194 END hash = START; line195 END porcelain "23 non-empty line(s), 3 non-`??`; START==END (set) PASS=1"; line196 "C-M8/T10 overall PASS=1 (START=1, END=1, hash STABLE=1, status STABLE=1)".

## (4) side-by-side shares table (§6)
eps_ustar @Q8 (twin argmax): twin (line85-90) cum n/a here uses per-quarter flow shares: lag+58.2% uip-6.0% rlong+36.3% pi(dom+for)+11.4%; twin CUMULATED (line104) rlong share +81.7% [cum_pi_dom share not separately printed as %, raw cum_piDom=-2.777e-01 of AU_S_GAP=-5.228018e-01 = +53.1% (×100 bridge: (-2.777e-01/-5.228018e-01)*100=+53.1%, computed here from raw values, not printed as % in-report)]; cum_uip = +1.822e-01 of -5.228018e-01 = -34.9% (same computed bridge); cum_tot=-0.000e+00 = 0.0%.
production @Q8 (line65-71, %already printed): lag+69.0% uip-0.1% pi+1.9% tot+0.0% rlong+5.8% nfa+23.3%.

eps_ustar @Q10 [certified]: twin flow shares (line80-84): lag+98.5% uip-13.8% tot+0.0% rlong+15.3% pi-0.0%; twin CUMULATED rlong share (line105) +104.4% [cum_pi_dom=-1.850e-01/-4.038028e-01=+45.8%, cum_uip=+2.026e-01/-4.038028e-01=-50.2%, computed bridge from raw values, not printed as % for these two in-report]. production shares (line59-64, %already printed): lag+75.9% uip-0.1% pi+0.3% tot+0.0% rlong+3.3% nfa+20.6%.

eps_pop_bar @Q8 (twin argmax): twin flow shares (line161-166): lag+59.2% uip-5.4% rlong+35.5% pi+10.7%. twin CUMULATED rlong share (line180) +81.0% [cum_pi_dom=-2.613e-01/-5.079223e-01=+51.4%, cum_uip=+1.649e-01/-5.079223e-01=-32.5%, computed bridge]. production shares (line182-187, %already printed): lag+66.2% uip-0.1% pi+2.1% tot+0.0% rlong+6.6% nfa+25.2%.

eps_pop_bar @Q11 [certified]: twin flow shares (line156-160): lag+121.7% uip-18.7% tot+0.0% rlong+1.2% pi-4.2%. twin CUMULATED rlong share (line182) +129.0% [cum_pi_dom=-1.202e-01/-2.400740e-01=+50.1%, cum_uip=+1.898e-01/-2.400740e-01=-79.1%, computed bridge]. production shares (line175-180, %already printed): lag+75.9% uip-0.1% pi-0.7% tot+0.0% rlong+1.4% nfa+23.4%.

Direct cross-report lines already printing production beside twin (x100 bridge VISIBLE in-report):
- @Q10 (m4_twin...txt:92-99): prod lag+2.867000e-02(+75.8%) [twin -3.976298e-01(+98.5%)]; prod uip-2.355000e-05(-0.1%) [twin +5.563640e-02(-13.8%)]; prod tot+3.382000e-17(+0.0%) [twin -0.000000e+00(+0.0%)]; prod rlong+1.242000e-03(+3.3%) [twin -6.196513e-02(+15.3%)]; prod pi+1.140000e-04(+0.3%) [twin pi_dom+pi_for +1.557554e-04(-0.0%)]; prod nfa+7.793000e-03(+20.6%) ABSENT in twin (line99, disclosed).
- @Q11 (m4_twin...txt:169-175): prod lag+2.497000e-02(+75.9%) [twin -2.921394e-01(+121.7%)]; prod uip-1.987000e-05(-0.1%) [twin +4.497197e-02(-18.7%)]; prod tot+2.944000e-17(+0.0%) [twin -0.000000e+00(+0.0%)]; prod rlong+4.520000e-04(+1.4%) [twin -2.955361e-03(+1.2%)]; prod pi-2.241000e-04(-0.7%) [twin pi_dom+pi_for +1.004871e-02(-4.2%)]; prod nfa+7.709000e-03(+23.4%) ABSENT in twin (line175, disclosed).
- certified reproduction (line101): eps_ustar cert=+0.037799, production(this-run x100)=+0.037799, twin=-0.403803 (-1068.3% of certified).
- certified reproduction (line177): eps_pop_bar cert=+0.032891, production(this-run x100)=+0.032891, twin=-0.240074 (-729.9% of certified).

## (5) real repo status/hash (measured this session, not from the archived reports)
`git status --short` (current): ` M .gitignore`, ` M dd_twin/aux/check_mce_form.py`, ` M dd_twin/model/build_joint_mce.m`, plus 15 `??` untracked lines (dd_twin/L35A.done; dd_twin/probes/hybrid_exhibit_probe.m; dd_twin/probes/m4_prod_sgap_legs_probe.m; dd_twin/probes/m4_prod_sgap_legs_report.txt; dd_twin/probes/m4_twin_sgap_legs_probe.m; dd_twin/probes/p4b3_pv_u_gap_probe.m; dd_twin/probes/p4b3_pv_u_gap_report.txt; dd_twin/probes/run_hybrid_exhibit_probe.m; dd_twin/probes/run_m4_prod_sgap_legs_probe.m; dd_twin/probes/run_m4_twin_sgap_legs_probe.m; dd_twin/probes/run_p4b3_probe.m; research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ADJUDICATION_P4B3.md; research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_4B_M7_NATIVE_MCE_CERT.md; research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_4C_H1_HYBRID_MODE.md; research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_M4_SGAP_LEGS_PERMANENT.md; research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_4A_B3_PV_U_GAP.md; research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_4B_M7_NATIVE_MCE_CERT.md; research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_4C_H1_HYBRID_MODE.md; research/model_build/dd_twin_port/ecb_ladder_2026-09-02/m4_prod_sgap_legs_report_M4A.txt; research/model_build/dd_twin_port/ecb_ladder_2026-09-02/m4_scratch_build.sh; research/model_build/dd_twin_port/ecb_ladder_2026-09-02/m4_twin_sgap_legs_M4A.log; research/model_build/dd_twin_port/ecb_ladder_2026-09-02/m4_twin_sgap_legs_report_M4A.txt; research/model_build/dd_twin_port/ecb_ladder_2026-09-02/p4b3_pv_u_gap_report_P4B3.txt; research/model_build/dd_twin_port/ecb_ladder_2026-09-02/p4b3_pv_u_gap_report_RUN2_PC6_concurrency.txt) = 3 non-`??` lines, matching the twin report's own count of 3 (lines 7-10, 195).
`git hash-object dd_twin/model/consumption_joint.mod` (current) = `6d584195df63a1a45db6a94d5c807707a0c2e082` — matches expected prefix `6d584195df63` and matches m4_twin_sgap_legs_report_M4A.txt lines 6 and 194.
