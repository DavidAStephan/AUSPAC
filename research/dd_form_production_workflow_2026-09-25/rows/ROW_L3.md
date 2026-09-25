<!-- twin mod_sha1: 5c9fa636ec65 (record, battery L140A) | written 2026-09-25 | register §1.-596 (pre-registration before the Tier 0 of the change) -->
# ROW L3 — the no-shock u-gap hump: the real-wage launch seam (RW1d)

## Object, measured (`tools/l3_launch_decomp.m` → `evidence/l3_launch_decomp.txt`, R0, closure exact)
No-shock u-gap +1.10 pp @Q4 (L135A: +0.87 @Q3; L1's GDP-growth leg amplified it). The market-employment host at launch:
the target's cyclical leg `AU_N_HAT` jumps +0.09 (H0) → −1.01 (Q1); the Y-gap leg explains ~−0.25, the rest is
`au_n_rw·AU_RW_L(−1)` reading the **UNREBASED** launch-quarter real wage: `AU_RW_L = … − AU_RW_REB` (`consumption_joint.mod:2700`),
and RW1c sets `AU_RW_REB` = the launch value **on the projection only** (0 on history, including H0) — so at Q1 every reader of
`AU_RW_L(−1)` sees the raw launch distance. The ECM (0.50) then pulls market employment −1.27 pp @Q2, −0.77 @Q3 → the hump.
This is BL1's measured seam class (§1.-570: "the host read the unshifted launch-state target at (−1)"), fixed there for the demand
targets by BL1b's `init` shift; RW1c's own comment names its intent — "the wage ECM, the employment target's CES leg and MCE's
referenced leg all read the gap against the LAUNCH real wage" — which the (−1) read defeats at Q1.

## The change (baseline construction only; no .mod, no parameter)
`twin_baseline.m`: after the existing launch-state shifts, shift `init{'AU_RW_L'}` by −Drw (the RW1c rebase) and rebuild the
auxiliary lags (`dynamic_set_auxiliary_series`, BL1b's own fix), ON by default, `TWIN_REBASE_RWSHIFT=0` disables. The shift is
identical in every shocked and unshocked solve, so shock responses move only through nonlinearity.

## Reachable shocks
None through a new read. Every arm's baseline level changes at launch; a differenced response should move < 1e-3 (a prediction
about the object's construction, not the economy — the battery checks it).

## Bars (control = record, evidence/l3_noshock_after_L1.txt and l3_launch_decomp.txt)
| # | bar | control |
|---|---|---|
| B1 | no-shock u-gap peak (Q1–Q40) < 0.5 pp | +1.10 @Q4 |
| B2 | no-shock inflation Q4–Q8 inside 2.0–3.0 % | measured at Tier 0 |
| B3 | calibration closes (Check RC fresh) | fresh |
| B4 | standard kill clauses (new D0 beyond R96, lost D3, D5, D2′) | — |

---
## RESULT — Tier 0: seam removed, hump halved but B1 not met; LANDED ON L141A with the remaining hump disclosed (register §1.-596)
**Tier 0** (`evidence/l3_launch_decomp_rwshift0.txt` / `_rwshift1.txt` / `_rwshift1_cal.txt`, R0): with the shift `AU_N_HAT` no longer
jumps (Q1 −0.18 vs −1.01); no-shock u-gap peak **+1.10 @Q4 → +0.66 @Q6** (B1 < 0.5 **not met**), tail Q12 +0.44 (was +0.27);
inflation Q4–Q8 2.55 / 2.41 / 2.31 / 2.26 / 2.25 % (B2 PASS); calibration re-closed (Check RC fresh; NADD unchanged to 1e-6, B3 PASS).
**The remaining hump, with its mechanism (the bar's disclosure branch):** after launch the real wage RISES on the projection —
`AU_RW_L` 0 → +1.10 % by Q6 (wage growth outrunning prices and trend productivity) — and the CES leg lowers the employment target
with it (`N_HAT` −0.18 → −0.60 by Q10). That is the wage block's launch dynamics (EMP1's "wage-block property"), not a seam.
**Mini** 288/0/0. **L141A** (NO KILL): D0 29 standing, none new; D1, D2′, D4 anticipation, D5 PASS; D2 17/21/16 unchanged; D3 20
standing, none lost; class table 7 cells moved > 0.005 (≤ 0.014), no verdict or sign change. **Hand acts:** re-pins, README §6.2
−1.8428 / −0.4522 and parity-1 101.68 %, regime table, parity record re-frozen, sector probe (wedge −0.105 pp). Every guard PASS.
