function auspac_cut_guard(matfile)
% auspac_cut_guard -- E1 of the forecast evaluation (register §1.-715): with AUSPAC_DATA_END set, ERROR if any series in the dseries
% database MATFILE holds a finite value dated after the cut-off. No-op when the variable is unset. Called by run_pilot.m on
% dbase.mat and dbase_updated.mat before the joint model is built, and again by the evaluation harness before it launches.
[k0, lab] = auspac_data_end();
if ~isfinite(k0), return, end
db = dseries(matfile);
dk = arrayfun(@(i) str2double(regexp(char(db.dates(i)), '^\d{4}', 'match', 'once'))*4 + ...
              str2double(regexp(char(db.dates(i)), '(?<=Q)\d', 'match', 'once')) - 1, (1:db.nobs)');
late = dk > k0;
bad = {};
if any(late)
    X = db.data(late, :); bad = db.name(any(isfinite(X), 1));
end
assert(isempty(bad), 'auspac_cut_guard: %s holds data after AUSPAC_DATA_END=%s in %d series (first: %s)', ...
       matfile, lab, numel(bad), strjoin(bad(1:min(5, end)), ', '));
fprintf('auspac_cut_guard: %s -- %d series, last dated quarter %s, nothing after AUSPAC_DATA_END=%s : PASS\n', ...
        matfile, db.vobs, char(db.dates(end)), lab);
end
