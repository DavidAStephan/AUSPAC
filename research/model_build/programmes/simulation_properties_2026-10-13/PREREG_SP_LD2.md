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
