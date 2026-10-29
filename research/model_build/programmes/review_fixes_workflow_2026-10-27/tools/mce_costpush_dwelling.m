function mce_costpush_dwelling(out)
% mce_costpush_dwelling -- DIAGNOSTIC for R377's D3 cell (MCE eps_pQ_nm / dwelling_investment_pct flipped -0.3238 @Q10 -> +0.3233 @Q4).
% Re-solves the class table's MCE eps_pQ_nm arm exactly as class_table_probe.m does (pf_exhibit_setup(200), the no-shock reference, the
% arm with shape 'res' at the pin-file size /100) and prints the dwelling path and its drivers at Q1..Q24, so the cell can be read as a
% path (two lobes?) rather than a peak. CONTROL C0: the peak over the inner window reproduces the report's +0.3233 @Q4 to 1e-3.
% Token 'MCE COSTPUSH DWELLING: DONE'.
addpath('/Users/davidstephan/Documents/AUSPAC/auspac'); addpath(auspac_paths('dynare')); dynare_config; set(0,'DefaultFigureVisible','off');
root = '/Users/davidstephan/Documents/AUSPAC/auspac'; for d = {'', 'probes', 'parity', 'gates', 'model'}, addpath(fullfile(root, d{1})); end
cd(fullfile(root, 'model')); global M_ %#ok<GVMIS>
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('MCE COSTPUSH DWELLING | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
pintxt = fileread(fullfile(root, 'ported', 'CURRENT_IRF_PINS.txt'));
tpq = regexp(pintxt, '--\s*([0-9.]+)pp cost-push eps_pQ_nm', 'tokens', 'once'); imp = str2double(tpq{1})/100;
ARMS = shock_defs('class'); sh = ARMS(strcmp({ARMS.cert}, 'eps_pQ_nm'));
T = 200; W = 160; S0 = pf_exhibit_setup(T); mlP = S0.mlP;
b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul; [oo0, d0] = pf_solve_auspac(T, S0.a, b0);
a = S0.a; a.ishk = find(ismember(S0.xnames, sh.exo)); a.shock = imp; a.shape = [1; zeros(T-1,1)];
b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul; [oo1, d1] = pf_solve_auspac(T, a, b1);
p('no-shock relres %.2e ok %d | shock relres %.2e ok %d | size %.6g\n', d0.relres, d0.ok, d1.relres, d1.ok, imp);
en = cellstr(M_.endo_names); g = @(oo, v) oo.endo_simul(strcmp(en, v), mlP+(1:T))';
dl = @(v) 100*(log(g(oo1, v)) - log(g(oo0, v))); dd = @(v) g(oo1, v) - g(oo0, v);
ih = dl('AU_IH'); [~, qm] = max(abs(ih(1:W))); c0 = abs(ih(qm) - 0.3233) < 1e-3;
p('C0: peak %+.4f @Q%d vs report +0.3233 @Q4 -> %d\n\n', ih(qm), qm, c0);
q = 1:24; p('%-26s %s\n', 'quarter', sprintf(' %6d', q));
R = {'dwelling investment %', ih; 'policy rate pp ann', 4*dd('AU_I_GAP'); 'inflation gap pp ann', 4*dd('AU_PI_GAP'); ...
     'output gap pp', 100*dd('AU_Y_GAP'); 'unemployment gap pp', dd('AU_U_GAP'); 'market hours %', dl('AU_L_MKT'); 'house price gap (raw)', dd('AU_PH_GAP'); 'dwelling target x100', 100*dd('AU_IH_TARGET')};
for i = 1:size(R,1), x = R{i,2}; p('%-26s %s\n', R{i,1}, sprintf(' %+6.3f', x(q))); end
[mx, qx] = max(ih(1:W)); [mn, qn] = min(ih(1:W)); p('\npositive lobe %+.4f @Q%d | negative lobe %+.4f @Q%d | ratio %.3f\n', mx, qx, mn, qn, abs(mn)/mx);
p('MCE COSTPUSH DWELLING: %s\n', ternary(c0, 'DONE', 'CONTROL FAILED'));
end
function s = ternary(c, a, b), if c, s = a; else, s = b; end, end
