function patch_pv(varargin)
%PATCH_PV  Splice regenerated pv_* belief-VAR h-vectors into au_pac.mod.
%
%   MATLAB port of archive/aux/patch_pv.py.
%
%   Companion to patch_hpac (which handles the h_pac_* PAC blocks). Reads the
%   five `pv_X = <RHS>;` assignment lines from pv_var_hvectors.txt (produced by
%   build_pv_var.m) and rewrites the matching VAR-branch literal lines in
%   ../au_pac.mod, preserving each line's indentation and trailing comment.
%
%   The VAR-branch literal is the assignment whose RHS begins with a signed
%   numeric coefficient (e.g. `+0.06...` or `-1.000...`); the forward-jumper
%   branch (`pv_X = (1 - beta...)*... + beta*pv_X(+1);`) starts with `(` and is
%   left alone.
%
%   Usage:
%       patch_pv           % DRY-RUN (default): print proposed edits, no write
%       patch_pv --write   % apply the edits to au_pac.mod in place
%
%   After running with --write, check_belief_sync.m Tier 2 must reproduce
%   (max|Delta|<1e-9).

    do_write = false;
    for k = 1:numel(varargin)
        a = varargin{k};
        if strcmp(a, '--write')
            do_write = true;
        else
            error('patch_pv:badarg', 'unknown argument: %s', a);
        end
    end

    HERE = fileparts(mfilename('fullpath'));
    MOD  = fullfile(fileparts(HERE), 'au_pac.mod');
    TXT  = fullfile(HERE, 'pv_var_hvectors.txt');

    OBJS = {'pv_yh', 'pv_u_gap', 'pv_i', 'pv_i_uip', 'pv_r_lh_gap'};

    if exist(TXT, 'file') ~= 2
        error('patch_pv:missingtxt', 'missing %s -- run build_pv_var.m first', TXT);
    end

    % generated-file line: `pv_X = <RHS>;`  (no indent, no trailing comment)
    % Python: ^(pv_\w+)\s*=\s*(.+?);\s*$   (non-greedy, applied to stripped line)
    GEN = '^(pv_\w+)\s*=\s*(.+?);\s*$';

    new_rhs = containers.Map('KeyType', 'char', 'ValueType', 'char');
    txt_lines = read_lines(TXT);
    for i = 1:numel(txt_lines)
        line = strip_ws(txt_lines{i});   % Python: line.strip()
        tok = regexp(line, GEN, 'tokens', 'once');
        if ~isempty(tok)
            nm = tok{1};
            if any(strcmp(nm, OBJS))
                new_rhs(nm) = strip_ws(tok{2});   % Python: m.group(2).strip()
            end
        end
    end

    missing = OBJS(~cellfun(@(o) isKey(new_rhs, o), OBJS));
    if ~isempty(missing)
        error('patch_pv:missingobjs', 'pv_var_hvectors.txt missing objects: %s', ...
              strjoin(missing, ', '));
    end

    % Read au_pac.mod preserving line structure. Python does:
    %   MOD.read_text().split("\n")   -> split on "\n"; a trailing "\n" yields a
    %   final empty element which is joined back with "\n".
    mod_text = fileread(MOD);
    lines = split_keep(mod_text, sprintf('\n'));

    patched_line = containers.Map('KeyType', 'char', 'ValueType', 'double');
    patched_chg  = containers.Map('KeyType', 'char', 'ValueType', 'logical');

    for oi = 1:numel(OBJS)
        o = OBJS{oi};
        % au_pac.mod VAR-branch literal:
        %   ^(\s*)NAME\s*=\s*([+\-]\d.*?);(\s*//.*)?$
        pat = ['^(\s*)' regexptranslate('escape', o) '\s*=\s*([+\-]\d.*?);(\s*//.*)?$'];

        hits = [];
        for i = 1:numel(lines)
            if ~isempty(regexp(lines{i}, pat, 'once'))
                hits(end+1) = i; %#ok<AGROW>
            end
        end

        if isempty(hits)
            error('patch_pv:nolit', 'no VAR-branch literal line found for %s in au_pac.mod', o);
        end
        if numel(hits) > 1
            error('patch_pv:ambiguous', 'ambiguous: %d VAR-branch literal lines for %s (lines %s)', ...
                  numel(hits), o, mat2str(hits));
        end

        i = hits(1);
        tok = regexp(lines{i}, pat, 'tokens', 'once');
        indent = tok{1};
        if numel(tok) >= 3 && ~isempty(tok{3})
            comment = tok{3};
        else
            comment = '';
        end
        old = lines{i};
        lines{i} = [indent o ' = ' new_rhs(o) ';' comment];
        patched_line(o) = i;                 % 1-based line number
        patched_chg(o)  = ~strcmp(old, lines{i});
    end

    if do_write
        fid = fopen(MOD, 'w');
        if fid < 0
            error('patch_pv:writefail', 'could not open %s for writing', MOD);
        end
        fwrite(fid, strjoin(lines, sprintf('\n')), 'char');
        fclose(fid);
    end

    if do_write
        fprintf('patched %d pv_* literals in au_pac.mod\n', patched_line.Count);
    else
        fprintf('[DRY-RUN] would patch %d pv_* literals in au_pac.mod (use --write to apply)\n', ...
                patched_line.Count);
    end
    for oi = 1:numel(OBJS)
        o = OBJS{oi};
        ln = patched_line(o);
        if patched_chg(o)
            state = 'CHANGED';
        else
            state = 'unchanged';
        end
        fprintf('  %-14s line %5d  %s\n', o, ln, state);
    end
end

% -------------------------------------------------------------------------
function s = strip_ws(s)
    % Equivalent of Python str.strip() (leading/trailing whitespace).
    s = regexprep(s, '^\s+', '');
    s = regexprep(s, '\s+$', '');
end

% -------------------------------------------------------------------------
function lines = read_lines(path)
    % Equivalent of Python read_text().splitlines(): split on newline
    % boundaries, drop a single trailing newline's empty element.
    txt = fileread(path);
    txt = regexprep(txt, '\r\n', sprintf('\n'));
    txt = regexprep(txt, '\r', sprintf('\n'));
    lines = split_keep(txt, sprintf('\n'));
    if ~isempty(lines) && isempty(lines{end})
        lines(end) = [];   % splitlines() does not yield trailing empty element
    end
end

% -------------------------------------------------------------------------
function parts = split_keep(s, delim)
    % Like Python str.split(delim): keeps empty fields, returns cellstr.
    parts = strsplit(s, delim, 'CollapseDelimiters', false);
    if isempty(parts)
        parts = {''};
    end
end
