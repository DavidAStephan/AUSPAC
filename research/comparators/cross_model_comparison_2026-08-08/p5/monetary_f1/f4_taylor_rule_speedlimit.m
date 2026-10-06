function f4_taylor_rule_speedlimit()
%F4_TAYLOR_RULE_SPEEDLIMIT  P5 Monetary F4: single-equation Taylor-rule OLS for
%   the LIVE policy rule, with and without an PEER-B-style unemployment
%   SPEED-LIMIT leg. EVIDENCE ONLY -- nothing is written back.
%
%   WHY a fresh regression exists at all. The live rule
%       au_pac.mod:2312
%       i_gap = lambda_i*i_gap(-1) + (1-lambda_i)*(alpha_i_live*pi_au_gap(-1)
%                                                   - beta_u*(100*u_gap(-1))) + eps_i
%   has NEVER been single-equation-estimated in this repo:
%     * lambda_i = 0.9576 and beta_i = 0.0837 are "ABSENT from artefact corpus"
%       (research/audits_reviews/provenance_2026-07-30/B_first_audit.txt:55,74).
%     * beta_u = 0.644 is likewise ABSENT (:57); it is the B1 Okun-equivalence
%       CALIBRATION beta_i/|okun_coeff| = 0.0837/0.13
%       (research/blocks/financial/B1_TAYLOR_UGAP_FULL_BELIEF_SWAP_SCOPING_2026-06-23.md:107,118).
%     * alpha_i_live = 1.04 is imported from FR-BDF wp1044 Table 3.2.1.
%     * The ONLY estimated policy row is the BELIEF companion's, inside the
%       Bayesian SUR estimate_esat_bvar.m, with a1_i = 0.85 IMPOSED and priors
%       centred on the live rule -- so it cannot be read as independent
%       evidence about lambda_i, and it estimates alpha_i_belief/beta_u_belief,
%       not the live pair.
%     * research/model_build/programmes/fix_workflow_2026-07-23/C18-irf-uncertainty-bands.md:173 states
%       the same conclusion for alpha_i.
%
%   SPECIFICATIONS (all in %/q for rates, pp for the unemployment gap, so a
%   coefficient here is directly comparable to the model's beta_u, which is
%   %/q per pp thanks to the explicit 100* bridge in the .mod equation):
%     S0  i_gap = c + a1*i_gap(-1) + a2*pi_gap(-1) + a3*u_gap(-1)
%     S1  S0 + a4*(u_gap - u_gap(-2))          <- PEER-B speed limit, CONTEMPORANEOUS
%                                                 2-quarter change, OUTSIDE the
%                                                 smoothing (references/peerb/
%                                                 15.finblock.prg:102)
%     S2  S0 + a4*(u_gap - u_gap(-1))          <- 1-quarter variant
%     S3  S1 but with a CONTEMPORANEOUS u_gap level (the triangular ordering
%         estimate_esat_bvar.m uses for its policy row)
%   Mapping: lambda_i = a1; alpha_i = a2/(1-a1); beta_u = -a3/(1-a1);
%            PEER-B speed limit trend_drnu = -2*a4.
%
%   Samples: FULL (with COVID dummies, as estimate_esat_bvar.m does) and
%   PRE-COVID (<= 2019Q4) -- the cash rate is at the 0.10% ELB from 2020Q2 to
%   2022Q1, where the rule is censored and OLS is not a rule estimate.
%
%   Inference: classical AND Newey-West HAC, L = floor(4*(N/100)^(2/9)).
%
%   Writes: f4_results_taylor_rule.txt (this folder).

here = fileparts(mfilename('fullpath'));
root = fullfile(here, '..', '..', '..', '..', '..');
addpath(fullfile(root, 'data', 'pac_blocks', 'matlab_io'));
addpath(fullfile(root, 'data', 'pac_helpers'));

% ---- data -------------------------------------------------------------------
L2   = load(fullfile(root, 'data', 'l2_data_layer.mat'));
base = readtable(fullfile(root, 'dataset.csv'));
key  = @(d) year(d)*4 + quarter(d);
kL2  = key(L2.dates(:));
alignT = @(col) align_by_key(key(base.date), base.(col), kL2);

i_gap  = alignT('au_irate') - alignT('au_irate_bar');   % %/q
pi_gap = alignT('au_pi')    - alignT('au_pi_bar');      % %/q
u_gap  = L2.u_hat(:);                                   % pp  (0.01 fraction = 1pp -> already pp)
DUM    = [L2.del_20Q1(:) L2.del_20Q2(:) L2.del_20Q3(:) L2.del_20Q4(:) L2.del_21Q1(:) L2.del_21Q2(:)];
dts    = L2.dates(:);
T      = numel(kL2);

lag  = @(x,k) [nan(k,1); x(1:end-k)];
d2u  = u_gap - lag(u_gap,2);
d1u  = u_gap - lag(u_gap,1);

yr = @(k) floor((k-1)/4); qt = @(k) k - 4*floor((k-1)/4);

Lo = {};
Lo{end+1} = 'P5 Monetary F4 -- SINGLE-EQUATION TAYLOR-RULE OLS, with/without a Delta-u speed limit';
Lo{end+1} = sprintf('Generated %s by f4_taylor_rule_speedlimit.m', char(datetime('now')));
Lo{end+1} = 'EVIDENCE ONLY. Rates in %/q, unemployment gap in pp (= the model 100*u_gap bridge).';
Lo{end+1} = 'i_gap = au_irate - au_irate_bar; pi_gap = au_pi - au_pi_bar (dataset.csv); u_gap = l2_data_layer u_hat.';
Lo{end+1} = '';
Lo{end+1} = 'COMPILED LIVE-RULE VALUES FOR COMPARISON (model_facts.py, au_pac.mod:2312):';
Lo{end+1} = '   lambda_i = 0.9576   alpha_i_live = 1.04 (STRONG_TAYLOR; alpha_i = 0.3001 otherwise)   beta_u = 0.644';
Lo{end+1} = '   NONE of lambda_i / beta_u / beta_i has a producing estimator artefact in this repo.';
Lo{end+1} = '';

specs = { ...
  'S0  base (no speed limit)',            {'i_gap(-1)','pi_gap(-1)','u_gap(-1)'},                  [], 'lag'; ...
  'S1  + PEER-B speed limit d2u_t',         {'i_gap(-1)','pi_gap(-1)','u_gap(-1)','u_gap-u_gap(-2)'}, d2u, 'lag'; ...
  'S2  + 1q speed limit d1u_t',           {'i_gap(-1)','pi_gap(-1)','u_gap(-1)','u_gap-u_gap(-1)'}, d1u, 'lag'; ...
  'S3  contemp u_gap + PEER-B d2u_t',       {'i_gap(-1)','pi_gap(-1)','u_gap(t)','u_gap-u_gap(-2)'},  d2u, 'contemp' };

% sample codes: 1 = full + COVID dummies; 2 = pre-COVID; 3 = full but the ELB
% window 2020Q2..2022Q1 DELETED (a censored rule is not a rule -- dropping the
% censored rows is cleaner than dummying them)
samples = {'FULL 1993Q1-2024Q4 (+COVID dummies)', 1; ...
           'PRE-COVID <= 2019Q4 (no dummies)',    2; ...
           'FULL ex-ELB (2020Q2..2022Q1 DROPPED, no dummies)', 3};

store = struct();
sl    = cell(0,6);      % speed-limit summary rows
mapsum = cell(0,6);     % mapped-parameter summary rows
for s = 1:size(samples,1)
    scode  = samples{s,2};
    isfull = (scode == 1);
    Lo{end+1} = repmat('=', 1, 118); %#ok<AGROW>
    Lo{end+1} = sprintf('SAMPLE: %s', samples{s,1}); %#ok<AGROW>
    Lo{end+1} = repmat('=', 1, 118); %#ok<AGROW>

    for sp = 1:size(specs,1)
        ulev = ternary(strcmp(specs{sp,4},'contemp'), u_gap, lag(u_gap,1));
        Xc = [ones(T,1), lag(i_gap,1), lag(pi_gap,1), ulev];
        nm = [{'const'}, specs{sp,2}];
        if ~isempty(specs{sp,3}), Xc = [Xc, specs{sp,3}]; end %#ok<AGROW>
        yv = i_gap;

        msk = true(T,1);
        switch scode
            case 1
                Xc = [Xc, DUM]; %#ok<AGROW>
                nm = [nm, {'d20Q1','d20Q2','d20Q3','d20Q4','d21Q1','d21Q2'}]; %#ok<AGROW>
            case 2
                msk = kL2 <= 2019*4 + 4;
            case 3
                msk = ~(kL2 >= 2020*4 + 2 & kL2 <= 2022*4 + 1);
        end
        Xu = Xc(msk,:); yu = yv(msk);
        % drop all-zero dummy columns (can happen on a restricted sample)
        keep = ~all(Xu == 0 | isnan(Xu), 1);
        Xu = Xu(:,keep); nmu = nm(keep);

        R0 = ols_full(Xu, yu);
        Lnw = floor(4 * (R0.n/100)^(2/9));
        R  = ols_full(Xu, yu, Lnw);

        Lo{end+1} = ''; %#ok<AGROW>
        Lo{end+1} = sprintf('--- %s  |  N=%d  k=%d  R2=%.4f  adjR2=%.4f  DW=%.3f  NWlag=%d', ...
            specs{sp,1}, R.n, R.k, R.R2, 1-(1-R.R2)*(R.n-1)/(R.n-R.k), R.dw, Lnw); %#ok<AGROW>
        Lo{end+1} = sprintf('%-22s %10s %9s %8s | %9s %8s', 'regressor', 'coef', 'se(cl)', 't(cl)', 'se(NW)', 't(NW)'); %#ok<AGROW>
        for c = 1:min(R.k, 5)   % suppress the dummy rows
            Lo{end+1} = sprintf('%-22s %10.4f %9.4f %8.2f | %9.4f %8.2f', nmu{c}, ...
                R.b(c), R.se(c), R.tstat(c), R.se_nw(c), R.tstat_nw(c)); %#ok<AGROW>
        end
        if R.k > 5, Lo{end+1} = sprintf('  (+%d COVID dummy columns, not shown)', R.k-5); end %#ok<AGROW>

        a1 = R.b(2); a2 = R.b(3); a3 = R.b(4);
        Lo{end+1} = sprintf('  MAPPED:  lambda_i = %.4f   alpha_i = a2/(1-a1) = %.4f   beta_u = -a3/(1-a1) = %+.4f  (%%/q per pp)', ...
            a1, a2/(1-a1), -a3/(1-a1)); %#ok<AGROW>
        Lo{end+1} = sprintf('           smoothing half-life = %.2f q', log(0.5)/log(max(min(a1,0.999999),1e-6))); %#ok<AGROW>
        mapsum(end+1,:) = {samples{s,1}, specs{sp,1}, a1, a2/(1-a1), -a3/(1-a1), R.n}; %#ok<AGROW>
        if R.k >= 5 && ~isempty(specs{sp,3})
            a4 = R.b(5);
            Lo{end+1} = sprintf('  SPEED LIMIT: coef = %+.4f (t_cl=%+.2f, t_NW=%+.2f)  -> model-form beta_du = -a4 = %+.4f (%%/q per pp), PEER-B trend_drnu = -2*a4 = %+.4f', ...
                a4, R.tstat(5), R.tstat_nw(5), -a4, -2*a4); %#ok<AGROW>
            Lo{end+1} = sprintf('               sign expectation: NEGATIVE (unemployment RISING fast -> cut faster). %s  |  HAC 5%%: %s', ...
                ternary(a4 < 0, 'SIGN OK', 'SIGN WRONG'), ...
                ternary(abs(R.tstat_nw(5)) >= 1.96, 'SIGNIFICANT', 'NOT SIGNIFICANT')); %#ok<AGROW>
            sl(end+1,:) = {samples{s,1}, specs{sp,1}, a4, R.tstat(5), R.tstat_nw(5), R.n}; %#ok<AGROW>
        end
        tag = sprintf('s%d_sp%d', s, sp);
        store.(tag) = struct('R', R, 'names', {nmu}, 'n', R.n, 'R2', R.R2, 'k', R.k, 'rss', R.rss);
    end

    % ---- incremental tests of the speed-limit leg ----------------------------
    Lo{end+1} = ''; %#ok<AGROW>
    Lo{end+1} = 'INCREMENTAL TEST of the speed-limit leg vs S0 (same sample, nested F-test):'; %#ok<AGROW>
    A = store.(sprintf('s%d_sp1', s));
    for sp = 2:3
        B = store.(sprintf('s%d_sp%d', s, sp));
        if B.n == A.n
            F = ((A.rss - B.rss) / (B.k - A.k)) / (B.rss / (B.n - B.k));
            p = 1 - fcdf(F, B.k - A.k, B.n - B.k);
            Lo{end+1} = sprintf('   %-34s  F(%d,%d) = %6.3f   p = %.4f   dR2 = %+.4f', ...
                specs{sp,1}, B.k - A.k, B.n - B.k, F, p, B.R2 - A.R2); %#ok<AGROW>
        end
    end
end

% ---- summary tables ---------------------------------------------------------
Lo{end+1} = '';
Lo{end+1} = repmat('=', 1, 118);
Lo{end+1} = 'SUMMARY A -- MAPPED LIVE-RULE PARAMETERS vs THE COMPILED VALUES';
Lo{end+1} = sprintf('%-52s %-34s %8s %8s %8s %5s', 'sample', 'spec', 'lambda_i', 'alpha_i', 'beta_u', 'N');
for r = 1:size(mapsum,1)
    Lo{end+1} = sprintf('%-52s %-34s %8.4f %8.4f %8.4f %5d', mapsum{r,1}, mapsum{r,2}, ...
        mapsum{r,3}, mapsum{r,4}, mapsum{r,5}, mapsum{r,6}); %#ok<AGROW>
end
Lo{end+1} = sprintf('%-52s %-34s %8.4f %8.4f %8.4f %5s', 'COMPILED (au_pac.mod)', '-', 0.9576, 0.3001, 0.6440, '-');
Lo{end+1} = '';
Lo{end+1} = 'SUMMARY B -- THE SPEED-LIMIT LEG (the F4 candidate)';
Lo{end+1} = sprintf('%-52s %-34s %9s %8s %8s %5s  %s', 'sample', 'spec', 'coef', 't(cl)', 't(NW)', 'N', 'HAC 5%');
for r = 1:size(sl,1)
    Lo{end+1} = sprintf('%-52s %-34s %9.4f %8.2f %8.2f %5d  %s', sl{r,1}, sl{r,2}, ...
        sl{r,3}, sl{r,4}, sl{r,5}, sl{r,6}, ...
        ternary(abs(sl{r,5}) >= 1.96, 'SIGNIFICANT', 'not significant')); %#ok<AGROW>
end
Lo{end+1} = '';
Lo{end+1} = repmat('=', 1, 118);
Lo{end+1} = 'NOTES / CAVEATS';
Lo{end+1} = '  * ELB: the cash rate is at 0.10% p.a. from 2020Q2 to 2022Q1. Over that window the rule';
Lo{end+1} = '    is CENSORED, so the FULL-sample OLS is not a clean rule estimate even with dummies;';
Lo{end+1} = '    the PRE-COVID sample is the cleaner read.';
Lo{end+1} = '  * u_gap is a GENERATED regressor (an estimated NAIRU gap); neither the classical nor the';
Lo{end+1} = '    HAC SEs account for that first-stage uncertainty. Both columns are therefore optimistic.';
Lo{end+1} = '  * A near-unit a1 makes alpha_i = a2/(1-a1) and beta_u = -a3/(1-a1) very imprecise; the';
Lo{end+1} = '    LEVEL of the mapped long-run coefficients should be read with that in mind. The';
Lo{end+1} = '    speed-limit leg is NOT divided by (1-a1) -- in the PEER-B form it sits outside the';
Lo{end+1} = '    smoothing -- so it is the one coefficient here that is directly and robustly read off.';
Lo{end+1} = '  * This is a REACTION FUNCTION regressed on lagged/contemporaneous realised data. It is';
Lo{end+1} = '    not identified as policy behaviour if the RBA reacted to FORECASTS of these variables.';
Lo{end+1} = '  * The ex-ELB sample DELETES an interior block of quarters, so its rows are NOT contiguous';
Lo{end+1} = '    in time. ols_full''s HAC meat assumes contiguity (see its docstring), so the NW SEs on';
Lo{end+1} = '    that sample are approximate. The pre-COVID sample has no such problem.';
Lo{end+1} = '  * S3 is a collinearity probe, not a rival specification: with u_gap entered';
Lo{end+1} = '    CONTEMPORANEOUSLY, u_gap(t) already spans most of u_gap(t)-u_gap(t-2), so the';
Lo{end+1} = '    speed-limit leg collapses there by construction. Read S1/S2 for the F4 verdict.';

txt = strjoin(Lo, newline);
fid = fopen(fullfile(here, 'f4_results_taylor_rule.txt'), 'w');
fprintf(fid, '%s\n', txt); fclose(fid);
fprintf('%s\n', txt);
end

function o = ternary(c,a,b)
if c, o = a; else, o = b; end
end

function v = align_by_key(k_src, v_src, k_dst)
v = nan(numel(k_dst), 1);
[tf, loc] = ismember(k_dst, k_src);
v(tf) = v_src(loc(tf));
end
