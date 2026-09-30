%% beta_uip_sweep.m -- the determinacy constraint curve in beta_uip (HYBRID), for the scoped pass.
%
% WHY. fx_root_probe showed beta_uip owns the HYBRID jumper root by three orders of magnitude
% (d|root| = -1.07e-02 per +1%, vs +3.5e-05 for the next-largest). If the root were exactly the UIP
% PV recursion's own root, 1/beta_uip, then d|root|/dbeta = -1/beta^2 and a +1% move (dbeta =
% 0.0092) would give -1.09e-02 -- which is what was measured. THAT IS A HYPOTHESIS, not a fact:
% 1/0.92 = 1.086957 while the measured root is 1.089419, so the two are close but NOT equal.
% This file settles it by sweeping and reading the whole curve.
%
% WHAT IT REPORTS, per beta_uip: max|eig|, 1/beta_uip for comparison, and the DETERMINACY COUNT
% n_exp vs nsfwrd -- which is the thing that actually matters. A jumper root is SUPPOSED to be
% explosive, so a rising max|eig| is not per se a failure; BK fails when the COUNT breaks.
% The advisory "39.2% of the margin consumed" line in check_bk compares max|eig| against a
% one-ray verified-determinate point (1.2311) and could badly mislead here if the root is
% mechanically 1/beta_uip.
%
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "beta_uip_sweep"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS'); if isempty(flags), flags = '-DREGIME=2'; end
eval(['dynare au_pac.mod ' flags ' nograph']);

n = M_.endo_nbr; ys = oo_.dr.ys; nfwd = M_.nsfwrd;
yy0 = repmat(ys,3,1); x0 = zeros(1,M_.exo_nbr);
ip = find(strcmp(cellstr(M_.param_names),'beta_uip'),1);
p0 = M_.params; I = eye(n); Z = zeros(n);

grid = [0.0912 0.20 0.35 0.50 0.65 0.75 0.85 0.90 0.92 0.95 0.97];
L = {};
L{end+1} = '=========== beta_uip sweep: the HYBRID determinacy constraint curve ===========';
L{end+1} = sprintf('flags: %s   nsfwrd = %d   (BK needs n_exp == nsfwrd)', flags, nfwd);
L{end+1} = '  0.0912 is ECB-BASE WP2315 Table B.4 alpha_s -- ⚠ A DIFFERENT OBJECT, see the scoping note.';
L{end+1} = '';
L{end+1} = '  beta_uip     max|eig|      1/beta_uip    n_exp   BK(n_exp==nsfwrd)';
for b = grid
    M_.params = p0; M_.params(ip) = b;
    g1 = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    A = [g1(:,2*n+1:3*n), Z; Z, I];
    B = [-g1(:,n+1:2*n), -g1(:,1:n); I, Z];
    ev = eig(B, A); ev = ev(isfinite(ev));
    ne = sum(abs(ev) > 1 + 1e-6);
    L{end+1} = sprintf('  %7.4f   %11.6f   %11.6f   %5d   %s', ...
        b, max(abs(ev)), 1/b, ne, string(ne == nfwd));
end
M_.params = p0;
L{end+1} = '';
L{end+1} = 'READING: if max|eig| tracks 1/beta_uip the root IS the UIP PV recursion''s own root, and';
L{end+1} = '  "max|eig| rising" is then a MECHANICAL consequence of damping the forward term, NOT';
L{end+1} = '  evidence of approaching indeterminacy. The BK column is the real constraint.';
txt = strjoin(L, newline); fprintf('\n%s\n', txt);
fid = fopen('diagnostics/beta_uip_sweep_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);
