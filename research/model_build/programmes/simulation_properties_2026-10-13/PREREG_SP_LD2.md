<!-- model-sha1: 0b94a2132b132c7b086a3a21e0db281b89e0f399 | repo-head: 5d23fd01 | written: 2026-10-25 -->
# PREREG SP.LD2 — Tier 0: what carries the launch dive SP.H2aR5 introduced (RULING R342, register §1.-1019)

Written before any run. DIAGNOSTIC, clone only, no landing. SP.IMPC (§1.-1018) showed the import target constant is NOT the carrier (its first
attribution was a parameter-only artefact). SP.H2aR5 put the two import-price histories on data (prices.m:694–711: non-fuel = the 5206 imports IPD net of
fuel, fuel = the 6457 SITC-3 index). **Method (`tools/sp_ld2_clone.sh`):** on the clone at the live record, a diagnostic switch in prices.m
(AUSPAC_LD2_REVERT = ne | e | both; unset = the record) keeps the LAW history for that family instead of the data, before the level re-accumulation;
each variant runs the FULL pilot and recalibration (constants, histories and rebase add-factors rebuilt consistently), then reads YUP/NADD/MUP and the R0
baseline launch path (launch_comp.m) Q1..Q5. **Bars:** C0 — the control (unset) reproduces the record's launch path to 0.01 % and YUP to 1e-6;
C-both — "both" moves toward SP.H2aR4's mild launch (YUP −0.059; imports −0.2 / −0.8 %, consumption +0.0 / −0.7 %), not exactly (rows since, SP.FE1,
SP.DY1a), read as the check that the switch reaches the carrier at all. No outcome predicted for ne vs e.

## Result (evidence/sp_ld2/ld2.log, sp_ld2_mech.txt) — C0 PASS (the control = the record: YUP −0.148441534517, the launch path identical); C-both PASS
| variant (the family's history back on its LAW) | YUP | MUP | imports Q1 / Q2 % | consumption Q1 / Q2 % | GDP Q2 % |
|---|---|---|---|---|---|
| control (the record) | −0.1484 | 0.0516 | −3.12 / −5.53 | −1.04 / −2.87 | −1.20 |
| both | **−0.0587** (= SPH2AR4's) | 0.0075 | −0.23 / −0.80 | +0.04 / −0.67 | −0.21 |
| **non-fuel** | **−0.0575** | 0.0068 | −0.37 / −0.96 | +0.05 / −0.63 | −0.13 |
| fuel | −0.1488 | 0.0519 | −3.19 / −5.62 | −1.05 / −2.88 | −1.19 |
**The carrier is the NON-FUEL import-price history** (the 5206 imports IPD net of fuel); fuel carries none. **Mechanism** (`sp_ld2_mech.m`, the record's
R0 baseline): on the data history the non-fuel import price level sits ≈ 56 % BELOW its star (AU_RPM_NE_GAP −0.55..−0.57 through 2024Q3–2026Q2) — the
relative non-fuel import price trends down on the data and the ported star does not carry that trend; on history the law's residual absorbs the gap,
at the launch it is zero and the law's error correction (au_pmne_ecm 0.0255, ρ 0.223) lifts non-fuel import inflation from −1.2 to **+5.6 % a quarter**,
closing the gap to −0.32 in six quarters; imports collapse on the relative-price surge and consumption follows through prices and income. A PRICE-law
launch disequilibrium — the class the baseline already re-bases for wages and the VA price (RW1b/RW1c launch-state shifts) — not a demand constant.
