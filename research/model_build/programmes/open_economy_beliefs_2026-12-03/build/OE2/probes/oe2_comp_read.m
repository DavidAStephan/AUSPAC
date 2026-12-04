% oe2_comp_read -- PROGRAMME OB, ROW OE2.R (register 1.-1238; specs/OE2_SPEC.md sections 2, 5 and 10): READS ONLY, no model change (K11).
% On the joint in THIS tree (the record, or the W1 workspace's), R0, shocked minus no-shock on the data-launched baseline:
%   (i)   the export response split into non-resource, resource and farm (each leg's own % change, and its contribution to AU_X's % change on the
%         no-shock path's shares), and the launch volume shares;
%   (ii)  the import target AU_M_O split into its four legs (absorption au_m_abs*AU_IAD_L, non-energy price au_gamma_m_ne_w*AU_RPM_NE_GAP, energy
%         price au_gamma_m_e_w*AU_RPM_E_GAP, cycle chi_m_cyc_w*AU_YHAT_NM_DEM(-1)), in % (x100 of the fraction-class log legs);
%   (iii) for eps_s and eps_i the price rows of section 5 (AU_PI_M_NE, AU_PI_M, AU_PI_C, AU_PI_IB in %/q; AU_P_M_L, AU_P_C_L, AU_P_IB_L in % levels);
%   (iv)  eps_s with FR-BDF's shape: the exchange-rate gap HELD at its class Q1 value for 8 quarters, then decaying at 0.9 a quarter. The
%         residual path that delivers it is solved from the class arm's own impulse response (a lower-triangular Toeplitz system, two
%         correction passes); the achieved path is printed beside the target, and its largest miss over 60 quarters.
% Shocks: eps_s, eps_wdr, eps_i at the class table's normalised impulses, PARSED from the ARM lines of OE2_IMPULSES (default
%   ../probes/class_table_report.txt), exactly as dev_panel.m reads them (kinds res = Q1 pulse, level = every quarter).
% Built on auspac/probes/extra_arms_probe.m's pattern (dynare call, tolerances, auspac_baseline(RT)). ONE DEPARTURE, stated: the simulations go
%   through auspac/parity/auspac_simul_bw.m with order [2 9 0] (dev_panel.m:43), not the bare simul_backward_model, because the default
%   solver can stall at quarter 2 in probes that bypass the wrapper (the 11-xx battery-probe stall); where the default converges the two agree.
% CWD = auspac/model (the workspace's), CALLED BY NAME:
%   cd ~/AUSPAC_devws/auspac/model && matlab -batch "addpath('<dynare>'); dynare_config; addpath('<this folder>'); oe2_comp_read"
% ENV: OE2_COMP_OUT (report path; default <programme>/evidence/OE2_P2_comp.txt), OE2_IMPULSES (the class table report the impulses are read from).
% Token (last line of the report and of stdout): OE2 COMP: DONE
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'oe2_comp_read: CWD must be auspac/model');
oe2_here = fileparts(mfilename('fullpath'));
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
out = getenv('OE2_COMP_OUT'); if isempty(out), out = fullfile(oe2_here, '..', '..', '..', 'evidence', 'OE2_P2_comp.txt'); end
impf = getenv('OE2_IMPULSES'); if isempty(impf), impf = fullfile(root, 'probes', 'class_table_report.txt'); end
assert(isfile(impf), 'oe2_comp_read: no impulse file %s', impf);
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
RT = 200; evalc('[init, innov0, exon, last] = auspac_baseline(RT);'); s0 = auspac_simul_bw(init, RT, innov0, [2 9 0]);
Tn = size(innov0.data, 1);
oe2_pv = @(nm) M_.params(strcmp(M_.param_names, nm));
% ---- the three class arms, parsed (dev_panel.m:18's pattern)
txt = fileread(impf); tok = regexp(txt, '(?m)^ARM (eps_\w+)\s+(\S*)\s*kind=(\w+)\s+exo=\{([^}]*)\} impulse=(\S+)', 'tokens');
A = struct('cert', {}, 'kind', {}, 'exo', {}, 'imp', {});
for k = 1:numel(tok)
    t = tok{k};
    if any(strcmp(t{1}, {'eps_s', 'eps_wdr', 'eps_i'})) && ~any(strcmp({A.cert}, t{1}))
        A(end+1) = struct('cert', t{1}, 'kind', t{3}, 'exo', {strtrim(strsplit(t{4}, ','))}, 'imp', str2double(t{5})); %#ok<SAGROW>
    end
end
assert(numel(A) == 3, 'oe2_comp_read: eps_s, eps_wdr and eps_i are not all in the ARM lines of %s', impf);
G = [1 4 8 20 40]; f = fopen(out, 'w'); assert(f > 0, 'oe2_comp_read: cannot write %s', out);
fprintf(f, 'OE2 COMP READ (row OE2.R, READS ONLY) run %s | joint %s | impulses %s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'), fullfile(pwd, 'consumption_joint.mod'), impf);
fprintf(f, 'R0, T = %d; every number: shocked minus no-shock. PCT rows in %% of the no-shock level; contrib rows in pp of AU_X; legs of AU_M_O x100 (%% log points);\n', RT);
fprintf(f, 'rates in %%/q and the percent-class price levels in %% (raw differences). Parameters read from the compiled model: au_m_abs %.6g, au_gamma_m_ne_w %.6g, au_gamma_m_e_w %.6g, chi_m_cyc_w %.6g, au_xnr_gamma %.6g, au_pmne_w %.6g, au_theta_feer %.6g\n', ...
    oe2_pv('au_m_abs'), oe2_pv('au_gamma_m_ne_w'), oe2_pv('au_gamma_m_e_w'), oe2_pv('chi_m_cyc_w'), oe2_pv('au_xnr_gamma'), oe2_pv('au_pmne_w'), oe2_pv('au_theta_feer'));
n0 = size(s0{'AU_X'}.data, 1) - RT;
sh = @(v) s0{v}.data(n0) / s0{'AU_X'}.data(n0);
fprintf(f, 'launch volume shares of AU_X (last history quarter): non-resource %.4f, resource %.4f, farm %.4f (sum %.4f); at Q1 of the no-shock path %.4f / %.4f / %.4f\n', ...
    sh('AU_X_NR'), sh('AU_X_RES'), sh('AU_X_AG'), sh('AU_X_NR') + sh('AU_X_RES') + sh('AU_X_AG'), ...
    s0{'AU_X_NR'}.data(n0+1)/s0{'AU_X'}.data(n0+1), s0{'AU_X_RES'}.data(n0+1)/s0{'AU_X'}.data(n0+1), s0{'AU_X_AG'}.data(n0+1)/s0{'AU_X'}.data(n0+1));
hold_h = [];
for k = 1:numel(A)
    ix = find(ismember(exon, A(k).exo)); assert(numel(ix) == numel(A(k).exo), 'oe2_comp_read: an exo of %s is not in the model', A(k).cert);
    X1 = innov0.data;
    switch A(k).kind
        case 'res',   X1(1, ix) = X1(1, ix) + A(k).imp;
        case 'level', X1(:, ix) = X1(:, ix) + A(k).imp;
        otherwise, error('oe2_comp_read: kind %s', A(k).kind);
    end
    s1 = auspac_simul_bw(init, RT, dseries(X1, last+1, exon), [2 9 0]);
    oe2_comp_rows(f, sprintf('%s (class arm, kind %s, impulse %.8g on %s)', A(k).cert, A(k).kind, A(k).imp, strjoin(A(k).exo, '+')), s1, s0, RT, G, oe2_pv, any(strcmp(A(k).cert, {'eps_s', 'eps_i'})));
    if strcmp(A(k).cert, 'eps_s')
        d = s1{'AU_S_GAP'}.data(n0+1:end) - s0{'AU_S_GAP'}.data(n0+1:end); hold_h = d / A(k).imp; hold_ix = ix; hold_q1 = d(1);
    end
end
% ---- (iv) eps_s held 8 quarters at the class Q1 value, then decaying at 0.9 (FR-BDF's shape)
H = 60; tgt = hold_q1 * [ones(8, 1); 0.9.^(1:H-8)'];
r = zeros(H, 1);
for it = 1:3
    if it == 1, err = tgt; else
        Xh = innov0.data; Xh(1:H, hold_ix) = Xh(1:H, hold_ix) + repmat(r, 1, numel(hold_ix));
        sH = auspac_simul_bw(init, RT, dseries(Xh, last+1, exon), [2 9 0]);
        dH = sH{'AU_S_GAP'}.data(n0+1:n0+H) - s0{'AU_S_GAP'}.data(n0+1:n0+H); err = tgt - dH;
        fprintf(f, '\nheld-shock solve, pass %d: largest |achieved - target| over Q1..Q%d %.5f pp of AU_S_GAP\n', it - 1, H, max(abs(err)));
        if it == 3, break, end
    end
    dr = zeros(H, 1);
    for t = 1:H, dr(t) = (err(t) - hold_h(t:-1:2)' * dr(1:t-1)) / hold_h(1); end
    r = r + dr;
end
fprintf(f, 'held-shock AU_S_GAP path, achieved (target):'); fprintf(f, ' Q%d %+.4f (%+.4f)', [G; dH(G)'; tgt(G)']); fprintf(f, '\n');
oe2_comp_rows(f, sprintf('eps_s HELD (FR-BDF shape: AU_S_GAP %.4f held 8 quarters then x0.9 a quarter; residual path solved, see the miss above)', hold_q1), sH, s0, RT, G, oe2_pv, true);
fclose(f); type(out); disp('OE2 COMP: DONE');
f = fopen(out, 'a'); fprintf(f, 'OE2 COMP: DONE\n'); fclose(f);

function oe2_comp_rows(f, label, s1, s0, RT, G, pv, prices)
n0 = size(s0{'AU_X'}.data, 1) - RT; q = n0 + G;
fprintf(f, '\n-- %s %s\n', label, repmat('-', 1, 20));
fprintf(f, '  %-30s', 'leg'); fprintf(f, ' %10s', sprintf('Q%d', G(1)), sprintf('Q%d', G(2)), sprintf('Q%d', G(3)), sprintf('Q%d', G(4)), sprintf('Q%d', G(5))); fprintf(f, '\n');
row = @(nm, v) fprintf(f, '  %-30s%s\n', nm, sprintf(' %+10.4f', v));
for nm = {'AU_X', 'AU_X_NR', 'AU_X_RES', 'AU_X_AG', 'AU_M'}
    a = s1{nm{1}}.data(q); b = s0{nm{1}}.data(q); row([nm{1} ' %'], 100*(a./b - 1));
end
bx = s0{'AU_X'}.data(q);
for nm = {'AU_X_NR', 'AU_X_RES', 'AU_X_AG'}
    a = s1{nm{1}}.data(q); b = s0{nm{1}}.data(q); row([nm{1} ' contrib pp'], 100*(a - b)./bx);
end
lagd = @(s, nm) s{nm}.data(q - 1);
legs = {'AU_M_O leg absorption', pv('au_m_abs')*(s1{'AU_IAD_L'}.data(q) - s0{'AU_IAD_L'}.data(q)); ...
        'AU_M_O leg non-energy price', pv('au_gamma_m_ne_w')*(s1{'AU_RPM_NE_GAP'}.data(q) - s0{'AU_RPM_NE_GAP'}.data(q)); ...
        'AU_M_O leg energy price', pv('au_gamma_m_e_w')*(s1{'AU_RPM_E_GAP'}.data(q) - s0{'AU_RPM_E_GAP'}.data(q)); ...
        'AU_M_O leg cycle', pv('chi_m_cyc_w')*(lagd(s1, 'AU_YHAT_NM_DEM') - lagd(s0, 'AU_YHAT_NM_DEM'))};
tot = zeros(numel(G), 1);
for j = 1:size(legs, 1), row(legs{j, 1}, 100*legs{j, 2}); tot = tot + legs{j, 2}; end
row('AU_M_O, sum of the four legs', 100*tot);
if ismember('AU_M_O', s1.name), row('AU_M_O (the model variable)', 100*(s1{'AU_M_O'}.data(q) - s0{'AU_M_O'}.data(q))); end
for nm = {'AU_S_GAP', 'AU_S_BAR', 'AU_RER_PQ_GAP', 'AU_FEER_L'}
    if ismember(nm{1}, s1.name), row([nm{1} ' (raw)'], s1{nm{1}}.data(q) - s0{nm{1}}.data(q)); end
end
if prices
    for nm = {'AU_PI_M_NE', 'AU_PI_M', 'AU_PI_C', 'AU_PI_IB', 'AU_P_M_L', 'AU_P_C_L', 'AU_P_IB_L'}
        if ismember(nm{1}, s1.name), row([nm{1} ' (raw)'], s1{nm{1}}.data(q) - s0{nm{1}}.data(q)); end
    end
end
end
