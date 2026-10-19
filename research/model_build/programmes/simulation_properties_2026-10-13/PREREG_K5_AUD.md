<!-- model-sha1: 664db2d23bafd6fde66fcd6f23e7b97bff96e02c | repo-head: f00364f | flags:  | written: 2026-10-19 -->
# PREREG K5_AUD — W3E-R's K5 known-answer control, re-derived for an A$ mining target (R285; reopens R207's K5 premise)

Written 2026-10-19 before any run. R285 (principal, on R-H5b): "Re-derive K5 for an A$ target". R207 (§1.-795) had declined to re-judge K5's premise; this
row re-derives the CONTROL, not the wall: W3e's verdict rule (ρ ≤ 0.99288), its witness bar (1e-2) and every other control are unchanged.

## K5's purpose and the re-derivation (`apply_K5_AUD.py`)
SPEC_W3E_R (§133, §258): a known answer — the root instrument reads the RIGHT host's target (it separates a wrong target index) and recovers an EXACT root.
The old K5 measured the root of AU_IB_M's target against 1 − au_lambda_pcom, which holds only if the target is the commodity component alone. Re-derived:
K5a (the target equals cf_load·(1 − s_rent)·(dev AU_PCOM_L + dev AU_S_GAP/100 [A$ term only if AU_PCOM_AUD_L is in the model]), 1e-10 relative);
K5a-neg (A$ only: dropping the FX term breaks the match by > 1e-6 — the control sees the channel); K5a-idx (the reconstruction does not match AU_IB_NM's
target — a wrong index is separated); K5b (the commodity component's root = 1 − au_lambda_pcom ± 1e-3, AU_ELS_L undisturbed); K5-neg unchanged (level-fed > 0.999).

## Controls (fixed now)
- **C-K1, the record** (a fresh scratch copy, with `apply_LEAN_SCREEN.py` too, run through `run_screen.sh` with SCREEN_SKIP_PILOT=1 — the LS1 controls are
  read from the same run): K5a PASS, K5a-neg "n/a", K5a-idx FIRES, K5b 0.90000, K5-neg FIRES; PF GATES ALL WALLS PASS; the witness 9.08e-3 — i.e. on the
  record the re-derived K5 reproduces the old verdict.
- **C-K2, the SP.H5 clone** (`sph5_clone`, gates alone): K5a PASS, K5a-neg FIRES, K5a-idx FIRES, K5b 0.900. If any fails, the re-derivation is withdrawn.
- **Then the H5 verdict** is read from the same C-K2 run: W3e passes only if the witness (now printed per host) is < 1e-2 — **the witness bar is NOT
  reopened (R207/R283 stand)**; a failing witness is reported with its host, and H5 goes back to the principal.
