# DECISION RULE P50 — STAGE 4: `AU_PIW_GAP` IS PAID — the last driverless live-weighted state

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: post-§1.-137 | repo-head: c81d1a27 (WORKING TREE DIRTY, deliberate) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

**PRE-REGISTERED BEFORE ANY EDIT OR RUN.** Successor to P49 (scored: A ✅ TIER-1 restored ·
B ✅ after two exact-reference re-derivations of T5b, wall unwidened, final 1.277e-13 ·
C ✅ mint byte-stable · D ⭑ answered — phase Q30→Q18). Governs stage 4 only.

## §0 THE DEBT AND THE LAW

`AU_PIW_GAP` — production's **dominant** price loading (`a_pQ_w` 0.4367) on a state whose only
law in the joint is its perceived AR(1), driverless, contributing exactly zero on every shock
(Check X S1/S3 OPEN since §1.-126; CLAUDE.md's named Check-J blind spot, live).

**The law, derived not designed:** production defines `pi_w_gap = pi_w − pibar_au`
(`au_pac.mod:2267`) with SS 0. Measured on the twin's own dbase (this session):
`100·dlogW − PIBAR` has mean **+0.288 %/q = trend productivity** (+0.265) — the raw form would
park off zero; `100·(dlogW − dPROD_TR) − PIBAR` has mean **+0.025 ≈ 0** and correlates
**0.9988** with the dbase's demeaned `AU_PIW_GAP` series. The twin-consistent construction of
production's mean-zero object is therefore the productivity-netted form:

```
[name='AU_PIW_LIVE', rename='AU_PIW_tmp->AU_PIW_GAP']          % the tau pattern (P48)
AU_PIW_tmp = 100*(diff(log(AU_W)) - diff(AU_PROD_TR)) - AU_PIBAR + res_AU_PIW_GAP;
```

cherrypicked in place of the perceived AR; the companion keeps the perceived AR for the mint
(the pQ companion's own fidelity port is a later stage, per §1.-136's sequence note — this rule
pays the DRIVER debt only). `AU_PIBAR` joins the prices estimation unit as `varexo` (endo in
the joint via the policy block — the `AU_HH_DIR` precedent).

## §1 PREDICTIONS

- **P50-A.** Check X S1 and S3 `AU_PIW_GAP` findings CLEAR; after pin re-adjudication (marked
  PAID with this rule cited) **CHECK X reads 0 OPEN** — first time since it was built.
- **P50-B ⭑ (genuinely unknown).** Which way the parity-1 **inflation** legs move. The wage →
  price channel joins the live model inside D3's near-unit-root wage-price homogeneity loop
  (`au_w_hom = 1`, `au_pq_ulc = 1`); the new leg's equation-space weight is small (0.004367)
  but the loop it enters is the model's slowest. I do not know whether π legs improve, worsen,
  or destabilise — K2 covers the last.
- **P50-C.** TIER-1 structural walls all hold.
- **P50-D.** WALL 6 prices component2 ratio stays above 1e-3 (same dbase std).
- **P50-E.** Tokens: all eleven verdict tokens **retained byte-identical except** possibly the
  two stage-1 tokens (counts may move) — RB3A stays `KILL at K0`. Any other token move is K3.

## §2 KILL CLAUSES — symptom only

- **K1.** Any TIER-1 wall fails → stop and diagnose; no wall touched.
- **K2.** A nominal path fails SANE/nominal bounds or non-reversion appears on any parity leg →
  stop and diagnose (D3-loop symptom).
- **K3.** A token moves outside P50-E's set → S-1.
- **K4.** The stage fails twice with different approaches → S-4.

## §3 SEAL

Same protocol as P48 §3; unseal → re-freeze → re-seal in one pass, register entry names every
changed token.
