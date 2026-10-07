function ir2_f2_units()
% ir2_f2_units -- IR2.F2 (F5), DIAGNOSIS ONLY. For every residual of the joint model and the variable its tagged equation defines
% (pairs from the .mod, IRF2_PAIRS csv 'var,res'), measure the impact derivative d = d var(q) / d res(q) on the R0 record baseline
% (auspac_baseline(H), the scenario tool's launch), at q = 1 and q = 4, by a +h probe with the belief partner fed the same innovation (the
% scenario tool's default 'partnered' convention). condition_path.m's step X += e is exact only where d = 1; |d| = 90 is the AU_G
% overshoot (F5). Writes evidence/ir2/F2/units.csv and units_log.txt (last line 'IR2.F2 UNITS: DONE'). CWD: auspac/model.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ir2_f2_units: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'scenario'));
here = fileparts(mfilename('fullpath')); od = fullfile(here, '..', 'evidence', 'ir2', 'F2'); if ~isfolder(od), mkdir(od); end
fl = fopen(fullfile(od, 'units_log.txt'), 'w'); c1 = onCleanup(@() fclose(fl));
fc = fopen(fullfile(od, 'units.csv'), 'w'); c2 = onCleanup(@() fclose(fc));
fprintf(fc, 'var,res,partner,level_q1,d_q1,d_q4,class\n');
global M_ options_ %#ok<GVMIS,NUSED>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
H = 8; evalc('[init, innov0, exon, last] = auspac_baseline(H, struct(''res_carry'', ''rebase'', ''trend'', true));');
fprintf(fl, 'ir2_f2_units | %s | launch %s | dynatol.f %g\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), char(last), options_.dynatol.f);
P = readtable(getenv('IRF2_PAIRS'), 'Delimiter', ',', 'TextType', 'char');
X0 = innov0.data; s0 = simul_backward_model(init, H, innov0); rs = (last+1):(last+H);
assert(all(isfinite(s0.data(end-H+1:end, :)), 'all'), 'ir2_f2_units: the baseline is not finite');
h = 1e-4; n1 = 0; nn = 0;
for i = 1:height(P)
    v = P.var{i}; r = P.res{i}; k = strfind(v, '->'); if ~isempty(k), v = v(k+2:end); end
    jr = find(strcmp(exon, r)); if isempty(jr) || ~ismember(v, s0.name), fprintf(fl, 'skip %s / %s (not exogenous or not endogenous)\n', v, r); continue, end
    p = belief_partner(r); jp = []; pn = ''; if ~isempty(p), jp = find(strcmp(exon, p{1})); pn = p{1}; end
    d = nan(1, 2); qq = [1 4];
    for m = 1:2
        X = X0; X(qq(m), [jr jp]) = X(qq(m), [jr jp]) + h;
        try
            s1 = simul_backward_model(init, H, dseries(X, last+1, exon)); a = s1.(v)(rs(qq(m))).data; b = s0.(v)(rs(qq(m))).data;
            d(m) = (a - b) / h;
        catch
        end
    end
    lv = s0.(v)(rs(1)).data;
    if all(isfinite(d)) && all(abs(d - 1) < 1e-3), cl = 'unit'; n1 = n1 + 1; else, cl = 'NON-UNIT'; nn = nn + 1; end
    fprintf(fc, '%s,%s,%s,%.6g,%.6g,%.6g,%s\n', v, r, pn, lv, d, cl);
    if ~strcmp(cl, 'unit'), fprintf(fl, '%-22s %-22s d(q1) %+10.4g d(q4) %+10.4g  level %+.4g  %s\n', v, r, d, lv, pn); end
end
fprintf(fl, '\nunit %d, NON-UNIT %d\nIR2.F2 UNITS: DONE\n', n1, nn);
end
