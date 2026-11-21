function hh_sr_t0()
% hh_sr_t0 -- the household framework review, item 3 of the principal's order of 2026-11-19 ("yes, do those three in your recommended order"):
% THE CONSUMPTION HOST'S SHORT-RUN LEGS IN THE MODEL'S OWN FRAME, and an unemployment leg. DATA TIER 0, no model change.
% The frame of cl_consumption_t0.m (programme A3, 2026-11-17), on the present host (row CW's term is zero on history, rows CF0's two legs are 0):
%     y = dlog C - E - ec*(T(-1) - c(-1)) - L1*dlog C(-1)        (E = the host's expectation terms at the record's h)
% regressed by OLS (and Newey-West(4)) on the three live short-run legs and a constant, full sample and ex-2020Q1-2021Q4 (one dummy per quarter;
% GOVERNING, the consumption block's convention since R380). Each leg is tested against zero AND against the value the model imposes.
% Then candidates: the change in the unemployment gap (the one short-run term the stage-2 regressions found robust), current and lagged, added to
% and swapped for the output-gap leg; the transfers leg dropped; the error-correction speed left free (a sizing read: the expectation terms are
% minted at the record's speed, so a free speed is not PAC-consistent).
%   cd <tree>/auspac/model; matlab -batch "addpath('<dynare>'); addpath('<abs path to tools/a3>'); hh_sr_t0"        Token: HH SR T0: DONE
here = fileparts(mfilename('fullpath')); evdir = fullfile(here, '..', '..', 'evidence', 'a3', 'hh', 'stage2'); if ~isfolder(evdir), mkdir(evdir); end
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'hh_sr_t0: run with CWD = auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
dynare_config;
global M_ oo_ options_ %#ok<GVMIS,NUSED>
fid = fopen(fullfile(evdir, 'HH_SR_T0.txt'), 'w'); assert(fid > 0);
p = @(varargin) say(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('HH SR T0 | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
host = regexp(fileread('consumption_joint.mod'), '^\s*diff\(log\(AU_HH_COR\)\) =  ([^\n]*);\s*$', 'tokens', 'once', 'lineanchors');
want = ['au_ecm_pac_consumption*(AU_HH_TARGET(-1)-log(AU_HH_COR(-1)))+au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1)))+b3_c*AU_Y_GAP' ...
        '+alpha_c_wb*(diff(AU_WT_H_REAL_GAP(-1))+au_cwg_on*(diff(AU_ELS_L(-1))-X_AU_DELSREF))+au_c_dsr*AU_DSR_GAP-au_c_dsr*AU_DSR_GAP(-1)' ...
        '+au_c_dep*AU_DEP_INC_GAP-au_c_dep*AU_DEP_INC_GAP(-1)+au_c_trwb*AU_TR_H_REAL_GAP(-1)-au_c_trwb*AU_TR_H_REAL_GAP(-2)+pe_ocor' ...
        '+pac_consumption_component1_pac_growth_neutrality_correction*diff(AU_HH_OCOR_L(-1))+au_c_tw_i*pe_i_gap+au_c_tw_pi*pe_pi_gap+au_c_tw_yh*pe_yh+res_AU_HH_COR'];
assert(~isempty(host) && strcmp(strtrim(host{1}), want), 'hh_sr_t0 CONTROL C-H: the host is not the one this test rebuilds; re-write y first');
p('CONTROL C-H PASS: the host is the record''s, term for term\n');
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
pv = @(nm) M_.params(strcmp(M_.param_names, nm));
assert(pv('au_c_dsr') == 0 && pv('au_c_dep') == 0, 'hh_sr_t0: the debt-service and deposit legs are not zero (row CF0); add them to the regression');
evalc('[init, ~, ~, last] = auspac_baseline(40);'); %#ok<ASGLU>
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k, size(x, 2)); x(1:end-k, :)];
g = @(nm) init.(nm).data;
ec = pv('au_ecm_pac_consumption'); l1 = pv('au_hh_cor_pac_L1');
lc = log(g('AU_HH_COR')); dlc = [nan; diff(lc)]; tg = L(g('AU_HH_TARGET'), 1) - L(lc, 1);
d = equation.evaluate(init, {'pe_ocor', 'pe_i_gap', 'pe_pi_gap', 'pe_yh'});
oc = g('AU_HH_OCOR_L'); GN = pv('pac_consumption_component1_pac_growth_neutrality_correction');
E = d.pe_ocor.data + GN*(L(oc, 1) - L(oc, 2)) + pv('au_c_tw_i')*d.pe_i_gap.data + pv('au_c_tw_pi')*d.pe_pi_gap.data + pv('au_c_tw_yh')*d.pe_yh.data;
y = dlc - E - ec*tg - l1*L(dlc, 1);
wt = g('AU_WT_H_REAL_GAP'); yg = g('AU_Y_GAP'); tr = g('AU_TR_H_REAL_GAP'); ug = g('AU_U_GAP');
els = g('AU_ELS_L'); xr = g('X_AU_DELSREF'); cw = L([nan; diff(els)], 1) - xr;
p('row CW''s term on history (the lagged trend step less its reference): max |.| %.2e (zero by construction)\n', max(abs(cw(isfinite(cw)))));
X3 = [yg, L(wt, 1) - L(wt, 2), L(tr, 1) - L(tr, 2)]; du = [nan; diff(ug)];
n3 = {'Y_GAP (b3_c)', 'dWT(-1) (alpha_c_wb)', 'dTR(-1) (au_c_trwb)'}; a3 = cellfun(pv, {'b3_c', 'alpha_c_wb', 'au_c_trwb'});
cov = ismember(q, {'2020Q1', '2020Q2', '2020Q3', '2020Q4', '2021Q1', '2021Q2', '2021Q3', '2021Q4'});
ok0 = all(isfinite([y X3 du L(du, 1)]), 2); one = ones(n, 1);
p('record point: EC %.4f, L1 %.4f | sample %s..%s (%d q) | sd y %.5f | live legs: %s | AU_U_GAP is PERCENT class (pp): a coefficient is per pp\n', ec, l1, ...
  q{find(ok0, 1)}, q{find(ok0, 1, 'last')}, sum(ok0), std(y(ok0)), sprintf('%+.6g ', a3));
for xc = [false true]
    lab = 'FULL SAMPLE'; if xc, lab = 'EX-2020Q1-2021Q4 (one dummy per quarter) -- GOVERNING'; end
    D = local_dum(xc, cov & ok0, n); r = ok0;
    p('\n================ %s ================\n', lab);
    [b0, se0, sn0, s0, T] = ols(y(r), [one(r) X3(r, :) D(r, :)]);
    p('S0 the three live legs free (T %d, SSR %.4e)\n', T, s0);
    for j = 1:3, k = j + 1; p('    %-22s %+9.5f  OLS t %+6.2f | NW(4) t %+6.2f | imposed %+9.5f: t against it %+6.2f (NW %+6.2f)\n', n3{j}, b0(k), b0(k)/se0(k), b0(k)/sn0(k), a3(j), (b0(k) - a3(j))/se0(k), (b0(k) - a3(j))/sn0(k)); end
    yl = y - X3*a3(:); [bl, ~, ~, sl] = ols(yl(r), [one(r) D(r, :)]);
    p('    the three legs AT their imposed values: SSR %.4e; BIC change against S0 %+.2f (positive = the imposed values fit worse; 3 fewer parameters)\n', sl, T*log(sl/s0) - 3*log(T)); %#ok<ASGLU>
    C = {'S1 + d(unemployment gap)',            [X3 du],            {'Y_GAP', 'dWT(-1)', 'dTR(-1)', 'dU'};
         'S2 + d(unemployment gap)(-1)',        [X3 L(du, 1)],      {'Y_GAP', 'dWT(-1)', 'dTR(-1)', 'dU(-1)'};
         'S3 dU in place of the output gap',    [du X3(:, 2:3)],    {'dU', 'dWT(-1)', 'dTR(-1)'};
         'S4 dU and dU(-1), no output gap',     [du L(du, 1) X3(:, 2:3)], {'dU', 'dU(-1)', 'dWT(-1)', 'dTR(-1)'};
         'S5 transfers leg dropped',            X3(:, 1:2),         {'Y_GAP', 'dWT(-1)'};
         'S6 labour and transfers legs dropped', X3(:, 1),          {'Y_GAP'};
         'S7 dU only',                          du,                 {'dU'};
         'S9 transfers change CURRENT, not lagged',  [X3(:, 1:2) tr - L(tr, 1)], {'Y_GAP', 'dWT(-1)', 'dTR(0)'};
         'S10 transfers change current AND lagged',  [X3 tr - L(tr, 1)],         {'Y_GAP', 'dWT(-1)', 'dTR(-1)', 'dTR(0)'};
         'S11 labour change CURRENT, not lagged',    [X3(:, 1) wt - L(wt, 1) X3(:, 3)], {'Y_GAP', 'dWT(0)', 'dTR(-1)'};
         'S12 both changes current',                 [X3(:, 1) wt - L(wt, 1) tr - L(tr, 1)], {'Y_GAP', 'dWT(0)', 'dTR(0)'}};
    for c = 1:size(C, 1)
        Z = [one(r) C{c, 2}(r, :) D(r, :)]; [b, se, sn, s1] = ols(y(r), Z); k = size(C{c, 2}, 2);
        t = ''; for j = 1:k, t = [t sprintf('%s %+.5f (t %+.2f, NW %+.2f) | ', C{c, 3}{j}, b(j+1), b(j+1)/se(j+1), b(j+1)/sn(j+1))]; end %#ok<AGROW>
        p('%-38s %sBIC against S0 %+.2f\n', C{c, 1}, t, T*log(s1/s0) + (k - 3)*log(T));
    end
    % the speed left free (sizing only)
    yf = y + ec*tg; [bf, sef, snf] = ols(yf(r), [one(r) tg(r) X3(r, :) du(r) D(r, :)]);
    p('S8 speed free, with dU (sizing; not PAC-consistent): speed %+.4f (t %+.2f, NW %+.2f; against %.2f: t %+.2f) | Y_GAP %+.4f (t %+.2f) | dWT(-1) %+.4f (t %+.2f) | dTR(-1) %+.4f (t %+.2f) | dU %+.5f (t %+.2f)\n', ...
      bf(2), bf(2)/sef(2), bf(2)/snf(2), ec, (bf(2) - ec)/sef(2), bf(3), bf(3)/sef(3), bf(4), bf(4)/sef(4), bf(5), bf(5)/sef(5), bf(6), bf(6)/sef(6));
end
p('\nreading: BIC = T*log(SSR/SSR_S0) + (k - 3)*log(T) on the same rows; negative favours the candidate. The output-gap and unemployment legs are\n');
p('contemporaneous, so OLS is biased toward finding them (both contain consumption''s own shock): this test sizes, it does not set.\n');
p('\nHH SR T0: DONE\n'); fclose(fid);
end

function say(fid, varargin), fprintf(fid, varargin{:}); fprintf(varargin{:}); end
function D = local_dum(xc, mask, n)
D = zeros(n, 0); if ~xc, return, end
ix = find(mask); D = zeros(n, numel(ix)); for k = 1:numel(ix), D(ix(k), k) = 1; end
end
function [b, se, sen, ssr, T] = ols(y, X)
b = X\y; e = y - X*b; T = numel(y); k = size(X, 2); ssr = e'*e; XXi = inv(X'*X);
se = sqrt(diag((ssr/(T - k))*XXi));
Xe = X.*e; S = Xe'*Xe; for l = 1:4, G = Xe(l+1:end, :)'*Xe(1:end-l, :); S = S + (1 - l/5)*(G + G'); end
sen = sqrt(diag(XXi*S*XXi));
end
