<!-- model-sha1: 4322e661e7aa1d19a100e7fbac32c2543523313c | repo-head: 0394312 | flags:  | written: 2026-10-23 -->
# PREREG SP.L4 — the external block on data (audit L4; RULINGS R313 (R36 reopened) + R314, register §1.-964/-966)

Written 2026-10-23 before any run; the third row of the batch with SP.M8 and SP.LA1 (the clone is the SP.LA1 clone after its screen).

## What the history is now (R36, financial.m ROW 3.7)
AU_NFA_GDP := AU_NFA_BAR (the gap zero), AU_TB_GAP = AU_INC_OUT_GAP = 0, AU_CA_GAP = 0; AU_NFA_BAR is its residual-free law's history (the A$ commodity
equilibrium price; +88 in 2003 → −66 at launch); C-37c asserts the zero gap.

## Data (`data/build_bop_nfa_q.py` → `data/bop_nfa_q.csv`; raw ABS 5302 NIIP / BoP, 5206 Table 7 GDP)
Net foreign assets = −NIIP (% of quarterly GDP): about −192 (1993) → −96 (2026Q1), mean −197.9; the goods-and-services balance and the primary-income balance
seasonally adjusted (X-11 moving seasonal) over current-price GDP. nfa_lev = the level less its mean; nfa_bar = its HP(1600) trend less the same mean; the
cyclical gap (level − bar) sd 8.06, LAST −19.26 (the end-point of the HP trend, disclosed); TB gap sd 1.05, INC_OUT gap (minus primary income) sd 0.53.

## The row (`apply_SP_L4.py`)
financial.m: the four histories = the data on AU_NFA_BAR's window (carried flat to the launch); AU_CA_GAP = TB − INC_OUT and AU_GNI_GAP's income leg follow;
C-37c inverted (the gap IS the data's cyclical deviation); res_AU_NFA_BAR NEW (financial.mod; varexo 183 → 184) = the bar minus its law; the other laws'
residuals absorb history. Live consequences: the exchange-rate law's NFA leg reads the cyclical gap (−19.3 at launch) — at au_s_nfa 0.0001125×100 a
small but persistent RER push at the launch; the income-outflow gap enters GNI.

## Bars (fixed now)
Pilot ALL PASS (Check H's identities included); C1 varexo adds exactly {res_AU_NFA_BAR}; **P1** (`tools/sp_l4_p1.py`): the four histories = data to 1e-10 over
≥ 120 q, AU_CA_GAP = TB − INC_OUT to 1e-12, AU_NFA_BAR's law + residual to 1e-10; REPORTED the cyclical gap, the launch values, the S_GAP native comparator,
YUP. Then the ROW SCREEN. A KILL → the principal. Control C0 (R36 on the record): 0.0 — PASS (run 2026-10-23).

## Result (2026-10-23; register §1.-967)
Pilot ALL PASS; C1 exactly {res_AU_NFA_BAR}; P1 0.0 / 3.3e-16; Check H PASS. REPORTED: cyclical gap sd 8.2, launch −19.26; YUP −0.05908. ROW SCREEN SPL4 PASS.
