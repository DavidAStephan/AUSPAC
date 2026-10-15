<!-- model-sha1: 566bed8a9f6187fe94ed3b382a61e6c2d56ef650 | written: 2026-10-15 -->
# PREREG SP.G — household wealth as a LEVEL term in the consumption target (R233)

Written 2026-10-15 before any clone run. Record 566bed8a9f61 (SPFL1). The principal (R233): "Level form anyway (ECB-BASE theory)", against the
SP.G Tier 0 reading (§1.-839: the relative form fits the host 4 BIC better; disclosed). `apply_SP_G.py`: the target's wealth term reads
au_c_w·AU_WEALTH_GAP(−1) only; AU_YH_INC_AGG leaves the consumption block.

**C1 expected:** no declaration changes (var, varexo, parameters unchanged; the joint keeps AU_YH_INC_AGG through the fiscal block).
**Bars (R0, `tools/sp_d_knockout.m` control row on the clone; control = the record):**
- P1 purpose: the joint model's AU_HH_TARGET equation contains no AU_YH_INC_AGG term (the record fails).
- P2 eps_tax consumption peak ≤ 0 (record −0.079 @Q3). P3 eps_i consumption in [−0.35, −0.15], GDP in [−0.45, −0.25] (record −0.274 / −0.351).
- P4 eps_g GDP 1.15 ± 0.10 (record 1.150). P5 eps_s consumption in [−0.20, +0.25] (record +0.109); eps_tot_perm consumption ≥ +0.24 (record +0.523).
**Kill / battery:** the lean chain (clone pilot, C1, Check RC, bars, mini — no new LR failure; live pilot, recalibration, ONE landing battery:
D0 new, D2′, D3, D4 anticipation, D5 ⇒ REVERT; landing examples, sector probe).
