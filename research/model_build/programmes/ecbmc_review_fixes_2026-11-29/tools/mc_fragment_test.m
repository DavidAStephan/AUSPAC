% mc_fragment_test.m -- STATIC TEST of rows MC1, MC4, MC5 (and the MC2 / MC6 closed forms) of apply_review_rows.m on a SCRATCH copy of the live joint.
% Runs the row fragments by eval on the joint text (the anchors are in the current joint); writes only to the scratch folder named in MC_SCRATCH.
% Run from the repo root: matlab -batch "addpath('<this folder>'); mc_fragment_test"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
S = getenv('MC_SCRATCH'); assert(~isempty(S));
src = fileread('auspac/model/apply_review_rows.m'); txt = fileread('auspac/model/consumption_joint.mod');
% checkcode
for f = {'auspac/model/apply_review_rows.m', 'auspac/blocks/financial.m', 'auspac/blocks/supply.m', 'auspac/data/build_dbase.m'}
    c = checkcode(f{1}, '-id'); bad = c(arrayfun(@(x) any(strcmp(x.id, {'SYNER', 'NOPAR', 'NOBRK', 'EOFER'})) || contains(x.message, 'Parse error') || contains(x.message, 'invalid'), c));
    fprintf('CHECKCODE %s: %d messages, %d parse-class\n', f{1}, numel(c), numel(bad)); for b = bad', fprintf('   L%d %s\n', b.line, b.message); end
end
% ROW 2.2's variables
rkbb_ship = 0.0442; tk = regexp(txt, '(?<![A-Za-z0-9_])au_rkb_i10y\s*=\s*([0-9.eE+-]+)\s*;', 'tokens', 'once'); wk = regexp(txt, 'AU_PV_I =  [^\n]*?([0-9.]+)\*AU_I_GAP\(-1\)', 'tokens', 'once');
a = strfind(src, '% ---- ROWS MC1, MC4, MC5'); b = strfind(src, 'if nargin >= 2 && ~isempty(root)'); b = b(find(b > a, 1)); frag = src(a:b-1);
eval(frag);
fprintf('MC1/MC4/MC5 fragment: OK; reduced form %.4f against %.4f\n', mc5_rf, rkbb_ship);
fid = fopen(fullfile(S, 'joint_mc_matlab.mod'), 'w'); fwrite(fid, txt); fclose(fid);
for k = 1:numel(mc5_tm), fprintf('   term %2d: %s | %s | %s | %s | %s\n', k, mc5_tm{k}{:}); end
% history fragment
db = dseries('auspac/data/dbase_updated.mat'); eu_p = @(nm) str2double(regexp(txt, ['(?m)^' nm '\s*=\s*([-+0-9.eE]+)\s*;'], 'tokens', 'once'));
a = strfind(src, '    % ROW MC5: AU_PV_I''s history'); b = strfind(src, '    db.AU_PCIB_L = dseries(zeros'); eval(src(a:b-1));
o = mc5_o; fprintf('   last finite: new %s, old %s; n new %d old %d\n', char(db.dates(mc5_f(end))), char(db.dates(find(isfinite(o), 1, 'last'))), numel(mc5_f), sum(isfinite(o)));
% exactness of the re-dating: old(t+1) = gap(t) + ibar(t) - iss with AU_I_GAP in place of AU_BS_I_GAP
chk = o(2:end) - (mc5_g(1:end-1) + db.AU_IBAR.data(1:end-1) - mc5_iss); fprintf('   old law on the parsed terms: max |old(t+1) - c''x(t)| %.3e over %d quarters\n', max(abs(chk(isfinite(chk)))), sum(isfinite(chk)));
% MC2 / MC6 closed forms
lam = 0.6529; kap = 0.0131; fpi = @(a) (lam - 0.92*a)/(1 - 0.92*lam); fy = @(a) -100*(a - 0.5)*0.92^2*kap/((1 - 0.92*lam)*(1 - 0.92*0.8954));
fprintf('MC2: f_pi(0.5) %+.12f, f_pi(1.5) %+.12f, y loading at 1.5 %+.12f, uip %+.12f\n', fpi(0.5), fpi(1.5), -2.037272256055 + fy(1.5), -0.08*1.5*(1/(1 - 0.92*lam) - 1));
% item 2: the two reads of trend labour supply
h = db.AU_LSUP_L.data; g_all = 0.175 + 100*mean(diff(h(isfinite(h)))); [g_bgp, det] = feval(@() deal(NaN, []));
addpath('auspac/blocks'); [g_bgp, det] = auspac_bgp_rate(db);
fprintf('ITEM 2: 0.175 + whole-sample LSUP drift %.16g (au_g_km %.16g); auspac_bgp_rate %.16g (au_g_y %.16g); first finite LSUP %s, dbase starts %s\n', g_all, eu_p('au_g_km'), g_bgp, eu_p('au_g_y'), char(db.dates(find(isfinite(h), 1))), char(db.dates(1)));
fprintf('MC FRAGMENT TEST: DONE\n');
