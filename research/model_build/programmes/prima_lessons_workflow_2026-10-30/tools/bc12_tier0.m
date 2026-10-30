function bc12_tier0(out)
% bc12_tier0 -- Programme BC row BC1.2 Tier 0, IN THE BLOCK's FRAME (policy.m's dbase, range and R89 conditional OLS), no model change.
% Which inflation term does the Australian rule respond to? (a) the live term: quarterly CPI gap lagged one, AU_PI_GAP(-1);
% (b) year-ended CPI gap lagged one, in quarterly-rate units: (AU_PI_GAP(-1)+..+AU_PI_GAP(-4))/4. Both on ONE sample (the first three
% quarters dropped for both), conditional on the live u-weight as R89 does. R388: the significant estimate with the better fit wins;
% a tie (|dBIC| < 2) goes to (b). Also: the unconditional OLS (u free), and ex-2020-21. CONTROL C0: (a) on policy.m's own sample
% reproduces the block report's conditional OLS (rho, pi_r) to 1e-10. Token 'BC12 TIER0: DONE'.
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
cd(fullfile(R, 'blocks'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
db = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
I = db.AU_I_GAP; PI = db.AU_PI_GAP; U = db.AU_U_GAP;
ok = find(isfinite(I.data) & isfinite(PI.data) & isfinite(U.data));
rng = max(db.dates(ok(1)), dates('1995Q1')):db.dates(ok(end));
rep = fileread('policy_block_report.txt');
tk = regexp(rep, 'u-weight held at ([-0-9.]+): rho ([-+0-9.]+) \(t ([-0-9.]+)\), pi_r ([-+0-9.]+) \(t ([-0-9.]+)\), T (\d+)', 'tokens', 'once');
u_fix = str2double(tk{1}); rep_rho = str2double(tk{2}); rep_pir = str2double(tk{4});
p('BC12 TIER0 (block frame) | %s | range %s..%s | u-weight %.7f (live, held as R89 does)\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')), char(rng(1)), char(rng(end)), u_fix);
v = @(x, r) x(r).data;
yy = (PI.lag(1) + PI.lag(2) + PI.lag(3) + PI.lag(4)) / 4;
% C0: policy.m's own sample and regressors
yc = v(I, rng) - u_fix*v(U, rng-1); Xc = [v(I, rng-1), v(PI, rng-1)]; k = isfinite(yc) & all(isfinite(Xc), 2);
b0 = Xc(k,:) \ yc(k);
c0 = abs(b0(1) - rep_rho) < 1e-6 && abs(b0(2) - rep_pir) < 1e-6;
p('C0: (a) on policy.m''s sample rho %+.6f pi_r %+.6f vs block report %+.6f %+.6f -> %s\n\n', b0(1), b0(2), rep_rho, rep_pir, string(c0));
rng2 = (rng(1)+3):rng(end);
yr2 = str2double(extractBefore(string(rng2.strings), 'Q')); yr2 = yr2(:);
excl = ~(yr2 == 2020 | yr2 == 2021);
for cs = {{'full sample', true(size(yr2))}, {'ex-2020-21', excl}}
    m = cs{1}{2}; p('== %s (%s..%s) ==\n', cs{1}{1}, char(rng2(1)), char(rng2(end)));
    for spec = {{'(a) quarterly CPI gap(-1)', PI.lag(1)}, {'(b) year-ended CPI gap(-1), /4', yy}}
        x = spec{1}{2};
        for mode = {'conditional', 'unconditional'}
            y = v(I, rng2); X = [v(I, rng2-1), v(x, rng2)];
            if strcmp(mode{1}, 'conditional'), y = y - u_fix*v(U, rng2-1); else, X = [X, v(U, rng2-1)]; end %#ok<AGROW>
            kk = isfinite(y) & all(isfinite(X), 2) & m; y = y(kk); X = X(kk, :);
            b = X \ y; e = y - X*b; n = numel(y); kp = size(X, 2); s2 = (e'*e)/(n - kp); V = s2*inv(X'*X); t = b ./ sqrt(diag(V));
            bic = n*log(e'*e/n) + kp*log(n); r2 = 1 - (e'*e)/sum((y - mean(y)).^2);
            g = [b(2)/(1 - b(1))^2, 1/(1 - b(1))]; phi = b(2)/(1 - b(1)); sphi = sqrt(g*V(1:2,1:2)*g');
            p('  %-34s %-13s n %3d  rho %+.4f (t %6.2f)  pi %+.4f (t %5.2f)%s  R2 %.5f  BIC %9.3f  phi_pi %.3f (t vs 1 %+.2f)\n', ...
              spec{1}{1}, mode{1}, n, b(1), t(1), b(2), t(2), utxt(b, t, kp), r2, bic, phi, (phi - 1)/sphi);
        end
    end
    p('\n');
end
p('BC12 TIER0: DONE\n');
end
function r = utxt(b, t, kp), if kp == 3, r = sprintf('  u %+.4f (t %5.2f)', b(3), t(3)); else, r = ''; end, end
