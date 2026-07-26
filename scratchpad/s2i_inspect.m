d = load('estimation_data.mat');
fn = fieldnames(d);
disp(fn);
if isfield(d,'meta')
  disp(d.meta)
end
m = load('estimation_meta.mat');
disp(m)
