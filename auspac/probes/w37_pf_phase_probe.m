% w37_pf_phase_probe -- ladder row 3.7, ruling R35's GROUND FOR THE **PF** ROW of fx_phase_pin.txt, which row 3.7's
% first dry run measured BREACHED (ratio 0.147809 > pinned 0.000000 + tol 0.02; hump +0.018943 % @Q175 of a T = 200
% solve, `parity/pf_monetary_irf_report.txt` copied into that run's evidence). R35 licenses ONE ruled re-pin only if
%   (i)  the same path with the NFA leg's accumulated contribution REMOVED has a ratio <= the PINNED value, and
%   (ii) the new ratio is < 1.0.
% This probe measures (i). It replicates pf_monetary_irf.m's OWN experiment -- pf_exhibit_setup(200), the no-shock and
% shocked pf_solve_auspac solves warm-started the same way, the same gv/dg readers (pf_monetary_irf.m:146-208) -- and
% adds the two series the exhibit does not print, AU_NFA_GDP and AU_NFA_BAR.
% CONTROL C1-PF: the four AU_S_GAP legs accumulated through au_s_rho reproduce the solved dAU_S_GAP to 1e-10 -- the
% same identity part (A) checks on the backward model. If it fails, the leg removal in (i) is not defined and the
% probe reports NO GROUND rather than a number.
% CWD CONTRACT: CWD = auspac/model, called BY NAME (run_w37_pf_phase_probe.m).
% OUTPUT: $C3DRY_OUT/w37_pf_phase_probe_report.txt inside the dry run, else probes/w37_pf_phase_probe_report_LIVE.txt.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'w37_pf_phase_probe: CWD must be auspac/model');
root = fileparts(pwd);
od = getenv('C3DRY_OUT');
if isempty(od), report = fullfile(root, 'probes', 'w37_pf_phase_probe_report_LIVE.txt');
else, report = fullfile(od, 'w37_pf_phase_probe_report.txt'); end
fid = fopen(report, 'w'); P = @(varargin) fprintf(fid, varargin{:});
P('ROW 3.7 -- R35 ground for the PF fx_phase row (research/model_build/dd_twin_port/lean/ROW_3.7.md) -- %s\n', ...
  char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
global M_ options_ %#ok<GVMIS>
T = 200;
S = pf_exhibit_setup(T);
b0 = S.fullb; b0.guess = S.ooT0.endo_simul;
[oo0, d0] = pf_solve_auspac(T, S.a, b0);
b1 = S.fullb; b1.shock = true; if d0.ok, b1.guess = oo0.endo_simul; end
[oo1, d1] = pf_solve_auspac(T, S.a, b1);
P('solves: no-shock converged %s relres %.3e ; shocked converged %s relres %.3e (wall 1e-10)\n', ...
  string(d0.ok), d0.relres, string(d1.ok), d1.relres);
assert(d0.ok && d1.ok && d0.relres < 1e-10 && d1.relres < 1e-10, 'w37_pf_phase_probe: a PF solve did not converge');
mlP = S.mlP;
gv = @(nm, oo) oo.endo_simul(find(strcmp(M_.endo_names, nm), 1), mlP+(1:T))';
dg = @(nm) gv(nm, oo1) - gv(nm, oo0);
rho = pval('au_s_rho'); uip = pval('au_s_uip'); spi = pval('au_s_pi'); stot = pval('au_s_tot'); snfa = pval('au_s_nfa');
L1 = @(x) [0; x(1:end-1)];
acc = @(x) filter(1, [1 -rho], x);
dS = dg('AU_S_GAP'); dN = dg('AU_NFA_GDP'); dNB = dg('AU_NFA_BAR');
legs = [-uip*dg('AU_I10Y_GAP'), -stot*(dg('AU_PCOM_L') - dg('AU_PCOM_BAR')), ...
        spi*dg('AU_PI_GAP') - spi*dg('AU_PI_US_GAP'), -snfa*100*(L1(dN) - L1(dNB))];
C = [acc(legs(:,1)), acc(legs(:,2)), acc(legs(:,3)), acc(legs(:,4))];
c1pf = max(abs(dS - sum(C, 2)));
P('C1-PF: the four AU_S_GAP legs accumulated through au_s_rho reproduce the solved dAU_S_GAP to %.3e (wall 1e-10): %s\n', ...
  c1pf, string(c1pf < 1e-10));
ratio = @(x) max(max(x), 0) / max(abs(min(x)), eps);
noleg = dS - C(:, 4);
phtxt = fileread(fullfile(root, 'aux', 'fx_phase_pin.txt'));
tk = regexp(phtxt, 'PF \|\s*([-+0-9.eE]+)\s*\|\s*([-+0-9.eE]+)', 'tokens', 'once');
pinned = str2double(tk{1}); tol = str2double(tk{2});
[hw, hq] = max(dS); [tw, tq] = min(dS);
[hn, hnq] = max(noleg); [tn, tnq] = min(noleg);
P('\nWITH the NFA leg   : ratio %.6f (hump %+.6f @Q%d, trough %+.6f @Q%d)\n', ratio(dS), hw, hq, tw, tq);
P('WITHOUT it (leg''s accumulated contribution removed): ratio %.6f (hump %+.6f @Q%d, trough %+.6f @Q%d)\n', ...
  ratio(noleg), hn, hnq, tn, tnq);
P('pinned PF %.12e | tol %.3e\n', pinned, tol);
P('NFA leg at the hump quarter Q%d: %+.6f of dS %+.6f ; leg at Q1 %+.2e ; leg max %+.6f @Q%d\n', ...
  hq, C(hq, 4), dS(hq), C(1, 4), max(C(:,4)), find(C(:,4) == max(C(:,4)), 1));
P('dS  Q1..Q12: %s\n', sprintf('%+.5f ', dS(1:12)));
P('dS  Q170..Q200 every 5: %s\n', sprintf('%+.5f ', dS(170:5:200)));
P('NFA leg Q170..Q200 every 5: %s\n', sprintf('%+.5f ', C(170:5:200, 4)));
gi = c1pf < 1e-10 && ratio(noleg) <= pinned + 1e-12;
gii = ratio(dS) < 1.0;
P('\nR35 (i)  without-leg ratio %.6f <= pinned %.6f : %s\n', ratio(noleg), pinned, string(gi));
P('R35 (ii) with-leg ratio %.6f < 1.0             : %s\n', ratio(dS), string(gii));
P('R35 GROUND FOR PF: %s\n', ternary(gi && gii, 'MET -- one ruled re-pin of the PF row is licensed for 3.7''s landing battery', ...
                                     'NOT MET -- the breach stands (clause 1), R35 option (a)'));
fclose(fid); type(report);
function s = ternary(c, a, b), if c, s = a; else, s = b; end, end
