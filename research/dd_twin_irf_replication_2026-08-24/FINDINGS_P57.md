# FINDINGS P57 — STEP 1 under R3 (consumption income object + wage-bill leg, `AU_WB_L` re-centred): ✅ LANDED — every chain and PF wall green, P53's kill paid by one constant

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1 (P57): c2455da0f5f7… (full hash in p57_step/twin_model_object_p57.json) | repo-head: d1e7a1f3 | written: 2026-08-24, before P58 launched -->

Rule `DECISION_RULE_P57.md` (not edited after the run). Evidence `p57_step/` (26 files: every report,
the legs CSV, the twin object, all logs, `p57_code.patch` = the cumulative tree diff). **The tree is
NOT restored** (R3: steps are cumulative); nothing sealed touched; nothing committed.

⚠ The first launch ABORTED at `set_param_value('au_wb_l_launch')` — the call preceded
`dynare('consumption')`, so the parameter did not exist yet. Every token the step runner printed
was the STALE HEAD report (driver §3's trap, met again; the exporter's tripwire correctly read
UNREGENERATED). Fixed (the call moved after the compile) and relaunched; the abort log is preserved.

## §1 SCORED

| | prediction | outcome |
|---|---|---|
| P57-A chain walls | all as P53 | ✅ PILOT GATE ALL PASS; PARITY 2 ALL WALLS PASS (T4 restated 3.146e-04, T7 inside); PARITY 3 WALLS PASS; CUTOVER ALL WALLS PASS; PAC HOST / MINT / STEP 5 as sealed |
| P57-B monetary consumption −0.62 @Q10, **WALL P3 PASS** | | ✅ **−0.622216 % @Q10 vs certified −0.728 @Q10 — Q10 = Q10, WALL P3 true** (P53's number reproduced to 6 digits) |
| P57-C ⭑ PF PHASE-2 PASS | | ✅ **PASS, terminal fixed point 1.871e-11** — P53 read 201 iterations / `Inf` on the cold path; the re-centring constant is the whole fix |
| P57-D dims 136 / 48 / 268 | | ✅ endo 136 (aux 52), exo 48, param 268 |
| P57-E Check Z = the P52 pattern, every new DEFECT attributable to an unlanded block | | ✅ `DEFECT 15`: retired `eps_g`/C (+1.42 → **−0.79 @Q24**, cert −0.60 @Q13), `eps_s`/IH, `eps_ustar`/M; appeared `eps_s`/C (+1.74 @Q40), `eps_pibar_au`/M, `eps_wdr`/C, `eps_wdr`/IH — P52's four, on the shocks where the twin's policy-rate response is 4–6× production's (P52 §2). Attributed: **policy (P59) / pQ (P58)**. No DEFECT is attributable only to landed blocks |
| P57-F tokens | | ✅ all eleven battery tokens as sealed; `CONSUMPTION BLOCK: PORTED + MINTED` |

Token: `INSIDE 3; NEAR 12; UNPORTED 93 [mining 1, ib_nm 9, employment 15, housing 5, pQ 6, wages 4,
exports 12, imports 9, fiscal 10, policy 11, financial 8, consumption-remainder 3]; NULL 18; DEFECT 15`.
PARITY 1 inflation peak −0.0243 @Q22 (the price block is still native at this step).

## §2 WHAT IT MEANS

The consumption income object is **landed and live**: production's `c_hat` income base (private
potential net of government own-production) and its host wage-bill leg at 0.18, with the phase
closure P52 predicted. The re-centring of `AU_WB_L` is a constant with no economics and pays P53's K1
in full — recorded as the general fix for the §1.-88 / P53 class (*a level auxiliary with a zero cold
init kicks its host*): declare the level as a deviation from its launch value.
