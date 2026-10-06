% probe_ratio.m -- print eps_i troughs and the C/GDP ratio from a stdshock mat
function probe_ratio(regime)
here = fileparts(mfilename('fullpath'));
S = load(fullfile(here, sprintf('stdshock_regime%d.mat', regime)));
D = S.data.eps_i;
rows = {'GDP','u','cash','RER','C','piQ','pi_au','BI','IH','X','M','G','IG'};
fprintf('=== eps_i 100bp, REGIME=%d (post b2_c=0) ===\n', regime);
for r = [1 5 8 9 10 11]
    [tv, ti] = min(D(r,1:60));
    fprintf('%-4s trough %+.3f @Q%-3d  Q4 %+.3f  Q12 %+.3f\n', rows{r}, tv, ti, D(r,4), D(r,12));
end
[ct,~] = min(D(5,1:60)); [gt,~] = min(D(1,1:60));
fprintf('C/GDP trough ratio = %.2f\n', ct/gt);
end
