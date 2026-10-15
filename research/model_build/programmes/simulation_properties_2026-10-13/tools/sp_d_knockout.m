function sp_d_knockout(out, only, R)
% sp_d_knockout -- ROW SP.D Tier 0 (DIAGNOSTIC, R0, the live record; post-compile parameter switches only, the model is untouched):
% how much each term of the consumption equation moves the simulation. Variants switch a term (or a group) off; measured: the consumption
% peak (and quarter) under eps_i, eps_g, eps_c, eps_s, eps_tot_perm (permanent ToT) and eps_wdr (permanent world demand, a level arm),
% the GDP peak under eps_i and eps_g, the unemployment peak under eps_i; the no-shock consumption level at Q8/Q40 relative to the control
% (a level switch moves the baseline; NOT recalibrated -- deviations are what the scenario tool publishes). Token 'SP_D KNOCKOUT: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
if nargin < 3, R = '/Users/davidstephan/Documents/AUSPAC/auspac'; end   % SP.D1: a clone's auspac/ may be named
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; T = 200; [~, sha] = system('git hash-object consumption_joint.mod');
ctab = fileread(fullfile(R, 'probes', 'class_table_report.txt'));
arm = @(a) deal(str2double(regexp(ctab, ['^ARM ' a '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'], 'tokens', 'once', 'lineanchors')), ...
                strtrim(strsplit(char(regexp(ctab, ['^ARM ' a '\s+kind=\S+\s+exo=\{([^}]*)\}'], 'tokens', 'once', 'lineanchors')), ',')));
z = @(varargin) [varargin; num2cell(zeros(1, numel(varargin)))];
V = {'control (the record)', {};
     'real-rate gap off (target and its two expectations)', z('au_c_tw_i_live', 'au_c_tw_pi_live', 'au_c_tw_i', 'au_c_tw_pi');
     'income composition off (labour, property, wealth)', z('beta_cl', 'beta_cp', 'au_c_w');
     'labour-income term off', z('beta_cl'); 'property-income term off', z('beta_cp'); 'wealth term off', z('au_c_w');
     'payroll-tax gap off (target and expectation)', z('au_c_tw_tau'); 'income-ratio expectation off', z('au_c_tw_yh');
     'terms-of-trade gains in permanent income off', z('au_c_tg');
     'short-run output-gap leg off', z('b3_c'); 'short-run wage-bill growth leg off', z('alpha_c_wb'); 'short-run transfer leg off', z('au_c_trwb');
     'debt-service and deposit legs off', z('au_c_dsr', 'au_c_dep'); 'momentum lag off', z('au_hh_cor_pac_L1');
     'FR-BDF-like: no income split, payroll tax, ToT gains or small legs', z('beta_cl', 'beta_cp', 'au_c_w', 'au_c_tw_tau', 'au_c_tg', 'au_c_dsr', 'au_c_dep', 'au_c_trwb', 'alpha_c_wb');
     'ECB-BASE-like: no real-rate gap, no output-gap leg', z('au_c_tw_i_live', 'au_c_tw_pi_live', 'au_c_tw_i', 'au_c_tw_pi', 'b3_c');
     'government spending out of permanent income (w_nm_g = 0)', z('w_nm_g');   % SP.D part 3 (H4/H5): w_nm_g is read ONLY by AU_HH_YPOT
     'FR-BDF-like and government spending out of permanent income', z('beta_cl', 'beta_cp', 'au_c_w', 'au_c_tw_tau', 'au_c_tg', 'au_c_dsr', 'au_c_dep', 'au_c_trwb', 'alpha_c_wb', 'w_nm_g')};
% SP.D2 (R218): consistent speed variants -- EC (and L1) set WITH the h-vector and growth-neutrality term re-minted at that point (sp_d_pacnls_H.mat)
HF = fullfile(fileparts(mfilename('fullpath')), '..', 'evidence', 'sp_d', 'sp_d_pacnls_H.mat');
if isfile(HF), HS = load(HF); jr = 2;
    for ecv = [0.07 0.10 0.12], ie = find(abs(HS.EC - ecv) < 1e-9, 1);
        V(end+1, :) = {sprintf('consumption EC %.2f, h re-minted (SP.D2 PAC-consistent)', ecv), [[{'au_ecm_pac_consumption'}, HS.hn(:)']; num2cell([ecv, HS.H(:, ie, jr)'])]}; %#ok<AGROW>
    end
end
V(end+1, :) = {'labour, transfer and property tilts off (wealth kept; SP.E R227)', z('beta_cl', 'beta_ct', 'beta_cp')};
V(end+1, :) = {'output-gap leg b3_c at the SP.H estimate 0.267 (R235)', {'b3_c'; 0.267}};
if nargin > 1 && ~isempty(only), V = V([1 only], :); elseif nargin > 1, V = V(1, :); end   % SP.D part 3: run the control and the named variants only
A = {'eps_i', 'eps_g', 'eps_c', 'eps_s', 'eps_tot_perm', 'eps_wdr', 'eps_tax'};   % SP.F: eps_tax = the PAYG gap +1 pp on impact (res_c_taupayg +0.01)
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
p('SP_D KNOCKOUT (R0) | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
p('consumption peak %% (quarter) per arm | GDP peak eps_i / eps_g | u peak eps_i | no-shock consumption vs control %% @Q8 / @Q40\n');
p('%-62s', 'variant'); p('%15s', A{:}); p('%22s%10s%18s\n', 'GDP i / g', 'u i', 'base C Q8 / Q40');
base0 = [];
for k = 1:size(V,1)
    M_.params = P0; kv = V{k,2};
    for j = 1:size(kv,2), ip = find(strcmp(M_.param_names, kv{1,j}), 1); assert(~isempty(ip), kv{1,j}); M_.params(ip) = kv{2,j}; end
    evalc('[init, innov0, exon, last] = auspac_baseline(T);'); s0 = auspac_simul_bw(init, T, innov0); r = (last+1):(last+T);
    c0 = 100*log(s0.AU_HH_COR(r).data); if k == 1, base0 = c0; end
    p('%-62s', V{k,1}); gy = nan(1,2); ui = NaN;
    for a = 1:numel(A)
        X = innov0.data;
        if strcmp(A{a}, 'eps_wdr'), ie = find(strcmp(exon, 'AU_WDR_L'), 1); X(:, ie) = X(:, ie) + 0.01;
        elseif strcmp(A{a}, 'eps_tax'), ie = find(strcmp(exon, 'res_c_taupayg'), 1); assert(~isempty(ie)); X(1, ie) = X(1, ie) + 0.01;
        else, [sz, ex] = arm(A{a}); for e = 1:numel(ex), ie = find(strcmp(exon, ex{e}), 1); X(1, ie) = X(1, ie) + sz; end, end
        s1 = auspac_simul_bw(init, T, dseries(X, last+1, exon));
        dc = 100*(log(s1.AU_HH_COR(r).data) - log(s0.AU_HH_COR(r).data)); w = 1:40; if any(strcmp(A{a}, {'eps_tot_perm','eps_wdr'})), w = 1:200; end
        [~, iq] = max(abs(dc(w))); p('%9.3f (Q%3d)', dc(iq), iq);
        if any(strcmp(A{a}, {'eps_i','eps_g'})), dy = 100*(log(s1.AU_YER(r).data) - log(s0.AU_YER(r).data)); [~, iy] = max(abs(dy(1:40))); gy(1 + strcmp(A{a}, 'eps_g')) = dy(iy); end
        if strcmp(A{a}, 'eps_i'), du = s1.AU_U_GAP(r).data - s0.AU_U_GAP(r).data; [~, iu] = max(abs(du(1:40))); ui = du(iu); end
    end
    p('%11.3f /%7.3f%10.3f%10.3f /%7.3f\n', gy(1), gy(2), ui, c0(8) - base0(8), c0(40) - base0(40));
end
p('SP_D KNOCKOUT: DONE\n'); fclose(fid); type(out);
end
