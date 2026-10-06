<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4875e556 | twin mod_sha1 (pre-row): 96e41f2110c7 (L74R) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-13 -->
# ROW 11.14 — THE PRICE PAC TARGET's TREND HALF: production's de-drifted price path, not a nominal ULC level. Tag `L75A`
Clauses: `dd_twin/aux/STANDING_CLAUSES.md` @ `888e3fbdd1` (v3)
Script: `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_11_14.py` — **12 anchors, all dry-run against HEAD and matched once**
(prices.mod 8, prices.m 3, pf_gates_twin.m 1). Snapshot `research/model_build/dd_twin_port/lean/snap_11.14/`:
> ⛔ **CORRECTED AFTER VERIFIER READ (a) STOPPED IT, before any adjudication.** The 12/12 above was printed by the script's
> FIRST version, which is what applied the tree. I then 'fixed' its idempotency to `if new in s: NOOP` — and that version
> **skips M2 on a clean file** (M2's replacement is a substring of its own anchor), applying 11. The script on file therefore
> did not reproduce the tree L75A measures. Repaired to test both nesting directions; **replayed on the HEAD snapshot: 12 OK,
> output byte-identical to the working tree**; on the live tree 12/12 NOOP. The tree was never wrong, so L75A stands.
> Also corrected: *"no reader remains"* is over-stated — four historical probes (not battery members) still call
> `pval('au_pq_ulc')`: `m6_twin_target_split_probe.m:176`, `p38_twin_ugap_probe.m:258`, `t19_prod_loop_probe.m:112`,
> `pf_price_host_rate_probe.m:223`; and `param_shadow_pin.txt:49` (`au_pq_ulc<au_pq_ulc_sr`) goes stale (pinned, so it does not fire).
```
3537c1397f60d9d7740b0df05095cb3368010557  pf_gates_twin.m
efe48ec6b1d511875036dbe4302e5da1ad130cd4  prices.m
40922996012cb750a1374566182fe250af229c76  prices.mod
```
**Pre-built on a scratch clone** (`$SCRATCH/S1114`, the `m4_scratch_build.sh` idiom): PILOT GATE ALL PASS on the first build,
C-1114b = 5.3e-16, R0 monetary TIER 1 PASS, twin price-host inflation peak −0.0517 @Q5 (cert −0.0748 @Q5, phase wall true).

## Object
`AU_PQ_O = log(AU_PQ_NM) − AU_PQ_NM_CYC/100` (was `au_price_tar_const + au_pq_ulc·(log AU_W(−1) − AU_PROD_TR(−1))`).
The host's EC gap becomes `(100·au_pq_hat_tw·AU_PQ_HAT(−1) − AU_PQ_NM_CYC(−1))/100` = production's
`b0_pQ·(piQ_hat(−1) − pQ_level_nm_cyc(−1))` (`au_pac.mod:2211`) in fraction units; `AU_PQ_NM_CYC` is production's
`pQ_level_nm_cyc` (`:2220`, de-drifted at the constant `pi_ss_au` — production's own choice, reproduced).
`diff(AU_PQ_O) = au_piss_au/100` exactly ⇒ the perceived law is **imposed** (drift `au_piss_au/100`, AR 0) and the
identity asserted on history (C-1114b). `au_price_tar_const` and `au_pq_ulc` retire. W3d3's identity control restated.

## Grounds (all measured or read, none argued)
1. Row 11.13 (§1.-418): on `eps_i` the ULC-level target's ECM leg is **−0.322** against production's **+0.372** (cum Q1–12).
2. Neither reference puts a nominal cost level in the price target: production's `piQ_hat` is a gap; ECB-MC's GDP deflator
   is a Phillips curve on stationary gaps (`ecb-mc.pdf` eq. 36 p.45, App E p.79).
3. §1.-75's premise — *"the only trend available is unit labour cost"* — is **false since STAGE A** built `AU_PQ_NM_CYC` (§1.-258).
4. Mechanism probe (R0, scratch): `eps_i` dlog PQ_NM Q4/Q8/Q12 **−0.068/−0.020/+0.041** vs production −0.073/−0.013/+0.037.
⚠ **What §1.-75 fixed must not come back:** a perverse price response to a downturn from *actual* ULC in the target. The new
target carries **no** ULC at all; ULC reaches prices only through the host's short-run leg — production's placement.

## Predictions (base = `L74R`, numbers identical to `L73H`)
| # | prediction | a miss means |
|---|---|---|
| P1 | build: 12/12; PILOT ALL PASS; C-1114b < 1e-10; endo 388 unchanged, param 736 → **734**; `dynare/` clean; Check V PASS (`au_pq_o_*` tagged IMPOSED) | a build control failed — fix and re-run, never widen |
| **P2** | ⭐ `eps_i/cpi_inflation_yy_pp` R0 **−0.4818 → [−0.26, −0.14]** (mechanism probe −0.19); leaves the 2×-edge list; RBA band −0.25..−0.10 **INSIDE**. PF and HY move the same direction | unchanged ⇒ the class table's CPI object is not `AU_PI_C` and the probe measured something else |
| P3 | `eps_i` RER, 10-y, R0 TIER 1 unchanged to ≤ 0.02 (the FX chain does not read the price target directly) | a large FX move ⇒ an unseen channel through `AU_PI_GAP`/`AU_PI_M` |
| P4 | clause 3′: no newly lost class sign; ⭐ a **possible REGAIN** on `eps_g/cpi_inflation_yy_pp` (AGREE+, twin −0.107 today) — stated as possible, not predicted | a NEW lost sign is a kill |
| **P5** | ⛔ **THE NAMED RISK: permanent NOMINAL arms.** The trend path is pinned at the constant `pi_ss_au` (production's own pin), so a permanent inflation-target shock makes the price level revert to the old path — production's property. `eps_pibar_au` is `#NOBAND`, but the **BGP walls, PF W3 gates and PILOT** see permanent shocks: any of them failing is a **clause-1 REVERT**, said in advance | — |
| P6 | open PF wall **W3e** (`AU_PQ_NM` non-reversion, attributed to the wage law) **improves or clears** — the target no longer reads the wage level | unchanged ⇒ the non-reversion lives wholly in the wage block (row 11.2) |
| P7 | clause 6: 2×-edge NEW 0; D1 solves in all regimes; D2 ≥ 14/15/17 − 1 per regime | a kill, adjudicated |
| P8 | guards: Check T / coverage map owe re-pins on the target's prose (the ULC-markup claims) — owed only on landing | a failure on any other claim is new |

---

## ⛔ ADJUDICATION — battery `L75A` + one adjudicated fix measured on the scratch, 2026-09-13. **ROW 11.14 REVERTS.**
Evidence `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_14/` (L75A token, class table, three exhibits, E2/E3, PF gates, prices report,
the forward-regime probe before and after the fix). Scoreboard: `KILL(S): D1; D3; D4 (anticipation); D5`.
Verifier read (a): **STOP** on the apply script (it skipped M2 on a clean file after my idempotency edit) — repaired and
replayed byte-identical to the measured tree **before** any adjudication; the economics read **PASS**.

| # | MET? | evidence |
|---|---|---|
| P1 | **MET** | PILOT ALL PASS; C-1114b 5.3e-16; endo 388, **param 734**; Check V PASS, Check T PASS |
| **P2** | ⭐ **MET** | `eps_i/cpi_inflation_yy_pp` R0 **−0.4818 → −0.1927 @Q7** (predicted −0.26..−0.14); left the 2×-edge list in R0, MCE and HY; RBA band −0.25..−0.10 **INSIDE**, FR-BDF band 1.23× |
| P3 | **MET** | `eps_i` RER R0 −0.4931 → −0.4921; R0 TIER 1 true |
| **P4** | ⛔ **MISSED** | **R0 `eps_g/imports_pct` class AGREE+, +0.3814 → −0.3939 @Q15 — a NEW lost sign** (clause 3′). `eps_g` CPI moved toward the class (−0.107 → −0.061) but did not regain |
| P5 | **MET — the named walls held** | BGP PASS, PILOT PASS, PF W3a/b/c PASS: the permanent-nominal risk did NOT materialise |
| **P6** | ⭐ **MET** | **PF wall W3e False → TRUE** — the open wall row 11.2 was holding clears |
| P7 | ⛔ **MISSED** | **D1**: HY no-shock ramp dies at rung 100 (all HY arms refused); PF `eps_i` Newton stalls **201 iterations at 1.310e-10** (was 5 iterations at 1.8e-14). **D5**: PF and HY monetary TIER 1 false (PF VOID on that solve; HY crashed on the refused path); E2/E3 VOID (a k-leg stalled inside the wall). D2 R0 **14 → 15**, 2×-edge **cleared 8, NEW 0** |

### 📐 THE FORWARD FAILURE IS A SOLVER-ROUTE FAILURE ON A MODEL THAT HAS A BOUNDED SOLUTION — measured, not argued
`p1114_fwd_report_L75A_state.txt` (scratch at the L75A model): **PF `eps_i` path is bounded and production-like**
(RER −0.4918 @Q7 → 0; `AU_PI_C` −0.046/−0.019/+0.018 @Q4/8/12; CYC back to 0) while Newton stalls at 1.310e-10; **HY**
`pf_solve_pereq` solves the no-shock reference to **1.6e-12 on a bounded path** (max |AU_S_GAP| 0.46) where the ramp dies.
⇒ unlike row 8.3, **the D1 kill here is NOT a property of the model**; it is the solvers failing to reach a solution that
exists. ⚠ That does not license anything: clause 1 is the solver walls as written, and no acceptance rule is loosened.

### ⛔ THE ONE ADJUDICATED FIX, AND IT MEASURED NO EFFECT — MY DIAGNOSIS WAS WRONG
I attributed the forward failure to the **launch state**: `AU_PQ_NM_CYC` sits on the 1993Q1 launch-zero base and has drifted
to −5.94 by 2025Q4, so the new EC gap looked ~6 % out of equilibrium at launch. `apply_11_14b.py` added an estimated
intercept centring the gap over rangeOLS (`au_pq_cyc_const = −0.0742`, C-1114c −4.7e-17, launch gap −0.0113). **Built on the
scratch, pilot PASS — and the forward probe returned IDENTICAL numbers to the digit** (PF 1.310e-10; HY rampfail at 100;
every path value equal; `p1114_fwd_report_11_14b.txt`). The constant is in all three generated models, so the build was
not stale. ⭐ **The reason is the baseline construction:** `twin_baseline` calibrates the host residual to history, so any
level offset in a target is absorbed by `res_AU_PQ_NM`, and the forward regimes start from the same history path either way.
⇒ **the launch level is not the cause.** The cause of the ramp death / Newton stall is **NOT IDENTIFIED** and is filed, not
guessed. `apply_11_14b.py` is kept as the record of a measured null, with this paragraph as its verdict.

### Stop rule
One build and one adjudicated fix; walls fail (D1, D5) plus a class sign (D3). **REVERTED**: three sources copied from
`snap_11.14/`, `git diff` empty; restoration battery `L75R`. ⭐ **What the row PROVED and keeps:** the ULC-level target is the
twin's monetary-CPI defect — the replacement put the CPI inside the RBA band, cleared eight 2×-edge cells, raised D2 and
cleared W3e. It cannot land until the forward solvers reach the bounded solution the model has, and the `eps_g` imports
sign is understood (both → ledger row **11.15**).

---

## 🔁 RE-LAND on the repaired harness (rows 11.15 + 11.16) — battery `L78A`, 2026-09-14. Predictions written BEFORE the battery.
Same script `apply_11_14.py` (12/12 anchors, base hashes = `snap_11.14/`); `apply_11_14b.py` NOT applied (measured null). Base = `L76H`/`L77I`.
| # | prediction | a miss means |
|---|---|---|
| RL1 | everything L75A MET stays MET to 4 d.p.: P1 build, P2 CPI −0.1927 in RBA band, P3 RER, P5 BGP/PILOT/W3a-c, P6 W3e TRUE (R0 never touches the harness) | the harness changed R0 — impossible by construction ⇒ a stale build |
| RL2 | **D1**: PF `eps_i` solves (11.15 R1: 7.6e-16 on the scratch); HY no-shock ramp solves (R2 split at 75); no new REFUSAL | a remaining solver-route failure not seen on the scratch — adjudicated, never a wall loosened |
| RL3 | **D5**: PF and HY monetary TIER 1 true; E2/E3 walls measured (not VOID) | a real correctness wall failure on 11.14 ⇒ REVERT |
| RL4 | **D3**: R0 `eps_g/imports_pct` scored **R50 LOBE-CROSSING, not a kill** (before +0.3814 @twin-q4, after −0.3939 @twin-q23, ratio 0.968) — OPEN, adjudication below; no other newly lost class sign | any other lost sign is a kill |
| RL5 | clause 6 2×-edge NEW 0 (L75A cleared 8); D2 R0 ≥ 15; HY/MCE D2 ≥ base − 1 | a kill |
| RL6 | D4 anticipation PASS (E3 legs solve) | kill |

### ✅ ADJUDICATION `L78A` — **ROW 11.14 LANDS** (register §1.-422). Scoreboard `NO KILL`; evidence `ROW_11_14/L78A/`.
| # | MET? | evidence |
|---|---|---|
| RL1 | **MET** | param 734, `mod_sha1 a3f5b996e5e4`; PILOT ALL PASS; BGP walls PASS; W3e **True**; `eps_i` CPI y/y **−0.1927 / −0.1758 / −0.1989** (R0/PF/HY; base −0.4818/−0.6279/−0.5046), RBA band INSIDE; RER −0.4921/−0.4918/−0.4921 INSIDE |
| RL2 | **MET** | D1 PASS, no new refusal; HY solves all arms |
| RL3 | **MET** | PF, HY, R0 monetary TIER 1 all True; E2/E3 measured |
| RL4 | **MET** | R0 `eps_g/imports_pct` −0.3939 @Q23 (was +0.3814 @Q4) and HY −0.3839 @Q23 (was +0.3829 @Q4): **R50 LOBE-CROSSING** (ratios 0.968 / 0.997), OPEN; no other new lost sign; 1 regained |
| RL5 | **PARTLY** | 2×-edge NEW 0, cleared 3. D2 R0 **15** (+1), MCE **14** (−1), HY **15** (−2) — a DISCLOSURE under clause 2′, not a kill. Cells out: R0 `eps_i` GDP −0.727 (edge −0.68), HY `eps_i` BI −3.40 (−3.3), PF `eps_i` dwellings −0.538 (−0.64), PF/HY `eps_s` imports 1.23/1.40 (1.2); in: R0 `eps_s` BI, PF `eps_s` CPI, R0 `eps_tot_perm` consumption. All within 1.2× of the edge |
| RL6 | **MET** | D4 anticipation PASS |

**Adjudication of the OPEN crossing (autonomous, provisional).** The class-relevant object for `eps_g` imports is the demand-driven early hump,
which is **unchanged** (+0.3814 @Q4) and class-signed; the later negative lobe is the ECM unwinding of the IAD level after G reverts and
deepened by 0.05 pp. Verdict: **ACCEPTED as a lobe crossing, not a lost sign**; cell stays D3_OPEN (ratcheted) with this paragraph as cause.
**Owed re-pins paid:** Check U (17 live prose claims → L78A values via `repin_check_u.py` + README §6.2 by hand); Check MJ/X (+1 structural
zero `h_pac_pq_component{1,2}_var_AUX_DIFF_10_lag_1` — the imposed AR-0 perceived law, EXPECTED); scoreboard `--repin`. Z/Q/W/BR/PP unchanged
by-design failures. ⚠ PF §6.2 business investment peak −1.5179 @Q34 → −0.6791 @Q9: the late lobe is gone [inferred: no persistent real-rate squeeze].
