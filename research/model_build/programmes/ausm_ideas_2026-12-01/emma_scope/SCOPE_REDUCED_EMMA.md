<!-- model-sha1: eafc3f5adf60e67383123dd049d325e43f4783b5 | repo-head: 1a8416be6 | flags:  | written: 2026-12-11 -->
# Scope: the reduced EMMA step (upstream input costs in the market value-added price)

Asked by the principal on 2026-12-11 ("scope the reduced EMMA step"). The step was proposed on 2026-12-10, in the AUS-M / EMMA
comparison that led to row AMR. The proposal: put mining and energy input prices into the non-mining market price target at their
input-output input shares (EMMA's equation 5b in reduced form), net of the equilibrium real exchange rate and the commodity trend, with
the loading imposed as a theory target and the speed estimated. It is the closed `theta_cost` class, so building it reopens a closed item
(the principal ruled on 2026-11-12 that closed rulings can be reopened, re-tested and recorded). Nothing was built or run on the model; one script read the ABS input-output table.

## Verdict: the reduced step is too small to be worth a row

In a value-added price model, the theory loading of the market VA price on an outside input price is
s(μ−1)/(μ−s), where s is the input's share of gross output and μ the markup on gross costs [stated: algebra below]. The ABS shares are
1.7 to 2.2 % each, so the imposed loading would be about 0.002 for mining and 0.005 for mining, energy and farm inputs together.
A 10 % commodity-price rise would add roughly 0.02 to 0.05 % to the market VA price in the long run [inferred, from the target alone, not
measured in the model]. That is a tenth of what row AMR already put into the consumption deflator through mining's direct content.

EMMA's large effect is on a **gross-output** price. In AUSPAC the gross-output channel of input costs is already carried, in full, by the
final-demand deflators' content targets, which use the Leontief inverse (programme DF, R427, and row AMR, §1.-1246). The reduced step adds
only the markup earned on those inputs, and that is small by construction.

**Recommendation:** do not build the reduced step. If the goal is material upstream-cost pass-through into other industries' prices,
the two options below carry it.

## The numbers

Market-sector input shares of gross output, ABS IO Table 5, industry by industry, direct allocation of imports, the five-sector partition
of `data/build_io_bridge.m` (script `input_shares.py`, output `input_shares.out`):

| input | share of market gross output | loading at μ = 1.05 | μ = 1.10 | μ = 1.20 |
|---|---|---|---|---|
| domestic mining | 0.0218 | 0.0011 | 0.0020 | 0.0037 |
| domestic energy (electricity, gas, petroleum refining; inside the market sector) | 0.0179 | 0.0009 | 0.0017 | 0.0030 |
| domestic agriculture | 0.0171 | 0.0008 | 0.0016 | 0.0029 |
| mining + energy + agriculture | 0.0568 | 0.0029 | 0.0054 | 0.0099 |
| imports (for comparison) | 0.0683 | 0.0035 | 0.0066 | 0.0121 |

The market sector's own inputs are 0.4445 of its gross output and its VA share is 0.4319.

**Derivation.** Take a gross-output price that is a markup μ on unit labour cost and input cost, P_GO = μ(ULC·c + P_I·s), with fixed
input coefficients. VA is P_VA·(1−s) = P_GO − P_I·s. Log-linearised, dlog P_VA = [(1−μs)·dlog W + s(μ−1)·dlog P_I]/(1−s). The weights sum
to one (homogeneous). Relative to the VA price itself, the loading on the relative input price is s(μ−1)/(μ−s). With μ = 1 (no markup on
inputs) the loading is zero: under pure VA accounting input costs fall on the gross-output price only.

**Against what the model already has.** The market price law (`consumption_joint.mod:2968`) already carries an imported-input leg,
`au_pq_rer·AU_RER_PQ_EQ(-1)`, net of the equilibrium rate. Its long-run loading is au_pq_rer / au_ecm_pac_pq = 0.0013 / 0.05 = 0.026
(`auspac/blocks/prices.m:64`, row AU2.B1). That is two to seven times the theory loading for imports in the table above. So the model
already gives imported input costs more weight in the market VA price than this algebra would, and the domestic-input terms would add
about a fifth of that again.

**Energy is not a separate price in the model.** Electricity, gas and refining are inside the market sector, and the oil price follows
the commodity index one for one (`AU_P_OIL_USD_L`, `consumption_joint.mod:2707`). So "mining and energy input prices" reduce to one driver,
the A$ commodity price, which the mining VA price `AU_P_QM_L` already tracks (`:3136`).

## The closed ruling

`theta_cost` was closed in July 2026 on an estimate of +0.0038 (t 0.24) from 1993Q2, not cointegrated
(`data/pac_blocks/results_theta_cost_ecm.txt`). Imposing a loading of about 0.005 would not go against a significant estimate, so the
coefficient policy would allow it. The July coefficient is a short-run term in the growth equation, not a long-run loading, so the two
numbers are not directly comparable. If the step were built, its test would be the estimate against the imposed value, not only against
zero.

## Options that would carry material pass-through

| | A. Gross-output price for the market sector | B. Short-run margin term (S2 of the 12-01 scope) | C. The reduced step (this scope) |
|---|---|---|---|
| What it adds | a market gross-output price = VA price and input prices at their IO shares; downstream deflators read it; the commodity squeeze on mining VA | the change in input prices relative to the VA price in the market price growth law; level-neutral | an imposed long-run loading of about 0.005 on the relative commodity price |
| Effect of +10 % commodity price on market prices | gross-output price up by about 0.4 % (mining + energy share × 10 %) [inferred] | timing only; size estimated | about 0.05 % long run [inferred] |
| New structure | gross output and intermediate volumes, a 5×5 coefficient matrix from Table 5, a mining VA residual; touches every block that reads value added | one regressor in `auspac/blocks/prices.m` | one target term |
| Data | no quarterly industry gross-output series: calibrated, as EMMA is | estimable on existing series | imposed; speed already estimated |
| Overlap to resolve | the deflators' content targets already carry input content through the Leontief inverse: one of the two must go, or costs are counted twice | none (target untouched, consistent with R494) | none |
| Rulings | reopens `theta_cost`; changes the five-industry account | none | reopens `theta_cost` |
| Size | a programme (several rows, a full battery) | one row: Tier D, then a light battery | one row |

## If the principal still wants C

1. Add `au_pq_cost*(AU_PCOM_L − AU_PCOM_BAR + (AU_S_GAP)/100 − AU_PQ_NM_CYC/100)` (units to be checked on each term's own equation) to
   `AU_PQ_O`, net of the commodity trend and the equilibrium rate so a permanent terms-of-trade shift leaves no constant in the price law
   (row RE). au_pq_cost imposed at 0.0054 (μ = 1.10, mining + energy + farm shares), disclosed as calibrated.
2. Tier D with a DEV_PATCH, R0 and MCE. Expected: no class-table cell moves by more than a few thousandths [inferred].
3. Re-estimate in the block and test the free estimate against 0.0054.
4. One light battery.

Cost about half a day including the battery. Expected effect below the band widths, so it would not change any published response.

## Evidence

- `input_shares.py`, `input_shares.out`: the shares (ABS `data/io_tables_australia.xlsx`, Table 5; the partition asserted against
  `build_io_bridge.m`'s code lists).
- Earlier scope of the same channel: `../SCOPE_INTERMEDIATE_INPUT_COST.md` (2026-12-01, "leave it closed").
