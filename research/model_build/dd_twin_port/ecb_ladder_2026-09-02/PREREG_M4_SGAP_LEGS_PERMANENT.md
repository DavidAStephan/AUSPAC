<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-05 -->
<!-- twin (shipped, at filing, L35R): endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63 -->
<!-- NOTHING IS SNAPSHOTTED for this stage. Row M4 is a PARKED-PHASE MEASUREMENT (§0 I of the
     spec): no file under dynare/, dd_twin/blocks/, dd_twin/model/, dd_twin/parity/, or any pin
     is edited by either probe. PART (a) (production) is read-only against the REAL repo's
     dynare/ (compiling writes only its own gitignored build artefacts). PART (b) (twin) runs
     against a SCRATCH clone rebuilt to the L35B model (mod_sha1
     74ec895497d317f25150ffd14ae47476e6f8ed55); the REAL repo's shipped
     dd_twin/model/consumption_joint.mod (mod_sha1 6d584195df63) is asserted unchanged at the
     START and END of the twin probe (T10/P7/C-M8) rather than snapshotted, because nothing in
     the real tree is ever written. -->
<!-- inputs: STAGE_SPEC_M4_SGAP_LEGS_PERMANENT.md (this prereg's §0/§1/§2/§3/§4 are pasted from
     it VERBATIM, per BUILD instruction; §6 is carried BY REFERENCE, not restated);
     dd_twin/probes/m2_r8_channel_probe.m (PART (a) template); dd_twin/probes/cq16_sgap_legs_probe.m
     (PART (b) template); PREREG_1_9_T20_TARGET_LAG.md + apply_1_9.py (idiom shape) -->
<!-- filed against: §1.-324 re-land condition (a) (the L35B adjudication's rlong-vs-CPI
     hypothesis); ADOPTED rulings in force: R10-P (§1.-319), R13-P (§1.-320); Phase 3 stays
     PARKED throughout (this stage changes no membership, no pin, no model file). -->

# PREREG — LADDER ROW **M4**, a PARKED-PHASE MEASUREMENT (no model change). Tag **M4A**.

Analyst (Opus) spec, filed VERBATIM by the orchestrator, 2026-09-05. Coder: this session
(Sonnet). Filed against §1.-324 re-land condition (a).

**Deliverable:** which term of the twin's six-leg `AU_S_GAP` owns **−0.522802 @Q8**
(`eps_ustar`/RER, cert **+0.037799 @Q10**) and **−0.507922 @Q8** (`eps_pop_bar`/RER, cert
**+0.032891 @Q11**), and whether it is the `(AU_PI_C − au_pi_ss)` CONSTANT-base term through the
rlong leg's 8.889 %-per-%/q LR gain. Nothing is edited, nothing is ruled here.

## §0 THE OBJECT

**A. The two shocks.** Both PERMANENT supply shocks. `eps_ustar` = NAIRU −1pp, production base
`ustar_q1 = Y(u_star_gap,1)`, target **−1.00** (`make_shock_csvs.m:62,104`) [stated]; twin arm =
`shock_defs.m:34-36` ARM A, `'level'` on `AU_UBAR`, base `q1_AU_UBAR`, PRIMARY. `eps_pop_bar` =
population +1 %, production base `pop_lr = Y(ln_Leff_cyc,399)`, target **0.01** (`:64,106`)
[stated]; twin arm = **ARM B** (`shock_defs.m:43-45`), `'level'` on `AU_POP_L`+`AU_NSUP_L`+
`AU_LSUP_L`, base `lr_AU_ELS_L`, PRIMARY. **ARM A of `eps_pop_bar` (`:40-42`) has a base that is
expected EXACTLY ZERO by design** — selecting it is the trap in §1(b) T1.

**B. Production, `au_pac.mod:2878`, six legs** (values as ported/quoted; PART (a) prints the
compiled ones, never typed):
`s_gap = rho_s*s_gap(-1) − alpha_s_uip*pv_i_uip + alpha_s_pi*(pi_au_gap−pi_us_gap) −
beta_s_tot*pcom_gap − alpha_s_rlong*BRACKET(-1) − (1−rho_s)*alpha_s_nfa*(nfa_gdp(-1)−
nfa_bar(-1))`, with `BRACKET = ((i_10y_eh−cp_gap−i_ss−tp_ss)−(pi_c−pi_ss_au)) −
((ibar_us−i_ss_us+ustp_gap)−(pi_us−pi_ss_us))` [stated, spec v3 §0 Part F / `m2_r8_channel_probe.m:29-36`].
`alpha_s_rlong = 0.02`, `alpha_s_pi = 0.01`, `rho_s ≈ 0.775` [stated for the first two
(`au_pac.mod:1245`, spec v3 §0); `rho_s` [inferred] from `financial.mod:288` "PORTED from
rho_s" — **PART (a) must print it**]. LHS `s_gap` is **FRACTION**; every bracket term is
**PERCENT %/q**; SS of every deviation term is 0 by linearisation. Certified column =
`100*s_gap + s_bar` (`make_shock_csvs.m:128`) [stated, via the `equivalence_legs` why-note].

**C. Twin, two states of the object.**
- **SHIPPED (`financial.mod:375-389`, mod_sha1 `6d584195df63`)** — five legs, **no rlong**:
  `au_s_rho*AU_S_GAP(-1) − au_s_uip*AU_I10Y_GAP − au_s_tot*(AU_PCOM_L−AU_PCOM_BAR) +
  au_s_pi*AU_PI_GAP − au_s_pi*AU_PI_US_GAP`, with `au_s_rho=0.775`, `au_s_uip=1.00` (ESTIMATED,
  on the CONTEMPORANEOUS 10y gap), `au_s_tot=3.00`, **`au_s_pi = pprod('alpha_s_pi') = 0.01`**
  (`financial.m:249`, `financial.mod:279`) [stated]. LHS `AU_S_GAP` is **PERCENT** (100·log).
- **L35B (scratch, mod_sha1 `74ec895497d317f25150ffd14ae47476e6f8ed55`)** — six legs, compiled
  verbatim: `AU_S_GAP = AU_S_GAP(-1)*au_s_rho − au_s_uip*100*AU_PV_I_UIP −
  au_s_tot*(AU_PCOM_L−AU_PCOM_BAR) − au_s_rlong*AU_RLONG_DIFF(-1) + au_s_pi*AU_PI_GAP −
  au_s_pi*AU_PI_US_GAP + res_AU_S_GAP`, `au_s_rho=0.775 au_s_uip=0.0185 au_s_tot=3.0
  au_s_rlong=2.0 au_s_pi=1.0` [stated, `cq16_sgap_legs_report_L35B.txt:14,22`];
  `AU_RLONG_DIFF = AU_PV_I + AU_TP_GAP − (AU_PI_C − au_pi_ss) − (AU_IBAR_US − au_iss_us +
  AU_USTP_GAP − (AU_PI_US − au_piss_us))` [stated, `:18`].

**D. THREE THINGS CHANGED BETWEEN THEM, NOT ONE — and this is why M4 is not confirmatory.**
(i) the uip leg re-pointed `AU_I10Y_GAP → 100*AU_PV_I_UIP` at `au_s_uip 1.00→0.0185` (rows
3.1+3.2); (ii) **`au_s_pi` 0.01 → 1.00** (row 1.3 / Part D, the `S_BRIDGE` ×100) — a **100×
amplification of the pi_dom leg**; (iii) the NEW rlong leg (row 3.3). The L35B adjudication's
leading hypothesis names only (iii) [stated, §1.-324 re-land (a)]. **(ii) is an equally-sized
candidate owner and M4 must separate them**, because both are fed by the same object: the
twin's weak CPI on these shocks.

**E. LR gains on the certified column, both sides — MATCHED, so the gain is not the wedge.**
Twin: rlong `2.00/(1−0.775) = 8.889` %-of-RER per %/q; pi_dom `1.00/0.225 = 4.444` (shipped:
`0.0444`) [stated arithmetic]. Production, on `100*s_gap`: rlong `100*0.02/(1−rho_s)` and pi
`100*0.01/(1−rho_s)` — **identical to the twin's iff `rho_s = 0.775`** [inferred; PART (a)
settles it]. ⇒ if production's certified leg is +0.038 and the twin's is −0.52 at matched
gains, the wedge is in the **bracket INPUTS**, not the coefficient.

**F. THE INPUT WEDGE IS ALREADY ON THE CERTIFICATE, and it is the CPI.** From
`equivalence_legs_BEFORE_3_1_3_2_3_3.csv` (shipped) and `L35B_reports/equivalence_legs_L35B.csv`
[stated, both]:

| leg | cert | twin SHIPPED | twin L35B |
|---|---|---|---|
| `eps_ustar/cpi_inflation_qtr_pp` | **+0.001065 @Q6** | −0.095905 @Q6 | −0.116662 @Q6 |
| `eps_ustar/cpi_inflation_yy_pp` | **+0.004023 @Q7** | −0.336316 @Q7 | −0.387379 @Q8 |
| `eps_pop_bar/cpi_inflation_qtr_pp` | **+0.001010 @Q6** | −0.090738 @Q6 | −0.110952 @Q6 |
| `eps_pop_bar/cpi_inflation_yy_pp` | **+0.003676 @Q7** | −0.318712 @Q7 | −0.365334 @Q8 |
| `eps_ustar/RER` | +0.037799 @Q10 | +0.028964 @Q12 | **−0.522802 @Q8** |
| `eps_pop_bar/RER` | +0.032891 @Q11 | +0.026913 @Q12 | **−0.507922 @Q8** |
| `eps_ustar/exports_pct` | +0.303213 @Q8 | +0.264868 @Q200 | −0.296099 @Q11 |

All four CPI rows are `CERT-NEGLIGIBLE ⛔ ESCALATED` — "production says nothing happens, the
twin says something does" — **in the SHIPPED tree, before row 3.3** [stated]. Production's
`pi_c` on a permanent supply shock is ~10⁻³ pp; the twin's CPI runs ~−0.10 %/q for years.
Arithmetic: a persistent `(AU_PI_C − 0.625) ≈ −0.10` gives `AU_RLONG_DIFF ≈ +0.10` ⇒ rlong flow
`≈ −0.20`/q; cumulated at `rho=0.775` over 8 quarters (`Σρᵏ = 4.04`) ⇒ **≈ −0.81** [stated
arithmetic]. The measured −0.52 is inside that order. The pi_dom leg at `au_s_pi = 1.0` on
`AU_PI_GAP ≈ −0.09` gives `≈ −0.36` cumulated by the same arithmetic. **Both reach the −0.5
range; neither is small enough to assume away.**

**G. The suspects, and one that is NOT one.** The twin's `AU_PIBAR` (`policy.mod:142-146`) is
production's `pibar_au` law term for term at the same three constants (`au_lambda_pibar 0.93`,
`au_omega_pibar 0.30`, `au_pi_ss 0.625`), and `policy.mod:84-92` records that the "endogenous
target with indexation vs production's exogenous target" contrast is **FALSE against the
compiled model** [stated]. ⇒ **the AU_PIBAR indexation is NOT a twin-vs-production wedge** and
must not be named as one without new evidence. The live suspects are: (1) the twin's `AU_PI_C`
law (`prices.mod:1637-1643`) — an AR in lagged core plus an import/domestic-cost blend with
**the `b_ECM_pc` CPI-LEVEL leg DELIBERATELY ABSENT** (`prices.mod:1633-1636`) [stated], so
nothing pins the twin's CPI *level* back to target the way production's price block does; (2)
the `AU_PQ_NM` cost path on a permanent labour-supply shock; (3) the wages/employment chain
that both CPI legs inherit (`unemployment_gap_pp` is a pinned DEFECT input on these shocks)
[stated, pin notes].

**H. Regressor END dates / bases.** `AU_PI_C` last finite **2025Q4**; `AU_PV_I` **2025Q4**;
`AU_RLONG_DIFF` **2025Q4**, read at (−1) ⇒ `AU_S_GAP` RHS finite through **2026Q1** [stated,
`cq16_sgap_legs_report_L35B.txt:6-10`]. `(AU_PI_C − au_pi_ss)` is a deviation from a
**CONSTANT** (0.625), not from `AU_PIBAR`, and is **not zero-mean on history** — spec v3 §0's
disclosure (i)–(iv) [stated]. On every domestic shock the **whole US half is identically 0**
(`AU_IBAR_US`, `AU_USTP_GAP`, `AU_PI_US` all `0.000e+00`) [stated, `:40,86`] ⇒ the bracket
reduces to `AU_PV_I − (AU_PI_C − au_pi_ss)`; `AU_TP_GAP ≡ 0` (`au_beta1_tp = 0`) [stated].

**I. WHAT M4 DOES NOT CHANGE, and what says so.** No file under `dynare/`, `dd_twin/blocks/`,
`dd_twin/model/`, `dd_twin/parity/`, or any pin. Phase 3 stays PARKED (§1.-324 §5, three-revert
rule); rows 3.1/3.2/3.3/1.3 stay PARKED; the R8 block stays at **0 members** by register entry
§1.-323 (a measurement does not change membership — §1.-288: membership changes only by
register entry) [stated]. No closed item is touched (`theta_cost=0`, `lambda_hyst=0`,
`kappa_nfa=0`, `beta_s_tot=0.0003`, `lambda_rw_lvl=0.055`, `theta_dem` LOCKED, `alpha_c_r=0`,
the +1 PV restriction, the insulated belief VAR, the m=1 MCE recursion, `ln_Leff_cyc`, the
`s_bar` base, the `pQ_level` SUBST).

**J. CAN THE ARCHIVE ANSWER INSTEAD? NO — stated, not inferred.**
`L35B_reports/equivalence_legs_L35B.csv` carries `shock,leg,cert,cert_q,twin,twin_q,
tiers_missed,dq,lr,verdict,why`; `biphasic_legs_L35B.csv` carries lobe/argmax scalars. **Neither
holds any per-quarter series, any `AU_S_GAP` internal, or any `AU_PI_C`/`AU_PV_I` path**;
`parity/equivalence_report.txt` is the same scalars in prose. The six legs are a decomposition
of a simulated path and **cannot be recovered from argmax scalars**. ⇒ PART (b) requires a live
L35B model. The L35B model exists only as its build recipe (`apply_3_1_3_2_joint.py` then
`apply_3_3_rlong.py` on `snapshot_pre_3_1_3_2_3_3/`), and `consumption_joint.mod`/
`dbase_updated.mat` are regenerated artefacts ⇒ **one full `run_pilot` (~12 min) in a scratch
clone**. The shock/PF/equivalence batteries are **NOT** needed: the probe's own `rer(+S_BAR)`
reproduced the equivalence leg exactly at L35B (probe Q16 `+1.269535` = leg `+1.2695`) [stated],
so leg reproduction is the licence.

## §1 THE PROBES

### PART (a) — production, T,R/g1, six legs on both shocks. RUN FIRST. `dynare/` read-only, one
compile.
NEW FILE `dd_twin/probes/m4_prod_sgap_legs_probe.m` + runner `run_m4_prod_sgap_legs_probe.m`,
**copied from `m2_r8_channel_probe.m`** (the working production idiom: `dynare au_pac.mod
-DREGIME=0 nograph nolog noclearall fast`; `assert_ss_resid`; `T=-(J0\Jm1)`, `R=-(J0\Jexo)` from
`au_pac.dynamic_g1` at SS; `pval` off `M_.params`, never typed). Changes from the template, each
an anchor that occurs once:

| # | anchor (verbatim, `m2_r8_channel_probe.m`) | new |
|---|---|---|
| A1 | `H = 40;` | `H = 400;   % pop_lr's base reads Q399 (make_shock_csvs.m:106)` |
| A2 | `ix = colf('eps_pibar_au');` | loop `for shName = {'eps_ustar','eps_pop_bar'}`, `ix = colf(shName)` |
| A3 | `sc = 0.25 / pibarQ1raw;` | `eps_ustar`: `sc = -1.00 / P.u_star_gap(1)`; `eps_pop_bar`: `sc = 0.01 / P.ln_Leff_cyc(399)` — **make_shock_csvs.m:104/106 restated, targets read from `shock_index.csv`, never typed** |
| A4 | `need = {...}` | add `'s_bar'`, `'pcom_bar'`, `'u_star_gap'`, `'ln_Leff_cyc'`, `'pi_au_gap'` already present; keep all bracket inputs |
| A5 | the Q16 shares block | shares at **the certified quarter (Q10 / Q11)**, at **the twin's argmax Q8**, and at **Q40 / Q200 / Q399** (terminal) |
| A6 | (new) | print `100*s_gap(q) + s_bar(q)` at Q1..Q200 sample and **assert `max|s_bar| < 1e-10`** (a control that can fail) |
| A7 | (new) | print `pi_c`, `pv_i`, `i_10y_eh`, `cp_gap`, `i_gap`, `pi_au_gap` at the same quarters, and the **cumulated** decomposition of §1(c) |

### PART (b) — the twin, on a SCRATCH L35B model.
**Scratch construction (no tracked file in the real repo is touched).** `SCR=<scratchpad>/M4`;
`cp -R <repo>/dd_twin $SCR/dd_twin`; `ln -s <repo>/dynare $SCR/dynare`, same for `research`,
`data`, `documentation` (repo-relative reads resolve; `repo = fileparts(root)` then points at
`$SCR`). In `$SCR/dd_twin`: restore the fifteen files of `snapshot_pre_3_1_3_2_3_3/`, then
`python3 apply_3_1_3_2_joint.py --apply` (with `--part-d`, default ON), then `python3
apply_3_3_rlong.py --apply`, then `matlab -batch "run('$SCR/dd_twin/run_pilot.m')"`. **If any
anchor of either script does not grep-count 1 in the restored snapshot, STOP and report** — the
scripts were verified against the L35B tree, not against a re-restored one [inferred].
NEW FILE `$SCR/dd_twin/probes/m4_twin_sgap_legs_probe.m` + runner, **copied from
`cq16_sgap_legs_probe.m`**. Anchors:

| # | anchor (verbatim, `cq16_sgap_legs_probe.m`) | new |
|---|---|---|
| T1 ⛔ | `shidx = find(strcmp({S.cert}, shName), 1);` | `shidx = find(strcmp({S.cert}, shName) & [S.primary], 1);` — **`eps_pop_bar` ARM A is FIRST and is NOT primary; its base `lr_AU_ELS_L` is expected EXACTLY ZERO by design (`shock_defs.m:42`), which the normaliser reports as "base below the 1e-12 floor" and the arm is silently skipped.** This one line decides whether PART (b) measures anything |
| T2 | `shockList = {'eps_pibar_au', 'eps_g'};` | `shockList = {'eps_ustar', 'eps_pop_bar'};` |
| T3 | `certQ = containers.Map({'eps_pibar_au','eps_g'}, {16, 17});` | `certQ = containers.Map({'eps_ustar','eps_pop_bar'}, {10, 11});` (production's certified quarters) |
| T4 | `certVal = containers.Map(...{0.918572, NaN});` | `{0.037799, 0.032891}` |
| T5 | `QS = [1 4 8 12 16 17 19 26];` | `QS = [1 2 4 6 8 10 11 12 16 20 30 40 100 200];` |
| T6 | `[~, argmaxQ] = max(abs(dv_SGAP(1:40)));` | compute and print argmax over **both** `1:40` and `1:200`; anchor the shares at **Q8** (the L35B reproduction quarter) as well |
| T7 | the two `if strcmp(shName,'eps_pibar_au')` / `'eps_g'` blocks (M2/M3 report readers) | **DELETE** — those reports have no `eps_ustar` rows and `cq_parse_labeled_line` would return an empty map silently. Replace with a reader of PART (a)'s report at the same quarters, same `label value` scraper, same **visible `*100`** fraction→percent bridge |
| T8 | (new, after `recon`) | **THE CUMULATED DECOMPOSITION** — see (c) |
| T9 | (new) | print `(AU_PI_C − au_pi_ss)`, `AU_PV_I`, `AU_S_GAP`, `AU_PI_GAP`, `AU_PIBAR` at **Q40 and Q200** (the PERMANENT-shock terminal) |
| T10 | the C9 SCOPE block (`cd %s && git status`) | point at the **REAL** repo: assert `git -C <repo> hash-object dd_twin/model/consumption_joint.mod` = `6d584195df63…` unchanged, and `git -C <repo> status --porcelain` is **identical (as a set) at START and END on the symlink-reachable paths `dynare/`, `data/`, `documentation/`** (the scratch reaches the real repo only through those symlinks plus a read-only `research/`), with every non-`??` line PRINTED as a disclosure (concurrent stages' tracked edits — 4c-H1's `build_joint_mce.m`/`check_mce_form.py`/`.gitignore`, 4a-B3's wages block — are present in the real repo and are neither read nor touched by this probe). *Amended by the orchestrator 2026-09-06 BEFORE the first twin run, from the original "no non-`??` line" form, on the P4B3 PC6 precedent (BEFORE = AFTER, dirty from another coder, unchanged by the probe).* |

**(c) THE CUMULATED DECOMPOSITION — the instrument's one new idea, and it is required.**
`AU_S_GAP(q) = ρ·AU_S_GAP(q−1) + f(q)`, `f = uip+tot+rlong+pi_dom+pi_for` ⇒
**`AU_S_GAP(q) = Σ_{k=0}^{q−1} ρᵏ·f_j(q−k)` summed over the five flow legs**, exactly, with
`AU_S_GAP(0)=0`. Print, at Q8/Q10/Q11/Q16/Q40/Q200, each leg's **cumulated** contribution and
its share. **Why it is required:** the flow shares at argmax put ~77 % on `lag`, which is not a
channel but the accumulation of the other five (the L35B adjudication's own finding 2 had to
argue this in prose). The cumulated form answers "which term OWNS the −0.52" arithmetically.
Its identity — five cumulated legs sum to `dv_SGAP(q)` — is checked to the derived floor (§3
C-M3).

## §2 PREDICTIONS (units: `equivalence_legs.csv` percent-of-RER; legs in twin PERCENT,
production printed with a visible `*100`)

| # | prediction | what else would produce this number |
|---|---|---|
| **P0** | the scratch rebuild's `consumption_joint.mod` hash = **`74ec895497d317f25150ffd14ae47476e6f8ed55`** | a miss ⇒ either a script anchor moved on the restored snapshot, or the pilot is not deterministic across clones; **C-M1's leg reproduction, not the hash, decides whether the model is the right one** |
| **P1** | production's **rlong leg on `eps_ustar` is SMALL and DEPRECIATING** at Q10: `|leg| < 0.010` on the `100*s_gap` scale and `≥ 0` (sign = depreciation); same on `eps_pop_bar` @Q11 | a small leg would also appear if `alpha_s_rlong` were read as 0 — **C-M2 prints `alpha_s_rlong` from `M_.params` and the drop-the-leg self-test breaks the identity by exactly the leg** |
| **P2** | the twin's **rlong** cumulated contribution owns **≥ 70 %** of −0.5228 (i.e. `≤ −0.366`), through a persistent `(AU_PI_C − au_pi_ss) < 0` over Q2–Q12 | **the pi_dom leg produces the same sign from the same CPI weakness** (§0 D(ii): `au_s_pi` 0.01→1.00 is a 100× amplification, cumulated gain 4.444). A 70 % rlong reading is byte-identical to a 40/40 rlong/pi_dom split unless **both** cumulated shares are printed — P2b is the separator, not a footnote |
| **P2b** | the **pi_dom** cumulated contribution is **between −0.15 and −0.45** and is the SECOND owner; rlong + pi_dom together ≥ 90 % of the total | if pi_dom exceeds rlong, the owner is **row 1.3**, not row 3.3, and §6's option set changes entirely |
| **P3** | `AU_PV_I`'s contribution to the bracket has the **opposite sign** to the `(AU_PI_C − au_pi_ss)` term and is **< 20 %** of `|AU_RLONG_DIFF|` at Q7 | the twin's policy rate FALLS on these shocks (`policy_rate_qtr_pp` twin −0.0605/−0.0578 @Q4 vs cert −0.0378/−0.0198) [stated], so `AU_PV_I < 0` would make the bracket MORE positive, i.e. **same sign, adding to the appreciation** — if measured that way, P3 is falsified and the uip/PV_I chain is a third owner |
| **P4** | the twin's `AU_PI_C` deviates persistently below `au_pi_ss = 0.625` with a trough near **Q6 at ≈ −0.10 to −0.12 %/q**, and is **still non-zero at Q40**, where production's `pi_c` returns to `pi_ss_au` (`|prod pi_c| < 0.005` by Q40) | production's `pi_c` could also be small because the shock is small in production's normalisation — **PART (a) prints production's `pi_c` in the SAME normalised units as the certified column**, so the comparison is on one scale. Mechanism candidates, all to be printed and none assumed: `AU_PI_C`'s own AR + the **absent `b_ECM_pc` CPI-LEVEL leg** (`prices.mod:1633-1636`); the `AU_PQ_NM` cost path; the wages/employment chain. **The `AU_PIBAR` indexation is NOT a candidate** (§0 G) |
| **P5** | production's certified column reproduces: `100*s_gap(10) = +0.037799 ± 1e-5`, `100*s_gap(11) = +0.032891 ± 1e-5`, and `max|s_bar| < 1e-10` on both shocks | a reproduction failure at 1e-5 with the identity passing ⇒ the normalisation base, not the decomposition — A3 prints the raw base and the scale |
| **P6** | the twin's probe reproduces **`−0.522802 @Q8`** and **`−0.507922 @Q8`** to 1e-6 on `AU_S_GAP + AU_S_BAR` | any other value ⇒ the scratch is not the L35B model (P0 failed silently, or T1's arm trap fired and ARM A was measured) |
| **P7** | `mod_sha1` of the **shipped** `dd_twin/model/consumption_joint.mod` is `6d584195df63…` at start AND end; `git -C <repo> status --porcelain` shows only `??` lines, each one of the four named new deliverables | "no diff" is also what a probe that never ran produces — **P6's two reproduced numbers are the liveness evidence**; a `0`-length report is the §8.1 failure mode and C-M0 separates them |

**P4b — the fragile pairs, stated before the data.** From `biphasic_legs_BEFORE_3_1_3_2_3_3.csv`
(= the shipped tree) the **complete** `twin_lobe_ratio ≥ 0.95` set is:
**`eps_g/unemployment_rate_pp` 0.977521, `t1b_sign_ok = 1`** and **`eps_g/unemployment_gap_pp`
0.977521, `t1b_sign_ok = 1`** [stated]. No other leg reaches 0.95 (next: `eps_s/policy_rate_{ann,qtr}`
0.940128, `eps_ustar/consumption_pct` 0.914808). **Under the refined 3(b) an `INVERTED` label
kills only if `t1b_sign_ok` changes 1 → 0.** M4 changes no model file and runs no equivalence
battery, so **no leg can move and no label can flip**; this pair is stated so that the *next*
stage on this tree inherits a pre-data record, and so that a flip appearing in any future
battery cannot be back-dated to M4.

## §3 CONTROLS (each traceable to the line that computes its verdict; each able to be SEEN TO
FAIL; each sweeps the whole series, not the range its own loop wrote)

- **C-M0 (liveness).** The twin report must contain a normalisation line for **both** shocks
  with `err < 1 %` and a non-empty six-leg table. A skipped arm (T1's trap) prints "base below
  the 1e-12 floor" and **fails** rather than yielding an empty section.
- **C-M1 (leg reproduction, the licence for skipping the batteries).**
  `|AU_S_GAP(8)+AU_S_BAR(8) − (−0.522801786881509)| < 1e-6` and `< 1e-6` against
  `−0.507922319648963`. **FAIL ⇒ STOP** — nothing downstream is interpretable.
- **C-M2 (six-leg identity + self-test), twin and production, Q1..Q200 / Q1..Q400.**
  `max|recon − dv_SGAP| ≤ nfloor` with `nfloor = max(2·K·dynatol.f, 1e-12)`, `K` derived from
  the compiled coefficients (`K_sgap = |au_s_rho|+|au_s_uip·100|+|au_s_tot|+|au_s_rlong|+
  2|au_s_pi|+1`), never a typed 1e-10. Self-test: dropping the rlong leg breaks the identity by
  **exactly** that leg at the anchor quarter.
- **C-M3 (cumulated identity).** The five cumulated legs sum to `dv_SGAP(q)` at every `q ≤ 200`
  to the same derived floor. Fails visibly if `ρ` is mis-read or the recursion is off by one.
- **C-M4 (bracket identity).** `AU_PV_I + AU_TP_GAP − (AU_PI_C − au_pi_ss) − US-half =
  AU_RLONG_DIFF`, whole series, derived floor.
- **C-M5 (US half ≡ 0, a control that CAN fail).** `max|AU_IBAR_US| , max|AU_USTP_GAP| ,
  max|AU_PI_US| < 1e-10` on both shocks; likewise `max|AU_TP_GAP| < 1e-12`.
- **C-M6 (production certificate reproduction).** P5's two numbers, plus `max|s_bar| < 1e-10`,
  plus `alpha_s_rlong`/`alpha_s_pi`/`rho_s`/`beta_s_tot`/`alpha_s_nfa` printed from `M_.params`.
- **C-M7 (compiled-equation scan, twin).** The `AU_S_GAP` and `AU_RLONG_DIFF` blocks are
  grepped from the scratch `consumption_joint.mod` and printed VERBATIM; `au_s_pi` occurs
  exactly twice; all five leg names present. A missing leg is a visible FAIL, not a silent zero.
- **C-M8 (scratch isolation).** P7, measured at start and end, with the `??`-only assertion
  enumerated path by path.
- **C-M9 (solver triple).** `options_.dynatol.f = 1e-9; dynatol.x = 1e-12; simul.maxit = 200`
  re-asserted **after** the runner's compile and asserted again after `twin_baseline`
  (`dynare()` resets `options_`).
- **C-M10 (dbase pre-flight).** `AU_S_GAP`, `AU_RLONG_DIFF`, `AU_PI_C`, `AU_PV_I`, `AU_PIBAR`,
  `AU_PQ_NM` present with tail spread ≤ 1 quarter in the scratch dbase (catches a truncated
  `dbase_updated.mat`, the 09-04 trap).

## §4 CLAUSES

1. **PF / gate walls.** The scratch `run_pilot` must reach the L35B tokens (PILOT GATE ALL
   PASS; BGP 0.013/0.022/0.020). **A PF own-rate REFUSAL on any host is clause 1** — but no PF
   battery is run here, so clause 1 is **NOT MEASURED against `pf_termpe`** and must be
   reported that way, never as "not tripped". A pilot that does not reach ALL PASS ⇒ **STOP**:
   the model measured is not L35B.
2. **Check Z growing unadjudicated ⇒ REVERT.** No equivalence battery runs and no pin is
   written, so **Check Z cannot move**; the digest must print the shipped `checkZ` count
   unchanged as evidence, not assert it.
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT (on a net-positive count too),
   with these pre-registered qualifications — both sentences VERBATIM:**
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of
     `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry,
     with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in
     every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill**
     until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z**
     with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg,
     not from the ratchet), and adding a leg to that block takes a **register entry**, never a
     pin edit. `[superseded by §1.-320: the carrier is alpha_s_rlong]`
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned
     OPEN as a lobe-order switch, not a kill. ⚖ **Refined at §1.-299 (2026-09-03, carried
     FORWARD from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a clause-3(b)
     kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED`
     label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥
     0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers, not a kill.**
   - **R8 STATUS AT THIS STAGE: the block is EMPTY (0 members) and stays empty.** It was
     emptied by register entry §1.-323 and **a battery revert does not undo a register entry**
     (§1.-324 §5) [stated]; only a register entry could refill it, and M4 proposes none. ⇒ **the
     R8 sentence exempts nothing here.** Clause 3 itself is **INAPPLICABLE BY CONSTRUCTION** at
     M4: no shipped model file changes and no leg is re-scored (C-M8 is the evidence). If any
     leg value in the shipped tree is found to have moved, that is C-M8 failing ⇒ clause 4.
4. **Any control (C-M0..C-M10) fails ⇒ STOP.** Widening a floor or a tolerance inside the
   measurement is the forbidden move; a derived floor is re-derived from the compiled `K`,
   never raised.
5. **Check H / residual-free identities.** M4 owns no identity and writes no history.
   `AU_RLONG_DIFF` was `CHECK H: PASS` at L35B [stated] and is re-built identically in the
   scratch; if the scratch's guard sweep reports otherwise, **fix the construction, never the
   pin**.

**Comparator warnings — disclose, never clausal:** the RER OBJECT MISMATCH (twin nominal TWI
gap vs a real certificate); the `policy_rate_*` object mismatch; the `CERT-NEGLIGIBLE` class (a
ratio to a ~10⁻³ certificate is not a meaningful percentage — report differences, not ratios, on
the four CPI rows). ⚠ One inconsistency to disclose, not resolve: the `equivalence_legs`
why-note for both RER rows ends **"SIGN NOT LICENSED"** [stated], while the L35B prereg P9 /
adjudication treat them as row 1.3's **sign-LICENSED** legs [stated]. The L35B kill did not turn
on it (it killed on the `t1b` 1→0 change), but a future re-land's clause 3 could. **This needs
ruling Rn from the principal** — I name it and stop.

**§6 (outcomes; carried BY REFERENCE, not restated)** — see
`STAGE_SPEC_M4_SGAP_LEGS_PERMANENT.md` §6 for the four named outcomes (A rlong-owns-it/B
pi_dom-owns-it/C uip-third-owner/D no-single-owner) and their re-land implications. No ruling is
taken here; §6 is filled in by the adjudication after both probes have been run.

Battery/token: **M4A** (`m4_prod_sgap_legs_probe.m` prints `M4a: MEASURED --`/`M4a: FAIL --`;
`m4_twin_sgap_legs_probe.m` prints `M4b: MEASURED --`/`M4b: FAIL --`). No pin is written on
green; no register entry is filed by the BUILD step — ledger row M4 is filed by the DOCS pass
from the adjudication, per the spec's own "M4 delivers a measurement row entry and nothing
else" (§6, last bullet).

## §5 OUTCOME (2026-09-06, M4A; register §1.-328) — MEASURED, OUTCOME A

`P0 UNEVIDENCED (hash not printed in either report; C-M1 is the pre-registered substitute) | P1 MET (+0.001242 @Q10, +0.000452 @Q11, both <0.010 and ≥0) | P2 MET (81.7 % / 81.0 % ≥ 70 %) | P2b MET (pi_dom −0.2777 / −0.2613 in band, second, rlong+pi_dom 135 %/132 % ≥ 90 %) | P3 FALSIFIED ON SIGN, MET ON MAGNITUDE (AU_PV_I same-signed with the CPI term, 4.4 %/12.9 % of |AU_RLONG_DIFF| < 20 %; uip is NOT a third owner) | P4 MET (−0.1058/−0.1007 @Q6, non-zero @Q40; prod |pi_c| 2.6e-05/6.6e-05 < 0.005) | P5 MET VIA A6, instrument defect on the dedicated print | P6 MET (3.331e-16 / 1.110e-16) | P7 MET AS AMENDED, NOT as originally worded | P4b unmoved.`

Outcome C's literal trigger (P3 falsified) fired on sign and was exited on P3's magnitude clause — stated, not hidden.

### Controls (from the adjudication §(1); verdicts and deciding lines)

| ctl | verdict | deciding line |
|---|---|---|
| C-M0 liveness | PASS [stated] | both shocks normalised, err 0.000 % (D:62; T:39-40, T:115-116) and both six-leg tables non-empty (T:45-58, T:121-134) |
| C-M1 leg reproduction | PASS [stated] | −0.522801786881509 vs archived, \|diff\|=3.331e-16; −0.507922319648963, \|diff\|=1.110e-16 (D:64; T:42, T:118) |
| C-M2 identity + self-test | PASS [stated] | twin max\|resid\| 1.776e-15 / 8.604e-16 (T:43, T:119) vs derived K_sgap floor 2.125e-08 (T:33); prod 4.337e-19 (P:33, P:149); drop-rlong breaks by exactly +6.196513e-02 / +2.955361e-03 (T:62, T:138) = the printed flow legs (T:50, T:127); prod −1.242497e-05 (P:35) ⚠ the floor is printed at T:33 but not restated on the identity line (D:94) — disclose |
| C-M3 cumulated identity | PASS [stated] | 1.360e-15 / 1.069e-15 vs floor 3.550e-09 (D:18; T:103, T:179) |
| C-M4 bracket identity | PASS [stated] | 5.551e-17 / 5.362e-10 vs floor 1.400e-08 (T:60, T:136). ⚠ the eps_pop_bar residual is only 26× under its floor — tightest margin in the run, disclose |
| C-M5 US half ≡ 0 | PASS [stated] | all four terms 0.000e+00 both shocks (T:61, T:137) |
| C-M6 prod certificate | PASS **via A6, not P5** [stated] | max\|s_bar\|=0.000e+00 (P:94), Q10 +0.037799 (P:100), Q11 +0.032891 (P:217) = certVal read from csv (T:35); coefficients from `M_.params`: alpha_s_rlong 0.02, alpha_s_pi 0.01, alpha_s_nfa 0.000844, rho_s 0.775 (P:23-28). ⛔ **INSTRUMENT DEFECT**: the dedicated "P5:" prints (P:110, P:226) carry a garbled fprintf argument ("+101.000000", `PASS=2.497511e-07`) and P:112 has the P1 line spliced into an unterminated P5 print — one misaligned argument list, three lines. Not a measurement; A6 is the evidence (D:14, D:26) |
| C-M7 compiled scan | PASS [stated] | both equations verbatim, five leg names present, `au_s_pi` occurs 2× (T:21-29) |
| C-M8 scratch isolation | PASS **as amended** [stated] | hash 6d584195df63… START=END (T:6, T:194), status set-equal, 3 non-`??` disclosed, 0 reachable-path (T:191, T:195, T:196). Under P7's ORIGINAL wording ("only `??` lines") it FAILS — the amendment (D:7, verbatim in the register text) narrows the scope to hash + set-stability on `dynare/ data/ documentation/`; the 3 lines are row 4a-B8's concurrent tracked edits (D:102) |
| C-M9 solver triple | **NOT EVIDENCED** [stated] | no `dynatol`/`maxit` line in either report or the log (grep, 0 hits). Not a FAIL — no verdict was computed. Corroborated indirectly by the 1e-15 residuals and C-M1's 3e-16 reproduction [inferred] |
| C-M10 dbase pre-flight | PASS [stated] | six series, tail spread ≤ 1 q (T:12-19) |
| P0 scratch hash | **NOT PRINTED** in either report of record (D:21); the expected string lives only in `m4_scratch_build.sh:129`. Pre-registered fallback applies: C-M1 decides model identity (spec §2 P0 why-note) [stated] |
