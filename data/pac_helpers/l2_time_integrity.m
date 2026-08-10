function report = l2_time_integrity(L2, varargin)
%L2_TIME_INTEGRITY  Refuse to estimate on a time-scrambled or displaced l2_data_layer.
%
%   l2_time_integrity(L2)                 check every registered series L2 carries
%   l2_time_integrity(L2, {'piQ','u_hat'})  check a named subset
%   r = l2_time_integrity(..., 'assert', false)   report only, do not error
%
%   L2 is the struct returned by load('data/l2_data_layer*.mat'); it must carry `dates`.
%
% WHY THIS EXISTS. On 2026-08-09 `data/l2_data_layer.mat` was found with `piQ` TIME-SCRAMBLED
% (right distribution, no time ordering, corr 0.02 against the ABS source) and `u_hat` two
% quarters out of step. Fifteen estimators read that layer and nothing noticed, because a
% DESTROYED REGRESSOR READS LIKE A WEAK CHANNEL rather than like an error -- the coefficient
% simply comes back near zero with a small t, which is an ordinary-looking result. The guard was
% written into estimate_esat_bvar.m on 2026-08-10 and is lifted here so every L2 consumer can
% refuse the same vintage with one line.
%
% TWO LEGS, because the layer has two kinds of series.
%   (1) CROSS-REFERENCE, for series with an independently dated counterpart in dataset.csv.
%       Cross-correlate over shifts -4..+4: the shift-0 correlation must clear a floor AND the
%       peak must sit within +-1 quarter. Both legs discriminate hard against the actual defect
%       -- a randomly permuted piQ scores 0.02 at shift 0 against 0.428 repaired, and its peak
%       wanders off zero; a 2-quarter-displaced u_hat peaks at +-2.
%   (2) SMOOTHNESS, for trend-class series that have NO usable counterpart (y_tilde, y_bar,
%       c_star, ...). A cross-reference cannot be built for these, but scrambling destroys their
%       defining property: an HP trend has first-order autocorrelation ~0.99 and a permutation of
%       it has ~0. This leg is what would catch a scramble in a series leg (1) cannot see.
%
% ⚠ THE COMPARATOR MUST BE THE RIGHT OBJECT. While building this registry, `y_tilde` was tested
% against `au_ygap` and scored corr@0 = 0.026 with its peak at shift -4 -- a textbook scramble
% signature. It is not scrambled (ac1 = 0.994). `y_tilde` is the HP trend of GDP GROWTH and
% `au_ygap` is an output-gap LEVEL; they are simply different objects. This is the same trap that
% produced two false conclusions during the 2026-08-10 adjudication. Do not add a registry entry
% without checking that the two series are the same object, and do not read a low correlation as
% a defect until you have.
%
% Floors below are MEASURED on the repaired layer (2026-08-11), not guessed, and are set with
% margin beneath the measured value. Measurements are recorded next to each entry.

    p = inputParser;
    p.addOptional('which', {}, @(x) iscell(x) || ischar(x) || isstring(x));
    p.addParameter('assert', true, @islogical);
    p.addParameter('verbose', true, @islogical);
    p.parse(varargin{:});
    want = p.Results.which;
    if ischar(want) || isstring(want), want = cellstr(want); end
    do_assert = p.Results.assert;

    assert(isstruct(L2) && isfield(L2, 'dates'), ...
        'l2_time_integrity: pass the loaded l2_data_layer struct (it must carry `dates`).');

    % --- registry ------------------------------------------------------------------------
    % {L2 field, dataset.csv column, floor on |corr| at shift 0, measured |corr| on the repaired layer}
    XREF = {
      'piQ',         'au_pi',        0.25, 0.428
      'u_hat',       'au_ygap',      0.40, 0.625
      'i_au_trend',  'au_irate_bar', 0.90, 0.999
    };
    % {L2 field, floor on ac(1), measured ac(1) on the repaired layer}
    SMOOTH = {
      'y_tilde',      0.80, 0.994
      'y_bar',        0.80, 1.000
      'c_star',       0.80, 1.000
      'df',           0.80, 0.997
      'pi_Q_bar',     0.80, 0.996
      'pi_Q_star',    0.80, 0.995
      'pi_au_trend',  0.80, 0.995
      'Delta_e',      0.80, 0.998
      'Delta_df_bar', 0.80, 0.998
    };

    % .../AUSPAC/data/pac_helpers/l2_time_integrity.m -> .../AUSPAC (self-locating, survives moves)
    projectdir = fileparts(fileparts(fileparts(mfilename('fullpath'))));
    base = readtable(fullfile(projectdir, 'dataset.csv'));
    qk   = @(d) year(d)*4 + quarter(d);
    kL2  = qk(L2.dates(:));
    kB   = qk(base.date);

    report = struct('name', {}, 'test', {}, 'stat', {}, 'shift', {}, 'floor', {}, 'ok', {});
    fails  = {};

    for i = 1:size(XREF,1)
        nm = XREF{i,1};
        if ~isfield(L2, nm), continue; end
        if ~isempty(want) && ~any(strcmp(want, nm)), continue; end
        ref = local_align(kB, base.(XREF{i,2}), kL2);
        [c0, best, bshift] = local_xcorr(L2.(nm)(:), ref);
        ok = ~isnan(c0) && abs(c0) >= XREF{i,3} && abs(bshift) <= 1;
        if p.Results.verbose
            fprintf('L2 integrity  %-14s vs %-16s : corr@0 %+0.3f (floor %.2f), peak %.3f at shift %+d  [%s]\n', ...
                nm, XREF{i,2}, c0, XREF{i,3}, best, bshift, local_tf(ok));
        end
        report(end+1) = struct('name', nm, 'test', 'xref', 'stat', c0, 'shift', bshift, 'floor', XREF{i,3}, 'ok', ok); %#ok<AGROW>
        if ~ok
            if isnan(c0) || abs(c0) < XREF{i,3}
                fails{end+1} = sprintf(['%s: |corr| at shift 0 is %.3f, below the %.2f floor against %s. ' ...
                    'This is the SCRAMBLE signature (right distribution, no time ordering).'], ...
                    nm, abs(c0), XREF{i,3}, XREF{i,2}); %#ok<AGROW>
            else
                fails{end+1} = sprintf(['%s: peak correlation against %s sits at shift %+d quarters, not 0. ' ...
                    'This is the DISPLACEMENT signature.'], nm, XREF{i,2}, bshift); %#ok<AGROW>
            end
        end
    end

    for i = 1:size(SMOOTH,1)
        nm = SMOOTH{i,1};
        if ~isfield(L2, nm), continue; end
        if ~isempty(want) && ~any(strcmp(want, nm)), continue; end
        v = L2.(nm)(:); v = v(~isnan(v));
        if numel(v) < 40 || std(v) == 0, continue; end
        a1 = corr(v(1:end-1), v(2:end));
        ok = a1 >= SMOOTH{i,2};
        if p.Results.verbose
            fprintf('L2 integrity  %-14s smoothness       : ac(1) %+0.3f (floor %.2f)%*s[%s]\n', ...
                nm, a1, SMOOTH{i,2}, 26, '', local_tf(ok));
        end
        report(end+1) = struct('name', nm, 'test', 'smooth', 'stat', a1, 'shift', 0, 'floor', SMOOTH{i,2}, 'ok', ok); %#ok<AGROW>
        if ~ok
            fails{end+1} = sprintf(['%s: first-order autocorrelation is %.3f, below the %.2f floor. This is a ' ...
                'TREND-CLASS series -- a scrambled trend loses its autocorrelation while keeping its ' ...
                'distribution, so this is the scramble signature for a series with no external reference.'], ...
                nm, a1, SMOOTH{i,2}); %#ok<AGROW>
        end
    end

    if do_assert && ~isempty(fails)
        error('l2_time_integrity:failed', ...
            ['l2_data_layer FAILS the time-integrity guard -- do NOT estimate on this vintage, and do NOT ' ...
             'transcribe anything minted on it.\n  %s\nRegenerate the layer (data/prepare_l2_data.m) first. ' ...
             'See the 2026-08-09 scramble (register §1.-30) for what a silent version of this costs.'], ...
            strjoin(fails, '\n  '));
    end
end

% -------------------------------------------------------------------------------------------
function v = local_align(kin, vin, kout)
    v = nan(numel(kout),1);
    for ii = 1:numel(kout)
        m = find(kin == kout(ii), 1);
        if ~isempty(m), v(ii) = vin(m); end
    end
end

function [c0, best, bshift] = local_xcorr(x, ref)
    best = -1; bshift = NaN; c0 = NaN;
    for s = -4:4
        a = x; b = ref;
        if s > 0,     a = a(1+s:end); b = b(1:end-s);
        elseif s < 0, a = a(1:end+s); b = b(1-s:end);
        end
        o = ~isnan(a) & ~isnan(b);
        if sum(o) < 20 || std(a(o)) == 0 || std(b(o)) == 0, continue; end
        c = corr(a(o), b(o));
        if s == 0, c0 = c; end
        if abs(c) > best, best = abs(c); bshift = s; end
    end
end

function s = local_tf(ok), if ok, s = 'ok'; else, s = 'FAIL'; end, end
