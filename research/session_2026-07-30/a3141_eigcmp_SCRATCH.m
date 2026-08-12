% a3141_eigcmp_SCRATCH.m -- AUDIT SCRATCH (session 2026-07-30, claim audit on au_pac.mod L3141).
% Runs the control copy and the rho_s-restored copy SEQUENTIALLY in one MATLAB session and prints
% the top explosive/near-explosive eigenvalues of each, so the question "does BK fail, or does the
% root merely move?" is answered with the spectrum rather than with a pass/fail bit.
% Does NOT touch au_pac.mod. Writes a3141_eigcmp_SCRATCH_out.txt.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
mods = {'au_pac_A3141ctl_SCRATCH.mod','au_pac_A3141rhos_SCRATCH.mod'};
labs = {'CONTROL (rho_s absent, = live au_pac.mod)','TEST (rho_s*s_gap(-1) restored)'};
regs = {'-DREGIME=2','-DREGIME=1'};
rnm  = {'HYBRID','full-MCE'};
L = {};
L{end+1} = '===== A3141 claim audit: spectrum comparison, rho_s in the PVMODE_iuip==1 s_gap branch =====';
for r = 1:numel(regs)
    L{end+1} = '';
    L{end+1} = sprintf('---------- %s (%s) ----------', rnm{r}, regs{r});
    for m = 1:numel(mods)
        clear oo_ M_;
        eval(['dynare ' mods{m} ' ' regs{r} ' nograph nolog']);
        ev = oo_.dr.eigval; ev = ev(isfinite(ev));
        a  = sort(abs(ev),'descend');
        nex = sum(a > 1 + 1e-6);
        L{end+1} = sprintf('%-45s  n_exp=%2d  nsfwrd=%2d  max|eig|=%.9f', labs{m}, nex, M_.nsfwrd, a(1));
        L{end+1} = sprintf('    top 12 |eig|: %s', sprintf('%.6f ', a(1:min(12,numel(a)))));
        % how many roots sit inside (0.99, 1.00] -- the unit-root accumulator crowd
        L{end+1} = sprintf('    roots in (0.99,1+1e-6]: %d   roots in [0.70,0.85]: %d', ...
                           sum(a>0.99 & a<=1+1e-6), sum(a>=0.70 & a<=0.85));
    end
end
% reference roots
L{end+1} = '';
L{end+1} = 'Analytic reference roots (from the committed gate''s own derivation):';
try
    pn = M_.param_names; pv = M_.params;
    g = @(s) pv(find(strcmp(pn,s),1));
    L{end+1} = sprintf('    1/beta_uip = %.9f   1/kappa_10 = %.9f   1/beta_c = %.9f   1/beta_w = %.9f', ...
        1/g('beta_uip'), 1/g('kappa_10'), 1/g('beta_c'), 1/g('beta_w'));
    L{end+1} = sprintf('    HYBRID band = max(1/disc)*(1+1e-3) = %.9f', max([1/g('beta_uip') 1/g('kappa_10') 1/g('beta_c') 1/g('beta_w')])*1.001);
    L{end+1} = sprintf('    rho_s = %.6f   1/(1-rho_s) = %.6f', g('rho_s'), 1/(1-g('rho_s')));
catch ME
    L{end+1} = ['    (param lookup failed: ' ME.message ')'];
end
txt = strjoin(L, '\n');
fprintf('\n%s\n', txt);
fid = fopen('a3141_eigcmp_SCRATCH_out.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);
