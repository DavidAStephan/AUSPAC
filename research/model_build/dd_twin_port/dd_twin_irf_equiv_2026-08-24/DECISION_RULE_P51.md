# DECISION RULE P51 — STAGE 3: THE EQUIVALENCE HARNESS + CHECK Z

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: fd1ba3158293 | repo-head: c81d1a27 (WORKING TREE DIRTY, deliberate) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

**PRE-REGISTERED BEFORE ANY BUILD OR RUN. ⛔ ITS RUN IS BLOCKED until the principal has ruled on
`PERMANENT_DIFFERENCE_LEDGER.md` column R and `BAND_PROPOSAL.md` §4** (driver §3 stage 2 STOP).
Successor to P50. Numbering continues from P50.

## §0 What is built

1. `dd_twin/parity/equivalence_battery.m` + `run_equivalence_battery.m` — **an extension, not a
   fork**: reuses `shock_defs`/`shock_run_arm`/`shock_base_of`/`twin_baseline` unchanged, and ADDS
   three `shock_defs` entries flagged `equiv_only=true` (so `shock_battery.m` and
   `phase_attribution.m` are byte-unchanged in behaviour — asserted by re-running their tokens):
   - `eps_i`: `res_AU_I_GAP` Q1, base `i_au_q1` (Q1 policy-rate value, %/q — `monetary_irf.m`'s own convention);
   - `eps_g`: `res_AU_G` Q1, base `g_gdp_pk` = 100·Δlog G · launch-quarter share (`govt_shock.m`'s `w_gc`);
   - `eps_tot_perm`: `res_AU_PCOM` Q1 permanent, base `pcombar` = Q-horizon level of `AU_PCOM_L`.
   Each of the ten shocks then yields the SAME 15-column certified-leg table.
2. It writes `equivalence_report.txt` with a per-leg verdict `{INSIDE | NEAR(chain) | ATTRIBUTED(PD-n)
   | ATTRIBUTED(unported:blk) | NULL | DEFECT}` and ONE token line:
   `EQUIVALENCE (DIAGNOSTIC): INSIDE a; NEAR b; ATTRIBUTED-LEDGER c; ATTRIBUTED-UNPORTED d [mining m, ib_nm i, employment e, housing h, pQ p, other o]; NULL n; DEFECT z`
   plus a machine-readable `equivalence_legs.csv`.
3. `dd_twin/aux/check_equivalence.py` (**CHECK Z**): reads the report token + CSV + the ledger's
   column R; **ratchets DEFECT at 0** and each unported-block count **monotonically downward**
   against `equivalence_pin.txt`; refuses to run if the ledger has any entry cited by a leg whose
   R column is not `RATIFIED`. Controls: (i) a planted DEFECT row in a scratch CSV must FAIL;
   (ii) a leg citing a ratified entry must NOT fail; (iii) a leg citing an UNRATIFIED entry must FAIL.

## §1 Attribution precedence — mechanical, in this order, never by assertion

1. `NULL` if the certified column has no twin counterpart (`shock_defs`' null map).
2. `INSIDE` if within the ruled certificate band (sign ∧ phase ∧ magnitude).
3. `ATTRIBUTED(PD-n)` if a ratified ledger entry licenses EVERY missed tier for this (shock, leg).
4. `ATTRIBUTED(unported:blk)` if EVERY missed tier is licensed by a §B row AND the harness DERIVES
   that the leg's twin variable is that block's host, or its reference closure (the
   `phase_attribution.m` closure walk, reused) reaches that block's host at ≥ 50 % of the target's
   forcing — the threshold is printed beside each attribution and is NOT a wall.
5. Derived legs (`unemployment_gap_pp`, `policy_rate_qtr_pp`) inherit the parent's verdict.
6. Otherwise `DEFECT`. **A DEFECT is a product of this driver, not a failure of the session.**

## §2 Predictions

- **P51-A.** `shock_battery_report.txt` and `phase_attribution_report.txt` tokens byte-identical
  after the `shock_defs` extension (the `equiv_only` flag is honoured).
- **P51-B.** Sign: 71 of 84 primary decidable legs pass (read from `leg_inventory.csv`) — the
  harness must reproduce the battery's tier-1 count exactly for the seven shocks it shares.
- **P51-C ⭑ (genuinely unknown).** How many DEFECTs the first run finds. From today's 23
  UNATTRIBUTED legs, my expectation is that most fall to §B rows by closure (trade → `exports`/
  `imports`; unemployment → `employment`; policy-rate → `policy`/PD-6), and that the residue is
  the **sign** misses the ledger refuses to license: `eps_s`/dwelling, `eps_pibar_au`/dwelling and
  policy-rate, `eps_ustar`/imports, `eps_wdr`/RER. I do not know whether these are mapping
  defects (unit bridge / base / object / timing) or unported-block content; that is what stage 4 chases.
- **P51-D.** The three added shocks normalise inside P40's 1 % K3 wall on the second pass.
- **P51-E.** Check Z's three controls all fire as specified.

## §3 Kill clauses — symptom only

- **K1.** Any sealed token moves → S-1 (the harness writes NO sealed report; if one moves, stop).
- **K2.** P51-A fails → the extension is a fork; stop and redesign, no `equiv_only` hack-around.
- **K3.** A normalisation base of an added shock is below `1e-12` → that shock is reported as a
  MEASURED STRUCTURAL FACT (P40 C5's form) and NOT synthesised.
- **K4.** Any Check Z control fails to fire → the guard is not shipped.
- **K5.** Stage fails twice with different approaches → S-4.

## §4 ADDENDUM 2026-08-24 (written BEFORE the run; the principal's ruling arrived between §0 and the build)

- **The ruling** (ledger §0): PD-1/4/5 permanent; everything else a PORT item. Band: B-STRICT certificate, B-CHAIN diagnostic. So the attribution vocabulary is `equivalence_ledger.txt`'s PORT rows, and P51-C's expected DEFECT residue is now LARGER (PD-3/6/7/8 no longer license).
- **§1.4's derivation is implemented as an IDENTITY DECOMPOSITION, not the closure walk.** Reason: `phase_attribution.m`'s walk lives in that script's local functions and factoring it out is a refactor of a stage-1 generator this rule did not pre-register; and the decomposition uses BOTH sides (the certified CSV carries every expenditure component) where the walk could only read the twin. Mechanism, fixed here: (a) a leg owned by an unported block cites that block; (b) `gdp_pct` cites the block of the dominant contributor to `Σ share_k·(twin_k − cert_k)` over {C, IB, IH, G, X, M} at the certified peak quarter (launch-quarter twin shares on both sides — disclosed); (c) `unemployment_*` inherit `gdp_pct`'s attribution unless GDP is INSIDE, then cite `employment`; (d) `policy_rate_*` inherit the worse of their two Taylor inputs (`unemployment_gap_pp`, `cpi_inflation_qtr_pp`) unless both are INSIDE, then cite `policy`/`belief-architecture`; (e) a leg owned by a PORTED block (`consumption_pct`) with ALL its inputs (`gdp_pct`, `unemployment_gap_pp`, `policy_rate_qtr_pp`, `cpi_inflation_qtr_pp`) INSIDE is a **DEFECT** on tiers 1/2 and `consumption-remainder` on tier 3 alone; with any input outside, it cites the worst input's block. **This is the mapping-defect detector the driver exists for: a ported block that misses while everything feeding it is right.**
- `shock_defs` gains a MODE argument (`shock_defs('equivalence')` returns ten) rather than a flag column, so `shock_battery.m`/`phase_attribution.m` call sites are byte-unchanged; the LEGS table is factored into `shock_legs.m` and `shock_battery.m` calls it (a no-op asserted by P51-A).
- Business investment is one certified column over two twin blocks: the ratchet key is `ib_nm` except on `eps_tot_perm`, where it is `mining`. Disclosed in the report.
