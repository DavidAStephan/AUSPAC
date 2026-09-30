function patch_hpac(varargin)
%PATCH_HPAC Splice regenerated h_pac vectors into au_pac.mod (audit H1).
%
%   MATLAB port of archive/aux/patch_hpac.py.
%
%   Reads each aux_*/model/pac-expectations/pac_*-parameters.inc produced by
%   regen_hpac.m, then rewrites the matching `h_pac_* = <value>;` assignment
%   lines in ../au_pac.mod in place. Asserts the parameter-name sets match
%   exactly (companion composition must be unchanged) and prints an old->new
%   change table.
%
%   Defaults to a DRY RUN: prints the proposed old->new change table but does
%   NOT modify au_pac.mod. Pass '--write' to actually apply the edits:
%
%       patch_hpac            % dry run (default)
%       patch_hpac --write    % apply edits to au_pac.mod

    do_write = false;
    for k = 1:numel(varargin)
        if strcmp(varargin{k}, '--write')
            do_write = true;
        else
            error('patch_hpac:badarg', 'unknown argument: %s', varargin{k});
        end
    end

    HERE = fileparts(mfilename('fullpath'));
    MOD  = fullfile(fileparts(HERE), 'au_pac.mod');

    % 2026-07-04 (industry-PAC audit T2): pac_ib_m added -- the mining h-vector was hand-maintained
    % outside this guard (regen_hpac runs its aux but the splice was manual; silent-drift hazard).
    blocks_aux = {'aux_consumption', 'aux_housing_inv', 'aux_employment_nm', ...
                  'aux_business_inv_nm', 'aux_pQ_nm', 'aux_business_inv_m'};
    blocks_pac = {'pac_c', 'pac_ih', 'pac_n_nm', 'pac_ib_nm', 'pac_pQ_nm', 'pac_ib_m'};

    % Matches "h_pac_<name> = <value>;" with value chars [-+0-9.eE].
    ASSIGN = '^(h_pac_\w+)\s*=\s*([-+0-9.eE]+);';

    % --- gather new values from the regenerated .inc files ---
    new_keys = {};
    new_vals = {};
    for b = 1:numel(blocks_aux)
        aux = blocks_aux{b};
        pac = blocks_pac{b};
        inc = fullfile(HERE, aux, 'model', 'pac-expectations', ...
                       [pac '-parameters.inc']);
        if exist(inc, 'file') ~= 2
            error('patch_hpac:missinginc', ...
                  'missing %s -- run regen_hpac.m first', inc);
        end
        inc_lines = read_lines(inc);
        for i = 1:numel(inc_lines)
            tok = regexp(strtrim(inc_lines{i}), ASSIGN, 'tokens', 'once');
            if ~isempty(tok)
                [new_keys, new_vals] = setkv(new_keys, new_vals, tok{1}, tok{2});
            end
        end
    end

    % --- read au_pac.mod and compute the patched lines ---
    lines = read_lines(MOD);
    old_keys = {};
    old_vals = {};
    patched = 0;
    for i = 1:numel(lines)
        tok = regexp(lines{i}, ASSIGN, 'tokens', 'once');
        if ~isempty(tok)
            name = tok{1};
            idx = find(strcmp(new_keys, name), 1);
            if ~isempty(idx)
                [old_keys, old_vals] = setkv(old_keys, old_vals, name, tok{2});
                % PRESERVE ANY TRAILING COMMENT. This line rewrites the whole assignment, so
                % a `// ...` after the `;` used to be silently dropped. Two h_pac lines carry
                % one (h_pac_c_constant, h_pac_ih_constant), so check_tier3_sync's Leg A --
                % which is a RAW git diff -- reported FAIL on a comment-only difference while
                % every value was bit-identical. Found 2026-08-05, the first time Leg A had
                % been run since those comments were added. A gate that cries wolf on a model
                % that is in sync is worse than no gate, and the raw diff is the strongest
                % form of the test, so the writer is fixed rather than the comparison relaxed.
                trail = regexp(lines{i}, ';(\s*//.*)$', 'tokens', 'once');
                if isempty(trail), tc = ''; else, tc = trail{1}; end
                lines{i} = sprintf('%s = %s;%s', name, new_vals{idx}, tc);
                patched = patched + 1;
            end
        end
    end

    % --- assertion: every regenerated param must exist in au_pac.mod ---
    missing_in_mod = sort(setdiff(new_keys, old_keys));
    if ~isempty(missing_in_mod)
        error('patch_hpac:companionchanged', ...
              'regen produced params absent from au_pac.mod (companion changed?): %s', ...
              strjoin(missing_in_mod, ', '));
    end

    % --- report ---
    fprintf('patched %d/%d h_pac parameters in au_pac.mod\n', ...
            patched, numel(new_keys));
    fprintf('%-46s %20s %20s %9s\n', 'parameter', 'old', 'new', 'rel.chg');
    for kk = sort(old_keys)
        k = kk{1};
        o = str2double(old_vals{strcmp(old_keys, k)});
        n = str2double(new_vals{strcmp(new_keys, k)});
        if o == 0
            rel = 'n/a';
        else
            rel = sprintf('%+8.1f%%', (n - o) / abs(o) * 100);
        end
        if o ~= n
            fprintf('%-46s %+20.13f %+20.13f %9s\n', k, o, n, rel);
        end
    end

    if do_write
        write_lines(MOD, lines);
        fprintf('au_pac.mod updated.\n');
    else
        fprintf('DRY RUN -- au_pac.mod not modified (pass --write to apply).\n');
    end
end

% ------------------------------------------------------------------ helpers

function lines = read_lines(fname)
    % Read a file and split on "\n", mirroring Python's text.split("\n").
    fid = fopen(fname, 'r', 'n', 'UTF-8');
    if fid < 0
        error('patch_hpac:open', 'cannot open %s', fname);
    end
    raw = fread(fid, '*char')';
    fclose(fid);
    raw = strrep(raw, sprintf('\r\n'), sprintf('\n'));
    lines = strsplit(raw, sprintf('\n'), 'CollapseDelimiters', false);
end

function write_lines(fname, lines)
    % Join on "\n" and write, mirroring MOD.write_text("\n".join(lines)).
    fid = fopen(fname, 'w', 'n', 'UTF-8');
    if fid < 0
        error('patch_hpac:open', 'cannot write %s', fname);
    end
    fwrite(fid, strjoin(lines, sprintf('\n')), 'char');
    fclose(fid);
end

function [keys, vals] = setkv(keys, vals, key, val)
    % dict-style upsert preserving Python's "last write wins" semantics.
    idx = find(strcmp(keys, key), 1);
    if isempty(idx)
        keys{end+1} = key;
        vals{end+1} = val;
    else
        vals{idx} = val;
    end
end
