# STAGE 1 — BASELINE VERIFICATION (driver `NEXT_SESSION_dd_twin_IRF_EQUIVALENCE.md` §3.1)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: fd1ba3158293ea70de260c09a5f3b1e51848f4df (git hash-object; sha256 d7168456… = the SEALED MANIFEST's) | repo-head: c81d1a27 (WORKING TREE DIRTY, deliberate — nothing committed) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

## §1 Anchors — both sides

| side | check | result |
|---|---|---|
| certified | `git hash-object dynare/au_pac.mod` | `81152876c356c591092d579de017fe671ace2b20` = driver stamp = `shock_battery_report.txt` "ANCHOR HOLDS : true" ✅ |
| twin | `shasum -a 256 dd_twin/model/consumption_joint.mod` | `d7168456d220…` = `frozen_parity_record/MANIFEST.txt` "twin model … sha256" ✅ — the sealed record is anchored to the CURRENT `.mod` |
| twin object | `twin_model_object.json` stamp `mod_sha1` vs `git hash-object` of the `.mod` | ⛔ **MISMATCH at session start** (`2e05680c…` stamped 07:02:59; the `.mod` was regenerated 07:43:42) — **F-1 below** |

## §2 Tokens — eleven sealed + two stage-1

`python3 dd_twin/aux/check_frozen_parity.py` → **Check W PASS** (11 verdict tokens byte-identical to the frozen copies; the MANIFEST reads `SEALED: yes`).
Stage-1 tokens read from the live reports, unchanged from §1.-138:
- `SHOCK BATTERY (6 shocks + 1 null port): TIER 1 STRUCTURAL MISS on 10 leg(s); TIER 2 PHASE MISS on 70; 82 of 83 TIER-3 COMPARATORS OUTSIDE BAND; 23 UNATTRIBUTED`
- `PHASE ATTRIBUTION: 20 of 25 LOCALISED (I 12 / H-up 2 / H-speed 3 / S 3); 5 MULTI-SOURCE; 0 OPEN`

## §3 Guards at their §1.-138 values

T PASS · U PASS (see F-2 — it read FAIL for the interval between the object refresh and the S02 correction, which is the guard working) · V PASS · W PASS · **X PASS (1 adjudicated EXPECTED)** — no regression, so no S-1 · Y PASS. Production-side: Check I PASS (40 claims, 4 twin-scoped), Check P PASS.

## §4 Findings — three, none a model edit

**F-1 ⚠⚠ THE TWIN MODEL OBJECT DESCRIBED THE PRE-P50 COMPILE.** `export_twin_model_object` ran at 07:02:59 (P49 vintage); P50 regenerated `consumption_joint.mod` at 07:43:42 and the battery recompiled it at 07:49, but nothing re-exported the object. Its content carried the P49 names (`b3_c`, `au_c_tw_y_live`, …) so a name-grep looked fresh, and Check X passed on it — but the stamp's freshness contract (`mod_sha1 matches ⇒ the object describes this .mod`) was violated. **Resolution:** re-exported (`matlab -batch "addpath('dd_twin/aux'); export_twin_model_object"`, tripwires passed because `driver.m` 07:49 ≥ `.mod` 07:43). Stamp now `fd1ba3158293…` = live. Check X re-run: PASS, unchanged. ⭑ Lesson for the seal protocol: **"re-seal" must include re-exporting the twin object** — the P48 §3 checklist does not list it. Proposed as an addition to the P48/P49 rule template (not edited here — those rules are closed).

**F-2 ⚠⚠ THE RDP QUOTED THE SUPERSEDED OBJECT'S DIMENSIONS.** Live object: **132 endo (82 declared + 50 aux) / 48 exo / 265 params**; `S02_overview.tex:359–360` said 131 / 49 / 264 (P49's numbers — P50's `AU_PIW_LIVE` law added one auxiliary and one parameter and the register entries §1.-137/§1.-138, `FIDELITY_COMPLETE.md` and `FINDINGS_P47_P48.md` all quote 131/82/48/264 as the post-P50 state). Both Check I and Check U fired the moment the object was fresh — **neither could fire before, because both read the object, and the object was the stale artefact.** Two guards consuming one stale producer is the Check 7/8 pattern CLAUDE.md records for `check_appendix_tables.py`. **Resolution:** S02 corrected to 132 / 50 / 265 (48 unchanged); `documentation/rdp/build.sh` rebuilt `main.pdf` (08:23); Checks I, U, P PASS. The three dated records quoting 131/264 are HISTORY (written of the object as it then read) and are left as written.

**F-3 ⚠ A STALE PARAMETER CLAIM INSIDE A SEALED GENERATOR — recorded, NOT edited.** `dd_twin/parity/monetary_irf.m:460` prints *"the host's DIRECT rate leg b2_c*i_gap(-1) (production b2_c = −0.0137) — not ported"*. `model_facts.py b2_c` → **0**, `au_pac.mod:3925` "CLOSED NEGATIVE 2026-08-18", and §1.-137 itself records *"b2_c NOT added (0, CLOSED NEG)"*. So the MISSING BLOCKS bullet names a channel production does not have. Check G would catch this if the line were newly added; it is not, and Checks T/U do not read parameter values inside report prose. `monetary_irf_report.txt` is one of the ELEVEN SEALED tokens' files, so the correction is a seal-cycle item (unseal → regenerate → re-freeze → re-seal), not a stage-1 edit. **Queued for the next seal cycle** (the first port session) — listed in the register entry.

## §5 Verdict

Stage 1 **DONE**: anchors hold on both sides, eleven sealed tokens + two stage-1 tokens at their §1.-138 values, six guards PASS, paper touched (S02 only) and rebuilt with production Checks I/P passing. The one artefact that moved (`twin_model_object.json`) is not a sealed token and now satisfies its own freshness contract.
