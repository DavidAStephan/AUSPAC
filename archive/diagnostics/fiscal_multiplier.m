% fiscal_multiplier.m -- THE GOVERNMENT-SPENDING MULTIPLIER, measured.
%
% WHY THIS EXISTS. Nothing in the repo measured it, and the RDP quoted a GDP RESPONSE while
% calling it a multiplier (S02_overview.tex:406, corrected 2026-08-05 -- see the register).
% The two differ by the size of the spending change, which for a 1pp eps_g shock is 0.51% of
% GDP at Q4, not 1%: the response is +0.387 and the multiplier is +0.756. A model property
% that gets published needs an artefact that produces it.
%
% THE OBJECT. dY/dG in LEVEL units, built from log deviations:
%     dY/Y = dln_Q ,   dG/Y = w_gc*dln_G      =>   m(t) = dln_Q(t) / (w_gc*dln_G(t))
% The headline is the CUMULATIVE (present-value) multiplier through horizon h,
%     M(h) = sum_{s<=h} dln_Q(s) / sum_{s<=h} w_gc*dln_G(s),
% which is the horizon-robust convention the empirical literature reports and is not
% distorted by the shape of the spending path the way a peak-on-peak ratio is.
%
% eps_g is applied as a UNIT shock, deliberately: a multiplier is scale-free, so the
% calibrated stderr must not enter. That is also why this is NOT comparable to the
% CURRENT_IRF_PINS entries, which are scaled to the "1pp govt eps_g" convention.
%
% ⚠ WHAT THIS IS NOT. It is not evidence about the TRUE Australian multiplier. It reports what
% THIS model does, so the number can be compared against external estimates by a reader who
% has them. No external benchmark is asserted here, because none is held in this repo.
%
% Read-only w.r.t. the model. Self-locating report. CONCURRENCY: owns archive/au_pac/ and
% +au_pac/ -- NEVER run concurrently with another gate/pin/diagnostic.
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "fiscal_multiplier"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr;
row = @(v) find(strcmp(M_.endo_names,v),1);
P   = @(p) M_.params(find(strcmp(M_.param_names,p),1));

assert(isfield(oo_,'dr') && ~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:))), ...
       'fiscal_multiplier: no finite decision rule -- dynare did not solve');
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'fiscal_multiplier');

w_gc = P('w_gc'); w_c = P('w_c'); w_ib = P('w_ib'); w_m = P('w_m');
dr = oo_.dr; klag = dr.order_var(M_.nstatic + (1:M_.nspred));
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;
j_g = find(strcmp(M_.exo_names,'eps_g'),1);

[sha_status, sha_out] = system('shasum -a 1 au_pac.mod');
if sha_status == 0, mod_sha1 = strtok(sha_out); else, mod_sha1 = 'UNKNOWN'; end

H = 82;
Y = zeros(n,H); Y(:,2) = R(:,j_g);
for t = 3:H, Y(:,t) = T*Y(:,t-1); end
gv = @(v) Y(row(v), :);

dY = gv('ln_Q');  dG = w_gc*gv('ln_G');
dC = w_c*gv('ln_c_level'); dI = w_ib*gv('ln_ib_level'); dM = -w_m*gv('ln_m_level');
m_t = dY ./ dG;
cum = @(h) sum(dY(2:h+2)) / sum(dG(2:h+2));

% The spending path must actually rise, or the ratio is meaningless.
assert(dG(2) > 0, 'fiscal_multiplier: eps_g did not raise government spending on impact');

L = {};
L{end+1} = '=============== GOVERNMENT-SPENDING MULTIPLIER (REGIME=0) ===============';
L{end+1} = sprintf('timestamp=%s   au_pac.mod sha1=%s', datestr(now,31), mod_sha1);
L{end+1} = sprintf('dims: %d endo / %d exo / %d param   UNIT eps_g (multipliers are scale-free)', ...
                   n, ne, M_.param_nbr);
L{end+1} = '';
L{end+1} = 'm(t) = dln_Q(t) / (w_gc*dln_G(t))          [period-by-period]';
L{end+1} = 'M(h) = sum dln_Q / sum w_gc*dln_G           [CUMULATIVE -- the headline]';
L{end+1} = '';
L{end+1} = sprintf('  impact multiplier m(0)     : %+8.4f', m_t(2));
for h = [3 7 19 39]
    L{end+1} = sprintf('  cumulative multiplier M(%2dq): %+8.4f', h+1, cum(h)); %#ok<AGROW>
end
L{end+1} = '';
L{end+1} = 'PATH -- dG and dY are shares of GDP; C, IB, M are their own GDP contributions.';
L{end+1} = sprintf('%4s %11s %11s %9s %11s %11s %11s', 'h', 'dG/Y', 'dY/Y', 'm(t)', 'w_c*dC', 'w_ib*dIB', '-w_m*dM');
for h = [0 1 2 3 5 7 11 19 39]
    k = h+2;
    L{end+1} = sprintf('%4d %+11.6f %+11.6f %+9.4f %+11.6f %+11.6f %+11.6f', ...
                       h, dG(k), dY(k), m_t(k), dC(k), dI(k), dM(k)); %#ok<AGROW>
end
L{end+1} = '';
L{end+1} = 'READING IT. The multiplier is FRONT-LOADED and decays: b0_g error-corrects ln_G back';
L{end+1} = 'to its target, so the spending impulse itself is temporary, and the long-run cumulative';
L{end+1} = 'multiplier goes to zero and slightly negative as the crowding-out legs (private';
L{end+1} = 'consumption via the ln_QN_g tax netting in c_hat, and business investment) outlast it.';
L{end+1} = 'A "modest multiplier" claim is therefore horizon-specific and must say which horizon.';
L{end+1} = '========================================================================';

outp = fullfile(fileparts(mfilename('fullpath')), 'fiscal_multiplier_report.txt');
fid = fopen(outp,'w'); fprintf(fid, '%s\n', L{:}); fclose(fid);
fprintf('%s\n', L{:});
fprintf('fiscal_multiplier: wrote %s\n', outp);
