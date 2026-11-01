<!-- model-sha1: 734af4b5aa6bdd93fea075edeb8189d7f1b655eb | repo-head: d9cdf66 | flags:  | written: 2026-11-01 -->
# PREREG Tier 0: the trend-inflation leg of the deflators (the principal: "ok do a tier 0 run", on §1.-1103)

**Question.** Six deflators read `AU_PIBAR*w`: M_NE, M_E, IB, IH, X, G. The tradables CPI series carries the same form but has no residual and is read only by a reporting identity, so it is out. Does each leg carry a relative-price effect on a trend-belief shock, and can the legs read the TARGET path instead of the belief without breaking a long-run row?

**Instrument.** No model change. Each leg's belief gap is stripped through the deflator's own residual, res(t) += -w*(G(t) - G0(t)), with G = AU_PIBAR - au_piss_au - AU_PITAR_DEV and G0 its no-shock path, as a fixed point per arm. A target change still passes through; the no-shock path does not move by construction. The R0 rows are lr_probe's own, from a patched copy (`tools/t0f_make.py`) with LR_REGIMES=R0, so its token is downgraded and the tracked report is not written.

**Runs.** V0 control, no strip. V1 M_NE. V2 M_NE + M_E. V3 all six. All 16 long-run arms, T = 200. Single legs M_E, IB, IH, X, G on the two trend arms only. Then two measures that are not arms: the no-shock path with the WHOLE gap stripped, as an equation change would do before re-calibration; and an exploratory history test of AU_PIBAR's coefficient with a constant beside it, full sample and excluding 2020-21.

**Controls, set before the run.**
1. V0 reproduces the committed report's R0 rows to the printed digit.
2. V1 reproduces §1.-1103's cfA: GDP peak +0.280 on eps_pibar_au, within 0.005 (that run had T = 80).
3. Every fixed point closes below 1e-5.

**Reads, no predictions.** Every R0 LR row compared with V0 by verdict, every arm (the BC2.U lesson). Every row that newly fails is listed. Headline paths on the two trend arms: GDP, consumption, imports, relative import price, unemployment gap, CPI level.

**Stated limits.** R0 only: MCE and HY are not measured. A residual strip is first-order equivalent to an equation change on a shocked path but keeps the launch; the no-shock measure sizes that gap, before any re-calibration. The history test is a reading, not an estimate of record: AU_PIBAR is close to a constant on history and the regressors are the model's own. Any change to the leg is the principal's ruling; this run changes nothing.
