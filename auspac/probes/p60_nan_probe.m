% p60_nan_probe — which joint equations evaluate to NaN at calibrateresiduals (P60 abort)
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare')); dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath'))); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'gates'));
cd(fullfile(root,'model'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
dbase = dseries(fullfile(root,'data','dbase_updated.mat'));
for r = {'res_AU_HH_COR','res_AU_PQ_NM','res_AU_W','res_AU_HD_GAP'}, try, dbase{r{1}} = []; end, end
% mirror auspac_baseline's residual drops
L = fileread(fullfile(root,'parity','auspac_baseline.m'));
toks = regexp(L, "dbase\{'(res_[A-Z_0-9]+)'\}\s*=\s*\[\];", 'tokens');
for k = 1:numel(toks), try, dbase{toks{k}{1}} = []; end, end
dbase = equation.evaluate(dbase, pe_eval_names());
dbase = dbase(dates('1994Q1'):dbase.dates(end));
mv = intersect(dbase.name, [M_.endo_names; M_.exo_names]);
obs = all(isfinite(dbase{mv{:}}.data), 2);
last = dbase.dates(find(obs,1,'last')); firstinv = max(dates('1995Q1'), dbase.dates(find(obs,1,'first')));
fprintf('window %s..%s\n', char(firstinv), char(last));
[dbase, info] = checkdatabaseforinversion(dbase(firstinv:last), M_);
db = dbase(firstinv+2:last);
ydata = db{info.endonames{:}}.data;
exo_in = intersect(info.exonames, db.name);
residuals = dseries(NaN(db.nobs, length(info.residuals)), db.init, info.residuals);
allx = [db{exo_in{:}}, residuals]; allx = allx{info.exonames{:}}; xdata = allx.data;
n = size(ydata,2); y = [ydata(1,:)'; ydata(2,:)'; NaN(n,1)];
r = feval([M_.fname '.dynamic_resid'], y, xdata(2,:), M_.params, zeros(n,1));
idr = find(isnan(r)); fprintf('NaN equations: %d ; residuals: %d\n', numel(idr), numel(info.residuals));
for i = idr'
  nm = ''; for t = 1:size(M_.equations_tags,1), if M_.equations_tags{t,1}==i && strcmp(M_.equations_tags{t,2},'name'), nm = M_.equations_tags{t,3}; end, end
  fprintf('  eq %3d  %s\n', i, nm);
end
% which endo are NaN in the first two rows of the window?
bad = info.endonames(any(isnan(ydata(1:2,:)),1)); fprintf('endo NaN in rows 1-2: %s\n', strjoin(bad, ' '));
