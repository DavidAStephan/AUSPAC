<!-- model-sha1: 98161965063a4ef5451c9ec98aa4ad6a2fceed04 | repo-head: da2b7e99 | written: 2026-10-23 -->
# PREREG SP.H2aR2 — the business-investment and import deflator histories on data, re-tested (RULING R323, register §1.-979)

Written 2026-10-23 before any run. R282/R283 (§1.-919, 10-19) parked audit H2's IB and M items: SP.H2a-R (both families on data, relative prices
net of deterministic trends) failed W3e under witness v1 (0.088, consumption host; and the dwelling host's ρ test, ρ2 = 1.000), and R282's IB-only
variant failed it (0.048). The same day R286/R287 replaced the witness with v2 (the move as a fraction of each host's PEAK envelope, bar 1e-2,
truncation control at T* − 60). Neither variant was ever scored under v2, and the history has moved since (SP.H5, SP.M5, SP.M8, SP.LA1, SP.L4).

## The build
`apply_SP_H2aR2.py` = `apply_SP_H2aR.py` re-based (one anchor moved: the financial.mod varexo list grew AU_PCOM_AUD_BAR/EQ at SP.H5); with it
`apply_SP_H2a.py --overlay-only --families IB,M` (the data overlays). Variant **A** both families; variant **B** `--ib-only` (R282's). On the clone at
the record (98161965063a), `tools/sp_h2ar2_clone.sh`: A first; B only if A fails the screen's W3e.

## Bars (fixed now; the control measured on the record's pf_gates report)
- Pilot ALL PASS (a PILOT: ABORTED is a STOP); C1: varexo added exactly {AU_RPK_TR} (B) or {AU_RPK_TR, AU_RPM_NE_TR, AU_RPM_E_TR} (A), nothing removed.
- **The row screen (R284)**, whose S6 runs pf_gates: **W3e true** — witness v2 < 1e-2 (record 4.86e-3, consumption host; truncation control 0.175
  fires) and every host's ρ test as coded. A W3e false is a KILL of that variant.
- REPORTED (no bar): the user-cost estimates (au_rkb_i10y, au_rkb_ar_L1; record 0.068 / 0.891), the import target constant and speeds (record
  0.0249 / 0.145), YUP (record −0.05908), the trend slopes removed, the R0 critical-response panel and the R0 LR mini rows against lr_pin's R0 rows
  (the lesson of §1.-969: every printed FAIL row compared before the screen is passed).
- A variant that passes the screen is brought to the principal with its numbers before any live chain (it lands only with a landing battery).
No outcome is predicted.

## Result (2026-10-23; register §1.-980) — evidence/sp_h2ar2/clone_A, clone_B — BOTH VARIANTS KILLED on W3e (the bar fixed above)
| | A (IB + M) | B (IB only) | record |
|---|---|---|---|
| pilot / C1 / Check H | ALL PASS / PASS / PASS | ALL PASS / PASS / PASS | |
| **W3e witness v2** (bar 1e-2) | **2.19e-2, VOID** | **2.15e-2, VOID** | 4.86e-3 |
| truncation control | 0.355 fires | 0.174 fires | 0.175 fires |
| failing host | AU_HH_COR (consumption) | AU_HH_COR | — |
| user cost a_i (t) / ρ | 0.046 (2.63) / 0.899 | 0.046 (2.63) / 0.899 | 0.068 (3.88) / 0.891 |
| imports EC / L1 | 0.048 / 0.0804 ported (t 1.56 / 1.91) | 0.0249 / 0.145 (R89) | 0.0249 / 0.145 |
| YUP | −0.152 | −0.057 | −0.059 |
| relative-price trends removed | RPK −0.419 %/q; RPM_NE −0.0053, RPM_E +0.0067 /q | RPK −0.419 %/q | |
Reported: A's R0 panel flips the inflation-target shock's real exchange rate (+0.124 → −0.107) and the population and appreciation CPI/consumption
signs; B's panel moves only magnitudes; the R0 LR mini rows are the record's open family (A fewer, B the same four). The failure is the same host
as on 10-19 (consumption), now under witness v2: the consumption host's deep-tail envelope moves 2.2 % of its peak between T* and T* + 60 (bar 1 %).
Nothing reached the live tree; the clone is back at the record.

## Addendum A — SP.H2aR3, the Tier 0 diagnosis (RULING R324, register §1.-981), written before any run
On the clone, variant B (IB only) re-applied, piloted and recalibrated as in the screen; its compiled `consumption_joint.mod` saved. **C0:** export +
`run_pf_gates_only.m` on B reproduces the screen's witness v2 2.15e-2 (to 10 %; else the switch runs are not comparable and stop). Then SWITCHES, each
alone on B: a GROUP of B's compiled parameters set back to the record's values (text substitution in the clone's `consumption_joint.mod`; B's data
history, launch and calibration kept), then export + pf_gates only: **S-all** every parameter whose value differs (isolates the HISTORY / launch
channel from the parameter channel); **S-rkb** the user-cost family `au_rkb_*`; **S-hpac** the minted PAC expectation vectors `h_pac_*` and
`*growth_neutrality*`; **S-rest** the remaining differing parameters. Read-out per switch: the witness v2 and the consumption host's v2. Line (set
now): a switch that brings the witness below 1e-2 names the channel; if S-all does not, the channel is the data history / launch state itself. No
outcome predicted; nothing is applied to the live tree.

## Addendum B — the switch runs were VOID; re-run design (21:50, before the re-run)
Run 1 (`evidence/sp_h2ar3/diag.log`): **C0 valid** (witness v2 2.146e-2, reproducing the screen). The four switches are VOID: each edited the clone's
`consumption_joint.mod` without recompiling, `export_auspac_model_object.m:50` refused (STALE BUILD), pf_gates never ran, and each "result" is a copy of
C0's report (the stale-report trap). **The parameter diff (record vs B) is exactly the six user-cost parameters `au_rkb_*`** (i10y 0.068 → 0.046, ar
0.891 → 0.899 and the four derived legs); no PAC vector or other parameter differs. So two complementary switches split the channel: **S1** = B's
history/launch with the record's six; **S2** = the record's history/launch with B's six. Each: edit, RECOMPILE (dynare consumption_joint), export,
pf_gates; the report is accepted only if written after the switch (mtime) and carries its W3e line. Line: S1 passes and S2 fails ⇒ the user-cost
re-estimate carries it; S1 fails and S2 passes ⇒ the history/launch carries it; both fail or both pass ⇒ reported as such.

## Result of Addendum B (2026-10-23 22:41; register §1.-982) — evidence/sp_h2ar3/diag2.log, pf_gates_S1.txt, pf_gates_S2.txt
Both rebuilds reproduced exactly (B f23714b61b18; the record 98161965063a). Each report written after its switch (mtime checked).
| | history / launch | au_rkb_* (6) | witness v2 (bar 1e-2) | W3e |
|---|---|---|---|---|
| record | record | record | 4.86e-3 | true |
| B (C0) | IB on data | B's (i10y 0.046) | 2.15e-2 | false |
| **S1** | IB on data | record's | **1.53e-2** | **false** |
| **S2** | record | B's | **5.69e-3** | **true** |
**Reading by the line:** S1 fails and S2 passes ⇒ **the business-investment deflator HISTORY / LAUNCH STATE carries the W3e failure**; the re-estimated
user cost adds to it (1.53e-2 → 2.15e-2) but cannot break the wall on its own (4.86e-3 → 5.69e-3). The failing host is consumption throughout.

## Addendum C — RULING R325 (register §1.-983): two history switches, written before the run
`apply_SP_H2aR2.py --ib-only --trend {launch|none}` (a diagnostic option; `first` is the 10-19 build). **S3** the relative-price-of-capital trend term
re-anchored to ZERO AT THE LAUNCH quarter (the history keeps the trend's shape; the launch value of AU_RP_K is then the data's, as the record's law-based
history launches it); **S4** the IB data with NO trend term (AU_RPK_TR ≡ 0, kept as a varexo so C1 is unchanged). Each: rebuild (apply, pilot,
recalibration), pf_gates with its OWN re-estimated user cost ("o"), then with the record's six au_rkb_* ("r", S1's protocol), each recompiled and
freshness-checked. Read-out per run: witness v2, the consumption host's v2, W3e; the re-estimated au_rkb_i10y. Line: a variant whose "o" run passes
W3e is a row candidate brought to the principal; "r" passing alone says the launch convention fixes the history channel but the estimate still breaks it.

## Result of Addendum C (2026-10-24 07:02; register §1.-984) — evidence/sp_h2ar3/diag3.log
| run | IB history | user cost (au_rkb_*) | witness v2 (bar 1e-2) | W3e |
|---|---|---|---|---|
| S1 (Addendum B) | data, trend zero at 1993 (−55.4 at launch, held) | record's | 1.53e-2 | false |
| **S4-r** | **data, NO trend term** | **record's** (0.068 / 0.891) | **5.21e-3** | **true** |
| S4-o | data, no trend | its own: a_i **−0.023** (wrong-signed), ρ 0.928 | 3.15e-2 | false |
| S3 | data, trend zero at the LAUNCH | — | **VOID** | — |
**S3 is VOID:** its pilot ABORTED at the block's own control C3 (`financial.m:122`, "the re-centred AU_RP_K is not 0 at the family launch") — and the
chain's pilot check read the RECORD's `pilot_gate_report.txt`, restored by the clone reset, so it went on and scored the record (blob 98161965063a; the
"estimates" are the record's to every digit). A defect of `sp_h2ar3_diag3.sh` (it must grep the pilot LOG for PILOT: ABORTED, as the clone chains do),
recorded here; nothing was concluded from S3. S4-r and S1 compile to the SAME `.mod` (blob 6c83b5fbcaba) and differ only in the AU_RPK_TR path, so the
history channel is the trend term held at its launch level; without that term the data history passes W3e when the user cost is held at the record's
coefficients, and fails when they are re-estimated on the raw relative price (the long-rate leg turns wrong-signed, the 10-19 bending).
