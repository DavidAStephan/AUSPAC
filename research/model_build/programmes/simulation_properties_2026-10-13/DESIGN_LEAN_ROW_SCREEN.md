<!-- model-sha1: 664db2d23bafd6fde66fcd6f23e7b97bff96e02c | repo-head: f00364f | flags:  | written: 2026-10-19 -->
# DESIGN — a lean per-row screen and batched landings (principal, 2026-10-19: "these batteries take way too long … design a leaner/faster one that tests the critical parts of the model responses")

Builds on `auspac/BATTERY_TIERS.md` (2026-10-07). That note already trimmed the landing battery itself (53 → ≈ 42 min; floor ≈ 30 min of PF/HY solves) and set
the rule "T2 once per PHASE". The waste is now in how rows are run, not inside the battery. Nothing here removes a wall: the screen runs fewer legs and
says so in its token; every wall is still run at the batch landing.

## 1. Where a row's time goes today (measured 2026-10-18/19)

| step | SP.W1 | SP.H4 | SP.H2a-(IH,X) | what it is |
|---|---|---|---|---|
| clone chain: apply, pilot, C1/P1, recalibration | ≈ 10 | ≈ 9 | ≈ 9 | needed |
| clone PF leg (landing tier) | 30 | 22 | 30 | **the same solves the landing battery repeats** |
| clone mini (9 arms × 3 regimes) | 4 | 5 | 6 | |
| live chain: apply, pilot, export, recalibration | 9 | 9 | 9 | **a repeat of the clone's** (the live blob must equal the clone's) |
| landing battery `run_step_fast.sh` | 50 | 45 | 55 | PF 32, class table 8.5, LR 5.6, pilot 3, rest 1 |
| landing examples + sector probe | 27 | 22 | 29 | hand act (Check SCN, SEC) |
| **total** | **≈ 130** | **≈ 112** | **≈ 138** | |

Two duplications: the PF leg runs twice on an identical model (clone, then battery), and the pilot/recalibration run twice. And the landing battery and
the examples run per ROW, where BATTERY_TIERS §6 says per PHASE.

## 2. The design

### Tier S — the ROW SCREEN (per row, in the clone; target ≤ 15 min; new script `auspac/run_screen.sh <label>`)
Answers: does the row do what it should, and does it break any wall that has actually killed rows in this programme? In order, stopping at the first
failure:

| # | leg | cost | catches (programme history) |
|---|---|---|---|
| S1 | apply → pilot → pilot gate | 3 | WALL 1 (H7's sector layer), estimation asserts, build defects (H4, H7, H2a) |
| S2 | C1 declarations + the row's P1 data identities | < 0.5 | the row did only what it says |
| S3 | recalibration + Check RC | 3 | launch consistency (YUP/MUP — H2a's import channel) |
| S4 | **R0 critical-response panel** (new): the 12 class shocks in R0 at T = 200, every banded cell, scored against the record's R0 column | ≈ 1–2 | R0 sign losses (SP.P3/P6's efficiency and cost-push RER kills), band exits, magnitude moves > 10 % — printed as a diff table |
| S5 | R0 LR mini (existing tier T1a, 9 arms) | ≈ 1 | R0 LR walls |
| S6 | **W3e alone** (new): `pf_gates_auspac`'s W3E-R section on the cached setup, with the per-host witness print | **to measure** (expected 5–8) | the wall that killed SP.K5, SP.K6, CN1, H2a, H2a-R, IB-trend |

**Token:** `ROW SCREEN: PASS | not run: MCE/HY class table, HY/MCE monetary exhibits, PF phase-2 LEG C, LR in MCE/HY, examples` — never a `.done`, never
a landing by itself.

### Tier B — BATCHED LANDING (once per batch of up to three screened rows, or at the end of a working session)
1. Each screened row is applied to the live tree and committed as `PROVISIONAL (screened)` — its register entry says what the screen did not run.
2. One `run_step_fast.sh` battery on the live tree covers the batch (≈ 45 min), then ONE set of landing examples + sector probe + the hand acts (≈ 30 min).
3. A batch KILL → bisect with the rows' own screens already on disk (the screen logs say which walls each row moved), revert the culprit with the
   principal's approval, re-run the battery.
4. When the principal asks to land ONE row alone, its battery runs IN THE CLONE (the clone already carries the register, .gitignore and a commit — the
   RIBC lessons) and the live tree is synced from the clone, asserting the battery key equal: no live re-run.

### What it costs
Per row: ≈ 12–15 min screen. Per batch of three: ≈ 75 min. Average per row ≈ 40 min (today ≈ 125). A single-row landing (clone battery + sync + examples):
≈ 70 min (today ≈ 125).

## 3. What the screen cannot see, and the evidence on how often it matters
- **MCE/HY-only failures.** In this programme: SP.W1's HY transitory-anchor AU_IB LR row (re-judged R278), SPP4L1's D0 NFA row (R0 — the screen catches
  it), HY RER family rows. A batch battery still runs them; a miss costs a bisection, not a wrong landing.
- **The PF exhibits' horizon LEG C, the MCE monetary exhibit, anticipation (D4)** — none has killed a row since the fast tier began; batch-only.
- **D2 counts in MCE/HY** — disclosures, never kills; batch-only.

## 4. To build (each with an equality or control run, the FB.1 precedent)
1. `class_table_probe.m`: an `CT_REGIMES=R0` switch (the LR probe already has `LR_REGIMES`) and a `class_table_diff.py` that scores the R0 column against the
   record's report. Control: on the unchanged record the diff is empty.
2. `pf_gates_auspac.m`: a `PF_GATES_ONLY=W3E` mode that runs only the W3E-R section (its six solves on the cached setup) and prints the per-host witness.
   Control: on the record it reproduces the full battery's witness (9.08e-3) and per-host lines exactly; on the record at T* = 260 it FIRES (0.151).
   Its cost is the open number (§2, S6).
3. `auspac/run_screen.sh` chaining S1–S6 with the token; `BATTERY_TIERS.md` §3 gains tier S and §6 the batch rule.
4. Programme rule (the principal's ruling): rows land PROVISIONAL on a screen; a battery per batch of ≤ 3 rows or per session; a single-row battery only
   when asked, run in the clone and synced.

## 5. Measured (ROW LS1 controls, 2026-10-19; `evidence/lean_screen/k5_ls1.log`) — the cost table corrected
On the record: S3 recalibration 5–12 min (the machine was paging: swap 4.7 GB used), S4 R0 panel 4, S5 R0 LR 1, S6 export + gates alone 10 (9 on the H5
clone, a setup-cache miss): **27 min without the pilot, ≈ 30 with it — not the 15 targeted.** Per row ≈ 30 (screen) + a third of a batch (≈ 75 / 3) ≈ 55 min,
against ≈ 125 measured on 2026-10-18/19. Every control passed (C-LS1 null panel on 208 cells; C-LS2 witness 9.08e-3 and six per-host lines identical; C-LS3
no R0 LR failure; C-LS5 the record's class table untouched).

## Addendum R349 (2026-10-27; principal: "make sure the battery of tests we run is very small/lean … restrict the set of tests to be as small as possible while remaining informative")

Measured on the SP.LD2a chain (64 min): the screen's own legs take 21 min (S4 R0 panel 2, S5 R0 LR mini 1, S6 PF gates 18 — W3e, the wall history rows trip, so it stays); the rest is overhead. From R349 on, no wall or informative leg is dropped; the overhead goes:
1. **No control pilot.** A batch's control (launch path, YUP, FX read) is measured ONCE per record, not per row; the clone is synced to the record by blob equality alone.
2. **One recalibration.** The chain recalibrates and runs Check RC once; the screen runs with `SCREEN_SKIP_RECAL=1` (Check RC still judged).
3. **Batch rows in one clone.** Rows of one batch are Tier-0'd separately (offline, minutes), then applied together: one pilot, one recalibration, one launch path, one screen. A screen failure is attributed by bisection (only then per-row runs).
4. **One landing battery for everything screened since the last record** (R284), followed by the landing exhibits (sector probe, eight examples, sentinel) once.
Expected: a batch ≈ 35–40 min of clone chain + one ≈ 75 min landing, instead of ≈ 64 + 75 min per row.

