#!/usr/bin/env python3
"""sp_h5_handacts_text.py -- ROWS SP.H5 + SP.H5R hand acts (text only), run after the NO-KILL landing battery SPH5RL1 and ruling R289 ("Land, disclose
D2'"): disclosure 4 (the real US$ commodity history, the A$ conversion of commodity income, the commodity-shock magnitudes, the D2' open item, the
mining response to the exchange rate), disclosures 11 and 32 (numbers off the SPH5RL1 class table and sensitivity report), and paper S09's footnote.
Usage: sp_h5_handacts_text.py <mining mean h1..h12> <mining trough> <trough quarter>  (from evidence/sp_h5/live_h5r/fx_mining.txt). Anchors asserted once."""
import pathlib, sys
REPO = pathlib.Path(__file__).resolve().parents[5]
MM, MT, MQ = sys.argv[1], sys.argv[2], sys.argv[3]
def rep(rel, pairs):
    p = REPO / rel; s = p.read_text(encoding='utf-8')
    for a, b in pairs:
        assert s.count(a) == 1, '%s anchor %dx: %r' % (rel, s.count(a), a[:70]); s = s.replace(a, b)
    p.write_text(s, encoding='utf-8'); print('edited', rel)

rep('auspac/scenario/DISCLOSURES.txt', [
    ("rate shock's CPI response is 0.04 pp past the class band (−0.84 against −0.80).",
     "rate shock's CPI response is 0.05-0.07 pp past the class band (−0.85..−0.87 against −0.80, as of rows SP.H5/H5R; −0.84 before)."),
    ("and the permanent output-gap trace is about +0.25 % at Q200;",
     "and the permanent output-gap trace is about +0.38 % at Q200 in R0 and HY and +0.51 % in MCE (as of rows SP.H5/H5R; +0.25 % before);"),
    ("4. Terms of trade: household income counts the residents' trading gain, so a permanent commodity gain raises consumption (peak about +0.60 %);",
     "4. Terms of trade: household income counts the residents' trading gain, so a permanent +10 % commodity gain raises consumption (peak about +0.69 % "
     "in R0 and HY and +0.85 % in MCE as of rows SP.H5/H5R; the MCE peak is ABOVE the plausibility ceiling of 3 x the band's 0.24 edge = 0.72 -- the exit "
     "test D2' is NOT MET and is an OPEN item, ruling R289, §1.-925: the A$ cash-flow and income channels raise the forward-looking consumption response "
     "to a permanent commodity gain; GDP rises +0.79..+0.86 %, beyond twice the class band in every regime);"),
    ("the model's commodity history is the A$-denominated index although the simulation treats it as a foreign-currency price (§1.-781). "
     "Commodity income is not converted to Australian dollars (row CN1, killed four times and kept PARKED by ruling R207): an appreciation leaves mining "
     "cash flow and mining investment unmoved (0.0000 on the record; the conversion lowered it 2.5 % but failed the PF wall W2 and then W3e's controls), "
     "so read a scenario's mining response to the exchange rate as missing (§1.-785, §1.-786, §1.-794, §1.-795).",
     "since row SP.H5 (R279, §1.-920/-925) the commodity history is the REAL US$ index (the RBA index of commodity prices in US$ deflated by US CPI, "
     "FRED CPIAUCSL; 2025Q4 from two months), the foreign-currency price the simulation treats it as (it was the A$ index before, §1.-781; the impact elasticity above was measured "
     "then and is not re-measured). Commodity income is converted to Australian dollars since rows SP.H5/H5R (R279, R288): the mining cash flow at the "
     "real exchange rate (AU_PCOM_AUD_L, gap included), and the ACCUMULATING income objects (outward income, which the NFA integrates; GNI; the fiscal "
     "resource-revenue constants) at the EQUILIBRIUM real rate (AU_PCOM_AUD_EQ), so a transitory exchange-rate tail is not accumulated into the NFA "
     "(the SPH5L1 kill, §1.-924). On the eps_s arm (the real exchange-rate gap -9.6 %% on impact; tools/sp_h5_fx_mining.m) mining investment now falls %s %% on average over h1..h12 (trough %s %% @Q%s, R0; "
     "0.0000 before; CN1, parked by R207, is superseded by this conversion; §1.-785, §1.-786)." % (MM, MT, MQ)),
    ("11. Consumption's response to the policy rate: per +100 bp the trough is about -0.27 % in R0, -0.36 % in MCE and -0.28 % in HY against a class band of -0.30..-0.12 (as of row SP.L1)",
     "11. Consumption's response to the policy rate: per +100 bp the trough is about -0.27 % in R0, -0.37 % in MCE and -0.28 % in HY against a class band of -0.30..-0.12 (as of rows SP.H5/H5R)"),
    ("the monetary GDP peak ranges −0.34..−0.46 %, the unemployment peak +0.06..+0.09 pp and the CPI y/y trough −0.08..−0.21 pp (R0, record 8c272d6b012a, "
     "the RIJL1 battery; unchanged at this rounding since 77c2f1ad9268; the NFA loading at 0.5x/2x moves every headline by at most 0.004)",
     "the monetary GDP peak ranges −0.24..−0.35 %, the unemployment peak +0.04..+0.06 pp and the CPI y/y trough −0.07..−0.15 pp (R0, record 434c34a4c6d8, "
     "the SPH5RL1 battery; −0.34..−0.46 / +0.06..+0.09 / −0.08..−0.21 at record 8c272d6b012a [superseded 2026-10-20, rows SP.H5/H5R -- the sentence had "
     "not been re-read since RIJL1]; the NFA loading at 0.5x/2x moves every headline by at most 0.004)"),
])
rep('documentation/rdp/sections/S09_trade.tex', [
    ("The model's commodity history is the Australian-dollar index, although the simulation treats it as a foreign-currency price.}",
     "This undershoot was measured when the model's commodity history was the Australian-dollar index; since row SP.H5 the history is the\n"
     "real US-dollar index the simulation treats it as, and the commodity income it generates is converted to Australian dollars (disclosure 4).}"),
])
