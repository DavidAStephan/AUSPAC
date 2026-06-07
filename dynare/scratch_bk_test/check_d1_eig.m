addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac_d1.mod
ev = oo_.dr.eigval;
m  = abs(ev);
[s,ix] = sort(m,'descend');
fprintf('\n===== D1 eigenvalue moduli near and above 1 =====\n');
sel = s > 0.999;
ssel = s(sel);
for k=1:numel(ssel)
    fprintf('  |eig|=%.10f\n', ssel(k));
end
fprintf('count |.|>1+1e-9   : %d\n', sum(m>1+1e-9));
fprintf('count |.|>1+1e-6   : %d\n', sum(m>1+1e-6));
fprintf('count |.|>1.001    : %d\n', sum(m>1.001));
fprintf('count |.|>1.01     : %d\n', sum(m>1.01));
fprintf('count |.|in[0.9999,1.0001]: %d\n', sum(m>=0.9999 & m<=1.0001));
fprintf('edim=%d\n', oo_.dr.edim);
fprintf('=================================================\n');
