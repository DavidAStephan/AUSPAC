<!-- model-sha1: 8e5eca8ce1626a1f44a3c8b5c117a473b3d5499f | repo-head: e675dac | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-08 -->

# F3 — Australian replacement for the fiscal-satellite steady-state vector

Task: replace the France-verbatim SS vector of the four-sector financing satellite
(`dynare/au_pac.mod:1841-1847`, equations `:3213-3260`) with ABS-derived Australian values,
in model units (ratios to **quarterly** GDP). Source finding: F3 of
`research/comparators/cross_model_comparison_2026-08-08/fiscal_public.md:38`.

**Correction to F3's premise:** fiscal_public.md:66 says "no ABS 5512 data in the repo".
That is stale — `data/abs_rba/abs_5512_gfs_quarterly.xlsx` (5512.0, Mar-2026 quarterly release,
downloaded 2026-06-15) is in the repo, together with the 5232 financial-accounts sector
workbooks and the 5206 transfer/income tables. Every number below is computed from in-repo
files; nothing needed the ABS API or the web. [stated]

## 1. Current values (verified via `model_facts`, compiled) and what each object is

| param | compiled value | assigned | model role (equation) |
|---|---|---|---|
| `w_F_ss` | −2.8 | `au_pac.mod:1841` | firms' net financial position / qGDP; service leg of `b_F` (`:3236`), `w_F` law (`:3248`), `yf_F` (`:3214`) |
| `w_G_ss` | −1.6 | `:1842` | gov net financial position / qGDP; `b_G` service leg (`:3239`), `w_G` law (`:3251`), tau_G debt rule (`:3233`), **live** `cp_gap` forcing `−phi_db·(w_G−w_G_ss)` (`:3408`) |
| `w_N_ss` | 0.08 | `:1843` | NPISH net position ("NPISH at SS", `:3564` comment) [stated] |
| `tau_F_ss` | 0.026 | `:1844` | non-interest transfer firms→households / qGDP (`yf_F :3214`, `yf_H :3221`, `b_F :3236`) |
| `tau_G_ss` | 0.16 | `:1845` | gov transfers→households / qGDP (`yf_H :3221`, tau_G rule `:3233`, `b_G :3239`) |
| `tau_N_ss` | 0.00026 | `:1846` | NPISH→household transfer (`yf_N :3224`, `yf_H :3221`) |
| `rho_stab_1` | 0.1 | `:1847` | reversion speed of tau_F/tau_N/tau_G rules (`:3227-3233`) — a speed, not data |

All six numerically equal FR-BDF wp736 eq. 123-125 (fiscal_public.md F3) [stated, numeric match].
Household closure: `w_H_ss ≡ −(w_F_ss+w_G_ss+w_N_ss)` (`:3565`, `:3254`) — the satellite's stocks
close domestically, i.e. it imposes **NIIP = 0 in steady state**. This matters below.

## 2. Sources (all in `data/abs_rba/`) and derivation

Nominal quarterly GDP ($m, SA): `nomGDP = au_gdp_cvm × IPD_GDP/100`
— `au_gdp_cvm` from `data/manual_data_quarterly.csv` (CVM SA $m), GDP implicit price
deflator series **A2303730T** (SA) from `abs_5206_ipd.xlsx` Data1. Exact by the IPD
definition (nominal SA = CVM SA × IPD/100). Latest (2026Q1): $736,310m. [stated]

Stocks — ABS 5232.0 financial accounts, series description
"Amounts outstanding at end of period ; Change in/Net financial position ; Total":

| object | series ID | file |
|---|---|---|
| general government (all levels, consolidated) | **A3416768J** | `abs_5232_gengov_fin_assets_liabilities.xlsx` (T28) Data1 |
| households (incl. NPISH per ABS sectoring) | **A3427367X** | `abs_5232_household_fin_assets_liabilities.xlsx` (T34) Data1 |
| national (= NIIP) | **A83834824V** | `abs_5232_national_fin_assets_liabilities.xlsx` (T4) Data1 |
| corporations (NFC+FC combined) | residual: **NIIP − households − gen-gov** | derived |

The residual is exact by financial-accounts adding-up (verified 2025Q4:
−0.872 = 7.351 − 0.868 − 7.355 ✓). [stated]

Flows:

| object | series ID | file |
|---|---|---|
| social assistance benefits (total general government, personal benefit payments, $m, Original) | **A2301976F** | `abs_5206_social_assistance.xlsx` (5206 T23) Data1 |
| dividends receivable by households ($m, SA) | **A85125543L** | `abs_5206_household_income.xlsx` (5206 T20) Data1 — ⚠ T20 carries a Trend twin **A85125535L**; take the SA block (Series-Type row check per the Trend-vs-SA lesson) |
| subsidies to firms (GFS "Subsidy expenses", cross-check only) | 5512 Table 1 row 28 | `abs_5512_gfs_quarterly.xlsx` (3 quarters only) |

## 3. Measured ratios to QUARTERLY GDP (computed 2026-08-08, spans 1993Q1–2025Q4)

| ratio to qGDP | 1993-99 | 2000-09 | 2010-19 | 2020-25 | 2023-25 | latest (2025Q4) |
|---|---|---|---|---|---|---|
| w_G (5232 gen-gov net fin. position) | −0.46 | **+0.27** | −0.48 | −0.91 | −0.74 | −0.87 |
| w_H (households) | 4.01 | 4.28 | 5.01 | 6.62 | 6.69 | 7.35 |
| NIIP (national) | −2.04 | −2.09 | −2.20 | −1.38 | −1.04 | −0.87 |
| w_corp = NIIP−H−G (NFC+FC) | −5.59 | −6.64 | −6.74 | −7.09 | −6.98 | −7.35 |
| tau_G (social assistance / GDP) | 0.0799 | 0.0787 | 0.0725 | 0.0653 | 0.0585 | 0.0598 |
| tau_F proxy (household dividends / GDP) | 0.0119 | 0.0204 | 0.0206 | 0.0188 | 0.0190 | 0.0186 |

GFS cross-check (5512 Mar-2026 workbook, Cwlth + Total-State **net financial worth**,
Tables 13/14 row 39): −1.24 / −1.19 / −1.18 × qGDP over 2025Q3–2026Q1. More negative than
5232 mainly because GFS books unfunded defined-benefit super provisions as a liability
(−$321b Cwlth + −$101b State ≈ −0.57 qGDP) [stated for the values; attribution inferred],
and Cwlth+State excludes local government and nets no cross-holdings. FR-BDF's W_j lives in
the national **financial accounts**, so the 5232 basis is the concept-matched one — recommended.
Subsidy share (GFS, reference for F4): 0.0109–0.0116 of qGDP. [stated]

## 4. Proposed Australian vector (model units: ratios to quarterly GDP)

Annual↔quarterly conversion shown explicitly for every stock: a stock that is x% of
**annual** GDP is (x/100)×4 of **quarterly** GDP, because qGDP ≈ annual/4.

| param | France (current) | **proposed AU** | annual-GDP equivalent | basis |
|---|---|---|---|---|
| `w_G_ss` | −1.6 (= −40% annual × 4 = −1.6 qtrly) | **−0.9** | −22.5% annual (−0.225 × 4 = −0.9) | 5232 A3416768J / nomGDP, 2020-25 avg −0.91, latest −0.87. Alternates: −0.74 (2023-25), −1.2 on the GFS-NFW basis |
| `w_F_ss` | −2.8 (= −70% annual × 4) | **−7.0** | −175% annual (−1.75 × 4 = −7.0) | corp residual (NFC+FC), 2010-25 range −6.6…−7.4. If "firms" should be NFC-only (likely the FR concept), see §6 — series not in repo |
| `w_N_ss` | 0.08 (= +2% annual × 4) | **0** | 0 | ABS folds NPISH into the household sector — no separate AU quarterly series exists; 0 matches ABS sectoring and makes the N sector exactly inert (`b_N`→0, `w_N`→0) |
| `tau_G_ss` | 0.16 | **0.065** | flow: 6.5% of GDP per quarter (no /4 — tau are flow ratios, same units annual or quarterly) | A2301976F / nomGDP, 2020-25 avg 0.0653; range 0.059 (latest) – 0.075 (full sample). France's 0.16 reflects public pensions; AU pensions run through super |
| `tau_F_ss` | 0.026 | **0.020** | flow: 2.0% of GDP | household dividends receivable A85125543L / nomGDP — stable 0.019-0.021 since 2000. Interest flows are separately carried by the i_j·w_j legs, so the dividend flow is the right non-interest residual [inferred, concept mapping] |
| `tau_N_ss` | 0.00026 | **0** | 0 | with w_N_ss = 0 the sector is dropped cleanly; keeping 0.00026 would be a France remnant with no AU counterpart |
| `rho_stab_1` | 0.1 | **keep 0.1, disclose as calibrated** | — | a reversion speed, not a data object. No AU evidence against it; FR-BDF demonstrates the debt rule is stabilising at this speed (fiscal_public.md F1). Re-visit only if F1 (identity adoption) makes the battery fail |

Derived household position: `w_H_ss = −(w_F_ss + w_G_ss + w_N_ss) = −(−7.0 −0.9 +0) = +7.9`
qtrly = **+198% of annual GDP** (7.9/4 = 1.975), vs measured 6.6–7.35. See §5.

## 5. Disclosures required on adoption

1. **The NIIP≠0 tension.** The satellite closes stocks domestically (`:3565`), forcing
   SS NIIP = 0; Australia's measured NIIP is −0.87…−2.2 × qGDP over the sample. With the
   data-faithful w_F and w_G above, the implied w_H_ss (+7.9) overstates the measured
   household position (≈6.7–7.35) by ≈ −NIIP. Two coherent options:
   (a) **recommended** — keep the vector above and disclose that households absorb the
   external position (only w_G enters anything live); (b) absorb NIIP into firms instead:
   `w_F_ss = −(w_H_meas + w_G_ss) ≈ −(6.69 − 0.9) ≈ −5.8`, making w_H match data. Do not
   split the difference silently.
2. **Level-inertness today.** The one live seam, `cp_gap = −phi_db(w_G−w_G_ss) − phi_df·b_G`
   (`:3408`), reads the *gap*, and `w_G` reverts to `w_G_ss` by construction (`:3251`), so
   changing the SS levels moves **no** baseline IRF while the block stays report-only
   [inferred from equation structure; not run]. The vector becomes load-bearing exactly when
   F1/F2 of fiscal_public.md are adopted — fix it before, or with, that adoption.
3. **Basis choice for w_G** (5232 financial accounts vs GFS NFW, −0.9 vs −1.2): driven by
   unfunded-super provisions; the 5232 basis is FR-BDF concept-matched. If the sovereign-premium
   work (register: Stage 3.2 / SFC_DATA_2026-06-15.md channel D) later estimates phi_db on GFS
   net debt, re-align then.
4. **tau_G concept.** A2301976F is cash social-assistance benefits (the flow reaching
   `yf_H`-type income). It excludes in-kind social transfers (health, NDIS services), which is
   the right exclusion for a household cash-income satellite but is why 0.065 ≪ France's 0.16.
5. **Coefficient policy**: all six are calibrated-from-data ratios (unidentified within the
   model) — calibrate-and-disclose, consistent with the register's coefficient policy.
6. **rho_stab_1 = 0.1, kappa_debt_fiscal = 0.05, alpha_tauG_y = 0.05, alpha_bG_y = 0.30**
   (`:1847-1850`) are speeds/sensitivities, not SS data — out of scope here; keep and disclose.
   alpha_bG_y’s consistency with the household-side stabilisers is F5's business.

## 6. Mechanical pull for the one missing series (NFC-only w_F)

If "firms" should exclude financial corporations (the FR-BDF F-sector is non-financial firms
[inferred — wp736 sector naming; not re-verified here]), the needed series is the 5232.0
non-financial-corporations analogue of A3416768J:

- Release: ABS 5232.0 "Australian National Accounts: Finance and Wealth" (same vintage family
  as the three in-repo workbooks), private + public non-financial corporations financial
  assets & liabilities tables.
- Series description to match in Data1 row 1: `Amounts outstanding at end of period ; Change
  in/Net financial position ; Total (Counterparty sectors)` — same header convention as the
  three in-repo workbooks; select by description, then record the `A…` ID from row 10.
- Derivation: `w_F_ss = mean( NFP_nfc,t / nomGDP_t )` over the chosen window, with
  `nomGDP` as in §2. Financial-corporations net position then belongs to no modelled sector —
  fold it into the household residual via the closure, and disclose (it is small relative to
  the NFC position [inferred]).
- Download mechanism: `curl` from the release page exactly as `data/abs_rba/SFC_DATA_2026-06-15.md`
  documents for the existing workbooks.

## 7. Numbers audit trail

Extraction: openpyxl over the in-repo workbooks, shares = series/nomGDP per quarter, then
window means; run 2026-08-08 in-session (script inline, not committed — re-run is ~20 lines
against the series IDs above). Sanity checks passed: sector adding-up exact at 2025Q4;
GFS-vs-5232 gap explained by super provisions to within ~0.15 qGDP [inferred]; dividend share
stable across three decades; IPD×CVM latest qGDP $736.3b ≈ published nominal GDP [stated].
