% g1_knock -- ROW RI.G step G1 (diagnosis; SCOPE_RI_G.md §3): on a T2 origin build, which re-estimated coefficient makes WALL 3's zero-residual
% counterfactual fail? Compiles the build's joint, lists every parameter that differs from the RECORD's model object, then re-runs the
% G1 diagnostic (pilot_gate_g1: WALL 3 with the consumption residual scaled, residuals RE-INVERTED from M_) with each moved estimate
% reset to the record's value. CWD = the build's auspac/model. Writes g1_knock_report.txt beside the given evidence folder.
global M_ options_ %#ok<NUSED>
evd = getenv('G1_EVD'); rec = getenv('G1_RECOBJ');
dynare('consumption_joint','nopreprocessoroutput','notime');
P0 = M_.params; J = jsondecode(fileread(rec)); Q = J.param; if iscell(Q), Q = [Q{:}]; end
names = {Q.name}; vals = [Q.value];
d = {}; for i = 1:numel(M_.param_names)
    k = find(strcmp(names, M_.param_names{i}), 1); if isempty(k), continue, end
    if abs(P0(i) - vals(k)) > 1e-6*max(1, abs(vals(k))), d(end+1, :) = {M_.param_names{i}, vals(k), P0(i)}; end %#ok<AGROW>
end
fo = fopen(fullfile(evd, 'g1_knock_report.txt'), 'w'); c = onCleanup(@() fclose('all'));
fprintf(fo, 'g1_knock | %s | build %s | %d parameters differ from the record\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), pwd, size(d,1));
for i = 1:size(d,1), fprintf(fo, '  %-40s record %+.6g  build %+.6g\n', d{i,1}, d{i,2}, d{i,3}); end
KO = [{'none'}, d(:,1)', {'ALL'}];
ko_env = getenv('G1_KO'); if ~isempty(ko_env), KO = strsplit(ko_env, ','); KO = KO(ismember(KO, [d(:,1)', {'none','ALL'}])); end   % a targeted subset
for k = 1:numel(KO)
    M_.params = P0;
    if strcmp(KO{k}, 'ALL'), for i = 1:size(d,1), M_.params(strcmp(M_.param_names, d{i,1})) = d{i,2}; end
    elseif ~strcmp(KO{k}, 'none'), i = find(strcmp(d(:,1), KO{k})); M_.params(strcmp(M_.param_names, KO{k})) = d{i,2}; end
    try
        run_gate_g1_iso();
        t = fileread(fullfile('..', 'gates', 'pilot_gate_g1_report.txt'));
        l0 = regexp(t, 'G1 lambda 0\.00 : [^\n]*', 'match', 'once'); l1 = regexp(t, 'G1 lambda 0\.10 : [^\n]*', 'match', 'once');
        fprintf(fo, 'KO %-36s | %s | %s\n', KO{k}, l1(1:min(end,70)), l0(1:min(end,110)));
    catch err
        fprintf(fo, 'KO %-36s | ERROR %s\n', KO{k}, err.message(1:min(end,140)));
    end
end
fprintf(fo, 'G1 KNOCK: DONE\n');
