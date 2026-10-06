<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 737d70bf9331 | repo-head: 6d567476 | written: 2026-09-07 -->
# ROW 24 (ledger 4b-M2) — `FIN_DEFAULT`: RULED **STAYS FALSE**, ON 4b-M1's MEASUREMENT
Tag: (none — a RULING on 4b-M1's evidence; no MATLAB, no battery, no model file)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: research/model_build/dd_twin_port/lean/ROW_4b-M2.md
Snapshot: research/model_build/dd_twin_port/lean/snap_4b-M2/

## Object
4b-M2 is the question R1 deliberately left open: *"Flipping `FIN_DEFAULT` is 4b-M2's question, not
this one."* 4b-M1 has now run K7/K8 read-only and the evidence is filed
(`research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/K7K8_FINDINGS.txt`). Taken under the principal's standing
authorisation (`NEXT_SESSION_PROMPT_CLOSE_THE_AUDIT.md` §5(4)).
⛔ **THE RULING IS THE DECISION RULE'S OWN, NOT A NEW JUDGEMENT.** `DECISION_RULE.md:113` names
*"`fx_ok` flips in §6.2"* as a **kill**, and it flipped. The only way to a flipped `FIN_DEFAULT` from
here runs through **moving `FX_Q1_POS_PIN | PF`**, which §5(5) forbids doing to make a stage pass.

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | ⭐ **THE RULING FOLLOWS FROM A NAMED KILL, NOT FROM CAUTION** — the criterion cited exists in the decision rule *written before the probe*, and the measured value crosses it | a ruling that needed a new criterion invented for it would be a judgement dressed as a rule |
| P2 | ⭐⭐ **THE REFUSAL IS NARROW AND MUST BE SEEN TO BE** — K8 PASSES and §6.3 / `PF PHASE-2` are **unmoved**, so R-B3(a) is refused **at one ratchet**, not refuted as a port | a ruling that read the kill as "the extension is wrong" would over-claim by exactly the width of the evidence |
| P3 | ⛔ **KILL / SCOPE: no behaviour changes.** `FIN_DEFAULT` is not touched, no pin moves, no wall widens, no `.mod` is written | a row that ruled **and** implemented would leave nothing to compare against (5.6h's own shape) |
| P4 | ⚠ **R17 DOES NOT REACH THIS.** §5(2) authorises an adjudicated re-pin for *"the first `fx_q1_pos` re-pin after a **lagged**-10y stage"*; R-B3(a) makes the 10y **forward** | quoting R17 here would be an invented exemption — the §1.-343 verifier stopped exactly that once already |

## VERDICT — 2026-09-07
| # | MET? | evidence |
|---|---|---|
| P1 | ⭐ **MET** | `DECISION_RULE.md:113` (written 2026-08-22, before the probe): *"K7: `fx_ok` flips in §6.2"*. Measured: `TIER 1 STRUCTURAL … true → false` on `FX_Q1_POS_PIN` **BREACHED** |
| P2 | ⭐⭐ **MET, ON A STRUCTURAL ANSWER** | K8 PASSES because **no backward-battery script reads the FIN switch** (`DD_TWIN_FIN` has one reader, `build_joint_mce.m`, which none of them calls); the **coherent** arm — the only one that can move — differs by **one** line, and that line **quotes the §6.2 PF verdict**; §6.3 and `PF PHASE-2` **identical in both states** |
| P3 | ⛔→✅ **MET** | the diff is this row file only; `FIN_DEFAULT = false` untouched, no pin, no wall, no `.mod` |
| P4 | ⚠ **MET** | R17's own words scope it to a **lagged**-10y stage; R-B3(a)'s Form A is `AU_I10Y_GAP = (1/40)·Σ AU_I_GAP(+h)`, explicit **leads** |

**Clause line:** clauses 1–5 not engaged. ⚖ **RULED — `FIN_DEFAULT` STAYS `false`.** Pins: none.
**Settles:**
1. ⚖ **THE RULING.** `FIN_DEFAULT` remains `false`. The financial/FX extension stays reachable only
   through the **explicit test verb** `DD_TWIN_FIN=1` (4b-M1), which is inert when unset.
2. ⭐⭐ **THE REASON IS A WALL, AND THAT IS CHECKED BY CLAUDE.md's OWN TEST** (*does a gate script
   compute a pass/fail flag from it?*): `pf_monetary_irf.m:336` sets **`fx_ok = false`** on the pin
   breach, and `fx_ok` is a named term of `TIER 1 STRUCTURAL (BLOCKS)` (`:231`). So it is a **wall**,
   not a comparator, and §5(5) applies in terms — *not authorised … widening any wall, tolerance or
   ratchet to make a stage pass.* Flipping the default is exactly that operation.
3. ⭐⭐⭐ **AND THE REFUSAL IS NARROW.** ⚠ **R-B3(a) IS NOT REFUTED.** It does **not** leak — and that
   is a **structural** answer, not a measured one: `DD_TWIN_FIN` has **one reader**, which no
   backward-battery script calls, so K8's isolated arm could not have moved (M1 settle 2). The
   **coherent** arm, the only one that can, differs by **one** line — `cutover_package` **quoting the
   forward verdict**. It does **not** disturb §6.3 or `PF PHASE-2`, and the FX **sign survives**: both
   states appreciate. What it does is weaken the impact appreciation **13.2 %**
   (−4.151208e-02 → −3.603387e-02), crossing a pinned ratchet. **Refused at one number, not refuted.**
4. ⭐⭐ **THE SUBSTANTIVE FINDING UNDER THE RULING, WHICH IS NOT A DEFECT OF THE PORT.** Replacing the
   twin's **perceived-law** 10y with the **model-consistent** 40-quarter EH average moves the impact
   FX response by 13.2 %. That is a statement about how much the twin's FX block leans on the
   *perceived* long rate — and it is the same seam the audit's **P2** names from production's side
   (*"the long rate has no domestic cyclical channel"*). Recorded; **no ticket is filed from it here**,
   because this row measured the twin and not production.
5. ⚠ **WHAT WOULD RE-OPEN IT.** Only an **independently argued** re-pin of `FX_Q1_POS_PIN | PF` — on
   its own merits, not to admit this stage. R17 does **not** reach it (P4). **Reversal:** a register
   entry re-opening 4b-M2; nothing stands on the ruling but the committed default, already `false`.

**Next:** Tier B is closed (`5.6g`, `4b-M1`, `4b-M2`). Tier C — Phase 3, one row at a time, `3.1` first.
