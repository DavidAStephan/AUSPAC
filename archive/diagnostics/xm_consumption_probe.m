%% xm_consumption_probe.m -- XM consumption follow-up: two adjudication probes (2026-08-09)
%
% PROBE A (item 2a) -- the beta_cp permanent-ToT exposure.
%   XM-C4 raised beta_cp from 0 to 0.0937, so for the FIRST time the property-income
%   gap reaches the LONG-RUN target c_hat. prop_H_real_gap reads pcom_level, the
%   OBSERVED commodity price LEVEL. The register's standing lesson is "never route an
%   I(1) object into a gap"; the non-recycling ruling says permanent commodity
%   windfalls must not accrue to households. Measure eps_tot_perm / eps_pcom
%   long-horizon reversion at beta_cp = 0 (pre-C4) vs 0.0937 (live).
%
% PROBE B (item 2c) -- the a_c_pv sensitivity grid.
%   XM-C3 imposed a_c_pv = 1.0 (the target reads permanent income). Disclosure needs
%   the dial's effect: grid {0, 0.5, 1} x three regimes, report the monetary trough.
%
% RULES (C21 idiom): DO NOT edit au_pac.mod. All overrides in-memory via
% set_param_value; every evaluation goes through stoch_simul on the compiled model.
%
% Run:  matlab -sd archive -batch "xm_consumption_probe"

clear; clc;
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
here = fileparts(mfilename('fullpath'));
out  = fullfile(here,'xm_consumption_probe_report.txt');
fid  = fopen(out,'w');
H = 400;

%% ===================== PROBE A: beta_cp permanent-ToT ======================
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast

A = {};
for b = [0.0, 0.0937]
    set_param_value('beta_cp', b);
    for shk = {'eps_tot_perm','eps_pcom'}
        nm = shk{1};
        if ~any(strcmp(M_.exo_names, nm)), continue; end
        [yp,yq,ye,yr, pp_,pq,pe,pr] = eval_shock(M_, oo_, options_, nm, 0.10, H);
        A{end+1} = {b, nm, yp,yq,ye,yr, pp_,pq,pe,pr};
    end
end
set_param_value('beta_cp', 0.0937);

%% ===================== PROBE B: a_c_pv grid ================================
GRID = [0.0, 0.5, 1.0];
REG  = [0 2 1];
Bpk  = nan(numel(GRID),3); Bq = nan(numel(GRID),3);
for r = 1:3
    eval(sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog noclearall fast', REG(r)));
    for g = 1:numel(GRID)
        set_param_value('a_c_pv', GRID(g));
        try
            [yp,yq] = eval_shock(M_, oo_, options_, 'eps_i', 0.25, H);
            Bpk(g,r) = yp; Bq(g,r) = yq;
        catch ME
            fprintf('  !! REGIME=%d a_c_pv=%g : %s\n', REG(r), GRID(g), ME.message);
        end
    end
    set_param_value('a_c_pv', 1.0);
end

%% ---- report ---------------------------------------------------------------
both = @(varargin) both_write(fid, varargin{:});

both('XM consumption follow-up probes -- %s', datestr(now));
both('=====================================================================');
both('');
both('PROBE A -- beta_cp and the commodity route into the LONG-RUN target c_hat');
both('---------------------------------------------------------------------');
both('  prop_H_real_gap reads pcom_level (the OBSERVED level, alpha_prop_com).');
both('  XM-C4 gave beta_cp its first non-zero value, so that route now reaches c_hat.');
both('  Gate reversion rule: |end|/|peak| over Q1-%d must be < 0.10.', H);
both('');
both('  %-8s %-13s | %-30s | %-30s', 'beta_cp','shock','yhat_au  peak @Q / end / ratio','prop_H   peak @Q / end / ratio');
for i = 1:numel(A)
    a = A{i};
    both('  %-8.4f %-13s | %+8.4f @Q%-4d %+8.4f %6.4f | %+8.4f @Q%-4d %+8.4f %6.4f', ...
         a{1},a{2}, a{3},a{4},a{5},a{6}, a{7},a{8},a{9},a{10});
end
both('');
both('PROBE B -- a_c_pv sensitivity grid, 100bp eps_i monetary trough in yhat_au');
both('---------------------------------------------------------------------');
both('  a_c_pv = 1 (live, IMPOSED) => the target reads PERMANENT income;');
both('  a_c_pv = 0 => the pre-2026-08-09 realised-gap form. Long-run content is');
both('  invariant by construction; only the dynamics of anticipation move.');
both('');
both('  %-8s | %-20s | %-20s | %-20s', 'a_c_pv','VAR (R=0)','HYBRID (R=2)','full-MCE (R=1)');
for g = 1:numel(GRID)
    both('  %-8.2f | %+8.4f%% @Q%-3d   | %+8.4f%% @Q%-3d   | %+8.4f%% @Q%-3d', ...
         GRID(g), Bpk(g,1),Bq(g,1), Bpk(g,2),Bq(g,2), Bpk(g,3),Bq(g,3));
end
both('');
for g = 1:numel(GRID)
    both('  a_c_pv=%.2f : full-MCE depth = %.1f%% of the VAR trough', GRID(g), 100*Bpk(g,3)/Bpk(g,1));
end
fclose(fid);
fprintf('\nWROTE %s\n', out);

%% ---------------------------------------------------------------------------
function both_write(fid, varargin)
    t = sprintf(varargin{:});
    fprintf('%s\n', t); fprintf(fid, '%s\n', t);
end

function [yp,yq,ye,yr, pp_,pq,pe,pr] = eval_shock(M_, oo_, options_, shockname, target, H)
    opts = options_; opts.irf = H; opts.nograph = 1; opts.noprint = 1; opts.order = 1;
    vl = {'yhat_au','prop_H_real_gap'};
    vl = vl(ismember(vl, M_.endo_names));
    [~, oo2] = stoch_simul(M_, opts, oo_, vl);
    j  = find(strcmp(M_.exo_names, shockname));
    s  = target / sqrt(M_.Sigma_e(j,j));
    [yp,yq,ye,yr] = stat(100*s*oo2.irfs.(['yhat_au_' shockname])(:));
    if isfield(oo2.irfs, ['prop_H_real_gap_' shockname])
        [pp_,pq,pe,pr] = stat(100*s*oo2.irfs.(['prop_H_real_gap_' shockname])(:));
    else
        pp_=NaN; pq=NaN; pe=NaN; pr=NaN;
    end
end

function [pk,q,en,ratio] = stat(v)
    v = v(:); [~,q] = max(abs(v)); pk = v(q); en = v(end);
    ratio = abs(en)/max(abs(pk), eps);
end
