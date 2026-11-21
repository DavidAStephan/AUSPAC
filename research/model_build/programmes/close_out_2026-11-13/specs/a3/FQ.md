<!-- model-sha1: 78f8eede4933cb42e362f067d3f4b17c3f9f7566 | repo-head: 0f8cc97 | flags:  | written: 2026-11-19 -->
# ROW FQ — the equilibrium exchange rate reads mining capacity at a weight (audit 2 finding C1)

Asked by the principal on 2026-11-19 ("ok, get started", on the next-steps list after R455; item 1). Written BEFORE the workspace test.

## The defect

`AU_FEER_L` (joint line 2688, row XC, R429a) has the fundamental

    (AU_WDR_DD - AU_WDR_DD_BAR) - (AU_ELS_L - AU_QM_TREND - AU_ELSQ_BAR)

`AU_QM_TREND` is the deterministic mining-capacity trend (`build_dbase.m:1191`, zero at launch, growing at `g_qm`). In the FEER it only
detrends home supply: `AU_ELSQ_BAR` equals `AU_ELS_L - AU_QM_TREND` on history and is held at launch, so the bracket is zero on history
and on every no-shock path (read: `AU_FEER_L` is exactly 0 on the R0 no-shock path at Q200, Q300 and Q400, `evidence/a3/reads/`). But the
same exogenous is mining capacity in `AU_Q_M` (read at `1 - au_x_qm_leff` = 0.51). So a mining-capacity step enters the equilibrium rate
one for one, as if the whole economy's relative supply had moved: +5 % moves the fundamental 5 % and, through `au_theta_feer` (0.589),
the equilibrium rate 2.95 % (audit 2, `evidence/audit2/FINDINGS.md`, C1). The audit's "warranted 1.12 %" has no derivation on file and is
NOT used here [unverified].

## The row (`tools/a3/apply_FQ.py`)

A gap-form term: `- au_feer_qm_on*(1-au_feer_qm)*(AU_QM_TREND - X_AU_QMREF)` inside the FEER's bracket. `X_AU_QMREF` is the mining trend's
own path on history and on the projection (row BW's idiom: `auspac_baseline` copies the exogenous's projection), so the term is zero on
history, on every no-shock path and on every arm that leaves mining capacity alone. On a mining-capacity step the FEER reads it at
`au_feer_qm` (1 is the model before the row). Switch `au_feer_qm_on`.

**Choosing the weight (rule written before the read).** The FEER is by definition the real rate at internal AND external balance. So the
weight is chosen as the value in [0, 1] at which the long-run net-foreign-asset response to a mining-capacity step is nearest zero, read on
the extra arm `eps_qm_trend` (R0, the probe's horizon). If no value in [0, 1] brings it near zero, the weight is 0 (relative supply only)
and the residual is disclosed. CALIBRATED, disclosed: the data cannot identify it (the arm has no historical counterpart that separates it).

## Predictions

1. The joint changes by the FEER line, one exogenous and two parameters.
2. The no-shock path is unchanged with the switch on against off (one tree).
3. The R0 and MCE dev panel: 0 sign, 0 move of 403 (no class arm moves `AU_QM_TREND`).
4. `eps_qm_trend` (+5 %, R0): at weight 1 the equilibrium rate appreciates about 2.95 % and net foreign assets fall a long way (the register
   measured -11.7 at Q200, §1.-1174); at weight 0 the FEER does not move, the appreciation comes only through the trade balance and the
   net-foreign-asset leg, and non-resource exports fall less.

**Kill:** prediction 1, 2 or 3 fails; the workspace pilot fails. **Not seen by this test:** MCE and HY on the mining-trend arm (the extra
arms probe is R0 only); the forward walls (null by construction, run at the landing); scenarios that shift the mining trend.

## Results of the workspace test (2026-11-19, `tools/a3/fq_ws_test.sh`, `fq_check.sh`; evidence `evidence/a3/fq/`)

- **First run VOID (kept in `evidence/a3/fq/run1/`).** The reference was set in the gate block, row BW's idiom, AFTER `innov0` is built, so the
  baseline's reference pass (which simulates `innov0`) read the launch value of `X_AU_QMREF` while the final run read the projection: the
  FQ term was non-zero on the reference pass only, every reference that pass fills (public absorption's `X_AU_GAREF` among them) was taken
  from a wrong path, and the no-shock path drifted (net foreign assets -247 % of GDP at Q200 against +2.0 with the switch off; the switch-off
  path equals the live tree's to 1e-3). Fixed in `apply_FQ.py`: the reference is set before `innov0`. Row BW's identical idiom is harmless
  only because its exogenous is flat on the projection [inferred]; noted for any later row that copies it.
- **Second run.** Prediction 1 MET: 7 joint lines. Prediction 2 MET: the no-shock path with the switch on and off differs by 0.00e+00.
  Prediction 3 MET: 0 sign, 0 move, 0 peak-quarter of 403 (R0 and MCE). Prediction 4 MET: at weight 1 the equilibrium rate moves -2.946
  (S_BAR at Q200; the register's -11.7 net foreign assets of §1.-1174 reads -12.3 here).
- **The weight, by the rule written before the read.** Long-run (Q200) net foreign assets on the mining-trend arm: -12.32 (weight 1),
  -4.76 (0.5), -0.97 (0.25), +2.82 (0), exactly linear; zero at 0.186, and the run at 0.186 reads -0.002. **CALIBRATED at 0.186.** On that
  arm, long run: S_BAR -0.548 (the equilibrium rate 0.55 % stronger), resource exports +2.85 %, non-resource exports -0.28 %, mining output
  +2.31 %, GDP +0.36 %, consumption +0.38 %. Not seen: MCE and HY on this arm (the probe is R0 only).
