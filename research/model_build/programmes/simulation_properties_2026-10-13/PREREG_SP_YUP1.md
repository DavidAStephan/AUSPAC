<!-- model-sha1: dd9b5b935bc1ad8afe50a12f6d9d61b78edf1680 | repo-head: 2c1e4997 | written: 2026-10-24 -->
# PREREG SP.YUP1 — Tier 0: what doubled the baseline's demand scalar at SP.H2aR5 (PROVISIONAL RULING R329, register §1.-994)

Written before any run, under the principal's delegation. YUP (the steady-state-consistency scalar that makes the no-shock solve end at a zero output
gap; auspac/parity/rebase_calibration.txt) moved −0.0589 (record efa3266c, SPH2AR4) → −0.1486 (record dd9b5b93, SPH2AR5) when the import deflators went on
data; the same row moved four compiled parameters: au_ecm_pac_m 0.0249 → 0.1277, au_m_pac_L1 0.1452 → 0.1463, au_imp_tar_const −0.326 → −0.634,
au_pc_lvl0 −2.28 → −11.03. No model change; nothing lands.
**Method** (`tools/sp_yup1_switch.sh`, the clone at the record): C0 = recompile + recalibration (run_unconditional.sh) reproduces YUP −0.1486 (to 1e-4);
then each group set back to the SPH2AR4 record's values alone — **mspeed** (au_ecm_pac_m, au_m_pac_L1), **pclvl** (au_pc_lvl0), **impconst**
(au_imp_tar_const), **all four** — recompile + recalibration, read YUP and the terminal gaps. **Read-out line:** the group whose reversion moves YUP back
most names the channel; if "all four" leaves YUP near −0.149, the import-price data history / launch state carries it, not the parameters.

## Result (2026-10-24 18:25; register §1.-995) — evidence/sp_yup1/yup1.log
C0 −0.14843 against the live −0.14858: a 1.5e-4 miss of the 1e-4 bar (recalibration run-to-run), disclosed; the switch effects are ~500× larger.
| reverted to the SPH2AR4 record's values | YUP | MUP |
|---|---|---|
| none (C0) | −0.148 | 0.052 |
| imports speeds (au_ecm_pac_m, au_m_pac_L1) | −0.150 | 0.052 |
| consumption-price launch constant au_pc_lvl0 | −0.154 | 0.053 |
| **import target constant au_imp_tar_const** (−0.634 → −0.326) | **−0.076** | 0.018 |
| all four | −0.083 | 0.020 |
**Reading:** the import target constant carries the doubling. It is the full-sample OLS mean of the import target's residual (imports.m:180-194, the
elasticity imposed at 1); on the data history the import relative prices trend down, so the constant centres a drifting series and the launch sits far
from it, and the steady-state scalars (YUP, MUP) absorb that gap. A candidate remedy — normalising the constant at the launch (or on a recent window, or
trend terms in the relative prices) — changes how an ECM target constant is anchored, a design choice that should be consistent across hosts: NOT taken
under the delegation; disclosed and put to the principal (DISCLOSURES 28).
