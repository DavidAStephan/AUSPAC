<!-- model-sha1: 8e5eca8ce1626a1f44a3c8b5c117a473b3d5499f | repo-head: e675dac | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-08 -->

# RUN STATE — cross-model implementation run, started 2026-08-08

**Purpose**: live resume tracker for the autonomous run through the phases of
`IMPLEMENTATION_WORKFLOW.md` (same directory — the full design lives there, read it
first on resume). The principal authorized: *"run through all phases, don't pause
for review unless it seems to be completely necessary."*

**Standing constraints for this run** (from CLAUDE.md + the plan):
- NO commits/stash/branch — the human commits. The tree accumulates changes;
  per-phase diffs are logged below so commits can be reconstructed.
- Consequence: `check_tier3_sync.sh` needs a CLEAN tree → it is **DEFERRED** each
  phase and must be run by the human after each commit. Logged per phase.
- No concurrent MATLAB gates. Batteries sequential, background, 600s+ timeouts.
- Pins read from `dynare/pins/CURRENT_IRF_PINS.txt`, never hardcoded.
- Pause-worthy events only: unfixable gate failure, monetary-IRF sign flip that
  survives loading reduction, destructive-action decisions.

## Resume instructions (if session lost)

1. Read `IMPLEMENTATION_WORKFLOW.md` (design) and this file (progress).
2. `git status` + `git diff --stat` to see accumulated edits; each phase section
   below lists intended + completed file touches.
3. `python3 dynare/aux/model_facts.py --check` for model-object freshness;
   regenerate via `matlab -batch "addpath('dynare/paper'); export_model_object"`
   after any .mod edit.
4. Continue at the first phase below not marked DONE. Phase-0 agent reports land in
   `research/comparators/cross_model_comparison_2026-08-08/phase0/`.

## Phase ledger

| Phase | Status | Evidence / notes |
|---|---|---|
| P0 diagnostics fan-out (6 agents) | **DONE** | all 6 in `phase0/`: rho_lh ESTIMATE-STANDS; CES slope audit 5P/3F (register candidates); saving weights VALIDATED; AU fiscal SS vector derived (w_G −0.9, tau_G 0.065…); wdr series BUILT 1991Q1–2026Q1; adding-up derivation (superseded in part — see P1) |
| P1 household income package | **DONE** (tier3 + Check F deferred) | Legs: (a) alpha_c_wb=0.10 wage-bill leg; (b) alpha_tr_tauG=1.0 with w_G_res/tau_G_res EXACT resource-netting twins; (c) recomposition-form tilts + yh_inc_agg — the derived a_c_y=0.7613 was REJECTED (a_c_y=1 is trend-absorption-load-bearing; see P1_SPEC.md ADDENDUM); (d) yh_dis_rep bridge. h_pac regen ×2; EIG_PIN.R2 re-pinned 1.091724→1.092277 (procedure followed). Gates: bk_var PASS, bk HYBRID PASS, bk MCE PASS, GN PASS, C21 PASS, repin+nom/sup pins PASS, C18 PASS, app_tables/app_b/paper_dims PASS (429/93/722), Check E PASS. change-reviewer: PASS-with-notes (all addressed). DEFERRED to human: check_tier3_sync (clean tree); DEFERRED to P7: Check F paper↔pin sync (20 quoted IRF numbers — pins will move again in P2–P4). |
| P2 fiscal arithmetic | **DONE** (full battery PASS) | **The stability saga (4 gate iterations, all diagnosed + fixed):** (i) debt identity + stock-form rule transplant → max eig 1.0738 — root cause: the compiled tau_G rule had kappa OUTSIDE rho_stab_1 smoothing (LR gain κ/ρ=0.5), an unfaithful FR-BDF transplant; eq.125 verified in wp736 = FLOW-form feedback → rule re-derived to `+rho_stab_2·b_G` (0.1, FR-BDF verbatim), kappa_debt_fiscal REMOVED. (ii) still 1.0185→ found P1 spec bug: transfer leg was a flow-loading; scaled by (1−rho_tr) to impose the unit elasticity at the LEVEL. (iii) still 1.0073 → bisected: sole driver = AU tau_G_ss 0.065 doubling the transfer-elasticity loop gain; alpha_tr_tauG 1.0→0.40 = transfer share of the consolidation mix (reproduces France's proven loop gain 3.08 vs 3.125). (iv) eps_tot_perm 11.7% tail: permanent resource surplus → quasi-permanent w_G → permanent cp_gap premium discount; kappa_wG_stab target-form stock leg @0.25 (ρ₁κ̃=0.025/q = the old pull-back's absorption speed, now as a visible instrument response). All four fixes carry falsifiable comments at the equations. Twins (w_G_res/tau_G_res) mirror every rule change — superposition maintained. Edits: identity w/ exp(−(g_y+pi_ss_au)/100) erosion (visible /100, g_y is %/q!), service on w_G(−1), revenue legs (w_c/w_bG_payg=0.47/w_bG_cit=0.20), AU SS vector (w_G −0.9, w_F −7.0, w_N 0, tau_G 0.065, tau_F 0.020, tau_N 0). Diagnostic dynare/diagnostics/p2_mode_diag.m (temp). **Post-battery additions:** (v) MCE nominal breach (CPI −0.156 vs 0.15 bound; P1/theta baseline already at −0.148 = 99% of bound): diagnosed generic — kappa_w·pv_u_gap amplifies ANY deeper real path under MCE; tr_H_fisc RICARDIAN NETTING built (fiscal transfers excluded from forward permanent-income objects, kept in backward HtM leg — principled + family-aligned) but insufficient alone → **alpha_tr_tauG parked at 0.05 GATE-CONSTRAINED PLACEHOLDER; ⚠ RULING NEEDED: MCE CPI bound vs transfer-channel size vs MCE slack pricing** (restore 0.40 if ruled the channel's way). EIG_PIN.R2 re-pinned 1.092277→1.091788. Appendix B formulas updated for ALL P1+P2 changed equations (c_hat recomposition, SR wage-bill leg, tr_H, tr_H_fisc, tau_G, b_G, w_G, twins). Dims now 430/93/725. |
| P3 world demand | **DONE** (in the P2 battery) | Data: data/wdr_observable_q.csv + data/build_wdr_observable.py landed (from P0.5; 1991Q1–2026Q1, market-share rotation inside weights, beta_x=1 stands). Model: eps_wdr stderr 0.005→0.0268 (measured std — the old guess under-scaled world-demand shocks 5×); BGP tie g_world=g_y STANDS (demeaned mapping, documented at dln_wdr). Deferred to P5: varobs/panel integration + cn_gap export leg (significance-gated). |
| P4 stock-flow wealth | **PARKED — gate-blocked** (model reverted byte-clean; design preserved in P4_SPEC.md) | Implemented and tested: fwstock accumulation form (theta_fw EC + structural s_fw=0.0625 + revaluation proxies) + kappa_ihq dwelling-quantity leg. EVERY meaningful persistence breaches the FULL-MCE CPI bound (0.05→−0.1515, 0.10→−0.1508, 0.20+kappa_ihq=0.05→−0.1500 vs 0.15; P2-final baseline −0.1497 = 99.8% of bound). Same wall as alpha_tr_tauG: ⚠ **the MCE nominal headroom, exhausted at the theta-closure baseline, now blocks the entire channel-enrichment program** — one ruling (bound level vs channel depth vs MCE slack pricing) unlocks P4 + the P2 transfer channel together. Gates confirmed green after revert (R0/HYBRID/MCE PASS, object fresh). |
| P5 estimation pass | **DONE** | 7 single-equation agents, evidence-only. **1 ADOPT**: `alpha_c_wb` 0.10→**0.18** (t_NW=2.27, significant in every window — the P1 calibrated leg is now estimated; sign guard re-run, yhat_au −0.4615→−0.4929%, no flip). **Owed §1.-21 rider DISCHARGED**: `chi_m_cyc`=0.50 AU-confirmed (χ̂=0.513, se 0.617, nested F=0.00; upper bound χ≥2.0 rejected — do not raise). `beta_u` provenance corrected ("NATIVE OLS value" was false — it is an Okun-equivalence calibration, now corroborated by direct estimation). 6 items tested NEGATIVE and recorded (Δu in wage PC, asymmetric speed limit, constrained gamma_w, Δu in policy rule, mining hurdle rate, cn_gap export leg, PEER-B NAIRU). Full ledger: **P5_ADJUDICATION.md** — including 6 non-parameter findings needing rulings (⚠⚠ `l2_data_layer_v2.mat` u_hat 2 quarters out of step; ⚠ `lambda_i` above every estimate; ⚠ `omega_lh` wrong rate vintage; b1_c clamp is COVID-driven; pi_w demeaning seam; lambda_w reproduces only in the defective vintage). |
| P6 Tier-3 mechanical batch | **DONE** (3 adopted, 1 data-blocked, 2 parked) | `alpha_CIT` re-derived structurally = `uc_k_ss/(1-tau_CIT_ss)` = 3.53 (the free 0.02 was ~180× below the Jorgenson value — decorative); `cg_k` capital-gains smoother in `uc_k` (raw quarterly pass-through at gain 60 was injecting price noise); `pcm_f` drift disciplined to US trend inflation + commodities. **BLOCKED**: WACC weights — the NFC liability split is genuinely not in the repo (only national/household/govt 5232 tables); exact pull recipe recorded, France's 0.5/0.3/0.2 stands disclosed. **PARKED**: i×NFA leg (steps into the parked `nfa_reval` unit-class ticket §5.39 — needs the ruling, not a drive-by), `q_nc_rep`. Ledger: **P6_LEDGER.md**. |
| P7 RDP text | **DONE** (Check F sync in flight) | All 7 Tier-4 items landed + the §3 "ahead of the family" claims; plus the P1/P2 ground-truth repair (S10 debt-rule section rewritten, S05 c_hat re-displayed in recomposition form, tab_financing Panel A restructured, "largely report-only" retired, historical statements marked [superseded]). Appendix B formulas updated for every changed equation across P1/P2/P6. Dims 431/93/729 throughout. Report: **p7_prose_report.md**. |
| Battery ledger | — | per-phase gate results appended below as run |

## Log

- 2026-08-08: Run started. RUN_STATE.md created; P0 workflow launching.
