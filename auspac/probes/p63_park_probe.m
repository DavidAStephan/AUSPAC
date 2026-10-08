% p63_park_probe — does the mining capacity chain PARK after a permanent commodity trend shock?
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare')); dynare_config; set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath'))); addpath(root); addpath(fullfile(root,'parity'));
cd(fullfile(root,'model')); dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
T = 200; [init, innov0, exon, last] = auspac_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
X1 = innov0.data; ishk = find(strcmp(exon,'res_AU_PCOM_BAR')); X1(1,ishk) = X1(1,ishk) + log(1.10);
sim1 = simul_backward_model(init, T, dseries(X1, last+1, exon));
rs = last+1:last+T;
d = @(v) sim1{v}(rs).data - sim0{v}(rs).data;
dl = @(v) log(sim1{v}(rs).data) - log(sim0{v}(rs).data);
fprintf('%-12s %10s %10s %10s %10s %10s\n','var','Q1','Q50','Q100','Q150','Q200');
for v = {'AU_PCOM_L','AU_PCOM_BAR','AU_DLN_KM','AU_QNM_CYC','AU_Y_GAP','AU_I_GAP','AU_PI_GAP','AU_S_GAP'}
    x = d(v{1}); fprintf('%-12s %10.5f %10.5f %10.5f %10.5f %10.5f\n', v{1}, x(1), x(50), x(100), x(150), x(200));
end
for v = {'AU_IB_M','AU_KB','AU_HH_YPOT','AU_HH_COR','AU_PQ','AU_YER'}
    x = dl(v{1}); fprintf('%-12s %10.5f %10.5f %10.5f %10.5f %10.5f  (dlog)\n', v{1}, x(1), x(50), x(100), x(150), x(200));
end
x = dl('AU_IB_M'); fprintf('d(dlog IB_M) Q150->200 per q: %.3e\n', (x(200)-x(150))/50);
x = d('AU_QNM_CYC'); fprintf('d(QNM_CYC) Q150->200 per q: %.3e\n', (x(200)-x(150))/50);
