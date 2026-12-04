% oe3_spread_probe -- programme OB, row OE3, run OE3-S (register 1.-1238; specs/OE3_SPEC.md sections 5b, 6 C2 and 10). R0 ONLY. A READ.
% CWD = auspac/model of the Tier D WORKSPACE (~/AUSPAC_devws), CALLED BY NAME (a script, as dev_panel.m is, so Dynare's globals behave the same).
% The joint in that folder is the run's edited joint (oe3_dev.sh re-applies the run's DEV_SET and patch and asserts the hash first).
% ENV: OE3_ID (N, IO or C), OE3_EV (the ABSOLUTE evidence folder), OE3_IMPULSES (the live class_table_report.txt, as dev_panel's DEV_IMPULSES).
% Writes OE3_EV/OE3_S_<id>.txt and, for id N, OE3_EV/OE3_S_N_noshock.mat (every endogenous no-shock series over the 200 projected quarters).
%   (i)  C2, the no-shock identity: max |AU_SEI_L|, max |AU_SPR|, max |change of AU_PCOM_BAR| over the 200 projected quarters, and (IO, C) max
%        |AU_S_BAR - AU_S_BAR of run N| against OE3_S_N_noshock.mat; each under 1e-8 (percent or %/q). A FAIL voids the R0 reads of that run.
%   (ii) per class arm (dev_panel.m:17-36's own arm code, copied), the shocked-minus-no-shock paths of AU_I_SYS, AU_SPR, AU_SEI_L, AU_S_BAR,
%        AU_S_GAP, AU_I_GAP, the real rate AU_S_GAP+AU_S_BAR, AU_PI_GAP_TAR, AU_U_GAP and AU_PCIB_L at Q1..Q200; the cumulated AU_SPR to the
%        real rate's peak quarter (peak over Q1..min(160,T), as dev_panel's local_write); and the rule's two legs (spec 3e), EXACT on every
%        quarter: L_pi(t) = rho*L_pi(t-1) + a_pi*PIGAP(t-1), L_u likewise, against AU_I_SYS (their sum must equal it) and AU_I_GAP.
% It compiles the joint and builds the no-shock path exactly as dev_panel.m:40-43 does (auspac_baseline(200), auspac_simul_bw(..., [2 9 0])).
% Tokens: 'OE3 SPREAD PROBE: DONE <id>' and 'PROBE OE3-S-<id>: DONE', printed ONLY if C2 passes and every arm has its paths. Otherwise the last
% line is 'OE3 SPREAD PROBE: STOP C2 FAIL <id> ...' or 'OE3 SPREAD PROBE: STOP ARM FAIL <id> ...' and no DONE line is printed (the paths are
% still written, as diagnostics). It STOPS with the failing name if the joint lacks AU_I_SYS, AU_SPR or AU_SEI_L.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'oe3_spread_probe: CWD must be auspac/model (of the workspace)');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ oo_ %#ok<NUSED,GVMIS>
oe3_id = getenv('OE3_ID'); oe3_ev = getenv('OE3_EV'); oe3_imp = getenv('OE3_IMPULSES'); RT = 200; t00 = tic;
assert(any(strcmp(oe3_id, {'N', 'IO', 'C'})), 'oe3_spread_probe: OE3_ID must be N, IO or C (got %s)', oe3_id);
assert(isfolder(oe3_ev) && startsWith(oe3_ev, '/'), 'oe3_spread_probe: OE3_EV must be an existing ABSOLUTE folder (got %s)', oe3_ev);
assert(isfile(oe3_imp), 'oe3_spread_probe: OE3_IMPULSES must be an existing class_table_report.txt (got %s)', oe3_imp);
[~, oe3_jh] = system('git hash-object consumption_joint.mod'); oe3_jh = strtrim(oe3_jh);
oe3_fo = fopen(fullfile(oe3_ev, sprintf('OE3_S_%s.txt', oe3_id)), 'w');
oe3_P = @(varargin) oe3_say(oe3_fo, varargin{:});
oe3_P('OE3 SPREAD PROBE %s (programme OB, row OE3, run OE3-S; R0 only) | %s | joint %s | CWD %s\n', oe3_id, datestr(now, 'yyyy-mm-dd HH:MM:SS'), oe3_jh, pwd);
% ---- compile and solve as dev_panel.m:40-43
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
oe3_en = cellstr(M_.endo_names);
oe3_need = {'AU_I_SYS', 'AU_SPR', 'AU_SEI_L', 'AU_S_BAR', 'AU_S_GAP', 'AU_I_GAP', 'AU_PCOM_BAR', 'AU_PI_GAP_TAR', 'AU_U_GAP', 'AU_PCIB_L'};
oe3_miss = oe3_need(~ismember(oe3_need, oe3_en));
if ~isempty(oe3_miss), oe3_P('OE3 SPREAD PROBE: STOP the joint lacks %s\n', strjoin(oe3_miss, ', ')); fclose(oe3_fo); error('oe3_spread_probe: the joint lacks %s', strjoin(oe3_miss, ', ')); end
oe3_pn = cellstr(M_.param_names); oe3_par = @(nm) oe3_pval(M_.params, oe3_pn, nm);
oe3_P('parameters: au_oe3_k %g | au_em_a %g, au_em_lk %g, au_em_s %g, au_em_b %g, au_em_on %g | au_taylor_rho %.6g, au_taylor_pi_r %.7g, au_taylor_u_r %.7g | au_pcib_theta %.6g, au_pcib_rho %.6g\n', ...
    oe3_par('au_oe3_k'), oe3_par('au_em_a'), oe3_par('au_em_lk'), oe3_par('au_em_s'), oe3_par('au_em_b'), oe3_par('au_em_on'), ...
    oe3_par('au_taylor_rho'), oe3_par('au_taylor_pi_r'), oe3_par('au_taylor_u_r'), oe3_par('au_pcib_theta'), oe3_par('au_pcib_rho'));
evalc('[init, innov0, exon, last] = auspac_baseline(RT);'); rs = (last+1):(last+RT);
s0 = auspac_simul_bw(init, RT, innov0, [2 9 0]);
% ---- RUN-1 AMENDMENT (2026-12-04, before any IO or C read): the spec's 'C2 holds BY CONSTRUCTION' is false in the RECORD itself. The all-terms-off
% reference pass (auspac_baseline.m:1108-1171) is the all-on no-shock path only approximately: on the record joint b7e77fdc54fb, 25 of its 33 gates,
% each switched off alone, move the no-shock AU_I_SYS by up to 4.9e-3 %/q, and the record's no-shock AU_SPR reaches 4.291e-3 %/q at Q118 (the null
% patch N gives the same number: the patch adds nothing). With au_em_a = 1 (runs IO and C) that spread would integrate into the no-shock AU_SEI_L.
% The probe therefore solves X_AU_SPREF to its fixed point (the reference that makes the no-shock AU_SPR zero, the identity the spec assumed), prints
% the raw statistic beside it, and re-reads every arm on the RAW reference too: 'max |dev corrected - dev raw|' says whether the deviation reads
% depend on the reference at all. C2's 1e-8 bar is judged on the corrected path.
jse = find(strcmp(exon, 'X_AU_SPREF'), 1); assert(~isempty(jse) && size(innov0.data, 1) == RT, 'oe3_spread_probe: X_AU_SPREF absent or innov0 not RT rows');
innov_raw = innov0; s0_raw = s0; oe3_sprraw = max(abs(s0{'AU_SPR'}(rs).data)); Xc = innov0.data; oe3_it = 0;
while max(abs(s0{'AU_SPR'}(rs).data)) >= 1e-11 && oe3_it < 60
    Xc(:, jse) = Xc(:, jse) + s0{'AU_SPR'}(rs).data; oe3_it = oe3_it + 1;
    innov0 = dseries(Xc, last+1, exon); s0 = auspac_simul_bw(init, RT, innov0, [2 9 0]);
end
oe3_P('RUN-1 AMENDMENT C2-raw: max |AU_SPR| on the RAW reference %.3e (the record''s reference-pass approximation); X_AU_SPREF solved in %d iteration(s): max |AU_SPR| %.3e; max |X_AU_SPREF change| %.3e; raw max |AU_SEI_L| %.3e\n', ...
    oe3_sprraw, oe3_it, max(abs(s0{'AU_SPR'}(rs).data)), max(abs(Xc(:, jse) - innov_raw.data(:, jse))), max(abs(s0_raw{'AU_SEI_L'}(rs).data)));
% ---- (i) C2: the no-shock identity
oe3_v0 = @(nm) s0{nm}(rs).data;
try, oe3_pcb = s0{'AU_PCOM_BAR'}(last:(last+RT)).data; catch, oe3_pcb = oe3_v0('AU_PCOM_BAR'); end   % from the launch quarter when the series carries it
oe3_c2 = [max(abs(oe3_v0('AU_SEI_L'))), max(abs(oe3_v0('AU_SPR'))), max(abs(diff(oe3_pcb)))];
oe3_c2n = {'max |AU_SEI_L|', 'max |AU_SPR|', 'max |change of AU_PCOM_BAR|'};
oe3_nsf = fullfile(oe3_ev, 'OE3_S_N_noshock.mat');
ns_names = oe3_en(ismember(oe3_en, s0.name)); ns_names = ns_names(:); ns_data = NaN(RT, numel(ns_names));   % auxiliaries the simulation does not return are skipped
for k = 1:numel(ns_names), ns_data(:, k) = oe3_v0(ns_names{k}); end
if strcmp(oe3_id, 'N')
    ns_joint = oe3_jh; save(oe3_nsf, 'ns_names', 'ns_data', 'ns_joint');
    oe3_P('no-shock series written: %s (%d series x %d quarters)\n', oe3_nsf, numel(ns_names), RT);
else
    assert(isfile(oe3_nsf), 'oe3_spread_probe: %s is missing -- run OE3_ID=N first', oe3_nsf);
    oe3_N = load(oe3_nsf);
    [oe3_in, oe3_at] = ismember(ns_names, oe3_N.ns_names);
    oe3_dd = max(abs(ns_data(:, oe3_in) - oe3_N.ns_data(:, oe3_at(oe3_in))), [], 1);
    oe3_c2(4) = oe3_dd(strcmp(ns_names(oe3_in), 'AU_S_BAR')); oe3_c2n{4} = 'max |AU_S_BAR - AU_S_BAR of run N|';
    [oe3_ds, oe3_di] = sort(oe3_dd, 'descend', 'MissingPlacement', 'last'); oe3_nm = ns_names(oe3_in);
    oe3_P('no-shock path against run N (%s): the five largest max |differences|: %s\n', oe3_N.ns_joint(1:min(12, end)), ...
        strjoin(arrayfun(@(j) sprintf('%s %.2e', oe3_nm{oe3_di(j)}, oe3_ds(j)), 1:min(5, numel(oe3_di)), 'UniformOutput', false), ' | '));
end
oe3_c2ok = all(oe3_c2 < 1e-8);
for k = 1:numel(oe3_c2), oe3_P('  C2 %-38s %.3e  %s\n', oe3_c2n{k}, oe3_c2(k), oe3_tern(oe3_c2(k) < 1e-8, 'PASS', 'FAIL (bar 1e-8)')); end
oe3_P('OE3-S C2 (%s): %s\n\n', oe3_id, oe3_tern(oe3_c2ok, 'PASS -- the integral and the commodity trend are still on the no-shock path', 'FAIL -- the R0 reads of this run are VOID'));
% ---- (ii) the arms, exactly as dev_panel.m:17-36 builds them (the record report's ARM lines; the three pin-sized class shocks)
txt = fileread(oe3_imp); tok = regexp(txt, '(?m)^ARM (eps_\w+)\s+(\S*)\s*kind=(\w+)\s+exo=\{([^}]*)\} impulse=(\S+)', 'tokens');
assert(~isempty(tok), 'oe3_spread_probe: no ARM lines in %s', oe3_imp);
SD = shock_defs('class'); A = struct('cert', {}, 'arm', {}, 'kind', {}, 'exo', {}, 'imp', {}, 'decay', {});
for k = 1:numel(tok)
    t = tok{k}; arm = t{2}; if startsWith(arm, 'kind='), arm = ''; end
    j = find(strcmp({SD.cert}, t{1}) & strcmp({SD.arm}, arm), 1); dc = NaN; if ~isempty(j), dc = SD(j).decay; end
    A(end+1) = struct('cert', t{1}, 'arm', arm, 'kind', t{3}, 'exo', {strtrim(strsplit(t{4}, ','))}, 'imp', str2double(t{5}), 'decay', dc); %#ok<SAGROW>
end
pintxt = fileread(fullfile(root, 'ported', 'CURRENT_IRF_PINS.txt'));
tpq = regexp(pintxt, '--\s*([0-9.]+)pp cost-push eps_pQ_nm', 'tokens', 'once'); ttp = regexp(pintxt, '100bp term-prem eps_tp: i_10y\s+peak\s*\+([0-9.]+) %/q @Q1', 'tokens', 'once');
assert(~isempty(tpq) && ~isempty(ttp), 'oe3_spread_probe: the cost-push / term-premium sizes did not parse from the pin file');
X3 = {'eps_tp', str2double(ttp{1}); 'eps_pQ_nm', str2double(tpq{1})/100; 'eps_eff_bar', 0.01};
for k = 1:size(X3, 1)
    if any(strcmp({A.cert}, X3{k, 1})), continue, end
    j = find(strcmp({SD.cert}, X3{k, 1}), 1); assert(~isempty(j), 'oe3_spread_probe: %s is not in shock_defs(class)', X3{k, 1});
    A(end+1) = struct('cert', SD(j).cert, 'arm', SD(j).arm, 'kind', SD(j).kind, 'exo', {SD(j).exo}, 'imp', X3{k, 2}, 'decay', SD(j).decay); %#ok<SAGROW>
end
oe3_G = [1 2 3 4 6 8 12 16 20 24 32 40 60 80 120 160 200]; oe3_W = min(160, RT); oe3_gl = arrayfun(@(q) sprintf('Q%d', q), oe3_G, 'UniformOutput', false);
rho_r = oe3_par('au_taylor_rho'); api = oe3_par('au_taylor_pi_r'); au_ = oe3_par('au_taylor_u_r');
oe3_P('ARMS: %d (R0, T = %d). Paths are shocked minus no-shock; units: AU_I_SYS, AU_SPR, AU_I_GAP, AU_PI_GAP_TAR %%/q; AU_S_* and the real rate %% (+ = depreciation); AU_U_GAP pp; AU_PCIB_L log\n', numel(A), RT);
oe3_P('  %-32s', 'quarter'); oe3_P(' %9s', oe3_gl{:}); oe3_P('\n');
oe3_bad = {};   % arms with no paths (EXO-MISSING or FAILED): a missing artefact, so the run ends in STOP, never DONE (fixer pass 2, 2026-12-03)
for k = 1:numel(A)
    lbl = strtrim([A(k).cert ' ' A(k).arm]);
    ix = find(ismember(exon, A(k).exo));
    if numel(ix) ~= numel(A(k).exo), oe3_P('ARM %s: EXO-MISSING\n', lbl); oe3_bad{end+1} = lbl; continue, end %#ok<SAGROW>
    X1 = innov0.data; X1(:, ix) = X1(:, ix) + A(k).imp * oe3_shape(A(k), size(X1, 1));
    try, s1 = auspac_simul_bw(init, RT, dseries(X1, last+1, exon), [2 9 0]); catch e, oe3_P('ARM %s: FAILED %s\n', lbl, e.message); oe3_bad{end+1} = lbl; continue, end %#ok<SAGROW>
    dv = @(nm) s1{nm}(rs).data - s0{nm}(rs).data;
    X1r = innov_raw.data; X1r(:, ix) = X1r(:, ix) + A(k).imp * oe3_shape(A(k), size(X1r, 1));   % RUN-1 AMENDMENT: the same arm on the raw reference
    try, s1r = auspac_simul_bw(init, RT, dseries(X1r, last+1, exon), [2 9 0]); oe3_rd = max(cellfun(@(nm) max(abs(dv(nm) - (s1r{nm}(rs).data - s0_raw{nm}(rs).data))), ...
        {'AU_I_SYS', 'AU_SEI_L', 'AU_S_BAR', 'AU_S_GAP', 'AU_I_GAP', 'AU_PI_GAP_TAR', 'AU_U_GAP'}));
    catch e, oe3_rd = NaN; oe3_P('ARM %s: the raw-reference re-read FAILED %s\n', lbl, e.message); end
    rr = dv('AU_S_GAP') + dv('AU_S_BAR'); [~, qp] = max(abs(rr(1:oe3_W))); spr = dv('AU_SPR'); sei = dv('AU_SEI_L');
    pig = dv('AU_PI_GAP_TAR'); ug = dv('AU_U_GAP'); isys = dv('AU_I_SYS'); igap = dv('AU_I_GAP');
    Lpi = zeros(RT, 1); Lu = zeros(RT, 1);
    for t = 2:RT, Lpi(t) = rho_r*Lpi(t-1) + api*pig(t-1); Lu(t) = rho_r*Lu(t-1) + au_*ug(t-1); end
    oe3_P('ARM %s (%s, impulse %g) | real-rate peak %+.4f @Q%d | cumulated AU_SPR Q1..Q%d %+.5f | AU_SPR sum Q1..Q8 %+.5f (early sign %s) | AU_SEI_L at the peak %+.5f | max |AU_I_SYS - (L_pi + L_u)| %.1e | max |dev corrected - dev raw| %.1e\n', ...
        lbl, A(k).kind, A(k).imp, rr(qp), qp, qp, sum(spr(1:qp)), sum(spr(1:8)), oe3_sgn(sum(spr(1:8))), sei(qp), max(abs(isys - Lpi - Lu)), oe3_rd);
    R = {'AU_I_SYS', isys; 'AU_SPR', spr; 'AU_SEI_L', sei; 'AU_S_BAR', dv('AU_S_BAR'); 'AU_S_GAP', dv('AU_S_GAP'); 'real rate (S_GAP+S_BAR)', rr; ...
         'AU_I_GAP', igap; 'AU_PI_GAP_TAR', pig; 'AU_U_GAP', ug; 'AU_PCIB_L', dv('AU_PCIB_L'); ...
         'rule leg L_pi (inflation)', Lpi; 'rule leg L_u (unemployment)', Lu; 'AU_I_GAP - L_pi - L_u', igap - Lpi - Lu};
    for j = 1:size(R, 1)
        oe3_P('  %-32s', R{j, 1}); oe3_P(' %+9.5f', R{j, 2}(oe3_G)); oe3_P('\n');
    end
end
% The DONE tokens print ONLY when C2 passed and every arm has its paths (fixer pass 2, 2026-12-03: before it, both DONE lines printed after a
% C2 FAIL, which the spec says voids the R0 reads of the run, and oe3_dev.sh read only the DONE line). The paths above are still written: they
% are diagnostic. A STOP line carries no DONE, so oe3_dev.sh's grep for 'OE3 SPREAD PROBE: DONE <id>' stops the S step.
if ~oe3_c2ok
    oe3_P('\nOE3 SPREAD PROBE: STOP C2 FAIL %s (the R0 reads of this run are VOID; the statistics are in the C2 block above; %d arms; %.0f s)\n', oe3_id, numel(A), toc(t00));
elseif ~isempty(oe3_bad)
    oe3_P('\nOE3 SPREAD PROBE: STOP ARM FAIL %s (%d arm(s) without paths: %s; C2 PASS; %.0f s)\n', oe3_id, numel(oe3_bad), strjoin(oe3_bad, ', '), toc(t00));
else
    oe3_P('\nOE3 SPREAD PROBE: DONE %s (C2 PASS; %d arms; %.0f s)\n', oe3_id, numel(A), toc(t00));
    oe3_P('PROBE OE3-S-%s: DONE\n', oe3_id);
end
fclose(oe3_fo);

function s = oe3_shape(a, T)
% dev_panel.m:74-81, copied
switch a.kind
    case 'res',   s = [1; zeros(T-1, 1)];
    case 'level', s = ones(T, 1);
    case 'decay', s = a.decay .^ (0:T-1)';
    otherwise, error('oe3_spread_probe: unknown kind %s', a.kind);
end
end
function v = oe3_pval(p, names, nm), j = find(strcmp(names, nm)); if numel(j) == 1, v = p(j); else, v = NaN; end, end
function oe3_say(fid, varargin), fprintf(1, varargin{:}); fprintf(fid, varargin{:}); end
function s = oe3_tern(c, a, b), if c, s = a; else, s = b; end, end
function s = oe3_sgn(x), if x > 0, s = 'POSITIVE'; elseif x < 0, s = 'NEGATIVE'; else, s = 'ZERO'; end, end
