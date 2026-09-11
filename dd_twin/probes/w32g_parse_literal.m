function terms = w32g_parse_literal(ft)
% w32g_parse_literal -- parse row 3.2's AU_PV_I_UIP literal out of financial.mod TEXT (ladder row M11).
% A function, not inline in the probe, so the parse can be TESTED on the text alone before a 4-minute
% harness run depends on it -- the probe's first trial aborted inside this parse (every ';' in the rest
% of the file came back from strfind, and the [name='...'] tag itself carries an '=').
% Returns one struct per term: coef, txt, var, var2 (for a contemporaneous difference), lag, mult.
k0 = strfind(ft, '[name=''AU_PV_I_UIP'']');
assert(numel(k0) == 1, 'w32g_parse_literal: literal anchor count %d (want 1)', numel(k0));
eq = regexprep(ft(k0:end), '//[^\n]*', '');
ks = strfind(eq, ';'); assert(~isempty(ks), 'w32g_parse_literal: no ";" after the anchor');
eq = eq(1:ks(1) - 1);
ke = regexp(eq, 'AU_PV_I_UIP\s*=', 'end', 'once');
assert(~isempty(ke), 'w32g_parse_literal: no "AU_PV_I_UIP =" after the anchor');
eq = eq(ke + 1:end);
tm = regexp(eq, '([+-])\s*([0-9.]+)\*(\([^()]*(?:\([^()]*\)[^()]*)*\)|[A-Za-z_]\w*\(-1\))', 'tokens');
terms = struct('coef', {}, 'txt', {}, 'var', {}, 'var2', {}, 'lag', {}, 'mult', {});
for j = 1:numel(tm)
    c = str2double(tm{j}{2}); if tm{j}{1} == '-', c = -c; end
    x = regexprep(tm{j}{3}, '\s', '');
    t = struct('coef', c, 'txt', x, 'var', '', 'var2', '', 'lag', 0, 'mult', 1);
    if ~isempty(regexp(x, '^\(AU_\w+-AU_\w+\)$', 'once'))                 % (A - B), contemporaneous
        v = regexp(x, 'AU_\w+', 'match'); t.var = v{1}; t.var2 = v{2};
    elseif ~isempty(regexp(x, '^\(AU_\w+\(-1\)-\w+\)$', 'once'))           % (A(-1) - constant)
        t.var = regexp(x, 'AU_\w+', 'match', 'once'); t.lag = 1;
    else                                                                   % X(-1), (X(-1)/100), (100*X(-1))
        t.var = regexp(x, 'AU_\w+', 'match', 'once'); t.lag = 1;
        if contains(x, '/100'), t.mult = 1/100; elseif contains(x, '100*'), t.mult = 100; end
    end
    terms(end + 1) = t; %#ok<AGROW>
end
% every character between the terms must be whitespace -- else a term the regex could not read exists
rest = regexprep(eq, '([+-])\s*([0-9.]+)\*(\([^()]*(?:\([^()]*\)[^()]*)*\)|[A-Za-z_]\w*\(-1\))', '');
assert(isempty(strtrim(rest)), 'w32g_parse_literal: unparsed residue in the literal: "%s"', strtrim(rest));
end
