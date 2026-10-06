<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: f0d889d0778b (UNCHANGED — no model edit) | repo-head: a678a4a3 | written: 2026-09-11 -->
# ROW W1.2 — WHAT IS `FX_Q1_POS_PIN` A NUMBER OF? (TWIN-INTERNAL ONLY)
Tag: W12P (probe-only: no `.done`, no battery owed; no stage on the tree)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: dd_twin/probes/w12_fxq1_probe.m, dd_twin/probes/run_w12_fxq1_probe.m, dd_twin/probes/w12_fxq1_probe_report_LIVE.txt
Snapshot: research/model_build/dd_twin_port/lean/snap_W1.2/
## Object
⛔ **§1.-368's cross-model question is CLOSED PREMISE FALSE and stays closed: the probe reads NO production
number.** The question left standing is twin-internal: on the monetary shock, what does the twin's Q1 FX
response consist of, and is `FX_Q1_POS_PIN`'s R0 row (`aux/fx_q1_pos_pin.txt`, −4.124619347179e-02) set on
ported structure or on a shortcut? Live equation (`consumption_joint.mod:2112`): `AU_S_GAP = au_s_rho·S(-1)
− au_s_uip·AU_I10Y_GAP − au_s_tot·(PCOM_L − PCOM_BAR) + au_s_pi·(PI_GAP − PI_US_GAP)`, and
`AU_I10Y_GAP = au_i10y_i0·I + au_i10y_i1·I(-1)` (`:2109`; the handover's "no lead" correction holds).
**Provenance, read from the build scripts, not the report prose:** `au_s_uip` = 0.3400 is **CALIBRATED** to
the twin's own P64 estimate (`financial.m:690-705`; today's free estimate t −1.33); `au_i10y_i0` = 0.4854 is
**DERIVED** — the 40-quarter expectations-hypothesis weight of the twin's own perceived policy AR(2)
(`financial.m:168-183`). Neither is production's (`pv_i`, `alpha_s_uip` — T10's finding).
## Predictions
| # | prediction (band); ⇒ what else would produce it |
|---|---|
| F1 | **C1** the decomposition is complete: max\|ΔS − Σ terms\| and max\|ΔI10 − (i0·ΔI + i1·ΔI(-1))\| **≤ 1e-10** ⇒ larger means the compiled equation carries a term the probe does not list |
| F2 | ⭐ Q1: **−au_s_uip·au_i10y_i0·ΔI(1)** carries **99.0–100.1 %** of ΔS(1). Arithmetic, before the run: −0.34004 × 0.48541 × 0.25 = **−0.041263** against the pin's −0.041246 — the ≈0.04 % gap is `au_s_pi = 0.01` × Q1 inflation ⇒ a smaller share means another contemporaneous FX channel exists at Q1 |
| F3 | ΔS(1) reproduces the parsed R0 pin row to **≤ 1e-6 relative** ⇒ otherwise the probe and `monetary_irf.m` measure different objects and F2 says nothing about the pin |
| F4 | from Q2 the **lag term** (ρ = 0.775) takes a growing share and the 10y term decays with ΔI; the 10y share at Q2 **≥ 50 %** |
## What the verdict can license, fixed before the run
If F2 holds, the pin is **set on the shortcut**: one term, a calibrated coefficient times a derived weight,
no ported UIP structure under it. ⛔ **That alone licenses no re-pin.** W2.3 then asks whether R17 reaches
`3.2`: R17 (`EMPLOYMENT_FIRST §5(2)`) is *"the first `fx_q1_pos` re-pin after a **lagged-10y** stage"*; `3.2`
replaces the FX equation's UIP term and does **not** lag the 10y ⇒ **R17 does not reach 3.2 and stays unspent**
(the workflow: *"do not stretch it"*).
## Controls
**C1** as F1. **C2** the pin value is PARSED from its file (exactly one live R0 row), never typed.
## Kill clauses
None as kills: no model file edited. Clause 4 in full.

## VERDICT — probe-only (`W12P`); every number is `w12_fxq1_probe_report_LIVE.txt`'s own line
| # | MET? + evidence |
|---|---|
| F1 | **MET** — max\|ΔS − Σ terms\| **1.206e-16**, max\|ΔI10 − (i0·ΔI + i1·ΔI(-1))\| **5.253e-17** ⇒ the compiled equations carry exactly the listed terms |
| F2 | ⭐ **MET** — Q1: −au_s_uip·au_i10y_i0·ΔI(1) = **−4.126381e-02 = 100.0427 %** of ΔS(1) = −4.124619e-02; the only other non-zero term is `+au_s_pi·ΔPI_GAP` **+1.76e-05** (−0.04 %); lag, ToT and US-inflation terms **exactly 0** |
| F3 | **MET** — ΔS(1) −4.124619347311e-02 vs the **parsed** R0 pin row −4.124619347179e-02: ratio 1.00000000, \|diff\| **1.3e-12** ⇒ the probe measures the pinned object |
| F4 | **MET** — from Q2 the lag term (ρ 0.775) takes over: the 10y share falls 55.2 % → 40.4 % → 33.1 % … **21.6 % @Q8** |
**Controls.** C1 as F1 · C2 the pin value parsed from its file, exactly one live R0 row. **Clause line:** no model
file edited; clause 4 clean. ⚖ **LAND (measurement).**
**Settles:** (1) ⭐⭐⭐ **`FX_Q1_POS_PIN`'s R0 row IS ONE TERM — THE SHORTCUT** (R0, and PF, whose equations are identical; ⚠ HY's `AU_I10Y_GAP` is a 40-quarter FORWARD average, and its pin row is 0.838 of R0's, so HY is not this object). It is the product of a coefficient
**calibrated** to the twin's own P64 estimate (unidentified today, t −1.33) and an expectations-hypothesis weight
**derived** from the twin's own perceived policy rule; no ported UIP structure is under it (`pv_i`, `alpha_s_uip`
— T10). ⇒ any stage that ports production's UIP object **must** move this number: the ratchet protects the shortcut,
not production. (2) ⛔ **THAT LICENSES NO RE-PIN (W2.3).** R17 covers *"the first `fx_q1_pos` re-pin after a
**lagged-10y** stage"*; its candidate note (`ADJUDICATION_3_1_3_2_3_3_L35B.md:139`) said "rows 3.1/3.2" because they were
built as ONE joint stage carrying 3.1's lagged 10y. **3.2 SOLO lags nothing** — its UIP leg reads the PV, and the lagged
rlong leg is 3.3's ⇒ **R17 does not reach 3.2 solo and stays unspent.** A re-pin for 3.2 is a principal's ruling, filed with this measurement as its ground.
