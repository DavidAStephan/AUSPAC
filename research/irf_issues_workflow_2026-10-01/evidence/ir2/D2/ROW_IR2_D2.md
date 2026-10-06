<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | written: 2026-10-06 (IR2.D2: M4; Tier 0 by reading; nothing built) -->
# ROW IR2.D2 (M4) — a term-premium shock has (almost) no exchange-rate channel

- Finding (IR1 instrument, `tp_100bp_rho06` with the ECB-BASE fiscal hold) `[stated]`: nominal FX max +0.073 / +0.041 / +0.029 (R0/HY/MCE)
  against ECB-BASE D.7's +4.00 at impact; TOTAL investment −1.44 / −1.41 / −0.76 against the paper's −0.60.
- Code `[stated]` (IR0.4): the UIP leg `AU_PV_I_UIP` reads short-rate belief states and US rates only — no term-premium or 10-year term.
- Reference `[stated, references/ecb-base.pdf eqs. 35–38]`: ECB-BASE's exchange rate (Baxter 1994) reads the gap between foreign and domestic
  EX-ANTE REAL INTEREST RATES over a maturity horizon, so a term-premium shock that lifts long real rates appreciates the euro.
- The leg of the twin's lineage that would carry long real rates to the exchange rate is the reference's `alpha_s_rlong` (real long-rate
  differential, `archive/au_pac.mod:1245, :2893`), whose port REVERTED on two walls (§1.-417) — the same candidate as M3 (c).
- The investment over-transmission is register **X4b, CLOSED BY MEASUREMENT** at §1.-595 ("the remaining levers are Phase P6 estimates");
  FINDINGS' "X4b open" was stale.
- Classification: design (the FX law has no long-rate leg; its port reverted on walls); disclose. Menu: (a) disclose (recommended);
  (b) re-port `alpha_s_rlong` jointly with M3 — reopens §1.-417's revert, must clear its two walls.
