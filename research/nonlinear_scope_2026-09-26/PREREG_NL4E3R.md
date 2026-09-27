<!-- model-sha1: 491d626c3d1793957fd89de87336d2afd63d48fe | repo-head: 0725343 | written: 2026-09-27, BEFORE any E3r build | register §1.-657 (R118) -->
# Pre-registration: NL4-E3r (E3 re-specified under R118) on the record L162A

**Governing documents.**
- `specs/SPEC_NL4-E3_E4.md` §E3 and its amendment (the `fin()` convention in C-E3), unchanged apart from C-PV. §3.6 HY-S is kept **and** the wave-1 C-HY is added (gate 4);
- R114 (real launch shares);
- R118 (this re-spec).

**Build.** `apply_NL4E3.py`, unchanged. Dry-run on a scratch copy of L162A: every anchor applies once, and the changed lines of `supply.m`, `supply.mod` and `build_dbase.m` are **identical, line for line (117 = 117), to the first E3 build** (`evidence_E3/nl4_e3.patch`). The helper `ydom_launch_shares.m` is new, as before.

## What R118 changes, and only this
**C-PV** was "every `h_pac_*` and every LIVE block's inc byte-identical; an `h_pac_*` move is a STOP and a re-spec". The first build STOPPED on it (§1.-653): dwelling, wages and employment re-estimated their speeds on the histories E3 moves, and dwelling's h_pac re-minted. **E3's premise that nothing is re-estimated was false.** R101(c) *requires* the re-estimation, and the clause's own remedy was "re-spec". New C-PV (`cpv_e3r.py`, self-test: all five negative controls fire):
- **supply:** the only change allowed is the addition of the 8 `au_ldsh_*` launch shares.
- **dwelling, wages, employment:** only the tree's own `<- ESTIMATED` coefficients may move (the block reports: `au_ih_pac_L1`; `au_w_pac_L1`; `au_n_pac_L1` and `au_n_dy`). So may their identity complements (wages.m:329: `au_w_anchor = au_w_prod_sr = 1 − au_w_pac_L1`, asserted to 1e-14) and that host's own `h_pac_<h>_*` / `pac_<h>_*` (growth-neutrality) re-mints. Every move is printed and disclosed. **Any other parameter moving in a host block is a STOP**, for example the ported EC speeds `au_ecm_pac_ih/w/n`, including the closed `lambda_rw_lvl` = `au_ecm_pac_w`. The list is read off the tree: the block reports' ESTIMATED markers and wages.m's derivation. It is **wider than R118's literal three speeds by `au_n_dy`** (co-estimated in employment's own NLS), the wages complements and the GN re-mints. That extension is stated here explicitly. Every name the first build moved is inside it (`evidence_E3/pv_diff_*.txt`). No magnitude bar is set: the first build's numbers are known, so any bar chosen now would be fitted to them.
- **every other block:** byte-identical. A parameter added or removed outside supply's 8 shares is a STOP.
- Snapshot: `evidence_E3r/pre/` (13 blocks, taken on L162A). A block present in `pre/` but missing from the tree is a STOP.
- **Negative controls** (`cpv_e3r.py --selftest`; each fires): a move in an untouched block; an extra supply parameter; **the closed `au_ecm_pac_w` moving in wages** (the verifier's case); a deleted block; `au_w_anchor` breaking its identity.

## Per-row gates (a failed gate STOPS the row and reverts it)
1. Apply, then the pilot, judged by its log (0 `PILOT: ABORTED`, PILOT GATE ALL PASS).
2. Check H PASS; C-E3 (i)–(iii) as the spec prints them. **Disclosed:** C-E3 (iii) K-ID is tautological, because `YNM_ID` and `YNM_A` are the same call with the same arguments, a defect carried from the first build. (i) and arm L can fail, so the row keeps controls that can be seen to fail. Check T PASS. If Check T fires on the fiscal "share the coefficient" sentence, apply the spec's F2-class `[superseded] NL4-E3` mark, which the spec lists as a hand act.
3. **C-PV (R118) PASS.**
4. **HY-S** (spec §3.6: `LR_REGIMES=HY LR_ARMS=eps_pop_bar_B`) **and C-HY** (`LR_REGIMES=MCE,HY LR_ARMS=eps_c`): the HY reference is true in both.
4b. **C-Q1** (spec §3.7 = P6): `nl_baseline_snap` (`NL_TAG=E3r`, `NL_REF=E3rpre`, the L162A no-shock taken before the build). The bounds: GDP ≤ 0.02 %, u-gap ≤ 0.01 pp, rate ≤ 2 bp, terminal |ΔY_GAP| ≤ 2e-4, **Q1 |ΔYER| ≤ 0.005 %**. A breach is a STOP (clause 4). Signs are measured disclosures.
4c. **C-W3** (spec §3.8; disclosure only): the gate's per-host δg energies E(M)/E(L1)/E(L2) before (L162A) and after, printed as ε = E_after/E_before − 1 per window.
5. The 16-arm mini: 0 new kill-class rows under R75/R96/R99 (`mini_score.py`), every arm solves.
6. **pf_phase2 PASS**, then **gates-only: ALL WALLS PASS, W3E-R every host PASS.** pf_phase2 is new per row, the lesson of L161A (§1.-655).

## Predictions (stated before the build)
- **W3E-R HH_COR:** within +7.8e-4 of the record's 0.98825 [I; E3's R0-indicative C-W3 bound]. The margin is now 0.0046, so a FAIL is not expected; if one occurs it is not re-read. Other hosts within ±1e-3 [I].
- **C-PV:** the same three host blocks move [I]. Their sizes are not predicted, because the tree is now L162A, not the first build's.
- **Coverage:** `yhat_dom`/`yhat_nm` PORT → PARTIAL (COVERAGE 154 → 152) at landing, handed over as the principal's command.

## Kill clauses
As SPEC §4 clauses 1–3 and 5, verbatim, **including clause 3's R8 block and the §1.-299 clause-3(b) refinement as quoted there** (SPEC_NL4-E3_E4.md:206-222). Clause 4 reads "Any §3 control fails → STOP". Its h_pac sentence is replaced by the C-PV rule above: an h_pac move in dwelling, wages or employment is disclosed, and anywhere else it is a STOP. The phase battery that scores E3r is the wave-2 battery after E4a/E4b, unless a per-row gate fails first.
