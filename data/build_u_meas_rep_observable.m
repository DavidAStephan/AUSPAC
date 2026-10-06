%% build_u_meas_rep_observable.m
% S2 implementation, register item 4.7 (research/open project issues.md).
% Appends the 11th residual-replay observable -- u_meas_rep, the model's measured-unemployment
% counterpart -- to the EXISTING archive/estimation_data.mat / estimation_meta.mat.
%
% NON-DESTRUCTIVE BY DESIGN (S2_design_verification.md S5.1 / required correction 2): the
% on-disk estimation_data.mat is 132 obs, 1993Q2-2026Q1. Re-running
% data/prepare_estimation_data.m would silently roll the panel back to 127 obs / 2024Q4.
%
% CAUSE CORRECTED 2026-07-28. This note used to say "dataset.csv is gone" and that the panel
% was not reproducible. Both are now false and the first misdirects:
%   * dataset.csv IS on disk (19,312 bytes, 132 rows) -- restored from 7995ce7^ at some point.
%     prepare_estimation_data.m reads it fine and reports "dataset.csv: 132 obs".
%   * The binder is dy_bar_gap from data/trend_series.mat, which carries only 128 valid obs
%     while every other series carries 131-132. That is what caps the common sample at 127.
%   * The panel IS reproducible -- via MANUAL mode, per VINTAGE_REFRESH_2026Q1_2026-07-24.md:
%         matlab -batch "cd data; build_from_manual"     -> 132 obs, 1993Q2-2026Q1
%     followed by this script for the 11th observable. Verified end-to-end 2026-07-28 after the
%     .mat files were accidentally deleted; the bit-identity assert below passed on all ten
%     original fields. This script therefore LOADS the existing 10-observable file,
% computes u_meas_rep independently from get_series('A84423050A') (doctrine-compliant ABS
% read), appends it as an 11th field, and asserts the original ten fields are bit-identical
% before/after the append.
%
% u_meas_rep = ABS 6202 A84423050A (SA unemployment rate, already quarterly in
% data/model_data_quarterly.csv) minus a full-history two-sided HP(lambda=1e5) NAIRU trend
% (slow-NAIRU proxy, consistent with rho_ustar=0.97; see S2_design_u_gap_oos.md S2.1).
% Units: pp (percent class), matching the model's u_meas_rep = 100*(-ln_n_level+lfp_gap).
% NOT demeaned: it is already a gap around a slow trend (in-sample mean ~+0.02pp) -- see
% S2_design_verification.md required correction 8.
%
% Also saves archive/nairu_bar.mat (full-history {ud, nairu_bar}) for downstream forecast
% scripts that need the trend at the ragged edge (S2 design S3.2, corrected per S5.2).
clear; clc;
here = fileparts(mfilename('fullpath'));
if isempty(here), here = pwd; end
projectdir = fullfile(here, '..');
dynaredir  = fullfile(projectdir, 'archive');
addpath(here);

fprintf('=== build_u_meas_rep_observable (S2, register 4.7) ===\n\n');

%% Load the EXISTING estimation data (non-destructive: read-only snapshot for the assert)
ed_path = fullfile(dynaredir, 'estimation_data.mat');
em_path = fullfile(dynaredir, 'estimation_meta.mat');
assert(isfile(ed_path) && isfile(em_path), ...
    'build_u_meas_rep_observable:missing_base', ...
    'estimation_data.mat / estimation_meta.mat not found at %s -- nothing to append to.', dynaredir);

D_before = load(ed_path);
M_before = load(em_path);
orig_vars = fieldnames(D_before);
n0 = numel(D_before.(orig_vars{1}));
fprintf('Existing estimation_data.mat: %d fields (%s), %d obs each\n', ...
    numel(orig_vars), strjoin(orig_vars', ', '), n0);
fprintf('Existing sample: %s to %s (nObs=%d)\n\n', ...
    datestr(M_before.meta.sample_start), datestr(M_before.meta.sample_end), M_before.meta.nObs);

%% Pull ABS 6202 SA unemployment rate (already quarterly, doctrine-compliant read)
[dt, v] = get_series('A84423050A');
fprintf('get_series(A84423050A): %d obs, %s to %s (last valid = %s)\n', ...
    numel(dt), datestr(dt(1)), datestr(dt(end)), datestr(dt(find(~isnan(v), 1, 'last'))));

%% Slow HP(lambda=1e5) NAIRU trend, full available history (not re-fitted per-origin)
nairu_bar_full = hp_trend_loc(v, 1e5);
u_obs_full = v - nairu_bar_full;

%% Align onto the EXISTING sample window (meta.sample_start .. nObs quarters)
d0 = M_before.meta.sample_start;
nObs = M_before.meta.nObs;
sample_dates = d0 + calquarters(0:nObs-1);
assert(sample_dates(end) == M_before.meta.sample_end, ...
    'build_u_meas_rep_observable:date_mismatch', ...
    'sample_start + (nObs-1) quarters does not land on sample_end -- meta is inconsistent.');

u_meas_rep = nan(nObs, 1);
for i = 1:nObs
    m = find(year(dt) == year(sample_dates(i)) & quarter(dt) == quarter(sample_dates(i)), 1);
    if ~isempty(m), u_meas_rep(i) = u_obs_full(m); end
end
assert(~any(isnan(u_meas_rep)), 'build_u_meas_rep_observable:nan_in_sample', ...
    'u_meas_rep observable has NaNs in-sample (%d of %d).', sum(isnan(u_meas_rep)), nObs);

[mx, mxi] = max(u_meas_rep);
fprintf('\nu_meas_rep (pp, NOT demeaned): n=%d mean=%.4f sd=%.4f min=%.4f max=%.4f at %s\n', ...
    nObs, mean(u_meas_rep), std(u_meas_rep), min(u_meas_rep), mx, datestr(sample_dates(mxi)));
fprintf('first (%s) = %.4f   last (%s) = %.4f\n\n', ...
    datestr(sample_dates(1)), u_meas_rep(1), datestr(sample_dates(end)), u_meas_rep(end));

%% Append the field and save (11 fields total) -- original 10 written back unchanged
S = D_before;
S.u_meas_rep = u_meas_rep;
save(ed_path, '-struct', 'S');

%% Hard assert: original ten fields are bit-identical before/after the append
D_after = load(ed_path);
for k = 1:numel(orig_vars)
    ok = isequal(D_before.(orig_vars{k}), D_after.(orig_vars{k}));
    assert(ok, 'build_u_meas_rep_observable:mutated_field', ...
        'FIELD %s CHANGED BY THE APPEND -- ABORT (non-destructive contract violated).', orig_vars{k});
end
fprintf('Bit-identical check PASSED for all %d original fields.\n', numel(orig_vars));
assert(isequal(D_after.u_meas_rep, u_meas_rep), 'u_meas_rep did not round-trip through save/load.');

%% Update meta (varnames + provenance note), save
meta = M_before.meta;
meta.varnames{end+1} = 'u_meas_rep';
meta.u_meas_rep_note = ['ABS 6202 A84423050A SA u-rate minus full-history two-sided HP(lambda=1e5) ' ...
    'NAIRU trend, pp; NOT demeaned (already a gap, in-sample mean ~+0.02pp); appended ' ...
    'non-destructively 2026-07-25, S2 register 4.7 -- see research/model_build/ll_production/stages012_2026-07-25/'];
save(em_path, 'meta');
fprintf('meta.varnames now: %s\n', strjoin(meta.varnames, ', '));

%% Save the trend object for downstream forecast scripts (design S2 step 2)
ud = dt; nairu_bar = nairu_bar_full; %#ok<NASGU>
save(fullfile(dynaredir, 'nairu_bar.mat'), 'ud', 'nairu_bar');
fprintf('\nSaved u_meas_rep to %s (now %d fields).\n', ed_path, numel(orig_vars) + 1);
fprintf('Saved full-history NAIRU trend to %s.\n', fullfile(dynaredir, 'nairu_bar.mat'));
fprintf('\n=== build_u_meas_rep_observable complete ===\n');

%% ------------------------------------------------------------------------------------------
function trend = hp_trend_loc(y, lambda)
%HP_TREND_LOC  Standard two-sided HP (Hodrick-Prescott) filter. Verbatim copy of the local
% hp_trend() in data/compute_trend_objects.m (line 308) -- kept local here so this script has
% no dependency ordering on that file. HP-filters only the contiguous non-NaN range bounded
% by the first and last valid observations; interior gaps are linearly interpolated; no
% extrapolation outside that range.
    y = y(:);
    n = length(y);
    trend = nan(n, 1);
    valid_idx = find(~isnan(y));
    if length(valid_idx) < 4, return; end

    i_lo = valid_idx(1);
    i_hi = valid_idx(end);
    span = i_lo:i_hi;
    y_span = y(span);

    nanmask_span = isnan(y_span);
    if any(nanmask_span)
        idx = find(~nanmask_span);
        y_span = interp1(idx, y_span(idx), 1:length(y_span), 'linear')';
    end

    n_span = length(y_span);
    e = ones(n_span, 1);
    D2 = spdiags([e, -2*e, e], 0:2, n_span-2, n_span);
    A = speye(n_span) + lambda * (D2' * D2);
    trend(span) = A \ y_span;
end
