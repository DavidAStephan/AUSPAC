% check_belief_sync.m — BELIEF-VAR REGEN-SYNC GUARD (BC6/PV3/LI6 audit, 2026-06-21)
% =============================================================================
% Closes the "silent-desync" hazard class flagged by the 2026-06-21 belief-VAR audit:
% the frozen pv_*/h_pac_* literals and the b_* shadow-companion params in au_pac.mod
% must stay consistent with the aux generators they were minted from. This guard FAILS
% loudly when they drift. Run on demand (it rebuilds the PV companion via Dynare).
%
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd archive/aux -batch "check_belief_sync"
%
% Writes archive/aux/check_belief_sync_report.txt. Non-mutating: pv_var_hvectors.txt is
% restored to its committed bytes at the end.
%
% Three tiers (Tier 1+2 run here; Tier 3 is a documented manual step):
%   Tier 1 (fast, text-only): the 5 b_pi_au_gap *_belief params == aux_consumption.mod
%           Phillips coeffs; the build_pv_var.m alpha_i_us/beta_i_us == au_pac.mod policy
%           block; the b_pi_au_gap law references the NAMED params (no bare literals).
%   Tier 2 (regen): re-run build_pv_var.m and numerically diff the 5 regenerated pv_*
%           coefficient vectors against the committed au_pac.mod literals.
%   Tier 3 (automated, slow): h_pac vectors + kappa_c_gn — run archive/aux/check_tier3_sync.sh.
%           Executes regen_hpac (6 Dynare runs), patch_hpac('--write'), git diff au_pac.mod check,
%           and regen_kappa_c_gn compare, then restores au_pac.mod + kappa_c_gn_regen.txt.
%           ~5-7 min; gated by AUSPAC_TIER3=1 in gate_all_regimes.sh and pre-commit hook.
% =============================================================================
here   = fileparts(mfilename('fullpath'));
auxdir = here;                          % archive/aux
moddir = fileparts(here);               % dynare
fail = {}; ok = {};
rd = @(f) fileread(f);
num = @(s,pat) local_num(s,pat);

mod_au  = rd(fullfile(moddir,'au_pac.mod'));
mod_aux = rd(fullfile(auxdir,'aux_consumption.mod'));
mod_bld = rd(fullfile(auxdir,'build_pv_var.m'));

% ---------- TIER 1a: belief Phillips params == aux_consumption.mod ----------
pairs = { ...   % {au_pac *_belief name, aux_consumption.mod name}
  'lambda_pi_belief','lambda_pi'; 'kappa_pi_belief','kappa_pi'; ...
  'alpha_pc_belief','alpha_pc';   'beta_pc_m_belief','beta_pc_m'; ...
  'gamma_oil_belief','gamma_oil'; 'rho_s_belief','rho_s_belief' };   % F5 2026-07-04: FX belief-state persistence synced vs aux
for i = 1:size(pairs,1)
    a = num(mod_au,  ['\<' pairs{i,1} '\>\s*=\s*([-\d.eE]+)']);
    b = num(mod_aux, ['\<' pairs{i,2} '\>\s*=\s*([-\d.eE]+)']);
    msg = sprintf('%s=%g  vs aux %s=%g', pairs{i,1}, a, pairs{i,2}, b);
    if isempty(a)||isempty(b)
        fail{end+1} = ['PARSE FAIL: ' msg]; %#ok<*AGROW>
    elseif abs(a-b) < 1e-12
        ok{end+1} = ['belief-param synced: ' msg];
    else
        fail{end+1} = ['BELIEF-PARAM DESYNC: ' msg ...
            '  (the frozen h-vectors were minted under the aux value; regenerate or restore)'];
    end
end
% gamma_oil_belief MUST diverge from the LIVE gamma_oil (=0): sanity that the suffix matters
g_live = num(mod_au, '\<gamma_oil\>\s*=\s*([-\d.eE]+)');
g_bel  = num(mod_au, '\<gamma_oil_belief\>\s*=\s*([-\d.eE]+)');
if ~isempty(g_live) && ~isempty(g_bel) && abs(g_live-g_bel) > 1e-12
    ok{end+1} = sprintf('gamma_oil_belief=%g correctly DIVERGES from live gamma_oil=%g', g_bel, g_live);
else
    fail{end+1} = sprintf('gamma_oil divergence lost: live=%g belief=%g (belief should be 0.0240 -- ESAT-BVAR 2026-07-03 -- live 0.0)', g_live, g_bel);
end

% ---------- TIER 1a2: belief gap-combination WEIGHTS == aux companion vintage ----------
% (2026-07-04 industry-PAC audit F4: the b_pi_au_gap/b_u_gap combinations must carry the
%  h-generating companion's 4-way weights. Ag has no belief state, so live (w_qn_nm+w_qn_ag)
%  must equal the PRE-CARVE aux w_qn_nm, and the 4-way mass must sum to 1.)
wpairs = {'w_qn_m','w_qn_nmk','w_qn_dw'};
w_au = struct(); w_ax = struct();
for i = 1:numel(wpairs)
    w_au.(wpairs{i}) = num(mod_au,  ['\<' wpairs{i} '\>\s*=\s*([-\d.eE]+)']);
    w_ax.(wpairs{i}) = num(mod_aux, ['\<' wpairs{i} '\>\s*=\s*([-\d.eE]+)']);
end
w_au_nm = num(mod_au, '\<w_qn_nm\>\s*=\s*([-\d.eE]+)');
w_au_ag = num(mod_au, '\<w_qn_ag\>\s*=\s*([-\d.eE]+)');
w_ax_nm = num(mod_aux,'\<w_qn_nm\>\s*=\s*([-\d.eE]+)');
if any(structfun(@isempty, w_au)) || any(structfun(@isempty, w_ax)) || isempty(w_au_nm) || isempty(w_au_ag) || isempty(w_ax_nm)
    fail{end+1} = 'PARSE FAIL: belief-combination weights (w_qn_*)';
else
    for i = 1:numel(wpairs)
        if abs(w_au.(wpairs{i}) - w_ax.(wpairs{i})) < 1e-12
            ok{end+1} = sprintf('belief weight synced: %s=%g', wpairs{i}, w_au.(wpairs{i}));
        else
            fail{end+1} = sprintf('BELIEF-WEIGHT DESYNC: %s au_pac=%g vs aux=%g', wpairs{i}, w_au.(wpairs{i}), w_ax.(wpairs{i}));
        end
    end
    if abs((w_au_nm + w_au_ag) - w_ax_nm) < 1e-12
        ok{end+1} = sprintf('market leg folds ag correctly: (w_qn_nm+w_qn_ag)=%g == aux w_qn_nm=%g', w_au_nm+w_au_ag, w_ax_nm);
    else
        fail{end+1} = sprintf('BELIEF-WEIGHT DESYNC: (w_qn_nm+w_qn_ag)=%g != aux w_qn_nm=%g (companion minted pre-ag-carve)', w_au_nm+w_au_ag, w_ax_nm);
    end
    mass = w_au.w_qn_m + (w_au_nm + w_au_ag) + w_au.w_qn_nmk + w_au.w_qn_dw;
    if abs(mass - 1) < 1e-12
        ok{end+1} = sprintf('belief 4-way weight mass = %g (sums to 1)', mass);
    else
        fail{end+1} = sprintf('belief 4-way weight mass = %g != 1', mass);
    end
    % b_pi_au_gap (VA-weighted Phillips slack) must literally use the folded market leg
    L = regexp(mod_au, 'name=''b_pi_au_gap''\][^;]*b_pi_au_gap\s*=([^;]*);', 'tokens', 'once');
    if isempty(L)
        fail{end+1} = 'PARSE FAIL: b_pi_au_gap law not found';
    elseif ~isempty(regexp(L{1}, 'w_qn_nm\s*\+\s*w_qn_ag', 'once'))
        ok{end+1} = 'b_pi_au_gap law uses the folded (w_qn_nm + w_qn_ag) market leg';
    else
        fail{end+1} = 'b_pi_au_gap law does NOT fold w_qn_ag into the market leg (weight mass < 1)';
    end
    % b_u_gap (F2 2026-07-04): EMPLOYMENT-relevance weights w_okun_* -- sync values vs aux, mass = 1
    okw = {'w_okun_nm','w_okun_nmk','w_okun_m'};
    okmass = 0; okparse = true;
    for i = 1:numel(okw)
        a = num(mod_au,  ['\<' okw{i} '\>\s*=\s*([-\d.eE]+)']);
        b = num(mod_aux, ['\<' okw{i} '\>\s*=\s*([-\d.eE]+)']);
        if isempty(a)||isempty(b)
            fail{end+1} = ['PARSE FAIL: ' okw{i}]; okparse = false;
        elseif abs(a-b) < 1e-12
            ok{end+1} = sprintf('okun weight synced: %s=%g', okw{i}, a);
            okmass = okmass + a;
        else
            fail{end+1} = sprintf('OKUN-WEIGHT DESYNC: %s au_pac=%g vs aux=%g', okw{i}, a, b);
        end
    end
    if okparse && abs(okmass - 1) < 1e-6
        ok{end+1} = sprintf('employment-Okun weight mass = %g (sums to 1)', okmass);
    elseif okparse
        fail{end+1} = sprintf('employment-Okun weight mass = %g != 1', okmass);
    end
    L = regexp(mod_au, 'name=''b_u_gap''\][^;]*b_u_gap\s*=([^;]*);', 'tokens', 'once');
    if isempty(L)
        fail{end+1} = 'PARSE FAIL: b_u_gap law not found';
    elseif ~isempty(regexp(L{1}, 'w_okun_nm', 'once')) && isempty(regexp(L{1}, 'w_qn_dw', 'once'))
        ok{end+1} = 'b_u_gap law uses w_okun_* employment weights (no dwellings leg)';
    else
        fail{end+1} = 'b_u_gap law not on w_okun_* employment weights (or dwellings leg present)';
    end
end

% ---------- TIER 1b: alpha_i_us/beta_i_us hardcode == au_pac.mod policy block ----------
for nm = {'alpha_i_us','beta_i_us'}
    a = num(mod_au,  ['\<' nm{1} '\>\s*=\s*([-\d.eE]+)']);
    b = num(mod_bld, ['\<' nm{1} '\>\s*=\s*([-\d.eE]+)']);
    if isempty(a)||isempty(b)
        fail{end+1} = ['PARSE FAIL (US policy): ' nm{1}];
    elseif abs(a-b) < 1e-12
        ok{end+1} = sprintf('%s synced: au_pac=%g build_pv_var=%g', nm{1}, a, b);
    else
        fail{end+1} = sprintf('%s DESYNC: au_pac=%g build_pv_var=%g (pv_i_uip US leg will drift)', nm{1}, a, b);
    end
end

% ---------- TIER 1c: b_pi_au_gap law uses NAMED params (no regression to bare literals) ----------
law = regexp(mod_au, 'name=''b_pi_au_gap''\][^;]*b_pi_au_gap\s*=([^;]*);', 'tokens', 'once');
if isempty(law)
    fail{end+1} = 'PARSE FAIL: b_pi_au_gap law not found';
else
    law = law{1};
    needs = {'lambda_pi_belief','kappa_pi_belief','alpha_pc_belief','beta_pc_m_belief','gamma_oil_belief'};
    miss = needs(~cellfun(@(p) contains(law,p), needs));
    if isempty(miss)
        ok{end+1} = 'b_pi_au_gap law references all 5 named *_belief params';
    else
        fail{end+1} = ['b_pi_au_gap law NOT using named params: missing ' strjoin(miss,', ')];
    end
end

% ---------- TIER 2: regenerate pv_* vectors and numerically diff au_pac.mod literals ----------
pv_ok = false;
try
    cd(auxdir);
    bak = fullfile(auxdir,'pv_var_hvectors.txt');
    had = isfile(bak); if had, pre = fileread(bak); end
    run(fullfile(auxdir,'build_pv_var.m'));        % rewrites pv_var_hvectors.txt + prints eig
    gen = fileread(bak);
    objs = {'pv_yh','pv_u_gap','pv_i','pv_i_uip','pv_r_lh_gap'};
    for o = 1:numel(objs)
        cg = local_coefs(gen,   objs{o}, true);    % from regenerated txt
        cl = local_coefs(mod_au,objs{o}, false);   % from committed au_pac.mod (companion literal line)
        if isempty(cg)||isempty(cl)
            fail{end+1} = ['PV PARSE FAIL: ' objs{o}];
        elseif numel(cg) ~= numel(cl)
            fail{end+1} = sprintf('PV TERM-COUNT MISMATCH %s: gen=%d live=%d (term order changed -> inspect)', objs{o}, numel(cg), numel(cl));
        else
            d = max(abs(cg(:)-cl(:)));
            if d < 1e-9
                ok{end+1} = sprintf('%s reproduces (max|Δ|=%.2e, %d terms)', objs{o}, d, numel(cl));
            else
                fail{end+1} = sprintf('PV DESYNC %s: max|Δ|=%.3e between regenerated and committed literal', objs{o}, d);
            end
        end
    end
    if had, fid=fopen(bak,'w'); fwrite(fid,pre); fclose(fid); end   % restore committed bytes
    pv_ok = true;
catch ME
    fail{end+1} = ['TIER 2 (PV regen) could not run: ' ME.message ' — run Tier-1 asserts only, or check Dynare path.'];
end

% ---------- report ----------
rep = fullfile(auxdir,'check_belief_sync_report.txt');
fid = fopen(rep,'w');
status = ternary(isempty(fail),'PASS','FAIL');
fprintf(fid, 'BELIEF-VAR REGEN-SYNC GUARD — %s\n', status);
fprintf(fid, 'Tier 2 PV regen ran: %d\n\n', pv_ok);
fprintf(fid, '== OK (%d) ==\n', numel(ok)); for i=1:numel(ok), fprintf(fid,'  + %s\n',ok{i}); end
fprintf(fid, '\n== FAIL (%d) ==\n', numel(fail)); for i=1:numel(fail), fprintf(fid,'  ! %s\n',fail{i}); end
fprintf(fid, '\nTier 3 (h_pac + kappa_c_gn, automated): archive/aux/check_tier3_sync.sh\n');
fclose(fid);
fprintf('\n==== belief-sync guard: %s ====\n', status);
fprintf('OK=%d  FAIL=%d   report -> %s\n', numel(ok), numel(fail), rep);
for i=1:numel(fail), fprintf('  ! %s\n', fail{i}); end

% ---------- helpers ----------
function v = local_num(s,pat)
    t = regexp(s, pat, 'tokens', 'once');
    if isempty(t), v = []; else, v = str2double(t{1}); end
end
function c = local_coefs(s, name, is_txt)
    % extract the signed multiplier coefficients of the belief-companion literal line for `name`.
    % the companion literal is the RHS that loads b_yhat_nm(-1); the forward jumper (…pv(+1)…) is skipped.
    lines = regexp(s, '[^\n]*', 'match');
    c = [];
    for i = 1:numel(lines)
        L = lines{i};
        if is_txt
            hit = ~isempty(regexp(L, ['^\s*' name '\s*='], 'once'));
        else
            hit = ~isempty(regexp(L, ['^\s*' name '\s*='], 'once')) && contains(L,'b_yhat_nm(-1)');
        end
        if hit
            rhs = regexprep(L, '^[^=]*=', '');
            rhs = regexprep(rhs, '//.*$', '');           % strip trailing comment
            tok = regexp(rhs, '([+-]?\d*\.\d+(?:[eE][+-]?\d+)?)\s*\*', 'tokens');
            c = cellfun(@(t) str2double(t{1}), tok);
            return
        end
    end
end
function r = ternary(c,a,b), if c, r=a; else, r=b; end, end
