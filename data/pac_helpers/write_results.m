function write_results(target, lines)
%WRITE_RESULTS  Write pre-formatted result lines to a results_*.txt file + echo.
%   write_results(path, lines)  opens path, writes each line, closes.
%   write_results(fid,  lines)  writes to an already-open fid (no close).
%   lines is a cellstr (or a string array / single char). Each port formats its
%   own lines with the SAME fprintf field widths as the committed results file so
%   the regression diff sees only numeric changes. No .mat output is produced
%   (no Python estimator writes .mat).
if ischar(target) || (isstring(target) && isscalar(target))
    fid = fopen(target, 'w');
    assert(fid > 0, 'write_results: cannot open %s', char(target));
    doclose = true;
else
    fid = target; doclose = false;
end
if ischar(lines) || isstring(lines), lines = cellstr(lines); end
for i = 1:numel(lines)
    fprintf(fid, '%s\n', lines{i});
    fprintf('%s\n', lines{i});
end
if doclose, fclose(fid); end
end
