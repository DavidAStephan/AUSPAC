<!-- model-sha1: 4a329d5e18f9add2231ffa7956f7fda571434856 | written: 2026-09-26 | ladder-analyst; saved verbatim by the orchestrator -->
# SPEC W3E-R: PF wall W3e redesigned to certify neutrality (δg → 0) at a horizon-invariant, fixed calendar window

This is a guard change only. The record L155A (consumption_joint.mod blob 4a329d5e18f9) is untouched and mod_sha1 does not change.

Marks: [S] = read in code or an artefact; [I] = inferred.

The ladder's five kill clauses and the R8 block do not apply: there is no model change. §3's STOP rules take their place.

---

## §0 The object today

**Shock** [S]
- pf_gates_twin.m:124-131 adds `log(1.10)` to `res_AU_PCOM_BAR` at Q1 only. AU_PCOM_BAR is a driftless random walk, and AU_PCOM_L closes `au_lambda_pcom` of its gap per quarter (consumption_joint.mod:2247).

**Solves** [S]
- `S = pf_exhibit_setup(200)` (:38). PESTAR is the no-shock fixed point at 2T = 400, held in both runs (pf_exhibit_setup.m:189-193).
- `ooC = pf_solve_ramp(200,…)` (:51) and `ooP = pf_solve_twin(200, aP, guess ooC)` (:127-131).

**Statistic** (:621-651) [S]
- For each of the 6 hosts in `S.binfo`: `dev = PE_MCE_<h>(perm) − PE_MCE_<h>(control)` over t = 1..200, `pk = max|dev|`.
- DUST if `pk < 1e-8` (:636). Otherwise `r = mean|dev(186:190)|/pk` (:640), with `Wrev = 186:190` from :97.
- Walled `r ≤ 5e-2` only when `ec ≥ 0.05` (:641-643). The verdict prints `  WALL W3e : %s` (:650), and :651 sets `allpass`.

**PE law** (build_joint_mce.m:200-202) [S]
- `PE_t = (1−ec)β·PE_{t+1} + ec·(TGT_t − TGT_{t−1})`, with each host's TGT a log level (the ECM compares `TGT(−1)` with `log(X(−1))`, :159). So δg is in the FRACTION class and no /100 bridge is needed anywhere.
- It follows that dev PE_t = ec·Σ d^j δg_{t+j}, with d = (1−ec)β.

**Why it depends on T** [S]
- The MCE 10-year rate is `(1/40)·Σ_{j=0}^{39} AU_I_GAP(+j)` (consumption_joint_mce.mod:2287).
- Its lead auxiliaries take the terminal value `y(T)`, flat, under 'fp' (pf_solve_twin.m:219-223, 329-330). Q(T−39)..T therefore read a flat-extrapolated I_GAP while the policy gap is still moving; R108 says it converges to about +0.15 pp ann.
- I10Y carries 0.94 of IB_NM's late numerator (P-W1).
- H-b ≡ H-c to 5 digits, so PESTAR is not the cause. At T=260 against 200, δg_IBNM(190) moves −8.68e-6 → −1.39e-5 (+60 %), and every host's ratio moves.

**Consumers — every hit outside the .done history** [S]

| file:line | what it needs |
|---|---|
| check_three_regime.py:957-958 | D5, regex `^\s*WALL W3e : (true\|false)`, first match |
| check_three_regime.py:1176-1179 | `_live_open_walls`, regex `^\s*(?:WALL )?W3e\b.*:\s*(true\|false)\s*$`, first match; feeds the pin writer at :1272 |
| check_three_regime.py:85 | the report path |
| run_pf_battery.m:27 | calls the gate |
| run_step_fast.sh:31/:93, run_step.sh:14/:76 | the battery and its tail-1 token block (run_mini runs no PF gate) |
| freeze_parity_record.py:45 + MANIFEST (`SEALED: yes`) | Check W: the changed report owes a re-freeze citing the new register entry (routine hand act) |
| cutover_package.m:275 | reads only the `PF GATES` token |
| probes/w3e_probe.m:57 | hand-run; reproduces the legacy T=200 ratio, which stays bit-identical, so no edit |
| employment.m:142/314, README.md:1424, coverage_map_pin.txt:82 | historical prose, no action |

- No pin carries a W3e number, and there are no `WALL_OPEN` entries at all.

**Unchanged by this stage:** W1, W2, W3a–c, W3d–W3d9, NC1–NC3, T = 200 for all of them, PESTAR, the shock, solver settings, and every model file.

---

## §1 The redesigned statistic

**δg.** For each host h, in the permanent-minus-control solve at horizon T:
- `dv_t = TGT_h(perm) − TGT_h(ctrl)`
- `δg_1 = dv_1` (pre-shock history is identical, so dv_0 = 0), and `δg_t = dv_t − dv_{t−1}`.
- ⚠ W3d2 prints `diff(dv)(n) = δg_{n+1}` under the label "Qn". The probe asserts this shift (K2).

**Why δg, from theory.** With d < 1, dev PE → 0 if and only if δg → 0. So neutrality is a property of δg alone:
- ec cancels and the PE memory drops out. The X1 question (au_ecm_pac_binv) is moot.
- There is no early-peak denominator. That denominator was the whole of D1/C1b's move (79 % / 114 %).

**(a) Fixed calendar windows and T.** Let `E(W) = max|δg_t|` over t ∈ [W_start, L2_end]. This forward envelope stops a zero crossing (HH_COR, PQ_NM) from faking either decay or growth.
- **G-B (proposed):** M = Q96–105, L1 = Q146–155, L2 = Q196–205, span DW = 50. **T\* = 320, witness 380.**
- **G-A (cheap alternative, measured):** Q56–65 / Q86–95 / Q116–125, DW = 30. T\* = 200, witness 260.
- Why 320/380 [I]:
  - L2 ends 115 q before T\*. The 10y direct-truncation zone at T\* is Q281–320, 76 q past L2.
  - 380 ≤ 400 keeps S200's 400-row map. The `a.uref` assert (pf_solve_twin.m:136) holds, and H-b ran at 260 on it [S].
  - T_valid is 520.
- **Invariance.** `inv(T1,T2) = max over scored h, W∈{M,L1,L2} of |E^{T2}−E^{T1}|/E^{T2}`. INVARIANT ⇔ inv < 1e-2, AND no host is DUST at one horizon and scored at the other.
- If the contamination root is ≤ 0.99, a 1 % witness bounds the verdict's own truncation error at ≲2.5 % per envelope, i.e. |Δρ̂| ≲ 1e-3 under G-B [I]. Disclose this; do not tune on it.

**(b) The neutrality bar (N1, walled).**
- `ρ1 = (E(L1)/E(M))^(1/DW)`, `ρ2 = (E(L2)/E(L1))^(1/DW)`.
- **PASS ⇔ max(ρ1, ρ2) ≤ ρ̄ = 0.995.**
- The bar admits any dominant late growth mode with half-life ≤ 138 q. That is **twice the slowest designed mode's 74 q**, which is the rule, not a speed target.

Known modes against G-B's 50-q ratio (bar ρ̄^50 = 0.778):

| mode | root | 50-q ratio | verdict |
|---|---|---|---|
| NFA | 0.9817 | 0.397 | PASS |
| capital, 1−δ_k | 0.9866 | 0.510 | PASS |
| D3 nominal | 0.9896–0.9907 | 0.59–0.63 | PASS |
| LD1 u-gap approach | ≈0.989 [I, from W3d5 at T=200 + LD1 R0 −0.0747 @Q400] | ≈0.58 | PASS |
| a permanent growth change (δg → c ≠ 0 dominant) | — | 1.000 | FAIL |

These verdicts are correct under the ruling: every listed mode is stationary by design, so its growth effect is summable. LD1's permanent u-gap and D3's permanent price level are LEVEL effects, disclosed under R108/D3; they are not growth non-neutralities.

- **Why it is not a speed test in disguise:** the bar sits at 2× the model's own slowest designed mode, not at an economic speed. The old wall capped half-lives at about 37–47 q.
- **Stated limit — the loose-bar trap.** A permanent component whose share of E(L1) is ≤ ρ̄^DW (0.778 for G-B, 0.860 for G-A) can hide behind a decaying transient. Hence N2.
- **N2 (REPORTED, not walled):** the Aitken limit from signed window means g_M, g_L1, g_L2: `ĉ = (g_M·g_L2 − g_L1²)/(g_M + g_L2 − 2g_L1)`.
  - It is exact for c + bρ^t on equal, equally spaced windows. Print `ĉ/E(L2)`.
  - "ill-conditioned" if the three signs differ or `|den| < 1e-3·|g_M|`.

**(c) Controls.**
- **Calibration hosts:** IH and N_MKT, as the brief rules. VALID only if both are invariant, PASS, and are "comfortable": **max ρ ≤ 0.990** (half-life ≤ ½ the bar's).
  - ⚠ "Fast host" by ec is not fast in δg: ec cancels. N_MKT's target carries LD1's labour legs (§1.-636), and its W3d2 δg decays at only 0.987–0.993 [S numbers, T=200].
- **K5, known answer:** AU_IB_M's δg is a pure `(1 − au_lambda_pcom)` root.
  - W3d2 gives 5.430e-5 → 2.799e-7 → 2.132e-11, which matches 0.9^50 and 0.9^90 to 4 digits [S].
  - Test: ρ over [Q21–25 → Q56–60], end Q60, DW 35, must equal `1−pval('au_lambda_pcom')` ± 1e-3.
  - Its negative: fed the target LEVEL instead of δg, it must read > 0.999.
- **NC4, synthetic N1 power:** add `c = 20·E_h(L1)·sign(δg_h(L2_end))` over the whole series t ≥ 1.
  - Every scored host must FAIL: ρ2 ≥ (19/21)^(1/DW) = 0.9980 for G-B, 0.9967 for G-A.
  - It is guaranteed arithmetically, and it exercises the verdict path.
- **NC-R, real, whole chain (probe; gate per §5 D4):** `aR.Xall(1:end, ipc) += 2.5e-4` gives a permanent pcom growth change (about +8 % by Q320).
  - IB_M must FAIL with ρ ≥ 0.999, and N2 ĉ must be within 5 % of 0.9949·2.5e-4 [I, via W3d's imposed elasticity].
- **PC, positive:** W2's transitory monetary shock solved at T\*. Every host must be PASS or DUST.
- **NC-S2 (probe):** inject c = 0.5·E(L2). Where N2 is conditioned, it must return ĉ within ±20 %.

**(d) Dust and the ec cut.**
- DUST ⇔ `peak|δg| < 1e-10` OR `E(L1) ≤ 1e-6·peak` OR `E(L2) < 1e-12` (the numerical floor; the probe measures it via K-G). DUST = PASS ("converged").
- The dust floor can hide only roots ≤ 0.909 (0.909^145 ≈ 1e-6), all far from ρ̄. IB_M: 0.9^145 ≈ 2e-7 → DUST.
- **The ec cut is dropped for the wall** (ec cancels in δg). All six hosts are walled. Every live ec is ≥ 0.096 [S], so the record's host set does not change. The legacy peak-dust rule (1e-8) stays on the reported legacy ratio.

**(e) Legacy.** `mean|devPE(186:190)|/peak` is printed REPORTED at T = 200 (the current arithmetic, bit-identical) and at T\*, side by side, per host with ec.

**Witness VOID.** If any T\*/T\*+60 solve has relres ≥ 1e-10, or the witness is not invariant, or K5/K5-neg/NC4 fails: set `void = true` and print `WALL W3e : false`. An incomplete artefact never counts as a pass.

---

## §2 Pre-registration (L155A; G-B T\*=320)

Bands come from W3d2 at T=200 and H-b at T=260, both truncation-contaminated late [I].

| host | max(ρ1,ρ2) band | verdict | basis | what else would produce it |
|---|---|---|---|---|
| HH_COR | 0.980–0.993 | PASS | Q100→Q190 0.9872 | an unconverged hump near Q146 would push ρ1 up |
| IB_M | DUST | PASS | exact 0.9 root | a wrong target index (K5 separates) |
| IB_NM | 0.978–0.992 | PASS | Q50→100 0.9912; Q100→190(T=260) 0.9824; Q190→250 0.980 | residual 10y truncation (the witness separates) |
| IH (control) | 0.965–0.985 | PASS, comfortable | Q100→190 0.9755 | — |
| N_MKT (control) | 0.983–0.994 | PASS; **comfort AT RISK** | 0.9866 / 0.9931 | the LD1 labour channel, not a defect |
| PQ_NM | ≤ 0.990 (low confidence) | PASS | 0.9797, then a sign flip | the envelope sits on the second lobe |

- **Record: PASS**, with worst host IB_NM or N_MKT and a margin to 0.995 of about 0.001–0.015. Any host FAIL under a VALID construction means L155A carries a permanent-shock growth effect decaying slower than half-life 138 q, or not at all. That is a real neutrality defect by the ruling's own definition: STOP, the apply script is not run, and the model route (e.g. §1.-636's C2 neutral rate) is the principal's.
- **Invariance at (320, 380):** about 60 % likely [I]. Fallback (380, 440) needs S260, i.e. a second setup in the gate, so the apply script refuses it (STOP → principal).
- **G-A:** expected to read ρ1 ≈ 1.000 on HH_COR and/or IH [I]. Their |δg| still RISES Q50→Q100 (HH_COR 1.6e-6→1.9e-5; IH 2.5e-6→3.0e-6) [S], so the envelope peak falls inside L1. That is a transition read as non-decay, i.e. a speed artefact.
- **D1 / C1b:** the anatomy moved the late PE mean by +0.27 % / −0.22 % and the early peak by 1–2 %. W3E-R reads no early window, so ρ moves by ≲ 2e-4 [I]. They read the record's verdict and re-land only if the record passes; the new statistic is insensitive to what tripped them.
- **Legacy at T\*:** no basis to predict. It was 0.110 at 260 — reported, not predicted.

---

## §3 Probe first: `research/model_build/programmes/nonlinear_scope_2026-09-26/w3e_redesign_probe.m` (record, unchanged)

**Contract:** CWD dd_twin/model, called by name, caffeinate, clean tree, one MATLAB at a time, never beside a battery; PF_SETUP_CACHE=1 allowed.
- Reuse w3e_horizon_probe.m's scaffolding and local functions (explicit args; frep is never called inside a local).
- Report `w3e_redesign_probe_report.txt`, with tic/toc per solve.

**Ordered arms**
1. **P0.** Blob == 4a329d5e18f9 (K0); `S=pf_exhibit_setup(200)`.
2. **P1 (T=200).** `ooC=pf_solve_ramp`, `ooP` exactly as the gate does it.
   - K1: the six legacy ratios equal the report to 2e-4.
   - K2: δg(51/101/191) equal W3d2's printed Q50/Q100/Q190 to 1e-3 relative (the shift).
3. **P2, chain.** Controls grown by `pf_grow_continue` in 60-q steps (200→260→320→380; the W1 chain-B device, pf_gates_twin.m:60); permanents at 260/320/380 with guess = the same-T control.
   - K3: at 260, δg_IBNM(190) = −1.3896e-05 and legacy IB_NM = 1.1039e-01 (H-b, ramp-built) to 1e-4.
   - K-G: `pf_solve_ramp(320)` control against the chained 320, paths to 1e-8 relative (W1's bar). max|Δδg| per host = the noise floor; STOP if any scored E(L2) < 100× it.
4. **P3 (only if (320,380) is not invariant).** S260 = pf_exhibit_setup(260); chain 380→440. Report only.
5. **P4, statistics.** G-A at {200, 260}; G-B at {260, 320, 380(, 440)}. Per host: peak, E(M,L1,L2), ρ1, ρ2, DUST, N2. inv for G-A(200,260), G-B(260,320), (320,380), (380,440).
6. **P5, selection** (verdict-blind; fixed now):
   - G-A if inv(200,260) passes AND on both controls |ρ1−ρ2| ≤ 0.003 (the windows sit in the controls' single-mode tail).
   - Else G-B at the smallest T\* ∈ {260, 320} with inv(T\*,T\*+60) passing.
   - Else fallback measured, but `SELECTED: NONE-IN-MAP`.
7. **P6, controls at the selected T\*:** K5 and its negative, NC4, NC-S2, PC (W2 shock at T\*), NC-R (ramp).
8. **P7, verdict table** for the record; legacy at 200 and T\* side by side; a timing table (sum of the selected geometry's extra solves = the battery delta).

**Token:** `SELECTED: geometry=G-x T*=n witness=n M=a-b L1=a-b L2=a-b DW=n RHO=0.995`, then `W3E-R PROBE: VALID | record: PASS|FAIL` or `W3E-R PROBE: STOP -- <reason>`.

**STOP if any of:**
- any K fails;
- any relres ≥ 1e-10 (VOID arm);
- K5-neg, NC4 or NC-R does not fire, or PC fails;
- a control is non-invariant, fails, or has max ρ > 0.990;
- nothing is invariant within the map;
- record FAIL;
- the tree is dirty.

Principal-facing runtime: about 60–90 min [I; H-a+H-b 35 min, H-c 40 min measured].

---

## §4 `research/model_build/programmes/nonlinear_scope_2026-09-26/apply_W3E_REDESIGN.py`

**Pre-asserts**
- The probe report exists with `W3E-R PROBE: VALID | record: PASS`.
- `SELECTED` is exactly one of the two pre-registered geometries with T\*+60 ≤ 400; else refuse ("fallback needs a second setup — principal").
- Blob 4a329d5e18f9 now.
- Every anchor occurs exactly once; `--root` is supported, and the script writes only where its path points (memory trap).

**File `dd_twin/gates/pf_gates_twin.m`**

**E1.** After the anchor `% (§1.-66 — MATLAB segfaults at teardown after PF runs).` insert:
```
% ⚖ W3E-R (register §1.-6xx, ruling Rn): W3e certifies a MODEL property -- after a permanent LEVEL shock each PAC
% host's TARGET GROWTH returns (dg -> 0) -- on fixed calendar windows at a horizon whose witness T*+60 must agree
% to 1%. The pre-W3E-R speed ratio is REPORTED at T = 200 and T*. R6's rule (no pin cites a number here) stands.
```

**E2.** After the anchor `report = fullfile(root, 'gates', 'pf_gates_twin_report.txt');` insert (values from SELECTED, printed by the script):
```
W3R_T = 320; W3R_TW = W3R_T + 60;                  % W3E-R verdict horizon, invariance witness (probe SELECTED)
W3R_W = [96 105; 146 155; 196 205]; W3R_DW = 50;   % fixed calendar windows M, L1, L2
W3R_RHO = 0.995;                                   % ruling Rn: half-life 138 q = 2x the slowest designed mode
```

**E3.** Replace these two lines:
- old: `frep('HORIZON DISCLOSURE (§1.-85): forward numbers carry ~1.2e-04 relative. Trend-OFF\n');`
- old: `frep('baseline; T = 200 inside coarse T_valid = 520; fine-Q59 caveat disclosed.\n\n');`

with:
```
frep('HORIZON DISCLOSURE (§1.-85): forward numbers carry ~1.2e-04 relative. Trend-ON\n');
frep('baseline (§1.-88); T = 200 (W1-W3d, legacy W3e), W3E-R at T* = %d (witness %d); coarse T_valid = 520; fine-Q59 caveat disclosed.\n\n', W3R_T, W3R_TW);
```

**E4.** Replace `on res_AU_PCOM, parity 2''s shock;\n');` (:145) with `on res_AU_PCOM_BAR, the TREND residual since P63; parity 2''s shock;\n');`.

**E5.** Replace the block from `% W3e: PE reversion under the permanent shock; slow-ec hosts reported, not walled` through `if ~w3e, allpass = false; end` (:621-651, asserted as one verbatim block) with:
```
% W3E-R (see header). Inline loops only: a script-local function cannot see frep (trap 20).
assert(W3R_TW == W3R_T+60 && W3R_TW <= 2*T && W3R_W(3,2) <= W3R_T && mod(W3R_TW-T,60) == 0, 'pf_gates_twin: W3E-R geometry');
w3h = S.binfo.hosts; w3n = S.binfo.n_hosts; w3leg = nan(2, w3n); w3ok = true;
w3sol = struct('T', {}, 'C', {}, 'P', {}); if W3R_T == T, w3sol(1) = struct('T', T, 'C', ooC, 'P', ooP); end
w3C = ooC; w3Tc = T;
for Tn3 = (T+60):60:W3R_TW
    bg = S.fullb; bg.guess = pf_grow_continue(w3C.endo_simul, S.mlP, w3Tc, Tn3, S.a.mldP);
    [w3C, dg3] = pf_solve_twin(Tn3, S.a, bg); w3Tc = Tn3; w3ok = w3ok && dg3.relres < 1e-10;
    if any(Tn3 == [W3R_T W3R_TW])
        bp3 = S.fullb; bp3.guess = w3C.endo_simul; [w3P, dp3] = pf_solve_twin(Tn3, aP, bp3);
        w3ok = w3ok && dp3.relres < 1e-10; w3sol(end+1) = struct('T', Tn3, 'C', w3C, 'P', w3P); %#ok<AGROW>
    end
end
w3E = nan(2, w3n, 3); w3rho = nan(2, w3n, 2); w3dust = false(2, w3n); w3g = cell(2, w3n); w3lv = cell(2, w3n);
for s3 = 1:2
    Ts = w3sol(s3).T;
    for k = 1:w3n
        jm = find(strcmp(pen, ['PE_MCE_' w3h{k}]), 1); assert(~isempty(jm), 'pf_gates_twin: no PE state for %s', w3h{k});
        dpe = w3sol(s3).P.endo_simul(S.a.ipe(jm), S.mlP+(1:Ts)) - w3sol(s3).C.endo_simul(S.a.ipe(jm), S.mlP+(1:Ts));
        if max(abs(dpe)) >= 1e-8, w3leg(s3,k) = mean(abs(dpe(Wrev)))/max(abs(dpe)); end   % legacy, REPORTED
        it = find(strcmp(M_.endo_names, S.binfo.target{k}), 1); assert(~isempty(it), 'pf_gates_twin: target %s', S.binfo.target{k});
        dv = w3sol(s3).P.endo_simul(it, S.mlP+(1:Ts)) - w3sol(s3).C.endo_simul(it, S.mlP+(1:Ts));
        g3 = [dv(1), diff(dv)]; w3g{s3,k} = g3; w3lv{s3,k} = dv; pk3 = max(abs(g3(1:W3R_W(3,2))));
        for w = 1:3, w3E(s3,k,w) = max(abs(g3(W3R_W(w,1):W3R_W(3,2)))); end
        w3rho(s3,k,:) = [(w3E(s3,k,2)/w3E(s3,k,1)), (w3E(s3,k,3)/w3E(s3,k,2))].^(1/W3R_DW);
        w3dust(s3,k) = pk3 < 1e-10 || w3E(s3,k,2) <= 1e-6*pk3 || w3E(s3,k,3) < 1e-12;
    end
end
```
The remainder of E5, specified line by line:
- The legacy at T=200 is `w3leg(1,:)` only when `W3R_T == T`. Otherwise compute it from `ooC/ooP` with the same two lines, so the T=200 numbers stay bit-identical to today (K-APPLY-a).
- **Header print:** `'  W3E-R NEUTRALITY: dg of each PAC host''s TARGET, permanent minus control; windows M=Q%d-%d L1=Q%d-%d L2=Q%d-%d; T* %d, witness %d; PASS iff max(rho1,rho2) <= %.3f (half-life %.0f q)\n'`.
- **Host loop** (`w3e = w3ok; w3inv = 0;`): a DUST mismatch between s3=1 and s3=2 makes `w3invok = false`. For non-DUST hosts: `w3inv = max(w3inv, max(abs(w3E(2,k,:)-w3E(1,k,:))./w3E(2,k,:)))`, `ok1 = max(w3rho(1,k,:)) <= W3R_RHO`, `w3e = w3e && ok1`.
- **Host row:** `'    %-10s ec %.4f rho1 %.4f rho2 %.4f E(M) %.3e E(L1) %.3e E(L2) %.3e N2 c/E(L2) %s  %s\n'`, ending in `PASS`/`FAIL`/`DUST (converged)`. N2 is inline Aitken on signed means over each window, printing `%.3f` or `ill-conditioned`.
- **Legacy row:** `'    %-10s ec %.4f legacy speed ratio (REPORTED) T=200 %.3e | T*=%d %.3e\n'`.
- **K5** (k = AU_IB_M), on `w3g{1,k}`: `(max|g(56:60)|/max|g(21:60)|)^(1/35)` against `1-pval('au_lambda_pcom')`, tolerance 1e-3; the negative uses `w3lv{1,k}` and must be > 0.999. Print `'  W3E-R K5 known root AU_IB_M %.4f vs %.4f : %s | level-fed %.4f > 0.999 : %s\n'` with PASS/FIRES words.
- **NC4:** on each non-DUST host at s3=1, recompute with `g3 + 20*w3E(1,k,2)*sign(g3(W3R_W(3,2)))`; every host must exceed `W3R_RHO`. Print `'  W3E-R NC4 synthetic permanent component: %d of %d scored hosts FAIL : %s\n'` (FIRES / DOES NOT FIRE); zero scored hosts counts as does-not-fire.
- **Witness:** `'  W3E-R WITNESS T* vs T*+60: max envelope move %.2e (bar 1e-2) : %s\n'` (INVARIANT / NOT INVARIANT -- VOID).
- **Close:**
```
if ~(w3ok && w3invok && k5ok && k5neg && nc4), void = true; w3e = false; end
frep('  WALL W3e : %s\n\n', string(w3e));
if ~w3e, allpass = false; end
```

**Report-line rule (asserted by the apply script on the new text):**
- No new line may start (after whitespace) with `W2`, `W3a`, `W3b`, `W3c` or `W3e`, except the single `WALL W3e` line.
- No new W3E-R line may end in `true`/`false`. Every line starts `W3E-R`, an indent + host, or `WALL`. Python is case-sensitive, so `W3E` never matches `W3e\b`.
- Name hygiene: only `w3*` names and `Tn3`, never `dev`, `T`, `r`, `aP`. `dev` is reused at :273/:634, and NC3 reads `T` and `aP`.

**File `dd_twin/aux/check_three_regime.py` (E6, recommended)**
- At :957, replace `m = re.search(r'^\s*WALL W3e : (true|false)', pg, re.M)` with a `re.findall` of `^\s*WALL W3e : (true|false)\s*$`. Exactly one match → that verdict; otherwise None ('NOT PARSED'). The token and D5's semantics are unchanged.
- Apply the same count-once at :1176 for W3e.

**Post-apply (principal's run)**
1. `python3 dd_twin/aux/check_twin_claims.py` (Check T). New text avoids the class D/X/R phrases ("has no", "held fixed/flat", "never moves", "no reader", "is exogenous", "cannot reach"); any hit is reworded, never pinned.
2. `probes/run_pf_gates_only.m`. K-APPLY-a: the T=200 legacy column equals today's report. K-APPLY-b: the ρ/E values equal the probe's to 1e-10 relative.
3. Check W re-freeze and the register entry.
4. Battery delta for G-B: 3 grown controls + 2 permanents ≈ +10–30 min per phase battery [I; the probe's timing table states it]. For G-A: 1+1 ≈ +5–12 min. No change to run_step*.sh or run_pf_battery.m.

Pins: none. mod_sha1: unchanged. Check I/P: no RDP claim mentions W3e [S].

---

## §5 Decisions for the principal

1. **Adopt W3E-R.** Walled N1 on all six hosts at ρ̄ 0.995; legacy ratio reported; a failed witness is VOID and reads false. **Recommend yes**, only after the probe token reads `VALID | record: PASS`.
2. **Geometry.** The brief prefers the cheaper G-A; the pre-registered rule adopts it only if the controls show tail behaviour. **Recommend G-B regardless**: G-A's windows sit in the transition (the HH_COR and IH humps) and hide a larger unit-root share (0.86 against 0.78).
3. **N2 (Aitken permanent share).** Report now; promote to a wall (e.g. |ĉ| ≤ 0.5·E(L2)) after two batteries in which it is conditioned on every scored host. **Recommend.** This closes N1's stated masking limit.
4. **NC-R in the gate** (+1 warm solve): the only control showing the whole chain can see a model-level growth change. **Recommend yes.**
5. **If N_MKT is not "comfortable"** (max ρ > 0.990), the redesign is INVALID as specified. This needs your ruling: accept N_MKT as a slow-but-passing host with K5 plus IH as the calibration controls, or stop.
6. **If the record FAILS** a VALID construction: do not land. It is a neutrality defect in L155A; the model route (e.g. §1.-636 C2) is a ruling. An OPEN-KNOWN ratchet on W3e would also be a ruling.
7. **D1 and C1b** re-land by battery after W3E-R, with no new margin needed (§2). Optional probe arms A1/A2 in scratch clones first.
8. **Not proposed:** widening the 5e-2 wall, and X1 (au_ecm_pac_binv) — δg makes ec irrelevant.

---

## Amendment 1 — verifier read (a) STOPPED on three lines (2026-09-26); resolutions (orchestrator), BEFORE any run

**STOP 2 (geometry not fixed) — RESOLVED: G-B only, fixed now.** M = Q96–105, L1 = Q146–155, L2 = Q196–205, DW = 50, T\* = 320, witness 380. §3 P5's selection branches, the G-B-at-260 path and §5 D2 are STRUCK. G-A and G-B at 260 are still MEASURED by the probe and printed as REPORTED information only, and they never select anything. If (320, 380) is not invariant, the probe prints `W3E-R PROBE: STOP -- witness not invariant at (320,380)` and the principal is asked. Nothing falls back.

**STOP 3 (control set undetermined) — RESOLVED: NC-R IS IN THE GATE.** E5 carries one more warm solve at T\*: the permanent arm plus a permanent pcom GROWTH change (`Xall(1:end, ipc) += 2.5e-4`, guess = the T\* permanent path). AU_IB_M must read max ρ ≥ 0.999 (FIRES). If it does not fire, the gate is VOID and prints `WALL W3e : false`. The header print names NC-R as the gate's data-path negative control. K5-neg is kept but relabelled "arithmetic sanity (reads 1.0 for any monotone level)", not counted as power. NC4 is relabelled the same way.

**STOP 1 (ρ̄ not justified independently of the record) — PUT TO THE PRINCIPAL BEFORE THE PROBE RUNS.** E2 carries `W3R_RHO` from the ruling, not a pre-filled 0.995. The probe computes and prints every ρ WITHOUT a bar. It prints the record verdict under the ruled ρ̄ only, and the rule is fixed before the run. Disclosed: under 1× the D3 mode (ρ̄ 0.9907) the pre-registered bands for N_MKT (0.983–0.994) and IB_NM (to 0.992) straddle the bar.

**Amendments folded in:**
- K5's "pure (1−λ_pcom) root" is CONDITIONAL on dev AU_ELS_L ≡ 0 (AU_IB_M_O = const + au_ibm_cf_load·AU_CF_IBM_GAP + au_ibm_leff·AU_ELS_L, consumption_joint.mod:2235-2238). The probe asserts max|dev AU_ELS_L| < 1e-12 before scoring K5.
- The witness bound is CONDITIONAL: the probe prints the implied contamination root from the (T\*, T\*+60) envelope pair per host beside the invariance number.
- **Lobe reading, pre-registered:** for every host the probe prints, per window, the argmax quarter of |δg| and the sign of the signed window mean. A FAIL with the L1 argmax strictly inside L1 and a sign change between M and L2 is labelled `LOBE-CANDIDATE`; a FAIL with one sign across M, L1 and L2 and argmax at each window's start is labelled `GROWTH-CANDIDATE`. The label informs the principal and changes no verdict. A record FAIL is a STOP either way.
- E3's "Trend-OFF" → "Trend-ON" is a fact fix outside W3e's scope; it is kept and named in the register entry.
- The gate prints the K-G measured noise floor beside the absolute 1e-12 dust floor.
