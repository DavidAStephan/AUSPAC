function ir2_b2_launch()
% ir2_b2_launch -- IR2.B2 (F1): the unemployment launch dive at historical launches, decomposed by switching each launch-rebasing piece
% off in turn. R0 no-shock baseline only (the forecast evaluation's T0 tier: today's model and today's calibration, launched at an earlier
% observed quarter of the record dbase via AUSPAC_LAUNCH, an inert switch). auspac_baseline writes nothing; this writes only
% evidence/ir2/B2/launch_dive.csv and launch_log.txt.  CWD CONTRACT: auspac/model. Judge by the log's last line 'IR2.B2: DONE'.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ir2_b2_launch: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity'));
here = fileparts(mfilename('fullpath')); od = fullfile(here, '..', 'evidence', 'ir2', 'B2'); if ~isfolder(od), mkdir(od); end
fl = fopen(fullfile(od, 'launch_log.txt'), 'w'); cl = onCleanup(@() fclose(fl));
fc = fopen(fullfile(od, 'launch_dive.csv'), 'w'); cc = onCleanup(@() fclose(fc));
fd2 = fopen(fullfile(od, 'launch_distance.csv'), 'w'); cd2 = onCleanup(@() fclose(fd2));
fprintf(fd2, 'origin,Dn_pct_lastobs,Dn_pct_launch,ecm_term_pct_h1,Dn_pct_h1,dlnNmkt_h1_pct,ugap_launch\n');
fprintf(fc, 'origin,variant,status,u_launch,du_h1,du_h2,du_h4,du_h8,ugap_launch,dugap_h1,dugap_h2,dugap_h4,dugap_h8,dlnN_mkt_h1,dlnN_mkt_h2\n');
global M_ options_ %#ok<GVMIS,NUSED>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
addpath(fullfile(here, 'newton_shim'));   % diagnosis only: a failed launch prints its real Newton message
ORIG = {'2010Q1', '2013Q2', '2015Q4', '2017Q4', '2023Q2', '2026Q2'};
if ~isempty(getenv('B2_ORIGINS')), ORIG = strsplit(getenv('B2_ORIGINS'), ','); end
VAR = {'default', {}; 'tgtshift0', {'AUSPAC_REBASE_TGTSHIFT', '0'}; 'rwshift0', {'AUSPAC_REBASE_RWSHIFT', '0'}; ...
       'nadd0', {'AUSPAC_REBASE_NADD', '0'}; 'ygap0', {'AUSPAC_REBASE_YGAP', '0'}; 'carrynone', {'AUSPAC_RES_CARRY', 'none'}};
ENVS = {'AUSPAC_LAUNCH', 'AUSPAC_REBASE_TGTSHIFT', 'AUSPAC_REBASE_RWSHIFT', 'AUSPAC_REBASE_NADD', 'AUSPAC_REBASE_YGAP', 'AUSPAC_RES_CARRY'};
c0 = onCleanup(@() cellfun(@(e) setenv(e, ''), ENVS));
fprintf(fl, 'ir2_b2_launch | %s | origins %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), strjoin(ORIG, ' '));
H = 12;
for io = 1:numel(ORIG)
    for iv = 1:size(VAR, 1)
        cellfun(@(e) setenv(e, ''), ENVS);
        if ~strcmp(ORIG{io}, '2026Q2'), setenv('AUSPAC_LAUNCH', ORIG{io}); end
        kv = VAR{iv, 2}; for k = 1:2:numel(kv), setenv(kv{k}, kv{k+1}); end
        try
            [txt, init, innov0, ~, last] = evalc_baseline(H);
            s = simul_backward_model(init, H, innov0);
            u = s.AU_U((last-0):(last+H)).data; ug = s.AU_U_GAP((last-0):(last+H)).data;
            nm = s.AU_N_MKT((last-1):(last+H)).data; g = 100*diff(log(nm));
            if iv == 1   % IR2.B2 step (ii): the employment host's launch distance D_n = N_TARGET - log N_MKT and its ECM pull at h1
                ecm = M_.params(strcmp(M_.param_names, 'au_ecm_pac_n'));
                tg = s.AU_N_TARGET((last-1):(last+2)).data; lnm = log(s.AU_N_MKT((last-1):(last+2)).data);
                fprintf(fd2, '%s,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f\n', ORIG{io}, 100*(tg(1)-lnm(1)), 100*(tg(2)-lnm(2)), 100*ecm*(tg(2)-lnm(2)), ...
                    100*(tg(3)-lnm(3)), 100*(lnm(3)-lnm(2)), ug(1));
            end
            fprintf(fc, '%s,%s,ok,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f\n', ORIG{io}, VAR{iv,1}, u(1), ...
                u(2)-u(1), u(3)-u(1), u(5)-u(1), u(9)-u(1), ug(1), ug(2)-ug(1), ug(3)-ug(1), ug(5)-ug(1), ug(9)-ug(1), g(2), g(3));
            sh = regexp(txt, '[^\n]*(tgtshift|rwshift|NADD|nadd|YUP|pqshift|nmshift|D =)[^\n]*', 'match');
            fprintf(fl, '\n== %s %s: u launch %.3f, du h1 %+.3f h2 %+.3f h4 %+.3f\n%s\n', ORIG{io}, VAR{iv,1}, u(1), u(2)-u(1), u(3)-u(1), u(5)-u(1), strjoin(sh(1:min(end,12)), newline));
        catch err
            fprintf(fc, '%s,%s,FAILED,,,,,,,,,,,,\n', ORIG{io}, VAR{iv,1});
            fprintf(fl, '\n== %s %s: FAILED %s\n', ORIG{io}, VAR{iv,1}, err.message);
        end
    end
end
fprintf(fl, '\nIR2.B2: DONE\n');
end

function [txt, init, innov0, exon, last] = evalc_baseline(H)
[txt, init, innov0, exon, last] = evalc_wrap(H);
end

function varargout = evalc_wrap(H)
% capture auspac_baseline's printed rebase lines (the shifts it applies) while keeping its outputs
cmd = '[o1, o2, o3, o4] = auspac_baseline(H);';
txt = evalc(cmd); %#ok<NASGU>
varargout = {txt, o1, o2, o3, o4};
end
