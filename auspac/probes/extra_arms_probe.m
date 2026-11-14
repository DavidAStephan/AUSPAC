% extra_arms_probe -- REVIEW ROW 0.3 (register §1.-1173): the shock arms the class table does not carry, R0 only, READ not walled.
% Arms: a transitory commodity price, a farm harvest, a mining supply gap and a mining trend step, the world bulk wedge, the
% world farm price, and a trend-growth ramp (efficiency +0.1 %/q with AU_G_QNM +0.1, the model's own growth convention).
% Every number is shocked minus no-shock on the data-launched baseline. CWD = auspac/model. ENV: EXTRA_OUT (report path;
% default ../probes/extra_arms_report.txt), EXTRA_ARMS (comma list; default all), EXTRA_SET ("p=v,..." parameter overrides).
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_
out = getenv('EXTRA_OUT'); if isempty(out), out = fullfile(root, 'probes', 'extra_arms_report.txt'); end
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setl = getenv('EXTRA_SET');
if ~isempty(setl)
    kv = strsplit(setl, ',');
    for k = 1:numel(kv), p = strsplit(kv{k}, '='); set_param_value(strtrim(p{1}), str2double(p{2})); end
end
RT = 200; evalc('[init, innov0, exon, last] = auspac_baseline(RT);'); s0 = simul_backward_model(init, RT, innov0);
T = size(innov0.data, 1);
%        name            exo                                   shape    size   label
A = {'eps_pcom_tr',   {'res_AU_PCOM'},                      'pulse', 0.10,  'commodity price +10 %, one quarter (transitory)'; ...
     'eps_farm',      {'res_AU_YHAT_AG_GAP'},               'pulse', 0.10,  'farm output +10 %, one quarter (decays at its own root)'; ...
     'eps_qm_gap',    {'res_AU_QM_GAP'},                    'pulse', 0.05,  'mining output gap +5 %, one quarter'; ...
     'eps_qm_trend',  {'AU_QM_TREND'},                      'level', 0.05,  'mining trend output +5 %, permanent'; ...
     'eps_pbulk',     {'AU_PBULK_W'},                       'level', 0.10,  'world bulk price wedge +10 %, permanent'; ...
     'eps_pfarm',     {'AU_P_FARM_USD_L'},                  'level', 10,    'world farm price +10 %, permanent'; ...
     'eps_gtrend',    {'AU_EFF_L', 'AU_G_QNM'},             'ramp',  0.001, 'trend growth +0.1 %/q: efficiency ramp, AU_G_QNM +0.1'; ...
     'eps_c',         {'res_AU_HH_COR'},                    'pulse', 0.018885859, 'consumption +1 % (the class table arm; here for parameter-override reads)'; ...
     'eps_i',         {'res_AU_I_GAP', 'res_bs_i_gap'},     'pulse', 0.25,  'policy rate +100 bp, one quarter (the class table arm; for override reads)'};
want = getenv('EXTRA_ARMS'); if isempty(want), A = A(1:7, :); else, A = A(ismember(A(:, 1), strsplit(want, ',')), :); end   % the two class-table arms run only when named
PCT = {'AU_YER', 'AU_YEN', 'AU_PGDP', 'AU_HH_COR', 'AU_IB', 'AU_IB_M', 'AU_IB_NM', 'AU_IH', 'AU_X', 'AU_X_RES', 'AU_X_AG', 'AU_X_NR', 'AU_M', ...
       'AU_Q_M', 'AU_Q_AG', 'AU_Q_NM', 'AU_GOS_M', 'AU_GOS_AG', 'AU_GOS_NM', 'AU_HH_DIR', 'AU_KB', 'AU_N', 'AU_L_TOT', 'AU_W', 'AU_PQ', 'AU_PQ_NM'};
RAW = {'AU_Y_GAP', 'AU_U_GAP', 'AU_PI_AU', 'AU_I_GAP', 'AU_S_GAP', 'AU_S_BAR', 'AU_RW_L', 'AU_TLS', 'AU_NFA_GDP', 'AU_YH_RATIO', 'AU_PCOM_L', 'AU_YSTAR_L', ...
       'AU_DLN_C', 'AU_ELS_L', 'AU_PH_GAP', 'AU_LFP_GAP', 'AU_H_GAP', 'AU_S_AGS', 'AU_IV_AGS', 'AU_INC_OUT_GAP', 'AU_TB_EFF', 'AU_SD'};   % the last five: programme CO rows CO7 / CO8 (absent names are skipped)
G = [1 2 4 8 12 20 40 80 120 200]; f = fopen(out, 'w');
fprintf(f, 'AUSPAC EXTRA ARMS PROBE -- review row 0.3, R0 only, READ not walled. run stamp %s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'));
fprintf(f, 'every number: shocked minus no-shock. PCT legs in %% of the no-shock level; RAW legs in the variable''s own unit (x100 for fraction-class gaps is NOT applied).\n');
if ~isempty(setl), fprintf(f, 'PARAMETER OVERRIDES (a counterfactual, not the model of record): %s\n', setl); end
for k = 1:size(A, 1)
    ix = find(ismember(exon, A{k, 2})); assert(numel(ix) == numel(A{k, 2}), 'extra_arms_probe: an exo of %s is not in the model', A{k, 1});
    X1 = innov0.data;
    switch A{k, 3}
        case 'pulse', X1(1, ix) = X1(1, ix) + A{k, 4};
        case 'level', X1(:, ix) = X1(:, ix) + A{k, 4};
        case 'ramp'
            je = find(strcmp(exon, 'AU_EFF_L')); jg = find(strcmp(exon, 'AU_G_QNM'));
            X1(:, je) = X1(:, je) + A{k, 4} * (1:T)'; X1(:, jg) = X1(:, jg) + 100 * A{k, 4};
    end
    s1 = simul_backward_model(init, RT, dseries(X1, last+1, exon));
    fprintf(f, '\n-- %s (%s) %s\n', A{k, 1}, A{k, 5}, repmat('-', 1, 40));
    fprintf(f, '  %-14s', 'leg'); hdr = arrayfun(@(q) sprintf('Q%d', q), G, 'UniformOutput', false); fprintf(f, ' %9s', hdr{:}); fprintf(f, '\n');
    for j = 1:numel(PCT)
        if ~ismember(PCT{j}, s1.name), continue, end
        a = s1{PCT{j}}.data; b = s0{PCT{j}}.data; n0 = numel(a) - RT; d = 100 * (a ./ b - 1);
        fprintf(f, '  %-14s', [PCT{j} ' %']); fprintf(f, ' %+9.4f', d(n0 + G)); fprintf(f, '\n');
    end
    for j = 1:numel(RAW)
        if ~ismember(RAW{j}, s1.name), continue, end
        a = s1{RAW{j}}.data; b = s0{RAW{j}}.data; n0 = numel(a) - RT; d = a - b;
        fprintf(f, '  %-14s', RAW{j}); fprintf(f, ' %+9.5f', d(n0 + G)); fprintf(f, '\n');
    end
end
fclose(f); disp('EXTRA ARMS PROBE: DONE');
