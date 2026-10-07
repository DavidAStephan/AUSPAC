% p1113_pq_twin -- ROW 11.13 extension: the auspac's price-PAC host 100*dlog(AU_PQ_NM) flow legs on eps_i
% (scratch at au_s_rlong = 0 = the L73H base). Legs read from the compiled equation (consumption_joint.mod:2326).
assert(exist('SCR','var') == 1); addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fullfile(SCR,'auspac'); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model'));
cd(fullfile(root,'model')); global M_ options_ oo_ %#ok<GVMIS>
fid = fopen('/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_13/p1113_pq_twin_report.txt','w'); rep = @(varargin) fprintf(fid, varargin{:});
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
T = 200; [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs0 = (lastB+1):(lastB+T); rsL = lastB:(lastB+T);
pn = cellstr(M_.param_names); P = @(nm) M_.params(strcmp(pn,nm)); set_param_value('au_s_rlong', 0);
ARMS = shock_defs('class'); sh = ARMS(find(strcmp({ARMS.cert},'eps_i') & [ARMS.primary],1));
s0 = simul_backward_model(initB, T, innov0B); [s1, ~] = shock_run_arm(sh, 0.25, innov0B, exonB, initB, T, lastB);
dd = @(nm) s1.(nm)(rsL).data - s0.(nm)(rsL).data;           % T+1 long, element 1 = lastB (zero)
cur = @(x) x(2:end); lag1 = @(x) x(1:end-1);
lpq = dd('AU_PQ_NM'); lpq = log(s1.AU_PQ_NM(rsL).data) - log(s0.AU_PQ_NM(rsL).data);
dl = 100*diff([0; lpq]); dl = dl(2:end);                      % 100*dlog difference, Q1..T
f.ecm  = 100*P('au_ecm_pac_pq')*(lag1(dd('AU_PQ_TARGET')) - lag1(lpq));
f.L1   = P('au_pq_pac_L1')*[0; dl(1:end-1)];
f.pe_o = 100*cur(dd('pe_pq_o'));
f.gn   = 100*P('pac_pq_component1_pac_growth_neutrality_correction')*lag1(diff([0; dd('AU_PQ_O')]));
f.pe_h = 100*P('au_pq_hat_tw')*cur(dd('pe_pq_hat'));
f.ulc  = P('au_pq_ulc_sr')*cur(dd('AU_PIW_GAP'));
f.rer  = 100*P('au_pq_rer')*lag1(dd('AU_RER_PQ_GAP'));
f.ygap = 100*P('au_pq_ygap_sr')*cur(dd('AU_YHAT_NM_DEM'));
f.uck  = 100*P('au_pq_uck_sr')*diff(dd('AU_RKB_GAP'));
fn = fieldnames(f); s = zeros(T,1); for k=1:numel(fn), s = s + f.(fn{k}); end
rep('auspac 100*dlog AU_PQ_NM on eps_i ; identity resid max (all legs listed) = %.3e\n', max(abs(dl - s)));
rep('coefs: ecm %.5f L1 %.5f gn %.5f hat_tw %.5f ulc_sr %.5f rer %.5f ygap_sr %.5f uck_sr %.5f\n', P('au_ecm_pac_pq'), P('au_pq_pac_L1'), ...
    P('pac_pq_component1_pac_growth_neutrality_correction'), P('au_pq_hat_tw'), P('au_pq_ulc_sr'), P('au_pq_rer'), P('au_pq_ygap_sr'), P('au_pq_uck_sr'));
Q = [2 4 8 12 16]; rep('quarter          %s\n', mat2str(Q)); rep('dlog PQ_NM x100  %s\n', mat2str(dl(Q)',4));
for k=1:numel(fn), rep('  %-5s          %s   sum Q1..12 %+.4f\n', fn{k}, mat2str(f.(fn{k})(Q)',4), sum(f.(fn{k})(1:12))); end
rep('  AU_PIW_GAP     %s\n  AU_YHAT_NM_DEM %s\n  AU_PQ_TARGET   %s\n', mat2str(subsref(cur(dd('AU_PIW_GAP')),substruct('()',{Q}))',4), ...
    mat2str(subsref(cur(dd('AU_YHAT_NM_DEM')),substruct('()',{Q}))',4), mat2str(subsref(cur(dd('AU_PQ_TARGET')),substruct('()',{Q}))',4));
fclose(fid); fprintf('done\n');
