<!-- model-sha1: 491d626c3d1793957fd89de87336d2afd63d48fe | written 2026-09-27 by ladder-analyst (read-only), BEFORE any E4c build | R121, R129 | register 1.-664 -->
BUILD AMENDMENT: NL4-E4c, the inventory level identity as the exact stock difference (for appending to `research/model_build/programmes/nonlinear_scope_2026-09-26/specs/SPEC_NL4-E3_E4.md`)

I edited nothing and ran nothing. Marks: [S] = read in code or an artefact at the cited line; [I] = inferred; [A] = assumed or unverified, and the builder must check it.

## Three findings that shape this amendment
1. **The history has to move with the law. Nothing is re-estimated.** `AU_IV_L` is a residual-free identity. Two walls catch a history that disagrees with its law: pilot WALL 1 replicates `AU_IV_L` to 1e-6 $bn absolute (pilot_gate.m:208, log-space off), and Check H checks it too [S].
   - The remainder `AU_REST_DEM` is built as `AU_REST_DEM - AU_IV_L` (build_dbase.m:1253). It therefore follows the new history automatically, and WALL 2 (`res_AU_YER` ≡ 0) stays exact [S].
   - `build_sector_layer.m:212-219` reads `AU_IV_L` from the dbase, so `AU_XR_TLS`, `AU_TLS_N`, `AU_SD_N` and `AU_GDPI_N` follow automatically too. `AU_TLS` and `AU_SD` change only at rounding [S].
   - No block estimator reads any of the moved histories. My greps of `blocks/*.m` for `AU_IV_L`, `AU_REST_DEM`, `AU_XR_TLS`, `AU_TLS`, `AU_TLS_N`, `AU_SD`, `AU_SD_N`, `AU_GDPI_N` and `AU_Q_NM` found only `fiscal.m:1021`, which prints the `AU_REST_DEM` share in a report line and estimates nothing [S].
   - `AU_YER` history is data. `AU_ABS` history is `YER-X+M` (build_dbase.m:374). `AU_YHAT_NM_DEM` history is built from `QDEM` (build_dbase.m:1084-1137). None of the three moves [S].
   - **So C-PV is STRICT:** no widening, and any parameter move is a STOP.
2. **The lockstep leaves a small permanent launch seam.** At the launch quarter k, `AU_REST_DEM` moves by −S, where S = `IV_STOCK(k-1)·(e^{YSTAR_L(k)} − e^{YSTAR_L(k-1)})`.
   - `twin_baseline.m:923-928` grows the launch level of `AU_REST_DEM` geometrically, so the projection carries −S·e^{gt} for ever [S].
   - This is a by-product of the lockstep, not a linearisation. E0 sizes S before any edit, and a first-order seam is a refusal (§1 A0).
3. **The loop stays non-simultaneous.**
   - The new law reads `IV_STOCK(t)`, which depends on `Y_GAP(t-1)` and `IV_STOCK(t-1)`. It also reads `IV_STOCK(t-1)`, `YSTAR_L(t-1)` (predetermined), `YSTAR_L(t)` (already read today) and `BUF_M(t)` (already read today) [S supply.mod:1290, 1327].
   - So the loop is `AU_Y_GAP(-1) -> AU_IV_STOCK -> AU_IV_L -> AU_YER`, still with a one-quarter lag. No term makes `AU_IV_L` depend on `AU_YER(t)`.
   - One contemporaneous path already exists today: `AU_YER` ↔ `IB` ↔ `AU_KB` (joint:2988, contemporaneous `IB_M+IB_NM`) ↔ `AU_K` ↔ `AU_YSTAR_L` (joint:3003) ↔ `AU_IV_L`. Its coefficient ∂IV_L/∂YSTAR_L(t) changes from `IV_GAP·e^{Y*}` to `IV_STOCK·e^{Y*}`: larger, but O(IVS·Y*·∂Y*/∂K), which is tiny [I]. It adds no new simultaneity class. HY-S, C-HY and pf_phase2 decide whether the solvers mind.

## §0 THE OBJECT
Today [S]:
- supply.mod:1327 = joint:3081: `AU_IV_L = AU_IV_GAP*exp(AU_YSTAR_L) + AU_BUF_M`;
- :1294: `AU_IV_GAP = AU_IV_STOCK - AU_IV_STOCK(-1)`;
- :1290: `AU_IV_STOCK = (1-au_lambda_iv)*AU_IV_STOCK(-1) + au_psi_iv*AU_Y_GAP(-1) + res`, with λ 0.2553 and ψ 0.1978 (PORT, supply.mod:424; coverage_map_pin:219).

The exact form is `IV_STOCK·e^{Y*} − IV_STOCK(−1)·e^{Y*(−1)} + BUF_M`. It differs from today's by the cross term `IV_STOCK(−1)·(e^{Y*}−e^{Y*(−1)})`, T0's `wedge_c` (nl4_e4_t0.m:318) [S].

| term | unit class | base | SS | data end vs OLS |
|---|---|---|---|---|
| AU_IV_STOCK | FRACTION (stock gap, share of potential) | history recursion seeded 0 at k0 (build_dbase.m:1191), NaN before | 0 | no estimator reads it [S] |
| AU_IV_GAP | FRACTION (flow/GDP) | same | 0 | same |
| AU_YSTAR_L | FRACTION log level in AU_YER's $bn units; `exp()` is the $bn scale (supply.mod:1319-1321) | data-constructed potential | grows at g* | n/a |
| AU_BUF_M | $bn | 0 on history by construction (build_dbase.m:1244) | 0 | n/a |
| AU_IV_L | $bn flow | — | 0 on a zero-gap BGP. New: IVS*·g·e^{Y*} if the gap parks (≈ −3e-6 of GDP at T7's −0.0007 [I]) | n/a |

- **Bridges.** No percent term appears, so no /100 or *100 is needed. The visible fraction→$bn bridge is `exp(AU_YSTAR_L)` on both stock terms, the same bridge as today.
- **Readers of AU_IV_L** [S joint]: `AU_YER` (:3183), `AU_ABS` (:3186), `AU_TLS` (:3330), `AU_TLS_N` (:3336).
- **AU_IV_GAP keeps readers** (`AU_YHAT_DOM` :3084, `AU_Q_DIV_L` :3135), so Check X and the dead-name tools are unaffected.
- **Checked unchanged** [S]:
  - no builder anchors on the `AU_IV_L` text (grep of `*.m`/`*.py`: only build_dbase.m:1252 and history lists);
  - tot_parking's T5 SELF-CHECK reads only the `AU_YER` component set, which is unchanged;
  - coverage_map_pin has no `AU_IV_L` row (`iv_gap` stays PORT), so COVERAGE moves by 0.
- **Not changed:** the `IV_STOCK`/`IV_GAP` laws, λ and ψ, `BUF_M`, `YHAT_DOM`'s and `Q_DIV_L`'s linear inventory legs (Δ`IV_GAP`; disclosed, outside this row), the `REST_DEM` projection rule, the belief layer (closed), and production.
- **Tree state** [I, from git status]: the tree carries E3r uncommitted (the `au_ldsh_*` lines at supply.mod:1342-1352), so "pre" means the tree just before E4c's apply, not L162A (blob 491d626c3d17). R121 order: build only after E4b has landed or been reverted. E4b edits `prices.*` only, so it shares no anchor with this row [S spec A2.1].

## §1 THE CHANGE: `research/model_build/programmes/nonlinear_scope_2026-09-26/apply_NL4E4c.py [--root <dd_twin>]`
All anchors were verified on the current tree with count = 1 [S grep]. SENT = `ROW NL4-E4c`. The apply refuses if SENT is already present in supply.mod, supply.m or build_dbase.m. No parameter, no variable, no new equation, so no cherrypick or declaration edit and no dyn_ols substring risk (supply.m calls no dyn_ols [S spec:105]).

**A0: E0, before any write.** MATLAB-free: a scipy read of `dd_twin/data/dbase_updated.mat` (NAMES__/DATA__, the apply_NL4E3 precedent).
- **(a) K-REP0.** `AU_IV_L` must equal `fin(IV_GAP)·e^{Y*} + fin(BUF_M)` to ≤ 1e-12·max|IV_L|, with its NaN mask equal to `AU_YSTAR_L`'s. Otherwise refuse (the dbase is not the pre-row one).
- **(b) H.** H = max over t of |fin(IVS(t−1))·(e^{Y*(t)} − e^{Y*(t−1)})| on quarters where both Y* values are finite. Then BAR_L = 0.5·H, printed as %.6e and substituted into A4.
- **(c) The launch seam.** k = `find(isfinite(AU_IB_M),1,'last')`; assert `AU_REST_DEM(k)` and `AU_YER(k)` are finite. S = IVS(k−1)·(e^{Y*(k)} − e^{Y*(k−1)}). Print S, S/YER(k) and the date.
- **REFUSE if |S|/YER(k) ≥ 1e-4.** This is T0 rule (a)'s bar in GDP fraction. Above it the seam is first-order, and a launch rebase is not in any ruling: **this needs a ruling (principal)**.
- **(d) Check T phrase scan** of every new text line (the apply_NL4E3 list). A hit refuses.
- Everything goes to `evidence_E4c/e0.txt`.

**A1: supply.mod.** Replace the whole line (count 1):
`  AU_IV_L = AU_IV_GAP*exp(AU_YSTAR_L) + AU_BUF_M;   // the FARM buffer withdrawn (exports.mod says why)`
with:
`  AU_IV_L = AU_IV_STOCK*exp(AU_YSTAR_L) - AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1)) + AU_BUF_M;   // ROW NL4-E4c (R121): the EXACT stock difference. The FARM buffer withdrawn (exports.mod says why)`

**A2: supply.mod.** Insert a NEW line after the whole line (count 1) `  //   AU_Y_GAP(-1) -> AU_IV_STOCK -> AU_IV_GAP -> AU_YER -> AU_Y_GAP, at a one-quarter lag.`:
`  // ROW NL4-E4c (R121): the line above is SUPERSEDED -- the law reads AU_IV_STOCK at t and t-1, so the loop runs AU_Y_GAP(-1) -> AU_IV_STOCK -> AU_IV_L -> AU_YER at the same one-quarter lag; AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1)) is predetermined and exp(AU_YSTAR_L) at t was already read.`
(No brackets, following the Dynare-7 tag trap.)

**A3: build_dbase.m.** Replace (count 1):
`AU_IV_L     = fin(AU_IV_GAP) .* exp(AU_YSTAR_L) + fin(AU_BUF_M);   % ROW IG3: the mining buffer is inventory investment (0 on history by construction)`
with two lines:
```
IVP_L       = fin(AU_IV_STOCK) .* exp(AU_YSTAR_L);   % ROW NL4-E4c (R121): the stock at the $bn scale, NaN exactly where AU_YSTAR_L is (the pre-row mask)
AU_IV_L     = IVP_L - fin([NaN; IVP_L(1:end-1)]) + fin(AU_BUF_M);   % ROW NL4-E4c: the EXACT stock difference, supply.mod's law. ROW IG3: the mining buffer is inventory investment (0 on history by construction)
```
- `IVP_L` collides with nothing in dd_twin [S grep].
- Algebra [I]: identical to the pre-row series up to k0+1 (IVS(k0)=0) and wherever Y* is NaN. It differs by exactly the cross term from k0+2 on.
- Line 1253, the `REST_DEM` netting, is untouched and follows automatically.

**A4: supply.m.** Insert before the whole line (count 1) `% ⭐⭐⭐ CONTROL 8b-C3 -- AU_Q_DIV_L MUST NOT HAVE SILENTLY BECOME AU_YHAT_DOM. Production's` (after C-E3, with `fid` open since :273):
```matlab
% ⭐⭐⭐ ROW NL4-E4c (R121) CONTROL C-E4c (whole series, $bn, tolerances relative to max|AU_IV_L|)
c4S = dbase.AU_IV_STOCK.data; c4Y = dbase.AU_YSTAR_L.data; c4B = dbase.AU_BUF_M.data;
c4L = dbase.AU_IV_L.data;     c4G = dbase.AU_IV_GAP.data;
c4f = @(x) fillmissing(x, 'constant', 0); c4Sl = [NaN; c4S(1:end-1)]; c4Yl = [NaN; c4Y(1:end-1)];
assert(isequal(isfinite(c4L), isfinite(c4Y)), 'supply ROW NL4-E4c C-E4c (i): AU_IV_L NaN mask moved');
c4sc  = max(1, max(abs(c4L(isfinite(c4L)))));
c4law = c4S.*exp(c4Y) - c4Sl.*exp(c4Yl) + c4B;   c4ok = isfinite(c4law) & isfinite(c4L);
assert(sum(c4ok) >= 100, 'supply ROW NL4-E4c C-E4c (ii): only %d evaluable quarters', sum(c4ok));
c4res = max(abs(c4law(c4ok) - c4L(c4ok)));
assert(c4res <= 1e-12*c4sc, 'supply ROW NL4-E4c C-E4c (ii): |law - dbase.AU_IV_L| = %.3e', c4res);
c4drop = isfinite(c4Y) & ~isfinite(c4Yl) & (c4f(c4Sl) ~= 0);
assert(~any(c4drop), 'supply ROW NL4-E4c C-E4c (iii): fin() drops a nonzero lagged stock at %d quarters', sum(c4drop));
c4lin = c4f(c4G).*exp(c4Y) + c4f(c4B);  c4x = c4f(c4Sl).*(exp(c4Y) - exp(c4Yl));
c4d = c4L - c4lin;  c4okd = isfinite(c4d) & isfinite(c4x);
c4attr = max(abs(c4d(c4okd) - c4x(c4okd)));
assert(c4attr <= 1e-12*c4sc, 'supply ROW NL4-E4c C-E4c (iv): history - pre-row form ~= the cross term (%.3e)', c4attr);
c4armL = max(abs(c4d(c4okd)));
assert(c4armL >= BAR_L, 'supply ROW NL4-E4c C-E4c arm L: %.3e < BAR_L -- the history stayed at the pre-row form', c4armL);
c4xA = c4f(c4S).*(exp(c4Y) - exp(c4Yl));                                                 % NEG-A: lag dropped
assert(max(abs(c4d(c4okd) - c4xA(c4okd))) > 1e-9*c4sc, 'C-E4c NEG-A did not fire');
assert(max(abs(c4law(c4ok) - c4lin(c4ok))) > 1e-12*c4sc, 'C-E4c NEG-B (unpatched history) did not fire');
c4lawC = c4S.*exp(c4Y) + c4Sl.*exp(c4Yl) + c4B;                                           % NEG-C: lag sign flipped
assert(max(abs(c4lawC(c4ok) - c4L(c4ok))) > 1e-9*c4sc, 'C-E4c NEG-C did not fire');
c4k = find(isfinite(dbase.AU_IB_M.data), 1, 'last'); c4seam = c4d(c4k);
fprintf(fid, '\nROW NL4-E4c CONTROL C-E4c: law==history %.3e; attribution %.3e; arm L %.6e (bar BAR_L); launch seam S=%+.6e $bn = %+.3e of GDP at %s\n', ...
    c4res, c4attr, c4armL, c4seam, c4seam/dbase.AU_YER.data(c4k), char(dbase.dates(c4k)));
```
BAR_L is the literal from A0(b). Disclosed: (ii) is the same maths as A3 on a different, un-fin'd code path. The independent sides of the lockstep are Check H (the joint's text) and WALL 1 (the simulation).

**A5: post-edit C-LIVE-SRC** on the edited supply.mod `AU_IV_L` equation line. The counts are order-independent (the E4a F3 lesson):
- `AU_IV_GAP` 0;
- `AU_IV_STOCK(-1)` 1;
- `AU_YSTAR_L(-1)` 1;
- `AU_IV_STOCK` 2;
- `exp(` 2;
- `AU_BUF_M` 1.

**Hand acts before apply:** snapshot `evidence_E4c/pre/` with:
- every `simulation/estimation/*/parameter-values.inc`;
- `simulation/identities/parameter-values.inc`;
- the block reports and mint files;
- the joint `.mod`s and `dbase_updated.mat`;
- the pilot_gate, tot_parking and fiscal reports.

Also run `nl_baseline_snap` (`NL_TAG=E4cpre`), calibrate HY-S and C-HY on the pre-tree (both must read true), and record the pre-row W3E-R reading.

## §2 PREDICTIONS (the STOPs are named; every other row is a prediction under R129)
| # | prediction | status | what else would produce it |
|---|---|---|---|
| P0 | Every anchor applies exactly once. E0: K-REP0 true; \|S\|/YER(k) ≤ 5e-5 [I: T0 no-shock max 2.77e-2 $bn / 3.9e-5 ⇒ YER ≈ 708 $bn]; H ≈ 1e-2..1e-1 $bn [I] | refusal at ≥ 1e-4 = STOP before any build | K-REP0 false = a stale or already-patched dbase |
| P1 | Pilot ALL PASS by its log. WALL 1 `AU_IV_L` ≤ 1e-6. WALL 2 at machine zero. C-E4c (i)–(iv) pass, arm L ≈ H, and NEG-A/B/C all fire | STOP (clauses 1/4) | WALL 1 also passes if NEITHER the law nor the history changed (not compiled). Arm L, C-LIVE and C-NS separate the two |
| P2 | Check H PASS. The OWNED rows `AU_IV_L`, `AU_TLS`, `AU_TLS_N`, `AU_SD_N`, `AU_GDPI_N` are clean (≤ max(1e-10, 1e-11·scale)). `AU_IV_L`'s n falls by exactly 1 (k0 is no longer evaluable) [I]. H3 unchanged. `--negative` fires | owned-row FAIL = STOP | a breach = history ≠ law (A1/A3 mismatch) |
| P3 | C-PV: every inc byte-identical, identities inc included, and every `h_pac_*`/`pac_*` literal in the joint identical. Mint files differ in stamps only. Report content moves only in supply (the C-E4c line), fiscal (the REST_DEM share, ≤ 0.005 pp), pilot_gate (WALL 1 IV_L), tot_parking (T5b, already FAIL on the record and retired) and the sector-layer prints | any move = STOP | identical incs are also what you get if the estimators did not run; the pilot log's block steps separate this |
| P4 | mod_sha1 changes; parameter and endogenous counts are unchanged; COVERAGE moves by 0 | — | — |
| P5 | HY-S true (`LR_REGIMES=HY LR_ARMS=eps_pop_bar_B`) and C-HY true (`LR_REGIMES=MCE,HY LR_ARMS=eps_c`) before the mini. Mandatory under spec:315 | false = STOP (the §1.-648 class) | — |
| P6 | C-Q1 (`nl_baseline_snap`, `NL_TAG=E4c`, `NL_REF=E4cpre`). **Q1 \|ΔYER\| ≤ 0.005 % = STOP** (this amendment's explicit STOP, E3's §3.7 bound carried over under R129). PE Q1 ≈ W_proj(Q1) − S, largely cancelling [I]. Predictions: \|ΔYER\| ≤ 0.01 % at Q4/8/20/40/100/200; u-gap ≤ 0.005 pp; rate ≤ 1 bp; terminal \|ΔY_GAP\| ≤ \|S\|/YER(k) + 1e-5. Also print ΔYER(Qh) − ΔYER(Q1) (level against drift); its sign is −sign(S) [I, weak] | Q1 = STOP | GE feedback from the seam |
| P7 | The 16-arm mini: 0 new kill-class rows; every arm solves; LR1/LR2 exact (the cross term scales with e^{Y*} and vanishes when IVS returns to baseline [I]); walled dev@T moves ≤ 1e-4. Arm GDP-level changes ≤ 0.005 % (max T0 arm dwedge 3.03e-2 $bn / 708) [I]. Named risk: LR2/eps_ustar_A/HY/AU_KB_NM, \|Δ\| ≤ 1e-3 [I] | clause 2 | "0 new" is also the not-compiled result; C-LIVE and C-NS separate them |
| P8 | pf_phase2 PASS; gates-only ALL WALLS PASS; W3E-R HH_COR within ±4e-4 of the pre-row reading (0.98825 on L162A) [I, weak: ε ≲ 1 % ⇒ \|Δρ\| ≤ (1/50)·ln(1.01/0.99)]; other hosts within ±1e-3 | a REFUSAL is clause 1; the W3E-R wall is clause 3 | — |
| P9 | C-NS arm L on the R0 no-shock ≈ 2.77e-2 $bn, above its 1.386346e-02 bar | STOP if below | 0 = the old law is still compiled |

**P4b.** In `dd_twin/parity/biphasic_legs.csv` (retired D6 parity battery, §1.-580), one pair has twin lobe ratio ≥ 0.95: `eps_ustar,cpi_inflation_qtr_pp` (0.9994; `t1b_sign_ok` 0; label T1b-NEGL) [S]. Two pairs have a cert-side ratio ≥ 0.95, both with `t1b_sign_ok` 1: `eps_g,business_investment_pct` (0.988) and `eps_s,business_investment_pct` (0.972, LOBE-ORDER). No T1 label is scored this phase. Under the refined 3(b), an `INVERTED` label kills only if `t1b_sign_ok` changes 1 → 0.

**D3 knife edges at risk** [I]:
- R0 eps_g dwelling investment +0.3015/−0.3014 (§1.-626). E4c's eps_g PE GDP wedge (~0.003 %) times IH's GDP-growth loading (~0.22) is about 7e-4 pp, 7× the 1e-4 pp lobe gap.
- HY eps_s IH ±1.384 and MCE eps_c IB ±0.704.

None is pre-exempted. The builder lists the pre-tree class cells with lobe ratio ≥ 0.95 from the class table before the build [A].

## §3 CONTROLS (each can be seen to fail; whole series)
1. **E0 K-REP0 and the seam refusal** (A0). It fails on a patched or stale dbase.
2. **C-E4c (i)–(iv) plus NEG-A/B/C** (A4). Arm L fails on an unpatched history.
3. **Pilot WALL 1 on AU_IV_L and WALL 2** (pilot_gate.m:137, :208). These are the simulation side of the lockstep.
4. **Check H PASS with the owned rows, plus NEG-LOCK.** `nl4_e4c_controls.py` imports Check H's `parse_mod`/`translate`/`evaluate` and evaluates the NEW joint `AU_IV_L` equation on `evidence_E4c/pre/dbase_updated.mat`. It must breach Check H's wall, with a max residual equal to H to 1e-9 relative. That is the lockstep's negative.
5. **C-LIVE** on the `[name='AU_IV_L']` equation line of `consumption_joint.mod`, then of `_hyb`, `_mce` and `_pf` once rebuilt (check their mtimes [A]). A5's counts apply, and outside that line `AU_IV_GAP` must still be read on ≥ 2 model lines.
6. **C-NS arm L** (`nl4_e4c_controls.m`, R0, CWD dd_twin/model, the nl4_e4_t0 idiom). On the no-shock path, max|AU_IV_L − (AU_IV_GAP·e^{Y*} + AU_BUF_M)| ≥ 1.386346e-02 $bn (half of T0's 2.772691e-02 [S nl4_e4_t0.txt:49]).
7. **C-PV strict** (`cpv_e4c.py`, with a `--selftest` whose three negatives fire: a perturbed inc, an extra parameter, a deleted block). There is no allowed set.
8. **HY-S and C-HY** (P5), each calibrated first on the pre-tree.
9. **C-Q1** (P6).
10. **C-W3:** ε per window, disclosure only.
11. **Check T PASS; guard sweep clean.** If Check T fires on A2 or A3 text, rephrase the text (construction), never edit the pin.

## §4 KILL CLAUSES
1. PILOT ABORTED by its log, HY-S or C-HY false, a PF own-rate REFUSAL on any host, or Check H FAIL on an owned row (`AU_IV_L`, `AU_TLS`, `AU_TLS_N`, `AU_SD_N`, `AU_GDPI_N`) → STOP (fix the construction).
2. Mini: a new unpinned LR FAIL/MOVING, or an arm NOT SOLVED/ABSENT → REVERT. Check Z growing unadjudicated also falls here.
3. NL4 wave-2 phase battery: a new D0 outside R96/R99; a lost D3 sign; any D5 wall (W3E-R FAIL or VOID); a D2′ implausible cell; LR1/LR2 not exact → REVERT.
   The R8 block holds 0 members (emptied by §1.-323, standing per §1.-324) and exempts nothing at this row; its instrument (the D6 parity battery) is retired (§1.-580). [Corrected 2026-09-27 per verifier (a) on E4b: earlier text said the block was "in force but inert" with "no register entry" emptying it, which misstated §1.-323/-324; no kill changes.]
   - **R8 (§1.-288):** "a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit."
   - **§1.-299 clause 3(b):** "from the next prereg, clause 3(b) reads `T1:INVERTED` as a kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class, pinned OPEN with both lobes' numbers."
4. Any §3 control fails → STOP. This includes any C-PV move, the Q1 C-Q1 bound, C-NS, NEG-LOCK, and the E0 refusal (which means no build at all).
5. Check H breaks an identity this row does not own → fix the construction, never the pin.

A T0 CLOSE-LOW does not apply (T0 read BUILD, §1.-659). Comparator bands are warnings.

## Risks
- **R1, the seam** (finding 2). Bounded by E0. Above 1e-4 it needs a ruling; below it, it is disclosed.
- **R2, fin() and mask handling.** Guarded by C-E4c (i) and (iii).
- **R3, Dynare reordering operands in the joint.** C-LIVE counts tokens, not strings.
- **R4, the Jacobian change on the contemporaneous Y*–K path.** Guarded by HY-S, C-HY and pf_phase2.
- **R5, HH_COR's W3E-R margin after E3r and E4b.** Unknown until the pre-row reading.
- **R6, the D3 knife edges** listed under §2.
- **R7, the unexplained run-1 K-REP miss (5.4e-7 relative, §1.-659).** If C-E4c (ii) reads 1e-7-class, that is a STOP and a diagnosis, never a bar change.
- **R8, a new BGP term** IVS*·g·e^{Y*} when the gap parks, about 3e-6 of GDP [I].
- **R9, the tot_parking T5 SELF-CHECK assert.** It can abort the pilot, but it passes because the component set is unchanged [I].

No pin edit is expected. At landing, regenerating `twin_model_object.json` is the usual hand act [A].

Files:
- /Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/supply.mod
- /Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/supply.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/data/build_dbase.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/data/build_sector_layer.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/parity/twin_baseline.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/parity/tot_parking.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/gates/pilot_gate.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/aux/check_identity_histories.py
- /Users/davidstephan/Documents/AUSPAC/dd_twin/parity/biphasic_legs.csv
- /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e4_t0.txt
- /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/nonlinear_scope_2026-09-26/specs/SPEC_NL4-E3_E4.md
- /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/nonlinear_scope_2026-09-26/PREREG_NL4E3R.md