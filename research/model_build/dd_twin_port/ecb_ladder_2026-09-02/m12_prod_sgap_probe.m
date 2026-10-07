% m12_prod_sgap_probe — ladder row M12: PRODUCTION'S OWN s_gap ON eps_g, LEG BY LEG, AND ITS pv_i_uip BY
% BELIEF TERM (research/model_build/dd_twin_port/lean/ROW_M12.md). READ-ONLY ON PRODUCTION: it compiles dynare/au_pac.mod at REGIME=0
% exactly as make_shock_csvs.m does (the certified csv's own generator) and edits nothing under dynare/.
%
% WHY. Row M11 (§1.-387) found 87 % of the auspac's wrong-sign eps_g/RER at the certified quarter (Q17) on the
% UIP literal's AU_U_GAP term, reading the auspac's REALISED u_gap, and INFERRED that production avoids it by
% reading the insulated b_u_gap -- while naming the alternative it could not exclude: production's s_gap also
% carries alpha_s_rlong and alpha_s_nfa legs the auspac lacks. This measures both, on production's own paths.
%
% ⛔ NOTHING IS TYPED: the pv_i_uip literal is PARSED from au_pac.mod's PVMODE_iuip == 0 line; every s_gap
% coefficient is read from M_.params by name. Controls: C0 the probe's RER path reproduces the certified csv
% (so it measures the certified object); C1 the parsed literal reproduces pv_i_uip; C2 the five accumulated
% legs (each carrying its own rho_s recursion) sum to s_gap -- each fires on a term this probe does not list.
% RUN (CWD dynare/):  matlab -sd dynare -batch "addpath('<repo>/research/model_build/dd_twin_port/ecb_ladder_2026-09-02'); m12_prod_sgap_probe"
here = fileparts(mfilename('fullpath')); repo = fileparts(fileparts(fileparts(fileparts(here))));
evd = fullfile(here, 'ROW_M12_evidence'); if ~isfolder(evd), mkdir(evd); end
fid = fopen(fullfile(evd, 'm12_prod_sgap_probe_report.txt'), 'w'); P = @(varargin) fprintf(fid, varargin{:});
P('M12 -- PRODUCTION''S s_gap ON eps_g, LEG BY LEG (research/model_build/dd_twin_port/lean/ROW_M12.md) -- %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
[~, msha] = system(sprintf('cd %s && git hash-object dynare/au_pac.mod', repo));
P('production au_pac.mod git hash-object %s ; REGIME=0 ; read-only\n', strtrim(msha));

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');   % as standard_shocks_run.m does (trial 1 aborted without it)
eval('dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast');
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'm12_prod_sgap_probe');
dr = oo_.dr; iv = dr.order_var;
if isfield(dr, 'nstatic'), ns = dr.nstatic; np = dr.npred; nb = dr.nboth; else, ns = M_.nstatic; np = M_.npred; nb = M_.nboth; end
sidx = iv(ns + (1:(np + nb)));
endo = cellstr(M_.endo_names); exo = cellstr(M_.exo_names); pn = cellstr(M_.param_names);
gi = @(n) find(strcmp(endo, n), 1);
pv = @(n) M_.params(strcmp(pn, n));

% ---- eps_g, normalised EXACTLY as make_shock_csvs.m does ('g_gdp_pk' -> 1.00) -----------------
T = 400; j = find(strcmp(exo, 'eps_g'), 1); assert(~isempty(j), 'm12: eps_g not an exo');
Y = zeros(M_.endo_nbr, T); u = zeros(M_.exo_nbr, 1); u(j) = 1.0;
Y(iv, 1) = dr.ghu*u;
for t = 2:T, Y(iv, t) = dr.ghx*Y(sidx, t-1); end
[~, q] = max(abs(Y(gi('ln_G'), 1:40))); base = 100*Y(gi('ln_G'), q)*pv('w_gc');
sc = 1.00/base; Y = Y*sc;
y = @(n) Y(gi(n), :);
L1 = @(x) [0, x(1:end-1)];
P('eps_g: normalisation base %+.8g -> scale %+.8g (the certified generator''s own)\n', base, sc);

% ---- C0: the certified RER path, reproduced ----------------------------------------------------
rer = 100*y('s_gap') + y('s_bar');
CE = readtable(fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'eps_g.csv'));
ce = CE.real_exchange_rate_pct(CE.regime == 0)'; H = min(numel(ce), 120);
c0r = max(abs(rer(1:H) - ce(1:H)));
[~, cq] = max(abs(ce(1:60)));
P('CONTROL C0 -- RER path vs the certified csv (Q1..Q%d): max|diff| = %.3e : %s ; cert quarter Q%d (%+.6f)\n', ...
  H, c0r, string(c0r < 1e-5), cq, ce(cq));

% ---- the five legs of s_gap (au_pac.mod:2878), each accumulated through rho_s ---------------------
rs = pv('rho_s');
leg = struct();
leg.UIP   = -pv('alpha_s_uip')*y('pv_i_uip');
leg.PRICE =  pv('alpha_s_pi')*(y('pi_au_gap') - y('pi_us_gap'));
leg.TOT   = -pv('beta_s_tot')*y('pcom_gap');
leg.RLONG = -pv('alpha_s_rlong')*((L1(y('i_10y_eh')) - L1(y('cp_gap')) - L1(y('pi_c'))) ...
                                  - (L1(y('ibar_us')) + L1(y('ustp_gap')) - L1(y('pi_us'))));
leg.NFA   = -(1 - rs)*pv('alpha_s_nfa')*(L1(y('nfa_gdp')) - L1(y('nfa_bar')));
fn = fieldnames(leg); C = zeros(numel(fn), T);
for k = 1:numel(fn)
    d = leg.(fn{k});
    for t = 1:T, if t == 1, C(k, t) = d(t); else, C(k, t) = rs*C(k, t-1) + d(t); end, end
end
c2r = max(abs(y('s_gap') - sum(C, 1)));
P('CONTROL C2 -- the five accumulated legs (+ rho_s lag inside them) sum to s_gap: max|diff| = %.3e : %s ; s_bar max|.| %.3e\n', ...
  c2r, string(c2r < 1e-10), max(abs(y('s_bar'))));
sg = y('s_gap'); sb = y('s_bar');
for qq = unique([4, 8, cq, 21])
    P('\nLEGS AT Q%d (RER units: 100 x s_gap; RER %+.6f = s_gap part %+.6f + s_bar %+.6f):\n', qq, rer(qq), 100*sg(qq), sb(qq));
    for k = 1:numel(fn), P('   %-6s %+.6f  (%7.1f %% of the s_gap part)\n', fn{k}, 100*C(k, qq), 100*C(k, qq)/sg(qq)); end
end

% ---- pv_i_uip by belief term: the literal PARSED from production's own line ------------------------
mt = fileread(fullfile(repo, 'dynare', 'au_pac.mod'));
k0 = strfind(mt, '[blockname='''',name=''pv_i_uip'']'); assert(numel(k0) == 1, 'm12: pv_i_uip anchor count %d', numel(k0));
seg = mt(k0:end); k1 = strfind(seg, '@#if PVMODE_iuip == 0'); seg = seg(k1(1):end);
ln = regexp(seg, 'pv_i_uip\s*=([^;]*);', 'tokens', 'once'); eq = ln{1};
tm = regexp(eq, '([+-])\s*([0-9.]+)\*(\([^()]*(?:\([^()]*\)[^()]*)*\)|[A-Za-z_]\w*\(-1\))', 'tokens');
pvk = zeros(numel(tm), T); nm = cell(1, numel(tm));
for k = 1:numel(tm)
    c = str2double(tm{k}{2}); if tm{k}{1} == '-', c = -c; end
    x = regexprep(tm{k}{3}, '\s', ''); nm{k} = x;
    v = regexp(x, '[A-Za-z_]\w*', 'match');
    if ~isempty(regexp(x, '^\([A-Za-z_]\w*-[A-Za-z_]\w*\)$', 'once'))          % (a - b), contemporaneous
        z = y(v{1}) - y(v{2});
    elseif ~isempty(regexp(x, '^\([A-Za-z_]\w*\(-1\)-[A-Za-z_]\w*\)$', 'once')) % (a(-1) - constant)
        z = L1(y(v{1}));
    else                                                                        % a(-1)
        z = L1(y(v{1}));
    end
    pvk(k, :) = c*z;
end
rest = strtrim(regexprep(eq, '([+-])\s*([0-9.]+)\*(\([^()]*(?:\([^()]*\)[^()]*)*\)|[A-Za-z_]\w*\(-1\))', ''));
c1r = max(abs(y('pv_i_uip') - sum(pvk, 1)));
P('\nCONTROL C1 -- %d parsed terms reproduce pv_i_uip: max|diff| = %.3e : %s ; unparsed residue "%s"\n', numel(tm), c1r, string(c1r < 1e-10 && isempty(rest)), rest);
A = zeros(size(pvk));
for k = 1:size(pvk, 1)
    d = -pv('alpha_s_uip')*pvk(k, :);
    for t = 1:T, if t == 1, A(k, t) = d(t); else, A(k, t) = rs*A(k, t-1) + d(t); end, end
end
[~, ord] = sort(abs(A(:, cq)), 'descend');
P('UIP LEG AT Q%d BY BELIEF TERM (RER units; the UIP leg = %+.6f):\n', cq, 100*C(strcmp(fn, 'UIP'), cq));
for k = ord(1:min(8, numel(ord)))', P('   %-26s %+.6f\n', nm{k}, 100*A(k, cq)); end

% ---- the belief u_gap against the realised one ------------------------------------------------
QQ = [1 4 8 12 17 21 24];
P('\nb_u_gap vs u_gap (pp, x100) at Q%s:\n', strjoin(string(QQ), '/Q'));
bu = 100*y('b_u_gap'); ug = 100*y('u_gap');
P('   b_u_gap  %s\n', strjoin(compose('%+.4f', bu(QQ)), ' '));
P('   u_gap    %s\n', strjoin(compose('%+.4f', ug(QQ)), ' '));
P('   b_u_gap positive quarters in Q1..Q40: %s\n', mat2str(find(bu(1:40) > 1e-12)));
[~, kc] = max(abs(C(:, cq)));
P('\nM12 PROBE: C0 %s ; C1 %s ; C2 %s ; the largest leg at the cert quarter Q%d: %s (%+.6f of RER %+.6f)\n', ...
  string(c0r < 1e-5), string(c1r < 1e-10 && isempty(rest)), string(c2r < 1e-10), cq, fn{kc}, 100*C(kc, cq), rer(cq));
fclose(fid);
