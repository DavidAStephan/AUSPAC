<!-- model-sha1: 668810a0e826f43a5692582a437a73ab352459af | repo-head: 910e7b46c | written: 2026-11-05 -->
# Programme RX, row RX1: an RBA-type real exchange rate in the dd-form model (ruling R409, register §1.-1131)

**The principal, 2026-11-05:** "ok, try doing something in PAC dd-form that is equivalent to the RBA type equations". This follows the IRD1c finding (§1.-1130) and option (i): "re-define `AU_S_GAP`'s history as real TWI minus `AU_S_BAR`, so the gap is a gap".

**R409, read as.** Build option (i) as an RBA-type error-correction model, row RX1. Tier 0 and screen it in a clone. Land it provisionally, with one landing battery, if every bar below passes. Otherwise file the measurement.

The comparator objects:
- Hambur, Cockerell, Potter, Smith and Wright (RBA RDP 2015-12), baseline ECM, 1986Q2–2014Q4:
  `ΔRTWI_t = μ + γ(RTWI − β1·ToT − β2·RIRD)_{t−1} + α1·ΔRTWI_{t−1} + short-run Δ terms`, with γ −0.22 (se 0.05), β1 0.59 (0.05) on the goods terms of trade, β2 1.62 (0.92).
- Chapman, Jääskelä and Smith (RBA Bulletin, Dec 2018): the same form with the RBA's 8-quarter-ahead terms-of-trade forecast. γ −0.34 (full sample) and −0.60 (2003–).

## Standing rulings that bind this row (read before the design)
- **`theta_rer_com` = 0.214, "CORROBORATED. Do not move it."** (register, 2026-08-11 addendum to §1.-37; BIS −0.198 and −0.195). On the F15 real TWI this row's scratch levels regression gives 0.40 (`evidence/beer_t0.txt`). That is **disclosed and not used**.
- **R273 (§1.-902):** `au_s_rho` 0.775 is kept, "calibrated against F15's 0.98". The W5 note closes raising `rho_s` ("do not re-chase"). On the option-(i) gap the free estimate is 0.947 (se 0.030, `evidence/rba_ecm_t0.txt`). **0.775 is kept**; it equals the RBA's estimated speed (1 − 0.22).
- **R272:** history is actual data.
- **R363:** the long-rate differential leg in the gap law is insignificant; the real policy-rate differential in the levels relation measures 0.31 (se 0.40), so it is not added.
- **R368:** the A$ commodity price reads `AU_S_GAP + AU_S_BAR`. Unchanged; its cross-rate wedge is rebuilt from data by `financial.m:889`.
- **`lambda_ppp` 0.0937** (BIS estimate, 2026-08-11 addendum) measured the FX-side speed of PPP reversion. Under RX1 the PPP real gap **is** the gap, so that speed becomes `au_s_rho`'s, and the separate PPP term leaves the nominal law. **Disclosed:** the BIS estimate (0.08–0.11/q), the F15 gap estimate (0.053) and W5 (0.87–0.88 persistence) are all slower than the ruled 0.225/q.

## The design (three edits, one row)
**E1. History: the gap is a gap** (`auspac/data/build_dbase.m`, after `:1044`).
- `AU_S_GAP = −(100·log F15 − mean) − AU_S_BAR_hist`, with `AU_S_BAR_hist = −0.214·100·(AU_PCOM_L − mean)`. This is `financial_anchors.m`'s formula; bar = level on history, and the FEER leg is zero on history.
- The whole rate is saved as `AU_S_REAL_HIST`.
- **Control RX-C1** (`financial_anchors.m`): `AU_S_GAP + AU_S_BAR = AU_S_REAL_HIST` to 1e-10 on more than 100 quarters.

**E2. The gap law gains the RBA momentum term** (`financial.mod`):
- `+ au_s_mom·[Δ(AU_S_GAP + AU_S_BAR)]_{t−1}`, the RBA's α1·ΔRTWI_{t−1} on the total real rate.
- It is written as four additive regressors sharing one parameter (the `au_s_pi` idiom).
- `au_s_mom` is **estimated** in `financial.m` by OLS with `au_s_rho` at the ruled 0.775, the law's other legs at their compiled values moved to the left, and no constant.
- **Bar** (fixed now): Newey–West(4) |t| ≥ 1.96, otherwise `au_s_mom` = 0 and the row says so. Scratch estimate: +0.204, NW t 2.78.
- The impact term (an equilibrium move passing less than one-for-one) measured t −0.59 with ρ imposed, so it is **not added**; α2 stays 1.

**E3. One real exchange rate** (`prices.mod` `AU_E_L`, `prices.m`):
- `ΔAU_E_L = Δ(AU_S_GAP + AU_S_BAR) + ΔAU_PQ_NM_CYC − ΔAU_PCM_F_L + res_AU_E_L`. The nominal rate moves with the real rate plus the inflation differential.
- In deviations the price-deflated real rate `100·AU_RER_PQ_GAP` therefore equals `AU_S_GAP + AU_S_BAR`.
- `au_lambda_ppp` leaves the law and the model, and B-C4 is retired with it.
- On history `res_AU_E_L` is data minus the law (row SP.H5F-b). It is the first difference of the IRD1c identity residual (sd 2.36 in levels).
- `auspac_baseline.m`'s launch add-factor on `res_AU_E_L` (`λ·G_ppp`, row SP.LD5a) becomes 0 when the model has no `au_lambda_ppp`. The gap hold `(1 − ρ)·G` is unchanged.

**What is not changed:**
- the readers of `AU_S_GAP`. The short-run legs (`:2779` non-resource exports, `:3085`, `:2665`, `:2491`) read the gap. The export target `AU_X_NR_O` (`:2782`) already reads the price-deflated real rate, so a permanent commodity appreciation now reaches it in the long run (the Dutch-disease channel). This is the row's intended property change, and it is disclosed;
- the belief companions;
- `AU_PV_I_UIP`;
- the forward regimes. `build_joint_mce.m` rewrites only `AU_PV_I_UIP`, so E2 and E3 reach MCE and HY unchanged.

## Bars, fixed before any run
**Tier 0, R0 (`tools/rx_t0.m`, clone against the live record, deviations from each model's own no-shock path):**
- **(t1) One real rate.** Clone, every arm, Q1–40: max |(S_GAP + S_BAR) − 100·RER_PQ_GAP| ≤ 1e-6.
- **(t2) Reversion on the model's own 8-quarter exchange-rate hold.** |GDP Q40| ≤ 0.25 × |peak|.
- **(t3) The comparator arm that IRD diagnosed** (`fx_10pct_8q_ruleoff`, FR-BDF 2026 Fig 4.3.1, R0, the NEER pinned). |GDP Q40| ≤ 0.25 × |peak| and |exports Q40| ≤ 0.25 × |peak|. The record fails both (GDP −1.4, exports −3.9 at Q40).
- **(t4) Monetary +100 bp.** The FX sign wall holds (real appreciation, `S_GAP < 0` at Q1–8).
- **(t5) The no-shock launch path, scored** (memory: score history rows on the launch path). Clone minus record at Q4, Q12, Q40 on GDP, consumption, imports, exports, CPI and the nominal and real rate. **STOP** if |GDP| or |consumption| exceeds 1 % by Q12, or |imports| exceeds 3 %.

**Screen (`run_screen.sh RX1`, tier S).** S1 pilot ALL PASS, S3 Check RC, S6 walls. S5: every R0 LR FAIL row is diffed against `lr_pin.txt`; **kill** on a new FAIL row not in the R96 slow-mode family.

**Kills:**
- any wall;
- RX-C1;
- (t1), (t4) or (t5);
- (t2) or (t3) failing (the row's purpose);
- a new D0 row in the landing battery outside the slow-mode family.

**Not criteria:** where any IRF lands against a comparator band (warnings), and the size of the exchange-rate responses.

**Landing (if every bar passes).**
- Apply to the live tree and run the pilot, export, recalibration and Check RC.
- Run the landing battery `RXL1` (an unused tag).
- Read every D-row.
- Land provisionally under R409, then add the register entry, the disclosure, and a CURRENT STATE update.

If any bar fails, nothing lands and the measurement is filed.

## Addendum A (2026-11-05, ruling R410, register §1.-1132): the W3E-R planted control re-taken for RX1, fixed before the run
**The principal, on FINDINGS §5:** "try a) first".

**What failed.** The R365 plant (the UIP present value's old zero terminal pin in the T* permanent) read 1.27e-03 on the RX1 clone. That is below the wall's 3e-3 bar and only 6 % above the witness (1.20e-03), so no bar can separate them. **No bar is changed**: the 0.99288 bar, the witness bar of 3e-3 and the plant bar of 3e-3 (C-H12/R371/R407: the control's floor is the wall's own tolerance) all stay.

**The re-take: a second planted defect of the same class** (a contaminated terminal on a forward object, which W3E-R exists to catch). This is row 7.5(i)'s superseded lead-auxiliary terminal `'flat'`, seeded from the CONTROL path. The pre-7.5(i) gate did exactly that, warm-starting each permanent from the grown control, and 7.5(i) recorded it as a real defect: "a permanent shock seeded from the no-shock path kept the no-shock policy gap (L86A W3e 0.387)".
- The plant re-solves the T* permanent with `opt.leadterm = 'flat'` and `opt.guess` = the T* control.
- **The planted control FIRES iff max(plant 1, plant 2) ≥ 3e-3.** Both are reported.
- If plant 2's solve does not converge (relres ≥ 1e-10), it is reported as not solved and does not void the gate's other legs. The control then rests on plant 1 alone.
- On the record, plant 1 already fires (9.64e-03), so the record's token is unchanged.

**Bar for (a)** (fixed now): on the RX1 clone the planted control FIRES and the PF token reads WALLS MISS (W3e the standing miss), with every other leg as at the screen. Then land on `tools/rx_land.sh` (battery RXL1, every D-row read).
- **Kills:** any wall, any D0 row new and outside the slow-mode family, and the screen's other legs.
- **If plant 2 does not fire either,** (a) has failed: RX1 stays filed and this is reported.
