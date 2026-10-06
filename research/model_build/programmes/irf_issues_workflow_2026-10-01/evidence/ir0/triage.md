<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-05 (IR0.5), after IR0.4 -->
# IR0.5 — triage of every finding

Severity is AFTER the IR0.4 re-verification (`reverify.md`). Kind: **instrument** (the chart misleads), **model** (the response may be
wrong in itself), **data**, **tool**, **disclosure**. Dependency: what must happen before the row's diagnosis can be trusted. Cluster
order is R162's (A → B → C → D → E; IR4 data/tools before any behavioural fix). "Code-level" = what IR0.4 already established from the
compiled equation list, which narrows (but does not replace) the IR2 measurement.

| id | cluster | kind | severity | dependency | IR2 row | code-level state after IR0.4 |
|---|---|---|---|---|---|---|
| M1 | A | model | HIGH | re-measure after C3 (productivity sizing changes the level, not the sign) | IR2.A1 | H1-a's algebra holds as written (one-quarter productivity netting); cause unmeasured |
| M2 | A | model | HIGH | none (endogenous arm, no pin) | IR2.A2 | PPP law quoted; λ_ppp 0.0937, ρ_taylor 0.9525 |
| M3 | A | model | MEDIUM | none (endogenous arm) | IR2.A3 | R0 law has ρ_s 0.775; forward laws to read in build_joint_mce |
| M16 | A | model / design | LOW–MEDIUM | none | IR2.A4 | **both rule feedback terms are lagged one quarter** `[stated]` |
| M11 | A | model (closed item nearby) | MEDIUM | none; insulated belief VAR is CLOSED | IR2.A5 | anomaly on both FX conventions |
| M7 | B | model / disclosure | MEDIUM | partly C2 (fiscal arm), C1 (`_neer` arms) | IR2.B1 | au_n_pac_L1 0.798 (LB1, R153) |
| F1 | B | model / forecasting mode | HIGH (forecast) | F4 (data) first; R145 is ruled (new evidence only) | IR2.B2 | — |
| M6 | C | model | MEDIUM | C1 for `_neer` G arms; real-held arm shows it too | IR2.C1 | — |
| M10 | C | model (forward) | MEDIUM → LOW–MEDIUM | none | IR2.C2 | ratio vs paper's own MCE ≈ 1.85× (was 3.5–5×) |
| M15 | C | model | LOW | none | IR2.C3 | — |
| M5 | D | model (spec gap?) | HIGH | `alpha_c_r = 0` is CLOSED (load-bearing) | IR2.D1 | **fuel reaches no export price** `[stated]`; README wrong (C6) |
| M4 | D | model / design | MEDIUM | register X4b (open) — read first; C4 (paper object is total investment) | IR2.D2 | **UIP leg has no term-premium/10y term** `[stated]` |
| M8 | D | model / estimation | MEDIUM | DISCLOSURES 12 (half-delivery) is RULED; timing only | IR2.D3 | **world demand only in the lagged ECM gap → zero impact effect by construction** `[stated]` |
| M9, M14 | D | model | LOW–MEDIUM | C1 (`_neer` cost-push arm) | IR2.D4 | — |
| M12 | E | accounting | MEDIUM | C3 (D.9 sizing) for the comparison; the identity test needs no instrument | IR2.E1 | PGDP = YEN/YER; SD_N = YEN − GVAN − TLS_N |
| M13 | E | model / timing | LOW–MEDIUM | none | IR2.E2 | — |
| M17 | (A/C) | instrument first | MEDIUM | **C2** — re-measure before any diagnosis | after IR1.2 → IR2.C1 or B1 | — |
| M18 | (D) | instrument | HIGH for the chart | **C1** — almost certainly the pin | after IR1.1; dropped if GONE | — |
| C1 | instrument | instrument | HIGH | R161: both conventions, one cycle | IR1.1 | — |
| C2 | instrument | instrument | HIGH | — | IR1.2 | stabilisers live under rulefix_fxfix `[stated]` |
| C3 | instrument | instrument | HIGH | paper targets re-derived (D.9 +1.044 pp ann.; FR-BDF TP 0.330@5, ≈0.80/q) | IR1.3 | — |
| C4 | instrument | instrument | MEDIUM | + M4's total-investment object | IR1.4 | definitions quoted `[stated]` |
| C5 | instrument | instrument | LOW–MEDIUM | — | IR1.5 | — |
| C6 | instrument | disclosure | — | IR1.1–IR1.5 | IR1.6 | oil sentence wrong `[stated]` |
| C7 | disclosure | disclosure | LOW | line 1 is current (resolved); the "not covered" list stands | IR10.4 | — |
| F4 | E | data | MEDIUM | — (first LIVE row, IR4.1) | IR2.E3 | — |
| F3 | E | tool / data | MEDIUM | record launch unaffected (+5.256) | IR2.E4 | — |
| F8, F9 | E | data / diagnostic | LOW / MEDIUM | — | IR2.E5 | — |
| F2 | F | tool | HIGH (operational) | shim (IR0.3) | IR2.F1 | — |
| F5 | F | tool | MEDIUM | — | IR2.F2 | — |
| F6 | F | tool | LOW | shim written; its failure-case control is IR2.F1's first run | IR2.F3 | — |
| F7 | F | tool / wall | MEDIUM | a wall change needs a ruling | IR2.F4 | — |
| F10 | — | context | — | not a defect | none | — |

**Order after IR1.** IR2 per R162: A1, A2, A3, A4, A5 → B1, B2 → C1, C2, C3 → D1, D2, D3, D4 → E1..E5 → F1..F4, with M17 and M18 re-scored
first in IR1.7 (`rescore.md`). Several E/F rows (F2, F4, F5) are tool/data diagnoses that do not depend on IR1 and may run while the
comparator re-run (2–3 h, sequential MATLAB) is in progress only if they are MATLAB-free — never two MATLAB jobs at once (8 GB).
