#!/usr/bin/env python3
"""Assemble the AU-PAC working paper monolith from documentation/paper_sections/*.md.

Concatenates the section files in canonical order, inserting Part dividers, into
documentation/AUSPAC_WORKING_PAPER.md. Re-run after editing any section file.
"""
import os, datetime

HERE = os.path.dirname(os.path.abspath(__file__))
SECT = os.path.join(HERE, 'paper_sections')
OUT  = os.path.join(HERE, 'AUSPAC_WORKING_PAPER.md')

# (filename, Part-divider-to-emit-before-it or None)
ORDER = [
    ('00-abstract.md', None),
    ('01-introduction.md', 'Part I — Framework'),
    ('02-at-a-glance.md', None),
    ('03-methodology.md', None),
    ('04-potential-supply.md', 'Part II — The real economy: supply'),
    ('05-labour-supply.md', None),
    ('06-consumption.md', 'Part III — Domestic demand'),
    ('07-housing.md', None),
    ('08-business-investment.md', None),
    ('09-prices-deflators.md', 'Part IV — Prices, wages, and the nominal block'),
    ('10-trade.md', 'Part V — The open economy and commodities'),
    ('11-fx-commodity-currency.md', None),
    ('12-commodity-diagnosis.md', None),
    ('13-monetary-policy.md', 'Part VI — Policy and financial markets'),
    ('14-government-fiscal.md', None),
    ('15-financial-markets.md', None),
    ('16-identities-neutrality.md', 'Part VII — System properties'),
    ('17-model-properties.md', None),
    ('18-au-specific-comparison.md', None),
    ('19-conclusion.md', None),
    ('20-appendix-A-variables.md', 'Appendices'),
    ('21-appendix-B-shocks.md', None),
    ('22-appendix-C-neutrality.md', None),
    ('23-appendix-D-hvectors.md', None),
    ('24-appendix-E-parameters.md', None),
    ('25-appendix-F-identification.md', None),
    ('26-appendix-G-businv-pac-rejection.md', None),
    ('27-appendix-H-methodology-evolution.md', None),
    ('28-references.md', None),
]

def divider(title):
    # Pandoc-safe Part divider: page break (raw LaTeX) + a centred bold rule line.
    return ('\n`\\clearpage`{=latex}\n\n'
            '------\n\n'
            f'**{title}**\n\n'
            '------\n')

parts = []
parts.append(f'<!-- AUSPAC_WORKING_PAPER.md — assembled from paper_sections/ by assemble_paper.py '
             f'on {datetime.date.today().isoformat()}. Do NOT hand-edit; edit the section files. -->\n')
missing = []
for fn, div in ORDER:
    path = os.path.join(SECT, fn)
    if not os.path.exists(path):
        missing.append(fn); continue
    if div:
        parts.append(divider(div))
    with open(path, encoding='utf-8') as f:
        parts.append(f.read().rstrip() + '\n')

with open(OUT, 'w', encoding='utf-8') as f:
    f.write('\n'.join(parts) + '\n')

nlines = sum(1 for _ in open(OUT, encoding='utf-8'))
print(f'wrote {OUT}  ({nlines} lines, {len(ORDER)-len(missing)}/{len(ORDER)} sections)')
if missing:
    print('MISSING SECTIONS:', missing)
