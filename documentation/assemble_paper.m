function assemble_paper()
%ASSEMBLE_PAPER Assemble the AU-PAC working paper monolith from paper_sections/*.md.
%
%   Concatenates the section files in canonical order, inserting Part
%   dividers, into documentation/AUSPAC_WORKING_PAPER.md. Re-run after
%   editing any section file.
%
%   MATLAB port of documentation/assemble_paper.py (byte-identical output).

here = fileparts(mfilename('fullpath'));
sect = fullfile(here, 'paper_sections');
out  = fullfile(here, 'AUSPAC_WORKING_PAPER.md');

% (filename, Part-divider-to-emit-before-it or '' for none)
order = {
    '00-abstract.md',                        ''
    '01-introduction.md',                    'Part I \x2014 Framework'
    '02-at-a-glance.md',                     ''
    '03-methodology.md',                     ''
    '04-potential-supply.md',                'Part II \x2014 The real economy: supply'
    '05-labour-supply.md',                   ''
    '06-consumption.md',                     'Part III \x2014 Domestic demand'
    '07-housing.md',                         ''
    '08-business-investment.md',             ''
    '09-prices-deflators.md',                'Part IV \x2014 Prices, wages, and the nominal block'
    '10-trade.md',                           'Part V \x2014 The open economy and commodities'
    '11-fx-commodity-currency.md',           ''
    '12-commodity-diagnosis.md',             ''
    '13-monetary-policy.md',                 'Part VI \x2014 Policy and financial markets'
    '14-government-fiscal.md',               ''
    '15-financial-markets.md',               ''
    '16-identities-neutrality.md',           'Part VII \x2014 System properties'
    '17-model-properties.md',                ''
    '18-au-specific-comparison.md',          ''
    '19-conclusion.md',                      ''
    '20-appendix-A-variables.md',            'Appendices'
    '21-appendix-B-shocks.md',               ''
    '22-appendix-C-neutrality.md',           ''
    '23-appendix-D-hvectors.md',             ''
    '24-appendix-E-parameters.md',           ''
    '25-appendix-F-identification.md',       ''
    '26-appendix-G-businv-pac-rejection.md', ''
    '27-appendix-H-methodology-evolution.md',''
    '28-references.md',                      ''
};

% Convert the \x2014 escapes (em dash) to the actual UTF-8 character so the
% source above is ASCII-safe; the emitted file uses the real em dash.
for k = 1:size(order,1)
    order{k,2} = strrep(order{k,2}, '\x2014', char(8212));
end

todaystr = char(datetime('today','Format','yyyy-MM-dd'));

parts = {};
parts{end+1} = ['<!-- AUSPAC_WORKING_PAPER.md ' char(8212) ' assembled from paper_sections/ by assemble_paper.py ' ...
    'on ' todaystr '. Do NOT hand-edit; edit the section files. -->' char(10)];

missing = {};
nsect = size(order,1);
for i = 1:nsect
    fn  = order{i,1};
    div = order{i,2};
    path = fullfile(sect, fn);
    if exist(path, 'file') ~= 2
        missing{end+1} = fn; %#ok<AGROW>
        continue
    end
    if ~isempty(div)
        parts{end+1} = divider(div); %#ok<AGROW>
    end
    content = read_utf8(path);
    parts{end+1} = [py_rstrip(content) char(10)]; %#ok<AGROW>
end

body = strjoin(parts, char(10));
body = [body char(10)];

write_utf8(out, body);

nlines = numel(strfind(body, char(10)));
fprintf('wrote %s  (%d lines, %d/%d sections)\n', out, nlines, nsect-numel(missing), nsect);
if ~isempty(missing)
    fprintf('MISSING SECTIONS: %s\n', strjoin(missing, ', '));
end
end

% -------------------------------------------------------------------------
function s = divider(title)
% Pandoc-safe Part divider: page break (raw LaTeX) + a centred bold rule line.
LF = char(10);
s = [LF '`\clearpage`{=latex}' LF LF ...
     '------' LF LF ...
     '**' title '**' LF LF ...
     '------' LF];
end

% -------------------------------------------------------------------------
function txt = read_utf8(path)
fid = fopen(path, 'r', 'n', 'UTF-8');
if fid < 0
    error('Cannot open %s', path);
end
txt = fread(fid, [1 Inf], '*char', 'n');
fclose(fid);
% Normalise: strip any BOM and CR to mirror Python text-mode UTF-8 read on LF files.
if ~isempty(txt) && double(txt(1)) == 65279
    txt(1) = [];
end
txt = strrep(txt, char(13), '');
end

% -------------------------------------------------------------------------
function write_utf8(path, txt)
fid = fopen(path, 'w', 'n', 'UTF-8');
if fid < 0
    error('Cannot write %s', path);
end
% Write raw bytes (UTF-8 encoded) without any newline translation.
bytes = unicode2native(txt, 'UTF-8');
fwrite(fid, bytes, 'uint8');
fclose(fid);
end

% -------------------------------------------------------------------------
function s = py_rstrip(s)
% Replicate Python str.rstrip() with no args: strip trailing whitespace
% (space, tab, LF, CR, form-feed, vertical-tab).
ws = [char(32) char(9) char(10) char(13) char(12) char(11)];
idx = numel(s);
while idx >= 1 && any(s(idx) == ws)
    idx = idx - 1;
end
s = s(1:idx);
end
