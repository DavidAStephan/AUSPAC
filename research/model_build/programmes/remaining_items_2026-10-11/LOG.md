# Programme RI — log (newest at the bottom)

- 2026-10-11 07:57 — state verified: model_facts FRESH 56c8b9d48061, tree clean (50d6f00c), guard sweep 37/37 PASS. Register header corrected (§1.-787, commit 57f9dad5).
- 2026-10-11 — RI.I asked once: the principal keeps DB7.4 and DB4.5 PARKED.
- 2026-10-11 08:03 — RI.A: `tools/ri_a_noshock.m` (R0, T = 800, record calibration). N1.6 u-gap −0.0001/−0.0095/−0.0185 pp at Q200/400/800 (was +0.27/+0.33/+0.43); N1.0b au_g_* 0.553681 = realised 0.5538 %/q, K_DW_USE → 0; W0.3 per-row standard under R97, still a diagnostic. All three RULED (§1.-788); PC1-CRED/DW1/CN1 ledger rows added.
- 2026-10-11 08:08 — RI.B R0 decomposition (`tools/ri_b_rer_legs.m`, reproduces the LR3 eps_pibar_au RER row exactly): the late RER of every transitory arm is 94–100 % the NFA leg (`au_s_nfa`, unidentified: the NFA gap is identically 0 on history, R36); the perm-ToT RER is the S_BAR level (θ_rer_com).
- 2026-10-11 08:21 — RI.B MCE decomposition (`tools/ri_b_mce_legs.m`, W2's own experiment): the late RER is 126–153 % the forward UIP PV's ANCHOR leg (AU_PV_ANCHOR_UIP, ρ 0.995); RER W2 ratio 4.8e-2. Anchor variants (ρ = 1, 0.98) measured in a scratch clone next.
- 2026-10-11 — RI.E RULED (§1.-789): F-DH5a's reasons hold; GDP cell disclosed; perm-ToT RER = ported S_BAR level.
- 2026-10-11 08:42 — RI.B Tier 0 (clone knob): anchor inert → RER late/peak 2.5e-3 (control 4.8e-2), cyclical FX stronger; ρ 0.98 worse on both. Prereg PREREG_RI_B.md committed bd067c06; clone chain `tools/ri_b_clone.sh` launched 08:55 (§1.-790).
- 2026-10-11 08:50 — RI.D/RI.F R0 knock-out probe (`tools/ri_d_u_knockout.m`): controls reproduce +0.0683 and 0.747. RI.D RULED disclosed (§1.-791); RI.F RULED disclosed (§1.-792).
