<!-- model-sha1: 491d626c3d1793957fd89de87336d2afd63d48fe | repo-head: a321f05d | written: 2026-09-27, BEFORE any E4b build | rulings R120, R129 | register 1.-664 -->
# Pre-registration: NL4-E4b (the CPI aggregate `AU_PI_AU` as a Lowe level index)

**Governing documents.**
- `specs/SPEC_NL4-E3_E4.md` A2.1 (the original object, §0 / §1 items 1-6 / §2-§5), amended IN FULL by
- `specs/SPEC_NL4-E4b_AMENDMENT.md` (F1-F7, §1 E1-E9, §2 P0-P13, §3 controls, §4 kills, §5 risks);
- R120 (BUILD stands, own row, HY-S mandatory) and R129 (P-rows are predictions unless the spec makes them STOPs).

**Build.** `apply_NL4E4b.py --root <dd_twin dir>` (dry-run required before any real-tree run). E1-E9
edit `blocks/prices.mod` (3 anchors: E1 var-block +4 names, E2 the Lowe law + 4 tagged R laws, E3
the `[superseded]` header note) and `blocks/prices.m` (6 anchors: E4 the `lw_` law construction, E5
the four `AU_LOWE_R_*` history writes, E6 `AG-C3` → `CONTROL C-E4b` (i)-(vii), E7 the report line,
E8/E9 the cherrypick + A-C7 guard-list inserts), plus one new local function `lw_lowe_recon`
(script-function rule, K-HOM only) appended at `prices.m`'s own end. Every anchor is asserted to
occur exactly once; the sentinel (`ROW NL4-E4b`, `AU_LOWE`) refuses a second run. No parameter is
added, removed or re-estimated (F7): the four weights `au_cpi_w_food/en/rent` and the derived core
share are UNCHANGED.

**Measured on the scratch dry run (this session):** all 9 anchors present exactly once on both the
current working tree and `git show HEAD:<path>` (identical — `prices.mod`/`prices.m` carry no
uncommitted edits); the sentinel refuses a second run; `cpv_e4b.py`'s closure derivation correctly
discovers `AU_PI_AU_NONTRAD` and `res_AU_PQ_C` as second-hop members (through the `r26_piau`/`pinon`
and `pcq`/`resc` local-variable chains — a same-line-only sweep MISSES both, an earlier draft of
the derivation function measured this directly: empty evidence dict); C-PV PASSES (every block's
`parameter-values.inc`/`parameters.inc` byte-identical) and all 7 negative controls (`--selftest`)
fire.

## Gate order (the amendment's own, §3 preamble) — a failed gate STOPS the row and reverts it
1. Apply (dry run, then `--root <real dd_twin>`), then the **pilot**, judged by its log (0
   `PILOT: ABORTED`, PILOT GATE ALL PASS). `CONTROL C-E4b` (i)-(vii) runs INSIDE the pilot (prices.m,
   before `fid` exists — bare `assert`s); a failure there aborts the pilot itself.
2. **Check H** PASS on the six owned rows (`AU_PI_AU`, `AU_LOWE_R_FOOD/EN/RENT/CORE`,
   `AU_PI_AU_NONTRAD`), `--negative` still fires, H3 unchanged (no NOEVAL).
3. **C-LIVE** (joint, order-independent — `log(` ×1, `exp(` ×4, each `AU_LOWE_R_<j>(-1)` ×1, retired
   token ×0) and **C-LAUNCH** (`nl4_e4b_controls.m`, F2's implementation: `last`/`dates(1)` unchanged,
   `max|R(launch)| <= 1e-12`, the negative at `last-1` exceeds 1e-8).
4. **C-PV** (`cpv_e4b.py`) PASS: allowed parameter moves = ∅ everywhere; only `prices/model.inc` and
   `prices/endogenous.inc` may differ (never compared for equality); the dbase diff moves exactly
   `{AU_PI_AU, AU_PI_AU_NONTRAD, res_AU_PQ_C}` and adds the four `AU_LOWE_R_*` series — anything else
   is a STOP.
5. **HY-S** (`LR_REGIMES=HY LR_ARMS=eps_pibar_perm`, F6 — the row's OWN LR4 wall arm, NOT the
   E3/E4a default `eps_pop_bar_B`) **and C-HY** (`LR_REGIMES=MCE,HY LR_ARMS=eps_c`), both read
   `lr_probe.m:334`/`:244`. Both are calibrated TRUE on the pre tree first (mandatory per R120: this
   is the first exp/log in the CPI loop).
6. **C-NS** (R0 no-shock, T=200): `max|AU_PI_AU - Sum w*pi_j| >= 1.145e-4 %/q` (half T0's history
   no-shock max). **C-CARRY** (disclosure, F1: `res_AU_PQ_C == 0` exactly on the DEFAULT projection,
   before and after — live content only under `TWIN_RES_CARRY=hosts`). **C-Q1**: the spec sets NO Q1
   bound for E4b, so C-Q1 carries no STOP (P7 is disclosed only).
7. The **16-arm mini**: 0 new unpinned LR FAIL/MOVING; every arm solves; LR1/LR2 exact; the LR4
   `AU_PI_AU`/`cpi_infl` dev@T within ±1e-3 of pre in R0/MCE/HY.
8. **pf_phase2 PASS**, then **gates-only: ALL WALLS PASS**, **W3E-R** every host within ±3.6e-4 of its
   E4b-start ρ (worst-case direct bound; HH_COR's margin is ~0.0046 on L162A, ≥10× this bound even
   combined with E3r's own 7.8e-4), with **C-W3** (disclosure) printing ε per window.
9. Guard sweep: Checks T, V, X (S2 at its pin), D, H, S/F (endo +4). `rebase_calibration` is expected
   to print STALE (hash moved, held under R102) — disclosed, not a STOP.

## Predictions (§2 P0-P13) — under R129, EVERY row below is a PREDICTION, not a STOP, UNLESS §4
names it as a kill clause. The ones §4 DOES name as STOPs are marked accordingly.
| # | statement | STOP or prediction (R129) |
|---|---|---|
| P0 | Scratch dry run: E1-E9 each apply once; sentinel refuses a rerun | measured this session, both true |
| P1 | Pilot ALL PASS; C-E4b (i)-(vii) pass; kL=2025Q4 [I]; arm L on history ~1e-3..1e-1 %/q | **STOP** if C-E4b fails (§4.1/§4.4) or PILOT ABORTED (§4.1) |
| P2 | Check H PASS, 6 owned rows clean <1e-10, H3 no NOEVAL, `--negative` fires | **STOP** if Check H FAILs an owned row (§4.1) |
| P3 | C-LIVE token counts as specified | **STOP** (§4 clause 4, "any §3 control fails") |
| P4 | C-PV PASS, 0 parameter moves, dbase diff = {AU_PI_AU, AU_PI_AU_NONTRAD, res_AU_PQ_C} moved + 4 added | **STOP** (§4 clause 4: "any parameter move ... is a STOP") |
| P5 | HY-S true, C-HY true (both regimes) | **STOP** if either reads false (§4.1: "HY-S or C-HY false → STOP") |
| P6 | C-NS ≈ 2.3e-4 %/q (±50%) against the ≥1.145e-4 floor | prediction; the FLOOR itself is C-NS's own bar (§3 item 7), a STOP if breached |
| P7 | No-shock: Q1 ΔAU_PI_AU ∈ [0, 2.29e-4] %/q, Q1 Δlog CPI ≤ 2.3e-6, max|Δ| ≤ 5e-4 %/q, rate ≤ 0.1bp, GDP ≤ 0.002% | **prediction only** — the spec sets NO Q1 bound for E4b (§3 item 8: "C-Q1 ... carries no STOP") |
| P8 | C-CARRY: default res_AU_PQ_C ≡ 0 pre/post; hosts-mode carries −mean_w(ΔJ) | disclosure only |
| P9 | Mini: 0 new unpinned; LR1/LR2 exact; LR4 within ±1e-3 | **STOP** if a new unpinned LR FAIL/MOVING (§4.2), or the LR4 AU_PI_AU wall breaks (§4.3, E4b's own named clause) |
| P10 | Arms: |ΔAU_PI_GAP| ≤ 1.5% of each arm's own response (largest eps_tot_perm 0.91%) | prediction |
| P11 | pf_phase2 PASS; gates-only ALL WALLS PASS; W3E-R every host within ±3.6e-4, all PASS | **STOP** (§4.3: "pf_phase2 FAIL, gates-only any wall FAIL, or W3E-R FAIL/VOID on any host → REVERT") |
| P12 | Guard sweep clean (T/V/X/D/H/S/F); `rebase_calibration` STALE (disclosed) | **STOP** if Check Z grows unadjudicated (§4.2) |
| P13 | D3: CPI class cells move ≤ 1% | **STOP** if a D3 sign is lost (§4.3) |

**P4b (fragile pairs, disclosure).** Four pairs in `biphasic_legs.csv` have lobe ratio ≥ 0.95
(`eps_ustar|cpi_inflation_qtr_pp` T1b-NEGL sign_ok 0; `eps_s|business_investment_pct` LOBE-ORDER
sign_ok 1; `eps_g|business_investment_pct` sign_ok 1; `eps_g|govt_investment_pct` sign_ok 1). The
parity battery that scores `T1` labels is retired (§1.-580, D6); under the refined clause 3(b), an
`INVERTED` label kills only if `t1b_sign_ok` CHANGES 1→0 on this stage — none of the four is at risk
of that by construction (E4b adds no new sign-bearing GE channel to consumption/dwelling/wages).

## Kill clauses (§4, the amendment's own — verbatim where the clause itself is a standing ruling)
1. PILOT ABORTED by its log (including any `C-E4b` assert); HY-S or C-HY false; a PF own-rate REFUSAL
   on any host; or Check H FAIL on an owned row → **STOP** (fix the construction).
2. Mini: a new unpinned LR FAIL/MOVING, or an arm NOT SOLVED/ABSENT → **REVERT**. Check Z growing
   unadjudicated also falls here.
3. Per row: `pf_phase2` FAIL, gates-only with any wall FAIL, or W3E-R FAIL/VOID on any host →
   **REVERT**. **The LR4 `AU_PI_AU` wall in any regime → REVERT** (E4b's own named clause). Verbatim,
   the standing clause 3 text this row inherits:
   > "Own battery: a new D0 outside R96/R99; a lost D3 sign; any D5 wall (W3E-R FAIL/VOID); a D2′
   > implausible cell; LR1/LR2 not exact; (E4b) the LR4 AU_PI_AU wall → REVERT."
   >
   > **R8 (§1.-288):** "a sign flip on a leg listed in the **R8 block** of
   > `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with
   > "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state
   > measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that
   > carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying
   > the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding
   > a leg to that block takes a **register entry**, never a pin edit."
   >
   > **§1.-299 clause 3(b):** "from the next prereg, clause 3(b) reads `T1:INVERTED` as a kill only
   > when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose
   > `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row
   > 0.7 knife-edge class, pinned OPEN with both lobes' numbers."
   >
   > The R8 block holds 0 members (emptied by §1.-323, standing per §1.-324) and exempts nothing at this row; its instrument (the D6 parity battery) is retired (§1.-580). [Corrected 2026-09-27 per verifier (a) on E4b: earlier text said the block was "in force but inert" with "no register entry" emptying it, which misstated §1.-323/-324; no kill changes.]
4. Any §3 control fails → **STOP**. This includes C-E4b, C-LIVE, C-LAUNCH, C-PV (any parameter move,
   any `h_pac_*` move, or a negative that does not fire), the C-NS floor, and Checks V, X, T or D.
5. Check H breaks an identity this row does not own → fix the construction, never the pin.

Comparator bands are warnings, per CLAUDE.md; only the gate walls above block.

## Hand acts (landing, not built by any script — the principal's own act, §5 RISKS)
- Coverage: `pi_au | AU_PI_AU` PORT → **PORT-EXACT** (D-b4, R105) — the count does NOT move (at the
  launch base the shares are production's `w` exactly, so no coefficient changes at first order).
- The `[superseded NL4-E4b]` mark on `SPEC_NL4-E3_E4.md`'s A2.1 "CARRIED" sentence (F1) — **already
  built into `apply_NL4E4b.py`** itself in this row (a deliberate deviation from the amendment's own
  listing of it as a hand act, since the task instructions ask for it inside the apply script,
  resolved relative to `--root`'s parent).

## Risks (§5, disclosed)
- **R-LR4 (low):** exact at steady state by algebra (`Sum w*r_j ≡ 0` when all `π_j = π̄`); the
  recorded margin is ~0.049.
- **R-HH_COR (low):** worst-case direct bound |Δρ| ≤ 3.6e-4, ~8% of the 0.0046 margin; combined with
  E3r's own 7.8e-4 bound, still ≤25% of the margin.
- **R-Q1 (none by F4):** no launch rebase is needed — nothing reads the CPI LEVEL except through a
  RATE, and AU_PI_AU has no lagged reader.
- **R-HY:** the reason R120 mandates HY-S — the first exp/log in the CPI loop; the Newton Jacobian
  becomes state-dependent but stays smooth [I].
- **R-k (F2):** if `kE > kL` the literal spec text would base at `kE`; E4's `lw_kL`/`lw_s0` construction
  plus C-LAUNCH prevent it (base is always the twin_baseline launch, never the later CPI-only date).
