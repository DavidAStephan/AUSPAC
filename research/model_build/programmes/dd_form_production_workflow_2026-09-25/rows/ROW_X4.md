<!-- twin mod_sha1: 12468d041339 (record) | written 2026-09-25 | register §1.-589 -->
# ROW X4 (= 5.5) — the term-premium shock: port closed by measurement; the class rows added; a twin-own CPI sign found

## 1. The port — CLOSED BY MEASUREMENT (it landed a fortnight before the workflow called it inert)
Workflow §2.1 A6 and §2.3 say "the term-premium shock is inert (`res_AU_TP` moves one variable, itself); the `+tp` term in
`AU_I10Y_GAP` was never ported". That was true at §1.-345 (2026-09-07). **Row 7.6 ported the term on L50A (§1.-406, 2026-09-12):**
`consumption_joint.mod:2352` `AU_I10Y_GAP = AU_PV_I + AU_TP_GAP + res_AU_I10Y`, and `AU_TP_GAP` has its own law (`:2397`). Ledger
row 5.5 stayed BLOCKED on a row that had already landed. `[stated]`

## 2. The eps_tp arm on the record (L136A class table, R0 / MCE / HY), against the class (D §1.8, provenance per source)
| leg | twin | FR-BDF 2019 | FR-BDF 2026 | ECB-BASE | ECB-MC (4 y) | class sign |
|---|---|---|---|---|---|---|
| gdp_pct | −0.52 / −0.31 / −0.48 | −0.052 | −0.186 | −0.27 → −0.10 | −0.38…−0.55 | AGREE− (row exists) — twin agrees, 2–10× |
| business_investment_pct | −4.47 / −2.74 / −4.09 | −0.466 | −0.862 | −0.60 (total) | −1.95…−3.85 | AGREE− (row exists) — twin agrees, 1.2–10× |
| consumption_pct | −0.23 / −0.12 / −0.21 | −0.102 | −0.218 | n/a | −0.09…−0.55 | AGREE− — twin agrees |
| imports_pct | −0.96 / −0.60 / −0.87 | −0.103 | −0.178 | n/a | −0.24…−0.98 | AGREE− — twin agrees |
| unemployment_rate_pp | +0.29 / +0.10 / +0.27 | +0.023 | +0.061 | empl. −0.093 | empl. −0.16…−0.34 | AGREE+ — twin agrees, 5–13× |
| dwelling_investment_pct | +0.18 @Q21 (lead −0.05 @Q5) | −0.296 | −2.049 | n/a | n/a | AGREE− n=1 family — **twin's argmax disagrees; its lead lobe agrees** |
| **cpi_inflation_yy_pp** | **+0.043 / +0.022 / +0.030** | −0.020 | −0.044 | n/a | HICP level −0.12…−0.22 | **AGREE− — the twin DISAGREES in every regime** (production R0 −0.143 agrees) |
| exports_pct | +0.09 / +0.09 / +0.15 | +0.044 | +0.088 | −0.80 impact | +0.055…+0.16 | SPLIT |

## 3. What this row does
- Ledger 5.5 and X4: RULED — the port is closed by measurement, citing 7.6 / L50A.
- `class_bands.txt`: six `#SIGN eps_tp` rows tagged `R93-v3` (consumption, imports, unemployment, dwelling, CPI y/y AGREE/−/+;
  exports SPLIT), each with D §1.8's per-source values. **Disclosure-first under R93**: the next landing battery pins them. This
  corrects P0.4's statement that eps_tp needed nothing (§1.-584): three rows existed, but D publishes six more legs.
- **Opens X4b** (a new row, P2): the twin's term-premium CPI sign (+ where every source is −) and the 5–13× magnitude of the
  real legs. `[inferred, to be measured]` Both point at the user-cost → investment elasticity to the 10-y (business investment
  −4.5 % per +100 bp against −0.5..−0.9 in FR-BDF) and at the Okun response (L1). A decomposition probe (the P0.6 idiom) comes
  first.
