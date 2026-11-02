% dv_t0 -- row DV (PREREG.md bars 3 and 4): the arms of cp_t0.m on a tree carrying the row as an equation, no strip. CWD = auspac/model, called by name. ENV DV_OUT.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'dv_t0: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 80;
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
rs = (lastB+1):(lastB+T); run = @(X) auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
J = @(n) find(strcmp(exonB,n),1); X = innov0B.data;
sh = @(names,vals) addshock(X, cellfun(J,names,'UniformOutput',false), vals);
Xp = X; Xp(1:T,J('AU_PITAR_DEV')) = Xp(1:T,J('AU_PITAR_DEV')) + 0.25;
Arms = {'eps_pibar',sh({'res_AU_PIBAR'},0.25); 'eps_pibar_perm',Xp; 'eps_i',sh({'res_AU_I_GAP','res_bs_i_gap'},[0.25 0.25]); 'eps_c',sh({'res_AU_HH_COR'},0.018926841); 'eps_s',sh({'res_AU_S_GAP','res_bs_s_gap'},[-9.9057861 -9.9057861]); 'eps_tot',sh({'res_AU_PCOM_BAR'},0.1); 'eps_pQ',sh({'res_AU_PQ_NM'},0.01); 'base',X};
V = {'AU_VN_DW','AU_Q_DW','AU_YER','AU_Y_GAP','AU_U_GAP','AU_MARGIN_NM','AU_VN_NM','AU_VN_NM_H','AU_YEN','AU_GVAN','AU_PI_AU','AU_I_GAP','AU_HH_COR','AU_Q_NM'};
fid = fopen(getenv('DV_OUT'),'w'); c = onCleanup(@() fclose(fid)); fprintf(fid,'arm,q,%s\n', strjoin(V,','));
for a = 1:size(Arms,1)
    s = run(Arms{a,2}); D = zeros(T,numel(V));
    for i = 1:numel(V), D(:,i) = s{V{i}}(rs).data; end
    for t = 1:T, fprintf(fid,'%s,%d,%s\n', Arms{a,1}, t, strjoin(arrayfun(@(v) sprintf('%.17g',v), D(t,:), 'UniformOutput', false), ',')); end
end
fprintf('DV T0: DONE\n');
function Y = addshock(X, js, vals)
Y = X; for i = 1:numel(js), assert(~isempty(js{i}),'dv_t0: a shock is not exogenous'); Y(1,js{i}) = Y(1,js{i}) + vals(i); end
end
