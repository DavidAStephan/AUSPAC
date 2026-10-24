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
