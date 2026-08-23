# THE EQUIVALENCE BAND — proposal for ruling (driver §1 criterion 4)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: fd1ba3158293 | repo-head: c81d1a27 (WORKING TREE DIRTY, deliberate) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 | STATUS: ✅ RULED 2026-08-24 by delegation (see §4) -->

## §0 Why the old wall cannot simply return

The retired W-R0 wall (`1e-2` relative, sign and peak-quarter exact) rested on *"differences are pure
form change"*, which §1.-134 measured to be false (5 shared parameter names of 735/240; diagonal
companions; up to 7.9× slower speeds). It is not resurrected here, silently or otherwise. The band
below is **derived from what §1.-137's one full-fidelity port actually achieved**, and every number
quoted is read from the live reports (`derive_leg_inventory.py` → `leg_inventory.csv`, 117 leg rows
over all ten certified shocks; 84 primary decidable).

## §1 The measurement the band must be derived from

The consumption block is the ONLY block at full fidelity (companion + speeds + tau, §1.-137).
Its own leg, every shock, primary arms (twin vs certified, `rel` = |twin−cert|/|cert|,
`lr` = ln|twin/cert|, `Δq` = twin peak quarter − certified):

| shock | certified | twin | rel | lr | Δq | what feeds the leg |
|---|---|---|---:|---:|---:|---|
| `eps_c` (shock enters the block DIRECTLY) | +1.818 @Q1 | +1.944 @Q1 | **0.069** | +0.067 | **0** | own residual → the ported host |
| `eps_i` (via the ported policy rule + ported companion) | −0.728 @Q10 | −0.986 @Q18 | **0.355** | +0.304 | **+8** | rate → companion → host; income via unported employment/wages |
| `eps_pibar_au` | +0.391 @Q53 | +0.447 @Q39 | 0.144 | +0.134 | −14 | policy (C-3 object) |
| `eps_pop_bar` B (level @Q200) | +1.017 | +0.899 | 0.116 | −0.124 | n/a | supply → income (unported employment) |
| `eps_wdr` (level @Q200) | +0.202 | +0.049 | 0.757 | −1.413 | n/a | exports (unported, 7.9×) → income |
| `eps_ustar` A | +0.572 @Q13 | +1.229 @Q57 | 1.147 | +0.764 | +44 | D1 / C-4 |
| `eps_s` | −0.295 @Q6 | −3.989 @Q23 | 12.5 | +2.60 | +17 | FX object C-1 → trade (unported) → income |
| `eps_g` | −0.359 @Q13 | +1.908 @Q14 | sign | — | +1 | C-2 (share rule) |

⭑ **The reading:** where the shock reaches the full-fidelity block *without passing through an
unported block or an unplaced object*, the port delivers **7 % magnitude and exact phase**
(`eps_c`); where it passes through ONE ported chain (policy rule + companion) it delivers **36 % and
+8q** (`eps_i`); everywhere else the leg's miss is its DRIVERS' miss. So "what the block achieved"
is two numbers, not one, and the honest band is a pair.

## §2 The candidates, with today's counts (disclosure, NOT selection — no candidate was chosen by these counts)

INSIDE ≡ sign exact ∧ |Δq| ≤ Q ∧ |ln(twin/cert)| ≤ ln(1+X) (the log-ratio form is symmetric —
a leg 1.4× too big and one 1.4× too small are the same distance; `rel` is not). For permanent
shocks the same test at the Q200 level with no phase term. Counts are over the 62 primary,
sign-passing, phase-decidable legs:

| candidate | X | Q | INSIDE today | derived from |
|---|---:|---:|---:|---|
| **B-STRICT** | 0.07 | 1 | 3 | the direct-entry leg (`eps_c`/consumption) |
| **B-CHAIN** | 0.36 | 8 | 6 | the one-chain leg (`eps_i`/consumption) |
| B-OLD (retired) | 0.01 | 0 | 1 | the dead premise — listed to show it is not being resurrected |
| B-LOOSE | 1.00 | 4 | 9 | *no measurement supports it*; listed as the counter-example of a band picked to make things pass |

## §3 Recommendation — a two-tier band, both tiers derived, mode-dependent use

1. **CERTIFICATE band = B-STRICT** (sign exact · |Δq| ≤ 1 · |ln ratio| ≤ 0.07). This is what a
   full-fidelity block demonstrably achieves on a leg it owns. A certificate that admitted `eps_i`'s
   +8q would certify the very phase gap §1.-137 records as *halved, not closed*.
2. **DIAGNOSTIC band = B-CHAIN** (sign exact · |Δq| ≤ 8 · |ln ratio| ≤ 0.36), used ONLY to
   separate "the leg is at the fidelity the port pattern reaches through one chain" from "the leg
   is dominated by something else" when deciding which unported block a leg is ATTRIBUTED to. A leg
   inside B-CHAIN but outside B-STRICT is reported `NEAR(chain)` — a distinct verdict, never INSIDE.
3. **Sign is a wall in both modes** (already Tier 1); no band term softens it.
4. **Permanent shocks**: level-at-horizon test only; the phase term is not applied (P40 C2's
   "phase unavailable" class carries over unchanged).
5. **Derived legs inherit**: `unemployment_gap_pp` (Okun on the output gap) and
   `policy_rate_qtr_pp` (the annual leg's quarterly bridge) take their parent leg's verdict — a
   derived leg cannot be INSIDE while its parent is DEFECT, nor DEFECT while its parent is INSIDE.

⚠ **What the ruling changes and what it does not.** The band decides INSIDE vs not-INSIDE. It
never decides DEFECT vs ATTRIBUTED — that is the ledger's job — so a tighter band cannot create
a DEFECT and a looser band cannot hide one. The DEFECT ratchet is therefore band-independent;
only the INSIDE and unported-attribution ratchets move with X and Q.

## §4 Questions put to the principal — RULED 2026-08-24 (delegated: *"make a decision for me"*)

- **Q1 RULED:** B-STRICT (sign · |Δq| ≤ 1 · |ln ratio| ≤ 0.07) is the CERTIFICATE band; B-CHAIN (0.36 / 8q) is DIAGNOSTIC-only (`NEAR(chain)`). Reason: the goal is REPLICATION; a certificate must be at the fidelity a ported block demonstrably reaches on its own leg.
- **Q2 RULED:** log-ratio form.
- **Q3 RULED:** derived-leg inheritance (§3.5) applies.
- **Q4 RULED:** see the ledger's §0.

The questions as originally put:

- Q1 ratify B-STRICT as the certificate band, B-CHAIN as diagnostic-only? (or name X, Q)
- Q2 ratify the log-ratio form over `rel`?
- Q3 ratify the derived-leg inheritance rule (§3.5)?
- Q4 the ledger's column R, entry by entry (PD-1…PD-8), and the §C placements (C-1…C-7).
