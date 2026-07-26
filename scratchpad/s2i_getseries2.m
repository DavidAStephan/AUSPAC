addpath('/Users/davidstephan/Documents/AUSPAC/data');
[dt,v] = get_series('A84423050A');
fprintf('n=%d first=%s last=%s\n', numel(dt), datestr(dt(1)), datestr(dt(end)));
for i=numel(dt)-8:numel(dt)
  fprintf('%s  %.4f\n', datestr(dt(i)), v(i));
end
% also try quarterly file directly
[dtq,vq] = get_series('A84423050A','Q');
fprintf('Q series n=%d first=%s last=%s\n', numel(dtq), datestr(dtq(1)), datestr(dtq(end)));
for i=numel(dtq)-8:numel(dtq)
  fprintf('%s  %.4f\n', datestr(dtq(i)), vq(i));
end
