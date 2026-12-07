#!/usr/bin/env python3
"""make_comparator_table.py -- the RDP appendix 'Sources of the Comparator Ranges' (appendix/K_comparators.tex), generated, never typed
(referee pass 2026-12-08: findings on the three-regime table, which prints a range for each response with no source for its ends).

Reads auspac/parity/class_bands.txt, the one file that holds the comparator ranges the three-regime table (tab_s11_auspac_three_regime.tex,
make_auspac_regime_table.py) scores against, and writes one longtable row per BANDED (shock, leg) row of it, legs carrying an '@' suffix (the
RBA and AU event-study comparators, which that table does not print) excluded:
  shock | variable | low end and its source model | high end and its source model | remark (horizon or phase as the source text records it)
A source model is attributed to an end ONLY where the file states it:
  1. a number in the row's source text (or in a '#REGIME' row of the same shock and variable, which quotes the models one regime at a time)
     that equals the end at the end's own precision, the model being the nearest model name before that number; then the same match on the
     absolute value (sources quoted in another sign convention, which the row says);
  2. failing that, a row whose source text names a single model ('X only', 'n=1', 'the only source') gives that model for both ends;
  3. failing that, a row of documentation/rdp/tools/comparator_sources.tsv for the (shock, variable, end) whose value still equals the end
     (the sources traced by hand, open-items pass 2026-12-08); an empty source model there prints 'not a published value';
  4. otherwise the end is printed 'not recorded'.
A comparator_sources.tsv row whose value no longer equals its band end is an error, so a band change cannot keep a stale source.
The shock definitions come from the file's header line 'at the certified normalisation (...)'.
--check: regenerate in memory; prints 'CHECK COMPARATORS: PASS' iff appendix/K_comparators.tex is byte-identical, else 'CHECK COMPARATORS: FAIL'.
Wired into auspac/aux/run_guard_sweep.sh as check_comparators.
"""
import os, re, sys

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
BANDS = os.path.join(REPO, 'auspac', 'parity', 'class_bands.txt')
OUT = os.path.join(REPO, 'documentation', 'rdp', 'appendix', 'K_comparators.tex')
SRC_TSV = os.path.join(REPO, 'documentation', 'rdp', 'tools', 'comparator_sources.tsv')


def traced():
    """(shock, variable, 'low'|'high') -> (value, model or None) from the hand-traced sources file"""
    import csv
    S = {}
    with open(SRC_TSV, encoding='utf-8') as fh:
        for r in csv.DictReader(fh, delimiter='\t'):
            S[(r['shock'], r['variable'], r['end'])] = (r['value'], r['source_model_print'].strip() or None)
    return S

# model names as the bands file writes them (longest first, so 'FR-BDF 2019' wins over 'FR-BDF'), and as the paper names them
MODELS = [('FR-BDF 2019', 'FR-BDF (2019)'), ('FR-BDF 2026', 'FR-BDF (2026)'), ('FR-BDF/ECB', 'FR-BDF and ECB models'),
          ('ECB-(RE)BASE', 'ECB-(RE)BASE'), ('ECB-BASE', 'ECB-BASE'), ('ECB-MC', 'ECB-MC'), ('FR-BDF', 'FR-BDF'), ('MARTIN', 'MARTIN'),
          ('DINGO', 'DINGO'), ('RSH', 'RBA multi-sector DSGE'), ('ECB', 'ECB models')]
SHOCKS = [('eps_i', 'Monetary policy'), ('eps_s', 'Exchange rate'), ('eps_tot_perm', 'Commodity prices'), ('eps_wdr', 'World demand'),
          ('eps_g', 'Government consumption')]
LEGS = {'gdp_pct': 'GDP (\\%)', 'consumption_pct': 'Consumption (\\%)', 'business_investment_pct': 'Business investment (\\%)',
        'dwelling_investment_pct': 'Dwelling investment (\\%)', 'exports_pct': 'Exports (\\%)', 'imports_pct': 'Imports (\\%)',
        'unemployment_rate_pp': 'Unemployment rate (pp)', 'cpi_inflation_yy_pp': 'CPI inflation, year-ended (pp)',
        'policy_rate_ann_pp': 'Cash rate (pp)', 'real_exchange_rate_pct': 'Real exchange rate (\\%)', 'i10y_ann_pp': 'Ten-year yield (pp)'}
NUM = re.compile(r'(?<![\w.§@=])([-+−]?\d+(?:\.\d+)?)(?!\w|\.\d)')


def clean(src):
    """the source text without its superseded parts, section references and sample-size tags, which carry numbers that are not responses"""
    src = re.sub(r'\[superseded[^\]]*\]', ' ', src)
    src = re.sub(r'^\s*(?:⭐\s*v2 NEW\.\s*)?(?:RV\d+ \([^)]*\):\s*)?\d+(?:\.\d+)*(?:\(\d+\))?:', ' ', src)
    src = re.sub(r'\bn=1\b|\bD §[\d.]+|§[\d.-]+|R\d+\b|\bRV\d+\b|\bP\d+\b', ' ', src)
    src = re.sub(r'@Q\d+(?:-\d+)?|(?<![\d.])\d+ y(?![/\w])', ' ', src)   # horizons, not responses
    return src.replace('...', ' ').replace('…', ' ').replace('..', ' ')


def model_spans(src):
    spans, taken = [], [False] * len(src)
    for raw, nice in MODELS:
        for m in re.finditer(re.escape(raw) + r'(?![\w(])', src):
            if not any(taken[m.start():m.end()]):
                spans.append((m.start(), nice))
                for i in range(m.start(), m.end()):
                    taken[i] = True
    return sorted(spans)


def attribute(end, texts):
    """the model whose quoted number in texts equals end at end's own precision (signed pass first, then absolute values), or None"""
    if end == 'NaN':
        return None
    dec = len(end.split('.')[1]) if '.' in end else 0
    v = float(end)
    for absolute in (False, True):
        for src in texts:
            spans = model_spans(src)
            for m in NUM.finditer(src):
                x = float(m.group(1).replace('−', '-'))
                hit = (round(abs(x), dec) == round(abs(v), dec)) if absolute else (round(x, dec) == round(v, dec) and (x < 0) == (v < 0) or (x == 0 == v))
                if hit:
                    before = [n for p, n in spans if p < m.start()]
                    if before:
                        return before[-1]
    return None


def single_source(src):
    """the one model a row rests on: a model name followed by 'only' or ', the only source', or a row tagged n=1 that names one model"""
    for raw, nice in MODELS:
        if re.search(re.escape(raw) + r'(?: \(a point\))?(?:,)? (?:only\b|the only source)', src):
            return nice
    names = []
    for _, n in model_spans(src):
        if n not in names:
            names.append(n)
    if re.search(r'\bn=1\b', src) and len(names) == 1:
        return names[0]
    return None


def remark(src, lo, hi):
    """what the row's source text records about the comparator's horizon or phase (only remarks tied to the range itself)"""
    out = []
    ends = [abs(float(x)) for x in (lo, hi) if x != 'NA']
    if 'TEMPORARY' in src:
        out.append('the comparator shocks are temporary')
    for m in re.finditer(r'([-+]?\d+(?:\.\d+)?) (?:still rising )?at (\d+) y\b', src):
        if abs(float(m.group(1))) in ends:
            out.append('read at %s years' % m.group(2))
    for m in re.finditer(r'([-+]?\d+(?:\.\d+)?) @Q(\d+)', src):
        if abs(float(m.group(1))) in ends:
            out.append('read at quarter %s' % m.group(2))
    m = re.search(r'\b(LATE|EARLY) lobe\b', src)
    if m:
        out.append({'LATE': 'the later', 'EARLY': 'the earlier'}[m.group(1)] + ' of two phases')
    if re.search(r'\bon impact\b', src):
        out.append('on impact')
    if re.search(r"FR-BDF(?:'s| is)? 0 (?:is )?BY CONSTRUCTION", src):
        out.append("FR-BDF's zero holds by construction (a monetary union)")
    if re.search(r'annualised sources read as y/y', src):
        out.append('annualised sources read as year-ended')
    return '; '.join(out)


def definitions(txt):
    m = re.search(r'at the certified\s*#?\s*normalisation \(shock_index\.csv:(.*?)\)\. Values', txt, re.S)
    assert m, 'make_comparator_table: the normalisation line is gone from the bands file header'
    body = re.sub(r'\s*#\s*', ' ', m.group(1))
    D = {}
    for part in body.split(';'):
        k, _, v = part.strip().partition(' = ')
        v = (v.replace('+100 bp for one quarter', '100 basis points on the policy rule for one quarter')
              .replace('G +1 % of GDP at peak, transitory', 'government consumption 1 per cent of GDP higher at its peak, transitory')
              .replace('10 % appreciation at Q1', '10 per cent appreciation in the first quarter')
              .replace('+10 % PERMANENT', 'permanent 10 per cent rise').replace('+1 % PERMANENT', 'permanent 1 per cent rise'))
        assert '%' not in v and 'bp' not in v, 'make_comparator_table: untranslated shock definition %r' % v
        D[k.strip()] = v
    return D


def build():
    txt = open(BANDS, encoding='utf-8').read()
    D = definitions(txt)
    rows, regime = [], {}
    for l in txt.split('\n'):
        if l.startswith('#REGIME '):
            f = [x.strip() for x in l[len('#REGIME '):].split('|', 6)]   # the source text may itself contain '|'
            regime.setdefault((f[0], f[1]), []).append(f[-1])
        elif l.strip() and not l.startswith('#'):
            f = [x.strip() for x in l.split('|', 5)]
            if len(f) == 6 and '@' not in f[1]:
                rows.append(f)
    L = ['% GENERATED by documentation/rdp/tools/make_comparator_table.py from auspac/parity/class_bands.txt -- DO NOT EDIT BY HAND.',
         '\\section{Sources of the Comparator Ranges}', '\\label{app:comparators}', '',
         '\\noindent',
         'Section~\\ref{sec:properties} compares the model\'s peak responses with the range of responses reported by comparable models: FR-BDF '
         '\\citep{lemoine2019frbdf,dubois2026frbdf}, ECB-BASE \\citep{angelini2019ecbbase}, ECB-(RE)BASE \\citep{adjemian2024ecbrebase}, ECB-MC '
         '\\citep{angelini2025ecbmc}, and the Reserve Bank\'s MARTIN \\citep{cusbert2018martin}, DINGO \\citep{mulqueeney2025transmission} and '
         'multi-sector DSGE model \\citep{rees2016multisector}. This table gives, for each range, the model that reports each end. An end is '
         'attributed to a model only where our record of the comparison names the model with that value, or where we have traced the value to a '
         'published figure; an end that is not the published value of any comparable model is marked as such, and an end we could not trace is '
         'marked as not recorded. '
         'A range with a single end reports only a lower or an upper bound. Responses are peaks in the units of the variable, for the shocks '
         'defined in each panel heading; the real exchange rate is in the paper\'s convention, a negative number being an appreciation.', '',
         '{\\footnotesize', '\\setlength{\\tabcolsep}{4pt}\\begin{longtable}{@{}>{\\raggedright\\arraybackslash}p{3.0cm}r>{\\raggedright\\arraybackslash}p{2.8cm}r>{\\raggedright\\arraybackslash}p{2.8cm}>{\\raggedright\\arraybackslash}p{3.1cm}@{}}',
         '\\caption{Sources of the Comparator Ranges}\\label{tab:comparators}\\\\', '\\toprule',
         'Variable & Low end & Source & High end & Source & Remark \\\\', '\\midrule', '\\endfirsthead', '\\toprule',
         'Variable & Low end & Source & High end & Source & Remark \\\\', '\\midrule', '\\endhead', '\\bottomrule', '\\endlastfoot']
    known = [k for k, _ in SHOCKS]
    nrec = [0, 0, 0]
    SRC, used = traced(), set()
    for shock, title in SHOCKS:
        mine = [r for r in rows if r[0] == shock]
        if not mine:
            continue
        L.append('\\multicolumn{6}{@{}l}{\\emph{%s: %s}} \\\\' % (title, D.get(shock, 'definition not recorded')))
        for r in sorted(mine, key=lambda r: LEGS.get(r[1], r[1])):
            leg, lo, hi, src = r[1], r[2], r[3], r[-1]
            texts = [clean(src)] + [clean(x) for x in regime.get((shock, leg), [])]
            ends = []
            for idx, e in enumerate((lo, hi)):          # index, not identity: lo can equal hi
                if e == 'NA':
                    ends.append(('--', 'not reported'))
                    continue
                who = attribute(e, texts) or single_source(src)
                key = (shock, leg, ('low', 'high')[idx])
                if key in SRC:
                    assert SRC[key][0] == e, 'make_comparator_table: comparator_sources.tsv has %s = %s but the band end is %s' % (key, SRC[key][0], e)
                    used.add(key)
                    if not who:
                        who = SRC[key][1] or 'not a published value'
                nrec[0] += 1
                if not who:
                    nrec[1] += 1
                elif who == 'not a published value':
                    nrec[2] += 1
                ends.append((e.replace('-', '$-$'), who or 'not recorded'))
            L.append('%s & %s & %s & %s & %s & %s \\\\' % (LEGS.get(leg, leg.replace('_', '\\_')), ends[0][0], ends[0][1], ends[1][0], ends[1][1],
                                                          remark(src, lo, hi)))
        L.append('\\addlinespace')
    orphan = sorted(set(SRC) - used)
    assert not orphan, 'make_comparator_table: comparator_sources.tsv rows match no band end: %s' % orphan
    extra = sorted({r[0] for r in rows} - set(known))
    assert not extra, 'make_comparator_table: banded shocks with no panel title: %s' % ', '.join(extra)
    L += ['\\end{longtable}', '}', '']
    return '\n'.join(L), nrec


def main():
    new, nrec = build()
    if '--check' in sys.argv:
        old = open(OUT, encoding='utf-8').read() if os.path.exists(OUT) else ''
        if old != new:
            print('CHECK COMPARATORS: FAIL -- %s differs from a regeneration off auspac/parity/class_bands.txt' % os.path.relpath(OUT, REPO))
            return 1
        print('CHECK COMPARATORS: PASS -- %d range ends, %d with no recorded source, %d not a published value (appendix regenerates byte-identically)' % tuple(nrec))
        return 0
    open(OUT, 'w', encoding='utf-8').write(new)
    print('make_comparator_table: wrote %s (%d range ends, %d not recorded, %d not a published value)' % (os.path.relpath(OUT, REPO), nrec[0], nrec[1], nrec[2]))
    return 0


if __name__ == '__main__':
    sys.exit(main())
