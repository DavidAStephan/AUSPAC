<!-- model-sha1: c3891d07eabd690d660edfac3b3af5c51859b924 (L168A, UC1 landed) | written: 2026-09-30 -->
# ROW MW2.2 — consumption attribution (F5, F6), on the L168A record (register §1.-707)

Evidence:
- `evidence/mw2/mw22_consumption_accounting.txt` (tool `tools/mw22_consumption_accounting.m`)
- `evidence/mw2/mw22_rate_persistence.txt` (tool `tools/mw22_rate_persistence.m`)

Every number below is READ from those files. The accounting is EXACT: the residual row is 0.0000 at every horizon in both arms, so every
term of the consumption growth equation was read.

## 1. F6 — per +100 bp (eps_i, rule on, R0): consumption −0.637 % @Q12 against the class band −0.30..−0.12

**The target** (the error-correction target, `AU_HH_TARGET`):
- Its deviation is −0.29 % on impact, −0.34 % at Q12.
- It is carried by its **direct real-rate term** `au_c_tw_i_live·AU_I_GAP`: −0.286 % on impact, −0.115 % at Q12. Property-income share
  and wealth are smaller.

**Cumulative contributions to the consumption LEVEL at Q12** (%):

| term | contribution |
|---|---|
| error correction on the target's rate term | −0.459 |
| its PAC expectation twin `au_c_tw_i·pe_i_gap` | −0.286 |
| income expectation `pe_yh` | −0.226 |
| property-income share (ECM) | −0.156 |
| income expectation `PV_YH` (ECM) | −0.115 |
| `b3_c·Y_GAP` | −0.108 |
| debt service | −0.080 |
| wage-bill growth | −0.048 |
| own-level feedback | +0.919 |

The rate therefore reaches consumption twice, directly in the target and through the PAC expectation of the target's future rate
component. Together that is about −0.75 by Q12 before the feedback.

**Provenance of the rate term** (read, `[stated]`):
- `au_c_tw_i = a_c_i/100` is PORTED from the frozen reference (`consumption.m:581-590`; `au_pac.mod:3985`, a_c_i = −1.1456 display
  space).
- History: −0.043 "identified" (2026-06-06) → −0.48 at "the FR-BDF anchor (α1 = −1.15/q-decimal ⇒ LR −0.29 %/100bp)" (commit 216695e3,
  2026-06-11, a user-requested experiment) → ×2.3866 on 2026-08-01 when the target's AR smoothing (ρ_c_aux, estimated 0.581) was
  replaced by a pure cointegration (ECB-MC's OCOR form), preserving the LONG-RUN loading.
- ⚠ **A hypothesis refuted by that trail:** the 2.3866 rescale is NOT a double count. The static target's rate effect is
  −0.0115 × 0.25 = −0.286 % per 100 bp, exactly FR-BDF's anchor. What the rescale did change is TIMING: the target now moves its full
  long-run amount in quarter 1 instead of building up with persistence 0.581.

**The rate path's share** (diagnostic, not a candidate):

| rule persistence | policy rate @Q8 (pp ann.) | cumulative real rate Q1–20 | C trough | C per unit real rate |
|---|---|---|---|---|
| twin's 0.952 | +0.606 | 2.65 | −0.637 @Q12 | −0.24 |
| FR-BDF 2026's 0.89 (WP1044 p.97) | +0.356 | 1.64 | −0.484 @Q11 | −0.30 |

So about a quarter of the excess is the twin's more persistent rate path. The rest is transmission. Even at the class's persistence
the trough is 1.6× the band's edge.

## 2. F5 — cost-push +1 % VA price, rule off, NOMINAL rate held: consumption +0.070 % @Q6 while the real wage falls 1 %

- **The target's inflation term**, `au_c_tw_pi_live·AU_PI_GAP` (the other half of the real rate): +0.351 % on impact. With the nominal
  rate held, higher inflation lowers the real rate. Cumulative +0.123 by Q4.
- **Income composition:** the target's income terms are SHARES (each income gap minus aggregate household income):
  - labour −0.142 and property +0.178 on the target at Q2;
  - cumulative ECM contributions labour −0.057 and property +0.069 at Q4, which net out.
- **Income LEVEL:** `PV_YH` ≈ 0 and `OCOR` −0.04 (potential income). A real-wage cut reaches consumption only through the short-run
  wage-bill growth term (−0.061 by Q3) and the labour share.
- So consumption rises because the real-rate channel works as designed with the nominal rate held, and the target has no channel for
  a real disposable-income LEVEL loss. FR-BDF's consumption falls −0.25 % through exactly that channel.

## 3. Candidate menu for CS1 (for the principal at MW3.2; nothing built)

Constraints: `alpha_c_r`/`b2_c` untouched (CLOSED); never impose against a significant estimate; comparator bands are warnings.

| # | candidate | addresses | status / what it would take |
|---|---|---|---|
| (a) | **Disclose, nothing built** (DISCLOSURES line 11 stands, with the rate-path share added) | F6, F5 | always available |
| (b) | **Estimate the target's real-rate semi-elasticity on AU data** (conditional NLS in `consumption.m` with the ported speeds held, the rate pair a_c_i = −a_c_pi free). Adopt iff significant; else keep FR-BDF's anchor. | F6 | a Tier-0 estimation first (cheap). The June "identified −0.043" says an AU estimate once existed on an older object; re-estimate on the current one. |
| (c) | **A real disposable-income LEVEL channel in the target** (e.g. the real household income gap deflated by consumption prices, loading from an AU estimate) | F5 (and part of F6 via income) | a design row; touches the minted consumption literals (C-PV) and every arm; biggest scope |
| (d) | **Restore target smoothing** (ρ_c_aux) | F6 timing | ⛔ reopens the 2026-08-01 pure-cointegration structure, a theory target imposed then; listed only so the choice is visible. Not recommended. |

Recommendation for MW3.2: **(b) as a Tier-0 estimate first** (it is measurement, and its outcome decides whether a CS1 build exists),
with (a) as the ruled fallback. (c) goes to the feature ledger as a design row unless the principal wants it now.
