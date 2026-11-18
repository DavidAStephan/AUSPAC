function fiscal_ig_t0()
% fiscal_ig_t0 -- programme A3 (audit 3, finding 8; 2026-11-17). DATA TIER 0, no model change. The public-investment law
%   diff(log(AU_IG)) = g + au_rho_ig*(diff(log(AU_IG(-1))) - g) + au_b_ig*(AU_QN_G_TARGET(-1) + const - log(AU_IG(-1))) + res
% carries the frozen reference's pair (0.85, 0.05): complex roots 0.9 +- 0.2i. Row F1 (register 1.-587/-592) removed the same pair from
% government consumption on the data (momentum -0.154, t -1.44). The same test for public investment: OLS of the law in its own form,
% Newey-West(4), and the anchor tests against 0.85, against 0 and against the error-correction 0.05.
% DECISION RULE (stated before the run): the momentum goes to 0 (row F1's treatment) unless the estimate is positive and differs from 0
% at 5 %; if it is, it takes the estimate. The error correction keeps 0.05 unless the estimate differs from it at 5 % AND is positive.
%   cd auspac/blocks; matlab -batch "addpath('<abs path to tools/a3>'); fiscal_ig_t0"      Last console line: FISCAL IG T0: DONE
here = fileparts(mfilename('fullpath')); evdir = fullfile(here, '..', '..', 'evidence', 'a3'); if ~isfolder(evdir), mkdir(evdir); end
fid = fopen(fullfile(evdir, 'fiscal_ig_t0.txt'), 'w'); fcl = onCleanup(@() fclose(fid)); %#ok<NASGU>
assert(isfile(fullfile(pwd, 'fiscal.m')), 'fiscal_ig_t0: run with CWD = auspac/blocks');
aus = fullfile(pwd, '..'); addpath(aus); addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
src = fullfile(aus, 'data', 'dbase_updated.mat'); tmp = [tempname() '.mat']; copyfile(src, tmp); dbc = onCleanup(@() delete(tmp)); %#ok<NASGU>
db = dseries(tmp); n = db.nobs;
[st, txt] = system(sprintf('python3 "%s" --stamp', fullfile(aus, 'aux', 'model_facts.py')));
say(fid, 'fiscal_ig_t0   run %s\nmodel_facts --stamp (status %d): %s\n', char(datetime('now')), st, strtrim(txt));
for nm = {'AU_IG', 'AU_QN_G_TARGET', 'AU_G_QNM'}, assert(ismember(nm{1}, db.name), 'fiscal_ig_t0: dbase_updated lacks %s', nm{1}); end
d1 = sscanf(char(db.dates(1)), '%dQ%d'); kq = d1(1)*4 + d1(2) - 1 + (0:n-1)';
lig = log(db.AU_IG.data); tar = db.AU_QN_G_TARGET.data;
[st, gtxt] = system(sprintf('python3 "%s" au_g_g', fullfile(aus, 'aux', 'model_facts.py'))); assert(st == 0, 'fiscal_ig_t0: model_facts au_g_g failed');
tok = regexp(gtxt, 'value\s+([-0-9.eE+]+)', 'tokens', 'once'); gg = str2double(tok{1})/100;   % %/q -> fraction (the /100 bridge)
say(fid, 'au_g_g = %.6f %%/q (model_facts); T available %d\n', 100*gg, n);
dl = [nan; diff(lig)] - gg; dl1 = [nan; dl(1:end-1)]; ec = [nan; tar(1:end-1) - lig(1:end-1)];
SM = {'1995Q1 on', kq >= 1995*4; '1995Q1 on, ex 2020-21', kq >= 1995*4 & ~(kq >= 2020*4 & kq <= 2021*4 + 3); '1995Q1 to 2019Q4', kq >= 1995*4 & kq <= 2019*4 + 3};
for s = 1:size(SM, 1)
    ok = SM{s, 2} & isfinite(dl) & isfinite(dl1) & isfinite(ec); y = dl(ok); X = [ones(sum(ok), 1), dl1(ok), ec(ok)];
    [b, se] = nw(y, X, 4);
    say(fid, '\n%s (T %d), NW(4):\n', SM{s, 1}, numel(y));
    say(fid, '  momentum          %+.4f  s.e. %.4f  t vs 0 %+.2f  t vs 0.85 %+.2f\n', b(2), se(2), b(2)/se(2), (b(2) - 0.85)/se(2));
    say(fid, '  error correction  %+.4f  s.e. %.4f  t vs 0 %+.2f  t vs 0.05 %+.2f\n', b(3), se(3), b(3)/se(3), (b(3) - 0.05)/se(3));
    % the law without momentum
    X2 = X(:, [1 3]); [b2, se2] = nw(y, X2, 4);
    say(fid, '  without momentum: error correction %+.4f  s.e. %.4f  t vs 0.05 %+.2f\n', b2(2), se2(2), (b2(2) - 0.05)/se2(2));
    r = roots([1, -(1 + b(2) - b(3)), b(2)]); say(fid, '  roots of the estimated law: %s\n', mat2str(r.', 4));
end
r0 = roots([1, -(1 + 0.85 - 0.05), 0.85]); say(fid, '\nroots of the law of record (0.85, 0.05): %s ; with momentum 0: %.4f\n', mat2str(r0.', 4), 1 - 0.05);
say(fid, '\nFISCAL IG T0: DONE\n'); fprintf('FISCAL IG T0: DONE\n');
end

function [b, se] = nw(y, X, L)
b = X\y; e = y - X*b; T = numel(y); Xe = X.*e; S = Xe'*Xe;
for l = 1:L, G = Xe(l+1:end, :)'*Xe(1:end-l, :); S = S + (1 - l/(L + 1))*(G + G'); end
V = (X'*X)\S/(X'*X); se = sqrt(diag(V)*T/(T - size(X, 2)));
end

function say(fid, varargin)
fprintf(fid, varargin{:}); fprintf(varargin{:});
end
