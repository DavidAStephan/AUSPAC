% regen_kappa_c_gn.m -- regenerate the consumption growth-neutrality correction kappa_c_gn from
% the offline dd MINT (aux_consumption_dd.mod), and cache the result in kappa_c_gn_regen.txt so
% check_pac_restrictions.m (text-parse-only, no Dynare run, ~instant by design) can compare the
% LIVE au_pac.mod literal against a freshly-minted value without paying for a Dynare compile on
% every restriction-guard run.
%
% WHY THIS EXISTS (C5, 2026-07-11, AUDIT_FINDINGS.md Finding 5 / item iii): kappa_c_gn is NOT a
% live Dynare parameter expression the way kappa_pac_ib/kappa_pac_ih are (those are recomputed
% every model build from b0_ib/b0_ih + the aux persistences, so they cannot drift). kappa_c_gn is
% a hand-copied LITERAL (au_pac.mod ~line 4103) pasted once from a `pac.print` run of
% aux_consumption_dd.mod on 2026-06-20. When b0_c was re-transcribed 2026-07-03 (deep-review C2,
% 0.2307->0.2006), the 4 other h_pac_* generators (aux_consumption.mod etc.) were re-synced the
% same day, but aux_consumption_dd.mod (this file's dependency) was NOT -- so kappa_c_gn silently
% went stale. Regenerating on 2026-07-11 at current pins gives 0.0718817812118743 vs the committed
% 0.0607862979381021 (+18.2% relative) -- confirmed drift, NOT bit-identical. Per the C5 workflow
% this is reported (see check_pac_restrictions.m's new check + the C5 report) but au_pac.mod's
% kappa_c_gn literal is NOT silently overwritten here; that is an orchestrator decision.
%
% Run: matlab -sd '.../archive/aux' -batch "regen_kappa_c_gn"
% (requires aux_consumption_dd.mod's b0_c/rho_c_aux/b1_c/beta_pac to be kept in sync with
%  au_pac.mod's production values -- see the "re-synced 2026-07-11" comment in that file.)
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare aux_consumption_dd.mod nograph nolog

incfile = fullfile('aux_consumption_dd','model','pac-expectations','pac_c-parameters.inc');
txt = fileread(incfile);
tok = regexp(txt, 'pac_c_pac_growth_neutrality_correction\s*=\s*([-0-9.eE]+);', 'tokens', 'once');
if isempty(tok), error('regen_kappa_c_gn: could not find pac_c_pac_growth_neutrality_correction in %s', incfile); end
kappa_c_gn_regen = str2double(tok{1});

% pull the mint-source inputs straight from the .mod file for the cache header (provenance)
modtxt = fileread('aux_consumption_dd.mod');
getp = @(nm) str2double(regexp(modtxt, [nm '\s*=\s*([-0-9.eE]+);'], 'tokens', 'once'));
b0_c_used = getp('b0_c'); rho_c_aux_used = getp('rho_c_aux'); b1_c_used = getp('b1_c'); beta_pac_used = getp('beta_pac');

fid = fopen('kappa_c_gn_regen.txt', 'w');
fprintf(fid, '%% kappa_c_gn_regen.txt -- CACHED regen output of regen_kappa_c_gn.m. Read by\n');
fprintf(fid, '%% check_pac_restrictions.m. Regenerate after any b0_c/rho_c_aux/beta_pac re-pin:\n');
fprintf(fid, '%%   matlab -sd archive/aux -batch "regen_kappa_c_gn"\n');
fprintf(fid, '%% mint-source inputs used (aux_consumption_dd.mod): b0_c=%.10f rho_c_aux=%.10f b1_c=%.10f beta_pac=%.10f\n', ...
        b0_c_used, rho_c_aux_used, b1_c_used, beta_pac_used);
fprintf(fid, 'kappa_c_gn_regen = %.16f;\n', kappa_c_gn_regen);
fclose(fid);
fprintf('kappa_c_gn regenerated: %.16f  (mint-source b0_c=%.6f)\n', kappa_c_gn_regen, b0_c_used);
fprintf('wrote kappa_c_gn_regen.txt\n');
