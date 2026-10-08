<!-- written 2026-10-07 23:10, row DB3.2: the scratch ULC-markup comparison (clone only, R0, Tier 0, no recalibration); every number from evidence/db3/t0_db3_2.txt -->
# DB3.2 — the price-level-path anchor (record) against the class's ULC-markup target (clone), R0, Tier 0

**Built (clone only):** `apply_DB3_2.py` — the live target identity becomes `AU_PQ_O = log(AU_W) − AU_PROD_LAB + au_pq_markup_c + res`
(trend unit labour cost with the sample-mean log markup 7.81, FR-BDF's eq. 38 form on the dd block's own trend-productivity concept), the
companion law unchanged; the pilot in the clone re-mints (clone blob 6af839003bf4). **⚠ The clone's pilot gate FAILS WALL 1 (history
replication, worst 1.77 on AU_S_GAP; the record 0 failures):** the bridge's residuals were not re-derived for the new identity, so the
clone's LEVEL paths are not the model's history-consistent paths. The arm DEVIATIONS (shocked minus no-shock on the same clone) and the
LR4 arm are read; the no-shock drift is reported with that caveat.

**No-shock path, clone − record:** prices and wages +1.6/+0.15 % at Q4, +4.4/+3.7 % at Q20, +35/+35 % at Q200; inflation +0.16 %/q
higher for ever (no nominal anchor: wages and the ULC-markup price chase each other); GDP −0.4 % at Q20..Q40 (caveat above).

**The five arms (price level AU_PQ_NM % at Q12 / Q28 / Q40; CPI y/y pp at Q3 / Q8 / Q21):**

| arm | record (price-level path) | clone (ULC markup) |
|---|---|---|
| eps_i (100 bp) | −0.31 / +0.11 / −0.05; CPI −0.03 / −0.17 / +0.16 | −0.51 / −0.68 / −0.61; CPI −0.03 / −0.18 / −0.07 |
| eps_eff_bar (+1 % efficiency) | +0.09 / −0.02 / +0.02; CPI −0.16 / +0.15 / −0.03 | −0.17 / −0.02 / −0.02; CPI −0.25 / +0.12 / +0.03 |
| eps_g (+1 % GDP) | +0.06 / −0.01 / +0.01; CPI +0.14 / +0.05 / −0.06 | +0.58 / +0.63 / +0.64; CPI +0.14 / +0.17 / +0.03 |
| eps_pQ_nm (1 pp cost push) | −0.10 / +0.07 / −0.01; CPI +0.60 / −0.29 / +0.02 | +0.59 / +0.49 / +0.48; CPI +0.61 / −0.07 / −0.02 |
| eps_pibar_au (target +1 pp) | +0.03 / −0.10 / +0.06; CPI +0.01 / +0.22 / −0.05 | +1.45 / +2.75 / +3.07; CPI +0.05 / +0.63 / +0.41 |

Reading: the record's price level ROUND-TRIPS to its path on every temporary shock (the IR programme's M2 finding, §1.-720) and does
not move on a target change; the ULC form leaves PERMANENT level effects of the class's kind (FR-BDF/ECB: a cost shock or a demand shock
shifts the level for good) and lets the level follow a target change.

**LR4 (monetary superneutrality, `eps_pibar_perm` +1 pp permanent, R0, T = 200, lr_probe in the clone; NOT SCOREABLE as D0 by design):**
record 5 open rows of 25 (battery DB0L3; LR4 passes on inflation and the policy rate exactly); clone: inflation and the cash rate deliver
**+0.66 / +0.58 of +1 pp** (FAIL), every real level non-neutral (FAIL HDEP: output +0.08 %, capital −0.37 %, business investment −0.67 %,
real wage +0.44 %, unemployment +0.08 pp at T), the price level and wages +29 % at T (REPORT rows). The ULC form on this model fails
the wall the price-level anchor was adopted to pass (§1.-491), as the workflow anticipated ("it may fail LR4, and that failure is the
reason the current anchor exists").

**For R-DB7:** (a) the price-level-path anchor is the design — unique in the class (DB3.1), it is what makes LR4 hold and the level
round-trip, and the ULC alternative as built fails LR4 and loses the nominal anchor; (b) it is a debt — a live row would first need a
history-consistent ULC build (WALL 1), then the LR4 wall as a named STOP. Recommended (a), with disclosure 17 rewritten in the workflow's
words. The decision is the principal's (R196).
