<!-- model-sha1: 8c272d6b012ac495c2ea22320988279c78708cde | repo-head: 44f25fe1 | flags:  | written: 2026-10-13, BEFORE apply_SP_B.py ran on any tree -->
# PREREG SP.B — the commodity history on the US$ index (R204 filed item (a), §1.-781)

## §0 What is measured already (`evidence/sp_b0_data.txt`, data only)

The history of `AU_PCOM_L` is log GRCPAIAD (the A$ RBA index), `auspac/data/build_dbase.m:152`; `AU_PCOM_BAR` = it on history and
`AU_DPCOM` its difference. In simulation `AU_DPCOM` is driven by the US and China gaps and `AU_PCOM_BAR` is a random walk; the price
equations add `AU_E_L` to reach A$ (`AU_PI_Q_M`, `AU_PI_AU_TRAD`, the oil and fuel levels) — a US$ object. 1993Q1+: quarterly changes of
the two indices correlate 0.751; the implied A$-per-US$ component has sd 0.163 (corr −0.861 with log TWI); 2011Q1 A$ 79.4 vs US$ 123.3;
the mean log level differs by −0.129 (A$ − US$). The record's R0 cells (smoke run of `tools/sp_b_t0.m`, record vs record, all zero
differences): eps_i GDP −0.3781, u +0.0683; eps_s GDP −1.0196, mining investment 0.0000; eps_tot_perm GDP +0.2959, mining +9.6883.

## §1 The build (`apply_SP_B.py`, `auspac/data/build_dbase.m` only)

`P.GRCPAIAD` → `P.GRCPAIUSD` (and the header comment). The pilot rebuilds the dbase and re-estimates every block on it: the mining
target constant (dyn_ols on 0.9949·AU_PCOM_L), the import target constant, `au_pcom_norm`, the fiscal launch constants, the mint and
the launch. **Not in this row:** any conversion of the A$ income objects (CN1, PARKED R207/R209); any change to a ported coefficient.

## §2 The statistics

- **C1 (construction, STOP):** the pilot gate ALL PASS; the clone's `consumption_joint.mod` declares the same endogenous, exogenous and
  parameter sets as the record's (a declaration change = STOP); every changed line is listed and classified (parameter value / equation
  literal) — REPORTED.
- **C2 (construction = the PURPOSE, STOP):** on the clone's dbase, max |AU_PCOM_L − log GRCPAIUSD| over the history ≤ 1e-12 and
  AU_PCOM_BAR = AU_PCOM_L on history (control: the record's AU_PCOM_L = log GRCPAIAD exactly, and 0.496 away from log GRCPAIUSD).
- **S1 (REPORTED):** the five history constants before/after (`au_mining_tar_const`, `au_imp_tar_const`, `au_pcom_norm`, `au_gosm_y0`,
  `au_vnm_y0`); every block estimate whose R89 status flips (adopted ↔ ported) is listed — a flip is mechanical under R89, reported, not a
  STOP.
- **S2 (REPORTED):** C-Q1 (the launch path moves: the history's last quarters and the norm change), then recalibration and Check RC PASS.
- **S3 (the battery, KILL rules as written):** the mini; then the landing battery SPBC1 in the clone: D0 no new failure, D1, D3 no new
  loss, D5 every wall (W2, W3e with its controls); D2/D2′ and the comparator cells REPORTED.
- **Not predicted:** any magnitude or sign of C-Q1 or of any cell. Shock responses can move only through re-estimated constants, the
  re-minted expectations and the launch, so every move is REPORTED with its cause where the T0 read can attribute it.

## §3 Chain

`tools/sp_b_clone.sh`: clone (register, .gitignore, whole archive, the research folders the pilot reads) → apply_SP_B → pilot → C1
(declarations, changed lines) → T0 (`tools/sp_b_t0.m`: C2, S1, C-Q1, R0 cells) → recalibration + Check RC → one commit → mini → landing
battery SPBC1. Live chain only on clone NO KILL with C1/C2 holding; a re-judgement of any kill is the principal's.
