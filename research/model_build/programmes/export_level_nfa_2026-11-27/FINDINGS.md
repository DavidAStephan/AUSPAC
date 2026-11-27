<!-- model-sha1: 662c5b76bc38205a37187ff101d0d02d4f2f1196 | repo-head: ba23de4 | flags:  | written: 2026-11-27 -->
# Programme XN findings: the exports level and an FRB/US-style NFA term (2026-11-27, register §1.-1213)

Reads only, no model change. R0 in the dev workspace (`~/AUSPAC_devws`, rsync of the live tree), joint 662c5b76bc38. Runs (each judged by
`XN SOLVE: DONE`): `evidence/XE1.txt` (T = 400, the export parts), `evidence/XE2.txt` (T = 1000, the world-demand leg off),
`evidence/XB1.txt` (T = 1000, the FRB/US variants, **VOID for the closure variants**: see B.0), `evidence/XB2.txt` (T = 1000, the
FRB/US variants on gap-form references and the no-closure control). Tools `tools/xn_run.sh`, `tools/xn_solve.m`, `tools/xn_nfx_patch.py`.
Questions as fixed in `DESIGN.md`.

## A. Why exports end at +1.05 to +1.06 % after +1 % world efficiency

**Q-A1, which part.** Not one part. At Q200 (XE1): non-resource exports +1.058, resource exports +1.068, farm exports +1.000 (shares of the
level about 46 / 48 / 5 %). [stated]

**The mechanism: a 0.1 % real depreciation.** The real exchange rate ends +0.107 % at Q200 (+0.094 at Q1000). The excess is 0.06 points on
a 1 % move, so the earlier claim that price competitiveness "cannot add it" was WRONG (it read 0.06 points as 6 %); withdrawn.
- Non-resource: the target moves 1.00 (world demand) + 0.536 x 0.0011 (the import-price competitiveness gap) = +0.0106, the whole excess. [stated]
- Resource: the depreciation raises the AUD commodity price, so mining cash flow (0.5) and investment (1.99 per unit) rise; mining capital
  ends +1.11 % and mining output +1.059 % (0.49 on efficiency + 0.51 on capital). Domestic use of mining output +1.015 %. [stated]

**Why the real exchange rate depreciates under a GLOBAL shock** (XE2, XB2):
- The FEER leg loads world demand NET of home efficiency (`AU_FEER_L`: world demand less `AU_ELS_L`); it is neutral (efficiency alone
  +0.589, world demand alone -0.589). [stated]
- Row UF's world-demand leg (`au_wd_theta` 0.1003 x `AU_FEERW_L`, R479) loads world demand ALONE; on the joint arm it is the whole +0.100
  of the equilibrium rate. [stated]
- With that leg off (XE2) the joint arm still ends +0.05 % depreciated (the leaky integral, `AU_SEI_L` +0.046), exports +1.027 %, and the
  unemployment gap +0.0016 pp at Q1000. [stated]
- With every leg and the integral off (XB2 "no closure", the real exchange rate 0.012 % at Q1000): exports +1.006, business investment 0.981,
  imports 0.988, GDP 0.996, household consumption 1.006, government 0.996; the unemployment gap +0.0034 pp (slack). [stated]

**Q-A2/A5, the root.** At an unchanged real exchange rate the global shock leaves domestic demand short, chiefly business investment
(0.98 of 1 %), a slack of 0.003 pp. The closure answers it with a 0.09 % depreciation: row EM's integral did so exactly (EML2 +0.103), row
UF's leak plus its world-demand leg keep about the same level. Exports carry the result with leverage (export share times the price
elasticity and the mining cash-flow channel). That the investment shortfall is R430's home-only investment composition (non-mining capital
0.925 after home efficiency, accepted) is [inferred], not stripped. **The model's own internal balance asks for the depreciation; the
world-demand leg's gross form is a second, separable non-neutrality.**

**Q-A3, row EM.** ABL1 +0.012 % real exchange rate with a +0.004 pp unclosed gap; EML2 +0.103 with the gap closed: row EM's integral
enforced internal balance and so revealed the depreciation [inferred from the records' long-run rows]. **Q-A4:** a level: +1.0598 at Q200,
+1.0506 at Q400, +1.0493 at Q1000 (inside the 0.05 tolerance from about Q400).

**Sensitivity.** The long-run unemployment gap moves about 0.035 pp per 1 % of the real exchange rate on this arm, so a leg calibrated on the
Q1000 unemployment gap (R479) pins the rate weakly: the world-demand leg closes a 0.002 pp gap.

## B. An FRB/US-style NFA term

**B.0, a void run.** XB1 ran the term without gating it off on the baseline's reference pass: there it read the NFA LEVEL (its reference
column still zero), moving the no-shock NFA +9.5 % of quarterly GDP at Q1000; the learning neutral rate learned the launch path's own
standing real-rate gap (-0.78 %/q at Q1000). Fixed in `xn_nfx_patch.py` (both switches gated, the rate learns DEVIATIONS from the
reference path); in XB2 the no-shock path is unchanged under every variant (NFA 0.553 to 0.571, the learned rate below 2e-4, the
equilibrium rate -3.8333 to -3.8335). A first XB2 attempt died on a patch error of mine (a trailing comment commented out row EU's `jru`).

**Q-B1, the term alone** (0.125 % of the real exchange rate per point of NFA shortfall, the legs kept; XB2 "nfx 0.125"), Q1000:

| arm | NFA as built | NFA with the term | u gap as built | u gap with the term |
|---|---|---|---|---|
| public spending 1 % of GDP | -44.9 | -18.2 | -0.00002 | **-0.040** |
| private demand +1 % | -54.2 | -22.9 | -0.00009 | **-0.052** |
| commodity price +10 % (permanent) | -33.3 | -14.4 | +0.00001 | **-0.033** |
| world demand +1 % | +3.39 | +1.42 | -0.00002 | +0.003 |
| global efficiency | +3.18 | +1.34 | -0.0002 | +0.003 |

NFA settles at about 40 % of its as-built level; the unemployment gap opens to -0.03 to -0.05 pp, at the LR probe's 0.05 tolerance. One
instrument, two targets, as predicted in DESIGN.md. Temporary arms: NFA back to 0.0000 at Q1000 (eps_s at Q200 -0.36 against -1.86 as
built). On the global efficiency arm exports end +1.012 (the term appreciates on the accumulated surplus).

**Q-B2, FRB/US's closure as a whole** (the term + a learning neutral rate at 0.05, the four calibrated legs off; XB2):
- After permanent shocks both balances come NEAR closing at Q1000 but are NOT settled: u gap -0.007 / -0.009 / -0.006 pp, NFA +1.7 / -7.3 /
  +2.2 % of quarterly GDP and still moving +0.07 to +0.09 per 20 quarters; the learned neutral rate +0.27 %/q (about +1.1 % a year) after the
  public-spending shift and still rising.
- The real exchange rate ends within about 0.1 % of where the calibrated legs put it (public spending -2.13 against -2.11; commodity
  -3.89 against -4.00), with NFA not yet settled, so this is a Q1000 reading, not a solved long run.
- **Two defects.** A temporary rate shock becomes near-permanent: after eps_i the policy rate is still +0.012 %/q and the u gap +0.002 pp
  at Q1000 (the rate learns the shock). The global efficiency arm drifts: GDP +1.049 %, investment +1.127 % at Q1000 and rising.
- Without row EM's integral as well: similar, NFA closer to settled (moves +0.008 to +0.013), u gap -0.005 to -0.007 pp.

**No-closure control** (legs and integral off): u gap -0.077 / -0.041 / -0.066 pp at Q1000 after the public, private and commodity shifts;
that is what the legs close today.

## Options for the principal (none is a model change until ruled)

- **A1.** Accept exports at +1.05 (inside tolerance from Q400) and disclose the mechanism (internal balance asks for a 0.09 % depreciation
  because business investment under-scales).
- **A2.** Re-specify row UF's world-demand leg on world demand NET of home efficiency, the FEER's form: removes the leg's +0.05 on a global
  shock (exports about +1.027, XE2), leaves the integral's +0.05; needs the leg re-calibrated and a light battery.
- **A3.** Trace the root: why business investment ends 0.98 after a global efficiency rise (strip R430's composition). Reads first.
- **B1.** The FRB/US term alone: NOT recommended at 0.125 (permanent u gap at the tolerance). A small loading (about 0.02 to 0.03) would buy
  most of the temporary-shock NFA return for a u-gap cost of about 0.01 pp [inferred, linear; not run].
- **B2.** FRB/US's closure (a learning neutral rate in place of the legs): NOT recommended as built: slow, it makes temporary policy shocks
  near-permanent, and the efficiency arm drifts. Its value here is as a cross-check: at Q1000 its exchange rates are within about 0.1 % of the legs'.
