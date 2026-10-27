function rv1_tier0(out)
% rv1_tier0 -- PROGRAMME RV, rows RV1.3 and RV1.4 Tier 0 (PREREG_RV1.md). DIAGNOSTIC, the record, no model change.
% Token 'RV1 TIER0: DONE'.
root = fileparts(fileparts(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))))));
addpath(fullfile(root, 'auspac')); addpath(auspac_paths('dynare')); dynare_config;
global M_ options_ oo_ %#ok<GVMIS,NUSED>
R = fullfile(root, 'auspac');
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('RV1 TIER0 | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
T = 200;
S0 = pf_exhibit_setup(T);
mlP = S0.mlP; b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul;
[oo0, d0] = pf_solve_auspac(T, S0.a, b0);
p('C0 MCE no-shock: converged %d relres %.3e\n', d0.ok, d0.relres);
en = cellstr(M_.endo_names); pn = cellstr(M_.param_names); Pv = @(n) M_.params(strcmp(pn, n));
cols = mlP + (1:T+1);   % Q1..Q(T+1); the last column is the terminal T+1
gp = @(oo, v) oo.endo_simul(find(strcmp(en, v), 1), cols)';
D = @(oo) gp(oo, 'AU_I_GAP') - (gp(oo, 'AU_I_US') - gp(oo, 'AU_IBAR_US'));
ib = find(strcmp(en, 'AU_PV_I_UIP'), 1);
% the PV law's discount is in the generated text; read it from the .mod
txt = fileread('consumption_joint_mce.mod'); tk = regexp(txt, 'AU_PV_I_UIP\s*=\s*\(1-([0-9.eE+-]+)\)', 'tokens', 'once');
b = str2double(tk{1}); s_uip = Pv('au_s_uip');
D0 = D(oo0);
p('\n=== RV1.3: the forward UIP PV terminal ===\nlaw discount b = %.6f, au_s_uip = %.6f; PV(T+1) pinned to %.3e on the no-shock path\n', b, s_uip, oo0.endo_simul(ib, end));
p('no-shock: D(T) = %+.3e %%/q; implied PV error at Q40 %+.3e, Q160 %+.3e (pp/q); FX effect at Q160 %+.3e %%\n', ...
  D0(T), b^(T+1-40)*D0(T), b^(T+1-160)*D0(T), s_uip*100*b^(T+1-160)*D0(T));
ARM = {'res_AU_I_GAP', 0.25, [1; zeros(T-1,1)], 'eps_i +100 bp one quarter';
       'res_AU_S_GAP', -10, [1; zeros(T-1,1)], 'eps_s 10 % appreciation';
       'res_AU_PIBAR', 0.25, [1; zeros(T-1,1)], 'eps_pibar_au +1 pp target (permanent law)'};
worst = 0;
for k = 1:size(ARM, 1)
    a = S0.a; a.ishk = find(ismember(S0.xnames, ARM(k,1))); assert(numel(a.ishk) == 1 && S0.a.x2p(a.ishk) > 0, 'rv1: %s not mapped', ARM{k,1});
    a.shock = ARM{k,2}; a.shape = ARM{k,3};
    b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul;
    [oo1, d1] = pf_solve_auspac(T, a, b1);
    dD = D(oo1) - D0; e160 = s_uip*100*b^(T+1-160)*dD(T);
    worst = max(worst, abs(e160));
    p('%-42s relres %.2e | dD(T) %+.3e, dD(T-40) %+.3e | PV error Q40 %+.3e Q160 %+.3e | FX at Q160 %+.3e %% | peak |dFX| %.3f %%\n', ARM{k,4}, d1.relres, dD(T), dD(T-40), ...
      b^(T+1-40)*dD(T), b^(T+1-160)*dD(T), e160, max(abs(gp(oo1, 'AU_S_GAP') - gp(oo0, 'AU_S_GAP'))));
end
v13 = worst < 1e-4 && abs(s_uip*100*b^(T+1-160)*D0(T)) < 1e-4;
p('RV1.3 BAR (FX error at Q160 < 1e-4 %% on every arm and on the no-shock path): %s\n', string(v13));
% ---------------- RV1.4
p('\n=== RV1.4: the drive-OFF reference against the drive-ON no-shock path ===\n');
if isfield(S0.a, 'uref') && ~isempty(S0.a.uref), u = S0.a.uref; else, u = pf_uref_auspac(S0.a); end
yg = gp(oo0, 'AU_Y_GAP'); rw = gp(oo0, 'AU_RW_L'); ug = gp(oo0, 'AU_U_GAP');
W = {1:40, 41:160, 161:T};
for c2 = 1:3
    ref = u(:, c2); act = {ug, yg, rw}; nm = {'AU_U_GAP (col 1, unread under ecbmc)', 'AU_Y_GAP (col 2)', 'AU_RW_L (col 3)'};
    p('%-38s max |ref - noshock|: Q1-40 %.3e  Q41-160 %.3e  Q161-200 %.3e\n', nm{c2}, max(abs(ref(W{1}) - act{c2}(W{1}))), ...
      max(abs(ref(W{2}) - act{c2}(W{2}))), max(abs(ref(W{3}) - act{c2}(W{3}))));
end
v14 = max(abs(u(1:160,2) - yg(1:160))) < 1e-4 && max(abs(u(1:160,3) - rw(1:160))) < 1e-4;
p('RV1.4 BAR (cols 2-3 within 1e-4 over Q1-160): %s\n', string(v14));
p('\nRV1 TIER0: DONE\n');
end
