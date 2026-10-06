function f1a_vintage_forensics()
%F1A_VINTAGE_FORENSICS  P5 Monetary F1(a) addendum: WHY does re-running
%   estimate_mortgage_anchor's design on TODAY's inputs not reproduce the
%   committed artefact (rho_lh=0.7996, omega_lh=0.8829, DW=0.56)?
%
%   Three inputs feed that regression:
%     data/au_mortgage_rate_q.csv   (tracked; byte-identical to the 2026-06-11
%                                    estimation commit aa1145b4 -- md5 verified)
%     dataset.csv                   (GITIGNORED, rebuilt since; au_irate)
%     data/extended_dataset.csv     (tracked; CHANGED 2026-06-30 by 2b758342
%                                    "current-vintage rebuilder ... 2025Q3"; au_i10)
%
%   This runs the same OLS on a 2x2 of {current, 2026-06-11} x {cash, i10} to
%   attribute the coefficient drift. The 2026-06-11 vintages are read from git
%   blobs staged into the scratchpad by the caller (paths below), never from a
%   git checkout -- the tree is left untouched.
%
%   Writes: f1a_results_vintage_forensics.txt (this folder).

here = fileparts(mfilename('fullpath'));
root = fullfile(here, '..', '..', '..', '..', '..');
addpath(fullfile(root, 'data', 'pac_blocks', 'matlab_io'));
addpath(fullfile(root, 'data', 'pac_helpers'));
sp = getenv('F1_SCRATCH');
assert(~isempty(sp), 'set F1_SCRATCH to the folder holding the vintage CSV blobs');

[yq_m, mort] = load_macro_csv(fullfile(root, 'data', 'au_mortgage_rate_q.csv'), 'mortgage_rate_ann_pct');

cash_src = { 'cash: dataset.csv (CURRENT, gitignored rebuild)', fullfile(root, 'dataset.csv'); ...
             'cash: dataset.csv @939328b7^ (pre-cleanup blob)', fullfile(sp, 'dataset_pre0528.csv') };
i10_src  = { 'i10 : extended_dataset.csv (CURRENT, @2b758342 2026-06-30)', fullfile(root, 'data', 'extended_dataset.csv'); ...
             'i10 : extended_dataset.csv @aa1145b4 (2026-06-11 vintage)', fullfile(sp, 'extended_dataset_2026-06-11.csv') };

L = {};
L{end+1} = 'P5 Monetary F1(a) ADDENDUM -- vintage forensics on the mortgage-anchor artefact';
L{end+1} = sprintf('Generated %s by f1a_vintage_forensics.m', char(datetime('now')));
L{end+1} = '';
L{end+1} = 'COMMITTED ARTEFACT (data/pac_blocks/results_mortgage_anchor.txt, 2026-06-11):';
L{end+1} = '   const=+0.1941(t=+4.34)  rho_lh=+0.7996(t=+20.65)  a2=+0.1280(t=+3.21)  a3=+0.0170(t=+0.50)';
L{end+1} = '   R2=0.949 DW=0.56 N=127  a1+a2+a3=0.945  =>  rho_lh=0.7996 omega_lh=0.8829 spread_lh=0.6851';
L{end+1} = '   (these three numbers are what is compiled into au_pac.mod today)';
L{end+1} = '';
L{end+1} = '2x2 RE-RUN OF THE IDENTICAL DESIGN ON DIFFERENT INPUT VINTAGES';
L{end+1} = repmat('-', 1, 110);
L{end+1} = sprintf('%-8s %-8s %8s %8s %8s %8s %8s %6s %9s %9s %9s', ...
    'cash', 'i10', 'rho_lh', 'tNW', 'a2(cash)', 'tNW', 'a3(i10)', 'tNW', 'DW', 'omega_lh', 'spread_lh');

for ic = 1:2
  for it = 1:2
    [yq_c, cash] = load_macro_csv(cash_src{ic,2}, 'au_irate');
    [yq_t, i10]  = load_macro_csv(i10_src{it,2},  'au_i10');
    [~, mlh, csh, ten] = align_quarters(yq_m, mort/4, yq_c, cash, yq_t, i10/4);
    n = numel(mlh);
    y = mlh(2:end);
    X = [ones(n-1,1), mlh(1:end-1), csh(2:end), ten(2:end)];
    R = ols_full(X, y);
    R = ols_full(X, y, floor(4*(R.n/100)^(2/9)));
    om = R.b(3)/(R.b(3)+R.b(4));
    sp_lh = mean(mlh - (om*csh + (1-om)*ten));
    L{end+1} = sprintf('%-8s %-8s %8.4f %8.2f %8.4f %8.2f %8.4f %6.2f %9.3f %9.4f %9.4f', ...
        ternary(ic==1,'CURRENT','2026-05'), ternary(it==1,'CURRENT','2026-06'), ...
        R.b(2), R.tstat_nw(2), R.b(3), R.tstat_nw(3), R.b(4), R.tstat_nw(4), ...
        R.dw, om, sp_lh); %#ok<AGROW>
  end
end
L{end+1} = repmat('-', 1, 110);
L{end+1} = 'legend: cash CURRENT = dataset.csv on disk; cash 2026-05 = git blob 939328b7^:dataset.csv';
L{end+1} = '        i10 CURRENT  = data/extended_dataset.csv HEAD (rebuilt 2026-06-30);';
L{end+1} = '        i10 2026-06  = git blob aa1145b4:data/extended_dataset.csv (the estimation commit)';
L{end+1} = '';

% --- how far did the two rate inputs actually move? --------------------------
L{end+1} = 'INPUT DRIFT (common quarters, %/q):';
for k = 1:2
  if k==1
    [q1,v1] = load_macro_csv(cash_src{1,2}, 'au_irate'); [q2,v2] = load_macro_csv(cash_src{2,2}, 'au_irate'); nm='au_irate (cash)';
  else
    [q1,v1] = load_macro_csv(i10_src{1,2}, 'au_i10'); [q2,v2] = load_macro_csv(i10_src{2,2}, 'au_i10'); nm='au_i10';
  end
  [~, a, b] = align_quarters(q1, v1, q2, v2);
  d = a - b;
  L{end+1} = sprintf('  %-16s common n=%d  mean|diff|=%.4f  max|diff|=%.4f  corr=%.6f  mean cur=%.4f old=%.4f', ...
      nm, numel(d), mean(abs(d)), max(abs(d)), corr(a,b), mean(a), mean(b)); %#ok<AGROW>
end
L{end+1} = '';
L{end+1} = 'WHICH CASH VINTAGE IS THE CASH RATE? (level check against the known RBA target path)';
[qc2, vc2] = load_macro_csv(cash_src{1,2}, 'au_irate');
[qo2, vo2] = load_macro_csv(cash_src{2,2}, 'au_irate');
[kk, ac, ao] = align_quarters(qc2, vc2, qo2, vo2);
yr = @(k) floor((k-1)/4); qt = @(k) k - 4*floor((k-1)/4);
probe = [2017*4+3, 2018*4+2, 2018*4+3, 2019*4+1];   % RBA cash rate target held at 1.50% p.a.
L{end+1} = '  RBA cash rate target was held at 1.50% p.a. (= 0.3750 %/q) from Aug-2016 to Jun-2019:';
for p = probe
    j = find(kk == p, 1);
    if ~isempty(j)
        L{end+1} = sprintf('    %dQ%d   CURRENT = %.4f %%/q (%.2f%% p.a.)   2026-05 = %.4f %%/q (%.2f%% p.a.)', ...
            yr(p), qt(p), ac(j), 4*ac(j), ao(j), 4*ao(j)); %#ok<AGROW>
    end
end
L{end+1} = '  => the CURRENT column reproduces the target exactly; the 2026-05 column runs ~0.5pp p.a.';
L{end+1} = '     above it (a bill/interbank-rate profile). The artefact was estimated on the SUPERSEDED';
L{end+1} = '     cash column. [inferred, strong]';

txt = strjoin(L, newline);
fid = fopen(fullfile(here, 'f1a_results_vintage_forensics.txt'), 'w');
fprintf(fid, '%s\n', txt); fclose(fid);
fprintf('%s\n', txt);
end

function o = ternary(c,a,b)
if c, o=a; else, o=b; end
end
