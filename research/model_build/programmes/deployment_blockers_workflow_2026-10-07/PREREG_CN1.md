<!-- model-sha1: 77c2f1ad926877221eadcebe3f44e65c5fc63d2f (DW1 landing in progress; CN1 builds on whatever lands) | written: 2026-10-10, BEFORE any CN1 run -->
# PREREG CN1 — Australian-dollar commodity income in gap form (the numeraire filing of R204; scope `research/model_build/commodity_numeraire_2026-10-10/SCOPE.md`)

## The problem (stated)

In simulation `AU_PCOM_L` is a foreign-currency world price. Fuel, oil, the mining deflator and tradables CPI add `AU_E_L` to it. The
three AUD income objects read it with **no conversion**:
- mining cash flow `AU_CF_IBM_GAP = (1-s_rent)·AU_PCOM_L`, which drives the mining PAC target;
- foreign-owned outward income `AU_INC_OUT_GAP`, which drives NFA and the current account;
- `AU_GNI_GAP`, reporting only.

So an appreciation leaves AUD mining revenue untouched. The ported slopes on these objects were estimated in the reference on the
A$-denominated index (US$ price × the bilateral rate).

## The candidate (one specification, gap form; the SCOPE's option 2 without a history rebuild)

In the three objects, `AU_PCOM_L` becomes `AU_PCOM_L + au_cnx_on*(AU_E_L - X_AU_EREF)/100`. `AU_E_L` is in percent with up meaning
depreciation, hence the visible /100 bridge to the fraction-class log price.

`X_AU_EREF` is the reference exchange-rate path:
- **On history** it is `AU_E_L` itself, so the term is zero there and no inverted residual or estimate moves.
- **On the projection** it is the no-shock path from the baseline's all-gap-terms-off simulation, which DW1 generalised. The term is
  zero on the no-shock path, so C-Q1 = 0 by construction.

A shock's exchange-rate deviation therefore converts the world commodity price into AUD. Gate `au_cnx_on` = 1. The history numeraire
itself (the A$ index in `AU_PCOM_L`) is NOT rebuilt here. It stays filed, and only the launch constants read it.

## Statistics, fixed now

- **Construction (STOP):** C-Q1 = max |candidate − record| on the R0 no-shock path, Q1–Q200, for GDP, mining investment,
  consumption and the u-gap: ≤ 1e-6.
- **Purpose:** on the class arm `eps_s` (10 % appreciation; `ir_probe class:eps_s`, scale −9.5313587, the DB5.6 convention), R0,
  the statistic is mean over h1..h12 of 100·dlog AU_IB_M (mining investment), shocked minus no-shock.
  - **Control:** the record's value, MEASURED BEFORE THE BUILD.
  - **Bar rule (set now, applied to the control's number before building):** if the control is ≥ 0, the bar is "candidate < 0". If
    the control is < 0, the bar is "candidate ≤ control − |0.25·(1−s_rent)·ΔE(h1)/100·100·au_ibm_cf_load|", a quarter of the
    construction-implied cash-flow drop passed into the target. The bar is written into this file with the control's value before
    the clone build.
- **Side 1:** on `eps_tot_perm`, mining investment's peak keeps its sign (positive), and GDP's sign is unchanged.
- **Side 2:** on `eps_s`, GDP's trough keeps its sign and stays inside its class band (−1.42..−0.3).
- **Side 3 (battery):** no new D0 failure, no D3 loss, D5 PASS. These are the landing battery's own clauses.
- **Not predicted:** the size (predict nothing from one equation).

## Control measured and bar written (2026-10-10, BEFORE the build)

- **The control** on the DW1 record (blob 56c8b9d48061; `ir_probe class:eps_s`, scale −9.5313587, R0; dump
  `evidence/probe/recdw1_eps_s`): the mining-investment statistic (mean h1..h12 of 100·dlog AU_IB_M) is exactly **0.0000**.
  AU_CF_IBM_GAP's deviation is 0 at every quarter, while AU_E_L moves −6.98 % at h1. The appreciation reaches mining
  investment through no channel at all.
- **The bar** (rule: the control ≥ 0, so the bar is "candidate < 0") is the candidate's mean h1..h12 < 0, strictly. The construction
  check is also fixed now: the candidate's AU_CF_IBM_GAP deviation at h1 equals (1 − 0.5)·ΔAU_E_L(h1)/100 to 1e-9.

## v1 STOPPED (2026-10-10 15:10) — a specification error, found by the live mini; v2 written before any v2 run

- **What failed.** v1 converted with the NOMINAL rate `AU_E_L`. The clone read passed (C-Q1 0, construction exact, purpose −1.62 %,
  sides held), but that chain ran no long-run probe.
- **What the live mini showed.** LR4 (permanent inflation-target shift) failed in R0 and HY: the RER is −0.176 at Q(T), business
  investment −0.107, GDP −0.054 and AU_KB_NM +0.087. Before v1 the only failing row was R203's owned MCE AU_KB_NM.
- **Why.** `AU_PCOM_L` is a REAL commodity price (the reference: "observed real price"). A target shift moves the nominal rate
  permanently, so v1 manufactured a permanent real-income change. The landing battery would have scored this as a new D0 failure,
  so the chain was stopped before its verdict, the live tree reverted to the DW1 record (blob 56c8b9d48061), and the logs were kept
  under `evidence/cn1/stopped_v1_nominal/`.
- **v2 (the candidate from here on).** Convert with the model's REAL exchange rate, the log level `AU_S_GAP + AU_S_BAR` (percent;
  up = depreciation): `AU_PCOM_L + au_cnx_on*(AU_S_GAP + AU_S_BAR - X_AU_SREF)/100`. The real AUD commodity price is the real world
  price times the real exchange rate. `X_AU_SREF` is the same gap-form reference, filled from the all-gap-terms-off simulation, with
  `AU_S_GAP + AU_S_BAR` as its history.
- **Statistics:** unchanged. The control is the same, 0.0000, and the bar is "candidate < 0". The construction check becomes
  dCF(h1) = 0.5·(ΔS_GAP + ΔS_BAR)(h1)/100.
- **New in the clone chain:** the mini (`run_mini.sh`) runs in the clone before any live step. A new LR failure there (any row other
  than R203's owned MCE AU_KB_NM) is a STOP.

## v2 KILLED (CN1L1, §1.-785); v3 written before any v3 run (2026-10-10)

- **What killed v2.** Its D0 kills all lie on the NFA/RER path of a temporary inflation shock, and the outward-income leg is what
  feeds RER swings into the slowly-reverting NFA stock. It also failed D5 PF walls W2 and W3e, and two cells moved beyond 2× their
  band edge.
- **v3 (the candidate from here on).** It converts ONLY the mining cash flow, `AU_CF_IBM_GAP`, with v2's real-exchange-rate gap term.
  Outward income and GNI stay on the world price. The statistics are unchanged: the control is 0.0000, the bar "candidate < 0", and
  the construction check and sides as v2.
- **The v3 clone chain runs the whole landing battery IN THE CLONE** (`run_step_fast.sh CN1C3`) after the mini. A KILL there stops
  the row before the live tree is touched.

## v3 KILLED (clone, PF wall W2; §1.-786) — CN1 PARKED

v3's purpose held: −2.47 % against a control of 0. But PF wall W2 failed: PE_MCE_AU_IB_M's late/peak ratio is 0.025 against a wall
of 0.01. Every version passes the real exchange rate's slow late-horizon reversion into a host. CN1 is parked on that prerequisite.

## v4 = v3 RE-ATTEMPTED ON THE RECORD RIBL1 (row RI.C, programme RI; written 2026-10-11 BEFORE any v4 run)

<!-- model-sha1: 56c8b9d48061c84f53dbf2abc77d57aa986effd7 (R0 joint unchanged by RI.B) | forward builder: build_joint_mce.m with ROW RI.B -->
**Why now.** CN1 was parked on the real exchange rate's late-horizon tail (§1.-786). RI.B (§1.-790/-793) measured that tail in the
forward regimes as the UIP present value's slow anchor and removed it: under W2's transitory +100 bp the RER's late/peak ratio is now
2.5e-3 (was 4.8e-2). The build is v3 exactly (`staged/apply_commodity_aud_income.m`, `apply_CN1.py`): only `AU_CF_IBM_GAP` is converted,
by the real-exchange-rate gap term, in gap form against the all-terms-off reference.

**Unchanged from v3:** the statistic (eps_s mining investment, R0, 100·dlog AU_IB_M at its peak over Q1–Q40, the class eps_s arm); the
control (exactly 0.0000 on the record: R0 is byte-identical to the DW1 record, where it was measured) and the bar (**candidate < 0**);
C-Q1 = 0 by construction; the sides (eps_tot_perm mining sign kept; eps_s GDP inside its band).

**Side test made explicit (v3's kill):** PF wall W2 in the clone battery — every walled PE state's late/peak ≤ 1e-2, `PE_MCE_AU_IB_M`
included (v3: 2.49e-2). Not predicted: whether W2 now holds for the mining state (the RER tail is gone, but the mining host has its own
dynamics); the LR rows and every other D-row are read in full. Battery tag CN1C4 (clone), then the live chain only on NO KILL.
