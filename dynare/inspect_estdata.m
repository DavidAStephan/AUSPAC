E = load('/Users/davidstephan/Documents/AUSPAC/dynare/estimation_data.mat');
f = fieldnames(E);
fprintf('estimation_data.mat: %d fields\n', numel(f));
for i=1:numel(f)
  v = E.(f{i});
  if isnumeric(v) && isvector(v)
    li = find(~isnan(v),1,'last');
    fprintf('  %-16s n=%-4d mean=%9.3f std=%9.3f last=%9.3f\n', f{i}, numel(v), mean(v,'omitnan'), std(v,'omitnan'), v(li));
  else
    fprintf('  %-16s (non-vector: %s)\n', f{i}, class(v));
  end
end
