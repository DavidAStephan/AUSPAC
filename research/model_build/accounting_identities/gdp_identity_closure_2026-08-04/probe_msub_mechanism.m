% probe_msub_mechanism.m -- why does the import-substitution channel (Stage F) move the beta_uip
% jumper root by +0.0625% of level, when its algebra is purely PREDETERMINED?
%
% THE PUZZLE. The Stage F term added to dln_Q_nm_dem is
%     -phi_msub*w_m*( w_m_ne*(dln_m_ne - beta_m_ne*iad) + w_m_e*(dln_m_e - beta_m_e*iad_e) )
% and by the import equation dln_m_ne = b0_m_ne*m_ne_gap(-1) + b1_m_ne*dln_m_ne(-1) + iad +
% eps_m_ne with beta_m_ne = 1, the bracket is IDENTICALLY
%     b0_m_ne*m_ne_gap(-1) + b1_m_ne*dln_m_ne(-1) + eps_m_ne
% i.e. two lagged states and a shock. No contemporaneous variable survives the cancellation. So
% the naive expectation is that this is nearly free on the forward jumper -- and it is not:
% max|eig| 1.088646 -> 1.089327, against a band ceiling of 1.089022.
%
% THE HYPOTHESIS, from the §1.-4 rule of thumb (ROOT_DISPLACEMENT_RULING.md §3): cost is set by
% how tightly the READ VARIABLE couples to the UIP loop, and being LAGGED does not exempt it.
% m_ne_gap carries the import ECM target ln_m_ne_eq, which contains gamma_m_ne*(s_bar/100 + s_gap).
% So this term makes yhat_nm_dem read s_gap -- the jumper's own state -- through a new path. If
% that is the carrier, severing gamma_m_ne/gamma_m_e should collapse most of the displacement.
%
% This is the third independent test of the same rule (after b3_x on the export leg and the
% mining-output/capacity pair), so it is also a falsification opportunity for the rule itself.
%
% Run from repo root (SERIALIZE -- shared dynare/au_pac/):
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch \
%     "addpath('../research/model_build/accounting_identities/gdp_identity_closure_2026-08-04'); probe_msub_mechanism"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=2 nograph

outdir = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(outdir,'msub_mechanism_probe.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

pn = M_.param_names; P0 = M_.params;
gv = @(s) P0(find(strcmp(pn,s),1));
G_NE = gv('gamma_m_ne'); G_E = gv('gamma_m_e');
B0NE = gv('b0_m_ne');    B0E = gv('b0_m_e');
B1NE = gv('b1_m_ne');    B1E = gv('b1_m_e');

    function [mx, nexp, nfwd] = eigdiag()
        mx = NaN; nexp = NaN;
        MM = evalin('base','M_'); oo = evalin('base','oo_'); op = evalin('base','options_');
        [dr, info] = resol(0, MM, op, oo.dr, oo.steady_state, oo.exo_steady_state, oo.exo_det_steady_state);
        if info(1) == 0
            oo.dr = dr; assignin('base','oo_',oo);
            ev = dr.eigval; ev = ev(isfinite(ev));
            nexp = sum(abs(ev) > 1 + 1e-6); mx = max(abs(ev));
        end
        nfwd = MM.nsfwrd;
    end

band = max(1./[gv('beta_uip') gv('kappa_10') gv('beta_c') gv('beta_w')])*(1+1.9e-3);
pp('msub_mechanism_probe | %s | REGIME=2 | object = oo_.dr.eigval', datestr(now,'yyyy-mm-dd HH:MM'));
pp('band = %.9f ; compiled gamma_m_ne=%.4f gamma_m_e=%.4f b0_m_ne=%.4f b1_m_ne=%.4f', ...
   band, G_NE, G_E, B0NE, B1NE);
pp(' ');
pp('%-56s %-15s %-14s %s', 'configuration', 'max|eig|', 'disp vs OFF', 'vs band');

    % NB script-local functions do NOT see the script workspace, so pp/band are passed in
    % (the same trap cost a run on probe_xsplit_mechanism.m earlier today).
    function runrow(lbl, phi, gne, ge, b0ne, b0e, b1ne, b1e, base, pp, band)
        set_param_value('phi_msub', phi);
        set_param_value('gamma_m_ne', gne); set_param_value('gamma_m_e', ge);
        set_param_value('b0_m_ne', b0ne);   set_param_value('b0_m_e', b0e);
        set_param_value('b1_m_ne', b1ne);   set_param_value('b1_m_e', b1e);
        [mx, ~, ~] = eigdiag();
        pp('%-56s %-15.9f %-14.9f %s', lbl, mx, mx-base, ternm(mx<=band));
    end

% baseline OFF
set_param_value('phi_msub', 0);
[base, ~, ~] = eigdiag();
pp('%-56s %-15.9f %-14.9f %s', 'OFF: phi_msub=0 (the disable switch)', base, 0, ternm(base<=band));

runrow('ON : phi_msub=1, everything at compiled values',      1, G_NE, G_E, B0NE, B0E, B1NE, B1E, base, pp, band);
runrow('ON : gamma_m_ne=gamma_m_e=0 (sever RER -> import tgt)',1, 0,    0,   B0NE, B0E, B1NE, B1E, base, pp, band);
runrow('ON : b0_m_ne=b0_m_e=0 (sever the EC-gap read wholly)', 1, G_NE, G_E, 0,    0,   B1NE, B1E, base, pp, band);
runrow('ON : b1_m_ne=b1_m_e=0 (sever the own-lag read only)',  1, G_NE, G_E, B0NE, B0E, 0,    0,   base, pp, band);

% restore
set_param_value('phi_msub', 1);
set_param_value('gamma_m_ne', G_NE); set_param_value('gamma_m_e', G_E);
set_param_value('b0_m_ne', B0NE);    set_param_value('b0_m_e', B0E);
set_param_value('b1_m_ne', B1NE);    set_param_value('b1_m_e', B1E);

pp(' ');
pp('READING. Row 2 is the full cost. If row 3 (RER severed) collapses most of it, the carrier is');
pp('the s_gap content of the import ECM target and the §1.-4 rule survives a third test. If row 4');
pp('(EC-gap read severed) is needed to collapse it but row 3 is not, the carrier is the ECM gap as');
pp('a whole rather than its exchange-rate content, and the rule needs restating. Row 5 isolates the');
pp('own-lag term, which carries no exchange rate and should be cheap on the rule.');
pp('NB rows 3-5 are INSTRUMENTS, not candidate models -- zeroing gamma or b0 guts the import block.');
fclose(fid);
fprintf('\nwrote msub_mechanism_probe.txt\n');

function s = ternm(c), if c, s = 'inside'; else, s = 'OVER'; end, end
