<!-- model-sha1: 662c5b76bc38205a37187ff101d0d02d4f2f1196 | repo-head: ba23de4 | flags:  | written: 2026-11-27 -->
# Programme XN: the exports level after a global efficiency rise, and an FRB/US-style NFA term (2026-11-27)

The principal, 2026-11-27, after full battery UFF1 (register §1.-1211): "Accept all for now. Complete the landing. Next investigate
deeply why exports dont end up at 1 and investigate tue FRBUS NFA style". Register §1.-1212 (ruling R485, the acceptance). Reads only
until a candidate exists; every model run is R0 in the dev workspace (`~/AUSPAC_devws`, rsync of the live tree), one MATLAB at a time.
Values below are from `python3 auspac/aux/model_facts.py` on joint 662c5b76bc38.

## A. Why exports end at +1.06 % after +1 % world efficiency (arm `eps_eff_wdr`)

**The fact** (`research/model_build/programmes/exchange_rate_closure_2026-11-24/evidence/UFF1_lr_report.txt`): the LR probe's arm adds 0.01
to the exogenous `AU_EFF_L` and `AU_WDR_L` in every quarter (`auspac/probes/lr_probe.m:107`, `case 'level'` at :503). At Q200 R0 exports
`AU_X` are +1.0598 (required 1, tolerance 0.05), +1.0506 at Q400 (UFL1's read). Beside it: GDP +1.009, imports +0.958, the real exchange
rate +0.107 % (a depreciation), the import relative price +0.138 %, NFA +1.35 % of quarterly GDP at Q200 and rising. On the light records
the R0 row was +1.0036 on ABL1, +1.0460 on EML2, +1.0605 on EML3, +1.0609 on EUL1, +1.0598 on UFL1: it moved at row EM [stated].

**The equations** (`auspac/model/consumption_joint.mod`): `AU_X = AU_X_AG + AU_X_NR + AU_X_RES` (levels).
- Non-resource: target `AU_X_NR_O = const + au_xnr_wdr*AU_WDR_L + au_xnr_gamma*AU_RER_PQ_GAP + au_xnr_tau*AU_XNR_TR` (1, 0.536, -0.441;
  `AU_RER_PQ_GAP = (AU_PCM_AUD_L - AU_PQ_NM_CYC)/100`), error correction 0.185.
- Resource: `AU_X_RES_O = log((AU_Q_M - AU_XR_M*AU_MN_DOM)/(AU_XR_M*au_mn_xres_c))` -- mining output less domestic use of mining
  output, with `AU_Q_M = exp(AU_QNM_CYC + AU_QM_TREND + au_x_qm_leff*(AU_ELS_L - AU_QM_TREND) + AU_QM_GAP + AU_QADJ_M)`
  (`au_x_qm_leff` 0.49; `AU_QM_TREND` exogenous and NOT moved by the arm; `AU_QNM_CYC` cumulates mining capital growth).
- Farm: `AU_X_AG_O = log(AU_Q_AG) + const`, `AU_Q_AG = exp(AU_ELS_L + ...)`: scales one for one with efficiency.

**Questions, fixed before the read.** Q-A1 which of the three parts carries the excess (each part's deviation at Q200/Q400 and its share
of `AU_X` on the base path). Q-A2 for the resource part: mining output against domestic use (a residual of two scaled quantities
levers: if output rises less than domestic use, resource exports fall; more, they rise more than one for one). Q-A3 what row EM changed
in that part (strips by row EM's parameters on the live joint). Q-A4 whether the excess is a level (settled by Q400-Q1000) or a drift.
Q-A5 what the right long-run answer is: under a GLOBAL efficiency rise a balanced-growth economy scales every quantity by 1 %; a part
that does not scale needs a stated reason (e.g. mining's own trend), or it is a specification error.

**Instrument.** `tools/xn_run.sh` (programme SW's `sw_run.sh`) and `tools/xn_solve.m` (its `sw_solve.m` with `&`-joined shocks and the
base level at T printed): R0, no solve, T = 400 (and 1000 if a part still moves), parameter variants as strips.

## B. An FRB/US-style NFA term

**FRB/US** (`references/pyfrbus/models/model.xml`): `log(fpxr) - log(fpxrr) = 0.048*(rg10 - zpi10f - frl10 + fpi10t) + 0.5*(fnin/xgdpn)`;
`fpxrr` error-corrects at 0.027 a quarter toward an exogenous trend (with 0.21 momentum); `d(fnin) = .25*fcbn + valuation terms`, so the
flows are annual rates [stated: the 0.25] and `fnin/xgdpn` is NFA in units of ANNUAL GDP. In AUSPAC's units (NFA in % of QUARTERLY GDP)
the loading is 0.125 % of the real exchange rate per point [inferred from the 0.25]; higher NFA appreciates. FRB/US's internal balance is
closed elsewhere: its neutral rate learns, `rstar = rstar(-1) + 0.05*(rrff - rstar(-1))*drstar`, so the exchange rate is free to close
the external balance.

**AUSPAC** closes INTERNAL balance with the equilibrium rate's four calibrated legs (row UF, R479: calibrated so the R0 unemployment gap
closes at Q1000) and lets NFA settle by growth dilution (`au_theta_nfa` 0.0118) and the consumption target's private net worth
(`au_c_nfa` 0.0197; row EM): by Q800 at -33 to -54 % of quarterly GDP after permanent demand and commodity shifts (R482). The gap law once
carried a smaller NFA loading (`au_s_nfa`, long-run 0.050, §1.-801), zero since row AB2 (R470).

**Questions.** Q-B1 with FRB/US's term in `AU_S_BAR` alone (0.125, gap form), how far does NFA settle, how fast, and what happens to the
unemployment gap at Q1000 (one instrument, two targets: a leg calibrated for internal balance and a term for external balance pull the
same rate)? Q-B2 with FRB/US's closure as a whole (the NFA term plus a learning neutral rate in the rule, the legs off), do both balances
close? Q-B3 the temporary arms (Q200/Q400 NFA rows of UFF1). Q-B4 the exports arm of A (NFA rises there). Forward walls (W3e) only for a
candidate.
