addpath('/Users/davidstephan/Documents/AUSPAC/data');
[dt,v] = get_series('A84423050A');
fprintf('n=%d first=%s last=%s\n', numel(dt), datestr(dt(1)), datestr(dt(end)));
disp([dt(end-6:end) v(end-6:end)]);
