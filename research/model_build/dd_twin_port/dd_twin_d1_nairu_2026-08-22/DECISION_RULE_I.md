# DECISION RULE I — step 3a (fifth pass): is option B-f INERT for the SHOCK exhibits?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-105. Probe `dd_twin/probes/convention_irf_probe.m`. **Report-only; `res_carry`
stays `'none'` by default.**

## Why

Rule H found `res_carry = 'hosts'` closes the level outright (mean `Y_GAP` −0.00749, **WALL T7
PASSES**, with `U_GAP` +0.57 pp, `I_GAP` −0.34 %/q, `PI_GAP` −0.018 %/q — a sane no-shock
baseline). Rule H also **argued**, and did not measure, that a residual convention is inert for
anything that differences two simulations. That argument is not free: `parity/monetary_irf.m`'s
walls P2/P5/P7/P9/P14/P16/P18 are **relative peak misses against certified production pins at a
1e-2 wall**, and the twin's demand identity is written on **levels**, so a different baseline level
changes the share weights a log-deviation is taken over. The IRF is a difference of two solves,
but the model is not linear, so "the residual cancels" is a claim about a nonlinear system and
needs measuring before it is used to license a convention flip.

## The legs

The 100bp `eps_i` monetary shock (size read from `dynare/pins/CURRENT_IRF_PINS.txt`, never
hardcoded), run under `res_carry = 'none'` and `res_carry = 'hosts'`, T = 60. For each of
consumption, total business investment, dwelling investment, `AU_PQ` inflation, `AU_I10Y_GAP`,
`AU_S_GAP` and `AU_U_GAP`: the signed peak, the peak quarter, and the relative change between
conventions.

## Predictions

* **P-I1** every peak **SIGN** is unchanged between the two conventions.
* **P-I2** every peak **magnitude** changes by less than **5 %** relative.
* **P-I3** the `fx_ok` leg holds under **both**: `AU_S_GAP ≤ 0` throughout Q1–Q12 (appreciation on
  a tightening — a gate WALL, not a comparator).

## The rule

1. **P-I1 ∧ P-I2 ∧ P-I3** → the convention is effectively inert for the shock exhibits. B-f's blast
   radius is confined to the level walls and step 3b is a **low-risk** pass.
2. **P-I1 ∧ P-I3 hold, P-I2 fails** → the convention moves magnitudes against 1e-2 parity walls.
   B-f still stands as the level's explanation, but step 3b becomes a **re-pinning pass** and must
   be scoped as one. Not a refutation — a cost.
3. **any sign flips, or P-I3 fails** → B-f is **dangerous** and the design ruling must weigh a
   correct level against a broken shock exhibit. Reported as such; nothing flipped.

## Hard rules carried in

Production untouched. Nothing committed. `opts.res_carry` default stays `'none'`. Judged by the
report token.
