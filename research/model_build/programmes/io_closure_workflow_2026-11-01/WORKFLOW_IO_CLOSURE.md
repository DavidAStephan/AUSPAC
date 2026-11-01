<!-- model-sha1: 0b951ee2b478e019127d9e30833159b64aea3b34 | written: 2026-11-01 -->
# Programme IOC: closing expenditure and value added in simulation (R397, register §1.-1101)

The requirement: in simulation a shock's market response equals its input-output content of demand plus named economic terms with no remainder, and the nominal discrepancy share does not move. History keeps its data discrepancies. P-8 and the discrepancy ≡ 0 invariant stand.

| Row | What | State |
|---|---|---|
| IOC0 | Tier 0: the bridge on the model's own rows | done, `research/blocks/industry/io_closure_scope_2026-11-01/` |
| IOC1 | the exact market account and Check IOA; no model change | done |
| IOC2 | nominal closure: the discrepancy share exogenous on the projection, nominal market value added the residual | Tier 0 first, then a clone, screen and landing |

IOC2's two stated risks: margins feed household income through AU_GOS_DIST, so IRFs move; and the no-shock drift in AU_SD_N must be held on its path so the launch does not move.

**Status 2026-11-01:** IOC0 and IOC1 done (§1.-1101); IOC2 LANDED on IOCL1 (§1.-1102, record 734af4b5aa6b). A T3 close is owed.
