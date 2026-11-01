% pt1_tail -- the no-shock path read for bars 2 and 3: government-deflator tail excess and the launch path. CWD = auspac/model. ENV PT1_OUT.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'pt1_tail: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 200; dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
[initB, innov0B, ~, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T); s = simul_backward_model(initB, T, innov0B);
V = {'AU_YER','AU_HH_COR','AU_M','AU_X','AU_IB_NM','AU_PQ','AU_U_GAP','AU_Y_GAP','AU_PI_G','AU_PI_M_NE','AU_PI_AU'};
f = fopen(getenv('PT1_OUT'),'w'); fprintf(f,'q,%s\n',strjoin(V,',')); D = zeros(T,numel(V)); for i = 1:numel(V), D(:,i) = s{V{i}}(rs).data; end
for t = 1:T, fprintf(f,'%d,%s\n',t,strjoin(arrayfun(@(v) sprintf('%.12g',v),D(t,:),'UniformOutput',false),',')); end
fclose(f); fprintf('PT1 TAIL: DONE\n');
