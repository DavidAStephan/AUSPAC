<!-- model-sha1: 600dd3623c08d4f4aba12e52747d52f92c2b3f1b | repo-head: fd9a137 | flags:  | written: 2026-10-22 -->
# PREREG SP.FIX1 — the deferred corrections in battery-keyed files (register §1.-948)

Written 2026-10-22 before any run; on top of SP.M5 (batched, R284).

## The row (`apply_SP_FIX1.py`)
(1) fiscal.m: at the e7 loop's seed quarter (1993Q1) bROW and yfH are set by their identities after SP.M1b seeds B_G and TAU_G at the data — so AU_B_ROW and
AU_YF_H hold at 1993Q1 too; Check H's two HEAD pins of §1.-944 are removed. (2) financial.m: the report's mortgage-rate paragraph says the history IS the F5
rate (SP.M3 built no re-label; §1.-937). (3) build_sector_layer.m: the print about the government expenditure prices (SP.H3). No equation, parameter,
declaration or estimation change.

## Bars (fixed now)
On the SP.M5 clone after its screen: pilot ALL PASS; C1 no declaration change; **P1**: the clone's dbase differs from the SP.M5 clone's in EXACTLY two cells,
AU_B_ROW and AU_YF_H at 1993Q1, each now satisfying its identity to 1e-12; Check H PASS with the two HEAD pins removed; the two report texts present. Then the
ROW SCREEN (R0 0 moves expected — the change is one history quarter 33 years before the launch; a move is a STOP for diagnosis, not a kill).

## Result (2026-10-22; register §1.-948)
Pilot ALL PASS; C1 no change; P1 exactly two cells differ (AU_B_ROW, AU_YF_H at 1993Q1), both identities 0.0; report re-labelled; Check H PASS without the pins.
ROW SCREEN SPFIX1 PASS (the R0 panel identical to SP.M5's; W3e true; PF ALL PASS).
