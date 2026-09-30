%% xm_housing_probe.m -- XM housing follow-up: the population double-count test (2026-08-09)
%
% F7 / XM-H4. dln_pop_bar reaches housing investment TWICE:
%   (a) inside ln_Leff_cyc, the ih_hat target anchor (LR elasticity 1 via a_ih_y), and
%   (b) directly in the short-run equation at kappa_ih_pop = 1.0.
% No reference model does this. PEER-A, the closest, uses ADULT-vs-total population
% composition in the short run and puts the level effect in the trend grdw.
%
% THE TEST. A permanent +1% population level shift should raise the dwelling STOCK by
% +1% in the long run and nothing more -- houses per head return to trend. If
% kappa_ih_pop is a legitimate SPEED device, the long-run ratio is 1.0 at both
% kappa_ih_pop = 0 and 1 and only the transition differs. If it double-counts, the
% ratio exceeds 1 at kappa_ih_pop = 1.
%
% RULES (C21 idiom): DO NOT edit au_pac.mod. Overrides in-memory via set_param_value.
%
% Run:  matlab -sd archive -batch "xm_housing_probe"

clear; clc;
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
here = fileparts(mfilename('fullpath'));
out  = fullfile(here,'xm_housing_probe_report.txt');
fid  = fopen(out,'w');
H = 400;

dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast

% one-off population impulse, matching derive_supply_pins: eps_pop_bar = 0.01*(1-rho_pop)
rho_pop = M_.params(strcmp(M_.param_names,'rho_pop'));
target  = 0.01*(1-rho_pop);

R = {};
for kp = [0.0, 0.5, 1.0]
    set_param_value('kappa_ih_pop', kp);
    [ih, kdw, q, pop] = eval_pop(M_, oo_, options_, target, H);
    R{end+1} = {kp, ih, kdw, q, pop};
end
set_param_value('kappa_ih_pop', 1.0);

say = @(varargin) both_write(fid, varargin{:});
say('XM housing probe -- population double-count test -- %s', datestr(now));
say('=====================================================================');
say('  +1%% permanent population level shift (eps_pop_bar one-off %.6f, rho_pop=%.4f)', target, rho_pop);
say('  Theory: the dwelling STOCK should end at +1.00%%; houses per head return to trend.');
say('  a_ih_y already gives the target a UNIT elasticity to ln_Leff_cyc, which carries');
say('  the permanent population level. kappa_ih_pop is an ADDITIONAL short-run leg.');
say('');
say('  %-14s | %-22s | %-22s | %-16s', 'kappa_ih_pop', 'ln_IH  @Q40 / @Q200', 'ln_K_dw @Q40 / @Q200', 'ln_Q @Q200');
for i = 1:numel(R)
    r = R{i};
    say('  %-14.2f | %+9.4f%% %+9.4f%% | %+9.4f%% %+9.4f%% | %+9.4f%%', ...
        r{1}, r{2}(40), r{2}(200), r{3}(40), r{3}(200), r{4}(200));
end
say('');
say('  VERDICT KEY: if ln_K_dw @Q200 is ~1.00%% at every kappa_ih_pop, the leg is a SPEED');
say('  device and there is no double count -- only the transition path differs. If it rises');
say('  with kappa_ih_pop, the short-run leg is adding permanent level content the target');
say('  already owns.');
fclose(fid);
fprintf('\nWROTE %s\n', out);
type(out);

%% ---------------------------------------------------------------------------
function both_write(fid, varargin)
    t = sprintf(varargin{:});
    fprintf('%s\n', t); fprintf(fid, '%s\n', t);
end

function [ih, kdw, q, pop] = eval_pop(M_, oo_, options_, target, H)
    opts = options_; opts.irf = H; opts.nograph = 1; opts.noprint = 1; opts.order = 1;
    vl = {'ln_IH','ln_K_dw','ln_Q','dln_pop_bar'};
    vl = vl(ismember(vl, M_.endo_names));
    [~, oo2] = stoch_simul(M_, opts, oo_, vl);
    j = find(strcmp(M_.exo_names,'eps_pop_bar'));
    s = target / sqrt(M_.Sigma_e(j,j));
    g = @(n) 100*s*oo2.irfs.([n '_eps_pop_bar'])(:);
    ih = g('ln_IH'); kdw = g('ln_K_dw'); q = g('ln_Q'); pop = g('dln_pop_bar');
end
