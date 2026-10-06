# FINDINGS — RULING R4 applied: the excuses removed, measured on their own

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 0300e7bc978c01d13b14fa610c7af2036f382544 (UNCHANGED by this pass) | repo-head: 787e3e89 | written: 2026-08-24 -->

Rule `RULING_R4_DELEGATED.md`. **No model file was touched by this pass** — `git hash-object
dd_twin/model/consumption_joint.mod` is unchanged at `0300e7bc978c…`, so every number below is the
effect of REMOVING EXCUSES and nothing else. That separation was pre-registered in the ruling's own
closing clause and is why the battery was re-run before P65 rather than after.

## §1 THE MEASUREMENT

| | before (P64) | after the ruling | move |
|---|---|---|---|
| **DEFECT** | 18 | **34** | **+16** |
| ATTRIBUTED-UNPORTED | 85 | 69 | −16 |
| INSIDE / NEAR / NULL | 8 / 17 / 18 | 8 / 17 / 18 | unchanged |

Per block: `policy` **13 → 2**, `exports` 11 → 4, `imports` 8 → 5, `mining` 1 → 0,
`consumption-remainder` 2 → 1, **`supply` 0 → 7 (new on the ratchet)**; `ib_nm` 6, `employment` 13,
`housing` 6, `pQ` 4, `wages` 2, `fiscal` 11, `financial` 8 unchanged.

**Sixteen legs were being excused on grounds that no longer existed.** Every one of them is now a
visible DEFECT with no licence, which is the point: under the principal's criterion — *match
production's IRFs in the twin* — an excuse that no longer holds does not make the twin match, it
hides a live gap and removes the pressure to close it.

The single largest contributor is **RULING 3, the C-3 withdrawal**: `policy` fell 13 → 2 because
`UP-policy-pibar` had been licensing tiers 2,3 on *every* `eps_pibar_au` leg on a premise §1.-142(4)
measured FALSE. `eps_pibar_au` already carried 9 of the 18 DEFECTs *while half-excused*; it is now
fully visible, and P67A/P67 are the steps that must close it.

⭑ **`supply` appearing at 7 is R4 §1.2 confirming itself.** The ledger's `UP-supply` /
`UP-supply-wdr` rows were always there; with the narrowed policy and trade licences, seven legs now
route to a block **R3 §5 had no step for**. That is the coverage gap, measured rather than argued.

## §2 CHECK L, BUILT AND RUN — and it found more than the hand pass did

`dd_twin/aux/check_ledger_freshness.py` (**Check L**) parses each ledger row's cited `A vs B`
numbers and resolves them against the compiled twin. First run: **five** rows licensing on paid
grounds — `UP-mining`, `UP-employment`, `UP-housing`, `UP-pQ`, `UP-exports`. **Two of those
(`UP-employment`, `UP-pQ`) the hand pass that wrote R4 had missed**, which is the argument for the
guard in one line. Both negative controls fire. After the restatements: **PASS**.
Its stated limit holds and is unchanged: `UP-imports` and `UP-policy` cited "speeds" with no number,
so Check L could not see them — they were caught by hand and the limit is documented in the script.

## §3 WHAT WAS NOT DONE, DELIBERATELY

- **`equivalence_pin.txt` was NOT moved**, R3 §2 unchanged. `supply`'s 7 is recorded here, not
  written into the ratchet: the pin's purpose is to stop a better-looking number being written off
  an intermediate step, and it stays frozen to final acceptance. Check Z therefore FAILS at 34
  against its pinned 14 — **expected, and not a gate** under R3 §2/R4.
- **No wall, band, tolerance or cap moved.** Every edit removed or narrowed an excuse.
- **Nine ledger rows were RESTATED, not deleted** — a deleted row loses the record of why it
  existed. One (`UP-policy-pibar`) carries the new status **WITHDRAWN**, which licenses nothing.

## §4 THE BASELINE FOR EVERY LATER STEP

**`DEFECT 34` on twin `0300e7bc978c…` is the baseline P65 and everything after it is scored
against.** Comparing a later count to P64's 18 would credit a port with the ruling's effect.
