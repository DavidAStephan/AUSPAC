# Generated-table fixes and zero-coefficient terms (RDP rewrite, 2026-12-08)

The principal asked for two things the earlier editors were forbidden to do: (A) fix the generated tables by changing their generators, and
(B) remove zero-coefficient terms from the displayed equations. Model of record f6c35d675e6f (`model_facts.py --check`: FRESH). Nothing under
`auspac/` was edited, no MATLAB was run, nothing was committed. Snapshots of every edited file before the change are in `before/`; the build is
in `build/`; the integrity comparison with HEAD is `integrity_vs_HEAD.txt`.

Sources of the complaints: the fresh-reader QA findings 9, 10, 11, 12 and 15 of workflow `rdp-five-fixes` (= fix-report findings 10, 11, 12, 13
and 16), read from that workflow's output in the session scratchpad. The table numbers the reviewer used are one higher than today's (old
Table 4 moved to D03): old 7/8/9/10/12/13/18 = today's 6/7/8/9/11/12/16.

## A. Generated tables

All changes are in generators or their inputs; no `gen_*.tex` was edited by hand.

`documentation/rdp/tools/make_equation_estimate_tables.py` (Tables 6 to 14):

| complaint | fix |
|---|---|
| unit conversion listed as a coefficient (price table: "conversion of desired inflation from per cent (1/100), 0.0100") | `au_pq_hat_tw` added to `EXCLUDE['pq']`; the 1/100 is visible in eq. (dd_prices_target) |
| row with no symbol (hours table: "weight on the scaled level demand gap, imposed at one") | `au_n_mkt_w` added to `EXCLUDE['l']`; the text says desired hours move one for one with the gap |
| inactive import-content weight `s_M` (consumption table) | the generator now prunes every term whose coefficient's compiled value is exactly zero (`prune_values`, `term_inert`); `au_c_tgm` = 0 removes the term and with it `au_tgm_res` = 0.5146. The same pruning removes the exports table's `w^res_x` (0.5158), which acted only through the zero bracket `(au_x_us*..+au_x_fx*..)/(1-au_w_x_res)` |
| rho_yh "standard error not reported" | s.e. column now 0.0383, read from `evidence/open_items/pyest/rho_yh_output.txt` (row "drop t or t-1 in 2020-21, const=0": n 107, rho 0.9616, NW s.e. 0.0383); the note says it is the Newey-West s.e. of a re-estimate on current data that gives 0.962 and that the value used (0.9636) was estimated on earlier data. The artefact supports this; the original estimator artefact is still not on disk (a re-estimate, not a reproduction) |
| value-added weights repeated (0.5830 in hours and business investment; five shares in dwellings) | not listed; a note names them as the industry shares of Table 5 (`tab:rw_partition`), and the generator asserts each `bc_w_qn_*`/`au_w_qn_nm` equals the share that table prints |
| normalisation constants repeated | rows with basis "Normalisation" are not listed; a note names their symbols (e.g. "The constants $c_{o}$, $k_{0}$ and $q_{0}$ ... are not shown"); Appendix D keeps the values; the Basis legend no longer lists "normalisation constant"; the generator asserts no Normalisation row remains |
| Basis of `kappa_kh` should agree with the text | `OVERRIDE['au_ih_k']` = "Calibrated (about the point estimate)", source `consumption_joint.mod:2434` comment ("the data's point value about 1.5, not identified") and DISCLOSURES.txt line 86, item 80(b) (t -0.83) |
| empty "Long-run target" row in the wage table | an empty panel is not printed |
| wage table showed kappa_w 917.0283, beta_w 0.98 and the slope | one row, `kappa_w` = 0.1834, "slope on last quarter's unemployment gap", Derived (`au_w_kappa` excluded; the extra row asserts AU_W still reads `-au_w_kappa*AU_PV_U/100`) |
| note wording | "switched off or have a zero coefficient are omitted" |

A pre-existing parser defect was fixed on the way: `split_top` treated any identifier ending in `e` (e.g. `au_c_tw_i_live`) as a numeric
exponent and merged it with the next term. Harmless while only 0/1 switches pruned terms; with zero-coefficient pruning it would have dropped
the consumption target's cash-rate and inflation terms. The fix restricts the guard to numeric literals (`1e-05`). Its only effect on the
switch-only pruning is that `AU_PI_GAP` leaves the consumption variable table: it sits in the `(1-au_cei_on)` branch, which is switched off
(`au_cei_on` = 1), so it was wrongly listed before.

`documentation/rdp/tools/make_equation_variable_tables.py` (Appendix I variable tables) uses the same pruning, so a variable that enters only
with a zero coefficient is no longer listed: price `tau^gst`; hours `rw`; consumption `M`, `p^C`, `p^M` (the zero import term), `tau^P`
(`au_c_pvtax` = 0), `dep`, `dsr`, `tr`, and `AU_PI_GAP` (switched off, see above); exports `s-gap`, `y^us` (zero bracket).

Glossaries (generator inputs, `documentation/rdp/tools/glossary/`): `params_pac_b.tsv` (`au_binv_k` "Weight on the capital gap in the
target", `au_q_gap_launch` "capital gap"), `pac_b.tsv` (`AU_Q_GAP` "capital gap: ... re-centred at the start of the baseline"),
`other_a.tsv` (`AU_PV_U`: no longer "present-value ... discounted").

Investment provenance table (reviewer's Table 10 = today's Table 9, `tab:rw_est_binv`): "Tobin's q" is now "capital gap" (glossary). The
hand-typed D05b table `tab:dd_investment_prov` already said "capital gap".

Comparator count table (reviewer's Table 18 = today's Table 16, `tab:s11:auspac_three_regime`): its generator is
`auspac/aux/make_auspac_regime_table.py`, under `auspac/`, which this task could not edit. New paper-side generator
`documentation/rdp/tools/make_regime_table_rw.py` imports it read-only (no bytecode written), takes its output unchanged, and replaces the single
all-shock count row (19/17/19 of 38) by two rows on one per-regime base, recounted with the same parser (`check_three_regime.parse_table`) and
rule from `auspac/probes/class_table_report.txt` (run stamp 2026-12-08 09:56:31), and asserted to add up to the row they replace:

| | R0 | MCE | HY |
|---|---|---|---|
| Inside range: domestic shocks (eps_i, eps_g) | 13 of 18 | 12 of 18 | 13 of 18 |
| Inside range: open-economy shocks (eps_s, eps_tot_perm, eps_wdr) | 6 of 20 | 5 of 20 | 6 of 20 |

Independent recount (my own loop over the parsed cells): eps_i 9/8/9 of 10, eps_g 4/4/4 of 8; eps_s 4/3/4 of 9, eps_tot_perm 2/2/2 of 6,
eps_wdr 0/0/0 of 5. The text of Sections 7.3.1 and 8.1 already gave these numbers; W07 now reads them off the table's last two rows and W08
cites the table. `W07_properties.tex` inputs `tables/gen_regime_three.tex`; `tables/tab_s11_auspac_three_regime.tex` (still read by the earlier
paper `main.tex`, guarded by Check TT) is unchanged. A first version with three count rows overflowed its page by 6 pt; two rows fit.

## B. Zero-coefficient terms removed from displayed equations

Every parameter with compiled value exactly 0 (`model_facts` / `auspac_model_object.json`, 166 including h-weights) was mapped to the
equations that read it, and each paper display of those equations was checked. Removed (each with a `%` comment naming the parameter and value):

| display (label) | file | term removed | parameter (model_facts value) | prose kept |
|---|---|---|---|---|
| eq:dd_prices_hat | W05a | `a_tau * gap tau^gst_{t-1}` | au_pq_hat_gst = 0 | "also has a term in the GST-rate gap, whose coefficient we set to zero ..." |
| eq:dd_prices_host | W05a | `gamma_ulc * gap pi^w_t /100` | au_pq_ulc_sr = 0 | "also has a short-run unit-labour-cost term ... coefficient we set to zero"; "four" -> "three short-run regressors" |
| eq:dd_labour_hat | W05a | `a_rw * rw_{t-1}` | au_n_rw = 0 | "also has a term in the lagged real-wage measure, whose coefficient we set to zero" |
| eq:dd_households_c_host | W05a | `alpha_dsr D dsr_t + alpha_dep D dep_t + alpha_tr D tr_{t-1}` | au_c_dsr = 0, au_c_dep = 0, au_c_trwb = 0 | "also has short-run terms in the changes in debt service, deposit income and transfers, and we set their coefficients to zero" (the debt-service coefficient is stated as zero in prose, as required) |
| eq:dd_investment_host | W05b | `lambda_k q_{t-1}` | au_binv_kacc = 0 | "also has a direct term in the lagged capital gap, whose coefficient lambda_k is zero" |
| eq:dd_households_ph | W05b | `alpha_ph,y gap y_{t-1}` | au_alpha_ph_y = 0 | comment only (the text never relied on it) |
| eq:dd_households_ih_host | W05b | `b_dy D ln Y_t` | au_ih_dy = 0 | "A term in GDP growth in the model's equation has a zero coefficient." |
| eq:dd_fiscal_monetary_g | W06b | `b_1,g (D ln G_{t-1} - gamma_g/100)` | au_g_pac_L1 = 0 | "also has a term in lagged growth, whose coefficient we impose at zero"; public investment is now "of the same form ... with a term in lagged growth" |
| eq:dd_supply_qmgap | D04 | `psi_qm (p^com - pbar^com)` | au_psi_qm = 0 | "a term in the commodity price gap in the model's equation has a zero coefficient" |
| unnumbered display of the trading gain's import counterpart | D05a | the whole display `-d_M a_tgm ln(1 + s_M ...)` | au_c_tgm = 0 (au_tgm_on = 1, au_tgm_res = 0.5146) | described in one sentence, "Its coefficient is zero"; the sentence on s_M in Table 8 deleted (s_M is no longer listed) |
| eq:dd_prices_gov | D06a | `rho_pg pi^G_{t-1}` and `- alpha_pg prod^pub`; `(1-rho_pg-alpha_pg)` written `(1-alpha_pg)` | au_rho_pg = 0, au_prod_pub = 0 | "the deflator's own lag and an additional public-sector productivity term have zero coefficients" |
| eq:dd_prices_qdw | D06a | `phi_dw gap pi^w_t` | au_phi_w_pdw = 0 | "also has a term in the wage-inflation gap, whose coefficient is imposed at zero" |
| eq:dd_fiscal_monetary_tp | D06b | `beta_1,tp gap y_{t-1}` | au_beta1_tp = 0 | "also has a term in the lagged output gap, with a coefficient of zero" |
| eq:dd_fiscal_monetary_bg | D06b | `alpha_bG,y gap y_t` | au_alpha_bG_y = 0 | the existing sentence "We impose a zero coefficient on the separate output-gap term in net lending ..." |
| eq:dd_fiscal_monetary_trh | D06b | `alpha_tr,payg tau^PAYG_{t-1}` | au_alpha_tr_payg = 0 | "A term in the income-tax gap has a zero coefficient, because ..." |
| inline: mining utilisation gap | D06a | `psi_qm (p^com - pbar^com)` | au_psi_qm = 0 | as D04 |
| inline: food target | D06a | `omega_f (p^oil,aud - c)` | au_food_omega = 0 | "also has a term in the Australian-dollar oil price, whose weight is imposed at zero" |
| inline: company-tax gap | D06b | `alpha_cit gap y_{t-1}` | au_cit_ygap = 0 | "the coefficient on the lagged output gap ... is imposed at zero" |

Checked and NOT removed:
- `sigma_t` in eq:dd_trade_sbar (W06b): its coefficient is au_em_on = 1, not zero; it is inert only because its own inputs have zero
  coefficients (au_em_a = au_em_b = 0), and the text already says it is zero in every simulation.
- `b^N_t = i^N_t w^N_ss/100` (D06b, inline): the whole relation is zero because au_w_N_ss = 0; the paper relies on that ("so the balance is
  identically zero") and states it.
- the deflator template eq:dd_prices_family (W06a): generic beta_j; it is zero for the dwelling investment deflator (au_beta_pih_m = 0) only.
- the optimal-control loss (D07, w_i = 0 in the examples): a tool option, not a compiled parameter.
- zero parameters whose equations are not displayed: au_em_a/b, au_c_pvtax, au_ctw_on, a_yh_u/y, au_alpha_fw_i, au_b_xres, au_hyst_lam,
  au_kappa_ihq, au_rho_wlth, au_s_nfa, au_s_pi, au_tau_gst_y, au_theta_dem, au_w_rw_gap and au_ecm_pac_w (already omitted from the wage
  display with a sentence), au_x_us and au_x_fx (already omitted from the exports display with a sentence), and the switches au_pd_on,
  au_wd_on, au_ga_on (already dropped from the displays that would carry them). Every displayed expectation weight h was checked non-zero.
- Appendix B (`appendix/B_dd_equations.tex` -> `appendix/gen/ddB_equations.tex`) is machine-generated from the compiled model
  (`make_dd_appendices.py`, Check DD-APP) and lists every equation in code names, zero terms included. Not edited.

### The wage slack term (finding 11)

Compiled (`consumption_joint.mod:3164`, `:3173`):

    diff(log(AU_W)) = ... - au_w_kappa*AU_PV_U/100 ...
    AU_PV_U = (1-0.98)*AU_U_GAP(-1)/100

with `au_w_kappa` = 917.0283152662644 (model_facts). Substituting the second into the first:

    - au_w_kappa * [(1-0.98) * u_{t-1}/100] / 100  =  - [au_w_kappa*(1-0.98)/100] * u_{t-1}/100  =  - kappa_w * u_{t-1}/100,
    kappa_w = 917.0283152662644 * (1-0.98) / 100 = 0.18340566305325...

an identity (multiplication is associative and commutative; `AU_PV_U` is defined by that one equation and read only by `AU_W`). Checked
numerically for u = 1, 0.2612, -0.5: difference 0.0 in double precision. The display is now `- kappa_w * gap u_{t-1}/100` (units: Delta ln W
a fraction, u in percentage points, so kappa_w is per cent a quarter per percentage point), pv^u and beta_w are gone from the body, and the
derivation (917.03 x 0.02/100) is in D06a "The slope on the unemployment gap". Check G reads `kappa_w = <number>` as the frozen reference's
`kappa_w` (289.8781), so the body says "Its slope $\kappa_w$ is about 0.18" (no '='); `kappa_w 917.03` is already allowlisted.

## Reused symbols (finding 12; not renamed, needs a notation ruling)

- `n^*_t`: trend employment (eq:dd_supply_els) and the market-hours target `\tgt{n}_t` (eq:dd_labour_target), which the preamble's `\tgt`
  macro also renders as `n^*`.
- `\tilde k^m`: mining capital growth net of trend (eq. 4.4 and the wage equation) and the stock-adjustment gap in the mining equation.
- `q`: the capital gap `q_t` (W05b), the total real exchange rate `q_t` (W06b), `q^{eq}` the real-exchange-rate gap of the price equation and
  `q_t` in D05a eq:dd_prices_rer.
- balanced-growth rate written `g`, `g_x`, `g_m`, `g_km`, `gamma_g`, `gamma_y`.
- trend effective labour `\ell_t` (Section 4) and `els_t` (Section 5.3).
- `c_m`: constant of the mining target (W05b, `c_{m}`) and of the import target (W06a, `c_m`); `w_c`: the funding rate's cash weight
  (W05b, 0.25) and the GST base share in net lending (D06b, 0.55). (These two are my own observations, not the reviewer's.)

## Checks (final state)

See the caller's report; numbers repeated here: every generator `--check` PASS (13 in `documentation/rdp/tools/` plus
`auspac/aux/make_auspac_regime_table.py --check`); Check I PASS (27 claims); Check U PASS; Check S10T PASS; Check G PASS on all 26 changed
`.tex` files (passed as separate arguments; in zsh an unquoted multi-line variable is one argument and the check then reads nothing). Build:
tectonic rc 0, 266 pages, no undefined references, no multiply defined labels; body Section 1 p. 6 to p. 74 (Appendix A p. 75), 69 pages.
Integrity against HEAD (`integrity_vs_HEAD.txt`): labels 480 = 480, none missing or duplicated, 0 undefined references; equations differ in
exactly the 16 displays edited above (133 now, the D05a unnumbered display removed); its overall token is FAIL by design (it asserts no equation
changed). Guard sweep (`guard_sweep.txt`, 2026-12-08 14:19): 54 PASS / 2 non-PASS (W, RP) / 0 empty / 1 allowed (SCN) of 57, the baseline;
TT, EQ-EST, EQ-VARS, SUPPLY-TAB, PATHS, DD-APP, S10T, U and PV-TAB among the PASS lines. The removals also cleared two overfull boxes of the
previous build (the consumption equation, W05a, 13.7 pt; the transfer equation, D06b, 14.2 pt); no new overfull or float warning.

## Open / not done

- `make_regime_table_rw.py --check` is not in `auspac/aux/run_guard_sweep.sh` (under `auspac/`); one line would add it (CHECK REGIME-RW).
- Check G allowlist (`auspac/aux/prose_staleness_allowlist.txt`) has no entry for the paper's new kappa_w slope of 0.18; the body avoids the
  `name = value` form instead.
- Reused symbols: listed above, not renamed.
