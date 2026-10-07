% p1123_cons -- ROW 11.23 M1: WHICH LEG makes the auspac's R0 eps_i consumption response -1.29 % (4.3x the class far edge; production -0.73)?
% Decomposes 100*diff(log AU_HH_COR) (shock minus base) into the compiled host's addends, cumulated to levels, and the target's addends at the
% same quarters. Arm = class_table_probe's eps_i arm at its own impulse IMP (read from the report by the caller). MEASUREMENT ONLY. Repo root.
assert(exist('IMP','var') == 1);
REPO = '/Users/davidstephan/Documents/AUSPAC'; root = fullfile(REPO,'auspac');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'model'));
cd(fullfile(root,'model')); global M_ options_ oo_ %#ok<GVMIS>
fid = fopen(fullfile(REPO,'research','model_build/dd_twin_port/ecb_ladder_2026-09-02','ROW_11_23','p1123_cons_report.txt'),'w'); rep = @(varargin) fprintf(fid, varargin{:});
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
P = @(nm) M_.params(strcmp(M_.param_names, nm));
T = 200; [init, innov0, exon, last] = auspac_baseline(T); sim0 = simul_backward_model(init, T, innov0);
ARMS = shock_defs('class'); sh = ARMS(find(strcmp({ARMS.cert},'eps_i') & [ARMS.primary],1));
[s1, ~] = shock_run_arm(sh, IMP, innov0, exon, init, T, last);
r = (last+1):(last+T); rL = last:(last+T-1); rL2 = (last-1):(last+T-2);
d = @(nm, rr) s1{nm}(rr).data - sim0{nm}(rr).data;
dl = @(nm, rr) log(s1{nm}(rr).data) - log(sim0{nm}(rr).data);
has = @(nm) any(strcmp(M_.endo_names, nm));
dz = @(nm, rr) (has(nm) * 1) .* ifelse_(has(nm), @() d(nm, rr), @() zeros(numel(rr),1));
H = struct();
H.ECM      = P('au_ecm_pac_consumption') * (d('AU_HH_TARGET', rL) - dl('AU_HH_COR', rL));
H.AR       = P('au_hh_cor_pac_L1') * (dl('AU_HH_COR', rL) - dl('AU_HH_COR', rL2));
H.YGAP     = P('b3_c') * d('AU_Y_GAP', r);
H.WB       = P('alpha_c_wb') * (d('AU_WB_L', rL) - d('AU_WB_L', rL2));
H.DSR      = P('au_c_dsr') * (d('AU_DSR_GAP', r) - d('AU_DSR_GAP', rL));
H.DEP      = P('au_c_dep') * (d('AU_DEP_INC_GAP', r) - d('AU_DEP_INC_GAP', rL));
H.TR       = P('au_c_trwb') * (d('AU_TR_H_REAL_GAP', rL) - d('AU_TR_H_REAL_GAP', rL2));
H.PE_OCOR  = dz('pe_ocor', r);
H.GN       = P('pac_consumption_component1_pac_growth_neutrality_correction') * (d('AU_HH_OCOR_L', rL) - d('AU_HH_OCOR_L', rL2));
H.PE_I     = P('au_c_tw_i') * dz('pe_i_gap', r);
H.PE_PI    = P('au_c_tw_pi') * dz('pe_pi_gap', r);
H.PE_YH    = P('au_c_tw_yh') * dz('pe_yh', r);
H.PE_TAU   = P('au_c_tw_tau') * dz('pe_c_tau', r);
dx = dl('AU_HH_COR', r) - dl('AU_HH_COR', rL);
nm = fieldnames(H); S = zeros(T,1); for j = 1:numel(nm), S = S + H.(nm{j}); end
rep('p1123_cons -- R0 eps_i consumption, impulse %.8g ; host closure max|sum - dlogC| = %.3e (pe_* read as endogenous where compiled)\n', IMP, max(abs(S - dx)));
qs = [2 4 6 8 10 12 15 20 30];
rep('\nHOST addends, cumulated level %% :\n%-12s', 'quarter'); rep('%9d', qs); rep('\n');
for j = 1:numel(nm), c = 100*cumsum(H.(nm{j})); rep('%-12s', nm{j}); rep('%+9.4f', c(qs)); rep('\n'); end
c = 100*dl('AU_HH_COR', r); rep('%-12s', 'dl(C) %'); rep('%+9.4f', c(qs)); rep('\n');
G = struct();
G.PV_YH  = d('AU_PV_YH', r);           G.OCOR_L = d('AU_HH_OCOR_L', r);
G.I_live = P('au_c_tw_i_live') * d('AU_I_GAP', r);   G.PI_live = P('au_c_tw_pi_live') * d('AU_PI_GAP', r);
G.WT     = P('beta_cl') * (d('AU_WT_H_REAL_GAP', rL) - d('AU_YH_INC_AGG', rL));
G.PROP   = P('beta_cp') * (d('AU_PROP_H_REAL_GAP', rL) - d('AU_YH_INC_AGG', rL));
G.WEALTH = P('au_c_w') * (d('AU_WEALTH_GAP', rL) - d('AU_YH_INC_AGG', rL));
G.TAU    = P('au_c_tw_tau') * d('AU_TAU_PAYG_GAP', r);
gn = fieldnames(G); GS = zeros(T,1); for j = 1:numel(gn), GS = GS + G.(gn{j}); end
rep('\nTARGET addends (level, %%) ; closure max|sum - dTARGET| = %.3e (beta_ct = %g):\n%-12s', max(abs(GS - d('AU_HH_TARGET', r))), P('beta_ct'), 'quarter'); rep('%9d', qs); rep('\n');
for j = 1:numel(gn), rep('%-12s', gn{j}); rep('%+9.4f', 100*G.(gn{j})(qs)); rep('\n'); end
dT = 100*d('AU_HH_TARGET', r); rep('%-12s', 'dTARGET'); rep('%+9.4f', dT(qs)); rep('\n');
rep('\nparams: ec %.4f L1 %.4f b3_c %.4f alpha_c_wb %.4f dsr %.4f dep %.4f trwb %.4f tw_i %.4f tw_i_live %.5f tw_pi_live %.5f beta_cl %.4f beta_cp %.4f au_c_w %.4f\n', ...
    P('au_ecm_pac_consumption'), P('au_hh_cor_pac_L1'), P('b3_c'), P('alpha_c_wb'), P('au_c_dsr'), P('au_c_dep'), P('au_c_trwb'), P('au_c_tw_i'), P('au_c_tw_i_live'), P('au_c_tw_pi_live'), P('beta_cl'), P('beta_cp'), P('au_c_w'));
fclose(fid); fprintf('done\n');
function v = ifelse_(c, a, b), if c, v = a(); else, v = b(); end, end
