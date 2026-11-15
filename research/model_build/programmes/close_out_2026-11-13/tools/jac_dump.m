% jac_dump -- audit 2 (2026-11-15, programme CO): the dynamic Jacobian of the R0 joint on the no-shock path at one quarter, as triplets,
% for the path-multiplicity audit (tools/path_audit.py). CWD = auspac/model. ENV: JD_OUT (output folder), JD_Q (quarter, default 40).
% Writes jac.csv (eq,col,val; col 1..n = lag, n+1..2n = current, 2n+1..3n = lead, 3n+1.. = exogenous), endo.csv (name,value at the
% quarter), exo.csv (name,value). A read: nothing in the model or the record is touched.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'jac_dump: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ oo_ %#ok<NUSED>
out = getenv('JD_OUT'); assert(~isempty(out), 'jac_dump: set JD_OUT');
T = 80; q = 40; if ~isempty(getenv('JD_Q')), q = str2double(getenv('JD_Q')); end
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
sim0 = auspac_simul_bw(initB, T, innov0B);
sim0 = feval([M_.fname '.dynamic_set_auxiliary_series'], sim0, M_.params);   % the auxiliary lags, leads and differences
n = M_.endo_nbr; nm = M_.endo_names; Y = nan(3, n); miss = {};
for i = 1:n
    if any(strcmp(sim0.name, nm{i})), v = sim0{nm{i}}; Y(:,i) = v(lastB+q-1:lastB+q+1).data; else, miss{end+1} = nm{i}; end %#ok<SAGROW>
end
fprintf('JAC_DUMP: %d of %d endogenous found on the path; missing %d\n', n-numel(miss), n, numel(miss));
x = zeros(M_.exo_nbr,1); [tf,loc] = ismember(M_.exo_names, exonB); xd = innov0B.data; x(tf) = xd(q, loc(tf));
y3 = [Y(1,:)'; Y(2,:)'; Y(3,:)']; y3(isnan(y3)) = 0;
ss = oo_.steady_state; if isempty(ss), ss = zeros(n,1); end
r = feval([M_.fname '.dynamic_resid'], y3, x, M_.params, ss);
g1 = feval([M_.fname '.dynamic_g1'], y3, x, M_.params, ss, M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr);
[~, iw] = max(abs(r)); fprintf('JAC_DUMP: max |residual| at the quarter %.3e (equation %d)\n', max(abs(r)), iw);
[ii, jj, vv] = find(g1);
fid = fopen(fullfile(out,'jac.csv'),'w'); fprintf(fid,'eq,col,val\n'); fprintf(fid,'%d,%d,%.17g\n', [ii jj vv]'); fclose(fid);
fid = fopen(fullfile(out,'endo.csv'),'w'); fprintf(fid,'name,lag,cur,lead,resid\n'); for i = 1:n, fprintf(fid,'%s,%.17g,%.17g,%.17g,%.3e\n', nm{i}, Y(1,i), Y(2,i), Y(3,i), r(min(i,numel(r)))); end, fclose(fid);
fid = fopen(fullfile(out,'exo.csv'),'w'); fprintf(fid,'name,value\n'); for i = 1:M_.exo_nbr, fprintf(fid,'%s,%.17g\n', M_.exo_names{i}, x(i)); end, fclose(fid);
fprintf('JAC_DUMP: DONE n=%d nnz=%d q=%d\n', n, numel(vv), q);
