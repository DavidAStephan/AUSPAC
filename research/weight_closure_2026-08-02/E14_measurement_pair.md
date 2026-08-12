# E14 note (iii) measurement rider — std(sd_gap) before/after the closure rescale

Both from `matlab -sd dynare -batch "check_identities"` (H=6000 stochastic sim, fixed seed
rng(12345)), REGIME=0. PRE run 2026-08-03 07:0x (pre-patch tree, mod_sha1=19426a2...);
POST run 2026-08-03 (post-patch, mod_sha1=c730f81..., E14 assert live).

| statistic | PRE (raw weights) | POST (rescaled) |
|---|---|---|
| closure print (market)     | 0.594830 vs 0.583 (six-leg) | S = 0.583000000000, rel resid 1.12e-13 (full-S) |
| closure print (non-market) | 0.171764 vs 0.1849          | S_nmk = 0.184900000000, rel resid 1.26e-12 |
| std(yhat_au)  | 2.4412 | 2.4668 |
| std(yhat_E)   | 3.9437 | 3.9684 |
| std(sd_gap)   | 2.0767 | 2.0692 |
| sd_gap/yhat_au std ratio | 0.851 | 0.839 |
| corr(yhat_au, yhat_E)    | 0.8933 | 0.8965 |
| max|sd_gap| over sim     | 7.5377% | 7.4744% |
| identities (1)-(3)       | PASS (<1e-8) | PASS (<1e-8) |

Reading (per math review R4): this pair IS the measured GDP-E-side effect of the rescale —
quote it in the adoption note; never claim a by-construction GDP-P=GDP-E improvement. The
effect is small and directionally favourable (sd_gap variance down ~0.7%, GDP-E/GDP-P cycle
correlation up 0.003). Full logs: E14_prepatch_check_identities.txt and the session
transcript of the post-patch run (per-shock wedge table changed only in the third decimal).
