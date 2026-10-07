% p1113_cpi_twin -- ROW 11.13 extension: the auspac's AU_PI_C flow decomposition on eps_i (scratch, au_s_rlong = 0
% reproduces the L73H base exactly -- p1113_twin_report.txt), cumulated through au_pc_rho. MEASUREMENT ONLY.
assert(exist('SCR','var') == 1, 'set SCR first');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fullfile(SCR,'auspac'); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model'));
cd(fullfile(root,'model')); global M_ options_ oo_ %#ok<GVMIS>
fid = fopen('/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_13/p1113_cpi_twin_report.txt','w'); rep = @(varargin) fprintf(fid, varargin{:});
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
T = 200; [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs0 = (lastB+1):(lastB+T);
pn = cellstr(M_.param_names); P = @(nm) M_.params(strcmp(pn,nm));
set_param_value('au_s_rlong', 0);
rho = P('au_pc_rho'); om = P('au_pc_omega'); wnm = P('au_pc_w_nm'); wnk = P('au_pc_w_nmk'); gst = P('au_pc_gst');
rep('auspac AU_PI_C law: rho %.4f omega %.4f w_nm %.4f w_nmk %.4f gst %.4f (au_s_rlong set 0 = the L73H base)\n', rho, om, wnm, wnk, gst);
ARMS = shock_defs('class'); sh = ARMS(find(strcmp({ARMS.cert},'eps_i') & [ARMS.primary],1));
sim0 = simul_backward_model(initB, T, innov0B); [s1, ~] = shock_run_arm(sh, 0.25, innov0B, exonB, initB, T, lastB);
rsL = (lastB):(lastB+T);
dl = @(s) 100*diff(log(s.AU_PQ_NM(rsL).data));
d = @(nm) s1.(nm)(rs0).data - sim0.(nm)(rs0).data;
pic = d('AU_PI_C'); lagd = @(x) [0; x(1:end-1)];
f.pq  = (1-rho)*(1-om)*wnm*(dl(s1) - dl(sim0));
f.pig = (1-rho)*(1-om)*wnk*d('AU_PI_G');
f.pim = (1-rho)*om*d('AU_PI_M');
f.gst = gst*d('AU_TAU_GST_GAP');
fn = fieldnames(f); fl = zeros(T,1); for k=1:numel(fn), fl = fl + f.(fn{k}); end
resid = pic - rho*lagd(pic) - fl;
rep('identity resid max %.2e\n', max(abs(resid)));
Q = [1 2 4 8 12 16 20]; at = @(x,i) x(i);
rep('AU_PI_C path Q1/2/4/8/12/16/20 = %s\n', mat2str(pic(Q)',4));
rep('100*dlog AU_PQ_NM path       = %s\n', mat2str(at(dl(s1)-dl(sim0),Q)',4));
rep('AU_PI_G path                 = %s\nAU_PI_M path                 = %s\n', mat2str(at(d('AU_PI_G'),Q)',4), mat2str(at(d('AU_PI_M'),Q)',4));
for k=1:numel(fn), c = zeros(T,1); x = f.(fn{k}); c(1)=x(1); for q=2:T, c(q)=rho*c(q-1)+x(q); end
  rep('  cumulated %-4s Q4/Q8/Q12/Q16 = %+.5f %+.5f %+.5f %+.5f\n', fn{k}, c([4 8 12 16])); end
fclose(fid); fprintf('done\n');
