<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 737d70bf9331 | repo-head: d5872dc8 | written: 2026-09-08 -->
# STAGE SPEC 3.8C — R22(β): PRODUCTION'S EMPLOYMENT ARCHITECTURE

**Read `research/model_build/dd_twin_port/lean/ROW_3.8C.md` first — it carries the predictions, bands, controls and clause
line. This file is the ENGINEERING spec only: what to edit, and what each edit must be asserted
against.** ⛔ Nothing here licenses a widening of any wall, tolerance or ratchet (§5(5)).

---

## §0 THE OBJECT, READ LEG BY LEG (every line cited; nothing typed from memory)

**Production** (`dynare/`):
- `au_pac.mod:2608` `ln_N = ln_N_star + ln_n_level` — a DEFINITION.
- `au_pac.mod:2257` `diff(ln_n_level_nm) = b0_n*(n_hat(-1)-ln_n_level_nm(-1)) + b1..b4*diff(ln_n_level_nm(-k)) + pac_expectation_pac_n_nm + (yhat_nm_dem/w_qn_nm)*b5_n + eps_n_nm;`
  ⇒ the PAC host object is the **stationary deviation**, the target `n_hat` is **stationary**, the
  lag legs are diffs **of the host object**, and there is **NO growth-neutrality term** — `kappa_c_gn`
  is the only `*_gn` parameter in the whole production model (`grep '_gn' au_pac.mod` ⇒ `:971,:2134,:4141`).
- `dynare/aux/aux_employment_nm.mod:127,202-207` — production's own satellite runs Dynare's PAC
  machinery on **exactly this shape**: `pac_model(...)` with **no** `kind`, **no** `growth`, **no**
  `pac_target_info`, host `diff(ln_n_level) = b0_n*(n_hat(-1) - ln_n_level(-1)) + ...`.
  ⭐ **This is the existence proof that Dynare accepts the (β) form**, in this repo, today.
- `au_pac.mod:2684` `u_gap = -ln_n_level + phi_lfp*lfp_gap`.

**The twin today** (`dd_twin/`):
- `blocks/employment.mod:307-323` host on the **LEVEL**: `diff(log(AU_N)) = au_ecm_pac_n*(AU_N_TARGET(-1) - log(AU_N(-1))) + ...`
- `blocks/employment.mod:342` `AU_N_tmp = au_emp_tar_const + au_emp_scale*AU_NSTAR_L(-1) + res_AU_N_O;` (renamed to `AU_N_O`)
- `blocks/employment.mod:302` `AU_N_TARGET = AU_N_O + au_n_hat_w*AU_N_HAT;`
- `blocks/employment.mod:190-205` `pac_target_info(pac_n)`: component1 `AU_N_O` **kind dd** (`growth diff(AU_N_O(-1))`), component2 `AU_N_HAT` **kind ll**.
- `blocks/supply.mod:621` `AU_N_LEVEL = log(AU_N) - AU_NSTAR_L;` — the definition **already exists**, as a residual.
- `blocks/supply.mod:624` `AU_U_GAP = 100*(-AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP) + res_AU_U_GAP;`

**THE DEFECT, measured** (`research/model_build/dd_twin_port/ecb_ladder_2026-09-02/p38_twin_ugap_report_3_8A.txt`):
on `eps_pop_bar` the host reads `AU_N_TARGET(-1)`, so `TARGET = +0.000e+00` at Q1 (`T:326`) while
`100*D(AU_NSTAR_L) = +1.000` — so `AU_N_LEVEL` absorbs the WHOLE trend shock and
`AU_U_GAP@Q1 = +0.989852` against cert `+0.032514` (**11.110×**, and wrong-signed vs the cert peak
`-0.210923 @Q3`). ⇒ the twin's `u_gap` is **the residual of a level host**, production's is **the
host object itself**.

**What (β) removes that production does not have.** The twin's component-1 (dd) expectation
`pe_n_o` and its `pac_n_component1_pac_growth_neutrality_correction` exist **only** because the twin's
host is on a level. Production carries **one** h vector (`h_pac_n_nm_var_*`) and no GN term. The
twin's **component2** vector already reproduces production's to ~0.4 %
(`AU_DPOP_BAR` 0.5857 vs `dln_pop_bar` 0.5881; `AU_N_HAT` 0.3219 vs `n_hat` 0.3225; `AU_YHAT_NM`
0.1597 vs `yhat_nm` 0.1603 — `consumption_joint.mod:1435,1439,1449` vs `au_pac.mod:1096,1100,1108`).
⇒ **(β) deletes a twin-only forward channel and keeps the one production has.**

---

## §1 THE EDITS

### E1 `dd_twin/blocks/employment.mod`
1. **var**: delete `AU_N_O`, `AU_N_tmp`, `AU_N_TARGET`; add `AU_N_LEVEL`. Keep `AU_N` (the identity's LHS).
   Keep `AU_DLN_N1/2/3`, `AU_N_HAT`, `AU_DPOP_BAR`.
2. **varexo**: delete `res_AU_N_O`. Keep `AU_NSTAR_L` (now read by the identity), `AU_YHAT_NM_DEM`, `AU_YER`, `res_AU_N`, `res_b_nhat`, `res_b_dpopbar`.
3. **parameters**: delete `au_n_o_drift`, `au_n_o_ar_L1`, `au_emp_tar_const`, `au_emp_scale`, `au_n_hat_w`
   (`au_n_hat_w = 1.0` exactly today, and under a simple target `pac_expectation(pac_n)` enters
   unmultiplied — deleting it is arithmetically inert and must be **asserted** so, not assumed).
4. **companion**: `var_model(model_name = esat_n, structural, eqtags = [...])` — drop `'AU_N_O'`.
   Every other eqtag unchanged, in the same order.
5. **pac declaration**: delete the whole `pac_target_info(pac_n) ... end;` block. Replace the
   `pac_model` line with
   `pac_model(auxiliary_model_name = esat_n, discount = au_beta_discount_n, model_name = pac_n, kind = ll);`
   ⚖ `kind` is DECLARED, never inferred (§1.-46) — production's satellite leaves it to inference and
   the twin does not. **No `growth` argument**: `hVectors.m:66-70` returns `lrcp = NaN` for `ll`, and
   `+pac/+update/parameters.m:188-200` only mints a GN correction when a growth argument is present.
6. **equations**: delete `[name='AU_N_O']`, `[name='AU_N_TARGET']`, `[name='AU_EMP_TARGET']`.
7. **the lag chain moves onto the host object** (production's own form, `au_pac.mod:2257`):
   `AU_DLN_N1 = diff(AU_N_LEVEL(-1));`  `AU_DLN_N2 = AU_DLN_N1(-1);`  `AU_DLN_N3 = AU_DLN_N2(-1);`
8. **the host**:
   ```
   [name='AU_EMP_PAC']
   diff(AU_N_LEVEL) = au_ecm_pac_n*(AU_N_HAT(-1) - AU_N_LEVEL(-1))
     + au_n_pac_L1*diff(AU_N_LEVEL(-1)) + au_n_pac_L2*AU_DLN_N2 + au_n_pac_L3*AU_DLN_N2(-1)
     + pac_expectation(pac_n) + au_n_ygap_sr*AU_YHAT_NM_DEM + au_n_dy*diff(log(AU_YER)) + res_AU_N;
   ```
   `au_n_dy = 0` (RETIRED, production has no such leg) — kept written for the same reason it is
   kept today, so the retirement stays visible.
9. **the definition**, production's `au_pac.mod:2608` verbatim in the twin's namespace:
   ```
   [name='AU_N']
   log(AU_N) = AU_NSTAR_L + AU_N_LEVEL;
   ```

### E2 `dd_twin/blocks/supply.mod`
Delete the `[name='AU_N_LEVEL']` equation (`:620-621`); move `AU_N_LEVEL` from the `var` list to the
`varexo` list, and leave `AU_N` in `varexo` where it already is. Block-locally `AU_U_GAP` then reads
`AU_N_LEVEL` from the dbase, exactly as it reads any other block's host object.
⛔ **THE JOINT-MODEL INVARIANT, ASSERTED NOT ASSUMED:** after `build_joint`, `AU_N` and `AU_N_LEVEL`
must each be determined by **exactly one** equation in `consumption_joint.mod` — employment's
`[name='AU_EMP_PAC']` for `AU_N_LEVEL` and employment's `[name='AU_N']` for `AU_N`. A leftover copy
in supply is an over-determination and Dynare's endo/equation count is the check.

### E3 `dd_twin/blocks/employment.m`
1. Drop the `AU_N_tmp` construction, the two `dyn_ols` calls (`AU_EMP_TARGET`/`AU_N_O` and the
   `au_n_o_drift`/`au_n_o_ar_L1` companion fit), the `au_emp_scale` free-estimate/imposition block
   and CONTROLS E1/E2 with it. **Keep the whole §1.-77/§1.-219 narrative in the report as
   `[SUPERSEDED BY 3.8C]` history** — the drift-shortfall finding is why (β) is safe, not something
   (β) makes untrue; `au_emp_scale` is retired because the **identity** now carries the trend at
   elasticity 1 BY CONSTRUCTION, which is the strongest form of the same imposition.
2. `dbase.AU_DLN_N1/2/3` histories rebuild off `dbase.AU_N_LEVEL` (`build_dbase.m:552` already
   supplies it), not `log(dbase.AU_N)`. **CONTROL I-C1 is kept verbatim** (the chain must be a chain).
3. `equation.evaluate(dbase, {'AU_N_TARGET'})` → the target IS `AU_N_HAT`, whose history is already
   built above; delete the call.
4. `pac.estimate.nls('AU_EMP_PAC', eparams_n, dbase, rangePAC, 'annealing')` unchanged; the ported
   overwrite `au_ecm_pac_n=b0_n`, `au_n_pac_L1=b1_n`, `au_n_dy=0` and the re-mint unchanged. `port_ok`
   drops its `au_n_hat_w` leg only if that parameter is deleted.
5. `cherrypick(...)` list: `{'AU_EMP_PAC', 'AU_N', 'AU_DLN_N1', 'AU_DLN_N2', 'AU_DLN_N3', 'AU_N_HAT', 'AU_DPOP_BAR'}`.
   Keep the E7 assert that `AU_N_HAT` and `AU_DPOP_BAR` arrive **with their laws**, and ADD `AU_N_LEVEL`
   to the endogenous-arrival assert.
6. `rangeOLS`'s finite filter no longer needs `AU_NSTAR_L`… it still does (the identity reads it) —
   leave the filter alone and say so.

### E4 `dd_twin/blocks/supply.m`
Only if the C1 control or the cherrypick list breaks: `AU_N_LEVEL` leaves supply's cherrypick list
(`:1177`). C1 (`:231-234`) reads the DBASE, not the model, so it is untouched — **verify, don't assume**.

### E5 `dd_twin/model/build_joint_mce.m` — ⭐ **ADD THE VERB (§6.8)**
The host parser (`:131-148`) recognises exactly one shape: LHS `diff(log(` and an EC term
`(\w+)\*\((\w+)\(-1\)-log\((\w+)\(-1\)\)\)`, and it **asserts** every host carries a
`_pac_growth_neutrality_correction*diff(<TREND>(-1))` term. Under (β) the employment host matches
none of the three. ⛔ **Doing nothing is NOT an option**: the host would silently drop out of the m=1
MCE rewrite, `PE_MCE_AU_N` would never be declared, and the forward channel would be dead while
every wall stayed green — Check S's exact class. So:
1. Accept a **second host shape**: LHS `diff(<VAR>)` with EC term `(\w+)\*\((\w+)\(-1\)-(\w+)\(-1\)\)`
   where `<VAR>` is the third token. The two shapes must be tried in order and the match RECORDED,
   so the report says which shape each host used.
2. The GN assert becomes **conditional on the host being a level host**: a host whose object is the
   PAC object itself (shape 2) legitimately has no trend half. Record `trend = ''` for it and
   **assert that exactly one host is in that class**, by name — a ratchet, not a silent branch.
3. `assert(numel(hosts) >= 5)` must still see **6** hosts. Print the list.

### E6 `dd_twin/model/pf_termpe.m` — the stationary-host branch
`mode 'own'` pins each host's `PE_MCE_*` terminal value to the drift of its GN term's trend half
(`:163-165,:202`). A stationary host has **no trend half and a long-run drift of ZERO**. Add that
branch explicitly: for a host with `trend == ''`, the own-rate is **0 by construction**, and the
report must print it as *asserted from the host's stationarity*, never as a measured drift that
happened to come out small. ⚠ **Its sustained-drift wall then becomes the sharpest test in the
battery** — a stationary host whose PE* wants a nonzero drift is a REFUSAL and a clause-1 stop.

### E7 the four live consumers of the retired names
- `dd_twin/gates/pilot_gate.m:163` — drop `'AU_N_O', false` from `repvars`; `'AU_N_LEVEL', false` is
  already there and now walls the host object itself. Keep `'AU_N', true`.
- `dd_twin/gates/pilot_gate.m:367` — WALL 6's `llblocks` row for employment tests a **dd-vs-ll
  contribution ratio** that ceases to exist. ⛔ Deleting a wall row is the move §5(5) forbids when it
  is done to pass; here the row's OBJECT is gone. **Precedent in-repo: `mining` has a simple target
  and carries NO WALL 6 row.** So: delete the employment row AND add, in the block report, an
  explicit assertion that the single minted vector's largest loading is materially nonzero
  (`|h_pac_n_var_AU_DPOP_BAR_lag_1| > 1e-3`), so the "wired but weightless" question the wall asked
  is still asked. **Write the substitution down in the row file; do not let a wall quietly vanish.**
- `dd_twin/pe_eval_names.m:34` — `'pe_n_o'` retires; `pac_expectation_pac_n` (or `pe_n_hat`'s
  successor name, READ from the generated `.mod`, never typed) replaces the pair.
- `dd_twin/probes/baseline_residual_probe.m:84` — drop `'res_AU_N_O'` from `TARGS`.
- `dd_twin/probes/target_level_probe.m:43` and `dd_twin/probes/perm_closure_probe.m` — both read the
  retired names. `perm_closure_probe`'s §-comment block quotes the OLD equations: mark them
  `[superseded 3.8C]` rather than deleting the history, and repoint the live `grab()` regexes.
- `dd_twin/probes/pf_price_host_rate_probe.m:149` and `dd_twin/probes/pf_gn_wedge_probe.m:84` —
  both name `AU_N_O` in a host/trend list. Repoint; if a leg becomes undefined for the employment
  host, print it as **N/A (stationary host)** with the reason, never as a zero.
- `dd_twin/probes/p38_twin_ugap_probe.m` — this row's own instrument. Repoint T-L3 onto the new
  decomposition (`TARGET | PE | YGAP | RES`, no PEO, no GN) and keep T-L1/T-L2/T-L4 unchanged.
  ⚠ **T-L3's residual floor is DERIVED in the probe; it is re-derived, never raised (clause 4).**

### E8 pins and ratchets
`dd_twin/aux/minted_loadings_pin.txt` (Check MJ §2) pins the exactly-zero set by **vector name**;
`h_pac_n_component1/2_*` become `h_pac_n_*`. That is a **rename inside a ratchet**, not a widening:
re-pin with `--repin` ONLY after the battery, record the before/after zero COUNT in the row, and
state that no state left the zero set except by its vector being renamed. ⛔ If any state's zero
status actually CHANGES, that is a finding to report, not a re-pin to absorb.
Every other pin (`equivalence_pin.txt`, `fx_q1_pos_pin.txt`, `fx_phase_pin.txt`, `EIG_PIN`,
`zero_loaded_pin`, `target_convention_pin`, `frozen_states_pin`) is **UNTOUCHED by this stage**;
`check_stage.py` S4 enforces that at pre-battery time.

---

## §2 WHAT THIS STAGE DOES NOT DO
It does not touch `dynare/` (a production defect is a ticket, §5(5)). It does not re-open K7 or feed
`AU_DPOP_BAR` (R20's options (c)/(d) stay open). It does not take R22's option (α) — refused at
§1.-343 on its own two-loading contradiction — and building (β) does not resurrect it. It does not
un-park or advance Phase 3, does not touch the FX chain, does not move `au_phi_lfp`, `au_alpha_lfp_u`,
`au_w_kappa`, `au_pq_ulc` or the `AU_PV_U` literal, and it re-estimates **nothing that is ported**:
`au_ecm_pac_n`, `au_n_pac_L1/L2/L3`, `au_n_ygap_sr`, `au_n_hat_rho/y/pop`, `au_n_dpop_rho` all stay
READ from `model_object.json`. It tunes nothing toward any band. It does not change the HY exhibit's
solver path. Coverage: it retires 3 twin-own states and lands production's `ln_N` definition, so the
coverage count is **reported, not predicted**.
