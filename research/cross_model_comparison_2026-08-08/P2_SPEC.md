<!-- model-sha1: 8e5eca8ce1626a1f44a3c8b5c117a473b3d5499f | repo-head: e675dac | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-08 (tree carries uncommitted P1) -->

# P2 SPEC — fiscal satellite made arithmetic-capable

Inputs: fiscal F1/F3/F4 (`fiscal_public.md`), P0.4 AU SS vector
(`phase0/au_fiscal_ss_vector.md`), P1's `w_G_res`/`tau_G_res` twins (must mirror any
law change — comment in the .mod says so).

## Edits

**(1) Debt identity, deviation form (F1).** Replace `w_G`'s smoothing law
(`rho_wealth_smooth`, an invisible off-model consolidation absorbing ≈55%/10y of any
deficit) with the gap-space identity carrying the FR-BDF nominal-growth erosion
(wp736 eq. 120 correction):

```
w_G - w_G_ss = exp(-(g_y + pi_ss_au/100)) * (w_G(-1) - w_G_ss) + b_G
```

- Deviation form is mandatory: the ratio-level identity would need a nonzero SS
  primary balance (`b_G` is a gap object, SS=0). `pi_ss_au` is %/q → **visible /100
  bridge**; `g_y` fraction/q. Quarterly erosion ≈ 0.9863.
- Stability is the rule's job (`kappa_debt_fiscal=0.05`): system matrix
  [[0.9863, −1], [0.05, 0.9]] → complex pair, modulus ≈ 0.968. FR-BDF proves speed
  0.1 suffices; ours is 0.05 through a 0.9-smoothed rule — checked by the battery.
- **Mirror `w_G_res` identically** (same erosion factor replacing its 0.98):
  `w_G_res = exp(-(g_y + pi_ss_au/100))*w_G_res(-1) - tau_G_res + rev_res_gap/100`.
- `w_F`/`w_H`/`w_N` keep the smoothing law (report-only, out of scope) — note the
  asymmetry in the comment.

**(2) Service on the actual stock (F1).** In `b_G`, replace
`(i_G-(i_ss+tp_ss))/100 * w_G_ss` with `... * w_G(-1)` — restores the r−g snowball
(rate deviation × actual stock; SS-clean since the rate deviation is 0 at SS).

**(3) Minimal revenue side (F4).** Add to `b_G`:
`+ w_c*tau_GST_gap + w_bG_payg*tau_PAYG_gap + w_bG_cit*tau_CIT_gap`
- Bases as GDP-share weights: `w_c` (existing consumption share), new
  `w_bG_payg` ≈ compensation share, `w_bG_cit` ≈ corporate GOS share — calibrated
  from national accounts, disclosed. **Verify the tau gaps' unit class first**
  (rate-gap fraction vs percent) — bridge if needed.
- Sign: higher rate ⇒ more revenue ⇒ `b_G` improves (+).

**(4) AU steady-state vector (F3, P0.4).** Swap the France-verbatim six:
`w_G_ss −1.6→−0.9`, `w_F_ss −2.8→−7.0`, `w_N_ss 0.08→0`, `tau_G_ss 0.16→0.065`,
`tau_F_ss 0.026→0.020`, `tau_N_ss 0.00026→0`; `rho_stab_1=0.1` stays (calibrated
speed, disclosed). All quarterly-GDP ratios (−0.9 = −22.5% of annual GDP). Sources:
ABS 5232 T28 / 5512 / 5206 series cited in `phase0/au_fiscal_ss_vector.md`; disclose
per coefficient policy. Note the P1 transfer-leg elasticity `1/tau_G_ss` self-adapts
6.25→15.4 — correct (a 1pp-of-GDP cut is proportionally larger when transfers are
6.5% of GDP, not 16%).
- `w_N_ss=0` makes the N sector cleanly inert (yf_N→0, b_N→0) — matches ABS folding
  NPISH into households.
- Known caveat (P0.4): the satellite closure forces SS NIIP=0; households absorb the
  implied +7.9 (measured ~6.7–7.35) — disclosed, report-only.

## Verification
Same pattern as P1: diff review + unit-class audit; full battery (cp_gap seam is
live: w_G → cp_gap → i_10y_eh → UIP — watch all three BK gates + the C21 register);
repin; nonmon reversion under eps_tot_perm must stay clean (the P1 twins' mirroring
is the failure point to watch).
