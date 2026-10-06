# DECISION RULE P58 — STEP 2 under REORDER_RULE_R3: the price HOST (P56's port) + the wage block as PRODUCTION'S PHILLIPS CURVE, one row

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: d1e7a1f3 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24, drafted while P57 ran and FINALISED (§0) before the P58 run -->

**PRE-REGISTERED BEFORE THE RUN.** Protocol `REORDER_RULE_R3.md` §2: cumulative on the P57 tree;
kill clauses K1, K2, K4, K6; Check Z recorded and its DEFECT set must be explainable by blocks not
yet landed; the pin does not move; nothing sealed touched; nothing committed.

## §0 BASELINE = THE P57 TREE (filled from P57's `dd_twin/P57.done` before this run)

See `FINDINGS_P57.md` §1 (written before P58 launched): the P57 tokens, its PF numbers and its Check Z
diagnostic are the baseline every P58 prediction is measured against.

## §1 THE OBJECT

### §1.1 The price host — P56's port verbatim (`p56_code.patch`, prices files only)

`au_ecm_pac_pq` ← `b0_pQ` 0.2577; `au_pq_pac_L1` ← `b1_pQ` 0.3037; `au_pq_ulc_sr` ← `gamma_ulc_nm`
0.3488 on the `pibar`-netted regressor (two additive regressors); `au_pq_ygap_sr` = `b2_pQ/w_qn_nm/100`;
`au_pq_uck_sr` = `gamma_uck_nm/100` on `diff(AU_RKB_GAP)`; the re-mint after the port. Measured at
P56: every chain and PF wall green; P56-N5 measured the two new legs inert on Check Z, but they are
production's and stay (FULL FIDELITY; refusing a leg because it does nothing is not a rule).

### §1.2 The wage block — RE-SPECIFIED as production's Phillips curve, NOT a PAC host

Production (`au_pac.mod:2707`, `gamma_w` = 0, `kappa_spill·share_n_m` ≈ 0) in the twin's variables
(fraction/q; every bridge visible):

```
diff(log(AU_W)) = au_w_pac_L1 * diff(log(AU_W(-1)))          <- lambda_w        0.4979
                + au_w_anchor * AU_PIBAR/100                  <- (1-lambda_w)    0.5021   [%/q -> fraction]
                + au_w_prod_sr * diff(AU_PROD_TR)             <- (1-lambda_w) on dln_prod = dln_lambdaN (the TREND, :2676)
                + au_w_slack * AU_U_GAP(-1)                   <- -kappa_w * pv_coef(b_u_gap) * 1e-4 (P55's map)
                - au_w_rw_gap * diff(AU_RW_L(-1))             <- lambda_rw      0.03
                - au_ecm_pac_w * AU_RW_L(-1)                  <- lambda_rw_lvl  0.055
                + res_AU_W
AU_RW_L = log(AU_W) - log(AU_PQ) - AU_PROD_TR - au_wage_tar_const   <- ln_rw_level (:3195), in logs
```

**Why this is the faithful architecture, measured not preferred.** Production's wage equation has
no forward expectation and no growth-neutrality correction; the twin's kind=dd PAC host added both.
§1.-143 measured `lambda_w` = 0.4979 *inside* that host diverging the PF seed (ceiling (0.10, 0.25]);
§1.-145 measured the price block's `pibar` netting needing this block's `pibar` indexation. Under the
principal's brief — *architecture changes, economics does not* — the architecture to keep for a
non-PAC equation is production's. The `AU_W_O` norm and its AR law are kept (WALL 1 replicates
`AU_W_O`; the inversion carries it); no wage equation reads them. Timing: `AU_RW_L(-1)` is exactly
`ln_rw_level(-1)` — the old target's one-quarter lag in `AU_PQ`/`AU_PROD_TR` is gone.

**Blast radius, enumerated from the sources (not assumed):** `pe_eval_names.m` drops
`pac_expectation_pac_w`; `build_joint_mce` parses ≥ 8 hosts (9 remain); Check X S5 counts an `_O`
target with 0 expectation terms as SIMPLE (no violation) and the `AU_W` host no longer matches its EC
regex at all; `tot_parking.m:246` reads `au_ecm_pac_w` (name kept, = `lambda_rw_lvl`);
`twin_baseline`'s host-residual list names `res_AU_W` (kept); the brake probes print prose naming
`AU_WAGE_PAC` (updated to `AU_WAGE_PC`); Check V: `h_pac_w_*` and the GN vanish (MINTED by name),
`au_w_anchor`/`au_w_rw_gap` new and PORTED, `au_beta_discount_w` gone; the RDP's *"ten error-correcting
PAC hosts"* sentence in S02 becomes nine (updated at the final seal, with the dims).

### §1.3 Also in this step

`parity/monetary_irf.m`'s Taylor *"free estimates land on production's"* bullet (re-queued four
times; the `b2_c` bullet was fixed by P52's patch at P57).

## §2 PREDICTIONS

- **P58-A** chain walls all PASS (PILOT GATE — WALL 6 loses its `wages` mint rows; PARITY 2 T7 inside;
  PARITY 3; CUTOVER). ⚠ WALL 1's `AU_W` replication is a wall on the Phillips curve's fit to history
  with production's coefficients and `res_AU_W` calibrated — predicted PASS (the residual absorbs).
- **P58-B ⭑ PF PHASE-2 PASSES with `lambda_w` = 0.4979 live** — the measurement this row exists for.
  The forward wage `PE` is gone; the wage-price loop is production's backward one. No number predicted.
  If it fails, the ladder is: (i) `au_w_pac_L1` → 0.10 (P55's passing rung, diagnostic only), (ii)
  `au_w_anchor` → 0, (iii) `au_w_rw_gap` → 0; each on `pf_phase2_probe` editing BOTH sources.
- **P58-C** monetary inflation peak: between P56's −0.0719 @Q19 (96 %) and P55's −0.0978 @Q18
  (131 %); phase earlier than P56's Q19. Not walled.
- **P58-D** Check Z diagnostic: `eps_pibar_au/cpi` — the P56 DEFECT — does NOT appear (the netting
  now has its complement); the `eps_s`/`eps_wdr` consumption legs' state is P57's (the income object
  is landed; what remains on them is policy's 4–6× rate response, P59). `pQ` count falls; `wages`
  count falls or stays. Every DEFECT present must name an unlanded block (policy, employment, housing,
  ib_nm, trade, mining, financial, fiscal, belief) or it is this step's own.
- **P58-E** dims: P57's endo − 3 (`pac_expectation_pac_w`, and the two `h_pac_w`… are parameters —
  endo −1 for `pac_expectation_pac_w`, +1 for `AU_RW_L`, minus the PAC's `diff(AU_W_O(-1))` aux if
  no longer referenced… **predicted from the ENCODING: endo unchanged ±2**; params −4 (`au_beta_discount_w`,
  `h_pac_w_constant`, `h_pac_w_var_…`, GN) +2 (`au_w_anchor`, `au_w_rw_gap`) = **P57 − 2**, then
  +2 for the price legs = **P57 param count**.
- **P58-F** tokens: `PRICES BLOCK: PORTED`, `WAGES BLOCK: PORTED`; the eleven battery tokens as at P57.

## §3 KILL CLAUSES (R3 §2)

K1 any TIER-1 wall; K2 SANE/nominal/reversion; K4 unregistered token move; K6 `AU_RW_L`'s launch
value × `au_w_rw_gap` reported (sized; a kick above 1e-3 in host units is a stop). K3 is a recorded
diagnostic. **Refused in advance:** any `au_w_pac_L1` other than 0.4979 in the shipped tree.
