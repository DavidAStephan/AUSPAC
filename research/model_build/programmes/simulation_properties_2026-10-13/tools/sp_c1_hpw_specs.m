function sp_c1_hpw_specs(dbase_path, out)
% sp_c1_hpw_specs -- SP.C1 v2 Tier 0 (R214 revised; DATA ONLY): which hours-per-worker specification is identified on the dd history
% under R89 and the ex-2020Q1-2021Q4 check (one dummy per quarter, row LB1's device). Each spec has a constant and H(-1):
%   S1  a0*Y_GAP + a1*Y_GAP(-1)            (the principal's named form)
%   S2  a*Y_GAP + b*dY_GAP                 (level plus change of the output gap)
%   S3  g*dlog AU_Q_NM                     (market GVA growth)
%   S4  g*dlog AU_YER                      (GDP growth)
%   S5  k*(AU_L_TARGET(-1) - log AU_L_MKT(-1))   (hours per worker absorb the hours host's shortfall; needs the SP.C1 clone's dbase)
%   S6  a*Y_GAP + k*(AU_L_TARGET(-1) - log AU_L_MKT(-1))
% Prints each coefficient with t, full and ex-COVID, R2, and whether every non-constant regressor passes |t| >= 1.96 ex-COVID.
% Token 'SP_C1 HPW SPECS: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
d = dseries(dbase_path); g = @(n) d.(n).data; q = d.dates.strings; q = q(:);
H = g('AU_H_GAP'); Y = g('AU_Y_GAP'); dY = [NaN; diff(Y)]; dQ = [NaN; diff(log(g('AU_Q_NM')))]; dYER = [NaN; diff(log(g('AU_YER')))];
hasL = any(strcmp(d.name, 'AU_L_TARGET')) && any(strcmp(d.name, 'AU_L_MKT'));
L1 = @(x) [NaN; x(1:end-1)];
if hasL, LG = L1(g('AU_L_TARGET')) - L1(log(g('AU_L_MKT'))); else, LG = nan(size(H)); end
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
n = numel(H); t = (2:n)';
L1 = @(x) [NaN; x(1:end-1)];
S = {'S1 a0*Y_GAP + a1*Y_GAP(-1)', {Y, L1(Y)}, {'Y_GAP','Y_GAP(-1)'}; ...
     'S2 a*Y_GAP + b*dY_GAP', {Y, dY}, {'Y_GAP','dY_GAP'}; ...
     'S3 g*dlog AU_Q_NM', {dQ}, {'dlog Q_NM'}; ...
     'S4 g*dlog AU_YER', {dYER}, {'dlog YER'}; ...
     'S5 k*(L_TARGET(-1) - log L_MKT(-1))', {LG}, {'L gap(-1)'}; ...
     'S6 a*Y_GAP + k*(L_TARGET(-1) - log L_MKT(-1))', {Y, LG}, {'Y_GAP','L gap(-1)'}};
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
p('SP_C1 HPW SPECS (data only) | dbase %s | %s..%s | AU_L_TARGET present: %s | %s\n', dbase_path, q{1}, q{end}, string(hasL), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
for s = 1:size(S,1)
  for xc = [false true]
    X = [ones(numel(t),1), H(t-1)]; for j = 1:numel(S{s,2}), xx = S{s,2}{j}; X = [X xx(t)]; end %#ok<AGROW>
    if xc, ix = find(cov(t)); D = zeros(numel(t), numel(ix)); for k = 1:numel(ix), D(ix(k), k) = 1; end, X = [X D]; end %#ok<AGROW>
    yv = H(t); ok = all(isfinite([yv X]), 2);
    if sum(ok) < 30, p('\n%s: not enough data\n', S{s,1}); continue, end
    yv = yv(ok); X = X(ok,:); b = X\yv; e = yv - X*b; T = numel(yv); s2 = e'*e/(T-size(X,2)); se = sqrt(diag(s2*inv(X'*X))); tt = b./se;
    lab = 'full'; if xc, lab = 'ex-COVID'; end
    nm = [{'H(-1)'}, S{s,3}]; parts = arrayfun(@(j) sprintf('%s %+.4f (t %+.2f)', nm{j}, b(1+j), tt(1+j)), 1:numel(nm), 'UniformOutput', false);
    pass = all(abs(tt(3:2+numel(S{s,3}))) >= 1.96);
    p('%-46s %-9s T %3d R2 %.3f | %s | every regressor |t|>=1.96: %s\n', S{s,1}, lab, T, 1 - e'*e/sum((yv-mean(yv)).^2), strjoin(parts, ', '), string(pass));
  end
end
p('SP_C1 HPW SPECS: DONE\n'); fclose(fid); type(out);
end
