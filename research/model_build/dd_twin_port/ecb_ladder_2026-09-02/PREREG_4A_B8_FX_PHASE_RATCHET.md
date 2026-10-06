<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-05 -->
<!-- BEFORE triple (battery of record L35R): endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63 -->
<!-- BEFORE snapshot: equivalence_legs_BEFORE_4a_B8.csv + biphasic_legs_BEFORE_4a_B8.csv (copied at HEAD b254e42, before any edit) -->
<!-- PRE-STAGE FILES: snapshot_pre_4a_B8/ (monetary_irf.m, pf_monetary_irf.m, fx_q1_pos_pin.txt at HEAD b254e42) -->
<!-- inputs: STAGE_SPEC_4A_B8_FX_PHASE_RATCHET.md (analyst spec, filed VERBATIM); apply_r10p_wall.py (wall-script idiom); apply_4a_b8_fx_phase.py; register §1.-288, §1.-319, §1.-323, §1.-326 -->

# PREREG — LADDER ROW **4a-B8**: port production's `fx_phase_ok` |hump|/|trough| ratchet to the twin's two FX parity legs, pinned at the twin's OWN measured ratio

**Object of the row (filed R10-P §1.-319, named SYNTHESIS A1.21, ledger row 77):** port production's `fx_phase_ok` |hump|/|trough| ratchet to the twin's two parity FX legs, pinned at the twin's OWN measured ratio.

---

## §0 THE OBJECT

**Production (the thing being ported)** — `dynare/gates/check_bk_var.m:41-47` builds `sgap = gv('s_gap')*100` over **H = 200** quarters from the REGIME=0 transition matrix (a linear IRF; `%`-class after the `*100`) [stated]. Then, verbatim at `:173-181` [stated]:

```
FX_WIN = 12; FX_PHASE_PIN = 0.929477; FX_PHASE_TOL = 0.02;
sgap_w = sgap(1:min(FX_WIN,numel(sgap)));
[fx_trough, fx_tq] = min(sgap);  [fx_hump, fx_hq] = max(sgap);
fx_ratio = max(fx_hump, 0) / max(abs(fx_trough), eps);
fx_ok = (min(sgap_w)<0) && (mean(sgap_w)<0) && (fx_tq<=FX_WIN);
fx_phase_ok = (fx_ratio <= FX_PHASE_PIN + FX_PHASE_TOL);
```
- **hump = `max` over the WHOLE 200q path** (so it is the late positive rebound, not a within-window object); **trough = `min` over the WHOLE path**; the *window* (Q1-12) is used **only** by `fx_ok` [stated].
- `max(fx_hump,0)` ⇒ **if the path never goes positive the ratio is exactly 0** [stated, arithmetic]. `max(abs(fx_trough),eps)` guards a flat path [stated].
- `fx_ratio` is **dimensionless** — a ratio of two `%` numbers. **No unit-class bridge exists or is needed**; this is the one instrument in the ladder with no `/100` question [stated].
- The warning at `:189-196` ("MONETARY FX PHASE BALANCE MOVED … ADJUDICATE AND RE-PIN -- do not widen the tolerance. Above 1.0 the published monetary FX peak becomes a DEPRECIATION even though the appreciation phase is intact. The FEER leg owns most of the hump; see register M7") is the *meaning*: the ratchet protects the **published sign of the monetary FX peak**, not its size [stated].
- `gate_ok` ANDs `fx_phase_ok` at `:198` — it is a **WALL**, not a comparator (a gate script computes a pass/fail flag from it) [stated].
- `dynare/gates/check_bk.m:118-137` is the same predicate over `sgap_path` for the forward regimes, `FX_PHASE_PIN = struct('R2',0.769819,'R1',0.371863)`, `FX_PHASE_TOL = 0.02`, ANDed into `gate_ok` at `:143` [stated].

**The twin (today, L35R)** — carries `fx_ok` at five sites and **no phase ratchet anywhere** [stated, grep over `dd_twin/**/*.m`]:

| site | file:line | path object | horizon | today |
|---|---|---|---|---|
| W1 | `dd_twin/parity/monetary_irf.m:344-359` | `irf_s = AU_S_GAP(sim1)−AU_S_GAP(sim0)`, `%` | **T = 60** (`:160`) | `fx_ok true` |
| W2 | `dd_twin/parity/pf_monetary_irf.m:273-286` | `irf.S = dg('AU_S_GAP')`, `%` | **T = 200** (`:146`); peak window `W = 1:60` (`:192`) | `fx_ok true` |
| W3 | `dd_twin/probes/fragility_probe.m:81` | per-draw sign leg 9 | Monte-Carlo | records, does not gate |
| W4 | `dd_twin/probes/convention_irf_probe.m:74-79` | `fx0`/`fx1` → `pI3` | dated comparison | already run |
| W5 | `dd_twin/probes/rb3a_probe.m:~314-331` | K7-preview kill | preview | kill |

**Measured twin paths today (L35R)** [stated]: R0 `monetary_irf_report.txt:90-91` peak (=trough) **−0.126850 % @Q8**, path Q1/Q2/Q4/Q8/Q12 = −0.041246 / −0.071482 / −0.108423 / −0.126850 / −0.112969; PF `pf_monetary_irf_report.txt:61` −0.0413/−0.0715/−0.1083/−0.1286/−0.1203, peak −0.1286 @Q8 (`:57`). **`pos quarters in Q1..Q12 = []`** at both sites (`:100`, `:67`) [stated].
**The hump over the FULL path is NOT PRINTED at either site today, therefore NOT MEASURED** [stated]. The paths are recovering from the Q8 trough at ≈ +0.0035 %/q over Q8-Q12; under the Taylor own-lag persistence 0.9576 (`monetary_irf_report.txt:85`) a monotone decay to zero without an overshoot gives `fx_hump < 0` and hence **ratio exactly 0** [inferred]. Production's 0.929 hump is owned by its **FEER leg** (`check_bk_var.m:193`), which the twin does not carry [inferred]; that is the mechanical reason to expect a *different* pin, not a re-pin of production's.

**Steady state / base convention:** none of this stage's objects has one — `fx_ratio` is a ratio of two IRF differences (shocked minus baseline), so every base convention cancels [stated]. **No data regressor, no OLS range, no launch quarter, no history is created** [stated]. **Not changed by this stage:** every `.mod` file, every parameter, every coefficient, every leg's score, `T` at either site (changing a horizon would move every argmax — out of scope), the `fx_ok` predicate itself (R10-P's form stands unaltered), the `FX_Q1_POS_PIN` ratchet and its two live rows.

**A zero pin IS a meaningful wall.** With `FX_PHASE_PIN = 0` and `TOL = 0.02` the ratchet asserts *any future hump ≤ 2 % of the trough depth* — at today's |trough| ≈ 0.127 % that is ≈ 2.5e-3 %, four orders above the Q1 numerical dust the other ratchet pins at 2e-9 [stated, arithmetic]. It protects against exactly the failure production's warning names: a hump growing until the published monetary FX peak becomes a **depreciation**, with the appreciation phase intact so `fx_ok` never notices [stated, from `:189-196`].

**The pin file — `dd_twin/aux/fx_phase_pin.txt`**, same grammar as `fx_q1_pos_pin.txt` (`# ` comments, `regime | value | tol | production_value`, rows written by the scripts on their own first run, never typed). Reasons: (1) **mechanical collision** — both existing readers do `regexp(live_txt,'R0 \| ([-+0-9.eE]+) \| ([-+0-9.eE]+)','once')` (`monetary_irf.m:407`, `pf_monetary_irf.m:327`) and `'once'` takes the **first** live `R0` row; a second `R0` row in the same file is a live-row ambiguity that no assert catches [stated]; (2) the two pins have different objects (a `%` level vs a dimensionless ratio), different tolerances (`2*options_.dynatol.f` **read from the solver** vs `0.02` **typed**), and different ratchet grounds; (3) `fx_q1_pos_pin.txt`'s own header (`:1-17`) documents a single object and would become false.
**The `0.02` tolerance is a PORT** — a constant typed from `check_bk_var.m:176` / `check_bk.m:120`, not derived and not tuned; it is the only typed number in this stage and it is typed *because* it is production's own, stated as such in the file header.

**Reader idiom (the fixed one, L34C `monetary_irf.m:396-406`):** strip `^\s*(#|$)` lines FIRST, then for the site's regime prefix `split` the line on `|`, **assert `numel(fields)==4`**, `str2double` fields 2 and 3. Print `N comment lines skipped, live rows found = K` as the Q1 reader does. Implemented with FRESH variable names (`phtxt`/`phtok`, not `pintxt`/`tokp`): `pintxt` is already clobbered inside both files' existing FX_Q1_POS_PIN reader block (`monetary_irf.m:395`, `pf_monetary_irf.m:315`).

---

## §1 THE CHANGE — two files, one anchor each, plus one new pin file

**No `.mod`, no equation, no parameter, no cherrypick list, no history.**

**E1 — `dd_twin/parity/monetary_irf.m`.** Anchor (exactly one occurrence, grep-verified `:428`):
```
if ~fx_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL
```
Replaced with, in order: (a) the ratchet block — `[fxp_trough, fxp_tq] = min(irf_s); [fxp_hump, fxp_hq] = max(irf_s); fxp_ratio = max(fxp_hump,0)/max(abs(fxp_trough),eps);` (production's arithmetic verbatim, over the whole `irf_s`, T=60), `FX_PHASE_TOL = 0.02` (PORT), the C5 self-test (printed, never gating), seven printed diagnostics (hump, hump quarter, trough, trough quarter, ratio, pin, verdict) plus the production reference line, and write-first-pin-then-ratchet against `dd_twin/aux/fx_phase_pin.txt` (row `R0`); (b) the fold:
```
if ~fx_ok || ~fx_phase_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL
```

**E2 — `dd_twin/parity/pf_monetary_irf.m`.** Same anchor text, grep-verified once at `:348`; same block over `irf.S` (T=200) with pin row `PF`, plus one extra printed diagnostic: the ratio recomputed over the pre-registered window `W = 1:60` beside the full-path ratio. **The gate is on the FULL path.** Disclosed exposure: PF's Q61-200 is terminal-condition tail; if the two ratios give different verdicts that is printed as a disclosure and would need ruling **R18** (not pre-decided here).

**E3 — `dd_twin/aux/fx_phase_pin.txt`** (NEW, tracked, header only; rows written by E1/E2 on their own first run — not yet run at BUILD time, no battery executed this session). Header states: object, ratchet direction, the PORTed `0.02`, production's three ratios beside the format line `# Format: regime | twin_ratio | tol | production_ratio`.

**Sites W3/W4/W5 get NOTHING** — production carries `fx_phase_ok` in its two gates only; R10-P made the same cut for the Q1 pin; a per-draw kill inside a Monte-Carlo loop (W3) would be an unlicensed scope expansion; W4 is a dated already-run comparison and W5 a preview kill. Residual exposure, disclosed: a hump appearing only under a perturbed draw is not caught by this row.

---

## §2 PREDICTIONS (instrument units)

| # | prediction | what else would produce this number |
|---|---|---|
| P1 | `mod_sha1 6d584195df63`, `endo 372 (aux 66) \| exo 122 \| param 738` **unchanged** | a `.mod` edit that happens to be sha-neutral — impossible; C3 (token diff) also shows zero `.mod` in the diff |
| P2 | **R0 ratio = 0.000000** (no positive element in `irf_s(1:60)`) [inferred]; branch B if any positive: ratio ≤ 0.01 | a path that never turns positive *because the run failed and returned a flat/zero IRF* — separated by C1 (the trough must reproduce −0.126850 @Q8) |
| P3 | **PF ratio ∈ [0, 0.10]**, most likely 0.000000 [inferred]; the full-path and W=1:60 ratios agree in verdict | same as P2; separated by the printed trough −0.1286 @Q8 |
| P4 | `fx_phase_ok = true` at both sites | **byte-identical to a vacuous pass**: the pin is written from *this run's* measurement, so the WRITE run **cannot** fail the ratchet. The controls that separate them are **C5** (synthetic 1.05× path must FAIL) and **C1** (independent recomputation) — a `true` with C5 unreported is not evidence |
| P5 | Every L35R token byte-identical **except** `parity/monetary_irf_report.txt` and `parity/pf_monetary_irf_report.txt` (new diagnostic lines only, no verdict word changed) and the **Check O count**, which moves from the LIVE pre-battery token by **+1** (4a-B8 LANDED). Read the pre-battery count from the token, never typed | a stale report that did not re-run — separated by the `[mm-dd HH:MM]` stamps (trap 43) |
| P6 | coverage / TOTALGAP / INSIDE / `equivalence_legs.csv` / `biphasic_legs.csv` **byte-identical**; Check Q, Check U, Check H, Check Z finding-count unchanged (43 at L34W; read live at L35R) | nothing else — no scoring code is touched |
| P7 | `FX_Q1_POS_PIN` rows **unchanged and both HOLD** (`R0 −4.124619347179e-02` tol 2.000e-09; `PF −4.125805429825e-02` tol 1.594e-09) | a silent widening by deletion — C4 asserts the two live rows survive |
| P8 | Mint files: **stamps only**; no new minted loading (Check MJ `0 unexplained / 0 new zero`) | — |
| P9 | Check H rows **this stage OWNS: none**. Any Check H movement is clause 5 | — |

**P4b — the fragile pairs, stated before the data.** **No leg can move at this stage** (no equation, no coefficient, no scoring code). For the record, the only pairs in `dd_twin/parity/biphasic_legs.csv` with `twin_lobe_ratio ≥ 0.95`:

| pair | lobe ratio | `t1b_sign_ok` today | label |
|---|---|---|---|
| `eps_g/unemployment_rate_pp` (`:115`) | **0.977521152467982** | **1** | `biphasic FRAGILE cert-fragile` |
| `eps_g/unemployment_gap_pp` (`:116`) | **0.977521152467982** | **1** | `biphasic FRAGILE` |

Under the refined 3(b), an `INVERTED` label kills only if `t1b_sign_ok` changes **1 → 0**. Both stand at 1; a move to 0 on either would kill, and predicting zero leg movement, I predict neither moves.

---

## §3 CONTROLS (each traceable to the line that computes its verdict; each can be SEEN TO FAIL)

- **C1 — independent recomputation.** The digest recomputes `max(path,0)/|min(path)|` from the **printed full path** and compares to the script's printed `ratio`. Fails if they differ by > 1e-12. Sweeps the whole series, not the window the loop wrote.
- **C2 — the pin equals the battery's OWN measured ratio to 1e-12.** Read `fx_phase_pin.txt` after the run and compare each row's field 2 to the printed `ratio`. **A typed value fails this control.**
- **C3 — token diff.** `diff` the L36A token block against L35R's; the only differing lines must be the two parity report lines' new diagnostics and the Check O count. Fails if any block/gate/probe token text changes.
- **C4 — reader field-count assert.** The digest prints `comment lines skipped / live rows found` for BOTH pin files and the `numel(f)==4` assert result; and re-prints `fx_q1_pos_pin.txt`'s two live rows verbatim.
- **C5 — the seen-to-fail self-test.** Apply the *same* expression to a synthetic path `[-1 -0.5 1.05]` (`hump = 1.05 × |trough|`); the ratchet **must return false** against a 0-pin and against a 0.929477-pin. If it returns true the instrument is wrong ⇒ clause 4. Implemented as a printed, non-gating self-test inside both E1 and E2 blocks (per build-time instruction).
- **C6 — `fx_ok` unchanged.** Both reports must still print `fx_ok … : true`, `strict … : true`, `pos quarters in Q1..Q12 = []`. A change here means the edit touched R10-P's predicate.

---

## §4 KILL CLAUSES — written before the battery

1. `PILOT GATE` not ALL PASS / any BGP wall / a PF wall set regresses / any PF exhibit ABORTS / a PF **own-rate REFUSAL on ANY host** / **any wall false on the shipped model, including the NEW `fx_phase_ok`** ⇒ **REVERT the instrument** (restore the two `.m` files from `snapshot_pre_4a_B8/` and delete `fx_phase_pin.txt`). A new wall failing at its own write-run means **the instrument is wrong, not the model** — the pin is written from the measurement, so a false verdict is a coding defect.
2. Check **Z** grows **unadjudicated**, or TOTALGAP/INSIDE worsens **and** is unattributable ⇒ **REVERT** (predicted: none; no leg is re-scored).
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT** (on a net-positive count too), with these pre-registered qualifications, pasted VERBATIM from `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_2_4C_CG_K.md:145-146`:
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit. Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186 @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS licensed and a wrong sign kills.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned OPEN as a lobe-order switch, not a kill. ⚖ **Refined at §1.-299 (2026-09-03, carried FORWARD from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a clause-3(b) kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers, not a kill.**
   - **The R8 block is EMPTY by §1.-323 and no leg can move at an instrument stage.** The block does not empty *at* this stage and this stage does not refill it (only a register entry does either).

   ⚖ **Verbatim-diff control (2026-09-05, build time):** the R8 sentence and the §1.-299 refinement above were diffed, whitespace-normalised, against `PREREG_1_9_T20_TARGET_LAG.md:40-41`. Result: **byte/whitespace-identical** on both sub-bullets; the only difference is the clause-3 header sentence itself (this stage's spec states "(on a net-positive count too), … pasted VERBATIM from `PREREG_2_4C_CG_K.md:145-146`" where row 1.9's prereg states "with these pre-registered qualifications:") and the addition of the third bullet on the R8 block being empty (a §1.-323 fact that postdates row 1.9). No drift found in the qualification text itself.
4. Any control **C1-C6** fails ⇒ **STOP**.
5. Check **H** — **no row is OWNED by this stage**; any Check H row moving ⇒ fix the construction, never the pin, and treat it as evidence the baseline moved.

**NOT PROPOSED, SAID PLAINLY.** `fx_ok`'s R10-P form is not re-opened. `FX_WIN` stays 12. Neither `T` is changed. The `FX_Q1_POS_PIN` values are not re-pinned. No closed item is re-litigated. Comparator bands (P2/P3's predicted ratios, and any distance from production's 0.929477 / 0.769819 / 0.371863) are **WARNINGS to disclose, never a clause** — the twin's pin is its own measurement and is *expected* to differ from production's because the FEER leg that owns production's hump is unported.

---

## §5 OUTCOME — NOT YET RUN

This BUILD session applied E1/E2/E3 and ran `checkcode` only, per explicit build-time instruction ("this is the ONLY MATLAB you run; no probe, no battery"). Battery **L36A** has **not** been run. §5 is intentionally left open for the DIGEST session that runs it; the pin file `fx_phase_pin.txt` therefore carries **no rows yet** (header only, as E3 specifies for a not-yet-run pin file).

## §5 OUTCOME (2026-09-05, battery L36A; register §1.-326) — LANDED

| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | `mod_sha1 6d584195df63`, endo 372 (aux 66) / exo 122 / param 738 unchanged | identical, digest (3); no `.mod` line in the token diff, (1) | **HIT** |
| P2 | R0 ratio = 0.000000, no positive element in `irf_s(1:60)` | ratio 0.000000; hump **−0.014677 % @Q60** (the terminal, least-negative point) vs trough −0.126850 @Q8 → `max(path,0)=0` exactly, (4)(5) | **HIT** |
| P3 | PF ratio ∈ [0,0.10], most likely 0; full-path and W=1:60 agree in verdict | full T=200 ratio 0.000000, W=1:60 ratio 0.000000; hump **−0.000035 % @Q200**, trough −0.128637 @Q8, (4)(5). Verdicts agree ⇒ **no R18 question arises** | **HIT** |
| P4 | `fx_phase_ok = true` both sites | true both sites, (4). Separated from the vacuous pass by **C5** (synthetic 1.05× → 1.050000, `false` vs the 0-pin *and* `false` vs 0.929477, both sites) and by C1's independent recompute, (4)(5) | **HIT, non-vacuous** |
| P5 | token byte-identical except the two parity-report lines + Check O **+1** | the parity-report diagnostics do **not** appear in the token at all; the differing lines are the two tag headers, **Check C FAIL(1)→PASS**, and **Check O 38/69 → 40/73** (+2 LANDED/RULED, +4 rows), (1) | **MISS — attributed, see (a)** |
| P6 | legs / coverage / TOTALGAP / INSIDE / Z byte-identical | `diff_legs.py` 145→145 **IDENTICAL**; `cmp` on both csvs IDENTICAL; INSIDE 18 vs pin 18; **CHECK Z: FAIL (43)** unchanged; Check Q/U/H PASS, (9)(10) | **HIT** |
| P7 | `FX_Q1_POS_PIN` rows unchanged, both HOLD | rows verbatim unchanged, both `HOLDS` at tol 2.000e-09 / 1.594e-09, (7) | **HIT** |
| P8 | mint files stamps only | `CHECK MJ: PASS (0 unexplained, 0 new zero, 0 un-zeroed)`, (10) | **HIT** |
| P9 | Check H rows owned: none | `CHECK H: PASS`, (10) | **HIT** |
| P4b | not owed (no leg can move); both `eps_g/unemployment_*` pairs stay ratio 0.9775, `t1b_sign_ok = 1` | `biphasic_legs.csv` cmp-IDENTICAL, (9) ⇒ unchanged by construction | **HIT (not owed)** |

### CONTROLS
- **C1 PASS** — (5): R0 `min −0.1268498@idx8, max −0.0146765@idx60` → recompute 0.0 = printed 0.000000; PF T=200 `min −0.1286368@idx8, max −3.494062e-05@idx200` → 0.0; PF W=1:60 → 0.0. Agreement to 1e-12; the troughs reproduce §0's L35R values, so the "failed run returned a flat IRF" alternative is excluded.
- **C2 PASS, with a stated degeneracy** — (6): field 2 = `0.000000000000e+00` on both rows = the printed ratio to 1e-12. Disclosure: at a **zero** measurement C2 cannot by itself distinguish measured from typed; what does is the write-run provenance (`WRITTEN (first R0 pin, appended)` / `(first PF pin, appended)`, (4), against a header-only file per prereg §5) plus C1.
- **C3 PASS on its stated failure condition** — (1) states verbatim: "No parity-report diagnostic lines and no `.mod`/block/gate/probe token line differs." The *enumeration* half of C3 was one line short (Check C); see (a). No block/gate/probe token text changed ⇒ the control's kill condition is not met.
- **C4 PASS** — (7): `numel(f)==4` asserts held at both readers, both files; `fx_q1_pos_pin.txt`'s two live rows re-printed verbatim and unchanged (no widening by deletion). The `live rows found` counts (1 / 2 at the R0 site and 2 at the PF site) are each **one too high** by the reader's trailing-empty-string defect (digest header note); the row-matching `startsWith` logic and the uniqueness asserts are unaffected and the file holds exactly one `R0` and one `PF` row, (6) — **cosmetic, docs-step fix, not a wall event**. [**Correction, docs step**: the `FX_Q1_POS_PIN` reader's own count of 2 is EXACT — it counts `regexp` row hits, not `strsplit` tokens — so only the **new** `FX_PHASE_PIN` reader over-counted; fixed in `monetary_irf.m`/`pf_monetary_irf.m` by filtering empty/whitespace-only strings out of `ph_live_lines` before counting.]
- **C5 PASS (seen-to-fail)** — (4): `[-1 -0.5 1.05] -> ratio 1.050000 ; vs 0-pin: false ; vs 0.929477-pin: false`, both sites. The instrument demonstrably kills.
- **C6 PASS** — (8): `fx_ok` true both sites, strict legs true, `pos quarters in Q1..Q12 = []`, and (11) the five R10-P wall lines still present at `monetary_irf.m:161,347,350,369,385` / `pf_monetary_irf.m:150,275,278,290,305`; the fold appears exactly once per file.

### KILL CLAUSES
1. **NOT TRIPPED** — PILOT ALL PASS, PARITY 1 TIER 1 PASS [orchestrator V3]; `grep ABORTED|UNREGENERATED` empty, (2); no PF own-rate REFUSAL line; **the new wall is true on the shipped model at both sites**, (4). `Check W FAIL` and `CHECK BR: FAIL (1)` in (10) are **pre-existing at L35R** — the token diff (1) shows neither line moved.
2. **NOT TRIPPED** — `CHECK Z: FAIL (43 finding(s))`, unchanged count, (9)(10); INSIDE 18 against a pin of 18; no leg re-scored.
3. **NOT TRIPPED** — **0 legs moved**: `145 leg(s) before, 145 after — no leg changed … IDENTICAL`, and **both `equivalence_legs.csv` and `biphasic_legs.csv` are `cmp`-identical to the BEFORE snapshots**, (9). No flip, no label, no `t1b_sign_ok` change to adjudicate. The **R8 block is EMPTY by §1.-323**; it does not empty at this stage and this stage does not refill it (only a register entry does either). Both sub-bullets (R8, §1.-299) were carried verbatim and build-time diff-verified against `PREREG_1_9_T20_TARGET_LAG.md:40-41`.
4. **NOT TRIPPED** — C1–C6 all PASS above.
5. **NOT TRIPPED** — `CHECK H: PASS`, (10); no row owned by this stage.

### VERDICT: **LAND**
