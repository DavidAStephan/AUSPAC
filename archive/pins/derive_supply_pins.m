% derive_supply_pins.m -- INDEPENDENT CROSS-CHECK of the supply-side multiplier pins, using
% the check_bk_var linearised T/R machinery.
%   Exp 1: +1% permanent population level -- one-off eps_pop_bar = 0.01*(1-rho_pop)
%          (dln_pop_bar AR(1) cumulates to eps/(1-rho) in the level).
%   Exp 2: +1% permanent trend hours -- rho_hstar overridden to 1 (permanent step),
%          one-off eps_hstar = 0.01.
%   Also: year-ended CPI trough for the 100bp monetary shock (4q rolling sum of pi_au).
%
% STATUS (2026-07-25, NEXT_STEPS 1.1): no longer the source of the supply pin section --
% archive/repin_irf.m emits it as part of a single end-to-end regeneration of
% CURRENT_IRF_PINS.txt, so the hand-re-append step is retired. Kept because it builds T and R
% through its own code path, making a run an independent reproduction rather than a duplicate.
% It now ASSERTS against the pin file and errors on divergence; repin_irf.m is authoritative.
%
% NOTE: repin_irf.m additionally pins a third permanent experiment (+1% labour-augmenting
% TFP via a one-off eps_lambdaN_LR = 0.01 into the random-walk level). It is not reproduced
% here; this script covers the two margins it has always covered.
%
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "derive_supply_pins"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n  = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys;

function [T,R] = buildTR(M_, ys, n, ne)
    yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
    g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    J0 = g1(:, n+1:2*n); Jm1 = g1(:, 1:n); Jexo = g1(:, 3*n+1:3*n+ne);
    T = -(J0 \ Jm1); R = -(J0 \ Jexo);
end

H = 200;
gvi = @(v) find(strcmp(M_.endo_names,v),1);
iQ = gvi('ln_Q'); ipi = gvi('pi_au');

% ---- Exp 1: +1% pop (current rho_pop) ----
[T,R] = buildTR(M_, ys, n, ne);
rho_pop_val = M_.params(strcmp(M_.param_names,'rho_pop'));
jp = find(strcmp(M_.exo_names,'eps_pop_bar'),1);
sh = 0.01*(1-rho_pop_val);
Y = zeros(n,H); Y(:,1) = R(:,jp)*sh; for t=2:H, Y(:,t)=T*Y(:,t-1); end
q = Y(iQ,:)*100;
pop_q40 = q(40); pop_q200 = q(200);
fprintf('\n+1%% pop (eps_pop_bar one-off %.6f, rho_pop=%.4f): ln_Q @Q40 %+.3f%% ; @Q200 %+.3f%% ; LR ratio %.3f\n', sh, rho_pop_val, q(40), q(200), q(200)/1.0);

% ---- Exp 2: +1% trend hours (rho_hstar := 1) ----
ih = find(strcmp(M_.param_names,'rho_hstar'),1);
old = M_.params(ih); M_.params(ih) = 1.0;
[T2,R2] = buildTR(M_, ys, n, ne);
jh = find(strcmp(M_.exo_names,'eps_hstar'),1);
Y = zeros(n,H); Y(:,1) = R2(:,jh)*0.01; for t=2:H, Y(:,t)=T2*Y(:,t-1); end
q = Y(iQ,:)*100;
hst_q40 = q(40); hst_q200 = q(200);
fprintf('+1%% trend hours (eps_hstar 0.01, rho_hstar:=1 override): ln_Q @Q40 %+.3f%% ; @Q200 %+.3f%% ; LR ratio %.3f\n', q(40), q(200), q(200)/1.0);
M_.params(ih) = old;

% ---- year-ended CPI trough, 100bp eps_i ----
[T,R] = buildTR(M_, ys, n, ne);
stdv = sqrt(diag(M_.Sigma_e)); ji = find(strcmp(M_.exo_names,'eps_i'),1);
Y = zeros(n,H); Y(:,1) = R(:,ji)*stdv(ji)*(0.25/stdv(ji)); for t=2:H, Y(:,t)=T*Y(:,t-1); end
piv = Y(ipi,:);   % percent-class %/q, no x100
ye = piv(4:end) + piv(3:end-1) + piv(2:end-2) + piv(1:end-3);
[ym,yq] = min(ye);
ye_first = ye(1); ye_trough = ym; ye_troughq = yq+3;
fprintf('100bp eps_i: year-ended CPI %+.3f pp @Q4 (first-year) ; rolling trough %+.4f pp @Q%d (4q sum of pi_au)\n', ye_first, ym, yq+3);

%% ---- cross-check against CURRENT_IRF_PINS.txt ----
TOL = 5e-4;   % pins are printed to 3dp
fprintf('\n== cross-check vs CURRENT_IRF_PINS.txt ==\n');
pinfile = fullfile(fileparts(mfilename('fullpath')), 'CURRENT_IRF_PINS.txt');
nfail = 0;
if exist(pinfile,'file') ~= 2
    fprintf('SKIP: %s not found -- run repin_irf.m first\n', pinfile);
else
    pt = fileread(pinfile);
    chk = @(label, pat, varargin) local_cmp(pt, label, pat, TOL, varargin{:});
    % NB: match up to "ln_Q @Q40" non-greedily WITHIN the line -- the hours pin line contains
    % "rho_hstar:=1", so a [^:]* guard stops at that colon and never matches.
    nfail = nfail + chk('+1% pop', ...
        '\+1% pop[^\n]*?ln_Q @Q40\s*([-+0-9.]+)%\s*;\s*@Q200\s*([-+0-9.]+)%', pop_q40, pop_q200);
    nfail = nfail + chk('+1% hours', ...
        '\+1% trend hours[^\n]*?ln_Q @Q40\s*([-+0-9.]+)%\s*;\s*@Q200\s*([-+0-9.]+)%', hst_q40, hst_q200);
    nfail = nfail + chk('year-ended CPI', ...
        '100bp eps_i:\s*year-ended CPI\s*([-+0-9.]+)\s*pp @Q4[^;]*;\s*rolling year-ended trough\s*([-+0-9.]+)\s*pp @Q(\d+)', ...
        ye_first, ye_trough, ye_troughq);
end

if nfail > 0
    error('derive_supply_pins:mismatch', ...
        '%d supply pin(s) disagree with CURRENT_IRF_PINS.txt -- re-run repin_irf.m (authoritative)', nfail);
else
    fprintf('\nSUPPLY PIN CROSS-CHECK: PASS\n');
end

function bad = local_cmp(pt, label, pat, tol, varargin)
    bad = 0;
    tok = regexp(pt, pat, 'tokens', 'once');
    if isempty(tok)
        fprintf('  %-16s FAIL: no matching pin line\n', label); bad = 1; return;
    end
    got = cellfun(@str2double, tok);
    want = cell2mat(varargin);
    if numel(got) ~= numel(want)
        fprintf('  %-16s FAIL: pin line has %d fields, expected %d\n', label, numel(got), numel(want));
        bad = 1; return;
    end
    if all(abs(got - want) < tol)
        fprintf('  %-16s OK   (%s)\n', label, strjoin(arrayfun(@(x) sprintf('%+.4f',x), got, 'uni', 0), ' , '));
    else
        fprintf('  %-16s FAIL: pin (%s) vs here (%s)\n', label, ...
            strjoin(arrayfun(@(x) sprintf('%+.4f',x), got,  'uni', 0), ' , '), ...
            strjoin(arrayfun(@(x) sprintf('%+.4f',x), want, 'uni', 0), ' , '));
        bad = 1;
    end
end
