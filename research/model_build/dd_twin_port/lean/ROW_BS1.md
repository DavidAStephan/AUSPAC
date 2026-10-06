<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: f0d889d0778b (untouched) | repo-head: 79dee27b | written: 2026-09-11 -->
# ROW BS1 — SCOPE: INSULATED BELIEF STATES FOR THE PRESENT-VALUE LITERALS
Tag: BS1P (documentary; no MATLAB, no model file, no pin)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: research/model_build/dd_twin_port/ecb_ladder_2026-09-02/SCOPE_BELIEF_STATES_2026-09-11.md, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_BS1_evidence/bs1_check.py, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_BS1_evidence/bs1_check_output.txt
Snapshot: research/model_build/dd_twin_port/lean/snap_BS1/
## Object
M11/M12 located 3.2's `eps_g/RER` kill in the realised-for-belief substitution. This row asks whether that substitution
is 3.2's alone or the twin's standing construction, and scopes the change that removes it. Memo:
`SCOPE_BELIEF_STATES_2026-09-11.md`.
## Predictions (each checked against the code, never a summary)
| # | prediction; ⇒ what else would produce it |
|---|---|
| S1 | **every** production PV literal the twin ports or has tried to — `pv_i`, `pv_i_uip`, `pv_yh`, `pv_u_gap` — reads only `b_*(-1)` belief states plus foreign/price terms ⇒ a literal reading a live state would make the substitution production's own |
| S2 | the twin's two LANDED literals, `AU_PV_YH` and `AU_PV_U`, carry production's coefficients on the REALISED `AU_*` states (so the substitution is standing, not 3.2's) ⇒ belief states there would confine it to the FX chain |
| S3 | the JOINT model includes no belief-core law (`belief_core_eqns.inc` is compiled into the BLOCK models only) ⇒ an include there would mean belief states already exist to read |
## Controls — each with what would make it fire
- **C1** the S2 claim is checked as numbers, not names: `AU_PV_YH`'s coefficients equal production `pv_yh`'s slot for slot
  (bridges aside) — fires if the twin literal is not production's.  **C2** `grep -c belief_core_eqns` on the joint `.mod` = 0.
## Kill clauses
None as kills: documentary. Clause 4 in full.
## VERDICT — documentary (`BS1P`); evidence `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_BS1_evidence/bs1_check_output.txt` (checker v2)
| # | MET? + evidence |
|---|---|
| S1 | ⚠ **PARTIAL** — each literal has **11 belief slots**, all `b_*(-1)`; production also reads realised states beyond foreign/price: **`pv_yh` reads `yh_ratio_hat`, `pv_i` the anchor `ibar`**; all four read `piQ`, `pi_m`, `dln_pcom` (+ `i_us`, `pi_us_gap` in UIP) |
| S2 | **MET** — `AU_PV_YH` and `AU_PV_U`: **11 of 11 belief slots equal production's, SIGNED, to 1e-11**, on the twin's live states; the `b_g_gap` slot is the frozen VAREXO `AU_G_GAP`, the other ten are live variables |
| S3 | **MET, re-grounded** — no belief slot's joint LAW uses a `bc_*` belief parameter: the slots are the twin's live laws (`AU_I_GAP` the live Taylor rule, `AU_YHAT_NM` built from demand) |
**Controls.** C1 = S2 ✅ (checker **v2**: v1 compared ABSOLUTE values, counted a realised slot as a 12th belief slot, mis-read
`AU_DPCOM`'s `100*` bridge, and first read `pv_u_gap` as 0 terms — all found by the verifier or by me, all fixed). ⛔ **C2 COULD
NEVER FIRE as written:** `consumption_joint.mod` is written by `aggregate()`, so no include name can appear in it; S3 now
rests on each slot's law instead. **Clause line:** documentary; clause 4 clean. ⚖ **KEEP.**
**Settles.** ⭐⭐⭐ **The realised-for-belief substitution is the twin's STANDING construction** — the two LANDED literals carry
it (read live: `AU_HH_TARGET`, the wage equation) as well as the reverted 3.1/3.2 — so the fix touches landed rows. Memo §3:
**B1** production's **12** belief equations as prefixed states, read by nothing; **B2** the landed literals re-pointed;
then **3.2** (Phase 3's last revert, dry run first). Each is its own row with its own battery.
