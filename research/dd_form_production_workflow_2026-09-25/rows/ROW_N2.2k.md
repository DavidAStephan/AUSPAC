<!-- twin mod_sha1: 12468d041339 (record) | written 2026-09-25 | register §1.-590 -->
# ROW N2.2k — the 21 standing D0 rows re-attributed on the record (measurement only)

**Instrument.** `tools/n22k_channel_switches.m`, a copy of N2.2a's probe (`dd_twin/probes/n22a_channel_switches.m`) re-aimed at the
standing rows' own arms (`eps_pibar_au`, `eps_i`, plus `eps_g`, which F1 exposed) and objects, with the FEER leg added as a sixth
switch. MCE (full forward), T = 200. Each switch has its own re-solved no-shock reference; every reference carries the known MCE
no-shock drift flag (|Q200−Q100| 0.27–0.32 %, the standing MCE u-gap −0.30 pp), so decay *ratios* are unreliable. The comparison
below is of Q200 LEVELS, each arm minus its own switched baseline. Evidence `evidence/n22k_channel_switch_report.txt`
(the exit-time MATLAB fault after the DONE line is the standing benign one).

**MCE, deviation at Q200** `[stated]`:

| row | BASE | no user cost (σ_nm_w 0) | K out of potential (α 0) | no Taylor u-gap | no Okun lfp | no FEER leg |
|---|---|---|---|---|---|---|
| eps_pibar_au / AU_KB_NM | −0.094 | −0.046 | −0.071 | −0.038 | −0.108 | −0.102 |
| eps_pibar_au / AU_K | −0.048 | −0.024 | −0.037 | −0.019 | −0.055 | −0.052 |
| eps_pibar_au / AU_YSTAR_L | −0.016 | −0.008 | 0.000 | −0.007 | −0.019 | −0.018 |
| eps_pibar_au / AU_G, AU_IG | −0.017 | −0.009 | 0.000 | −0.007 | −0.019 | −0.018 |
| eps_pibar_au / AU_Q_NMK_L | −0.018 | −0.010 | −0.001 | −0.004 | −0.022 | −0.020 |
| eps_pibar_au / AU_YER | −0.012 | −0.005 | +0.002 | 0.000 | −0.014 | −0.013 |
| eps_pibar_au / AU_HH_COR | −0.020 | −0.012 | −0.002 | 0.000 | −0.024 | −0.022 |
| eps_i / AU_NFA_GDP | +0.170 | +0.183 | +0.180 | +0.224 | +0.158 | +0.217 |
| eps_g / AU_NFA_GDP | +0.026 | +0.030 | +0.029 | −0.004 | +0.033 | +0.031 |

**Reading** (`[inferred]` where marked):
1. **The 17 eps_pibar_au rows are one object, the business capital stock's slow return.** A temporary target shock leaves
   `AU_KB_NM` −0.094 % at Q200. Capital enters potential (the CES), and potential drives G's and IG's potential-linked targets,
   non-market capacity and GDP. Cutting capital out of potential zeroes AU_YSTAR_L, AU_G and AU_IG exactly, and cutting the user cost
   halves every row. The Taylor rule's u-gap leg carries the demand part (it zeroes GDP and consumption), and the capital
   stock's own response to the user cost carries the supply part.
2. **The business-investment host cannot be estimated faster.** The twin's NLS (1996Q2–2025Q4): ECM 0.025 (t 1.07), L1 −0.17
   (t −1.85), accelerator −0.07 (t −0.16), R² −0.11. Nothing is significant, so under R89 the imposed speeds stand. The slow mode is
   not a data-rejected parameter.
3. **The eps_i NFA rows are not the NFA's own speed.** The stock EC `au_theta_nfa` 0.025 (production's) is a half-life of
   ~27 q, already shorter than FR-BDF's ~50 q. The FEER leg is production's value with a correct ×100 bridge. `[inferred]` The NFA
   stock stays up because the trade/income flows feeding it stay off zero while the real side (capital) is slow. **N2.2m as
   specified — shorten the NFA half-life — is therefore mis-aimed.** Its object is the same slow real mode.
4. Consequence for P1–P3 `[inferred, from two kills]`: F1 (§1.-587) and L1 (§1.-588) both improved their targets and were both
   killed by floor-marginal members of these families, which R83 pinned cell by cell. Any row that moves the forward regimes can tip
   one.

**Verdict: RULED (measurement).** N2.2l's candidates (wage-slack ρ, the CES capital response, the Taylor u-weight, participation ρ)
are each diagnostic cuts here, not ECB-MC-form changes. None is data-supported by an estimate; that choice is the principal's.
