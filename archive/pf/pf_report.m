function pf_report(run_name, varargin)
% PF_REPORT  render a saved pf_run scenario as a deviation table (scenario exhibit).
%
%   pf_report('e1_mp100')                 -- headline variable set
%   pf_report('e1_mp100', {'yhat_au',...}) -- custom variable list
%
% Reads pf/runs/<run_name>.mat (bare load resolves via path when CWD=archive/ -- but runs/
% artefacts are written prefixed, so read prefixed too). Writes
% pf/runs/<run_name>_report.txt.
%
% Deviations are from the detrended steady state; the LT trend re-application (offline BGP
% re-trend via the log_trend_var growth factors, design D3) is a Phase-2 deliverable and NOT
% done here -- gap/deviation objects are trend-free by construction.
%
% R6: PF paths are SCENARIO EXHIBITS, NEVER GATE EVIDENCE.

r = load(sprintf('pf/runs/%s.mat', run_name));
names = r.endo_names; if iscell(names{1}), names = names{1}; end

if nargin > 1
    vlist = varargin{1};
else
    vlist = {'yhat_au','pi_au','i_au','i_10y','s_gap','u_gap','dln_c','dln_ib','dln_ih', ...
             'ln_C','ln_IB','ln_IH','ln_Q','pi_w','piQ','yhat_nm','pcom_gap','ibar'};
end
qs = [1 2 4 8 12 20 40 80 120 200];
qs = qs(qs <= size(r.dev,2));

fid = fopen(sprintf('pf/runs/%s_report.txt', run_name), 'w');
fprintf(fid, 'PF scenario exhibit: %s  (solved %s, regime %d, %dq horizon, converged=%d)\n', ...
        run_name, r.stamp, r.scen.regime, r.scen.periods, r.converged);
fprintf(fid, 'R6: scenario exhibit, NEVER gate evidence. Deviations from detrended SS.\n\n');
fprintf(fid, '%-16s', 'var');
for q = qs, fprintf(fid, '%10s', sprintf('Q%d', q)); end
fprintf(fid, '\n');
for k = 1:numel(vlist)
    iv = find(strcmp(names, vlist{k}));
    if isempty(iv), continue; end
    fprintf(fid, '%-16s', vlist{k});
    fprintf(fid, '%10.4f', r.dev(iv, qs));
    fprintf(fid, '\n');
end
fclose(fid);
fprintf('pf_report: wrote pf/runs/%s_report.txt\n', run_name);
end
